unit CurrentSettingsFormUnit;

// FEATURE (VisualSubSync_Baguette): "Current settings..." window (File menu).
// Depending on the version (VSS 2, Enhanced, Spirit), a setting came from
// the Preferences, the project or the preset, or was fixed in the program,
// with no way to know which one applied. This window lists the settings in
// use, their value and where each one comes from. It only shows them: the
// rows are built by TMainForm.GetCurrentSettings (main.pas).
// GPL v2, like the rest of VisualSubSync.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.Clipbrd;

// Rows: one per setting, "Group<TAB>Setting<TAB>Value<TAB>Origin".
procedure ShowCurrentSettings(Rows : TStrings);

implementation

type
  TCurrentSettingsForm = class(TForm)
  private
    FList : TListView;
    FRows : TStrings;
    procedure CopyClick(Sender : TObject);
    procedure FormKeyDown(Sender : TObject; var Key : Word; Shift : TShiftState);
  public
    constructor CreateFor(Rows : TStrings);
  end;

procedure SplitRow(const Row : string; out Group, Name, Value, Origin : string);
var P : TArray<string>;
begin
  P := Row.Split([#9]);
  Group := ''; Name := ''; Value := ''; Origin := '';
  if Length(P) > 0 then Group := P[0];
  if Length(P) > 1 then Name := P[1];
  if Length(P) > 2 then Value := P[2];
  if Length(P) > 3 then Origin := P[3];
end;

constructor TCurrentSettingsForm.CreateFor(Rows : TStrings);
var Top, Bottom : TPanel;
    Note : TLabel;
    BtnCopy, BtnClose : TButton;
    Col : TListColumn;
    i, G : Integer;
    Group, Name, Value, Origin, LastGroup : string;
    Item : TListItem;
    LG : TListGroup;
begin
  inherited CreateNew(Application);
  FRows := Rows;
  Caption := 'Current settings';
  Position := poOwnerFormCenter;
  BorderIcons := [biSystemMenu, biMaximize];
  KeyPreview := True;
  OnKeyDown := FormKeyDown;
  Width := MulDiv(900, Screen.PixelsPerInch, 96);
  Height := MulDiv(640, Screen.PixelsPerInch, 96);

  Top := TPanel.Create(Self);
  Top.Parent := Self;
  Top.Align := alTop;
  Top.BevelOuter := bvNone;
  Top.Height := MulDiv(44, Screen.PixelsPerInch, 96);
  Note := TLabel.Create(Self);
  Note.Parent := Top;
  Note.Align := alClient;
  Note.AlignWithMargins := True;
  Note.WordWrap := True;
  Note.Caption := 'The settings in use now, and where each one comes from: the active preset, ' +
    'the project, the app (Preferences), or a rule built into the program (e.g. a check that ' +
    'only runs for one language). What the preset does not set comes from the app.';

  Bottom := TPanel.Create(Self);
  Bottom.Parent := Self;
  Bottom.Align := alBottom;
  Bottom.BevelOuter := bvNone;
  Bottom.Height := MulDiv(40, Screen.PixelsPerInch, 96);
  BtnClose := TButton.Create(Self);
  BtnClose.Parent := Bottom;
  BtnClose.Caption := 'Close';
  BtnClose.Name := 'btnClose';
  BtnClose.Cancel := True;
  BtnClose.ModalResult := mrOk;
  BtnClose.Align := alRight;
  BtnClose.AlignWithMargins := True;
  BtnClose.Width := MulDiv(90, Screen.PixelsPerInch, 96);
  BtnCopy := TButton.Create(Self);
  BtnCopy.Parent := Bottom;
  BtnCopy.Caption := 'Copy as text';
  BtnCopy.Name := 'btnCopy';
  BtnCopy.Align := alRight;
  BtnCopy.AlignWithMargins := True;
  BtnCopy.Width := MulDiv(110, Screen.PixelsPerInch, 96);
  BtnCopy.OnClick := CopyClick;

  FList := TListView.Create(Self);
  FList.Parent := Self;
  FList.Name := 'lvSettings';
  FList.Align := alClient;
  FList.AlignWithMargins := True;
  FList.ViewStyle := vsReport;
  FList.ReadOnly := True;
  FList.RowSelect := True;
  FList.GridLines := False;
  FList.GroupView := True;
  Col := FList.Columns.Add; Col.Caption := 'Setting'; Col.Width := MulDiv(300, Screen.PixelsPerInch, 96);
  Col := FList.Columns.Add; Col.Caption := 'Value'; Col.Width := MulDiv(230, Screen.PixelsPerInch, 96);
  Col := FList.Columns.Add; Col.Caption := 'Comes from'; Col.Width := MulDiv(320, Screen.PixelsPerInch, 96);

  FList.Items.BeginUpdate;
  try
    LastGroup := #0;
    G := -1;
    for i := 0 to Rows.Count - 1 do
    begin
      SplitRow(Rows[i], Group, Name, Value, Origin);
      if Group <> LastGroup then
      begin
        LG := FList.Groups.Add;
        LG.Header := Group;
        LG.State := [lgsNormal, lgsCollapsible];
        G := LG.GroupID;
        LastGroup := Group;
      end;
      Item := FList.Items.Add;
      Item.Caption := Name;
      Item.SubItems.Add(Value);
      Item.SubItems.Add(Origin);
      Item.GroupID := G;
    end;
  finally
    FList.Items.EndUpdate;
  end;
end;

procedure TCurrentSettingsForm.CopyClick(Sender : TObject);
var SL : TStringList;
    i : Integer;
    Group, Name, Value, Origin, LastGroup : string;
begin
  SL := TStringList.Create;
  try
    LastGroup := #0;
    for i := 0 to FRows.Count - 1 do
    begin
      SplitRow(FRows[i], Group, Name, Value, Origin);
      if Group <> LastGroup then
      begin
        if SL.Count > 0 then
          SL.Add('');
        SL.Add('[' + Group + ']');
        LastGroup := Group;
      end;
      SL.Add(Trim(Name) + ' = ' + Value + '   (' + Origin + ')');
    end;
    Clipboard.AsText := SL.Text;
  finally
    SL.Free;
  end;
end;

procedure TCurrentSettingsForm.FormKeyDown(Sender : TObject; var Key : Word; Shift : TShiftState);
begin
  if Key = VK_ESCAPE then
    ModalResult := mrCancel;
end;

procedure ShowCurrentSettings(Rows : TStrings);
var F : TCurrentSettingsForm;
begin
  F := TCurrentSettingsForm.CreateFor(Rows);
  try
    F.ShowModal;
  finally
    F.Free;
  end;
end;

end.
