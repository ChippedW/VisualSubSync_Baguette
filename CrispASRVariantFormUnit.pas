unit CrispASRVariantFormUnit;

// FEATURE: "Which CrispASR to download?" (Antonis+Trias, 13/11/2026).
// One window with the five builds instead of Subtitle Edit's chain of
// questions. Explanations in grey, "(recommended for this PC)" in blue,
// and - only when needed - a note in orange. Colours are lighter on a dark
// theme.
// 0.9.6: the same check of the PC as "Transcribe the audio" (one CrispASR
// for both): the build recommended for this PC is selected first (unless
// one is installed), a build this PC cannot run is greyed out and the note
// says why.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, TranscribeUnit;

type
  TCrispASRVariantForm = class(TForm)
    lblTitle: TLabel;
    rbCpu: TRadioButton;
    lblCpuRecommended: TLabel;
    lblCpuInfo: TLabel;
    rbCpuLegacy: TRadioButton;
    lblCpuLegacyInfo: TLabel;
    rbVulkan: TRadioButton;
    lblVulkanInfo: TLabel;
    rbCuda12: TRadioButton;
    lblCuda12Info: TLabel;
    rbCuda13: TRadioButton;
    lblCuda13Info: TLabel;
    lblWarning: TLabel;
    btnDownload: TButton;
    btnCancel: TButton;
    procedure FormCreate(Sender: TObject);
    procedure VariantClick(Sender: TObject);
  private
    FPc : TTrPcInfo;
    FInstalled : string;
    procedure ApplyColors;
    procedure Prepare(const Installed : string);
    function RadioOf(const Variant : string) : TRadioButton;
    procedure UpdateWarning;
    function SelectedVariant : string;
    procedure SelectVariant(const Variant : string);
  public
    // Variant in: the installed build ('' if none), selected first when
    // this PC can run it, else the recommended one; out: the chosen one.
    class function Execute(var Variant : string) : Boolean;
  end;

// True when the active VSS theme has a dark background.
function CrispIsDarkTheme : Boolean;

implementation

{$R *.dfm}

uses
  Vcl.Themes, CrispASRDownloadUnit;

function CrispIsDarkTheme : Boolean;
var C : TColor;
    RgbValue : Cardinal;
begin
  if StyleServices.Enabled then
    C := StyleServices.GetSystemColor(clBtnFace)
  else
    C := clBtnFace;
  RgbValue := ColorToRGB(C);
  // perceived brightness, 0..255
  Result := ((GetRValue(RgbValue) * 299 + GetGValue(RgbValue) * 587 +
    GetBValue(RgbValue) * 114) div 1000) < 128;
end;

procedure SetLabelColor(L : TLabel; Color : TColor);
begin
  // Without this the VCL theme would paint every label in its own colour.
  L.StyleElements := L.StyleElements - [seFont];
  L.Font.Color := Color;
end;

//------------------------------------------------------------------------------

class function TCrispASRVariantForm.Execute(var Variant : string) : Boolean;
var F : TCrispASRVariantForm;
begin
  F := TCrispASRVariantForm.Create(Application);
  try
    F.Prepare(Variant);
    F.UpdateWarning;
    Result := F.ShowModal = mrOk;
    if Result then
      Variant := F.SelectedVariant;
  finally
    F.Free;
  end;
end;

procedure TCrispASRVariantForm.FormCreate(Sender: TObject);
begin
  ApplyColors;
end;

procedure TCrispASRVariantForm.ApplyColors;
var Grey, Blue, Orange : TColor;
begin
  if StyleServices.Enabled then
    Grey := StyleServices.GetSystemColor(clGrayText)
  else
    Grey := clGrayText;
  if CrispIsDarkTheme then
  begin
    Blue := $00FFB366;   // RGB(102, 179, 255)
    Orange := $004DA6FF; // RGB(255, 166, 77)
  end
  else
  begin
    Blue := $00993300;   // RGB(0, 51, 153)
    Orange := $00005AC4; // RGB(196, 90, 0)
  end;
  SetLabelColor(lblCpuInfo, Grey);
  SetLabelColor(lblCpuLegacyInfo, Grey);
  SetLabelColor(lblVulkanInfo, Grey);
  SetLabelColor(lblCuda12Info, Grey);
  SetLabelColor(lblCuda13Info, Grey);
  SetLabelColor(lblCpuRecommended, Blue);
  SetLabelColor(lblWarning, Orange);
end;

function TCrispASRVariantForm.RadioOf(const Variant : string) : TRadioButton;
begin
  if SameText(Variant, 'cpu-legacy') then Result := rbCpuLegacy
  else if SameText(Variant, 'vulkan') then Result := rbVulkan
  else if SameText(Variant, 'cuda') then Result := rbCuda12
  else if SameText(Variant, 'cuda13') then Result := rbCuda13
  else Result := rbCpu;
end;

procedure TCrispASRVariantForm.Prepare(const Installed : string);

  function Info(V : TTrVariant; const Text : string) : string;
  begin
    Result := Text + ' Download: ' + TrFormatSize(TrVariantZipSize(V)) + '.';
  end;

var V : TTrVariant;
    Best : string;
    R : TRadioButton;
    T, W : string;
begin
  Screen.Cursor := crHourGlass;
  try
    FPc := TrCheckPc('');
  finally
    Screen.Cursor := crDefault;
  end;
  FInstalled := Installed;
  lblCpuInfo.Caption := Info(tvCpu, 'Processors with AVX2 (most PCs since 2013-2015). No ' +
    'special drivers needed.');
  lblCpuLegacyInfo.Caption := Info(tvCpuLegacy, 'For older processors without AVX2. Slower.');
  lblVulkanInfo.Caption := Info(tvVulkan, 'A graphics card of any brand (AMD, Intel, NVIDIA) ' +
    'with 4 GB of its own memory and an up-to-date driver. If it fails, VSS uses the processor.');
  lblCuda12Info.Caption := Info(tvCuda, 'NVIDIA card of the GeForce GTX 10 series (2016) or ' +
    'newer, 4 GB of video memory, a driver for CUDA 12. If it fails, VSS uses the processor.');
  lblCuda13Info.Caption := Info(tvCuda13, 'NVIDIA card of the GeForce RTX 20 series (2018) or ' +
    'newer, a driver for CUDA 13 (version 580 or newer). If it fails, VSS uses the processor.');
  for V := tvCpu to tvCuda13 do
  begin
    R := RadioOf(TrVariantId(V));
    R.Enabled := TrVariantPossible(FPc, V, T, W) or SameText(TrVariantId(V), Installed);
  end;
  Best := TrVariantId(TrBestVariant(FPc));
  R := RadioOf(Best);
  lblCpuRecommended.Caption := '(recommended for this PC)';
  lblCpuRecommended.Top := R.Top + 2;
  if (Installed <> '') and RadioOf(Installed).Enabled and
     TrVariantPossible(FPc, TrVariantFromId(Installed), T, W) then
    SelectVariant(Installed)
  else
    SelectVariant(Best);
end;

function TCrispASRVariantForm.SelectedVariant : string;
begin
  if rbCpuLegacy.Checked then Result := 'cpu-legacy'
  else if rbVulkan.Checked then Result := 'vulkan'
  else if rbCuda12.Checked then Result := 'cuda'
  else if rbCuda13.Checked then Result := 'cuda13'
  else Result := 'cpu';
end;

procedure TCrispASRVariantForm.SelectVariant(const Variant : string);
begin
  if SameText(Variant, 'cpu-legacy') then rbCpuLegacy.Checked := True
  else if SameText(Variant, 'vulkan') then rbVulkan.Checked := True
  else if SameText(Variant, 'cuda') then rbCuda12.Checked := True
  else if SameText(Variant, 'cuda13') then rbCuda13.Checked := True
  else rbCpu.Checked := True;
end;

procedure TCrispASRVariantForm.UpdateWarning;
var S, T, W : string;
begin
  S := '';
  if not TrVariantPossible(FPc, TrVariantFromId(SelectedVariant), T, W) then
    S := #9888 + ' This PC: ' + T
  else if W <> '' then
    S := #9888 + ' ' + W;
  lblWarning.Caption := S;
  lblWarning.Visible := S <> '';
  btnDownload.Enabled := TrVariantPossible(FPc, TrVariantFromId(SelectedVariant), T, W);
end;

procedure TCrispASRVariantForm.VariantClick(Sender: TObject);
begin
  UpdateWarning;
end;

end.
