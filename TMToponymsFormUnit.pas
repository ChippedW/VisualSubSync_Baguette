unit TMToponymsFormUnit;

// VSS 2.0.0.0 (fansubbers.gr) — Toponyms entry/search form.
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
//
// Same pattern as TMNomenclatureFormUnit.pas, with one deliberate
// difference: Toponyms has NO series concept at all (VSS_TM_Proschedio
// v6 Section 4/6) -- no series check before opening, no series field on
// the form, no series column in the results list, no series parameter on
// Init/save. It always opens and searches freely across everything.
//
// Two fixes already folded in from the start, same as Terminology -- see
// that unit's header comment for why:
// - SearchFor trims incoming text.
// - Copy closes the form afterwards.
//
// Same deviation as Nomenclature/Terminology: a plain InputQuery prompt
// for TranslatedToponym instead of a separate small entry form.
//
// Window size + column widths, and sortable columns (Antonis+Trias,
// 15/9/2026): same split/behaviour as TMNomenclatureFormUnit.pas -- see
// that unit's header comment for the full explanation. Only 2 columns
// here (Translated/Source), no Series to sort by.

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  System.IniFiles, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.ClipBrd, TMUnit,
  TMToponymsModifyFormUnit;

type
  TTMToponymsForm = class(TForm)
    LabelSearch: TLabel;
    EditSearch: TEdit;
    ButtonSearch: TButton;
    ListViewResults: TListView;
    LabelTranslated: TLabel;
    EditTranslated: TEdit;
    ButtonSave: TButton;
    ButtonExport: TButton;
    ButtonModify: TButton;
    ButtonDelete: TButton;
    ButtonCopy: TButton;
  private
    FDatabaseFilename : WideString;
    FSortColumn : Integer;   // -1 = no explicit sort chosen yet
    FSortAscending : Boolean;
    procedure DoSearch;
    procedure ButtonSearchClick(Sender: TObject);
    procedure ButtonSaveClick(Sender: TObject);
    procedure ButtonExportClick(Sender: TObject);
    procedure ButtonModifyClick(Sender: TObject);
    procedure ButtonDeleteClick(Sender: TObject);
    procedure ButtonCopyClick(Sender: TObject);
    procedure ListViewResultsSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure ListViewResultsColumnClick(Sender: TObject; Column: TListColumn);
    procedure ListViewResultsCompare(Sender: TObject; Item1, Item2: TListItem;
      Data: Integer; var Compare: Integer);
    procedure EditSearchKeyPress(Sender: TObject; var Key: Char);
    procedure UpdateColumnCaptions;
    function GetColumnText(Item : TListItem; ColumnIndex : Integer) : WideString;
    // Row identity for Modify/Delete -- see TMNomenclatureFormUnit's
    // GetSelectedID for the full reasoning.
    function GetSelectedID : Integer;
    procedure FormCloseHandler(Sender: TObject; var Action: TCloseAction);
  public
    // Call right after creating the form, before Show. No series param --
    // Toponyms has no series concept (see unit header comment).
    procedure Init(const DatabaseFilename : WideString);
    // Sets the search box to SearchText and immediately searches -- used
    // when opening from the VO context menu with pre-selected text.
    // Trims SearchText itself.
    procedure SearchFor(const SearchText : WideString);
    // Called by main.pas (SaveSettings) / right after creation -- see
    // unit header comment.
    procedure SaveColumnWidths(IniFile : TIniFile);
    procedure LoadColumnWidths(IniFile : TIniFile);
  end;

implementation

{$R *.dfm}

const
  // Index-matched to the 2 columns as laid out in the .dfm.
  ColumnNames : array[0..1] of WideString = ('Translated', 'Source');

//------------------------------------------------------------------------------

procedure TTMToponymsForm.Init(const DatabaseFilename : WideString);
begin
  FDatabaseFilename := DatabaseFilename;
  FSortColumn := -1;
  FSortAscending := True;

  ButtonSearch.OnClick := ButtonSearchClick;
  ButtonSave.OnClick := ButtonSaveClick;
  ButtonExport.OnClick := ButtonExportClick;
  ButtonModify.OnClick := ButtonModifyClick;
  ButtonDelete.OnClick := ButtonDeleteClick;
  ButtonCopy.OnClick := ButtonCopyClick;
  ListViewResults.OnSelectItem := ListViewResultsSelectItem;
  ListViewResults.OnColumnClick := ListViewResultsColumnClick;
  ListViewResults.OnCompare := ListViewResultsCompare;
  EditSearch.OnKeyPress := EditSearchKeyPress;
  OnClose := FormCloseHandler;

  // Import button removed (Antonis+Trias, 15/9/2026) -- only lives in
  // File > Translation Memory now, for consistency with Nomenclature/
  // Terminology (even though Toponyms itself has no series-open
  // restriction). Export stays here.
  ButtonExport.Enabled := True;

  // Floor at the as-designed size (Antonis+Trias, 15/9/2026).
  Constraints.MinWidth := Width;
  Constraints.MinHeight := Height;

  DoSearch; // shows everything initially, same as an empty search
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.SaveColumnWidths(IniFile : TIniFile);
var
  I : Integer;
begin
  for I := 0 to ListViewResults.Columns.Count - 1 do
    IniFile.WriteInteger('TranslationMemory', 'Toponyms_ColWidth_' + ColumnNames[I],
      ListViewResults.Columns[I].Width);
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.LoadColumnWidths(IniFile : TIniFile);
var
  I : Integer;
begin
  for I := 0 to ListViewResults.Columns.Count - 1 do
    ListViewResults.Columns[I].Width := IniFile.ReadInteger('TranslationMemory',
      'Toponyms_ColWidth_' + ColumnNames[I], ListViewResults.Columns[I].Width);
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.SearchFor(const SearchText : WideString);
begin
  EditSearch.Text := Trim(SearchText);
  DoSearch;
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.FormCloseHandler(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.DoSearch;
var
  Results : TTMToponymArray;
  I : Integer;
  Item : TListItem;
begin
  Results := TMSearchToponyms(FDatabaseFilename, EditSearch.Text);

  ListViewResults.Items.BeginUpdate;
  try
    ListViewResults.Items.Clear;
    for I := 0 to High(Results) do
    begin
      Item := ListViewResults.Items.Add;
      Item.Caption := Results[I].TranslatedToponym; // column 0: translated
      Item.SubItems.Add(Results[I].SourceToponym);   // column 1: source
      Item.Data := Pointer(NativeInt(Results[I].ID));
    end;
  finally
    ListViewResults.Items.EndUpdate;
  end;

  // Re-apply whatever sort was already chosen (Antonis+Trias, 15/9/2026)
  // -- see TMNomenclatureFormUnit.DoSearch for why.
  if FSortColumn >= 0 then
    ListViewResults.CustomSort(nil, 0);

  EditTranslated.Text := '';
end;

//------------------------------------------------------------------------------

function TTMToponymsForm.GetColumnText(Item : TListItem; ColumnIndex : Integer) : WideString;
begin
  if ColumnIndex = 0 then
    Result := Item.Caption
  else if ColumnIndex - 1 < Item.SubItems.Count then
    Result := Item.SubItems[ColumnIndex - 1]
  else
    Result := '';
end;

//------------------------------------------------------------------------------

function TTMToponymsForm.GetSelectedID : Integer;
begin
  if Assigned(ListViewResults.Selected) then
    Result := Integer(NativeInt(ListViewResults.Selected.Data))
  else
    Result := -1;
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.UpdateColumnCaptions;
var
  I : Integer;
begin
  for I := 0 to ListViewResults.Columns.Count - 1 do
  begin
    if I = FSortColumn then
    begin
      if FSortAscending then
        ListViewResults.Columns[I].Caption := ColumnNames[I] + ' ' + #9650 // up arrow
      else
        ListViewResults.Columns[I].Caption := ColumnNames[I] + ' ' + #9660; // down arrow
    end
    else
      ListViewResults.Columns[I].Caption := ColumnNames[I];
  end;
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.ListViewResultsColumnClick(Sender: TObject; Column: TListColumn);
begin
  if FSortColumn = Column.Index then
    FSortAscending := not FSortAscending
  else
  begin
    FSortColumn := Column.Index;
    FSortAscending := True;
  end;
  UpdateColumnCaptions;
  ListViewResults.CustomSort(nil, 0);
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.ListViewResultsCompare(Sender: TObject; Item1, Item2: TListItem;
  Data: Integer; var Compare: Integer);
begin
  if FSortColumn < 0 then
  begin
    Compare := 0;
    Exit;
  end;
  Compare := WideCompareText(GetColumnText(Item1, FSortColumn), GetColumnText(Item2, FSortColumn));
  if not FSortAscending then
    Compare := -Compare;
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.EditSearchKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    DoSearch;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.ButtonSearchClick(Sender: TObject);
begin
  DoSearch;
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.ListViewResultsSelectItem(Sender: TObject;
  Item: TListItem; Selected: Boolean);
begin
  if Selected and Assigned(Item) then
    EditTranslated.Text := Item.Caption
  else
    EditTranslated.Text := '';
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.ButtonSaveClick(Sender: TObject);
var
  SourceToponymInput : WideString;
  TranslatedToponymInput : string;
begin
  SourceToponymInput := Trim(EditSearch.Text);
  if SourceToponymInput = '' then
  begin
    MessageBoxW(Handle, 'Type a name to search/save first.', 'Toponyms',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  if TMToponymExists(FDatabaseFilename, SourceToponymInput) then
  begin
    MessageBoxW(Handle, 'This name already exists in the Translation Memory.',
      'Toponyms', MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  if MessageBoxW(Handle, PWideChar('No matching record found for "' +
       SourceToponymInput + '". Add it as a new entry?'), 'Toponyms',
       MB_YESNO or MB_ICONQUESTION or MB_TOPMOST) <> IDYES then
    Exit;

  TranslatedToponymInput := '';
  if not InputQuery('Toponyms', 'Translated name:', TranslatedToponymInput) then
    Exit; // user cancelled

  TranslatedToponymInput := Trim(TranslatedToponymInput);
  if TranslatedToponymInput = '' then
  begin
    MessageBoxW(Handle, 'Translated name cannot be empty.', 'Toponyms',
      MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit;
  end;

  if TMAddToponymEntry(FDatabaseFilename, SourceToponymInput, TranslatedToponymInput) then
  begin
    MessageBoxW(Handle, 'Saved.', 'Toponyms', MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    DoSearch;
  end
  else
    MessageBoxW(Handle, 'Something went wrong while saving.', 'Toponyms',
      MB_OK or MB_ICONERROR or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.ButtonExportClick(Sender: TObject);
var
  SaveDlg : TSaveDialog;
  RecordCount : Integer;
begin
  SaveDlg := TSaveDialog.Create(Self);
  try
    SaveDlg.Title := 'Export Toponyms';
    SaveDlg.Filter := 'XML files (*.xml)|*.xml';
    SaveDlg.DefaultExt := 'xml';
    SaveDlg.FileName := TMSuggestedExportFilename('VSS_TM_Toponyms');
    SaveDlg.Options := SaveDlg.Options + [ofOverwritePrompt];
    if not SaveDlg.Execute then
      Exit;

    if TMExportTableToXML(FDatabaseFilename, 'Toponyms', SaveDlg.FileName, RecordCount) then
      MessageBoxW(Handle, PWideChar(Format('Exported %d record(s).', [RecordCount])),
        'Toponyms Export', MB_OK or MB_ICONINFORMATION or MB_TOPMOST)
    else
      MessageBoxW(Handle, 'Something went wrong while exporting.', 'Toponyms Export',
        MB_OK or MB_ICONERROR or MB_TOPMOST);
  finally
    SaveDlg.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.ButtonModifyClick(Sender: TObject);
var
  SelectedID : Integer;
  ModifyForm : TTMToponymsModifyForm;
begin
  if not Assigned(ListViewResults.Selected) then
  begin
    MessageBoxW(Handle, 'Select a row to modify first.', 'Toponyms',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;
  SelectedID := GetSelectedID;

  ModifyForm := TTMToponymsModifyForm.Create(Self);
  try
    ModifyForm.PopupParent := Self;
    ModifyForm.Init(FDatabaseFilename, SelectedID,
      ListViewResults.Selected.SubItems[0],  // current Source
      ListViewResults.Selected.Caption);     // current Translated
    if ModifyForm.ShowModal = mrOk then
      DoSearch;
  finally
    ModifyForm.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.ButtonDeleteClick(Sender: TObject);
var
  SelectedID : Integer;
begin
  if not Assigned(ListViewResults.Selected) then
  begin
    MessageBoxW(Handle, 'Select a row to delete first.', 'Toponyms',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  if MessageBoxW(Handle, PWideChar('Delete "' + ListViewResults.Selected.Caption +
       '" permanently?'), 'Toponyms', MB_YESNO or MB_ICONWARNING or MB_TOPMOST) <> IDYES then
    Exit;

  SelectedID := GetSelectedID;
  if TMDeleteToponymEntry(FDatabaseFilename, SelectedID) then
    DoSearch
  else
    MessageBoxW(Handle, 'Something went wrong while deleting.', 'Toponyms',
      MB_OK or MB_ICONERROR or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

procedure TTMToponymsForm.ButtonCopyClick(Sender: TObject);
begin
  if EditTranslated.Text <> '' then
  begin
    Clipboard.AsText := EditTranslated.Text;
    Close;
  end;
end;

end.
