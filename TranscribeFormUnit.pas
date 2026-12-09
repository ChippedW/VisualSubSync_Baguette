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
function TranscribeVideoToVO(const IniFilename, Video : string;
  out OutFile, Msg : string) : Boolean;

implementation

uses
  Winapi.ShellAPI, System.IniFiles, System.Math, Vcl.Themes, Vcl.Dialogs,
  GlobalUnit, CrispASRUnit, CrispASRDownloadUnit,
  CrispASRDownloadFormUnit, CrispASRVariantFormUnit, CrispASRSettingsFormUnit;

const
  CAPTION_TR = 'Transcribe the audio';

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

function Ask(Wnd : HWND; const Text : string) : Boolean;
begin
  Result := MessageBoxW(Wnd, PWideChar(WideString(Text)), PWideChar(WideString(CAPTION_TR)),
    MB_YESNO or MB_ICONQUESTION) = IDYES;
end;

procedure Info(Wnd : HWND; const Text : string; Icon : UINT = MB_ICONINFORMATION);
begin
  MessageBoxW(Wnd, PWideChar(WideString(Text)), PWideChar(WideString(CAPTION_TR)), MB_OK or Icon);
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
    gbPc, gbEngine, gbModel : TGroupBox;
    mmPc : TMemo;
    btnCheck : TButton;
    rbVar : array[tvCpu..tvCuda13] of TRadioButton;
    lblVarState : TLabel;
    shpEngine, shpModel : TShape;
    lblEngineState, lblModelInfo, lblModelState, lblFolder, lblNote : TLabel;
    btnEngine, btnEngineDelete, btnModel, btnModelDelete, btnOpenFolder,
    btnDeleteAll, btnClose : TButton;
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
        'memory, a driver for CUDA 12. About 20 seconds for a 45-minute episode (RTX 4090, ' +
        'measured). ' + Dl + ' (about 1.1 GB once unpacked).';
    tvCuda13 :
      Result := 'NVIDIA card of the GeForce RTX 20 series (2018) or newer, 4 GB of video ' +
        'memory, a driver for CUDA 13 (version 580 or newer). As fast as CUDA 12, the same text (measured on an RTX 4090). ' + Dl +
        ' (about 790 MB once unpacked).';
    tvVulkan :
      Result := 'A graphics card of any brand with 4 GB of its own memory, through Vulkan ' +
        '(installed with the driver of the card). About 1 minute for a 45-minute episode on an RTX 4090 (measured): twice the time of CUDA on the same card. ' + Dl +
        ' (about 100 MB once unpacked).';
    tvCpu :
      Result := 'Any PC whose processor has AVX2 (most PCs since 2013-2015). About 6 minutes ' +
        'for a 45-minute episode on an 8-core processor (i7-14700, measured), longer on a ' +
        'smaller one; about 4.5 GB of memory. ' + Dl + ' (about 23 MB once unpacked).';
    tvCpuLegacy :
      Result := 'For an older processor, without AVX2. Much slower: about 1 h 15 min for a 45-minute ' +
        'episode on an 8-core processor (i7-14700, measured), 13 times the CPU one. ' + Dl +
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
  S := S + '. Tested on English series: fewer than 3 words out of 100 wrong; songs and ' +
    'passages in another language come out wrong. The VO it makes is a draft to read again.';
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
  btnDeleteAll.Enabled := (V <> tvNone) or FileExists(TrModelFile(FFolder));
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
    lblEngine, lblOut, lblTime : TLabel;
    btnSetup, btnStart, btnCancel : TButton;
    procedure BuildControls;
    procedure RefreshState;
    procedure LangChange(Sender : TObject);
    procedure TrackChange(Sender : TObject);
    procedure SetupClick(Sender : TObject);
  public
    function LangCode : string;
    function OutFile : string;
  end;

function TTrStartForm.LangCode : string;
begin
  if cbLang.ItemIndex >= 0 then
    Result := TR_LANGUAGES[cbLang.ItemIndex].Code
  else
    Result := 'en';
end;

function TTrStartForm.OutFile : string;
begin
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
  cbLang.DropDownCount := 14;
  cbLang.SetBounds(Px(12) + LW, Y, Px(220), Px(23));
  for i := Low(TR_LANGUAGES) to High(TR_LANGUAGES) do
    cbLang.Items.Add(TR_LANGUAGES[i].Name);
  Last := 'en';
  Ini := TIniFile.Create(FIniFilename);
  try
    Last := Ini.ReadString(TR_INI_SECTION, TR_INI_LANGUAGE, 'en');
  finally
    Ini.Free;
  end;
  cbLang.ItemIndex := Max(0, TrLanguageIndex(Last));
  if TrLanguageIndex(Last) < 0 then
    cbLang.ItemIndex := TrLanguageIndex('en');
  cbLang.OnChange := LangChange;
  Inc(Y, Px(28));
  L := AddLabel(Self, Px(12) + LW, Y, FW - LW, 'The model knows these 14 languages only. Mixed ' +
    'passages in another language come out wrong.');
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
      // Measured from the click to the VO (0.9.6, with the pieces): 21 s
      // for 45 min on the GPU, 6 min 03 s on the CPU
      Est := Est + 'On an RTX 4090 this takes about ' + FormatDuration(Max(Int64(5000), FDurationMs div 130)) +
        '.'
    else if V = tvVulkan then
      Est := Est + 'On an RTX 4090 with Vulkan this takes about ' +
        FormatDuration(Max(Int64(5000), FDurationMs div 45)) + '.'
    else if V = tvCpuLegacy then
      Est := Est + 'On an 8-core processor (i7-14700) this takes about ' +
        FormatDuration(FDurationMs * 169 div 100) + ', longer on a smaller one.'
    else if V = tvCpu then
      Est := Est + 'On an 8-core processor (i7-14700) this takes about ' +
        FormatDuration(FDurationMs * 10 div 74) + ', longer on a smaller one.';
  end;
  lblTime.Caption := Est;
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
    tsSubtitles : S := 'Making the subtitles...';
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

function TranscribeVideoToVO(const IniFilename, Video : string;
  out OutFile, Msg : string) : Boolean;
var F : TTrStartForm;
    Tracks : TArray<TTrAudioTrack>;
    DurationMs : Int64;
    Err, Lang, Where : string;
    Track : Integer;
    T : TTranscribeThread;
    Ini : TIniFile;
    StartTick : UInt64;
    Wnd : HWND;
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
    F.BuildControls;
    if F.ShowModal <> mrOk then
      Exit;
    Lang := F.LangCode;
    Track := Tracks[F.cbTrack.ItemIndex].Index;
    OutFile := F.OutFile;
  finally
    F.Free;
  end;
  Ini := TIniFile.Create(IniFilename);
  try
    Ini.WriteString(TR_INI_SECTION, TR_INI_LANGUAGE, Lang);
  except
  end;
  Ini.Free;

  if FileExists(OutFile) then
    if not Ask(Wnd, OutFile + sLineBreak + 'already exists. Replace it?') then
      Exit;

  StartTick := GetTickCount64;
  T := TTranscribeThread.Create(Video, TrFolder(IniFilename), Lang, OutFile, Track);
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
    if T.FellBackToCpu then
      Msg := Msg + sLineBreak + 'The GPU run failed: it was run again on the processor. ' +
        'Engine and model... > Check again tells why.'
    else if TrVariantIsGpu(T.EngineVariant) and not T.UsedGpu then
      Msg := Msg + sLineBreak + 'The GPU engine did not use the card: Engine and model... > ' +
        'Check again tells why.';
    Msg := Msg + sLineBreak + sLineBreak + 'It is a draft: read it again. Names can be misspelled, ' +
      'songs are transcribed, passages in another language come out wrong, and short ' +
      'exclamations can be missing.' + sLineBreak + sLineBreak + 'The VO is:' + sLineBreak + OutFile;
    Result := True;
  finally
    T.Free;
  end;
end;

end.
