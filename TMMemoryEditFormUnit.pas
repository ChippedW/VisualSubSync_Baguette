unit TMMemoryEditFormUnit;

// VSS 2.0.0.0 (fansubbers.gr) -- small modal dialog for adding or editing
// one Translation Memory (TM_Main) entry, opened by the Save and Modify
// buttons of the Translation Memory window (Antonis, 25/11/2026).
//
// Same pattern as TMTerminologyModifyFormUnit (events wired in code, the
// database call happens inside ButtonSaveClick so a refused save keeps the
// dialog open with the text untouched), with two differences:
// - Source and translation are memos, not one-line edits: subtitles are
//   often two lines, and the line break is kept as it is.
// - The same dialog adds a new entry (EntryID = -1). The series is then
//   the one selected in the main window and cannot be changed here.
//
// Duplicate rule (Antonis, 25/11/2026), see TMClassifyMainPairs: the same
// source with the same translation is refused (already there); the same
// source with another translation is saved only after asking.

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  TMUnit;

type
  TTMMemoryEditForm = class(TForm)
    LabelSource: TLabel;
    LabelTranslated: TLabel;
    LabelSeries: TLabel;
    MemoSource: TMemo;
    MemoTranslated: TMemo;
    EditSeries: TEdit;
    ButtonSave: TButton;
    ButtonCancel: TButton;
  private
    FDatabaseFilename : WideString;
    FEntryID : Integer;   // -1 = a new entry
    procedure ButtonSaveClick(Sender: TObject);
    procedure ButtonCancelClick(Sender: TObject);
  public
    // Call right after Create, before ShowModal. EntryID = -1 adds a new
    // entry tagged with SeriesName; otherwise edits that row.
    procedure Init(const DatabaseFilename : WideString; EntryID : Integer;
      const SourceText, TranslatedText, SeriesName : WideString);
  end;

implementation

{$R *.dfm}

//------------------------------------------------------------------------------

procedure TTMMemoryEditForm.Init(const DatabaseFilename : WideString; EntryID : Integer;
  const SourceText, TranslatedText, SeriesName : WideString);
begin
  FDatabaseFilename := DatabaseFilename;
  FEntryID := EntryID;

  // A memo needs CR+LF line breaks to show two lines.
  MemoSource.Text := AdjustLineBreaks(SourceText, tlbsCRLF);
  MemoTranslated.Text := AdjustLineBreaks(TranslatedText, tlbsCRLF);
  EditSeries.Text := SeriesName;

  if FEntryID < 0 then
  begin
    Caption := 'Add to Translation Memory';
    // New entries always belong to the series selected in the main window.
    EditSeries.ReadOnly := True;
    EditSeries.TabStop := False;
  end
  else
    Caption := 'Modify Translation Memory Entry';

  ButtonSave.OnClick := ButtonSaveClick;
  ButtonCancel.OnClick := ButtonCancelClick;

  Constraints.MinWidth := Width;
  Constraints.MinHeight := Height;
end;

//------------------------------------------------------------------------------

procedure TTMMemoryEditForm.ButtonSaveClick(Sender: TObject);
var
  NewSource, NewTranslated, NewSeries, Msg : WideString;
  Status : TTMMainPairStatusArray;
  Ok : Boolean;
begin
  NewSource := Trim(MemoSource.Text);
  NewTranslated := Trim(MemoTranslated.Text);
  NewSeries := Trim(EditSeries.Text);

  if (NewSource = '') or (NewTranslated = '') or (NewSeries = '') then
  begin
    MessageBoxW(Handle, 'Source, Translated and Series cannot be left empty.',
      'Translation Memory', MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit; // stays open, values untouched
  end;

  // Duplicate rule -- the row being modified doesn't count against itself.
  Status := TMClassifyMainPairs(FDatabaseFilename, NewSeries, [NewSource],
    [NewTranslated], FEntryID);
  if Length(Status) > 0 then
  begin
    if Status[0] = mpsSamePair then
    begin
      Msg := 'This subtitle is already in the Translation Memory for "' + NewSeries +
        '" with the same translation.';
      MessageBoxW(Handle, PWideChar(Msg), 'Translation Memory',
        MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
      Exit;
    end;
    if Status[0] = mpsOtherTranslation then
    begin
      Msg := 'This source text already exists in the Translation Memory for "' +
        NewSeries + '" with a different translation.' + #13#10#13#10 +
        'Save this one as well, as an alternative translation?';
      if MessageBoxW(Handle, PWideChar(Msg), 'Translation Memory',
           MB_YESNO or MB_ICONQUESTION or MB_TOPMOST) <> IDYES then
        Exit;
    end;
  end;

  if FEntryID < 0 then
    Ok := TMSaveMainEntry(FDatabaseFilename, NewSource, NewTranslated, NewSeries,
      TMCalculateIdealDurationMs(NewTranslated))
  else
  begin
    Ok := TMUpdateMainEntry(FDatabaseFilename, FEntryID, NewSource, NewTranslated,
      NewSeries);
    // A series typed here for the first time joins the main window's list.
    if Ok then
      TMAddSeries(FDatabaseFilename, NewSeries);
  end;

  if Ok then
    ModalResult := mrOk
  else
    MessageBoxW(Handle, 'Something went wrong while saving.', 'Translation Memory',
      MB_OK or MB_ICONERROR or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

procedure TTMMemoryEditForm.ButtonCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
