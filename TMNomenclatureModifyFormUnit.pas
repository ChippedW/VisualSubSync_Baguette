unit TMNomenclatureModifyFormUnit;

// VSS 2.0.0.0 (fansubbers.gr) — small modal dialog for editing one
// existing Nomenclature entry (Antonis+Trias, 16/9/2026).
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
//
// One dedicated Modify form per table (Nomenclature/Terminology/Toponyms)
// rather than a single shared dialog with fields hidden per table --
// matches how the 3 main entry forms are already separate units even
// though they're largely identical (Trias, 16/9/2026).
//
// The actual TMUpdateNomenclatureEntry call happens INSIDE ButtonSaveClick,
// not after ShowModal returns: on a duplicate-key or empty-field failure,
// the dialog simply shows the reason and stays open with whatever was
// typed still in place ("γυρνά ένα βήμα πίσω στην προσυμπληρωμένη φόρμα
// του modify") -- ModalResult is only set on an actual successful save.
// The caller (TMNomenclatureFormUnit) only needs to check ShowModal's
// return value to know whether to refresh its list.

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  TMUnit;

type
  TTMNomenclatureModifyForm = class(TForm)
    LabelSource: TLabel;
    EditSource: TEdit;
    LabelTranslated: TLabel;
    EditTranslated: TEdit;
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
    // Call right after Create, before ShowModal. Pre-fills the 3 fields
    // with the row's current values.
    procedure Init(const DatabaseFilename : WideString; EntryID : Integer;
      const SourceName, TranslatedName, SeriesName : WideString);
  end;

implementation

{$R *.dfm}

//------------------------------------------------------------------------------

procedure TTMNomenclatureModifyForm.Init(const DatabaseFilename : WideString; EntryID : Integer;
  const SourceName, TranslatedName, SeriesName : WideString);
begin
  FDatabaseFilename := DatabaseFilename;
  FEntryID := EntryID;

  EditSource.Text := SourceName;
  EditTranslated.Text := TranslatedName;
  EditSeries.Text := SeriesName;

  ButtonSave.OnClick := ButtonSaveClick;
  ButtonCancel.OnClick := ButtonCancelClick;

  Constraints.MinWidth := Width;
  Constraints.MinHeight := Height;
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureModifyForm.ButtonSaveClick(Sender: TObject);
var
  NewSource, NewTranslated, NewSeries : WideString;
begin
  NewSource := Trim(EditSource.Text);
  NewTranslated := Trim(EditTranslated.Text);
  NewSeries := Trim(EditSeries.Text);

  if (NewSource = '') or (NewTranslated = '') or (NewSeries = '') then
  begin
    MessageBoxW(Handle, 'No field can be left empty.', 'Modify Nomenclature',
      MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit; // stays open, values untouched
  end;

  if TMUpdateNomenclatureEntry(FDatabaseFilename, FEntryID, NewSource, NewTranslated, NewSeries) then
    ModalResult := mrOk
  else
    // Same reasoning either way (duplicate key, or some other save
    // failure) -- report it and let the person adjust and retry, don't
    // close (Trias, 16/9/2026).
    MessageBoxW(Handle,
      'Could not save -- this Source name + Series combination may already ' +
      'exist for a different entry. Change one of the fields and try again.',
      'Modify Nomenclature', MB_OK or MB_ICONWARNING or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

procedure TTMNomenclatureModifyForm.ButtonCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
