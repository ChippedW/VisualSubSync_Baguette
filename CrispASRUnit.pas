unit CrispASRUnit;

// FEATURE: "Translate with CrispASR..." (Antonis+Trias, 12-13/11/2026).
// Local machine translation through the CrispASR command line tool and the
// MADLAD-400 model, the same way Subtitle Edit does it
// (CrispAsrMadladTranslate.cs): one crispasr.exe run per translation.
//
// Folder layout, the same as Subtitle Edit's:
//   <folder>\crispasr.exe
//   <folder>\models\madlad400-3b-mt-q4_k.gguf
//
// Search order: the folder saved in the ini ([CrispASR] Folder=), then
// <VSS folder>\CrispASR, then %LOCALAPPDATA%\<RootAppData>\CrispASR.
//
// Step 1: an existing folder only (e.g. the one inside Subtitle Edit).
// Step 2 (later): download, update, re-download.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes;

const
  CRISPASR_EXE_NAME = 'crispasr.exe';
  CRISPASR_MODEL_NAME = 'madlad400-3b-mt-q4_k.gguf';
  CRISPASR_MAX_OUTPUT_TOKENS = 1024; // see MaxOutputTokens in SE
  CRISPASR_SOURCE_LANG_TAG = 'en';   // informational only, see CrispTranslate
  // One translation is cut off after this long. A GPU driver can hang
  // instead of failing; on a GPU build the run is then retried on the CPU.
  CRISPASR_TIMEOUT_MS = 180000; // 3 minutes

  CRISPASR_INI_SECTION = 'CrispASR';
  CRISPASR_INI_FOLDER = 'Folder';
  CRISPASR_INI_VARIANT = 'Variant';   // cpu, cpu-legacy, vulkan, cuda, cuda13 (step 2)
  CRISPASR_INI_VERSION = 'Version';   // e.g. 0.8.50
  CRISPASR_INI_BACKENDS = 'Backends'; // e.g. cpu, or cpu vulkan

type
  TCrispRunResult = (crrOK, crrFailed, crrCancelled, crrTimeout, crrStartFailed);

  TCrispFolderInfo = record
    Folder : string;      // folder that holds crispasr.exe ('' = not found)
    EngineFound : Boolean;
    ModelFound : Boolean;
    ModelSize : Int64;    // bytes, 0 if not found
    Version : string;     // as saved in the ini ('' = unknown)
    Backends : string;    // as saved in the ini ('' = unknown)
  end;

// Paths ------------------------------------------------------------------
function CrispExePath(const Folder : string) : string;
function CrispModelPath(const Folder : string) : string;
// %LOCALAPPDATA%\<AppDataSubFolder>\CrispASR
function CrispLocalAppDataFolder(const AppDataSubFolder : string) : string;
// Accepts the CrispASR folder itself or its parent (e.g. the Subtitle Edit
// folder). Returns the folder that holds crispasr.exe, or '' if neither does.
function CrispNormalizeFolder(const AFolder : string) : string;
// True if both crispasr.exe and the model are there.
function CrispFolderIsComplete(const Folder : string) : Boolean;
// Where CrispASR goes when nothing is found yet (shown pre-filled; the
// download in step 2 uses it): <VSS folder>\CrispASR if VSS may write next
// to its exe (portable), else %LOCALAPPDATA%\<AppDataSubFolder>\CrispASR
// (installed in Program Files) -- the same test GetIniFilename makes.
function CrispDefaultInstallFolder(const AppDataSubFolder : string) : string;

// Ini --------------------------------------------------------------------
// Finds a complete folder in the search order; '' if there is none.
function CrispFindFolder(const IniFilename, AppDataSubFolder : string) : string;
// Status for the green/red lights. Uses the ini folder if it is set (even
// if incomplete, so the lights show what is missing), else the search.
function CrispGetFolderInfo(const IniFilename, AppDataSubFolder : string) : TCrispFolderInfo;
procedure CrispSaveFolder(const IniFilename, Folder, Version, Backends : string);
// As CrispGetFolderInfo; if crispasr.exe is there but its version is not
// known yet (e.g. a folder found next to VSS), runs --version once and
// saves folder, version and backends in the ini.
function CrispEnsureVersionInfo(const IniFilename, AppDataSubFolder : string) : TCrispFolderInfo;
// 0.9.6: the folder of VSS's one CrispASR, for the translation and the
// transcription alike: the folder of the ini when it is set, else the one
// of VSS's two places that has crispasr.exe (next to VSS, then the local
// application data), else where VSS installs it (CrispDefaultInstallFolder).
function CrispEngineFolder(const IniFilename, AppDataSubFolder : string) : string;
// One of VSS's two own places (not e.g. Subtitle Edit's folder).
function CrispIsOwnFolder(const Folder, AppDataSubFolder : string) : Boolean;

// Version ----------------------------------------------------------------
// Runs "crispasr.exe --version". Version = e.g. 0.8.50, Backends = the
// ggml backends it lists (e.g. "cpu"). False if it could not be run.
function CrispQueryVersion(const Folder : string; out Version, Backends : string) : Boolean;
// True if the backends text names a GPU backend (Vulkan or CUDA). True
// also when unknown (''), so the --no-gpu retry stays on, as in SE.
function CrispBackendsMayUseGpu(const Backends : string) : Boolean;

// Languages --------------------------------------------------------------
// VSS codes are ISO 639-1 in capitals ('EL', 'IT'): MADLAD wants lower case.
function CrispLanguageCode(const VSSCode : string) : string;
// Only codes the model has a control token for (list from SE,
// CrispAsrMadladLanguages.cs). An unknown code is not an error for MADLAD:
// it quietly translates into the wrong language.
function CrispIsLanguageSupported(const Code : string) : Boolean;

// Text -------------------------------------------------------------------
// Joins the lines of a subtitle with one space (agreed 12/11/2026): the
// whole sentence is translated, the user breaks the line again.
function CrispPrepareText(const S : string) : string;

// Translation ------------------------------------------------------------
// Runs one translation. UseCpu is the session's "GPU failed once" memory:
// read and updated here. CancelEvent (may be 0) stops the run when set.
function CrispTranslate(const Folder, Text, TargetLang, Backends : string;
  var UseCpu : Boolean; CancelEvent : THandle;
  out Output, ErrorText : string) : TCrispRunResult;

var
  // Session memory (not saved): a GPU run failed and --no-gpu worked.
  gCrispUseCpu : Boolean = False;

implementation

uses
  System.IniFiles, Winapi.ShlObj, CrispASRDownloadUnit;

const
  MADLAD_LANGUAGES : array[0..418] of string = (
    'abt', 'ace', 'acf', 'ada', 'adh', 'ady', 'af', 'agr', 'ahk', 'ak',
    'akb', 'alt', 'alz', 'am', 'amu', 'an', 'ang', 'ann', 'ape', 'ar', 'arn',
    'ary', 'arz', 'as', 'av', 'awa', 'ay', 'az', 'ba', 'ban', 'bar', 'bas',
    'bbc', 'bci', 'be', 'ber', 'bew', 'bg', 'bgp', 'bho', 'bi', 'bik', 'bim',
    'bjn', 'bm', 'bn', 'bo', 'bqc', 'br', 'bru', 'brx', 'bs', 'bts', 'btx',
    'bua', 'bug', 'bum', 'bus', 'bzj', 'ca', 'cab', 'cac', 'cak', 'cbk',
    'cce', 'ce', 'ceb', 'cfm', 'ch', 'chk', 'chm', 'chr', 'ckb', 'cnh', 'co',
    'crh', 'crs', 'cs', 'ctu', 'cuk', 'cv', 'cy', 'da', 'de', 'din', 'dje',
    'djk', 'dln', 'doi', 'dov', 'dtp', 'dv', 'dwr', 'dyu', 'dz', 'ee', 'el',
    'emp', 'en', 'enq', 'eo', 'es', 'et', 'eu', 'fa', 'ff', 'ffm', 'fi',
    'fil', 'fip', 'fj', 'fo', 'fon', 'fr', 'frp', 'fur', 'fuv', 'fy', 'ga',
    'gag', 'gbm', 'gd', 'gl', 'gn', 'gof', 'gom', 'gor', 'grc', 'gsw', 'gu',
    'gub', 'guc', 'guh', 'gui', 'gv', 'gvl', 'gym', 'ha', 'haw', 'he', 'hi',
    'hif', 'hil', 'hmn', 'hne', 'ho', 'hr', 'ht', 'hu', 'hui', 'hus', 'hvn',
    'hy', 'iba', 'ibb', 'id', 'ify', 'ig', 'ilo', 'inb', 'io', 'is', 'iso',
    'it', 'iu', 'ium', 'izz', 'ja', 'jac', 'jam', 'jiv', 'jv', 'jvn', 'ka',
    'kaa', 'kac', 'kbd', 'kbp', 'kek', 'kg', 'kha', 'kj', 'kjg', 'kjh', 'kk',
    'kl', 'km', 'kmb', 'kn', 'knj', 'ko', 'koi', 'kos', 'kr', 'krc', 'kri',
    'ks', 'ksd', 'ksw', 'ktu', 'ku', 'kum', 'kv', 'kw', 'kwi', 'ky', 'la',
    'laj', 'lb', 'lg', 'lhu', 'li', 'lij', 'lmo', 'ln', 'lo', 'lrc', 'lt',
    'ltg', 'lu', 'lus', 'lv', 'mad', 'mag', 'mai', 'mak', 'mam', 'mas',
    'maz', 'mbt', 'mdf', 'meo', 'meu', 'mfe', 'mg', 'mgh', 'mh', 'mi', 'min',
    'miq', 'mk', 'mkn', 'ml', 'mn', 'mni', 'mps', 'mqy', 'mr', 'mrj', 'mrw',
    'ms', 'msb', 'msi', 'msm', 'mt', 'mwl', 'my', 'myv', 'nds', 'ne', 'new',
    'ngu', 'nhe', 'nia', 'nij', 'niq', 'nl', 'nn', 'nnb', 'no', 'noa', 'nog',
    'nr', 'nso', 'nus', 'nut', 'nv', 'ny', 'nyu', 'nzi', 'oc', 'oj', 'om',
    'or', 'os', 'otq', 'pa', 'pag', 'pap', 'pau', 'pck', 'pis', 'pl', 'pon',
    'ppk', 'prs', 'ps', 'pt', 'qu', 'qub', 'quc', 'quf', 'quh', 'qup', 'quy',
    'qvc', 'qvi', 'qvz', 'qxr', 'raj', 'rcf', 'rki', 'rm', 'rmc', 'rn', 'ro',
    'rom', 'ru', 'rw', 'rwo', 'sa', 'sah', 'sc', 'scn', 'sd', 'sda', 'se',
    'seh', 'sg', 'sh', 'shn', 'shp', 'si', 'sja', 'sk', 'skr', 'sl', 'sm',
    'smt', 'sn', 'so', 'spp', 'sq', 'sr', 'srm', 'srn', 'ss', 'st', 'stq',
    'su', 'sus', 'suz', 'sv', 'sw', 'sxn', 'syr', 'szl', 'ta', 'tab', 'taj',
    'taq', 'tbz', 'tca', 'tcy', 'tdx', 'te', 'teo', 'tet', 'tg', 'th', 'ti',
    'tiv', 'tk', 'tks', 'tlh', 'tll', 'tn', 'to', 'toj', 'tr', 'trp', 'ts',
    'tsc', 'tsg', 'tt', 'tuc', 'tvl', 'twu', 'tyv', 'tyz', 'tzh', 'tzj',
    'tzm', 'tzo', 'ubu', 'udm', 'ug', 'uk', 'ur', 'uz', 've', 'vec', 'vi',
    'wa', 'wal', 'war', 'wo', 'wuu', 'xal', 'xh', 'yap', 'yi', 'yo', 'yua',
    'zap', 'zh', 'zne', 'zu', 'zza'
  );

//------------------------------------------------------------------------------

function CrispExePath(const Folder : string) : string;
begin
  Result := IncludeTrailingPathDelimiter(Folder) + CRISPASR_EXE_NAME;
end;

function CrispModelPath(const Folder : string) : string;
begin
  Result := IncludeTrailingPathDelimiter(Folder) + 'models\' + CRISPASR_MODEL_NAME;
end;

function CrispLocalAppDataFolder(const AppDataSubFolder : string) : string;
var Buf : array[0..MAX_PATH] of WideChar;
begin
  Result := '';
  FillChar(Buf, SizeOf(Buf), 0);
  if SHGetFolderPathW(0, CSIDL_LOCAL_APPDATA, 0, 0, @Buf[0]) = S_OK then
    Result := IncludeTrailingPathDelimiter(string(PWideChar(@Buf[0])));
  if Result = '' then
    Exit;
  if AppDataSubFolder <> '' then
    Result := IncludeTrailingPathDelimiter(Result + AppDataSubFolder);
  Result := Result + 'CrispASR';
end;

function CrispNormalizeFolder(const AFolder : string) : string;
var F : string;
begin
  Result := '';
  F := ExcludeTrailingPathDelimiter(Trim(AFolder));
  if F = '' then
    Exit;
  if FileExists(CrispExePath(F)) then
    Result := F
  else if FileExists(CrispExePath(IncludeTrailingPathDelimiter(F) + 'CrispASR')) then
    Result := IncludeTrailingPathDelimiter(F) + 'CrispASR';
end;

function CrispFolderIsComplete(const Folder : string) : Boolean;
begin
  Result := (Folder <> '') and FileExists(CrispExePath(Folder)) and
    FileExists(CrispModelPath(Folder));
end;

// The only reliable test is to try: create a small file, then delete it.
function CanWriteToFolder(const Folder : string) : Boolean;
var TestName : string;
    S : TFileStream;
begin
  Result := False;
  if (Folder = '') or not DirectoryExists(Folder) then
    Exit;
  TestName := IncludeTrailingPathDelimiter(Folder) + 'vss_write_test_' +
    IntToStr(GetCurrentProcessId) + '.tmp';
  try
    S := TFileStream.Create(TestName, fmCreate);
    S.Free;
    Result := True;
  except
    Result := False;
  end;
  if Result then
    DeleteFile(TestName);
end;

function CrispDefaultInstallFolder(const AppDataSubFolder : string) : string;
var AppFolder : string;
begin
  AppFolder := ExtractFilePath(ParamStr(0));
  if CanWriteToFolder(AppFolder) then
    Result := AppFolder + 'CrispASR'
  else
    Result := CrispLocalAppDataFolder(AppDataSubFolder);
end;

function GetFileSize64(const FileName : string) : Int64;
var Data : TWin32FileAttributeData;
begin
  Result := 0;
  if GetFileAttributesEx(PChar(FileName), GetFileExInfoStandard, @Data) then
    Result := (Int64(Data.nFileSizeHigh) shl 32) or Int64(Data.nFileSizeLow);
end;

//------------------------------------------------------------------------------

function ReadIniFolder(const IniFilename : string; out Version, Backends : string) : string;
var Ini : TIniFile;
begin
  Result := '';
  Version := '';
  Backends := '';
  if (IniFilename = '') or not FileExists(IniFilename) then
    Exit;
  Ini := TIniFile.Create(IniFilename);
  try
    Result := Ini.ReadString(CRISPASR_INI_SECTION, CRISPASR_INI_FOLDER, '');
    Version := Ini.ReadString(CRISPASR_INI_SECTION, CRISPASR_INI_VERSION, '');
    Backends := Ini.ReadString(CRISPASR_INI_SECTION, CRISPASR_INI_BACKENDS, '');
  finally
    Ini.Free;
  end;
end;

function CrispFindFolder(const IniFilename, AppDataSubFolder : string) : string;
var V, B, F : string;
begin
  // 1. the ini
  F := ReadIniFolder(IniFilename, V, B);
  if CrispFolderIsComplete(F) then
    Exit(F);
  // 2. next to VSS
  F := ExtractFilePath(ParamStr(0)) + 'CrispASR';
  if CrispFolderIsComplete(F) then
    Exit(F);
  // 3. the user's local application data
  F := CrispLocalAppDataFolder(AppDataSubFolder);
  if CrispFolderIsComplete(F) then
    Exit(F);
  Result := '';
end;

function CrispGetFolderInfo(const IniFilename, AppDataSubFolder : string) : TCrispFolderInfo;
var IniFolder, V, B : string;
begin
  Result := Default(TCrispFolderInfo);
  IniFolder := ReadIniFolder(IniFilename, V, B);
  if (IniFolder <> '') and not CrispFolderIsComplete(IniFolder) then
    Result.Folder := IniFolder // show what is missing in the saved folder
  else
    Result.Folder := CrispFindFolder(IniFilename, AppDataSubFolder);
  if Result.Folder = '' then
    Exit;
  Result.EngineFound := FileExists(CrispExePath(Result.Folder));
  Result.ModelFound := FileExists(CrispModelPath(Result.Folder));
  if Result.ModelFound then
    Result.ModelSize := GetFileSize64(CrispModelPath(Result.Folder));
  // Version/backends belong to the ini folder only.
  if SameText(ExcludeTrailingPathDelimiter(Result.Folder),
              ExcludeTrailingPathDelimiter(IniFolder)) then
  begin
    Result.Version := V;
    Result.Backends := B;
  end;
end;

procedure CrispSaveFolder(const IniFilename, Folder, Version, Backends : string);
var Ini : TIniFile;
begin
  Ini := TIniFile.Create(IniFilename);
  try
    Ini.WriteString(CRISPASR_INI_SECTION, CRISPASR_INI_FOLDER, ExcludeTrailingPathDelimiter(Folder));
    Ini.WriteString(CRISPASR_INI_SECTION, CRISPASR_INI_VERSION, Version);
    Ini.WriteString(CRISPASR_INI_SECTION, CRISPASR_INI_BACKENDS, Backends);
  finally
    Ini.Free;
  end;
end;

function CrispEnsureVersionInfo(const IniFilename, AppDataSubFolder : string) : TCrispFolderInfo;
var Version, Backends, Sv : string;
begin
  Result := CrispGetFolderInfo(IniFilename, AppDataSubFolder);
  // 0.9.6: the version saved in the settings is asked again when the build
  // in the folder says another one (.installed.sha256: changed by another
  // copy of VSS, or by hand).
  Sv := '';
  if Result.EngineFound then
    Sv := CrispReadSidecarVersion(Result.Folder);
  if Result.EngineFound and (((Result.Version = '') and (Result.Backends = '')) or
     ((Sv <> '') and not SameText(Sv, Result.Version))) then
  begin
    if CrispQueryVersion(Result.Folder, Version, Backends) then
    begin
      CrispSaveFolder(IniFilename, Result.Folder, Version, Backends);
      Result.Version := Version;
      Result.Backends := Backends;
    end;
  end;
end;

function CrispEngineFolder(const IniFilename, AppDataSubFolder : string) : string;
var V, B, F : string;
begin
  F := ExcludeTrailingPathDelimiter(Trim(ReadIniFolder(IniFilename, V, B)));
  if F <> '' then
    Exit(F);
  F := ExtractFilePath(ParamStr(0)) + 'CrispASR';
  if FileExists(CrispExePath(F)) then
    Exit(F);
  F := CrispLocalAppDataFolder(AppDataSubFolder);
  if (F <> '') and FileExists(CrispExePath(F)) then
    Exit(F);
  Result := ExcludeTrailingPathDelimiter(CrispDefaultInstallFolder(AppDataSubFolder));
end;

function CrispIsOwnFolder(const Folder, AppDataSubFolder : string) : Boolean;
var F : string;
begin
  F := ExcludeTrailingPathDelimiter(Folder);
  Result := SameText(F, ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)) + 'CrispASR')) or
    SameText(F, ExcludeTrailingPathDelimiter(CrispLocalAppDataFolder(AppDataSubFolder)));
end;

//------------------------------------------------------------------------------

function CrispLanguageCode(const VSSCode : string) : string;
begin
  Result := LowerCase(Trim(VSSCode));
end;

function CrispIsLanguageSupported(const Code : string) : Boolean;
var i : Integer;
begin
  Result := False;
  if Code = '' then
    Exit;
  for i := Low(MADLAD_LANGUAGES) to High(MADLAD_LANGUAGES) do
    if MADLAD_LANGUAGES[i] = Code then // case-sensitive, as in SE
      Exit(True);
end;

function CrispPrepareText(const S : string) : string;
var i : Integer;
    LastWasSpace : Boolean;
    C : Char;
begin
  Result := '';
  LastWasSpace := False;
  for i := 1 to Length(S) do
  begin
    C := S[i];
    if (C = #13) or (C = #10) or (C = #9) then
      C := ' ';
    if C = ' ' then
    begin
      if not LastWasSpace then
        Result := Result + C;
      LastWasSpace := True;
    end
    else
    begin
      Result := Result + C;
      LastWasSpace := False;
    end;
  end;
  Result := Trim(Result);
end;

//------------------------------------------------------------------------------
// Process

// Quotes one argument by the rules CommandLineToArgvW / the MSVC runtime
// use to split a command line, so any text (quotes, backslashes, Greek
// letters, line breaks) reaches crispasr.exe unchanged.
function QuoteArg(const S : string) : string;
var i, Backslashes, k : Integer;
begin
  if (S <> '') and (LastDelimiter(' '#9#10#13'"', S) = 0) then
    Exit(S);
  Result := '"';
  Backslashes := 0;
  for i := 1 to Length(S) do
  begin
    if S[i] = '\' then
      Inc(Backslashes)
    else if S[i] = '"' then
    begin
      for k := 1 to Backslashes * 2 + 1 do
        Result := Result + '\';
      Result := Result + '"';
      Backslashes := 0;
    end
    else
    begin
      for k := 1 to Backslashes do
        Result := Result + '\';
      Result := Result + S[i];
      Backslashes := 0;
    end;
  end;
  for k := 1 to Backslashes * 2 do
    Result := Result + '\';
  Result := Result + '"';
end;

procedure DrainPipe(Pipe : THandle; Stream : TStream);
var Avail, BytesRead : DWORD;
    Buf : array[0..8191] of Byte;
begin
  while True do
  begin
    Avail := 0;
    if not PeekNamedPipe(Pipe, nil, 0, nil, @Avail, nil) then
      Exit;
    if Avail = 0 then
      Exit;
    if Avail > SizeOf(Buf) then
      Avail := SizeOf(Buf);
    BytesRead := 0;
    if not ReadFile(Pipe, Buf[0], Avail, BytesRead, nil) or (BytesRead = 0) then
      Exit;
    Stream.WriteBuffer(Buf[0], BytesRead);
  end;
end;

function StreamToUTF8String(Stream : TBytesStream) : string;
begin
  if Stream.Size = 0 then
    Exit('');
  Result := TEncoding.UTF8.GetString(Stream.Bytes, 0, Stream.Size);
end;

// Runs Exe with the arguments; collects stdout/stderr as UTF-8.
function RunProcess(const Exe : string; const Args : array of string;
  TimeoutMs : Cardinal; CancelEvent : THandle;
  out ExitCode : Integer; out Output, ErrorText : string) : TCrispRunResult;
var
  SA : TSecurityAttributes;
  OutRead, OutWrite, ErrRead, ErrWrite, NulIn : THandle;
  SI : TStartupInfo;
  PI : TProcessInformation;
  CmdLine, WorkDir : string;
  i : Integer;
  OutStream, ErrStream : TBytesStream;
  Handles : array[0..1] of THandle;
  HandleCount : DWORD;
  W, Code : DWORD;
  StartTick : UInt64;
begin
  ExitCode := -1;
  Output := '';
  ErrorText := '';
  Result := crrStartFailed;

  CmdLine := QuoteArg(Exe);
  for i := Low(Args) to High(Args) do
    CmdLine := CmdLine + ' ' + QuoteArg(Args[i]);
  UniqueString(CmdLine); // CreateProcessW may write into the buffer
  WorkDir := ExtractFileDir(Exe);

  SA.nLength := SizeOf(SA);
  SA.lpSecurityDescriptor := nil;
  SA.bInheritHandle := True;
  OutRead := 0; OutWrite := 0; ErrRead := 0; ErrWrite := 0;
  NulIn := INVALID_HANDLE_VALUE;
  OutStream := TBytesStream.Create;
  ErrStream := TBytesStream.Create;
  try
    if not CreatePipe(OutRead, OutWrite, @SA, 0) then
    begin
      ErrorText := SysErrorMessage(GetLastError);
      Exit;
    end;
    if not CreatePipe(ErrRead, ErrWrite, @SA, 0) then
    begin
      ErrorText := SysErrorMessage(GetLastError);
      Exit;
    end;
    // Only the child's ends are inherited.
    SetHandleInformation(OutRead, HANDLE_FLAG_INHERIT, 0);
    SetHandleInformation(ErrRead, HANDLE_FLAG_INHERIT, 0);
    NulIn := CreateFile('NUL', GENERIC_READ, FILE_SHARE_READ or FILE_SHARE_WRITE,
      @SA, OPEN_EXISTING, 0, 0);

    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESTDHANDLES or STARTF_USESHOWWINDOW;
    SI.wShowWindow := SW_HIDE;
    if NulIn <> INVALID_HANDLE_VALUE then
      SI.hStdInput := NulIn;
    SI.hStdOutput := OutWrite;
    SI.hStdError := ErrWrite;
    FillChar(PI, SizeOf(PI), 0);

    if not CreateProcessW(nil, PChar(CmdLine), nil, nil, True, CREATE_NO_WINDOW,
      nil, PChar(WorkDir), SI, PI) then
    begin
      ErrorText := SysErrorMessage(GetLastError);
      Exit;
    end;
    // Our copies of the child's ends: closed, so the pipes end with it.
    CloseHandle(OutWrite); OutWrite := 0;
    CloseHandle(ErrWrite); ErrWrite := 0;
    try
      Handles[0] := PI.hProcess;
      HandleCount := 1;
      if CancelEvent <> 0 then
      begin
        Handles[1] := CancelEvent;
        HandleCount := 2;
      end;
      StartTick := GetTickCount64;
      Result := crrFailed;
      while True do
      begin
        DrainPipe(OutRead, OutStream);
        DrainPipe(ErrRead, ErrStream);
        W := WaitForMultipleObjects(HandleCount, PWOHandleArray(@Handles), False, 50);
        if W = WAIT_OBJECT_0 then
          Break; // finished
        if (HandleCount = 2) and (W = WAIT_OBJECT_0 + 1) then
        begin
          TerminateProcess(PI.hProcess, 1);
          WaitForSingleObject(PI.hProcess, 5000);
          Exit(crrCancelled);
        end;
        if (W = WAIT_FAILED) or (GetTickCount64 - StartTick > TimeoutMs) then
        begin
          TerminateProcess(PI.hProcess, 1);
          WaitForSingleObject(PI.hProcess, 5000);
          Exit(crrTimeout);
        end;
      end;
      DrainPipe(OutRead, OutStream);
      DrainPipe(ErrRead, ErrStream);
      Code := 0;
      if GetExitCodeProcess(PI.hProcess, Code) then
        ExitCode := Integer(Code);
      Output := Trim(StreamToUTF8String(OutStream));
      ErrorText := Trim(StreamToUTF8String(ErrStream));
      if ExitCode = 0 then
        Result := crrOK
      else
        Result := crrFailed;
    finally
      CloseHandle(PI.hThread);
      CloseHandle(PI.hProcess);
    end;
  finally
    if OutRead <> 0 then CloseHandle(OutRead);
    if OutWrite <> 0 then CloseHandle(OutWrite);
    if ErrRead <> 0 then CloseHandle(ErrRead);
    if ErrWrite <> 0 then CloseHandle(ErrWrite);
    if NulIn <> INVALID_HANDLE_VALUE then CloseHandle(NulIn);
    OutStream.Free;
    ErrStream.Free;
  end;
end;

//------------------------------------------------------------------------------

function CrispQueryVersion(const Folder : string; out Version, Backends : string) : Boolean;
var ExitCode, i, p : Integer;
    Output, Err, All, LowerAll, Line : string;
    Lines : TStringList;
begin
  Version := '';
  Backends := '';
  Result := False;
  if not FileExists(CrispExePath(Folder)) then
    Exit;
  if RunProcess(CrispExePath(Folder), ['--version'], 30000, 0, ExitCode,
    Output, Err) in [crrStartFailed, crrTimeout, crrCancelled] then
    Exit;
  All := Output + sLineBreak + Err;
  // Version: the first "n.n.n" in the text.
  for i := 1 to Length(All) do
    if CharInSet(All[i], ['0'..'9']) then
    begin
      p := i;
      while (p <= Length(All)) and CharInSet(All[p], ['0'..'9', '.']) do
        Inc(p);
      Line := Copy(All, i, p - i);
      if (Length(Line) >= 5) and (Pos('.', Line) > 0) and
         (Pos('.', Copy(Line, Pos('.', Line) + 1, MaxInt)) > 0) then
      begin
        Version := Line;
        Break;
      end;
    end;
  // Backends: the rest of the line that mentions "backend".
  Lines := TStringList.Create;
  try
    Lines.Text := All;
    for i := 0 to Lines.Count - 1 do
    begin
      LowerAll := LowerCase(Lines[i]);
      p := Pos('backend', LowerAll);
      if p > 0 then
      begin
        Line := Copy(Lines[i], p, MaxInt);
        p := Pos(':', Line);
        if p > 0 then
          Line := Copy(Line, p + 1, MaxInt);
        Backends := Trim(Line);
        Break;
      end;
    end;
  finally
    Lines.Free;
  end;
  Result := (Version <> '') or (Backends <> '');
end;

function CrispBackendsMayUseGpu(const Backends : string) : Boolean;
var L : string;
begin
  L := LowerCase(Backends);
  Result := (L = '') or (Pos('vulkan', L) > 0) or (Pos('cuda', L) > 0);
end;

//------------------------------------------------------------------------------

function CrispTranslate(const Folder, Text, TargetLang, Backends : string;
  var UseCpu : Boolean; CancelEvent : THandle;
  out Output, ErrorText : string) : TCrispRunResult;

  function Run(NoGpu : Boolean; out ExitCode : Integer) : TCrispRunResult;
  var Args : array of string;
      n : Integer;
  begin
    SetLength(Args, 12);
    Args[0] := '--backend';
    Args[1] := 'madlad';
    Args[2] := '-m';
    Args[3] := CrispModelPath(Folder);
    Args[4] := '--text';
    Args[5] := Text;
    // MADLAD detects the source language itself and ignores -sl (see SE,
    // CrispAsrMadladTranslate.cs): the tag is informational only, so the
    // one used in the CrispASR examples is passed. Finnish -> Greek works.
    Args[6] := '-sl';
    Args[7] := CRISPASR_SOURCE_LANG_TAG;
    Args[8] := '-tl';
    Args[9] := TargetLang;
    Args[10] := '--translate-max-tokens';
    Args[11] := IntToStr(CRISPASR_MAX_OUTPUT_TOKENS);
    n := Length(Args);
    SetLength(Args, n + 1);
    Args[n] := '--no-prints';
    if NoGpu then
    begin
      SetLength(Args, n + 2);
      Args[n + 1] := '--no-gpu';
    end;
    Result := RunProcess(CrispExePath(Folder), Args, CRISPASR_TIMEOUT_MS,
      CancelEvent, ExitCode, Output, ErrorText);
  end;

var ExitCode : Integer;
    MayUseGpu : Boolean;
begin
  Output := '';
  ErrorText := '';
  if not FileExists(CrispExePath(Folder)) then
  begin
    ErrorText := 'crispasr.exe not found: ' + CrispExePath(Folder);
    Exit(crrStartFailed);
  end;
  if not FileExists(CrispModelPath(Folder)) then
  begin
    ErrorText := 'MADLAD model not found: ' + CrispModelPath(Folder);
    Exit(crrStartFailed);
  end;

  MayUseGpu := CrispBackendsMayUseGpu(Backends);
  Result := Run(UseCpu, ExitCode);
  // A GPU build uses the GPU unasked and exits (or hangs) instead of
  // falling back when the model does not fit: retry once on the CPU and
  // remember it for the rest of the session (as SE does).
  if (not UseCpu) and MayUseGpu and
     ((Result = crrFailed) or ((Result = crrTimeout) and (Backends <> ''))) then
  begin
    Result := Run(True, ExitCode);
    if Result = crrOK then
      UseCpu := True;
  end;
  if (Result = crrFailed) and (ErrorText = '') then
    ErrorText := 'CrispASR exited with code ' + IntToStr(ExitCode) + '.';
  if (Result = crrOK) and (Trim(Output) = '') then
  begin
    Result := crrFailed;
    if ErrorText = '' then
      ErrorText := 'CrispASR returned no translation.';
  end;
end;

end.
