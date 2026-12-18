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
//
// 1.0.0, option "Find who speaks" (off unless ticked): the words are cut
// into phrases (a pause of 400 ms or more, or the end of a sentence);
// vss_voices.exe (64-bit, ONNX Runtime on the processor, WeSpeaker's
// ResNet34-LM, in <folder>\voices, the voice pack)
// gives a voice print of each one; the phrases are grouped by voice
// (TrSpeakers); then two subtitles in a row said by two people, both whole
// sentences, one of them short, become one subtitle with dashes
// (TrMakeDialogues).

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.SyncObjs, CrispASRDownloadUnit,
  NetVideoUnit, TranscribeLangUnit;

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
  // 1.0.0: the option "Find who speaks" and its voice pack, unzipped in
  // <folder>\voices: vss_voices.exe, onnxruntime.dll (1.32.0, CPU),
  // voices_resnet34.onnx (WeSpeaker ResNet34-LM, CC BY 4.0, with its sound
  // preparation in front: tools\vss_voices of the repository).
  TR_INI_VOICES = 'FindWhoSpeaks';
  TR_VOICES_DIR = 'voices';
  TR_VOICES_EXE = 'vss_voices.exe';
  TR_VOICES_DLL = 'onnxruntime.dll';
  TR_VOICES_MODEL = 'voices_resnet34.onnx';
  TR_VOICES_MODEL_SIZE = 28080943;
  TR_VOICES_ZIP = 'vss-voices-1.zip';
  TR_VOICES_URL = 'https://github.com/ChippedW/VisualSubSync_Baguette-files/releases/download/voices-1/' +
    TR_VOICES_ZIP;
  TR_VOICES_SHA256 = 'b34ac7c8696351d8440b16b58c5b93d419ac620e87ba1c1d417857a7cffbeae0';
  TR_VOICES_ZIP_SIZE = 33229283;
  TR_VOICES_TITLE = 'Voice pack (WeSpeaker ResNet34)';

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
  // 1.0.1: "Automatic": the engine writes each sentence in the language spoken.
  TR_LANG_AUTO = 'auto';
  TR_LANG_AUTO_NAME = 'Automatic (several languages)';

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

  // 1.0.0: a passage where the engine wrote the same thing again and again,
  // instead of what is said there
  TTrLoop = record
    StartMs : Int64;
    StopMs : Int64;          // -1: the end of the audio
    Old : TArray<TTrWord>;   // its words, what was repeated written once
    // the good words of Old, from the silence before the loop and to the one
    // after it: they stay if they are not found again
    Before, After : TArray<TTrWord>;
    Words : TArray<TTrWord>; // its words once read again
  end;

  TTrCue = record
    StartMs, StopMs : Integer;
    Text : string;
    // 1.0.0: its words (indexes in the words given to TrMakeCues), and
    // Dialogue: Text is two lines with dashes already ("- A"#13#10"- B").
    FirstWord, LastWord : Integer;
    Dialogue : Boolean;
    // 1.0.0, a dialogue: where its first reply ends and its second one
    // starts, and Sure: the two voices are far apart in pitch (TrPitchHz).
    AStopMs, BStartMs : Integer;
    Sure : Boolean;
  end;

  // 1.0.0: words said without a pause of 400 ms and without the end of a
  // sentence inside: one voice print each (indexes in the words).
  TTrPhrase = record
    FirstWord, LastWord : Integer;
    StartMs, StopMs : Integer;
  end;

  TTrPrints = TArray<TArray<Single>>; // one voice print per phrase (zeros: none)

  // 1.0.0: what a subtitle needs to stand alone, from the settings in use
  // (the active preset first), filled by the caller. Find who speaks makes a
  // dialogue only when one of the two replies cannot stand alone.
  TTrFitRules = record
    Active : Boolean;            // False: no such check
    MinDurationMs : Integer;     // [Misc] SpaceKeyMinimalDuration
    BlankMs : Integer;           // [Misc] SpaceKeyBlankBetweenSubtitles
    MaxDurationMs : Integer;     // [Misc] MaximumSubtitleDuration
    SpeedMode : Integer;         // the Speed check: 1 = RS, 2 = CPS, 3 = both
    MaxRs : Double;              // the RS level under the one the Speed check reports (SW4: 27)
    MaxCps : Double;             // [Misc] SpaceKeyCPSTarget
    SceneChanges : TArray<Integer>; // of the video, in ms, sorted; none if no .scenechange
    // [WAVDisplay] SceneChangeStartOffset: the safety zone before a scene
    // change, where a subtitle must not end (the Scene change check)
    SceneStartOffsetMs : Integer;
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
// 1.0.2, "Keep only some languages": the language finder (TranscribeLangUnit),
// in the models folder too.
function TrLidModelFile(const Folder : string) : string;
function TrLidInstalled(const Folder : string) : Boolean;
function TrLidUrl : string;
// The codes of TR_LANGUAGES: the languages of a video when they are not given.
function TrAllLanguageCodes : TArray<string>;
// Takes a subtitle to check out of the VO file (Remove), or puts it back at
// its time. False (ErrorText) when the VO file cannot be changed.
function TrApplyLangItem(const VOFile : string; const Item : TTrLangItem; Remove : Boolean;
  out ErrorText : string) : Boolean;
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

// 1.0.0: the voice pack of "Find who speaks" (<folder>\voices).
function TrVoicesFolder(const Folder : string) : string;
function TrVoicesExe(const Folder : string) : string;
function TrVoicesModel(const Folder : string) : string;
function TrVoicesInstalled(const Folder : string) : Boolean;
function TrVoicesBytes(const Folder : string) : Int64;
function TrVoicesUrl : string;
// Unzips the downloaded pack into <folder>\voices (the old one is replaced).
function TrInstallVoices(const Folder, ZipFile : string; out ErrorText : string) : Boolean;
function TrDeleteVoices(const Folder : string; out ErrorText : string) : Boolean;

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
// how far it is. As many words right as in one piece, same times.
// SearchSec: instead of 15 s; Prefix: instead of p.
function TrSplitAudio(const PcmFile, Dir : string; TargetSec : Integer;
  out Files : TArray<string>; out StartMs : TArray<Int64>; out TotalMs : Int64;
  out ErrorText : string; SearchSec : Integer = 15; const Prefix : string = 'p') : Boolean;

// Words, subtitles ----------------------------------------------------------
function TrParseJson(const FileName : string; out Words : TArray<TTrWord>;
  out ErrorText : string) : Boolean; overload;
// 1.0.0: the same, without the passage where the engine wrote the same thing
// again and again (Loops: none or one, see TrTakeOutLoop)
function TrParseJson(const FileName : string; out Words : TArray<TTrWord>;
  out Loops : TArray<TTrLoop>; out ErrorText : string) : Boolean; overload;
// 0.9.6: a word that lasts more than 1.5 s starts too early: the model
// sometimes stretches the first word after a silence back into it. Its start is moved to its end minus 100 ms per letter (0.5 s at
// least). Real words are shorter.
procedure TrFixLongWords(var Words : TArray<TTrWord>);
function TrMakeCues(const Words : TArray<TTrWord>) : TArray<TTrCue>;
// 1.0.0, "Find who speaks" (see the top of the unit):
// the phrases of the words (as the CrispASR gives them, before TrFixLongWords)
function TrPhrases(const Words : TArray<TTrWord>) : TArray<TTrPhrase>;
// the prints written by vss_voices.exe, Count lines of numbers
function TrReadPrints(const FileName : string; Count : Integer; out Prints : TTrPrints;
  out ErrorText : string) : Boolean;
// a speaker number per phrase (0..SpeakerCount - 1)
function TrSpeakers(const Words : TArray<TTrWord>; const Phrases : TArray<TTrPhrase>;
  const Prints : TTrPrints; out SpeakerCount : Integer) : TArray<Integer>;
// Can Cues[Index] stand alone? Its end may go up to the next subtitle minus
// the blank, the maximum duration, and the safety zone of the first scene
// change after it; it must then last the minimum duration and be no faster
// than MaxRs (and/or MaxCps). True when Rules is not active.
function TrStandsAlone(const Cues : TArray<TTrCue>; Index : Integer; const Rules : TTrFitRules) : Boolean;
// the subtitles with two short replies of two people in a row as one
// subtitle with dashes, when one of them cannot stand alone (Rules);
// WordPhrase: the phrase of each word. BothFit: the pairs left apart because
// both replies stand alone.
function TrMakeDialogues(const Cues : TArray<TTrCue>; const WordPhrase, PhraseSpeaker : TArray<Integer>;
  const Prints : TTrPrints; const Rules : TTrFitRules; out Dialogues, BothFit : Integer) : TArray<TTrCue>;
// The whole step: the phrases of RawWords (the words of Cues, before
// TrFixLongWords), vss_voices.exe of Folder on Pcm (16 kHz mono s16le) with
// its files in TmpDir, the speakers, then Cues with the dialogues. False:
// ErrorText says why (Cues unchanged), or Cancelled.
function TrFindWhoSpeaks(const Folder, Pcm, TmpDir : string; const RawWords : TArray<TTrWord>;
  const Rules : TTrFitRules; var Cues : TArray<TTrCue>; CancelEvent : THandle;
  out SpeakerCount, DialogueCount, BothFitCount : Integer;
  out Cancelled : Boolean; out ErrorText : string) : Boolean;

// Two lines, cut at the space nearest the middle, past 42 characters.
function TrBreakLine(const S : string) : string;
// 1.0.0: the pitch of the voice between StartMs and StopMs of a 16 kHz mono
// s16le file, in Hz (0: not enough voiced sound), and how many dialogues of
// Cues are sure (their two voices 7 semitones apart or more).
function TrPitchHz(Stream : TStream; StartMs, StopMs : Integer) : Double;
function TrSureCount(const Cues : TArray<TTrCue>) : Integer;

// 1.0.0: the dialogues of Find who speaks, kept next to the VO
// (<vo>.dialogues, see TrDialogsFile), so that the ones to check can be
// checked later in "Check the dialogues of the VO": their two replies (times
// and text), Sure (two voices far apart in pitch) and what was decided.
type
  TTrDialogState = (tdsToCheck, tdsTwoPeople, tdsOnePerson);
  TTrDialogItem = record
    AStartMs, AStopMs, BStartMs, BStopMs : Integer;
    Sure : Boolean;
    State : TTrDialogState;
    AText, BText : string;
  end;

function TrDialogsFile(const VOFile : string) : string;
function TrDialogItems(const Cues : TArray<TTrCue>) : TArray<TTrDialogItem>;
function TrWriteDialogs(const FileName : string; const Items : TArray<TTrDialogItem>;
  out ErrorText : string) : Boolean;
function TrReadDialogs(const FileName : string; out Items : TArray<TTrDialogItem>) : Boolean;
// to check: not sure and not decided
function TrDialogsToCheck(const Items : TArray<TTrDialogItem>) : Integer;
// Rewrites the VO file for Item: OnePerson, the dialogue becomes its two
// subtitles again; else the two subtitles become the dialogue again. Their
// text is the one of the VO file now (corrected since, it stays so). False
// (ErrorText) when the VO file no longer has them at these times.
function TrApplyDialog(const VOFile : string; const Item : TTrDialogItem; OnePerson : Boolean;
  out ErrorText : string) : Boolean;
function TrWriteSrt(const FileName : string; const Cues : TArray<TTrCue>;
  out ErrorText : string) : Boolean;

type
  TTrSrtBlock = record
    StartMs, StopMs : Integer;
    Lines : TArray<string>;
  end;

// The subtitles of an SRT file as VSS writes them (number, times, text).
function TrReadSrtBlocks(const FileName : string; out Blocks : TArray<TTrSrtBlock>;
  out ErrorText : string) : Boolean;
function TrWriteSrtBlocks(const FileName : string; const Blocks : TArray<TTrSrtBlock>;
  out ErrorText : string) : Boolean;

// Runs a program hidden, in a job object (it ends with VSS). TimeoutMs = 0:
// no limit. CancelEvent may be 0. Feed: what the program reads on its
// standard input (a video of a network share, see NetVideoUnit).
function TrRun(const Exe : string; const Args : array of string; TimeoutMs : Cardinal;
  CancelEvent : THandle; out ExitCode : Integer; out StdOut, StdErr : string;
  Feed : TNetVideoFeed = nil) : TTrRunResult;

type
  // 1.0.2: tsLanguages, "Keep only some languages" (TranscribeLangUnit)
  TTrStep = (tsStarting, tsAudio, tsTranscribe, tsTranscribeCpu, tsAgain, tsSubtitles, tsVoices,
    tsLanguages, tsDone);

  TTranscribeThread = class(TThread)
  private
    FLock : TCriticalSection;
    FStep : TTrStep;
    FCancelEvent : THandle;
    FVideo, FFolder, FLang, FOutFile : string;
    FTrack : Integer;
    FVoices : Boolean;
    // The pieces of the audio and their result files (set before tsTranscribe)
    FPieceJson : TArray<string>;
    FPieceStartMs : TArray<Int64>;
    FTotalMs : Int64;
    FFeed : TNetVideoFeed; // while VSS reads the video for ffmpeg
    procedure SetStep(S : TTrStep);
    procedure SetFeed(F : TNetVideoFeed);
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
    TranscribeMs : Int64;    // from the start to the words
    LoopCount : Integer;     // 1.0.0: the passages read again (see TTrLoop)
    // 1.0.0, "Find who speaks": done (else VoicesError says why; the VO is
    // written without dialogues), and what it did.
    VoicesDone : Boolean;
    VoicesError : string;
    VoicesMs : Int64;
    SpeakerCount, DialogueCount, CueCountBefore, ShortBefore, ShortAfter : Integer;
    // the pairs left as two subtitles because both replies stand alone
    BothFitCount : Integer;
    // the dialogues whose two voices are far apart in pitch (no need to check)
    SureCount : Integer;
    // Set before Start: what a subtitle needs to stand alone (TTrFitRules).
    Fit : TTrFitRules;
    // 1.0.2, "Keep only some languages" (TranscribeLangUnit), set before
    // Start: the languages kept, codes with commas ('' = all kept), the other languages of the
    // video (none: the 14 of the model), the subtitles kept on each side of
    // a change of language (1 or 2).
    KeepLang : string;
    OtherLangs : TArray<string>;
    KeepMargin : Integer;
    // and what it did: LangError when it could not run (all is kept then)
    LangDone : Boolean;
    LangError : string;
    LangMs : Int64;
    LangKept, LangRemoved, LangToCheck : Integer;
    // the subtitles taken out, written next to the VO ('' = none)
    LangRemovedFile : string;
    // the languages found, most subtitles first: "French 862, Italian 255"
    LangFound : string;
    constructor Create(const AVideo, AFolder, ALang, AOutFile : string; ATrack : Integer;
      AVoices : Boolean = False);
    destructor Destroy; override;
    function Step : TTrStep;
    // While it transcribes: the audio done (the start of the first piece
    // not done yet) and the whole length.
    procedure GetProgress(out DoneMs, TotalMs : Int64; out PiecesDone, Pieces : Integer);
    // While it reads the audio of a video on a network share: the part of
    // the video read, in %; -1 = not known
    function ReadPercent : Integer;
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
  System.StrUtils, System.Zip, System.Character, System.Generics.Collections, GlobalUnit,
  MiscToolsUnit, CrispASRUnit;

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

function TrLidModelFile(const Folder : string) : string;
begin
  Result := IncludeTrailingPathDelimiter(Folder) + 'models\' + TR_LID_NAME;
end;

function TrLidInstalled(const Folder : string) : Boolean;
begin
  Result := FileSize64(TrLidModelFile(Folder)) = TR_LID_SIZE;
end;

function TrLidUrl : string;
begin
  if TrTestUrlBase <> '' then
    Result := TrTestUrlBase + TR_LID_NAME
  else
    Result := TR_LID_URL;
end;

function TrAllLanguageCodes : TArray<string>;
var i : Integer;
begin
  Result := nil;
  for i := Low(TR_LANGUAGES) to High(TR_LANGUAGES) do
    Result := Result + [TR_LANGUAGES[i].Code];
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
  if not TrDeleteVoices(Folder, ErrorText) then
    Exit(False);
  Models := ExtractFileDir(TrModelFile(Folder));
  if DirectoryExists(Models) then
    RemoveDir(Models);
  RemoveDir(Folder);
end;

//------------------------------------------------------------------------------
// 1.0.0: the voice pack

const
  // what the pack holds (deleted by TrDeleteVoices, nothing else)
  VOICES_FILES : array[0..5] of string = (TR_VOICES_EXE, TR_VOICES_DLL, TR_VOICES_MODEL,
    'README.txt', 'LICENSE_onnxruntime.txt', 'ThirdPartyNotices_onnxruntime.txt');

function TrVoicesFolder(const Folder : string) : string;
begin
  Result := IncludeTrailingPathDelimiter(Folder) + TR_VOICES_DIR;
end;

function TrVoicesExe(const Folder : string) : string;
begin
  Result := IncludeTrailingPathDelimiter(TrVoicesFolder(Folder)) + TR_VOICES_EXE;
end;

function TrVoicesModel(const Folder : string) : string;
begin
  Result := IncludeTrailingPathDelimiter(TrVoicesFolder(Folder)) + TR_VOICES_MODEL;
end;

function TrVoicesInstalled(const Folder : string) : Boolean;
begin
  Result := FileExists(TrVoicesExe(Folder)) and
    FileExists(IncludeTrailingPathDelimiter(TrVoicesFolder(Folder)) + TR_VOICES_DLL) and
    (FileSize64(TrVoicesModel(Folder)) = TR_VOICES_MODEL_SIZE);
end;

function TrVoicesBytes(const Folder : string) : Int64;
begin
  Result := TrFolderBytes(TrVoicesFolder(Folder));
end;

function TrVoicesUrl : string;
begin
  if TrTestUrlBase <> '' then
    Result := TrTestUrlBase + TR_VOICES_ZIP
  else
    Result := TR_VOICES_URL;
end;

function TrInstallVoices(const Folder, ZipFile : string; out ErrorText : string) : Boolean;
var Dir, F : string;
    Z : TZipFile;
    i : Integer;
begin
  Result := False;
  ErrorText := '';
  Dir := TrVoicesFolder(Folder);
  if not TrDeleteVoices(Folder, ErrorText) then
    Exit;
  if not ForceDirectories(Dir) then
  begin
    ErrorText := 'Could not create the folder:' + sLineBreak + Dir;
    Exit;
  end;
  try
    Z := TZipFile.Create;
    try
      Z.Open(ZipFile, zmRead);
      // only the files of the pack, flat
      for i := 0 to Z.FileCount - 1 do
      begin
        F := Z.FileNames[i];
        if (Pos('/', F) > 0) or (Pos('\', F) > 0) or (IndexText(F, VOICES_FILES) < 0) then
          Continue;
        Z.Extract(i, Dir, False);
      end;
      Z.Close;
    finally
      Z.Free;
    end;
  except
    on E : Exception do
    begin
      ErrorText := 'Could not unzip the voice pack: ' + E.Message;
      Exit;
    end;
  end;
  Result := TrVoicesInstalled(Folder);
  if not Result then
    ErrorText := 'The voice pack is incomplete: download it again.';
end;

function TrDeleteVoices(const Folder : string; out ErrorText : string) : Boolean;
var Dir, F : string;
    i : Integer;
begin
  Result := True;
  ErrorText := '';
  Dir := TrVoicesFolder(Folder);
  if not DirectoryExists(Dir) then
    Exit;
  for i := Low(VOICES_FILES) to High(VOICES_FILES) do
  begin
    F := IncludeTrailingPathDelimiter(Dir) + VOICES_FILES[i];
    if FileExists(F) and not DeleteFile(F) then
    begin
      ErrorText := 'Could not delete ' + F + ' (is it in use?).';
      Exit(False);
    end;
  end;
  RemoveDir(Dir); // kept if something else is in it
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
  CancelEvent : THandle; out ExitCode : Integer; out StdOut, StdErr : string;
  Feed : TNetVideoFeed = nil) : TTrRunResult;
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
    if Assigned(Feed) then
      SI.hStdInput := Feed.StdInput;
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
    // 1.0.0: hidden, Windows could slow it down a lot (Find who speaks: 7 s
    // at full speed, 102 s in efficiency mode)
    FullSpeed(PI.hProcess);
    if Assigned(Feed) then
      Feed.Start;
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
  // "[0] gpu    name=CUDA0 desc=<name of the card> mem=<free>/<total> MiB id=..."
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
  out ErrorText : string; SearchSec : Integer; const Prefix : string) : Boolean;
const
  RATE = 16000;
  FRAME = RATE div 100; // 10 ms
  QUIET = 30;           // frames: the 300 ms window
  MIN_FRAMES = 500;     // frames: never a piece under 5 s
var Src, Dst : TFileStream;
    NSamples, s, Base : Int64;
    NF, i, Lo, Hi, Best, T, k, Search : Integer; // Search: frames, on each side of the target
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
  Search := SearchSec * 100;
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
        Lo := Max(T - Search, Integer(Cuts[High(Cuts)] div FRAME) + MIN_FRAMES);
        Hi := Min(T + Search, NF - QUIET);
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
        FileName := IncludeTrailingPathDelimiter(Dir) + Format('%s%.3d.wav', [Prefix, k]);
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

// 1.0.0: Japanese and Chinese. No space between their words, and a
// character takes the room of two letters (TrTextLen, for every length rule).
function TrIsCJK(C : Char) : Boolean;
begin
  case Ord(C) of
    $3000..$30FF, $3400..$4DBF, $4E00..$9FFF, $F900..$FAFF, $FF00..$FFEF: Result := True;
  else
    Result := False;
  end;
end;

// A Korean character is as wide as a Japanese one, but Korean puts spaces
// between its words: it counts two letters too.
function TrTextLen(const S : string) : Integer;
var i : Integer;
begin
  Result := Length(S);
  for i := 1 to Length(S) do
    if TrIsCJK(S[i]) or ((Ord(S[i]) >= $AC00) and (Ord(S[i]) <= $D7A3)) or
       ((Ord(S[i]) >= $1100) and (Ord(S[i]) <= $11FF)) or ((Ord(S[i]) >= $3130) and (Ord(S[i]) <= $318F)) then
      Inc(Result);
end;

const
  // the end of a sentence, and , ; : (also the Japanese and Chinese ones,
  // and the Arabic ? , ;)
  TR_SENTENCE_MARKS = '.?!' + #$3002 + #$FF1F + #$FF01 + #$061F;
  TR_COMMA_MARKS = ',;:' + #$3001 + #$FF0C + #$FF1B + #$FF1A + #$060C + #$061B;

// a mark that goes with the word before it: , . ? ! ... (also the Japanese
// one, made of middle dots) and closing brackets
function TrIsClosingMark(C : Char) : Boolean;
begin
  Result := (Pos(C, TR_SENTENCE_MARKS + TR_COMMA_MARKS + ')' + #$FF0E + #$2026 + #$30FB +
    #$300D + #$300F + #$FF09) > 0);
end;

// The text of the tokens of a piece, with the characters written in several
// bytes (<0xE5><0xAF><0x82>) put back together, without the start-of-word
// mark of the tokenizer.
function TrTokensText(const Tokens : TJSONArray; KeepSpaces : Boolean) : string;
var Bytes : TBytes;
    i : Integer;
    T : string;

  // The bytes as UTF-8. The engine can give a character cut short (two
  // bytes of three, in Chinese): its bytes are left out, one by one, and the
  // whole characters after them kept.
  procedure Flush;
  var k, n : Integer;
  begin
    k := 0;
    while k < Length(Bytes) do
    begin
      case Bytes[k] of
        $00..$7F : n := 1;
        $C2..$DF : n := 2;
        $E0..$EF : n := 3;
        $F0..$F4 : n := 4;
      else
        n := 0;
      end;
      if (n > 0) and (k + n <= Length(Bytes)) then
      try
        Result := Result + TEncoding.UTF8.GetString(Bytes, k, n);
        Inc(k, n);
        Continue;
      except
        on EEncodingError do ;
      end;
      Inc(k);
    end;
    Bytes := nil;
  end;

begin
  Result := '';
  Bytes := nil;
  for i := 0 to Tokens.Count - 1 do
  begin
    if not ((Tokens.Items[i] is TJSONObject) and
      TJSONObject(Tokens.Items[i]).TryGetValue<string>('text', T)) then
      Continue;
    if (Length(T) = 6) and T.StartsWith('<0x') and T.EndsWith('>') and
       (StrToIntDef('$' + Copy(T, 4, 2), -1) >= 0) then
      Bytes := Bytes + [Byte(StrToInt('$' + Copy(T, 4, 2)))]
    else
    begin
      Flush;
      if KeepSpaces then
        Result := Result + StringReplace(T, #$2581, ' ', [rfReplaceAll])
      else
        Result := Result + StringReplace(T, #$2581, '', [rfReplaceAll]);
    end;
  end;
  Flush;
end;

// 1.0.0: the marks that French and other languages write after a space
// (debat ?, 50 %). The engine leaves them out of its words.
const
  TR_SPACED_MARKS = '?!:;%';

function TrOnlySpacedMarks(const S : string) : Boolean;
var C : Char;
begin
  Result := Trim(S) <> ''; // a mark, not only spaces
  for C in S do
    if (Pos(C, TR_SPACED_MARKS) = 0) and not C.IsWhiteSpace then
      Exit(False);
end;

// The marks to put back after a word: the engine can write a hundred of them
// in a row ("! ! ! !"). Not the same mark again after a space, and never more
// than three.
function TrTidyMarks(const S : string) : string;
var i, Count : Integer;
    Last : Char;
begin
  Result := '';
  Count := 0;
  Last := #0;
  for i := 1 to Length(S) do
    if S[i].IsWhiteSpace then
    begin
      if (Result <> '') and not Result[Length(Result)].IsWhiteSpace then
        Result := Result + ' ';
    end
    else if (Count < 3) and ((S[i] <> Last) or not Result[Length(Result)].IsWhiteSpace) then
    begin
      Result := Result + S[i];
      Last := S[i];
      Inc(Count);
    end;
  Result := Trim(Result);
end;

// 1.0.0: in Japanese and Chinese (CJK), the words of the engine have no
// commas, full stops, ? or !, and lack the characters written in several
// bytes (the first one of "sabishii", for instance). They are taken back
// from the text of the tokens T: a mark goes at the end of the word before
// it (not the same mark again and again: the engine can write a hundred),
// up to six characters at the start of the word after it (more is text the
// engine left out of its words: it stays out). A number cut into one word per
// digit (4 5) is one word again.
// In the other languages, only the marks written after a space (? ! : ; %)
// are taken back, with their space, at the end of the word before them.
// If the words cannot be found in T, they stay as they are.
procedure TrTakeBackMarks(var Ws : TArray<TTrWord>; const T : string; CJK : Boolean);
const
  MAX_TAKEN = 6;
var Res : TArray<TTrWord>;
    i, p, n, Before, Letters : Integer;
    W, Pending, Gap : string;
    Wd : TTrWord;

  // a closing mark at the end of the word before: not the same one twice
  // (an ellipsis, yes), never more than three
  procedure AddMark(C : Char);
  var X : string;
  begin
    X := Res[n - 1].Text;
    if (Length(X) >= 3) and TrIsClosingMark(X[Length(X)]) and TrIsClosingMark(X[Length(X) - 1]) and
       TrIsClosingMark(X[Length(X) - 2]) then
      Exit;
    if (X[Length(X)] = C) and (Pos(C, '.' + #$2026 + #$30FB) = 0) then
      Exit;
    Res[n - 1].Text := X + C;
  end;

  // a character the next word lacks (a mark: not the same one twice)
  procedure AddPending(C : Char);
  begin
    if not TrIsClosingMark(C) then
      Inc(Letters)
    else if (Pending <> '') and (Pending[Length(Pending)] = C) and (Pos(C, '.' + #$2026 + #$30FB) = 0) then
      Exit;
    Pending := Pending + C;
  end;

  function Found : Boolean;
  begin
    Result := Copy(T, p, Length(W)) = W;
    if Result and not CJK then // where a word starts
      Result := (p = 1) or T[p - 1].IsWhiteSpace;
  end;

  procedure AddGap;
  begin
    if (n > 0) and TrOnlySpacedMarks(Gap) then
      if Gap[1].IsWhiteSpace then
        Res[n - 1].Text := Res[n - 1].Text + ' ' + TrTidyMarks(Gap)
      else
        Res[n - 1].Text := Res[n - 1].Text + TrTidyMarks(Gap);
  end;

begin
  if Length(Ws) = 0 then
    Exit;
  SetLength(Res, Length(Ws));
  n := 0;
  p := 1;
  for i := 0 to High(Ws) do
  begin
    W := Ws[i].Text;
    Pending := '';
    Letters := 0;
    Gap := '';
    Before := p;
    while (p <= Length(T)) and not Found do
    begin
      if not CJK then
        Gap := Gap + T[p]
      else if (n > 0) and (Pending = '') and TrIsClosingMark(T[p]) then
        AddMark(T[p])
      else if not T[p].IsWhiteSpace then
        AddPending(T[p]);
      Inc(p);
    end;
    if p > Length(T) then
      Exit;
    if not CJK then
      AddGap;
    if Letters > MAX_TAKEN then
      Pending := '';
    Wd := Ws[i];
    if CJK and (n > 0) and (p = Before) and CharInSet(W[1], ['0'..'9']) and
       CharInSet(Res[n - 1].Text[Length(Res[n - 1].Text)], ['0'..'9']) then
    begin
      Res[n - 1].Text := Res[n - 1].Text + W;
      Res[n - 1].StopMs := Wd.StopMs;
    end
    else
    begin
      Wd.Text := Pending + W;
      Res[n] := Wd;
      Inc(n);
    end;
    Inc(p, Length(W));
  end;
  Gap := Copy(T, p, MaxInt);
  if not CJK then
    AddGap
  else
  begin
    // after the last word: its marks, and a few characters it lacks
    Pending := '';
    Letters := 0;
    while p <= Length(T) do
    begin
      if (Pending = '') and TrIsClosingMark(T[p]) then
        AddMark(T[p])
      else if not T[p].IsWhiteSpace then
        AddPending(T[p]);
      Inc(p);
    end;
    if Letters <= MAX_TAKEN then
      Res[n - 1].Text := Res[n - 1].Text + Pending;
  end;
  Ws := Copy(Res, 0, n);
end;

//------------------------------------------------------------------------------
// 1.0.0: the engine can be caught in a loop (on a scream, a song, a passage in
// another language): it writes the same letter, word or sentence dozens of
// times, and not what is said meanwhile, sometimes to the end of the piece.
// Over a film and videos in 12 languages, what people really repeat stays
// under 100 letters in a row (a jingle: 84) and under 12 times (a short word
// of a Chinese film); the loops are longer, or go on for 14 times and more.

// The letters and digits of S, in lower case.
function TrLetters(const S : string) : string;
var C : Char;
begin
  Result := '';
  for C in S do
    if C.IsLetterOrDigit then
      Result := Result + C.ToLower;
end;

function TrSentenceEnd(const S : string) : Boolean; forward;

// What N (TrLetters) repeats: at least 4 times in a row and 100 letters in
// all, or 15 times and 40 letters ("oui, oui, oui"...). First..Last covers all the loops of N, and the smaller repetitions
// right next to them.
function TrFindLoop(const N : string; out First, Last : Integer) : Boolean;
const
  MAX_UNIT = 150;  // letters: the longest thing repeated
  MIN_TIMES = 4;
  MIN_LETTERS = 100;
  MANY_TIMES = 15;
  MANY_LETTERS = 40;
  MIN_SMALL = 8;
  NEAR = 40;
type
  TRun = record
    First, Last : Integer;
  end;
var Small : TArray<TRun>;
    R : TRun;
    u, i, j, Len : Integer;
    Again : Boolean;
begin
  First := 0;
  Last := -1;
  Small := nil;
  for u := 1 to Min(MAX_UNIT, Length(N) div MIN_TIMES) do
  begin
    i := u + 1;
    while i <= Length(N) do
    begin
      j := i;
      while (j <= Length(N)) and (N[j] = N[j - u]) do
        Inc(j);
      if j - i >= u * (MIN_TIMES - 1) then
      begin
        R.First := i - u;
        R.Last := j - 1;
        Len := TrTextLen(Copy(N, R.First, R.Last - R.First + 1));
        if (Len >= MIN_LETTERS) or ((Len >= MANY_LETTERS) and
          (R.Last - R.First + 1 >= u * MANY_TIMES)) then
        begin
          if (First = 0) or (R.First < First) then
            First := R.First;
          Last := Max(Last, R.Last);
        end
        else if Len >= MIN_SMALL then
          Small := Small + [R];
      end;
      i := j + 1;
    end;
  end;
  Result := First > 0;
  if not Result then
    Exit;
  repeat
    Again := False;
    for R in Small do
      if (R.First <= Last + NEAR) and (R.Last >= First - NEAR) and
        ((R.First < First) or (R.Last > Last)) then
      begin
        First := Min(First, R.First);
        Last := Max(Last, R.Last);
        Again := True;
      end;
  until not Again;
end;

// The words Ws[First..Last], what they repeat (4 times or more) written once.
function TrWithoutRepeats(const Ws : TArray<TTrWord>; First, Last : Integer) : TArray<TTrWord>;
const
  MAX_WORDS = 20;
var T : TArray<string>;
    i, u, j, Times, BestU, BestTimes : Integer;
begin
  Result := nil;
  SetLength(T, Length(Ws));
  for i := First to Last do
    T[i] := TrLetters(Ws[i].Text);
  i := First;
  while i <= Last do
  begin
    BestU := 0;
    BestTimes := 0;
    for u := 1 to MAX_WORDS do
    begin
      j := i + u;
      while (j <= Last) and (T[j] = T[j - u]) do
        Inc(j);
      Times := (j - i) div u;
      if Times >= 4 then
      begin
        BestU := u;
        BestTimes := Times;
        Break;
      end;
    end;
    if BestU = 0 then
    begin
      Result := Result + [Ws[i]];
      Inc(i);
    end
    else
    begin
      Result := Result + Copy(Ws, i, BestU);
      Inc(i, BestU * BestTimes);
    end;
  end;
end;

// Takes the loop out of Words, the words of a piece whose whole text is Text.
// The passage goes from a silence (or the end of a sentence) before the loop
// to one after it: the engine leaves out words, all those of a long scream for
// instance, so the words before and after are the ones that follow each other
// in Text without a hole, from its start and from its end.
function TrTakeOutLoop(var Words : TArray<TTrWord>; const Text : string;
  out Loop : TTrLoop) : Boolean;
const
  SILENCE_MS = 250;
  MAX_BACK = 12;     // words
  MAX_BACK_MS = 6000;
var N, W : string;
    A, B, i, k, p, Slack, Prev, Next : Integer;
    Found : Boolean;
begin
  Loop := Default(TTrLoop);
  N := TrLetters(Text);
  Result := TrFindLoop(N, A, B);
  if not Result then
    Exit;
  // the last word before the loop
  Prev := -1;
  p := 1;
  for i := 0 to High(Words) do
  begin
    W := TrLetters(Words[i].Text);
    if W = '' then
      Continue;
    Slack := 2;
    if TrIsCJK(W[1]) then
      Slack := 6;
    Found := False;
    for k := 0 to Slack do
      if Copy(N, p + k, Length(W)) = W then
      begin
        Found := True;
        p := p + k + Length(W);
        Break;
      end;
    if not Found or (p > A) then
      Break;
    Prev := i;
  end;
  // the first word after it
  Next := Length(Words);
  p := Length(N);
  for i := High(Words) downto Prev + 1 do
  begin
    W := TrLetters(Words[i].Text);
    if W = '' then
      Continue;
    Slack := 2;
    if TrIsCJK(W[1]) then
      Slack := 6;
    Found := False;
    for k := 0 to Slack do
      if (p - k - Length(W) >= 0) and (Copy(N, p - k - Length(W) + 1, Length(W)) = W) then
      begin
        Found := True;
        p := p - k - Length(W);
        Break;
      end;
    if not Found or (p < B) then
      Break;
    Next := i;
  end;
  // from a silence before...
  if Prev >= 0 then
  begin
    Loop.StartMs := Words[Prev].StopMs;
    if not TrSentenceEnd(Words[Prev].Text) then
      for k := Prev - 1 downto Max(0, Prev - MAX_BACK) do
      begin
        if Words[Prev].StopMs - Words[k + 1].StartMs > MAX_BACK_MS then
          Break;
        if (Words[k + 1].StartMs - Words[k].StopMs >= SILENCE_MS) or
          TrSentenceEnd(Words[k].Text) then
        begin
          Loop.StartMs := (Words[k].StopMs + Words[k + 1].StartMs) div 2;
          Loop.Before := Copy(Words, k + 1, Prev - k);
          Prev := k;
          Break;
        end;
      end;
  end;
  // ...to a silence after
  Loop.StopMs := -1;
  if Next < Length(Words) then
  begin
    Loop.StopMs := Words[Next].StartMs;
    for k := Next to Min(High(Words) - 1, Next + MAX_BACK) do
    begin
      if Words[k].StopMs - Words[Next].StartMs > MAX_BACK_MS then
        Break;
      if (Words[k + 1].StartMs - Words[k].StopMs >= SILENCE_MS) or
        TrSentenceEnd(Words[k].Text) then
      begin
        Loop.StopMs := (Words[k].StopMs + Words[k + 1].StartMs) div 2;
        Loop.After := Copy(Words, Next, k + 1 - Next);
        Next := k + 1;
        Break;
      end;
    end;
    Loop.StopMs := Max(Loop.StopMs, Loop.StartMs);
  end;
  Loop.Old := TrWithoutRepeats(Words, Prev + 1, Next - 1);
  Words := Copy(Words, 0, Prev + 1) + Copy(Words, Next, MaxInt);
end;

// Puts the words of a passage back among Words, both with the same times.
procedure TrPutBack(var Words : TArray<TTrWord>; const New : TArray<TTrWord>; AtMs : Int64);
var i : Integer;
begin
  i := 0;
  while (i < Length(Words)) and (Words[i].StartMs < AtMs) do
    Inc(i);
  Words := Copy(Words, 0, i) + New + Copy(Words, i, MaxInt);
end;

// The good words of the passage, Before and After, go back to its new words
// where less than half of their letters are found again at the same time.
procedure TrKeepGoodWords(var Loop : TTrLoop);
const
  MARGIN_MS = 500;

  function Lost(const Good : TArray<TTrWord>) : Boolean;
  var W : TTrWord;
      Want, Got : Integer;
  begin
    Want := 0;
    for W in Good do
      Inc(Want, TrTextLen(TrLetters(W.Text)));
    Got := 0;
    for W in Loop.Words do
      if (W.StartMs >= Good[0].StartMs - MARGIN_MS) and
        (W.StartMs <= Good[High(Good)].StopMs + MARGIN_MS) then
        Inc(Got, TrTextLen(TrLetters(W.Text)));
    Result := Got * 2 < Want;
  end;

var n : Integer;
begin
  if (Length(Loop.Before) > 0) and Lost(Loop.Before) then
  begin
    n := 0;
    while (n < Length(Loop.Words)) and
      (Loop.Words[n].StartMs < Loop.Before[High(Loop.Before)].StopMs) do
      Inc(n);
    Loop.Words := Loop.Before + Copy(Loop.Words, n, MaxInt);
  end;
  if (Length(Loop.After) > 0) and Lost(Loop.After) then
  begin
    n := Length(Loop.Words);
    while (n > 0) and (Loop.Words[n - 1].StartMs >= Loop.After[0].StartMs) do
      Dec(n);
    if (n > 0) and (Loop.Words[n - 1].StopMs > Loop.After[0].StartMs) then
      Loop.Words[n - 1].StopMs := Loop.After[0].StartMs;
    Loop.Words := Copy(Loop.Words, 0, n) + Loop.After;
  end;
end;

function TrReadJson(const FileName : string; out Words : TArray<TTrWord>;
  out Text, ErrorText : string) : Boolean;
var Root : TJSONValue;
    Segs, Ws : TJSONArray;
    Seg, W, Off : TJSONObject;
    i, j : Integer;
    Wd : TTrWord;
    V : TJSONValue;
    SegWords : TArray<TTrWord>;
    CJK : Boolean;
    T : string;
begin
  Result := False;
  Words := nil;
  Text := '';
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
      if not (V is TJSONArray) or (TJSONArray(V).Count = 0) then
      begin
        // no words, but a text (a long scream): a loop can be in it
        if Seg.GetValue('tokens') is TJSONArray then
          Text := Text + TrTokensText(TJSONArray(Seg.GetValue('tokens')), True) + ' ';
        Continue;
      end;
      Ws := TJSONArray(V);
      SegWords := nil;
      CJK := False;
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
        CJK := CJK or TrIsCJK(Wd.Text[1]) or TrIsCJK(Wd.Text[Length(Wd.Text)]);
        SegWords := SegWords + [Wd];
      end;
      if Seg.GetValue('tokens') is TJSONArray then
      begin
        T := TrTokensText(TJSONArray(Seg.GetValue('tokens')), not CJK);
        Text := Text + T + ' ';
        TrTakeBackMarks(SegWords, T, CJK);
      end;
      Words := Words + SegWords;
    end;
  finally
    Root.Free;
  end;
  Result := True;
end;

function TrParseJson(const FileName : string; out Words : TArray<TTrWord>;
  out ErrorText : string) : Boolean;
var Text : string;
begin
  Result := TrReadJson(FileName, Words, Text, ErrorText);
end;

function TrParseJson(const FileName : string; out Words : TArray<TTrWord>;
  out Loops : TArray<TTrLoop>; out ErrorText : string) : Boolean;
var Text : string;
    Loop : TTrLoop;
begin
  Loops := nil;
  Result := TrReadJson(FileName, Words, Text, ErrorText);
  if Result and TrTakeOutLoop(Words, Text, Loop) then
    Loops := [Loop];
end;

function EndsWithAny(const S, Chars : string) : Boolean;
begin
  Result := (S <> '') and (Pos(S[Length(S)], Chars) > 0);
end;

// 1.0.0: the last word of S, without the quotes, bracket or dash before it.
function TrLastWord(const S : string) : string;
begin
  Result := Copy(S, LastDelimiter(' ', S) + 1, MaxInt);
  while (Result <> '') and (Pos(Result[1], '"''(-' + #$2018 + #$201C) > 0) do
    Delete(Result, 1, 1);
end;

// S ends with a title before a name: Mr. Dr. ... is not the end of a sentence.
function TrEndsWithTitle(const S : string) : Boolean;
const
  TITLES = ' mr. mrs. ms. mx. dr. st. prof. sgt. lt. capt. col. gen. cmdr. det. insp. rev. mt. ft. vs. ';
begin
  Result := EndsWithAny(S, '.') and (Pos(' ' + LowerCase(TrLastWord(S)) + ' ', TITLES) > 0);
end;

// S ends a sentence: . ? ! but not after Mr. Dr. ...
function TrSentenceEnd(const S : string) : Boolean;
begin
  Result := EndsWithAny(S, TR_SENTENCE_MARKS) and not TrEndsWithTitle(S);
end;

// S ends with a word that goes with the next one (the, to, and, my...), with
// no punctuation after it.
function TrEndsWithFunctionWord(const S : string) : Boolean;
const
  WORDS = ' a an the to of in on at for with from by into onto about than as and or but nor if ' +
    'because when while my your our their its i we they he she this these those some any every each no ';
begin
  Result := (S <> '') and S[Length(S)].IsLetter and
    (Pos(' ' + LowerCase(TrLastWord(S)) + ' ', WORDS) > 0);
end;

// The text of Words[First..Last], the words joined by spaces (none next to
// a Japanese or Chinese character).
function JoinWords(const Words : TArray<TTrWord>; First, Last : Integer) : string;
var i : Integer;
begin
  Result := '';
  for i := First to Last do
    if Result = '' then
      Result := Words[i].Text
    else if TrIsCJK(Result[Length(Result)]) or TrIsCJK(Words[i].Text[1]) then
      Result := Result + Words[i].Text
    else
      Result := Result + ' ' + Words[i].Text;
end;

// Where to cut Words into two subtitles (the second one starts at the index
// returned, 1..High): after the end of a sentence first (not Mr. Dr. ...), then after , ; :,
// then at the longest silence, avoiding a piece of fewer than 12 characters.
function BestCut(const Words : TArray<TTrWord>) : Integer;
var i, Score, BestScore : Integer;
begin
  Result := High(Words);
  BestScore := Low(Integer);
  for i := 1 to High(Words) do
  begin
    Score := Words[i].StartMs - Words[i - 1].StopMs;
    if TrSentenceEnd(Words[i - 1].Text) then
      Inc(Score, 3000)
    else if EndsWithAny(Words[i - 1].Text, TR_COMMA_MARKS) then
      Inc(Score, 1500);
    if (TrTextLen(JoinWords(Words, 0, i - 1)) < 12) or (TrTextLen(JoinWords(Words, i, High(Words))) < 12) then
      Dec(Score, 800);
    if Score > BestScore then
    begin
      BestScore := Score;
      Result := i;
    end;
  end;
end;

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
  // 1.0.0: after the, to, and, Mr.... a pause up to 1 s does not cut
  HOLD_MS = 1000;
  MAX_MS = 5500;
  MAX_CHARS = 84;
  COMMA_CHARS = 55;
var Cur, Both : TArray<TTrWord>;
    i, Cut, CurFirst : Integer;
    Last, W : TTrWord;
    Cues : TArray<TTrCue>;
    GapCut : Boolean;

  // Part: words First.. of Words
  procedure Add(const Part : TArray<TTrWord>; First : Integer);
  var C : TTrCue;
  begin
    if Length(Part) = 0 then
      Exit;
    C := Default(TTrCue);
    C.StartMs := Part[0].StartMs;
    C.StopMs := Part[High(Part)].StopMs;
    if C.StopMs <= C.StartMs then
      C.StopMs := C.StartMs + 1;
    C.Text := JoinWords(Part, 0, High(Part));
    C.FirstWord := First;
    C.LastWord := First + High(Part);
    Cues := Cues + [C];
  end;

  // Part, with W added at its end, lasts or says too much
  function TooLong(const Part : TArray<TTrWord>) : Boolean;
  begin
    Result := (Length(Part) > 0) and ((W.StopMs - Part[0].StartMs > MAX_MS) or
      (TrTextLen(JoinWords(Part, 0, High(Part))) + 1 + TrTextLen(W.Text) > MAX_CHARS));
  end;

begin
  Cues := nil;
  Cur := nil;
  CurFirst := 0;
  for i := 0 to High(Words) do
  begin
    W := Words[i];
    if Length(Cur) > 0 then
    begin
      Last := Cur[High(Cur)];
      GapCut := W.StartMs - Last.StopMs > GAP_MS;
      if GapCut and (TrEndsWithFunctionWord(Last.Text) or TrEndsWithTitle(Last.Text)) and
         (W.StartMs - Last.StopMs <= HOLD_MS) and not TooLong(Cur) then
        GapCut := False;
      if GapCut or TrSentenceEnd(Last.Text) or
         (EndsWithAny(Last.Text, TR_COMMA_MARKS) and (TrTextLen(JoinWords(Cur, 0, High(Cur))) > COMMA_CHARS)) then
      begin
        Add(Cur, CurFirst);
        Cur := nil;
      end
      else if TooLong(Cur) then
      begin
        if Length(Cur) = 1 then
        begin
          Add(Cur, CurFirst);
          Cur := nil;
        end
        else
        begin
          Both := Cur + [W];
          Cut := BestCut(Both);
          Add(Copy(Cur, 0, Cut), CurFirst);
          Cur := Copy(Cur, Cut, MaxInt);
          Inc(CurFirst, Cut);
          // what is left may still be too long with W
          if TooLong(Cur) then
          begin
            Add(Cur, CurFirst);
            Cur := nil;
          end;
        end;
      end;
    end;
    if Length(Cur) = 0 then
      CurFirst := i;
    Cur := Cur + [W];
  end;
  Add(Cur, CurFirst);
  Result := Cues;
end;

//------------------------------------------------------------------------------
// 1.0.0: "Find who speaks"

function TrPhrases(const Words : TArray<TTrWord>) : TArray<TTrPhrase>;
const
  PAUSE_MS = 400;
var i, n : Integer;
begin
  Result := nil;
  n := 0;
  for i := 0 to High(Words) do
  begin
    if (i = 0) or (Words[i].StartMs - Words[i - 1].StopMs >= PAUSE_MS) or
       TrSentenceEnd(Words[i - 1].Text) then
    begin
      SetLength(Result, n + 1);
      Result[n].FirstWord := i;
      Result[n].StartMs := Words[i].StartMs;
      Inc(n);
    end;
    Result[n - 1].LastWord := i;
    Result[n - 1].StopMs := Words[i].StopMs;
  end;
end;

function TrReadPrints(const FileName : string; Count : Integer; out Prints : TTrPrints;
  out ErrorText : string) : Boolean;
var SL : TStringList;
    Parts : TArray<string>;
    FS : TFormatSettings;
    i, k, Dim : Integer;
begin
  Result := False;
  Prints := nil;
  ErrorText := '';
  if not FileExists(FileName) then
  begin
    ErrorText := 'vss_voices wrote no result.';
    Exit;
  end;
  FS := TFormatSettings.Invariant;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(FileName, TEncoding.ASCII);
      // "device cpu dim 256", then one line per phrase
      Parts := SL[0].Split([' ']);
      Dim := 0;
      if (Length(Parts) = 4) and (Parts[2] = 'dim') then
        Dim := StrToIntDef(Parts[3], 0);
      if (Dim <= 0) or (SL.Count - 1 < Count) then
      begin
        ErrorText := 'The result of vss_voices is not what VSS expects.';
        Exit;
      end;
      SetLength(Prints, Count);
      for i := 0 to Count - 1 do
      begin
        Parts := SL[i + 1].Split([' ']);
        if Length(Parts) <> Dim then
        begin
          ErrorText := 'The result of vss_voices is not what VSS expects.';
          Exit;
        end;
        SetLength(Prints[i], Dim);
        for k := 0 to Dim - 1 do
          Prints[i][k] := StrToFloat(Parts[k], FS);
      end;
      Result := True;
    except
      on E : Exception do
        ErrorText := 'Could not read the result of vss_voices: ' + E.Message;
    end;
  finally
    SL.Free;
  end;
end;

function Dot(const A, B : TArray<Single>) : Double;
var k : Integer;
begin
  Result := 0;
  for k := 0 to Min(High(A), High(B)) do
    Result := Result + A[k] * B[k];
end;

function HasPrint(const A : TArray<Single>) : Boolean;
var k : Integer;
begin
  for k := 0 to High(A) do
    if A[k] <> 0 then
      Exit(True);
  Result := False;
end;

// Phrases of 1 s or more are grouped while
// the two closest groups (average of the cosines) are above JOIN; then every
// phrase of 200 ms or more goes to the closest group; a phrase that starts
// less than 1.5 s after the one before and sounds like it (cosine VERIFY or
// more) keeps its speaker; and the speaker changes only after . ? !
function TrSpeakers(const Words : TArray<TTrWord>; const Phrases : TArray<TTrPhrase>;
  const Prints : TTrPrints; out SpeakerCount : Integer) : TArray<Integer>;
const
  MIN_MS = 1000;
  SHORT_MS = 200;
  JOIN = 0.20;
  VERIFY = 0.30;
  VERIFY_GAP_MS = 1500;
var Idx, Owner : TArray<Integer>;
    M : TArray<Double>; // n x n
    Size : TArray<Double>;
    Alive : TArray<Boolean>;
    C : TArray<TArray<Double>>;
    n, i, j, a, b, k, g, Best, Last : Integer;
    V, BestV, Norm, D : Double;
    Groups : TArray<Integer>; // the group number of each alive index
begin
  SpeakerCount := 0;
  SetLength(Result, Length(Phrases));
  for i := 0 to High(Result) do
    Result[i] := -1;
  // the phrases that are grouped
  Idx := nil;
  for i := 0 to High(Phrases) do
    if (Phrases[i].StopMs - Phrases[i].StartMs >= MIN_MS) and HasPrint(Prints[i]) then
      Idx := Idx + [i];
  n := Length(Idx);
  if n > 0 then
  begin
    SetLength(M, n * n);
    for a := 0 to n - 1 do
      for b := 0 to n - 1 do
        if a = b then
          M[a * n + b] := -9
        else
          M[a * n + b] := Dot(Prints[Idx[a]], Prints[Idx[b]]);
    SetLength(Size, n);
    SetLength(Alive, n);
    SetLength(Owner, n);
    for a := 0 to n - 1 do
    begin
      Size[a] := 1;
      Alive[a] := True;
      Owner[a] := a;
    end;
    // average linkage: merge the closest two while they are above JOIN
    while True do
    begin
      BestV := -10;
      Best := -1;
      for a := 0 to n - 1 do
        if Alive[a] then
          for b := a + 1 to n - 1 do
            if Alive[b] and (M[a * n + b] > BestV) then
            begin
              BestV := M[a * n + b];
              Best := a * n + b;
            end;
      if (Best < 0) or (BestV < JOIN) then
        Break;
      a := Best div n;
      b := Best mod n;
      for k := 0 to n - 1 do
        M[a * n + k] := (M[a * n + k] * Size[a] + M[b * n + k] * Size[b]) / (Size[a] + Size[b]);
      for k := 0 to n - 1 do
        M[k * n + a] := M[a * n + k];
      M[a * n + a] := -9;
      Size[a] := Size[a] + Size[b];
      Alive[b] := False;
      for k := 0 to n - 1 do
        if Owner[k] = b then
          Owner[k] := a;
    end;
    // the groups, in the order of their first phrase; their centres
    SetLength(Groups, n);
    g := 0;
    for a := 0 to n - 1 do
      if Alive[a] then
      begin
        Groups[a] := g;
        Inc(g);
      end;
    SpeakerCount := g;
    SetLength(C, g);
    for j := 0 to g - 1 do
      SetLength(C[j], Length(Prints[Idx[0]]));
    for a := 0 to n - 1 do
    begin
      j := Groups[Owner[a]];
      Result[Idx[a]] := j;
      for k := 0 to High(C[j]) do
        C[j][k] := C[j][k] + Prints[Idx[a]][k];
    end;
    for j := 0 to g - 1 do
    begin
      Norm := 0;
      for k := 0 to High(C[j]) do
        Norm := Norm + Sqr(C[j][k]);
      Norm := Sqrt(Norm);
      if Norm > 0 then
        for k := 0 to High(C[j]) do
          C[j][k] := C[j][k] / Norm;
    end;
    // every phrase of SHORT_MS or more: the closest group
    for i := 0 to High(Phrases) do
      if (Phrases[i].StopMs - Phrases[i].StartMs >= SHORT_MS) and HasPrint(Prints[i]) then
      begin
        Best := 0;
        BestV := -10;
        for j := 0 to g - 1 do
        begin
          V := 0;
          for k := 0 to High(C[j]) do
            V := V + C[j][k] * Prints[i][k];
          if V > BestV then
          begin
            BestV := V;
            Best := j;
          end;
        end;
        Result[i] := Best;
      end;
  end;
  // the others: the speaker before them (the first one at the start)
  Last := -1;
  for i := 0 to High(Result) do
    if Result[i] < 0 then
      Result[i] := Last
    else
      Last := Result[i];
  Last := 0;
  for i := 0 to High(Result) do
    if Result[i] >= 0 then
    begin
      Last := Result[i];
      Break;
    end;
  for i := 0 to High(Result) do
    if Result[i] < 0 then
      Result[i] := Last;
  if SpeakerCount = 0 then
    SpeakerCount := 1;
  // a close phrase that sounds like the one before keeps its speaker
  for i := 1 to High(Phrases) do
    if (Result[i] <> Result[i - 1]) and
       (Phrases[i].StartMs - Phrases[i - 1].StopMs < VERIFY_GAP_MS) and
       HasPrint(Prints[i]) and HasPrint(Prints[i - 1]) then
    begin
      D := Dot(Prints[i], Prints[i - 1]);
      if D >= VERIFY then
        Result[i] := Result[i - 1];
    end;
  // a new speaker only after the end of a sentence
  for i := 1 to High(Phrases) do
    if (Result[i] <> Result[i - 1]) and
       not TrSentenceEnd(Words[Phrases[i - 1].LastWord].Text) then
      Result[i] := Result[i - 1];
end;

function TrStandsAlone(const Cues : TArray<TTrCue>; Index : Integer; const Rules : TTrFitRules) : Boolean;
var C : TTrCue;
    Limit, Stop, Dur, Len, k : Integer;
begin
  Result := True;
  if not Rules.Active then
    Exit;
  C := Cues[Index];
  Limit := C.StartMs + Rules.MaxDurationMs;
  if Index < High(Cues) then
    Limit := Min(Limit, Cues[Index + 1].StartMs - Rules.BlankMs);
  // a scene change: the reply cannot go past its safety zone, even with
  // free time after it
  for k := 0 to High(Rules.SceneChanges) do
    if Rules.SceneChanges[k] > C.StopMs then
    begin
      Limit := Min(Limit, Rules.SceneChanges[k] - Rules.SceneStartOffsetMs);
      Break;
    end;
  Stop := Max(C.StopMs, Limit);
  Dur := Stop - C.StartMs;
  Len := TrTextLen(C.Text); // one line: a reply of a dialogue has 40 characters at most
  Result := Dur >= Rules.MinDurationMs;
  if Result and (Rules.SpeedMode <> 2) then
    Result := (Dur > 500) and (Len * 1000 / (Dur - 500) <= Rules.MaxRs);
  if Result and (Rules.SpeedMode <> 1) then
    Result := Len * 1000 / Dur <= Rules.MaxCps;
end;

function TrMakeDialogues(const Cues : TArray<TTrCue>; const WordPhrase, PhraseSpeaker : TArray<Integer>;
  const Prints : TTrPrints; const Rules : TTrFitRules; out Dialogues, BothFit : Integer) : TArray<TTrCue>;
const
  GAP_MS = 1000;     // between the two replies
  SHORT_CHARS = 20;  // one of the two replies at most
  FAR = 0.20;        // the two voices: a cosine below this
  MAX_MS = 5500;
  MAX_LINE = 40;     // each reply, "- " not counted
var i, Sa, Sb, Pa, Pb : Integer;
    A, B, D : TTrCue;

  // the speaker of the cue, -1 if it has two
  function OneSpeaker(const Cue : TTrCue) : Integer;
  var w : Integer;
  begin
    Result := PhraseSpeaker[WordPhrase[Cue.FirstWord]];
    for w := Cue.FirstWord + 1 to Cue.LastWord do
      if PhraseSpeaker[WordPhrase[w]] <> Result then
        Exit(-1);
  end;

begin
  Result := nil;
  Dialogues := 0;
  BothFit := 0;
  i := 0;
  while i <= High(Cues) do
  begin
    A := Cues[i];
    if i < High(Cues) then
    begin
      B := Cues[i + 1];
      Sa := OneSpeaker(A);
      Sb := OneSpeaker(B);
      Pa := WordPhrase[A.LastWord];
      Pb := WordPhrase[B.FirstWord];
      if (Sa >= 0) and (Sb >= 0) and (Sa <> Sb) and
         // two whole sentences
         ((i = 0) or TrSentenceEnd(Cues[i - 1].Text)) and
         TrSentenceEnd(A.Text) and TrSentenceEnd(B.Text) and
         // two clearly different voices
         HasPrint(Prints[Pa]) and HasPrint(Prints[Pb]) and (Dot(Prints[Pa], Prints[Pb]) < FAR) and
         // short and close
         (Min(TrTextLen(A.Text), TrTextLen(B.Text)) <= SHORT_CHARS) and
         (B.StartMs - A.StopMs <= GAP_MS) and (B.StopMs - A.StartMs <= MAX_MS) and
         (TrTextLen(A.Text) <= MAX_LINE) and (TrTextLen(B.Text) <= MAX_LINE) then
      begin
        // both replies stand alone: two subtitles stay closer to who speaks
        if Rules.Active and TrStandsAlone(Cues, i, Rules) and TrStandsAlone(Cues, i + 1, Rules) then
        begin
          Inc(BothFit);
          Result := Result + [A];
          Inc(i);
          Continue;
        end;
        D := A;
        D.StopMs := B.StopMs;
        D.AStopMs := A.StopMs;
        D.BStartMs := B.StartMs;
        D.LastWord := B.LastWord;
        D.Text := '- ' + A.Text + #13#10 + '- ' + B.Text;
        D.Dialogue := True;
        Result := Result + [D];
        Inc(Dialogues);
        Inc(i, 2);
        Continue;
      end;
    end;
    Result := Result + [A];
    Inc(i);
  end;
end;

function TrFindWhoSpeaks(const Folder, Pcm, TmpDir : string; const RawWords : TArray<TTrWord>;
  const Rules : TTrFitRules; var Cues : TArray<TTrCue>; CancelEvent : THandle;
  out SpeakerCount, DialogueCount, BothFitCount : Integer;
  out Cancelled : Boolean; out ErrorText : string) : Boolean;
var Phrases : TArray<TTrPhrase>;
    Prints : TTrPrints;
    Speakers, WordPhrase : TArray<Integer>;
    SL : TStringList;
    PhFile, PrFile, Out, Err : string;
    i, w, ExitCode : Integer;
    R : TTrRunResult;
    PcmStream : TFileStream;
    Fa, Fb : Double;
begin
  Result := False;
  Cancelled := False;
  ErrorText := '';
  SpeakerCount := 0;
  DialogueCount := 0;
  BothFitCount := 0;
  if not TrVoicesInstalled(Folder) then
  begin
    ErrorText := 'The voice pack is not installed (Engine and model...).';
    Exit;
  end;
  Phrases := TrPhrases(RawWords);
  if Length(Phrases) = 0 then
  begin
    ErrorText := 'No phrase to measure.';
    Exit;
  end;
  // the phrases of 200 ms or more, 50 ms of margin on each side (samples at
  // 16 kHz); "0 0": too short, no print
  PhFile := IncludeTrailingPathDelimiter(TmpDir) + 'phrases.txt';
  PrFile := IncludeTrailingPathDelimiter(TmpDir) + 'prints.txt';
  SL := TStringList.Create;
  try
    for i := 0 to High(Phrases) do
      if Phrases[i].StopMs - Phrases[i].StartMs >= 200 then
        SL.Add(Format('%d %d', [Int64(Max(0, Phrases[i].StartMs - 50)) * 16,
          Int64(Phrases[i].StopMs + 50) * 16]))
      else
        SL.Add('0 0');
    try
      SL.SaveToFile(PhFile, TEncoding.ASCII);
    except
      on E : Exception do
      begin
        ErrorText := 'Could not write ' + PhFile + ': ' + E.Message;
        Exit;
      end;
    end;
  finally
    SL.Free;
  end;
  R := TrRun(TrVoicesExe(Folder), [TrVoicesModel(Folder), Pcm, PhFile, PrFile, 'cpu'], 0,
    CancelEvent, ExitCode, Out, Err);
  if R = trrCancelled then
  begin
    Cancelled := True;
    Exit;
  end;
  if R <> trrOK then
  begin
    SL := TStringList.Create;
    try
      SL.Text := Trim(Err);
      while SL.Count > 4 do
        SL.Delete(0);
      ErrorText := Trim(Format('vss_voices stopped with an error (code %d).', [ExitCode]) +
        sLineBreak + Trim(SL.Text));
    finally
      SL.Free;
    end;
    Exit;
  end;
  if not TrReadPrints(PrFile, Length(Phrases), Prints, ErrorText) then
    Exit;
  Speakers := TrSpeakers(RawWords, Phrases, Prints, SpeakerCount);
  SetLength(WordPhrase, Length(RawWords));
  for i := 0 to High(Phrases) do
    for w := Phrases[i].FirstWord to Phrases[i].LastWord do
      WordPhrase[w] := i;
  Cues := TrMakeDialogues(Cues, WordPhrase, Speakers, Prints, Rules, DialogueCount, BothFitCount);
  // a dialogue is sure when its two voices are 7 semitones apart or more
  try
    PcmStream := TFileStream.Create(Pcm, fmOpenRead or fmShareDenyWrite);
    try
      for i := 0 to High(Cues) do
        if Cues[i].Dialogue then
        begin
          Fa := TrPitchHz(PcmStream, Cues[i].StartMs, Cues[i].AStopMs);
          Fb := TrPitchHz(PcmStream, Cues[i].BStartMs, Cues[i].StopMs);
          Cues[i].Sure := (Fa > 0) and (Fb > 0) and (12 * Abs(Log2(Fa / Fb)) >= 7);
        end;
    finally
      PcmStream.Free;
    end;
  except
    // the audio could not be read: every dialogue stays to check
  end;
  Result := True;
end;

// The median pitch of the 10 ms frames (40 ms long) loud enough (10 % of the
// loudest one, not silence) and clearly voiced (normalized autocorrelation
// 0.80 or more between 60 and 400 Hz; the first peak at 90 % of the best one,
// so that an octave too low is not taken). The sums are of whole numbers,
// exact in Double: the same as numpy in the study.
function TrPitchHz(Stream : TStream; StartMs, StopMs : Integer) : Double;
const
  N = 640;
  HOP = 160;
  LMIN = 40;
  LMAX = 266;
  CLARITY = 0.80;
  ENERGY = 0.10;
  MIN_FRAMES = 5;
var Raw : TArray<SmallInt>;
    X, Rms, F0 : TArray<Double>;
    V : array[LMIN..LMAX] of Double;
    P, Count : Int64;
    Got, s, f, L, k, j, t, Frames : Integer;
    A2, BB, Num, MaxRms : Double;
begin
  Result := 0;
  if StopMs <= StartMs then
    Exit;
  P := Int64(StartMs) * 32;
  if P >= Stream.Size then
    Exit;
  Count := Min(Int64(StopMs - StartMs) * 16 + N + LMAX, (Stream.Size - P) div 2);
  SetLength(Raw, Count);
  Stream.Position := P;
  Got := Stream.Read(Raw[0], Count * 2) div 2;
  SetLength(X, Got);
  for t := 0 to Got - 1 do
    X[t] := Raw[t];
  // frames at 0, HOP, ... below Got - N - LMAX
  Frames := 0;
  if Got - N - LMAX > 0 then
    Frames := (Got - N - LMAX + HOP - 1) div HOP;
  if Frames = 0 then
    Exit;
  SetLength(Rms, Frames);
  MaxRms := 0;
  for f := 0 to Frames - 1 do
  begin
    s := f * HOP;
    A2 := 0;
    for t := 0 to N - 1 do
      A2 := A2 + X[s + t] * X[s + t];
    Rms[f] := Sqrt(A2 / N);
    if Rms[f] > MaxRms then
      MaxRms := Rms[f];
  end;
  F0 := nil;
  for f := 0 to Frames - 1 do
  begin
    if (Rms[f] < 50) or (Rms[f] < ENERGY * MaxRms) then
      Continue;
    s := f * HOP;
    A2 := 0;
    for t := 0 to N - 1 do
      A2 := A2 + X[s + t] * X[s + t];
    BB := 0;
    for t := 0 to N - 1 do
      BB := BB + X[s + LMIN + t] * X[s + LMIN + t];
    for L := LMIN to LMAX do
    begin
      if L > LMIN then
        BB := BB - X[s + L - 1] * X[s + L - 1] + X[s + L - 1 + N] * X[s + L - 1 + N];
      Num := 0;
      for t := 0 to N - 1 do
        Num := Num + X[s + t] * X[s + L + t];
      V[L] := Num / (Sqrt(A2 * BB) + 1e-9);
    end;
    k := LMIN;
    for L := LMIN + 1 to LMAX do
      if V[L] > V[k] then
        k := L;
    if V[k] < CLARITY then
      Continue;
    j := k;
    for L := LMIN + 1 to LMAX - 1 do
      if (V[L] >= 0.9 * V[k]) and (V[L] >= V[L - 1]) and (V[L] >= V[L + 1]) then
      begin
        j := L;
        Break;
      end;
    F0 := F0 + [16000 / j];
  end;
  if Length(F0) < MIN_FRAMES then
    Exit;
  TArray.Sort<Double>(F0);
  if Odd(Length(F0)) then
    Result := F0[Length(F0) div 2]
  else
    Result := (F0[Length(F0) div 2 - 1] + F0[Length(F0) div 2]) / 2;
end;

function TrSureCount(const Cues : TArray<TTrCue>) : Integer;
var i : Integer;
begin
  Result := 0;
  for i := 0 to High(Cues) do
    if Cues[i].Dialogue and Cues[i].Sure then
      Inc(Result);
end;

//------------------------------------------------------------------------------
// 1.0.0: the dialogues to check

const
  DIALOGS_HEADER = 'VSS dialogues 1';

function TrDialogsFile(const VOFile : string) : string;
begin
  Result := ChangeFileExt(VOFile, '.dialogues');
end;

function TrDialogItems(const Cues : TArray<TTrCue>) : TArray<TTrDialogItem>;
var i, p : Integer;
    It : TTrDialogItem;
begin
  Result := nil;
  for i := 0 to High(Cues) do
    if Cues[i].Dialogue then
    begin
      It := Default(TTrDialogItem);
      It.AStartMs := Cues[i].StartMs;
      It.AStopMs := Cues[i].AStopMs;
      It.BStartMs := Cues[i].BStartMs;
      It.BStopMs := Cues[i].StopMs;
      It.Sure := Cues[i].Sure;
      It.State := tdsToCheck;
      // "- A"#13#10"- B"
      p := Pos(#13#10, Cues[i].Text);
      It.AText := Copy(Cues[i].Text, 3, p - 3);
      It.BText := Copy(Cues[i].Text, p + 4, MaxInt);
      Result := Result + [It];
    end;
end;

function TrWriteDialogs(const FileName : string; const Items : TArray<TTrDialogItem>;
  out ErrorText : string) : Boolean;
var SL : TStringList;
    i : Integer;
begin
  Result := False;
  ErrorText := '';
  SL := TStringList.Create;
  try
    SL.Add(DIALOGS_HEADER);
    for i := 0 to High(Items) do
      SL.Add(Format('%d'#9'%d'#9'%d'#9'%d'#9'%d'#9'%d'#9'%s'#9'%s', [Items[i].AStartMs, Items[i].AStopMs,
        Items[i].BStartMs, Items[i].BStopMs, Ord(Items[i].Sure), Ord(Items[i].State),
        StringReplace(Items[i].AText, #9, ' ', [rfReplaceAll]),
        StringReplace(Items[i].BText, #9, ' ', [rfReplaceAll])]));
    try
      SaveLinesToFile(SL, FileName, TEncoding.UTF8);
      Result := True;
    except
      on E : Exception do
        ErrorText := 'Could not write ' + FileName + ': ' + E.Message;
    end;
  finally
    SL.Free;
  end;
end;

function TrReadDialogs(const FileName : string; out Items : TArray<TTrDialogItem>) : Boolean;
var SL : TStringList;
    i : Integer;
    F : TArray<string>;
    It : TTrDialogItem;
begin
  Result := False;
  Items := nil;
  if not FileExists(FileName) then
    Exit;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(FileName, TEncoding.UTF8);
    except
      Exit;
    end;
    if (SL.Count = 0) or (Trim(SL[0]) <> DIALOGS_HEADER) then
      Exit;
    for i := 1 to SL.Count - 1 do
    begin
      F := SL[i].Split([#9]);
      if Length(F) < 8 then
        Continue;
      It := Default(TTrDialogItem);
      It.AStartMs := StrToIntDef(F[0], -1);
      It.AStopMs := StrToIntDef(F[1], -1);
      It.BStartMs := StrToIntDef(F[2], -1);
      It.BStopMs := StrToIntDef(F[3], -1);
      It.Sure := F[4] = '1';
      It.State := TTrDialogState(EnsureRange(StrToIntDef(F[5], 0), 0, 2));
      It.AText := F[6];
      It.BText := F[7];
      if (It.AStartMs < 0) or (It.AStopMs < 0) or (It.BStartMs < 0) or (It.BStopMs < 0) then
        Continue;
      Items := Items + [It];
    end;
    Result := True;
  finally
    SL.Free;
  end;
end;

function TrDialogsToCheck(const Items : TArray<TTrDialogItem>) : Integer;
var i : Integer;
begin
  Result := 0;
  for i := 0 to High(Items) do
    if not Items[i].Sure and (Items[i].State = tdsToCheck) then
      Inc(Result);
end;

function TrReadSrtBlocks(const FileName : string; out Blocks : TArray<TTrSrtBlock>;
  out ErrorText : string) : Boolean;
var SL : TStringList;
    i, p : Integer;
    B : TTrSrtBlock;
    T : string;
begin
  Result := False;
  Blocks := nil;
  ErrorText := '';
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(FileName, TEncoding.UTF8);
    except
      on E : Exception do
      begin
        ErrorText := 'Could not read ' + FileName + ': ' + E.Message;
        Exit;
      end;
    end;
    i := 0;
    while i < SL.Count do
    begin
      if Trim(SL[i]) = '' then
      begin
        Inc(i);
        Continue;
      end;
      // the number, then the times
      if i + 1 >= SL.Count then
        Break;
      T := SL[i + 1];
      p := Pos(' --> ', T);
      if p = 0 then
      begin
        ErrorText := 'The VO file is not an SRT file as VSS writes it (line ' + IntToStr(i + 2) + ').';
        Exit;
      end;
      B := Default(TTrSrtBlock);
      B.StartMs := TimeStringToMs(Trim(Copy(T, 1, p - 1)));
      B.StopMs := TimeStringToMs(Trim(Copy(T, p + 5, MaxInt)));
      Inc(i, 2);
      while (i < SL.Count) and (Trim(SL[i]) <> '') do
      begin
        B.Lines := B.Lines + [SL[i]];
        Inc(i);
      end;
      Blocks := Blocks + [B];
    end;
    Result := True;
  finally
    SL.Free;
  end;
end;

function TrWriteSrtBlocks(const FileName : string; const Blocks : TArray<TTrSrtBlock>;
  out ErrorText : string) : Boolean;
var SL : TStringList;
    i, j : Integer;
begin
  Result := False;
  ErrorText := '';
  SL := TStringList.Create;
  try
    for i := 0 to High(Blocks) do
    begin
      SL.Add(IntToStr(i + 1));
      SL.Add(TimeMsToString(Blocks[i].StartMs, ',') + ' --> ' + TimeMsToString(Blocks[i].StopMs, ','));
      for j := 0 to High(Blocks[i].Lines) do
        SL.Add(Blocks[i].Lines[j]);
      SL.Add('');
    end;
    try
      SaveLinesToFile(SL, FileName, TEncoding.UTF8);
      Result := True;
    except
      on E : Exception do
        ErrorText := 'Could not write ' + FileName + ': ' + E.Message;
    end;
  finally
    SL.Free;
  end;
end;

function TrApplyDialog(const VOFile : string; const Item : TTrDialogItem; OnePerson : Boolean;
  out ErrorText : string) : Boolean;
var Blocks, NewBlocks : TArray<TTrSrtBlock>;
    A, B, D : TTrSrtBlock;
    i, iDlg, iTwo : Integer;

  // The reply on one line: as VSS wrote it, or its lines now put together.
  function OneLine(const Lines : TArray<string>; const Written : string) : string;
  var k : Integer;
  begin
    if string.Join(#13#10, Lines) = TrBreakLine(Written) then
      Exit(Written);
    Result := '';
    for k := 0 to High(Lines) do
      if (Result <> '') and (Lines[k] <> '') and
         not (TrIsCJK(Result[Length(Result)]) and TrIsCJK(Lines[k][1])) then
        Result := Result + ' ' + Lines[k]
      else
        Result := Result + Lines[k];
  end;

begin
  Result := False;
  if not TrReadSrtBlocks(VOFile, Blocks, ErrorText) then
    Exit;
  // already as wanted (the VO was written, not the list of the dialogues)
  iDlg := -1;
  iTwo := -1;
  for i := 0 to High(Blocks) do
    if (Blocks[i].StartMs = Item.AStartMs) and (Blocks[i].StopMs = Item.BStopMs) then
      iDlg := i
    else if (i < High(Blocks)) and (Blocks[i].StartMs = Item.AStartMs) and
       (Blocks[i].StopMs = Item.AStopMs) and (Blocks[i + 1].StartMs = Item.BStartMs) and
       (Blocks[i + 1].StopMs = Item.BStopMs) then
      iTwo := i;
  if (OnePerson and (iDlg < 0) and (iTwo >= 0)) or
     (not OnePerson and (iTwo < 0) and (iDlg >= 0)) then
    Exit(True);
  if OnePerson then
  begin
    // the dialogue -> its two subtitles
    for i := 0 to High(Blocks) do
      if (Blocks[i].StartMs = Item.AStartMs) and (Blocks[i].StopMs = Item.BStopMs) and
         (Length(Blocks[i].Lines) = 2) and (Copy(Blocks[i].Lines[0], 1, 2) = '- ') and
         (Copy(Blocks[i].Lines[1], 1, 2) = '- ') then
      begin
        A := Default(TTrSrtBlock);
        A.StartMs := Item.AStartMs;
        A.StopMs := Item.AStopMs;
        A.Lines := TrBreakLine(Copy(Blocks[i].Lines[0], 3, MaxInt)).Split([#13#10]);
        B := Default(TTrSrtBlock);
        B.StartMs := Item.BStartMs;
        B.StopMs := Item.BStopMs;
        B.Lines := TrBreakLine(Copy(Blocks[i].Lines[1], 3, MaxInt)).Split([#13#10]);
        NewBlocks := Copy(Blocks, 0, i) + [A, B] + Copy(Blocks, i + 1, MaxInt);
        Result := TrWriteSrtBlocks(VOFile, NewBlocks, ErrorText);
        Exit;
      end;
  end
  else
  begin
    // the two subtitles -> the dialogue
    for i := 0 to High(Blocks) - 1 do
      if (Blocks[i].StartMs = Item.AStartMs) and (Blocks[i].StopMs = Item.AStopMs) and
         (Blocks[i + 1].StartMs = Item.BStartMs) and (Blocks[i + 1].StopMs = Item.BStopMs) then
      begin
        D := Default(TTrSrtBlock);
        D.StartMs := Item.AStartMs;
        D.StopMs := Item.BStopMs;
        D.Lines := ['- ' + OneLine(Blocks[i].Lines, Item.AText), '- ' + OneLine(Blocks[i + 1].Lines, Item.BText)];
        NewBlocks := Copy(Blocks, 0, i) + [D] + Copy(Blocks, i + 2, MaxInt);
        Result := TrWriteSrtBlocks(VOFile, NewBlocks, ErrorText);
        Exit;
      end;
  end;
  ErrorText := Format('This dialogue (at %s) has been changed in the VO file since. Nothing was done.', [TimeMsToString(Item.AStartMs, ',')]);
end;

// Two lines past 42 characters, cut at a space near the middle: one where
// both lines have 42 characters or fewer, after . ? ! or , ; : if there is
// one close enough, not after the, to, and, my... or Mr. Dr. ... if there is
// another one close enough (1.0.0).
// 1.0.0: in Japanese or Chinese, a line can also be cut between two
// characters (At: the first one of the second line): after a comma, a full stop, ? or !, before
// an opening bracket, or between a kana and a kanji or katakana (where a
// word starts, most of the time). In Chinese (no kana in the line), between
// any two characters. In Japanese, between two other characters if there is
// no better place (Weak). Never before a mark, a small kana or the long vowel
// mark.
function TrCJKBreak(const S : string; At : Integer; out Weak : Boolean) : Boolean;
var A, B : Char;

  function IsHiragana(C : Char) : Boolean;
  begin
    Result := (Ord(C) >= $3041) and (Ord(C) <= $309F);
  end;

  function IsKanjiOrKatakana(C : Char) : Boolean;
  begin
    Result := ((Ord(C) >= $4E00) and (Ord(C) <= $9FFF)) or ((Ord(C) >= $3400) and (Ord(C) <= $4DBF)) or
      ((Ord(C) >= $30A1) and (Ord(C) <= $30FA));
  end;

  function HasKana : Boolean;
  var C : Char;
  begin
    Result := False;
    for C in S do
      if (Ord(C) >= $3041) and (Ord(C) <= $30FA) and (C <> #$30FB) then
        Exit(True);
  end;

begin
  Result := False;
  Weak := False;
  if (At < 2) or (At > Length(S)) then
    Exit;
  A := S[At - 1];
  B := S[At];
  if not (TrIsCJK(A) or TrIsCJK(B)) or (A = ' ') or (B = ' ') then
    Exit;
  if TrIsClosingMark(B) or (B = #$30FC) or
     (Pos(B, #$3041#$3043#$3045#$3047#$3049#$3063#$3083#$3085#$3087#$308E +
       #$30A1#$30A3#$30A5#$30A7#$30A9#$30C3#$30E3#$30E5#$30E7#$30EE) > 0) then
    Exit;
  // Chinese (no kana in the line): between any two characters
  Result := TrIsClosingMark(A) or (B = #$300C) or (B = #$300E) or (B = #$FF08) or
    (IsHiragana(A) and IsKanjiOrKatakana(B)) or
    (TrIsCJK(A) and TrIsCJK(B) and (A <> #$300C) and (A <> #$300E) and (A <> #$FF08) and not HasKana);
  // Japanese: between two other characters if there is no better place
  if not Result and TrIsCJK(A) and TrIsCJK(B) and (A <> #$300C) and (A <> #$300E) and (A <> #$FF08) and
     (Pos(A, #$3063#$30C3) = 0) then // not after a small tsu (in the middle of a word)
  begin
    Result := True;
    Weak := True;
  end;
end;

function TrBreakLine(const S : string) : string;
var i, Best, BestSkip, Mid, Score, BestScore, LA, LB, Skip : Integer;
    A : string;
    Weak : Boolean;
begin
  Result := S;
  if TrTextLen(S) <= 42 then
    Exit;
  Mid := TrTextLen(S) div 2;
  Best := 0;
  BestSkip := 0;
  BestScore := MaxInt;
  for i := 2 to Length(S) - 1 do
  begin
    if (S[i] = ' ') and (Pos(S[i + 1], TR_SPACED_MARKS) > 0) then
      Continue // not before ? ! : ; % (French)
    else if S[i] = ' ' then
      Skip := 1 // the space goes
    else if TrCJKBreak(S, i, Weak) then
      Skip := 0
    else
      Continue;
    A := TrimRight(Copy(S, 1, i - 1));
    LA := TrTextLen(A);
    LB := TrTextLen(TrimLeft(Copy(S, i + Skip, MaxInt)));
    Score := Abs(TrTextLen(Copy(S, 1, i - 1)) - Mid); // the space counted from 0
    if (LA > 42) or (LB > 42) then
      Inc(Score, 100);
    if TrSentenceEnd(A) then
      Dec(Score, 12)
    else if EndsWithAny(A, TR_COMMA_MARKS) then
      Dec(Score, 6);
    if TrEndsWithFunctionWord(A) or TrEndsWithTitle(A) then
      Inc(Score, 10);
    if (Skip = 0) and Weak then
      Inc(Score, 50); // only when no other place gives two lines short enough
    if Score < BestScore then
    begin
      BestScore := Score;
      Best := i;
      BestSkip := Skip;
    end;
  end;
  if Best > 0 then
    Result := TrimRight(Copy(S, 1, Best - 1)) + #13#10 + TrimLeft(Copy(S, Best + BestSkip, MaxInt));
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
      if Cues[i].Dialogue then
        SL.Add(Cues[i].Text) // two lines with dashes already
      else
        SL.Add(TrBreakLine(Cues[i].Text));
      SL.Add('');
    end;
    try
      SaveLinesToFile(SL, FileName, TEncoding.UTF8);
      Result := True;
    except
      on E : Exception do
        ErrorText := 'Could not write ' + FileName + ':' + sLineBreak + E.Message;
    end;
  finally
    SL.Free;
  end;
end;

function TrApplyLangItem(const VOFile : string; const Item : TTrLangItem; Remove : Boolean;
  out ErrorText : string) : Boolean;
var Blocks : TArray<TTrSrtBlock>;
    i, At : Integer;
    B : TTrSrtBlock;
begin
  Result := False;
  if not TrReadSrtBlocks(VOFile, Blocks, ErrorText) then
    Exit;
  At := -1;
  for i := 0 to High(Blocks) do
    if (Blocks[i].StartMs = Item.StartMs) and (Blocks[i].StopMs = Item.StopMs) then
    begin
      At := i;
      Break;
    end;
  if Remove then
  begin
    if At < 0 then
      Exit(True); // already taken out
    Delete(Blocks, At, 1);
  end
  else
  begin
    if At >= 0 then
      Exit(True); // already there
    B := Default(TTrSrtBlock);
    B.StartMs := Item.StartMs;
    B.StopMs := Item.StopMs;
    B.Lines := Item.Text.Split([#13#10]);
    At := 0;
    while (At <= High(Blocks)) and (Blocks[At].StartMs <= B.StartMs) do
      Inc(At);
    Insert(B, Blocks, At);
  end;
  Result := TrWriteSrtBlocks(VOFile, Blocks, ErrorText);
end;

//------------------------------------------------------------------------------
// The thread

constructor TTranscribeThread.Create(const AVideo, AFolder, ALang, AOutFile : string;
  ATrack : Integer; AVoices : Boolean);
begin
  FVoices := AVoices;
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

procedure TTranscribeThread.SetFeed(F : TNetVideoFeed);
begin
  FLock.Enter;
  try
    FFeed := F;
  finally
    FLock.Leave;
  end;
end;

function TTranscribeThread.ReadPercent : Integer;
begin
  FLock.Enter;
  try
    if Assigned(FFeed) then
      Result := FFeed.Percent
    else
      Result := -1;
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
    ExitCode, k : Integer;
    R : TTrRunResult;
    Feed : TNetVideoFeed;
    Direct : Boolean;
    Words, PieceWords, RawWords : TArray<TTrWord>;
    Cues : TArray<TTrCue>;
    Files : TArray<string>;
    Starts : TArray<Int64>;
    Loops, PieceLoops : TArray<TTrLoop>;
    TotalMs : Int64;
    StartTick : UInt64;
    DialogItems : TArray<TTrDialogItem>;
    DlgError : string;
    LangItems : TArray<TTrLangItem>;

  function RunEngine(const Wavs : TArray<string>; NoGpu : Boolean) : TTrRunResult;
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
    for i := 0 to High(Wavs) do
      if FileExists(ChangeFileExt(Wavs[i], '.json')) then
        DeleteFile(ChangeFileExt(Wavs[i], '.json'));
    Args := Args + Wavs;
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

  function ShortCues(const C : TArray<TTrCue>) : Integer;
  var i : Integer;
  begin
    Result := 0;
    for i := 0 to High(C) do
      if C[i].StopMs - C[i].StartMs < 1000 then
        Inc(Result);
  end;

  // The times of the words and loops of a piece, from the start of the video.
  procedure MoveTimes(var Ws : TArray<TTrWord>; var Ls : TArray<TTrLoop>; FromMs, EndMs : Int64);

    procedure MoveWords(var W : TArray<TTrWord>; Ms : Integer);
    var m : Integer;
    begin
      for m := 0 to High(W) do
      begin
        Inc(W[m].StartMs, Ms);
        Inc(W[m].StopMs, Ms);
      end;
    end;

  var i : Integer;
  begin
    MoveWords(Ws, Integer(FromMs));
    for i := 0 to High(Ls) do
    begin
      Inc(Ls[i].StartMs, FromMs);
      if Ls[i].StopMs < 0 then
        Ls[i].StopMs := EndMs
      else
        Inc(Ls[i].StopMs, FromMs);
      MoveWords(Ls[i].Old, Integer(FromMs));
      MoveWords(Ls[i].Before, Integer(FromMs));
      MoveWords(Ls[i].After, Integer(FromMs));
    end;
  end;

  // The audio from StartMs to StopMs, in a file of its own.
  function TakeAudio(StartMs, StopMs : Int64; const FileName : string) : Boolean;
  const
    BYTES_PER_MS = 32;
  var Src, Dst : TFileStream;
      First, Count : Int64;
  begin
    Src := TFileStream.Create(Pcm, fmOpenRead or fmShareDenyWrite);
    try
      First := Min(StartMs * BYTES_PER_MS, Src.Size);
      Count := Min(StopMs * BYTES_PER_MS, Src.Size) - First;
      Result := Count >= 500 * BYTES_PER_MS;
      if not Result then
        Exit;
      Dst := TFileStream.Create(FileName, fmCreate);
      try
        Src.Position := First;
        Dst.CopyFrom(Src, Count);
      finally
        Dst.Free;
      end;
    finally
      Src.Free;
    end;
  end;

  // 1.0.0: gives the passages of Ls to the engine again, in short pieces (a
  // loop stays in its piece, and most do not come back); what still loops, once
  // more in shorter ones. What cannot be read again, or still loops then,
  // keeps its old words, the repetition written once. One run of the engine
  // each time, for all the passages. False: cancelled.
  function ReadAgain(var Ls : TArray<TTrLoop>; Pass : Integer) : Boolean;
  const
    PASSES = 2;
    TARGET_SEC : array[1..PASSES] of Integer = (22, 10);
    SEARCH_SEC : array[1..PASSES] of Integer = (6, 3);
  var Wavs, LoopWavs : TArray<string>;
      WavStart, WavStop, LoopStarts : TArray<Int64>;
      WavLoop, SubLoop : TArray<Integer>;
      Subs, WavLoops : TArray<TTrLoop>;
      Ws : TArray<TTrWord>;
      Ran : TTrRunResult;
      i, k, m : Integer;
      Ms : Int64;
      Part, Ignored : string;
      Bad : TArray<Boolean>;
  begin
    Result := True;
    Wavs := nil;
    WavStart := nil;
    WavStop := nil;
    WavLoop := nil;
    Subs := nil;
    SubLoop := nil;
    SetLength(Bad, Length(Ls));
    for i := 0 to High(Ls) do
    begin
      Ls[i].Words := nil;
      Part := IncludeTrailingPathDelimiter(Tmp) + Format('again%d_%d', [Pass, i]);
      Bad[i] := not TakeAudio(Ls[i].StartMs, Ls[i].StopMs, Part + '.pcm') or
        not TrSplitAudio(Part + '.pcm', Tmp, TARGET_SEC[Pass], LoopWavs, LoopStarts, Ms, Ignored,
          SEARCH_SEC[Pass], ExtractFileName(Part) + '_');
      if Bad[i] then
        Continue;
      for m := 0 to High(LoopWavs) do
      begin
        Wavs := Wavs + [LoopWavs[m]];
        WavLoop := WavLoop + [i];
        WavStart := WavStart + [Ls[i].StartMs + LoopStarts[m]];
        if m < High(LoopWavs) then
          WavStop := WavStop + [Ls[i].StartMs + LoopStarts[m + 1]]
        else
          WavStop := WavStop + [Ls[i].StopMs];
      end;
    end;
    if Length(Wavs) > 0 then
    begin
      Ran := RunEngine(Wavs, FellBackToCpu);
      if Ran = trrCancelled then
        Exit(False);
      for i := 0 to High(Wavs) do
      begin
        m := WavLoop[i];
        if (Ran <> trrOK) or
          not TrParseJson(ChangeFileExt(Wavs[i], '.json'), Ws, WavLoops, Ignored) then
        begin
          Bad[m] := True;
          Continue;
        end;
        MoveTimes(Ws, WavLoops, WavStart[i], WavStop[i]);
        Ls[m].Words := Ls[m].Words + Ws;
        for k := 0 to High(WavLoops) do
        begin
          Subs := Subs + [WavLoops[k]];
          SubLoop := SubLoop + [m];
        end;
      end;
    end;
    if Length(Subs) > 0 then
    begin
      if Pass < PASSES then
      begin
        if not ReadAgain(Subs, Pass + 1) then
          Exit(False);
      end
      else
        for i := 0 to High(Subs) do
          Subs[i].Words := Subs[i].Old;
      for i := 0 to High(Subs) do
        TrPutBack(Ls[SubLoop[i]].Words, Subs[i].Words, Subs[i].StartMs);
    end;
    for i := 0 to High(Ls) do
      if Bad[i] then
        Ls[i].Words := Ls[i].Old
      else
        TrKeepGoodWords(Ls[i]);
  end;

  // "Find who speaks": False with VoicesError set (the VO is then written
  // without dialogues), or Cancelled.
  function FindWhoSpeaks : Boolean;
  var T0 : UInt64;
  begin
    SetStep(tsVoices);
    T0 := GetTickCount64;
    Result := TrFindWhoSpeaks(FFolder, Pcm, Tmp, RawWords, Fit, Cues, FCancelEvent, SpeakerCount,
      DialogueCount, BothFitCount, Cancelled, VoicesError);
    VoicesMs := Int64(GetTickCount64 - T0);
  end;

  // 1.0.2, "Keep only some languages": Cues keeps the languages kept and the
  // subtitles to check; the others are written next to the VO
  // (LangRemovedFile). False with LangError set (all is kept then), or
  // Cancelled.
  // "French 862, Italian 255, English 2" (at most 4, then "others 3")
  function FoundLanguages(const Lines : TArray<TTrLangLine>) : string;
  var Codes : TArray<string>;
      Counts : TArray<Integer>;
      i, j, k, Other : Integer;
      Name : string;
  begin
    Codes := nil;
    Counts := nil;
    for i := 0 to High(Lines) do
    begin
      k := -1;
      for j := 0 to High(Codes) do
        if Codes[j] = Lines[i].Lang then
          k := j;
      if k < 0 then
      begin
        Codes := Codes + [Lines[i].Lang];
        Counts := Counts + [0];
        k := High(Codes);
      end;
      Inc(Counts[k]);
    end;
    // most first
    for i := 0 to High(Codes) - 1 do
      for j := i + 1 to High(Codes) do
        if Counts[j] > Counts[i] then
        begin
          k := Counts[i]; Counts[i] := Counts[j]; Counts[j] := k;
          Name := Codes[i]; Codes[i] := Codes[j]; Codes[j] := Name;
        end;
    Result := '';
    Other := 0;
    for i := 0 to High(Codes) do
      if i < 4 then
      begin
        k := TrLanguageIndex(Codes[i]);
        if k >= 0 then
          Name := TR_LANGUAGES[k].Name
        else
          Name := Codes[i];
        if Result <> '' then
          Result := Result + ', ';
        Result := Result + Format('%s %d', [Name, Counts[i]]);
      end
      else
        Inc(Other, Counts[i]);
    if Other > 0 then
      Result := Result + Format(', others %d', [Other]);
  end;

  function KeepSomeLanguages : Boolean;
  var Model : TTrLidModel;
      Lines : TArray<TTrLangLine>;
      Kept, Removed : TArray<TTrCue>;
      It : TTrLangItem;
      S : string;
      i : Integer;
      T0 : UInt64;
  begin
    Result := False;
    SetStep(tsLanguages);
    T0 := GetTickCount64;
    LangItems := nil;
    if not TrLidInstalled(FFolder) then
    begin
      LangError := 'the language finder is not installed.';
      Exit;
    end;
    try
      Model := TTrLidModel.Create(TrLidModelFile(FFolder));
    except
      on E : Exception do
      begin
        LangError := E.Message;
        Exit;
      end;
    end;
    try
      SetLength(Lines, Length(Cues));
      for i := 0 to High(Cues) do
      begin
        if WaitForSingleObject(FCancelEvent, 0) = WAIT_OBJECT_0 then
        begin
          Cancelled := True;
          Exit;
        end;
        Lines[i].StartMs := Cues[i].StartMs;
        Lines[i].StopMs := Cues[i].StopMs;
        // a dialogue: its two replies without their dashes
        S := Cues[i].Text;
        if Cues[i].Dialogue then
          S := StringReplace(Copy(S, 3, MaxInt), #13#10'- ', ' ', []);
        Lines[i].Text := StringReplace(S, #13#10, ' ', [rfReplaceAll]);
        Lines[i].Found := Model.Predict(Lines[i].Text, Lines[i].Conf);
      end;
    finally
      Model.Free;
    end;
    // the other languages of the video, else all those the transcription knows
    if Length(OtherLangs) > 0 then
      TrSortLanguages(Lines, KeepLang.Split([',']), OtherLangs, KeepMargin)
    else
      TrSortLanguages(Lines, KeepLang.Split([',']), TrAllLanguageCodes, KeepMargin);
    Kept := nil;
    Removed := nil;
    for i := 0 to High(Cues) do
      case Lines[i].State of
        tlsKept :
          Kept := Kept + [Cues[i]];
        tlsToCheck :
          begin
            Kept := Kept + [Cues[i]];
            It := Default(TTrLangItem);
            It.StartMs := Cues[i].StartMs;
            It.StopMs := Cues[i].StopMs;
            It.Lang := Lines[i].Lang;
            It.State := tlcToCheck;
            // as it is written in the VO (TrWriteSrt)
            if Cues[i].Dialogue then
              It.Text := Cues[i].Text
            else
              It.Text := TrBreakLine(Cues[i].Text);
            LangItems := LangItems + [It];
          end;
      else
        Removed := Removed + [Cues[i]];
      end;
    LangKept := Length(Kept) - Length(LangItems);
    LangToCheck := Length(LangItems);
    LangRemoved := Length(Removed);
    LangFound := FoundLanguages(Lines);
    // none in the languages kept (a language not spoken in the video): never
    // an empty VO
    if LangKept = 0 then
    begin
      LangItems := nil;
      LangError := 'no subtitle was found in the languages kept. Languages found: ' + LangFound + '.';
      Exit;
    end;
    // the subtitles taken out: never lost
    LangRemovedFile := ChangeFileExt(FOutFile, '') + '.removed.srt';
    if Length(Removed) > 0 then
    begin
      if not TrWriteSrt(LangRemovedFile, Removed, LangError) then
      begin
        LangError := 'the subtitles taken out could not be written next to the VO: ' + LangError;
        LangRemovedFile := '';
        Exit;
      end;
    end
    else
    begin
      if FileExists(LangRemovedFile) then
        System.SysUtils.DeleteFile(LangRemovedFile);
      LangRemovedFile := '';
    end;
    Cues := Kept;
    LangMs := Int64(GetTickCount64 - T0);
    Result := True;
  end;

begin
  Succeeded := False;
  Cancelled := False;
  ErrorText := '';
  StartTick := GetTickCount64;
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
      // 1.0.0: from a network share, VSS reads the video for ffmpeg (faster,
      // see NetVideoUnit); when it fails, ffmpeg reads it itself as before.
      Direct := not NetVideoWanted(FVideo);
      if not Direct then
      begin
        Feed := nil;
        try
          try
            Feed := TNetVideoFeed.Create(FVideo, FTrack);
            SetFeed(Feed);
            R := TrRun(TrFFmpegExe, ['-v', 'error', '-y', '-i', 'pipe:0', '-map',
              Format('0:a:%d', [FTrack]), '-ac', '1', '-ar', '16000', '-f', 's16le', '-acodec',
              'pcm_s16le', Pcm], 0, FCancelEvent, ExitCode, Out, Err, Feed);
            Direct := (R <> trrCancelled) and ((R <> trrOK) or Feed.Failed);
          except
            Direct := True;
          end;
        finally
          SetFeed(nil);
          Feed.Free;
        end;
      end;
      if Direct then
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
      R := RunEngine(Files, False);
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
        R := RunEngine(Files, True);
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
      Loops := nil;
      for k := 0 to High(Files) do
      begin
        if not TrParseJson(FPieceJson[k], PieceWords, PieceLoops, ErrorText) then
          Exit;
        if k < High(Files) then
          MoveTimes(PieceWords, PieceLoops, Starts[k], Starts[k + 1])
        else
          MoveTimes(PieceWords, PieceLoops, Starts[k], TotalMs);
        Words := Words + PieceWords;
        Loops := Loops + PieceLoops;
      end;
      // 1.0.0: what the engine repeated again and again is read again
      LoopCount := Length(Loops);
      if LoopCount > 0 then
      begin
        SetStep(tsAgain);
        if not ReadAgain(Loops, 1) then
        begin
          Cancelled := True;
          Exit;
        end;
        for k := 0 to High(Loops) do
          TrPutBack(Words, Loops[k].Words, Loops[k].StartMs);
        SetStep(tsSubtitles);
      end;
      RawWords := Copy(Words); // the phrases: the times as CrispASR gives them
      TrFixLongWords(Words);
      WordCount := Length(Words);
      if WordCount = 0 then
      begin
        ErrorText := 'No speech was found in this audio track.';
        Exit;
      end;
      Cues := TrMakeCues(Words);
      TranscribeMs := Int64(GetTickCount64 - StartTick);
      CueCountBefore := Length(Cues);
      ShortBefore := ShortCues(Cues);
      if FVoices then
      begin
        VoicesDone := FindWhoSpeaks;
        if Cancelled then
          Exit;
      end;
      LangItems := nil;
      if KeepLang <> '' then
      begin
        LangDone := KeepSomeLanguages;
        if Cancelled then
          Exit;
      end;
      ShortAfter := ShortCues(Cues);
      CueCount := Length(Cues);
      SureCount := TrSureCount(Cues);
      if not TrWriteSrt(FOutFile, Cues, ErrorText) then
        Exit;
      // 1.0.0: the dialogues, to check them later (an older file of the same
      // VO is replaced, or deleted when there is no dialogue now)
      DialogItems := TrDialogItems(Cues);
      if Length(DialogItems) > 0 then
        TrWriteDialogs(TrDialogsFile(FOutFile), DialogItems, DlgError)
      else if FileExists(TrDialogsFile(FOutFile)) then
        System.SysUtils.DeleteFile(TrDialogsFile(FOutFile));
      // 1.0.2: the subtitles to check of "Keep only some languages", the same way
      if Length(LangItems) > 0 then
        TrWriteLangItems(TrLanguagesFile(FOutFile), LangItems, DlgError)
      else if FileExists(TrLanguagesFile(FOutFile)) then
        System.SysUtils.DeleteFile(TrLanguagesFile(FOutFile));
      // and the subtitles taken out of an older VO of the same name
      if (LangRemovedFile = '') and FileExists(ChangeFileExt(FOutFile, '') + '.removed.srt') then
        System.SysUtils.DeleteFile(ChangeFileExt(FOutFile, '') + '.removed.srt');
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
