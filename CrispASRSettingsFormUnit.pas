unit CrispASRSettingsFormUnit;

// FEATURE: CrispASR settings window (Antonis+Trias, 13/11/2026): two
// lights, as in Subtitle Edit's Auto-translate window - Engine
// (crispasr.exe) and Model (MADLAD) - green when the file is there, red
// when it is missing; the folder, and "Change..." to point at an existing
// CrispASR folder (e.g. the one inside Subtitle Edit).
// Step 2 (13/11/2026): Download / Update / Re-download for the engine (the
// build is chosen in CrispASRVariantFormUnit) and the model, with progress
// (CrispASRDownloadFormUnit). Downloads go to the folder shown; a folder
// that is not one of VSS's own is confirmed first (e.g. Subtitle Edit's).

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls;

type
  TCrispASRSettingsForm = class(TForm)
    lblInfo: TLabel;
    lblEngineCaption: TLabel;
    shpEngine: TShape;
    lblEngineText: TLabel;
    btnEngineDownload: TButton;
    lblModelCaption: TLabel;
    shpModel: TShape;
    lblModelText: TLabel;
    btnModelDownload: TButton;
    lblFolderCaption: TLabel;
    edtFolder: TEdit;
    btnChange: TButton;
    btnClose: TButton;
    procedure btnChangeClick(Sender: TObject);
    procedure btnEngineDownloadClick(Sender: TObject);
    procedure btnModelDownloadClick(Sender: TObject);
  private
    FIniFilename : string;
    FAppDataSubFolder : string;
    FInstalledVersion : string; // '' = no engine / unknown
    procedure RefreshStatus;
    function TargetFolder : string;
    function ConfirmFolder(const Folder : string) : Boolean;
    function DownloadModel(const Folder : string) : Boolean;
  public
    // Shows the window. Returns True if a complete CrispASR folder exists
    // when it closes. (ShowNotFound is kept for the callers: the
    // explanation at the top now follows the state of the files itself.)
    class function Execute(const IniFilename, AppDataSubFolder : string;
      ShowNotFound : Boolean) : Boolean;
  end;

// Green / red light (TShape, circle).
procedure CrispSetLight(Shape : TShape; IsOn : Boolean);
// e.g. "2.04 GB" (decimal GB, as Subtitle Edit shows it).
function CrispFormatSize(Size : Int64) : string;

implementation

{$R *.dfm}

uses
  CrispASRUnit, CrispASRDownloadUnit, CrispASRVariantFormUnit,
  CrispASRDownloadFormUnit;

const
  COLOR_LIGHT_ON  = $0050B000; // green, RGB(0, 176, 80)
  COLOR_LIGHT_OFF = $002020D0; // red, RGB(208, 32, 32)

procedure CrispSetLight(Shape : TShape; IsOn : Boolean);
begin
  if IsOn then
    Shape.Brush.Color := COLOR_LIGHT_ON
  else
    Shape.Brush.Color := COLOR_LIGHT_OFF;
end;

function CrispFormatSize(Size : Int64) : string;
begin
  Result := Format('%.2f GB', [Size / 1000000000.0], TFormatSettings.Invariant);
end;

//------------------------------------------------------------------------------

class function TCrispASRSettingsForm.Execute(const IniFilename,
  AppDataSubFolder : string; ShowNotFound : Boolean) : Boolean;
var F : TCrispASRSettingsForm;
begin
  F := TCrispASRSettingsForm.Create(Application);
  try
    F.FIniFilename := IniFilename;
    F.FAppDataSubFolder := AppDataSubFolder;
    F.RefreshStatus;
    F.ShowModal;
  finally
    F.Free;
  end;
  Result := CrispFindFolder(IniFilename, AppDataSubFolder) <> '';
end;

procedure TCrispASRSettingsForm.RefreshStatus;
var Info : TCrispFolderInfo;
    S : string;
begin
  Info := CrispEnsureVersionInfo(FIniFilename, FAppDataSubFolder);
  if Info.Folder <> '' then
    edtFolder.Text := Info.Folder
  else
    // Nothing found: pre-fill where it will be installed (13/11/2026).
    edtFolder.Text := CrispDefaultInstallFolder(FAppDataSubFolder);

  // Engine
  CrispSetLight(shpEngine, Info.EngineFound);
  if Info.EngineFound then
  begin
    S := '';
    if Info.Version <> '' then
      S := 'v' + Info.Version;
    if Info.Backends <> '' then
    begin
      if S <> '' then
        S := S + ', ';
      S := S + Info.Backends;
    end;
    if S <> '' then
      S := CRISPASR_EXE_NAME + ' (' + S + ')'
    else
      S := CRISPASR_EXE_NAME;
    lblEngineText.Caption := S;
    // Older than the version VSS downloads -> Update; else Re-download.
    if (Info.Version <> '') and
       (CrispCompareVersions(Info.Version, CRISPASR_PINNED_VERSION) < 0) then
      btnEngineDownload.Caption := 'Update...'
    else
      btnEngineDownload.Caption := 'Re-download...';
    FInstalledVersion := Info.Version;
  end
  else
  begin
    lblEngineText.Caption := CRISPASR_EXE_NAME + ' - not installed';
    btnEngineDownload.Caption := 'Download...';
    FInstalledVersion := '';
  end;

  // Model
  CrispSetLight(shpModel, Info.ModelFound);
  if Info.ModelFound then
  begin
    lblModelText.Caption := CRISPASR_MODEL_NAME + ' (' + CrispFormatSize(Info.ModelSize) + ')';
    btnModelDownload.Caption := 'Re-download...';
  end
  else
  begin
    lblModelText.Caption := CRISPASR_MODEL_NAME + ' - not installed';
    btnModelDownload.Caption := 'Download...';
  end;

  // Explanation at the top, from the state of the files.
  if Info.EngineFound and Info.ModelFound then
    lblInfo.Visible := False
  else
  begin
    if Info.Folder = '' then
      lblInfo.Caption := 'CrispASR is not installed yet. Click "Download..." ' +
        'to install it in the folder shown below. If you already have it ' +
        '(e.g. with Subtitle Edit), click "Change..." and choose its folder.'
    else
      lblInfo.Caption := 'Some CrispASR files are missing in this folder. ' +
        'Click "Download..." to get them, or "Change..." to choose another ' +
        'CrispASR folder (e.g. the one inside Subtitle Edit).';
    lblInfo.Visible := True;
  end;
end;

procedure TCrispASRSettingsForm.btnChangeClick(Sender: TObject);
var Dlg : TFileOpenDialog;
    Picked, Folder, Version, Backends : string;
begin
  Picked := '';
  Dlg := TFileOpenDialog.Create(Self);
  try
    Dlg.Title := 'Choose the CrispASR folder';
    Dlg.Options := Dlg.Options + [fdoPickFolders, fdoPathMustExist, fdoForceFileSystem];
    if (edtFolder.Text <> '') and DirectoryExists(edtFolder.Text) then
      Dlg.DefaultFolder := edtFolder.Text;
    if Dlg.Execute then
      Picked := Dlg.FileName;
  finally
    Dlg.Free;
  end;
  if Picked = '' then
    Exit;

  Folder := CrispNormalizeFolder(Picked);
  if Folder = '' then
  begin
    Application.MessageBox(PChar(CRISPASR_EXE_NAME + ' was not found in this ' +
      'folder, or in a "CrispASR" folder inside it.'), 'CrispASR',
      MB_OK or MB_ICONWARNING);
    Exit;
  end;

  Screen.Cursor := crHourGlass;
  try
    if not CrispQueryVersion(Folder, Version, Backends) then
    begin
      Version := '';
      Backends := '';
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  CrispSaveFolder(FIniFilename, Folder, Version, Backends);
  gCrispUseCpu := False; // a new engine: try its GPU again, if it has one
  RefreshStatus;

  if not FileExists(CrispModelPath(Folder)) then
    Application.MessageBox(PChar('The MADLAD model was not found:' + sLineBreak +
      CrispModelPath(Folder)), 'CrispASR', MB_OK or MB_ICONWARNING);
end;

//------------------------------------------------------------------------------
// Download (step 2)

function TCrispASRSettingsForm.TargetFolder : string;
begin
  Result := ExcludeTrailingPathDelimiter(Trim(edtFolder.Text));
  if Result = '' then
    Result := CrispDefaultInstallFolder(FAppDataSubFolder);
end;

// VSS's own places are <VSS folder>\CrispASR and %LOCALAPPDATA%\...\CrispASR;
// any other folder (e.g. Subtitle Edit's) is confirmed before writing to it.
function TCrispASRSettingsForm.ConfirmFolder(const Folder : string) : Boolean;
var Own1, Own2 : string;
begin
  Own1 := ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)) + 'CrispASR');
  Own2 := ExcludeTrailingPathDelimiter(CrispLocalAppDataFolder(FAppDataSubFolder));
  Result := SameText(Folder, Own1) or SameText(Folder, Own2);
  if not Result then
    Result := Application.MessageBox(PChar('This folder is not VSS''s own ' +
      'CrispASR folder and may be used by another program (e.g. Subtitle ' +
      'Edit):' + sLineBreak + sLineBreak + Folder + sLineBreak + sLineBreak +
      'Download into it anyway?'), 'CrispASR',
      MB_YESNO or MB_ICONQUESTION or MB_DEFBUTTON2) = IDYES;
  if Result and not ForceDirectories(Folder) then
  begin
    Application.MessageBox(PChar('Could not create the folder:' + sLineBreak +
      Folder), 'CrispASR', MB_OK or MB_ICONERROR);
    Result := False;
  end;
end;

function TCrispASRSettingsForm.DownloadModel(const Folder : string) : Boolean;
var Err : string;
begin
  Result := False;
  if not ForceDirectories(IncludeTrailingPathDelimiter(Folder) + 'models') then
  begin
    Application.MessageBox(PChar('Could not create the folder:' + sLineBreak +
      IncludeTrailingPathDelimiter(Folder) + 'models'), 'CrispASR',
      MB_OK or MB_ICONERROR);
    Exit;
  end;
  case TCrispASRDownloadForm.Run('MADLAD model - ' + CRISPASR_MODEL_NAME +
    ' (' + CRISPASR_MODEL_SIZE_TEXT + ')', CRISPASR_MODEL_URL,
    CrispModelPath(Folder), CRISPASR_MODEL_SHA256, Err) of
    cdoOK:
      Result := True;
    cdoFailed:
      Application.MessageBox(PChar('The model could not be downloaded.' +
        sLineBreak + sLineBreak + Err), 'CrispASR', MB_OK or MB_ICONERROR);
  end;
  if Result then
  begin
    // Remember this folder (its version is read again when needed).
    if not SameText(ExcludeTrailingPathDelimiter(
      CrispGetFolderInfo(FIniFilename, FAppDataSubFolder).Folder), Folder) then
      CrispSaveFolder(FIniFilename, Folder, '', '');
  end;
end;

procedure TCrispASRSettingsForm.btnEngineDownloadClick(Sender: TObject);
var Folder, Variant, ZipFile, Err, Version, Backends : string;
    Ok : Boolean;
begin
  Ok := False;
  Folder := TargetFolder;

  // A newer CrispASR than VSS's (e.g. from a newer Subtitle Edit)?
  if (FInstalledVersion <> '') and
     (CrispCompareVersions(FInstalledVersion, CRISPASR_PINNED_VERSION) > 0) then
    if Application.MessageBox(PChar('The installed CrispASR (v' +
      FInstalledVersion + ') is newer than the version VSS downloads (v' +
      CRISPASR_PINNED_VERSION + '). Replace it anyway?'), 'CrispASR',
      MB_YESNO or MB_ICONQUESTION or MB_DEFBUTTON2) <> IDYES then
      Exit;

  // The installed build, else the one recommended for this PC (0.9.6).
  Variant := '';
  if FileExists(CrispExePath(Folder)) then
    Variant := CrispReadSidecarVariant(Folder);
  if not TCrispASRVariantForm.Execute(Variant) then
    Exit;
  if not ConfirmFolder(Folder) then
    Exit;

  ZipFile := IncludeTrailingPathDelimiter(Folder) + CrispVariantZipName(Variant);
  case TCrispASRDownloadForm.Run('CrispASR v' + CRISPASR_PINNED_VERSION + ' - ' +
    CrispVariantDisplayName(Variant), CrispVariantUrl(Variant), ZipFile,
    CrispVariantSha256(Variant), Err) of
    cdoCancelled:
      Exit;
    cdoFailed:
      begin
        Application.MessageBox(PChar('CrispASR could not be downloaded.' +
          sLineBreak + sLineBreak + Err), 'CrispASR', MB_OK or MB_ICONERROR);
        Exit;
      end;
  end;

  Screen.Cursor := crHourGlass;
  try
    // 0.9.6: the files of the build there before are deleted first
    Ok := CrispInstallEngine(Folder, ZipFile, Variant, Err);
    DeleteFile(ZipFile);
    if Ok then
    begin
      if not CrispQueryVersion(Folder, Version, Backends) then
      begin
        Version := '';
        Backends := '';
      end;
      CrispSaveFolder(FIniFilename, Folder, Version, Backends);
      CrispSaveVariant(FIniFilename, Variant);
      gCrispUseCpu := False; // a new engine: try its GPU again, if it has one
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  RefreshStatus;
  if not Ok then
  begin
    Application.MessageBox(PChar(Err), 'CrispASR', MB_OK or MB_ICONERROR);
    Exit;
  end;

  if not FileExists(CrispModelPath(Folder)) then
    if Application.MessageBox(PChar('CrispASR is installed. Download the ' +
      'MADLAD model too (' + CRISPASR_MODEL_SIZE_TEXT + ')?'), 'CrispASR',
      MB_YESNO or MB_ICONQUESTION) = IDYES then
    begin
      DownloadModel(Folder);
      RefreshStatus;
    end;
end;

procedure TCrispASRSettingsForm.btnModelDownloadClick(Sender: TObject);
var Folder : string;
begin
  Folder := TargetFolder;
  if FileExists(CrispModelPath(Folder)) then
    if Application.MessageBox(PChar('Download the MADLAD model again (' +
      CRISPASR_MODEL_SIZE_TEXT + ')? The current file is kept until the new ' +
      'one has been downloaded completely.'), 'CrispASR',
      MB_YESNO or MB_ICONQUESTION) <> IDYES then
      Exit;
  if not ConfirmFolder(Folder) then
    Exit;
  DownloadModel(Folder);
  RefreshStatus;
end;

end.
