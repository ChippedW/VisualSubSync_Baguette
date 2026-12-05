unit VerticalScalingFormUnit;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ComCtrls, ExtCtrls, WAVDisplayerUnit;

type
  TVerticalScalingForm = class(TForm)
    GroupBox1: TGroupBox;
    ScalingTrackBar: TTrackBar;
    Label2: TLabel;
    Label3: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label4: TLabel;
    bttReset: TButton;
    Label1: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    procedure bttResetClick(Sender: TObject);
    procedure ScalingTrackBarChange(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    { Private declarations }
    FWAVDisplayer : TWAVDisplayer;
    FUpdating : Boolean;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent; WAVDisplayer : TWAVDisplayer); reintroduce;
    procedure UpdateFromDisplayer;
  end;

var
  VerticalScalingForm: TVerticalScalingForm;

implementation

uses main;

{$R *.dfm}

constructor TVerticalScalingForm.Create(AOwner: TComponent;
  WAVDisplayer : TWAVDisplayer);
begin
  inherited Create(AOwner);
  FWAVDisplayer := WAVDisplayer;
end;

procedure TVerticalScalingForm.bttResetClick(Sender: TObject);
begin
  ScalingTrackBar.Position := 100;
end;

procedure TVerticalScalingForm.ScalingTrackBarChange(Sender: TObject);
begin
  GroupBox1.Caption := Format(' Scaling : %d%% ',[ScalingTrackBar.Position]);
  if FUpdating then
    Exit;
  if FWAVDisplayer.VerticalScaling <> ScalingTrackBar.Position then
  begin
    FWAVDisplayer.VerticalScaling := ScalingTrackBar.Position;
    MainForm.CurrentProject.IsDirty := True;
  end;
end;

// FIX (0.9.5): the window shows the zoom of the waveform, also after the
// mouse wheel (it kept its old value) or another project; opening it no
// longer marks the project as modified (VSS 2 did, the slider moving from
// its default place)
procedure TVerticalScalingForm.UpdateFromDisplayer;
begin
  FUpdating := True;
  try
    ScalingTrackBar.Position := FWAVDisplayer.VerticalScaling;
    GroupBox1.Caption := Format(' Scaling : %d%% ',[FWAVDisplayer.VerticalScaling]);
  finally
    FUpdating := False;
  end;
end;

procedure TVerticalScalingForm.FormShow(Sender: TObject);
begin
  UpdateFromDisplayer;
end;

procedure TVerticalScalingForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) then
  begin
    Close;
  end;
end;

end.
