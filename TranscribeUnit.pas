unit TranscribeUnit;

// FEATURE (0.9.6): "Transcribe the audio" - makes a VO from the audio of the
// video when the project has none. It runs on this PC, with CrispASR 0.8.57
// and the Cohere Transcribe 2.0 model (2B, Q8_0, 14 languages): nothing is
// sent on the internet. (Not the older Cohere Transcribe 03-2026, 13
// languages: CrispASR's backend for this one is cohere_v2.)
//
// The engine is THE CrispASR of VSS, the one "Translate with CrispASR"
// (MADLAD) uses too: its folder is CrispEngineFolder (the CrispASR folder of
// the ini, else <VSS folder>\CrispASR when VSS can write there - a portable
// copy -, else %LOCALAPPDATA%\VisualSubSync_Baguette\CrispASR; the
// uninstaller deletes the last two):
//   crispasr.exe and its DLLs (one of the five builds), .installed.sha256
//   models\cohere-transcribe-2-q8_0.gguf (and madlad400-3b-mt-q4_k.gguf for
//   the translation)
// A CrispASR older than 0.8.57 (VSS 0.9.0-0.9.5 installed 0.8.50 for the
// translation) cannot run this model: the window asks for the update.
//
// One crispasr.exe run per video, in a job object: the model is in memory
// only while it runs, and the run ends with VSS (Cancel, VSS closed or
// stopped).
//
// The steps: VSS's ffmpeg -> 16 kHz mono WAV in a temporary folder ->
// crispasr -l <language> --transcript-mode clean -ojf -> the words with their
// times (ms) -> subtitles: a new subtitle after a silence of more than
// 450 ms, after the end of a sentence (. ? !), or after , ; : past 55
// characters; a subtitle that would last more than 5.5 s or have more than
// 84 characters is cut at its best place (after . ? !, else , ; :, else the
// longest silence) -> SRT, two lines past 42 characters. The temporary
// folder is always deleted.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.SyncObjs, CrispASRDownloadUnit;

const
  // The CrispASR VSS installs (CRISPASR_PINNED_VERSION) and the oldest one
  // that runs Cohere Transcribe 2.0.
  TR_ENGINE_VERSION = CRISPASR_PINNED_VERSION;
  TR_MIN_ENGINE_VERSION = '0.8.57';
  TR_MODEL_NAME = 'cohere-transcribe-2-q8_0.gguf';
  TR_MODEL_TITLE = 'Cohere Transcribe 2.0 (2B, Q8_0)';
  TR_MODEL_URL = 'https://huggingface.co/cstr/cohere-transcribe-2.0-GGUF/resolve/main/' + TR_MODEL_NAME;
  TR_MODEL_SHA256 = '4f9e7fa9b5af1f4f993d6984f2218ffa38502a8578dc821f99aecefbea561820';
  TR_MODEL_SIZE = 2313732064;
  // The CUDA build has code for compute capability 6.0 (Pascal) and newer
  // (crispasr --diagnostics: cuda archs 60 ... 120).
  TR_MIN_COMPUTE_MAJOR = 6;
  // Measured: about 3.4 GB of video memory for a 45-minute episode.
  TR_MIN_VRAM_MB = 4096;
  // Built with CUDA 12.8: older drivers may not run it.
  TR_CUDA_BUILT_WITH = '12.8';
  TR_INI_SECTION = 'Transcription';
  TR_INI_LANGUAGE = 'Language';

type
  // The five builds of CrispASR (CRISPASR_VARIANTS, in the same order), and
  // tvOther: a crispasr.exe that VSS did not install (no .installed.sha256).
  TTrVariant = (tvNone, tvCpu, tvCpuLegacy, tvVulkan, tvCuda, tvCuda13, tvOther);

  TTrLanguage = record
    Code : string;  // ISO 639-1, as crispasr -l wants it
    Name : string;
    Tags : string;  // ISO 639-2 tags of the audio tracks, '|' between
  end;

const
  // The 14 languages of Cohere Transcribe 2.0 (model card).
  TR_LANGUAGES : array[0..13] of TTrLanguage = (
    (Code: 'ar'; Name: 'Arabic'; Tags: 'ara'),
    (Code: 'zh'; Name: 'Chinese (Mandarin)'; Tags: 'zho|chi|cmn'),
    (Code: 'nl'; Name: 'Dutch'; Tags: 'nld|dut'),
    (Code: 'en'; Name: 'English'; Tags: 'eng'),
    (Code: 'fr'; Name: 'French'; Tags: 'fra|fre'),
    (Code: 'de'; Name: 'German'; Tags: 'deu|ger'),
    (Code: 'el'; Name: 'Greek'; Tags: 'ell|gre'),
    (Code: 'it'; Name: 'Italian'; Tags: 'ita'),
    (Code: 'ja'; Name: 'Japanese'; Tags: 'jpn'),
    (Code: 'ko'; Name: 'Korean'; Tags: 'kor'),
    (Code: 'pl'; Name: 'Polish'; Tags: 'pol'),
    (Code: 'pt'; Name: 'Portuguese'; Tags: 'por'),
    (Code: 'es'; Name: 'Spanish'; Tags: 'spa'),
    (Code: 'vi'; Name: 'Vietnamese'; Tags: 'vie'));

type
  TTrGpu = record
    Name : string;
    VramMB : Integer;
    ComputeCap : string; // e.g. '8.9' ('' = the driver does not say)
    Driver : string;
  end;

  // A graphics card of this PC as Windows lists it (any brand).
  TTrAdapter = record
    Name : string;
    Vendor : string;  // 'NVIDIA', 'AMD', 'Intel' or the PCI vendor id
    MemoryMB : Int64; // its own video memory, 0 = not known
  end;

  TTrPcInfo = record
    CpuName : string;
    Avx2Known, Avx2 : Boolean;
    RamMB : Int64;
    FreeDiskMB : Int64;     // on the drive of the transcription folder
    NvidiaDriver : Boolean; // nvidia-smi was found and answered
    CudaVersion : string;   // the newest CUDA the driver runs ('' = unknown)
    Gpus : TArray<TTrGpu>;
    // 0.9.6: every graphics card (registry, read only) and the Vulkan
    // loader of the graphics driver (vulkan-1.dll in System32).
    Adapters : TArray<TTrAdapter>;
    VulkanDll : Boolean;
  end;

  TTrAudioTrack = record
    Index : Integer;   // ffmpeg's 0:a:<Index>
    Lang : string;     // e.g. 'eng' ('' = not set)
    Title : string;
    Desc : string;     // e.g. 'eac3, 5.1(side)'
    IsDefault : Boolean;
  end;

  TTrWord = record
    Text : string;
    StartMs, StopMs : Integer;
  end;

  TTrCue = record
    StartMs, StopMs : Integer;
    Text : string;
  end;

  TTrRunResult = (trrOK, trrFailed, trrCancelled, trrTimeout, trrStartFailed);

// Folder, files -------------------------------------------------------------
// The CrispASR folder of VSS (CrispEngineFolder), shared with the translation.
function TrFolder(const IniFilename : string) : string;
function TrEngineExe(const Folder : string) : string;
function TrModelFile(const Folder : string) : string;
function TrFFmpegExe : string;
// The build in the folder (crispasr.exe and .installed.sha256), tvNone if none.
function TrInstalledVariant(const Folder : string) : TTrVariant;
// Its version: from the hash in .installed.sha256, else crispasr --version.
function TrEngineVersion(const Folder : string) : string;
// An engine that can run the model: installed, 0.8.57 or newer.
function TrEngineReady(const Folder : string) : Boolean;
// 'cpu', 'cpu-legacy', 'vulkan', 'cuda', 'cuda13' ('' for tvNone, tvOther)
function TrVariantId(V : TTrVariant) : string;
function TrVariantFromId(const Id : string) : TTrVariant;
// A build that may run on a graphics card (and falls back to the processor).
function TrVariantIsGpu(V : TTrVariant) : Boolean;
function TrModelInstalled(const Folder : string) : Boolean;
function TrFolderBytes(const Folder : string) : Int64;
// The engine: the files at the top of the folder.
function TrEngineBytes(const Folder : string) : Int64;

function TrVariantName(V : TTrVariant) : string;
function TrVariantZipName(V : TTrVariant) : string;
function TrVariantUrl(V : TTrVariant) : string;
function TrModelUrl : string;
// "Download failed" in plain words: why (no connection, server not
// reached, connection cut, file refused...) and what to do, then the details.
function TrDownloadFailText(const What, Url, Err : string) : string;
function TrVariantSha256(V : TTrVariant) : string;
function TrVariantZipSize(V : TTrVariant) : Int64;
// e.g. "2.31 GB", "9.9 MB"
function TrFormatSize(Bytes : Int64) : string;

// Removes the engine in the folder (if any), unpacks the zip there and
// writes .installed.sha256 (CrispInstallEngine). The models are not touched.
function TrInstallEngine(const Folder, ZipFile : string; V : TTrVariant;
  out ErrorText : string) : Boolean;
function TrDeleteEngine(const Folder : string; out ErrorText : string) : Boolean;
function TrDeleteModel(const Folder : string; out ErrorText : string) : Boolean;
// The engine and the transcription model; the folder too when nothing else
// is left in it (the MADLAD model of the translation stays).
function TrDeleteAll(const Folder : string; out ErrorText : string) : Boolean;
function TrMadladInstalled(const Folder : string) : Boolean;

// This PC -------------------------------------------------------------------
// Reads only: the processor, the memory, the free disk space, and the NVIDIA
// cards and driver as nvidia-smi (installed with the NVIDIA driver) gives
// them. Nothing is installed or changed.
function TrCheckPc(const Folder : string) : TTrPcInfo;
// Can the CUDA 12 build use a card of this PC? GpuText = the card; Why =
// the reason when it cannot; Warning = a doubt (old driver).
function TrGpuUsable(const Info : TTrPcInfo; out GpuText, Why, Warning : string) : Boolean;
// Can this build run on this PC? Text = what it would use (e.g. the card),
// or why it cannot; Warning = a doubt.
function TrVariantPossible(const Info : TTrPcInfo; V : TTrVariant;
  out Text, Warning : string) : Boolean;
// The build to offer on this PC, the first one possible of: CUDA 12 (the
// broadest, GeForce GTX 10 and newer), CUDA 13, Vulkan (a card of any brand
// with 4 GB of its own memory), CPU, CPU - Legacy (no AVX2).
function TrBestVariant(const Info : TTrPcInfo) : TTrVariant;
// "crispasr --diagnostics" of the installed engine: the GPU it can use
// (CUDA or Vulkan device).
function TrEngineGpu(const Folder : string; out Desc : string) : Boolean;

// Languages, tracks -----------------------------------------------------------
function TrLanguageIndex(const Code : string) : Integer;
function TrListAudioTracks(const Video : string; out Tracks : TArray<TTrAudioTrack>;
  out DurationMs : Int64; out ErrorText : string) : Boolean;
// The first track in this language, else the default one, else the first.
function TrPickTrack(const Tracks : TArray<TTrAudioTrack>; const LangCode : string) : Integer;
function TrTrackText(const T : TTrAudioTrack) : string;

// 0.9.6: cuts 16 kHz mono 16-bit raw audio (PcmFile) into WAV pieces
// p000.wav, p001.wav... in Dir, of about TargetSec seconds, each cut in the
// quietest 300 ms within 15 s of the target (so a cut never falls in a
// word). The engine transcribes them in one run (the model is loaded once)
// and writes the result of each piece as soon as it is done: VSS can show
// how far it is. Measured on a 45-minute episode: as many words right as
// in one piece (4.82 % of the words differ from the official subtitles
// against 4.86 %), same times.
function TrSplitAudio(const PcmFile, Dir : string; TargetSec : Integer;
  out Files : TArray<string>; out StartMs : TArray<Int64>; out TotalMs : Int64;
  out ErrorText : string) : Boolean;

// Words, subtitles ----------------------------------------------------------
function TrParseJson(const FileName : string; out Words : TArray<TTrWord>;
  out ErrorText : string) : Boolean;
// 0.9.6: a word that lasts more than 1.5 s starts too early: the model
// sometimes stretches the first word after a silence back into it (13 s
// once). Its start is moved to its end minus 100 ms per letter (0.5 s at
// least). In the 5 188 words of a 45-minute episode, the longest real word
// lasted 1.28 s.
procedure TrFixLongWords(var Words : TArray<TTrWord>);
function TrMakeCues(const Words : TArray<TTrWord>) : TArray<TTrCue>;
// Two lines, cut at the space nearest the middle, past 42 characters.
function TrBreakLine(const S : string) : string;
function TrWriteSrt(const FileName : string; const Cues : TArray<TTrCue>;
  out ErrorText : string) : Boolean;

// Runs a program hidden, in a job object (it ends with VSS). TimeoutMs = 0:
// no limit. CancelEvent may be 0.
function TrRun(const Exe : string; const Args : array of string; TimeoutMs : Cardinal;
  CancelEvent : THandle; out ExitCode : Integer; out StdOut, StdErr : string) : TTrRunResult;

type
  TTrStep = (tsStarting, tsAudio, tsTranscribe, tsTranscribeCpu, tsSubtitles, tsDone);

  TTranscribeThread = class(TThread)
  private
    FLock : TCriticalSection;
    FStep : TTrStep;
    FCancelEvent : THandle;
    FVideo, FFolder, FLang, FOutFile : string;
    FTrack : Integer;
    // The pieces of the audio and their result files (set before tsTranscribe)
    FPieceJson : TArray<string>;
    FPieceStartMs : TArray<Int64>;
    FTotalMs : Int64;
    procedure SetStep(S : TTrStep);
  protected
    procedure Execute; override;
  public
    // Read once the thread has finished.
    Succeeded : Boolean;
    Cancelled : Boolean;
    ErrorText : string;
    CueCount : Integer;
    WordCount : Integer;
    EngineVariant : TTrVariant;
    UsedGpu : Boolean;       // crispasr said it used a GPU device
    FellBackToCpu : Boolean; // the GPU run failed, the CPU run worked
    constructor Create(const AVideo, AFolder, ALang, AOutFile : string; ATrack : Integer);
    destructor Destroy; override;
    function Step : TTrStep;
    // While it transcribes: the audio done (the start of the first piece
    // not done yet) and the whole length.
    procedure GetProgress(out DoneMs, TotalMs : Int64; out PiecesDone, Pieces : Integer);
    procedure Cancel;
  end;

var
  // The test bench only: the files are downloaded from this address
  // instead (same file names), to try downloads that fail. Empty in VSS.
  TrTestUrlBase : string = '';
  // The test bench only: VSS acts as if nvidia-smi were missing (a PC
  // with no NVIDIA card). False in VSS.
  TrTestNoNvidia : Boolean = False;
  // The test bench only: the length of the pieces in seconds (a huge value:
  // one piece, as before 0.9.6). 0 in VSS: PIECE_SEC.
  TrTestPieceSec : Integer = 0;

implementation

uses
  System.IOUtils, System.Types, System.JSON, System.Win.Registry, System.Math,
  System.StrUtils, GlobalUnit, MiscToolsUnit, CrispASRUnit;

const
  // CUDA 13 runs on cards of compute capability 7.5 (GeForce RTX 20, 2018)
  // and newer only, with a driver for CUDA 13.
  TR_MIN_COMPUTE_CUDA13 = 75;
  // Vulkan: a card with 4 GB of its own video memory, as for CUDA.
  TR_MIN_VULKAN_MB = 3800;
  MAX_CPU_THREADS = 8; // the tests ran with -t 8

//------------------------------------------------------------------------------
// Folder, files

function TrFolder(const IniFilename : string) : string;
begin
  Result := CrispEngineFolder(IniFilename, USER_DATA_FOLDER_NAME);
end;

function TrEngineExe(const Folder : string) : string;
begin
  Result := IncludeTrailingPathDelimiter(Folder) + 'crispasr.exe';
end;

function TrModelFile(const Folder : string) : string;
begin
  Result := IncludeTrailingPathDelimiter(Folder) + 'models\' + TR_MODEL_NAME;
end;

function TrFFmpegExe : string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'mkvtoolnix\ffmpeg.exe';
end;

function FileSize64(const FileName : string) : Int64;
var Data : TWin32FileAttributeData;
begin
  Result := -1;
  if GetFileAttributesEx(PChar(FileName), GetFileExInfoStandard, @Data) then
    Result := (Int64(Data.nFileSizeHigh) shl 32) or Int64(Data.nFileSizeLow);
end;

function TrInstalledVariant(const Folder : string) : TTrVariant;
begin
  Result := tvNone;
  if not FileExists(TrEngineExe(Folder)) then
    Exit;
  Result := TrVariantFromId(CrispReadSidecarVariant(Folder));
  if Result = tvNone then
    Result := tvOther;
end;

var
  // crispasr --version of a build VSS does not know, asked once per file.
  gVersionExe : string = '';
  gVersionStamp : Int64 = 0;
  gVersionText : string = '';

function TrEngineVersion(const Folder : string) : string;
var Exe, Backends : string;
    Stamp : Int64;
    Data : TWin32FileAttributeData;
begin
  Result := '';
  Exe := TrEngineExe(Folder);
  if not FileExists(Exe) then
    Exit;
  Result := CrispReadSidecarVersion(Folder);
  if Result <> '' then
    Exit;
  Stamp := 0;
  if GetFileAttributesEx(PChar(Exe), GetFileExInfoStandard, @Data) then
    Stamp := (Int64(Data.ftLastWriteTime.dwHighDateTime) shl 32) or
      Int64(Data.ftLastWriteTime.dwLowDateTime);
  if SameText(Exe, gVersionExe) and (Stamp = gVersionStamp) then
    Exit(gVersionText);
  if not CrispQueryVersion(Folder, Result, Backends) then
    Result := '';
  gVersionExe := Exe;
  gVersionStamp := Stamp;
  gVersionText := Result;
end;

function TrEngineReady(const Folder : string) : Boolean;
var V : string;
begin
  Result := False;
  if TrInstalledVariant(Folder) = tvNone then
    Exit;
  V := TrEngineVersion(Folder);
  Result := (V <> '') and (CrispCompareVersions(V, TR_MIN_ENGINE_VERSION) >= 0);
end;

function TrVariantId(V : TTrVariant) : string;
begin
  if V in [tvCpu..tvCuda13] then
    Result := CRISPASR_VARIANTS[Ord(V) - Ord(tvCpu)]
  else
    Result := '';
end;

function TrVariantFromId(const Id : string) : TTrVariant;
var V : TTrVariant;
begin
  for V := tvCpu to tvCuda13 do
    if SameText(TrVariantId(V), Trim(Id)) then
      Exit(V);
  Result := tvNone;
end;

function TrVariantIsGpu(V : TTrVariant) : Boolean;
begin
  Result := V in [tvVulkan, tvCuda, tvCuda13, tvOther];
end;

function TrModelInstalled(const Folder : string) : Boolean;
begin
  Result := FileSize64(TrModelFile(Folder)) = TR_MODEL_SIZE;
end;

function TrFolderBytes(const Folder : string) : Int64;
var F : string;
begin
  Result := 0;
  if not DirectoryExists(Folder) then
    Exit;
  try
    for F in TDirectory.GetFiles(Folder, '*', TSearchOption.soAllDirectories) do
      Inc(Result, Max(Int64(0), FileSize64(F)));
  except
    // a file in use: the size is only shown
  end;
end;

function TrEngineBytes(const Folder : string) : Int64;
var F : string;
begin
  Result := 0;
  if not DirectoryExists(Folder) then
    Exit;
  for F in TDirectory.GetFiles(Folder) do
    Inc(Result, Max(Int64(0), FileSize64(F)));
end;

function TrVariantName(V : TTrVariant) : string;
begin
  case V of
    tvCpu : Result := 'CPU';
    tvCpuLegacy : Result := 'CPU - Legacy (no AVX2)';
    tvVulkan : Result := 'GPU (Vulkan: AMD, Intel, NVIDIA)';
    tvCuda : Result := 'GPU (NVIDIA, CUDA 12)';
    tvCuda13 : Result := 'GPU (NVIDIA, CUDA 13)';
    tvOther : Result := 'a build VSS did not install';
  else
    Result := 'none';
  end;
end;

function TrVariantZipName(V : TTrVariant) : string;
begin
  Result := CrispVariantZipName(TrVariantId(V));
end;

function TrVariantUrl(V : TTrVariant) : string;
begin
  if TrTestUrlBase <> '' then
    Result := TrTestUrlBase + TrVariantZipName(V)
  else
    Result := CrispVariantUrl(TrVariantId(V));
end;

function TrModelUrl : string;
begin
  if TrTestUrlBase <> '' then
    Result := TrTestUrlBase + TR_MODEL_NAME
  else
    Result := TR_MODEL_URL;
end;

function UrlHost(const Url : string) : string;
var P : Integer;
begin
  Result := Url;
  P := Pos('://', Result);
  if P > 0 then
    Delete(Result, 1, P + 2);
  P := Pos('/', Result);
  if P > 0 then
    Result := Copy(Result, 1, P - 1);
end;

// The Windows error code in the message of the HTTP client: "(12007)"
function WinHttpCode(const Err : string) : Integer;
var P, i : Integer;
begin
  Result := 0;
  P := Pos('(120', Err);
  if P = 0 then
    Exit;
  i := P + 1;
  while (i <= Length(Err)) and CharInSet(Err[i], ['0'..'9']) do
    Inc(i);
  Result := StrToIntDef(Copy(Err, P + 1, i - P - 1), 0);
end;

function TrDownloadFailText(const What, Url, Err : string) : string;
var Host, Why, Todo : string;
    Code : Integer;
begin
  Host := UrlHost(Url);
  Code := WinHttpCode(Err);
  Todo := 'Check the internet connection, then try again.';
  case Code of
    12007:
      Why := Host + ' could not be found: no internet connection, or the name of the site could ' +
        'not be looked up (DNS).';
    12029, 12013, 12014:
      Why := Host + ' could not be reached: no internet connection, or a firewall, an antivirus ' +
        'or a proxy blocks it.';
    12002:
      Why := Host + ' stopped answering (time out).';
    12030, 12031, 12152, 12017:
      Why := 'The connection was cut during the download.';
    12175, 12157, 12045, 12038, 12037, 12044:
      begin
        Why := 'The secure connection to ' + Host + ' failed: an antivirus or a proxy that ' +
          'inspects HTTPS connections, or the date and time of this PC are wrong.';
        Todo := 'Check the date and time of this PC and the antivirus, then try again.';
      end;
  else
    if Pos('The server answered 4', Err) = 1 then
    begin
      Why := Host + ' refused the file or no longer has it (' + Err + ').';
      Todo := 'Try again later; if it goes on, the file has moved and VSS must be updated.';
    end
    else if Pos('The server answered 5', Err) = 1 then
    begin
      Why := Host + ' has a problem on its side (' + Err + ').';
      Todo := 'Try again later.';
    end
    else if Pos('incomplete', Err) > 0 then
      Why := 'The connection was cut during the download (' + Err + ').'
    else if Pos('SHA-256', Err) > 0 then
    begin
      Why := 'The file received is not the expected one.';
      Todo := 'Try again later; if it goes on, tell the VSS team.';
    end
    else if Pos('disk space', Err) > 0 then
    begin
      Why := Err;
      Todo := 'Free some space, then try again.';
    end
    else
      Why := Err;
  end;
  Result := 'Download failed: ' + What + '.' + sLineBreak + sLineBreak + Why + sLineBreak +
    sLineBreak + 'Nothing was installed: what was there before is unchanged. ' + Todo;
  if (Why <> Err) and (Pos(Err, Why) = 0) and (Err <> '') then
    Result := Result + sLineBreak + sLineBreak + 'Details: ' + Err;
end;

function TrVariantSha256(V : TTrVariant) : string;
begin
  Result := CrispVariantSha256(TrVariantId(V));
end;

function TrVariantZipSize(V : TTrVariant) : Int64;
begin
  Result := CrispVariantZipSize(TrVariantId(V));
end;

function TrFormatSize(Bytes : Int64) : string;
begin
  if Bytes >= 1000000000 then
    Result := Format('%.2f GB', [Bytes / 1000000000.0], TFormatSettings.Invariant)
  else
    Result := Format('%.1f MB', [Bytes / 1000000.0], TFormatSettings.Invariant);
end;

function TrInstallEngine(const Folder, ZipFile : string; V : TTrVariant;
  out ErrorText : string) : Boolean;
begin
  // (The zip is in a subfolder: it is not one of the files deleted first.)
  Result := CrispInstallEngine(Folder, ZipFile, TrVariantId(V), ErrorText);
end;

function TrDeleteEngine(const Folder : string; out ErrorText : string) : Boolean;
begin
  Result := CrispDeleteEngineFiles(Folder, ErrorText);
end;

function TrMadladInstalled(const Folder : string) : Boolean;
begin
  Result := FileExists(CrispModelPath(Folder));
end;

function TrDeleteModel(const Folder : string; out ErrorText : string) : Boolean;
var F : string;
begin
  ErrorText := '';
  F := TrModelFile(Folder);
  Result := (not FileExists(F)) or DeleteFile(F);
  if not Result then
    ErrorText := 'Could not delete ' + F + ' (is it in use?).';
end;

function TrDeleteAll(const Folder : string; out ErrorText : string) : Boolean;
var Models : string;
begin
  ErrorText := '';
  Result := True;
  if not DirectoryExists(Folder) then
    Exit;
  // Only what is VSS's: the engine and the transcription model, then the
  // folders if they are empty (the MADLAD model, or a file the user put
  // there, keeps them).
  if not TrDeleteEngine(Folder, ErrorText) then
    Exit(False);
  if not TrDeleteModel(Folder, ErrorText) then
    Exit(False);
  Models := ExtractFileDir(TrModelFile(Folder));
  if DirectoryExists(Models) then
    RemoveDir(Models);
  RemoveDir(Folder);
end;

//------------------------------------------------------------------------------
// Running a program

// Quotes one argument by the rules of CommandLineToArgvW / the MSVC runtime
// (the same as in CrispASRUnit).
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

function StreamText(Stream : TBytesStream) : string;
begin
  if Stream.Size = 0 then
    Exit('');
  try
    Result := TEncoding.UTF8.GetString(Stream.Bytes, 0, Stream.Size);
  except
    Result := TEncoding.ANSI.GetString(Stream.Bytes, 0, Stream.Size);
  end;
end;

type
  // JOBOBJECT_EXTENDED_LIMIT_INFORMATION (declared here: the sizes follow
  // the platform, as SIZE_T and ULONG_PTR do).
  TTrJobBasicLimit = record
    PerProcessUserTimeLimit : Int64;
    PerJobUserTimeLimit : Int64;
    LimitFlags : DWORD;
    MinimumWorkingSetSize : NativeUInt;
    MaximumWorkingSetSize : NativeUInt;
    ActiveProcessLimit : DWORD;
    Affinity : NativeUInt;
    PriorityClass : DWORD;
    SchedulingClass : DWORD;
  end;
  TTrIoCounters = record
    ReadOperationCount, WriteOperationCount, OtherOperationCount : UInt64;
    ReadTransferCount, WriteTransferCount, OtherTransferCount : UInt64;
  end;
  TTrJobExtendedLimit = record
    BasicLimitInformation : TTrJobBasicLimit;
    IoInfo : TTrIoCounters;
    ProcessMemoryLimit : NativeUInt;
    JobMemoryLimit : NativeUInt;
    PeakProcessMemoryUsed : NativeUInt;
    PeakJobMemoryUsed : NativeUInt;
  end;

const
  JOB_INFO_EXTENDED_LIMIT = 9; // JobObjectExtendedLimitInformation
  JOB_LIMIT_KILL_ON_CLOSE = $00002000;

function TrCreateJobObject(lpJobAttributes : Pointer; lpName : PWideChar) : THandle; stdcall;
  external kernel32 name 'CreateJobObjectW';
function TrSetInformationJobObject(hJob : THandle; InfoClass : Integer; Info : Pointer;
  InfoLength : DWORD) : BOOL; stdcall; external kernel32 name 'SetInformationJobObject';
function TrAssignProcessToJobObject(hJob, hProcess : THandle) : BOOL; stdcall;
  external kernel32 name 'AssignProcessToJobObject';

function CreateKillJob : THandle;
var Info : TTrJobExtendedLimit;
begin
  Result := TrCreateJobObject(nil, nil);
  if Result = 0 then
    Exit;
  FillChar(Info, SizeOf(Info), 0);
  Info.BasicLimitInformation.LimitFlags := JOB_LIMIT_KILL_ON_CLOSE;
  if not TrSetInformationJobObject(Result, JOB_INFO_EXTENDED_LIMIT, @Info, SizeOf(Info)) then
  begin
    CloseHandle(Result);
    Result := 0;
  end;
end;

function TrRun(const Exe : string; const Args : array of string; TimeoutMs : Cardinal;
  CancelEvent : THandle; out ExitCode : Integer; out StdOut, StdErr : string) : TTrRunResult;
var
  SA : TSecurityAttributes;
  OutRead, OutWrite, ErrRead, ErrWrite, NulIn, Job : THandle;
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
  StdOut := '';
  StdErr := '';
  Result := trrStartFailed;

  CmdLine := QuoteArg(Exe);
  for i := Low(Args) to High(Args) do
    CmdLine := CmdLine + ' ' + QuoteArg(Args[i]);
  UniqueString(CmdLine); // CreateProcessW may write into the buffer
  WorkDir := ExtractFileDir(Exe);

  SA.nLength := SizeOf(SA);
  SA.lpSecurityDescriptor := nil;
  SA.bInheritHandle := True;
  OutRead := 0; OutWrite := 0; ErrRead := 0; ErrWrite := 0; Job := 0;
  NulIn := INVALID_HANDLE_VALUE;
  OutStream := TBytesStream.Create;
  ErrStream := TBytesStream.Create;
  try
    if not CreatePipe(OutRead, OutWrite, @SA, 0) then
    begin
      StdErr := SysErrorMessage(GetLastError);
      Exit;
    end;
    if not CreatePipe(ErrRead, ErrWrite, @SA, 0) then
    begin
      StdErr := SysErrorMessage(GetLastError);
      Exit;
    end;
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

    if not CreateProcessW(nil, PChar(CmdLine), nil, nil, True,
      CREATE_NO_WINDOW or CREATE_SUSPENDED, nil, PChar(WorkDir), SI, PI) then
    begin
      StdErr := SysErrorMessage(GetLastError);
      Exit;
    end;
    // In a job that is closed with VSS: the program never outlives it.
    Job := CreateKillJob;
    if Job <> 0 then
      TrAssignProcessToJobObject(Job, PI.hProcess);
    ResumeThread(PI.hThread);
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
      Result := trrFailed;
      while True do
      begin
        DrainPipe(OutRead, OutStream);
        DrainPipe(ErrRead, ErrStream);
        W := WaitForMultipleObjects(HandleCount, PWOHandleArray(@Handles), False, 50);
        if W = WAIT_OBJECT_0 then
          Break;
        if (HandleCount = 2) and (W = WAIT_OBJECT_0 + 1) then
        begin
          TerminateProcess(PI.hProcess, 1);
          WaitForSingleObject(PI.hProcess, 5000);
          Exit(trrCancelled);
        end;
        if (W = WAIT_FAILED) or ((TimeoutMs > 0) and (GetTickCount64 - StartTick > TimeoutMs)) then
        begin
          TerminateProcess(PI.hProcess, 1);
          WaitForSingleObject(PI.hProcess, 5000);
          Exit(trrTimeout);
        end;
      end;
      DrainPipe(OutRead, OutStream);
      DrainPipe(ErrRead, ErrStream);
      Code := 0;
      if GetExitCodeProcess(PI.hProcess, Code) then
        ExitCode := Integer(Code);
      if ExitCode = 0 then
        Result := trrOK
      else
        Result := trrFailed;
    finally
      StdOut := StreamText(OutStream);
      StdErr := StreamText(ErrStream);
      CloseHandle(PI.hThread);
      CloseHandle(PI.hProcess);
    end;
  finally
    if Job <> 0 then CloseHandle(Job);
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
// This PC

// VSS is a 32-bit program: System32 is redirected to SysWOW64 for it, where
// nvidia-smi is not; Sysnative is the real System32.
function NvidiaSmiExe : string;
var Win, F : string;
    IsWow : BOOL;
begin
  if TrTestNoNvidia then
    Exit('');
  Win := GetEnvironmentVariable('SystemRoot');
  if Win = '' then
    Win := 'C:\Windows';
  IsWow := False;
  if IsWow64Process(GetCurrentProcess, IsWow) and IsWow then
    F := IncludeTrailingPathDelimiter(Win) + 'Sysnative\nvidia-smi.exe'
  else
    F := IncludeTrailingPathDelimiter(Win) + 'System32\nvidia-smi.exe';
  if FileExists(F) then
    Exit(F);
  // Older drivers
  F := GetEnvironmentVariable('ProgramW6432');
  if F = '' then
    F := GetEnvironmentVariable('ProgramFiles');
  F := IncludeTrailingPathDelimiter(F) + 'NVIDIA Corporation\NVSMI\nvidia-smi.exe';
  if FileExists(F) then
    Result := F
  else
    Result := '';
end;

function CpuName : string;
var R : TRegistry;
begin
  Result := '';
  R := TRegistry.Create(KEY_READ);
  try
    R.RootKey := HKEY_LOCAL_MACHINE;
    if R.OpenKeyReadOnly('HARDWARE\DESCRIPTION\System\CentralProcessor\0') then
    try
      if R.ValueExists('ProcessorNameString') then
        Result := Trim(R.ReadString('ProcessorNameString'));
    finally
      R.CloseKey;
    end;
  finally
    R.Free;
  end;
end;

function SplitCsv(const S : string) : TArray<string>;
var i : Integer;
begin
  Result := S.Split([',']);
  for i := 0 to High(Result) do
    Result[i] := Trim(Result[i]);
end;

// The number after "Version:" on the line that names CUDA ("CUDA Version:
// 12.4" in older drivers, "CUDA UMD Version: 13.4" in newer ones).
function ParseCudaVersion(const Text : string) : string;
var L : TStringList;
    i, p, q : Integer;
    Line : string;
begin
  Result := '';
  L := TStringList.Create;
  try
    L.Text := Text;
    for i := 0 to L.Count - 1 do
    begin
      Line := L[i];
      p := Pos('CUDA', Line);
      if p = 0 then
        Continue;
      q := Pos('Version:', Copy(Line, p, MaxInt));
      if q = 0 then
        Continue;
      Line := Trim(Copy(Line, p + q - 1 + Length('Version:'), MaxInt));
      q := 1;
      while (q <= Length(Line)) and CharInSet(Line[q], ['0'..'9', '.']) do
        Inc(q);
      Result := Copy(Line, 1, q - 1);
      if Result <> '' then
        Exit;
    end;
  finally
    L.Free;
  end;
end;

// '12.8' -> 1208 (0 = unknown)
function VersionNumber(const V : string) : Integer;
var Parts : TArray<string>;
begin
  Result := 0;
  Parts := V.Split(['.']);
  if Length(Parts) = 0 then
    Exit;
  Result := StrToIntDef(Parts[0], 0) * 100;
  if Length(Parts) > 1 then
    Inc(Result, StrToIntDef(Parts[1], 0));
end;

// The graphics cards as Windows lists them (the display adapters' class
// key: read only, no rights needed). Their own memory: qwMemorySize (64-bit,
// recent drivers), else MemorySize (32-bit). Only PCI devices: not the
// virtual screens of remote desktop programs.
// A registry value of 4 or 8 bytes (REG_DWORD, REG_QWORD or REG_BINARY)
// as a number; 0 when it is missing or of another size. A DWORD is read
// unsigned (a card of 4 GB gives $FFF00000 in HardwareInformation.MemorySize).
function RegBytesAsInt64(Key : HKEY; const Name : string) : Int64;
var T, Size : DWORD;
    Buf : array[0..7] of Byte;
begin
  Result := 0;
  FillChar(Buf, SizeOf(Buf), 0);
  Size := SizeOf(Buf);
  if RegQueryValueEx(Key, PChar(Name), nil, @T, @Buf[0], @Size) <> ERROR_SUCCESS then
    Exit;
  if Size = 8 then
    Move(Buf[0], Result, 8)
  else if Size = 4 then
    Result := PCardinal(@Buf[0])^;
end;

function ReadAdapters : TArray<TTrAdapter>;
const
  CLASS_KEY = 'SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}';
var R : TRegistry;
    Keys : TStringList;
    i, n : Integer;
    Id, Ven : string;
    A : TTrAdapter;
    Q : Int64;
begin
  Result := nil;
  R := TRegistry.Create(KEY_READ);
  Keys := TStringList.Create;
  try
    R.RootKey := HKEY_LOCAL_MACHINE;
    if not R.OpenKeyReadOnly(CLASS_KEY) then
      Exit;
    R.GetKeyNames(Keys);
    R.CloseKey;
    for i := 0 to Keys.Count - 1 do
    begin
      try
        if not R.OpenKeyReadOnly(CLASS_KEY + '\' + Keys[i]) then
          Continue;
        try
          if not R.ValueExists('DriverDesc') then
            Continue;
          Id := '';
          if R.ValueExists('MatchingDeviceId') then
            Id := LowerCase(R.ReadString('MatchingDeviceId'));
          if not StartsText('pci\', Id) then
            Continue;
          A := Default(TTrAdapter);
          A.Name := Trim(R.ReadString('DriverDesc'));
          Ven := '';
          n := Pos('ven_', Id);
          if n > 0 then
            Ven := Copy(Id, n + 4, 4);
          if Ven = '10de' then A.Vendor := 'NVIDIA'
          else if Ven = '1002' then A.Vendor := 'AMD'
          else if Ven = '8086' then A.Vendor := 'Intel'
          else A.Vendor := UpperCase(Ven);
          if TrTestNoNvidia and (A.Vendor = 'NVIDIA') then
            Continue;
          // the memory of the card: REG_QWORD on recent drivers, REG_DWORD
          // or REG_BINARY on older ones (TRegistry.ReadBinaryData refuses
          // a REG_QWORD: read the bytes whatever the type)
          Q := RegBytesAsInt64(R.CurrentKey, 'HardwareInformation.qwMemorySize');
          if Q <= 0 then
            Q := RegBytesAsInt64(R.CurrentKey, 'HardwareInformation.MemorySize');
          if Q > 0 then
            A.MemoryMB := Q div (1024 * 1024);
          Result := Result + [A];
        finally
          R.CloseKey;
        end;
      except
        // a key that cannot be read: not a card VSS can tell about
      end;
    end;
  finally
    Keys.Free;
    R.Free;
  end;
end;

function TrCheckPc(const Folder : string) : TTrPcInfo;
var Mem : TMemoryStatusEx;
    FreeAvail, TotalBytes : Int64;
    Smi, Out, Err, Drive : string;
    ExitCode, i : Integer;
    L : TStringList;
    Parts : TArray<string>;
    G : TTrGpu;
    WithCap : Boolean;
begin
  Result := Default(TTrPcInfo);
  Result.CpuName := CpuName;
  case CrispCpuAvx2State of
    avx2Yes : begin Result.Avx2Known := True; Result.Avx2 := True; end;
    avx2No : begin Result.Avx2Known := True; Result.Avx2 := False; end;
  end;
  FillChar(Mem, SizeOf(Mem), 0);
  Mem.dwLength := SizeOf(Mem);
  if GlobalMemoryStatusEx(Mem) then
    Result.RamMB := Int64(Mem.ullTotalPhys) div (1024 * 1024);
  // Free space where the files go (the folder may not exist yet).
  Drive := ExtractFileDrive(Folder);
  if Drive <> '' then
    Drive := IncludeTrailingPathDelimiter(Drive);
  if (Drive <> '') and GetDiskFreeSpaceEx(PChar(Drive), FreeAvail, TotalBytes, nil) then
    Result.FreeDiskMB := FreeAvail div (1000 * 1000);
  Result.Adapters := ReadAdapters;
  Result.VulkanDll := CrispVulkanInstalled;

  Smi := NvidiaSmiExe;
  if Smi = '' then
    Exit;
  // The fields one by one: compute_cap is unknown to old drivers.
  WithCap := True;
  if TrRun(Smi, ['--query-gpu=name,memory.total,compute_cap,driver_version',
    '--format=csv,noheader,nounits'], 15000, 0, ExitCode, Out, Err) <> trrOK then
  begin
    WithCap := False;
    if TrRun(Smi, ['--query-gpu=name,memory.total,driver_version',
      '--format=csv,noheader,nounits'], 15000, 0, ExitCode, Out, Err) <> trrOK then
      Exit;
  end;
  Result.NvidiaDriver := True;
  L := TStringList.Create;
  try
    L.Text := Out;
    for i := 0 to L.Count - 1 do
    begin
      Parts := SplitCsv(L[i]);
      if (WithCap and (Length(Parts) < 4)) or ((not WithCap) and (Length(Parts) < 3)) then
        Continue;
      G := Default(TTrGpu);
      G.Name := Parts[0];
      G.VramMB := StrToIntDef(Parts[1], 0);
      if WithCap then
      begin
        G.ComputeCap := Parts[2];
        G.Driver := Parts[3];
      end
      else
        G.Driver := Parts[2];
      Result.Gpus := Result.Gpus + [G];
    end;
  finally
    L.Free;
  end;
  if TrRun(Smi, [], 15000, 0, ExitCode, Out, Err) = trrOK then
    Result.CudaVersion := ParseCudaVersion(Out);
end;

function TrGpuUsable(const Info : TTrPcInfo; out GpuText, Why, Warning : string) : Boolean;
var i, Major : Integer;
    G : TTrGpu;
    Reasons : string;
begin
  Result := False;
  GpuText := '';
  Why := '';
  Warning := '';
  if not Info.NvidiaDriver then
  begin
    Why := 'No NVIDIA card was found (or its driver is not installed).';
    Exit;
  end;
  if Length(Info.Gpus) = 0 then
  begin
    Why := 'The NVIDIA driver lists no card.';
    Exit;
  end;
  Reasons := '';
  for i := 0 to High(Info.Gpus) do
  begin
    G := Info.Gpus[i];
    Major := StrToIntDef(Copy(G.ComputeCap, 1, Pos('.', G.ComputeCap + '.') - 1), -1);
    if (Major >= 0) and (Major < TR_MIN_COMPUTE_MAJOR) then
    begin
      Reasons := Reasons + G.Name + ': too old (compute capability ' + G.ComputeCap +
        ', 6.0 or newer needed). ';
      Continue;
    end;
    if G.VramMB < TR_MIN_VRAM_MB then
    begin
      Reasons := Reasons + Format('%s: %d MB of video memory (4 GB needed). ', [G.Name, G.VramMB]);
      Continue;
    end;
    GpuText := Format('%s, %.1f GB', [G.Name, G.VramMB / 1024.0], TFormatSettings.Invariant);
    if Major < 0 then
      Warning := 'The driver does not give the generation of the card: if the GPU run fails, ' +
        'VSS runs it again on the processor. ';
    Result := True;
    Break;
  end;
  if not Result then
  begin
    Why := Trim(Reasons);
    Exit;
  end;
  if (Info.CudaVersion <> '') and (VersionNumber(Info.CudaVersion) < 1200) then
  begin
    Result := False;
    Why := 'The NVIDIA driver is too old (it runs CUDA ' + Info.CudaVersion +
      ', CUDA 12 is needed): update it from nvidia.com.';
  end
  else if (Info.CudaVersion <> '') and
    (VersionNumber(Info.CudaVersion) < VersionNumber(TR_CUDA_BUILT_WITH)) then
    Warning := Warning + 'The NVIDIA driver runs CUDA ' + Info.CudaVersion + '; the engine is ' +
      'built with CUDA ' + TR_CUDA_BUILT_WITH + ': update the driver if the GPU run fails.'
  else if Info.CudaVersion = '' then
    Warning := Warning + 'The CUDA version of the driver is not known.';
end;

// CUDA 13: a card of compute capability 7.5 or more with 4 GB, and a
// driver for CUDA 13.
function Cuda13Usable(const Info : TTrPcInfo; out GpuText, Why, Warning : string) : Boolean;
var i, Cap : Integer;
    G : TTrGpu;
    Reasons : string;
begin
  Result := False;
  if not TrGpuUsable(Info, GpuText, Why, Warning) then
    Exit;
  GpuText := '';
  Reasons := '';
  for i := 0 to High(Info.Gpus) do
  begin
    G := Info.Gpus[i];
    Cap := Round(StrToFloatDef(G.ComputeCap, -1, TFormatSettings.Invariant) * 10);
    if (Cap >= 0) and (Cap < TR_MIN_COMPUTE_CUDA13) then
    begin
      Reasons := Reasons + G.Name + ': compute capability ' + G.ComputeCap +
        ', CUDA 13 needs 7.5 (GeForce RTX 20 series) or newer. ';
      Continue;
    end;
    if G.VramMB < TR_MIN_VRAM_MB then
      Continue;
    GpuText := Format('%s, %.1f GB', [G.Name, G.VramMB / 1024.0], TFormatSettings.Invariant);
    Break;
  end;
  if GpuText = '' then
  begin
    Why := Trim(Reasons);
    if Why = '' then
      Why := 'No card for CUDA 13.';
    Exit;
  end;
  if Info.CudaVersion = '' then
  begin
    Why := 'The CUDA version of the NVIDIA driver is not known (CUDA 13 needs a recent driver).';
    Exit;
  end;
  if VersionNumber(Info.CudaVersion) < 1300 then
  begin
    Why := 'The NVIDIA driver runs CUDA ' + Info.CudaVersion + ': CUDA 13 needs a driver ' +
      'of version 580 or newer (nvidia.com), else choose CUDA 12.';
    Exit;
  end;
  Warning := '';
  Result := True;
end;

function TrVariantPossible(const Info : TTrPcInfo; V : TTrVariant;
  out Text, Warning : string) : Boolean;
var i : Integer;
    A : TTrAdapter;
    Unknown, Small : string;
    GpuText, Why : string;
begin
  Result := False;
  Text := '';
  Warning := '';
  case V of
    tvCpu:
      if Info.Avx2Known and not Info.Avx2 then
        Text := 'the processor has no AVX2: choose CPU - Legacy.'
      else
      begin
        Result := True;
        Text := 'on the processor';
        if not Info.Avx2Known then
          Warning := 'VSS could not tell whether the processor has AVX2.';
      end;
    tvCpuLegacy:
      begin
        Result := True;
        Text := 'on the processor, without AVX2';
      end;
    tvCuda:
      begin
        Result := TrGpuUsable(Info, GpuText, Why, Warning);
        if Result then Text := GpuText else Text := Why;
      end;
    tvCuda13:
      begin
        Result := Cuda13Usable(Info, GpuText, Why, Warning);
        if Result then Text := GpuText else Text := Why;
      end;
    tvVulkan:
      begin
        if not Info.VulkanDll then
        begin
          Text := 'Vulkan was not found (it comes with the driver of the graphics card: ' +
            'update the driver).';
          Exit;
        end;
        Unknown := '';
        Small := '';
        for i := 0 to High(Info.Adapters) do
        begin
          A := Info.Adapters[i];
          if A.MemoryMB >= TR_MIN_VULKAN_MB then
          begin
            Text := Format('%s, %.1f GB', [A.Name, A.MemoryMB / 1024.0], TFormatSettings.Invariant);
            Exit(True);
          end;
          if A.MemoryMB <= 0 then
          begin
            if Unknown = '' then Unknown := A.Name;
          end
          else
            Small := Small + Format('%s: %d MB of its own memory. ', [A.Name, A.MemoryMB]);
        end;
        if Unknown <> '' then
        begin
          Result := True;
          Text := Unknown;
          Warning := 'The video memory of this card is not known (4 GB needed): if the GPU ' +
            'run fails, VSS runs it again on the processor.';
          Exit;
        end;
        if Small <> '' then
          Text := Small + 'Vulkan needs a graphics card with 4 GB of its own memory.'
        else
          Text := 'No graphics card was found.';
      end;
  end;
end;

function TrBestVariant(const Info : TTrPcInfo) : TTrVariant;
const
  ORDER : array[0..4] of TTrVariant = (tvCuda, tvCuda13, tvVulkan, tvCpu, tvCpuLegacy);
var i : Integer;
    T, W : string;
begin
  for i := Low(ORDER) to High(ORDER) do
    if TrVariantPossible(Info, ORDER[i], T, W) then
      Exit(ORDER[i]);
  Result := tvCpuLegacy;
end;

function TrEngineGpu(const Folder : string; out Desc : string) : Boolean;
var Out, Err, Line : string;
    ExitCode, i, p : Integer;
    L : TStringList;
begin
  Result := False;
  Desc := '';
  if not FileExists(TrEngineExe(Folder)) then
    Exit;
  if TrRun(TrEngineExe(Folder), ['--diagnostics'], 60000, 0, ExitCode, Out, Err) = trrStartFailed then
    Exit;
  // "[0] gpu    name=CUDA0 desc=NVIDIA GeForce RTX 4090 mem=23036/24563 MiB id=..."
  // (name=Vulkan0 for the Vulkan build)
  L := TStringList.Create;
  try
    L.Text := Out + sLineBreak + Err;
    for i := 0 to L.Count - 1 do
    begin
      Line := Trim(L[i]);
      if Pos('] gpu', Line) = 0 then
        Continue;
      p := Pos('desc=', Line);
      if p > 0 then
      begin
        Desc := Copy(Line, p + 5, MaxInt);
        p := Pos(' mem=', Desc);
        if p > 0 then
          Desc := Copy(Desc, 1, p - 1);
      end;
      Desc := Trim(Desc);
      if Desc = '' then
        Desc := 'GPU device';
      Exit(True);
    end;
  finally
    L.Free;
  end;
end;

//------------------------------------------------------------------------------
// Languages, tracks

function TrLanguageIndex(const Code : string) : Integer;
var i : Integer;
begin
  for i := Low(TR_LANGUAGES) to High(TR_LANGUAGES) do
    if SameText(TR_LANGUAGES[i].Code, Trim(Code)) then
      Exit(i);
  Result := -1;
end;

// "  Duration: 00:45:38.36, start: ..." -> ms
function ParseDuration(const Line : string) : Int64;
var p : Integer;
    S : string;
    Parts : TArray<string>;
    Sec : Double;
begin
  Result := 0;
  p := Pos('Duration:', Line);
  if p = 0 then
    Exit;
  S := Trim(Copy(Line, p + 9, MaxInt));
  p := Pos(',', S);
  if p > 0 then
    S := Copy(S, 1, p - 1);
  Parts := S.Split([':']);
  if Length(Parts) <> 3 then
    Exit;
  Sec := StrToFloatDef(Parts[2], 0, TFormatSettings.Invariant);
  Result := (StrToInt64Def(Parts[0], 0) * 3600 + StrToInt64Def(Parts[1], 0) * 60) * 1000 +
    Round(Sec * 1000);
end;

function TrListAudioTracks(const Video : string; out Tracks : TArray<TTrAudioTrack>;
  out DurationMs : Int64; out ErrorText : string) : Boolean;
var Out, Err, Line, Head, Rest : string;
    ExitCode, i, p, q, n, Last : Integer;
    L : TStringList;
    T : TTrAudioTrack;
    Parts : TArray<string>;
begin
  Result := False;
  Tracks := nil;
  DurationMs := 0;
  ErrorText := '';
  if not FileExists(TrFFmpegExe) then
  begin
    ErrorText := 'ffmpeg.exe was not found in the "mkvtoolnix" folder of VisualSubSync.';
    Exit;
  end;
  // ffmpeg -i alone lists the streams, then stops with "At least one output
  // file must be specified" (exit code 1): the list is what is needed.
  if TrRun(TrFFmpegExe, ['-hide_banner', '-i', Video], 60000, 0, ExitCode, Out, Err) in
    [trrStartFailed, trrTimeout] then
  begin
    ErrorText := 'Could not run ffmpeg: ' + Err;
    Exit;
  end;
  n := 0;
  Last := -1;
  L := TStringList.Create;
  try
    L.Text := Err;
    for i := 0 to L.Count - 1 do
    begin
      Line := L[i];
      if (DurationMs = 0) and (Pos('Duration:', Line) > 0) then
        DurationMs := ParseDuration(Line);
      if Pos('Stream #', Line) > 0 then
      begin
        Last := -1;
        p := Pos(': Audio:', Line);
        if p = 0 then
          Continue;
        T := Default(TTrAudioTrack);
        T.Index := n;
        Inc(n);
        // "Stream #0:1(eng)" or "Stream #0:1[0x2](eng)"
        Head := Copy(Line, 1, p - 1);
        q := LastDelimiter('(', Head);
        if (q > 0) and (Pos(')', Copy(Head, q, MaxInt)) > 0) then
          T.Lang := LowerCase(Copy(Head, q + 1, Pos(')', Copy(Head, q, MaxInt)) - 2));
        if T.Lang = 'und' then
          T.Lang := '';
        Rest := Trim(Copy(Line, p + Length(': Audio:'), MaxInt));
        T.IsDefault := Pos('(default)', Rest) > 0;
        Parts := Rest.Split([', ']);
        if Length(Parts) >= 3 then
          T.Desc := Trim(Parts[0]) + ', ' + Trim(Parts[2])
        else if Length(Parts) >= 1 then
          T.Desc := Trim(Parts[0]);
        Tracks := Tracks + [T];
        Last := High(Tracks);
      end
      else if (Last >= 0) and (Pos('title', Line) > 0) and (Pos(':', Line) > 0) and
        SameText(Trim(Copy(Line, 1, Pos(':', Line) - 1)), 'title') then
        Tracks[Last].Title := Trim(Copy(Line, Pos(':', Line) + 1, MaxInt));
    end;
  finally
    L.Free;
  end;
  if Length(Tracks) = 0 then
  begin
    ErrorText := 'The video has no audio track (or ffmpeg could not read it).';
    Exit;
  end;
  Result := True;
end;

function TrackMatches(const T : TTrAudioTrack; const LangCode : string) : Boolean;
var i : Integer;
    Tags : TArray<string>;
begin
  Result := False;
  i := TrLanguageIndex(LangCode);
  if (i < 0) or (T.Lang = '') then
    Exit;
  Tags := TR_LANGUAGES[i].Tags.Split(['|']);
  for i := 0 to High(Tags) do
    if SameText(Tags[i], T.Lang) then
      Exit(True);
end;

function TrPickTrack(const Tracks : TArray<TTrAudioTrack>; const LangCode : string) : Integer;
var i : Integer;
begin
  for i := 0 to High(Tracks) do
    if TrackMatches(Tracks[i], LangCode) then
      Exit(i);
  for i := 0 to High(Tracks) do
    if Tracks[i].IsDefault then
      Exit(i);
  if Length(Tracks) > 0 then
    Result := 0
  else
    Result := -1;
end;

function TrTrackText(const T : TTrAudioTrack) : string;
begin
  Result := Format('Track %d', [T.Index + 1]);
  if T.Lang <> '' then
    Result := Result + ' (' + T.Lang + ')';
  if T.Title <> '' then
    Result := Result + ' - ' + T.Title;
  if T.Desc <> '' then
    Result := Result + ' - ' + T.Desc;
end;

//------------------------------------------------------------------------------
// Words, subtitles

type
  TWavHeader = packed record
    Riff : array[0..3] of AnsiChar;
    RiffSize : Cardinal;
    Wave : array[0..3] of AnsiChar;
    Fmt : array[0..3] of AnsiChar;
    FmtSize : Cardinal;
    FormatTag, Channels : Word;
    SampleRate, ByteRate : Cardinal;
    BlockAlign, Bits : Word;
    Data : array[0..3] of AnsiChar;
    DataSize : Cardinal;
  end;

function TrSplitAudio(const PcmFile, Dir : string; TargetSec : Integer;
  out Files : TArray<string>; out StartMs : TArray<Int64>; out TotalMs : Int64;
  out ErrorText : string) : Boolean;
const
  RATE = 16000;
  FRAME = RATE div 100; // 10 ms
  QUIET = 30;           // frames: the 300 ms window
  SEARCH = 1500;        // frames: 15 s on each side of the target
  MIN_FRAMES = 500;     // frames: never a piece under 5 s
var Src, Dst : TFileStream;
    NSamples, s, Base : Int64;
    NF, i, Lo, Hi, Best, T, k : Integer;
    Pre : TArray<Int64>;
    Buf : TArray<SmallInt>;
    Got, j : Integer;
    V, BestV : Int64;
    Cuts : TArray<Int64>; // in samples
    H : TWavHeader;
    FileName : string;
begin
  Result := False;
  Files := nil;
  StartMs := nil;
  TotalMs := 0;
  ErrorText := '';
  try
    Src := TFileStream.Create(PcmFile, fmOpenRead or fmShareDenyWrite);
    try
      NSamples := Src.Size div 2;
      if NSamples < RATE div 10 then
      begin
        ErrorText := 'The audio track is empty.';
        Exit;
      end;
      TotalMs := NSamples * 1000 div RATE;
      // The loudness of each 10 ms (only whole frames), summed: Pre[i] is
      // the sum of the frames before i.
      NF := (NSamples - 1) div FRAME;
      SetLength(Pre, NF + 1);
      SetLength(Buf, FRAME * 3200);
      Base := 0;
      V := 0;
      Src.Position := 0;
      repeat
        Got := Src.Read(Buf[0], Length(Buf) * 2) div 2;
        for j := 0 to Got - 1 do
        begin
          s := Base + j;
          if s div FRAME >= NF then
            Break;
          V := V + Abs(Integer(Buf[j]));
          if (s + 1) mod FRAME = 0 then
            Pre[(s + 1) div FRAME] := V;
        end;
        Base := Base + Got;
      until (Got = 0) or (Base div FRAME >= NF);
      // The cuts
      Cuts := [0];
      T := TargetSec * 100;
      while Int64(T) * FRAME < NSamples - Int64(TargetSec) * RATE div 2 do
      begin
        Lo := Max(T - SEARCH, Integer(Cuts[High(Cuts)] div FRAME) + MIN_FRAMES);
        Hi := Min(T + SEARCH, NF - QUIET);
        Best := -1;
        BestV := 0;
        for i := Lo to Hi - 1 do
        begin
          V := Pre[i + QUIET] - Pre[i];
          if (Best < 0) or (V < BestV) then
          begin
            Best := i;
            BestV := V;
          end;
        end;
        if Best < 0 then
          Break;
        Cuts := Cuts + [Int64(Best + QUIET div 2) * FRAME];
        T := Best + QUIET div 2 + TargetSec * 100;
      end;
      Cuts := Cuts + [NSamples];
      Pre := nil;
      Buf := nil;
      // The pieces
      for k := 0 to High(Cuts) - 1 do
      begin
        FileName := IncludeTrailingPathDelimiter(Dir) + Format('p%.3d.wav', [k]);
        H.Riff := 'RIFF';
        H.Wave := 'WAVE';
        H.Fmt := 'fmt ';
        H.FmtSize := 16;
        H.FormatTag := 1;
        H.Channels := 1;
        H.SampleRate := RATE;
        H.ByteRate := RATE * 2;
        H.BlockAlign := 2;
        H.Bits := 16;
        H.Data := 'data';
        H.DataSize := Cardinal((Cuts[k + 1] - Cuts[k]) * 2);
        H.RiffSize := 36 + H.DataSize;
        Dst := TFileStream.Create(FileName, fmCreate);
        try
          Dst.WriteBuffer(H, SizeOf(H));
          Src.Position := Cuts[k] * 2;
          Dst.CopyFrom(Src, (Cuts[k + 1] - Cuts[k]) * 2);
        finally
          Dst.Free;
        end;
        Files := Files + [FileName];
        StartMs := StartMs + [Cuts[k] * 1000 div RATE];
      end;
    finally
      Src.Free;
    end;
    Result := True;
  except
    on E : Exception do
      ErrorText := 'Could not cut the audio into pieces: ' + E.Message;
  end;
end;

function TrParseJson(const FileName : string; out Words : TArray<TTrWord>;
  out ErrorText : string) : Boolean;
var Root : TJSONValue;
    Segs, Ws : TJSONArray;
    Seg, W, Off : TJSONObject;
    i, j : Integer;
    Wd : TTrWord;
    V : TJSONValue;
begin
  Result := False;
  Words := nil;
  ErrorText := '';
  if not FileExists(FileName) then
  begin
    ErrorText := 'CrispASR wrote no result (' + ExtractFileName(FileName) + ').';
    Exit;
  end;
  try
    Root := TJSONObject.ParseJSONValue(TFile.ReadAllText(FileName, TEncoding.UTF8));
  except
    on E : Exception do
    begin
      ErrorText := 'Could not read the result of CrispASR: ' + E.Message;
      Exit;
    end;
  end;
  if not (Root is TJSONObject) then
  begin
    Root.Free;
    ErrorText := 'The result of CrispASR is not what VSS expects.';
    Exit;
  end;
  try
    V := TJSONObject(Root).GetValue('transcription');
    if not (V is TJSONArray) then
    begin
      ErrorText := 'The result of CrispASR has no transcription.';
      Exit;
    end;
    Segs := TJSONArray(V);
    for i := 0 to Segs.Count - 1 do
    begin
      if not (Segs.Items[i] is TJSONObject) then
        Continue;
      Seg := TJSONObject(Segs.Items[i]);
      V := Seg.GetValue('words');
      if not (V is TJSONArray) then
        Continue;
      Ws := TJSONArray(V);
      for j := 0 to Ws.Count - 1 do
      begin
        if not (Ws.Items[j] is TJSONObject) then
          Continue;
        W := TJSONObject(Ws.Items[j]);
        Wd := Default(TTrWord);
        if not W.TryGetValue<string>('text', Wd.Text) then
          Continue;
        Wd.Text := Trim(Wd.Text);
        if Wd.Text = '' then
          Continue;
        V := W.GetValue('offsets');
        if not (V is TJSONObject) then
          Continue;
        Off := TJSONObject(V);
        if not (Off.TryGetValue<Integer>('from', Wd.StartMs) and
          Off.TryGetValue<Integer>('to', Wd.StopMs)) then
          Continue;
        if Wd.StopMs < Wd.StartMs then
          Wd.StopMs := Wd.StartMs;
        Words := Words + [Wd];
      end;
    end;
  finally
    Root.Free;
  end;
  Result := True;
end;

function EndsWithAny(const S, Chars : string) : Boolean;
begin
  Result := (S <> '') and (Pos(S[Length(S)], Chars) > 0);
end;

// The text of Words[First..Last], the words joined by spaces.
function JoinWords(const Words : TArray<TTrWord>; First, Last : Integer) : string;
var i : Integer;
begin
  Result := '';
  for i := First to Last do
    if Result = '' then
      Result := Words[i].Text
    else
      Result := Result + ' ' + Words[i].Text;
end;

// Where to cut Words into two subtitles (the second one starts at the index
// returned, 1..High): after the end of a sentence first, then after , ; :,
// then at the longest silence, avoiding a piece of fewer than 12 characters.
function BestCut(const Words : TArray<TTrWord>) : Integer;
var i, Score, BestScore : Integer;
begin
  Result := High(Words);
  BestScore := Low(Integer);
  for i := 1 to High(Words) do
  begin
    Score := Words[i].StartMs - Words[i - 1].StopMs;
    if EndsWithAny(Words[i - 1].Text, '.?!') then
      Inc(Score, 3000)
    else if EndsWithAny(Words[i - 1].Text, ',;:') then
      Inc(Score, 1500);
    if (Length(JoinWords(Words, 0, i - 1)) < 12) or (Length(JoinWords(Words, i, High(Words))) < 12) then
      Dec(Score, 800);
    if Score > BestScore then
    begin
      BestScore := Score;
      Result := i;
    end;
  end;
end;

// 0.9.6: measured on a 45-minute episode against its official VO (825
// subtitles): 76 % of its starts found within 0.3 s (66 % when a too long
// subtitle was cut right before the word that did not fit, and a sentence
// ended a subtitle only past 1 s), no two sentences in one subtitle (113).
procedure TrFixLongWords(var Words : TArray<TTrWord>);
const
  LONG_MS = 1500;
var i : Integer;
begin
  for i := 0 to High(Words) do
    if Words[i].StopMs - Words[i].StartMs > LONG_MS then
      Words[i].StartMs := Words[i].StopMs - Min(LONG_MS, Max(500, 100 * Length(Words[i].Text)));
end;

function TrMakeCues(const Words : TArray<TTrWord>) : TArray<TTrCue>;
const
  GAP_MS = 450;
  MAX_MS = 5500;
  MAX_CHARS = 84;
  COMMA_CHARS = 55;
var Cur, Both : TArray<TTrWord>;
    i, Cut : Integer;
    Last, W : TTrWord;
    Cues : TArray<TTrCue>;

  procedure Add(const Part : TArray<TTrWord>);
  var C : TTrCue;
  begin
    if Length(Part) = 0 then
      Exit;
    C.StartMs := Part[0].StartMs;
    C.StopMs := Part[High(Part)].StopMs;
    if C.StopMs <= C.StartMs then
      C.StopMs := C.StartMs + 1;
    C.Text := JoinWords(Part, 0, High(Part));
    Cues := Cues + [C];
  end;

  // Part, with W added at its end, lasts or says too much
  function TooLong(const Part : TArray<TTrWord>) : Boolean;
  begin
    Result := (Length(Part) > 0) and ((W.StopMs - Part[0].StartMs > MAX_MS) or
      (Length(JoinWords(Part, 0, High(Part))) + 1 + Length(W.Text) > MAX_CHARS));
  end;

begin
  Cues := nil;
  Cur := nil;
  for i := 0 to High(Words) do
  begin
    W := Words[i];
    if Length(Cur) > 0 then
    begin
      Last := Cur[High(Cur)];
      if (W.StartMs - Last.StopMs > GAP_MS) or EndsWithAny(Last.Text, '.?!') or
         (EndsWithAny(Last.Text, ',;:') and (Length(JoinWords(Cur, 0, High(Cur))) > COMMA_CHARS)) then
      begin
        Add(Cur);
        Cur := nil;
      end
      else if TooLong(Cur) then
      begin
        if Length(Cur) = 1 then
        begin
          Add(Cur);
          Cur := nil;
        end
        else
        begin
          Both := Cur + [W];
          Cut := BestCut(Both);
          Add(Copy(Cur, 0, Cut));
          Cur := Copy(Cur, Cut, MaxInt);
          // what is left may still be too long with W
          if TooLong(Cur) then
          begin
            Add(Cur);
            Cur := nil;
          end;
        end;
      end;
    end;
    Cur := Cur + [W];
  end;
  Add(Cur);
  Result := Cues;
end;

// Two lines past 42 characters, cut at a space near the middle: one where
// both lines have 42 characters or fewer, after . ? ! or , ; : if there is
// one close enough.
function TrBreakLine(const S : string) : string;
var i, Best, Mid, Score, BestScore, LA, LB : Integer;
    A : string;
begin
  Result := S;
  if Length(S) <= 42 then
    Exit;
  Mid := Length(S) div 2;
  Best := 0;
  BestScore := MaxInt;
  for i := 2 to Length(S) - 1 do
    if S[i] = ' ' then
    begin
      A := TrimRight(Copy(S, 1, i - 1));
      LA := Length(A);
      LB := Length(TrimLeft(Copy(S, i + 1, MaxInt)));
      Score := Abs(i - 1 - Mid); // i - 1: the space counted from 0
      if (LA > 42) or (LB > 42) then
        Inc(Score, 100);
      if EndsWithAny(A, '.?!') then
        Dec(Score, 12)
      else if EndsWithAny(A, ',;:') then
        Dec(Score, 6);
      if Score < BestScore then
      begin
        BestScore := Score;
        Best := i;
      end;
    end;
  if Best > 0 then
    Result := TrimRight(Copy(S, 1, Best - 1)) + #13#10 + TrimLeft(Copy(S, Best + 1, MaxInt));
end;

function TrWriteSrt(const FileName : string; const Cues : TArray<TTrCue>;
  out ErrorText : string) : Boolean;
var SL : TStringList;
    i : Integer;
begin
  Result := False;
  ErrorText := '';
  SL := TStringList.Create;
  try
    for i := 0 to High(Cues) do
    begin
      SL.Add(IntToStr(i + 1));
      SL.Add(TimeMsToString(Cues[i].StartMs, ',') + ' --> ' + TimeMsToString(Cues[i].StopMs, ','));
      SL.Add(TrBreakLine(Cues[i].Text));
      SL.Add('');
    end;
    try
      SL.SaveToFile(FileName, TEncoding.UTF8);
      Result := True;
    except
      on E : Exception do
        ErrorText := 'Could not write ' + FileName + ':' + sLineBreak + E.Message;
    end;
  finally
    SL.Free;
  end;
end;

//------------------------------------------------------------------------------
// The thread

constructor TTranscribeThread.Create(const AVideo, AFolder, ALang, AOutFile : string;
  ATrack : Integer);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FLock := TCriticalSection.Create;
  FCancelEvent := CreateEvent(nil, True, False, nil);
  FVideo := AVideo;
  FFolder := AFolder;
  FLang := ALang;
  FOutFile := AOutFile;
  FTrack := ATrack;
  FStep := tsStarting;
end;

destructor TTranscribeThread.Destroy;
begin
  if FCancelEvent <> 0 then
    CloseHandle(FCancelEvent);
  FLock.Free;
  inherited;
end;

procedure TTranscribeThread.SetStep(S : TTrStep);
begin
  FLock.Enter;
  try
    FStep := S;
  finally
    FLock.Leave;
  end;
end;

function TTranscribeThread.Step : TTrStep;
begin
  FLock.Enter;
  try
    Result := FStep;
  finally
    FLock.Leave;
  end;
end;

procedure TTranscribeThread.GetProgress(out DoneMs, TotalMs : Int64;
  out PiecesDone, Pieces : Integer);
begin
  FLock.Enter;
  try
    Pieces := Length(FPieceJson);
    TotalMs := FTotalMs;
    PiecesDone := 0;
    // The engine does the pieces in order.
    while (PiecesDone < Pieces) and FileExists(FPieceJson[PiecesDone]) do
      Inc(PiecesDone);
    if PiecesDone < Pieces then
      DoneMs := FPieceStartMs[PiecesDone]
    else
      DoneMs := FTotalMs;
  finally
    FLock.Leave;
  end;
end;

procedure TTranscribeThread.Cancel;
begin
  if FCancelEvent <> 0 then
    SetEvent(FCancelEvent);
end;

procedure TTranscribeThread.Execute;
const
  PIECE_SEC = 120; // 60 s lost a whole sentence at a cut; 120 s did not
var Tmp, Pcm, Out, Err : string;
    ExitCode, k, j : Integer;
    R : TTrRunResult;
    Words, PieceWords : TArray<TTrWord>;
    Cues : TArray<TTrCue>;
    Files : TArray<string>;
    Starts : TArray<Int64>;
    TotalMs : Int64;

  function RunEngine(NoGpu : Boolean) : TTrRunResult;
  var Args : TArray<string>;
      i : Integer;
  begin
    // No -of: the result of p000.wav is p000.json, written as soon as the
    // piece is done.
    Args := ['-m', TrModelFile(FFolder), '-l', FLang, '--transcript-mode', 'clean', '-ojf'];
    // Always: the GPU build runs on the processor by itself when it finds
    // no usable card, with 4 threads by default (same words and time on
    // the GPU with -t 8).
    Args := Args + ['-t', IntToStr(Max(1, Min(MAX_CPU_THREADS, CPUCount)))];
    if NoGpu then
      Args := Args + ['--no-gpu'];
    for i := 0 to High(Files) do
      if FileExists(FPieceJson[i]) then
        DeleteFile(FPieceJson[i]);
    Args := Args + Files;
    Result := TrRun(TrEngineExe(FFolder), Args, 0, FCancelEvent, ExitCode, Out, Err);
  end;

  function LastLines(const S : string) : string;
  var L : TStringList;
      i : Integer;
  begin
    Result := '';
    L := TStringList.Create;
    try
      L.Text := Trim(S);
      for i := Max(0, L.Count - 4) to L.Count - 1 do
        Result := Result + L[i] + sLineBreak;
    finally
      L.Free;
    end;
    Result := Trim(Result);
  end;

begin
  Succeeded := False;
  Cancelled := False;
  ErrorText := '';
  EngineVariant := TrInstalledVariant(FFolder);
  Tmp := IncludeTrailingPathDelimiter(TPath.GetTempPath) +
    Format('vss_transcribe_%d_%d', [GetCurrentProcessId, GetTickCount]);
  try
    try
      if EngineVariant = tvNone then
      begin
        ErrorText := 'The transcription engine is not installed.';
        Exit;
      end;
      if not TrEngineReady(FFolder) then
      begin
        ErrorText := 'The installed CrispASR (' + TrEngineVersion(FFolder) + ') is too old for ' +
          'this model: ' + TR_MIN_ENGINE_VERSION + ' or newer is needed. Update it in ' +
          '"Engine and model...".';
        Exit;
      end;
      if not TrModelInstalled(FFolder) then
      begin
        ErrorText := 'The model is not installed (or is incomplete).';
        Exit;
      end;
      if not ForceDirectories(Tmp) then
      begin
        ErrorText := 'Could not create the temporary folder ' + Tmp + '.';
        Exit;
      end;
      Pcm := IncludeTrailingPathDelimiter(Tmp) + 'audio.pcm';

      // 1. The audio, 16 kHz mono 16-bit, cut into pieces
      SetStep(tsAudio);
      R := TrRun(TrFFmpegExe, ['-v', 'error', '-y', '-i', FVideo, '-map',
        Format('0:a:%d', [FTrack]), '-ac', '1', '-ar', '16000', '-f', 's16le', '-acodec',
        'pcm_s16le', Pcm], 0, FCancelEvent, ExitCode, Out, Err);
      if R = trrCancelled then
      begin
        Cancelled := True;
        Exit;
      end;
      if (R <> trrOK) or not FileExists(Pcm) then
      begin
        ErrorText := 'ffmpeg could not get the audio of the video.' + sLineBreak + LastLines(Err);
        Exit;
      end;
      if TrTestPieceSec > 0 then
        k := TrTestPieceSec
      else
        k := PIECE_SEC;
      if not TrSplitAudio(Pcm, Tmp, k, Files, Starts, TotalMs, ErrorText) then
        Exit;
      DeleteFile(Pcm);
      FLock.Enter;
      try
        SetLength(FPieceJson, Length(Files));
        for k := 0 to High(Files) do
          FPieceJson[k] := ChangeFileExt(Files[k], '.json');
        FPieceStartMs := Starts;
        FTotalMs := TotalMs;
      finally
        FLock.Leave;
      end;

      // 2. The transcription; a failed GPU run is run again on the CPU
      SetStep(tsTranscribe);
      R := RunEngine(False);
      if R = trrCancelled then
      begin
        Cancelled := True;
        Exit;
      end;
      UsedGpu := TrVariantIsGpu(EngineVariant) and
        ((Pos('backend CUDA', Err) > 0) or (Pos('backend Vulkan', Err) > 0));
      if (R <> trrOK) and TrVariantIsGpu(EngineVariant) then
      begin
        SetStep(tsTranscribeCpu);
        R := RunEngine(True);
        if R = trrCancelled then
        begin
          Cancelled := True;
          Exit;
        end;
        FellBackToCpu := R = trrOK;
        UsedGpu := False;
      end;
      if R <> trrOK then
      begin
        ErrorText := Format('CrispASR stopped with an error (code %d).', [ExitCode]) +
          sLineBreak + LastLines(Err);
        Exit;
      end;

      // 3. The subtitles
      SetStep(tsSubtitles);
      Words := nil;
      for k := 0 to High(Files) do
      begin
        if not TrParseJson(FPieceJson[k], PieceWords, ErrorText) then
          Exit;
        for j := 0 to High(PieceWords) do
        begin
          Inc(PieceWords[j].StartMs, Integer(Starts[k]));
          Inc(PieceWords[j].StopMs, Integer(Starts[k]));
        end;
        Words := Words + PieceWords;
      end;
      TrFixLongWords(Words);
      WordCount := Length(Words);
      if WordCount = 0 then
      begin
        ErrorText := 'No speech was found in this audio track.';
        Exit;
      end;
      Cues := TrMakeCues(Words);
      CueCount := Length(Cues);
      if not TrWriteSrt(FOutFile, Cues, ErrorText) then
        Exit;
      Succeeded := True;
    except
      on E : Exception do
        ErrorText := E.Message;
    end;
  finally
    // The audio and the result are never kept.
    try
      if DirectoryExists(Tmp) then
        TDirectory.Delete(Tmp, True);
    except
    end;
    SetStep(tsDone);
  end;
end;

end.
