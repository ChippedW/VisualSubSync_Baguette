unit TMSeriesChooserUnit;

// VSS 2.0.0.0 (fansubbers.gr) -- small "which series?" dialog for the
// Export buttons of the Translation Memory, Nomenclature and Terminology
// windows (Antonis, 25/11/2026). Built in code, no .dfm: one label, one
// dropdown, OK/Cancel. The series selected in the main window is already
// selected here when it is in the list, but any other one can be picked.
// Tahoma 8, like the other TM windows.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.StdCtrls;

// Shows the dialog. SeriesNames: the series to offer (only those that have
// rows in the table being exported). False if cancelled, or if there is
// nothing to offer (a message says so).
function TMChooseSeries(Owner : TCustomForm; const Caption : WideString;
  const SeriesNames : TArray<WideString>; const DefaultSeries : WideString;
  out ChosenSeries : WideString) : Boolean;

implementation

type
  TTMSeriesChooserForm = class(TForm)
  private
    FCombo : TComboBox;
    FButtonOK : TButton;
    procedure ComboChange(Sender : TObject);
  end;

//------------------------------------------------------------------------------

procedure TTMSeriesChooserForm.ComboChange(Sender : TObject);
begin
  FButtonOK.Enabled := FCombo.ItemIndex >= 0;
end;

//------------------------------------------------------------------------------

function TMChooseSeries(Owner : TCustomForm; const Caption : WideString;
  const SeriesNames : TArray<WideString>; const DefaultSeries : WideString;
  out ChosenSeries : WideString) : Boolean;
var
  F : TTMSeriesChooserForm;
  Lbl : TLabel;
  BtnCancel : TButton;
  OwnerHandle : HWND;
  I : Integer;
begin
  Result := False;
  ChosenSeries := '';

  if Assigned(Owner) then
    OwnerHandle := Owner.Handle
  else
    OwnerHandle := 0;
  if Length(SeriesNames) = 0 then
  begin
    MessageBoxW(OwnerHandle, 'There is nothing to export yet.', PWideChar(Caption),
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  F := TTMSeriesChooserForm.CreateNew(Owner);
  try
    F.BorderStyle := bsDialog;
    F.Caption := Caption;
    F.Font.Name := 'Tahoma';
    F.Font.Height := -11;
    F.Position := poOwnerFormCenter;
    F.PopupParent := Owner;
    F.ClientWidth := 300;
    F.ClientHeight := 102;

    Lbl := TLabel.Create(F);
    Lbl.Parent := F;
    Lbl.SetBounds(16, 12, 268, 13);
    Lbl.Caption := 'Series to export:';

    F.FCombo := TComboBox.Create(F);
    F.FCombo.Parent := F;
    F.FCombo.Style := csDropDownList;
    F.FCombo.SetBounds(16, 30, 268, 21);
    for I := 0 to High(SeriesNames) do
      F.FCombo.Items.Add(SeriesNames[I]);
    F.FCombo.ItemIndex := F.FCombo.Items.IndexOf(Trim(DefaultSeries));
    F.FCombo.OnChange := F.ComboChange;
    F.FCombo.TabOrder := 0;

    F.FButtonOK := TButton.Create(F);
    F.FButtonOK.Parent := F;
    F.FButtonOK.SetBounds(108, 66, 90, 23);
    F.FButtonOK.Caption := 'OK';
    F.FButtonOK.Default := True;
    F.FButtonOK.ModalResult := mrOk;
    F.FButtonOK.TabOrder := 1;

    BtnCancel := TButton.Create(F);
    BtnCancel.Parent := F;
    BtnCancel.SetBounds(194, 66, 90, 23);
    BtnCancel.Caption := 'Cancel';
    BtnCancel.Cancel := True;
    BtnCancel.ModalResult := mrCancel;
    BtnCancel.TabOrder := 2;

    // No series selected in the main window (or not in this list): OK
    // stays disabled until one is picked.
    F.ComboChange(nil);

    if (F.ShowModal = mrOk) and (F.FCombo.ItemIndex >= 0) then
    begin
      ChosenSeries := F.FCombo.Items[F.FCombo.ItemIndex];
      Result := True;
    end;
  finally
    F.Free;
  end;
end;

end.
