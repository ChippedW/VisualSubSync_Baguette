unit TMTerminologyModifyFormUnit;

// VSS 2.0.0.0 (fansubbers.gr) — small modal dialog for editing one
// existing Terminology entry (Antonis+Trias, 16/9/2026).
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
//
// Same pattern as TMNomenclatureModifyFormUnit.pas -- see that unit's
// header comment for why this is its own dedicated form rather than a
// shared dialog with fields hidden per table, and why the actual
// TMUpdateTerminologyEntry call happens inside ButtonSaveClick (so a
// duplicate-key failure just keeps the dialog open, values untouched,
// instead of closing).
//
// One difference from Nomenclature: Category is optional, same as on the
// main Terminology form -- an empty Category here is fine, only Source/
// Translated/Series must be non-empty.

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  TMUnit;

type
  TTMTerminologyModifyForm = class(TForm)
    LabelSource: TLabel;
    EditSource: TEdit;
    LabelTranslated: TLabel;
    EditTranslated: TEdit;
    LabelCategory: TLabel;
    EditCategory: TEdit;
    LabelSeries: TLabel;
    EditSeries: TEdit;
    ButtonSave: TButton;
    ButtonCancel: TButton;
  private
    FDatabaseFilename : WideString;
    FEntryID : Integer;
    procedure ButtonSaveClick(Sender: TObject);
    procedure ButtonCancelClick(Sender: TObject);
  public
    // Call right after Create, before ShowModal.
    procedure Init(const DatabaseFilename : WideString; EntryID : Integer;
      const SourceTerm, TranslatedTerm, Category, SeriesName : WideString);
  end;

implementation

{$R *.dfm}

//------------------------------------------------------------------------------

procedure TTMTerminologyModifyForm.Init(const DatabaseFilename : WideString; EntryID : Integer;
  const SourceTerm, TranslatedTerm, Category, SeriesName : WideString);
begin
  FDatabaseFilename := DatabaseFilename;
  FEntryID := EntryID;

  EditSource.Text := SourceTerm;
  EditTranslated.Text := TranslatedTerm;
  EditCategory.Text := Category;
  EditSeries.Text := SeriesName;

  ButtonSave.OnClick := ButtonSaveClick;
  ButtonCancel.OnClick := ButtonCancelClick;

  Constraints.MinWidth := Width;
  Constraints.MinHeight := Height;
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyModifyForm.ButtonSaveClick(Sender: TObject);
var
  NewSource, NewTranslated, NewCategory, NewSeries : WideString;
begin
  NewSource := Trim(EditSource.Text);
  NewTranslated := Trim(EditTranslated.Text);
  NewCategory := Trim(EditCategory.Text); // optional, may end up empty
  NewSeries := Trim(EditSeries.Text);

  if (NewSource = '') or (NewTranslated = '') or (NewSeries = '') then
  begin
    MessageBoxW(Handle, 'Source, Translated and Series cannot be left empty.',
      'Modify Terminology', MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit; // stays open, values untouched
  end;

  if TMUpdateTerminologyEntry(FDatabaseFilename, FEntryID, NewSource, NewTranslated,
       NewCategory, NewSeries) then
    ModalResult := mrOk
  else
    MessageBoxW(Handle,
      'Could not save -- this Source term + Series combination may already ' +
      'exist for a different entry. Change one of the fields and try again.',
      'Modify Terminology', MB_OK or MB_ICONWARNING or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

procedure TTMTerminologyModifyForm.ButtonCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
