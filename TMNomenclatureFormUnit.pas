unit TMNomenclatureFormUnit;

// VSS 2.0.0.0 (fansubbers.gr) — Nomenclature entry/search form.
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
//
// Layout and behaviour per VSS_TM_Proschedio_v6_Forms_Layout.md Section 6.
// All event handlers are wired in code (Init), not via the .dfm -- see the
// unexplained EReadError hit earlier today with a .dfm-level OnClick on a
// brand new component; wiring in code sidesteps that category of problem
// entirely.
//
// Deviation from the literal v6 spec, flagged here on purpose: the "small,
// separate form with 2 textboxes + save button" for entering a brand new
// SourceName+TranslatedName pair is implemented as a plain InputQuery
// prompt instead of a real dedicated form, to keep this first pass
// smaller/lower-risk. SourceName is already known (it's whatever was
// typed into the search box), so only TranslatedName needs asking. Can be
// upgraded to a real sub-form later if wanted.
//
// Window size + column widths (Antonis+Trias, 15/9/2026): the window
// itself is persisted by main.pas via the existing, generic
// SaveFormPosition/LoadFormPosition (same [Windows] ini section as every
// other auxiliary form) -- nothing form-specific needed for that. Column
// widths are genuinely form-specific, so they get their own public
// SaveColumnWidths/LoadColumnWidths here, called by main.pas alongside
// the window ones. Keyed by column NAME (ColumnNames below), not index --
// same "name-based, not index-based" precedent as vtvSubsList's own
// column persistence elsewhere in this project -- and deliberately not
// keyed off the live Caption, since that now carries a sort arrow (see
// below) that would otherwise leak into the ini key.
//
// Sortable columns (Antonis+Trias, 15/9/2026): click a header to sort by
// it (alphabetical), click again to reverse direction. Which column and
// direction is shown with #9650/#9660 (up/down triangle) appended to
// that column's header text -- literal glyphs aren't used in the source
// (see this project's standing convention: Greek/non-ASCII text in .pas
// files goes through #NNN code points, since these files carry no UTF-8
// BOM).
//
// Filters (Antonis+Trias, 12/11/2026): two independent filters -- the
// search text and a series dropdown under it. Only the one used LAST is
// applied; using one empties the other, so the screen always shows which
// filter is in force. The series dropdown applies as soon as a value is
// picked and lists only series that actually have names in this table.
// "Clear Filters" empties both and shows every row. The form opens with
// no filter (every row). No row limit any more.

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  System.IniFiles, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.ClipBrd, TMUnit,
  TMNomenclatureModifyFormUnit, TMSeriesChooserUnit;

type
  // Which filter is currently applied -- see unit header comment.
  TTMNomenclatureFilterMode = (nfmAll, nfmText, nfmSeries);

  TTMNomenclatureForm = class(TForm)
    LabelSearch: TLabel;
    EditSearch: TEdit;
    ButtonSearch: TButton;
    LabelSeriesFilter: TLabel;
    ComboSeriesFilter: TComboBox;
    ButtonClearFilters: TButton;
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
    FCurrentSeriesName : WideString;
    FSortColumn : Integer;   // -1 = no explicit sort chosen yet
    FSortAscending : Boolean;
    FFilterMode : TTMNomenclatureFilterMode;
    FFilterValue : WideString;
    // Reloads the list using whichever filter is currently applied.
    procedure DoSearch;
    procedure ApplyTextFilter;
    procedure RefreshSeriesFilterList;
    procedure ComboSeriesFilterSelect(Sender: TObject);
    procedure ButtonClearFiltersClick(Sender: TObject);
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
    // Row identity for Modify/Delete: whichever row is selected in
    // ListViewResults, by its TM_Nomenclature.ID (stashed in Item.Data
    // when the row was populated -- see DoSearch). Never matched by
    // field VALUE, since two rows can legitimately share the same text
    // (Antonis+Trias, 16/9/2026). -1 if nothing is selected.
    function GetSelectedID : Integer;
    // Non-modal (Antonis+Trias, 29/8/2026): closing with the X button must
    // NOT destroy the form -- it needs to survive, hidden, so the main
    // form's singleton (FNomenclatureForm) can reuse it next time instead
    // of creating a duplicate window.
    procedure FormCloseHandler(Sender: TObject; var Action: TCloseAction);
  public
    // Set by main.pas: returns the series currently selected in the main
    // window's TM panel. Read by Save at the moment it saves (the form can
    // now be open without a series -- Antonis+Trias, 12/11/2026).
    OnGetCurrentSeries : TFunc<WideString>;
    // Call right after creating the form, before Show.
    procedure Init(const DatabaseFilename, CurrentSeriesName : WideString);
    // Called instead of Init when reusing an already-open instance --
    // just refreshes which series new entries will be tagged with.
    procedure UpdateCurrentSeries(const NewSeriesName : WideString);
    // Sets the search box to SearchText and immediately searches --
    // used when opening from the VO context menu with pre-selected text.
    procedure SearchFor(const SearchText : WideString);
    // Called by main.pas (SaveSettings) / right after creation -- see
    // unit header comment.
    procedure SaveColumnWidths(IniFile : TIniFile);
    procedure LoadColumnWidths(IniFile : TIniFile);
  end;

implementation

{$R *.dfm}

const
  // Index-matched to the 3 columns as laid out in the .dfm. Used for both
  // the ini persistence keys and rebuilding header captions -- see unit
  // header comment for why this can't just be the live Caption.
  ColumnNames : array[0..2] of WideString = ('Translated', 'Source', 'Series');

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.Init(const DatabaseFilename, CurrentSeriesName : WideString);
begin
  FDatabaseFilename := DatabaseFilename;
  FCurrentSeriesName := CurrentSeriesName;
  FSortColumn := -1;
  FSortAscending := True;
  FFilterMode := nfmAll;
  FFilterValue := '';

  // All wired here in code, not via the .dfm -- see unit header comment.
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
  ComboSeriesFilter.OnSelect := ComboSeriesFilterSelect;
  ButtonClearFilters.OnClick := ButtonClearFiltersClick;
  OnClose := FormCloseHandler;

  // Import button removed (Antonis+Trias, 15/9/2026): a form requires an
  // already-selected series to even open (see OpenNomenclatureForm in
  // main.pas), which someone importing a series they haven't worked on
  // yet can't do -- so Import only lives in File > Translation Memory,
  // which has no such requirement. Export stays here.
  ButtonExport.Enabled := True;

  // Floor at the as-designed size (Antonis+Trias, 15/9/2026).
  Constraints.MinWidth := Width;
  Constraints.MinHeight := Height;

  RefreshSeriesFilterList;
  DoSearch; // no filter yet: shows every row
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.UpdateCurrentSeries(const NewSeriesName : WideString);
begin
  FCurrentSeriesName := NewSeriesName;
  // The table may have changed while the form was hidden (e.g. an Import
  // from the File menu) -- keep the series filter list current. Doesn't
  // change which filter is applied.
  RefreshSeriesFilterList;
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.SaveColumnWidths(IniFile : TIniFile);
var
  I : Integer;
begin
  for I := 0 to ListViewResults.Columns.Count - 1 do
    IniFile.WriteInteger('TranslationMemory', 'Nomenclature_ColWidth_' + ColumnNames[I],
      ListViewResults.Columns[I].Width);
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.LoadColumnWidths(IniFile : TIniFile);
var
  I : Integer;
begin
  for I := 0 to ListViewResults.Columns.Count - 1 do
    ListViewResults.Columns[I].Width := IniFile.ReadInteger('TranslationMemory',
      'Nomenclature_ColWidth_' + ColumnNames[I], ListViewResults.Columns[I].Width);
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.SearchFor(const SearchText : WideString);
begin
  // Trim here, not at each call site: this is the single entry point for
  // externally-supplied text (VO context menu double-click selection, or
  // any future caller), so it stays the one place that needs to know
  // about the trailing-space issue. Antonis+Trias, 13/9/2026.
  EditSearch.Text := Trim(SearchText);
  ApplyTextFilter;
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.FormCloseHandler(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.DoSearch;
var
  Results : TTMNomenclatureArray;
  I : Integer;
  Item : TListItem;
begin
  case FFilterMode of
    nfmText   : Results := TMSearchNomenclature(FDatabaseFilename, FFilterValue);
    nfmSeries : Results := TMSearchNomenclatureBySeries(FDatabaseFilename, FFilterValue);
  else
    Results := TMSearchNomenclature(FDatabaseFilename, '');
  end;

  ListViewResults.Items.BeginUpdate;
  try
    ListViewResults.Items.Clear;
    for I := 0 to High(Results) do
    begin
      Item := ListViewResults.Items.Add;
      Item.Caption := Results[I].TranslatedName;   // column 0: translated
      Item.SubItems.Add(Results[I].SourceName);     // column 1: source
      Item.SubItems.Add(Results[I].SeriesName);     // column 2: series
      // Row identity for Modify/Delete -- see GetSelectedID.
      Item.Data := Pointer(NativeInt(Results[I].ID));
    end;
  finally
    ListViewResults.Items.EndUpdate;
  end;

  // Re-apply whatever sort was already chosen -- otherwise a fresh
  // search would silently drop back to plain SQL order even though the
  // header still shows an arrow (Antonis+Trias, 15/9/2026).
  if FSortColumn >= 0 then
    ListViewResults.CustomSort(nil, 0);

  EditTranslated.Text := '';
end;

//------------------------------------------------------------------------------
// Filters -- see unit header comment.

// Applies the search text as the filter (empty text = every row) and
// empties the series filter.
procedure TTMNomenclatureForm.ApplyTextFilter;
begin
  ComboSeriesFilter.ItemIndex := -1;
  FFilterValue := Trim(EditSearch.Text);
  if FFilterValue = '' then
    FFilterMode := nfmAll
  else
    FFilterMode := nfmText;
  DoSearch;
end;

// Reloads the series filter dropdown (only series that have names in
// this table), keeping the applied series selected if it still exists.
// If it no longer exists (its last name was modified/deleted), the filter
// falls back to "every row" instead of showing an empty list.
procedure TTMNomenclatureForm.RefreshSeriesFilterList;
var
  Names : TArray<WideString>;
  I, Idx : Integer;
begin
  Names := TMGetNomenclatureSeriesNames(FDatabaseFilename);
  ComboSeriesFilter.Items.BeginUpdate;
  try
    ComboSeriesFilter.Items.Clear;
    for I := 0 to High(Names) do
      ComboSeriesFilter.Items.Add(Names[I]);
  finally
    ComboSeriesFilter.Items.EndUpdate;
  end;

  if FFilterMode = nfmSeries then
  begin
    Idx := ComboSeriesFilter.Items.IndexOf(FFilterValue);
    ComboSeriesFilter.ItemIndex := Idx;
    if Idx < 0 then
    begin
      FFilterMode := nfmAll;
      FFilterValue := '';
    end;
  end
  else
    ComboSeriesFilter.ItemIndex := -1;
end;

procedure TTMNomenclatureForm.ComboSeriesFilterSelect(Sender: TObject);
begin
  if ComboSeriesFilter.ItemIndex < 0 then
    Exit;
  EditSearch.Text := '';
  FFilterMode := nfmSeries;
  FFilterValue := ComboSeriesFilter.Items[ComboSeriesFilter.ItemIndex];
  DoSearch;
end;

procedure TTMNomenclatureForm.ButtonClearFiltersClick(Sender: TObject);
begin
  EditSearch.Text := '';
  ComboSeriesFilter.ItemIndex := -1;
  FFilterMode := nfmAll;
  FFilterValue := '';
  DoSearch;
end;

//------------------------------------------------------------------------------

function TTMNomenclatureForm.GetColumnText(Item : TListItem; ColumnIndex : Integer) : WideString;
begin
  if ColumnIndex = 0 then
    Result := Item.Caption
  else if ColumnIndex - 1 < Item.SubItems.Count then
    Result := Item.SubItems[ColumnIndex - 1]
  else
    Result := '';
end;

//------------------------------------------------------------------------------

function TTMNomenclatureForm.GetSelectedID : Integer;
begin
  if Assigned(ListViewResults.Selected) then
    Result := Integer(NativeInt(ListViewResults.Selected.Data))
  else
    Result := -1;
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.UpdateColumnCaptions;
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

procedure TTMNomenclatureForm.ListViewResultsColumnClick(Sender: TObject; Column: TListColumn);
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

procedure TTMNomenclatureForm.ListViewResultsCompare(Sender: TObject; Item1, Item2: TListItem;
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

procedure TTMNomenclatureForm.EditSearchKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    ApplyTextFilter;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.ButtonSearchClick(Sender: TObject);
begin
  ApplyTextFilter;
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.ListViewResultsSelectItem(Sender: TObject;
  Item: TListItem; Selected: Boolean);
begin
  if Selected and Assigned(Item) then
    EditTranslated.Text := Item.Caption
  else
    EditTranslated.Text := '';
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.ButtonSaveClick(Sender: TObject);
var
  SourceNameInput : WideString;
  TranslatedNameInput : string;
begin
  SourceNameInput := Trim(EditSearch.Text);
  if SourceNameInput = '' then
  begin
    MessageBoxW(Handle, 'Type a name to search/save first.', 'Nomenclature',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  // A new entry is always tagged with a series -- the only action that
  // needs one (Antonis+Trias, 12/11/2026).
  if Assigned(OnGetCurrentSeries) then
    FCurrentSeriesName := Trim(OnGetCurrentSeries());
  if Trim(FCurrentSeriesName) = '' then
  begin
    MessageBoxW(Handle, 'Select a series in the main window first (top right dropdown).',
      'Nomenclature', MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit;
  end;

  if TMNomenclatureExists(FDatabaseFilename, SourceNameInput) then
  begin
    MessageBoxW(Handle, 'This name already exists in the Translation Memory.',
      'Nomenclature', MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  if MessageBoxW(Handle, PWideChar('No matching record found for "' +
       SourceNameInput + '". Add it as a new entry?'), 'Nomenclature',
       MB_YESNO or MB_ICONQUESTION or MB_TOPMOST) <> IDYES then
    Exit;

  TranslatedNameInput := '';
  if not InputQuery('Nomenclature', 'Translated name:', TranslatedNameInput) then
    Exit; // user cancelled

  TranslatedNameInput := Trim(TranslatedNameInput);
  if TranslatedNameInput = '' then
  begin
    MessageBoxW(Handle, 'Translated name cannot be empty.', 'Nomenclature',
      MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit;
  end;

  if TMAddNomenclatureEntry(FDatabaseFilename, SourceNameInput, TranslatedNameInput,
       FCurrentSeriesName) then
  begin
    MessageBoxW(Handle, 'Saved.', 'Nomenclature', MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    RefreshSeriesFilterList; // the new name may bring a new series
    ApplyTextFilter;         // shows the new entry by its name, as before
  end
  else
    MessageBoxW(Handle, 'Something went wrong while saving.', 'Nomenclature',
      MB_OK or MB_ICONERROR or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

// Export of one series (Antonis, 25/11/2026): asks which one, with the
// series selected in the main window already selected. The whole table
// is exported from File > Translation Memory > Export.
procedure TTMNomenclatureForm.ButtonExportClick(Sender: TObject);
var
  SaveDlg : TSaveDialog;
  RecordCount : Integer;
  DefaultSeries, ChosenSeries : WideString;
begin
  DefaultSeries := FCurrentSeriesName;
  if Assigned(OnGetCurrentSeries) then
    DefaultSeries := Trim(OnGetCurrentSeries());
  if not TMChooseSeries(Self, 'Export Nomenclature',
       TMGetNomenclatureSeriesNames(FDatabaseFilename), DefaultSeries, ChosenSeries) then
    Exit;

  SaveDlg := TSaveDialog.Create(Self);
  try
    SaveDlg.Title := 'Export Nomenclature';
    SaveDlg.Filter := 'XML files (*.xml)|*.xml';
    SaveDlg.DefaultExt := 'xml';
    SaveDlg.FileName := TMSuggestedSeriesExportFilename('VSS_TM_Nomenclature', ChosenSeries);
    SaveDlg.Options := SaveDlg.Options + [ofOverwritePrompt];
    if not SaveDlg.Execute then
      Exit;

    if TMExportTableToXMLEx(FDatabaseFilename, 'Nomenclature', ChosenSeries, SaveDlg.FileName,
         RecordCount) then
      MessageBoxW(Handle, PWideChar(WideFormat('Exported %d record(s) of "%s".',
        [RecordCount, ChosenSeries])), 'Nomenclature Export', MB_OK or MB_ICONINFORMATION or MB_TOPMOST)
    else
      MessageBoxW(Handle, 'Something went wrong while exporting.', 'Nomenclature Export',
        MB_OK or MB_ICONERROR or MB_TOPMOST);
  finally
    SaveDlg.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.ButtonModifyClick(Sender: TObject);
var
  SelectedID : Integer;
  ModifyForm : TTMNomenclatureModifyForm;
begin
  if not Assigned(ListViewResults.Selected) then
  begin
    MessageBoxW(Handle, 'Select a row to modify first.', 'Nomenclature',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;
  SelectedID := GetSelectedID;

  ModifyForm := TTMNomenclatureModifyForm.Create(Self);
  try
    ModifyForm.PopupParent := Self;
    ModifyForm.Init(FDatabaseFilename, SelectedID,
      ListViewResults.Selected.SubItems[0],  // current Source
      ListViewResults.Selected.Caption,      // current Translated
      ListViewResults.Selected.SubItems[1]); // current Series
    // The dialog only closes with mrOk once TMUpdateNomenclatureEntry has
    // actually succeeded (see TMNomenclatureModifyFormUnit) -- a
    // duplicate-key failure keeps it open instead, so there's nothing
    // else to handle here beyond refreshing on success.
    if ModifyForm.ShowModal = mrOk then
    begin
      RefreshSeriesFilterList; // the series may have changed
      DoSearch;                // same filter as before
    end;
  finally
    ModifyForm.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.ButtonDeleteClick(Sender: TObject);
var
  SelectedID : Integer;
begin
  if not Assigned(ListViewResults.Selected) then
  begin
    MessageBoxW(Handle, 'Select a row to delete first.', 'Nomenclature',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  if MessageBoxW(Handle, PWideChar('Delete "' + ListViewResults.Selected.Caption +
       '" permanently?'), 'Nomenclature', MB_YESNO or MB_ICONWARNING or MB_TOPMOST) <> IDYES then
    Exit;

  SelectedID := GetSelectedID;
  if TMDeleteNomenclatureEntry(FDatabaseFilename, SelectedID) then
  begin
    RefreshSeriesFilterList; // a series may have lost its last name
    DoSearch;                // same filter as before
  end
  else
    MessageBoxW(Handle, 'Something went wrong while deleting.', 'Nomenclature',
      MB_OK or MB_ICONERROR or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureForm.ButtonCopyClick(Sender: TObject);
begin
  if EditTranslated.Text <> '' then
  begin
    Clipboard.AsText := EditTranslated.Text;
    // Nothing left to do here -- close (not destroy: Close still goes
    // through whichever OnClose is assigned, which main.pas sets to
    // caHide + video topmost restore, same as the X button).
    // Antonis+Trias, 15/9/2026.
    Close;
  end;
end;

end.
