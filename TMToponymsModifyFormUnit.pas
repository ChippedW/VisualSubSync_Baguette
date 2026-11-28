unit TMToponymsModifyFormUnit;

// VSS 2.0.0.0 (fansubbers.gr) — small modal dialog for editing one
// existing Toponyms entry (Antonis+Trias, 16/9/2026).
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
//
// Same pattern as TMNomenclatureModifyFormUnit.pas -- see that unit's
// header comment for why this is its own dedicated form, and why the
// actual TMUpdateToponymEntry call happens inside ButtonSaveClick.
// Simplest of the 3 Modify dialogs: no Series (Toponyms has no series
// concept at all, same as its main form) and no Category.

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  TMUnit;

type
  TTMToponymsModifyForm = class(TForm)
    LabelSource: TLabel;
    EditSource: TEdit;
    LabelTranslated: TLabel;
    EditTranslated: TEdit;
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
      const SourceToponym, TranslatedToponym : WideString);
  end;

implementation

{$R *.dfm}

//------------------------------------------------------------------------------

procedure TTMToponymsModifyForm.Init(const DatabaseFilename : WideString; EntryID : Integer;
  const SourceToponym, TranslatedToponym : WideString);
begin
  FDatabaseFilename := DatabaseFilename;
  FEntryID := EntryID;

  EditSource.Text := SourceToponym;
  EditTranslated.Text := TranslatedToponym;

  ButtonSave.OnClick := ButtonSaveClick;
  ButtonCancel.OnClick := ButtonCancelClick;

  Constraints.MinWidth := Width;
  Constraints.MinHeight := Height;
end;

//------------------------------------------------------------------------------

procedure TTMToponymsModifyForm.ButtonSaveClick(Sender: TObject);
var
  NewSource, NewTranslated : WideString;
begin
  NewSource := Trim(EditSource.Text);
  NewTranslated := Trim(EditTranslated.Text);

  if (NewSource = '') or (NewTranslated = '') then
  begin
    MessageBoxW(Handle, 'No field can be left empty.', 'Modify Toponyms',
      MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit; // stays open, values untouched
  end;

  if TMUpdateToponymEntry(FDatabaseFilename, FEntryID, NewSource, NewTranslated) then
    ModalResult := mrOk
  else
    MessageBoxW(Handle,
      'Could not save -- this source name may already exist for a ' +
      'different entry. Change one of the fields and try again.',
      'Modify Toponyms', MB_OK or MB_ICONWARNING or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

procedure TTMToponymsModifyForm.ButtonCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
