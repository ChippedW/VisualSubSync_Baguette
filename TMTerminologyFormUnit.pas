unit TMTerminologyFormUnit;

// VSS 2.0.0.0 (fansubbers.gr) — Terminology entry/search form.
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
//
// Same pattern as TMNomenclatureFormUnit.pas (layout, singleton reuse,
// code-wired events -- see that unit's header comment for why), plus one
// addition: a Category field, both as an entry control for new records
// and as an extra column in the results list (Trias, 15/9/2026). Category
// is a TComboBox (csDropDown, AutoComplete), not a plain edit box, so the
// user can either type a brand new category or pick one already used
// elsewhere in TM_Terminology -- its list is loaded from
// TMGetDistinctCategories and refreshed after every successful Save, in
// case that save just introduced a brand new category (Trias, 15/9/2026).
//
// Two fixes already folded in from the start, learned on the Nomenclature
// form and now applied here too so they don't need adding twice:
// - SearchFor trims incoming text (double-click selection can carry a
//   trailing space).
// - Copy closes the form afterwards (nothing left to do once the
//   translation is on the clipboard).
//
// Same deviation as Nomenclature, flagged here too: no separate small
// form for entering a brand new SourceTerm+TranslatedTerm pair -- a plain
// InputQuery prompt for TranslatedTerm, with SourceTerm from the search
// box and Category from ComboCategory.
//
// Minimum form size (Antonis+Trias, 15/9/2026): Constraints.MinWidth/
// MinHeight are set in Init from the form's own as-designed Width/Height
// -- whatever the .dfm's ClientWidth/ClientHeight resolve to at Create
// time becomes the floor, so this never needs to be kept in sync with the
// .dfm by hand.
//
// Window size + column widths (Antonis+Trias, 15/9/2026): same split as
// Nomenclature -- the window itself is persisted by main.pas via the
// existing, generic SaveFormPosition/LoadFormPosition; column widths are
// form-specific, saved/loaded here via the public SaveColumnWidths/
// LoadColumnWidths, keyed by column NAME (ColumnNames below), not the
// live Caption (which now carries a sort arrow, see below).
//
// Sortable columns (Antonis+Trias, 15/9/2026): click a header to sort by
// it (alphabetical), click again to reverse direction. Which column and
// direction is shown with #9650/#9660 (up/down triangle) appended to
// that column's header text -- literal glyphs aren't used in the source
// (see this project's standing convention: Greek/non-ASCII text in .pas
// files goes through #NNN code points, since these files carry no UTF-8
// BOM).
//
// Filters (Antonis+Trias, 12/11/2026): three independent filters -- the
// search text, a series dropdown and a category dropdown. Only the one
// used LAST is applied (a category shows that category in every series,
// a series shows that series in every category); using one empties the
// other two, so the screen always shows which filter is in force. The
// dropdowns apply as soon as a value is picked; the series one lists only
// series that actually have terms in this table. "Clear Filters" empties
// all three and shows every row. The form opens with no filter. No row
// limit any more. The filter dropdowns are separate from ComboCategory,
// which stays the entry field for a new term's category.

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  System.IniFiles, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.ClipBrd, TMUnit,
  TMTerminologyModifyFormUnit, TMSeriesChooserUnit;

type
  // Which filter is currently applied -- see unit header comment.
  TTMTerminologyFilterMode = (tfmAll, tfmText, tfmSeries, tfmCategory);

  TTMTerminologyForm = class(TForm)
    LabelSearch: TLabel;
    EditSearch: TEdit;
    ButtonSearch: TButton;
    LabelSeriesFilter: TLabel;
    ComboSeriesFilter: TComboBox;
    LabelCategoryFilter: TLabel;
    ComboCategoryFilter: TComboBox;
    ButtonClearFilters: TButton;
    LabelCategory: TLabel;
    ComboCategory: TComboBox;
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
    FFilterMode : TTMTerminologyFilterMode;
    FFilterValue : WideString;
    // Reloads the list using whichever filter is currently applied.
    procedure DoSearch;
    procedure RefreshCategoryList;
    procedure ApplyTextFilter;
    procedure RefreshFilterLists;
    procedure ComboSeriesFilterSelect(Sender: TObject);
    procedure ComboCategoryFilterSelect(Sender: TObject);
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
    // Row identity for Modify/Delete -- see TMNomenclatureFormUnit's
    // GetSelectedID for the full reasoning.
    function GetSelectedID : Integer;
    // Non-modal singleton, same as Nomenclature -- see that unit's header
    // comment. Closing with X must not destroy the form.
    procedure FormCloseHandler(Sender: TObject; var Action: TCloseAction);
  public
    // Set by main.pas -- see TMNomenclatureFormUnit.
    OnGetCurrentSeries : TFunc<WideString>;
    // Call right after creating the form, before Show.
    procedure Init(const DatabaseFilename, CurrentSeriesName : WideString);
    // Called instead of Init when reusing an already-open instance.
    procedure UpdateCurrentSeries(const NewSeriesName : WideString);
    // Sets the search box to SearchText and immediately searches -- used
    // when opening from the VO context menu with pre-selected text.
    // Trims SearchText itself (see unit header comment).
    procedure SearchFor(const SearchText : WideString);
    // Called by main.pas (SaveSettings) / right after creation -- see
    // unit header comment.
    procedure SaveColumnWidths(IniFile : TIniFile);
    procedure LoadColumnWidths(IniFile : TIniFile);
  end;

implementation

{$R *.dfm}

const
  // Index-matched to the 4 columns as laid out in the .dfm.
  ColumnNames : array[0..3] of WideString = ('Translated', 'Source', 'Category', 'Series');

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.Init(const DatabaseFilename, CurrentSeriesName : WideString);
begin
  FDatabaseFilename := DatabaseFilename;
  FCurrentSeriesName := CurrentSeriesName;
  FSortColumn := -1;
  FSortAscending := True;
  FFilterMode := tfmAll;
  FFilterValue := '';

  // All wired here in code, not via the .dfm -- see TMNomenclatureFormUnit
  // header comment for why (EReadError hit on a .dfm-level OnClick once).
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
  ComboCategoryFilter.OnSelect := ComboCategoryFilterSelect;
  ButtonClearFilters.OnClick := ButtonClearFiltersClick;
  OnClose := FormCloseHandler;

  // Import button removed (Antonis+Trias, 15/9/2026) -- see
  // TMNomenclatureFormUnit.Init for why (needs a selected series to even
  // open, which conflicts with importing an unfamiliar series). Import
  // only lives in File > Translation Memory now. Export stays here.
  ButtonExport.Enabled := True;

  // Floor at the as-designed size -- the person can make the form bigger
  // but not smaller than this (Antonis+Trias, 15/9/2026).
  Constraints.MinWidth := Width;
  Constraints.MinHeight := Height;

  RefreshCategoryList;
  RefreshFilterLists;

  DoSearch; // no filter yet: shows every row
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.UpdateCurrentSeries(const NewSeriesName : WideString);
begin
  FCurrentSeriesName := NewSeriesName;
  // The table may have changed while the form was hidden (e.g. an Import
  // from the File menu) -- keep the dropdown lists current. Doesn't change
  // which filter is applied.
  RefreshCategoryList;
  RefreshFilterLists;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.SaveColumnWidths(IniFile : TIniFile);
var
  I : Integer;
begin
  for I := 0 to ListViewResults.Columns.Count - 1 do
    IniFile.WriteInteger('TranslationMemory', 'Terminology_ColWidth_' + ColumnNames[I],
      ListViewResults.Columns[I].Width);
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.LoadColumnWidths(IniFile : TIniFile);
var
  I : Integer;
begin
  for I := 0 to ListViewResults.Columns.Count - 1 do
    ListViewResults.Columns[I].Width := IniFile.ReadInteger('TranslationMemory',
      'Terminology_ColWidth_' + ColumnNames[I], ListViewResults.Columns[I].Width);
end;

//------------------------------------------------------------------------------

// Reloads ComboCategory's dropdown list from every distinct Category
// already used in TM_Terminology, keeping whatever text is currently
// typed/selected (Antonis+Trias, 15/9/2026).
procedure TTMTerminologyForm.RefreshCategoryList;
var
  Categories : TArray<WideString>;
  I : Integer;
  PreviousText : WideString;
begin
  PreviousText := ComboCategory.Text;

  ComboCategory.Items.BeginUpdate;
  try
    ComboCategory.Items.Clear;
    Categories := TMGetDistinctCategories(FDatabaseFilename);
    for I := 0 to High(Categories) do
      ComboCategory.Items.Add(Categories[I]);
  finally
    ComboCategory.Items.EndUpdate;
  end;

  ComboCategory.Text := PreviousText;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.SearchFor(const SearchText : WideString);
begin
  EditSearch.Text := Trim(SearchText);
  ApplyTextFilter;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.FormCloseHandler(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.DoSearch;
var
  Results : TTMTerminologyArray;
  I : Integer;
  Item : TListItem;
begin
  case FFilterMode of
    tfmText     : Results := TMSearchTerminology(FDatabaseFilename, FFilterValue);
    tfmSeries   : Results := TMSearchTerminologyBySeries(FDatabaseFilename, FFilterValue);
    tfmCategory : Results := TMSearchTerminologyByCategory(FDatabaseFilename, FFilterValue);
  else
    Results := TMSearchTerminology(FDatabaseFilename, '');
  end;

  ListViewResults.Items.BeginUpdate;
  try
    ListViewResults.Items.Clear;
    for I := 0 to High(Results) do
    begin
      Item := ListViewResults.Items.Add;
      Item.Caption := Results[I].TranslatedTerm;  // column 0: translated
      Item.SubItems.Add(Results[I].SourceTerm);    // column 1: source
      Item.SubItems.Add(Results[I].Category);      // column 2: category
      Item.SubItems.Add(Results[I].SeriesName);    // column 3: series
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
  ComboCategory.Text := '';
end;

//------------------------------------------------------------------------------
// Filters -- see unit header comment.

// Applies the search text as the filter (empty text = every row) and
// empties the two dropdown filters.
procedure TTMTerminologyForm.ApplyTextFilter;
begin
  ComboSeriesFilter.ItemIndex := -1;
  ComboCategoryFilter.ItemIndex := -1;
  FFilterValue := Trim(EditSearch.Text);
  if FFilterValue = '' then
    FFilterMode := tfmAll
  else
    FFilterMode := tfmText;
  DoSearch;
end;

// Reloads both filter dropdowns (series that have terms in this table;
// every category in use), keeping the applied one selected if it still
// exists. If it no longer exists (its last term was modified/deleted),
// the filter falls back to "every row" instead of showing an empty list.
procedure TTMTerminologyForm.RefreshFilterLists;

  procedure FillCombo(Combo : TComboBox; const Values : TArray<WideString>;
    Mode : TTMTerminologyFilterMode);
  var
    I, Idx : Integer;
  begin
    Combo.Items.BeginUpdate;
    try
      Combo.Items.Clear;
      for I := 0 to High(Values) do
        Combo.Items.Add(Values[I]);
    finally
      Combo.Items.EndUpdate;
    end;
    if FFilterMode = Mode then
    begin
      Idx := Combo.Items.IndexOf(FFilterValue);
      Combo.ItemIndex := Idx;
      if Idx < 0 then
      begin
        FFilterMode := tfmAll;
        FFilterValue := '';
      end;
    end
    else
      Combo.ItemIndex := -1;
  end;

begin
  FillCombo(ComboSeriesFilter, TMGetTerminologySeriesNames(FDatabaseFilename), tfmSeries);
  FillCombo(ComboCategoryFilter, TMGetDistinctCategories(FDatabaseFilename), tfmCategory);
end;

procedure TTMTerminologyForm.ComboSeriesFilterSelect(Sender: TObject);
begin
  if ComboSeriesFilter.ItemIndex < 0 then
    Exit;
  EditSearch.Text := '';
  ComboCategoryFilter.ItemIndex := -1;
  FFilterMode := tfmSeries;
  FFilterValue := ComboSeriesFilter.Items[ComboSeriesFilter.ItemIndex];
  DoSearch;
end;

procedure TTMTerminologyForm.ComboCategoryFilterSelect(Sender: TObject);
begin
  if ComboCategoryFilter.ItemIndex < 0 then
    Exit;
  EditSearch.Text := '';
  ComboSeriesFilter.ItemIndex := -1;
  FFilterMode := tfmCategory;
  FFilterValue := ComboCategoryFilter.Items[ComboCategoryFilter.ItemIndex];
  DoSearch;
end;

procedure TTMTerminologyForm.ButtonClearFiltersClick(Sender: TObject);
begin
  EditSearch.Text := '';
  ComboSeriesFilter.ItemIndex := -1;
  ComboCategoryFilter.ItemIndex := -1;
  FFilterMode := tfmAll;
  FFilterValue := '';
  DoSearch;
end;

//------------------------------------------------------------------------------

function TTMTerminologyForm.GetColumnText(Item : TListItem; ColumnIndex : Integer) : WideString;
begin
  if ColumnIndex = 0 then
    Result := Item.Caption
  else if ColumnIndex - 1 < Item.SubItems.Count then
    Result := Item.SubItems[ColumnIndex - 1]
  else
    Result := '';
end;

//------------------------------------------------------------------------------

function TTMTerminologyForm.GetSelectedID : Integer;
begin
  if Assigned(ListViewResults.Selected) then
    Result := Integer(NativeInt(ListViewResults.Selected.Data))
  else
    Result := -1;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.UpdateColumnCaptions;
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

procedure TTMTerminologyForm.ListViewResultsColumnClick(Sender: TObject; Column: TListColumn);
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

procedure TTMTerminologyForm.ListViewResultsCompare(Sender: TObject; Item1, Item2: TListItem;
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

procedure TTMTerminologyForm.EditSearchKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    ApplyTextFilter;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.ButtonSearchClick(Sender: TObject);
begin
  ApplyTextFilter;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.ListViewResultsSelectItem(Sender: TObject;
  Item: TListItem; Selected: Boolean);
begin
  if Selected and Assigned(Item) then
  begin
    EditTranslated.Text := Item.Caption;
    ComboCategory.Text := Item.SubItems[1]; // Category column
  end
  else
  begin
    EditTranslated.Text := '';
    ComboCategory.Text := '';
  end;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.ButtonSaveClick(Sender: TObject);
var
  SourceTermInput : WideString;
  TranslatedTermInput : string;
  CategoryInput : WideString;
begin
  SourceTermInput := Trim(EditSearch.Text);
  if SourceTermInput = '' then
  begin
    MessageBoxW(Handle, 'Type a term to search/save first.', 'Terminology',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  // See TMNomenclatureFormUnit.ButtonSaveClick.
  if Assigned(OnGetCurrentSeries) then
    FCurrentSeriesName := Trim(OnGetCurrentSeries());
  if Trim(FCurrentSeriesName) = '' then
  begin
    MessageBoxW(Handle, 'Select a series in the main window first (top right dropdown).',
      'Terminology', MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit;
  end;

  if TMTerminologyExists(FDatabaseFilename, SourceTermInput) then
  begin
    MessageBoxW(Handle, 'This term already exists in the Translation Memory.',
      'Terminology', MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  if MessageBoxW(Handle, PWideChar('No matching record found for "' +
       SourceTermInput + '". Add it as a new entry?'), 'Terminology',
       MB_YESNO or MB_ICONQUESTION or MB_TOPMOST) <> IDYES then
    Exit;

  TranslatedTermInput := '';
  if not InputQuery('Terminology', 'Translated term:', TranslatedTermInput) then
    Exit; // user cancelled

  TranslatedTermInput := Trim(TranslatedTermInput);
  if TranslatedTermInput = '' then
  begin
    MessageBoxW(Handle, 'Translated term cannot be empty.', 'Terminology',
      MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit;
  end;

  // Category comes straight from its own field on the form -- optional,
  // no separate prompt needed (Trias, 15/9/2026).
  CategoryInput := Trim(ComboCategory.Text);

  if TMAddTerminologyEntry(FDatabaseFilename, SourceTermInput, TranslatedTermInput,
       CategoryInput, FCurrentSeriesName) then
  begin
    MessageBoxW(Handle, 'Saved.', 'Terminology', MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    RefreshCategoryList; // in case CategoryInput was a brand new one
    RefreshFilterLists;  // ...and the filter dropdowns likewise
    ApplyTextFilter;     // shows the new entry by its term, as before
  end
  else
    MessageBoxW(Handle, 'Something went wrong while saving.', 'Terminology',
      MB_OK or MB_ICONERROR or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

// Export of one series (Antonis, 25/11/2026): asks which one, with the
// series selected in the main window already selected. The whole table
// is exported from File > Translation Memory > Export.
procedure TTMTerminologyForm.ButtonExportClick(Sender: TObject);
var
  SaveDlg : TSaveDialog;
  RecordCount : Integer;
  DefaultSeries, ChosenSeries : WideString;
begin
  DefaultSeries := FCurrentSeriesName;
  if Assigned(OnGetCurrentSeries) then
    DefaultSeries := Trim(OnGetCurrentSeries());
  if not TMChooseSeries(Self, 'Export Terminology',
       TMGetTerminologySeriesNames(FDatabaseFilename), DefaultSeries, ChosenSeries) then
    Exit;

  SaveDlg := TSaveDialog.Create(Self);
  try
    SaveDlg.Title := 'Export Terminology';
    SaveDlg.Filter := 'XML files (*.xml)|*.xml';
    SaveDlg.DefaultExt := 'xml';
    SaveDlg.FileName := TMSuggestedSeriesExportFilename('VSS_TM_Terminology', ChosenSeries);
    SaveDlg.Options := SaveDlg.Options + [ofOverwritePrompt];
    if not SaveDlg.Execute then
      Exit;

    if TMExportTableToXMLEx(FDatabaseFilename, 'Terminology', ChosenSeries, SaveDlg.FileName,
         RecordCount) then
      MessageBoxW(Handle, PWideChar(WideFormat('Exported %d record(s) of "%s".',
        [RecordCount, ChosenSeries])), 'Terminology Export', MB_OK or MB_ICONINFORMATION or MB_TOPMOST)
    else
      MessageBoxW(Handle, 'Something went wrong while exporting.', 'Terminology Export',
        MB_OK or MB_ICONERROR or MB_TOPMOST);
  finally
    SaveDlg.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.ButtonModifyClick(Sender: TObject);
var
  SelectedID : Integer;
  ModifyForm : TTMTerminologyModifyForm;
begin
  if not Assigned(ListViewResults.Selected) then
  begin
    MessageBoxW(Handle, 'Select a row to modify first.', 'Terminology',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;
  SelectedID := GetSelectedID;

  ModifyForm := TTMTerminologyModifyForm.Create(Self);
  try
    ModifyForm.PopupParent := Self;
    ModifyForm.Init(FDatabaseFilename, SelectedID,
      ListViewResults.Selected.SubItems[0],  // current Source
      ListViewResults.Selected.Caption,      // current Translated
      ListViewResults.Selected.SubItems[1],  // current Category
      ListViewResults.Selected.SubItems[2]); // current Series
    if ModifyForm.ShowModal = mrOk then
    begin
      RefreshCategoryList; // Category may have changed to a new value
      RefreshFilterLists;  // series/category may have changed
      DoSearch;            // same filter as before
    end;
  finally
    ModifyForm.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.ButtonDeleteClick(Sender: TObject);
var
  SelectedID : Integer;
begin
  if not Assigned(ListViewResults.Selected) then
  begin
    MessageBoxW(Handle, 'Select a row to delete first.', 'Terminology',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  if MessageBoxW(Handle, PWideChar('Delete "' + ListViewResults.Selected.Caption +
       '" permanently?'), 'Terminology', MB_YESNO or MB_ICONWARNING or MB_TOPMOST) <> IDYES then
    Exit;

  SelectedID := GetSelectedID;
  if TMDeleteTerminologyEntry(FDatabaseFilename, SelectedID) then
  begin
    RefreshCategoryList; // a category may have lost its last term
    RefreshFilterLists;  // ...or a series
    DoSearch;            // same filter as before
  end
  else
    MessageBoxW(Handle, 'Something went wrong while deleting.', 'Terminology',
      MB_OK or MB_ICONERROR or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyForm.ButtonCopyClick(Sender: TObject);
begin
  if EditTranslated.Text <> '' then
  begin
    Clipboard.AsText := EditTranslated.Text;
    // Same as Nomenclature: nothing left to do once copied, so close
    // (hide -- see FormCloseHandler) rather than leave the form sitting
    // open. Antonis+Trias, 15/9/2026.
    Close;
  end;
end;

end.
