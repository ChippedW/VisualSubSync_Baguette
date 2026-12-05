unit AIChecksUnit;

// FEATURE (VisualSubSync_Baguette): "AI checks" (AI menu). Checks that no
// rule can make, because they need to understand the text: a wrong meaning
// against the VO, grammar, names and terms against the context sheet, the
// form of address between two characters (tu / vous...), a lost play on
// words, a shorter wording for a subtitle that is too fast. The AI chosen in
// Preferences > AI reads the subtitles by batches, with the VO, its SDH, the
// context sheet, the glossary and the norms of the preset, and answers in
// JSON. Its proposals are listed in one window: nothing changes until the
// user ticks them and clicks Apply, and Apply is one Undo. They are a tab of
// the AI panel, next to its History tab (the requests of this session).
// FEATURE (0.9.2): one tab for everything asked about the subtitles
// ("Translate / check"): six lines (translate the VO, shorten, proofread,
// names and terms, tu / vous, wordplay), on the selected subtitles or the
// whole episode; on one subtitle, several proposals; the answers always in
// the same list, ticked and applied the same way. It replaces the former
// "This subtitle" tab, whose "Explain the problems" is gone.
// The batches and the changes are made by TMainForm (main.pas); this unit has
// the checks, the parsing of the answer and the window.
// GPL v2, like the rest of VisualSubSync.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.JSON, System.Generics.Collections,
  Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.Graphics, AIAgentUnit;

type
  // ackTranslate: "Translate the VO" (one subtitle, several proposals): not a
  // check of the batches, but its proposals go in the same list.
  TAICheckKind = (ackMeaning, ackGrammar, ackNames, ackAddress, ackWordplay, ackTooFast, ackTooLong,
    ackTranslate);
  TAICheckKinds = set of TAICheckKind;

  TAICheckState = (acsProposed, acsApplied, acsChanged);

  TAICheckIssue = class
  public
    SubIndex : Integer;        // 0-based index of the subtitle
    Kind : TAICheckKind;
    Problem : string;
    Proposal : string;         // the whole new text, lines separated by CRLF; '' = none
    OldText : string;          // the text the AI saw
    Duration : Integer;        // ms, for the reading speed
    Checked : Boolean;
    State : TAICheckState;
    // FIX (0.9.4): the name shown in the Check column when it says more than
    // the kind ("ABOVE TARGET", the name VSS gives the speed: "TOO FAST",
    // "FAST, ACCEPTABLE"..., "SHORTER" for a shorter wording); '' = the
    // kind's name
    CheckLabel : string;
    // FEATURE (0.9.5): what the proposal fixes too, besides its check (the
    // meaning, a name...), as the AI says it; '' = nothing. Put first in
    // Problem by VSS.
    Also : string;
  end;

  // The state of one run (owned by TMainForm).
  TAIChecksRun = class
  public
    Issues : TObjectList<TAICheckIssue>;
    Queue : TList<Integer>;        // 0-based indexes of the subtitles to check, in order
    Position : Integer;            // next one in Queue
    Kinds : TAICheckKinds;
    Running, StopAsked : Boolean;
    Batches : Integer;
    BatchIndexes : TList<Integer>; // the batch being checked...
    BatchTexts : TStringList;      // ... and its texts as sent
    BatchTooFast : TList<Integer>; // the subtitles of the batch marked TOO FAST
    BatchMaxChars : TDictionary<Integer, Integer>; // FIX (0.9.4): their characters at most
    BatchTooLong : TList<Integer>; // the subtitles of the batch marked TOO LONG
    // FEATURE: what is said of the last run (date, time taken, model, quota)
    StartTime : TDateTime;
    StartTick : UInt64;
    Model, QuotaStart, QuotaEnd : string;
    QuotaStartAfterFirst : Boolean; // no quota before the run: the one after the 1st batch
    // FEATURE (0.9.2): each request also has the whole episode as context;
    // how many subtitles to check per request
    WholeEpisode : Boolean;
    PerRequest : Integer;
    LastStatus : string;            // shown again when the window is opened again
    // FEATURE (0.9.2): one subtitle asked: several proposals per check, and
    // "Shorten" even when it is within the norms (the user asks for it)
    Single : Boolean;
    Alternatives : Integer;
    Instruction : string;           // what the subtitler wrote in the tab, '' = none
    Usage : TAIUsage;               // the tokens of all its requests
    constructor Create;
    destructor Destroy; override;
  end;

  TAIChecksStartProc = reference to function(Kinds : TAICheckKinds; OnlySelected : Boolean) : string;
  TAIChecksIndexProc = reference to procedure(Index : Integer);
  TAIChecksApplyProc = reference to function(Issues : TList<TAICheckIssue>) : string;
  TAIChecksSimpleProc = reference to procedure;

  // FEATURE: one request of the AI panel, in its History tab.
  TAIHistoryKind = (ahkAsk, ahkChecks, ahkContext);
  TAIHistoryEntry = class
  public
    Kind : TAIHistoryKind;
    When : TDateTime;
    Seconds : Integer;              // time taken; -1 while it goes on
    Title, Model, Quota, Outcome, Detail, Project : string;
    Issues : TObjectList<TAICheckIssue>;  // AI checks: the proposals of the run
    // FEATURE (0.9.2): the tokens of its requests, and how many requests
    Usage : TAIUsage;
    Requests : Integer;
    constructor Create;
    destructor Destroy; override;
  end;
  // Returns '' when the proposals of the entry are shown again in the Checks tab.
  TAIHistoryRestoreProc = reference to function(Entry : TAIHistoryEntry) : string;

const
  AI_CHECK_KEY : array[TAICheckKind] of string =
    ('MEANING', 'GRAMMAR', 'NAMES', 'ADDRESS', 'WORDPLAY', 'TOO FAST', 'TOO LONG', 'TRANSLATE');
  AI_CHECK_TITLE : array[TAICheckKind] of string =
    ('Wrong meaning (against the VO)',
     'Grammar and spelling',
     'Names and terms (context sheet, glossary, VO)',
     'Form of address between two characters (tu / vous...)',
     'Lost play on words',
     'Shorter wording: read too fast',
     'Too long: a shorter wording that fits the lines',
     'Translation of the VO');
  AI_CHECK_HINT : array[TAICheckKind] of string =
    ('The subtitle says something the VO does not say, the opposite, or loses an important ' +
       'piece of information (a name, a number, a negation). A freer or shorter translation that ' +
       'keeps the meaning is not reported. Needs the VO.',
     'Agreement, conjugation, a wrong or missing word. Not the typography (spaces around ' +
       'punctuation, quotes): the Typography check does it.',
     'A name of a character, place or thing, or a term of the work, written differently from the ' +
       'context sheet (AI > Get the context of the episode), the glossary or the VO, or differently ' +
       'from one subtitle to another.',
     'Two characters switch between the familiar and the polite form (tu / vous, du / Sie, ' +
       'tu / lei...) with no reason in the story. The SDH of the VO (speaker names) and the context ' +
       'sheet tell who speaks to whom. Not for English.',
     'The VO has a pun, a play on words or a joke that rests on the words, and the subtitle loses ' +
       'it: a version that keeps an effect of the same kind is proposed. Needs the VO.',
     'A subtitle above the target reading speed of the preset: a shorter wording, same meaning, ' +
       'within the room the timing gives.',
     'A subtitle that does not fit in the lines of the preset (Line check: number of lines, ' +
       'characters per line) even with its lines broken another way: a shorter wording, same meaning. ' +
       'A subtitle that only needs its lines broken another way is left to the Line check.',
     'A translation of the VO of the subtitle, adapted to the context.');

  // FEATURE (0.9.2): the six lines of the "Translate / check" tab, and the
  // checks each one asks.
  AI_LINE_COUNT = 6;
  AI_LINE_TRANSLATE = 0;
  AI_LINE_ADDRESS = 4;
  AI_LINE_KINDS : array[0..AI_LINE_COUNT - 1] of TAICheckKinds =
    ([ackTranslate], [ackTooFast, ackTooLong], [ackMeaning, ackGrammar], [ackNames], [ackAddress], [ackWordplay]);
  AI_LINE_TITLE : array[0..AI_LINE_COUNT - 1] of string =
    ('Translate the VO (one subtitle: several proposals)',
     'Shorten (read too fast, or too long)',
     'Proofread (meaning against the VO, spelling, grammar)',
     'Names and terms',
     'Tu / vous',
     'Wordplay');
  AI_LINE_HINT : array[0..AI_LINE_COUNT - 1] of string =
    ('A translation of the VO of the selected subtitle, adapted, not word for word, consistent with the ' +
       'context sheet and the glossary: several proposals to choose from. One subtitle at a time. Needs the VO.',
     'A shorter wording, same meaning, for the subtitles above the target reading speed of the preset, or ' +
       'that do not fit in its lines even broken another way.'#13#10'On one subtitle: it is shortened even ' +
       'when it is within the norms (you ask for it), with several proposals.',
     'A wrong meaning against the VO (something the VO does not say, the opposite, a lost name, number or ' +
       'negation), spelling, agreement, conjugation, a wrong or missing word.'#13#10'Not the typography ' +
       '(spaces around punctuation, quotes): the Typography check of VSS does it.',
     'A name of a character, place or thing, or a term of the work, written differently from the context ' +
       'sheet, the glossary or the VO, or differently from one subtitle to another.',
     'Two characters switch between the familiar and the polite form of address with no reason in the story, ' +
       'or the form does not fit who they are.'#13#10'On the selection or the whole episode (as chosen below), ' +
       'but the AI always reads the whole episode, and only with the VO SDH (it says who speaks): it uses a ' +
       'lot of tokens. Not for English.',
     'The VO has a pun, a play on words or a joke that rests on the words, and the subtitle loses it: a ' +
       'version that keeps an effect of the same kind is proposed. Needs the VO.');

// FEATURE (0.9.2): the familiar / polite form of address of a language, as
// an example ("tu / vous", "tu / Lei"...).
function AIAddressPair(const LangCode : string) : string;

// The checks the AI is asked about, in its instructions ("<KEY>: ...").
function AICheckInstruction(Kind : TAICheckKind; const LangName : string) : string;
// FEATURE: True when Text cannot fit in MaxLines lines (one line: MaxPerLine
// characters, more: StrictMax each), even broken another way. Tags are not
// counted; a dialogue keeps one line per speaker.
function AICheckTooLong(const Text : string; MaxLines, MaxPerLine, StrictMax : Integer) : Boolean;
function AICheckKindOfKey(const Key : string; out Kind : TAICheckKind) : Boolean;
// FEATURE: "MEANING, GRAMMAR" (History tab)
function AIChecksKindsText(Kinds : TAICheckKinds) : string;

// Reads the JSON answer: {"issues":[{"n":12,"check":"MEANING","problem":"...","proposal":"..."}]}.
// Numbers are 1-based subtitle numbers; only FirstNum..LastNum and the kinds asked are kept.
// Returns False (and Err) when the answer is not JSON.
function ParseAIChecksAnswer(const Answer : string; FirstNum, LastNum : Integer; Kinds : TAICheckKinds;
  Issues : TList<TAICheckIssue>; out Err : string) : Boolean;

// Reading speed as the Speed check counts it (characters, tags and line breaks left out).
function AICheckRS(const Text : string; Duration : Integer) : Double;

// FEATURE: the AI checks are a tab of the AI panel (main.pas makes the
// panel): AIChecksCreateView puts them in it, once.
procedure AIChecksCreateView(Parent : TWinControl; const OnStart : TAIChecksStartProc;
  const OnStop : TAIChecksSimpleProc; const OnGoTo : TAIChecksIndexProc; const OnApply : TAIChecksApplyProc);
// What can be checked now (the language, the VO, the context sheet or the
// preset may have changed): the checks that cannot work are greyed, with the
// reason. Nothing changes while a run goes on.
procedure AIChecksSetAvailable(const LangCode : string; HasVO, HasContext, HasSdh : Boolean; RsTarget : Double);
// FEATURE (0.9.4): what "Stop now" does
procedure AIChecksSetStopNow(const OnStopNow : TAIChecksSimpleProc);
// FEATURE (0.9.2): the instruction written in the tab ('' = none).
function AIChecksInstruction : string;
procedure AIChecksSetInstruction(const S : string);
// FEATURE (0.9.2): menu "Ask the AI about the selected subtitles": what is
// ticked, on the selected subtitles
procedure AIChecksAskSelected;
// Called by TMainForm while it runs.
procedure AIChecksProgress(const Status : string; Running : Boolean);
procedure AIChecksSetIssues(Issues : TObjectList<TAICheckIssue>);
function AIChecksVisible : Boolean;
// FEATURE (0.9.4): the order of the columns of the list (they can be dragged
// by their title), "0,1,2,3,4,5" = as made; '' = no list yet. The order is
// kept in the settings by main.pas.
function AIChecksColumnOrder : string;
procedure AIChecksSetColumnOrder(const S : string);
// For the test bench: the text of the status.
function AIChecksStatusText : string;
// FEATURE (0.9.2): the options of the Checks tab ("Whole episode as
// context", off at each start of VSS; subtitles per request, 40 by default).
function AIChecksWholeEpisode : Boolean;
function AIChecksPerRequest : Integer;
// FEATURE (0.9.5): "AI gets the TM of the series", and set as it was left
function AIChecksUseTM : Boolean;
procedure AIChecksSetUseTM(Value : Boolean);
// For the test bench: as a click on the box (its warning shown)
procedure AIChecksClickTM;
// FEATURE (0.9.5): the series of the TM in the AI panel, the same as the
// list at the top right: VSS fills it (Index: in Items, -1 = none); a series
// chosen in it goes to AIChecksOnTMSeries ('' = none)
procedure AIChecksSetTMSeriesList(Items : TStrings; Index : Integer);
function AIChecksTMSeriesText : string;
// For the test bench: as a series chosen in that list
procedure AIChecksPickTMSeries(const Name : string);
var
  AIChecksOnTMSeries : TProc<string> = nil;
// For the test bench: sets them as ticked.
procedure AIChecksSetOptions(Whole : Boolean; PerRequest : Integer);
// FIX (0.9.5): "Subtitles per request" as it was left (a number not in the
// list: 40)
procedure AIChecksSetPerRequest(PerRequest : Integer);
// FEATURE (0.9.4): which subtitles "Shorten" shortens because they are read
// too fast, with the names VSS gives the reading speed (common.js,
// READING_SPEED_DEF; the Rating column): 0 = only the Speed errors of the
// preset (its Speed check: from "Fast, acceptable" with SW4, "TOO FAST!" or
// over 30 characters per second with the Italian and Greek ones), 1..4 = no
// more "TOO FAST!" / "Fast, acceptable" / "A bit fast" / "Good" (that level
// and above, brought just under it). Kept in the settings by main.pas. Also
// for one subtitle asked alone.
function AIChecksShortenMode : Integer;
procedure AIChecksSetShortenMode(Mode : Integer);
const
  AI_SHORTEN_MODES = 5;
  AI_RS_TOO_FAST = 35;  // VSS: "TOO FAST!" from RS 35 (common.js), whatever the preset
  // the lowest RS of each level, and its name in VSS (modes 1..4)
  AI_SHORTEN_LEVEL_RS : array[1..4] of Integer = (35, 31, 27, 23);
  AI_SHORTEN_LEVEL_NAME : array[1..4] of string = ('TOO FAST!', 'Fast, acceptable', 'A bit fast', 'Good');
// What the Speed check of the preset reports, for the name of the first
// choice ("from Fast, acceptable", "TOO FAST! or over 30 char/s"...).
procedure AIChecksSetShortenPreset(const Errors : string);
// For the test bench: the names, separated by "|".
function AIChecksShortenNames : string;
// The characters of a subtitle, as the reading speed counts them (no line
// breaks, no tags).
function AICheckLen(const Text : string) : Integer;

// FEATURE: the history of the AI requests of this session (AI panel >
// History), newest first, kept until VSS is closed (500 at most).
function AIHistory : TObjectList<TAIHistoryEntry>;
procedure AIHistoryAdd(Entry : TAIHistoryEntry);
procedure AIHistoryChanged;   // the entries changed: the view is made again
procedure AIHistoryCreateView(Parent : TWinControl; const OnRestore : TAIHistoryRestoreProc);
procedure CopyAICheckIssues(Src, Dst : TObjectList<TAICheckIssue>);
// FEATURE (0.9.5): the History of a project, kept in a file next to it: the
// requests made on it (not those still going on), and back when it is opened
// (without the ones already in the list)
procedure AIHistorySaveFile(const FileName, Project : string);
procedure AIHistoryLoadFile(const FileName, Project : string);

var
  // called when the History changed (TMainForm saves the project's History)
  AIHistoryOnChange : TProc = nil;
  // the project open now (set by TMainForm): its requests can be shown again
  AIHistoryOpenProject : string = '';

implementation

uses System.Math, System.IOUtils, Winapi.Messages;

constructor TAIChecksRun.Create;
begin
  inherited Create;
  Issues := TObjectList<TAICheckIssue>.Create(True);
  Queue := TList<Integer>.Create;
  BatchIndexes := TList<Integer>.Create;
  BatchTexts := TStringList.Create;
  BatchTooFast := TList<Integer>.Create;
  BatchTooLong := TList<Integer>.Create;
  BatchMaxChars := TDictionary<Integer, Integer>.Create;
end;

destructor TAIChecksRun.Destroy;
begin
  BatchTooFast.Free;
  BatchMaxChars.Free;
  BatchTooLong.Free;
  BatchTexts.Free;
  BatchIndexes.Free;
  Queue.Free;
  Issues.Free;
  inherited;
end;

function AIAddressPair(const LangCode : string) : string;
var C : string;
begin
  C := UpperCase(Trim(LangCode));
  if C = 'FR' then Result := 'tu / vous'
  else if C = 'IT' then Result := 'tu / Lei'
  else if C = 'EL' then Result := #$03B5#$03C3#$03CD' / '#$03B5#$03C3#$03B5#$03AF#$03C2
  else if C = 'ES' then Result := 't'#$00FA' / usted'
  else if C = 'DE' then Result := 'du / Sie'
  else if C = 'PT' then Result := 'tu / voc'#$00EA
  else if C = 'NL' then Result := 'jij / u'
  else Result := 'familiar / polite';
end;

function AICheckInstruction(Kind : TAICheckKind; const LangName : string) : string;
begin
  Result := '';
  case Kind of
    ackMeaning :
      Result := 'MEANING: the subtitle says something the VO does not say, says the opposite, or loses an ' +
        'important piece of information (a name, a number, a negation, who does what). An adapted, freer ' +
        'or shorter translation that keeps the meaning is correct: do not report it.';
    ackGrammar :
      Result := 'GRAMMAR: a spelling, agreement, conjugation or syntax error, a wrong or missing word, in ' +
        LangName + '. Not the typography (spaces around punctuation, kind of quotes, dashes): another ' +
        'check does it. Not the style.';
    ackNames :
      Result := 'NAMES: a name of a character, place or thing, or a term of the work, written differently ' +
        'from the context sheet, the glossary or the VO, or written differently from one subtitle to another.';
    ackAddress :
      Result := 'ADDRESS: in ' + LangName + ', two characters switch between the familiar and the polite ' +
        'form of address with no reason in the story (they said "tu" to each other and now "vous", or the ' +
        'reverse), or the form does not fit who they are according to the context sheet. Use the SDH of the ' +
        'VO (speaker names) and the context to know who speaks to whom. A change with a reason in the ' +
        'story is correct. By default, staff (waiters, shop assistants, police officers, employees...) use ' +
        'the polite form with the people they serve, and a "you" said to several people is the plural form.';
    ackWordplay :
      Result := 'WORDPLAY: the VO has a pun, a play on words, a rhyme or a joke that rests on the words, ' +
        'and the subtitle loses it. Propose a version in ' + LangName + ' that keeps an effect of the same ' +
        'kind, within the length.';
    ackTooFast :
      // FIX (0.9.4): as close as possible to the number given (the AI cut
      // far more than needed: reading speed 17 or 13 for a target of 20)
      // FEATURE (0.9.4): only when it can be done without losing the meaning
      // or making it harder to understand
      // FIX (0.9.4): condensing as a subtitler does (with "keep everything
      // else", an AI kept every detail and shortened by 1 to 4 characters)
      Result := 'TOO FAST: only the subtitles marked TOO FAST: condense it as a subtitler does, into a ' +
        'natural wording of at most the number of characters given for it, as close as possible to that ' +
        'number (a few characters under it is fine, far under it loses meaning for nothing). Condensing ' +
        'is expected: drop or rephrase what the viewer does not need (repetitions, fillers, hesitations, ' +
        'details already said or clear from the scene), use shorter words. But never lose the meaning or ' +
        'make it harder to understand: keep the names, numbers, negations, what the story needs and the ' +
        'tone. If that number cannot be reached without losing them, propose the shortest wording that ' +
        'keeps them; if no shorter wording keeps them, give no proposal ("").';
    ackTooLong :
      Result := 'TOO LONG: only the subtitles marked TOO LONG: they do not fit in the lines of the norms ' +
        'even broken another way. Propose a shorter wording, same meaning, natural, that fits in the ' +
        'lines given for it (" | " where it goes to its second line).';
  end;
end;

function AICheckTooLong(const Text : string; MaxLines, MaxPerLine, StrictMax : Integer) : Boolean;
var S, W, Cur : string;
    Lines : TStringList;
    i, Count : Integer;
    InTag : Char;
    Dialogue : Boolean;
begin
  Result := False;
  if MaxLines <= 0 then
    MaxLines := 2;
  if MaxPerLine <= 0 then
    MaxPerLine := 37;
  if StrictMax < MaxPerLine then
    StrictMax := MaxPerLine;
  // the text without its tags (<i>, {\an8}...)
  S := '';
  InTag := #0;
  for i := 1 to Length(Text) do
  begin
    if InTag <> #0 then
    begin
      if Text[i] = InTag then
        InTag := #0;
    end
    else if Text[i] = '<' then
      InTag := '>'
    else if Text[i] = '{' then
      InTag := '}'
    else
      S := S + Text[i];
  end;
  Lines := TStringList.Create;
  try
    Lines.Text := StringReplace(S, #13#10, #10, [rfReplaceAll]);
    for i := Lines.Count - 1 downto 0 do
    begin
      Lines[i] := Trim(Lines[i]);
      if Lines[i] = '' then
        Lines.Delete(i);
    end;
    if Lines.Count = 0 then
      Exit;
    Dialogue := False;
    for i := 0 to Lines.Count - 1 do
      if (Lines[i][1] = '-') or (Lines[i][1] = #$2013) or (Lines[i][1] = #$2014) then
        Dialogue := True;
    if Dialogue and (Lines.Count > 1) then
    begin
      // one line per speaker: they cannot be joined
      if Lines.Count > MaxLines then
        Exit(True);
      for i := 0 to Lines.Count - 1 do
        if Length(Lines[i]) > StrictMax then
          Exit(True);
      Exit;
    end;
    S := '';
    for i := 0 to Lines.Count - 1 do
      S := Trim(S + ' ' + Lines[i]);
    if Length(S) <= MaxPerLine then
      Exit;
    if MaxLines = 1 then
      Exit(True);
    // the fewest lines of StrictMax: words put on a line as long as they fit
    // (split on the spaces only: a quote is part of its word)
    Count := 1;
    Cur := '';
    for W in S.Split([' ']) do
    begin
      if W = '' then
        Continue;
      if Length(W) > StrictMax then
        Exit(True);
      if Cur = '' then
        Cur := W
      else if Length(Cur) + 1 + Length(W) <= StrictMax then
        Cur := Cur + ' ' + W
      else
      begin
        Inc(Count);
        Cur := W;
      end;
    end;
    Result := Count > MaxLines;
  finally
    Lines.Free;
  end;
end;

function AICheckKindOfKey(const Key : string; out Kind : TAICheckKind) : Boolean;
var K : TAICheckKind;
    S : string;
begin
  S := UpperCase(Trim(Key));
  S := StringReplace(S, '_', ' ', [rfReplaceAll]);
  if S = 'TOOFAST' then
    S := 'TOO FAST';
  if S = 'TOOLONG' then
    S := 'TOO LONG';
  for K := Low(TAICheckKind) to High(TAICheckKind) do
    if S = AI_CHECK_KEY[K] then
    begin
      Kind := K;
      Exit(True);
    end;
  Result := False;
end;

function AIChecksKindsText(Kinds : TAICheckKinds) : string;
var K : TAICheckKind;
begin
  Result := '';
  for K := Low(TAICheckKind) to High(TAICheckKind) do
    if K in Kinds then
    begin
      if Result <> '' then
        Result := Result + ', ';
      Result := Result + AI_CHECK_KEY[K];
    end;
end;

function AICheckLen(const Text : string) : Integer;
var S : string;
    i : Integer;
    InTag : Boolean;
begin
  S := StringReplace(StringReplace(Text, #13, '', [rfReplaceAll]), #10, '', [rfReplaceAll]);
  Result := 0;
  InTag := False;
  for i := 1 to Length(S) do
  begin
    if (S[i] = '<') or (S[i] = '{') then
      InTag := True
    else if (S[i] = '>') or (S[i] = '}') then
      InTag := False
    else if not InTag then
      Inc(Result);
  end;
end;

function AICheckRS(const Text : string; Duration : Integer) : Double;
begin
  if Duration > 500 then
    Result := AICheckLen(Text) * 1000 / (Duration - 500)
  else
    Result := 999;
end;

function JsonStr(Obj : TJSONObject; const Name : string) : string;
var V : TJSONValue;
begin
  Result := '';
  V := Obj.GetValue(Name);
  if Assigned(V) and not (V is TJSONNull) then
    Result := V.Value;
end;

function ProposalText(const S : string) : string;
begin
  Result := Trim(S);
  Result := StringReplace(Result, ' | ', #13#10, [rfReplaceAll]);
  Result := StringReplace(Result, '|', #13#10, [rfReplaceAll]);
  Result := StringReplace(Result, '\n', #10, [rfReplaceAll]);
  Result := StringReplace(StringReplace(Result, #13#10, #10, [rfReplaceAll]), #10, #13#10, [rfReplaceAll]);
end;

procedure AddAlternatives(Arr : TJSONArray; First : TAICheckIssue; Issues : TList<TAICheckIssue>);
var i : Integer;
    Alt : TAICheckIssue;
    S : string;
    Seen : TStringList;
begin
  Seen := TStringList.Create;
  try
    Seen.Add(First.Proposal);
    for i := 0 to Arr.Count - 1 do
    begin
      if not (Arr.Items[i] is TJSONString) then
        Continue;
      S := ProposalText(Arr.Items[i].Value);
      if (S = '') or (Seen.IndexOf(S) >= 0) then
        Continue;
      Seen.Add(S);
      Alt := TAICheckIssue.Create;
      Alt.SubIndex := First.SubIndex;
      Alt.Kind := First.Kind;
      Alt.Problem := First.Problem;
      Alt.Proposal := S;
      Alt.Checked := False;
      Alt.State := acsProposed;
      Issues.Add(Alt);
    end;
  finally
    Seen.Free;
  end;
end;

function ParseAIChecksAnswer(const Answer : string; FirstNum, LastNum : Integer; Kinds : TAICheckKinds;
  Issues : TList<TAICheckIssue>; out Err : string) : Boolean;
var S, NStr, KeyStr : string;
    P1, P2, i, N, Code : Integer;
    Root : TJSONValue;
    Arr : TJSONArray;
    Obj : TJSONObject;
    Kind : TAICheckKind;
    Issue : TAICheckIssue;
    Seen : TList<Integer>;
begin
  Result := False;
  Err := '';
  S := Trim(Answer);
  // A model may wrap its JSON in ```json ... ``` or add a sentence: keep the outer {...} or [...].
  P1 := Pos('{', S);
  P2 := Pos('[', S);
  if (P2 > 0) and ((P1 = 0) or (P2 < P1)) then
  begin
    i := LastDelimiter(']', S);
    if i > P2 then
      S := Copy(S, P2, i - P2 + 1);
  end
  else if P1 > 0 then
  begin
    i := LastDelimiter('}', S);
    if i > P1 then
      S := Copy(S, P1, i - P1 + 1);
  end;
  Root := TJSONObject.ParseJSONValue(S);
  if not Assigned(Root) then
  begin
    Err := 'the answer is not in the format asked (JSON): ' + Copy(Trim(Answer), 1, 200);
    Exit;
  end;
  Seen := TList<Integer>.Create;
  try
    if Root is TJSONArray then
      Arr := TJSONArray(Root)
    else if (Root is TJSONObject) and (TJSONObject(Root).GetValue('issues') is TJSONArray) then
      Arr := TJSONArray(TJSONObject(Root).GetValue('issues'))
    else
    begin
      Err := 'the answer has no list of issues: ' + Copy(Trim(Answer), 1, 200);
      Exit;
    end;
    for i := 0 to Arr.Count - 1 do
    begin
      if not (Arr.Items[i] is TJSONObject) then
        Continue;
      Obj := TJSONObject(Arr.Items[i]);
      NStr := Trim(JsonStr(Obj, 'n'));
      if (NStr <> '') and (NStr[1] = '#') then
        Delete(NStr, 1, 1);
      Val(NStr, N, Code);
      if (Code <> 0) or (N < FirstNum) or (N > LastNum) then
        Continue;
      KeyStr := JsonStr(Obj, 'check');
      if not AICheckKindOfKey(KeyStr, Kind) or not (Kind in Kinds) then
        Continue;
      // one issue per subtitle and check
      if Seen.Contains(N * 16 + Ord(Kind)) then
        Continue;
      Seen.Add(N * 16 + Ord(Kind));
      Issue := TAICheckIssue.Create;
      Issue.SubIndex := N - 1;
      Issue.Kind := Kind;
      Issue.Problem := Trim(JsonStr(Obj, 'problem'));
      Issue.Also := Trim(JsonStr(Obj, 'also'));
      Issue.Proposal := Trim(JsonStr(Obj, 'proposal'));
      Issue.Proposal := StringReplace(Issue.Proposal, ' | ', #13#10, [rfReplaceAll]);
      Issue.Proposal := StringReplace(Issue.Proposal, '|', #13#10, [rfReplaceAll]);
      Issue.Proposal := StringReplace(Issue.Proposal, '\n', #10, [rfReplaceAll]);
      // a real line break in the JSON string: CRLF, as in VSS
      Issue.Proposal := StringReplace(StringReplace(Issue.Proposal, #13#10, #10, [rfReplaceAll]), #10, #13#10, [rfReplaceAll]);
      Issue.Checked := False;
      Issue.State := acsProposed;
      Issues.Add(Issue);
      // FEATURE (0.9.2): one subtitle asked: other proposals for it
      if Obj.GetValue('alternatives') is TJSONArray then
        AddAlternatives(TJSONArray(Obj.GetValue('alternatives')), Issue, Issues);
    end;
    Result := True;
  finally
    Seen.Free;
    Root.Free;
  end;
end;

// -----------------------------------------------------------------------------
// FEATURE: the views of the AI panel's tabs "Checks" and "History". They are
// panels (not windows): the AI panel can float in its own window or be
// anchored on the right of the main window, and they go with it. No Default
// or Cancel button: in the main window, Enter and Esc must stay its own.

type
  TAIChecksView = class(TPanel)
  private
    FLines : array[0..AI_LINE_COUNT - 1] of TCheckBox;
    FLineOK : array[0..AI_LINE_COUNT - 1] of Boolean;
    FAllowed : array[TAICheckKind] of Boolean;
    FTip : TLabel;
    FInstr : TEdit;
    FWholeBefore : Boolean;     // "Whole episode as context" before tu / vous ticked it
    FForcedWhole : Boolean;     // tu / vous has ticked it
    FInLineClick : Boolean;
    FScopeAll, FScopeSel : TRadioButton;
    FWhole : TCheckBox;
    FTM : TCheckBox;            // FEATURE (0.9.5): the TM of the series to the AI
    FSettingTM : Boolean;       // set by VSS (start, bench): no warning
    FTMSeries : TComboBox;      // FEATURE (0.9.5): the series, as at the top right
    FPerReq : TComboBox;
    FPerReqLabel : TLabel;
    FShorten : TComboBox;       // FEATURE (0.9.4): see AIChecksShortenMode
    FShortenLabel : TLabel;
    FOpt2 : TPanel;
    FRun, FStop, FStopNow, FApply, FGoTo, FAll, FNone : TButton;
    FFilter : TComboBox;
    FCount : TLabel;
    FStatus, FDetail : TMemo;
    FList : TListView;
    FTop, FBottom, FOpt : TPanel;
    FSplit : TSplitter;
    FInLayout : Boolean;
    FHost : TScrollBox;         // FIX (0.9.4): scrolls when the window is short
    FNeedH : Integer;           // the height under which it must scroll
    FInFit : Boolean;
    FIssues : TObjectList<TAICheckIssue>;   // owned by TMainForm
    FUpdating, FRunning : Boolean;
    FOnStart : TAIChecksStartProc;
    FOnStop : TAIChecksSimpleProc;
    FOnStopNow : TAIChecksSimpleProc;
    FOnGoTo : TAIChecksIndexProc;
    FOnApply : TAIChecksApplyProc;
    procedure RunClick(Sender : TObject);
    procedure LineClick(Sender : TObject);
    procedure InstrKeyPress(Sender : TObject; var Key : Char);
    procedure UpdateForced;
    procedure ShortenChange(Sender : TObject);
    procedure TMClick(Sender : TObject);
    procedure TMSeriesChange(Sender : TObject);
    procedure StopClick(Sender : TObject);
    procedure StopNowClick(Sender : TObject);
    procedure ApplyClick(Sender : TObject);
    procedure GoToClick(Sender : TObject);
    procedure AllClick(Sender : TObject);
    procedure NoneClick(Sender : TObject);
    procedure FilterChange(Sender : TObject);
    procedure ListDblClick(Sender : TObject);
    procedure ListItemChecked(Sender : TObject; Item : TListItem);
    procedure ListSelectItem(Sender : TObject; Item : TListItem; Selected : Boolean);
    procedure ListColumnDragged(Sender : TObject);
    function ColumnOrderNow : string;
    procedure Rebuild;
    procedure UpdateCount;
    procedure ShowDetail;
    function Shown(Issue : TAICheckIssue) : Boolean;
    procedure Layout;
    procedure HostResize(Sender : TObject);
    procedure FitHost;
  protected
    procedure Resize; override;
  public
    constructor CreateIn(AParent : TWinControl);
    destructor Destroy; override;
    procedure SetRunning(Running : Boolean);
  end;

  TAIHistoryView = class(TPanel)
  private
    FNote : TLabel;
    FList : TListView;
    FDetail : TMemo;
    FRestore, FClear : TButton;
    FTop : TPanel;
    FOnRestore : TAIHistoryRestoreProc;
    procedure ListSelectItem(Sender : TObject; Item : TListItem; Selected : Boolean);
    procedure RestoreClick(Sender : TObject);
    procedure ClearClick(Sender : TObject);
    function Selected : TAIHistoryEntry;
  protected
    procedure Resize; override;
  public
    constructor CreateIn(AParent : TWinControl);
    destructor Destroy; override;
    procedure Rebuild;
  end;

var
  GView : TAIChecksView = nil;
  GHistoryView : TAIHistoryView = nil;
  // the last order of the columns: the settings are saved when the app
  // closes, after the view is gone
  GColumnOrder : string = '';
  GShortenMode : Integer = 0;
  GHistory : TObjectList<TAIHistoryEntry> = nil;

const
  // FIX (0.9.5): the last 20 requests of each project (before: 500 in all)
  AI_HISTORY_MAX = 20;

function OneLine(const S : string) : string;
begin
  Result := StringReplace(StringReplace(Trim(S), #13#10, ' | ', [rfReplaceAll]), #10, ' | ', [rfReplaceAll]);
end;

// A read-only text with its own scroll bar, for texts that can be long.
function MakeTextBox(AOwner : TComponent; AParent : TWinControl) : TMemo;
begin
  Result := TMemo.Create(AOwner);
  Result.Parent := AParent;
  Result.ReadOnly := True;
  Result.WordWrap := True;
  Result.ScrollBars := ssVertical;
  Result.TabStop := False;
end;

// FIX (0.9.4): the height a word-wrapped label needs at this width (its
// height was fixed: the text was cut with large fonts or a narrow panel).
function WrapTextHeight(L : TLabel; W : Integer) : Integer;
var B : TBitmap;
    R : TRect;
begin
  B := TBitmap.Create;
  try
    B.Canvas.Font.Assign(L.Font);
    R := Rect(0, 0, Max(W, 20), 0);
    DrawText(B.Canvas.Handle, PChar(L.Caption), -1, R, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
    Result := R.Bottom + 2;
  finally
    B.Free;
  end;
end;

constructor TAIChecksView.CreateIn(AParent : TWinControl);
var PTop, PBottom, Opt : TPanel;
    K : TAICheckKind;
    Y, i, W, SY : Integer;
    Col : TListColumn;
    Split : TSplitter;
begin
  inherited Create(AParent);
  Parent := AParent;
  BevelOuter := bvNone;
  // built at a fixed size, then made to fill its tab (Align at the end): the
  // anchored controls follow its size from there
  W := 420;
  SetBounds(0, 0, W, 640);

  PTop := TPanel.Create(Self);
  PTop.Parent := Self;
  PTop.Align := alTop;
  PTop.BevelOuter := bvNone;
  PTop.Width := W;
  FTop := PTop;

  Y := 4;
  for K := Low(TAICheckKind) to High(TAICheckKind) do
    FAllowed[K] := True;
  for i := 0 to AI_LINE_COUNT - 1 do
  begin
    FLines[i] := TCheckBox.Create(Self);
    FLines[i].Parent := PTop;
    FLines[i].SetBounds(8, Y, W - 16, 20);
    FLines[i].Anchors := [akLeft, akTop, akRight];
    FLines[i].Caption := AI_LINE_TITLE[i];
    FLines[i].Hint := AI_LINE_HINT[i];
    FLines[i].ShowHint := True;
    FLines[i].Checked := i = AI_LINE_TRANSLATE;
    FLines[i].Tag := i;
    FLines[i].OnClick := LineClick;
    FLineOK[i] := True;
    Inc(Y, 22);
    // FEATURE (0.9.5): the Shorten choice right under its line (it was under
    // "Subtitles per request")
    if i = 1 then
    begin
      SY := Y;
      Inc(Y, 26);
    end;
  end;

  // FEATURE (0.9.2): each request sends the fixed part again
  FTip := TLabel.Create(Self);
  FTip.Parent := PTop;
  FTip.AutoSize := False;
  FTip.WordWrap := True;
  FTip.SetBounds(8, Y, W - 16, 30);
  FTip.Anchors := [akLeft, akTop, akRight];
  FTip.Font.Color := clGrayText;
  // FEATURE (0.9.4): said where it is seen: the AI only changes the text
  FTip.Caption := 'The AI only proposes text: it never changes the timing (start, end) or the number of ' +
    'subtitles. Each request sends the norms, the context sheet and the glossary again: select several ' +
    'subtitles at once rather than one request per subtitle. ' +
    // FEATURE (0.9.5): said for every line, not only for Translate the VO
    'One subtitle selected: several proposals to choose from (Preferences > AI > Proposals for one ' +
    'subtitle). Several subtitles: one proposal per problem.';
  Inc(Y, 32);

  Opt := TPanel.Create(Self);
  Opt.Parent := PTop;
  Opt.BevelOuter := bvNone;
  Opt.SetBounds(8, Y + 2, W - 16, 22);
  Opt.Anchors := [akLeft, akTop, akRight];
  FOpt := Opt;
  FScopeSel := TRadioButton.Create(Self);
  FScopeSel.Parent := Opt;
  FScopeSel.SetBounds(0, 0, 160, 20);
  // FIX (0.9.5): says what is checked; next to "AI reads the whole episode
  // each time" (what the AI reads), the names were too alike
  FScopeSel.Caption := 'Check the selection';
  FScopeSel.Checked := True;
  FScopeAll := TRadioButton.Create(Self);
  FScopeAll.Parent := Opt;
  FScopeAll.SetBounds(166, 0, 170, 20);
  FScopeAll.Caption := 'Check the whole episode';
  Inc(Y, 28);

  // FEATURE (0.9.2): the whole episode as context, and the size of a request
  FOpt2 := TPanel.Create(Self);
  FOpt2.Parent := PTop;
  FOpt2.BevelOuter := bvNone;
  FOpt2.SetBounds(8, Y, W - 16, 68);
  FOpt2.Anchors := [akLeft, akTop, akRight];
  FWhole := TCheckBox.Create(Self);
  FWhole.Parent := FOpt2;
  FWhole.SetBounds(0, 0, W - 16, 20);
  FWhole.Anchors := [akLeft, akTop, akRight];
  // FIX (0.9.5): "Whole episode as context" was read as "check the whole
  // episode"; it says now what it does
  FWhole.Caption := 'AI reads the whole episode each time (better, many tokens)';
  FWhole.Hint := 'Better: each request also sends the whole episode (every subtitle with its VO), ' +
    'so the AI sees the whole story'#13#10'while it checks: names, tu / vous, what comes later ' +
    'in the episode.'#13#10'What is checked does not change (the selection or the whole episode, ' +
    'above).'#13#10'It uses a lot of tokens: with a subscription, a good part of your ' +
    'quota, depending on your plan; with an API key, every token is paid.'#13#10'Off by default, and off ' +
    'again each time VSS starts.';
  FWhole.ShowHint := True;
  // FEATURE (0.9.5): the names, terms and places of the Translation Memory
  // (TM, top right) for the series chosen there, with the glossary
  FTM := TCheckBox.Create(Self);
  FTM.Parent := FOpt2;
  FTM.SetBounds(0, 22, 124, 20);
  FTM.Caption := 'AI gets the TM of:';
  FTM.Hint := 'Sends to the AI, with the glossary, what the Translation Memory (TM) has for the series ' +
    'chosen in the list next to it:'#13#10'its Nomenclature (names), its Terminology (terms) and the ' +
    'Toponyms (places), only those found in the VO of this episode.'#13#10'The AI follows them, even ' +
    'when one looks wrong to it (it says why in the Problem column). Few tokens.';
  FTM.ShowHint := True;
  FTM.OnClick := TMClick;
  FTMSeries := TComboBox.Create(Self);
  FTMSeries.Parent := FOpt2;
  FTMSeries.Style := csDropDownList;
  FTMSeries.SetBounds(126, 21, 200, 22);
  FTMSeries.Items.Add('(no series)');
  FTMSeries.ItemIndex := 0;
  FTMSeries.Hint := 'The series of the Translation Memory: the same as the list at the top right, next to TM ' +
    '(choosing it here or there changes both).'#13#10'Kept with the project: chosen again when the project ' +
    'is opened. To make a series: the "..." button at the top right.';
  FTMSeries.ShowHint := True;
  FTMSeries.OnChange := TMSeriesChange;
  FPerReqLabel := TLabel.Create(Self);
  FPerReqLabel.Parent := FOpt2;
  FPerReqLabel.SetBounds(0, 47, 140, 20);
  FPerReqLabel.Caption := 'Subtitles per request:';
  FPerReq := TComboBox.Create(Self);
  FPerReq.Parent := FOpt2;
  FPerReq.Style := csDropDownList;
  FPerReq.SetBounds(144, 44, 70, 22);
  FPerReq.Items.CommaText := '40,80,150,300';
  FPerReq.ItemIndex := 0;
  FPerReq.Hint := 'How many subtitles the AI checks in one request (40 by default).'#13#10 +
    'More: fewer requests, so less of your plan, above all with the whole episode as context;'#13#10 +
    'but in a long list the AI may miss more, and each answer takes longer.';
  FPerReq.ShowHint := True;
  FPerReqLabel.Hint := FPerReq.Hint;
  FPerReqLabel.ShowHint := True;
  // FEATURE (0.9.4): Shorten: which subtitles read too fast
  FShortenLabel := TLabel.Create(Self);
  FShortenLabel.Parent := PTop;
  FShortenLabel.SetBounds(28, SY + 3, 40, 20);
  FShortenLabel.Caption := 'Until:';
  FShorten := TComboBox.Create(Self);
  FShorten.Parent := PTop;
  FShorten.Style := csDropDownList;
  FShorten.SetBounds(70, SY, 300, 22);
  FShorten.Items.Add('No more Speed errors');
  for i := 1 to 4 do
    FShorten.Items.Add('No more ' + AI_SHORTEN_LEVEL_NAME[i]);
  FShorten.ItemIndex := GShortenMode;
  FShorten.Hint := 'How far the Shorten line shortens the subtitles read too fast (the names ' +
    'are those VSS gives the reading speed, RS, in the Rating column):'#13#10 +
    '- No more Speed errors: the subtitles the Speed check of the preset reports, shortened just enough ' +
    'for it to report nothing (SW4: from Fast, acceptable, RS 31, so down under RS 31; SW2 and SW3: from ' +
    'TOO FAST!, RS 35; Italian and Greek: TOO FAST! or over 30 characters per second);'#13#10 +
    '- No more TOO FAST! (RS 35 and more), Fast, acceptable (31 to 35), A bit fast (27 to 31) or Good ' +
    '(23 to 27): every subtitle in that level or above, just enough to go under it.'#13#10 +
    'The AI shortens only if it can without losing the meaning or making it harder to understand: ' +
    'otherwise it proposes the shortest wording that keeps them, or nothing.'#13#10 +
    'Subtitles too long for their lines are shortened in all cases. One subtitle asked alone follows this ' +
    'choice too; one already slow (under the lengthening target of Preferences > Subtitle) is shortened ' +
    'a little, as asked.';
  FShorten.ShowHint := True;
  FShorten.OnChange := ShortenChange;
  FShortenLabel.Hint := FShorten.Hint;
  FShortenLabel.ShowHint := True;
  Inc(Y, 50);

  // FEATURE (0.9.2): the instruction of the former "This subtitle" tab
  FInstr := TEdit.Create(Self);
  FInstr.Parent := PTop;
  FInstr.SetBounds(8, Y, W - 16, 22);
  FInstr.Anchors := [akLeft, akTop, akRight];
  FInstr.TextHint := 'Instruction (optional), e.g. shorter, he says vous to her, it is ironic';
  FInstr.Hint := 'Optional: what you want for these subtitles ("shorter", "he says vous to her", ' +
    '"it is a pun on..."). Enter asks.'#13#10'Only about the subtitles: anything else is refused.';
  FInstr.ShowHint := True;
  FInstr.OnKeyPress := InstrKeyPress;
  Inc(Y, 28);

  FRun := TButton.Create(Self);
  FRun.Parent := PTop;
  FRun.SetBounds(8, Y, 90, 26);
  FRun.Caption := 'Ask';
  FRun.Hint := 'The AI chosen above reads the subtitles with the VO, its SDH, the context sheet, ' +
    'the glossary and the norms of the preset.'#13#10'Nothing changes until you tick proposals and ' +
    'click "Apply the ticked" (one Undo). Only the text can change, never the timing.';
  FRun.ShowHint := True;
  FRun.OnClick := RunClick;
  FStop := TButton.Create(Self);
  FStop.Parent := PTop;
  FStop.SetBounds(104, Y, 150, 26);
  FStop.Caption := 'Stop after this request';
  FStop.Enabled := False;
  FStop.OnClick := StopClick;
  // FEATURE (0.9.4): stop the request in progress at once
  FStopNow := TButton.Create(Self);
  FStopNow.Parent := PTop;
  FStopNow.SetBounds(260, Y, 80, 26);
  FStopNow.Caption := 'Stop now';
  FStopNow.Hint := 'Stops the request in progress at once: its answer is lost, the proposals ' +
    'already received stay.'#13#10'The AI may still count the tokens it used until then.';
  FStopNow.ShowHint := True;
  FStopNow.Enabled := False;
  FStopNow.OnClick := StopNowClick;
  Inc(Y, 32);

  // FEATURE: the status and the run information (date, time taken, model,
  // quota) can be long: a text with its own scroll bar.
  FStatus := MakeTextBox(Self, PTop);
  FStatus.SetBounds(8, Y, W - 16, 92);
  FStatus.Anchors := [akLeft, akTop, akRight];
  Inc(Y, 96);
  PTop.Height := Y;

  PBottom := TPanel.Create(Self);
  PBottom.Parent := Self;
  PBottom.Align := alBottom;
  PBottom.BevelOuter := bvNone;
  PBottom.Width := W;
  PBottom.Height := 66;
  FBottom := PBottom;

  FFilter := TComboBox.Create(Self);
  FFilter.Parent := PBottom;
  FFilter.Style := csDropDownList;
  FFilter.SetBounds(8, 6, W - 150, 24);
  FFilter.Anchors := [akLeft, akTop, akRight];
  FFilter.Items.Add('Show: all');
  for i := 0 to AI_LINE_COUNT - 1 do
    FFilter.Items.Add('Show: ' + AI_LINE_TITLE[i]);
  FFilter.ItemIndex := 0;
  FFilter.Hint := 'Only hides or shows rows: what is ticked stays ticked.';
  FFilter.ShowHint := True;
  FFilter.OnChange := FilterChange;
  FCount := TLabel.Create(Self);
  FCount.Parent := PBottom;
  FCount.AutoSize := False;
  FCount.SetBounds(W - 136, 9, 128, 20);
  FCount.Anchors := [akTop, akRight];
  FCount.Alignment := taRightJustify;

  FAll := TButton.Create(Self);
  FAll.Parent := PBottom;
  FAll.SetBounds(8, 36, 70, 26);
  FAll.Caption := 'Tick all';
  FAll.Hint := 'Ticks the first proposal of each subtitle, shown or not (only one per subtitle can be applied).';
  FAll.ShowHint := True;
  FAll.OnClick := AllClick;
  FNone := TButton.Create(Self);
  FNone.Parent := PBottom;
  FNone.SetBounds(82, 36, 74, 26);
  FNone.Caption := 'Untick all';
  FNone.Hint := 'Unticks every proposal, shown or not.';
  FNone.ShowHint := True;
  FNone.OnClick := NoneClick;
  FGoTo := TButton.Create(Self);
  FGoTo.Parent := PBottom;
  FGoTo.SetBounds(160, 36, 64, 26);
  FGoTo.Caption := 'Go to';
  FGoTo.Hint := 'Selects the subtitle of this row in the list (or double-click the row).';
  FGoTo.ShowHint := True;
  FGoTo.OnClick := GoToClick;
  FApply := TButton.Create(Self);
  FApply.Parent := PBottom;
  FApply.SetBounds(W - 128, 36, 120, 26);
  FApply.Anchors := [akTop, akRight];
  FApply.Caption := 'Apply the ticked';
  FApply.Hint := 'Puts the ticked proposals in the subtitles (one Undo). Only their text changes: never ' +
    'their timing (start, end), and no subtitle is added, merged or removed.';
  FApply.ShowHint := True;
  FApply.OnClick := ApplyClick;

  // The whole problem, text and proposal of the selected row: the columns
  // are cut when the panel is narrow.
  FDetail := MakeTextBox(Self, Self);
  FDetail.Align := alBottom;
  FDetail.Height := 96;
  Split := TSplitter.Create(Self);
  Split.Parent := Self;
  Split.Align := alBottom;
  Split.Height := 4;
  Split.MinSize := 40;
  Split.Top := FDetail.Top - Split.Height;
  FSplit := Split;

  FList := TListView.Create(Self);
  FList.Parent := Self;
  FList.Align := alClient;
  FList.ViewStyle := vsReport;
  FList.Checkboxes := True;
  FList.RowSelect := True;
  FList.ReadOnly := True;
  FList.HideSelection := False;
  FList.OnDblClick := ListDblClick;
  FList.OnItemChecked := ListItemChecked;
  FList.OnSelectItem := ListSelectItem;
  // FEATURE (0.9.4): the columns can be moved by dragging their title
  FList.FullDrag := True;
  FList.OnColumnDragged := ListColumnDragged;
  // FIX (0.9.4): the subtitle as it is, then the proposal, then the problem
  // (before: Proposal, Problem, Now)
  for i := 0 to 5 do
  begin
    Col := FList.Columns.Add;
    case i of
      0 : begin Col.Caption := '#'; Col.Width := 64; end;
      1 : begin Col.Caption := 'Check'; Col.Width := 96; end;
      2 : begin Col.Caption := 'Current subtitle'; Col.Width := 240; end;
      3 : begin Col.Caption := 'Proposal'; Col.Width := 260; end;
      4 : begin Col.Caption := 'Problem'; Col.Width := 220; end;
      5 : begin Col.Caption := 'RS now > after'; Col.Width := 100; end;
    end;
    // FIX (0.9.5): a column dragged down to nothing disappeared, with no
    // way to get it back; it now stops at this width when released
    Col.MinWidth := 40;
  end;
  Align := alClient;
  UpdateForced;
  Layout;
end;

procedure TAIChecksView.Resize;
begin
  inherited;
  Layout;
  FitHost;
end;

// FIX (0.9.4): the view fills its tab; when the tab is too short for the
// options, the list and its buttons, it keeps the height it needs and the
// tab scrolls (before, the list went out of sight, under the buttons).
procedure TAIChecksView.HostResize(Sender : TObject);
begin
  FitHost;
end;

procedure TAIChecksView.FitHost;
var H : Integer;
begin
  if FInFit or not Assigned(FHost) then
    Exit;
  FInFit := True;
  try
    if Width <> FHost.ClientWidth then
      Width := FHost.ClientWidth;
    H := FHost.ClientHeight;
    if H < FNeedH then
      H := FNeedH;
    if Height <> H then
      Height := H;
  finally
    FInFit := False;
  end;
end;

// FIX: the panel can be narrow (anchored) or short (its own window): the
// scope choices and the buttons go on more rows when they do not fit side
// by side; when the height is short, the status text gets smaller, then the
// detail box under the list is hidden, so the list always keeps some room.
procedure TAIChecksView.Layout;
const
  LIST_MIN = 90;
  STATUS_MAX = 92;
  STATUS_MIN = 44;
var W, Y, BW, StatusH, Room, DetailH, i : Integer;
    WantDetail : Boolean;
begin
  if FInLayout or not Assigned(FList) then
    Exit;
  FInLayout := True;
  DisableAlign;
  try
    W := ClientWidth;
    // FIX (0.9.4): every width set here (the anchors gave widths wider than
    // the panel once it had been resized: text cut on the right), and the
    // tip as high as its text needs.
    for i := 0 to AI_LINE_COUNT - 1 do
      FLines[i].Width := W - 16;
    FTip.Width := W - 16;
    FTip.Height := WrapTextHeight(FTip, W - 16);
    FOpt.SetBounds(8, FTip.Top + FTip.Height + 2, W - 16, FOpt.Height);
    FOpt2.Width := W - 16;
    FWhole.Width := FOpt2.ClientWidth;
    FTMSeries.Width := Max(80, Min(240, FOpt2.ClientWidth - FTMSeries.Left));
    FShorten.Width := Max(120, Min(300, W - 8 - FShorten.Left));
    // the list open: its names whole, even when the panel is narrow
    if FShorten.HandleAllocated then
      SendMessage(FShorten.Handle, CB_SETDROPPEDWIDTH, 340, 0);
    FFilter.Width := Max(60, W - 150);
    FCount.Left := W - 136;
    // scope: side by side, or one under the other
    if FOpt.ClientWidth < FScopeSel.Width + 6 + FScopeAll.Width then
    begin
      FScopeAll.SetBounds(0, 22, 170, 20);
      FOpt.Height := 44;
    end
    else
    begin
      FScopeAll.SetBounds(166, 0, 170, 20);
      FOpt.Height := 22;
    end;
    FOpt2.Top := FOpt.Top + FOpt.Height + 2;
    Y := FOpt2.Top + FOpt2.Height + 4;
    FInstr.SetBounds(8, Y, W - 16, FInstr.Height);
    Inc(Y, FInstr.Height + 6);
    FRun.Top := Y;
    FStop.Top := Y;
    // "Stop now" on the same row when it fits, else under "Stop after this request"
    if W >= 8 + 90 + 6 + 150 + 6 + 80 + 8 then
      FStopNow.SetBounds(260, Y, 80, 26)
    else
    begin
      Inc(Y, 30);
      FStopNow.SetBounds(104, Y, 80, 26);
    end;
    Inc(Y, 32);

    // buttons under the list: "Go to" and "Apply the ticked" on a row of
    // their own when the four do not fit
    BW := W;
    if BW < 8 + 70 + 4 + 74 + 4 + 64 + 8 + 120 + 8 then
    begin
      FGoTo.SetBounds(8, 66, 64, 26);
      FApply.SetBounds(BW - 128, 66, 120, 26);
      FBottom.Height := 96;
    end
    else
    begin
      FGoTo.SetBounds(160, 36, 64, 26);
      FApply.SetBounds(BW - 128, 36, 120, 26);
      FBottom.Height := 66;
    end;

    // the least height: the options, the smallest status text, the list
    // (LIST_MIN) and its buttons; under it the tab scrolls (FitHost)
    FNeedH := Y + STATUS_MIN + 4 + LIST_MIN + FBottom.Height;
    // height: the list first, then the status text, then the detail box
    DetailH := FDetail.Height + FSplit.Height;
    Room := ClientHeight - Y - 4 - FBottom.Height - LIST_MIN;
    StatusH := STATUS_MAX;
    if Room < STATUS_MAX + DetailH then
      StatusH := Room - DetailH;
    if StatusH < STATUS_MIN then
      StatusH := STATUS_MIN;
    if StatusH > STATUS_MAX then
      StatusH := STATUS_MAX;
    FStatus.SetBounds(8, Y, W - 16, StatusH);
    Inc(Y, StatusH + 4);
    FTop.Height := Y;
    WantDetail := Room - StatusH >= DetailH;
    if WantDetail <> FDetail.Visible then
    begin
      if WantDetail then
      begin
        // back above the buttons, the splitter above it
        FDetail.Top := FBottom.Top - FDetail.Height;
        FDetail.Visible := True;
        FSplit.Top := FDetail.Top - FSplit.Height;
        FSplit.Visible := True;
      end
      else
      begin
        FSplit.Visible := False;
        FDetail.Visible := False;
      end;
    end;
  finally
    EnableAlign;
    FInLayout := False;
  end;
end;

destructor TAIChecksView.Destroy;
begin
  if GView = Self then
    GView := nil;
  inherited;
end;

function TAIChecksView.ColumnOrderNow : string;
var i : Integer;
begin
  Result := '';
  for i := 0 to FList.Columns.Count - 1 do
  begin
    if i > 0 then
      Result := Result + ',';
    Result := Result + IntToStr(FList.Columns[i].OrderTag);
  end;
end;

procedure TAIChecksView.ListColumnDragged(Sender : TObject);
begin
  GColumnOrder := ColumnOrderNow;
end;

procedure TAIChecksView.SetRunning(Running : Boolean);
var i : Integer;
begin
  FRunning := Running;
  FRun.Enabled := not Running;
  FStop.Enabled := Running;
  FStopNow.Enabled := Running;
  for i := 0 to AI_LINE_COUNT - 1 do
    FLines[i].Enabled := FLineOK[i] and not Running;
  FInstr.Enabled := not Running;
  FApply.Enabled := not Running;
  UpdateForced;
end;

// FEATURE (0.9.2): "Translate the VO" is alone and on one subtitle; "tu /
// vous" always has the whole episode as context (FIX 0.9.5: on the selection
// or the whole episode, as chosen).
procedure TAIChecksView.LineClick(Sender : TObject);
var i, L : Integer;
begin
  if FInLineClick then
    Exit;
  FInLineClick := True;
  try
    L := TCheckBox(Sender).Tag;
    if TCheckBox(Sender).Checked then
    begin
      if L = AI_LINE_TRANSLATE then
      begin
        for i := 0 to AI_LINE_COUNT - 1 do
          if i <> AI_LINE_TRANSLATE then
            FLines[i].Checked := False;
      end
      else
        FLines[AI_LINE_TRANSLATE].Checked := False;
    end;
  finally
    FInLineClick := False;
  end;
  UpdateForced;
end;

procedure TAIChecksView.UpdateForced;
var Translate, Address : Boolean;
begin
  if not Assigned(FWhole) then
    Exit;
  Translate := FLines[AI_LINE_TRANSLATE].Checked and FLineOK[AI_LINE_TRANSLATE];
  Address := FLines[AI_LINE_ADDRESS].Checked and FLineOK[AI_LINE_ADDRESS];
  if Address then
  begin
    if not FForcedWhole then
    begin
      FWholeBefore := FWhole.Checked;
      FForcedWhole := True;
    end;
    // FIX (0.9.5): the AI reads the whole episode, but what is checked is
    // still chosen (before, the whole episode, for every line ticked)
    FWhole.Checked := True;
  end
  else
  begin
    // tu / vous unticked: "Whole episode as context" as it was before
    if FForcedWhole then
    begin
      FWhole.Checked := FWholeBefore;
      FForcedWhole := False;
    end;
    if Translate then
      FScopeSel.Checked := True;
  end;
  FScopeSel.Enabled := not FRunning;
  FScopeAll.Enabled := not FRunning and not Translate;
  FWhole.Enabled := not FRunning and not Address and not Translate;
  FTM.Enabled := not FRunning;
  FTMSeries.Enabled := not FRunning;
  FPerReq.Enabled := not FRunning and not Translate;
  FPerReqLabel.Enabled := FPerReq.Enabled;
  FShorten.Enabled := not FRunning and FLines[1].Checked and FLineOK[1];
  FShortenLabel.Enabled := FShorten.Enabled;
end;

// FEATURE (0.9.5): ticked by the user: the AI follows the TM even when an
// entry looks wrong to it
procedure TAIChecksView.TMClick(Sender : TObject);
begin
  if FSettingTM or not FTM.Checked then
    Exit;
  MessageBox(GetParentForm(Self).Handle, PChar('The AI will follow the Translation Memory of the series even when ' +
    'an entry looks wrong to it (a name translated by mistake, for example): the TM wins over the context ' +
    'sheet and the glossary.'#13#10#13#10'When an entry looks wrong, the AI still proposes it, and says why ' +
    'in the Problem column.'#13#10#13#10'Tick it only if the TM of this series is reliable.'),
    'AI gets the TM of the series', MB_OK or MB_ICONWARNING);
end;

// FEATURE (0.9.5): a series chosen here: as at the top right
procedure TAIChecksView.TMSeriesChange(Sender : TObject);
begin
  if FSettingTM or not Assigned(AIChecksOnTMSeries) then
    Exit;
  if FTMSeries.ItemIndex <= 0 then
    AIChecksOnTMSeries('')
  else
    AIChecksOnTMSeries(FTMSeries.Text);
end;

procedure TAIChecksView.ShortenChange(Sender : TObject);
begin
  if FShorten.ItemIndex >= 0 then
    GShortenMode := FShorten.ItemIndex;
end;

procedure TAIChecksView.InstrKeyPress(Sender : TObject; var Key : Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    if FRun.Enabled then
      RunClick(FRun);
  end;
end;

procedure TAIChecksView.RunClick(Sender : TObject);
var K : TAICheckKind;
    Kinds : TAICheckKinds;
    Err : string;
    i : Integer;
begin
  Kinds := [];
  for i := 0 to AI_LINE_COUNT - 1 do
    if FLineOK[i] and FLines[i].Checked then
      for K in AI_LINE_KINDS[i] do
        if FAllowed[K] then
          Include(Kinds, K);
  if Kinds = [] then
  begin
    MessageBox(GetParentForm(Self).Handle, 'Tick at least one line.', 'Translate / check',
      MB_OK or MB_ICONINFORMATION);
    Exit;
  end;
  if not Assigned(FOnStart) then
    Exit;
  Err := FOnStart(Kinds, FScopeSel.Checked);
  if Err <> '' then
    MessageBox(GetParentForm(Self).Handle, PChar(Err), 'Translate / check', MB_OK or MB_ICONWARNING);
end;

procedure TAIChecksView.StopClick(Sender : TObject);
begin
  FStop.Enabled := False;
  if Assigned(FOnStop) then
    FOnStop();
end;

procedure TAIChecksView.StopNowClick(Sender : TObject);
begin
  FStop.Enabled := False;
  FStopNow.Enabled := False;
  if Assigned(FOnStopNow) then
    FOnStopNow();
end;

function TAIChecksView.Shown(Issue : TAICheckIssue) : Boolean;
begin
  Result := (FFilter.ItemIndex <= 0) or (Issue.Kind in AI_LINE_KINDS[FFilter.ItemIndex - 1]);
end;

procedure TAIChecksView.Rebuild;
var i, TopIdx, NewTop, H : Integer;
    Issue, SelIssue, TopIssue, FocIssue : TAICheckIssue;
    Item, SelItem, FocItem : TListItem;
    S : string;
begin
  // FIX (0.9.4): new results while the list is being read: the selected row
  // and the rows on screen stay where they were (before, the list went back
  // to the top and lost the selection each time the AI answered)
  SelIssue := nil;
  FocIssue := nil;
  TopIssue := nil;
  if Assigned(FList.Selected) then
    SelIssue := TAICheckIssue(FList.Selected.Data);
  if Assigned(FList.ItemFocused) then
    FocIssue := TAICheckIssue(FList.ItemFocused.Data);
  if Assigned(FList.TopItem) then
    TopIssue := TAICheckIssue(FList.TopItem.Data);
  SelItem := nil;
  FocItem := nil;
  TopIdx := -1;
  FUpdating := True;
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    if Assigned(FIssues) then
      for i := 0 to FIssues.Count - 1 do
      begin
        Issue := FIssues[i];
        if not Shown(Issue) then
          Continue;
        Item := FList.Items.Add;
        Item.Data := Issue;
        if Issue = SelIssue then
          SelItem := Item;
        if Issue = FocIssue then
          FocItem := Item;
        if Issue = TopIssue then
          TopIdx := Item.Index;
        Item.Caption := IntToStr(Issue.SubIndex + 1);
        case Issue.State of
          acsApplied : Item.Caption := Item.Caption + ' (applied)';
          acsChanged : Item.Caption := Item.Caption + ' (changed since)';
        end;
        if Issue.CheckLabel <> '' then
          Item.SubItems.Add(Issue.CheckLabel)
        else
          Item.SubItems.Add(AI_CHECK_KEY[Issue.Kind]);
        Item.SubItems.Add(OneLine(Issue.OldText));
        if Issue.Proposal = '' then
          Item.SubItems.Add('(no proposal)')
        else
          Item.SubItems.Add(OneLine(Issue.Proposal));
        Item.SubItems.Add(Issue.Problem);
        S := FormatFloat('0', AICheckRS(Issue.OldText, Issue.Duration));
        if Issue.Proposal <> '' then
          S := S + ' > ' + FormatFloat('0', AICheckRS(Issue.Proposal, Issue.Duration));
        Item.SubItems.Add(S);
        Item.Checked := Issue.Checked;
      end;
    if Assigned(SelItem) then
      SelItem.Selected := True;
    if Assigned(FocItem) then
      FocItem.Focused := True;
  finally
    FList.Items.EndUpdate;
    FUpdating := False;
  end;
  // the same row at the top as before
  if (TopIdx > 0) and (FList.Items.Count > 0) and Assigned(FList.TopItem) then
  begin
    H := FList.Items[0].DisplayRect(drBounds).Height;
    NewTop := FList.TopItem.Index;
    if (H > 0) and (NewTop <> TopIdx) then
      FList.Scroll(0, (TopIdx - NewTop) * H);
  end;
  UpdateCount;
  ShowDetail;
end;

procedure TAIChecksView.ShowDetail;
var Issue : TAICheckIssue;
    S : string;
begin
  if not Assigned(FList.Selected) or not Assigned(FList.Selected.Data) then
  begin
    FDetail.Text := '';
    Exit;
  end;
  Issue := TAICheckIssue(FList.Selected.Data);
  S := Format('#%d  %s', [Issue.SubIndex + 1, AI_CHECK_TITLE[Issue.Kind]]);
  case Issue.State of
    acsApplied : S := S + '  (applied)';
    acsChanged : S := S + '  (the subtitle changed since the check)';
  end;
  S := S + #13#10 + 'Current: ' + OneLine(Issue.OldText) + #13#10 + 'Problem: ' + Issue.Problem;
  if Issue.Proposal = '' then
    S := S + #13#10 + 'Proposal: (none)'
  else
    S := S + #13#10 + 'Proposal: ' + OneLine(Issue.Proposal);
  S := S + #13#10 + 'Reading speed: ' + FormatFloat('0', AICheckRS(Issue.OldText, Issue.Duration));
  if Issue.Proposal <> '' then
    S := S + ' > ' + FormatFloat('0', AICheckRS(Issue.Proposal, Issue.Duration));
  FDetail.Text := S;
end;

procedure TAIChecksView.ListSelectItem(Sender : TObject; Item : TListItem; Selected : Boolean);
begin
  ShowDetail;
end;

procedure TAIChecksView.UpdateCount;
var i, Ticked, Total : Integer;
begin
  Ticked := 0;
  Total := 0;
  if Assigned(FIssues) then
    for i := 0 to FIssues.Count - 1 do
      if FIssues[i].State = acsProposed then
      begin
        Inc(Total);
        if FIssues[i].Checked then
          Inc(Ticked);
      end;
  FCount.Caption := Format('%d ticked / %d', [Ticked, Total]);
  FCount.Hint := Format('%d proposals ticked, of %d still to apply or not', [Ticked, Total]);
  FCount.ShowHint := True;
end;

procedure TAIChecksView.ListItemChecked(Sender : TObject; Item : TListItem);
var Issue : TAICheckIssue;
    i : Integer;
begin
  if FUpdating or not Assigned(Item) or not Assigned(Item.Data) then
    Exit;
  Issue := TAICheckIssue(Item.Data);
  // applied, changed since or without a proposal: cannot be ticked
  if Item.Checked and ((Issue.State <> acsProposed) or (Issue.Proposal = '')) then
  begin
    FUpdating := True;
    Item.Checked := False;
    FUpdating := False;
  end;
  Issue.Checked := Item.Checked;
  // FEATURE (0.9.2): each proposal is the whole new text of its subtitle:
  // ticking one unticks the others of the same subtitle
  if Issue.Checked and Assigned(FIssues) then
  begin
    for i := 0 to FIssues.Count - 1 do
      if (FIssues[i] <> Issue) and (FIssues[i].SubIndex = Issue.SubIndex) then
        FIssues[i].Checked := False;
    FUpdating := True;
    try
      for i := 0 to FList.Items.Count - 1 do
        if Assigned(FList.Items[i].Data) and (TAICheckIssue(FList.Items[i].Data) <> Issue) and
          (TAICheckIssue(FList.Items[i].Data).SubIndex = Issue.SubIndex) then
          FList.Items[i].Checked := False;
    finally
      FUpdating := False;
    end;
  end;
  UpdateCount;
end;

procedure TAIChecksView.AllClick(Sender : TObject);
var i : Integer;
    Done : TList<Integer>;
begin
  // the first proposal of each subtitle (only one can be applied)
  Done := TList<Integer>.Create;
  try
    if Assigned(FIssues) then
      for i := 0 to FIssues.Count - 1 do
      begin
        FIssues[i].Checked := (FIssues[i].State = acsProposed) and (FIssues[i].Proposal <> '') and
          not Done.Contains(FIssues[i].SubIndex);
        if FIssues[i].Checked then
          Done.Add(FIssues[i].SubIndex);
      end;
  finally
    Done.Free;
  end;
  Rebuild;
end;

procedure TAIChecksView.NoneClick(Sender : TObject);
var i : Integer;
begin
  if Assigned(FIssues) then
    for i := 0 to FIssues.Count - 1 do
      FIssues[i].Checked := False;
  Rebuild;
end;

procedure TAIChecksView.FilterChange(Sender : TObject);
begin
  Rebuild;
end;

procedure TAIChecksView.GoToClick(Sender : TObject);
begin
  if Assigned(FList.Selected) and Assigned(FList.Selected.Data) and Assigned(FOnGoTo) then
    FOnGoTo(TAICheckIssue(FList.Selected.Data).SubIndex);
end;

procedure TAIChecksView.ListDblClick(Sender : TObject);
begin
  GoToClick(Sender);
end;

procedure TAIChecksView.ApplyClick(Sender : TObject);
var L : TList<TAICheckIssue>;
    i : Integer;
    Msg : string;
begin
  if not Assigned(FIssues) or not Assigned(FOnApply) then
    Exit;
  L := TList<TAICheckIssue>.Create;
  try
    for i := 0 to FIssues.Count - 1 do
      if FIssues[i].Checked and (FIssues[i].State = acsProposed) and (FIssues[i].Proposal <> '') then
        L.Add(FIssues[i]);
    if L.Count = 0 then
    begin
      MessageBox(GetParentForm(Self).Handle, 'Tick the proposals to apply first.', 'Translate / check',
        MB_OK or MB_ICONINFORMATION);
      Exit;
    end;
    Msg := FOnApply(L);
  finally
    L.Free;
  end;
  if Assigned(GView) then
    Rebuild;
  if Msg <> '' then
    MessageBox(GetParentForm(Self).Handle, PChar(Msg), 'Translate / check', MB_OK or MB_ICONINFORMATION);
end;

// -----------------------------------------------------------------------------

procedure AIChecksCreateView(Parent : TWinControl; const OnStart : TAIChecksStartProc;
  const OnStop : TAIChecksSimpleProc; const OnGoTo : TAIChecksIndexProc; const OnApply : TAIChecksApplyProc);
var Host : TScrollBox;
begin
  if Assigned(GView) then
    Exit;
  // FIX (0.9.4): in a scroll box, so a short window scrolls instead of
  // hiding the list
  Host := TScrollBox.Create(Parent);
  Host.Parent := Parent;
  Host.Align := alClient;
  Host.BorderStyle := bsNone;
  Host.HorzScrollBar.Visible := False;
  Host.VertScrollBar.Tracking := True;
  GView := TAIChecksView.CreateIn(Host);
  GView.Align := alNone;
  GView.SetBounds(0, 0, Host.ClientWidth, Host.ClientHeight);
  GView.FHost := Host;
  Host.OnResize := GView.HostResize;
  GView.FitHost;
  GView.FOnStart := OnStart;
  GView.FOnStop := OnStop;
  GView.FOnGoTo := OnGoTo;
  GView.FOnApply := OnApply;
end;

procedure AIChecksSetStopNow(const OnStopNow : TAIChecksSimpleProc);
begin
  if Assigned(GView) then
    GView.FOnStopNow := OnStopNow;
end;

procedure AIChecksSetAvailable(const LangCode : string; HasVO, HasContext, HasSdh : Boolean; RsTarget : Double);
var K : TAICheckKind;
    i : Integer;
    Note : array[0..AI_LINE_COUNT - 1] of string;
begin
  if not Assigned(GView) or GView.FRunning then
    Exit;
  for K := Low(TAICheckKind) to High(TAICheckKind) do
    GView.FAllowed[K] := True;
  for i := 0 to AI_LINE_COUNT - 1 do
    Note[i] := '';
  if not HasVO then
  begin
    for K in [ackMeaning, ackWordplay, ackTranslate] do
      GView.FAllowed[K] := False;
    // FEATURE (0.9.5): with a VO SDH, says where to make the VO
    if HasSdh then
      Note[AI_LINE_TRANSLATE] := ' - needs the VO: "Make the VO" at the top'
    else
      Note[AI_LINE_TRANSLATE] := ' - needs the VO (Project Properties)';
    Note[2] := ' - spelling and grammar only: no VO';
    Note[5] := Note[AI_LINE_TRANSLATE];
  end;
  if RsTarget <= 0 then
  begin
    GView.FAllowed[ackTooFast] := False;
    Note[1] := ' - too long only: the preset has no target reading speed';
  end;
  if not HasContext then
    Note[3] := ' - no context sheet yet: against the VO only';
  if SameText(LangCode, 'EN') then
  begin
    GView.FAllowed[ackAddress] := False;
    Note[AI_LINE_ADDRESS] := ' - not for English';
  end
  else if not HasSdh then
  begin
    GView.FAllowed[ackAddress] := False;
    Note[AI_LINE_ADDRESS] := ' - needs the VO SDH (load it at the top)';
  end;
  for i := 0 to AI_LINE_COUNT - 1 do
  begin
    GView.FLineOK[i] := False;
    for K in AI_LINE_KINDS[i] do
      if GView.FAllowed[K] then
        GView.FLineOK[i] := True;
    if i = AI_LINE_ADDRESS then
      GView.FLines[i].Caption := AIAddressPair(LangCode) + ' (AI reads the whole episode)' + Note[i]
    // FIX (0.9.4): with no VO, the title no longer speaks of the VO
    else if (i = 2) and not HasVO then
      GView.FLines[i].Caption := 'Proofread: spelling and grammar only (no VO, so not the meaning)'
    else
      GView.FLines[i].Caption := AI_LINE_TITLE[i] + Note[i];
    if not GView.FLineOK[i] then
      GView.FLines[i].Checked := False;
    GView.FLines[i].Enabled := GView.FLineOK[i];
  end;
  GView.UpdateForced;
end;

function AIChecksInstruction : string;
begin
  Result := '';
  if Assigned(GView) then
    Result := Trim(GView.FInstr.Text);
end;

procedure AIChecksSetInstruction(const S : string);
begin
  if Assigned(GView) then
    GView.FInstr.Text := S;
end;

procedure AIChecksAskSelected;
begin
  if not Assigned(GView) or GView.FRunning or not GView.FRun.Enabled then
    Exit;
  if GView.FScopeSel.Enabled then
    GView.FScopeSel.Checked := True;
  GView.RunClick(GView.FRun);
end;

procedure AIChecksProgress(const Status : string; Running : Boolean);
begin
  if not Assigned(GView) then
    Exit;
  GView.FStatus.Text := Status;
  GView.SetRunning(Running);
end;

procedure AIChecksSetIssues(Issues : TObjectList<TAICheckIssue>);
begin
  if not Assigned(GView) then
    Exit;
  GView.FIssues := Issues;
  GView.Rebuild;
end;

function AIChecksColumnOrder : string;
begin
  if Assigned(GView) then
    GColumnOrder := GView.ColumnOrderNow;
  Result := GColumnOrder;
end;

// An order that is not the 6 columns, each once (an older or damaged
// setting), is left out.
procedure AIChecksSetColumnOrder(const S : string);
var P : TArray<string>;
    Tags : array of Integer;
    Seen : set of 0..31;
    i, n : Integer;
    C : TListColumn;
begin
  if not Assigned(GView) or (Trim(S) = '') then
    Exit;
  n := GView.FList.Columns.Count;
  P := S.Split([',']);
  if Length(P) <> n then
    Exit;
  SetLength(Tags, n);
  Seen := [];
  for i := 0 to n - 1 do
  begin
    Tags[i] := StrToIntDef(Trim(P[i]), -1);
    if (Tags[i] < 0) or (Tags[i] >= n) or (Tags[i] in Seen) then
      Exit;
    Include(Seen, Tags[i]);
  end;
  for i := 0 to n - 1 do
  begin
    C := GView.FList.Columns.FindColumnOrderTag(Tags[i]);
    if Assigned(C) then
      C.Index := i;
  end;
  GColumnOrder := GView.ColumnOrderNow;
end;

function AIChecksVisible : Boolean;
begin
  Result := Assigned(GView) and GView.Showing;
end;

function AIChecksWholeEpisode : Boolean;
begin
  Result := Assigned(GView) and GView.FWhole.Checked;
end;

function AIChecksUseTM : Boolean;
begin
  Result := Assigned(GView) and GView.FTM.Checked;
end;

procedure AIChecksSetUseTM(Value : Boolean);
begin
  if not Assigned(GView) then
    Exit;
  GView.FSettingTM := True;
  try
    GView.FTM.Checked := Value;
  finally
    GView.FSettingTM := False;
  end;
end;

procedure AIChecksSetTMSeriesList(Items : TStrings; Index : Integer);
var i : Integer;
begin
  if not Assigned(GView) then
    Exit;
  GView.FSettingTM := True;
  try
    GView.FTMSeries.Items.BeginUpdate;
    try
      GView.FTMSeries.Items.Clear;
      GView.FTMSeries.Items.Add('(no series)');
      for i := 0 to Items.Count - 1 do
        GView.FTMSeries.Items.Add(Items[i]);
    finally
      GView.FTMSeries.Items.EndUpdate;
    end;
    GView.FTMSeries.ItemIndex := Index + 1;
  finally
    GView.FSettingTM := False;
  end;
end;

function AIChecksTMSeriesText : string;
begin
  Result := '';
  if Assigned(GView) and (GView.FTMSeries.ItemIndex > 0) then
    Result := GView.FTMSeries.Text;
end;

procedure AIChecksPickTMSeries(const Name : string);
begin
  if not Assigned(GView) then
    Exit;
  GView.FTMSeries.ItemIndex := Max(0, GView.FTMSeries.Items.IndexOf(Name));
  GView.TMSeriesChange(nil);
end;

procedure AIChecksClickTM;
begin
  if Assigned(GView) then
    GView.FTM.Checked := not GView.FTM.Checked;
end;

function AIChecksPerRequest : Integer;
begin
  Result := 40;
  if Assigned(GView) then
    Result := StrToIntDef(GView.FPerReq.Text, 40);
end;

procedure AIChecksSetOptions(Whole : Boolean; PerRequest : Integer);
begin
  if not Assigned(GView) then
    Exit;
  if GView.FForcedWhole then
    GView.FWholeBefore := Whole
  else
    GView.FWhole.Checked := Whole;
  GView.FPerReq.ItemIndex := GView.FPerReq.Items.IndexOf(IntToStr(PerRequest));
end;

procedure AIChecksSetPerRequest(PerRequest : Integer);
var i : Integer;
begin
  if not Assigned(GView) then
    Exit;
  i := GView.FPerReq.Items.IndexOf(IntToStr(PerRequest));
  if i < 0 then
    i := GView.FPerReq.Items.IndexOf('40');
  GView.FPerReq.ItemIndex := i;
end;

function AIChecksShortenMode : Integer;
begin
  Result := GShortenMode;
end;

procedure AIChecksSetShortenMode(Mode : Integer);
begin
  if (Mode < 0) or (Mode >= AI_SHORTEN_MODES) then
    Mode := 0;
  GShortenMode := Mode;
  if Assigned(GView) then
    GView.FShorten.ItemIndex := Mode;
end;

procedure AIChecksSetShortenPreset(const Errors : string);
var Name : string;
begin
  if not Assigned(GView) then
    Exit;
  // FEATURE (0.9.5): says what it does: shortened until the Speed check of
  // the preset reports nothing (before: "Only the preset's Speed errors")
  Name := 'No more Speed errors';
  if Errors <> '' then
    Name := Name + ' (' + Errors + ')';
  if GView.FShorten.Items[0] <> Name then
    GView.FShorten.Items[0] := Name;
  GView.FShorten.ItemIndex := GShortenMode;
end;

function AIChecksShortenNames : string;
begin
  if Assigned(GView) then
    Result := StringReplace(Trim(GView.FShorten.Items.Text), #13#10, '|', [rfReplaceAll])
  else
    Result := '';
end;

function AIChecksStatusText : string;
begin
  if Assigned(GView) then
    Result := GView.FStatus.Text
  else
    Result := '';
end;

// -----------------------------------------------------------------------------
// History

constructor TAIHistoryEntry.Create;
begin
  inherited Create;
  Issues := TObjectList<TAICheckIssue>.Create(True);
end;

destructor TAIHistoryEntry.Destroy;
begin
  Issues.Free;
  inherited;
end;

procedure CopyAICheckIssues(Src, Dst : TObjectList<TAICheckIssue>);
var i : Integer;
    A, B : TAICheckIssue;
begin
  Dst.Clear;
  if not Assigned(Src) then
    Exit;
  for i := 0 to Src.Count - 1 do
  begin
    A := Src[i];
    B := TAICheckIssue.Create;
    B.SubIndex := A.SubIndex;
    B.Kind := A.Kind;
    B.Problem := A.Problem;
    B.Proposal := A.Proposal;
    B.OldText := A.OldText;
    B.Duration := A.Duration;
    B.Checked := A.Checked;
    B.State := A.State;
    B.CheckLabel := A.CheckLabel;
    B.Also := A.Also;
    Dst.Add(B);
  end;
end;

function AIHistory : TObjectList<TAIHistoryEntry>;
begin
  if not Assigned(GHistory) then
    GHistory := TObjectList<TAIHistoryEntry>.Create(True);
  Result := GHistory;
end;

// FIX (0.9.5): only the last AI_HISTORY_MAX requests of each project (the
// requests made with no project open count as one more project); a request
// still going on is kept
procedure AIHistoryTrim;
var i, j, N : Integer;
begin
  for i := AIHistory.Count - 1 downto 0 do
  begin
    if AIHistory[i].Seconds < 0 then
      Continue;
    N := 0;
    for j := 0 to i - 1 do
      if AnsiSameText(AIHistory[j].Project, AIHistory[i].Project) then
        Inc(N);
    if N >= AI_HISTORY_MAX then
      AIHistory.Delete(i);
  end;
end;

procedure AIHistoryAdd(Entry : TAIHistoryEntry);
begin
  AIHistory.Insert(0, Entry);
  AIHistoryTrim;
  AIHistoryChanged;
end;

procedure AIHistoryChanged;
begin
  if Assigned(GHistoryView) then
    GHistoryView.Rebuild;
  if Assigned(AIHistoryOnChange) then
    AIHistoryOnChange;
end;

// -----------------------------------------------------------------------------
// FEATURE (0.9.5): the History of a project, in a file next to it

const
  AI_HISTORY_KIND_KEY : array[TAIHistoryKind] of string = ('ask', 'checks', 'context');
  AI_CHECK_STATE_KEY : array[TAICheckState] of string = ('proposed', 'applied', 'changed');

function HistFloatStr(D : Double) : string;
begin
  Result := FloatToStr(D, TFormatSettings.Invariant);
end;

function HistFloat(const S : string) : Double;
begin
  Result := StrToFloatDef(S, 0, TFormatSettings.Invariant);
end;

procedure AIHistorySaveFile(const FileName, Project : string);
var Root, Obj, IObj : TJSONObject;
    Arr, IArr : TJSONArray;
    i, j, N : Integer;
    E : TAIHistoryEntry;
    Issue : TAICheckIssue;
    Tmp : string;
begin
  if (FileName = '') or (Project = '') then
    Exit;
  Root := TJSONObject.Create;
  try
    Root.AddPair('version', '1');
    Arr := TJSONArray.Create;
    Root.AddPair('entries', Arr);
    N := 0;
    for i := 0 to AIHistory.Count - 1 do
    begin
      E := AIHistory[i];
      // a request still going on is saved when it ends
      if (E.Seconds < 0) or not AnsiSameText(E.Project, Project) then
        Continue;
      Obj := TJSONObject.Create;
      Arr.AddElement(Obj);
      Obj.AddPair('kind', AI_HISTORY_KIND_KEY[E.Kind]);
      Obj.AddPair('when', HistFloatStr(E.When));
      Obj.AddPair('seconds', IntToStr(E.Seconds));
      Obj.AddPair('title', E.Title);
      Obj.AddPair('model', E.Model);
      Obj.AddPair('quota', E.Quota);
      Obj.AddPair('outcome', E.Outcome);
      Obj.AddPair('detail', E.Detail);
      Obj.AddPair('requests', IntToStr(E.Requests));
      if E.Usage.Known then
      begin
        Obj.AddPair('input', IntToStr(E.Usage.Input));
        Obj.AddPair('cachewrite', IntToStr(E.Usage.CacheWrite));
        Obj.AddPair('cacheread', IntToStr(E.Usage.CacheRead));
        Obj.AddPair('output', IntToStr(E.Usage.Output));
        if E.Usage.HasCost then
          Obj.AddPair('costusd', HistFloatStr(E.Usage.CostUSD));
      end;
      IArr := TJSONArray.Create;
      Obj.AddPair('issues', IArr);
      for j := 0 to E.Issues.Count - 1 do
      begin
        Issue := E.Issues[j];
        IObj := TJSONObject.Create;
        IArr.AddElement(IObj);
        IObj.AddPair('n', IntToStr(Issue.SubIndex));
        IObj.AddPair('check', AI_CHECK_KEY[Issue.Kind]);
        IObj.AddPair('problem', Issue.Problem);
        IObj.AddPair('proposal', Issue.Proposal);
        IObj.AddPair('old', Issue.OldText);
        IObj.AddPair('duration', IntToStr(Issue.Duration));
        IObj.AddPair('checked', BoolToStr(Issue.Checked, True));
        IObj.AddPair('state', AI_CHECK_STATE_KEY[Issue.State]);
        IObj.AddPair('label', Issue.CheckLabel);
        IObj.AddPair('also', Issue.Also);
      end;
      Inc(N);
    end;
    try
      if N = 0 then
      begin
        // nothing left (Clear): no file
        if FileExists(FileName) then
          DeleteFile(FileName);
        Exit;
      end;
      Tmp := FileName + '.tmp';
      TFile.WriteAllText(Tmp, Root.ToJSON, TEncoding.UTF8);
      if not MoveFileEx(PChar(Tmp), PChar(FileName), MOVEFILE_REPLACE_EXISTING) then
        DeleteFile(Tmp);
    except
      // a folder that cannot be written: the History stays until VSS is closed
    end;
  finally
    Root.Free;
  end;
end;

function AIHistoryHas(E : TAIHistoryEntry) : Boolean;
var i : Integer;
    F : TAIHistoryEntry;
begin
  Result := False;
  for i := 0 to AIHistory.Count - 1 do
  begin
    F := AIHistory[i];
    if (Abs(F.When - E.When) < 1 / SecsPerDay) and (F.Title = E.Title) and AnsiSameText(F.Project, E.Project) then
      Exit(True);
  end;
end;

procedure AIHistoryLoadFile(const FileName, Project : string);
var V, Items : TJSONValue;
    Obj, IObj : TJSONObject;
    Arr, IArr : TJSONArray;
    i, j, k : Integer;
    E : TAIHistoryEntry;
    Issue : TAICheckIssue;
    HK : TAIHistoryKind;
    CK : TAICheckKind;
    CS : TAICheckState;
    S : string;
    Added : Boolean;
begin
  if (FileName = '') or (Project = '') or not FileExists(FileName) then
    Exit;
  try
    V := TJSONObject.ParseJSONValue(TFile.ReadAllText(FileName, TEncoding.UTF8));
  except
    V := nil;
  end;
  if not Assigned(V) then
    Exit;
  Added := False;
  try
    if not (V is TJSONObject) then
      Exit;
    Items := TJSONObject(V).GetValue('entries');
    if not (Items is TJSONArray) then
      Exit;
    Arr := TJSONArray(Items);
    for i := 0 to Arr.Count - 1 do
    begin
      if not (Arr.Items[i] is TJSONObject) then
        Continue;
      Obj := TJSONObject(Arr.Items[i]);
      E := TAIHistoryEntry.Create;
      S := JsonStr(Obj, 'kind');
      E.Kind := ahkAsk;
      for HK := Low(TAIHistoryKind) to High(TAIHistoryKind) do
        if S = AI_HISTORY_KIND_KEY[HK] then
          E.Kind := HK;
      E.When := HistFloat(JsonStr(Obj, 'when'));
      E.Seconds := Max(0, StrToIntDef(JsonStr(Obj, 'seconds'), 0));
      E.Title := JsonStr(Obj, 'title');
      E.Model := JsonStr(Obj, 'model');
      E.Quota := JsonStr(Obj, 'quota');
      E.Outcome := JsonStr(Obj, 'outcome');
      E.Detail := JsonStr(Obj, 'detail');
      // the project as it is opened now (the file is next to it)
      E.Project := Project;
      E.Requests := StrToIntDef(JsonStr(Obj, 'requests'), 0);
      E.Usage.Known := JsonStr(Obj, 'input') <> '';
      E.Usage.Input := StrToInt64Def(JsonStr(Obj, 'input'), 0);
      E.Usage.CacheWrite := StrToInt64Def(JsonStr(Obj, 'cachewrite'), 0);
      E.Usage.CacheRead := StrToInt64Def(JsonStr(Obj, 'cacheread'), 0);
      E.Usage.Output := StrToInt64Def(JsonStr(Obj, 'output'), 0);
      E.Usage.HasCost := JsonStr(Obj, 'costusd') <> '';
      E.Usage.CostUSD := HistFloat(JsonStr(Obj, 'costusd'));
      Items := Obj.GetValue('issues');
      if Items is TJSONArray then
      begin
        IArr := TJSONArray(Items);
        for j := 0 to IArr.Count - 1 do
        begin
          if not (IArr.Items[j] is TJSONObject) then
            Continue;
          IObj := TJSONObject(IArr.Items[j]);
          S := JsonStr(IObj, 'check');
          k := -1;
          for CK := Low(TAICheckKind) to High(TAICheckKind) do
            if S = AI_CHECK_KEY[CK] then
              k := Ord(CK);
          if k < 0 then
            Continue;
          Issue := TAICheckIssue.Create;
          Issue.Kind := TAICheckKind(k);
          Issue.SubIndex := StrToIntDef(JsonStr(IObj, 'n'), -1);
          Issue.Problem := JsonStr(IObj, 'problem');
          Issue.Proposal := JsonStr(IObj, 'proposal');
          Issue.OldText := JsonStr(IObj, 'old');
          Issue.Duration := StrToIntDef(JsonStr(IObj, 'duration'), 0);
          Issue.Checked := SameText(JsonStr(IObj, 'checked'), 'true');
          S := JsonStr(IObj, 'state');
          Issue.State := acsProposed;
          for CS := Low(TAICheckState) to High(TAICheckState) do
            if S = AI_CHECK_STATE_KEY[CS] then
              Issue.State := CS;
          Issue.CheckLabel := JsonStr(IObj, 'label');
          Issue.Also := JsonStr(IObj, 'also');
          E.Issues.Add(Issue);
        end;
      end;
      // already in the list (the project opened again since VSS was started)
      if (E.When = 0) or AIHistoryHas(E) then
      begin
        E.Free;
        Continue;
      end;
      // newest first
      k := 0;
      while (k < AIHistory.Count) and (AIHistory[k].When > E.When) do
        Inc(k);
      AIHistory.Insert(k, E);
      Added := True;
    end;
    AIHistoryTrim;
  finally
    V.Free;
  end;
  if Added and Assigned(GHistoryView) then
    GHistoryView.Rebuild;
end;

procedure AIHistoryCreateView(Parent : TWinControl; const OnRestore : TAIHistoryRestoreProc);
begin
  if Assigned(GHistoryView) then
    Exit;
  GHistoryView := TAIHistoryView.CreateIn(Parent);
  GHistoryView.FOnRestore := OnRestore;
  GHistoryView.Rebuild;
end;

constructor TAIHistoryView.CreateIn(AParent : TWinControl);
var PTop : TPanel;
    Note : TLabel;
    Split : TSplitter;
    i, W : Integer;
    Col : TListColumn;
begin
  inherited Create(AParent);
  Parent := AParent;
  BevelOuter := bvNone;
  // built at a fixed size, then made to fill its tab (Align at the end): the
  // anchored controls follow its size from there
  W := 420;
  SetBounds(0, 0, W, 640);

  PTop := TPanel.Create(Self);
  PTop.Parent := Self;
  PTop.Align := alTop;
  PTop.BevelOuter := bvNone;
  PTop.Width := W;
  PTop.Height := 62;
  FTop := PTop;
  Note := TLabel.Create(Self);
  Note.Parent := PTop;
  Note.AutoSize := False;
  Note.WordWrap := True;
  Note.SetBounds(8, 4, W - 16, 26);
  Note.Anchors := [akLeft, akTop, akRight];
  Note.Caption := 'The requests to the AI, newest first. Those made on a project are kept with it (file .aihistory.json ' +
    'next to it) and come back when it is opened.';
  FNote := Note;
  FRestore := TButton.Create(Self);
  FRestore.Parent := PTop;
  FRestore.SetBounds(8, 32, 210, 26);
  FRestore.Caption := 'Show these proposals again';
  FRestore.Hint := 'Shows the proposals of this request again in the Translate / check tab, to tick and apply them.' +
    #13#10'Only for the project they were made on; a proposal whose subtitle changed since is skipped.';
  FRestore.ShowHint := True;
  FRestore.Enabled := False;
  FRestore.OnClick := RestoreClick;
  FClear := TButton.Create(Self);
  FClear.Parent := PTop;
  FClear.SetBounds(224, 32, 90, 26);
  FClear.Caption := 'Clear';
  FClear.Hint := 'Removes every entry of the history, also from the file of the open project (nothing else changes).';
  FClear.ShowHint := True;
  FClear.OnClick := ClearClick;

  FDetail := MakeTextBox(Self, Self);
  FDetail.Align := alBottom;
  FDetail.Height := 180;
  Split := TSplitter.Create(Self);
  Split.Parent := Self;
  Split.Align := alBottom;
  Split.Height := 4;
  Split.MinSize := 40;
  Split.Top := FDetail.Top - Split.Height;

  FList := TListView.Create(Self);
  FList.Parent := Self;
  FList.Align := alClient;
  FList.ViewStyle := vsReport;
  FList.RowSelect := True;
  FList.ReadOnly := True;
  FList.HideSelection := False;
  FList.OnSelectItem := ListSelectItem;
  for i := 0 to 7 do
  begin
    Col := FList.Columns.Add;
    case i of
      0 : begin Col.Caption := 'When'; Col.Width := 70; end;
      1 : begin Col.Caption := 'What'; Col.Width := 200; end;
      // FEATURE (0.9.5): the project of the request
      2 : begin Col.Caption := 'Project'; Col.Width := 150; end;
      3 : begin Col.Caption := 'Result'; Col.Width := 150; end;
      4 : begin Col.Caption := 'Time'; Col.Width := 60; end;
      5 : begin Col.Caption := 'Tokens'; Col.Width := 110; end;
      6 : begin Col.Caption := 'Model'; Col.Width := 170; end;
      7 : begin Col.Caption := 'Quota of your account'; Col.Width := 220; end;
    end;
    // FIX (0.9.5): a column dragged down to nothing disappeared, with no
    // way to get it back; it now stops at this width when released
    Col.MinWidth := 40;
  end;
  Align := alClient;
  Resize;
end;

// FIX: a narrow panel: "Clear" goes under the other button.
// FIX (0.9.4): the text above the buttons as high as it needs (it was cut
// on 2 lines by the buttons with large fonts or a narrow column).
procedure TAIHistoryView.Resize;
var Y : Integer;
begin
  inherited;
  if not Assigned(FClear) then
    Exit;
  FNote.SetBounds(8, 4, ClientWidth - 16, WrapTextHeight(FNote, ClientWidth - 16));
  Y := FNote.Top + FNote.Height + 4;
  FRestore.Top := Y;
  if ClientWidth < 8 + 210 + 6 + 90 + 8 then
  begin
    FClear.SetBounds(8, Y + 30, 90, 26);
    FTop.Height := Y + 60;
  end
  else
  begin
    FClear.SetBounds(224, Y, 90, 26);
    FTop.Height := Y + 30;
  end;
end;

destructor TAIHistoryView.Destroy;
begin
  if GHistoryView = Self then
    GHistoryView := nil;
  inherited;
end;

// FEATURE (0.9.5): "name of the project", "(other) name" when it is not the
// one open now, "(none)" with no project
function AIHistoryProjectName(const Project : string) : string;
begin
  if Project = '' then
    Result := '(none)'
  else
  begin
    Result := ChangeFileExt(ExtractFileName(Project), '');
    if not AnsiSameText(Project, AIHistoryOpenProject) then
      Result := '(other) ' + Result;
  end;
end;

function HistoryDuration(Seconds : Integer) : string;
begin
  if Seconds >= 60 then
    Result := Format('%d min %d s', [Seconds div 60, Seconds mod 60])
  else
    Result := Format('%d s', [Seconds]);
end;

procedure TAIHistoryView.Rebuild;
var i, Keep, N : Integer;
    E, Sel : TAIHistoryEntry;
    Item : TListItem;
    Total : TAIUsage;
begin
  Sel := Selected;
  Keep := -1;
  // FEATURE (0.9.2): the total of the list
  FillChar(Total, SizeOf(Total), 0);
  N := 0;
  for i := 0 to AIHistory.Count - 1 do
  begin
    AddAIUsage(Total, AIHistory[i].Usage);
    Inc(N, AIHistory[i].Requests);
  end;
  if Total.Known then
    FNote.Caption := Format('The requests to the AI, newest first (those made on a project come back when it is ' +
      'opened). In all: %d requests, ', [N]) + AIUsageText(Total, False) + '.'
  else
    FNote.Caption := 'The requests to the AI, newest first. Those made on a project are kept with it (file .aihistory.json ' +
      'next to it) and come back when it is opened.';
  Resize;
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    for i := 0 to AIHistory.Count - 1 do
    begin
      E := AIHistory[i];
      Item := FList.Items.Add;
      Item.Data := E;
      // FEATURE (0.9.5): from the file of the project: the day too
      if Trunc(E.When) = Date then
        Item.Caption := FormatDateTime('hh:nn:ss', E.When)
      else
        Item.Caption := FormatDateTime('dd/mm hh:nn', E.When);
      Item.SubItems.Add(E.Title);
      Item.SubItems.Add(AIHistoryProjectName(E.Project));
      Item.SubItems.Add(E.Outcome);
      if E.Seconds >= 0 then
        Item.SubItems.Add(HistoryDuration(E.Seconds))
      else
        Item.SubItems.Add('...');
      Item.SubItems.Add(AIUsageText(E.Usage, False));
      Item.SubItems.Add(E.Model);
      Item.SubItems.Add(E.Quota);
      if E = Sel then
        Keep := Item.Index;
    end;
  finally
    FList.Items.EndUpdate;
  end;
  if Keep >= 0 then
    FList.Items[Keep].Selected := True;
  ListSelectItem(FList, nil, False);
end;

function TAIHistoryView.Selected : TAIHistoryEntry;
begin
  Result := nil;
  if Assigned(FList) and Assigned(FList.Selected) and Assigned(FList.Selected.Data) and
    (AIHistory.IndexOf(TAIHistoryEntry(FList.Selected.Data)) >= 0) then
    Result := TAIHistoryEntry(FList.Selected.Data);
end;

procedure TAIHistoryView.ListSelectItem(Sender : TObject; Item : TListItem; Selected : Boolean);
var E : TAIHistoryEntry;
    S : string;
begin
  E := Self.Selected;
  if not Assigned(E) then
  begin
    FDetail.Text := '';
    FRestore.Enabled := False;
    Exit;
  end;
  S := FormatDateTime('dd/mm/yyyy hh:nn:ss', E.When) + '  ' + E.Title;
  if E.Project <> '' then
    S := S + #13#10 + 'Project: ' + E.Project;
  if E.Outcome <> '' then
    S := S + #13#10 + 'Result: ' + E.Outcome;
  if E.Seconds >= 0 then
    S := S + #13#10 + 'Time taken: ' + HistoryDuration(E.Seconds);
  if E.Model <> '' then
    S := S + #13#10 + 'Model: ' + E.Model;
  if E.Usage.Known then
    S := S + #13#10 + Format('Tokens (requests: %d): ', [E.Requests]) + AIUsageText(E.Usage, True)
  else if E.Seconds >= 0 then
    S := S + #13#10 + 'Tokens: not given by this AI.';
  if E.Quota <> '' then
    S := S + #13#10 + 'Quota of your account: ' + E.Quota;
  if E.Detail <> '' then
    S := S + #13#10#13#10 + StringReplace(StringReplace(E.Detail, #13#10, #10, [rfReplaceAll]), #10, #13#10,
      [rfReplaceAll]);
  FDetail.Text := S;
  // FEATURE (0.9.5): only on the project open now (greyed for another one)
  FRestore.Enabled := (E.Kind = ahkChecks) and (E.Issues.Count > 0) and (E.Seconds >= 0) and
    (E.Project <> '') and AnsiSameText(E.Project, AIHistoryOpenProject);
  if (E.Kind = ahkChecks) and (E.Issues.Count > 0) and (E.Seconds >= 0) and not FRestore.Enabled then
    FDetail.Text := 'Made on another project: open it to show these proposals again.' + #13#10#13#10 + FDetail.Text;
end;

procedure TAIHistoryView.RestoreClick(Sender : TObject);
var E : TAIHistoryEntry;
    Msg : string;
begin
  E := Selected;
  if not Assigned(E) or not Assigned(FOnRestore) then
    Exit;
  Msg := FOnRestore(E);
  if Msg <> '' then
    MessageBox(GetParentForm(Self).Handle, PChar(Msg), 'History', MB_OK or MB_ICONINFORMATION);
end;

procedure TAIHistoryView.ClearClick(Sender : TObject);
var i : Integer;
begin
  // a run still going on keeps its entry (it is filled at the end)
  for i := AIHistory.Count - 1 downto 0 do
    if AIHistory[i].Seconds >= 0 then
      AIHistory.Delete(i);
  // FEATURE (0.9.5): and from the file of the open project
  AIHistoryChanged;
end;

initialization

finalization
  FreeAndNil(GHistory);

end.
