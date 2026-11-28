unit TMCompletionHistoryFormUnit;

// VSS 2.0.0.0 (fansubbers.gr) -- Completion history window (Antonis+Trias,
// 14/11/2026). Opened from File > Translation Memory > Completion
// History... and by double-clicking the TM part of the status bar.
//
// One line per Completion or Import of the chosen series, newest first:
// date/time, how many subtitles it wrote, the project (or XML) file and
// the kind. The list is rebuilt from TM_Main itself (TMGetCompletionHistory),
// so it also shows everything saved before the history existed -- those
// lines have no file name or kind, since TM_Main never recorded them.
//
// Same conventions as the other TM forms: events wired in code (not the
// .dfm), Tahoma 8, minimum size = the as-designed size.
//
// "Completion" is shown as "Save to TM" (renamed, Antonis 25/11/2026).
// Only the text on screen changed: the database still stores the kind as
// 'Completion', so older history rows keep being recognised.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls, TMUnit;

type
  TTMCompletionHistoryForm = class(TForm)
    LabelSeries: TLabel;
    ComboSeries: TComboBox;
    ListViewHistory: TListView;
    LabelSummary: TLabel;
    ButtonClose: TButton;
  private
    FDatabaseFilename : WideString;
    procedure ComboSeriesSelect(Sender: TObject);
    procedure LoadHistory;
  public
    // Opens the window (modal) on SeriesName, or on the first series if
    // SeriesName has no rows in TM_Main.
    class procedure ShowHistory(const DatabaseFilename, SeriesName : WideString);
  end;

implementation

{$R *.dfm}

class procedure TTMCompletionHistoryForm.ShowHistory(const DatabaseFilename,
  SeriesName : WideString);
var
  F : TTMCompletionHistoryForm;
  Names : TArray<WideString>;
  I : Integer;
begin
  F := TTMCompletionHistoryForm.Create(Application);
  try
    F.FDatabaseFilename := DatabaseFilename;
    F.Constraints.MinWidth := F.Width;
    F.Constraints.MinHeight := F.Height;
    F.ComboSeries.OnSelect := F.ComboSeriesSelect;

    Names := TMGetMainSeriesNames(DatabaseFilename);
    F.ComboSeries.Items.BeginUpdate;
    try
      F.ComboSeries.Items.Clear;
      for I := 0 to High(Names) do
        F.ComboSeries.Items.Add(Names[I]);
    finally
      F.ComboSeries.Items.EndUpdate;
    end;
    F.ComboSeries.ItemIndex := F.ComboSeries.Items.IndexOf(Trim(SeriesName));
    if (F.ComboSeries.ItemIndex < 0) and (F.ComboSeries.Items.Count > 0) then
      F.ComboSeries.ItemIndex := 0;

    F.LoadHistory;
    F.ShowModal;
  finally
    F.Free;
  end;
end;

procedure TTMCompletionHistoryForm.ComboSeriesSelect(Sender: TObject);
begin
  LoadHistory;
end;

procedure TTMCompletionHistoryForm.LoadHistory;
var
  History : TTMHistoryArray;
  I, Total : Integer;
  Item : TListItem;
begin
  ListViewHistory.Items.BeginUpdate;
  try
    ListViewHistory.Items.Clear;
    if ComboSeries.ItemIndex < 0 then
    begin
      LabelSummary.Caption := 'The Translation Memory is empty.';
      Exit;
    end;

    Screen.Cursor := crHourGlass;
    try
      History := TMGetCompletionHistory(FDatabaseFilename,
        ComboSeries.Items[ComboSeries.ItemIndex]);
    finally
      Screen.Cursor := crDefault;
    end;

    Total := 0;
    for I := 0 to High(History) do
    begin
      Item := ListViewHistory.Items.Add;
      Item.Caption := TMFormatDisplayDate(History[I].StartDate);
      Item.SubItems.Add(IntToStr(History[I].RowCount));
      if History[I].FileName <> '' then
        Item.SubItems.Add(History[I].FileName)
      else
        Item.SubItems.Add('(before history)');
      if History[I].Kind = 'Completion' then
        Item.SubItems.Add('Save to TM')
      else if History[I].Kind <> '' then
        Item.SubItems.Add(History[I].Kind)
      else
        Item.SubItems.Add('-');
      Inc(Total, History[I].RowCount);
    end;

    LabelSummary.Caption := Format('%d Save to TM/Import(s), %d subtitles in total.',
      [Length(History), Total]);
  finally
    ListViewHistory.Items.EndUpdate;
  end;
end;

end.
