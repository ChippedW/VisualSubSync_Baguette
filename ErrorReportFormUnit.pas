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

unit ErrorReportFormUnit;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, VirtualTrees, VirtualTrees.Types, VirtualTrees.DrawTree, ComCtrls, Menus, StdCtrls, TntCompatUnit, SubStructUnit;

type
  TErrorType = (etOverlapping, etTooShort, etTooLong, etLineTooLong);

type
  TErrorTreeData = record
    Range : TSubtitleRange;
    Color : TColor;
    GlobalMsg : WideString;
    ContextMsg : WideString; // a context dependant msg (like the number of Char/s reached ...)
    Filename : WideString; // plugin filename
    PluginName : WideString;
    Manual : Boolean; // Fork: Fix all will not change it (MANUAL badge)
  end;
  PErrorTreeData = ^TErrorTreeData;

  TErrorReportForm = class(TForm)
    vtvErrorList: TVirtualDrawTree;
    TntStatusBar1: TTntStatusBar;
    ErrorListPopupMenu: TTntPopupMenu;
    pmiClearAll: TTntMenuItem;
    TntMainMenu1: TTntMainMenu;
    miFile: TTntMenuItem;
    miRecheck: TTntMenuItem;
    miClose: TTntMenuItem;
    N1: TTntMenuItem;
    miPreferences: TTntMenuItem;
    miClearAll: TTntMenuItem;
    N2: TTntMenuItem;
    pmiFixError: TTntMenuItem;
    pmiFixAllXXX: TTntMenuItem;
    pmiFixAllYYY: TTntMenuItem;
    miClear: TTntMenuItem;
    N3: TTntMenuItem;
    pmiSelectAllXXX: TTntMenuItem;
    N4: TTntMenuItem;
    pmiSelectAllYYY: TTntMenuItem;
    miExportToHTML: TTntMenuItem;
    TntSaveDialog1: TTntSaveDialog;
    N5: TTntMenuItem;
    miClearAndSkip: TTntMenuItem;
    pmiClearAllYYY: TTntMenuItem;
    pmiClearAllXXX: TTntMenuItem;
    procedure pmiClearAllClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    // FIX: node height was computed too early in FormCreate, before the
    // control had real font/DC metrics available, producing a height
    // only tall enough for one line - the time/subtitle-text preview
    // lines were being drawn but clipped outside the too-short cell.
    // Recomputing it here, once the form is actually about to be shown,
    // uses real metrics.
    procedure FormShow(Sender: TObject);
    procedure vtvErrorListDrawNode(Sender: TBaseVirtualTree;
      const PaintInfo: TVTPaintInfo);
    procedure FormDestroy(Sender: TObject);
    procedure vtvErrorListDblClick(Sender: TObject);
    procedure miCloseClick(Sender: TObject);
    procedure miClearAllClick(Sender: TObject);
    procedure pmiFixErrorClick(Sender: TObject);
    procedure ErrorListPopupMenuPopup(Sender: TObject);
    procedure pmiFixAllXXXClick(Sender: TObject);
    procedure pmiFixAllYYYClick(Sender: TObject);
    procedure vtvErrorListFocusChanged(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex);
    procedure miClearClick(Sender: TObject);
    procedure pmiSelectAllXXXClick(Sender: TObject);
    procedure pmiSelectAllYYYClick(Sender: TObject);
    procedure miExportToHTMLClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure miClearAndSkipClick(Sender: TObject);
    procedure pmiClearAllYYYClick(Sender: TObject);
    procedure pmiClearAllXXXClick(Sender: TObject);
  private
    { Private declarations }
    BoldFont : HFONT;
    NormalFont : HFONT;
    BadgeFont : HFONT;
    pmiRecheckAfterFix : TTntMenuItem; // Fork: Re-check after a fix
    procedure CreateFont;
    procedure pmiRecheckAfterFixClick(Sender: TObject);

    function CalculateNodeHeight : Integer;
  public
    { Public declarations }
    procedure AddError(Range : TSubtitleRange; Color : TColor;
      GlobalMsg, ContextMsg, Filename, PluginName : WideString;
      Manual : Boolean = False);
    function ManualCount : Integer;
    procedure Clear;
    procedure DeleteError(Range : TSubtitleRange);
    procedure GoToNextError;
    procedure GoToPreviousError;
    procedure FixSelectedErrors;
  end;

var
  ErrorReportForm: TErrorReportForm;

// Fork: layout of an error in the list (see vtvErrorListDrawNode).
const
  NodeLeftMargin : Integer = 16; // after the color bar
  NodeTopMargin : Integer = 6;
  NodeInterline : Double = 1.25;

// Fork: the badge words (variables, so that a translation can change them).
var
  BadgeManualText : WideString = 'MANUAL';
  BadgeAutoText : WideString = 'AUTO';

implementation

uses Types, MiscToolsUnit, Main, PreferencesFormUnit, CursorManager,
  GlobalUnit, Vcl.Themes;

{$R *.dfm}

//------------------------------------------------------------------------------

procedure TErrorReportForm.FormCreate(Sender: TObject);
begin
  // FIX: TCustomForm.Position defaults to poDefaultPosOnly (Delphi's own
  // RTL default since Delphi 2005 - nothing in this project set it that
  // way on purpose, the .dfm simply never overrode it). That means
  // Windows picks its own cascading default position for this window the
  // first time it's actually made visible, silently overriding whatever
  // Left/Top LoadFormPosition (main.pas) had just restored from the ini a
  // moment earlier - confirmed via diagnostic logging: LoadFormPosition
  // correctly applied the saved position, then it was immediately
  // overwritten as soon as Visible := True created the real window
  // handle. poDesigned tells Windows to respect the Left/Top/Width/Height
  // already set (i.e. what LoadFormPosition restored) instead.
  Position := poDesigned;

  // FEATURE: "Re-check after a fix", under the Fix all items (the same
  // setting as File > Re-check after a fix).
  pmiRecheckAfterFix := TTntMenuItem.Create(Self);
  pmiRecheckAfterFix.Caption := 'Re-check after a fix';
  pmiRecheckAfterFix.OnClick := pmiRecheckAfterFixClick;
  ErrorListPopupMenu.Items.Insert(ErrorListPopupMenu.Items.IndexOf(pmiFixAllYYY) + 1, pmiRecheckAfterFix);

  with vtvErrorList do
  begin
    // Fork: Segoe UI, the Windows font, instead of Arial 8.
    Canvas.Font.Name := 'Segoe UI';
    Canvas.Font.Size := 9;
    NodeDataSize := SizeOf(TErrorTreeData);
    TreeOptions.MiscOptions := TreeOptions.MiscOptions + [toReportMode];
    TreeOptions.SelectionOptions := TreeOptions.SelectionOptions + [toFullRowSelect];
    TreeOptions.PaintOptions := TreeOptions.PaintOptions -
      [toShowTreeLines,toShowRoot] +
      [toHideFocusRect]; // Fork: separator drawn in vtvErrorListDrawNode
    // FIX: changing the theme recreates the list's window, and VirtualTrees'
    // AutoScale (toAutoChangeScale) then set every error back to the height
    // of one line of text: the time and text lines were drawn over the next
    // error. The height is computed here (CalculateNodeHeight), not by it.
    TreeOptions.AutoOptions := TreeOptions.AutoOptions - [toAutoChangeScale];
  end;
  CreateFont;
  vtvErrorList.DefaultNodeHeight := CalculateNodeHeight;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.FormShow(Sender: TObject);
var NewHeight : Integer;
    Node : PVirtualNode;
begin
  // FIX: see the comment on the declaration - FormCreate's calculation
  // was happening before the control had real font/DC metrics, giving a
  // too-short height that clipped the time/subtitle-text preview lines.
  NewHeight := CalculateNodeHeight;
  if NewHeight <> vtvErrorList.DefaultNodeHeight then
  begin
    vtvErrorList.DefaultNodeHeight := NewHeight;
    // FIX (follow-up): DefaultNodeHeight only affects nodes created
    // AFTER this point - nodes already added (errors are checked and
    // added to the tree before this form is ever shown) keep whatever
    // height they were given at creation time, from the old, wrong
    // DefaultNodeHeight. Explicitly walking every existing node and
    // resetting its height is what actually makes the fix visible the
    // first time the window opens, not just the second time onward.
    Node := vtvErrorList.GetFirst;
    while Assigned(Node) do
    begin
      vtvErrorList.NodeHeight[Node] := NewHeight;
      Node := vtvErrorList.GetNext(Node);
    end;
    vtvErrorList.Invalidate;
  end;
end;

//------------------------------------------------------------------------------

function TErrorReportForm.CalculateNodeHeight : Integer;
var OldFont : HFONT;
    DC : HDC;
    xysize : Size;
begin
  Result := 0;
  DC := vtvErrorList.Canvas.Handle;
  Result := Result + NodeTopMargin;
  OldFont := SelectObject(DC, BoldFont);
  GetTextExtentPoint32W(DC, 'W', 1, xysize);
  Result := Round(Result + (xysize.cy * NodeInterline));
  SelectObject(DC, NormalFont);
  GetTextExtentPoint32W(DC, 'W', 1, xysize);
  Result := Round(Result + (xysize.cy * NodeInterline));
  GetTextExtentPoint32W(DC, 'W', 1, xysize);
  Result := Round(Result + (xysize.cy * NodeInterline));
  SelectObject(DC, OldFont);
  Result := Result + NodeTopMargin;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.Clear;
begin
  vtvErrorList.Clear;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.pmiClearAllClick(Sender: TObject);
begin
  Clear;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.CreateFont;
var FontLOG : LOGFONT;
begin
  if BoldFont <> 0 then
    DeleteObject(BoldFont);
  if NormalFont <> 0 then
    DeleteObject(NormalFont);
  ZeroMemory(@FontLOG, SizeOf(FontLOG));
  StrCopy(FontLOG.lfFaceName,PChar(vtvErrorList.Canvas.Font.Name));
  FontLOG.lfHeight := vtvErrorList.Canvas.Font.Height;
  FontLOG.lfCharSet := vtvErrorList.Canvas.Font.Charset;
  FontLOG.lfQuality := CLEARTYPE_QUALITY;
  FontLOG.lfWeight := FW_SEMIBOLD;
  BoldFont := CreateFontIndirect(FontLOG);
  FontLOG.lfWeight := FW_NORMAL;
  NormalFont := CreateFontIndirect(FontLOG);
  if BadgeFont <> 0 then
    DeleteObject(BadgeFont);
  FontLOG.lfHeight := Round(vtvErrorList.Canvas.Font.Height * 0.8);
  FontLOG.lfWeight := FW_BOLD;
  BadgeFont := CreateFontIndirect(FontLOG);
end;

//------------------------------------------------------------------------------

// Fork: a more modern look that follows the theme (Default, Dark, Slate
// Gray, Amethyst): a rounded bar of the check's color on the left, the
// message on the first line with a badge on the right (MANUAL: Fix all
// will not change it, it must be fixed by hand; AUTO: Fix all fixes it),
// then the times and the text in a softer color. Long lines end with "...".
// The colors come from the active VCL style, except the badges' own colors
// (a light and a dark version).

function ErrMixColor(A, B : TColor; Amount : Double) : TColor;
var CA, CB : Cardinal;
begin
  CA := ColorToRGB(A); CB := ColorToRGB(B);
  Result := RGB(
    Round(GetRValue(CA) * (1 - Amount) + GetRValue(CB) * Amount),
    Round(GetGValue(CA) * (1 - Amount) + GetGValue(CB) * Amount),
    Round(GetBValue(CA) * (1 - Amount) + GetBValue(CB) * Amount));
end;

function ErrIsDarkColor(C : TColor) : Boolean;
var CC : Cardinal;
begin
  CC := ColorToRGB(C);
  Result := (GetRValue(CC) * 299 + GetGValue(CC) * 587 + GetBValue(CC) * 114) div 1000 < 128;
end;

procedure TErrorReportForm.vtvErrorListDrawNode(Sender: TBaseVirtualTree;
  const PaintInfo: TVTPaintInfo);
var x, y, LineH, BadgeW, BadgeH, BadgeX, BadgeY : Integer;
    OldColor : Cardinal;
    OldFont : HFONT;
    DC : HDC;
    Msg, Badge : WideString;
    xysize : Size;
    pErrorData : PErrorTreeData;
    OldBrush, CurrentBrush : HBRUSH;
    OldPen, CurrentPen : HPEN;
    R, TextR : TRect;
    TextColor, BackColor, SoftColor : TColor;
    BadgeFill, BadgeBorder, BadgeInk : TColor;
    Dark : Boolean;
const
  DT_LINE = DT_SINGLELINE or DT_NOPREFIX or DT_END_ELLIPSIS or DT_VCENTER;
begin
  pErrorData := vtvErrorList.GetNodeData(PaintInfo.Node);
  R := PaintInfo.CellRect;

  vtvErrorList.Canvas.Lock;
  DC := PaintInfo.Canvas.Handle;
  OldColor := GetTextColor(DC);
  SetBKMode(DC, TRANSPARENT);

  BackColor := StyleServices.GetSystemColor(clWindow);
  if (vtvErrorList.Focused) and (vtvErrorList.Selected[PaintInfo.Node]) then
  begin
    TextColor := StyleServices.GetSystemColor(clHighlightText);
    BackColor := StyleServices.GetSystemColor(clHighlight);
  end
  else
    TextColor := StyleServices.GetSystemColor(clWindowText);
  SoftColor := ErrMixColor(TextColor, BackColor, 0.38);
  Dark := ErrIsDarkColor(StyleServices.GetSystemColor(clWindow));

  // Color bar of the check
  CurrentPen := CreatePen(PS_SOLID, 1, ColorToRGB(pErrorData.Color));
  OldPen := SelectObject(DC, CurrentPen);
  CurrentBrush := CreateSolidBrush(ColorToRGB(pErrorData.Color));
  OldBrush := SelectObject(DC, CurrentBrush);
  RoundRect(DC, R.Left + 5, R.Top + NodeTopMargin, R.Left + 9,
    R.Bottom - NodeTopMargin, 4, 4);
  SelectObject(DC, OldBrush);
  DeleteObject(CurrentBrush);
  SelectObject(DC, OldPen);
  DeleteObject(CurrentPen);

  x := R.Left + NodeLeftMargin;
  y := R.Top + NodeTopMargin;

  // Badge
  OldFont := SelectObject(DC, BoldFont);
  GetTextExtentPoint32W(DC, 'W', 1, xysize);
  LineH := Round(xysize.cy * NodeInterline);
  if pErrorData.Manual then
  begin
    Badge := BadgeManualText;
    if Dark then
    begin
      BadgeFill := RGB($63, $38, $06); BadgeBorder := RGB($BA, $75, $17); BadgeInk := RGB($FA, $C7, $75);
    end else begin
      BadgeFill := RGB($FA, $EE, $DA); BadgeBorder := RGB($BA, $75, $17); BadgeInk := RGB($63, $38, $06);
    end;
  end
  else
  begin
    Badge := BadgeAutoText;
    if Dark then
    begin
      BadgeFill := RGB($27, $50, $0A); BadgeBorder := RGB($63, $99, $22); BadgeInk := RGB($C0, $DD, $97);
    end else begin
      BadgeFill := RGB($EA, $F3, $DE); BadgeBorder := RGB($97, $C4, $59); BadgeInk := RGB($27, $50, $0A);
    end;
  end;
  SelectObject(DC, BadgeFont);
  GetTextExtentPoint32W(DC, PWideChar(Badge), Length(Badge), xysize);
  BadgeW := xysize.cx + 14;
  BadgeH := xysize.cy + 4;
  BadgeX := R.Right - BadgeW - 8;
  BadgeY := y + (LineH - BadgeH) div 2;
  CurrentPen := CreatePen(PS_SOLID, 1, BadgeBorder);
  OldPen := SelectObject(DC, CurrentPen);
  CurrentBrush := CreateSolidBrush(BadgeFill);
  OldBrush := SelectObject(DC, CurrentBrush);
  RoundRect(DC, BadgeX, BadgeY, BadgeX + BadgeW, BadgeY + BadgeH, BadgeH, BadgeH);
  SelectObject(DC, OldBrush);
  DeleteObject(CurrentBrush);
  SelectObject(DC, OldPen);
  DeleteObject(CurrentPen);
  SetTextColor(DC, BadgeInk);
  TextR := Rect(BadgeX, BadgeY, BadgeX + BadgeW, BadgeY + BadgeH);
  DrawTextW(DC, PWideChar(Badge), Length(Badge), TextR,
    DT_SINGLELINE or DT_NOPREFIX or DT_CENTER or DT_VCENTER);

  // Message
  SelectObject(DC, BoldFont);
  SetTextColor(DC, ColorToRGB(TextColor));
  Msg := pErrorData.GlobalMsg + PluginOriginTag(pErrorData.Filename);
  if pErrorData.ContextMsg <> '' then
    Msg := Msg + ' (' + pErrorData.ContextMsg +')';
  TextR := Rect(x, y, BadgeX - 8, y + LineH);
  DrawTextW(DC, PWideChar(Msg), Length(Msg), TextR, DT_LINE);
  y := y + LineH;

  // Times, then the text
  SelectObject(DC, NormalFont);
  GetTextExtentPoint32W(DC, 'W', 1, xysize);
  LineH := Round(xysize.cy * NodeInterline);
  SetTextColor(DC, ColorToRGB(SoftColor));
  Msg := TimeMsToString(pErrorData.Range.StartTime) + '  ' + WideChar($2192) + '  ' +
    TimeMsToString(pErrorData.Range.StopTime);
  TextR := Rect(x, y, R.Right - 8, y + LineH);
  DrawTextW(DC, PWideChar(Msg), Length(Msg), TextR, DT_LINE);
  y := y + LineH;

  SetTextColor(DC, ColorToRGB(ErrMixColor(TextColor, BackColor, 0.18)));
  Msg := StringConvertCRLFToPipe(pErrorData.Range.Text);
  TextR := Rect(x, y, R.Right - 8, y + LineH);
  DrawTextW(DC, PWideChar(Msg), Length(Msg), TextR, DT_LINE);

  // Separator, visible in the light and the dark themes
  CurrentPen := CreatePen(PS_SOLID, 1, ColorToRGB(ErrMixColor(
    StyleServices.GetSystemColor(clWindowText), StyleServices.GetSystemColor(clWindow), 0.85)));
  OldPen := SelectObject(DC, CurrentPen);
  MoveToEx(DC, R.Left, R.Bottom - 1, nil);
  LineTo(DC, R.Right, R.Bottom - 1);
  SelectObject(DC, OldPen);
  DeleteObject(CurrentPen);

  if (vtvErrorList.FocusedNode = PaintInfo.Node) then
    DrawFocusRect(DC, PaintInfo.CellRect);

  SelectObject(DC, OldFont);
  SetTextColor(DC, OldColor);
  vtvErrorList.Canvas.Unlock;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.FormDestroy(Sender: TObject);
begin
  if BoldFont <> 0 then
    DeleteObject(BoldFont);
  if NormalFont <> 0 then
    DeleteObject(NormalFont);
  if BadgeFont <> 0 then
    DeleteObject(BadgeFont);
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.AddError(Range : TSubtitleRange; Color : TColor;
  GlobalMsg, ContextMsg, Filename, PluginName : WideString; Manual : Boolean);
var Node : PVirtualNode;
    pError : PErrorTreeData;
begin

  if MainForm.CurrentProject.SearchSkippedSubOnErrorCheck(StringConvertCRLFToPipe(Range.Text)) then
    Exit;

  Node := vtvErrorList.AddChild(nil);
  pError := vtvErrorList.GetNodeData(Node);
  pError.Color := Color;
  pError.Range := Range;
  pError.GlobalMsg := GlobalMsg;
  pError.ContextMsg := ContextMsg;
  pError.Filename := Filename;
  pError.PluginName := PluginName;
  pError.Manual := Manual;
end;

//------------------------------------------------------------------------------

function TErrorReportForm.ManualCount : Integer;
var Node : PVirtualNode;
begin
  Result := 0;
  Node := vtvErrorList.GetFirst;
  while Assigned(Node) do
  begin
    if PErrorTreeData(vtvErrorList.GetNodeData(Node)).Manual then
      Inc(Result);
    Node := vtvErrorList.GetNext(Node);
  end;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.vtvErrorListDblClick(Sender: TObject);
var pError : PErrorTreeData;
begin
  if Assigned(vtvErrorList.FocusedNode) then
  begin
    pError := vtvErrorList.GetNodeData(vtvErrorList.FocusedNode);
    MainForm.SelectNode(pError.Range.Node);
  end
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.DeleteError(Range : TSubtitleRange);
var Node : PVirtualNode;
    NodeData : PErrorTreeData;
    DeleteList : TList;
    i : integer;
begin
  DeleteList := TList.Create;
  Node := vtvErrorList.GetFirst;
  while Assigned(Node) do
  begin
    NodeData := vtvErrorList.GetNodeData(Node);
    if Range = NodeData.Range then
      DeleteList.Add(Node);
    Node := vtvErrorList.GetNext(Node);
  end;
  for i:=0 to DeleteList.Count-1 do
    vtvErrorList.DeleteNode(PVirtualNode(DeleteList[i]));
  DeleteList.Free;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.miCloseClick(Sender: TObject);
begin
  Close;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.miClearAllClick(Sender: TObject);
begin
  Clear;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.FixSelectedErrors;
var ErrorLst : TList;
    Node : PVirtualNode;
    CM : ICursorManager;
begin
  CM := TCursorManager.Create(crHourGlass);
  ErrorLst := TList.Create;
  Node := vtvErrorList.GetFirstSelected;
  while Assigned(Node) do
  begin
    ErrorLst.Add(vtvErrorList.GetNodeData(Node));
    Node := vtvErrorList.GetNextSelected(Node);
  end;
  MainForm.FixErrorInList(ErrorLst);
  ErrorLst.Free;
  vtvErrorList.Repaint;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.pmiFixErrorClick(Sender: TObject);
begin
  FixSelectedErrors;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.ErrorListPopupMenuPopup(Sender: TObject);
var Node : PVirtualNode;
    NodeData : PErrorTreeData;
    pmiFixErrorEnabled : Boolean;
begin
  pmiFixErrorEnabled := False;
  Node := vtvErrorList.GetFirstSelected;
  while Assigned(Node) and (not pmiFixErrorEnabled) do
  begin
    NodeData := vtvErrorList.GetNodeData(Node);
    pmiFixErrorEnabled := pmiFixErrorEnabled or MainForm.CanFixError(NodeData.Filename);
    Node := vtvErrorList.GetNextSelected(Node);
  end;
  pmiFixError.Enabled := pmiFixErrorEnabled;

  pmiFixAllXXX.Enabled := False;
  pmiFixAllYYY.Enabled := False;
  if pmiFixErrorEnabled and (vtvErrorList.SelectedCount = 1) then
  begin
    pmiFixAllXXX.Enabled := True;
    NodeData := vtvErrorList.GetNodeData(vtvErrorList.FocusedNode);
    pmiFixAllYYY.Enabled := (NodeData.ContextMsg <> '');
  end;

  pmiSelectAllXXX.Enabled := (vtvErrorList.FocusedNode <> nil);
  pmiSelectAllYYY.Enabled := (vtvErrorList.FocusedNode <> nil);
  pmiRecheckAfterFix.Checked := MainForm.ConfigObject.RecheckAfterFix;
  pmiRecheckAfterFix.Caption := MainForm.RecheckAfterFixCaption;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.pmiRecheckAfterFixClick(Sender: TObject);
begin
  MainForm.MenuItemRecheckAfterFixClick(Sender);
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.pmiFixAllXXXClick(Sender: TObject);
var ErrorLst : TList;
    Node : PVirtualNode;
    FocusedNodeData, NodeData : PErrorTreeData;
    CM : ICursorManager;
begin
  CM := TCursorManager.Create(crHourGlass);
  if Assigned(vtvErrorList.FocusedNode) then
  begin
    FocusedNodeData := vtvErrorList.GetNodeData(vtvErrorList.FocusedNode);
    ErrorLst := TList.Create;
    Node := vtvErrorList.GetFirst;
    while Assigned(Node) do
    begin
      NodeData := vtvErrorList.GetNodeData(Node);
      if (NodeData.PluginName = FocusedNodeData.PluginName) then
        ErrorLst.Add(NodeData);
      Node := vtvErrorList.GetNext(Node);
    end;
    MainForm.FixErrorInList(ErrorLst);
    ErrorLst.Free;
    vtvErrorList.Repaint;
  end;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.pmiFixAllYYYClick(Sender: TObject);
var ErrorLst : TList;
    Node : PVirtualNode;
    FocusedNodeData, NodeData : PErrorTreeData;
    CM : ICursorManager;
begin
  CM := TCursorManager.Create(crHourGlass);
  if Assigned(vtvErrorList.FocusedNode) then
  begin
    FocusedNodeData := vtvErrorList.GetNodeData(vtvErrorList.FocusedNode);
    ErrorLst := TList.Create;
    Node := vtvErrorList.GetFirst;
    while Assigned(Node) do
    begin
      NodeData := vtvErrorList.GetNodeData(Node);
      if (NodeData.PluginName = FocusedNodeData.PluginName) and
         (NodeData.ContextMsg = FocusedNodeData.ContextMsg) then
      begin
        ErrorLst.Add(NodeData);
      end;
      Node := vtvErrorList.GetNext(Node);
    end;
    MainForm.FixErrorInList(ErrorLst);
    ErrorLst.Free;
    vtvErrorList.Repaint;
  end;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.vtvErrorListFocusChanged(
  Sender: TBaseVirtualTree; Node: PVirtualNode; Column: TColumnIndex);
var pError : PErrorTreeData;
begin
  if Assigned(vtvErrorList.FocusedNode) then
  begin
    pError := vtvErrorList.GetNodeData(vtvErrorList.FocusedNode);
    MainForm.SelectNode(pError.Range.Node);
  end
end;

//------------------------------------------------------------------------------

// FIX (0.9.5): with no error chosen in the list yet (right after Check
// errors), Next error and Previous error did nothing (VSS 2): they now go to
// the first error, or the last one.
procedure TErrorReportForm.GoToNextError;
var NextNode : PVirtualNode;

begin
  if not Assigned(vtvErrorList.FocusedNode) then
  begin
    NextNode := vtvErrorList.GetFirst;
    if Assigned(NextNode) then
    begin
      vtvErrorList.ClearSelection;
      vtvErrorList.Selected[NextNode] := True;
      vtvErrorList.FocusedNode := NextNode;
    end;
  end
  else
  begin
    NextNode := vtvErrorList.GetNext(vtvErrorList.FocusedNode);
    if Assigned(NextNode) then
    begin
      vtvErrorList.Selected[vtvErrorList.FocusedNode] := False;
      vtvErrorList.Selected[NextNode] := True;
      vtvErrorList.FocusedNode := NextNode;
    end;
  end
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.GoToPreviousError;
var PreviousNode : PVirtualNode;

begin
  if not Assigned(vtvErrorList.FocusedNode) then
  begin
    PreviousNode := vtvErrorList.GetLast;
    if Assigned(PreviousNode) then
    begin
      vtvErrorList.ClearSelection;
      vtvErrorList.Selected[PreviousNode] := True;
      vtvErrorList.FocusedNode := PreviousNode;
    end;
  end
  else
  begin
    PreviousNode := vtvErrorList.GetPrevious(vtvErrorList.FocusedNode);
    if Assigned(PreviousNode) then
    begin
      vtvErrorList.Selected[vtvErrorList.FocusedNode] := False;
      vtvErrorList.Selected[PreviousNode] := True;
      vtvErrorList.FocusedNode := PreviousNode;
    end;
  end
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.miClearClick(Sender: TObject);
var FirstSel, Cursor : PVirtualNode;
begin
  FirstSel := vtvErrorList.GetFirstSelected;
  Cursor := FirstSel;
  while Assigned(Cursor) do
  begin
    if (not (vsSelected in Cursor.States)) then
      Break;
    Cursor := vtvErrorList.GetNext(Cursor);
  end;

  if not Assigned(Cursor) and Assigned(FirstSel) then
  begin
    Cursor := vtvErrorList.GetPrevious(FirstSel);
  end;
  vtvErrorList.DeleteSelectedNodes;
  if Assigned(Cursor) then
  begin
    vtvErrorList.FocusedNode := Cursor;
    vtvErrorList.Selected[Cursor] := True;
  end;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.pmiSelectAllXXXClick(Sender: TObject);
var Node : PVirtualNode;
    FocusedNodeData, NodeData : PErrorTreeData;
begin
  if Assigned(vtvErrorList.FocusedNode) then
  begin
    FocusedNodeData := vtvErrorList.GetNodeData(vtvErrorList.FocusedNode);
    Node := vtvErrorList.GetFirst;
    while Assigned(Node) do
    begin
      NodeData := vtvErrorList.GetNodeData(Node);
      if (NodeData.PluginName = FocusedNodeData.PluginName) then
      begin
        MainForm.vtvSubsList.Selected[NodeData.Range.Node] := True;
      end;
      Node := vtvErrorList.GetNext(Node);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.pmiSelectAllYYYClick(Sender: TObject);
var Node : PVirtualNode;
    FocusedNodeData, NodeData : PErrorTreeData;
begin
  if Assigned(vtvErrorList.FocusedNode) then
  begin
    FocusedNodeData := vtvErrorList.GetNodeData(vtvErrorList.FocusedNode);
    Node := vtvErrorList.GetFirst;
    while Assigned(Node) do
    begin
      NodeData := vtvErrorList.GetNodeData(Node);
      if (NodeData.PluginName = FocusedNodeData.PluginName) and
         (NodeData.ContextMsg = FocusedNodeData.ContextMsg) then
      begin
        MainForm.vtvSubsList.Selected[NodeData.Range.Node] := True;
      end;
      Node := vtvErrorList.GetNext(Node);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.miExportToHTMLClick(Sender: TObject);
var Node : PVirtualNode;
    pErrorData : PErrorTreeData;
    FS : TTntFileStream;
    Msg : string;

    procedure WriteStringLnStream(s : string; Stream : TStream);
    begin
      s := s + #13#10;
      Stream.Write(s[1], Length(s));
    end;
begin
  TntSaveDialog1.Filter := 'HTML file (*.html)|*.html';
  TntSaveDialog1.DefaultExt := 'html';
  if TntSaveDialog1.Execute then
  begin
    FS := TTntFileStream.Create(TntSaveDialog1.FileName, fmCreate);
    WriteStringLnStream('<html>', FS);
    Msg := '<head>' + #13#10 +
		'<meta http-equiv="Content-Type" content="text/html; charset=utf-8" >' + #13#10 +
    '<title>VisualSubSync error report</title>' + #13#10 +
    '<style type="text/css">' + #13#10 +
    'body { text-align: center;	}' + #13#10 +
    'td { padding-left: 5px; padding-right: 5px; }' + #13#10 +
    '.MainColumn { width: 90%; margin: auto; }' + #13#10 +
    '.HeaderColor { background-color: #BBDDFF; }' + #13#10 +
    '.HeaderError { background-color: #BBDDFF; }' + #13#10 +
		'.HeaderIndex { background-color: #BBDDFF; }' + #13#10 +
		'.HeaderFromTo { background-color: #BBDDFF; }' + #13#10 +
		'.HeaderText { background-color: #DDEEFF; }' + #13#10 +
    '.CellIndex { background-color: #DDDDDD; text-align: center; }' + #13#10 +
    '.CellFromTo { background-color: #DDDDDD; text-align: center; white-space: nowrap; }' + #13#10 +
    '.CellText { background-color: #EEEEEE; }' + #13#10 +
    '.CellError { background-color: #DDDDDD; white-space: nowrap; }' + #13#10 +
    '.Title { font-size: 180%; margin-bottom: 1em; }' + #13#10 +
    '.Footer { text-align: center; font-size: 60%; margin-top: 1em; }' + #13#10 +
    '.Project { text-align: left; font-size: 120%; margin-bottom: 1em; }' + #13#10 +
    '</style>' + #13#10 +
    '</head>';
    WriteStringLnStream(Msg, FS);
    WriteStringLnStream('<body>', FS);
    WriteStringLnStream('<div class="MainColumn">', FS);
    WriteStringLnStream('<div class="Title">VisualSubSync error report</div>', FS);
    Msg := '<div class="Project">Project : ' + g_GlobalContext.CurrentProject.Filename + '</div>';
    WriteStringLnStream(Msg, FS);
    Msg := '<table style="margin: auto;">';
    WriteStringLnStream(Msg, FS);
    // Table header
    Msg := '<tr>' + #13#10 +
      '<th class="HeaderColor">Color</th>' + #13#10 +
      '<th class="HeaderError">Error</th>' + #13#10 +
      '<th class="HeaderIndex">Index</th>' + #13#10 +
      '<th class="HeaderFromTo">From - To</th>' + #13#10 +
      '<th class="HeaderText">Text</th>' + #13#10 +
      '</tr>';
    WriteStringLnStream(Msg, FS);
    // Table content
    Node := vtvErrorList.GetFirst;
    while Assigned(Node) do
    begin
      pErrorData := vtvErrorList.GetNodeData(Node);
      Msg := '<tr>';
      Msg := Msg + '<td style="border: 1px solid black; background-color: #' + IntToHex(SwapColor(pErrorData.Color), 6) + ';">&nbsp;&nbsp;</td>';
      Msg := Msg + '<td class="CellError">' + UTF8Encode(pErrorData.GlobalMsg) + '<br><i>' + UTF8Encode(pErrorData.ContextMsg) + '</i>';
      // Fork: same badge as in the list
      if pErrorData.Manual then
        Msg := Msg + ' <b style="color: #633806; background-color: #FAEEDA; border: 1px solid #BA7517; border-radius: 8px; padding: 0 6px; font-size: 80%;">' + UTF8Encode(BadgeManualText) + '</b>'
      else
        Msg := Msg + ' <b style="color: #27500A; background-color: #EAF3DE; border: 1px solid #97C459; border-radius: 8px; padding: 0 6px; font-size: 80%;">' + UTF8Encode(BadgeAutoText) + '</b>';
      Msg := Msg + '</td>';
      Msg := Msg + '<td class="CellIndex">' + IntToStr(pErrorData.Range.Node.Index + 1) + '</td>';
      Msg := Msg + '<td class="CellFromTo">' + TimeMsToString(pErrorData.Range.StartTime)
        + ' - ' + TimeMsToString(pErrorData.Range.StopTime) + '</td>';
      Msg := Msg + '<td class="CellText">' + UTF8Encode(StringConvertCRLFToBR(pErrorData.Range.Text)) + '</td>';
      Msg := Msg + '</tr>';
      WriteStringLnStream(Msg, FS);
      Node := vtvErrorList.GetNext(Node);
    end;
    WriteStringLnStream('</table>', FS);
    Msg := '<div class="Footer">Generated by <a href="http://visualsubsync.coreforge.org">VisualSubSync</a> ' + g_ApplicationVersion.VersionString + '</div>';
    WriteStringLnStream(Msg, FS);
    WriteStringLnStream('</div>', FS);
    WriteStringLnStream('</body>', FS);
    WriteStringLnStream('</html>', FS);
    FS.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TErrorReportForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) then
  begin
    Close;
  end;
end;

//------------------------------------------------------------------------------
procedure TErrorReportForm.miClearAndSkipClick(Sender: TObject);
var FirstSel, Cursor : PVirtualNode;
    pErrorData : PErrorTreeData;
begin
  FirstSel := vtvErrorList.GetFirstSelected;
  Cursor := FirstSel;
  while Assigned(Cursor) do
  begin
    if (not (vsSelected in Cursor.States)) then
      Break;

    pErrorData := vtvErrorList.GetNodeData(Cursor);
    MainForm.CurrentProject.SaveSkippedSubOnErrorCheck(StringConvertCRLFToPipe(pErrorData.Range.Text));

    Cursor := vtvErrorList.GetNext(Cursor);

  end;

  if not Assigned(Cursor) and Assigned(FirstSel) then
  begin
    Cursor := vtvErrorList.GetPrevious(FirstSel);
  end;
  vtvErrorList.DeleteSelectedNodes;
  if Assigned(Cursor) then
  begin
    vtvErrorList.FocusedNode := Cursor;
    vtvErrorList.Selected[Cursor] := True;
  end;

end;

procedure TErrorReportForm.pmiClearAllYYYClick(Sender: TObject);
var Node : PVirtualNode;
    FocusedNodeData, NodeData : PErrorTreeData;
    FocusedNodeDataPluginName,  FocusedNodeDataContextMsg : WideString;
begin
  if Assigned(vtvErrorList.FocusedNode) then
  begin
    FocusedNodeData := vtvErrorList.GetNodeData(vtvErrorList.FocusedNode);
    FocusedNodeDataPluginName := FocusedNodeData.PluginName;
    FocusedNodeDataContextMsg := FocusedNodeData.ContextMsg;
    Node := vtvErrorList.GetFirst;
    while Assigned(Node) do
    begin
      NodeData := vtvErrorList.GetNodeData(Node);
      if (NodeData.PluginName = FocusedNodeDataPluginName) and
         (NodeData.ContextMsg = FocusedNodeDataContextMsg) then
         begin
           Node := vtvErrorList.GetNext(Node);
           continue;
         end
      else vtvErrorList.DeleteNode(Node);
      Node := vtvErrorList.GetNext(Node);
    end;
  end;
end;

procedure TErrorReportForm.pmiClearAllXXXClick(Sender: TObject);
var Node : PVirtualNode;
    FocusedNodeData, NodeData : PErrorTreeData;
    FocusedNodeDataPluginName,  FocusedNodeDataContextMsg : WideString;
begin
  if Assigned(vtvErrorList.FocusedNode) then
  begin
    FocusedNodeData := vtvErrorList.GetNodeData(vtvErrorList.FocusedNode);
    FocusedNodeDataPluginName := FocusedNodeData.PluginName;
    FocusedNodeDataContextMsg := FocusedNodeData.ContextMsg;
    Node := vtvErrorList.GetFirst;
    while Assigned(Node) do
    begin
      NodeData := vtvErrorList.GetNodeData(Node);
      if (NodeData.PluginName <> FocusedNodeDataPluginName) or
         (NodeData.ContextMsg <> FocusedNodeDataContextMsg) then
         begin
           Node := vtvErrorList.GetNext(Node);
           continue;
         end
      else vtvErrorList.DeleteNode(Node);
      Node := vtvErrorList.GetNext(Node);
    end;
  end;
end;

end.
//------------------------------------------------------------------------------

