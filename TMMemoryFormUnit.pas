unit TMMemoryFormUnit;

// VSS 2.0.0.0 (fansubbers.gr) -- Translation Memory window (Antonis,
// 25/11/2026): browse, add, modify, delete and export the saved subtitles
// of the main memory (TM_Main), opened by the TM button of the main
// window. Same pattern as TMNomenclatureFormUnit -- non-modal singleton
// reused by main.pas, events wired in code (see that unit's header
// comment for why), sortable columns, column widths saved by name,
// minimum size = the as-designed size, Tahoma 8.
//
// Differences from Nomenclature:
// - The memory can be large, so the window never loads all of it. It
//   opens on the series selected in the main window; with no series it
//   opens empty. The search looks in the source AND the translation, in
//   every series. "Clear Filters" empties the list.
// - Subtitles are often two lines: the list shows the line break as " | ",
//   while Modify, Save and Copy keep the real line break.
// - Save and Modify use TMMemoryEditFormUnit (memos, duplicate rule).
// - Export asks which series to export (TMSeriesChooserUnit).
// - Modify never changes CreatedDate (the Save to TM history uses it).

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  System.IniFiles, System.Generics.Collections, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls,
  Vcl.ClipBrd, TMUnit, TMMemoryEditFormUnit, TMSeriesChooserUnit;

type
  // Which filter is currently applied: none (empty list), the search
  // text, or one series.
  TTMMemoryFilterMode = (mfmNone, mfmText, mfmSeries);

  TTMMemoryForm = class(TForm)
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
    FFilterMode : TTMMemoryFilterMode;
    FFilterValue : WideString;
    // The rows currently listed, by ID, with their real line breaks (the
    // list itself only shows " | ").
    FEntries : TDictionary<Integer, TTMMainEntry>;
    // Reloads the list using whichever filter is currently applied.
    procedure DoSearch;
    procedure ApplyTextFilter;
    // Shows SeriesName's rows if it has any, otherwise an empty list.
    procedure ApplySeriesFilter(const SeriesName : WideString);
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
    // Row identity for Modify/Delete -- see TMNomenclatureFormUnit's
    // GetSelectedID. -1 if nothing is selected.
    function GetSelectedID : Integer;
    function GetSelectedEntry(out Entry : TTMMainEntry) : Boolean;
    // Non-modal singleton -- closing with X must not destroy the form.
    procedure FormCloseHandler(Sender: TObject; var Action: TCloseAction);
  public
    // Set by main.pas: returns the series currently selected in the main
    // window's TM panel (Save tags new entries with it; Export preselects it).
    OnGetCurrentSeries : TFunc<WideString>;
    destructor Destroy; override;
    // Call right after creating the form, before Show.
    procedure Init(const DatabaseFilename, CurrentSeriesName : WideString);
    // Called instead of Init when reusing an already-open instance.
    procedure UpdateCurrentSeries(const NewSeriesName : WideString);
    // Re-reads the list after the memory changed elsewhere (Save to TM,
    // Import), keeping the same filter.
    procedure Reload;
    // Called by main.pas (SaveSettings) / right after creation.
    procedure SaveColumnWidths(IniFile : TIniFile);
    procedure LoadColumnWidths(IniFile : TIniFile);
  end;

implementation

{$R *.dfm}

const
  // Index-matched to the 3 columns as laid out in the .dfm.
  ColumnNames : array[0..2] of WideString = ('Translated', 'Source', 'Series');

//------------------------------------------------------------------------------

// The text as shown in the list: line breaks as " | ".
function DisplayLine(const S : WideString) : WideString;
begin
  Result := StringReplace(S, #13#10, ' | ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' | ', [rfReplaceAll]);
  Result := StringReplace(Result, #13, ' | ', [rfReplaceAll]);
end;

//------------------------------------------------------------------------------

destructor TTMMemoryForm.Destroy;
begin
  FEntries.Free;
  inherited Destroy;
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.Init(const DatabaseFilename, CurrentSeriesName : WideString);
begin
  FDatabaseFilename := DatabaseFilename;
  FCurrentSeriesName := CurrentSeriesName;
  FSortColumn := -1;
  FSortAscending := True;
  FFilterMode := mfmNone;
  FFilterValue := '';
  if not Assigned(FEntries) then
    FEntries := TDictionary<Integer, TTMMainEntry>.Create;

  // All wired here in code, not via the .dfm -- see TMNomenclatureFormUnit.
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

  // Floor at the as-designed size.
  Constraints.MinWidth := Width;
  Constraints.MinHeight := Height;

  RefreshSeriesFilterList;
  ApplySeriesFilter(FCurrentSeriesName); // empty list if no series
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.UpdateCurrentSeries(const NewSeriesName : WideString);
begin
  FCurrentSeriesName := NewSeriesName;
  RefreshSeriesFilterList;
  // Opened again with nothing listed: show the main window's series, as on
  // the first opening. A filter the user chose is left as it is.
  if FFilterMode = mfmNone then
    ApplySeriesFilter(FCurrentSeriesName);
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.Reload;
begin
  RefreshSeriesFilterList;
  DoSearch;
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.SaveColumnWidths(IniFile : TIniFile);
var
  I : Integer;
begin
  for I := 0 to ListViewResults.Columns.Count - 1 do
    IniFile.WriteInteger('TranslationMemory', 'Memory_ColWidth_' + ColumnNames[I],
      ListViewResults.Columns[I].Width);
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.LoadColumnWidths(IniFile : TIniFile);
var
  I : Integer;
begin
  for I := 0 to ListViewResults.Columns.Count - 1 do
    ListViewResults.Columns[I].Width := IniFile.ReadInteger('TranslationMemory',
      'Memory_ColWidth_' + ColumnNames[I], ListViewResults.Columns[I].Width);
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.FormCloseHandler(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.DoSearch;
var
  Results : TTMMainEntryArray;
  I : Integer;
  Item : TListItem;
begin
  case FFilterMode of
    mfmText   : Results := TMSearchMain(FDatabaseFilename, FFilterValue);
    mfmSeries : Results := TMSearchMainBySeries(FDatabaseFilename, FFilterValue);
  else
    SetLength(Results, 0); // no filter: nothing listed
  end;

  FEntries.Clear;
  ListViewResults.Items.BeginUpdate;
  try
    ListViewResults.Items.Clear;
    for I := 0 to High(Results) do
    begin
      Item := ListViewResults.Items.Add;
      Item.Caption := DisplayLine(Results[I].TranslatedText);   // column 0: translated
      Item.SubItems.Add(DisplayLine(Results[I].SourceText));     // column 1: source
      Item.SubItems.Add(Results[I].SeriesName);                  // column 2: series
      Item.Data := Pointer(NativeInt(Results[I].ID));
      FEntries.AddOrSetValue(Results[I].ID, Results[I]);
    end;
  finally
    ListViewResults.Items.EndUpdate;
  end;

  if FSortColumn >= 0 then
    ListViewResults.CustomSort(nil, 0);

  EditTranslated.Text := '';
end;

//------------------------------------------------------------------------------
// Filters -- see unit header comment.

// Applies the search text as the filter (empty text = nothing listed) and
// empties the series filter.
procedure TTMMemoryForm.ApplyTextFilter;
begin
  ComboSeriesFilter.ItemIndex := -1;
  FFilterValue := Trim(EditSearch.Text);
  if FFilterValue = '' then
    FFilterMode := mfmNone
  else
    FFilterMode := mfmText;
  DoSearch;
end;

procedure TTMMemoryForm.ApplySeriesFilter(const SeriesName : WideString);
var
  Idx : Integer;
begin
  Idx := ComboSeriesFilter.Items.IndexOf(Trim(SeriesName));
  ComboSeriesFilter.ItemIndex := Idx;
  if Idx >= 0 then
  begin
    EditSearch.Text := '';
    FFilterMode := mfmSeries;
    FFilterValue := ComboSeriesFilter.Items[Idx];
  end
  else
  begin
    FFilterMode := mfmNone;
    FFilterValue := '';
  end;
  DoSearch;
end;

// Reloads the series filter dropdown (only series that have rows in
// TM_Main), keeping the applied series selected if it still exists. If it
// no longer exists, the list empties instead.
procedure TTMMemoryForm.RefreshSeriesFilterList;
var
  Names : TArray<WideString>;
  I, Idx : Integer;
begin
  Names := TMGetMainSeriesNames(FDatabaseFilename);
  ComboSeriesFilter.Items.BeginUpdate;
  try
    ComboSeriesFilter.Items.Clear;
    for I := 0 to High(Names) do
      ComboSeriesFilter.Items.Add(Names[I]);
  finally
    ComboSeriesFilter.Items.EndUpdate;
  end;

  if FFilterMode = mfmSeries then
  begin
    Idx := ComboSeriesFilter.Items.IndexOf(FFilterValue);
    ComboSeriesFilter.ItemIndex := Idx;
    if Idx < 0 then
    begin
      FFilterMode := mfmNone;
      FFilterValue := '';
    end;
  end
  else
    ComboSeriesFilter.ItemIndex := -1;
end;

procedure TTMMemoryForm.ComboSeriesFilterSelect(Sender: TObject);
begin
  if ComboSeriesFilter.ItemIndex < 0 then
    Exit;
  EditSearch.Text := '';
  FFilterMode := mfmSeries;
  FFilterValue := ComboSeriesFilter.Items[ComboSeriesFilter.ItemIndex];
  DoSearch;
end;

procedure TTMMemoryForm.ButtonClearFiltersClick(Sender: TObject);
begin
  EditSearch.Text := '';
  ComboSeriesFilter.ItemIndex := -1;
  FFilterMode := mfmNone;
  FFilterValue := '';
  DoSearch;
end;

//------------------------------------------------------------------------------

function TTMMemoryForm.GetColumnText(Item : TListItem; ColumnIndex : Integer) : WideString;
begin
  if ColumnIndex = 0 then
    Result := Item.Caption
  else if ColumnIndex - 1 < Item.SubItems.Count then
    Result := Item.SubItems[ColumnIndex - 1]
  else
    Result := '';
end;

//------------------------------------------------------------------------------

function TTMMemoryForm.GetSelectedID : Integer;
begin
  if Assigned(ListViewResults.Selected) then
    Result := Integer(NativeInt(ListViewResults.Selected.Data))
  else
    Result := -1;
end;

//------------------------------------------------------------------------------

function TTMMemoryForm.GetSelectedEntry(out Entry : TTMMainEntry) : Boolean;
begin
  Entry := Default(TTMMainEntry);
  Result := Assigned(FEntries) and FEntries.TryGetValue(GetSelectedID, Entry);
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.UpdateColumnCaptions;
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

procedure TTMMemoryForm.ListViewResultsColumnClick(Sender: TObject; Column: TListColumn);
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

procedure TTMMemoryForm.ListViewResultsCompare(Sender: TObject; Item1, Item2: TListItem;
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

procedure TTMMemoryForm.EditSearchKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    ApplyTextFilter;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.ButtonSearchClick(Sender: TObject);
begin
  ApplyTextFilter;
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.ListViewResultsSelectItem(Sender: TObject;
  Item: TListItem; Selected: Boolean);
begin
  if Selected and Assigned(Item) then
    EditTranslated.Text := Item.Caption
  else
    EditTranslated.Text := '';
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.ButtonSaveClick(Sender: TObject);
var
  EditForm : TTMMemoryEditForm;
begin
  // A new entry is always tagged with the series selected in the main
  // window -- the only action here that needs one.
  if Assigned(OnGetCurrentSeries) then
    FCurrentSeriesName := Trim(OnGetCurrentSeries());
  if Trim(FCurrentSeriesName) = '' then
  begin
    MessageBoxW(Handle, 'Select a series in the main window first (top right dropdown).',
      'Translation Memory', MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit;
  end;

  EditForm := TTMMemoryEditForm.Create(Self);
  try
    EditForm.PopupParent := Self;
    // The search text, if any, is offered as the source to start from.
    EditForm.Init(FDatabaseFilename, -1, Trim(EditSearch.Text), '', FCurrentSeriesName);
    if EditForm.ShowModal = mrOk then
    begin
      RefreshSeriesFilterList; // the series may have had no rows until now
      if FFilterMode = mfmNone then
        ApplySeriesFilter(FCurrentSeriesName) // so the new entry is listed
      else
        DoSearch;
    end;
  finally
    EditForm.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.ButtonExportClick(Sender: TObject);
var
  SaveDlg : TSaveDialog;
  RecordCount : Integer;
  DefaultSeries, ChosenSeries : WideString;
begin
  DefaultSeries := FCurrentSeriesName;
  if Assigned(OnGetCurrentSeries) then
    DefaultSeries := Trim(OnGetCurrentSeries());
  if not TMChooseSeries(Self, 'Export Translation Memory',
       TMGetMainSeriesNames(FDatabaseFilename), DefaultSeries, ChosenSeries) then
    Exit;

  SaveDlg := TSaveDialog.Create(Self);
  try
    SaveDlg.Title := 'Export Translation Memory';
    SaveDlg.Filter := 'XML files (*.xml)|*.xml';
    SaveDlg.DefaultExt := 'xml';
    SaveDlg.FileName := TMSuggestedSeriesExportFilename('VSS_TM_Main', ChosenSeries);
    SaveDlg.Options := SaveDlg.Options + [ofOverwritePrompt];
    if not SaveDlg.Execute then
      Exit;

    if TMExportTableToXMLEx(FDatabaseFilename, 'Main', ChosenSeries, SaveDlg.FileName,
         RecordCount) then
      MessageBoxW(Handle, PWideChar(WideFormat('Exported %d record(s) of "%s".',
        [RecordCount, ChosenSeries])), 'Translation Memory Export',
        MB_OK or MB_ICONINFORMATION or MB_TOPMOST)
    else
      MessageBoxW(Handle, 'Something went wrong while exporting.', 'Translation Memory Export',
        MB_OK or MB_ICONERROR or MB_TOPMOST);
  finally
    SaveDlg.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.ButtonModifyClick(Sender: TObject);
var
  Entry : TTMMainEntry;
  EditForm : TTMMemoryEditForm;
begin
  if not GetSelectedEntry(Entry) then
  begin
    MessageBoxW(Handle, 'Select a row to modify first.', 'Translation Memory',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  EditForm := TTMMemoryEditForm.Create(Self);
  try
    EditForm.PopupParent := Self;
    EditForm.Init(FDatabaseFilename, Entry.ID, Entry.SourceText, Entry.TranslatedText,
      Entry.SeriesName);
    // The dialog only closes with mrOk once the update has succeeded.
    if EditForm.ShowModal = mrOk then
    begin
      RefreshSeriesFilterList; // the series may have changed
      DoSearch;                // same filter as before
    end;
  finally
    EditForm.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.ButtonDeleteClick(Sender: TObject);
var
  SelectedID : Integer;
begin
  if not Assigned(ListViewResults.Selected) then
  begin
    MessageBoxW(Handle, 'Select a row to delete first.', 'Translation Memory',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  if MessageBoxW(Handle, PWideChar('Delete "' + ListViewResults.Selected.Caption +
       '" permanently?'), 'Translation Memory', MB_YESNO or MB_ICONWARNING or MB_TOPMOST) <> IDYES then
    Exit;

  SelectedID := GetSelectedID;
  if TMDeleteMainEntry(FDatabaseFilename, SelectedID) then
  begin
    RefreshSeriesFilterList; // a series may have lost its last row
    DoSearch;                // same filter as before
  end
  else
    MessageBoxW(Handle, 'Something went wrong while deleting.', 'Translation Memory',
      MB_OK or MB_ICONERROR or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

procedure TTMMemoryForm.ButtonCopyClick(Sender: TObject);
var
  Entry : TTMMainEntry;
begin
  // The real translation, with its line break -- not the " | " of the list.
  if GetSelectedEntry(Entry) and (Entry.TranslatedText <> '') then
  begin
    Clipboard.AsText := AdjustLineBreaks(Entry.TranslatedText, tlbsCRLF);
    // Same as Nomenclature/Terminology: nothing left to do, so close
    // (hide -- see FormCloseHandler).
    Close;
  end;
end;

end.
