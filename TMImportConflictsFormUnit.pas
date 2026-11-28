unit TMImportConflictsFormUnit;

// VSS 2.0.0.0 (fansubbers.gr) -- Import that also corrects (Antonis,
// 22/11/2026). Shown by File > Translation Memory > Import when entries of
// a Nomenclature/Toponyms/Terminology file already exist in the database
// but differ from it (translation, category, or only spaces/invisible
// characters). Nothing changes unless ticked: "Update Selected" takes the
// file's version of the ticked lines, "Keep All Mine" leaves every one as
// it is. All lines start unticked.
//
// Invisible characters (zero-width spaces etc.) are shown as <?> so the
// two versions do not look identical on screen.
//
// Same conventions as the other TM forms: events wired in code (not the
// .dfm), Tahoma 8, minimum size = the as-designed size.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls, TMUnit;

type
  TTMImportConflictsForm = class(TForm)
    LabelInfo: TLabel;
    ListViewConflicts: TListView;
    ButtonSelectAll: TButton;
    ButtonSelectNone: TButton;
    ButtonUpdate: TButton;
    ButtonKeepMine: TButton;
  private
    procedure ButtonSelectAllClick(Sender: TObject);
    procedure ButtonSelectNoneClick(Sender: TObject);
    procedure SetAllChecked(Value : Boolean);
  public
    // Shows the list. True (and Apply set on the ticked entries) when the
    // person pressed "Update Selected" with at least one line ticked.
    class function Execute(var Conflicts : TTMImportConflictArray) : Boolean;
  end;

implementation

{$R *.dfm}

// Invisible characters made visible as <?>.
function MarkHidden(const S : WideString) : WideString;
var
  I : Integer;
begin
  Result := '';
  for I := 1 to Length(S) do
    case Ord(S[I]) of
      $200B, $200C, $200D, $2060, $FEFF :
        Result := Result + '<?>';
    else
      Result := Result + S[I];
    end;
end;

function DisplayVersion(const TableName, Source, Translated, Category : WideString;
  ShowSource : Boolean) : WideString;
begin
  Result := MarkHidden(Translated);
  if SameText(TableName, 'Terminology') then
  begin
    if Category <> '' then
      Result := Result + '  [' + MarkHidden(Category) + ']'
    else
      Result := Result + '  [no category]';
  end;
  if ShowSource then
    Result := MarkHidden(Source) + ' = ' + Result;
end;

class function TTMImportConflictsForm.Execute(var Conflicts : TTMImportConflictArray) : Boolean;
var
  F : TTMImportConflictsForm;
  I : Integer;
  Item : TListItem;
  TermDiffers : Boolean;
begin
  Result := False;
  for I := 0 to High(Conflicts) do
    Conflicts[I].Apply := False;
  if Length(Conflicts) = 0 then
    Exit;

  F := TTMImportConflictsForm.Create(Application);
  try
    F.Constraints.MinWidth := F.Width;
    F.Constraints.MinHeight := F.Height;
    F.ButtonSelectAll.OnClick := F.ButtonSelectAllClick;
    F.ButtonSelectNone.OnClick := F.ButtonSelectNoneClick;
    F.LabelInfo.Caption := Format('%d entries of this file already exist in your ' +
      'Translation Memory, but are different. Tick the ones you want to update ' +
      'with the file''s version; the rest stay as they are.', [Length(Conflicts)]);

    F.ListViewConflicts.Items.BeginUpdate;
    try
      for I := 0 to High(Conflicts) do
      begin
        TermDiffers := Conflicts[I].MineSource <> Conflicts[I].FileSource;
        Item := F.ListViewConflicts.Items.Add;
        Item.Caption := Conflicts[I].FileSource;
        Item.SubItems.Add(DisplayVersion(Conflicts[I].TableName,
          Conflicts[I].MineSource, Conflicts[I].MineTranslated,
          Conflicts[I].MineCategory, TermDiffers));
        Item.SubItems.Add(DisplayVersion(Conflicts[I].TableName,
          Conflicts[I].FileSource, Conflicts[I].FileTranslated,
          Conflicts[I].FileCategory, TermDiffers));
        Item.SubItems.Add(Conflicts[I].Difference);
        Item.SubItems.Add(Conflicts[I].SeriesName);
        Item.Data := Pointer(NativeInt(I));
        Item.Checked := False;
      end;
    finally
      F.ListViewConflicts.Items.EndUpdate;
    end;

    if F.ShowModal = mrOk then
    begin
      for I := 0 to F.ListViewConflicts.Items.Count - 1 do
        if F.ListViewConflicts.Items[I].Checked then
        begin
          Conflicts[NativeInt(F.ListViewConflicts.Items[I].Data)].Apply := True;
          Result := True;
        end;
    end;
  finally
    F.Free;
  end;
end;

procedure TTMImportConflictsForm.SetAllChecked(Value : Boolean);
var
  I : Integer;
begin
  ListViewConflicts.Items.BeginUpdate;
  try
    for I := 0 to ListViewConflicts.Items.Count - 1 do
      ListViewConflicts.Items[I].Checked := Value;
  finally
    ListViewConflicts.Items.EndUpdate;
  end;
end;

procedure TTMImportConflictsForm.ButtonSelectAllClick(Sender: TObject);
begin
  SetAllChecked(True);
end;

procedure TTMImportConflictsForm.ButtonSelectNoneClick(Sender: TObject);
begin
  SetAllChecked(False);
end;

end.
