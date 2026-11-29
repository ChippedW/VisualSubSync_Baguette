// -----------------------------------------------------------------------------
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
// -----------------------------------------------------------------------------

unit LogWindowFormUnit;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Menus, TntCompatUnit, ComCtrls;

type
  // The log text box: a read-only RichEdit (see TLogForm.DoCreate) with
  // inner margins. The margins are set again whenever its window handle is
  // re-created (e.g. on a theme change), otherwise they would be lost.
  TLogRichEdit = class(TRichEdit)
  protected
    procedure CreateWnd; override;
  end;

  TLogLineKind = (llkNormal, llkHeader, llkError);

  TLogForm = class(TForm)
    MainMenu1: TMainMenu;
    Window1: TMenuItem;
    miStayHidden: TMenuItem;
    miClose: TMenuItem;
    miClear: TMenuItem;
    MemoLog: TTntMemo;
    Debug: TMenuItem;
    ListDirectShowfilters1: TMenuItem;
    procedure miCloseClick(Sender: TObject);
    procedure miStayHiddenClick(Sender: TObject);
    procedure miClearClick(Sender: TObject);
    procedure ListDirectShowfilters1Click(Sender: TObject);
  private
    { Private declarations }
    RichLog : TLogRichEdit;
    PopupLog : TPopupMenu;
    procedure AddMessage(const Msg : WideString);
    procedure AppendLine(const Line : WideString; Kind : TLogLineKind);
    function ClassifyLine(const Line : WideString) : TLogLineKind;
    function KindColor(Kind : TLogLineKind) : TColor;
    procedure PopupCopyClick(Sender : TObject);
    procedure PopupSelectAllClick(Sender : TObject);
    procedure PopupClearClick(Sender : TObject);
    procedure PopupLogPopup(Sender : TObject);
  protected
    procedure DoCreate; override;
  public
    { Public declarations }
    procedure LogMsg(const Msg : WideString);
    procedure SilentLogMsg(const Msg : WideString);
    procedure Clear;
  end;

var
  LogForm: TLogForm;

implementation

uses Main, StrUtils, Vcl.Themes, DebugLogUnit;

{$R *.dfm}

const
  // Inner left/right margin of the log text, in pixels at 100%.
  LOG_TEXT_MARGIN = 8;

//------------------------------------------------------------------------------

procedure TLogRichEdit.CreateWnd;
var
  Margin : Integer;
begin
  inherited;
  Margin := MulDiv(LOG_TEXT_MARGIN, CurrentPPI, 96);
  SendMessage(Handle, EM_SETMARGINS, EC_LEFTMARGIN or EC_RIGHTMARGIN,
    MakeLong(Margin, Margin));
end;

//------------------------------------------------------------------------------

// The new log view replaces the old plain memo (MemoLog, kept in the .dfm
// but hidden and no longer used). Everything that writes to the log goes
// through LogMsg / SilentLogMsg / Clear, which keep working as before.
procedure TLogForm.DoCreate;
var
  Item : TMenuItem;
begin
  inherited;

  MemoLog.Visible := False;

  RichLog := TLogRichEdit.Create(Self);
  RichLog.Parent := Self;
  RichLog.Align := alClient;
  RichLog.ReadOnly := True;          // nothing can be typed in by mistake
  RichLog.ScrollBars := ssVertical;
  RichLog.WordWrap := True;
  RichLog.HideSelection := False;
  RichLog.PlainText := False;
  // Clearer than the old 8 pt Courier New, and still fixed-width, so the
  // aligned columns of Quick stats etc. stay aligned.
  RichLog.Font.Name := 'Consolas';
  RichLog.Font.Size := 10;
  RichLog.TabOrder := 0;

  // Right-click menu: Copy / Select all / Clear.
  PopupLog := TPopupMenu.Create(Self);
  PopupLog.OnPopup := PopupLogPopup;
  Item := TMenuItem.Create(PopupLog);
  Item.Caption := 'Copy';
  Item.ShortCut := TextToShortCut('Ctrl+C');
  Item.OnClick := PopupCopyClick;
  PopupLog.Items.Add(Item);
  Item := TMenuItem.Create(PopupLog);
  Item.Caption := 'Select all';
  Item.ShortCut := TextToShortCut('Ctrl+A');
  Item.OnClick := PopupSelectAllClick;
  PopupLog.Items.Add(Item);
  Item := TMenuItem.Create(PopupLog);
  Item.Caption := '-';
  PopupLog.Items.Add(Item);
  Item := TMenuItem.Create(PopupLog);
  Item.Caption := 'Clear';
  Item.OnClick := PopupClearClick;
  PopupLog.Items.Add(Item);
  RichLog.PopupMenu := PopupLog;
end;

//------------------------------------------------------------------------------

procedure TLogForm.miCloseClick(Sender: TObject);
begin
  Visible := False;
end;

procedure TLogForm.LogMsg(const Msg : WideString);
begin
  AddMessage(Msg);
  if (not miStayHidden.Checked) and (Visible = False) then
    Visible := True;
end;

procedure TLogForm.SilentLogMsg(const Msg : WideString);
begin
  AddMessage(Msg);
end;

//------------------------------------------------------------------------------

// One message can hold several lines. A JavaScript error ("... in file.js
// at line N", maybe followed by "-> <code line>") is coloured as a whole;
// any other message line by line.
procedure TLogForm.AddMessage(const Msg : WideString);
var
  Lines : TStringList;
  i : Integer;
  WholeIsJSError : Boolean;
begin
  // Fork: also in the debug log when it is on (plugin errors...)
  DiagLog('Log: ' + StringReplace(Trim(Msg), #13#10, ' | ', [rfReplaceAll]));
  Lines := TStringList.Create;
  try
    Lines.Text := Msg;
    if Lines.Count = 0 then
      Lines.Add('');
    WholeIsJSError := (Pos(' at line ', Lines[0]) > 0) and (Pos(' in ', Lines[0]) > 0);
    for i := 0 to Lines.Count - 1 do
      if WholeIsJSError then
        AppendLine(Lines[i], llkError)
      else
        AppendLine(Lines[i], ClassifyLine(Lines[i]));
  finally
    Lines.Free;
  end;
end;

function TLogForm.ClassifyLine(const Line : WideString) : TLogLineKind;
var
  S : string;
  SpacePos : Integer;
begin
  Result := llkNormal;
  S := Trim(Line);
  // Section titles: "--- Quick stats ----", "--- Start of filters list --->",
  // "<--- End of filters list ---", ...
  if StartsStr('---', S) or StartsStr('<---', S) then
    Exit(llkHeader);
  // Plugin files that couldn't be loaded / found
  if StartsText('Can''t load ', S) or StartsText('Can''t find ', S) then
    Exit(llkError);
  // "2 error(s) found (in 109 ms)." - red only when there ARE errors
  // ("No error found" stays normal).
  if ContainsText(S, ' error(s) found') then
  begin
    SpacePos := Pos(' ', S);
    if (SpacePos > 1) and (StrToIntDef(Copy(S, 1, SpacePos - 1), 0) > 0) then
      Exit(llkError);
  end;
end;

// Two sets of colours, picked from the current theme's text background, so
// red / blue stay readable on both light and dark themes.
function TLogForm.KindColor(Kind : TLogLineKind) : TColor;
var
  Bg : TColor;
  IsDark : Boolean;
begin
  Bg := ColorToRGB(StyleServices.GetSystemColor(clWindow));
  IsDark := (GetRValue(Bg) * 299 + GetGValue(Bg) * 587 + GetBValue(Bg) * 114) div 1000 < 128;
  case Kind of
    llkHeader:
      if IsDark then Result := RGB(110, 180, 255) else Result := RGB(0, 90, 158);
    llkError:
      if IsDark then Result := RGB(255, 110, 110) else Result := RGB(192, 32, 32);
  else
    Result := StyleServices.GetSystemColor(clWindowText);
  end;
end;

procedure TLogForm.AppendLine(const Line : WideString; Kind : TLogLineKind);
var
  Text : WideString;
begin
  if RichLog.GetTextLen > 0 then
    Text := #13 + Line   // a new line, like Lines.Add
  else
    Text := Line;

  // Read-only for the user only: lifted for a moment to add the text.
  RichLog.ReadOnly := False;
  try
    RichLog.SelStart := RichLog.GetTextLen;
    RichLog.SelLength := 0;
    RichLog.SelAttributes.Color := KindColor(Kind);
    if Kind = llkHeader then
      RichLog.SelAttributes.Style := [fsBold]
    else
      RichLog.SelAttributes.Style := [];
    RichLog.SelText := Text;
  finally
    RichLog.ReadOnly := True;
  end;

  // Always show the latest message.
  RichLog.SelStart := RichLog.GetTextLen;
  SendMessage(RichLog.Handle, EM_SCROLLCARET, 0, 0);
end;

//------------------------------------------------------------------------------

procedure TLogForm.PopupLogPopup(Sender : TObject);
begin
  PopupLog.Items[0].Enabled := RichLog.SelLength > 0;   // Copy
end;

procedure TLogForm.PopupCopyClick(Sender : TObject);
begin
  RichLog.CopyToClipboard;
end;

procedure TLogForm.PopupSelectAllClick(Sender : TObject);
begin
  RichLog.SelectAll;
end;

procedure TLogForm.PopupClearClick(Sender : TObject);
begin
  Clear;
end;

//------------------------------------------------------------------------------

procedure TLogForm.miStayHiddenClick(Sender: TObject);
begin
  Visible := False;
end;

procedure TLogForm.miClearClick(Sender: TObject);
begin
  Clear;
end;

procedure TLogForm.Clear;
begin
  RichLog.Clear;
end;

procedure TLogForm.ListDirectShowfilters1Click(Sender: TObject);
var slist : TStringList;
  i : Integer;
begin
  AddMessage('--- Start of filters list --->');
  slist := TStringList.Create;
  try
    MainForm.GetVideoRendererFiltersList(slist);
    for i := 0 to slist.Count - 1 do
      AddMessage(slist[i]);
  finally
    slist.Free;
  end;
  AddMessage('<--- End of filters list ---');
end;

end.
