// -----------------------------------------------------------------------------
//  VisualSubSync
// -----------------------------------------------------------------------------
//  Copyright (C) 2003 Christophe Paris
// -----------------------------------------------------------------------------
//  This Program is free software; you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation; either version 2, or (at your option)
//  any later version.
//
//  This Program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with GNU Make; see the file COPYING.  If not, write to
//  the Free Software Foundation, 675 Mass Ave, Cambridge, MA 02139, USA.
//  http://www.gnu.org/copyleft/gpl.html
// -----------------------------------------------------------------------------
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
// -----------------------------------------------------------------------------

unit ProjectUnit;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons, Renderer,
  TntCompatUnit,
  ComCtrls, ExtCtrls;

type
  TProjectWAVMode = (pwmNoWaveform, pwmExternal, pwmPeakOnly);
  TVSSProject = class
  private
    FIsDirty : Boolean;
    FOnDirtyChange : TNotifyEvent;
    FOnDirtySet : TNotifyEvent;

    procedure SetIsDirty(Value : Boolean);
  public
    Filename : WideString;
    VideoSource : WideString;
    WAVFile : WideString;
    PeakFile : WideString;
    SubtitlesFile : WideString;
    SubtitlesVO : WideString;
    // FEATURE (0.9.2): the VO SDH for the AI (AI panel)
    SubtitlesVOSdh : WideString;
    // FIX (0.9.4): the VO SDH field was emptied: the AI does not take the
    // X.srt next to a VO X.nosdh.srt any more
    VOSdhOff : Boolean;
    // FEATURE (0.9.5): the series of the Translation Memory chosen for this
    // project (the list at the top right, or the AI panel)
    TMSeries : WideString;
    WAVMode : TProjectWAVMode;
    IsUTF8 : Boolean;
    TextPipeSource : WideString;
    TextPipePosition : Integer;
    ShowVideo : Boolean;
    ShowVO : Boolean;
    VideoPanelWidth : Integer;
    VideoPanelHeight : Integer;
    VideoWindowNormalLeft : Integer;
    VideoWindowNormalTop : Integer;
    VideoWindowNormalWidth : Integer;
    VideoWindowNormalHeight : Integer;
    DetachedVideo : Boolean;
    // FEATURE: "Lock video window with columns" - the video sits next to
    // the subtitle list instead of next to the waveform (see main.pas,
    // SetVideoInColumns). Old projects don't have the key => False.
    VideoInColumns : Boolean;
    // FIX: the video (file name) for which the user answered "No" to the
    // question about unreliable scene changes - asked once per video, see
    // TMainForm.LoadVideoSceneChange.
    SceneChangeNoAsk : WideString;
    WAVDisplayerPositionStartMs : Integer;
    WAVDisplayerPositionStopMs : Integer;
    WAVDisplayerVerticalScaling : Integer;
    FocusedTimeMs : Integer;
    Dictionary : WideString;
    Presets : WideString;
    SelectedAudioTrackOnExtract : Integer;
    // Empty means "not set for this project" -- falls back to the global
    // Preferences default (Dictionary tab > Target language). This keeps
    // projects created before this field existed working exactly as
    // before, and lets most projects simply not bother with it if the
    // community only ever translates into one language anyway.
    TargetLanguage : String;

    VideoWidth : Widestring;
    VideoHeight : Widestring;
    VideoFrameRate : Widestring;
    VideoFormat : WideString;
    VideoCodecProfile : WideString;
    AudioFormat : WideString;
    AudioBitRate : WideString;
    AudioSamplingRate : WideString;
    MatroskaContainer : boolean;
    AviContainer : boolean;
    Mp4Container : boolean;
    FlvContainer : boolean;
    MpegContainer : boolean;
    VideoStreamCount : string;
    AudioStreamCount : string;

    procedure LoadFromINIFile(ProjectFilename : WideString);
    procedure SaveSkippedSubOnErrorCheck(id: String);
    Function SearchSkippedSubOnErrorCheck(id: String):Boolean;
    constructor Create;
  published
    property IsDirty : Boolean read FIsDirty write SetIsDirty;
    property OnDirtyChange : TNotifyEvent read FOnDirtyChange write FOnDirtyChange;
    property OnDirtySet : TNotifyEvent read FOnDirtySet write FOnDirtySet;
  end;

  TProjectForm = class(TForm)
    bttCreateNewProject: TTntButton;
    bttCancel: TTntButton;
    gbVideoFile: TTntGroupBox;
    bttBrowseVideoFile: TSpeedButton;
    EditVideoFilename: TTntEdit;
    gbWAVFile: TTntGroupBox;
    bttBrowseWAVFile: TSpeedButton;
    EditWAVFilename: TTntEdit;
    gbSubtitleFile: TTntGroupBox;
    bttBrowseSubtitleFile: TSpeedButton;
    EditSubtitleFilename: TTntEdit;
    gbProjectFile: TTntGroupBox;
    bttBrowseProjectFile: TSpeedButton;
    EditProjectFilename: TTntEdit;
    TntOpenDialogBrowseGenericFile: TTntOpenDialog;
    bttOk: TTntButton;
    rbExternal: TRadioButton;
    rbPeakOnly: TRadioButton;
    bttBrowsePeakFile: TSpeedButton;
    EditPeakFilename: TTntEdit;
    cbSubtitleFormat: TTntComboBox;
    gbVO: TTntGroupBox;
    EditSubtitleVO: TTntEdit;
    bttBrowseSubtitleVO: TSpeedButton;
    rbNoWaveform: TTntRadioButton;
    bttExtractWAVFromVideo: TTntButton;
    chkSaveAsUTF8: TTntCheckBox;
    chkLaunchTraslateActionOnCreate: TTntCheckBox;
    gbVideoSourceOperation: TGroupBox;
    VideoSourceOperationRemux: TTntRadioButton;
    VideoSourceOperationRecodeAudio1: TTntRadioButton;
    VideoSourceOperationRecodeAudio2: TTntRadioButton;
    VideoSourceOperationSetSubtitleVO: TTntRadioButton;
    VideoSourceOperationSetSubtitleFile: TTntRadioButton;
    VideoSourceOperationMD5: TTntRadioButton;
    VideoSourceOperationExecute: TTntButton;
    cbbVideoSourceOperationTextTracks: TTntComboBox;
    VideoSourceOperationGeneratePeakFile: TTntRadioButton;
    cbbVideoSourceOperationAudioTracks: TTntComboBox;
    VideoSourceOperationAudioTracksOnlyCenter: TTntCheckBox;
    VideoSourceOperationNone: TTntRadioButton;
    VideoSourceOperationSceneChange: TTntRadioButton;
    LabelProjectTargetLanguage: TTntLabel;
    cbbTargetLanguage: TTntComboBox;
    procedure bttCreateNewProjectClick(Sender: TObject);
    procedure bttCancelClick(Sender: TObject);
    procedure bttBrowseVideoFileClick(Sender: TObject);
    procedure bttBrowseWAVFileClick(Sender: TObject);
    procedure bttBrowseSubtitleFileClick(Sender: TObject);
    procedure bttBrowseProjectFileClick(Sender: TObject);
    procedure bttBrowseVOFileClick(Sender: TObject);
    procedure bttExtractWAVFromVideoClick(Sender: TObject);
    procedure bttOkClick(Sender: TObject);
    procedure rbInternalWAVClick(Sender: TObject);
    procedure bttBrowsePeakFileClick(Sender: TObject);
    procedure cbSubtitleFormatChange(Sender: TObject);
    procedure EditPeakFilenameEnter(Sender: TObject);
    procedure EditPeakFilenameExit(Sender: TObject);
    procedure EditUpdateColor(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure VideoSourceOperationRemuxClick(Sender: TObject);
    procedure VideoSourceOperationRecodeAudio1Click(Sender: TObject);
    procedure VideoSourceOperationRecodeAudio2Click(Sender: TObject);
    procedure VideoSourceOperationMD5Click(Sender: TObject);
    procedure VideoSourceOperationSetSubtitleFileClick(Sender: TObject);
    procedure VideoSourceOperationSetSubtitleVOClick(Sender: TObject);
    procedure VideoSourceOperationGeneratePeakFileClick(Sender: TObject);
    procedure cbbVideoSourceOperationAudioTracksSelect(Sender: TObject);
    procedure VideoSourceOperationExecuteClick(Sender: TObject);
    procedure VideoSourceOperationNoneClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
    procedure WAVSelectMode(WavMode : TProjectWAVMode);
    procedure UpdateFormatCombobox;
    function ShowExtractForm(extType : TWAVExtractionType) : Boolean;
    function CheckData(AskForExtraction : Boolean) : Boolean;
    procedure UpdateColor;
    procedure VideoSourceOperation(silent : Boolean);
    procedure PopulateTargetLanguageCombo(const PreselectCode : String);
  private
    // FEATURE: video given from outside (right-click "Create new VSS
    // project"), used once by bttBrowseVideoFileClick instead of the dialog.
    FPresetVideoFilename : WideString;
  public
    { Public declarations }
    // FIX (0.9.4): the language shown for a project that has none (the
    // Preferences one), -1 when the project has its own: left as it is,
    // OK does not write it in the project.
    DefaultLanguageIndex : Integer;
    SelectedAudioTrackOnExtract : Integer;
    UTF8AsDefault : Boolean;
    // FEATURE (0.9.4): the VO SDH of the project (the VO with its speaker
    // names and sounds, for the AI), apart from the VO; made in FormCreate.
    gbVOSdh : TTntGroupBox;
    EditSubtitleVOSdh : TTntEdit;
    bttBrowseSubtitleVOSdh : TSpeedButton;
    VOSdhShown : WideString;   // what the field showed: saved only if changed
    // 1.0.2: the VO transcribed in this window (Transcribe), else '': after OK,
    // the main window asks to check it, as after Edit > Transcribe
    TranscribedVO : WideString;
    // FEATURE (0.9.5): "From the video" and "Make the VO" next to the VO SDH
    bttVOSdhFromVideo, bttMakeVO : TButton;
    // FEATURE (0.9.6): "Transcribe" next to the VO: the VO from the audio
    bttTranscribeVO : TButton;
    // FEATURE (1.0.0): next to "Extract precise scene change": the scene
    // change file of the video, ready or not
    lblSceneChangeState : TLabel;
    SceneStateVideo : string; // the video its text is about
    // FEATURE (1.0.1): under the subtitle file, when a file of that name is
    // already there (see EditSubtitleFilenameChange)
    lblSubtitleExists : TLabel;
    ProjectSubtitles : WideString; // the project's own file ('' when new)
    procedure EditSubtitleFilenameChange(Sender: TObject);
    procedure ShowSceneChangeState;
    procedure EditVideoFilenameExit(Sender: TObject);
    procedure bttTranscribeVOClick(Sender: TObject);
    procedure bttBrowseVOSdhFileClick(Sender: TObject);
    procedure bttVOSdhFromVideoClick(Sender: TObject);
    procedure bttMakeVOClick(Sender: TObject);
    procedure Clear;
    procedure ConfigureInNewProjectMode;
    procedure SetVideoFileForNewProject(const Filename : WideString);
    procedure ConfigureInModifyProjectMode(Project : TVSSProject);
    function GetWAVMode : TProjectWAVMode;
    function GetPeakFilename : WideString;
    function GetWAVFilename : WideString;
    // Method: 1 = scenecut, 0 = ffmpeg, -1 = the one of the Preferences.
    function ExtractPreciseSceneChange(const VideoFilename : WideString; ParentWnd : HWND; Method : Integer = -1) : Boolean;
    // Fork: the same with scenecut, built in (Preferences > WAV display).
    function RunSceneCut(const VideoFilename : WideString; ParentWnd : HWND) : Boolean;
    function FindSceneChangeInRange(const VideoFilename : WideString;
      StartMs, StopMs : Integer; ParentWnd : HWND; out FoundMs : Integer) : Boolean;
  end;

var
  ProjectForm: TProjectForm;

const
  LEAVE_EMPTY : WideString = 'Leave empty for extraction';

// Fork: duration (ms) and frame rate of the video, from MediaInfo (0 when
// unknown).
procedure GetVideoDurationAndRate(const VideoFilename : WideString; out DurationMs : Integer;
  out FrameRate : Double);

implementation

{$R *.dfm}

uses WAVExtractFormUnit, MiscToolsUnit, IniFiles, MediaInfoDll, CursorManager,ShellApi,
     MD5,ClipBrd, Main, SourceFileOperationCancel, SubFormatsUnit, Types, PreferencesFormUnit, SceneCutUnit, SceneChangeUnit, Math, NetVideoUnit, VideoWaitUnit,
     System.IOUtils, TranscribeFormUnit;

function GetFileSizeEx(hFile: THandle; var FileSize: Int64): BOOL; stdcall;
  external kernel32;

//==============================================================================

function CheckFileCanBeOpened(const fileName : WideString) : Boolean;
var fileHandle : THandle;
begin
  fileHandle := CreateFile(PWideChar(fileName), GENERIC_READ,
    FILE_SHARE_READ	, nil, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);
  if (fileHandle <> INVALID_HANDLE_VALUE) then
  begin
    CloseHandle(fileHandle);
    Result := True;
  end
  else
    Result := False;
end;

function CheckFileCanBeCreated(const fileName : WideString) : Boolean;
var fileHandle : THandle;
begin
  if CheckFileCanBeOpened(fileName) then
  begin
    Result := True
  end
  else
  begin
    fileHandle := CreateFile(PWideChar(fileName), GENERIC_READ,
      FILE_SHARE_READ	, nil, OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL or FILE_FLAG_DELETE_ON_CLOSE, 0);
    if (fileHandle <> INVALID_HANDLE_VALUE) then
    begin
      CloseHandle(fileHandle);
      Result := True;
    end
    else
      Result := False;
  end;
end;

function ExecAndWait(const FileName, Params: string;
  WindowState: Word): Boolean;
var
  SUInfo: TStartupInfo;
  ProcInfo: TProcessInformation;
  CmdLine: string;
begin
  { Enclose filename in quotes to take care of
    long filenames with spaces. }
  CmdLine := '"' + FileName + '"' + Params;
  FillChar(SUInfo, SizeOf(SUInfo), #0);
  with SUInfo do
  begin
    cb := SizeOf(SUInfo);
    dwFlags := STARTF_USESHOWWINDOW;
    wShowWindow := WindowState;
  end;
  Result := CreateProcess(nil, PChar(CmdLine), nil, nil, False,
    CREATE_NEW_CONSOLE or
    NORMAL_PRIORITY_CLASS, nil,
    PChar(ExtractFilePath(FileName)),
    SUInfo, ProcInfo);
  { Wait for it to finish. }
  if Result then
  begin
    WaitForSingleObject(ProcInfo.hProcess, INFINITE);
    // FIX: CreateProcess returns two kernel handles (hProcess, hThread)
    // that must be explicitly closed, or they leak for the lifetime of
    // the app. This function runs external tools (ffmpeg.exe,
    // mkvextract.exe, mkvmerge.exe) during project creation/import - left
    // unclosed, every such call leaked 2 handles permanently, compounding
    // over a long editing session. See the "Out of system resources"
    // investigation.
    CloseHandle(ProcInfo.hProcess);
    CloseHandle(ProcInfo.hThread);
  end;

end;

function ExecAndWaitConsoleExtended(const FileName, Params, Title: string; XChar, YChar, PosX, PosY : Integer): Boolean;
var
  SUInfo: TStartupInfo;
  ProcInfo: TProcessInformation;
  CmdLine: string;
begin
  { Enclose filename in quotes to take care of
    long filenames with spaces. }
  CmdLine := '"' + FileName + '"' + Params;
  FillChar(SUInfo, SizeOf(SUInfo), #0);
  with SUInfo do
  begin
    cb := SizeOf(SUInfo);
    dwFlags := STARTF_USECOUNTCHARS;
    dwXCountChars := XChar;
    dwYCountChars := YChar;
    if (PosX > 0) And (PosY > 0) Then
    begin
      dwFlags := dwFlags + STARTF_USEPOSITION;
      dwX := PosX;
      dwY := PosY;
    end;
    if Title <> '' then lpTitle := PChar(Title);
  end;
  Result := CreateProcess(nil, PChar(CmdLine), nil, nil, False,
    CREATE_NEW_CONSOLE or
    NORMAL_PRIORITY_CLASS, nil,
    PChar(ExtractFilePath(FileName)),
    SUInfo, ProcInfo);
  { Wait for it to finish. }
  if Result then
  begin
    WaitForSingleObject(ProcInfo.hProcess, INFINITE);
    // Same handle-leak fix as ExecAndWait above.
    CloseHandle(ProcInfo.hProcess);
    CloseHandle(ProcInfo.hThread);
  end;
end;

//==============================================================================

constructor TVSSProject.Create;
begin
  inherited;
  FOnDirtyChange := nil;
  FOnDirtySet := nil;
  FIsDirty := False;
end;

procedure TVSSProject.SetIsDirty(Value : Boolean);
begin
  if FIsDirty <> Value then
  begin
    FIsDirty := Value;
    if Assigned(FOnDirtyChange) then
    begin
      FOnDirtyChange(Self);
    end;
  end;
  if Value and Assigned(FOnDirtySet) then
  begin
    FOnDirtySet(Self);
  end;
end;

//------------------------------------------------------------------------------

procedure TVSSProject.LoadFromINIFile(ProjectFilename : WideString);
var
  ProjectFileIni : TProjectIni;
begin
    // FIX: full path with "\" (see WideMakeRelativePath): a project opened
    // as "C:/folder/x.vssprj" saved its files with wrong relative paths.
    ProjectFilename := ExpandFileName(StringReplace(ProjectFilename, '/', '\', [rfReplaceAll]));
    ProjectFileIni := TProjectIni.CreateFor(ProjectFilename);
    Filename := ProjectFilename;
    VideoSource := ProjectFileIni.ReadString('VisualSubsync','VideoSource','');
    WAVFile := ProjectFileIni.ReadString('VisualSubsync','WAVFile','');
    PeakFile := ProjectFileIni.ReadString('VisualSubsync','PeakFile','');
    WAVMode := TProjectWAVMode(ProjectFileIni.ReadInteger('VisualSubsync','WAVMode',1));
    SubtitlesFile := ProjectFileIni.ReadString('VisualSubsync','SubtitlesFile','');
    SubtitlesVO := ProjectFileIni.ReadString('VisualSubsync','SubtitlesVO','');
    SubtitlesVOSdh := ProjectFileIni.ReadString('VisualSubsync','SubtitlesVOSdh','');
    VOSdhOff := (SubtitlesVOSdh = '') and ProjectFileIni.ValueExists('VisualSubsync','SubtitlesVOSdh');
    TMSeries := ProjectFileIni.ReadString('VisualSubsync','TMSeries','');
    TextPipeSource := ProjectFileIni.ReadString('VisualSubsync','TextPipeSource','');
    TextPipePosition := ProjectFileIni.ReadInteger('VisualSubsync','TextPipePosition',0);

    VideoPanelWidth := ProjectFileIni.ReadInteger('VisualSubsync','VideoPanelWidth', 0);
    VideoPanelHeight := ProjectFileIni.ReadInteger('VisualSubsync','VideoPanelHeight', 0);
    ShowVideo := ProjectFileIni.ReadBool('VisualSubsync','ShowVideo', True);
    ShowVO := ProjectFileIni.ReadBool('VisualSubsync','ShowVO', False);
    if (ShowVO = false) AND (SubtitlesVO <> '') then ShowVO := True;
    DetachedVideo := ProjectFileIni.ReadBool('VisualSubsync','DetachedVideo', False);
    VideoInColumns := ProjectFileIni.ReadBool('VisualSubsync','VideoInColumns', False);
    VideoWindowNormalLeft := ProjectFileIni.ReadInteger('VisualSubsync', 'VideoWindowNormalLeft', 0);
    VideoWindowNormalTop := ProjectFileIni.ReadInteger('VisualSubsync', 'VideoWindowNormalTop', 0);
    VideoWindowNormalWidth := ProjectFileIni.ReadInteger('VisualSubsync', 'VideoWindowNormalWidth', 0);
    VideoWindowNormalHeight := ProjectFileIni.ReadInteger('VisualSubsync', 'VideoWindowNormalHeight', 0);

    WAVDisplayerPositionStartMs := ProjectFileIni.ReadInteger('VisualSubsync', 'WAVDisplayerPositionStartMs', -1);
    WAVDisplayerPositionStopMs := ProjectFileIni.ReadInteger('VisualSubsync', 'WAVDisplayerPositionStopMs', -1);
    WAVDisplayerVerticalScaling := ProjectFileIni.ReadInteger('VisualSubsync', 'WAVDisplayerVerticalScaling', 100);
    FocusedTimeMs := ProjectFileIni.ReadInteger('VisualSubsync', 'FocusedTimeMs', -1);

    Dictionary := ProjectFileIni.ReadString('VisualSubsync','Dictionary','');
    Presets := ProjectFileIni.ReadString('VisualSubsync','Presets','');

    SelectedAudioTrackOnExtract := ProjectFileIni.ReadInteger('VisualSubsync', 'SelectedAudioTrackOnExtract', 1);
    TargetLanguage := ProjectFileIni.ReadString('VisualSubsync', 'TargetLanguage', '');
    SceneChangeNoAsk := ProjectFileIni.ReadString('VisualSubsync', 'SceneChangeNoAsk', '');

    ProjectFileIni.Free;

    // Resolve relative path
    VideoSource := WideResolveRelativePath(Filename, VideoSource);
    WAVFile := WideResolveRelativePath(Filename, WAVFile);
    PeakFile := WideResolveRelativePath(Filename, PeakFile);
    SubtitlesFile := WideResolveRelativePath(Filename, SubtitlesFile);
    SubtitlesVO := WideResolveRelativePath(Filename, SubtitlesVO);
    if SubtitlesVOSdh <> '' then
      SubtitlesVOSdh := WideResolveRelativePath(Filename, SubtitlesVOSdh);
    TextPipeSource := WideResolveRelativePath(Filename, TextPipeSource);
end;


//------------------------------------------------------------------------------
Function TVSSProject.SearchSkippedSubOnErrorCheck(id: String):Boolean;
var
  ProjectFileIni : TIniFile; PrgSkippedOnErrorCheck, LastSkippedOnErrorCheck : Integer;
  Found : Boolean;
begin
 ProjectFileIni := TIniFile.Create(Filename);

 LastSkippedOnErrorCheck := ProjectFileIni.ReadInteger('VisualSubsync','LastSkippedOnErrorCheck',0);

 Found := False;
 for PrgSkippedOnErrorCheck := 0 to LastSkippedOnErrorCheck do
  begin
   if ProjectFileIni.ReadString('VisualSubsync','SkippedSub' + Format('%.3d',[PrgSkippedOnErrorCheck]),'<#@skipped@#>') = id then
    begin
      Found := True;
      break;
    end;
  end;

  Result := Found;

end;

//------------------------------------------------------------------------------

procedure TVSSProject.SaveSkippedSubOnErrorCheck(id: String);
var
  ProjectFileIni : TProjectIni; PrgSkippedOnErrorCheck, LastSkippedOnErrorCheck : Integer;
  Found : Boolean;
begin
 ProjectFileIni := TProjectIni.CreateFor(Filename);
 try

 LastSkippedOnErrorCheck := ProjectFileIni.ReadInteger('VisualSubsync','LastSkippedOnErrorCheck',0);

 Found := False;
 for PrgSkippedOnErrorCheck := 0 to LastSkippedOnErrorCheck do
  begin
   if ProjectFileIni.ReadString('VisualSubsync','SkippedSub' + Format('%.3d',[PrgSkippedOnErrorCheck]),'') = id then
    begin
      Found := True;
      break;
    end;
  end;

 if not Found then
  begin
    ProjectFileIni.WriteString('VisualSubsync','SkippedSub' + Format('%.3d',[LastSkippedOnErrorCheck+1]),id);
    ProjectFileIni.WriteInteger('VisualSubsync','LastSkippedOnErrorCheck',LastSkippedOnErrorCheck+1);
    ProjectFileIni.Save;
  end;

 finally
   ProjectFileIni.Free;
 end;
end;

//==============================================================================

function TProjectForm.CheckData(AskForExtraction : Boolean) : Boolean;
var Ext : WideString;
    VideoFileExists : Boolean;
begin
  Result := False;
  VideoFileExists := (Trim(EditVideoFilename.Text) <> '') and WideFileExists(EditVideoFilename.Text);

  // We need a valid extension subtitle filename  
  Ext := WideLowerCase(WideExtractFileExt(EditSubtitleFilename.Text));
  if (Trim(EditSubtitleFilename.Text) <> '') and
    (Ext <> '.srt') and (Ext <> '.ass') and (Ext <> '.ssa') then
  begin
    MessageBoxW(Handle, PWideChar(WideString('Invalid file extension.')),
      PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
    EditSubtitleFilename.SetFocus;
    Exit;
  end;  

  // We need a least subtitle filename
  // FIX (1.0.1): the message says what to do (VSS 2: "missing or invalid")
  if Trim(EditSubtitleFilename.Text) = '' then
  begin
    MessageBoxW(Handle, PWideChar(WideString('The project needs a subtitle file to save into. Type a new name (an empty file is made), or ' +
      'choose a file with "...".')),
      PWideChar(WideString('Subtitle file')), MB_OK or MB_ICONWARNING);
    EditSubtitleFilename.SetFocus;
    Exit;
  end;
  if not CheckFileCanBeCreated(EditSubtitleFilename.Text) then
  begin
    MessageBoxW(Handle, PWideChar(WideString('The subtitle file cannot be made: check its name ' +
      'and its folder.')),
      PWideChar(WideString('Subtitle file')), MB_OK or MB_ICONERROR);
    EditSubtitleFilename.SetFocus;
    Exit;
  end;

  // External WAV file mode
  if (rbExternal.Checked) then
  begin

    if (not WideFileExists(GetWAVFilename)) then
    begin
      if ((AskForExtraction or (EditWAVFilename.Text = LEAVE_EMPTY)) and VideoFileExists) then
      begin
        if ShowExtractForm(wetFastConversion) = False then
          Exit;
      end
      else
      begin
        MessageBoxW(Handle, PWideChar(WideString('The WAV file "' + EditWAVFilename.Text +
          '" doesn''t exist.')), PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
        EditWAVFilename.SetFocus;
        Exit;
      end;
    end;
  end;

  // Peak file only mode
  if (rbPeakOnly.Checked) then
  begin
    if (not WideFileExists(GetPeakFilename)) then
    begin
      if ((AskForExtraction or (EditPeakFilename.Text = LEAVE_EMPTY)) and VideoFileExists) then
      begin
        if ShowExtractForm(wetOnlyPeakFile) = False then
          Exit;
      end
      else
      begin
        MessageBoxW(Handle, PWideChar(WideString('The peak file "' + EditPeakFilename.Text +
          '" doesn''t exist.')), PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
        EditPeakFilename.SetFocus;
        Exit;
      end;
    end;
  end;

  Result := True;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.bttCreateNewProjectClick(Sender: TObject);
var res : Integer;
begin

  if VideoSourceOperationGeneratePeakFile.Enabled = True And
    VideoSourceOperationGeneratePeakFile.Checked = True And
    WideFileExists(EditVideoFilename.Text) AND
    rbPeakOnly.Checked = True AND not WideFileExists(EditPeakFilename.Text) Then
  begin
    VideoSourceOperation(False);
  end;

  if not CheckData(True) then
    Exit;

  if WideFileExists(EditProjectFilename.Text) then
  begin
    // ask for replacement or cancel
    res := MessageBoxW(Handle,
      PWideChar(WideString('The project file named ' +
      EditProjectFilename.Text + ' already exist.' + #13#10 +
      'Do you want to overwrite this file ?')),
      PWideChar(WideString('Please confirme :')),
      MB_YESNO or MB_ICONWARNING);
    if (res = IDNO) then
      Exit;
  end;

  ModalResult := mrOk;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.bttCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.bttBrowseVideoFileClick(Sender: TObject);
var WAVFilename, PeakFilename : WideString;
  MediaInfoHandle : Cardinal; AudioStreamCount, TextStreamCount, TextStreamAudio: WideString;
  iAudioStreamCount : Word;
  I, OrdinalSub, OrdinalAudio : Integer; Format,Language,Layout,Title:WideString;
  FileChosen : Boolean;
begin

  TntOpenDialogBrowseGenericFile.FileName := EditVideoFilename.Text;
  TntOpenDialogBrowseGenericFile.Filter :=
    'Video files|*.AVI;*.OGM;*.MKV;*.MKA;*.MP4;*.DIVX;*.RM;' +
    '*.RMVB;*.MPEG;*.MPG;*.VOB;*.AVS;*.WMV;*.MOV;*.FLV;*.TS;*.M2TS' + '|' +
    'All files (*.*)|*.*';
  SetOpenDialogPath(TntOpenDialogBrowseGenericFile);
  // FEATURE: a video given from outside (SetVideoFileForNewProject) is used
  // exactly as if it had been picked in the dialog - everything below
  // (WAV/peak, subtitle and project names, audio/text tracks...) runs the
  // same way. Used once, then the button works normally again.
  if FPresetVideoFilename <> '' then
  begin
    TntOpenDialogBrowseGenericFile.FileName := FPresetVideoFilename;
    FPresetVideoFilename := '';
    FileChosen := True;
  end
  else
    FileChosen := TntOpenDialogBrowseGenericFile.Execute;
  if FileChosen then
  begin
    EditVideoFilename.Text := TntOpenDialogBrowseGenericFile.FileName;

    VideoSourceOperationNone.Enabled :=True;
    VideoSourceOperationNone.Checked :=False;

    // If external wav file exists with the same name use it
    WAVFilename := WideChangeFileExt(EditVideoFilename.Text,'.wav');
    PeakFilename := WideChangeFileExt(EditVideoFilename.Text,'.peak');
    if (Trim(GetWAVFilename) = '') and WideFileExists(WAVFilename) then
    begin
      EditWAVFilename.Text := WAVFilename;
      WAVSelectMode(pwmExternal);
    end
    // else if peak file exists with the same name use it
    else if (Trim(GetPeakFilename) = '') and WideFileExists(PeakFilename) then
    begin
      EditPeakFilename.Text := PeakFilename;
      WAVSelectMode(pwmPeakOnly);
    end
    // else choose peak file
    else
    begin
      WAVSelectMode(pwmPeakOnly);
    end;

    if Trim(EditSubtitleFilename.Text) = '' then
    begin
      EditSubtitleFilename.Text := WideChangeFileExt(EditVideoFilename.Text,'.srt');
      chkLaunchTraslateActionOnCreate.Enabled := True;
      UpdateFormatCombobox;
    end;

    if Trim(EditProjectFilename.Text) = '' then
    begin
      EditProjectFilename.Text := WideChangeFileExt(EditVideoFilename.Text,'.vssprj');
    end;

    // Check for audio tracks
    MediaInfoHandle := 0;
    if (MediaInfoDLL_Load('MediaInfo.dll') = True) Then
     begin
       MediaInfoHandle := MediaInfo_New();
       OpenMediaInfo(MediaInfoHandle, EditVideoFilename.Text);
       AudioStreamCount := MediaInfo_Get(MediaInfoHandle, Stream_Audio, 0, 'StreamCount', Info_Text, Info_Name);
       if AudioStreamCount <> '' then
        iAudioStreamCount := StrToInt(AudioStreamCount);

       cbbVideoSourceOperationAudioTracks.Items.Clear;

       For I := 0 to iAudioStreamCount-1 do
       begin
         OrdinalAudio := I + 1;

         Language := MediaInfo_Get(MediaInfoHandle, Stream_Audio, I, 'Language/String', Info_Text, Info_Name);
         if Language > '' then Language := '[' + Language + '] ';
         AudioStreamCount := MediaInfo_Get(MediaInfoHandle, Stream_Audio, I, 'StreamCount', Info_Text, Info_Name);
         TextStreamAudio := RightPad(IntToStr(OrdinalAudio),'0',2) + ': ' + MediaInfo_Get(MediaInfoHandle, Stream_Audio, I, 'Format', Info_Text, Info_Name) + ' ' +
           MediaInfo_Get(MediaInfoHandle, Stream_Audio, I, 'Channel(s)/String', Info_Text, Info_Name) + ' ' +
           MediaInfo_Get(MediaInfoHandle, Stream_Audio, I, 'BitRate/String', Info_Text, Info_Name) + ' ' +
           MediaInfo_Get(MediaInfoHandle, Stream_Audio, I, 'SamplingRate/String', Info_Text, Info_Name) + ' ' +
           Language;
         cbbVideoSourceOperationAudioTracks.Items.Add(TextStreamAudio);
       end;
       if cbbVideoSourceOperationAudioTracks.Items.Count > 0 then
       begin
         cbbVideoSourceOperationAudioTracks.ItemIndex := 0;
         if cbbVideoSourceOperationAudioTracks.Items.Count = 1 then
          begin
            cbbVideoSourceOperationAudioTracks.enabled := False;
            Layout := MediaInfo_Get(MediaInfoHandle, Stream_Audio, 0, 'ChannelLayout', Info_Text, Info_Name);
            if (pos(WideString(' C '), Layout) > 0) OR (pos(WideString('C'), Layout) > 0) OR (pos(WideString(' C'), Layout) > 0) then
              VideoSourceOperationAudioTracksOnlyCenter.Enabled := True
            else
            begin
              VideoSourceOperationAudioTracksOnlyCenter.Enabled := False;
              VideoSourceOperationAudioTracksOnlyCenter.Checked := False;
            end;
          end
         else cbbVideoSourceOperationAudioTracks.enabled := True;
         VideoSourceOperationGeneratePeakFile.Checked := True;
       end;
     end;

    if iAudioStreamCount > 0 then
    begin
     VideoSourceOperationGeneratePeakFile.Enabled := True;
    end;

    VideoSourceOperationRemux.Enabled := False;
    VideoSourceOperationRemux.Checked :=False;
    if ( (ExtractFileExt(TntOpenDialogBrowseGenericFile.FileName) = '.mkv') OR (ExtractFileExt(TntOpenDialogBrowseGenericFile.FileName) = '.mp4') OR
         (ExtractFileExt(TntOpenDialogBrowseGenericFile.FileName) = '.ts')
       )
        AND (DirectoryExists(ExtractFileDir(ParamStr(0))+'\mkvtoolnix') ) AND
       (FileExists(ExtractFileDir(ParamStr(0))+'\mkvtoolnix\mkvmerge.exe') )
        then
     begin
       VideoSourceOperationRemux.Enabled := True;
     end;

    VideoSourceOperationRecodeAudio1.Enabled := False;
    VideoSourceOperationRecodeAudio1.Checked :=False;
    VideoSourceOperationRecodeAudio2.Enabled := False;
    VideoSourceOperationRecodeAudio2.Checked :=False;
    if iAudioStreamCount > 0 Then
      if ( (ExtractFileExt(TntOpenDialogBrowseGenericFile.FileName) = '.mkv') OR (ExtractFileExt(TntOpenDialogBrowseGenericFile.FileName) = '.mp4') OR
           (ExtractFileExt(TntOpenDialogBrowseGenericFile.FileName) = '.ts') OR (ExtractFileExt(TntOpenDialogBrowseGenericFile.FileName) = '.m2ts') OR
           (ExtractFileExt(TntOpenDialogBrowseGenericFile.FileName) = '.avi'))
          AND (DirectoryExists(ExtractFileDir(ParamStr(0))+'\mkvtoolnix') ) AND
        (FileExists(ExtractFileDir(ParamStr(0))+'\mkvtoolnix\ffmpeg.exe') )
         then
     begin
       VideoSourceOperationRecodeAudio1.Enabled := True;
       VideoSourceOperationRecodeAudio2.Enabled := True;
     end;

    // Check for text tracks ASS and UTF-8
    cbbVideoSourceOperationTextTracks.Items.Clear;
    cbbVideoSourceOperationTextTracks.Enabled := False;
    VideoSourceOperationSetSubtitleFile.Enabled := False;
    VideoSourceOperationSetSubtitleFile.Checked :=False;
    VideoSourceOperationSetSubtitleVO.Enabled := False;
    VideoSourceOperationSetSubtitleVO.Checked :=False;
    if DirectoryExists(ExtractFileDir(ParamStr(0))+'\mkvtoolnix') AND
       (FileExists(ExtractFileDir(ParamStr(0))+'\mkvtoolnix\mkvmerge.exe')) then
       begin
        MediaInfoHandle := 0;
        if (MediaInfoDLL_Load('MediaInfo.dll') = True) Then
         begin
           MediaInfoHandle := MediaInfo_New();
           OpenMediaInfo(MediaInfoHandle, EditVideoFilename.Text);
           TextStreamCount := MediaInfo_Get(MediaInfoHandle, Stream_Text, 0, 'StreamCount', Info_Text, Info_Name);
           if (TextStreamCount <> '') And (StrToInt(TextStreamCount) > 0) Then
            begin
              For I := 0 to StrToInt(TextStreamCount)-1 do
               begin
                OrdinalSub := I;
                Format := MediaInfo_Get(MediaInfoHandle, Stream_Text, I, 'Format', Info_Text, Info_Name);
                if (Format = 'ASS') Or
                   (Format = 'UTF-8') then
                 begin
                   Title := MediaInfo_Get(MediaInfoHandle, Stream_Text, I, 'Title', Info_Text, Info_Name);
                   if Title = '' then
                    Language:= MediaInfo_Get(MediaInfoHandle, Stream_Text, I, 'Language/String', Info_Text, Info_Name)
                   else Language := Title;

                   if Language = '' Then Language := '<not defined>'
                     else Language := '<' + Language + '>';

                   cbbVideoSourceOperationTextTracks.Items.Add(RightPad(IntToStr(OrdinalSub),'0',2) + ': ' + Language + ', ' + Format);
                   cbbVideoSourceOperationTextTracks.Enabled := True;
                   VideoSourceOperationSetSubtitleFile.Enabled := True;
                   VideoSourceOperationSetSubtitleVO.Enabled := True;

                 end;
               end;
              if cbbVideoSourceOperationTextTracks.Items.Count > 0 Then cbbVideoSourceOperationTextTracks.ItemIndex:=0;
            end;
           MediaInfo_Close(MediaInfoHandle);
         end;
       end;

     VideoSourceOperationMD5.Enabled := True;
     VideoSourceOperationMD5.Checked :=False;

     VideoSourceOperationSceneChange.Enabled := True;
     VideoSourceOperationSceneChange.Checked := False;

     bttCreateNewProject.Enabled := True;

   end;

  bttExtractWAVFromVideo.Enabled := WideFileExists(EditVideoFilename.Text);
  ShowSceneChangeState;
end;

//------------------------------------------------------------------------------

// FEATURE (1.0.0): after "Extract precise scene change", nothing in the window
// said that the file was there once the message was closed. Reads
// <video>.scenechange, the file LoadVideoSceneChange (main.pas) loads. The name
// is all that ties it to the video: also says when it cannot be of this one
// (scene changes after the end of the video, or none in its second half).
procedure TProjectForm.ShowSceneChangeState;
var Video, FileName : WideString;
    SCArray : TIntegerDynArray;
    Info : TVideoInfo;
    Same, Cancelled : Boolean;
    IntervalMs, DurationMs, LastMs, i : Integer;
    Made : TDateTime;

  function Clock(Ms : Integer) : string;
  begin
    Result := Format('%d:%.2d:%.2d', [Ms div 3600000, Ms div 60000 mod 60, Ms div 1000 mod 60]);
  end;

begin
  lblSceneChangeState.Caption := '';
  lblSceneChangeState.Hint := '';
  Video := Trim(EditVideoFilename.Text);
  SceneStateVideo := Video;
  if (Video = '') or not WideFileExists(Video) then
    Exit;
  FileName := WideChangeFileExt(Video, '.scenechange');
  if not WideFileExists(FileName) then
  begin
    lblSceneChangeState.Caption := 'Not done yet';
    Exit;
  end;
  lblSceneChangeState.Hint := FileName;
  SCArray := nil;
  try
    LoadSceneChange(FileName, SCArray);
  except
    SCArray := nil; // a file that cannot be read: shown as empty
  end;
  if Length(SCArray) = 0 then
    lblSceneChangeState.Caption := 'No scene change in the file'
  else if MainForm.HasFixedKeyframeInterval(SCArray, IntervalMs) then
    lblSceneChangeState.Caption := Format('To do: the file only has keyframes, every %.3f s',
      [IntervalMs / 1000], TFormatSettings.Invariant)
  else
  begin
    LastMs := 0;
    for i := 0 to High(SCArray) do
      LastMs := Max(LastMs, SCArray[i]);
    // with the keyframes: VSS makes this file from the keyframes of the video
    // when a project is opened without one, they are not precise scene changes
    ReadVideoInfo(Video, True, Info, Cancelled);
    if Cancelled then
    begin
      lblSceneChangeState.Caption := Format('%d scene changes in the file (not compared with the video)',
        [Length(SCArray)]);
      Exit;
    end;
    DurationMs := Info.DurationMs;
    if (DurationMs > 0) and ((LastMs > DurationMs + 2000) or (LastMs < DurationMs div 2)) then
    begin
      lblSceneChangeState.Caption := Format('To check: the file stops at %s, the video lasts %s',
        [Clock(LastMs), Clock(DurationMs)]);
      Exit;
    end;
    Same := Length(Info.KeyFrames) = Length(SCArray);
    for i := 0 to High(SCArray) do
      Same := Same and (Info.KeyFrames[i] = SCArray[i]);
    if Same then
    begin
      lblSceneChangeState.Caption := Format('To do: the file only has the keyframes of the video (%d)',
        [Length(SCArray)]);
      Exit;
    end;
    lblSceneChangeState.Caption := Format('Ready: %d scene changes', [Length(SCArray)]);
    if FileAge(FileName, Made) then
      lblSceneChangeState.Caption := lblSceneChangeState.Caption +
        FormatDateTime('" (file of "yyyy-mm-dd hh:nn")"', Made);
  end;
end;

// The name of the video typed by hand
procedure TProjectForm.EditVideoFilenameExit(Sender: TObject);
begin
  if Trim(EditVideoFilename.Text) <> SceneStateVideo then
    ShowSceneChangeState;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.bttBrowseWAVFileClick(Sender: TObject);
begin
  TntOpenDialogBrowseGenericFile.FileName := GetWAVFilename;
  TntOpenDialogBrowseGenericFile.Filter := 'WAV files (*.wav)|*.WAV' + '|' +
    'All files (*.*)|*.*';
  SetOpenDialogPath(TntOpenDialogBrowseGenericFile);
  if TntOpenDialogBrowseGenericFile.Execute then
  begin
    EditWAVFilename.Text := TntOpenDialogBrowseGenericFile.FileName;
  end;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.bttBrowseSubtitleFileClick(Sender: TObject);
var Ext : WideString;

  // FEATURE (fork): a DFXP / TTML, SBV or WebVTT file is converted to SRT
  // by VSS itself (SubFormatsUnit; it was Subtitle Edit, which needed the
  // .NET Framework 4), next to it, and that SRT is the subtitle file of the
  // project. FIX: Subtitle Edit's result was renamed to the name already in
  // the box: when a file of that name existed, the rename failed and the
  // project silently kept the old file; with the box empty, nothing was
  // chosen at all. Now an existing SRT is replaced only if the user says so.
  function ConvertToSrt(const FileName : WideString) : Boolean;
  var SrtName : WideString;
      Err : string;
  begin
    Result := False;
    SrtName := WideChangeFileExt(FileName, '.srt');
    if WideFileExists(SrtName) and
      (MessageDlg(WideExtractFileName(SrtName) + ' already exists.' + #13#10 +
        'Replace it with the subtitles of ' + WideExtractFileName(FileName) + '?',
        mtConfirmation, [mbYes, mbNo], 0) <> mrYes) then
      Exit;
    if not SubFmtConvertFile(FileName, SrtName, Err) then
    begin
      MessageDlg(WideExtractFileName(FileName) + ' could not be converted to SRT: ' + Err,
        mtWarning, [mbOK], 0);
      Exit;
    end;
    EditSubtitleFilename.Text := SrtName;
    Result := True;
  end;

begin
  TntOpenDialogBrowseGenericFile.FileName := EditSubtitleFilename.Text;
  TntOpenDialogBrowseGenericFile.Filter := 'SRT files (*.srt)|*.SRT' + '|' +
    'SSA/ASS files (*.ssa,*.ass)|*.SSA;*.ASS' + '|' +
    'DFXP / TTML (*.dfxp,*.ttml)|*.DFXP;*.TTML' + '|' +
    'YouTubeSbv (*.sbv)|*.SBV' + '|' +
    'WebVTT (*.vtt)|*.VTT' + '|' +
    'All files (*.*)|*.*';

  Ext := WideLowerCase(WideExtractFileExt(EditSubtitleFilename.Text));
  if (Ext = '.srt') then
    TntOpenDialogBrowseGenericFile.FilterIndex := 1
  else if (Ext = '.ssa') or (Ext = '.ass') then
    TntOpenDialogBrowseGenericFile.FilterIndex := 2
  else
    TntOpenDialogBrowseGenericFile.FilterIndex := 6;

  SetOpenDialogPath(TntOpenDialogBrowseGenericFile);
  if TntOpenDialogBrowseGenericFile.Execute then
  begin

    // By the extension of the file, whatever type is shown in the dialog
    // (with "All files", a .vtt was taken as a SRT).
    if SubFmtCanRead(TntOpenDialogBrowseGenericFile.FileName) then
    begin
      if not ConvertToSrt(TntOpenDialogBrowseGenericFile.FileName) then
        Exit;
    end
    else
    begin
      EditSubtitleFilename.Text := TntOpenDialogBrowseGenericFile.FileName;
    end;

    chkLaunchTraslateActionOnCreate.Enabled := true;
    UpdateFormatCombobox;
    if Trim(EditProjectFilename.Text) = '' then
    begin
      EditProjectFilename.Text := WideChangeFileExt(EditSubtitleFilename.Text,'.vssprj');
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.bttBrowseProjectFileClick(Sender: TObject);
begin
  TntOpenDialogBrowseGenericFile.FileName := EditProjectFilename.Text;
  TntOpenDialogBrowseGenericFile.Filter := 'VSS project (*.vssprj)|*.VSSPRJ' + '|' +
    'All files (*.*)|*.*';
  SetOpenDialogPath(TntOpenDialogBrowseGenericFile);
  if TntOpenDialogBrowseGenericFile.Execute then
  begin
    EditProjectFilename.Text := TntOpenDialogBrowseGenericFile.FileName;
  end;
end;

//------------------------------------------------------------------------------

// FEATURE (0.9.4): the VO SDH, as in the AI panel ("Load...")
procedure TProjectForm.bttBrowseVOSdhFileClick(Sender: TObject);
begin
  TntOpenDialogBrowseGenericFile.FileName := EditSubtitleVOSdh.Text;
  TntOpenDialogBrowseGenericFile.Filter := 'SRT files (*.srt)|*.SRT' + '|' + 'All files (*.*)|*.*';
  SetOpenDialogPath(TntOpenDialogBrowseGenericFile);
  if TntOpenDialogBrowseGenericFile.Execute then
    EditSubtitleVOSdh.Text := TntOpenDialogBrowseGenericFile.FileName;
end;

// FEATURE (0.9.5): the VO SDH from the subtitle tracks of the video, as
// "From the video" in the AI panel. Only the field changes; OK saves it.
procedure TProjectForm.bttVOSdhFromVideoClick(Sender: TObject);
var Video, Proj, FF, OutDir, Listing : string;
    Tracks : TArray<string>;
    Dest, Msg : WideString;
    Done, Found : Boolean;
    OldCaption : string;
begin
  Video := Trim(EditVideoFilename.Text);
  Proj := Trim(EditProjectFilename.Text);
  FF := ExtractFileDir(ParamStr(0)) + '\mkvtoolnix\ffmpeg.exe';
  Msg := '';
  if (Video = '') or not FileExists(Video) then
    Msg := 'Give the video first (Video source file): the VO SDH is looked for in its subtitle tracks.'
  else if Proj = '' then
    Msg := 'Give the project file first: the VO SDH found is saved next to it (<project>.vo-sdh.srt).'
  else if not FileExists(FF) then
    Msg := 'ffmpeg.exe was not found in the "mkvtoolnix" folder of VisualSubSync.';
  if Msg <> '' then
  begin
    MessageBoxW(Handle, PWideChar(Msg), PWideChar(WideString('VO SDH from the video')), MB_OK or MB_ICONWARNING);
    Exit;
  end;
  OutDir := TPath.Combine(TPath.GetTempPath, Format('vss_sdh_%d', [GetTickCount64]));
  ForceDirectories(OutDir);
  Done := False;
  Found := False;
  OldCaption := bttVOSdhFromVideo.Caption;
  bttVOSdhFromVideo.Caption := 'Looking...';
  Enabled := False;
  Screen.Cursor := crHourGlass;
  try
    TThread.CreateAnonymousThread(
      procedure
      begin
        try
          MainForm.SdhListAndExtract(FF, Video, OutDir, Listing, Tracks);
        finally
          Done := True;
        end;
      end).Start;
    while not Done do
    begin
      Application.ProcessMessages;
      Sleep(20);
    end;
    Found := MainForm.SdhPickBest(Proj, Listing, Tracks, OutDir, Dest, Msg);
  finally
    try
      if TDirectory.Exists(OutDir) then
        TDirectory.Delete(OutDir, True);
    except
    end;
    Screen.Cursor := crDefault;
    Enabled := True;
    bttVOSdhFromVideo.Caption := OldCaption;
  end;
  if Found then
  begin
    EditSubtitleVOSdh.Text := Dest;
    Msg := Msg + #13#10#13#10 + 'It is in the VO SDH field: it is used when you click OK.';
  end;
  MainForm.ShowAISdhReport(Msg);
  if Found and ((Trim(EditSubtitleVO.Text) = '') or not WideFileExists(EditSubtitleVO.Text)) then
    if MessageBoxW(Handle, PWideChar(WideString('The project has no VO.' + #13#10#13#10 +
      'Make the VO from this VO SDH now?')), PWideChar(WideString('VO SDH from the video')),
      MB_YESNO or MB_ICONQUESTION) = IDYES then
      bttMakeVOClick(nil);
end;

// FEATURE (0.9.5): the VO made from the VO SDH of the field (the same as
// Edit > Clean the SDH of the VO); it goes in the VO field, OK uses it.
procedure TProjectForm.bttMakeVOClick(Sender: TObject);
var OutName, Msg : WideString;
begin
  if Trim(EditSubtitleVOSdh.Text) = '' then
  begin
    MessageBoxW(Handle, PWideChar(WideString('Give the VO SDH first: "..." next to the field, or "From the video".')),
      PWideChar(WideString('Make the VO')), MB_OK or MB_ICONINFORMATION);
    Exit;
  end;
  if (Trim(EditSubtitleVO.Text) <> '') and WideFileExists(EditSubtitleVO.Text) then
    if MessageBoxW(Handle, PWideChar(WideString('The project already has a VO:' + #13#10 + EditSubtitleVO.Text +
      #13#10#13#10 + 'Replace it with the VO made from the VO SDH?')), PWideChar(WideString('Make the VO')),
      MB_YESNO or MB_ICONQUESTION) <> IDYES then
      Exit;
  if not MainForm.MakeVOFromSdhFile(Handle, Trim(EditSubtitleVOSdh.Text), OutName, Msg) then
    Exit;
  EditSubtitleVO.Text := OutName;
  MessageBoxW(Handle, PWideChar(Msg + #13#10#13#10 + 'It is in the VO field: it is used when you click OK.'),
    PWideChar(WideString('Make the VO')), MB_OK or MB_ICONINFORMATION);
end;

// FEATURE (0.9.6): the VO transcribed from the audio of the video of the
// field (the same as Edit > Transcribe the audio into a VO); it goes in the
// VO field, OK uses it.
procedure TProjectForm.bttTranscribeVOClick(Sender: TObject);
var OutFile, Msg : string;
begin
  if (Trim(EditVideoFilename.Text) = '') or not WideFileExists(Trim(EditVideoFilename.Text)) then
  begin
    MessageBoxW(Handle, PWideChar(WideString('Give the video first (the "Video" field).')),
      PWideChar(WideString('Transcribe the audio')), MB_OK or MB_ICONINFORMATION);
    Exit;
  end;
  if (Trim(EditSubtitleVO.Text) <> '') and WideFileExists(EditSubtitleVO.Text) then
    if MessageBoxW(Handle, PWideChar(WideString('The project already has a VO:' + #13#10 + EditSubtitleVO.Text +
      #13#10#13#10 + 'Replace it with a VO transcribed from the audio? (The file of the current VO is ' +
      'kept.)')), PWideChar(WideString('Transcribe the audio')), MB_YESNO or MB_ICONQUESTION) <> IDYES then
      Exit;
  if not MainForm.TranscribeToVO(Trim(EditVideoFilename.Text), OutFile, Msg) then
    Exit;
  EditSubtitleVO.Text := OutFile;
  TranscribedVO := OutFile;
  MessageBoxW(Handle, PWideChar(WideString(Msg + #13#10#13#10 + 'It is in the VO field: it is used when you click OK.')),
    PWideChar(WideString('Transcribe the audio')), MB_OK or MB_ICONINFORMATION);
end;

procedure TProjectForm.bttBrowseVOFileClick(Sender: TObject);
begin
  TntOpenDialogBrowseGenericFile.FileName := EditSubtitleVO.Text;
  TntOpenDialogBrowseGenericFile.Filter := 'SRT files (*.srt)|*.SRT' + '|' +
    'SSA/ASS files (*.ssa,*.ass)|*.SSA;*.ASS' + '|' +
    'All files (*.*)|*.*';
  SetOpenDialogPath(TntOpenDialogBrowseGenericFile);
  if TntOpenDialogBrowseGenericFile.Execute then
  begin
    EditSubtitleVO.Text := TntOpenDialogBrowseGenericFile.FileName;
    chkLaunchTraslateActionOnCreate.Enabled := false;
  end;
end;

//------------------------------------------------------------------------------

function TProjectForm.ShowExtractForm(extType : TWAVExtractionType) : Boolean;
var
  ExtractWAVForm: TExtractWAVForm;
  modalResult : Integer;
begin
  Result := False;
  if (Trim(EditVideoFilename.Text) = '') or (not WideFileExists(EditVideoFilename.Text)) then
  begin
    MessageBoxW(Handle, PWideChar(WideString('The video file "' + EditVideoFilename.Text +
      '" doesn''t exist.')), PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
    EditVideoFilename.SetFocus;
    Exit;
  end;
  ExtractWAVForm := TExtractWAVForm.Create(nil);
  ExtractWAVForm.VideoFilename := EditVideoFilename.Text;
  ExtractWAVForm.DestinationFilename := WideChangeFileExt(EditVideoFilename.Text,'.wav');
  ExtractWAVForm.SetExtractionType(extType);
  modalResult := ExtractWAVForm.ShowModal;
  if modalResult = mrOk then
  begin
    if ExtractWAVForm.rbOnlyPeak.Checked then
    begin
      EditPeakFilename.Text := WideChangeFileExt(EditVideoFilename.Text,'.peak');
      WAVSelectMode(pwmPeakOnly);
    end
    else
    begin
      EditWAVFilename.Text := ExtractWAVForm.DestinationFilename;
      WAVSelectMode(pwmExternal);
    end;
    SelectedAudioTrackOnExtract := ExtractWAVForm.cbStreamIndex.ItemIndex + 1;
  end;
  Result := (modalResult = mrOk);
  ExtractWAVForm.Free;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.bttExtractWAVFromVideoClick(Sender: TObject);
begin
  ShowExtractForm(wetOnlyPeakFile);
end;

//------------------------------------------------------------------------------

procedure TProjectForm.Clear;
begin
  EditVideoFilename.Text := '';
  EditSubtitleFilename.Text := '';
  EditSubtitleVO.Text := '';
  EditSubtitleVOSdh.Text := '';
  VOSdhShown := '';
  EditProjectFilename.Text := '';
  chkSaveAsUTF8.Checked := False;
  cbSubtitleFormat.ItemIndex := 0;
  bttExtractWAVFromVideo.Enabled := False;

  EditPeakFilename.Text := LEAVE_EMPTY;
  EditPeakFilename.Font.Color := clInactiveCaption;

  EditWAVFilename.Text := LEAVE_EMPTY;
  EditWAVFilename.Font.Color := clInactiveCaption;
  ShowSceneChangeState;
end;

//------------------------------------------------------------------------------

// PreselectCode: the project's own TargetLanguage if it has one, or ''
// for a brand-new project / an older project that predates this field.
// Either way we fall back to the current global Preferences default, so
// there's always a sensible selection -- the per-project value only
// needs to be set when it should differ from that default.
procedure TProjectForm.PopulateTargetLanguageCombo(const PreselectCode : String);
var
  i : Integer;
  EffectiveCode : String;
begin
  cbbTargetLanguage.Items.Clear;
  for i := 0 to SUPPORTED_LANGUAGES_COUNT - 1 do
    cbbTargetLanguage.Items.Add(SUPPORTED_LANGUAGES[i].NameDisplay);

  if PreselectCode <> '' then
    EffectiveCode := PreselectCode
  else
    EffectiveCode := MainForm.ConfigObject.TargetLanguage;

  cbbTargetLanguage.ItemIndex := 0;
  for i := 0 to SUPPORTED_LANGUAGES_COUNT - 1 do
    if SameText(SUPPORTED_LANGUAGES[i].Code, EffectiveCode) then
    begin
      cbbTargetLanguage.ItemIndex := i;
      Break;
    end;
  if PreselectCode = '' then
    DefaultLanguageIndex := cbbTargetLanguage.ItemIndex
  else
    DefaultLanguageIndex := -1;
end;

//------------------------------------------------------------------------------

// FEATURE: right-click "Create new VSS project" - fills the New Project
// form with that video, as if chosen with the video "..." button. Call it
// after ConfigureInNewProjectMode (which clears the form).
procedure TProjectForm.SetVideoFileForNewProject(const Filename : WideString);
begin
  FPresetVideoFilename := Filename;
  bttBrowseVideoFileClick(nil);
end;

//------------------------------------------------------------------------------

procedure TProjectForm.ConfigureInNewProjectMode;
begin
  Self.Caption := 'New Project';
  TranscribedVO := '';
  bttCreateNewProject.Visible := True;
  bttOk.Visible := False;
  WAVSelectMode(pwmNoWaveform);
  cbbVideoSourceOperationTextTracks.Items.Clear;
  VideoSourceOperationNone.Enabled :=False;
  VideoSourceOperationGeneratePeakFile.Enabled :=False;
  VideoSourceOperationGeneratePeakFile.Checked :=False;
  cbbVideoSourceOperationAudioTracks.Visible:= False;
  VideoSourceOperationAudioTracksOnlyCenter.Visible:= False;
  VideoSourceOperationRemux.Enabled :=False;
  VideoSourceOperationRemux.Checked :=False;
  VideoSourceOperationRecodeAudio1.Enabled:=False;
  VideoSourceOperationRecodeAudio1.Checked :=False;
  VideoSourceOperationRecodeAudio2.Enabled:=False;
  VideoSourceOperationRecodeAudio2.Checked :=False;
  VideoSourceOperationMD5.Enabled:=False;
  VideoSourceOperationMD5.Checked :=False;
  VideoSourceOperationSetSubtitleFile.Enabled:=False;
  VideoSourceOperationSetSubtitleFile.Checked :=False;
  VideoSourceOperationSetSubtitleVO.Enabled:=False;
  VideoSourceOperationSetSubtitleVO.Checked :=False;
  cbbVideoSourceOperationTextTracks.Enabled:=False;
  cbbVideoSourceOperationTextTracks.Visible:= False;
  VideoSourceOperationExecute.Enabled:=False;
  VideoSourceOperationSceneChange.Enabled:=False;
  PopulateTargetLanguageCombo('');
  ProjectSubtitles := '';
  Self.Clear;
  EditSubtitleFilenameChange(nil);
end;

//------------------------------------------------------------------------------

procedure TProjectForm.ConfigureInModifyProjectMode(Project : TVSSProject);
begin
  Self.Caption := 'Project Properties';
  TranscribedVO := '';
  bttCreateNewProject.Visible := False;
  bttOk.Visible := True;
  EditVideoFilename.Text := Project.VideoSource;
  if (Project.WAVFile = '') then
    EditWAVFilename.Text := LEAVE_EMPTY
  else
    EditWAVFilename.Text := Project.WAVFile;
  ProjectSubtitles := Project.SubtitlesFile;
  EditSubtitleFilename.Text := Project.SubtitlesFile;
  EditSubtitleFilenameChange(nil);
  EditSubtitleVO.Text := Project.SubtitlesVo;
  // the VO SDH the AI uses: the project's, or the one found next to a
  // cleaned VO (x.nosdh.srt -> x.srt), as in the AI panel
  EditSubtitleVOSdh.Text := MainForm.AISdhVOFile;
  if EditSubtitleVOSdh.Text = '' then
    EditSubtitleVOSdh.Text := Project.SubtitlesVOSdh;
  VOSdhShown := EditSubtitleVOSdh.Text;
  EditProjectFilename.Text := Project.Filename;
  if (Project.PeakFile = '') then
    EditPeakFilename.Text := LEAVE_EMPTY
  else
    EditPeakFilename.Text := Project.PeakFile;
  WAVSelectMode(Project.WAVMode);
  chkSaveAsUTF8.Checked := Project.IsUTF8;
  PopulateTargetLanguageCombo(Project.TargetLanguage);

  VideoSourceOperationNone.Enabled :=False;
  VideoSourceOperationGeneratePeakFile.Enabled :=False;
  VideoSourceOperationGeneratePeakFile.Checked :=False;
  cbbVideoSourceOperationAudioTracks.Visible:= False;
  VideoSourceOperationAudioTracksOnlyCenter.Visible:= False;
  VideoSourceOperationRemux.Enabled :=False;
  VideoSourceOperationRemux.Checked :=False;
  VideoSourceOperationRecodeAudio1.Enabled:=False;
  VideoSourceOperationRecodeAudio1.Checked :=False;
  VideoSourceOperationRecodeAudio2.Enabled:=False;
  VideoSourceOperationRecodeAudio2.Checked :=False;
  VideoSourceOperationMD5.Enabled:=False;
  VideoSourceOperationMD5.Checked :=False;
  VideoSourceOperationSetSubtitleFile.Enabled:=False;
  VideoSourceOperationSetSubtitleFile.Checked :=False;
  VideoSourceOperationSetSubtitleVO.Enabled:=False;
  VideoSourceOperationSetSubtitleVO.Checked :=False;
  cbbVideoSourceOperationTextTracks.Enabled:=False;
  cbbVideoSourceOperationTextTracks.Visible:= False;
  VideoSourceOperationExecute.Enabled:=False;

  UpdateFormatCombobox;
  ShowSceneChangeState;
end;

//------------------------------------------------------------------------------

// FEATURE (1.0.1): VSS fills the subtitle file with <video>.srt; when a
// file of that name is already there (forced subtitles, those of someone
// else...), the project loads it and saves into it, without a word before.
// Said under the box now. Not for the project's own file.
procedure TProjectForm.EditSubtitleFilenameChange(Sender: TObject);
var F : WideString;
begin
  F := Trim(EditSubtitleFilename.Text);
  if (F <> '') and not SameText(F, ProjectSubtitles) and WideFileExists(F) then
    lblSubtitleExists.Caption := 'This file exists: your subtitles will be saved into it. For a new file, type a new name.'
  else
    lblSubtitleExists.Caption := '';
end;

procedure TProjectForm.bttOkClick(Sender: TObject);
begin
  if not CheckData(False) then
    Exit;
  ModalResult := mrOk;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.UpdateColor;
begin
  if (GetWAVFilename <> '') then
    EditWAVFilename.Font.Color := clWindowText
  else
    EditWAVFilename.Font.Color := clInactiveCaption;

  if (GetPeakFilename <> '') then
    EditPeakFilename.Font.Color := clWindowText
  else
    EditPeakFilename.Font.Color := clInactiveCaption;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.WAVSelectMode(WavMode : TProjectWAVMode);
begin
  rbNoWaveform.Checked := (WavMode = pwmNoWaveform);

  rbExternal.Checked := (WavMode = pwmExternal);
  EditWAVFilename.Enabled := (WavMode = pwmExternal);
  bttBrowseWAVFile.Enabled := (WavMode = pwmExternal);

  rbPeakOnly.Checked := (WavMode = pwmPeakOnly);
  EditPeakFilename.Enabled := (WavMode = pwmPeakOnly);
  bttBrowsePeakFile.Enabled := (WavMode = pwmPeakOnly);
end;

//------------------------------------------------------------------------------

procedure TProjectForm.rbInternalWAVClick(Sender: TObject);
begin
  WAVSelectMode(TProjectWAVMode((Sender as TRadioButton).Tag));
end;

//------------------------------------------------------------------------------

procedure TProjectForm.bttBrowsePeakFileClick(Sender: TObject);
begin
  TntOpenDialogBrowseGenericFile.FileName := GetPeakFilename;
  TntOpenDialogBrowseGenericFile.Filter := 'Peak files (*.peak)|*.PEAK' + '|' +
    'All files (*.*)|*.*';
  SetOpenDialogPath(TntOpenDialogBrowseGenericFile);
  if TntOpenDialogBrowseGenericFile.Execute then
  begin
    EditPeakFilename.Text := TntOpenDialogBrowseGenericFile.FileName;
  end;
end;

//------------------------------------------------------------------------------

function TProjectForm.GetWAVMode : TProjectWAVMode;
begin
  if rbNoWaveform.Checked then
    Result := pwmNoWaveform
  else if rbExternal.Checked then
    Result := pwmExternal
  else
    Result := pwmPeakOnly
end;

//------------------------------------------------------------------------------

procedure TProjectForm.cbSubtitleFormatChange(Sender: TObject);
begin
  if Length(EditSubtitleFilename.Text) <= 0 then
    Exit;

  // Change subtitle format
  case cbSubtitleFormat.ItemIndex of
  0: EditSubtitleFilename.Text := WideChangeFileExt(EditSubtitleFilename.Text,'.srt');
  1: EditSubtitleFilename.Text := WideChangeFileExt(EditSubtitleFilename.Text,'.ssa');
  2: EditSubtitleFilename.Text := WideChangeFileExt(EditSubtitleFilename.Text,'.ass');
  end;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.UpdateFormatCombobox;
var Ext : WideString;
begin
  Ext := WideLowerCase(WideExtractFileExt(EditSubtitleFilename.Text));
  if (Ext = '.srt') then
    cbSubtitleFormat.ItemIndex := 0
  else if (Ext = '.ssa') then
    cbSubtitleFormat.ItemIndex := 1
  else if (Ext = '.ass') then
    cbSubtitleFormat.ItemIndex := 2;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.EditPeakFilenameEnter(Sender: TObject);
var TntEdit : TTntEdit;
begin
  if (Sender is TTntEdit) then
  begin
    TntEdit := (Sender as TTntEdit);
    if (TntEdit.Text = LEAVE_EMPTY) then
    begin
      TntEdit.Text := '';
      TntEdit.Font.Color := clWindowText;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.EditPeakFilenameExit(Sender: TObject);
var TntEdit : TTntEdit;
begin
  if (Sender is TTntEdit) then
  begin
    TntEdit := (Sender as TTntEdit);
    if (TntEdit.Text = '') then
    begin
      TntEdit.Text := LEAVE_EMPTY;
      TntEdit.Font.Color := clInactiveCaption;
    end;
  end;
end;

//------------------------------------------------------------------------------

function TProjectForm.GetPeakFilename : WideString;
begin
  if (EditPeakFilename.Text = LEAVE_EMPTY) then
    Result := ''
  else
    Result := EditPeakFilename.Text
end;

//------------------------------------------------------------------------------

function TProjectForm.GetWAVFilename : WideString;
begin
  if (EditWAVFilename.Text = LEAVE_EMPTY) then
    Result := ''
  else
    Result := EditWAVFilename.Text
end;

//------------------------------------------------------------------------------

procedure TProjectForm.EditUpdateColor(Sender: TObject);
begin
  UpdateColor;
end;

//------------------------------------------------------------------------------

procedure TProjectForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) then
  begin
    Close;
  end;
end;

procedure TProjectForm.VideoSourceOperation(Silent : Boolean);
var
    SourceFileOperationCancel : TSourceFileOperationCancel;
    Language, Title, CodecID, StreamID, StreamOrder : String;
    LangCode, HearingImpaired : String;
    LangPos : Integer;
    ExitCode: DWORD;
    NewVideoFileName, NewAudioWavFileName, ParameterF : String;
    MkvMergePath, MkvMergePathCommand: String;
    MkvExtractPath, MkvExtractPathCommand, NewSubtitleFile, TextStreamCount: String;
    MediaInfoHandle : Cardinal;
    FFMpegPath, FFMpegPathCommand : String;
    SubtitleParametersCommand : String;
    I, OrdinalSub, OrdinalFFMpeg: Integer;
    resultMd5Calculation, Md5Error : String;
    ExitForced, PeekFileGenerated : Boolean;
    Duration : String;
    DurationMs : LongWord;
    HH,MM,SS, SceneMethod : Integer;
begin

 VideoSourceOperationExecute.Enabled := False;

 ExitForced := False;

 MediaInfoHandle := 0;
 // not for the scene changes: ExtractPreciseSceneChange reads what it needs
 if (not VideoSourceOperationSceneChange.Checked) and (MediaInfoDLL_Load('MediaInfo.dll') = True) Then
  begin
    MediaInfoHandle := MediaInfo_New();
    OpenMediaInfo(MediaInfoHandle, EditVideoFilename.Text);
    Duration := MediaInfo_Get(MediaInfoHandle, Stream_Video, 0, 'Duration/String3', Info_Text, Info_Name);
    if (Duration = '') then
      Duration := MediaInfo_Get(MediaInfoHandle, Stream_Audio, 0, 'Duration/String3', Info_Text, Info_Name);
    HH := StrToInt(copy(Duration,1,2));
    MM := StrToInt(copy(Duration,4,2));
    SS := StrToInt(copy(Duration,7,2));
    DurationMs := (HH*3600+MM*60+SS)*1000;
  end;

 if VideoSourceOperationGeneratePeakFile.Checked then
 begin
  try
   VideoSourceOperationExecute.Enabled := False;
   FFMpegPath := uppercase(ExtractFileDir(ParamStr(0))+'\mkvtoolnix\ffmpeg.exe');
   NewAudioWavFileName := ChangeFileExt(EditVideoFilename.Text,'') + '.wav';

   FFMpegPathCommand := Format('-y -i "%s" -map 0:a:%s -map_metadata -1 -ac 1 -ar 8k "%s"',[EditVideoFilename.Text,IntToStr(StrToInt(copy(cbbVideoSourceOperationAudioTracks.Text,1,2))-1),NewAudioWavFileName]);
   if VideoSourceOperationAudioTracksOnlyCenter.checked then
   begin
    FFMpegPathCommand := Format('-y -i "%s" -map 0:a:%s -map_metadata -1 -af "pan=mono|c0=FC" -ac 1 -ar 8k "%s"',[EditVideoFilename.Text,IntToStr(StrToInt(copy(cbbVideoSourceOperationAudioTracks.Text,1,2))-1),NewAudioWavFileName]);
   end;

   Screen.Cursor:=crHourglass;

   SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
   SourceFileOperationCancel.FFMpegPath := FFMpegPath;
   SourceFileOperationCancel.FFMpegPathCommand := FFMpegPathCommand;
   SourceFileOperationCancel.DurationMs := DurationMs;
   SourceFileOperationCancel.OutputFile := NewAudioWavFileName;
   SourceFileOperationCancel.GeneratePeek := True;
   SourceFileOperationCancel.NetVideoFile := EditVideoFilename.Text;
   SourceFileOperationCancel.NetAudioTrack :=
     StrToInt(copy(cbbVideoSourceOperationAudioTracks.Text,1,2))-1;
   SourceFileOperationCancel.ShowModal;
   if SourceFileOperationCancel.ExitForced then
    ExitForced := True
   else PeekFileGenerated := SourceFileOperationCancel.PeekFileGenerated;
   SourceFileOperationCancel.Free;

   if not ExitForced And FileExists(NewAudioWavFileName) then
   begin
    if PeekFileGenerated then
    begin
      rbPeakOnly.checked := True;
      rbInternalWAVClick(rbPeakOnly);
      EditPeakFilename.Text := WideChangeFileExt(NewAudioWavFileName,'.peak');
      DeleteFile(NewAudioWavFileName);
    end
    else
    begin
     rbExternal.checked := True;
     rbInternalWAVClick(rbExternal);
     EditWAVFilename.Text := NewAudioWavFileName;
    end;
    ProjectForm.SelectedAudioTrackOnExtract := cbbVideoSourceOperationAudioTracks.ItemIndex+1;
    bttCreateNewProject.Enabled := True;
    if Silent = true then
    begin
      MessageBoxW(Handle, PWideChar(WideString('Operation complete. The peak file of the audio waveform has been created.')),
       PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
    end;
   end
   else if ExitForced And FileExists(NewAudioWavFileName) then
   begin
    MessageBoxW(Handle, PWideChar(WideString('Operation aborted.')),
     PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
    DeleteFile(NewAudioWavFileName);
   end;

   Screen.Cursor:=crDefault;

  except
  end;
 end;

 if VideoSourceOperationRemux.Checked then
  begin

    try
      VideoSourceOperationExecute.Enabled := False;

      MkvMergePath := ExtractFileDir(ParamStr(0))+'\mkvtoolnix\mkvmerge.exe';

      NewVideoFileName := ChangeFileExt(EditVideoFilename.Text,'') + '_re-muxed.mkv';

      MkvMergePathCommand := Format('-o "%s" "%s"',[NewVideoFileName,EditVideoFilename.Text]);

      SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
      SourceFileOperationCancel.MkvMergePath := MkvMergePath;
      SourceFileOperationCancel.MkvMergePathCommand := MkvMergePathCommand;
      SourceFileOperationCancel.ShowModal;
      if SourceFileOperationCancel.ExitForced then
       ExitForced := True;
      SourceFileOperationCancel.Free;

      Screen.Cursor:=crDefault;

      if not ExitForced And FileExists(NewVideoFileName) then
       begin
        EditVideoFilename.Text := NewVideoFileName;
        bttCreateNewProject.Enabled := True;
        EditVideoFilename.SetFocus;
        MessageBoxW(Handle, PWideChar(WideString('Operation complete. A new video source file has been created by remuxing the original one.')),
         PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
       end
      else if ExitForced And FileExists(NewVideoFileName) then
       begin
         MessageBoxW(Handle, PWideChar(WideString('Operation aborted.')),
          PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
         DeleteFile(NewVideoFileName);
       end;

    except
     Screen.Cursor:=crDefault;
    end;

  end;

 if VideoSourceOperationRecodeAudio1.Checked Or VideoSourceOperationRecodeAudio2.Checked then
  begin

    try
      VideoSourceOperationExecute.Enabled := False;
      FFMpegPath := uppercase(ExtractFileDir(ParamStr(0))+'\mkvtoolnix\ffmpeg.exe');

      ParameterF := '';
      if lowercase(ExtractFileExt(EditVideoFilename.Text)) = '.mkv' then
        NewVideoFileName := ChangeFileExt(EditVideoFilename.Text,'') + '_re-encoded.mkv';
      if lowercase(ExtractFileExt(EditVideoFilename.Text)) = '.mp4' then
        NewVideoFileName := ChangeFileExt(EditVideoFilename.Text,'') + '_re-encoded.mkv';

      if lowercase(ExtractFileExt(EditVideoFilename.Text)) = '.ts' then
       begin
        NewVideoFileName := ChangeFileExt(EditVideoFilename.Text,'') + '_re-encoded.mkv';
       end;
      if lowercase(ExtractFileExt(EditVideoFilename.Text)) = '.m2ts' then
       begin
        NewVideoFileName := ChangeFileExt(EditVideoFilename.Text,'') + '_re-encoded.mkv';
       end;
      if lowercase(ExtractFileExt(EditVideoFilename.Text)) = '.avi' then
       begin
        ParameterF := '-f avi';
        NewVideoFileName := ChangeFileExt(EditVideoFilename.Text,'') + '_re-encoded.mkv';
       end;

      if VideoSourceOperationRecodeAudio1.Checked then
        begin
          FFMpegPathCommand := Format('-y -stats -i "%s" %s -c:v copy -c:a pcm_alaw -ac 1 -c:s copy "%s"',[EditVideoFilename.Text,ParameterF,NewVideoFileName]);
        end;
      if VideoSourceOperationRecodeAudio2.Checked then
        begin
          FFMpegPathCommand := Format('-y -stats -i "%s" %s -c:v copy -c:a pcm_s16le -ac 2 -c:s copy "%s"',[EditVideoFilename.Text,ParameterF,NewVideoFileName]);
        end;

      Screen.Cursor:=crHourglass;

      SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
      SourceFileOperationCancel.FFMpegPath := FFMpegPath;
      SourceFileOperationCancel.FFMpegPathCommand := FFMpegPathCommand;
      SourceFileOperationCancel.DurationMs := DurationMs;
      SourceFileOperationCancel.ShowModal;
      if SourceFileOperationCancel.ExitForced then
       ExitForced := True;
      SourceFileOperationCancel.Free; 

      Screen.Cursor:=crDefault;

      if not ExitForced And FileExists(NewVideoFileName) then
       begin
        EditVideoFilename.Text := NewVideoFileName;
        bttCreateNewProject.Enabled := True;
        MessageBoxW(Handle, PWideChar(WideString('Operation complete. A new video source file has been created by encoding the original one.')),
         PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
       end
      else if ExitForced And FileExists(NewVideoFileName) then
       begin
         MessageBoxW(Handle, PWideChar(WideString('Operation aborted.')),
          PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
         DeleteFile(NewVideoFileName);
       end;
    except
      Screen.Cursor:=crDefault;
    end;
  end;

 if VideoSourceOperationMD5.Checked then
  begin
    try
      VideoSourceOperationExecute.Enabled := False;

      if not VideoMD5(EditVideoFilename.Text, resultMd5Calculation, Md5Error) then
      begin
        if Md5Error <> '' then
          MessageBoxW(Handle, PWideChar(WideString('The MD5 checksum could not be calculated: ' + Md5Error)),
            PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
      end
      else
      if MessageDlg('The MD5 checksum for the selected video source file is ' + resultMd5Calculation + chr(13) +
        'Select Yes to copy it to the clipboard', mtConfirmation,[mbYes,mbNo],0) = mrYes then
       begin
        Clipboard.AsText := resultMd5Calculation;
       end;
    except
      Screen.Cursor:=crDefault;
    end;

  end;

 if VideoSourceOperationSetSubtitleFile.Checked Or VideoSourceOperationSetSubtitleVO.Checked then
  begin

    try
      VideoSourceOperationExecute.Enabled := False;

      Screen.Cursor:=crHourglass;

      FFMpegPath := uppercase(ExtractFileDir(ParamStr(0))+'\mkvtoolnix\ffmpeg.exe');

      MediaInfoHandle := 0;
      if (MediaInfoDLL_Load('MediaInfo.dll') = True) Then
       begin
         MediaInfoHandle := MediaInfo_New();
         OpenMediaInfo(MediaInfoHandle, EditVideoFilename.Text);
         TextStreamCount := MediaInfo_Get(MediaInfoHandle, Stream_Text, 0, 'StreamCount', Info_Text, Info_Name);
         if (TextStreamCount <> '') And (StrToInt(TextStreamCount) > 0) Then
          begin
            SubtitleParametersCommand := '';
            For I := 0 to StrToInt(TextStreamCount)-1 do
             begin
              OrdinalSub := I + 1;
              OrdinalFFMpeg := I;

              if RightPad(IntToStr(OrdinalFFMpeg),'0',2) <> Copy(cbbVideoSourceOperationTextTracks.Text,1,2) Then
                Continue;

              StreamOrder := MediaInfo_Get(MediaInfoHandle, Stream_Text, OrdinalFFMpeg, 'StreamOrder', Info_Text, Info_Name);
              StreamID := MediaInfo_Get(MediaInfoHandle, Stream_Text, OrdinalFFMpeg, 'ID', Info_Text, Info_Name);
              CodecID := MediaInfo_Get(MediaInfoHandle, Stream_Text, OrdinalFFMpeg, 'CodecID', Info_Text, Info_Name);
              Language := MediaInfo_Get(MediaInfoHandle, Stream_Text, OrdinalFFMpeg, 'Language/String', Info_Text, Info_Name);
              Title := MediaInfo_Get(MediaInfoHandle, Stream_Text, OrdinalFFMpeg, 'Title', Info_Text, Info_Name);

              if I > 0 then SubtitleParametersCommand := SubtitleParametersCommand + ' ';
              SubtitleParametersCommand := SubtitleParametersCommand + StreamOrder + ':"' +
                ChangeFileExt(EditVideoFilename.Text,'') + '-subtitle' + RightPad(IntToStr(OrdinalSub),'0',2);

              // FIX: the extracted file was named after the track's title or
              // language, e.g. "<video>-subtitle__Original | English
              // (United States).srt" - but "|" (like \ / : * ? " < >) isn't
              // allowed in Windows file names, so ffmpeg couldn't create the
              // file and nothing was extracted, silently. Now it's the video's
              // name + the track's language (+ ".sdh"), e.g. "<video>.en.srt",
              // "<video>.en.sdh.srt" - and never the bare "<video>.srt", the
              // name of the translation itself, which ffmpeg (-y) would
              // overwrite: with no language declared it's "<video>.sub.srt".
              NewSubtitleFile := ChangeFileExt(EditVideoFilename.Text,'');

              // The track's language code as the file declares it ("en" from
              // "en-US") - letters only, so it can't break the file name.
              LangCode := LowerCase(MediaInfo_Get(MediaInfoHandle, Stream_Text,
                OrdinalFFMpeg, 'Language', Info_Text, Info_Name));
              LangPos := Pos('-', LangCode);
              if LangPos > 0 then
                LangCode := Copy(LangCode, 1, LangPos - 1);
              for LangPos := Length(LangCode) downto 1 do
                if not CharInSet(LangCode[LangPos], ['a'..'z']) then
                  Delete(LangCode, LangPos, 1);
              if LangCode <> '' then
                NewSubtitleFile := NewSubtitleFile + '.' + LangCode
              else
                NewSubtitleFile := NewSubtitleFile + '.sub';

              // + ".sdh" for subtitles for the deaf and hard of hearing, when
              // declared: the Matroska "hearing impaired" flag, or "SDH" in
              // the track's title. E.g. "<video>.en.sdh.srt".
              HearingImpaired := MediaInfo_Get(MediaInfoHandle, Stream_Text,
                OrdinalFFMpeg, 'HearingImpaired', Info_Text, Info_Name);
              if SameText(HearingImpaired, 'Yes') or
                 (Pos('SDH', UpperCase(Title)) > 0) then
                NewSubtitleFile := NewSubtitleFile + '.sdh';

              if Title <> '' then
                SubtitleParametersCommand := SubtitleParametersCommand + '_' + Title
              else
                if Language <> '' then
                  SubtitleParametersCommand := SubtitleParametersCommand + '_' + Language;
              if CodecID = 'S_TEXT/ASS' then
                begin
                  SubtitleParametersCommand := SubtitleParametersCommand + '.ass';
                  NewSubtitleFile := NewSubtitleFile + '.ass';
                end;
              if CodecID = 'S_TEXT/UTF8' then
                begin
                  SubtitleParametersCommand := SubtitleParametersCommand + '.srt';
                  NewSubtitleFile := NewSubtitleFile + '.srt';
                end;

              SubtitleParametersCommand := SubtitleParametersCommand + '"';

              break;

             end;

            FFMpegPathCommand := Format('-y -stats -i "%s" -map 0:s:%s "%s"',[EditVideoFilename.Text,IntToStr(OrdinalFFMpeg),NewSubtitleFile]);

            Screen.Cursor:=crHourglass;

            SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
            SourceFileOperationCancel.FFMpegPath := FFMpegPath;
            SourceFileOperationCancel.FFMpegPathCommand := FFMpegPathCommand;
            SourceFileOperationCancel.DurationMs := DurationMs;
            SourceFileOperationCancel.ShowModal;
            if SourceFileOperationCancel.ExitForced then
             ExitForced := True;
            SourceFileOperationCancel.Free;

            Screen.Cursor:=crDefault;

            if not ExitForced And FileExists(NewSubtitleFile) then
              begin
                if VideoSourceOperationSetSubtitleFile.Checked Then
                  EditSubtitleFilename.Text := NewSubtitleFile;
                if VideoSourceOperationSetSubtitleVO.Checked Then
                  EditSubtitleVO.Text := NewSubtitleFile;
                // FIX: only for the subtitle file of the project. A track taken as
                // the VO also changed the format shown: ASS beside a .srt file.
                if VideoSourceOperationSetSubtitleFile.Checked then
                  UpdateFormatCombobox;
                bttCreateNewProject.Enabled := True;
                if VideoSourceOperationSetSubtitleFile.Checked Then
                  MessageBoxW(Handle, PWideChar(WideString('Operation complete. A subtitle has been extracted from the video source file.')),
                    PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
                if VideoSourceOperationSetSubtitleVO.Checked Then
                  MessageBoxW(Handle, PWideChar(WideString('Operation complete. A subtitle VO/Other has been extracted from the video source file.')),
                    PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
              end
            else if ExitForced And FileExists(NewSubtitleFile) then
             begin
               MessageBoxW(Handle, PWideChar(WideString('Operation aborted.')),
               PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
               DeleteFile(NewSubtitleFile);
             end
            // FIX: a failed extraction used to end silently, with nothing
            // done and no message.
            else if not ExitForced then
             begin
               MessageBoxW(Handle, PWideChar(WideString('The subtitle could not be extracted from the video source file.')),
               PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
             end;

          end;
         MediaInfo_Close(MediaInfoHandle);
       end;
    except
      Screen.Cursor:=crHourglass;
    end;
  end;

  if VideoSourceOperationSceneChange.Checked then
  begin
    VideoSourceOperationExecute.Enabled := False;
    // FEATURE: moved to its own routine - see ExtractPreciseSceneChange.
    // Fork: the method (scenecut or ffmpeg) is asked; Cancel: no extraction.
    SceneMethod := MainForm.AskSceneChangeMethodForVideo(EditVideoFilename.Text);
    if SceneMethod >= 0 then
      ExtractPreciseSceneChange(EditVideoFilename.Text, Handle, SceneMethod);
  end;

 // FIX (1.0.0): after another operation (scene changes, subtitle track...)
 // "None" was left chosen: "Create new project" then opened the old "Extract
 // WAV" window instead of making the peak file itself, as it does otherwise.
 if VideoSourceOperationGeneratePeakFile.Enabled and
   not VideoSourceOperationGeneratePeakFile.Checked and
   (cbbVideoSourceOperationAudioTracks.Items.Count > 0) and
   rbPeakOnly.Checked and not WideFileExists(EditPeakFilename.Text) then
 begin
   VideoSourceOperationGeneratePeakFile.Checked := True;
   VideoSourceOperationGeneratePeakFileClick(Nil);
 end
 else
 begin
   VideoSourceOperationNone.Checked := True;
   VideoSourceOperationNoneClick(Nil);
 end;
 ShowSceneChangeState;
end;

// FEATURE: precise (ffmpeg "scene" filter) scene change extraction, moved
// out of VideoSourceOperation into its own routine so it can be used both
// when creating a new project (as before) and for an already existing
// project, from the main window (TMainForm.ActionExtractPreciseSceneChange).
// Writes <video>.scenechange next to the video. ParentWnd is the window the
// messages belong to. True when the .scenechange file was written.
function TProjectForm.ExtractPreciseSceneChange(const VideoFilename : WideString; ParentWnd : HWND; Method : Integer) : Boolean;
var
    SourceFileOperationCancel : TSourceFileOperationCancel;
    TempSCFileName, FinalSCFileName, TempFileLine : String;
    SCTempFolder, TempSCFilePath, SCSavedCurrentDir : String;
    FFMpegPath, FFMpegPathCommand : String;
    ExitForced, Cancelled : Boolean;
    Info : TVideoInfo;
    DurationMs : LongWord;
    SC_temp : TextFile;
    SC_final : TStringList;
    SC_time : TDateTime;
    SC_current, SC_prev, score_current, score_prev : Extended;
    HaveSCCandidate : Boolean;
    SC_FS : TFormatSettings;
    ep : Integer;
    FrameCorrection : Extended;
begin
  Result := False;
  ExitForced := False;

  // Fork: scene change detection to the frame (scenecut, built in) when
  // chosen in the Preferences, or in the message that asked (Method).
  if Method < 0 then
    Method := MainForm.ConfigObject.SceneDetectMethod;
  if (Method = 1) then
  begin
    Result := RunSceneCut(VideoFilename, ParentWnd);
    Exit;
  end;

  // Duration (for the progress dialog) and video stream: read without
  // freezing VSS when the video is slow to answer (see VideoWaitUnit).
  if not ReadVideoInfo(VideoFilename, False, Info, Cancelled) then
    Exit;
  DurationMs := Info.DurationMs;

  try
    FFMpegPath := uppercase(ExtractFileDir(ParamStr(0)) + '\mkvtoolnix\ffmpeg.exe');
    // FIX: ffmpeg used to write its temp file under the VIDEO's own name,
    // passed INSIDE the -vf filtergraph (metadata=print:file=...). Windows
    // strips the double quotes before ffmpeg sees them, so characters with
    // a special meaning in a filtergraph broke it: [ ] (very common in
    // anime release names) and , made ffmpeg fail at once ("Error parsing
    // filterchain"), and an apostrophe silently changed the written name,
    // so no .scenechange file was ever produced. ffmpeg now always writes
    // to a fixed, plain temp name; the final .scenechange file still gets
    // the video's name, written by our own code below (no ffmpeg parsing).
    TempSCFileName := 'vss_scenechange.temp';
    // FIX: the temp file now lives in the Windows Temp folder, not in the
    // current folder - which may be the VSS install folder, read-only
    // under Program Files. ffmpeg still gets only the plain name (a full
    // path's ":" and "\" have a special meaning inside the filtergraph);
    // the current folder is switched to Temp just while ffmpeg runs, see
    // below. Our own code uses the full path (TempSCFilePath).
    SCTempFolder := GetTemporaryFolder;
    if SCTempFolder <> '' then
      SCTempFolder := IncludeTrailingPathDelimiter(SCTempFolder);
    TempSCFilePath := SCTempFolder + TempSCFileName;
    // FIX: full path, next to the video - where LoadVideoSceneChange (main.pas)
    // looks for it. ExtractFileName used to drop the folder, so the file
    // was written to whatever the current folder happened to be (e.g. the
    // VSS install folder), and the project never found it.
    FinalSCFileName := ChangeFileExt(VideoFilename, '.scenechange');
    // A leftover temp file (e.g. from an aborted run, possibly of another
    // video) must never be mistaken for this run's output.
    if FileExists(TempSCFilePath) then
      DeleteFile(TempSCFilePath);
    // Fork: threshold from the Preferences (VSS 2: 0.1).
    FFMpegPathCommand := Format('-i "%s" -vf select=''gt(scene,%s)'',metadata=print:file="%s" -an -f null -',
                                [VideoFilename,
                                 FormatFloat('0.00', MainForm.ConfigObject.SceneFfmpegThreshold, TFormatSettings.Invariant),
                                 TempSCFileName]);

    begin
      // xvid encoded videos get pts_time shifted by 1 frame
      // probably video stream xvid start at frame 1, x264 start at frame 0 ???
      // so a correction of pts_time is necessary if xvid is found
      FrameCorrection := 0;
      if SameText(Info.CodecHint, 'xvid') and (Info.FrameRate > 0) then
        FrameCorrection := 1 / Info.FrameRate;

      if Info.VideoStreams > 0 then
      begin
        Screen.Cursor := crHourglass;
        SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
        SourceFileOperationCancel.FFMpegPath := FFMpegPath;
        SourceFileOperationCancel.FFMpegPathCommand := FFMpegPathCommand;
        SourceFileOperationCancel.DurationMs := DurationMs;
        SourceFileOperationCancel.NetVideoFile := VideoFilename;
        SourceFileOperationCancel.NetAudioTrack := NET_WHOLE_VIDEO;
        // ffmpeg inherits our current folder and writes the plain-named
        // temp file there - so make it the Temp folder while it runs.
        SCSavedCurrentDir := GetCurrentDir;
        if SCTempFolder <> '' then
          SetCurrentDir(SCTempFolder);
        try
          SourceFileOperationCancel.ShowModal;
        finally
          SetCurrentDir(SCSavedCurrentDir);
        end;

        if SourceFileOperationCancel.ExitForced then
          ExitForced := True;

        SourceFileOperationCancel.Free;
      end
      else
      begin
        ExitForced := True;
        MessageBoxW(ParentWnd,
          PWideChar(WideString('No video stream found in this file. Scene-change can''t be generated.')),
          PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
      end;
    end;

    if not ExitForced and FileExists(TempSCFilePath) then
    begin
      // FIX (1.0.0): the .scenechange file was deleted, then written again.
      // On a shared folder, when another program or the device that shares
      // it still had the file open, it stayed half deleted: it could not be
      // written nor read any more, and nothing said so (the error was
      // ignored, no message, no scene change). Now the lines are made in
      // memory and the file is written over (SaveLinesToFile, as the
      // scenecut method does); an error is shown.
      AssignFile(SC_temp, TempSCFilePath);
      SC_final := TStringList.Create;
      try
      SC_final.LineBreak := #13#10;
      SC_final.WriteBOM := False;
      Reset(SC_temp);
      SC_final.Add('SceneChangeFormatVersion=1');

      SC_FS.DecimalSeparator := '.';
      score_prev := -1;
      SC_prev := -1;
      HaveSCCandidate := False;
      while not Eof(SC_temp) do
      begin
        ReadLn(SC_temp, TempFileLine);
        ep := AnsiPos('pts_time:', TempFileLine);
        if ep > 0 then
        begin
          TempFileLine := Trim(Copy(TempFileLine, ep + 9, Length(TempFileLine)));
          SC_current := StrToFloat(TempFileLine, SC_FS) - FrameCorrection ;

          ReadLn(SC_temp, TempFileLine);
          ep := AnsiPos('scene_score=', TempFileLine);
          if ep > 0 then
          begin
            TempFileLine := Trim(Copy(TempFileLine, ep + 12, Length(TempFileLine)));
            score_current := StrToFloat(TempFileLine, SC_FS);
            // The xvid frame correction can push the very first one
            // slightly below zero.
            if SC_current < 0 then
              SC_current := 0;

            //a bit of cleaning of very close scenechange
            //based on the scene_score value to determine
            //which one to keep
            // FIX: this used to write the PREVIOUS scene change on every
            // step instead of keeping the best "candidate" of a group of
            // close ones, which (1) wrote the same time twice when the
            // second of two close changes was the weaker one - the
            // duplicates found in the .scenechange files, (2) dropped the
            // second one when it was the STRONGER one, contrary to the
            // comment above, (3) never wrote the last scene change of the
            // video, and (4) wrote the initial -1 placeholder as a bogus
            // first entry. Now: a change closer than 0.1 s to the current
            // candidate replaces it only if its score is higher; a
            // farther one writes the candidate and becomes the new one;
            // the last candidate is written after the loop.
            if HaveSCCandidate and ((SC_current - 0.1) < SC_prev) then
            begin
              if score_current > score_prev then
              begin
                SC_prev := SC_current;
                score_prev := score_current;
              end;
              Continue;
            end;
            if HaveSCCandidate then
            begin
              SC_time := SC_prev / SecsPerDay;
              SC_final.Add(formatdatetime('hh:nn:ss.zzz', SC_time));
            end;
            SC_prev := SC_current;
            score_prev := score_current;
            HaveSCCandidate := True;
          end;
        end;
      end;
      // Last candidate (see the FIX above)
      if HaveSCCandidate then
      begin
        SC_time := SC_prev / SecsPerDay;
        SC_final.Add(formatdatetime('hh:nn:ss.zzz', SC_time));
      end;

      CloseFile(SC_temp);

      if FileExists(TempSCFilePath) then
        DeleteFile(TempSCFilePath);

      try
        SaveLinesToFile(SC_final, FinalSCFileName, TEncoding.ASCII);
        Result := True;
      except
        on E : Exception do
          MessageBoxW(ParentWnd, PWideChar(WideString('The scene-change file could not be written:' +
            #13#10 + E.Message)), PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
      end;
      finally
        SC_final.Free;
      end;
      if Result then
        MessageBoxW(ParentWnd,
          PWideChar(WideString('Operation complete. A scene-change file has been generated.')),
          PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
    end;
    Screen.Cursor := crDefault;
  except
  end;
end;

// Fork: duration (ms) and frame rate of the video, from MediaInfo (0 when
// unknown). Only used for the progress and as a fallback.
procedure GetVideoDurationAndRate(const VideoFilename : WideString; out DurationMs : Integer;
  out FrameRate : Double);
var Info : TVideoInfo;
    Cancelled : Boolean;
begin
  ReadVideoInfo(VideoFilename, False, Info, Cancelled);
  DurationMs := Info.DurationMs;
  FrameRate := Info.FrameRate;
end;

// Fork: scene changes of the whole video to the frame (flashes rejected),
// built in: SceneCutUnit, with VSS's own ffmpeg, nothing to install. Writes <video>.scenechange.
function TProjectForm.RunSceneCut(const VideoFilename : WideString; ParentWnd : HWND) : Boolean;
var
  FinalSCFileName, FFMpegPath, ErrorText : String;
  Cuts : TSceneCutArray;
  Cancelled : Boolean;
  Info : TVideoInfo;
begin
  Result := False;
  FinalSCFileName := ChangeFileExt(VideoFilename, '.scenechange');
  FFMpegPath := ExtractFileDir(ParamStr(0)) + '\mkvtoolnix\ffmpeg.exe';
  if not ReadVideoInfo(VideoFilename, False, Info, Cancelled) then
    Exit;
  if not DetectSceneCutsWithProgress(ParentWnd, FFMpegPath, VideoFilename, 0, 0, Info.DurationMs,
    Info.FrameRate, 'Scene change detection', Cuts, ErrorText, Cancelled) then
  begin
    if not Cancelled then
      MessageBoxW(ParentWnd, PWideChar(WideString('Scene change detection failed.' + #13#10 + ErrorText)),
        PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
    Exit;
  end;
  if not WriteSceneChangeFile(FinalSCFileName, Cuts) then
  begin
    MessageBoxW(ParentWnd, PWideChar(WideString('Could not write ' + FinalSCFileName)),
      PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
    Exit;
  end;
  Result := True;
  MessageBoxW(ParentWnd,
    PWideChar(WideString(Format('Operation complete. A scene-change file has been generated ' +
      '(%d scene changes, to the frame).', [Length(Cuts)]))),
    PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
end;

// FEATURE: "Find scene change in selection" (main window, waveform
// right-click). Finds the single most likely scene change between StartMs
// and StopMs: ffmpeg decodes only that range (-ss/-t) and prints the scene
// score of EVERY frame - no threshold, unlike ExtractPreciseSceneChange's
// gt(scene,0.1) - and the frame with the highest score wins. This catches
// "weak" changes the full extraction misses (end credits cards on black,
// fades, very dark scenes), as long as the user selects a small range
// around the spot. Same safe temp-file handling as ExtractPreciseSceneChange
// (plain name inside the filtergraph, Windows Temp folder as the current
// folder while ffmpeg runs). The first frame of the range has nothing to
// be compared with, so it's ignored. FoundMs is in video time.
function TProjectForm.FindSceneChangeInRange(const VideoFilename : WideString;
  StartMs, StopMs : Integer; ParentWnd : HWND; out FoundMs : Integer) : Boolean;
var
    SourceFileOperationCancel : TSourceFileOperationCancel;
    TempFileName, TempFolder, TempFilePath, SavedCurrentDir, Line : String;
    FFMpegPath, FFMpegPathCommand : String;
    InvFS : TFormatSettings;
    TempFile : TextFile;
    ep, FrameIndex, SeekStartMs : Integer;
    PtsTime, AbsTimeMs, Score, BestTimeMs, BestScore : Extended;
    ExitForced : Boolean;
    SCCuts : TSceneCutArray;
    SCError : String;
    SCCancelled : Boolean;
begin
  Result := False;
  FoundMs := -1;
  if StopMs <= StartMs then
    Exit;
  // FIX: start decoding about 1 s before the selection. The first frame
  // ffmpeg compares has no real predecessor, so its scene score is
  // artificially high - with a grainy source that frame used to win. Now
  // that frame (and the rest of the pre-roll) falls before StartMs and is
  // ignored, and the first frame of the selection gets a real comparison
  // with the frame before it, so a cut right at the start is still found.
  SeekStartMs := StartMs - 1000;
  if SeekStartMs < 0 then
    SeekStartMs := 0;
  InvFS := TFormatSettings.Invariant;
  FFMpegPath := uppercase(ExtractFileDir(ParamStr(0)) + '\mkvtoolnix\ffmpeg.exe');

  // Fork: with scenecut chosen in the Preferences, the strongest cut that
  // scenecut finds in the selection (to the frame, flashes rejected);
  // 0.5 s more is decoded after the selection, for scenecut's look-ahead.
  // If scenecut finds none, the VSS 2 way below (best ffmpeg score, with
  // the minimum score) still catches the weak changes (fades, cards on black).
  if MainForm.ConfigObject.SceneDetectMethod = 1 then
  begin
    Screen.Cursor := crHourglass;
    try
      if DetectSceneCuts(FFMpegPath, VideoFilename, SeekStartMs, StopMs + 500 - SeekStartMs, 0,
        function(Seconds : Double) : Boolean
        begin
          Application.ProcessMessages;
          Result := True;
        end, SCCuts, SCError, SCCancelled) then
      begin
        BestScore := -1;
        for FrameIndex := 0 to High(SCCuts) do
          if (SCCuts[FrameIndex].TimeMs >= StartMs) and (SCCuts[FrameIndex].TimeMs <= StopMs) and
             (SCCuts[FrameIndex].Score > BestScore) then
          begin
            BestScore := SCCuts[FrameIndex].Score;
            FoundMs := SCCuts[FrameIndex].TimeMs;
          end;
        if BestScore > 0 then
        begin
          Result := True;
          Exit;
        end;
        FoundMs := -1;
      end;
    finally
      Screen.Cursor := crDefault;
    end;
  end;

  TempFileName := 'vss_findscenechange.temp';
  TempFolder := GetTemporaryFolder;
  if TempFolder <> '' then
    TempFolder := IncludeTrailingPathDelimiter(TempFolder);
  TempFilePath := TempFolder + TempFileName;
  if FileExists(TempFilePath) then
    DeleteFile(TempFilePath);

  // FIX: no xvid frame correction here (unlike ExtractPreciseSceneChange,
  // which reads the whole file from 0). With -ss before -i ffmpeg resets
  // the timestamps to 0 at the seek point, so pts_time is already exact -
  // subtracting the correction made every result one frame early.

  // -ss/-t before -i: frame-accurate seek, only the range is decoded;
  // pts_time then counts from SeekStartMs.
  FFMpegPathCommand := Format('-ss %s -t %s -i "%s" -vf select=''gte(scene,0)'',metadata=print:file="%s" -an -f null -',
    [Format('%.3f', [SeekStartMs / 1000], InvFS), Format('%.3f', [(StopMs - SeekStartMs) / 1000], InvFS),
     VideoFilename, TempFileName]);

  ExitForced := False;
  try
    Screen.Cursor := crHourglass;
    SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
    try
      SourceFileOperationCancel.FFMpegPath := FFMpegPath;
      SourceFileOperationCancel.FFMpegPathCommand := FFMpegPathCommand;
      SourceFileOperationCancel.DurationMs := StopMs - SeekStartMs;
      SavedCurrentDir := GetCurrentDir;
      if TempFolder <> '' then
        SetCurrentDir(TempFolder);
      try
        SourceFileOperationCancel.ShowModal;
      finally
        SetCurrentDir(SavedCurrentDir);
      end;
      ExitForced := SourceFileOperationCancel.ExitForced;
    finally
      SourceFileOperationCancel.Free;
      Screen.Cursor := crDefault;
    end;

    if (not ExitForced) and FileExists(TempFilePath) then
    begin
      BestScore := -1;
      BestTimeMs := 0;
      FrameIndex := 0;
      AssignFile(TempFile, TempFilePath);
      Reset(TempFile);
      try
        while not Eof(TempFile) do
        begin
          ReadLn(TempFile, Line);
          ep := Pos('pts_time:', Line);
          if ep > 0 then
          begin
            PtsTime := StrToFloatDef(Trim(Copy(Line, ep + 9, Length(Line))), -1, InvFS);
            if Eof(TempFile) then
              Break;
            ReadLn(TempFile, Line);
            ep := Pos('scene_score=', Line);
            if (ep > 0) and (PtsTime >= 0) then
            begin
              Score := StrToFloatDef(Trim(Copy(Line, ep + 12, Length(Line))), -1, InvFS);
              AbsTimeMs := SeekStartMs + PtsTime * 1000;
              // first decoded frame: nothing to compare with; pre-roll
              // frames (before the selection) only serve as predecessors.
              // 0.5 ms tolerance for the 3-decimal rounding of -ss/pts_time.
              if (FrameIndex > 0) and (AbsTimeMs >= StartMs - 0.5) and
                 (Score > BestScore) then
              begin
                BestScore := Score;
                BestTimeMs := AbsTimeMs;
              end;
              Inc(FrameIndex);
            end;
          end;
        end;
      finally
        CloseFile(TempFile);
      end;
      // Fork: minimum score from the Preferences (0 = always the best).
      if (BestScore > 0) and (BestScore >= MainForm.ConfigObject.SceneFindMinScore) then
      begin
        FoundMs := Round(BestTimeMs);
        if FoundMs < StartMs then
          FoundMs := StartMs;
        Result := (FoundMs >= StartMs) and (FoundMs <= StopMs);
      end;
    end;
  except
    Result := False;
  end;
  if FileExists(TempFilePath) then
    DeleteFile(TempFilePath);
end;

procedure TProjectForm.VideoSourceOperationRemuxClick(Sender: TObject);
begin
 VideoSourceOperationExecute.Enabled := True;
 cbbVideoSourceOperationAudioTracks.Visible:= False;
 if VideoSourceOperationGeneratePeakFile.Checked Then
 begin
   cbbVideoSourceOperationAudioTracks.Visible:= True;
 end;
 cbbVideoSourceOperationTextTracks.Visible:= False;
 if VideoSourceOperationSetSubtitleFile.Checked Or VideoSourceOperationSetSubtitleVO.Checked Then
  begin
    cbbVideoSourceOperationTextTracks.Visible:= True;
  end;
end;

procedure TProjectForm.VideoSourceOperationRecodeAudio1Click(
  Sender: TObject);
begin
 VideoSourceOperationExecute.Enabled := True;
 cbbVideoSourceOperationAudioTracks.Visible:= False;
 if VideoSourceOperationGeneratePeakFile.Checked Then
 begin
   cbbVideoSourceOperationAudioTracks.Visible:= True;
 end;
 cbbVideoSourceOperationTextTracks.Visible:= False;
 if VideoSourceOperationSetSubtitleFile.Checked Or VideoSourceOperationSetSubtitleVO.Checked Then
  begin
   cbbVideoSourceOperationTextTracks.Visible:= True;
  end;
end;

procedure TProjectForm.VideoSourceOperationRecodeAudio2Click(
  Sender: TObject);
begin
 VideoSourceOperationExecute.Enabled := True;
 cbbVideoSourceOperationAudioTracks.Visible:= False;
 if VideoSourceOperationGeneratePeakFile.Checked Then
 begin
   cbbVideoSourceOperationAudioTracks.Visible:= True;
 end;
 cbbVideoSourceOperationTextTracks.Visible:= False;
 if VideoSourceOperationSetSubtitleFile.Checked Or VideoSourceOperationSetSubtitleVO.Checked Then
  begin
    cbbVideoSourceOperationTextTracks.Visible:= True;
  end;
end;

procedure TProjectForm.VideoSourceOperationMD5Click(Sender: TObject);
begin
 VideoSourceOperationExecute.Enabled := True;
 cbbVideoSourceOperationAudioTracks.Visible:= False;
 if VideoSourceOperationGeneratePeakFile.Checked Then
 begin
   cbbVideoSourceOperationAudioTracks.Visible:= True;
 end;
 cbbVideoSourceOperationTextTracks.Visible:= False;
 if VideoSourceOperationSetSubtitleFile.Checked Or VideoSourceOperationSetSubtitleVO.Checked Then
  begin
    cbbVideoSourceOperationTextTracks.Visible:= True;
  end;
end;

procedure TProjectForm.VideoSourceOperationSetSubtitleFileClick(
  Sender: TObject);
begin
 VideoSourceOperationExecute.Enabled := True;
 cbbVideoSourceOperationAudioTracks.Visible:= False;
 if VideoSourceOperationGeneratePeakFile.Checked Then
 begin
   cbbVideoSourceOperationAudioTracks.Visible:= True;
 end;
 cbbVideoSourceOperationTextTracks.Visible:= False;
 if VideoSourceOperationSetSubtitleFile.Checked Or VideoSourceOperationSetSubtitleVO.Checked Then
  begin
    cbbVideoSourceOperationTextTracks.Visible:= True;
  end;
end;

procedure TProjectForm.VideoSourceOperationSetSubtitleVOClick(
  Sender: TObject);
begin
 VideoSourceOperationExecute.Enabled := True;
 cbbVideoSourceOperationAudioTracks.Visible:= False;
 if VideoSourceOperationGeneratePeakFile.Checked Then
 begin
   cbbVideoSourceOperationAudioTracks.Visible:= True;
 end;
 cbbVideoSourceOperationTextTracks.Visible:= False;
  begin
    cbbVideoSourceOperationTextTracks.Visible:= True;
  end;
end;

procedure TProjectForm.VideoSourceOperationGeneratePeakFileClick(
  Sender: TObject);
begin
 VideoSourceOperationExecute.Enabled := True;
 cbbVideoSourceOperationAudioTracks.Visible:= False;
 VideoSourceOperationAudioTracksOnlyCenter.Visible:= False;
 if VideoSourceOperationGeneratePeakFile.Checked Then
 begin
   cbbVideoSourceOperationAudioTracks.Visible:= True;
   VideoSourceOperationAudioTracksOnlyCenter.Visible:= True;
 end;
 cbbVideoSourceOperationTextTracks.Visible:= False;
 if VideoSourceOperationSetSubtitleFile.Checked Or VideoSourceOperationSetSubtitleVO.Checked Then
  begin
    cbbVideoSourceOperationTextTracks.Visible:= True;
  end;
end;

procedure TProjectForm.cbbVideoSourceOperationAudioTracksSelect(
  Sender: TObject);
var MediaInfoHandle : Cardinal;
  OrdinalSub : Integer; Layout:WideString;
begin
  MediaInfoHandle := 0;
  OrdinalSub := StrToInt(copy(cbbVideoSourceOperationAudioTracks.Text,1,2))-1;
  if (MediaInfoDLL_Load('MediaInfo.dll') = True) Then
   begin
     MediaInfoHandle := MediaInfo_New();
     OpenMediaInfo(MediaInfoHandle, EditVideoFilename.Text);
     Layout := MediaInfo_Get(MediaInfoHandle, Stream_Audio, OrdinalSub, 'ChannelLayout', Info_Text, Info_Name);
     if (pos(WideString(' C '), Layout) > 0) OR (pos(WideString('C'), Layout) > 0) OR (pos(WideString(' C'), Layout) > 0) then
       VideoSourceOperationAudioTracksOnlyCenter.Enabled := True
     else
     begin
       VideoSourceOperationAudioTracksOnlyCenter.Enabled := False;
       VideoSourceOperationAudioTracksOnlyCenter.Checked := False;
     end;
   end;
end;

procedure TProjectForm.VideoSourceOperationExecuteClick(Sender: TObject);
begin
 VideoSourceOperation(True);
end;

procedure TProjectForm.VideoSourceOperationNoneClick(Sender: TObject);
begin
 VideoSourceOperationExecute.Enabled := False;
 cbbVideoSourceOperationAudioTracks.Visible:= False;
 VideoSourceOperationAudioTracksOnlyCenter.Visible:= False;
 if VideoSourceOperationGeneratePeakFile.Checked Then
 begin
   cbbVideoSourceOperationAudioTracks.Visible:= True;
   VideoSourceOperationAudioTracksOnlyCenter.Visible:= True;
 end;
 cbbVideoSourceOperationTextTracks.Visible:= False;
 if VideoSourceOperationSetSubtitleFile.Checked Or VideoSourceOperationSetSubtitleVO.Checked Then
  begin
    cbbVideoSourceOperationTextTracks.Visible:= True;
  end;
end;

procedure TProjectForm.FormCreate(Sender: TObject);
var D, i : Integer;
begin
  // FEATURE (0.9.4): "VO SDH" under "Reference VO": the project file and the
  // buttons go down by one box
  gbVOSdh := TTntGroupBox.Create(Self);
  gbVOSdh.Parent := Self;
  gbVOSdh.SetBounds(gbVO.Left, gbVO.Top + gbVO.Height + 4, gbVO.Width, gbVO.Height);
  gbVOSdh.Caption := 'VO SDH, with speaker names and sounds (only for the AI; not the VO) : ';
  EditSubtitleVOSdh := TTntEdit.Create(Self);
  EditSubtitleVOSdh.Parent := gbVOSdh;
  EditSubtitleVOSdh.SetBounds(EditSubtitleVO.Left, EditSubtitleVO.Top, EditSubtitleVO.Width, EditSubtitleVO.Height);
  EditSubtitleVOSdh.Hint := 'The VO with its SDH (speaker names, sounds, music): it tells the AI who speaks.' +
    #13#10'The same as at the top of the AI panel ("Load...", "From the video"). Leave empty if you have none.';
  EditSubtitleVOSdh.ShowHint := True;
  bttBrowseSubtitleVOSdh := TSpeedButton.Create(Self);
  bttBrowseSubtitleVOSdh.Parent := gbVOSdh;
  bttBrowseSubtitleVOSdh.SetBounds(bttBrowseSubtitleVO.Left, bttBrowseSubtitleVO.Top,
    bttBrowseSubtitleVO.Width, bttBrowseSubtitleVO.Height);
  bttBrowseSubtitleVOSdh.Caption := '...';
  bttBrowseSubtitleVOSdh.OnClick := bttBrowseVOSdhFileClick;
  // FEATURE (0.9.5): [field][From the video][Make the VO][...]
  bttMakeVO := TButton.Create(Self);
  bttMakeVO.Parent := gbVOSdh;
  bttMakeVO.Caption := 'Make the VO';
  bttMakeVO.Width := Canvas.TextWidth(bttMakeVO.Caption) + 24;
  bttMakeVO.Height := EditSubtitleVOSdh.Height + 2;
  bttMakeVO.Top := EditSubtitleVOSdh.Top - 1;
  bttMakeVO.Left := bttBrowseSubtitleVOSdh.Left - bttMakeVO.Width - 6;
  bttMakeVO.Hint := 'Makes the VO from this VO SDH, without its SDH (speaker names, sounds, songs): ' +
    '<VO SDH>.nosdh.srt,'#13#10'put in the VO field above. The VO SDH stays as it is, for the AI. ' +
    'The same as Edit > Clean the SDH of the VO. Done by VSS, not by the AI.';
  bttMakeVO.ShowHint := True;
  bttMakeVO.OnClick := bttMakeVOClick;
  bttVOSdhFromVideo := TButton.Create(Self);
  bttVOSdhFromVideo.Parent := gbVOSdh;
  bttVOSdhFromVideo.Caption := 'From the video';
  bttVOSdhFromVideo.Width := Canvas.TextWidth(bttVOSdhFromVideo.Caption) + 24;
  bttVOSdhFromVideo.Height := bttMakeVO.Height;
  bttVOSdhFromVideo.Top := bttMakeVO.Top;
  bttVOSdhFromVideo.Left := bttMakeVO.Left - bttVOSdhFromVideo.Width - 4;
  bttVOSdhFromVideo.Hint := 'Looks for the VO SDH in the subtitle tracks of the video, as "From the video" ' +
    'in the AI panel;'#13#10'the track found is saved next to the project (<project>.vo-sdh.srt) and put in the field.';
  bttVOSdhFromVideo.ShowHint := True;
  bttVOSdhFromVideo.OnClick := bttVOSdhFromVideoClick;
  EditSubtitleVOSdh.Width := bttVOSdhFromVideo.Left - 6 - EditSubtitleVOSdh.Left;
  // FEATURE (0.9.6): [VO field][Transcribe][...]: the VO made from the audio
  // of the video
  bttTranscribeVO := TButton.Create(Self);
  bttTranscribeVO.Parent := gbVO;
  bttTranscribeVO.Caption := 'Transcribe';
  bttTranscribeVO.Width := Canvas.TextWidth(bttTranscribeVO.Caption) + 24;
  bttTranscribeVO.Height := EditSubtitleVO.Height + 2;
  bttTranscribeVO.Top := EditSubtitleVO.Top - 1;
  bttTranscribeVO.Left := bttBrowseSubtitleVO.Left - bttTranscribeVO.Width - 6;
  bttTranscribeVO.Hint := 'Makes the VO from the audio of the video: <video>.<language>.transcribed.srt, ' +
    'put in the VO field.'#13#10'Done on this PC by a speech recognition model (Cohere Transcribe 2.0, ' +
    '14 languages), not by the AI; nothing is sent on the internet.';
  bttTranscribeVO.ShowHint := True;
  bttTranscribeVO.OnClick := bttTranscribeVOClick;
  EditSubtitleVO.Width := bttTranscribeVO.Left - 6 - EditSubtitleVO.Left;
  lblSceneChangeState := TLabel.Create(Self);
  lblSceneChangeState.Parent := VideoSourceOperationSceneChange.Parent;
  lblSceneChangeState.Left := VideoSourceOperationSceneChange.Left +
    VideoSourceOperationSceneChange.Width + 6;
  lblSceneChangeState.Top := VideoSourceOperationSceneChange.Top + 2;
  lblSceneChangeState.Caption := '';
  lblSceneChangeState.ShowHint := True;
  EditVideoFilename.OnExit := EditVideoFilenameExit;
  gbVOSdh.TabOrder := gbVO.TabOrder + 1;
  D := gbVOSdh.Height + 4;
  gbProjectFile.Top := gbProjectFile.Top + D;
  bttOk.Top := bttOk.Top + D;
  bttCreateNewProject.Top := bttCreateNewProject.Top + D;
  bttCancel.Top := bttCancel.Top + D;
  ClientHeight := ClientHeight + D;
  // FEATURE (1.0.1): one line more in the subtitle file box, for
  // lblSubtitleExists: the boxes and buttons under it go down
  D := 15;
  for i := 0 to ControlCount - 1 do
    if Controls[i].Top >= gbSubtitleFile.Top + gbSubtitleFile.Height then
      Controls[i].Top := Controls[i].Top + D;
  gbSubtitleFile.Height := gbSubtitleFile.Height + D;
  ClientHeight := ClientHeight + D;
  lblSubtitleExists := TLabel.Create(Self);
  lblSubtitleExists.Parent := gbSubtitleFile;
  lblSubtitleExists.Left := EditSubtitleFilename.Left;
  lblSubtitleExists.Top := chkSaveAsUTF8.Top + chkSaveAsUTF8.Height + 1;
  lblSubtitleExists.Font.Color := clMaroon;
  lblSubtitleExists.Caption := '';
  EditSubtitleFilename.OnChange := EditSubtitleFilenameChange;

  if Screen.WorkAreaHeight < ProjectForm.Height then
  begin
    ProjectForm.Height := Screen.WorkAreaHeight;
    //to avoid orizontal scroll-bars 
    ProjectForm.Width := ProjectForm.Width + 20;
    ProjectForm.BorderStyle := bsSizeable;
  end;
end;

end.
//------------------------------------------------------------------------------
