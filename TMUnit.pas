unit TMUnit;

// VSS 2.0.0.0 (fansubbers.gr) Translation Memory core.
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
//
// Schema, connection policy, and matching approach as agreed in
// VSS_TM_Proschedio_v5_Database_Schema.md and VSS_TM_Proschedio_v2.md.
//
// Connection policy: FireDAC connects "on demand" only -- every public
// function here opens its own TFDConnection, does its work, and closes it.
// No persistent connection is kept open for the lifetime of the app. This
// was a deliberate choice (see v5 proschedio Section 4) -- not extra crash
// safety (SQLite's own journal already guarantees that regardless), but
// consistency with the project's "touch the database only when needed"
// philosophy.

interface

uses
  System.SysUtils, System.Classes, System.IOUtils, System.Math,
  System.Variants,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error,
  FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.SQLite, FireDAC.Phys.SQLiteDef,
  // Fork: SQLite linked into the exe (no sqlite3.dll to ship).
  FireDAC.Phys.SQLiteWrapper.Stat,
  FireDAC.Comp.Client, FireDAC.Stan.Param, FireDAC.DApt,
  FireDAC.VCLUI.Wait, Xml.XMLDoc, Xml.XMLIntf;

type
  TTMMatchResult = record
    RecordID : Integer;
    SourceText : WideString;
    TranslatedText : WideString;
    SimilarityPercent : Integer;
    IdealDuration : Integer;
    SeriesName : WideString;
  end;

  TTMMatchResultArray = array of TTMMatchResult;

  TTMNomenclatureEntry = record
    ID : Integer;
    SourceName : WideString;
    TranslatedName : WideString;
    SeriesName : WideString;
  end;

  TTMNomenclatureArray = array of TTMNomenclatureEntry;

  // Same shape as Nomenclature, plus Category (nullable in the schema --
  // optional, unlike SourceTerm/TranslatedTerm/SeriesName).
  TTMTerminologyEntry = record
    ID : Integer;
    SourceTerm : WideString;
    TranslatedTerm : WideString;
    Category : WideString;
    SeriesName : WideString;
  end;

  TTMTerminologyArray = array of TTMTerminologyEntry;

  // No SeriesName -- TM_Toponyms has no series concept at all (v6
  // Proschedio Section 4/6: toponyms are looked up globally, always).
  TTMToponymEntry = record
    ID : Integer;
    SourceToponym : WideString;
    TranslatedToponym : WideString;
  end;

  TTMToponymArray = array of TTMToponymEntry;

  // "Suggest Translation" (Antonis+Trias, 12/11/2026) -- one exact match
  // found for the text selected in the translation field. See
  // TMFindExactSuggestions.
  TTMSuggestionKind = (tskTerminology, tskNomenclature, tskToponym, tskMain);

  TTMSuggestion = record
    Kind : TTMSuggestionKind;
    TranslatedText : WideString;
    Category : WideString;     // Terminology only, may be empty
    SeriesName : WideString;   // empty for Toponyms
    // True when the stored source matched the selection only after its
    // leading/trailing spaces and punctuation were dropped (CoreText) --
    // the caller then replaces just that core part, leaving the
    // punctuation around it in place.
    MatchedCore : Boolean;
  end;

  TTMSuggestionArray = array of TTMSuggestion;

  // Completion history (Antonis+Trias, 14/11/2026) -- one row of
  // TM_Completions, see TMAddCompletionRecord.
  TTMCompletionRecord = record
    SeriesName : WideString;
    FileName : WideString;     // project file name, or the imported XML file name
    Kind : WideString;         // 'Completion' or 'Import'
    SavedCount : Integer;
    TotalCount : Integer;
    CreatedDate : WideString;  // 'yyyy-mm-dd hh:nn:ss', as everywhere in the TM
  end;

  // One line of the Completion history window (Antonis+Trias, 14/11/2026):
  // one Completion or Import, as found in TM_Main -- see
  // TMGetCompletionHistory.
  TTMHistoryEntry = record
    StartDate : WideString;    // 'yyyy-mm-dd hh:nn:ss' of its first TM_Main row
    RowCount : Integer;        // TM_Main rows it wrote
    FileName : WideString;     // '' = not known (saved before the history existed)
    Kind : WideString;         // 'Completion', 'Import' or '' (not known)
  end;

  TTMHistoryArray = array of TTMHistoryEntry;

  // Import that also corrects (Antonis, 22/11/2026): one entry of a
  // Nomenclature/Toponyms/Terminology file that already exists in the
  // database ("the same term": same series, and the same term text apart
  // from spaces and invisible characters) but differs from it. The import
  // never changes it by itself; the caller shows the list and sets Apply
  // for the ones to take from the file -- see TMApplyImportConflicts.
  TTMImportConflict = record
    TableName : WideString;      // 'Nomenclature', 'Toponyms' or 'Terminology'
    ID : Integer;                // the existing row
    SeriesName : WideString;     // the existing row's series ('' for Toponyms)
    MineSource, MineTranslated, MineCategory : WideString;
    FileSource, FileTranslated, FileCategory : WideString;
    Difference : WideString;     // what differs, in words (for the list)
    Apply : Boolean;             // set by the caller: take the file's version
  end;

  TTMImportConflictArray = array of TTMImportConflict;

  // The Translation Memory window (Antonis, 25/11/2026): one row of TM_Main.
  TTMMainEntry = record
    ID : Integer;
    SourceText : WideString;
    TranslatedText : WideString;
    SeriesName : WideString;
  end;

  TTMMainEntryArray = array of TTMMainEntry;

  // Duplicate rule for TM_Main (Antonis, 25/11/2026). Within one series,
  // compared the same way Save to TM always has (case, line breaks and
  // repeated spaces ignored -- see TMPairsInMain):
  // - same source, same translation: never saved twice (mpsSamePair);
  // - same source, another translation: an alternative translation, saved
  //   only after asking (mpsOtherTranslation);
  // - anything else is new (mpsNew).
  TTMMainPairStatus = (mpsNew, mpsSamePair, mpsOtherTranslation);
  TTMMainPairStatusArray = array of TTMMainPairStatus;

  // Import of TM_Main (Antonis, 25/11/2026): the caller is asked once when
  // the file has entries whose source already exists with another
  // translation -- add them, skip them, or import nothing at all.
  TTMMainVariantsAnswer = (mvaAdd, mvaSkip, mvaCancel);
  TTMMainVariantsQuestion = reference to function(NewCount, SameCount,
    OtherCount : Integer) : TTMMainVariantsAnswer;

const
  TM_SCHEMA_VERSION = 1;
  // Coarse SQL length-range filter tolerance (characters either side of the
  // query text's own length), before the exact Levenshtein pass -- see
  // v5 proschedio Section 3. Punctuation etc. means exact-length would
  // wrongly exclude otherwise-good matches.
  TM_LENGTH_FILTER_TOLERANCE = 5;
  // Completion history: rows of one series written less than this many
  // seconds apart belong to the same Completion/Import (14/11/2026).
  TM_HISTORY_GAP_SECONDS = 120;

// Makes sure the .db file exists at DatabaseFilename, creating it with the
// full schema (all tables + indexes) if it doesn't. Safe to call before
// every other operation -- CREATE TABLE/INDEX use IF NOT EXISTS, so this
// is a cheap no-op if the database is already there and current.
procedure TMEnsureDatabase(const DatabaseFilename : WideString);

// Saves one entry into TM_Main -- the "Completion" action. The caller
// decides what SourceText actually is (VO override vs computed VO); this
// function just stores whatever it's given. Always inserts a new row --
// the duplicate rule (Antonis, 25/11/2026) is applied by the callers
// before they call this, see TMClassifyMainPairs.
function TMSaveMainEntry(const DatabaseFilename : WideString;
  const SourceText, TranslatedText, SeriesName : WideString;
  IdealDurationMs : Integer) : Boolean;

// Completion history (Antonis+Trias, 14/11/2026). TM_Main never records
// where a row came from, so TM_Completions keeps one row per Completion
// click (FileName = the project's file name) and one per series for every
// TM_Main import (Kind 'Import', FileName = the XML file name). Rows saved
// before this existed have no history row; their date is still in
// TM_Main.CreatedDate.
function TMAddCompletionRecord(const DatabaseFilename : WideString;
  const SeriesName, FileName, Kind : WideString;
  SavedCount, TotalCount : Integer) : Boolean;
// The most recent Completion (not Import) of this file name in this
// series. False if there is none.
function TMGetLastCompletion(const DatabaseFilename : WideString;
  const SeriesName, FileName : WideString; out Rec : TTMCompletionRecord) : Boolean;

// For each Sources[i]/Translations[i] pair: is that exact pair already in
// TM_Main for this series? Same normalization as Suggest Translation
// (case, line breaks and repeated spaces ignored). One read of the
// series' rows, then lookups in memory -- used for the status bar count
// and to avoid saving the same subtitle twice on Completion.
function TMPairsInMain(const DatabaseFilename, SeriesName : WideString;
  const Sources, Translations : array of WideString) : TArray<Boolean>;

// 'yyyy-mm-dd hh:nn:ss' (database) -> 'dd/mm/yyyy hh:nn' (display).
function TMFormatDisplayDate(const DbDate : WideString) : WideString;

// Completion history of one series, newest first (Antonis+Trias,
// 14/11/2026). Rebuilt from TM_Main itself, so it covers everything ever
// saved: rows of the series are grouped into one Completion/Import when
// they were written within TM_HISTORY_GAP_SECONDS of each other (one
// Completion writes all its rows within seconds). Where a TM_Completions
// row matches a group (written right after it), the group gets that row's
// file name and kind; older groups keep them empty.
function TMGetCompletionHistory(const DatabaseFilename : WideString;
  const SeriesName : WideString) : TTMHistoryArray;

// Every distinct series that has rows in TM_Main, alphabetically -- the
// history window's series list (it can include 'Unknown', which TM_Series
// never lists).
function TMGetMainSeriesNames(const DatabaseFilename : WideString) : TArray<WideString>;

// Coarse SQL length-range filter, then exact Levenshtein similarity on the
// survivors (Delphi-side, not SQL). Returns matches at or above
// MinSimilarityPercent, best (highest %) first. Empty array if nothing
// qualifies or the database doesn't exist yet.
function TMFindMatches(const DatabaseFilename : WideString;
  const QueryText : WideString; MinSimilarityPercent : Integer = 75) : TTMMatchResultArray;

// Returns all series names from TM_Series, alphabetically sorted -- used to
// populate the main form's series dropdown. Empty array if none saved yet
// (not an error).
function TMGetAllSeries(const DatabaseFilename : WideString) : TArray<WideString>;

// Adds a new series name (trimmed) to TM_Series. Idempotent: if the name
// already exists, this quietly succeeds (Result := True) rather than
// erroring -- re-adding an existing series isn't a real problem.
// Returns False only if SeriesName was empty/whitespace-only.
function TMAddSeries(const DatabaseFilename : WideString; const SeriesName : WideString) : Boolean;

// Search TM_Nomenclature by substring match on SourceName (case-insensitive),
// across ALL series -- browsing/search is global, matching the "no series
// priority" philosophy already used for the main matching engine (v6
// Section 4). Empty SearchText returns everything. MaxResults <= 0 (the
// default since 12/11/2026) means no limit.
function TMSearchNomenclature(const DatabaseFilename : WideString;
  const SearchText : WideString; MaxResults : Integer = 0) : TTMNomenclatureArray;

// Adds a new entry, tagged with SeriesName (the currently selected series
// on the main form -- new entries always belong to a specific series,
// even though searching ignores series). Returns False if SourceName is
// empty, or if this exact SourceName+SeriesName combination already
// exists (UNIQUE constraint) or on any other failure.
function TMAddNomenclatureEntry(const DatabaseFilename : WideString;
  const SourceName, TranslatedName, SeriesName : WideString) : Boolean;

// True if this exact SourceName already exists, in any series -- used by
// the Nomenclature form's Save button to decide whether to prompt for a
// brand new entry.
function TMNomenclatureExists(const DatabaseFilename : WideString;
  const SourceName : WideString) : Boolean;

// Same pattern as TMSearchNomenclature, on TM_Terminology, including
// Category in the result.
function TMSearchTerminology(const DatabaseFilename : WideString;
  const SearchText : WideString; MaxResults : Integer = 0) : TTMTerminologyArray;

// Same pattern as TMAddNomenclatureEntry. Category may be empty (the
// column is nullable) -- SourceTerm and SeriesName are the required ones,
// matching the UNIQUE(SourceTerm, SeriesName) constraint.
function TMAddTerminologyEntry(const DatabaseFilename : WideString;
  const SourceTerm, TranslatedTerm, Category, SeriesName : WideString) : Boolean;

// Same pattern as TMNomenclatureExists, on TM_Terminology.
function TMTerminologyExists(const DatabaseFilename : WideString;
  const SourceTerm : WideString) : Boolean;

// Same pattern as TMSearchNomenclature, on TM_Toponyms -- no series
// column to return, toponyms have no series concept (v6 Proschedio
// Section 4/6).
function TMSearchToponyms(const DatabaseFilename : WideString;
  const SearchText : WideString; MaxResults : Integer = 0) : TTMToponymArray;

// Same pattern as TMAddNomenclatureEntry, but no SeriesName parameter --
// TM_Toponyms' uniqueness is on SourceToponym alone.
function TMAddToponymEntry(const DatabaseFilename : WideString;
  const SourceToponym, TranslatedToponym : WideString) : Boolean;

// Same pattern as TMNomenclatureExists, on TM_Toponyms.
function TMToponymExists(const DatabaseFilename : WideString;
  const SourceToponym : WideString) : Boolean;

// Every distinct, non-empty Category value already used in TM_Terminology,
// alphabetically sorted -- feeds the Category dropdown's autocomplete list
// on the Terminology form, so the user can pick a category they've already
// used instead of retyping it every time (Antonis+Trias, 15/9/2026). Empty
// array if the table has no categorized entries yet (not an error).
function TMGetDistinctCategories(const DatabaseFilename : WideString) : TArray<WideString>;

// Filters for the Nomenclature/Terminology forms (Antonis+Trias,
// 12/11/2026). Each filter works on its own, ignoring the others: every
// row of one exact series, or of one exact category (any series). No
// limit on the number of rows. The Get...SeriesNames functions return only
// the series that actually have rows in that table, alphabetically, so
// picking one in the filter dropdown never gives an empty list.
function TMSearchNomenclatureBySeries(const DatabaseFilename : WideString;
  const SeriesName : WideString) : TTMNomenclatureArray;
function TMSearchTerminologyBySeries(const DatabaseFilename : WideString;
  const SeriesName : WideString) : TTMTerminologyArray;
function TMSearchTerminologyByCategory(const DatabaseFilename : WideString;
  const Category : WideString) : TTMTerminologyArray;
function TMGetNomenclatureSeriesNames(const DatabaseFilename : WideString) : TArray<WideString>;
function TMGetTerminologySeriesNames(const DatabaseFilename : WideString) : TArray<WideString>;

// "Suggest Translation" (Antonis+Trias, 12/11/2026): every EXACT match
// (case-insensitive) for the text selected in the translation field, from
// Terminology, Nomenclature, Toponyms and the main memory (TM_Main), in
// that order. No "contains" matching.
// - RawText: the selection with only its outer spaces/line breaks trimmed.
// - CoreText: RawText with outer punctuation also dropped ("Hum," -> "Hum").
// The three term tables match either one (see TTMSuggestion.MatchedCore).
// TM_Main matches RawText only, ignoring line breaks and repeated spaces on
// both sides, so a two-line subtitle matches the same sentence stored on
// one line. Grouping/ordering for display is left to the caller.
function TMFindExactSuggestions(const DatabaseFilename : WideString;
  const RawText, CoreText : WideString) : TTMSuggestionArray;

// Modify/Delete (Antonis+Trias, 16/9/2026). ID identifies the exact row
// (the ListView's Item.Data, set when each row is populated) -- never
// matched by field value, since two rows can legitimately share text.
//
// The Update functions return False (not an exception) in exactly the
// same two cases as their Add counterparts: an empty required field, or
// a UNIQUE-constraint collision with a DIFFERENT row now sharing that
// row's would-be new key -- same try/except-around-ExecSQL pattern. This
// lets a Modify dialog's own Save handler treat "couldn't save" as one
// case: show the reason, leave the dialog open with whatever the person
// typed still in place, don't close. It never touches CreatedDate --
// that stays whatever it was when the row was first added.
function TMUpdateNomenclatureEntry(const DatabaseFilename : WideString;
  ID : Integer; const SourceName, TranslatedName, SeriesName : WideString) : Boolean;
function TMUpdateTerminologyEntry(const DatabaseFilename : WideString;
  ID : Integer; const SourceTerm, TranslatedTerm, Category, SeriesName : WideString) : Boolean;
function TMUpdateToponymEntry(const DatabaseFilename : WideString;
  ID : Integer; const SourceToponym, TranslatedToponym : WideString) : Boolean;

// Straightforward row delete by ID. Returns False only if the delete
// itself fails (e.g. a locked database file) -- deleting an ID that's
// already gone is not treated as an error (0 rows affected is fine).
function TMDeleteNomenclatureEntry(const DatabaseFilename : WideString; ID : Integer) : Boolean;
function TMDeleteTerminologyEntry(const DatabaseFilename : WideString; ID : Integer) : Boolean;
function TMDeleteToponymEntry(const DatabaseFilename : WideString; ID : Integer) : Boolean;

// Suggested export filename: BaseName + creation date (YYYYMMDD) + .xml --
// deliberately no "Export" wording, so whoever receives the file doesn't
// read that word and think THEY need to export something; they'll be
// importing it (Antonis+Trias, 15/9/2026). Same helper used by the File
// menu's 5 Export items and by each form's own Export button, so the
// naming stays consistent everywhere without repeating this logic.
function TMSuggestedExportFilename(const BaseName : WideString) : WideString;

// XML export for any one of the 5 tables -- TableName is one of 'Main',
// 'Nomenclature', 'Toponyms', 'Terminology', 'Series' (case-insensitive).
// 'Main' is the whole TM_Main table (the Save to TM button's data),
// called "TM" in the File > Translation Memory > Export menu (renamed
// from "All Base", Antonis 25/11/2026). Writes every row, no filtering --
// except that TM_Main never writes the same pair (same series, source and
// translation, compared as in TMClassifyMainPairs) twice.
// RecordCount reports how many rows were written. Returns False for an
// unrecognized TableName or if writing the file fails.
function TMExportTableToXML(const DatabaseFilename : WideString;
  const TableName : WideString; const OutputFilename : WideString;
  out RecordCount : Integer) : Boolean;

// The same, for one series only (Antonis, 25/11/2026): the Export buttons
// of the Translation Memory, Nomenclature and Terminology windows. Empty
// SeriesName = every series, exactly as TMExportTableToXML. Ignored for
// Toponyms and Series, which have no series column.
function TMExportTableToXMLEx(const DatabaseFilename : WideString;
  const TableName : WideString; const SeriesName : WideString;
  const OutputFilename : WideString; out RecordCount : Integer) : Boolean;

// BaseName + '_' + SeriesName + date + .xml, with any character Windows
// does not allow in a file name replaced by '_' (Antonis, 25/11/2026).
function TMSuggestedSeriesExportFilename(const BaseName, SeriesName : WideString) : WideString;

// XML import, auto-detecting the target table from the file itself (the
// root element's Table attribute) -- File > Translation Memory > Import
// works this way with ExpectedTable = '' (v6 Proschedio Section 5,
// Option A, Antonis+Trias 15/9/2026), and is the ONLY caller now: the 3
// entry forms' own Import buttons (which used to pass their own table
// name as ExpectedTable) were removed the same day, since opening
// Nomenclature/Terminology requires an already-selected series, which
// someone importing an unfamiliar series can't provide yet. ExpectedTable
// is kept as a parameter (pass '' to accept whatever the file says) in
// case a table-specific caller is ever reintroduced -- when non-empty, a
// file for a different table is rejected outright rather than silently
// routed elsewhere ("μηδενίζουμε το λάθος import σε λάθος πίνακα").
// Missing series encountered along the way (Main/Nomenclature/
// Terminology entries) are added to TM_Series automatically -- entries
// from a series you haven't worked on yourself are common when importing
// someone else's file. Duplicates (same unique-constraint match as the
// manual Add functions) are silently skipped, not errors -- TM_Main has
// no such constraint; it follows its own duplicate rule instead (see
// TMImportFromXMLEx, 25/11/2026).
// ResultMessage carries either a ready-to-show summary (success) or the
// reason for failure (wrong/unrecognized table, malformed file).
function TMImportFromXML(const DatabaseFilename : WideString;
  const InputFilename : WideString; const ExpectedTable : WideString;
  out ImportedCount, SkippedCount : Integer;
  out ResultMessage : WideString) : Boolean;

// Import that also corrects (Antonis, 22/11/2026). The same as
// TMImportFromXML -- new entries are added, identical ones skipped --
// except for Nomenclature/Toponyms/Terminology entries that already exist
// but differ
// (translation, category, or only spaces/invisible characters): these are
// not touched, but returned in Conflicts for the caller to show. "Already
// exists" ignores invisible characters (zero-width spaces etc.), extra
// spaces and spaces just inside brackets, so a cleaned-up term is
// recognised as the same term instead of being added twice. Case still
// matters ('Met' and 'met' are different terms).
// TM_Main (Antonis, 25/11/2026) follows the duplicate rule -- see
// TTMMainPairStatus: pairs already in the memory are skipped, and when
// some sources exist with another translation, AskMainVariants is called
// once (nil = skip them). mvaCancel imports nothing from the file.
function TMImportFromXMLEx(const DatabaseFilename : WideString;
  const InputFilename : WideString; const ExpectedTable : WideString;
  out ImportedCount, SkippedCount : Integer;
  out ResultMessage : WideString;
  out Conflicts : TTMImportConflictArray;
  const AskMainVariants : TTMMainVariantsQuestion = nil) : Boolean;

// Writes the file's version of every conflict with Apply = True (Modify's
// own TMUpdate*Entry functions: CreatedDate and series are kept). Returns
// how many were updated; FailedCount = how many could not be (e.g. the
// file's term text now collides with another existing row).
function TMApplyImportConflicts(const DatabaseFilename : WideString;
  const Conflicts : TTMImportConflictArray; out FailedCount : Integer) : Integer;

// The Translation Memory window (Antonis, 25/11/2026) -- TM_Main browsing
// and editing, same pattern as the Nomenclature/Terminology functions.
// TMSearchMain: rows whose source OR translation contains SearchText, in
// every series. Empty SearchText returns nothing (the window never loads
// the whole memory at once). TMSearchMainBySeries: every row of a series.
function TMSearchMain(const DatabaseFilename : WideString;
  const SearchText : WideString) : TTMMainEntryArray;
function TMSearchMainBySeries(const DatabaseFilename : WideString;
  const SeriesName : WideString) : TTMMainEntryArray;

// Duplicate rule -- see TTMMainPairStatus. One status per pair, checked
// against the series' rows in TM_Main (ExcludeID: a row to leave out --
// the one being modified) AND against the pairs before it in the same
// call, so a project that repeats a subtitle doesn't save it twice either.
function TMClassifyMainPairs(const DatabaseFilename, SeriesName : WideString;
  const Sources, Translations : array of WideString;
  ExcludeID : Integer = -1) : TTMMainPairStatusArray;

// Modify (Antonis, 25/11/2026). CreatedDate is never touched (the Save to
// TM history is rebuilt from it). SourceTextLen follows the new source
// (Suggest Translation and the matching rely on it); IdealDuration is
// recalculated only when the translation changed. False if a field is
// empty or the update fails. The duplicate rule is checked by the caller.
function TMUpdateMainEntry(const DatabaseFilename : WideString; ID : Integer;
  const SourceText, TranslatedText, SeriesName : WideString) : Boolean;
function TMDeleteMainEntry(const DatabaseFilename : WideString; ID : Integer) : Boolean;

// Exposed separately because the UI/other units may want the raw
// similarity number without a full database search (e.g. future
// diagnostics). Returns 0..100.
function TMTextSimilarityPercent(const TextA, TextB : WideString) : Integer;

// RS=20 ideal duration, in milliseconds, for the given translated text.
// Same formula already used by the JS plugin's status bar hint
// (general_plugin.js: durLavie = 0.5 + len/20 seconds). Simple character
// count for now (no tag-stripping) -- can be refined later if needed.
function TMCalculateIdealDurationMs(const TranslatedText : WideString) : Integer;

implementation

uses
  System.Generics.Collections, System.DateUtils, Data.DB, DebugLogUnit;

//------------------------------------------------------------------------------
// Internal: open a fresh, private connection to the given .db file.
// Caller is responsible for freeing it (wrap in try/finally).
//------------------------------------------------------------------------------
function TMOpenConnection(const DatabaseFilename : WideString) : TFDConnection;
begin
  Result := TFDConnection.Create(nil);
  try
    Result.DriverName := 'SQLite';
    Result.Params.Values['Database'] := DatabaseFilename;
    // Reasonably safe SQLite defaults: WAL journal (better concurrent
    // read/write behaviour, still fully crash-safe -- see v5 proschedio
    // Section 4), FULL synchronous (don't cut corners on fsync).
    Result.Params.Values['LockingMode'] := 'Normal';
    Result.Params.Values['Synchronous'] := 'Full';
    Result.Params.Values['JournalMode'] := 'WAL';
    Result.Connected := True;
  except
    Result.Free;
    raise;
  end;
end;

//------------------------------------------------------------------------------
// Internal: Levenshtein edit distance between two strings.
// Standard dynamic-programming implementation, case-sensitive (matching is
// meant to compare actual dialogue text, casing is meaningful).
//------------------------------------------------------------------------------
function LevenshteinDistance(const S1, S2 : WideString) : Integer;
var
  Len1, Len2 : Integer;
  I, J, Cost : Integer;
  Prev, Curr, Temp : array of Integer;
begin
  Len1 := Length(S1);
  Len2 := Length(S2);

  if Len1 = 0 then
    Exit(Len2);
  if Len2 = 0 then
    Exit(Len1);

  SetLength(Prev, Len2 + 1);
  SetLength(Curr, Len2 + 1);

  for J := 0 to Len2 do
    Prev[J] := J;

  for I := 1 to Len1 do
  begin
    Curr[0] := I;
    for J := 1 to Len2 do
    begin
      if S1[I] = S2[J] then
        Cost := 0
      else
        Cost := 1;
      Curr[J] := MinIntValue([Prev[J] + 1, Curr[J - 1] + 1, Prev[J - 1] + Cost]);
    end;
    Temp := Prev;
    Prev := Curr;
    Curr := Temp;
  end;

  Result := Prev[Len2];
end;

//------------------------------------------------------------------------------

function TMTextSimilarityPercent(const TextA, TextB : WideString) : Integer;
var
  Distance, MaxLen : Integer;
begin
  MaxLen := Max(Length(TextA), Length(TextB));
  if MaxLen = 0 then
    Exit(100); // both empty -- trivially identical

  Distance := LevenshteinDistance(TextA, TextB);
  Result := Round((1 - (Distance / MaxLen)) * 100);
  if Result < 0 then
    Result := 0;
end;

//------------------------------------------------------------------------------

function TMCalculateIdealDurationMs(const TranslatedText : WideString) : Integer;
var
  DurationSeconds : Double;
begin
  DurationSeconds := 0.5 + (Length(TranslatedText) / 20);
  Result := Round(DurationSeconds * 1000);
end;

//------------------------------------------------------------------------------

procedure TMEnsureDatabase(const DatabaseFilename : WideString);
var
  Conn : TFDConnection;
  MetaQry : TFDQuery;
  MigrationQry : TFDQuery;
  SourceTextLenColumnExists : Boolean;
  DirName : WideString;
begin
  DirName := ExtractFilePath(DatabaseFilename);
  if (DirName <> '') and not TDirectory.Exists(DirName) then
    TDirectory.CreateDirectory(DirName);

  // TFDConnection with DriverID=SQLite creates the physical .db file
  // automatically on first connect if it doesn't exist yet -- no separate
  // "create file" step needed before this.
  Conn := TMOpenConnection(DatabaseFilename);
  try
    Conn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS TM_Metadata (' +
      '  SchemaVersion INTEGER NOT NULL,' +
      '  LastModified TEXT NOT NULL' +
      ')');

    Conn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS TM_Main (' +
      '  ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
      '  SourceText TEXT NOT NULL,' +
      '  TranslatedText TEXT NOT NULL,' +
      '  IdealDuration INTEGER,' +
      '  SeriesName TEXT NOT NULL DEFAULT ''Unknown'',' +
      '  CreatedDate TEXT NOT NULL,' +
      '  SourceTextLen INTEGER' +
      ')');

    // Migration: databases created before SourceTextLen existed need the
    // column added, plus a one-time backfill for rows saved before it did.
    // ALTER TABLE ADD COLUMN has no "IF NOT EXISTS" in SQLite, so we check
    // PRAGMA table_info first. This is a rare, one-off maintenance step --
    // not part of the search path -- so it's fine for it to compute
    // LENGTH() once here, unlike the search query itself.
    MigrationQry := TFDQuery.Create(nil);
    try
      MigrationQry.Connection := Conn;
      MigrationQry.SQL.Text := 'PRAGMA table_info(TM_Main)';
      MigrationQry.Open;
      SourceTextLenColumnExists := False;
      while not MigrationQry.Eof do
      begin
        if SameText(MigrationQry.FieldByName('name').AsString, 'SourceTextLen') then
        begin
          SourceTextLenColumnExists := True;
          Break;
        end;
        MigrationQry.Next;
      end;
      MigrationQry.Close;

      if not SourceTextLenColumnExists then
      begin
        Conn.ExecSQL('ALTER TABLE TM_Main ADD COLUMN SourceTextLen INTEGER');

        // Backfill existing rows -- routed through TFDQuery with
        // ParamCreate/MacroCreate off, same precaution as the index below,
        // since this also uses a nested function call.
        MigrationQry.SQL.Text := 'UPDATE TM_Main SET SourceTextLen = LENGTH(SourceText) WHERE SourceTextLen IS NULL';
        MigrationQry.ResourceOptions.ParamCreate := False;
        MigrationQry.ResourceOptions.MacroCreate := False;
        MigrationQry.ExecSQL;
      end;
    finally
      MigrationQry.Free;
    end;

    Conn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS TM_Nomenclature (' +
      '  ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
      '  SourceName TEXT NOT NULL,' +
      '  TranslatedName TEXT NOT NULL,' +
      '  SeriesName TEXT NOT NULL,' +
      '  CreatedDate TEXT NOT NULL,' +
      '  UNIQUE(SourceName, SeriesName)' +
      ')');

    Conn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS TM_Toponyms (' +
      '  ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
      '  SourceToponym TEXT NOT NULL UNIQUE,' +
      '  TranslatedToponym TEXT NOT NULL,' +
      '  CreatedDate TEXT NOT NULL' +
      ')');

    Conn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS TM_Terminology (' +
      '  ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
      '  SourceTerm TEXT NOT NULL,' +
      '  TranslatedTerm TEXT NOT NULL,' +
      '  Category TEXT,' +
      '  SeriesName TEXT NOT NULL,' +
      '  CreatedDate TEXT NOT NULL,' +
      '  UNIQUE(SourceTerm, SeriesName)' +
      ')');

    // VSS_TM_Proschedio v6 Section 2: central list of series names, used
    // to populate the main form's series dropdown. Just ID + SeriesName --
    // no CreatedDate needed here (SeriesName is already unique, unlike the
    // other tables where CreatedDate is a merge key for XML updates).
    Conn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS TM_Series (' +
      '  ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
      '  SeriesName TEXT NOT NULL UNIQUE' +
      ')');

    // Completion history (Antonis+Trias, 14/11/2026) -- see
    // TMAddCompletionRecord. New table only: existing databases get it on
    // their next start, nothing else changes.
    Conn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS TM_Completions (' +
      '  ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
      '  SeriesName TEXT NOT NULL,' +
      '  FileName TEXT NOT NULL,' +
      '  Kind TEXT NOT NULL,' +
      '  SavedCount INTEGER NOT NULL,' +
      '  TotalCount INTEGER NOT NULL,' +
      '  CreatedDate TEXT NOT NULL' +
      ')');

    // Plain column, plain index -- no nested function call anywhere, so no
    // more FireDAC SQL-scanner concerns. Also faster than the original
    // LENGTH(SourceText) approach: the length is computed once at save
    // time, not recomputed on every search.
    Conn.ExecSQL('CREATE INDEX IF NOT EXISTS idx_main_sourcetext_len ON TM_Main(SourceTextLen)');

    Conn.ExecSQL('CREATE INDEX IF NOT EXISTS idx_nomenclature_series ON TM_Nomenclature(SeriesName)');
    Conn.ExecSQL('CREATE INDEX IF NOT EXISTS idx_terminology_series ON TM_Terminology(SeriesName)');
    // Completion status (14/11/2026): reads one series' TM_Main rows.
    Conn.ExecSQL('CREATE INDEX IF NOT EXISTS idx_main_series ON TM_Main(SeriesName)');
    Conn.ExecSQL('CREATE INDEX IF NOT EXISTS idx_completions_file ON TM_Completions(FileName, SeriesName)');

    // Seed TM_Metadata with the current schema version, but only once --
    // if a row is already there (e.g. an existing database), leave it
    // alone rather than adding duplicates on every startup.
    if Conn.ExecSQLScalar('SELECT COUNT(*) FROM TM_Metadata') = 0 then
    begin
      MetaQry := TFDQuery.Create(nil);
      try
        MetaQry.Connection := Conn;
        MetaQry.SQL.Text := 'INSERT INTO TM_Metadata (SchemaVersion, LastModified) VALUES (:v, :d)';
        MetaQry.ParamByName('v').AsInteger := TM_SCHEMA_VERSION;
        MetaQry.ParamByName('d').AsWideString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
        MetaQry.ExecSQL;
      finally
        MetaQry.Free;
      end;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMSaveMainEntry(const DatabaseFilename : WideString;
  const SourceText, TranslatedText, SeriesName : WideString;
  IdealDurationMs : Integer) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  UseSeriesName : WideString;
  TrimmedSourceText : WideString;
begin
  Result := False;
  TMEnsureDatabase(DatabaseFilename);

  UseSeriesName := Trim(SeriesName);
  if UseSeriesName = '' then
    UseSeriesName := 'Unknown'; // see v1 proschedio Section 7.3

  TrimmedSourceText := Trim(SourceText);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text :=
        'INSERT INTO TM_Main (SourceText, TranslatedText, IdealDuration, SeriesName, CreatedDate, SourceTextLen) ' +
        'VALUES (:src, :trn, :dur, :ser, :dt, :len)';
      Qry.ParamByName('src').AsWideString := TrimmedSourceText;
      Qry.ParamByName('trn').AsWideString := Trim(TranslatedText);
      Qry.ParamByName('dur').AsInteger := IdealDurationMs;
      Qry.ParamByName('ser').AsWideString := UseSeriesName;
      Qry.ParamByName('dt').AsWideString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
      Qry.ParamByName('len').AsInteger := Length(TrimmedSourceText);
      Qry.ExecSQL;
      Result := True;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMFindMatches(const DatabaseFilename : WideString;
  const QueryText : WideString; MinSimilarityPercent : Integer = 75) : TTMMatchResultArray;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  QueryLen : Integer;
  Similarity : Integer;
  ResultCount : Integer;
  I, J : Integer;
  TempResult : TTMMatchResult;
begin
  SetLength(Result, 0);

  if Trim(QueryText) = '' then
    Exit;

  if not TFile.Exists(DatabaseFilename) then
    Exit; // nothing to search yet, not an error

  QueryLen := Length(Trim(QueryText));
  ResultCount := 0;

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // Coarse filter: only candidates within the length tolerance are
      // even considered for the (more expensive) Levenshtein pass below.
      // Compares against the precomputed SourceTextLen column -- no
      // LENGTH() call here, nothing computed at search time.
      Qry.SQL.Text :=
        'SELECT ID, SourceText, TranslatedText, IdealDuration, SeriesName ' +
        'FROM TM_Main ' +
        'WHERE SourceTextLen BETWEEN :MinLen AND :MaxLen';
      Qry.ParamByName('MinLen').AsInteger := Max(0, QueryLen - TM_LENGTH_FILTER_TOLERANCE);
      Qry.ParamByName('MaxLen').AsInteger := QueryLen + TM_LENGTH_FILTER_TOLERANCE;
      Qry.Open;

      // FIX (10/11/2026): don't size the array from Qry.RecordCount -- with
      // FireDAC's default on-demand fetching it only counts the rows fetched
      // so far (50 per batch), so a table with more than 50 rows wrote past
      // the end of the array and corrupted memory (Terminology crash, 51 rows).
      // The array now grows while reading and is trimmed afterwards.
      SetLength(Result, 0);

      while not Qry.Eof do
      begin
        if ResultCount >= Length(Result) then
          SetLength(Result, ResultCount + 64);
        Similarity := TMTextSimilarityPercent(QueryText, Qry.FieldByName('SourceText').AsWideString);
        if Similarity >= MinSimilarityPercent then
        begin
          Result[ResultCount].RecordID := Qry.FieldByName('ID').AsInteger;
          Result[ResultCount].SourceText := Qry.FieldByName('SourceText').AsWideString;
          Result[ResultCount].TranslatedText := Qry.FieldByName('TranslatedText').AsWideString;
          Result[ResultCount].SimilarityPercent := Similarity;
          Result[ResultCount].IdealDuration := Qry.FieldByName('IdealDuration').AsInteger;
          Result[ResultCount].SeriesName := Qry.FieldByName('SeriesName').AsWideString;
          Inc(ResultCount);
        end;
        Qry.Next;
      end;

      SetLength(Result, ResultCount);

      // Best match first (highest similarity). Simple insertion sort --
      // result sets here are expected to be small (dozens, not thousands).
      for I := 1 to High(Result) do
      begin
        TempResult := Result[I];
        J := I - 1;
        while (J >= 0) and (Result[J].SimilarityPercent < TempResult.SimilarityPercent) do
        begin
          Result[J + 1] := Result[J];
          Dec(J);
        end;
        Result[J + 1] := TempResult;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMGetAllSeries(const DatabaseFilename : WideString) : TArray<WideString>;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  I : Integer;
begin
  SetLength(Result, 0);
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text := 'SELECT SeriesName FROM TM_Series ORDER BY SeriesName';
      Qry.Open;
      // FIX (10/11/2026): don't size the array from Qry.RecordCount -- with
      // FireDAC's default on-demand fetching it only counts the rows fetched
      // so far (50 per batch), so a table with more than 50 rows wrote past
      // the end of the array and corrupted memory (Terminology crash, 51 rows).
      // The array now grows while reading and is trimmed afterwards.
      SetLength(Result, 0);
      I := 0;
      while not Qry.Eof do
      begin
        if I >= Length(Result) then
          SetLength(Result, I + 64);
        Result[I] := Qry.FieldByName('SeriesName').AsWideString;
        Inc(I);
        Qry.Next;
      end;
      SetLength(Result, I); // trim to the rows actually read
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMAddSeries(const DatabaseFilename : WideString; const SeriesName : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  TrimmedName : WideString;
begin
  Result := False;
  TrimmedName := Trim(SeriesName);
  if TrimmedName = '' then
    Exit;

  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // INSERT OR IGNORE: silently does nothing if SeriesName already
      // exists (UNIQUE constraint), instead of raising -- re-adding an
      // existing series is not an error case here.
      Qry.SQL.Text := 'INSERT OR IGNORE INTO TM_Series (SeriesName) VALUES (:name)';
      Qry.ParamByName('name').AsWideString := TrimmedName;
      Qry.ExecSQL;
      Result := True;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMSearchNomenclature(const DatabaseFilename : WideString;
  const SearchText : WideString; MaxResults : Integer = 0) : TTMNomenclatureArray;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  I : Integer;
  TrimmedSearch : WideString;
begin
  SetLength(Result, 0);
  TMEnsureDatabase(DatabaseFilename);

  TrimmedSearch := Trim(SearchText);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      if TrimmedSearch = '' then
      begin
        Qry.SQL.Text :=
          'SELECT ID, SourceName, TranslatedName, SeriesName FROM TM_Nomenclature ' +
          'ORDER BY SourceName LIMIT :MaxResults';
        // MaxResults <= 0 = no limit (Antonis+Trias, 12/11/2026); SQLite
        // treats a negative LIMIT as "no upper bound".
        if MaxResults > 0 then
          Qry.ParamByName('MaxResults').AsInteger := MaxResults
        else
          Qry.ParamByName('MaxResults').AsInteger := -1;
      end
      else
      begin
        Qry.SQL.Text :=
          'SELECT ID, SourceName, TranslatedName, SeriesName FROM TM_Nomenclature ' +
          'WHERE SourceName LIKE :Search ' +
          'ORDER BY SourceName LIMIT :MaxResults';
        Qry.ParamByName('Search').AsWideString := '%' + TrimmedSearch + '%';
        // MaxResults <= 0 = no limit (Antonis+Trias, 12/11/2026); SQLite
        // treats a negative LIMIT as "no upper bound".
        if MaxResults > 0 then
          Qry.ParamByName('MaxResults').AsInteger := MaxResults
        else
          Qry.ParamByName('MaxResults').AsInteger := -1;
      end;
      Qry.Open;

      // FIX (10/11/2026): don't size the array from Qry.RecordCount -- with
      // FireDAC's default on-demand fetching it only counts the rows fetched
      // so far (50 per batch), so a table with more than 50 rows wrote past
      // the end of the array and corrupted memory (Terminology crash, 51 rows).
      // The array now grows while reading and is trimmed afterwards.
      SetLength(Result, 0);
      I := 0;
      while not Qry.Eof do
      begin
        if I >= Length(Result) then
          SetLength(Result, I + 64);
        Result[I].ID := Qry.FieldByName('ID').AsInteger;
        Result[I].SourceName := Qry.FieldByName('SourceName').AsWideString;
        Result[I].TranslatedName := Qry.FieldByName('TranslatedName').AsWideString;
        Result[I].SeriesName := Qry.FieldByName('SeriesName').AsWideString;
        Inc(I);
        Qry.Next;
      end;
      SetLength(Result, I); // trim to the rows actually read
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMAddNomenclatureEntry(const DatabaseFilename : WideString;
  const SourceName, TranslatedName, SeriesName : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  TrimmedSource, TrimmedTranslated, TrimmedSeries : WideString;
begin
  Result := False;
  TrimmedSource := Trim(SourceName);
  TrimmedTranslated := Trim(TranslatedName);
  TrimmedSeries := Trim(SeriesName);
  if (TrimmedSource = '') or (TrimmedTranslated = '') or (TrimmedSeries = '') then
    Exit;

  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // Deliberately NOT "OR IGNORE" here (unlike TMAddSeries): a
      // duplicate SourceName+SeriesName should be reported back as a
      // real failure to the caller, not silently swallowed, since the
      // caller (the Nomenclature form) needs to tell the user about it.
      Qry.SQL.Text :=
        'INSERT INTO TM_Nomenclature (SourceName, TranslatedName, SeriesName, CreatedDate) ' +
        'VALUES (:src, :trn, :ser, :dt)';
      Qry.ParamByName('src').AsWideString := TrimmedSource;
      Qry.ParamByName('trn').AsWideString := TrimmedTranslated;
      Qry.ParamByName('ser').AsWideString := TrimmedSeries;
      Qry.ParamByName('dt').AsWideString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
      try
        Qry.ExecSQL;
        Result := True;
      except
        // A duplicate SourceName+SeriesName raises here (UNIQUE constraint)
        // -- caught and reported back as Result := False, per this
        // function's own documented contract above, instead of propagating
        // and aborting whoever's calling in a loop (TMImportFromXML in
        // particular: one duplicate must not stop the rest of the file
        // from being imported). Antonis+Trias, 15/9/2026.
        Result := False;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMNomenclatureExists(const DatabaseFilename : WideString;
  const SourceName : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
begin
  Result := False;
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text := 'SELECT COUNT(*) AS Cnt FROM TM_Nomenclature WHERE SourceName = :src';
      Qry.ParamByName('src').AsWideString := Trim(SourceName);
      Qry.Open;
      Result := Qry.FieldByName('Cnt').AsInteger > 0;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMSearchTerminology(const DatabaseFilename : WideString;
  const SearchText : WideString; MaxResults : Integer = 0) : TTMTerminologyArray;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  I : Integer;
  TrimmedSearch : WideString;
begin
  SetLength(Result, 0);
  TMEnsureDatabase(DatabaseFilename);

  TrimmedSearch := Trim(SearchText);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      if TrimmedSearch = '' then
      begin
        Qry.SQL.Text :=
          'SELECT ID, SourceTerm, TranslatedTerm, Category, SeriesName FROM TM_Terminology ' +
          'ORDER BY SourceTerm LIMIT :MaxResults';
        // MaxResults <= 0 = no limit (Antonis+Trias, 12/11/2026); SQLite
        // treats a negative LIMIT as "no upper bound".
        if MaxResults > 0 then
          Qry.ParamByName('MaxResults').AsInteger := MaxResults
        else
          Qry.ParamByName('MaxResults').AsInteger := -1;
      end
      else
      begin
        Qry.SQL.Text :=
          'SELECT ID, SourceTerm, TranslatedTerm, Category, SeriesName FROM TM_Terminology ' +
          'WHERE SourceTerm LIKE :Search ' +
          'ORDER BY SourceTerm LIMIT :MaxResults';
        Qry.ParamByName('Search').AsWideString := '%' + TrimmedSearch + '%';
        // MaxResults <= 0 = no limit (Antonis+Trias, 12/11/2026); SQLite
        // treats a negative LIMIT as "no upper bound".
        if MaxResults > 0 then
          Qry.ParamByName('MaxResults').AsInteger := MaxResults
        else
          Qry.ParamByName('MaxResults').AsInteger := -1;
      end;
      Qry.Open;

      // FIX (10/11/2026): don't size the array from Qry.RecordCount -- with
      // FireDAC's default on-demand fetching it only counts the rows fetched
      // so far (50 per batch), so a table with more than 50 rows wrote past
      // the end of the array and corrupted memory (Terminology crash, 51 rows).
      // The array now grows while reading and is trimmed afterwards.
      SetLength(Result, 0);
      I := 0;
      while not Qry.Eof do
      begin
        if I >= Length(Result) then
          SetLength(Result, I + 64);
        Result[I].ID := Qry.FieldByName('ID').AsInteger;
        Result[I].SourceTerm := Qry.FieldByName('SourceTerm').AsWideString;
        Result[I].TranslatedTerm := Qry.FieldByName('TranslatedTerm').AsWideString;
        // Category is nullable -- AsWideString on a NULL field already
        // returns '', no separate IsNull check needed here.
        Result[I].Category := Qry.FieldByName('Category').AsWideString;
        Result[I].SeriesName := Qry.FieldByName('SeriesName').AsWideString;
        Inc(I);
        Qry.Next;
      end;
      SetLength(Result, I); // trim to the rows actually read
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMAddTerminologyEntry(const DatabaseFilename : WideString;
  const SourceTerm, TranslatedTerm, Category, SeriesName : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  TrimmedSource, TrimmedTranslated, TrimmedCategory, TrimmedSeries : WideString;
begin
  Result := False;
  TrimmedSource := Trim(SourceTerm);
  TrimmedTranslated := Trim(TranslatedTerm);
  TrimmedCategory := Trim(Category); // optional -- may end up empty, that's fine
  TrimmedSeries := Trim(SeriesName);
  if (TrimmedSource = '') or (TrimmedTranslated = '') or (TrimmedSeries = '') then
    Exit;

  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // Same reasoning as TMAddNomenclatureEntry: not "OR IGNORE", a
      // duplicate SourceTerm+SeriesName must be reported back as a real
      // failure so the form can tell the user.
      Qry.SQL.Text :=
        'INSERT INTO TM_Terminology (SourceTerm, TranslatedTerm, Category, SeriesName, CreatedDate) ' +
        'VALUES (:src, :trn, :cat, :ser, :dt)';
      Qry.ParamByName('src').AsWideString := TrimmedSource;
      Qry.ParamByName('trn').AsWideString := TrimmedTranslated;
      if TrimmedCategory = '' then
        // Stored as NULL, not an empty string. FIX: the type must be set,
        // else FireDAC refuses a cleared parameter ("data type is unknown")
        // and every term without a category failed to save.
        begin
          Qry.ParamByName('cat').DataType := ftWideString;
          Qry.ParamByName('cat').Clear;
        end
      else
        Qry.ParamByName('cat').AsWideString := TrimmedCategory;
      Qry.ParamByName('ser').AsWideString := TrimmedSeries;
      Qry.ParamByName('dt').AsWideString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
      try
        Qry.ExecSQL;
        Result := True;
      except
        // Same as TMAddNomenclatureEntry: a duplicate SourceTerm+SeriesName
        // must come back as Result := False, not an uncaught exception.
        // The reason goes to the debug log (Preferences > General).
        on E : Exception do
        begin
          DiagLog('TMAddTerminologyEntry: ' + E.Message);
          Result := False;
        end;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMTerminologyExists(const DatabaseFilename : WideString;
  const SourceTerm : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
begin
  Result := False;
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text := 'SELECT COUNT(*) AS Cnt FROM TM_Terminology WHERE SourceTerm = :src';
      Qry.ParamByName('src').AsWideString := Trim(SourceTerm);
      Qry.Open;
      Result := Qry.FieldByName('Cnt').AsInteger > 0;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMSearchToponyms(const DatabaseFilename : WideString;
  const SearchText : WideString; MaxResults : Integer = 0) : TTMToponymArray;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  I : Integer;
  TrimmedSearch : WideString;
begin
  SetLength(Result, 0);
  TMEnsureDatabase(DatabaseFilename);

  TrimmedSearch := Trim(SearchText);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      if TrimmedSearch = '' then
      begin
        Qry.SQL.Text :=
          'SELECT ID, SourceToponym, TranslatedToponym FROM TM_Toponyms ' +
          'ORDER BY SourceToponym LIMIT :MaxResults';
        // MaxResults <= 0 = no limit (Antonis+Trias, 12/11/2026); SQLite
        // treats a negative LIMIT as "no upper bound".
        if MaxResults > 0 then
          Qry.ParamByName('MaxResults').AsInteger := MaxResults
        else
          Qry.ParamByName('MaxResults').AsInteger := -1;
      end
      else
      begin
        Qry.SQL.Text :=
          'SELECT ID, SourceToponym, TranslatedToponym FROM TM_Toponyms ' +
          'WHERE SourceToponym LIKE :Search ' +
          'ORDER BY SourceToponym LIMIT :MaxResults';
        Qry.ParamByName('Search').AsWideString := '%' + TrimmedSearch + '%';
        // MaxResults <= 0 = no limit (Antonis+Trias, 12/11/2026); SQLite
        // treats a negative LIMIT as "no upper bound".
        if MaxResults > 0 then
          Qry.ParamByName('MaxResults').AsInteger := MaxResults
        else
          Qry.ParamByName('MaxResults').AsInteger := -1;
      end;
      Qry.Open;

      // FIX (10/11/2026): don't size the array from Qry.RecordCount -- with
      // FireDAC's default on-demand fetching it only counts the rows fetched
      // so far (50 per batch), so a table with more than 50 rows wrote past
      // the end of the array and corrupted memory (Terminology crash, 51 rows).
      // The array now grows while reading and is trimmed afterwards.
      SetLength(Result, 0);
      I := 0;
      while not Qry.Eof do
      begin
        if I >= Length(Result) then
          SetLength(Result, I + 64);
        Result[I].ID := Qry.FieldByName('ID').AsInteger;
        Result[I].SourceToponym := Qry.FieldByName('SourceToponym').AsWideString;
        Result[I].TranslatedToponym := Qry.FieldByName('TranslatedToponym').AsWideString;
        Inc(I);
        Qry.Next;
      end;
      SetLength(Result, I); // trim to the rows actually read
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMAddToponymEntry(const DatabaseFilename : WideString;
  const SourceToponym, TranslatedToponym : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  TrimmedSource, TrimmedTranslated : WideString;
begin
  Result := False;
  TrimmedSource := Trim(SourceToponym);
  TrimmedTranslated := Trim(TranslatedToponym);
  if (TrimmedSource = '') or (TrimmedTranslated = '') then
    Exit;

  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // Not "OR IGNORE" -- same reasoning as Nomenclature/Terminology: a
      // duplicate SourceToponym must come back as a real failure.
      Qry.SQL.Text :=
        'INSERT INTO TM_Toponyms (SourceToponym, TranslatedToponym, CreatedDate) ' +
        'VALUES (:src, :trn, :dt)';
      Qry.ParamByName('src').AsWideString := TrimmedSource;
      Qry.ParamByName('trn').AsWideString := TrimmedTranslated;
      Qry.ParamByName('dt').AsWideString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
      try
        Qry.ExecSQL;
        Result := True;
      except
        // Same as TMAddNomenclatureEntry/TMAddTerminologyEntry: a
        // duplicate SourceToponym comes back as Result := False.
        Result := False;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMToponymExists(const DatabaseFilename : WideString;
  const SourceToponym : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
begin
  Result := False;
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text := 'SELECT COUNT(*) AS Cnt FROM TM_Toponyms WHERE SourceToponym = :src';
      Qry.ParamByName('src').AsWideString := Trim(SourceToponym);
      Qry.Open;
      Result := Qry.FieldByName('Cnt').AsInteger > 0;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMGetDistinctCategories(const DatabaseFilename : WideString) : TArray<WideString>;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  I : Integer;
begin
  SetLength(Result, 0);
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // Category is nullable and can be '' (see TMAddTerminologyEntry) --
      // both are excluded here, an empty dropdown entry isn't useful.
      Qry.SQL.Text :=
        'SELECT DISTINCT Category FROM TM_Terminology ' +
        'WHERE Category IS NOT NULL AND Category <> '''' ' +
        'ORDER BY Category';
      Qry.Open;
      // FIX (10/11/2026): don't size the array from Qry.RecordCount -- with
      // FireDAC's default on-demand fetching it only counts the rows fetched
      // so far (50 per batch), so a table with more than 50 rows wrote past
      // the end of the array and corrupted memory (Terminology crash, 51 rows).
      // The array now grows while reading and is trimmed afterwards.
      SetLength(Result, 0);
      I := 0;
      while not Qry.Eof do
      begin
        if I >= Length(Result) then
          SetLength(Result, I + 64);
        Result[I] := Qry.FieldByName('Category').AsWideString;
        Inc(I);
        Qry.Next;
      end;
      SetLength(Result, I); // trim to the rows actually read
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------
// Filters (Antonis+Trias, 12/11/2026) -- see interface comment. Same
// open/read/close pattern as the searches above, and the same grow-while-
// reading array handling (never sized from Qry.RecordCount, see the
// 10/11/2026 fix note in TMSearchTerminology).
//------------------------------------------------------------------------------

// Internal: one exact-match filter on TM_Nomenclature.
function NomenclatureByExactValue(const DatabaseFilename, ColumnSQL,
  Value : WideString) : TTMNomenclatureArray;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  I : Integer;
begin
  SetLength(Result, 0);
  TMEnsureDatabase(DatabaseFilename);
  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // ColumnSQL is always a fixed column name chosen by our own callers
      // below, never user text -- the value itself goes in as a parameter.
      Qry.SQL.Text :=
        'SELECT ID, SourceName, TranslatedName, SeriesName FROM TM_Nomenclature ' +
        'WHERE ' + ColumnSQL + ' = :Value ORDER BY SourceName';
      Qry.ParamByName('Value').AsWideString := Value;
      Qry.Open;
      I := 0;
      while not Qry.Eof do
      begin
        if I >= Length(Result) then
          SetLength(Result, I + 64);
        Result[I].ID := Qry.FieldByName('ID').AsInteger;
        Result[I].SourceName := Qry.FieldByName('SourceName').AsWideString;
        Result[I].TranslatedName := Qry.FieldByName('TranslatedName').AsWideString;
        Result[I].SeriesName := Qry.FieldByName('SeriesName').AsWideString;
        Inc(I);
        Qry.Next;
      end;
      SetLength(Result, I);
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

// Internal: one exact-match filter on TM_Terminology.
function TerminologyByExactValue(const DatabaseFilename, ColumnSQL,
  Value : WideString) : TTMTerminologyArray;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  I : Integer;
begin
  SetLength(Result, 0);
  TMEnsureDatabase(DatabaseFilename);
  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // ColumnSQL: fixed column name from our own callers, see above.
      Qry.SQL.Text :=
        'SELECT ID, SourceTerm, TranslatedTerm, Category, SeriesName FROM TM_Terminology ' +
        'WHERE ' + ColumnSQL + ' = :Value ORDER BY SourceTerm';
      Qry.ParamByName('Value').AsWideString := Value;
      Qry.Open;
      I := 0;
      while not Qry.Eof do
      begin
        if I >= Length(Result) then
          SetLength(Result, I + 64);
        Result[I].ID := Qry.FieldByName('ID').AsInteger;
        Result[I].SourceTerm := Qry.FieldByName('SourceTerm').AsWideString;
        Result[I].TranslatedTerm := Qry.FieldByName('TranslatedTerm').AsWideString;
        Result[I].Category := Qry.FieldByName('Category').AsWideString;
        Result[I].SeriesName := Qry.FieldByName('SeriesName').AsWideString;
        Inc(I);
        Qry.Next;
      end;
      SetLength(Result, I);
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

// Internal: distinct, non-empty SeriesName values actually used in one
// table, alphabetically.
function DistinctSeriesNamesIn(const DatabaseFilename, TableSQL : WideString) : TArray<WideString>;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  I : Integer;
begin
  SetLength(Result, 0);
  TMEnsureDatabase(DatabaseFilename);
  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // TableSQL: fixed table name from our own callers.
      Qry.SQL.Text :=
        'SELECT DISTINCT SeriesName FROM ' + TableSQL + ' ' +
        'WHERE SeriesName IS NOT NULL AND SeriesName <> '''' ' +
        'ORDER BY SeriesName';
      Qry.Open;
      I := 0;
      while not Qry.Eof do
      begin
        if I >= Length(Result) then
          SetLength(Result, I + 64);
        Result[I] := Qry.FieldByName('SeriesName').AsWideString;
        Inc(I);
        Qry.Next;
      end;
      SetLength(Result, I);
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

function TMSearchNomenclatureBySeries(const DatabaseFilename : WideString;
  const SeriesName : WideString) : TTMNomenclatureArray;
begin
  Result := NomenclatureByExactValue(DatabaseFilename, 'SeriesName', SeriesName);
end;

function TMSearchTerminologyBySeries(const DatabaseFilename : WideString;
  const SeriesName : WideString) : TTMTerminologyArray;
begin
  Result := TerminologyByExactValue(DatabaseFilename, 'SeriesName', SeriesName);
end;

function TMSearchTerminologyByCategory(const DatabaseFilename : WideString;
  const Category : WideString) : TTMTerminologyArray;
begin
  Result := TerminologyByExactValue(DatabaseFilename, 'Category', Category);
end;

function TMGetNomenclatureSeriesNames(const DatabaseFilename : WideString) : TArray<WideString>;
begin
  Result := DistinctSeriesNamesIn(DatabaseFilename, 'TM_Nomenclature');
end;

function TMGetTerminologySeriesNames(const DatabaseFilename : WideString) : TArray<WideString>;
begin
  Result := DistinctSeriesNamesIn(DatabaseFilename, 'TM_Terminology');
end;

//------------------------------------------------------------------------------
// "Suggest Translation" (Antonis+Trias, 12/11/2026) -- see interface comment.
//------------------------------------------------------------------------------

// Internal: lower-case, every run of spaces/tabs/line breaks becomes one
// space, outer spaces trimmed. Used to compare TM_Main sentences.
function NormalizeForExactMatch(const S : WideString) : WideString;
var
  I : Integer;
  InSpace : Boolean;
  C : WideChar;
begin
  Result := '';
  InSpace := False;
  for I := 1 to Length(S) do
  begin
    C := S[I];
    if C <= ' ' then
    begin
      if not InSpace then
        Result := Result + ' ';
      InSpace := True;
    end
    else
    begin
      Result := Result + C;
      InSpace := False;
    end;
  end;
  Result := AnsiLowerCase(Trim(Result));
end;

function TMFindExactSuggestions(const DatabaseFilename : WideString;
  const RawText, CoreText : WideString) : TTMSuggestionArray;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  N : Integer;
  RawNorm : WideString;

  procedure AddOne(Kind : TTMSuggestionKind; const Source, Translated,
    Category, SeriesName : WideString);
  begin
    if N >= Length(Result) then
      SetLength(Result, N + 16);
    Result[N].Kind := Kind;
    Result[N].TranslatedText := Translated;
    Result[N].Category := Category;
    Result[N].SeriesName := SeriesName;
    // Matched the full trimmed selection, or only its core?
    Result[N].MatchedCore := not AnsiSameText(Source, RawText);
    Inc(N);
  end;

  // Runs one exact, case-insensitive lookup on a term table. TableSQL and
  // the column names are fixed by the calls below, never user text.
  procedure LookupTerms(Kind : TTMSuggestionKind; const TableSQL, SourceCol,
    TranslatedCol, CategoryCol, SeriesCol : WideString);
  var
    Category, SeriesName : WideString;
  begin
    Qry.Close;
    Qry.SQL.Text :=
      'SELECT * FROM ' + TableSQL + ' WHERE ' +
      SourceCol + ' = :Raw COLLATE NOCASE OR ' + SourceCol + ' = :Core COLLATE NOCASE';
    Qry.ParamByName('Raw').AsWideString := RawText;
    Qry.ParamByName('Core').AsWideString := CoreText;
    Qry.Open;
    while not Qry.Eof do
    begin
      if CategoryCol <> '' then
        Category := Qry.FieldByName(CategoryCol).AsWideString
      else
        Category := '';
      if SeriesCol <> '' then
        SeriesName := Qry.FieldByName(SeriesCol).AsWideString
      else
        SeriesName := '';
      AddOne(Kind, Qry.FieldByName(SourceCol).AsWideString,
        Qry.FieldByName(TranslatedCol).AsWideString, Category, SeriesName);
      Qry.Next;
    end;
  end;

begin
  SetLength(Result, 0);
  N := 0;
  if Trim(RawText) = '' then
    Exit;
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;

      LookupTerms(tskTerminology, 'TM_Terminology', 'SourceTerm', 'TranslatedTerm',
        'Category', 'SeriesName');
      LookupTerms(tskNomenclature, 'TM_Nomenclature', 'SourceName', 'TranslatedName',
        '', 'SeriesName');
      LookupTerms(tskToponym, 'TM_Toponyms', 'SourceToponym', 'TranslatedToponym',
        '', '');

      // TM_Main: whole sentences. Coarse filter on the precomputed length
      // (indexed), then the exact normalized comparison in Delphi. The
      // +/-10 window covers line-break (CR vs CRLF) and spacing differences.
      RawNorm := NormalizeForExactMatch(RawText);
      Qry.Close;
      Qry.SQL.Text :=
        'SELECT SourceText, TranslatedText, SeriesName FROM TM_Main ' +
        'WHERE SourceTextLen BETWEEN :MinLen AND :MaxLen';
      Qry.ParamByName('MinLen').AsInteger := Max(0, Length(RawText) - 10);
      Qry.ParamByName('MaxLen').AsInteger := Length(RawText) + 10;
      Qry.Open;
      while not Qry.Eof do
      begin
        if NormalizeForExactMatch(Qry.FieldByName('SourceText').AsWideString) = RawNorm then
        begin
          if N >= Length(Result) then
            SetLength(Result, N + 16);
          Result[N].Kind := tskMain;
          Result[N].TranslatedText := Qry.FieldByName('TranslatedText').AsWideString;
          Result[N].Category := '';
          Result[N].SeriesName := Qry.FieldByName('SeriesName').AsWideString;
          Result[N].MatchedCore := False;
          Inc(N);
        end;
        Qry.Next;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
  SetLength(Result, N);
end;

//------------------------------------------------------------------------------
// Completion history and status (Antonis+Trias, 14/11/2026) -- see
// interface comments.
//------------------------------------------------------------------------------

function TMAddCompletionRecord(const DatabaseFilename : WideString;
  const SeriesName, FileName, Kind : WideString;
  SavedCount, TotalCount : Integer) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  UseSeriesName : WideString;
begin
  Result := False;
  TMEnsureDatabase(DatabaseFilename);
  UseSeriesName := Trim(SeriesName);
  if UseSeriesName = '' then
    UseSeriesName := 'Unknown'; // same fallback as TMSaveMainEntry

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text :=
        'INSERT INTO TM_Completions (SeriesName, FileName, Kind, SavedCount, TotalCount, CreatedDate) ' +
        'VALUES (:ser, :fil, :knd, :sav, :tot, :dt)';
      Qry.ParamByName('ser').AsWideString := UseSeriesName;
      Qry.ParamByName('fil').AsWideString := Trim(FileName);
      Qry.ParamByName('knd').AsWideString := Kind;
      Qry.ParamByName('sav').AsInteger := SavedCount;
      Qry.ParamByName('tot').AsInteger := TotalCount;
      Qry.ParamByName('dt').AsWideString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
      try
        Qry.ExecSQL;
        Result := True;
      except
        Result := False; // history only -- never stop the caller
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

function TMGetLastCompletion(const DatabaseFilename : WideString;
  const SeriesName, FileName : WideString; out Rec : TTMCompletionRecord) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
begin
  Result := False;
  Rec := Default(TTMCompletionRecord);
  if (Trim(SeriesName) = '') or (Trim(FileName) = '') then
    Exit;
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text :=
        'SELECT SeriesName, FileName, Kind, SavedCount, TotalCount, CreatedDate ' +
        'FROM TM_Completions WHERE FileName = :fil AND SeriesName = :ser ' +
        'AND Kind = ''Completion'' ORDER BY ID DESC LIMIT 1';
      Qry.ParamByName('fil').AsWideString := Trim(FileName);
      Qry.ParamByName('ser').AsWideString := Trim(SeriesName);
      Qry.Open;
      if not Qry.Eof then
      begin
        Rec.SeriesName := Qry.FieldByName('SeriesName').AsWideString;
        Rec.FileName := Qry.FieldByName('FileName').AsWideString;
        Rec.Kind := Qry.FieldByName('Kind').AsWideString;
        Rec.SavedCount := Qry.FieldByName('SavedCount').AsInteger;
        Rec.TotalCount := Qry.FieldByName('TotalCount').AsInteger;
        Rec.CreatedDate := Qry.FieldByName('CreatedDate').AsWideString;
        Result := True;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

function TMPairsInMain(const DatabaseFilename, SeriesName : WideString;
  const Sources, Translations : array of WideString) : TArray<Boolean>;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  Keys : TDictionary<string, Boolean>;
  I : Integer;
begin
  SetLength(Result, Length(Sources));
  for I := 0 to High(Result) do
    Result[I] := False;
  if (Trim(SeriesName) = '') or (Length(Sources) = 0) then
    Exit;
  TMEnsureDatabase(DatabaseFilename);

  // #1 cannot appear in subtitle text: it keeps source and translation apart.
  Keys := TDictionary<string, Boolean>.Create;
  try
    Conn := TMOpenConnection(DatabaseFilename);
    try
      Qry := TFDQuery.Create(nil);
      try
        Qry.Connection := Conn;
        Qry.SQL.Text :=
          'SELECT SourceText, TranslatedText FROM TM_Main WHERE SeriesName = :ser';
        Qry.ParamByName('ser').AsWideString := Trim(SeriesName);
        Qry.Open;
        while not Qry.Eof do
        begin
          Keys.AddOrSetValue(
            NormalizeForExactMatch(Qry.FieldByName('SourceText').AsWideString) + #1 +
            NormalizeForExactMatch(Qry.FieldByName('TranslatedText').AsWideString), True);
          Qry.Next;
        end;
      finally
        Qry.Free;
      end;
    finally
      Conn.Connected := False;
      Conn.Free;
    end;

    for I := 0 to High(Sources) do
      if I <= High(Translations) then
        Result[I] := Keys.ContainsKey(NormalizeForExactMatch(Sources[I]) + #1 +
          NormalizeForExactMatch(Translations[I]));
  finally
    Keys.Free;
  end;
end;

function TMFormatDisplayDate(const DbDate : WideString) : WideString;
begin
  if Length(DbDate) >= 16 then
    Result := Copy(DbDate, 9, 2) + '/' + Copy(DbDate, 6, 2) + '/' +
      Copy(DbDate, 1, 4) + ' ' + Copy(DbDate, 12, 5)
  else
    Result := DbDate;
end;

// Internal: 'yyyy-mm-dd hh:nn:ss' -> TDateTime, 0 if it cannot be read.
// Done by hand, not StrToDateTime: independent of Windows' date settings.
function TMParseDbDate(const DbDate : WideString) : TDateTime;
var Y, Mo, D, H, Mi, S : Integer;
begin
  Result := 0;
  if Length(DbDate) < 19 then
    Exit;
  Y := StrToIntDef(Copy(DbDate, 1, 4), 0);
  Mo := StrToIntDef(Copy(DbDate, 6, 2), 0);
  D := StrToIntDef(Copy(DbDate, 9, 2), 0);
  H := StrToIntDef(Copy(DbDate, 12, 2), -1);
  Mi := StrToIntDef(Copy(DbDate, 15, 2), -1);
  S := StrToIntDef(Copy(DbDate, 18, 2), -1);
  if not TryEncodeDateTime(Y, Mo, D, H, Mi, S, 0, Result) then
    Result := 0;
end;

function TMGetMainSeriesNames(const DatabaseFilename : WideString) : TArray<WideString>;
begin
  Result := DistinctSeriesNamesIn(DatabaseFilename, 'TM_Main');
end;

function TMGetCompletionHistory(const DatabaseFilename : WideString;
  const SeriesName : WideString) : TTMHistoryArray;
type
  TGroup = record
    StartDate : WideString;
    StartTime, EndTime : TDateTime;
    Count : Integer;
    FileName, Kind : WideString;
    Matched : Boolean;
  end;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  Groups : array of TGroup;
  N, I, J, Best : Integer;
  RowDate : WideString;
  RowTime, RecTime : TDateTime;
  BestDiff, Diff : Double;
  Gap : Double;
begin
  SetLength(Result, 0);
  if Trim(SeriesName) = '' then
    Exit;
  TMEnsureDatabase(DatabaseFilename);
  Gap := TM_HISTORY_GAP_SECONDS / SecsPerDay;
  N := 0;

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;

      // 1. Group the series' TM_Main rows by time (oldest first).
      Qry.SQL.Text :=
        'SELECT CreatedDate FROM TM_Main WHERE SeriesName = :ser ' +
        'ORDER BY CreatedDate, ID';
      Qry.ParamByName('ser').AsWideString := Trim(SeriesName);
      Qry.Open;
      while not Qry.Eof do
      begin
        RowDate := Qry.FieldByName('CreatedDate').AsWideString;
        RowTime := TMParseDbDate(RowDate);
        if (N > 0) and (RowTime >= Groups[N - 1].StartTime) and
           (RowTime - Groups[N - 1].EndTime <= Gap) then
        begin
          Inc(Groups[N - 1].Count);
          if RowTime > Groups[N - 1].EndTime then
            Groups[N - 1].EndTime := RowTime;
        end
        else
        begin
          if N >= Length(Groups) then
            SetLength(Groups, N + 64);
          Groups[N].StartDate := RowDate;
          Groups[N].StartTime := RowTime;
          Groups[N].EndTime := RowTime;
          Groups[N].Count := 1;
          Groups[N].FileName := '';
          Groups[N].Kind := '';
          Groups[N].Matched := False;
          Inc(N);
        end;
        Qry.Next;
      end;
      Qry.Close;

      // 2. Name the groups from TM_Completions: a history row is written
      // right after its group's last row, so match it to the nearest group
      // that ended at most TM_HISTORY_GAP_SECONDS before it.
      Qry.SQL.Text :=
        'SELECT FileName, Kind, CreatedDate FROM TM_Completions ' +
        'WHERE SeriesName = :ser ORDER BY ID';
      Qry.ParamByName('ser').AsWideString := Trim(SeriesName);
      Qry.Open;
      while not Qry.Eof do
      begin
        RecTime := TMParseDbDate(Qry.FieldByName('CreatedDate').AsWideString);
        Best := -1;
        BestDiff := 0;
        for J := 0 to N - 1 do
          if not Groups[J].Matched then
          begin
            Diff := RecTime - Groups[J].EndTime;
            if (Diff >= -1 / SecsPerDay) and (Diff <= Gap) and
               ((Best < 0) or (Diff < BestDiff)) then
            begin
              Best := J;
              BestDiff := Diff;
            end;
          end;
        if Best >= 0 then
        begin
          Groups[Best].FileName := Qry.FieldByName('FileName').AsWideString;
          Groups[Best].Kind := Qry.FieldByName('Kind').AsWideString;
          Groups[Best].Matched := True;
        end;
        Qry.Next;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;

  // 3. Newest first.
  SetLength(Result, N);
  for I := 0 to N - 1 do
  begin
    Result[I].StartDate := Groups[N - 1 - I].StartDate;
    Result[I].RowCount := Groups[N - 1 - I].Count;
    Result[I].FileName := Groups[N - 1 - I].FileName;
    Result[I].Kind := Groups[N - 1 - I].Kind;
  end;
end;

//------------------------------------------------------------------------------

function TMUpdateNomenclatureEntry(const DatabaseFilename : WideString;
  ID : Integer; const SourceName, TranslatedName, SeriesName : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  TrimmedSource, TrimmedTranslated, TrimmedSeries : WideString;
begin
  Result := False;
  TrimmedSource := Trim(SourceName);
  TrimmedTranslated := Trim(TranslatedName);
  TrimmedSeries := Trim(SeriesName);
  if (TrimmedSource = '') or (TrimmedTranslated = '') or (TrimmedSeries = '') then
    Exit;

  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text :=
        'UPDATE TM_Nomenclature SET SourceName = :src, TranslatedName = :trn, ' +
        'SeriesName = :ser WHERE ID = :id';
      Qry.ParamByName('src').AsWideString := TrimmedSource;
      Qry.ParamByName('trn').AsWideString := TrimmedTranslated;
      Qry.ParamByName('ser').AsWideString := TrimmedSeries;
      Qry.ParamByName('id').AsInteger := ID;
      try
        Qry.ExecSQL;
        Result := True;
      except
        // Same reasoning as TMAddNomenclatureEntry: a collision with a
        // DIFFERENT row's SourceName+SeriesName raises here, caught and
        // reported back as Result := False.
        Result := False;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMUpdateTerminologyEntry(const DatabaseFilename : WideString;
  ID : Integer; const SourceTerm, TranslatedTerm, Category, SeriesName : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  TrimmedSource, TrimmedTranslated, TrimmedCategory, TrimmedSeries : WideString;
begin
  Result := False;
  TrimmedSource := Trim(SourceTerm);
  TrimmedTranslated := Trim(TranslatedTerm);
  TrimmedCategory := Trim(Category); // optional, may end up empty
  TrimmedSeries := Trim(SeriesName);
  if (TrimmedSource = '') or (TrimmedTranslated = '') or (TrimmedSeries = '') then
    Exit;

  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text :=
        'UPDATE TM_Terminology SET SourceTerm = :src, TranslatedTerm = :trn, ' +
        'Category = :cat, SeriesName = :ser WHERE ID = :id';
      Qry.ParamByName('src').AsWideString := TrimmedSource;
      Qry.ParamByName('trn').AsWideString := TrimmedTranslated;
      if TrimmedCategory = '' then
        begin
          // FIX: see TMAddTerminologyEntry ("data type is unknown").
          Qry.ParamByName('cat').DataType := ftWideString;
          Qry.ParamByName('cat').Clear;
        end
      else
        Qry.ParamByName('cat').AsWideString := TrimmedCategory;
      Qry.ParamByName('ser').AsWideString := TrimmedSeries;
      Qry.ParamByName('id').AsInteger := ID;
      try
        Qry.ExecSQL;
        Result := True;
      except
        on E : Exception do
        begin
          DiagLog('TMModifyTerminologyEntry: ' + E.Message);
          Result := False;
        end;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMUpdateToponymEntry(const DatabaseFilename : WideString;
  ID : Integer; const SourceToponym, TranslatedToponym : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  TrimmedSource, TrimmedTranslated : WideString;
begin
  Result := False;
  TrimmedSource := Trim(SourceToponym);
  TrimmedTranslated := Trim(TranslatedToponym);
  if (TrimmedSource = '') or (TrimmedTranslated = '') then
    Exit;

  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text :=
        'UPDATE TM_Toponyms SET SourceToponym = :src, TranslatedToponym = :trn ' +
        'WHERE ID = :id';
      Qry.ParamByName('src').AsWideString := TrimmedSource;
      Qry.ParamByName('trn').AsWideString := TrimmedTranslated;
      Qry.ParamByName('id').AsInteger := ID;
      try
        Qry.ExecSQL;
        Result := True;
      except
        Result := False;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMDeleteNomenclatureEntry(const DatabaseFilename : WideString; ID : Integer) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
begin
  Result := False;
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text := 'DELETE FROM TM_Nomenclature WHERE ID = :id';
      Qry.ParamByName('id').AsInteger := ID;
      try
        Qry.ExecSQL;
        Result := True;
      except
        Result := False;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMDeleteTerminologyEntry(const DatabaseFilename : WideString; ID : Integer) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
begin
  Result := False;
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text := 'DELETE FROM TM_Terminology WHERE ID = :id';
      Qry.ParamByName('id').AsInteger := ID;
      try
        Qry.ExecSQL;
        Result := True;
      except
        Result := False;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMDeleteToponymEntry(const DatabaseFilename : WideString; ID : Integer) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
begin
  Result := False;
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text := 'DELETE FROM TM_Toponyms WHERE ID = :id';
      Qry.ParamByName('id').AsInteger := ID;
      try
        Qry.ExecSQL;
        Result := True;
      except
        Result := False;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------
// Internal: the text of Node's child element named ChildName, or '' if that
// child doesn't exist -- every optional/possibly-missing XML field
// (Category, CreatedDate, an older export missing a newer column) goes
// through this instead of raising on a missing node.
//------------------------------------------------------------------------------
function GetXMLChildText(Node : IXMLNode; const ChildName : WideString) : WideString;
var
  ChildNode : IXMLNode;
begin
  Result := '';
  if not Assigned(Node) then
    Exit;
  ChildNode := Node.ChildNodes.FindNode(ChildName);
  if Assigned(ChildNode) then
    Result := ChildNode.Text;
end;

//------------------------------------------------------------------------------

function TMSuggestedExportFilename(const BaseName : WideString) : WideString;
begin
  Result := BaseName + '_' + FormatDateTime('yyyymmdd', Now) + '.xml';
end;

//------------------------------------------------------------------------------

function TMExportTableToXML(const DatabaseFilename : WideString;
  const TableName : WideString; const OutputFilename : WideString;
  out RecordCount : Integer) : Boolean;
begin
  Result := TMExportTableToXMLEx(DatabaseFilename, TableName, '', OutputFilename,
    RecordCount);
end;

//------------------------------------------------------------------------------

function TMSuggestedSeriesExportFilename(const BaseName, SeriesName : WideString) : WideString;
var
  I : Integer;
  SafeName : WideString;
begin
  SafeName := Trim(SeriesName);
  for I := 1 to Length(SafeName) do
    if (SafeName[I] < ' ') or (Pos(SafeName[I], '\/:*?"<>|') > 0) then
      SafeName[I] := '_';
  if SafeName = '' then
    Result := TMSuggestedExportFilename(BaseName)
  else
    Result := TMSuggestedExportFilename(BaseName + '_' + SafeName);
end;

//------------------------------------------------------------------------------

function TMExportTableToXMLEx(const DatabaseFilename : WideString;
  const TableName : WideString; const SeriesName : WideString;
  const OutputFilename : WideString; out RecordCount : Integer) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  Doc : IXMLDocument;
  RootNode, EntryNode : IXMLNode;
  UseSeries : WideString;
  WhereSQL : WideString;
  // TM_Main: pairs already written (series + source + translation, see
  // TMClassifyMainPairs), so the same pair is never written twice.
  Seen : TDictionary<string, Boolean>;
  PairKey : string;
begin
  Result := False;
  RecordCount := 0;
  TMEnsureDatabase(DatabaseFilename);

  // One series only (25/11/2026) -- not for Toponyms/Series (no series).
  UseSeries := Trim(SeriesName);
  WhereSQL := '';
  if (UseSeries <> '') and (SameText(TableName, 'Main') or
     SameText(TableName, 'Nomenclature') or SameText(TableName, 'Terminology')) then
    WhereSQL := ' WHERE SeriesName = :ser';

  Seen := TDictionary<string, Boolean>.Create;
  try
  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;

      if SameText(TableName, 'Main') then
        Qry.SQL.Text := 'SELECT SourceText, TranslatedText, IdealDuration, SeriesName, CreatedDate FROM TM_Main' +
          WhereSQL + ' ORDER BY ID' // oldest first: the first copy of a pair is the one kept
      else if SameText(TableName, 'Nomenclature') then
        Qry.SQL.Text := 'SELECT SourceName, TranslatedName, SeriesName, CreatedDate FROM TM_Nomenclature' +
          WhereSQL
      else if SameText(TableName, 'Toponyms') then
        Qry.SQL.Text := 'SELECT SourceToponym, TranslatedToponym, CreatedDate FROM TM_Toponyms'
      else if SameText(TableName, 'Terminology') then
        Qry.SQL.Text := 'SELECT SourceTerm, TranslatedTerm, Category, SeriesName, CreatedDate FROM TM_Terminology' +
          WhereSQL
      else if SameText(TableName, 'Series') then
        Qry.SQL.Text := 'SELECT SeriesName FROM TM_Series ORDER BY SeriesName'
      else
        Exit; // unrecognized table name

      if WhereSQL <> '' then
        Qry.ParamByName('ser').AsWideString := UseSeries;
      Qry.Open;

      Doc := NewXMLDocument;
      Doc.Encoding := 'UTF-8';
      Doc.Options := Doc.Options + [doNodeAutoIndent];
      RootNode := Doc.AddChild('VSSTranslationMemoryExport');
      // Canonical casing of the table name, not whatever casing the
      // caller passed in -- this is what TMImportFromXML matches against
      // on the way back in.
      if SameText(TableName, 'Main') then
        RootNode.Attributes['Table'] := 'Main'
      else if SameText(TableName, 'Nomenclature') then
        RootNode.Attributes['Table'] := 'Nomenclature'
      else if SameText(TableName, 'Toponyms') then
        RootNode.Attributes['Table'] := 'Toponyms'
      else if SameText(TableName, 'Terminology') then
        RootNode.Attributes['Table'] := 'Terminology'
      else
        RootNode.Attributes['Table'] := 'Series';

      while not Qry.Eof do
      begin
        if SameText(TableName, 'Main') then
        begin
          PairKey := Trim(Qry.FieldByName('SeriesName').AsWideString) + #1 +
            NormalizeForExactMatch(Qry.FieldByName('SourceText').AsWideString) + #1 +
            NormalizeForExactMatch(Qry.FieldByName('TranslatedText').AsWideString);
          if Seen.ContainsKey(PairKey) then
          begin
            Qry.Next;
            Continue; // the same pair again -- written once only
          end;
          Seen.Add(PairKey, True);
        end;

        EntryNode := RootNode.AddChild('Entry');

        if SameText(TableName, 'Main') then
        begin
          EntryNode.AddChild('SourceText').Text := Qry.FieldByName('SourceText').AsWideString;
          EntryNode.AddChild('TranslatedText').Text := Qry.FieldByName('TranslatedText').AsWideString;
          EntryNode.AddChild('IdealDuration').Text := IntToStr(Qry.FieldByName('IdealDuration').AsInteger);
          EntryNode.AddChild('SeriesName').Text := Qry.FieldByName('SeriesName').AsWideString;
          EntryNode.AddChild('CreatedDate').Text := Qry.FieldByName('CreatedDate').AsWideString;
        end
        else if SameText(TableName, 'Nomenclature') then
        begin
          EntryNode.AddChild('SourceName').Text := Qry.FieldByName('SourceName').AsWideString;
          EntryNode.AddChild('TranslatedName').Text := Qry.FieldByName('TranslatedName').AsWideString;
          EntryNode.AddChild('SeriesName').Text := Qry.FieldByName('SeriesName').AsWideString;
          EntryNode.AddChild('CreatedDate').Text := Qry.FieldByName('CreatedDate').AsWideString;
        end
        else if SameText(TableName, 'Toponyms') then
        begin
          EntryNode.AddChild('SourceToponym').Text := Qry.FieldByName('SourceToponym').AsWideString;
          EntryNode.AddChild('TranslatedToponym').Text := Qry.FieldByName('TranslatedToponym').AsWideString;
          EntryNode.AddChild('CreatedDate').Text := Qry.FieldByName('CreatedDate').AsWideString;
        end
        else if SameText(TableName, 'Terminology') then
        begin
          EntryNode.AddChild('SourceTerm').Text := Qry.FieldByName('SourceTerm').AsWideString;
          EntryNode.AddChild('TranslatedTerm').Text := Qry.FieldByName('TranslatedTerm').AsWideString;
          if not Qry.FieldByName('Category').IsNull then
            EntryNode.AddChild('Category').Text := Qry.FieldByName('Category').AsWideString;
          EntryNode.AddChild('SeriesName').Text := Qry.FieldByName('SeriesName').AsWideString;
          EntryNode.AddChild('CreatedDate').Text := Qry.FieldByName('CreatedDate').AsWideString;
        end
        else // Series
        begin
          EntryNode.AddChild('SeriesName').Text := Qry.FieldByName('SeriesName').AsWideString;
        end;

        Inc(RecordCount);
        Qry.Next;
      end;

      Doc.SaveToFile(OutputFilename);
      Result := True;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
  finally
    Seen.Free;
  end;
end;

//------------------------------------------------------------------------------
// Duplicate rule for TM_Main (Antonis, 25/11/2026) -- see TTMMainPairStatus.
//------------------------------------------------------------------------------

// Internal: the series as TM_Main stores it ('' becomes 'Unknown', see
// TMSaveMainEntry).
function MainSeriesKey(const SeriesName : WideString) : string;
begin
  Result := Trim(SeriesName);
  if Result = '' then
    Result := 'Unknown';
end;

// Internal: classifies each Series[i]/Sources[i]/Translations[i] against
// TM_Main (only the rows of SeriesFilter, or every row if it is '') and
// against the earlier pairs of the same call. ExcludeID: a row to ignore.
function ClassifyMainPairsIn(const DatabaseFilename, SeriesFilter : WideString;
  const Series, Sources, Translations : array of WideString;
  ExcludeID : Integer) : TTMMainPairStatusArray;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  Pairs, Srcs : TDictionary<string, Boolean>;
  I : Integer;
  SrcKey, PairKey : string;
begin
  SetLength(Result, Length(Sources));
  for I := 0 to High(Result) do
    Result[I] := mpsNew;
  if Length(Sources) = 0 then
    Exit;
  TMEnsureDatabase(DatabaseFilename);

  // #1 cannot appear in subtitle text: it keeps series, source and
  // translation apart (same as TMPairsInMain).
  Pairs := TDictionary<string, Boolean>.Create;
  Srcs := TDictionary<string, Boolean>.Create;
  try
    Conn := TMOpenConnection(DatabaseFilename);
    try
      Qry := TFDQuery.Create(nil);
      try
        Qry.Connection := Conn;
        if SeriesFilter <> '' then
        begin
          Qry.SQL.Text :=
            'SELECT ID, SourceText, TranslatedText, SeriesName FROM TM_Main ' +
            'WHERE SeriesName = :ser';
          Qry.ParamByName('ser').AsWideString := SeriesFilter;
        end
        else
          Qry.SQL.Text :=
            'SELECT ID, SourceText, TranslatedText, SeriesName FROM TM_Main';
        Qry.Open;
        while not Qry.Eof do
        begin
          if Qry.FieldByName('ID').AsInteger <> ExcludeID then
          begin
            SrcKey := MainSeriesKey(Qry.FieldByName('SeriesName').AsWideString) + #1 +
              NormalizeForExactMatch(Qry.FieldByName('SourceText').AsWideString);
            Srcs.AddOrSetValue(SrcKey, True);
            Pairs.AddOrSetValue(SrcKey + #1 +
              NormalizeForExactMatch(Qry.FieldByName('TranslatedText').AsWideString), True);
          end;
          Qry.Next;
        end;
      finally
        Qry.Free;
      end;
    finally
      Conn.Connected := False;
      Conn.Free;
    end;

    for I := 0 to High(Sources) do
    begin
      if I <= High(Series) then
        SrcKey := MainSeriesKey(Series[I])
      else
        SrcKey := MainSeriesKey('');
      SrcKey := SrcKey + #1 + NormalizeForExactMatch(Sources[I]);
      if I <= High(Translations) then
        PairKey := SrcKey + #1 + NormalizeForExactMatch(Translations[I])
      else
        PairKey := SrcKey + #1;

      if Pairs.ContainsKey(PairKey) then
        Result[I] := mpsSamePair
      else
      begin
        if Srcs.ContainsKey(SrcKey) then
          Result[I] := mpsOtherTranslation
        else
        begin
          Result[I] := mpsNew;
          Srcs.Add(SrcKey, True);
        end;
        // A later copy of this same pair in the same call is a duplicate.
        Pairs.Add(PairKey, True);
      end;
    end;
  finally
    Pairs.Free;
    Srcs.Free;
  end;
end;

function TMClassifyMainPairs(const DatabaseFilename, SeriesName : WideString;
  const Sources, Translations : array of WideString;
  ExcludeID : Integer = -1) : TTMMainPairStatusArray;
var
  Series : TArray<WideString>;
  I : Integer;
begin
  SetLength(Series, Length(Sources));
  for I := 0 to High(Series) do
    Series[I] := SeriesName;
  Result := ClassifyMainPairsIn(DatabaseFilename, MainSeriesKey(SeriesName),
    Series, Sources, Translations, ExcludeID);
end;

//------------------------------------------------------------------------------

//------------------------------------------------------------------------------
// Import that also corrects (Antonis, 22/11/2026) -- see the interface
// comments of TMImportFromXMLEx and TMApplyImportConflicts.

type
  // One existing Nomenclature/Toponyms/Terminology row, as read for an
  // import. ID = -1 marks an entry that this same file has just added or
  // already listed, so a second copy of it in the file is simply skipped.
  TTMExistingTerm = record
    ID : Integer;
    Source, Translated, Category, Series : WideString;
  end;

// Internal: the text used to decide whether two terms are "the same term"
// -- invisible characters (zero-width space/joiners, word joiner, BOM)
// removed, no-break spaces and tabs/line breaks made spaces, runs of
// spaces made one, no space just inside brackets, trimmed. Case is kept.
// Only for comparing: never stored.
function TMCleanForCompare(const S : WideString) : WideString;
var
  I : Integer;
  C : WideChar;
  LastWasSpace : Boolean;
begin
  Result := '';
  LastWasSpace := False;
  for I := 1 to Length(S) do
  begin
    C := S[I];
    case Ord(C) of
      $200B, $200C, $200D, $2060, $FEFF :
        Continue;
      $00A0, 9, 10, 13 :
        C := ' ';
    end;
    if C = ' ' then
    begin
      if LastWasSpace then
        Continue;
      LastWasSpace := True;
    end
    else
      LastWasSpace := False;
    Result := Result + C;
  end;
  Result := Trim(Result);
  Result := StringReplace(Result, '( ', '(', [rfReplaceAll]);
  Result := StringReplace(Result, ' )', ')', [rfReplaceAll]);
end;

// Internal: "same term" key -- series is part of it except for Toponyms,
// matching each table's UNIQUE constraint.
function TMTermKey(const TableName, Source, Series : WideString) : string;
begin
  if SameText(TableName, 'Toponyms') then
    Result := TMCleanForCompare(Source)
  else
    Result := TMCleanForCompare(Source) + #1 + Trim(Series);
end;

// Internal: every existing row of one of the three term tables.
procedure TMLoadExistingTerms(const DatabaseFilename, TableName : WideString;
  Terms : TDictionary<string, TTMExistingTerm>);
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  Row : TTMExistingTerm;
begin
  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // Real columns only (no literal '' columns): Category exists only in
      // TM_Terminology, SeriesName not in TM_Toponyms.
      if SameText(TableName, 'Nomenclature') then
        Qry.SQL.Text := 'SELECT ID, SourceName AS Src, TranslatedName AS Trn, ' +
          'SeriesName AS Ser FROM TM_Nomenclature'
      else if SameText(TableName, 'Terminology') then
        Qry.SQL.Text := 'SELECT ID, SourceTerm AS Src, TranslatedTerm AS Trn, ' +
          'Category AS Cat, SeriesName AS Ser FROM TM_Terminology'
      else
        Qry.SQL.Text := 'SELECT ID, SourceToponym AS Src, TranslatedToponym AS Trn ' +
          'FROM TM_Toponyms';
      Qry.Open;
      while not Qry.Eof do
      begin
        Row := Default(TTMExistingTerm);
        Row.ID := Qry.FieldByName('ID').AsInteger;
        Row.Source := Qry.FieldByName('Src').AsWideString;
        Row.Translated := Qry.FieldByName('Trn').AsWideString;
        if SameText(TableName, 'Terminology') then
          Row.Category := Qry.FieldByName('Cat').AsWideString;
        if not SameText(TableName, 'Toponyms') then
          Row.Series := Qry.FieldByName('Ser').AsWideString;
        Terms.AddOrSetValue(TMTermKey(TableName, Row.Source, Row.Series), Row);
        Qry.Next;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

function TMImportFromXMLEx(const DatabaseFilename : WideString;
  const InputFilename : WideString; const ExpectedTable : WideString;
  out ImportedCount, SkippedCount : Integer;
  out ResultMessage : WideString;
  out Conflicts : TTMImportConflictArray;
  const AskMainVariants : TTMMainVariantsQuestion = nil) : Boolean;
var
  Doc : IXMLDocument;
  RootNode, EntryNode : IXMLNode;
  DetectedTable : WideString;
  I : Integer;
  ExistingSeries : TArray<WideString>;
  J : Integer;
  SeriesAlreadyKnown : Boolean;
  SeriesNameValue : WideString;
  // Completion history (14/11/2026): TM_Main rows imported per series.
  MainSaved, MainTotal : TDictionary<string, Integer>;
  SeriesKey : string;
  // Import that also corrects (22/11/2026): the table's existing rows.
  Existing : TDictionary<string, TTMExistingTerm>;
  // TM_Main duplicate rule (25/11/2026): the file's entries are collected
  // first and saved after the whole file has been read.
  MainCount, MainNew, MainSame, MainOther : Integer;
  MainSeries, MainSources, MainTranslations : TArray<WideString>;
  MainDurations : TArray<Integer>;
  MainStatus : TTMMainPairStatusArray;
  AddOther, MainCancelled : Boolean;

  procedure Bump(D : TDictionary<string, Integer>; const Key : string);
  var V : Integer;
  begin
    if D.TryGetValue(Key, V) then
      D[Key] := V + 1
    else
      D.Add(Key, 1);
  end;

  procedure AddDifference(var Diff : WideString; const What : WideString);
  begin
    if Diff <> '' then
      Diff := Diff + ', ';
    Diff := Diff + What;
  end;

  // One Nomenclature/Toponyms/Terminology entry of the file: added if new,
  // skipped if identical (or already handled earlier in this file),
  // listed in Conflicts if it exists but differs.
  procedure HandleTerm(const FileSource, FileTranslated, FileCategory,
    FileSeries : WideString);
  var
    Key : string;
    Row : TTMExistingTerm;
    Added : Boolean;
    N : Integer;
    Diff : WideString;
  begin
    if (Trim(FileSource) = '') or (Trim(FileTranslated) = '') then
    begin
      Inc(SkippedCount); // missing field
      Exit;
    end;
    Key := TMTermKey(DetectedTable, FileSource, FileSeries);

    if Existing.TryGetValue(Key, Row) then
    begin
      if Row.ID < 0 then
      begin
        Inc(SkippedCount); // a second copy in this same file
        Exit;
      end;
      Diff := '';
      if Row.Source <> Trim(FileSource) then
        AddDifference(Diff, 'term (spaces/hidden characters)');
      if Row.Translated <> Trim(FileTranslated) then
      begin
        if TMCleanForCompare(Row.Translated) = TMCleanForCompare(FileTranslated) then
          AddDifference(Diff, 'translation (spaces/hidden characters)')
        else
          AddDifference(Diff, 'translation');
      end;
      if SameText(DetectedTable, 'Terminology') and
         (Row.Category <> Trim(FileCategory)) then
        AddDifference(Diff, 'category');

      if Diff = '' then
        Inc(SkippedCount) // identical: already present
      else
      begin
        N := Length(Conflicts);
        SetLength(Conflicts, N + 1);
        Conflicts[N].TableName := DetectedTable;
        Conflicts[N].ID := Row.ID;
        Conflicts[N].SeriesName := Row.Series;
        Conflicts[N].MineSource := Row.Source;
        Conflicts[N].MineTranslated := Row.Translated;
        Conflicts[N].MineCategory := Row.Category;
        Conflicts[N].FileSource := Trim(FileSource);
        Conflicts[N].FileTranslated := Trim(FileTranslated);
        Conflicts[N].FileCategory := Trim(FileCategory);
        Conflicts[N].Difference := Diff;
        Conflicts[N].Apply := False;
      end;
      Row.ID := -1;
      Existing.AddOrSetValue(Key, Row);
      Exit;
    end;

    if SameText(DetectedTable, 'Nomenclature') then
      Added := TMAddNomenclatureEntry(DatabaseFilename, FileSource, FileTranslated, FileSeries)
    else if SameText(DetectedTable, 'Terminology') then
      Added := TMAddTerminologyEntry(DatabaseFilename, FileSource, FileTranslated,
        FileCategory, FileSeries)
    else
      Added := TMAddToponymEntry(DatabaseFilename, FileSource, FileTranslated);
    if Added then
    begin
      Inc(ImportedCount);
      Row := Default(TTMExistingTerm);
      Row.ID := -1;
      Existing.AddOrSetValue(Key, Row);
    end
    else
      Inc(SkippedCount);
  end;

begin
  ImportedCount := 0;
  SkippedCount := 0;
  SetLength(Conflicts, 0);
  Result := False;
  MainCount := 0;
  MainNew := 0;
  MainSame := 0;
  MainOther := 0;
  AddOther := False;
  MainCancelled := False;

  if not TFile.Exists(InputFilename) then
  begin
    ResultMessage := 'File not found.';
    Exit;
  end;

  try
    Doc := LoadXMLDocument(InputFilename);
  except
    on E : Exception do
    begin
      ResultMessage := 'This file is not a valid XML file (' + E.Message + ').';
      Exit;
    end;
  end;

  RootNode := Doc.DocumentElement;
  if not Assigned(RootNode) or not SameText(RootNode.NodeName, 'VSSTranslationMemoryExport') then
  begin
    ResultMessage := 'This file is not a recognized Translation Memory export.';
    Exit;
  end;

  if not RootNode.HasAttribute('Table') then
  begin
    ResultMessage := 'This file does not specify a recognized table.';
    Exit;
  end;
  DetectedTable := VarToWideStr(RootNode.Attributes['Table']);
  if not (SameText(DetectedTable, 'Main') or SameText(DetectedTable, 'Nomenclature') or
          SameText(DetectedTable, 'Toponyms') or SameText(DetectedTable, 'Terminology') or
          SameText(DetectedTable, 'Series')) then
  begin
    ResultMessage := 'This file does not specify a recognized table.';
    Exit;
  end;

  // Form-specific Import buttons pass their own table as ExpectedTable --
  // a file for a different table is rejected outright here, not routed
  // to wherever it actually belongs (v6 Proschedio Section 5, Option A;
  // Antonis+Trias, 15/9/2026). The File menu's own Import passes ''
  // and accepts whatever the file says.
  if (ExpectedTable <> '') and not SameText(ExpectedTable, DetectedTable) then
  begin
    ResultMessage := 'This file contains ' + DetectedTable + ' data, not ' +
      ExpectedTable + '. Import cancelled.';
    Exit;
  end;

  TMEnsureDatabase(DatabaseFilename);

  // Pre-loaded once, only needed for the Series-table import path (see
  // below) where TMAddSeries' own idempotency doesn't tell us whether an
  // entry was actually new -- everything else just calls TMAddSeries
  // in-line per entry and doesn't need this list at all.
  ExistingSeries := TMGetAllSeries(DatabaseFilename);

  MainSaved := TDictionary<string, Integer>.Create;
  MainTotal := TDictionary<string, Integer>.Create;
  Existing := TDictionary<string, TTMExistingTerm>.Create;
  try
  if SameText(DetectedTable, 'Nomenclature') or SameText(DetectedTable, 'Toponyms') or
     SameText(DetectedTable, 'Terminology') then
    TMLoadExistingTerms(DatabaseFilename, DetectedTable, Existing);

  for I := 0 to RootNode.ChildNodes.Count - 1 do
  begin
    EntryNode := RootNode.ChildNodes[I];
    if not SameText(EntryNode.NodeName, 'Entry') then
      Continue; // skip anything that isn't an actual entry

    if SameText(DetectedTable, 'Main') then
    begin
      // Collected here, saved after the loop (Antonis, 25/11/2026): the
      // duplicate rule needs the whole file first, so that the caller is
      // asked only once -- see TMClassifyMainPairs.
      SeriesNameValue := GetXMLChildText(EntryNode, 'SeriesName');
      SeriesKey := MainSeriesKey(SeriesNameValue); // same fallback as TMSaveMainEntry
      Bump(MainTotal, SeriesKey);
      if (Trim(GetXMLChildText(EntryNode, 'SourceText')) = '') or
         (Trim(GetXMLChildText(EntryNode, 'TranslatedText')) = '') then
      begin
        Inc(SkippedCount); // missing field -- Save to TM never saves these either
        Continue;
      end;
      if MainCount >= Length(MainSources) then
      begin
        SetLength(MainSeries, MainCount + 256);
        SetLength(MainSources, MainCount + 256);
        SetLength(MainTranslations, MainCount + 256);
        SetLength(MainDurations, MainCount + 256);
      end;
      MainSeries[MainCount] := SeriesNameValue;
      MainSources[MainCount] := GetXMLChildText(EntryNode, 'SourceText');
      MainTranslations[MainCount] := GetXMLChildText(EntryNode, 'TranslatedText');
      MainDurations[MainCount] := StrToIntDef(GetXMLChildText(EntryNode, 'IdealDuration'), 0);
      Inc(MainCount);
    end
    else if SameText(DetectedTable, 'Nomenclature') then
    begin
      SeriesNameValue := GetXMLChildText(EntryNode, 'SeriesName');
      if Trim(SeriesNameValue) <> '' then
        TMAddSeries(DatabaseFilename, SeriesNameValue);
      HandleTerm(GetXMLChildText(EntryNode, 'SourceName'),
        GetXMLChildText(EntryNode, 'TranslatedName'), '', SeriesNameValue);
    end
    else if SameText(DetectedTable, 'Toponyms') then
    begin
      HandleTerm(GetXMLChildText(EntryNode, 'SourceToponym'),
        GetXMLChildText(EntryNode, 'TranslatedToponym'), '', '');
    end
    else if SameText(DetectedTable, 'Terminology') then
    begin
      SeriesNameValue := GetXMLChildText(EntryNode, 'SeriesName');
      if Trim(SeriesNameValue) <> '' then
        TMAddSeries(DatabaseFilename, SeriesNameValue);
      HandleTerm(GetXMLChildText(EntryNode, 'SourceTerm'),
        GetXMLChildText(EntryNode, 'TranslatedTerm'),
        GetXMLChildText(EntryNode, 'Category'), SeriesNameValue);
    end
    else // Series
    begin
      SeriesNameValue := Trim(GetXMLChildText(EntryNode, 'SeriesName'));
      if SeriesNameValue = '' then
      begin
        Inc(SkippedCount);
        Continue;
      end;
      SeriesAlreadyKnown := False;
      for J := 0 to High(ExistingSeries) do
        if SameText(ExistingSeries[J], SeriesNameValue) then
        begin
          SeriesAlreadyKnown := True;
          Break;
        end;
      if SeriesAlreadyKnown then
        Inc(SkippedCount)
      else
      begin
        TMAddSeries(DatabaseFilename, SeriesNameValue);
        // Extend the local list too, so a duplicate later in the same
        // file is caught without a second database round-trip.
        SetLength(ExistingSeries, Length(ExistingSeries) + 1);
        ExistingSeries[High(ExistingSeries)] := SeriesNameValue;
        Inc(ImportedCount);
      end;
    end;
  end;

  // TM_Main (Antonis, 25/11/2026): the duplicate rule, then the save.
  if MainCount > 0 then
  begin
    SetLength(MainSeries, MainCount);
    SetLength(MainSources, MainCount);
    SetLength(MainTranslations, MainCount);
    SetLength(MainDurations, MainCount);
    MainStatus := ClassifyMainPairsIn(DatabaseFilename, '', MainSeries, MainSources,
      MainTranslations, -1);
    for J := 0 to MainCount - 1 do
      case MainStatus[J] of
        mpsNew : Inc(MainNew);
        mpsSamePair : Inc(MainSame);
        mpsOtherTranslation : Inc(MainOther);
      end;

    if (MainOther > 0) and Assigned(AskMainVariants) then
      case AskMainVariants(MainNew, MainSame, MainOther) of
        mvaAdd : AddOther := True;
        mvaSkip : AddOther := False;
      else
        MainCancelled := True;
      end;

    if not MainCancelled then
      for J := 0 to MainCount - 1 do
      begin
        if (MainStatus[J] = mpsSamePair) or
           ((MainStatus[J] = mpsOtherTranslation) and not AddOther) then
        begin
          Inc(SkippedCount);
          Continue;
        end;
        if Trim(MainSeries[J]) <> '' then
          TMAddSeries(DatabaseFilename, MainSeries[J]); // auto-add if missing
        if TMSaveMainEntry(DatabaseFilename, MainSources[J], MainTranslations[J],
             MainSeries[J], MainDurations[J]) then
        begin
          Inc(ImportedCount);
          Bump(MainSaved, MainSeriesKey(MainSeries[J]));
        end
        else
          Inc(SkippedCount);
      end;
  end;

  // One history row per series, marked 'Import' (14/11/2026), so the
  // imported rows are not mistaken for a Completion later.
  if not MainCancelled then
    for SeriesKey in MainTotal.Keys do
    begin
      if not MainSaved.TryGetValue(SeriesKey, J) then
        J := 0;
      TMAddCompletionRecord(DatabaseFilename, SeriesKey,
        ExtractFileName(InputFilename), 'Import', J, MainTotal[SeriesKey]);
    end;
  finally
    MainSaved.Free;
    MainTotal.Free;
    Existing.Free;
  end;

  if MainCancelled then
  begin
    ResultMessage := 'Import cancelled. Nothing was imported.';
    Result := True;
    Exit;
  end;

  ResultMessage := Format('Imported %d %s record(s), %d skipped (already present or invalid).',
    [ImportedCount, DetectedTable, SkippedCount]);
  if MainOther > 0 then
  begin
    if AddOther then
      ResultMessage := ResultMessage + Format(' %d already in the memory; %d with a ' +
        'different translation were added.', [MainSame, MainOther])
    else
      ResultMessage := ResultMessage + Format(' %d already in the memory; %d with a ' +
        'different translation were skipped.', [MainSame, MainOther]);
  end
  else if MainSame > 0 then
    ResultMessage := ResultMessage + Format(' %d already in the memory.', [MainSame]);
  if Length(Conflicts) > 0 then
    ResultMessage := ResultMessage + Format(' %d already exist with a different ' +
      'translation/category or spelling.', [Length(Conflicts)]);
  Result := True;
end;

// The original import, unchanged for any other caller: entries that
// differ are left as they are and counted as skipped, as before.
function TMImportFromXML(const DatabaseFilename : WideString;
  const InputFilename : WideString; const ExpectedTable : WideString;
  out ImportedCount, SkippedCount : Integer;
  out ResultMessage : WideString) : Boolean;
var
  Conflicts : TTMImportConflictArray;
begin
  Result := TMImportFromXMLEx(DatabaseFilename, InputFilename, ExpectedTable,
    ImportedCount, SkippedCount, ResultMessage, Conflicts);
  if Length(Conflicts) > 0 then
  begin
    Inc(SkippedCount, Length(Conflicts));
    ResultMessage := Format('Imported %d record(s), %d skipped (already present or invalid).',
      [ImportedCount, SkippedCount]);
  end;
end;

function TMApplyImportConflicts(const DatabaseFilename : WideString;
  const Conflicts : TTMImportConflictArray; out FailedCount : Integer) : Integer;
var
  I : Integer;
  Ok : Boolean;
begin
  Result := 0;
  FailedCount := 0;
  for I := 0 to High(Conflicts) do
  begin
    if not Conflicts[I].Apply then
      Continue;
    if SameText(Conflicts[I].TableName, 'Nomenclature') then
      Ok := TMUpdateNomenclatureEntry(DatabaseFilename, Conflicts[I].ID,
        Conflicts[I].FileSource, Conflicts[I].FileTranslated, Conflicts[I].SeriesName)
    else if SameText(Conflicts[I].TableName, 'Terminology') then
      Ok := TMUpdateTerminologyEntry(DatabaseFilename, Conflicts[I].ID,
        Conflicts[I].FileSource, Conflicts[I].FileTranslated,
        Conflicts[I].FileCategory, Conflicts[I].SeriesName)
    else
      Ok := TMUpdateToponymEntry(DatabaseFilename, Conflicts[I].ID,
        Conflicts[I].FileSource, Conflicts[I].FileTranslated);
    if Ok then
      Inc(Result)
    else
      Inc(FailedCount);
  end;
end;

//------------------------------------------------------------------------------
// The Translation Memory window (Antonis, 25/11/2026) -- see interface
// comments. Same open/read/close pattern and grow-while-reading arrays as
// the other searches (never sized from Qry.RecordCount).
//------------------------------------------------------------------------------

// Internal: one SELECT on TM_Main. Every parameter in WhereSQL gets Value
// (each name used once -- see TMSearchMain). WhereSQL is fixed by our own
// callers below, never user text.
function MainEntriesWhere(const DatabaseFilename, WhereSQL,
  Value : WideString) : TTMMainEntryArray;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  I : Integer;
begin
  SetLength(Result, 0);
  TMEnsureDatabase(DatabaseFilename);
  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text :=
        'SELECT ID, SourceText, TranslatedText, SeriesName FROM TM_Main ' +
        'WHERE ' + WhereSQL + ' ORDER BY SourceText';
      for I := 0 to Qry.Params.Count - 1 do
        Qry.Params[I].AsWideString := Value;
      Qry.Open;
      I := 0;
      while not Qry.Eof do
      begin
        if I >= Length(Result) then
          SetLength(Result, I + 64);
        Result[I].ID := Qry.FieldByName('ID').AsInteger;
        Result[I].SourceText := Qry.FieldByName('SourceText').AsWideString;
        Result[I].TranslatedText := Qry.FieldByName('TranslatedText').AsWideString;
        Result[I].SeriesName := Qry.FieldByName('SeriesName').AsWideString;
        Inc(I);
        Qry.Next;
      end;
      SetLength(Result, I);
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

function TMSearchMain(const DatabaseFilename : WideString;
  const SearchText : WideString) : TTMMainEntryArray;
begin
  SetLength(Result, 0);
  if Trim(SearchText) = '' then
    Exit;
  Result := MainEntriesWhere(DatabaseFilename,
    'SourceText LIKE :Value1 OR TranslatedText LIKE :Value2', '%' + Trim(SearchText) + '%');
end;

function TMSearchMainBySeries(const DatabaseFilename : WideString;
  const SeriesName : WideString) : TTMMainEntryArray;
begin
  SetLength(Result, 0);
  if Trim(SeriesName) = '' then
    Exit;
  Result := MainEntriesWhere(DatabaseFilename, 'SeriesName = :Value', Trim(SeriesName));
end;

//------------------------------------------------------------------------------

function TMUpdateMainEntry(const DatabaseFilename : WideString; ID : Integer;
  const SourceText, TranslatedText, SeriesName : WideString) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
  TrimmedSource, TrimmedTranslated, TrimmedSeries : WideString;
begin
  Result := False;
  TrimmedSource := Trim(SourceText);
  TrimmedTranslated := Trim(TranslatedText);
  TrimmedSeries := Trim(SeriesName);
  if (TrimmedSource = '') or (TrimmedTranslated = '') or (TrimmedSeries = '') then
    Exit;

  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      // SQLite evaluates every SET expression on the row's OLD values, so
      // the CASE compares the stored translation with the new one.
      Qry.SQL.Text :=
        'UPDATE TM_Main SET SourceText = :src, TranslatedText = :trn, ' +
        'SeriesName = :ser, SourceTextLen = :len, ' +
        'IdealDuration = CASE WHEN TranslatedText = :oldtrn THEN IdealDuration ELSE :dur END ' +
        'WHERE ID = :id';
      Qry.ParamByName('src').AsWideString := TrimmedSource;
      Qry.ParamByName('trn').AsWideString := TrimmedTranslated;
      Qry.ParamByName('oldtrn').AsWideString := TrimmedTranslated;
      Qry.ParamByName('ser').AsWideString := TrimmedSeries;
      Qry.ParamByName('len').AsInteger := Length(TrimmedSource);
      Qry.ParamByName('dur').AsInteger := TMCalculateIdealDurationMs(TrimmedTranslated);
      Qry.ParamByName('id').AsInteger := ID;
      try
        Qry.ExecSQL;
        Result := True;
      except
        Result := False;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

//------------------------------------------------------------------------------

function TMDeleteMainEntry(const DatabaseFilename : WideString; ID : Integer) : Boolean;
var
  Conn : TFDConnection;
  Qry : TFDQuery;
begin
  Result := False;
  TMEnsureDatabase(DatabaseFilename);

  Conn := TMOpenConnection(DatabaseFilename);
  try
    Qry := TFDQuery.Create(nil);
    try
      Qry.Connection := Conn;
      Qry.SQL.Text := 'DELETE FROM TM_Main WHERE ID = :id';
      Qry.ParamByName('id').AsInteger := ID;
      try
        Qry.ExecSQL;
        Result := True;
      except
        Result := False;
      end;
    finally
      Qry.Free;
    end;
  finally
    Conn.Connected := False;
    Conn.Free;
  end;
end;

end.
