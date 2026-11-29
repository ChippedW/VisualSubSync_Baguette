unit CrispASRTranslateFormUnit;

// FEATURE: "Translate with CrispASR..." window (Antonis+Trias,
// 12-13/11/2026). Shows the text sent, runs crispasr.exe in a background
// thread ("Translating... n s" meanwhile, so VSS never freezes and Cancel
// stops the run), then the suggestion in an editable field: Insert puts it
// into the translation field, Cancel leaves everything as it was.
// "Done in n s" measures the wait per translation (decision 3: one
// crispasr.exe run per translation; a server only if the wait is too long).

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, CrispASRUnit;

type
  TCrispTranslateThread = class(TThread)
  private
    FFolder, FText, FLang, FBackends : string;
    FCancelEvent : THandle;
  protected
    procedure Execute; override;
  public
    // Read by the window only after the thread has finished.
    UseCpu : Boolean;
    RunResult : TCrispRunResult;
    Output, ErrorText : string;
    constructor Create(const AFolder, AText, ALang, ABackends : string;
      AUseCpu : Boolean; ACancelEvent : THandle);
  end;

  TCrispASRTranslateForm = class(TForm)
    lblSourceCaption: TLabel;
    memoSource: TMemo;
    lblResultCaption: TLabel;
    memoResult: TMemo;
    lblStatus: TLabel;
    btnSettings: TButton;
    shpStatus: TShape;
    lblPowered: TLabel;
    btnInsert: TButton;
    btnCancel: TButton;
    tmrPoll: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure btnSettingsClick(Sender: TObject);
    procedure tmrPollTimer(Sender: TObject);
  private
    FIniFilename : string;
    FAppDataSubFolder : string;
    FText : string;
    FLang : string;
    FThread : TCrispTranslateThread;
    FCancelEvent : THandle;
    FStartTick : UInt64;
    FSucceeded : Boolean;
    procedure StartTranslation;
    procedure StopTranslation;
    procedure RefreshLight(const Info : TCrispFolderInfo);
  public
    // Text = what to translate (its lines as in the subtitle), TargetLang =
    // MADLAD code.
    // True and Translation set when the user pressed Insert.
    class function Execute(const IniFilename, AppDataSubFolder, Text,
      TargetLang : string; out Translation : string) : Boolean;
  end;

implementation

{$R *.dfm}

uses
  System.RegularExpressions, CrispASRSettingsFormUnit;

// FIX: the subtitle was sent to MADLAD as one line (its lines joined with a
// space). The model then dropped part of a dialogue ("- We have to go now.
// - Wait for me!" gave "- On doit y aller.") and sometimes the italics
// around the whole text (Greek). Now each speaker of a dialogue is
// translated on its own, and the tags and dash around a line are kept out of
// what the model sees, then put back around its translation.

const
  // A line that starts a speaker: tags allowed before the dash.
  CRISP_DASH_LINE = '^\s*(?:<[^>]*>|\{[^}]*\}|\s)*[-\x{2013}\x{2014}]';

// The lines of S as blocks to translate: one block per speaker of a
// dialogue (a line starting with a dash starts a new speaker), or one block
// for the whole text when it is no dialogue.
function CrispDialogueBlocks(const S : string) : TStringList;
var Lines : TStringList;
    i : Integer;
    IsDialogue : Boolean;
begin
  Result := TStringList.Create;
  Lines := TStringList.Create;
  try
    Lines.Text := S;
    for i := Lines.Count-1 downto 0 do
      if Trim(Lines[i]) = '' then
        Lines.Delete(i);
    IsDialogue := False;
    for i := 1 to Lines.Count-1 do
      if TRegEx.IsMatch(Lines[i], CRISP_DASH_LINE) then
        IsDialogue := True;
    if not IsDialogue then
    begin
      Result.Add(Trim(StringReplace(Lines.Text, sLineBreak, ' ', [rfReplaceAll])));
      Exit;
    end;
    for i := 0 to Lines.Count-1 do
      if (i = 0) or TRegEx.IsMatch(Lines[i], CRISP_DASH_LINE) then
        Result.Add(Trim(Lines[i]))
      else
        Result[Result.Count-1] := Result[Result.Count-1] + ' ' + Trim(Lines[i]);
  finally
    Lines.Free;
  end;
end;

// Splits a block into what comes before the words (tags, dialogue dash),
// the words, and the closing tags after them.
procedure CrispSplitWrapper(const Block : string; out Prefix, Core, Suffix : string);
var M : TMatch;
begin
  M := TRegEx.Match(Block,
    '^((?:<[^>]*>|\{[^}]*\}|[-\x{2013}\x{2014}]|\s)*)(.*?)((?:\s*(?:</[^>]*>|\{\\[^}]*\}))*)\s*$',
    [roSingleLine]);
  if M.Success then
  begin
    Prefix := M.Groups[1].Value;
    Core := M.Groups[2].Value;
    Suffix := TrimLeft(M.Groups[3].Value);
  end
  else
  begin
    Prefix := '';
    Core := Block;
    Suffix := '';
  end;
end;

//------------------------------------------------------------------------------

constructor TCrispTranslateThread.Create(const AFolder, AText, ALang,
  ABackends : string; AUseCpu : Boolean; ACancelEvent : THandle);
begin
  inherited Create(True); // started by the window, once everything is set
  FreeOnTerminate := False;
  FFolder := AFolder;
  FText := AText;
  FLang := ALang;
  FBackends := ABackends;
  FCancelEvent := ACancelEvent;
  UseCpu := AUseCpu;
  RunResult := crrFailed;
end;

procedure TCrispTranslateThread.Execute;
var Blocks : TStringList;
    i : Integer;
    Prefix, Core, Suffix, Part : string;
begin
  Output := '';
  try
    Blocks := CrispDialogueBlocks(FText);
    try
      RunResult := crrOK;
      for i := 0 to Blocks.Count-1 do
      begin
        CrispSplitWrapper(Blocks[i], Prefix, Core, Suffix);
        Part := '';
        if Trim(Core) <> '' then
        begin
          RunResult := CrispTranslate(FFolder, CrispPrepareText(Core), FLang,
            FBackends, UseCpu, FCancelEvent, Part, ErrorText);
          if RunResult <> crrOK then
            Exit;
        end;
        if i > 0 then
          Output := Output + sLineBreak;
        Output := Output + Prefix + Trim(Part) + Suffix;
      end;
    finally
      Blocks.Free;
    end;
  except
    on E : Exception do
    begin
      RunResult := crrFailed;
      ErrorText := E.Message;
    end;
  end;
end;

//------------------------------------------------------------------------------

class function TCrispASRTranslateForm.Execute(const IniFilename,
  AppDataSubFolder, Text, TargetLang : string; out Translation : string) : Boolean;
var F : TCrispASRTranslateForm;
begin
  Translation := '';
  F := TCrispASRTranslateForm.Create(Application);
  try
    F.FIniFilename := IniFilename;
    F.FAppDataSubFolder := AppDataSubFolder;
    F.FText := Text;
    F.FLang := TargetLang;
    F.memoSource.Text := Text;
    F.StartTranslation;
    Result := (F.ShowModal = mrOk) and F.FSucceeded and
      (Trim(F.memoResult.Text) <> '');
    if Result then
      Translation := Trim(F.memoResult.Text);
  finally
    F.Free;
  end;
end;

procedure TCrispASRTranslateForm.FormCreate(Sender: TObject);
begin
  FCancelEvent := CreateEvent(nil, True, False, nil);
  FThread := nil;
  FSucceeded := False;
end;

procedure TCrispASRTranslateForm.FormDestroy(Sender: TObject);
begin
  StopTranslation;
  if FCancelEvent <> 0 then
    CloseHandle(FCancelEvent);
  FCancelEvent := 0;
end;

procedure TCrispASRTranslateForm.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  // Cancel, Esc or X while translating: stop crispasr.exe first.
  StopTranslation;
  CanClose := True;
end;

procedure TCrispASRTranslateForm.RefreshLight(const Info : TCrispFolderInfo);
begin
  CrispSetLight(shpStatus, Info.EngineFound and Info.ModelFound);
end;

procedure TCrispASRTranslateForm.StartTranslation;
var Info : TCrispFolderInfo;
begin
  StopTranslation;
  FSucceeded := False;
  btnInsert.Enabled := False;
  memoResult.Clear;
  memoResult.ReadOnly := True;

  Info := CrispEnsureVersionInfo(FIniFilename, FAppDataSubFolder);
  RefreshLight(Info);
  if not (Info.EngineFound and Info.ModelFound) then
  begin
    lblStatus.Caption := 'CrispASR is not installed. Click "Settings..." to choose its folder.';
    Exit;
  end;

  if FCancelEvent <> 0 then
    ResetEvent(FCancelEvent);
  FStartTick := GetTickCount64;
  lblStatus.Caption := 'Translating...';
  btnSettings.Enabled := False;
  FThread := TCrispTranslateThread.Create(Info.Folder, FText, FLang,
    Info.Backends, gCrispUseCpu, FCancelEvent);
  FThread.Start;
  tmrPoll.Enabled := True;
end;

procedure TCrispASRTranslateForm.StopTranslation;
begin
  tmrPoll.Enabled := False;
  if Assigned(FThread) then
  begin
    if FCancelEvent <> 0 then
      SetEvent(FCancelEvent);
    FThread.WaitFor; // crispasr.exe is terminated by the thread itself
    FreeAndNil(FThread);
  end;
  btnSettings.Enabled := True;
end;

procedure TCrispASRTranslateForm.tmrPollTimer(Sender: TObject);
var Elapsed : Double;
    R : TCrispRunResult;
    Output, ErrorText : string;
begin
  if not Assigned(FThread) then
  begin
    tmrPoll.Enabled := False;
    Exit;
  end;
  if not FThread.Finished then
  begin
    lblStatus.Caption := Format('Translating... %d s',
      [(GetTickCount64 - FStartTick) div 1000]);
    Exit;
  end;

  tmrPoll.Enabled := False;
  FThread.WaitFor;
  Elapsed := (GetTickCount64 - FStartTick) / 1000.0;
  gCrispUseCpu := FThread.UseCpu; // only the main thread writes it
  R := FThread.RunResult;
  Output := FThread.Output;
  ErrorText := FThread.ErrorText;
  FreeAndNil(FThread);
  btnSettings.Enabled := True;

  case R of
    crrOK:
      begin
        memoResult.ReadOnly := False;
        memoResult.Text := AdjustLineBreaks(Output);
        FSucceeded := True;
        btnInsert.Enabled := True;
        lblStatus.Caption := Format('Done in %.1f s', [Elapsed], TFormatSettings.Invariant);
        if memoResult.CanFocus then
          memoResult.SetFocus;
      end;
    crrCancelled:
      lblStatus.Caption := 'Cancelled.';
    crrTimeout:
      begin
        lblStatus.Caption := Format('CrispASR did not answer within %d s.',
          [CRISPASR_TIMEOUT_MS div 1000]);
        memoResult.Text := AdjustLineBreaks(ErrorText);
      end;
  else
    begin
      lblStatus.Caption := 'Translation failed.';
      memoResult.Text := AdjustLineBreaks(ErrorText);
    end;
  end;
end;

procedure TCrispASRTranslateForm.btnSettingsClick(Sender: TObject);
begin
  TCrispASRSettingsForm.Execute(FIniFilename, FAppDataSubFolder, False);
  if FSucceeded then
    RefreshLight(CrispGetFolderInfo(FIniFilename, FAppDataSubFolder))
  else
    StartTranslation; // the folder may have changed: try again
end;

end.
