unit CrispASRVariantFormUnit;

// FEATURE: "Which CrispASR to download?" (Antonis+Trias, 13/11/2026).
// One window with the five builds instead of Subtitle Edit's chain of
// questions; CPU - Standard is the default. Explanations in grey,
// "(recommended)" in blue, and - only when needed - a note in orange:
// the processor has no AVX2 (Standard may not start), or Vulkan was not
// found. Colours are lighter on a dark theme.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls;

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
    procedure ApplyColors;
    procedure UpdateWarning;
    function SelectedVariant : string;
    procedure SelectVariant(const Variant : string);
  public
    // Variant in: the build to select first; out: the chosen one.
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
    F.SelectVariant(Variant);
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
var S : string;
begin
  S := '';
  if rbCpu.Checked and (CrispCpuAvx2State = avx2No) then
    S := #9888 + ' Your processor does not seem to support AVX2, so the ' +
      'Standard version may not start. CPU - Legacy is recommended.'
  else if rbVulkan.Checked and not CrispVulkanInstalled then
    S := #9888 + ' Vulkan was not found on this computer. Update your ' +
      'graphics driver (or install the Vulkan runtime from vulkan.lunarg.com) ' +
      'before choosing this version.';
  lblWarning.Caption := S;
  lblWarning.Visible := S <> '';
end;

procedure TCrispASRVariantForm.VariantClick(Sender: TObject);
begin
  UpdateWarning;
end;

end.
