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

unit StyleFormUnit;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, SSAParserUnit, ComCtrls, ExtCtrls, Buttons,
  TntCompatUnit, PopupTrackbarUnit;

const
  // Appended to a style's name by SaveSubtitlesAsASS (main.pas) to build
  // its "text only, no native box" companion for the manual opaque-box
  // drawing feature. Declared here (not in main.pas) so LoadStylesFromParser
  // below can filter these out on load using the exact same value - a
  // style ending in this suffix is regenerated fresh on every export
  // (Outline/Shadow forced to 0), so it must never be treated as a real,
  // independently-editable style if a file containing one gets reopened.
  NoBoxStyleSuffix = '_NoBox';

function IsNoBoxCompanionStyleName(const AName : WideString) : Boolean;

type
  TSSAAlignment = (
    alssaBottomLeft = 1, alssaBottomCenter = 2, alssaBottomRight = 3,
    alssaMiddleLeft = 9, alssaMiddleCenter = 10, alssaMiddleRight = 11,
    alssaTopLeft = 5, alssaTopCenter = 6, alssaTopRight = 7);

  TASSAlignment = (
    alassBottomLeft = 1, alassBottomCenter = 2, alassBottomRight = 3,
    alassMiddleLeft = 4, alassMiddleCenter = 5, alassMiddleRight = 6,
    alassTopLeft = 7, alassTopCenter = 8, alassTopRight = 9);

  TStyleFormMode = (sfmSSA,sfmASS);

  TSSAStyle = class
    name : WideString;
    fontname : WideString;
    fontsize : double;
    primaryColor : cardinal;
    secondaryColor : cardinal;
    outlineColor : cardinal;
    backColor : cardinal;
    bold : integer;
    italic : integer;
    underline : integer;
    strikeout : integer;
    scaleX : double;
    scaleY : double;
    spacing : double;
    angle : double;
    borderStyle : integer;
    outline : double;
    shadow : double;
    alignment : integer;
    marginL : integer;
    marginR : integer;
    marginV : integer;
    alphaLevel : integer;
    encoding : integer;

    constructor Create;
    procedure Assign(style : TSSAStyle);
    function getAsSSA : WideString;
    function getAsASS : WideString;
    function Equals(style : TSSAStyle) : Boolean;
  end;

  TStyleForm = class(TForm)
    lstStyles: TTntListBox;
    lblFileStyles: TTntLabel;
    bttCopyToStorage: TTntButton;
    lblStorageStyles: TTntLabel;
    lstStorageStyles: TTntListBox;
    bttCopyToFile: TTntButton;
    bttDeleteFromStorage: TTntButton;
    pbPreview: TPaintBox;
    bttFont: TTntButton;
    lblFontInfo: TTntLabel;
    grpAlignment: TTntGroupBox;
    bttAlign1: TSpeedButton;
    bttAlign2: TSpeedButton;
    bttAlign3: TSpeedButton;
    bttAlign4: TSpeedButton;
    bttAlign5: TSpeedButton;
    bttAlign6: TSpeedButton;
    bttAlign7: TSpeedButton;
    bttAlign8: TSpeedButton;
    bttAlign9: TSpeedButton;
    TntGroupBox2: TTntGroupBox;
    edLMargin: TTntEdit;
    TntGroupBox1: TTntGroupBox;
    edVMargin: TTntEdit;
    TntLabel3: TTntLabel;
    TntLabel4: TTntLabel;
    TntLabel5: TTntLabel;
    edOutline: TTntEdit;
    chkOpaqueBox: TTntCheckBox;
    bttNew: TTntButton;
    bttDelete: TTntButton;
    bttClose: TTntButton;
    FontDialog1: TFontDialog;
    ColorDialog1: TColorDialog;
    pnlPrimaryColor: TShape;
    TntLabel6: TTntLabel;
    pnlSecondaryColor: TShape;
    TntLabel7: TTntLabel;
    pnlOutlineColor: TShape;
    pnlBackColor: TShape;
    TntLabel8: TTntLabel;
    TntLabel9: TTntLabel;
    bttCopy: TTntButton;
    TntLabel10: TTntLabel;
    edStyleName: TTntEdit;
    edShadow: TTntEdit;
    bttApply: TTntButton;
    bttReset: TTntButton;
    gbScaleX: TTntGroupBox;
    edScaleX: TTntEdit;
    gbScaleY: TTntGroupBox;
    edScaleY: TTntEdit;
    TntLabel13: TTntLabel;
    TntLabel14: TTntLabel;
    TntLabel15: TTntLabel;
    edSpacing: TTntEdit;
    edAngle: TTntEdit;
    TntLabel11: TTntLabel;
    bttHValue: TTntButton;
    bttSValue: TTntButton;
    bttLValue: TTntButton;
    TntGroupBox3: TTntGroupBox;
    edRMargin: TTntEdit;
    procedure bttFontClick(Sender: TObject);
    procedure pnlColorMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure bttCloseClick(Sender: TObject);
    procedure bttNewClick(Sender: TObject);
    procedure bttCopyClick(Sender: TObject);
    procedure bttDeleteClick(Sender: TObject);
    procedure lstStylesClick(Sender: TObject);
    procedure lstStorageStylesClick(Sender: TObject);
    procedure lstStylesDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure bttCopyToStorageClick(Sender: TObject);
    procedure bttCopyToFileClick(Sender: TObject);
    procedure bttDeleteFromStorageClick(Sender: TObject);
    procedure bttApplyClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure checkChangedSender(Sender: TObject);
    procedure chkOpaqueBoxClick(Sender: TObject);
    procedure bttAlignmentClick(Sender: TObject);
    procedure bttResetClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure bttHSLButtonClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure pbPreviewPaint(Sender: TObject);
  private
    { Private declarations }
    FStylesChanged : Boolean;
    FUsageCounts : TStringList;
    FPopupTrackbar : TPopupTrackbar;
    FPrimaryColor, FSecondaryColor, FOutlineColor, FBackColor : TColor;
    FHue, FSaturation, FLuminance : Double;
    // Holds the font currently configured through the Font dialog (name,
    // real uncapped size, bold/italic/underline/strikeout). Previously the
    // static-text preview's own Font property was cheated to fake this
    // (drawn size capped to fit its 41px box, so FormToData had to read a
    // separate "real size" field to avoid saving the capped value). Now
    // that pbPreview scales its own rendering instead of the font object,
    // this is just the plain, true font - no separate size field needed.
    FPreviewFont : TFont;
    // The style as it would be if Apply were pressed right now (live form
    // values), rebuilt by CheckChange on every edit. pbPreviewPaint reads
    // this directly rather than re-collecting form values itself.
    FPreviewStyle : TSSAStyle;
    
    procedure ShowSelection;
    procedure ClearForm;
    procedure ClearList;
    procedure ClearStorageList;
    procedure FormToData(var style : TSSAStyle);
    procedure DataToForm(style : TSSAStyle);
    procedure UpdateSelectionData;
    procedure EnableControls(Enable : Boolean);
    procedure UpdateOutlineLabelCaption;
    procedure UpdateFontInfoLabel;
    procedure SetAlignmentButtons(AValue : Integer);
    function GetAlignmentFromButtons : Integer;
    function ValidateNumericFields : Boolean;
    procedure CheckChange;
    function GetSelectedStyle : TSSAStyle;
    function ParseSSAStyleAt(ssaParser : TSSAParser; Index : Integer) : TSSAStyle;
    function GetStorageStylesFilename : WideString;
    procedure LoadStorageStyles;
    procedure SaveStorageStyles;
    procedure OnPopupTrackbarValueChanged(Sender: TObject);
    procedure ClearHSLBtt;
  public
    { Public declarations }
    procedure LoadStylesFromParser(ssaParser : TSSAParser);
    function GetCount : Integer;
    function GetStyleAt(Index : Integer) : TSSAStyle;
    function HaveStylesChanged : Boolean;
    procedure PreSelect(StyleName : WideString);
    procedure ClearAll;
    procedure ConfigureMode(StyleFormMode : TStyleFormMode);
    procedure AddDefaultStyle;
    procedure SetUsageCounts(Counts : TStringList);
  end;

  function StyleFormInstance : TStyleForm;

implementation

{$R *.dfm}

uses MiscToolsUnit, Math, main, RGBHSLColorUnit, Vcl.Themes;

const
  // Fixed dark backdrop for pbPreview, independent of the active VCL
  // Style/theme - this mimics a video frame, which is dark far more often
  // than not, so a style's actual on-video look (readability, outline
  // contrast) stays predictable no matter which app theme is active.
  PreviewBackgroundColor = TColor($181818);
  // Empty space kept between pbPreview's edge and the sample text.
  PreviewMargin = 10;

// -----------------------------------------------------------------------------

function IsNoBoxCompanionStyleName(const AName : WideString) : Boolean;
begin
  Result := (Length(AName) > Length(NoBoxStyleSuffix)) and
    (Copy(AName, Length(AName) - Length(NoBoxStyleSuffix) + 1, Length(NoBoxStyleSuffix)) = NoBoxStyleSuffix);
end;

var
  StyleForm: TStyleForm;

// =============================================================================

function StyleFormInstance : TStyleForm;
begin
  if (StyleForm = nil) then
    Application.CreateForm(TStyleForm, StyleForm);
  Result := StyleForm;
end;

// =============================================================================

function SSAToASSAlignment(SSAAlignment : TSSAAlignment) : TASSAlignment;
begin
  Result := alassBottomCenter;
  case SSAAlignment of
  alssaBottomLeft: Result := alassBottomLeft;
  alssaBottomCenter: Result := alassBottomCenter;
  alssaBottomRight: Result := alassBottomRight;
  alssaMiddleLeft: Result := alassMiddleLeft;
  alssaMiddleCenter: Result := alassMiddleCenter;
  alssaMiddleRight: Result := alassMiddleRight;
  alssaTopLeft: Result := alassTopLeft;
  alssaTopCenter: Result := alassTopCenter;
  alssaTopRight: Result := alassTopRight;
  end;
end;

function ASSToSSAAlignment(ASSAlignment : TASSAlignment) : TSSAAlignment;
begin
  Result := alssaBottomCenter;
  case ASSAlignment of
  alassBottomLeft: Result := alssaBottomLeft;
  alassBottomCenter: Result := alssaBottomCenter;
  alassBottomRight: Result := alssaBottomRight;
  alassMiddleLeft: Result := alssaMiddleLeft;
  alassMiddleCenter: Result := alssaMiddleCenter;
  alassMiddleRight: Result := alssaMiddleRight;
  alassTopLeft: Result := alssaTopLeft;
  alassTopCenter: Result := alssaTopCenter;
  alassTopRight: Result := alssaTopRight;
  end;
end;

constructor TSSAStyle.Create;
begin
  inherited;
  name := 'New Style';
  fontname := 'Arial';
  fontsize := 24;
  primaryColor := clYellow;
  secondaryColor := clBlack;
  outlineColor := clBlack;
  backColor := clBlack;
  bold := 0;
  italic := 0;
  underline := 0;
  strikeout := 0;
  scaleX := 100.0;
  scaleY := 100.0;
  spacing := 0.0;
  angle := 0.0;
  borderStyle := 1;
  outline := 2.0;
  shadow := 0.0;
  alignment := Ord(alassBottomCenter);
  marginL := 15;
  marginR := 15;
  marginV := 15;
  encoding := 0;
end;

// -----------------------------------------------------------------------------

procedure TSSAStyle.Assign(style : TSSAStyle);
begin
  name := style.name;
  fontname := style.fontname;
  fontsize := style.fontsize;
  primaryColor := style.primaryColor;
  secondaryColor := style.secondaryColor;
  outlineColor := style.outlineColor;
  backColor := style.backColor;
  bold := style.bold;
  italic := style.italic;
  underline := style.underline;
  strikeout := style.strikeout;
  scaleX := style.scaleX;
  scaleY := style.scaleY;
  spacing := style.spacing;
  angle := style.angle;
  borderStyle := style.borderStyle;
  outline := style.outline;
  shadow := style.shadow;
  alignment := style.alignment;
  marginL := style.marginL;
  marginR := style.marginR;
  marginV := style.marginV;
  alphaLevel := style.alphaLevel;
  encoding := style.encoding;
end;

function TSSAStyle.getAsSSA : WideString;
var SSAAlignment : Integer;
begin
  SSAAlignment := Ord(ASSToSSAAlignment(TASSAlignment(alignment)));
  // Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, TertiaryColour, BackColour, Bold, Italic, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, AlphaLevel, Encoding
  // Style: Default,Arial,28,65535,255,16744448,-2147483640,-1,0,1,3,0,2,30,30,30,0,128
  Result := Format('Style: %s,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d',
    [name, fontname, Round(fontsize), primaryColor, secondaryColor, outlineColor, backColor,
      bold, italic, borderStyle, Round(outline), Round(shadow), SSAAlignment,
      marginL, marginR, marginV, alphaLevel, encoding]);
end;

function TSSAStyle.getAsASS : WideString;
var ssaFormat : TFormatSettings;
begin
  GetLocaleFormatSettings(0,ssaFormat);
  ssaFormat.DecimalSeparator := '.';

  // Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic,  Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
  // Style: *Default,Arial,28,&H00FFFFFF,&H00400040,&H00C0C0C0,&H82C0C0C0,0,0,0,0,100,100,0,0,0,0,0,5,15,15,15,0
  Result := Format('Style: %s,%s,%d,%s,%s,%s,%s,%d,%d,%d,%d,%s,%s,%s,%s,%d,%s,%s,%d,%d,%d,%d,%d',
    [name, fontname, Round(fontsize), ABGRColor2AssColorString(primaryColor),
    ABGRColor2AssColorString(secondaryColor), ABGRColor2AssColorString(outlineColor),
    ABGRColor2AssColorString(backColor), bold, italic, underline, strikeout,
    FloatToStr(scaleX, ssaFormat), FloatToStr(scaleY, ssaFormat),
    FloatToStr(spacing, ssaFormat), FloatToStr(angle, ssaFormat),
    borderStyle,
    FloatToStr(outline, ssaFormat), FloatToStr(shadow, ssaFormat),
    alignment, marginL, marginR, marginV, encoding]);
end;

function TSSAStyle.Equals(style : TSSAStyle) : Boolean;
begin
  Result := (style.name = name)
    and (style.fontname = fontname)
    and (style.fontsize = fontsize)
    and (style.primaryColor = primaryColor)
    and (style.secondaryColor = secondaryColor)
    and (style.outlineColor = outlineColor)
    and (style.backColor = backColor)
    and (style.bold = bold)
    and (style.italic = italic)
    and (style.underline = underline)
    and (style.strikeout = strikeout)
    and (style.scaleX = scaleX)
    and (style.scaleY = scaleY)
    and (style.spacing = spacing)
    and (style.angle = angle)
    and (style.borderStyle = borderStyle)
    and (style.outline = outline)
    and (style.shadow = shadow)
    and (style.alignment = alignment)
    and (style.marginL = marginL)
    and (style.marginR = marginR)
    and (style.marginV = marginV)
    and (style.alphaLevel = alphaLevel)
    and (style.encoding = encoding);

end;

// =============================================================================

procedure TStyleForm.bttFontClick(Sender: TObject);
var
  OldHooks : TStyleManager.TSystemHooks;
  Accepted : Boolean;
begin
  FontDialog1.Font.Assign(FPreviewFont);
  // FIX: with a VCL style other than 'Windows', the system dialog hooks
  // (shDialogs) paint the Windows Font dialog, and the scroll-bar arrows
  // of its font/style/size lists stop responding to clicks (the mouse
  // wheel still works). This is a known VCL styles issue. The dialog
  // hooks are switched off only while the Font dialog is open, so
  // Windows draws it itself, and always restored afterwards. Same fix
  // as ExecuteFontDialog in PreferencesFormUnit.
  OldHooks := TStyleManager.SystemHooks;
  TStyleManager.SystemHooks := OldHooks - [TStyleManager.TSystemHook.shDialogs];
  try
    Accepted := FontDialog1.Execute;
  finally
    TStyleManager.SystemHooks := OldHooks;
  end;
  if Accepted then
  begin
    FPreviewFont.Assign(FontDialog1.Font);
    UpdateFontInfoLabel;
    CheckChange;
  end;
end;

// -----------------------------------------------------------------------------

// Renders FPreviewStyle (the style as it would look if Apply were pressed
// right now) onto a fixed dark backdrop, approximating a video frame -
// this stays dark regardless of the active VCL Style/theme, since a
// style's real on-video readability shouldn't change with the app's
// light/dark setting. Covers font, size (real, unclamped - scaled down
// only if the sample text would overflow the box), bold/italic/underline/
// strikeout, primary color, outline, shadow, opaque box and alignment.
// Angle and Scale X/Y (ASS-only, rarely used) are not rendered here.
procedure TStyleForm.pbPreviewPaint(Sender: TObject);
var
  Style : TSSAStyle;
  DrawFont : TFont;
  Lines : TStringList;
  LineWidths : array of Integer;
  MaxLineWidth, LineHeight, BlockHeight, AvailW, AvailH : Integer;
  ScaleFactor : Double;
  OutlinePx, ShadowPx : Integer;
  BoxLeft, BoxTop, LineX, LineY, dx, dy, i : Integer;
  BoxRect : TRect;
  FontStyleSet : TFontStyles;
  HAlign : (haLeft, haCenter, haRight);
  VAlign : (vaTop, vaMiddle, vaBottom);
  PrimaryDisplay, OutlineDisplay, BackDisplay : TColor;

  // Measures every line at the Canvas's current font, filling LineWidths
  // and tracking the widest one - called once at the real font size, then
  // again after any scale-to-fit shrink, since the shrunk font measures
  // differently.
  procedure MeasureLines;
  var
    j : Integer;
  begin
    MaxLineWidth := 0;
    LineHeight := pbPreview.Canvas.TextHeight('Ag');
    for j := 0 to Lines.Count - 1 do
    begin
      LineWidths[j] := pbPreview.Canvas.TextWidth(Lines[j]);
      if LineWidths[j] > MaxLineWidth then
        MaxLineWidth := LineWidths[j];
    end;
    BlockHeight := Lines.Count * LineHeight;
  end;

begin
  pbPreview.Canvas.Brush.Color := PreviewBackgroundColor;
  pbPreview.Canvas.FillRect(pbPreview.ClientRect);

  Style := FPreviewStyle;
  if not Assigned(Style) then
    Exit;

  Lines := TStringList.Create;
  try
    // Two lines, same as a common real bilingual/wrapped subtitle would
    // be - lets the opaque-box sizing below actually demonstrate the
    // multi-line case instead of only ever seeing a single-line box.
    // Written as explicit Unicode code points rather than a literal Greek
    // string - a raw UTF-8 Greek literal in the .pas source depends on
    // the file being read back with the right encoding (needs a UTF-8
    // BOM, or the compiler/editor can silently misread it as the system
    // ANSI codepage and mangle it). Code points compile correctly
    // regardless of how the source file itself ends up saved.
    Lines.Add(#$0394#$03B5#$03AF#$03B3#$03BC#$03B1' '#$03C5#$03C0#$03BF#$03C4#$03AF#$03C4#$03BB#$03BF#$03C5);
    Lines.Add('Sample Text');
    SetLength(LineWidths, Lines.Count);

    // Colors are always fully opaque now (no alpha editing), but still
    // mask off the top byte defensively - an older project file could
    // still have a legacy alpha value saved in it, and treating that
    // stray byte as part of the RGB value would show the wrong color.
    PrimaryDisplay := TColor(Style.primaryColor and $00FFFFFF);
    OutlineDisplay := TColor(Style.outlineColor and $00FFFFFF);
    BackDisplay := TColor(Style.backColor and $00FFFFFF);

    case Style.alignment of
      Ord(alassTopLeft), Ord(alassMiddleLeft), Ord(alassBottomLeft): HAlign := haLeft;
      Ord(alassTopRight), Ord(alassMiddleRight), Ord(alassBottomRight): HAlign := haRight;
    else
      HAlign := haCenter;
    end;
    case Style.alignment of
      Ord(alassTopLeft), Ord(alassTopCenter), Ord(alassTopRight): VAlign := vaTop;
      Ord(alassBottomLeft), Ord(alassBottomCenter), Ord(alassBottomRight): VAlign := vaBottom;
    else
      VAlign := vaMiddle;
    end;

    DrawFont := TFont.Create;
    try
      DrawFont.Name := Style.fontname;
      FontStyleSet := [];
      if Style.bold <> 0 then FontStyleSet := FontStyleSet + [fsBold];
      if Style.italic <> 0 then FontStyleSet := FontStyleSet + [fsItalic];
      if Style.underline <> 0 then FontStyleSet := FontStyleSet + [fsUnderline];
      if Style.strikeout <> 0 then FontStyleSet := FontStyleSet + [fsStrikeOut];
      DrawFont.Style := FontStyleSet;
      // ASS Fontsize is a pixel size, same convention every player uses -
      // Font.Size is in points (DPI-dependent, ~1.33x larger than pixels
      // at the common 96 DPI), so the preview was rendering noticeably
      // bigger than what's actually shown on video. Font.Height with a
      // negative value sets pixel height directly, bypassing that
      // conversion - matches how the box maths in main.pas do it too.
      DrawFont.Height := -Max(1, Round(Style.fontsize));

      AvailW := Max(1, pbPreview.Width - 2 * PreviewMargin);
      AvailH := Max(1, pbPreview.Height - 2 * PreviewMargin);

      pbPreview.Canvas.Font.Assign(DrawFont);
      MeasureLines;

      // The real font size is routinely 40-100+pt (sized for a video
      // frame, not this dialog) - scale it down only if the whole block
      // (all lines together) wouldn't fit, so the preview always fully
      // shows every line.
      ScaleFactor := 1.0;
      if (MaxLineWidth > AvailW) or (BlockHeight > AvailH) then
      begin
        ScaleFactor := Min(AvailW / MaxLineWidth, AvailH / BlockHeight);
        DrawFont.Height := -Max(1, Round(-DrawFont.Height * ScaleFactor));
        pbPreview.Canvas.Font.Assign(DrawFont);
        MeasureLines;
      end;

      // Top-left of the whole text block (all lines together), sized to
      // the widest line and to the actual number of lines - this is also
      // exactly the rectangle the opaque box below is drawn as, so a
      // single-line subtitle naturally gets a single-line-tall box with
      // no special-casing needed.
      case HAlign of
        haLeft:  BoxLeft := PreviewMargin;
        haRight: BoxLeft := pbPreview.Width - PreviewMargin - MaxLineWidth;
      else
        BoxLeft := (pbPreview.Width - MaxLineWidth) div 2;
      end;
      case VAlign of
        vaTop:    BoxTop := PreviewMargin;
        vaBottom: BoxTop := pbPreview.Height - PreviewMargin - BlockHeight;
      else
        BoxTop := (pbPreview.Height - BlockHeight) div 2;
      end;

      OutlinePx := Round(Style.outline * ScaleFactor);
      ShadowPx := Round(Style.shadow * ScaleFactor);

      pbPreview.Canvas.Brush.Style := bsClear;

      // Opaque box (BorderStyle 3): one rectangle behind the whole block,
      // not one per line - width hugs the widest line, height hugs the
      // actual line count.
      if Style.borderStyle = 3 then
      begin
        BoxRect := Rect(BoxLeft - 4, BoxTop - 2, BoxLeft + MaxLineWidth + 4, BoxTop + BlockHeight + 2);
        pbPreview.Canvas.Brush.Style := bsSolid;
        pbPreview.Canvas.Brush.Color := BackDisplay;
        pbPreview.Canvas.FillRect(BoxRect);
        pbPreview.Canvas.Brush.Style := bsClear;
      end;

      for i := 0 to Lines.Count - 1 do
      begin
        // Each line is positioned against the block's box, not the whole
        // preview area - e.g. for center alignment this centers every
        // line within the widest line's width, which is the usual
        // multi-line "paragraph centered as a block" look.
        case HAlign of
          haLeft:  LineX := BoxLeft;
          haRight: LineX := BoxLeft + MaxLineWidth - LineWidths[i];
        else
          LineX := BoxLeft + (MaxLineWidth - LineWidths[i]) div 2;
        end;
        LineY := BoxTop + i * LineHeight;

        // Shadow, drawn first so the outline/main text sit on top of it.
        if ShadowPx > 0 then
        begin
          pbPreview.Canvas.Font.Color := BackDisplay;
          pbPreview.Canvas.TextOut(LineX + ShadowPx, LineY + ShadowPx, Lines[i]);
        end;

        // Outline: stamp the line around its target position to build a ring.
        if OutlinePx > 0 then
        begin
          pbPreview.Canvas.Font.Color := OutlineDisplay;
          for dx := -OutlinePx to OutlinePx do
            for dy := -OutlinePx to OutlinePx do
              if (dx * dx + dy * dy <= OutlinePx * OutlinePx) and ((dx <> 0) or (dy <> 0)) then
                pbPreview.Canvas.TextOut(LineX + dx, LineY + dy, Lines[i]);
        end;

        // Main text on top.
        pbPreview.Canvas.Font.Color := PrimaryDisplay;
        pbPreview.Canvas.TextOut(LineX, LineY, Lines[i]);
      end;
    finally
      DrawFont.Free;
    end;
  finally
    Lines.Free;
  end;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.pnlColorMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Panel : TShape;
begin
  Panel := Sender as TShape;
  ColorDialog1.Color := Panel.Brush.Color;
  if ColorDialog1.Execute then
  begin
    Panel.Brush.Color := ColorDialog1.Color;
    FPrimaryColor := pnlPrimaryColor.Brush.Color;
    FSecondaryColor := pnlSecondaryColor.Brush.Color;
    FOutlineColor := pnlOutlineColor.Brush.Color;
    FBackColor := pnlBackColor.Brush.Color;
    CheckChange;
  end;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.bttCloseClick(Sender: TObject);
begin
  Close;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.bttNewClick(Sender: TObject);
var newStyle : TSSAStyle;
begin
  // Create a style with default settings
  newStyle := TSSAStyle.Create;
  lstStyles.AddItem(newStyle.name, newStyle);
  lstStyles.ItemIndex := lstStyles.Count-1;
  ShowSelection;
  EnableControls(True);
  FStylesChanged := True;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.bttCopyClick(Sender: TObject);
var style, newStyle : TSSAStyle;
begin
  if (lstStyles.ItemIndex <> -1) then
  begin
    // Do a copy of the selcted style
    style := GetSelectedStyle;
    newStyle := TSSAStyle.Create;
    newStyle.Assign(style);
    newStyle.name := style.name + ' Copy';
    lstStyles.AddItem(newStyle.name, newStyle);
    lstStyles.ItemIndex := lstStyles.Count-1;
    ShowSelection;
    FStylesChanged := True;
  end;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.bttDeleteClick(Sender: TObject);
var style : TSSAStyle;
    index : integer;
begin
  if (lstStyles.ItemIndex <> -1) then
  begin
    index := lstStyles.ItemIndex;
    style := TSSAStyle(lstStyles.Items.Objects[index]);
    style.Free;
    lstStyles.DeleteSelected;
    FStylesChanged := True;
    if (lstStyles.Count = 0) then
    begin
      // There is no more style ? Add back a default style.
      AddDefaultStyle;
    end;
    // calculate new selection index
    if (index >= lstStyles.Count) then
    begin
      index := lstStyles.Count-1;
    end;
    lstStyles.ItemIndex := index;
    ShowSelection;
  end
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.lstStylesClick(Sender: TObject);
begin
  ShowSelection;
end;

// -----------------------------------------------------------------------------

// Storage styles are read-only from this list: editing always applies to
// File styles only (via Apply), so clicking a Storage style deselects
// whatever File style was active and greys the edit controls out, to make
// clear these values aren't currently live/editable. It still populates
// the form fields and pbPreview from the Storage style itself, purely for
// review, so you can see exactly what you're about to bring in before
// clicking "Copy to File".
procedure TStyleForm.lstStorageStylesClick(Sender: TObject);
var style : TSSAStyle;
begin
  if (lstStorageStyles.ItemIndex = -1) then
    Exit;

  lstStyles.ItemIndex := -1;
  EnableControls(False);
  bttApply.Enabled := False;
  bttReset.Enabled := False;

  style := TSSAStyle(lstStorageStyles.Items.Objects[lstStorageStyles.ItemIndex]);
  DataToForm(style);

  FreeAndNil(FPreviewStyle);
  FPreviewStyle := TSSAStyle.Create;
  FPreviewStyle.Assign(style);
  pbPreview.Invalidate;
end;

// -----------------------------------------------------------------------------

// Copies the selected File style into Storage as an independent copy (via
// Assign, not the same object reference) - later deleting or editing the
// file style must not silently change what's saved in Storage. A style
// with the same name already in Storage is overwritten in place rather
// than duplicated, since "Copy to Storage" for an already-saved name most
// likely means "update my saved version".
procedure TStyleForm.bttCopyToStorageClick(Sender: TObject);
var
  SourceStyle, NewStyle : TSSAStyle;
  ExistingIndex : Integer;
begin
  if (lstStyles.ItemIndex = -1) then
    Exit;
  SourceStyle := TSSAStyle(lstStyles.Items.Objects[lstStyles.ItemIndex]);

  // FIX: form fields (e.g. a font size just picked in the Font dialog)
  // only get written into SourceStyle when Apply is clicked - copying
  // straight from SourceStyle here could silently copy stale data to
  // Storage, and made it look like the File style itself had "reverted"
  // once the form later got repopulated from that same stale object.
  // Committing the live values first (same call Apply itself makes) means
  // Copy to Storage always captures what's actually shown on screen, and
  // the File style ends up correctly saved either way. Also flag the
  // project dirty, same as Apply - the file style's data did just change.
  FormToData(SourceStyle);
  FStylesChanged := True;
  MainForm.CurrentProjectSetDirty;

  NewStyle := TSSAStyle.Create;
  NewStyle.Assign(SourceStyle);

  ExistingIndex := lstStorageStyles.Items.IndexOf(NewStyle.name);
  if ExistingIndex <> -1 then
  begin
    TSSAStyle(lstStorageStyles.Items.Objects[ExistingIndex]).Free;
    lstStorageStyles.Items.Objects[ExistingIndex] := NewStyle;
  end
  else
    lstStorageStyles.AddItem(NewStyle.name, NewStyle);

  SaveStorageStyles;
end;

// -----------------------------------------------------------------------------

// Copies the selected Storage style into the current file, same
// independent-copy/overwrite-by-name reasoning as bttCopyToStorageClick.
// Marks the form dirty so ActionStylesExecute knows to refresh the
// toolbar's style combo and flag the project as changed once this dialog
// closes, same as any other in-file style edit.
procedure TStyleForm.bttCopyToFileClick(Sender: TObject);
var
  SourceStyle, NewStyle : TSSAStyle;
  ExistingIndex : Integer;
begin
  if (lstStorageStyles.ItemIndex = -1) then
    Exit;
  SourceStyle := TSSAStyle(lstStorageStyles.Items.Objects[lstStorageStyles.ItemIndex]);

  // Note: unlike bttCopyToStorageClick, there's no FormToData commit here
  // on purpose - clicking a Storage style only ever populates the form
  // for read-only preview (see lstStorageStylesClick), it never becomes
  // the live-edited style, so the form's fields can't hold unsaved
  // changes that belong to this Storage style. A plain Assign copy of
  // the stored object is the correct, accurate behavior here.
  NewStyle := TSSAStyle.Create;
  NewStyle.Assign(SourceStyle);

  ExistingIndex := lstStyles.Items.IndexOf(NewStyle.name);
  if ExistingIndex <> -1 then
  begin
    TSSAStyle(lstStyles.Items.Objects[ExistingIndex]).Free;
    lstStyles.Items.Objects[ExistingIndex] := NewStyle;
    lstStyles.ItemIndex := ExistingIndex;
  end
  else
  begin
    lstStyles.AddItem(NewStyle.name, NewStyle);
    lstStyles.ItemIndex := lstStyles.Count - 1;
  end;

  FStylesChanged := True;
  ShowSelection;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.bttDeleteFromStorageClick(Sender: TObject);
var
  style : TSSAStyle;
  index : Integer;
begin
  if (lstStorageStyles.ItemIndex = -1) then
    Exit;

  index := lstStorageStyles.ItemIndex;
  style := TSSAStyle(lstStorageStyles.Items.Objects[index]);
  style.Free;
  lstStorageStyles.DeleteSelected;
  SaveStorageStyles;

  if (lstStorageStyles.Count > 0) then
  begin
    if (index >= lstStorageStyles.Count) then
      index := lstStorageStyles.Count - 1;
    lstStorageStyles.ItemIndex := index;
    // Refresh the (read-only) preview to the new selection, same as a
    // normal click - see lstStorageStylesClick.
    lstStorageStylesClick(Sender);
  end
  else
  begin
    // Nothing left to preview - back to a clean, blank form rather than
    // leaving stale fields from the just-deleted style on screen.
    ClearForm;
  end;
end;

// -----------------------------------------------------------------------------

// Renders each row as a two-line item - bold style name, then a smaller
// caption line with font/size/usage detail underneath (the classic
// title/subtitle list row, e.g. Windows 11 Settings) - lets every style
// be scanned for its font/size/usage at a glance, instead of only seeing
// that detail once you click into it. Never touches
// lstStyles.Items.Strings[i] itself - that string is compared against
// elsewhere (rename checks, PreSelect) as the exact, real style name, so
// appending display-only text to it directly would break those
// comparisons. Colors are pulled through StyleServices rather than used
// as literal clHighlight/clWindow constants, matching what past VCL
// Styles debugging in this project has shown is needed for owner-drawn
// content to look correct under a dark theme.
procedure TStyleForm.lstStylesDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
const
  TitleFontHeight = -13;
  SubFontHeight = -11;
var
  ListBox : TTntListBox;
  style : TSSAStyle;
  SubText : WideString;
  UsageIndex : Integer;
  UsageText : WideString;
begin
  ListBox := TTntListBox(Control);
  style := TSSAStyle(ListBox.Items.Objects[Index]);

  if odSelected in State then
  begin
    ListBox.Canvas.Brush.Color := StyleServices.GetSystemColor(clHighlight);
    ListBox.Canvas.Font.Color := StyleServices.GetSystemColor(clHighlightText);
  end
  else
  begin
    ListBox.Canvas.Brush.Color := StyleServices.GetSystemColor(clWindow);
    ListBox.Canvas.Font.Color := StyleServices.GetSystemColor(clWindowText);
  end;
  ListBox.Canvas.FillRect(Rect);

  ListBox.Canvas.Font.Style := [fsBold];
  ListBox.Canvas.Font.Height := TitleFontHeight;
  ListBox.Canvas.TextOut(Rect.Left + 8, Rect.Top + 4, style.name);

  UsageIndex := FUsageCounts.IndexOfName(style.name);
  if UsageIndex <> -1 then
    UsageText := FUsageCounts.ValueFromIndex[UsageIndex] + ' uses'
  else
    UsageText := 'unused';
  SubText := Format('%s, %dpx '#183' %s', [style.fontname, Round(style.fontsize), UsageText]);

  ListBox.Canvas.Font.Style := [];
  ListBox.Canvas.Font.Height := SubFontHeight;
  if not (odSelected in State) then
    ListBox.Canvas.Font.Color := StyleServices.GetSystemColor(clGrayText);
  ListBox.Canvas.TextOut(Rect.Left + 8, Rect.Top + 20, SubText);
end;

// -----------------------------------------------------------------------------

// Called from the main form right before ShowModal, with one "StyleName=
// Count" line per style currently in use, computed by walking the actual
// subtitle list. A style with no matching line here (never used, or the
// form hasn't been given counts yet) simply shows without a "(N)" suffix.
procedure TStyleForm.SetUsageCounts(Counts : TStringList);
begin
  FUsageCounts.Assign(Counts);
  lstStyles.Invalidate;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.ShowSelection;
var style : TSSAStyle;
begin
  if (lstStyles.ItemIndex <> -1) then
  begin
    EnableControls(True);
    style := GetSelectedStyle;
    DataToForm(style);
    CheckChange;
  end;
end;

// -----------------------------------------------------------------------------

function TStyleForm.GetSelectedStyle : TSSAStyle;
begin
  Result := TSSAStyle(lstStyles.Items.Objects[lstStyles.ItemIndex]);
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.DataToForm(style : TSSAStyle);
var newFontStyles : TFontStyles;
    ssaFormat : TFormatSettings;
begin
  GetLocaleFormatSettings(0,ssaFormat);
  ssaFormat.DecimalSeparator := '.';
  
  edStyleName.Text := style.name;
  FPreviewFont.Name := style.fontname;
  FPreviewFont.Size := Round(style.fontsize);
  newFontStyles := [];
  if (style.bold <> 0) then
    newFontStyles := newFontStyles + [fsBold];
  if (style.italic <> 0) then
    newFontStyles := newFontStyles + [fsItalic];
  if (style.underline <> 0) then
    newFontStyles := newFontStyles + [fsUnderline];
  if (style.strikeout <> 0) then
    newFontStyles := newFontStyles + [fsStrikeOut];
  FPreviewFont.Style := newFontStyles;
  UpdateFontInfoLabel;

  // ASS alignment is already the exact 1-9 numpad value the buttons use:
  // 7 8 9
  // 4 5 6
  // 1 2 3
  SetAlignmentButtons(style.alignment);
  edLMargin.Text := IntToStr(style.marginL);
  edRMargin.Text := IntToStr(style.marginR);
  edVMargin.Text := IntToStr(style.marginV);
  pnlPrimaryColor.Brush.Color := TColor(style.primaryColor and $00FFFFFF);
  pnlSecondaryColor.Brush.Color := TColor(style.secondaryColor and $00FFFFFF);
  pnlOutlineColor.Brush.Color := TColor(style.outlineColor and $00FFFFFF);
  pnlBackColor.Brush.Color := TColor(style.backColor and $00FFFFFF);
  FPrimaryColor := pnlPrimaryColor.Brush.Color;
  FSecondaryColor := pnlSecondaryColor.Brush.Color;
  FOutlineColor := pnlOutlineColor.Brush.Color;
  FBackColor := pnlBackColor.Brush.Color;

  edOutline.Text := FloatToStr(style.outline, ssaFormat);
  edShadow.Text := FloatToStr(style.shadow, ssaFormat);

  edScaleX.Text := FloatToStr(style.scaleX, ssaFormat);
  edScaleY.Text := FloatToStr(style.scaleY, ssaFormat);
  edSpacing.Text := FloatToStr(style.spacing, ssaFormat);
  edAngle.Text := FloatToStr(style.angle, ssaFormat);

  // BorderStyle 3 = opaque box (fills the subtitle's bounding box with
  // the Back color) - the only other value actually used in practice is
  // 1 (normal outline+shadow), so a plain checkbox covers this cleanly
  // without needing a full dropdown for values nobody uses.
  chkOpaqueBox.Checked := (style.borderStyle = 3);
  UpdateOutlineLabelCaption;

  ClearHSLBtt;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.ClearForm;
begin
  edStyleName.Text := '';
  FreeAndNil(FPreviewStyle);
  pbPreview.Invalidate;
  lblFontInfo.Caption := '';
  SetAlignmentButtons(0);
  edLMargin.Text := '';
  edRMargin.Text := '';
  edVMargin.Text := '';
  pnlPrimaryColor.Brush.Color := clBlack;
  pnlSecondaryColor.Brush.Color := clBlack;
  pnlOutlineColor.Brush.Color := clBlack;
  pnlBackColor.Brush.Color := clBlack;
  edOutline.Text := '';
  edShadow.Text := '';
  edScaleX.Text := '';
  edScaleY.Text := '';
  edSpacing.Text := '';
  edAngle.Text := '';
  chkOpaqueBox.Checked := False;
  UpdateOutlineLabelCaption;
  FPopupTrackbar.Value := 0;
  ClearHSLBtt;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.ClearList;
var i : integer;
    style : TSSAStyle;
begin
  for i := 0 to lstStyles.Count-1 do
  begin
    style := TSSAStyle(lstStyles.Items.Objects[i]);
    style.Free;
  end;
  lstStyles.Clear;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.ClearStorageList;
var i : integer;
    style : TSSAStyle;
begin
  for i := 0 to lstStorageStyles.Count-1 do
  begin
    style := TSSAStyle(lstStorageStyles.Items.Objects[i]);
    style.Free;
  end;
  lstStorageStyles.Clear;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.FormToData(var style : TSSAStyle);
var ssaFloatFormatSettings : TFormatSettings;
begin
  GetLocaleFormatSettings(0,ssaFloatFormatSettings);
  ssaFloatFormatSettings.DecimalSeparator := '.';

  style.name := edStyleName.Text;
  style.fontname := FPreviewFont.Name;
  style.fontsize := FPreviewFont.Size;
  if fsBold in FPreviewFont.Style then
    style.bold := -1
  else
    style.bold := 0;
  if fsItalic in FPreviewFont.Style then
    style.italic := -1
  else
    style.italic := 0;
  if fsUnderline in FPreviewFont.Style then
    style.underline := -1
  else
    style.underline := 0;
  if fsStrikeOut in FPreviewFont.Style then
    style.strikeout := -1
  else
    style.strikeout := 0;
      
  style.alignment := GetAlignmentFromButtons;
  style.marginR := StrToIntDef(edRMargin.Text,0);
  style.marginL := StrToIntDef(edLMargin.Text,0);
  style.marginV := StrToIntDef(edVMargin.Text,0);

  // Alpha/transparency editing was removed (plain TColorDialog only
  // supports opaque colors) - colors saved from here are always fully
  // opaque (top byte 0). Any transparency an older project file had set
  // is lost the next time that style is edited and applied here.
  style.primaryColor := Cardinal(pnlPrimaryColor.Brush.Color) and $00FFFFFF;
  style.secondaryColor := Cardinal(pnlSecondaryColor.Brush.Color) and $00FFFFFF;
  style.outlineColor := Cardinal(pnlOutlineColor.Brush.Color) and $00FFFFFF;
  style.backColor := Cardinal(pnlBackColor.Brush.Color) and $00FFFFFF;
  style.outline := StrToFloatDef(edOutline.Text, 0.0, ssaFloatFormatSettings);
  style.shadow := StrToFloatDef(edShadow.Text, 0.0, ssaFloatFormatSettings);

  style.scaleX := StrToFloatDef(edScaleX.Text, 0.0, ssaFloatFormatSettings);
  style.scaleY := StrToFloatDef(edScaleY.Text, 0.0, ssaFloatFormatSettings);
  style.spacing := StrToFloatDef(edSpacing.Text, 0.0, ssaFloatFormatSettings);
  style.angle := StrToFloatDef(edAngle.Text, 0.0, ssaFloatFormatSettings);

  if chkOpaqueBox.Checked then
    style.borderStyle := 3
  else
    style.borderStyle := 1;
end;

// -----------------------------------------------------------------------------

// Checks every numeric field on the form is actually parseable before
// FormToData runs - without this, StrToIntDef/StrToFloatDef in FormToData
// silently turned bad input into 0, so a typo could quietly zero out a
// margin or outline width with no indication anything went wrong. Stops
// at (and focuses) the first invalid field, same pattern as the existing
// style-name checks below.
function TStyleForm.ValidateNumericFields : Boolean;
var
  ssaFormat : TFormatSettings;
  IntVal : Integer;
  FloatVal : Double;

  function CheckInt(Edit : TTntEdit; const FieldName : WideString) : Boolean;
  begin
    Result := TryStrToInt(Edit.Text, IntVal);
    if not Result then
    begin
      MessageBoxW(Handle, PWideChar(FieldName + ' must be a whole number.'),
        PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
      Edit.SetFocus;
    end;
  end;

  function CheckFloat(Edit : TTntEdit; const FieldName : WideString) : Boolean;
  begin
    Result := TryStrToFloat(Edit.Text, FloatVal, ssaFormat);
    if not Result then
    begin
      MessageBoxW(Handle, PWideChar(FieldName + ' must be a number.'),
        PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
      Edit.SetFocus;
    end;
  end;

begin
  GetLocaleFormatSettings(0, ssaFormat);
  ssaFormat.DecimalSeparator := '.';

  Result := CheckInt(edLMargin, 'Margin L')
    and CheckInt(edRMargin, 'Margin R')
    and CheckInt(edVMargin, 'Margin V')
    and CheckFloat(edOutline, 'Outline')
    and CheckFloat(edShadow, 'Shadow')
    and CheckFloat(edScaleX, 'Scale X')
    and CheckFloat(edScaleY, 'Scale Y')
    and CheckFloat(edSpacing, 'Spacing')
    and CheckFloat(edAngle, 'Angle');
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.UpdateSelectionData;
var style : TSSAStyle;
begin
  if (lstStyles.ItemIndex <> -1) then
  begin
    style := GetSelectedStyle;
    // Check for comma in style name
    if Pos(',',edStyleName.Text) > 0 then
    begin
      MessageBoxW(Handle, PWideChar(WideString('Comma is not an authorized character in style name.')),
        PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
      edStyleName.SetFocus;
      Exit;
    end;
    if not ValidateNumericFields then
      Exit;
    // If the style name has changed, check if doesn't exist yet
    if (style.name <> edStyleName.Text) then
    begin
      if (lstStyles.Items.IndexOf(edStyleName.Text) <> -1) then
      begin
        MessageBoxW(Handle, PWideChar(WideString('This style name already exists')),
          PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
        edStyleName.SetFocus;
        Exit;
      end
      else
      begin
        // Rename style in subtitles
        MainForm.RenameStyle(style.name, edStyleName.Text);
      end;
    end;
    FormToData(style);
    lstStyles.Items.Strings[lstStyles.ItemIndex] := style.name;
    FStylesChanged := True;
    MainForm.CurrentProjectSetDirty;
    CheckChange;
    ClearHSLBtt;
  end;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.bttApplyClick(Sender: TObject);
begin
  UpdateSelectionData;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.EnableControls(Enable : Boolean);
begin
  edStyleName.Enabled := Enable;
  bttFont.Enabled := Enable;
  grpAlignment.Enabled := Enable;
  edLMargin.Enabled := Enable;
  edRMargin.Enabled := Enable;
  edVMargin.Enabled := Enable;
  pnlPrimaryColor.Enabled := Enable;
  pnlSecondaryColor.Enabled := Enable;
  pnlOutlineColor.Enabled := Enable;
  pnlBackColor.Enabled := Enable;
  edOutline.Enabled := Enable;
  edShadow.Enabled := Enable;
  chkOpaqueBox.Enabled := Enable;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.FormCreate(Sender: TObject);
begin
  EnableControls(False);
  FPopupTrackbar := TPopupTrackbar.Create(Self);
  FPopupTrackbar.OnValueChanged := OnPopupTrackbarValueChanged;
  ClearHSLBtt;
  FUsageCounts := TStringList.Create;
  FPreviewFont := TFont.Create;
  LoadStorageStyles;
end;

// -----------------------------------------------------------------------------

// Parses a single style entry out of ssaParser into a new TSSAStyle,
// without adding it to any list - shared by LoadStylesFromParser (file
// styles) and LoadStorageStyles (storage styles), which previously
// duplicated this exact logic.
function TStyleForm.ParseSSAStyleAt(ssaParser : TSSAParser; Index : Integer) : TSSAStyle;
var alignment : Integer;
begin
  Result := TSSAStyle.Create;
  Result.name := ssaParser.GetStyleValueAsString(Index, 'Name');
  Result.fontname := ssaParser.GetStyleValueAsString(Index, 'Fontname');
  Result.fontsize := ssaParser.GetStyleValueAsDouble(Index, 'Fontsize');
  Result.primaryColor := AssColorString2ABGR(ssaParser.GetStyleValueAsString(Index, 'PrimaryColour'));
  Result.secondaryColor := AssColorString2ABGR(ssaParser.GetStyleValueAsString(Index, 'SecondaryColour'));
  if ssaParser.StyleKeyExists('TertiaryColour') then
    Result.outlineColor := AssColorString2ABGR(ssaParser.GetStyleValueAsString(Index, 'TertiaryColour'))
  else
    Result.outlineColor := AssColorString2ABGR(ssaParser.GetStyleValueAsString(Index, 'OutlineColour'));
  Result.backColor := AssColorString2ABGR(ssaParser.GetStyleValueAsString(Index, 'BackColour'));
  Result.bold := ssaParser.GetStyleValueAsInteger(Index, 'Bold');
  Result.italic := ssaParser.GetStyleValueAsInteger(Index, 'Italic');
  Result.underline := ssaParser.GetStyleValueAsInteger(Index, 'Underline');
  Result.strikeout := ssaParser.GetStyleValueAsInteger(Index, 'Strikeout');
  if ssaParser.StyleKeyExists('ScaleX') then
    Result.scaleX := ssaParser.GetStyleValueAsDouble(Index, 'ScaleX');
  if ssaParser.StyleKeyExists('ScaleY') then
    Result.scaleY := ssaParser.GetStyleValueAsDouble(Index, 'ScaleY');
  Result.spacing := ssaParser.GetStyleValueAsDouble(Index, 'Spacing');
  Result.angle := ssaParser.GetStyleValueAsDouble(Index, 'Angle');
  Result.borderStyle := ssaParser.GetStyleValueAsInteger(Index, 'BorderStyle');
  Result.outline := ssaParser.GetStyleValueAsDouble(Index, 'Outline');
  Result.shadow := ssaParser.GetStyleValueAsDouble(Index, 'Shadow');
  alignment := ssaParser.GetStyleValueAsInteger(Index, 'Alignment');
  if ssaParser.GetIsASS then
    Result.alignment := alignment
  else
    Result.alignment := Ord(SSAToASSAlignment(TSSAAlignment(alignment)));
  Result.marginL := ssaParser.GetStyleValueAsInteger(Index, 'MarginL');
  Result.marginR := ssaParser.GetStyleValueAsInteger(Index, 'MarginR');
  Result.marginV := ssaParser.GetStyleValueAsInteger(Index, 'MarginV');
  Result.alphaLevel := ssaParser.GetStyleValueAsInteger(Index, 'AlphaLevel');
  Result.encoding := ssaParser.GetStyleValueAsInteger(Index, 'Encoding');
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.LoadStylesFromParser(ssaParser : TSSAParser);
var i : integer;
    newStyle : TSSAStyle;
begin
  ClearAll;
  for i := 0 to ssaParser.GetStylesCount-1 do
  begin
    newStyle := ParseSSAStyleAt(ssaParser, i);
    // Skip synthetic no-box companions (see NoBoxStyleSuffix above) - a
    // file this app exported may contain them, but they must never show
    // up here as if they were real, independently-editable styles.
    if IsNoBoxCompanionStyleName(newStyle.name) then
    begin
      newStyle.Free;
      Continue;
    end;
    lstStyles.AddItem(newStyle.name, newStyle);
  end;
  if (lstStyles.Count = 0) then
  begin
    AddDefaultStyle;
  end;
end;

// -----------------------------------------------------------------------------

// Same folder as the main ini (next to the exe if writable, otherwise the
// user's app-data folder) - GetIniFilename (main.pas) already resolves
// that fallback correctly, so this just reuses it rather than duplicating
// the same read-only/app-data logic.
function TStyleForm.GetStorageStylesFilename : WideString;
begin
  Result := WideExtractFilePath(GetIniFilename) + 'StorageStyles.ass';
end;

// -----------------------------------------------------------------------------

// Storage styles live in their own tiny, otherwise-ordinary ASS file (just
// a [Script Info] + [V4+ Styles] section, no dialogue lines) - reusing
// TSSAParser/ParseSSAStyleAt to read it means zero new parsing code, and
// it stays inspectable/editable by hand like any other ASS file if ever
// needed. Missing file (first run) just means an empty storage list.
procedure TStyleForm.LoadStorageStyles;
var
  ssaParser : TSSAParser;
  i : integer;
  newStyle : TSSAStyle;
begin
  ClearStorageList;
  if not WideFileExists(GetStorageStylesFilename) then
    Exit;

  ssaParser := TSSAParser.Create;
  try
    ssaParser.Load(GetStorageStylesFilename);
    for i := 0 to ssaParser.GetStylesCount - 1 do
    begin
      newStyle := ParseSSAStyleAt(ssaParser, i);
      // Same filter as LoadStylesFromParser - see NoBoxStyleSuffix above.
      if IsNoBoxCompanionStyleName(newStyle.name) then
      begin
        newStyle.Free;
        Continue;
      end;
      lstStorageStyles.AddItem(newStyle.name, newStyle);
    end;
  finally
    ssaParser.Free;
  end;
end;

// -----------------------------------------------------------------------------

// Writes the current storage list back out in the same minimal-ASS-file
// shape LoadStorageStyles reads. Called immediately after every change
// (copy in/out) rather than only on form close, so a style someone just
// saved is never lost to a later crash.
procedure TStyleForm.SaveStorageStyles;
var
  Lines : TTntStringList;
  i : integer;
begin
  Lines := TTntStringList.Create;
  try
    Lines.Add('[Script Info]');
    Lines.Add('ScriptType: v4.00+');
    Lines.Add('');
    Lines.Add('[V4+ Styles]');
    Lines.Add('Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, ' +
      'OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ' +
      'ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, ' +
      'MarginR, MarginV, Encoding');
    for i := 0 to lstStorageStyles.Count - 1 do
      Lines.Add(TSSAStyle(lstStorageStyles.Items.Objects[i]).getAsASS);
    Lines.SaveToFile(GetStorageStylesFilename, TEncoding.UTF8);
  finally
    Lines.Free;
  end;
end;

function TStyleForm.GetCount : Integer;
begin
  Result := lstStyles.Count;
end;

function TStyleForm.GetStyleAt(Index : Integer) : TSSAStyle;
begin
  Result := TSSAStyle(lstStyles.Items.Objects[Index]);
end;

procedure TStyleForm.FormShow(Sender: TObject);
begin
  if (lstStyles.Count > 0) then
  begin
    EnableControls(True);
    ShowSelection;
  end;
  FStylesChanged := False;
  ShowSelection;
end;

procedure TStyleForm.CheckChange;
var MaybeChangedStyle : TSSAStyle;
begin
  if lstStyles.ItemIndex <> -1 then
  begin
    MaybeChangedStyle := TSSAStyle.Create;
    MaybeChangedStyle.Assign(GetSelectedStyle);
    FormToData(maybeChangedStyle);
    bttApply.Enabled := not MaybeChangedStyle.Equals(GetSelectedStyle);
    bttReset.Enabled := bttApply.Enabled;
    // MaybeChangedStyle already IS the live-edited style pbPreview needs
    // to show, so hand it over as the new FPreviewStyle instead of
    // freeing it and making pbPreviewPaint recompute the same thing.
    FreeAndNil(FPreviewStyle);
    FPreviewStyle := MaybeChangedStyle;
  end
  else
  begin
    FreeAndNil(FPreviewStyle);
  end;
  pbPreview.Invalidate;
end;

procedure TStyleForm.checkChangedSender(Sender: TObject);
begin
  CheckChange;
end;

// -----------------------------------------------------------------------------

// Outline means two different things depending on Opaque Box: normally
// it's the glyph border thickness, but on export a checked Opaque Box
// reuses this same field as the box's padding (matches how the ASS
// format itself defines BorderStyle 3 - see SaveSubtitlesAsASS in
// main.pas). Relabeling the section header here is cheaper than adding a
// whole new control, and keeps the one value the user actually edits in
// sync with what it currently means.
procedure TStyleForm.UpdateOutlineLabelCaption;
begin
  if chkOpaqueBox.Checked then
  begin
    TntLabel5.Caption := 'Outline (box padding)';
    edOutline.Hint := 'With Opaque Box checked, this sets the padding ' +
      'between the box edges and the text instead of the glyph outline.';
  end
  else
  begin
    TntLabel5.Caption := 'Outline';
    edOutline.Hint := '';
  end;
  edOutline.ShowHint := chkOpaqueBox.Checked;
end;

// -----------------------------------------------------------------------------

// Shows the font actually in effect right now (name, pixel size, and any
// active Bold/Italic) next to the Font button - the live preview above
// already shows what the font looks like, but not its name/size in
// words, which matters when comparing styles or matching a house
// convention.
procedure TStyleForm.UpdateFontInfoLabel;
var
  Flags : WideString;
begin
  if not Assigned(FPreviewFont) then
  begin
    lblFontInfo.Caption := '';
    Exit;
  end;
  Flags := '';
  if fsBold in FPreviewFont.Style then
    Flags := Flags + ', Bold';
  if fsItalic in FPreviewFont.Style then
    Flags := Flags + ', Italic';
  lblFontInfo.Caption := Format('%s, %dpx%s', [FPreviewFont.Name, FPreviewFont.Size, Flags]);
end;

// -----------------------------------------------------------------------------

// The 3x3 grid mirrors the ASS numpad alignment convention directly
// (7 8 9 / 4 5 6 / 1 2 3), so a single button press maps straight onto
// style.alignment with no combining logic needed, unlike the previous
// two separate Horizontal/Vertical radio groups this replaced.
procedure TStyleForm.SetAlignmentButtons(AValue : Integer);
begin
  bttAlign1.Down := (AValue = 1);
  bttAlign2.Down := (AValue = 2);
  bttAlign3.Down := (AValue = 3);
  bttAlign4.Down := (AValue = 4);
  bttAlign5.Down := (AValue = 5);
  bttAlign6.Down := (AValue = 6);
  bttAlign7.Down := (AValue = 7);
  bttAlign8.Down := (AValue = 8);
  bttAlign9.Down := (AValue = 9);
end;

// -----------------------------------------------------------------------------

function TStyleForm.GetAlignmentFromButtons : Integer;
begin
  // Bottom-center (2) is ASS's own conventional default for a style with
  // no alignment set - matches AddDefaultStyle elsewhere in this unit,
  // so this only ever applies if every button somehow ended up up at once.
  Result := 2;
  if bttAlign1.Down then Result := 1
  else if bttAlign2.Down then Result := 2
  else if bttAlign3.Down then Result := 3
  else if bttAlign4.Down then Result := 4
  else if bttAlign5.Down then Result := 5
  else if bttAlign6.Down then Result := 6
  else if bttAlign7.Down then Result := 7
  else if bttAlign8.Down then Result := 8
  else if bttAlign9.Down then Result := 9;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.bttAlignmentClick(Sender: TObject);
begin
  checkChangedSender(Sender);
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.chkOpaqueBoxClick(Sender: TObject);
begin
  checkChangedSender(Sender);
  UpdateOutlineLabelCaption;
end;

// -----------------------------------------------------------------------------

procedure TStyleForm.bttResetClick(Sender: TObject);
begin
  ShowSelection;
end;

function TStyleForm.HaveStylesChanged : Boolean;
begin
  Result := FStylesChanged;
end;

procedure TStyleForm.PreSelect(StyleName : WideString);
var StyleIndex : Integer;
begin
  StyleIndex := lstStyles.Items.IndexOf(StyleName);
  if (StyleIndex <> -1) then
  begin
    lstStyles.ItemIndex := StyleIndex;
  end
  else if (lstStyles.ItemIndex = -1) and (lstStyles.Count > 0) then
  begin
    lstStyles.ItemIndex := 0;
  end;
end;

procedure TStyleForm.ClearAll;
begin
  ClearForm;
  ClearList;
end;

procedure TStyleForm.ConfigureMode(StyleFormMode : TStyleFormMode);
begin
  edScaleX.Enabled := (StyleFormMode = sfmASS);
  edScaleY.Enabled := (StyleFormMode = sfmASS);
  edSpacing.Enabled := (StyleFormMode = sfmASS);
  edAngle.Enabled := (StyleFormMode = sfmASS);

  if (StyleFormMode = sfmASS) then
    FontDialog1.Options := FontDialog1.Options + [fdEffects]
  else
    FontDialog1.Options := FontDialog1.Options - [fdEffects];
end;

procedure TStyleForm.AddDefaultStyle;
var newStyle : TSSAStyle;
begin
  // Create a style with default settings
  newStyle := TSSAStyle.Create;
  newStyle.name := 'Default';
  lstStyles.AddItem(newStyle.name, newStyle);
end;

procedure TStyleForm.FormDestroy(Sender: TObject);
begin
  ClearAll;
  ClearStorageList;
  FUsageCounts.Free;
  FPreviewFont.Free;
  FPreviewStyle.Free;
end;

procedure TStyleForm.OnPopupTrackbarValueChanged(Sender: TObject);
var Panel : TPopupTrackbar;
    Button : TWinControl;
    text : string;
    H, S, L : Single;
begin
  Panel := Sender as TPopupTrackbar;
  Button := Panel.Parent as TWinControl;
  if (Button = bttHValue) then
  begin
    text := 'H=';
    FHue := Panel.Value;
  end
  else if (Button = bttSValue) then
  begin
    text := 'S=';
    FSaturation := Panel.Value;
  end
  else if (Button = bttLValue) then
  begin
    text := 'L=';
    FLuminance := Panel.Value;
  end;
  text := text + IntToStr(Round(Panel.Value));
  Button.SetTextBuf(@text[1]);

  H := FHue / 360.0;
  S := FSaturation / 100.0;
  L := FLuminance / 100.;
  pnlPrimaryColor.Brush.Color := ChangeColorHSL(FPrimaryColor, H, S, L);
  pnlSecondaryColor.Brush.Color := ChangeColorHSL(FSecondaryColor, H, S, L);
  pnlOutlineColor.Brush.Color := ChangeColorHSL(FOutlineColor, H, S, L);
  pnlBackColor.Brush.Color := ChangeColorHSL(FBackColor, H, S, L);
  CheckChange;
end;

procedure TStyleForm.bttHSLButtonClick(Sender: TObject);
var SenderWC : TWinControl;
begin
  SenderWC := Sender as TWinControl;

  if FPopupTrackbar.IsDisplayed then
  begin
    FPopupTrackbar.Close;
    if (FPopupTrackbar.Parent = SenderWC) then
      Exit;
  end;
  if FPopupTrackbar.IsDisplayed then
    FPopupTrackbar.Close;
  FPopupTrackbar.Parent := SenderWC;
  FPopupTrackbar.Width := 200;
  FPopupTrackbar.Height := SenderWC.Height;

  if (Sender = bttHValue) then
  begin
    FPopupTrackbar.MinValue := 0;
    FPopupTrackbar.MaxValue := 360;
    FPopupTrackbar.Value := FHue;
  end
  else if (Sender = bttSValue) then
  begin
    FPopupTrackbar.MinValue := -100;
    FPopupTrackbar.MaxValue := 100;
    FPopupTrackbar.Value := FSaturation;
  end
  else if (Sender = bttLValue) then
  begin
    FPopupTrackbar.MinValue := -100;
    FPopupTrackbar.MaxValue := 100;
    FPopupTrackbar.Value := FLuminance;
  end;

  FPopupTrackbar.Popup;
end;

procedure TStyleForm.ClearHSLBtt;
begin
  FHue := 0;
  FSaturation := 0;
  FLuminance := 0;
  bttHValue.Caption := 'H=0';
  bttSValue.Caption := 'S=0';
  bttLValue.Caption := 'L=0';
  FPopupTrackbar.Value := 0;
  FPrimaryColor := pnlPrimaryColor.Brush.Color;
  FSecondaryColor := pnlSecondaryColor.Brush.Color;
  FOutlineColor := pnlOutlineColor.Brush.Color;
  FBackColor := pnlBackColor.Brush.Color;
end;

procedure TStyleForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) then
  begin
    Close;
  end;
end;

// =============================================================================

initialization
  StyleForm := nil;

// =============================================================================
end.
// =============================================================================
