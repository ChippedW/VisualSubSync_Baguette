unit TranscribeFormUnit;

// FEATURE (0.9.6): the windows of "Transcribe the audio" (see
// TranscribeUnit): the engine and the model (what this PC can run, CPU or
// GPU, download, switch, delete), the language and the audio track, and the
// progress. Built in code, no .dfm.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, TranscribeUnit;

// The engine and model window.
procedure ShowTranscriptionSetup(const IniFilename : string);

// Asks the language and the audio track, transcribes with a progress window
// and writes the VO next to the video. True: OutFile is written, Msg is the
// summary to show. False: cancelled, or the error was already shown.
// For "Find who speaks": Presets, the names of the presets to choose from
// (the Presets menu), DefaultPreset the one chosen first (the active one,
// else SW4), PresetActive: a preset is loaded; FitFor gives what a subtitle
// needs to stand alone with a preset (TMainForm.TranscribeFitRules).
type
  TTrFitFunc = reference to function(const PresetName : string) : TTrFitRules;

function TranscribeVideoToVO(const IniFilename, Video : string; const Presets : TArray<string>;
  const DefaultPreset : string; PresetActive : Boolean; const FitFor : TTrFitFunc;
  out OutFile, Msg : string) : Boolean;

// 1.0.0: "Check the dialogues of the VO": the dialogues of Find who speaks
// whose two voices are close in pitch (one person may have been taken for
// two), from <vo>.dialogues. Play plays one (Play: the video from StartMs to
// StopMs); Two people keeps it; One person makes it two subtitles again in
// the VO file; Accept all keeps the ones left as they are. VOChanged: the VO
// file was rewritten (load it again).
type
  TTrPlayProc = reference to procedure(StartMs, StopMs : Integer);

procedure CheckVODialogues(const VOFile : string; const Play : TTrPlayProc; const VOChanged : TProc);

implementation

uses
  Winapi.ShellAPI, System.IniFiles, System.Math, System.StrUtils, Vcl.Themes, Vcl.Dialogs,
  GlobalUnit, MiscToolsUnit, CrispASRUnit, CrispASRDownloadUnit,
  CrispASRDownloadFormUnit, CrispASRVariantFormUnit, CrispASRSettingsFormUnit;

const
  CAPTION_TR = 'Transcribe the audio';
  CAPTION_DLG = 'Check the dialogues of the VO';

//------------------------------------------------------------------------------
// Helpers

function Px(V : Integer) : Integer;
begin
  Result := MulDiv(V, Screen.PixelsPerInch, 96);
end;

function WrappedHeight(Font : TFont; const S : string; W : Integer) : Integer;
var R : TRect;
    DC : HDC;
    Old : HFONT;
begin
  R := Rect(0, 0, W, 0);
  DC := GetDC(0);
  try
    Old := SelectObject(DC, Font.Handle);
    DrawText(DC, PChar(S), Length(S), R, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
    SelectObject(DC, Old);
  finally
    ReleaseDC(0, DC);
  end;
  Result := R.Bottom - R.Top + 2;
end;

procedure SetLabelColor(L : TLabel; Color : TColor);
begin
  L.StyleElements := L.StyleElements - [seFont];
  L.Font.Color := Color;
end;

function GreyColor : TColor;
begin
  if StyleServices.Enabled then
    Result := StyleServices.GetSystemColor(clGrayText)
  else
    Result := clGrayText;
end;

function GoodColor : TColor;
begin
  if CrispIsDarkTheme then Result := $0060D060 else Result := $00208020;
end;

function WarnColor : TColor;
begin
  if CrispIsDarkTheme then Result := $004DA6FF else Result := $00005AC4;
end;

function Ask(Wnd : HWND; const Text : string; const ACaption : string = CAPTION_TR) : Boolean;
begin
  Result := MessageBoxW(Wnd, PWideChar(WideString(Text)), PWideChar(WideString(ACaption)),
    MB_YESNO or MB_ICONQUESTION) = IDYES;
end;

procedure Info(Wnd : HWND; const Text : string; Icon : UINT = MB_ICONINFORMATION;
  const ACaption : string = CAPTION_TR);
begin
  MessageBoxW(Wnd, PWideChar(WideString(Text)), PWideChar(WideString(ACaption)), MB_OK or Icon);
end;

function FormatDuration(Ms : Int64) : string;
var S : Int64;
begin
  S := Ms div 1000;
  if S < 60 then
    Result := Format('%d s', [S])
  else if S < 3600 then
    Result := Format('%d min %.2d s', [S div 60, S mod 60])
  else
    Result := Format('%d h %.2d min', [S div 3600, (S mod 3600) div 60]);
end;

type
  TTrBaseForm = class(TForm)
  protected
    FW : Integer; // inner width
    function AddLabel(AParent : TWinControl; X, Y, W : Integer; const Text : string) : TLabel;
    procedure SetText(L : TLabel; const Text : string);
    function AddButton(AParent : TWinControl; const Caption : string; W : Integer;
      OnClick : TNotifyEvent) : TButton;
  public
    constructor CreateTr(const ACaption : string; AWidth : Integer);
    procedure FitScreen;
  end;

constructor TTrBaseForm.CreateTr(const ACaption : string; AWidth : Integer);
begin
  inherited CreateNew(Application);
  Caption := ACaption;
  BorderStyle := bsDialog;
  Position := poMainFormCenter;
  Font.Assign(Screen.MessageFont);
  ClientWidth := Px(AWidth);
  FW := ClientWidth - Px(24);
end;

// A window taller than the screen (a laptop of 768 pixels, large fonts)
// scrolls, so that its buttons at the bottom can still be reached.
procedure TTrBaseForm.FitScreen;
var WA : TRect;
begin
  if Assigned(Application.MainForm) then
    WA := Application.MainForm.Monitor.WorkareaRect
  else
    WA := Screen.WorkAreaRect;
  if Height <= WA.Height then
    Exit;
  AutoScroll := True;
  VertScrollBar.Tracking := True;
  ClientWidth := ClientWidth + GetSystemMetrics(SM_CXVSCROLL);
  Height := WA.Height;
end;

function TTrBaseForm.AddLabel(AParent : TWinControl; X, Y, W : Integer; const Text : string) : TLabel;
begin
  Result := TLabel.Create(Self);
  Result.Parent := AParent;
  Result.AutoSize := False;
  Result.WordWrap := True;
  Result.ShowAccelChar := False;
  Result.SetBounds(X, Y, W, 10);
  SetText(Result, Text);
end;

procedure TTrBaseForm.SetText(L : TLabel; const Text : string);
begin
  L.Caption := Text;
  L.Height := WrappedHeight(L.Font, Text, L.Width);
end;

function TTrBaseForm.AddButton(AParent : TWinControl; const Caption : string; W : Integer;
  OnClick : TNotifyEvent) : TButton;
begin
  Result := TButton.Create(Self);
  Result.Parent := AParent;
  Result.Caption := Caption;
  Result.SetBounds(0, 0, W, Px(25));
  Result.OnClick := OnClick;
end;

//------------------------------------------------------------------------------
// Engine and model window

type
  TTrSetupForm = class(TTrBaseForm)
  private
    FIniFilename, FFolder : string;
    FPc : TTrPcInfo;
    FChecked : Boolean;
    FBest : TTrVariant;
    FChoiceMade : Boolean;
    FUpdating : Boolean; // radio buttons set by the code, not clicked
    gbPc, gbEngine, gbModel, gbVoices : TGroupBox;
    mmPc : TMemo;
    btnCheck : TButton;
    rbVar : array[tvCpu..tvCuda13] of TRadioButton;
    lblVarState : TLabel;
    shpEngine, shpModel, shpVoices : TShape;
    lblEngineState, lblModelInfo, lblModelState, lblFolder, lblNote, lblVoicesState : TLabel;
    btnEngine, btnEngineDelete, btnModel, btnModelDelete, btnOpenFolder,
    btnDeleteAll, btnClose, btnVoices, btnVoicesDelete : TButton;
    procedure VoicesClick(Sender : TObject);
    procedure VoicesDeleteClick(Sender : TObject);
    procedure BuildControls;
    procedure RunCheck;
    procedure RefreshState;
    function SelectedVariant : TTrVariant;
    function Possible(V : TTrVariant; out Text, Warning : string) : Boolean;
    procedure CheckClick(Sender : TObject);
    procedure VariantClick(Sender : TObject);
    procedure EngineClick(Sender : TObject);
    procedure EngineDeleteClick(Sender : TObject);
    procedure ModelClick(Sender : TObject);
    procedure ModelDeleteClick(Sender : TObject);
    procedure OpenFolderClick(Sender : TObject);
    procedure DeleteAllClick(Sender : TObject);
    function DownloadModel : Boolean;
    procedure FormShowFirst(Sender : TObject);
  end;

const
  // The order of the five builds in the window (and in the check).
  VARIANT_ORDER : array[0..4] of TTrVariant = (tvCuda, tvCuda13, tvVulkan, tvCpu, tvCpuLegacy);

function VariantTitle(V : TTrVariant) : string;
begin
  case V of
    tvCuda : Result := 'GPU: NVIDIA card, CUDA 12';
    tvCuda13 : Result := 'GPU: NVIDIA card, CUDA 13';
    tvVulkan : Result := 'GPU: any graphics card, Vulkan (AMD, Intel, NVIDIA)';
    tvCpu : Result := 'CPU: on the processor';
    tvCpuLegacy : Result := 'CPU - Legacy: on a processor without AVX2';
  else
    Result := TrVariantName(V);
  end;
end;

function VariantInfo(V : TTrVariant) : string;
var Dl : string;
begin
  Dl := 'Download: ' + TrFormatSize(TrVariantZipSize(V));
  case V of
    tvCuda :
      Result := 'NVIDIA card of the GeForce GTX 10 series (2016) or newer, 4 GB of video ' +
        'memory, a driver for CUDA 12. About 20 seconds for a 45-minute episode (recent ' +
        'high-end card). ' + Dl + ' (about 1.1 GB once unpacked).';
    tvCuda13 :
      Result := 'NVIDIA card of the GeForce RTX 20 series (2018) or newer, 4 GB of video ' +
        'memory, a driver for CUDA 13 (version 580 or newer). As fast as CUDA 12, the same text. ' + Dl +
        ' (about 790 MB once unpacked).';
    tvVulkan :
      Result := 'A graphics card of any brand with 4 GB of its own memory, through Vulkan ' +
        '(installed with the driver of the card). About 1 minute for a 45-minute episode on a recent high-end card, slower than CUDA on the same card. ' + Dl +
        ' (about 100 MB once unpacked).';
    tvCpu :
      Result := 'Any PC whose processor has AVX2 (most PCs since 2013-2015). About 6 minutes ' +
        'for a 45-minute episode on a recent 8-core processor, longer on a ' +
        'smaller one; about 4.5 GB of memory. ' + Dl + ' (about 23 MB once unpacked).';
    tvCpuLegacy :
      Result := 'For an older processor, without AVX2. Much slower: about 1 h 15 min for a 45-minute ' +
        'episode on a recent 8-core processor, 13 times the CPU one. ' + Dl +
        ' (about 21 MB once unpacked).';
  else
    Result := '';
  end;
end;

procedure ShowTranscriptionSetup(const IniFilename : string);
var F : TTrSetupForm;
begin
  F := TTrSetupForm.CreateTr('Transcription: engine and model', 640);
  try
    F.FIniFilename := IniFilename;
    F.FFolder := TrFolder(IniFilename);
    F.BuildControls;
    F.OnShow := F.FormShowFirst;
    F.ShowModal;
  finally
    F.Free;
  end;
end;

procedure TTrSetupForm.FormShowFirst(Sender : TObject);
begin
  OnShow := nil;
  Update;
  RunCheck;
end;

procedure TTrSetupForm.BuildControls;
var Y, GY, IW, BW, k : Integer;
    L : TLabel;
    S : string;
    i : Integer;
    V : TTrVariant;
begin
  Y := Px(12);
  S := 'The transcription makes a VO from the audio of the video, when the project has ' +
    'none. Everything runs on this PC: nothing is sent on the internet.' + sLineBreak +
    'The model, ' + TR_MODEL_TITLE + ', knows 14 languages: ';
  for i := Low(TR_LANGUAGES) to High(TR_LANGUAGES) do
  begin
    if i > Low(TR_LANGUAGES) then
    begin
      if i = High(TR_LANGUAGES) then S := S + ' and ' else S := S + ', ';
    end;
    S := S + TR_LANGUAGES[i].Name;
  end;
  S := S + '. In English: fewer than 3 words out of 100 wrong; songs come out wrong, and so do ' +
    'passages in another language than the one chosen (Automatic is for a video in several ' +
    'languages). The VO it makes is a draft to read again.';
  L := AddLabel(Self, Px(12), Y, FW, S);
  Inc(Y, L.Height + Px(8));

  // This PC
  gbPc := TGroupBox.Create(Self);
  gbPc.Parent := Self;
  gbPc.Caption := ' This PC ';
  gbPc.SetBounds(Px(12), Y, FW, 10);
  IW := FW - Px(20);
  GY := Px(20);
  mmPc := TMemo.Create(Self);
  mmPc.Parent := gbPc;
  mmPc.ReadOnly := True;
  mmPc.ScrollBars := ssVertical;
  mmPc.WordWrap := True;
  mmPc.SetBounds(Px(10), GY, IW, Px(118));
  Inc(GY, mmPc.Height + Px(6));
  BW := Canvas.TextWidth('Check again') + Px(30);
  btnCheck := AddButton(gbPc, 'Check again', BW, CheckClick);
  btnCheck.SetBounds(Px(10) + IW - BW, GY, BW, Px(25));
  L := AddLabel(gbPc, Px(10), GY + Px(4), IW - BW - Px(10),
    'Read only: the processor, the memory, the free space and the graphics cards ' +
    '(Windows, and nvidia-smi for NVIDIA).');
  SetLabelColor(L, GreyColor);
  Inc(GY, Max(L.Height, Px(25)) + Px(8));
  gbPc.Height := GY;
  Inc(Y, gbPc.Height + Px(8));

  // Engine
  gbEngine := TGroupBox.Create(Self);
  gbEngine.Parent := Self;
  gbEngine.Caption := ' Engine: CrispASR ' + TR_ENGINE_VERSION + ' - one of the five ';
  gbEngine.SetBounds(Px(12), Y, FW, 10);
  GY := Px(20);
  for k := Low(VARIANT_ORDER) to High(VARIANT_ORDER) do
  begin
    V := VARIANT_ORDER[k];
    rbVar[V] := TRadioButton.Create(Self);
    rbVar[V].Parent := gbEngine;
    rbVar[V].Caption := VariantTitle(V);
    rbVar[V].SetBounds(Px(10), GY, IW, Px(19));
    rbVar[V].OnClick := VariantClick;
    Inc(GY, Px(20));
    L := AddLabel(gbEngine, Px(28), GY, IW - Px(18), VariantInfo(V));
    SetLabelColor(L, GreyColor);
    Inc(GY, L.Height + Px(6));
  end;
  lblVarState := AddLabel(gbEngine, Px(10), GY, IW, 'Checking this PC...');
  lblVarState.Height := WrappedHeight(lblVarState.Font, 'X' + sLineBreak + 'X', 100);
  Inc(GY, lblVarState.Height + Px(4));
  L := AddLabel(gbEngine, Px(10), GY, IW,
    'The same engine is used by "Translate with CrispASR" (MADLAD). Switching from one to ' +
    'another at any time: choose it, then "Switch to...". The models stay.');
  SetLabelColor(L, GreyColor);
  Inc(GY, L.Height + Px(6));
  shpEngine := TShape.Create(Self);
  shpEngine.Parent := gbEngine;
  shpEngine.Shape := stCircle;
  shpEngine.SetBounds(Px(10), GY + Px(6), Px(12), Px(12));
  BW := Px(170);
  btnEngine := AddButton(gbEngine, 'Download...', BW, EngineClick);
  btnEngine.SetBounds(Px(10) + IW - BW, GY, BW, Px(25));
  btnEngineDelete := AddButton(gbEngine, 'Delete', Px(70), EngineDeleteClick);
  btnEngineDelete.SetBounds(btnEngine.Left - Px(76), GY, Px(70), Px(25));
  lblEngineState := TLabel.Create(Self);
  lblEngineState.Parent := gbEngine;
  lblEngineState.AutoSize := False;
  lblEngineState.ShowAccelChar := False;
  lblEngineState.EllipsisPosition := epEndEllipsis;
  lblEngineState.SetBounds(Px(28), GY + Px(4), btnEngineDelete.Left - Px(34), Px(17));
  Inc(GY, Px(33));
  gbEngine.Height := GY;
  Inc(Y, gbEngine.Height + Px(8));

  // Model
  gbModel := TGroupBox.Create(Self);
  gbModel.Parent := Self;
  gbModel.Caption := ' Model: ' + TR_MODEL_TITLE + ' - needed with any engine ';
  gbModel.SetBounds(Px(12), Y, FW, 10);
  GY := Px(20);
  lblModelInfo := AddLabel(gbModel, Px(10), GY, IW, TR_MODEL_NAME + ', ' +
    TrFormatSize(TR_MODEL_SIZE) + ', from huggingface.co/cstr/cohere-transcribe-2.0-GGUF ' +
    '(Apache 2.0 licence). Not the older Cohere Transcribe (03-2026).');
  SetLabelColor(lblModelInfo, GreyColor);
  Inc(GY, lblModelInfo.Height + Px(6));
  shpModel := TShape.Create(Self);
  shpModel.Parent := gbModel;
  shpModel.Shape := stCircle;
  shpModel.SetBounds(Px(10), GY + Px(6), Px(12), Px(12));
  btnModel := AddButton(gbModel, 'Download...', BW, ModelClick);
  btnModel.SetBounds(Px(10) + IW - BW, GY, BW, Px(25));
  btnModelDelete := AddButton(gbModel, 'Delete', Px(70), ModelDeleteClick);
  btnModelDelete.SetBounds(btnModel.Left - Px(76), GY, Px(70), Px(25));
  lblModelState := TLabel.Create(Self);
  lblModelState.Parent := gbModel;
  lblModelState.AutoSize := False;
  lblModelState.ShowAccelChar := False;
  lblModelState.EllipsisPosition := epEndEllipsis;
  lblModelState.SetBounds(Px(28), GY + Px(4), btnModelDelete.Left - Px(34), Px(17));
  Inc(GY, Px(33));
  gbModel.Height := GY;
  Inc(Y, gbModel.Height + Px(8));

  // 1.0.0: the voice pack of "Find who speaks"
  gbVoices := TGroupBox.Create(Self);
  gbVoices.Parent := Self;
  gbVoices.Caption := ' ' + TR_VOICES_TITLE + ' - only for "Find who speaks" ';
  gbVoices.SetBounds(Px(12), Y, FW, 10);
  GY := Px(20);
  L := AddLabel(gbVoices, Px(10), GY, IW, TR_VOICES_ZIP + ', ' + TrFormatSize(TR_VOICES_ZIP_SIZE) +
    ', from github.com/ChippedW/VisualSubSync_Baguette-files: vss_voices.exe (VSS), ONNX Runtime ' +
    '(Microsoft, MIT licence) and the WeSpeaker ResNet34-LM voice model (CC BY 4.0). Runs on ' +
    'the processor of any PC, with any engine.');
  SetLabelColor(L, GreyColor);
  Inc(GY, L.Height + Px(6));
  shpVoices := TShape.Create(Self);
  shpVoices.Parent := gbVoices;
  shpVoices.Shape := stCircle;
  shpVoices.SetBounds(Px(10), GY + Px(6), Px(12), Px(12));
  btnVoices := AddButton(gbVoices, 'Download...', BW, VoicesClick);
  btnVoices.SetBounds(Px(10) + IW - BW, GY, BW, Px(25));
  btnVoicesDelete := AddButton(gbVoices, 'Delete', Px(70), VoicesDeleteClick);
  btnVoicesDelete.SetBounds(btnVoices.Left - Px(76), GY, Px(70), Px(25));
  lblVoicesState := TLabel.Create(Self);
  lblVoicesState.Parent := gbVoices;
  lblVoicesState.AutoSize := False;
  lblVoicesState.ShowAccelChar := False;
  lblVoicesState.EllipsisPosition := epEndEllipsis;
  lblVoicesState.SetBounds(Px(28), GY + Px(4), btnVoicesDelete.Left - Px(34), Px(17));
  Inc(GY, Px(33));
  gbVoices.Height := GY;
  Inc(Y, gbVoices.Height + Px(8));

  // Folder
  BW := Canvas.TextWidth('Open the folder') + Px(30);
  btnOpenFolder := AddButton(Self, 'Open the folder', BW, OpenFolderClick);
  btnOpenFolder.SetBounds(Px(12) + FW - BW, Y, BW, Px(25));
  lblFolder := TLabel.Create(Self);
  lblFolder.Parent := Self;
  lblFolder.AutoSize := False;
  lblFolder.ShowAccelChar := False;
  lblFolder.EllipsisPosition := epPathEllipsis;
  lblFolder.SetBounds(Px(12), Y + Px(4), btnOpenFolder.Left - Px(20), Px(17));
  Inc(Y, Px(31));
  lblNote := AddLabel(Self, Px(12), Y, FW,
    'Uninstalling VSS deletes this folder. For a portable copy, it is in the folder of VSS.' +
    sLineBreak + 'X');
  SetLabelColor(lblNote, GreyColor);
  Inc(Y, lblNote.Height + Px(10));

  BW := Canvas.TextWidth('Delete the engine and the model') + Px(30);
  btnDeleteAll := AddButton(Self, 'Delete the engine and the model', BW, DeleteAllClick);
  btnDeleteAll.SetBounds(Px(12), Y, BW, Px(25));
  btnClose := AddButton(Self, 'Close', Px(90), nil);
  btnClose.SetBounds(Px(12) + FW - Px(90), Y, Px(90), Px(25));
  btnClose.ModalResult := mrOk;
  btnClose.Cancel := True;
  btnClose.Default := True;
  Inc(Y, Px(25) + Px(12));
  ClientHeight := Y;
  FitScreen;
  RefreshState;
end;

function TTrSetupForm.SelectedVariant : TTrVariant;
var V : TTrVariant;
begin
  for V := tvCpu to tvCuda13 do
    if rbVar[V].Checked then
      Exit(V);
  Result := tvCpu;
end;

function TTrSetupForm.Possible(V : TTrVariant; out Text, Warning : string) : Boolean;
begin
  Result := TrVariantPossible(FPc, V, Text, Warning);
end;

procedure TTrSetupForm.RunCheck;
var L : TStringList;
    i, k : Integer;
    G : TTrGpu;
    A : TTrAdapter;
    Desc, S, T, W : string;
    V : TTrVariant;
    NeedMB : Int64;
begin
  Screen.Cursor := crHourGlass;
  L := TStringList.Create;
  try
    FPc := TrCheckPc(FFolder);
    FChecked := True;
    FBest := TrBestVariant(FPc);
    // What this PC can run, first: the box shows about 7 lines without
    // scrolling, the details follow
    for k := Low(VARIANT_ORDER) to High(VARIANT_ORDER) do
    begin
      V := VARIANT_ORDER[k];
      if Possible(V, T, W) then
        S := 'possible - ' + T + '.'
      else
        S := 'not possible - ' + T;
      if V = FBest then
        S := S + ' Recommended.';
      L.Add(VariantTitle(V) + ': ' + S);
    end;
    if (FPc.RamMB > 0) and (FPc.RamMB < 8 * 1024) then
      L.Add('Note: the transcription uses about 4.5 GB of memory on the processor, 2.5 GB with ' +
        'a GPU: close other programs.');
    NeedMB := 0;
    if not TrModelInstalled(FFolder) then
      Inc(NeedMB, TR_MODEL_SIZE div 1000000);
    if not TrEngineReady(FFolder) then
      Inc(NeedMB, 1100);
    Inc(NeedMB, 300); // the audio of a long video, for the time of the transcription
    if (FPc.FreeDiskMB > 0) and (FPc.FreeDiskMB < NeedMB) then
      L.Add(Format('Note: about %.1f GB of free space is needed on %s.',
        [NeedMB / 1000.0, ExtractFileDrive(FFolder)], TFormatSettings.Invariant));
    L.Add('');
    S := 'Processor: ';
    if FPc.CpuName <> '' then S := S + FPc.CpuName else S := S + 'unknown';
    if FPc.Avx2Known then
    begin
      if FPc.Avx2 then S := S + ' - AVX2: yes' else S := S + ' - AVX2: NO';
    end
    else
      S := S + ' - AVX2: unknown';
    L.Add(S);
    L.Add(Format('Memory: %.1f GB', [FPc.RamMB / 1024.0], TFormatSettings.Invariant));
    L.Add(Format('Free space on %s: %.1f GB', [ExtractFileDrive(FFolder), FPc.FreeDiskMB / 1000.0],
      TFormatSettings.Invariant));
    if Length(FPc.Adapters) = 0 then
      L.Add('Graphics card: none found')
    else
      for i := 0 to High(FPc.Adapters) do
      begin
        A := FPc.Adapters[i];
        S := 'Graphics card: ' + A.Name;
        if A.MemoryMB > 0 then
          S := S + Format(' - %.1f GB of its own memory', [A.MemoryMB / 1024.0], TFormatSettings.Invariant)
        else
          S := S + ' - its own memory is not known';
        L.Add(S);
      end;
    if FPc.VulkanDll then
      L.Add('Vulkan: installed')
    else
      L.Add('Vulkan: not found');
    if not FPc.NvidiaDriver then
      L.Add('NVIDIA: no card found (no NVIDIA driver, or nvidia-smi is missing)')
    else
    begin
      for i := 0 to High(FPc.Gpus) do
      begin
        G := FPc.Gpus[i];
        S := Format('NVIDIA: %s - %.1f GB of video memory', [G.Name, G.VramMB / 1024.0],
          TFormatSettings.Invariant);
        if G.ComputeCap <> '' then
          S := S + ' - compute capability ' + G.ComputeCap;
        S := S + ' - driver ' + G.Driver;
        L.Add(S);
      end;
      if FPc.CudaVersion <> '' then
        L.Add('CUDA of the driver: ' + FPc.CudaVersion)
      else
        L.Add('CUDA of the driver: unknown');
    end;
    V := TrInstalledVariant(FFolder);
    if TrVariantIsGpu(V) then
    begin
      if TrEngineGpu(FFolder, Desc) then
        L.Add('The installed GPU engine sees: ' + Desc)
      else
        L.Add('The installed GPU engine sees no card it can use: it would run on the processor.');
    end;
    mmPc.Lines.Assign(L);
  finally
    L.Free;
    Screen.Cursor := crDefault;
  end;
  RefreshState;
end;

procedure TTrSetupForm.RefreshState;
var V, Sel, W : TTrVariant;
    S, T, Wn, Ver : string;
    Bytes : Int64;
    Ok, Ready : Boolean;
begin
  V := TrInstalledVariant(FFolder);
  Ver := TrEngineVersion(FFolder);
  Ready := TrEngineReady(FFolder);
  // First choice: the installed build (if this PC can run it), else the one
  // recommended for this PC.
  if not FChoiceMade then
  begin
    FUpdating := True;
    if (V in [tvCpu..tvCuda13]) and ((not FChecked) or Possible(V, T, Wn)) then
      rbVar[V].Checked := True
    else if FChecked then
      rbVar[FBest].Checked := True
    else
      rbVar[tvCpu].Checked := True;
    FUpdating := False;
    if FChecked then
      FChoiceMade := True;
  end;
  for W := tvCpu to tvCuda13 do
  begin
    S := VariantTitle(W);
    if FChecked and (W = FBest) then
      S := S + ' - recommended for this PC';
    if rbVar[W].Caption <> S then
      rbVar[W].Caption := S;
    rbVar[W].Enabled := (not FChecked) or Possible(W, T, Wn) or (W = V);
  end;

  Sel := SelectedVariant;
  Ok := False;
  if not FChecked then
  begin
    SetText(lblVarState, 'Checking this PC...');
    SetLabelColor(lblVarState, GreyColor);
  end
  else
  begin
    Ok := Possible(Sel, T, Wn);
    if Ok then
    begin
      S := 'This PC, ' + VariantTitle(Sel) + ': ' + T + '.';
      if Wn <> '' then
        S := S + ' ' + Wn;
      SetText(lblVarState, S);
      if Wn <> '' then
        SetLabelColor(lblVarState, WarnColor)
      else
        SetLabelColor(lblVarState, GoodColor);
    end
    else
    begin
      SetText(lblVarState, 'This PC, ' + VariantTitle(Sel) + ': ' + T);
      SetLabelColor(lblVarState, WarnColor);
    end;
  end;
  lblVarState.Height := WrappedHeight(lblVarState.Font, 'X' + sLineBreak + 'X', 100);

  CrispSetLight(shpEngine, Ready);
  if V = tvNone then
    lblEngineState.Caption := 'Not installed.'
  else
  begin
    Bytes := TrEngineBytes(FFolder);
    S := 'Installed: ' + TrVariantName(V);
    if Ver <> '' then
      S := S + ', CrispASR ' + Ver
    else
      S := S + ', version not known';
    S := S + ' (' + TrFormatSize(Bytes) + ')';
    if not Ready then
      S := S + ' - too old for this model: ' + TR_MIN_ENGINE_VERSION + ' or newer is needed';
    lblEngineState.Caption := S;
    lblEngineState.Hint := S;
    lblEngineState.ShowHint := True;
  end;
  if V = tvNone then
    btnEngine.Caption := 'Download (' + TrFormatSize(TrVariantZipSize(Sel)) + ')...'
  else if (V = Sel) and Ready and SameText(Ver, TR_ENGINE_VERSION) then
    btnEngine.Caption := 'Download again...'
  else if V = Sel then
    btnEngine.Caption := 'Update (' + TrFormatSize(TrVariantZipSize(Sel)) + ')...'
  else
    btnEngine.Caption := 'Switch to it (' + TrFormatSize(TrVariantZipSize(Sel)) + ')...';
  btnEngine.Enabled := FChecked and Ok;
  btnEngineDelete.Enabled := V <> tvNone;

  CrispSetLight(shpModel, TrModelInstalled(FFolder));
  if TrModelInstalled(FFolder) then
  begin
    lblModelState.Caption := 'Installed (' + TrFormatSize(TR_MODEL_SIZE) + ').';
    btnModel.Caption := 'Download again...';
  end
  else if FileExists(TrModelFile(FFolder)) then
  begin
    lblModelState.Caption := 'The file is incomplete: download it again.';
    btnModel.Caption := 'Download (' + TrFormatSize(TR_MODEL_SIZE) + ')...';
  end
  else
  begin
    lblModelState.Caption := 'Not installed.';
    btnModel.Caption := 'Download (' + TrFormatSize(TR_MODEL_SIZE) + ')...';
  end;
  btnModelDelete.Enabled := FileExists(TrModelFile(FFolder));
  CrispSetLight(shpVoices, TrVoicesInstalled(FFolder));
  if TrVoicesInstalled(FFolder) then
  begin
    lblVoicesState.Caption := 'Installed (' + TrFormatSize(TrVoicesBytes(FFolder)) + ').';
    btnVoices.Caption := 'Download again...';
  end
  else if DirectoryExists(TrVoicesFolder(FFolder)) then
  begin
    lblVoicesState.Caption := 'Incomplete: download it again.';
    btnVoices.Caption := 'Download (' + TrFormatSize(TR_VOICES_ZIP_SIZE) + ')...';
  end
  else
  begin
    lblVoicesState.Caption := 'Not installed.';
    btnVoices.Caption := 'Download (' + TrFormatSize(TR_VOICES_ZIP_SIZE) + ')...';
  end;
  btnVoicesDelete.Enabled := DirectoryExists(TrVoicesFolder(FFolder));
  lblFolder.Caption := 'Folder: ' + FFolder;
  if CrispIsOwnFolder(FFolder, USER_DATA_FOLDER_NAME) then
    S := 'Uninstalling VSS deletes this folder. For a portable copy, it is in the folder of VSS.'
  else
    S := 'This folder was chosen in "Translate with CrispASR" (CrispASR settings): ' +
      'uninstalling VSS does not delete it.';
  if TrMadladInstalled(FFolder) then
    S := S + sLineBreak + 'It also holds the MADLAD model of "Translate with CrispASR".';
  lblNote.Caption := S;
  btnOpenFolder.Enabled := DirectoryExists(FFolder);
  btnDeleteAll.Enabled := (V <> tvNone) or FileExists(TrModelFile(FFolder)) or
    DirectoryExists(TrVoicesFolder(FFolder));
end;

procedure TTrSetupForm.VoicesClick(Sender : TObject);
var DlDir, ZipFile, Err : string;
    Ok : Boolean;
begin
  if not Ask(Handle, 'Download the voice pack of "Find who speaks":' + sLineBreak + TR_VOICES_ZIP +
    ', ' + TrFormatSize(TR_VOICES_ZIP_SIZE) + sLineBreak + 'from github.com/ChippedW/VisualSubSync_Baguette-files ' +
    '(its SHA-256 checksum is checked).' + sLineBreak + sLineBreak + 'Download it now?') then
    Exit;
  DlDir := IncludeTrailingPathDelimiter(FFolder) + '_download';
  if not ForceDirectories(DlDir) then
  begin
    Info(Handle, 'Could not create the folder:' + sLineBreak + DlDir, MB_ICONERROR);
    Exit;
  end;
  ZipFile := IncludeTrailingPathDelimiter(DlDir) + TR_VOICES_ZIP;
  case TCrispASRDownloadForm.Run(TR_VOICES_TITLE + ' (' + TrFormatSize(TR_VOICES_ZIP_SIZE) + ')',
    TrVoicesUrl, ZipFile, TR_VOICES_SHA256, Err) of
    cdoCancelled:
      begin
        RemoveDir(DlDir);
        Exit;
      end;
    cdoFailed:
      begin
        RemoveDir(DlDir);
        Info(Handle, TrDownloadFailText('the voice pack (' + TrFormatSize(TR_VOICES_ZIP_SIZE) + ')',
          TrVoicesUrl, Err), MB_ICONERROR);
        Exit;
      end;
  end;
  Screen.Cursor := crHourGlass;
  try
    Ok := TrInstallVoices(FFolder, ZipFile, Err);
    DeleteFile(ZipFile);
    RemoveDir(DlDir);
  finally
    Screen.Cursor := crDefault;
  end;
  RefreshState;
  if not Ok then
    Info(Handle, Err, MB_ICONERROR);
end;

procedure TTrSetupForm.VoicesDeleteClick(Sender : TObject);
var Err : string;
begin
  if not Ask(Handle, 'Delete the voice pack (' + TrFormatSize(TrVoicesBytes(FFolder)) + ')? It can be ' +
    'downloaded again at any time.') then
    Exit;
  if not TrDeleteVoices(FFolder, Err) then
    Info(Handle, Err, MB_ICONERROR);
  RefreshState;
end;

procedure TTrSetupForm.CheckClick(Sender : TObject);
begin
  RunCheck;
end;

procedure TTrSetupForm.VariantClick(Sender : TObject);
begin
  if FUpdating then
    Exit;
  FChoiceMade := True;
  RefreshState;
end;

procedure TTrSetupForm.EngineClick(Sender : TObject);
var V, Old : TTrVariant;
    DlDir, ZipFile, Err, Desc, S, Version, Backends : string;
    Ok : Boolean;
begin
  V := SelectedVariant;
  Old := TrInstalledVariant(FFolder);
  S := 'Download CrispASR ' + TR_ENGINE_VERSION + ', ' + TrVariantName(V) + ' build:' + sLineBreak +
    TrVariantZipName(V) + ', ' + TrFormatSize(TrVariantZipSize(V)) + sLineBreak +
    'from github.com/CrispStrobe/CrispASR (its SHA-256 checksum is checked).';
  if (Old <> tvNone) and (Old <> V) then
    // FIX: an engine VSS did not install has no name ("It replaces the a build
    // VSS did not install build").
    if Old = tvOther then
      S := S + sLineBreak + sLineBreak + 'It replaces the build already there. The models stay.'
    else
      S := S + sLineBreak + sLineBreak + 'It replaces the ' + TrVariantName(Old) + ' build. The models stay.';
  if TrMadladInstalled(FFolder) then
    S := S + sLineBreak + sLineBreak + '"Translate with CrispASR" uses this engine too.';
  if not CrispIsOwnFolder(FFolder, USER_DATA_FOLDER_NAME) then
    S := S + sLineBreak + sLineBreak + 'The folder was chosen in "Translate with CrispASR" and may ' +
      'belong to another program (e.g. Subtitle Edit):' + sLineBreak + FFolder;
  if not Ask(Handle, S + sLineBreak + sLineBreak + 'Download it now?') then
    Exit;
  DlDir := IncludeTrailingPathDelimiter(FFolder) + '_download';
  if not ForceDirectories(DlDir) then
  begin
    Info(Handle, 'Could not create the folder:' + sLineBreak + DlDir, MB_ICONERROR);
    Exit;
  end;
  ZipFile := IncludeTrailingPathDelimiter(DlDir) + TrVariantZipName(V);
  case TCrispASRDownloadForm.Run('CrispASR ' + TR_ENGINE_VERSION + ' - ' + TrVariantName(V) +
    ' (' + TrFormatSize(TrVariantZipSize(V)) + ')', TrVariantUrl(V), ZipFile, TrVariantSha256(V), Err) of
    cdoCancelled:
      begin
        RemoveDir(DlDir);
        Exit;
      end;
    cdoFailed:
      begin
        RemoveDir(DlDir);
        Info(Handle, TrDownloadFailText('the engine (CrispASR ' + TR_ENGINE_VERSION + ', ' +
          TrVariantName(V) + ')', TrVariantUrl(V), Err), MB_ICONERROR);
        Exit;
      end;
  end;
  Screen.Cursor := crHourGlass;
  try
    Ok := TrInstallEngine(FFolder, ZipFile, V, Err);
    DeleteFile(ZipFile);
    RemoveDir(DlDir);
    if Ok then
    begin
      // The translation uses this folder and this build from now on.
      if not CrispQueryVersion(FFolder, Version, Backends) then
      begin
        Version := '';
        Backends := '';
      end;
      CrispSaveFolder(FIniFilename, FFolder, Version, Backends);
      CrispSaveVariant(FIniFilename, TrVariantId(V));
      gCrispUseCpu := False; // a new engine: try its GPU again, if it has one
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  RefreshState;
  if not Ok then
  begin
    Info(Handle, Err, MB_ICONERROR);
    Exit;
  end;
  // A GPU build: does it see the card?
  if TrVariantIsGpu(V) then
  begin
    Screen.Cursor := crHourGlass;
    try
      Ok := TrEngineGpu(FFolder, Desc);
    finally
      Screen.Cursor := crDefault;
    end;
    if not Ok then
      Info(Handle, 'The GPU engine is installed, but it sees no graphics card it can use: the ' +
        'transcription would run on the processor. Update the driver of the card, or choose ' +
        'another engine.', MB_ICONWARNING);
  end;
  RunCheck;
  if not TrModelInstalled(FFolder) then
    if Ask(Handle, 'The engine is installed. Download the transcription model too (' +
      TrFormatSize(TR_MODEL_SIZE) + ')?') then
    begin
      DownloadModel;
      RefreshState;
    end;
end;

procedure TTrSetupForm.EngineDeleteClick(Sender : TObject);
var Err, S : string;
begin
  S := 'Delete the engine (' + TrVariantName(TrInstalledVariant(FFolder)) + ')? The models stay. ' +
    'It can be downloaded again at any time.';
  if TrMadladInstalled(FFolder) then
    S := S + sLineBreak + sLineBreak + '"Translate with CrispASR" uses this engine too: it will ' +
      'need it again.';
  if not Ask(Handle, S) then
    Exit;
  if not TrDeleteEngine(FFolder, Err) then
    Info(Handle, Err, MB_ICONERROR);
  RunCheck;
end;

function TTrSetupForm.DownloadModel : Boolean;
var Dir, Err : string;
begin
  Result := False;
  Dir := ExtractFileDir(TrModelFile(FFolder));
  if not ForceDirectories(Dir) then
  begin
    Info(Handle, 'Could not create the folder:' + sLineBreak + Dir, MB_ICONERROR);
    Exit;
  end;
  case TCrispASRDownloadForm.Run(TR_MODEL_TITLE + ' - ' + TR_MODEL_NAME + ' (' +
    TrFormatSize(TR_MODEL_SIZE) + ')', TrModelUrl, TrModelFile(FFolder), TR_MODEL_SHA256, Err) of
    cdoOK:
      Result := True;
    cdoFailed:
      Info(Handle, TrDownloadFailText('the model (' + TR_MODEL_TITLE + ', ' + TrFormatSize(TR_MODEL_SIZE) +
        ')', TrModelUrl, Err), MB_ICONERROR);
  end;
end;

procedure TTrSetupForm.ModelClick(Sender : TObject);
begin
  if not Ask(Handle, 'Download the model ' + TR_MODEL_TITLE + ':' + sLineBreak + TR_MODEL_NAME +
    ', ' + TrFormatSize(TR_MODEL_SIZE) + sLineBreak + 'from huggingface.co/cstr/cohere-transcribe-2.0-GGUF ' +
    '(its SHA-256 checksum is checked; a file already there is kept until the new one is ' +
    'complete).' + sLineBreak + sLineBreak + 'Download it now?') then
    Exit;
  DownloadModel;
  RunCheck;
end;

procedure TTrSetupForm.ModelDeleteClick(Sender : TObject);
var Err : string;
begin
  if not Ask(Handle, 'Delete the model (' + TrFormatSize(TR_MODEL_SIZE) + ')? It can be downloaded ' +
    'again at any time.') then
    Exit;
  if not TrDeleteModel(FFolder, Err) then
    Info(Handle, Err, MB_ICONERROR);
  RunCheck;
end;

procedure TTrSetupForm.OpenFolderClick(Sender : TObject);
begin
  if DirectoryExists(FFolder) then
    ShellExecute(Handle, 'open', PChar(FFolder), nil, nil, SW_SHOWNORMAL);
end;

procedure TTrSetupForm.DeleteAllClick(Sender : TObject);
var Err, S : string;
begin
  S := 'Delete the engine and the transcription model?' + sLineBreak + FFolder + sLineBreak +
    sLineBreak + 'They can be downloaded again at any time.';
  if DirectoryExists(TrVoicesFolder(FFolder)) then
    S := S + sLineBreak + sLineBreak + 'The voice pack of "Find who speaks" is deleted too.';
  if TrMadladInstalled(FFolder) then
    S := S + sLineBreak + sLineBreak + 'The MADLAD model of "Translate with CrispASR" stays; the ' +
      'translation will need the engine again.';
  if not Ask(Handle, S) then
    Exit;
  if not TrDeleteAll(FFolder, Err) then
    Info(Handle, Err, MB_ICONERROR);
  RunCheck;
end;

//------------------------------------------------------------------------------
// Language and track

type
  TTrStartForm = class(TTrBaseForm)
  private
    FIniFilename, FVideo : string;
    FTracks : TArray<TTrAudioTrack>;
    FDurationMs : Int64;
    FTrackChosen : Boolean;
    cbLang, cbTrack : TComboBox;
    cbVoices : TCheckBox;
    lblEngine, lblOut, lblTime, lblVoices : TLabel;
    // 1.0.0: the preset of "Find who speaks"
    FPresets : TArray<string>;
    FDefaultPreset : string;
    FPresetActive : Boolean;
    cbPreset : TComboBox;
    lblPresetCap, lblPresetNote : TLabel;
    btnSetup, btnStart, btnCancel : TButton;
    FVoicesWanted : Boolean; // the box as the user left it (ini)
    procedure BuildControls;
    procedure RefreshState;
    procedure LangChange(Sender : TObject);
    procedure TrackChange(Sender : TObject);
    procedure SetupClick(Sender : TObject);
    procedure VoicesChange(Sender : TObject);
  public
    function LangCode : string;
    function OutFile : string;
    function FindWhoSpeaks : Boolean;
    // '' (no preset: the settings in use)
    function PresetName : string;
  end;

// "SW4_UK_FR" (the name without .ini), or what is used without a preset
function PresetCaption(const Name : string) : string;
begin
  if Name = '' then
    Result := 'none, the settings in use'
  else
    Result := ChangeFileExt(Name, '');
end;

function TTrStartForm.FindWhoSpeaks : Boolean;
begin
  Result := cbVoices.Enabled and cbVoices.Checked;
end;

function TTrStartForm.PresetName : string;
begin
  Result := '';
  if (cbPreset.ItemIndex >= 0) and (cbPreset.ItemIndex <= High(FPresets)) then
    Result := FPresets[cbPreset.ItemIndex];
end;

procedure TTrStartForm.VoicesChange(Sender : TObject);
begin
  if cbVoices.Enabled then
    FVoicesWanted := cbVoices.Checked;
  cbPreset.Enabled := FindWhoSpeaks;
  lblPresetCap.Enabled := cbPreset.Enabled;
end;

// 1.0.1: "Automatic" (first in the list): the engine writes each sentence
// in the language spoken (-l auto). Over a film in French with a part in
// Italian, the Italian came out right where French chosen gave a mix of both,
// and the French stayed the same; pieces shorter than 120 s did worse.
function TTrStartForm.LangCode : string;
begin
  if cbLang.ItemIndex = 0 then
    Result := TR_LANG_AUTO
  else if cbLang.ItemIndex > 0 then
    Result := TR_LANGUAGES[cbLang.ItemIndex - 1].Code
  else
    Result := 'en';
end;

// "mul": the code of the files and players for several languages
function TTrStartForm.OutFile : string;
begin
  if LangCode = TR_LANG_AUTO then
    Result := ChangeFileExt(FVideo, '') + '.mul.transcribed.srt'
  else
    Result := ChangeFileExt(FVideo, '') + '.' + LangCode + '.transcribed.srt';
end;

procedure TTrStartForm.BuildControls;
var Y, LW, i : Integer;
    L : TLabel;
    Ini : TIniFile;
    Last : string;
begin
  Y := Px(12);
  L := AddLabel(Self, Px(12), Y, FW, 'Video: ' + ExtractFileName(FVideo));
  Inc(Y, L.Height + Px(10));
  LW := Px(170);
  L := AddLabel(Self, Px(12), Y + Px(3), LW, 'Language spoken in the video:');
  cbLang := TComboBox.Create(Self);
  cbLang.Parent := Self;
  cbLang.Style := csDropDownList;
  cbLang.DropDownCount := 15;
  cbLang.SetBounds(Px(12) + LW, Y, Px(220), Px(23));
  cbLang.Items.Add(TR_LANG_AUTO_NAME);
  for i := Low(TR_LANGUAGES) to High(TR_LANGUAGES) do
    cbLang.Items.Add(TR_LANGUAGES[i].Name);
  Last := 'en';
  Ini := TIniFile.Create(FIniFilename);
  try
    Last := Ini.ReadString(TR_INI_SECTION, TR_INI_LANGUAGE, 'en');
  finally
    Ini.Free;
  end;
  // Automatic is never the one kept (see TranscribeVideoToVO)
  if TrLanguageIndex(Last) >= 0 then
    cbLang.ItemIndex := TrLanguageIndex(Last) + 1
  else
    cbLang.ItemIndex := TrLanguageIndex('en') + 1;
  cbLang.OnChange := LangChange;
  Inc(Y, Px(28));
  L := AddLabel(Self, Px(12) + LW, Y, FW - LW, 'The model knows these 14 languages only. For ' +
    'a video in several of them, choose Automatic: each sentence comes out in the language spoken. ' +
    'For a video in one language, choose that language: in Automatic, a hard passage, such as ' +
    'shouting, can come out in another language.');
  SetLabelColor(L, GreyColor);
  Inc(Y, L.Height + Px(8));
  L := AddLabel(Self, Px(12), Y + Px(3), LW, 'Audio track:');
  cbTrack := TComboBox.Create(Self);
  cbTrack.Parent := Self;
  cbTrack.Style := csDropDownList;
  cbTrack.SetBounds(Px(12) + LW, Y, FW - LW, Px(23));
  for i := 0 to High(FTracks) do
    cbTrack.Items.Add(TrTrackText(FTracks[i]));
  cbTrack.ItemIndex := TrPickTrack(FTracks, LangCode);
  cbTrack.OnChange := TrackChange;
  Inc(Y, Px(34));
  // 1.0.0: "Find who speaks" (off unless ticked; remembered)
  Ini := TIniFile.Create(FIniFilename);
  try
    FVoicesWanted := Ini.ReadBool(TR_INI_SECTION, TR_INI_VOICES, False);
  finally
    Ini.Free;
  end;
  cbVoices := TCheckBox.Create(Self);
  cbVoices.Parent := Self;
  cbVoices.Caption := 'Find who speaks: two short replies of two people in a row become ' +
    'one subtitle with dashes';
  cbVoices.SetBounds(Px(12), Y, FW, Px(19));
  cbVoices.Checked := FVoicesWanted;
  cbVoices.OnClick := VoicesChange;
  Inc(Y, Px(21));
  lblVoices := AddLabel(Self, Px(30), Y, FW - Px(18), 'X' + sLineBreak + 'X');
  SetLabelColor(lblVoices, GreyColor);
  Inc(Y, lblVoices.Height + Px(6));
  // the preset whose values say when a reply stands alone: the one loaded,
  // else SW4
  lblPresetCap := AddLabel(Self, Px(30), Y + Px(3), LW - Px(18), 'Preset for the timing:');
  cbPreset := TComboBox.Create(Self);
  cbPreset.Parent := Self;
  cbPreset.Style := csDropDownList;
  cbPreset.DropDownCount := 16;
  cbPreset.SetBounds(Px(12) + LW, Y, Px(220), Px(23));
  for i := 0 to High(FPresets) do
    cbPreset.Items.Add(ChangeFileExt(FPresets[i], ''));
  cbPreset.ItemIndex := -1;
  for i := 0 to High(FPresets) do
    if SameText(FPresets[i], FDefaultPreset) then
      cbPreset.ItemIndex := i;
  Inc(Y, Px(27));
  if FPresetActive then
    L := AddLabel(Self, Px(30), Y, FW - Px(18), 'The preset loaded is chosen first. Its minimum ' +
      'duration, blank, maximum duration, speed and scene change zone say when a reply stands alone.')
  else
    L := AddLabel(Self, Px(30), Y, FW - Px(18), 'No preset is loaded: SW4 is chosen by default. ' +
      'Its minimum duration, blank, maximum duration, speed and scene change zone say when a ' +
      'reply stands alone.');
  lblPresetNote := L;
  SetLabelColor(lblPresetNote, GreyColor);
  Inc(Y, lblPresetNote.Height + Px(8));
  lblEngine := AddLabel(Self, Px(12), Y, FW - Px(160), 'X' + sLineBreak + 'X');
  btnSetup := AddButton(Self, 'Engine and model...', Px(150), SetupClick);
  btnSetup.SetBounds(Px(12) + FW - Px(150), Y, Px(150), Px(25));
  Inc(Y, Max(lblEngine.Height, Px(25)) + Px(6));
  lblTime := AddLabel(Self, Px(12), Y, FW, 'X' + sLineBreak + 'X');
  SetLabelColor(lblTime, GreyColor);
  Inc(Y, lblTime.Height + Px(6));
  lblOut := AddLabel(Self, Px(12), Y, FW, 'X' + sLineBreak + 'X' + sLineBreak + 'X');
  Inc(Y, lblOut.Height + Px(10));
  btnCancel := AddButton(Self, 'Cancel', Px(90), nil);
  btnCancel.SetBounds(Px(12) + FW - Px(90), Y, Px(90), Px(25));
  btnCancel.ModalResult := mrCancel;
  btnCancel.Cancel := True;
  btnStart := AddButton(Self, 'Transcribe', Px(110), nil);
  btnStart.SetBounds(btnCancel.Left - Px(116), Y, Px(110), Px(25));
  btnStart.ModalResult := mrOk;
  btnStart.Default := True;
  Inc(Y, Px(25) + Px(12));
  ClientHeight := Y;
  FitScreen;
  RefreshState;
end;

procedure TTrStartForm.RefreshState;
var Folder, S, Est : string;
    V : TTrVariant;
    Ready : Boolean;
begin
  Folder := TrFolder(FIniFilename);
  V := TrInstalledVariant(Folder);
  Ready := TrEngineReady(Folder) and TrModelInstalled(Folder);
  if Ready then
  begin
    S := 'Engine: ' + TrVariantName(V) + '. Model: ' + TR_MODEL_TITLE + '. Ready.';
    SetLabelColor(lblEngine, GoodColor);
  end
  else
  begin
    S := 'Not ready: ';
    if (V <> tvNone) and not TrEngineReady(Folder) then
      S := S + 'the engine must be updated (CrispASR ' + TrEngineVersion(Folder) + ', ' +
        TR_MIN_ENGINE_VERSION + ' or newer is needed) '
    else if V = tvNone then
      S := S + 'the engine ';
    if (not TrEngineReady(Folder)) and not TrModelInstalled(Folder) then
      S := S + 'and ';
    if not TrModelInstalled(Folder) then
      S := S + 'the model (' + TrFormatSize(TR_MODEL_SIZE) + ') ';
    S := S + 'first: "Engine and model...".';
    SetLabelColor(lblEngine, WarnColor);
  end;
  lblEngine.Caption := S;
  Est := '';
  if FDurationMs > 0 then
  begin
    Est := 'Length of the video: ' + FormatDuration(FDurationMs) + '. ';
    if V in [tvCuda, tvCuda13] then
      Est := Est + 'On a recent high-end NVIDIA card this takes about ' + FormatDuration(Max(Int64(5000), FDurationMs div 130)) +
        '.'
    else if V = tvVulkan then
      Est := Est + 'On a recent high-end card with Vulkan this takes about ' +
        FormatDuration(Max(Int64(5000), FDurationMs div 45)) + '.'
    else if V = tvCpuLegacy then
      Est := Est + 'On a recent 8-core processor this takes about ' +
        FormatDuration(FDurationMs * 169 div 100) + ', longer on a smaller one.'
    else if V = tvCpu then
      Est := Est + 'On a recent 8-core processor this takes about ' +
        FormatDuration(FDurationMs * 10 div 74) + ', longer on a smaller one.';
    // 1.0.0: the audio is read from the video first
    if GetDriveType(PChar(IncludeTrailingPathDelimiter(ExtractFileDrive(FVideo)))) = DRIVE_REMOTE then
      Est := Est + ' Reading the video from the network comes on top.';
  end;
  lblTime.Caption := Est;
  // "Find who speaks": only with the voice pack
  if TrVoicesInstalled(Folder) then
  begin
    cbVoices.Enabled := True;
    cbVoices.Checked := FVoicesWanted;
    cbPreset.Enabled := cbVoices.Checked;
    lblPresetCap.Enabled := cbPreset.Enabled;
    lblVoices.Caption := 'Voice prints on the processor: about 8 s (recent) to 1 min 30 (2 slow ' +
      'cores) more for 45 min of video. Only if a reply is too short or too fast alone (preset). ' +
      'Read them again.';
  end
  else
  begin
    cbVoices.Enabled := False;
    cbVoices.Checked := False;
    cbPreset.Enabled := False;
    lblPresetCap.Enabled := False;
    lblVoices.Caption := 'Needs the voice pack (' + TrFormatSize(TR_VOICES_ZIP_SIZE) +
      ', once): "Engine and model...".';
  end;
  lblOut.Caption := 'The VO is written next to the video, then becomes the VO of the project:' +
    sLineBreak + ExtractFileName(OutFile);
  btnStart.Enabled := Ready and (cbTrack.ItemIndex >= 0);
end;

procedure TTrStartForm.LangChange(Sender : TObject);
var i : Integer;
begin
  // The track in that language, unless one was picked by hand.
  if not FTrackChosen then
  begin
    i := TrPickTrack(FTracks, LangCode);
    if i >= 0 then
      cbTrack.ItemIndex := i;
  end;
  RefreshState;
end;

procedure TTrStartForm.TrackChange(Sender : TObject);
begin
  FTrackChosen := True;
  RefreshState;
end;

procedure TTrStartForm.SetupClick(Sender : TObject);
begin
  ShowTranscriptionSetup(FIniFilename);
  RefreshState;
end;

//------------------------------------------------------------------------------
// Progress

type
  TTrProgressForm = class(TTrBaseForm)
  private
    FThread : TTranscribeThread;
    FStartTick : UInt64;
    FCancelAsked : Boolean;
    // The time left: measured from the first piece done (the model is
    // loaded by then), again from zero if the run starts over on the CPU.
    // Counted down between two pieces, from the moment the last one ended.
    FRateStep : TTrStep;
    FRateTick, FLastTick : UInt64;
    FRateMs, FLastMs : Int64;
    FLastDone : Integer;
    lblStep, lblDone, lblElapsed : TLabel;
    pb : TProgressBar;
    btnCancel : TButton;
    tmr : TTimer;
    procedure Poll(Sender : TObject);
    procedure CancelClick(Sender : TObject);
    procedure DoCloseQuery(Sender : TObject; var CanClose : Boolean);
  end;

// Audio lengths: "45 s", "12 min" (in seconds only for a short audio)
function AudioLen(Ms, TotalMs : Int64) : string;
begin
  if TotalMs < 120000 then
    Result := Format('%d s', [Ms div 1000])
  else
    Result := Format('%d min', [Ms div 60000]);
end;

procedure TTrProgressForm.Poll(Sender : TObject);
var S, D : string;
    St : TTrStep;
    DoneMs, TotalMs, Left : Int64;
    Done, Count : Integer;
    Now : UInt64;
    Bar : Boolean;
begin
  Now := GetTickCount64;
  St := FThread.Step;
  D := '';
  Bar := False;
  if (St = tsAudio) and (FThread.ReadPercent >= 0) then
  begin
    // 1.0.0: a video on a network share
    Bar := True;
    pb.Position := FThread.ReadPercent * 10;
    D := Format('%d %% of the video read from the network', [pb.Position div 10]);
  end;
  if St in [tsTranscribe, tsTranscribeCpu] then
  begin
    FThread.GetProgress(DoneMs, TotalMs, Done, Count);
    if St <> FRateStep then
    begin
      FRateStep := St;
      FRateTick := 0;
      FLastDone := 0;
    end;
    if Done > FLastDone then
    begin
      if FRateTick = 0 then
      begin
        FRateTick := Now;
        FRateMs := DoneMs;
      end;
      FLastDone := Done;
      FLastTick := Now;
      FLastMs := DoneMs;
    end;
    if (Count > 1) and (TotalMs > 0) then
    begin
      Bar := True;
      pb.Position := Integer(DoneMs * 1000 div TotalMs);
      D := Format('%s of %s of audio transcribed (%d %%)', [AudioLen(DoneMs, TotalMs),
        AudioLen(TotalMs, TotalMs), DoneMs * 100 div TotalMs]);
      if (FRateTick > 0) and (FLastMs > FRateMs) and (Done < Count) then
      begin
        Left := (TotalMs - FLastMs) * Int64(FLastTick - FRateTick) div (FLastMs - FRateMs) -
          Int64(Now - FLastTick);
        if Left < 60000 then
          D := D + ' - less than a minute left'
        else
          D := D + Format(' - about %d min left', [(Left + 59999) div 60000]);
      end
      else if Done = 0 then
        D := D + ' - loading the model';
    end;
  end;
  if Bar <> (pb.Style = pbstNormal) then
    if Bar then
      pb.Style := pbstNormal
    else
      pb.Style := pbstMarquee;
  if lblDone.Caption <> D then
    lblDone.Caption := D;
  case St of
    tsStarting, tsAudio : S := 'Reading the audio of the video...';
    tsTranscribe :
      if TrVariantIsGpu(FThread.EngineVariant) then
        S := 'Transcribing on the GPU...'
      else
        S := 'Transcribing on the processor (this takes a while)...';
    tsTranscribeCpu : S := 'The GPU run failed: transcribing on the processor (this takes a while)...';
    tsAgain : S := 'Reading again what the engine repeated over and over...';
    tsSubtitles : S := 'Making the subtitles...';
    tsVoices : S := 'Finding who speaks (voice prints on the processor)...';
  else
    S := 'Done.';
  end;
  if FCancelAsked then
    S := 'Stopping...';
  if lblStep.Caption <> S then
    lblStep.Caption := S;
  lblElapsed.Caption := 'Time: ' + FormatDuration(GetTickCount64 - FStartTick);
  if FThread.Finished then
  begin
    tmr.Enabled := False;
    ModalResult := mrOk;
  end;
end;

procedure TTrProgressForm.CancelClick(Sender : TObject);
begin
  FCancelAsked := True;
  btnCancel.Enabled := False;
  FThread.Cancel;
end;

procedure TTrProgressForm.DoCloseQuery(Sender : TObject; var CanClose : Boolean);
begin
  // Closed only when the thread is done (Cancel stops it quickly).
  CanClose := FThread.Finished;
  if not CanClose then
    CancelClick(nil);
end;

function RunWithProgress(T : TTranscribeThread) : Boolean;
var F : TTrProgressForm;
begin
  F := TTrProgressForm.CreateTr(CAPTION_TR, 480);
  try
    F.FThread := T;
    F.lblStep := F.AddLabel(F, Px(12), Px(14), F.FW, 'Reading the audio of the video...');
    F.pb := TProgressBar.Create(F);
    F.pb.Parent := F;
    F.pb.SetBounds(Px(12), Px(40), F.FW, Px(18));
    F.pb.Style := pbstMarquee;
    F.pb.Max := 1000;
    // One line high from the start: the text comes once the first piece is done
    F.lblDone := F.AddLabel(F, Px(12), Px(66), F.FW, ' ');
    F.lblElapsed := F.AddLabel(F, Px(12), Px(94), F.FW - Px(100), 'Time: 0 s');
    F.btnCancel := F.AddButton(F, 'Cancel', Px(90), F.CancelClick);
    F.btnCancel.SetBounds(Px(12) + F.FW - Px(90), Px(90), Px(90), Px(25));
    F.ClientHeight := Px(90) + Px(25) + Px(12);
    F.OnCloseQuery := F.DoCloseQuery;
    F.tmr := TTimer.Create(F);
    F.tmr.Interval := 250;
    F.tmr.OnTimer := F.Poll;
    F.FStartTick := GetTickCount64;
    T.Start;
    F.ShowModal;
    T.WaitFor;
    Result := not T.Cancelled;
  finally
    F.Free;
  end;
end;

//------------------------------------------------------------------------------

function TranscribeVideoToVO(const IniFilename, Video : string; const Presets : TArray<string>;
  const DefaultPreset : string; PresetActive : Boolean; const FitFor : TTrFitFunc;
  out OutFile, Msg : string) : Boolean;
var Preset : string;
    F : TTrStartForm;
    Tracks : TArray<TTrAudioTrack>;
    DurationMs : Int64;
    Err, Lang, Where : string;
    Track : Integer;
    T : TTranscribeThread;
    Ini : TIniFile;
    StartTick : UInt64;
    Wnd : HWND;
    Voices, VoicesWanted : Boolean;
begin
  Result := False;
  OutFile := '';
  Msg := '';
  Wnd := 0;
  if Assigned(Screen.ActiveForm) then
    Wnd := Screen.ActiveForm.Handle;
  if (Trim(Video) = '') or not FileExists(Video) then
  begin
    Info(Wnd, 'The video of the project was not found:' + sLineBreak + Video, MB_ICONWARNING);
    Exit;
  end;
  Screen.Cursor := crHourGlass;
  try
    if not TrListAudioTracks(Video, Tracks, DurationMs, Err) then
    begin
      Screen.Cursor := crDefault;
      Info(Wnd, Err, MB_ICONWARNING);
      Exit;
    end;
  finally
    Screen.Cursor := crDefault;
  end;

  F := TTrStartForm.CreateTr(CAPTION_TR + ' into a VO', 560);
  try
    F.FIniFilename := IniFilename;
    F.FVideo := Video;
    F.FTracks := Tracks;
    F.FDurationMs := DurationMs;
    F.FPresets := Presets;
    F.FDefaultPreset := DefaultPreset;
    F.FPresetActive := PresetActive;
    F.BuildControls;
    if F.ShowModal <> mrOk then
      Exit;
    Lang := F.LangCode;
    Track := Tracks[F.cbTrack.ItemIndex].Index;
    OutFile := F.OutFile;
    Voices := F.FindWhoSpeaks;
    VoicesWanted := F.FVoicesWanted;
    Preset := F.PresetName;
  finally
    F.Free;
  end;
  Ini := TIniFile.Create(IniFilename);
  try
    // 1.0.1: Automatic is chosen for one video at a time: the next
    // transcription starts again on the last language chosen
    if Lang <> TR_LANG_AUTO then
      Ini.WriteString(TR_INI_SECTION, TR_INI_LANGUAGE, Lang);
    Ini.WriteBool(TR_INI_SECTION, TR_INI_VOICES, VoicesWanted);
  except
  end;
  Ini.Free;

  if FileExists(OutFile) then
    if not Ask(Wnd, OutFile + sLineBreak + 'already exists. Replace it?') then
      Exit;

  StartTick := GetTickCount64;
  T := TTranscribeThread.Create(Video, TrFolder(IniFilename), Lang, OutFile, Track, Voices);
  if Voices then
    T.Fit := FitFor(Preset);
  try
    if not RunWithProgress(T) then
      Exit; // cancelled: nothing written
    if not T.Succeeded then
    begin
      Info(Wnd, 'The transcription failed.' + sLineBreak + sLineBreak + T.ErrorText, MB_ICONERROR);
      Exit;
    end;
    if T.UsedGpu then
      Where := 'on the GPU'
    else
      Where := 'on the processor';
    Msg := Format('%d subtitles (%d words), transcribed %s in %s.',
      [T.CueCount, T.WordCount, Where, FormatDuration(GetTickCount64 - StartTick)]);
    // 1.0.0: the figures of the transcription, and of "Find who speaks"
    Msg := Msg + sLineBreak + sLineBreak + Format('Transcription (%s): %d subtitles, %d of them ' +
      'under 1 s.', [FormatDuration(T.TranscribeMs), T.CueCountBefore, T.ShortBefore]);
    if T.LoopCount > 0 then
      Msg := Msg + sLineBreak + Format('Passages where the engine repeated the same thing over ' +
        'and over, read again: %d.', [T.LoopCount]);
    if Voices and T.VoicesDone then
      Msg := Msg + sLineBreak + Format('Find who speaks (%s, preset %s): %d %s told apart, ' +
        '%d %s with dashes (two short replies of two people in one subtitle, one of them too short or ' +
        'too fast alone), %d %s left apart (both replies stand alone). Now %d subtitles, %d of ' +
        'them under 1 s.', [FormatDuration(T.VoicesMs), PresetCaption(Preset), T.SpeakerCount,
        IfThen(T.SpeakerCount = 1, 'voice', 'voices'), T.DialogueCount,
        IfThen(T.DialogueCount = 1, 'dialogue', 'dialogues'),
        T.BothFitCount, IfThen(T.BothFitCount = 1, 'pair', 'pairs'), T.CueCount, T.ShortAfter])
    else if Voices then
      Msg := Msg + sLineBreak + 'Find who speaks did not run, the VO has no dialogues: ' +
        T.VoicesError;
    if T.FellBackToCpu then
      Msg := Msg + sLineBreak + 'The GPU run failed: it was run again on the processor. ' +
        'Engine and model... > Check again tells why.'
    else if TrVariantIsGpu(T.EngineVariant) and not T.UsedGpu then
      Msg := Msg + sLineBreak + 'The GPU engine did not use the card: Engine and model... > ' +
        'Check again tells why.';
    if Voices and T.VoicesDone and (T.DialogueCount > 0) then
    begin
      if T.DialogueCount = 1 then
        Msg := Msg + sLineBreak + IfThen(T.SureCount = 1, 'This dialogue is sure (two voices far apart in pitch).',
          'This dialogue is to check: Edit > Check the dialogues of the VO...')
      else
        Msg := Msg + sLineBreak + Format('Of the %d dialogues, %d %s sure (two voices far apart in pitch) ' +
          'and %d to check: Edit > Check the dialogues of the VO...', [T.DialogueCount, T.SureCount,
          IfThen(T.SureCount = 1, 'is', 'are'), T.DialogueCount - T.SureCount]);
    end;
    Msg := Msg + sLineBreak + sLineBreak + 'It is a draft: read it again. Names can be misspelled, ' +
      'songs are transcribed, ' + IfThen(Lang = TR_LANG_AUTO, 'a passage can come out in the wrong language',
      'passages in another language come out wrong') + ', and short ' +
      'exclamations can be missing.' + sLineBreak + sLineBreak + 'The VO is:' + sLineBreak + OutFile;
    Result := True;
  finally
    T.Free;
  end;
end;

//------------------------------------------------------------------------------
// 1.0.0: Check the dialogues of the VO

type
  TTrDialogsForm = class(TTrBaseForm)
  private
    FVOFile : string;
    FItems : TArray<TTrDialogItem>;
    FRows : TArray<Integer>; // index in FItems of each row of the list
    FPlay : TTrPlayProc;
    FVOChanged : TProc; // the VO file was changed
    FNotSaved : Boolean; // what was decided could not be written yet
    lblHead, lblNote, lblNow : TLabel;
    memNow : TMemo; // the selected dialogue, as it is in the VO
    cbShowSure : TCheckBox;
    lvList : TListView;
    btnPlay, btnTwo, btnOne, btnAccept, btnClose : TButton;
    procedure BuildControls;
    procedure Fill(SelectItem : Integer);
    procedure RefreshHead;
    procedure RefreshNow;
    function Current : Integer;
    function StateText(const It : TTrDialogItem) : string;
    procedure SaveItems;
    procedure DlgCloseQuery(Sender : TObject; var CanClose : Boolean);
    procedure SelectNextToCheck(From : Integer);
    procedure ShowSureClick(Sender : TObject);
    procedure PlayClick(Sender : TObject);
    procedure TwoClick(Sender : TObject);
    procedure OneClick(Sender : TObject);
    procedure AcceptClick(Sender : TObject);
    procedure ListDblClick(Sender : TObject);
    procedure ListKeyDown(Sender : TObject; var Key : Word; Shift : TShiftState);
    procedure ListSelect(Sender : TObject; Item : TListItem; Selected : Boolean);
  end;

function TTrDialogsForm.StateText(const It : TTrDialogItem) : string;
begin
  case It.State of
    tdsTwoPeople : Result := 'Two people';
    tdsOnePerson : Result := 'One person';
  else
    if It.Sure then
      Result := 'Sure: two people'
    else
      Result := 'To check (now: two people)';
  end;
end;

procedure TTrDialogsForm.BuildControls;
var Y, X : Integer;
begin
  Y := Px(12);
  lblHead := AddLabel(Self, Px(12), Y, FW, '-');
  RefreshHead;
  Inc(Y, lblHead.Height + Px(6));
  cbShowSure := TCheckBox.Create(Self);
  cbShowSure.Parent := Self;
  cbShowSure.Caption := 'Show the sure ones too (two voices far apart in pitch)';
  cbShowSure.SetBounds(Px(12), Y, FW, Px(20));
  cbShowSure.OnClick := ShowSureClick;
  Inc(Y, Px(26));
  lvList := TListView.Create(Self);
  lvList.Parent := Self;
  lvList.ViewStyle := vsReport;
  lvList.ReadOnly := True;
  lvList.RowSelect := True;
  lvList.HideSelection := False;
  lvList.SetBounds(Px(12), Y, FW, Px(260));
  with lvList.Columns.Add do begin Caption := 'Time'; Width := Px(80); end;
  with lvList.Columns.Add do begin Caption := 'First reply'; Width := Px(215); end;
  with lvList.Columns.Add do begin Caption := 'Second reply'; Width := Px(215); end;
  with lvList.Columns.Add do begin Caption := 'Who speaks'; Width := FW - Px(80 + 215 + 215 + 24); end;
  lvList.OnDblClick := ListDblClick;
  lvList.OnKeyDown := ListKeyDown;
  lvList.OnSelectItem := ListSelect;
  Inc(Y, lvList.Height + Px(8));
  // how the selected one is now: one subtitle with dashes, or two without
  lblNow := AddLabel(Self, Px(12), Y, FW, '-');
  Inc(Y, lblNow.Height + Px(2));
  memNow := TMemo.Create(Self);
  memNow.Parent := Self;
  memNow.ReadOnly := True;
  memNow.TabStop := False;
  memNow.WordWrap := False;
  memNow.SetBounds(Px(12), Y, FW, WrappedHeight(Font, 'X'#13#10'X', FW) + Px(10));
  Inc(Y, memNow.Height + Px(8));
  X := Px(12);
  btnPlay := AddButton(Self, 'Play', Px(90), PlayClick);
  btnPlay.SetBounds(X, Y, Px(90), Px(25));
  Inc(X, Px(98));
  btnTwo := AddButton(Self, 'Two people', Px(110), TwoClick);
  btnTwo.SetBounds(X, Y, Px(110), Px(25));
  Inc(X, Px(118));
  btnOne := AddButton(Self, 'One person', Px(110), OneClick);
  btnOne.SetBounds(X, Y, Px(110), Px(25));
  btnClose := AddButton(Self, 'Close', Px(90), nil);
  btnClose.ModalResult := mrOk;
  btnClose.Cancel := True;
  btnClose.SetBounds(Px(12) + FW - Px(90), Y, Px(90), Px(25));
  btnAccept := AddButton(Self, 'Accept all as they are', Px(170), AcceptClick);
  btnAccept.SetBounds(btnClose.Left - Px(178), Y, Px(170), Px(25));
  Inc(Y, Px(33));
  lblNote := AddLabel(Self, Px(12), Y, FW, 'Play (or Enter, or a double-click) goes to the dialogue and plays it. ' +
    'Two people keeps the dashes. One person makes it two subtitles again in the VO file (Two people ' +
    'puts it back). Accept all as they are: the dialogues left to check are kept, without checking ' +
    'them. What is decided is kept next to the VO: the check can be stopped and taken up later.');
  SetLabelColor(lblNote, GreyColor);
  ClientHeight := lblNote.Top + lblNote.Height + Px(12);
end;

procedure TTrDialogsForm.RefreshHead;
var Sure, Done, i : Integer;
begin
  Sure := 0;
  Done := 0;
  for i := 0 to High(FItems) do
    if FItems[i].State <> tdsToCheck then
      Inc(Done)
    else if FItems[i].Sure then
      Inc(Sure);
  SetText(lblHead, Format('Dialogues made by Find who speaks whose two voices are close in pitch: ' +
    'one person may have been taken for two. Listen to each one and say who speaks. %d to check, %d ' +
    'checked, %d sure (two voices far apart in pitch: not shown unless the box is ticked).',
    [TrDialogsToCheck(FItems), Done, Sure]));
end;

procedure TTrDialogsForm.RefreshNow;
var i : Integer;

  function Times(StartMs, StopMs : Integer) : string;
  begin
    Result := TimeMsToString(StartMs, ',') + ' --> ' + TimeMsToString(StopMs, ',');
  end;

begin
  i := Current;
  if i < 0 then
  begin
    SetText(lblNow, 'In the VO now:');
    memNow.Text := '';
  end
  else if FItems[i].State = tdsOnePerson then
  begin
    SetText(lblNow, 'In the VO now: one person, two subtitles without dashes');
    memNow.Text := Times(FItems[i].AStartMs, FItems[i].AStopMs) + '   ' + FItems[i].AText + #13#10 +
      Times(FItems[i].BStartMs, FItems[i].BStopMs) + '   ' + FItems[i].BText;
  end
  else
  begin
    SetText(lblNow, 'In the VO now: two people, one subtitle with dashes (' +
      Times(FItems[i].AStartMs, FItems[i].BStopMs) + ')');
    memNow.Text := '- ' + FItems[i].AText + #13#10 + '- ' + FItems[i].BText;
  end;
end;

procedure TTrDialogsForm.Fill(SelectItem : Integer);
var i : Integer;
    LI : TListItem;
begin
  lvList.Items.BeginUpdate;
  try
    lvList.Items.Clear;
    FRows := nil;
    for i := 0 to High(FItems) do
    begin
      if FItems[i].Sure and (FItems[i].State = tdsToCheck) and not cbShowSure.Checked then
        Continue;
      LI := lvList.Items.Add;
      LI.Caption := TimeMsToString(FItems[i].AStartMs, ',');
      LI.SubItems.Add(FItems[i].AText);
      LI.SubItems.Add(FItems[i].BText);
      LI.SubItems.Add(StateText(FItems[i]));
      FRows := FRows + [i];
      if i = SelectItem then
      begin
        LI.Selected := True;
        LI.Focused := True;
      end;
    end;
  finally
    lvList.Items.EndUpdate;
  end;
  if Assigned(lvList.Selected) then
    lvList.Selected.MakeVisible(False);
  RefreshHead;
  RefreshNow;
end;

function TTrDialogsForm.Current : Integer;
begin
  Result := -1;
  if Assigned(lvList.Selected) and (lvList.Selected.Index <= High(FRows)) then
    Result := FRows[lvList.Selected.Index];
end;

procedure TTrDialogsForm.SaveItems;
var Err : string;
begin
  if TrWriteDialogs(TrDialogsFile(FVOFile), FItems, Err) then
    FNotSaved := False
  else
  begin
    // said once: what is decided stays in the window, and is written with the
    // next decision or when the window closes
    if not FNotSaved then
      Info(Handle, Err + #13#10#13#10 + 'What you decide is kept while this window is open. VSS tries ' +
        'to write it again at each decision, and when the window closes.', MB_ICONWARNING, CAPTION_DLG);
    FNotSaved := True;
  end;
end;

procedure TTrDialogsForm.DlgCloseQuery(Sender : TObject; var CanClose : Boolean);
var Err : string;
begin
  while FNotSaved do
  begin
    if TrWriteDialogs(TrDialogsFile(FVOFile), FItems, Err) then
      FNotSaved := False
    else if MessageBoxW(Handle, PWideChar(WideString(Err + #13#10#13#10 + 'Try again? (Cancel: the ' +
      'window closes, and what was decided since then will have to be decided again. The VO itself ' +
      'is right.)')), PWideChar(WideString(CAPTION_DLG)), MB_RETRYCANCEL or MB_ICONWARNING) <> IDRETRY then
      Break;
  end;
end;

// the next dialogue to check after From (else the first one, else From)
procedure TTrDialogsForm.SelectNextToCheck(From : Integer);
var i, Found : Integer;
begin
  Found := -1;
  for i := From + 1 to High(FItems) do
    if not FItems[i].Sure and (FItems[i].State = tdsToCheck) then
    begin
      Found := i;
      Break;
    end;
  if Found < 0 then
    for i := 0 to From do
      if not FItems[i].Sure and (FItems[i].State = tdsToCheck) then
      begin
        Found := i;
        Break;
      end;
  if Found < 0 then
    Found := From;
  Fill(Found);
end;

procedure TTrDialogsForm.ShowSureClick(Sender : TObject);
begin
  Fill(Current);
end;

procedure TTrDialogsForm.PlayClick(Sender : TObject);
var i : Integer;
begin
  i := Current;
  if (i >= 0) and Assigned(FPlay) then
    FPlay(FItems[i].AStartMs, FItems[i].BStopMs);
end;

procedure TTrDialogsForm.TwoClick(Sender : TObject);
var i : Integer;
    Err : string;
begin
  i := Current;
  if i < 0 then
    Exit;
  if FItems[i].State = tdsOnePerson then
  begin
    if not TrApplyDialog(FVOFile, FItems[i], False, Err) then
    begin
      Info(Handle, Err, MB_ICONWARNING, CAPTION_DLG);
      Exit;
    end;
    FVOChanged();
  end;
  FItems[i].State := tdsTwoPeople;
  SaveItems;
  SelectNextToCheck(i);
end;

procedure TTrDialogsForm.OneClick(Sender : TObject);
var i : Integer;
    Err : string;
begin
  i := Current;
  if i < 0 then
    Exit;
  if FItems[i].State <> tdsOnePerson then
  begin
    if not TrApplyDialog(FVOFile, FItems[i], True, Err) then
    begin
      Info(Handle, Err, MB_ICONWARNING, CAPTION_DLG);
      Exit;
    end;
    FVOChanged();
  end;
  FItems[i].State := tdsOnePerson;
  SaveItems;
  SelectNextToCheck(i);
end;

procedure TTrDialogsForm.AcceptClick(Sender : TObject);
var i, n : Integer;
begin
  n := TrDialogsToCheck(FItems);
  if n > 0 then
  begin
    if not Ask(Handle, Format('Keep the %d dialogues left to check as they are, without checking them?',
      [n]), CAPTION_DLG) then
      Exit;
    for i := 0 to High(FItems) do
      if not FItems[i].Sure and (FItems[i].State = tdsToCheck) then
        FItems[i].State := tdsTwoPeople;
    SaveItems;
  end;
  ModalResult := mrOk;
end;

procedure TTrDialogsForm.ListDblClick(Sender : TObject);
begin
  PlayClick(nil);
end;

procedure TTrDialogsForm.ListKeyDown(Sender : TObject; var Key : Word; Shift : TShiftState);
begin
  if Key = VK_RETURN then
  begin
    PlayClick(nil);
    Key := 0;
  end;
end;

procedure TTrDialogsForm.ListSelect(Sender : TObject; Item : TListItem; Selected : Boolean);
begin
  btnPlay.Enabled := Current >= 0;
  btnTwo.Enabled := Current >= 0;
  btnOne.Enabled := Current >= 0;
  RefreshNow;
end;

procedure CheckVODialogues(const VOFile : string; const Play : TTrPlayProc; const VOChanged : TProc);
var F : TTrDialogsForm;
    Items : TArray<TTrDialogItem>;
begin
  if not TrReadDialogs(TrDialogsFile(VOFile), Items) or (Length(Items) = 0) then
  begin
    Info(Application.MainForm.Handle, 'This VO has no dialogues made by Find who speaks to check (they are kept in ' +
      ExtractFileName(TrDialogsFile(VOFile)) + ', next to the VO, when it is transcribed with ' +
      '"Find who speaks").', MB_ICONINFORMATION, CAPTION_DLG);
    Exit;
  end;
  F := TTrDialogsForm.CreateTr(CAPTION_DLG, 720);
  try
    F.FVOFile := VOFile;
    F.FItems := Items;
    F.FPlay := Play;
    F.FVOChanged := VOChanged;
    F.BuildControls;
    F.OnCloseQuery := F.DlgCloseQuery;
    F.SelectNextToCheck(-1);
    F.ListSelect(nil, nil, False);
    F.FitScreen;
    F.ShowModal;
  finally
    F.Free;
  end;
end;

end.
