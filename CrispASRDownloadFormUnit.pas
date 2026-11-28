unit CrispASRDownloadFormUnit;

// FEATURE: CrispASR download progress (Antonis+Trias, 13/11/2026): file
// name, "x MB of y MB", a progress bar and Cancel. The download runs in a
// background thread (CrispASRDownloadUnit), so VSS never freezes.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  CrispASRDownloadUnit;

type
  TCrispDownloadOutcome = (cdoOK, cdoCancelled, cdoFailed);

  TCrispASRDownloadForm = class(TForm)
    lblWhat: TLabel;
    lblBytes: TLabel;
    pbProgress: TProgressBar;
    btnCancel: TButton;
    tmrPoll: TTimer;
    procedure btnCancelClick(Sender: TObject);
    procedure tmrPollTimer(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormDestroy(Sender: TObject);
  private
    FThread : TCrispDownloadThread;
    FOutcome : TCrispDownloadOutcome;
    FErrorText : string;
    procedure RequestCancel;
  public
    // Downloads URL to DestFile (Sha256 = '' -> size check only).
    class function Run(const ATitle, URL, DestFile, Sha256 : string;
      out ErrorText : string) : TCrispDownloadOutcome;
  end;

implementation

{$R *.dfm}

class function TCrispASRDownloadForm.Run(const ATitle, URL, DestFile,
  Sha256 : string; out ErrorText : string) : TCrispDownloadOutcome;
var F : TCrispASRDownloadForm;
begin
  ErrorText := '';
  F := TCrispASRDownloadForm.Create(Application);
  try
    F.lblWhat.Caption := ATitle;
    F.lblBytes.Caption := 'Connecting...';
    F.FOutcome := cdoFailed;
    F.FThread := TCrispDownloadThread.Create(URL, DestFile, Sha256);
    F.FThread.Start;
    F.tmrPoll.Enabled := True;
    F.ShowModal;
    Result := F.FOutcome;
    ErrorText := F.FErrorText;
  finally
    F.Free;
  end;
end;

procedure TCrispASRDownloadForm.RequestCancel;
begin
  if Assigned(FThread) and not FThread.Finished then
  begin
    FThread.Cancel;
    btnCancel.Enabled := False;
    lblBytes.Caption := 'Cancelling...';
  end;
end;

procedure TCrispASRDownloadForm.btnCancelClick(Sender: TObject);
begin
  RequestCancel;
end;

procedure TCrispASRDownloadForm.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  // X or Esc while downloading = Cancel; the window closes once stopped.
  CanClose := not Assigned(FThread);
  if not CanClose then
    RequestCancel;
end;

procedure TCrispASRDownloadForm.tmrPollTimer(Sender: TObject);
var Received, Total : Int64;
begin
  if not Assigned(FThread) then
    Exit;
  if not FThread.Finished then
  begin
    if not btnCancel.Enabled then
      Exit; // "Cancelling..."
    FThread.GetProgress(Received, Total);
    if Total > 0 then
    begin
      pbProgress.Position := Integer((Received * 1000) div Total);
      lblBytes.Caption := CrispFormatMB(Received) + ' of ' + CrispFormatMB(Total);
    end
    else if Received > 0 then
      lblBytes.Caption := CrispFormatMB(Received);
    Exit;
  end;

  tmrPoll.Enabled := False;
  FThread.WaitFor;
  if FThread.Succeeded then
    FOutcome := cdoOK
  else if FThread.Cancelled then
    FOutcome := cdoCancelled
  else
    FOutcome := cdoFailed;
  FErrorText := FThread.ErrorText;
  FreeAndNil(FThread);
  ModalResult := mrOk; // closes the window
end;

procedure TCrispASRDownloadForm.FormDestroy(Sender: TObject);
begin
  if Assigned(FThread) then
  begin
    FThread.Cancel;
    FThread.WaitFor;
    FreeAndNil(FThread);
  end;
end;

end.
