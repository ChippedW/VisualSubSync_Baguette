unit CrispASRDownloadUnit;

// FEATURE: CrispASR download (Antonis+Trias, 13/11/2026) -- step 2 of
// "Translate with CrispASR...". Pinned to CrispASR v0.8.50, the version
// Subtitle Edit downloads (CrispAsrDownloadService.cs); the SHA-256 of each
// zip is the v0.8.50 one from Subtitle Edit's DownloadHashManager.cs.
//
// The .installed.sha256 file written next to crispasr.exe is the same as
// Subtitle Edit's: first line the build key (e.g. CrispAsr.Windows.Cpu),
// second line the SHA-256 of the zip -- so Subtitle Edit also recognises a
// CrispASR that VSS installed, and VSS knows which build is in a folder
// that Subtitle Edit installed.
//
// The MADLAD model has no published hash: its size is checked against the
// size the server announces, so a cut-off download is never kept.

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.SyncObjs;

const
  CRISPASR_PINNED_VERSION = '0.8.50';
  CRISPASR_RELEASE_URL =
    'https://github.com/CrispStrobe/CrispASR/releases/download/v0.8.50/';
  CRISPASR_MODEL_URL =
    'https://huggingface.co/cstr/madlad400-3b-mt-GGUF/resolve/main/madlad400-3b-mt-q4_k.gguf';
  CRISPASR_MODEL_SIZE_TEXT = '2.04 GB';
  CRISPASR_SIDECAR_NAME = '.installed.sha256';

  // Variants (as in Subtitle Edit): cpu, cpu-legacy, vulkan, cuda (CUDA 12), cuda13
  CRISPASR_VARIANTS : array[0..4] of string =
    ('cpu', 'cpu-legacy', 'vulkan', 'cuda', 'cuda13');

type
  TCrispAvx2State = (avx2Unknown, avx2Yes, avx2No);

  TCrispDownloadThread = class(TThread)
  private
    FURL, FDestFile, FSha256 : string;
    FLock : TCriticalSection;
    FReceived, FTotal : Int64;
    FCancelRequested : Boolean;
    FSpaceChecked : Boolean;
    FNoSpace : Boolean;
    procedure ReceiveData(const Sender : TObject; AContentLength : Int64;
      AReadCount : Int64; var AAbort : Boolean);
  protected
    procedure Execute; override;
  public
    // Read by the window only after the thread has finished.
    Succeeded : Boolean;
    Cancelled : Boolean;
    ErrorText : string;
    // Sha256 = '' -> no hash check (the model); the size is always checked.
    constructor Create(const AURL, ADestFile, ASha256 : string);
    destructor Destroy; override;
    procedure GetProgress(out Received, Total : Int64);
    procedure Cancel;
  end;

// Variants -----------------------------------------------------------------
function CrispVariantIsValid(const Variant : string) : Boolean;
function CrispVariantZipName(const Variant : string) : string;
function CrispVariantUrl(const Variant : string) : string;
function CrispVariantSha256(const Variant : string) : string;
// Subtitle Edit's build key, e.g. CrispAsr.Windows.Cpu
function CrispVariantKey(const Variant : string) : string;
function CrispVariantFromKey(const Key : string) : string;
// e.g. "CPU - Standard"
function CrispVariantDisplayName(const Variant : string) : string;

// The build in a folder: from the .installed.sha256 file ('' = unknown).
function CrispReadSidecarVariant(const Folder : string) : string;
procedure CrispWriteSidecar(const Folder, Variant : string);
// The build to offer by default: the ini, then the folder's sidecar, then cpu.
function CrispDefaultVariant(const IniFilename, Folder : string) : string;
procedure CrispSaveVariant(const IniFilename, Variant : string);

// Hardware -----------------------------------------------------------------
// CPUID + XGETBV: the processor has AVX2 and Windows lets programs use it.
function CrispCpuAvx2State : TCrispAvx2State;
// vulkan-1.dll in the Windows system folder (installed by the graphics
// driver). Theory, as in SE's VulkanHelper: its presence is the hint only.
function CrispVulkanInstalled : Boolean;

// Versions -----------------------------------------------------------------
// < 0, 0, > 0 as A < B, A = B, A > B ("0.8.48" < "0.8.50").
function CrispCompareVersions(const A, B : string) : Integer;

// Files ----------------------------------------------------------------------
// Unpacks the CrispASR zip into Folder. Works whether the zip holds the
// files at its root or inside a subfolder; the models folder is untouched.
function CrispExtractEngine(const ZipFile, Folder : string; out ErrorText : string) : Boolean;
// e.g. "12.3 MB"
function CrispFormatMB(Bytes : Int64) : string;

implementation

uses
  System.IniFiles, System.Hash, System.IOUtils, System.Types, System.Zip,
  System.Net.HttpClient, System.Net.URLClient, CrispASRUnit;

const
  VARIANT_SHA256 : array[0..4] of string = (
    '03565a3c60249ead81b6934f719af3ef09f48d28121d4231490db1c43522c53e',  // cpu
    '4f5d6ef087a6bd6ba5d88fcecb4485320a88c7b762aee1a4b856350484f39ba7',  // cpu-legacy
    'ac6fbfd527d782d7b999a135721dd131d76b18016283256c842b8f12411b1978',  // vulkan
    'a65777ec0149114f54546a3b6b146059b744ae7b9024b35e30e29fcff8729da0',  // cuda (12)
    'f26ded177372f584f87f2644340d94ece7346ce7b7b8bc4c068a09333bd6b120'); // cuda13
  VARIANT_KEYS : array[0..4] of string = (
    'CrispAsr.Windows.Cpu', 'CrispAsr.Windows.CpuLegacy',
    'CrispAsr.Windows.Vulkan', 'CrispAsr.Windows.Cuda',
    'CrispAsr.Windows.Cuda13');
  VARIANT_NAMES : array[0..4] of string = (
    'CPU - Standard', 'CPU - Legacy', 'Vulkan (GPU)', 'CUDA 12 (NVIDIA)',
    'CUDA 13 (NVIDIA)');

function VariantIndex(const Variant : string) : Integer;
var i : Integer;
begin
  for i := Low(CRISPASR_VARIANTS) to High(CRISPASR_VARIANTS) do
    if SameText(CRISPASR_VARIANTS[i], Variant) then
      Exit(i);
  Result := -1;
end;

function CrispVariantIsValid(const Variant : string) : Boolean;
begin
  Result := VariantIndex(Variant) >= 0;
end;

function CrispVariantZipName(const Variant : string) : string;
begin
  Result := 'crispasr-windows-x86_64-' + LowerCase(Variant) + '.zip';
end;

function CrispVariantUrl(const Variant : string) : string;
begin
  Result := CRISPASR_RELEASE_URL + CrispVariantZipName(Variant);
end;

function CrispVariantSha256(const Variant : string) : string;
var i : Integer;
begin
  i := VariantIndex(Variant);
  if i >= 0 then Result := VARIANT_SHA256[i] else Result := '';
end;

function CrispVariantKey(const Variant : string) : string;
var i : Integer;
begin
  i := VariantIndex(Variant);
  if i >= 0 then Result := VARIANT_KEYS[i] else Result := '';
end;

function CrispVariantFromKey(const Key : string) : string;
var i : Integer;
begin
  for i := Low(VARIANT_KEYS) to High(VARIANT_KEYS) do
    if SameText(VARIANT_KEYS[i], Trim(Key)) then
      Exit(CRISPASR_VARIANTS[i]);
  Result := '';
end;

function CrispVariantDisplayName(const Variant : string) : string;
var i : Integer;
begin
  i := VariantIndex(Variant);
  if i >= 0 then Result := VARIANT_NAMES[i] else Result := Variant;
end;

//------------------------------------------------------------------------------

function CrispReadSidecarVariant(const Folder : string) : string;
var L : TStringList;
    FileName : string;
begin
  Result := '';
  if Folder = '' then
    Exit;
  FileName := IncludeTrailingPathDelimiter(Folder) + CRISPASR_SIDECAR_NAME;
  if not FileExists(FileName) then
    Exit;
  L := TStringList.Create;
  try
    try
      L.LoadFromFile(FileName);
      if L.Count >= 1 then
        Result := CrispVariantFromKey(L[0]);
    except
      Result := '';
    end;
  finally
    L.Free;
  end;
end;

procedure CrispWriteSidecar(const Folder, Variant : string);
var L : TStringList;
begin
  if CrispVariantKey(Variant) = '' then
    Exit;
  L := TStringList.Create;
  try
    L.Add(CrispVariantKey(Variant));
    L.Add(CrispVariantSha256(Variant));
    try
      L.SaveToFile(IncludeTrailingPathDelimiter(Folder) + CRISPASR_SIDECAR_NAME,
        TEncoding.ASCII);
    except
      // best effort, as in Subtitle Edit: it only helps recognise the build
    end;
  finally
    L.Free;
  end;
end;

function CrispDefaultVariant(const IniFilename, Folder : string) : string;
var Ini : TIniFile;
begin
  Result := '';
  if (IniFilename <> '') and FileExists(IniFilename) then
  begin
    Ini := TIniFile.Create(IniFilename);
    try
      Result := Ini.ReadString(CRISPASR_INI_SECTION, CRISPASR_INI_VARIANT, '');
    finally
      Ini.Free;
    end;
  end;
  if not CrispVariantIsValid(Result) then
    Result := CrispReadSidecarVariant(Folder);
  if not CrispVariantIsValid(Result) then
    Result := 'cpu';
end;

procedure CrispSaveVariant(const IniFilename, Variant : string);
var Ini : TIniFile;
begin
  Ini := TIniFile.Create(IniFilename);
  try
    Ini.WriteString(CRISPASR_INI_SECTION, CRISPASR_INI_VARIANT, Variant);
  finally
    Ini.Free;
  end;
end;

//------------------------------------------------------------------------------
// Hardware

type
  TCpuidRegs = record
    EAX, EBX, ECX, EDX : Cardinal;
  end;

{$IFDEF CPUX86}
procedure GetCpuid(Leaf, SubLeaf : Cardinal; var R : TCpuidRegs);
asm
  // register convention: EAX = Leaf, EDX = SubLeaf, ECX = @R
  push ebx
  push edi
  mov edi, ecx
  mov ecx, edx
  cpuid
  mov [edi], eax
  mov [edi + 4], ebx
  mov [edi + 8], ecx
  mov [edi + 12], edx
  pop edi
  pop ebx
end;

function GetXCR0Low : Cardinal;
asm
  xor ecx, ecx
  db $0F, $01, $D0 // xgetbv: EDX:EAX = XCR0
end;
{$ENDIF}

function CrispCpuAvx2State : TCrispAvx2State;
{$IFDEF CPUX86}
var R : TCpuidRegs;
    MaxLeaf : Cardinal;
begin
  Result := avx2Unknown;
  try
    GetCpuid(0, 0, R);
    MaxLeaf := R.EAX;
    if MaxLeaf < 7 then
      Exit(avx2No);
    GetCpuid(1, 0, R);
    // ECX bit 27 = OSXSAVE, bit 28 = AVX
    if (R.ECX and (1 shl 27) = 0) or (R.ECX and (1 shl 28) = 0) then
      Exit(avx2No);
    // Windows saves the AVX registers (XMM and YMM state)
    if (GetXCR0Low and 6) <> 6 then
      Exit(avx2No);
    GetCpuid(7, 0, R);
    // EBX bit 5 = AVX2
    if (R.EBX and (1 shl 5)) <> 0 then
      Result := avx2Yes
    else
      Result := avx2No;
  except
    Result := avx2Unknown;
  end;
end;
{$ELSE}
begin
  Result := avx2Unknown;
end;
{$ENDIF}

function CrispVulkanInstalled : Boolean;
var Buf : array[0..MAX_PATH] of Char;
    Win : string;
begin
  FillChar(Buf, SizeOf(Buf), 0);
  GetWindowsDirectory(Buf, MAX_PATH);
  Win := IncludeTrailingPathDelimiter(string(Buf));
  // Sysnative = the real System32 as seen from a 32-bit program like VSS.
  Result := FileExists(Win + 'Sysnative\vulkan-1.dll') or
    FileExists(Win + 'System32\vulkan-1.dll');
end;

//------------------------------------------------------------------------------

function CrispCompareVersions(const A, B : string) : Integer;
var PA, PB : TArray<string>;
    i, NA, NB : Integer;
begin
  PA := A.Split(['.']);
  PB := B.Split(['.']);
  i := 0;
  while (i < Length(PA)) or (i < Length(PB)) do
  begin
    NA := 0;
    NB := 0;
    if i < Length(PA) then NA := StrToIntDef(PA[i], 0);
    if i < Length(PB) then NB := StrToIntDef(PB[i], 0);
    if NA <> NB then
      Exit(NA - NB);
    Inc(i);
  end;
  Result := 0;
end;

function CrispFormatMB(Bytes : Int64) : string;
begin
  Result := Format('%.1f MB', [Bytes / 1000000.0], TFormatSettings.Invariant);
end;

//------------------------------------------------------------------------------
// Unpacking

function MoveTree(const Src, Dest : string; out ErrorText : string) : Boolean;
var F, D, Target : string;
begin
  Result := True;
  ForceDirectories(Dest);
  for F in TDirectory.GetFiles(Src) do
  begin
    Target := IncludeTrailingPathDelimiter(Dest) + ExtractFileName(F);
    if FileExists(Target) and not DeleteFile(Target) then
    begin
      ErrorText := 'Could not replace ' + Target + ' (is it in use?).';
      Exit(False);
    end;
    if not RenameFile(F, Target) then
    begin
      ErrorText := 'Could not write ' + Target + '.';
      Exit(False);
    end;
  end;
  for D in TDirectory.GetDirectories(Src) do
    if not MoveTree(D, IncludeTrailingPathDelimiter(Dest) + ExtractFileName(D),
      ErrorText) then
      Exit(False);
end;

function CrispExtractEngine(const ZipFile, Folder : string; out ErrorText : string) : Boolean;
var Tmp, Src : string;
    Found : TStringDynArray;
begin
  Result := False;
  ErrorText := '';
  Tmp := IncludeTrailingPathDelimiter(Folder) + '_vss_extract';
  try
    if DirectoryExists(Tmp) then
      TDirectory.Delete(Tmp, True);
    TZipFile.ExtractZipFile(ZipFile, Tmp);
    Found := TDirectory.GetFiles(Tmp, CRISPASR_EXE_NAME, TSearchOption.soAllDirectories);
    if Length(Found) = 0 then
    begin
      ErrorText := CRISPASR_EXE_NAME + ' was not found in the downloaded archive.';
      Exit;
    end;
    Src := ExtractFileDir(Found[0]);
    Result := MoveTree(Src, ExcludeTrailingPathDelimiter(Folder), ErrorText);
  except
    on E : Exception do
    begin
      ErrorText := 'Could not unpack the archive: ' + E.Message;
      Result := False;
    end;
  end;
  try
    if DirectoryExists(Tmp) then
      TDirectory.Delete(Tmp, True);
  except
    // leftovers do no harm
  end;
end;

//------------------------------------------------------------------------------
// Download thread

function FileSha256(const FileName : string) : string;
var H : THashSHA2;
    S : TFileStream;
    Buf : TBytes;
    n : Integer;
begin
  H := THashSHA2.Create(THashSHA2.TSHA2Version.SHA256);
  SetLength(Buf, 1024 * 1024);
  S := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
  try
    repeat
      n := S.Read(Buf[0], Length(Buf));
      if n > 0 then
        H.Update(Buf[0], n);
    until n <= 0;
  finally
    S.Free;
  end;
  Result := LowerCase(H.HashAsString);
end;

function FileSize64(const FileName : string) : Int64;
var Data : TWin32FileAttributeData;
begin
  Result := -1;
  if GetFileAttributesEx(PChar(FileName), GetFileExInfoStandard, @Data) then
    Result := (Int64(Data.nFileSizeHigh) shl 32) or Int64(Data.nFileSizeLow);
end;

constructor TCrispDownloadThread.Create(const AURL, ADestFile, ASha256 : string);
begin
  inherited Create(True); // started by the window
  FreeOnTerminate := False;
  FLock := TCriticalSection.Create;
  FURL := AURL;
  FDestFile := ADestFile;
  FSha256 := ASha256;
end;

destructor TCrispDownloadThread.Destroy;
begin
  FLock.Free;
  inherited;
end;

procedure TCrispDownloadThread.GetProgress(out Received, Total : Int64);
begin
  FLock.Enter;
  try
    Received := FReceived;
    Total := FTotal;
  finally
    FLock.Leave;
  end;
end;

procedure TCrispDownloadThread.Cancel;
begin
  FCancelRequested := True;
end;

procedure TCrispDownloadThread.ReceiveData(const Sender : TObject;
  AContentLength : Int64; AReadCount : Int64; var AAbort : Boolean);
var FreeAvail, TotalBytes : Int64;
begin
  FLock.Enter;
  try
    FReceived := AReadCount;
    FTotal := AContentLength;
  finally
    FLock.Leave;
  end;
  // Enough room for the whole file? Checked once, when the size is known.
  if (not FSpaceChecked) and (AContentLength > 0) then
  begin
    FSpaceChecked := True;
    if GetDiskFreeSpaceEx(PChar(ExtractFilePath(FDestFile)), FreeAvail,
      TotalBytes, nil) and (FreeAvail < AContentLength + 50 * 1000 * 1000) then
      FNoSpace := True;
  end;
  AAbort := FCancelRequested or FNoSpace;
end;

procedure TCrispDownloadThread.Execute;
var Http : THTTPClient;
    Resp : IHTTPResponse;
    FS : TFileStream;
    Part : string;
    Size, Expected : Int64;
begin
  Succeeded := False;
  Cancelled := False;
  ErrorText := '';
  Part := FDestFile + '.part';
  try
  try
    if FileExists(Part) then
      DeleteFile(Part);
    Resp := nil;
    Http := THTTPClient.Create;
    try
      Http.HandleRedirects := True; // GitHub and Hugging Face redirect
      Http.UserAgent := 'VisualSubSync';
      Http.OnReceiveData := ReceiveData;
      FS := TFileStream.Create(Part, fmCreate);
      try
        try
          Resp := Http.Get(FURL, FS);
        except
          // an abort (Cancel / no room) may raise; handled below
          if not (FCancelRequested or FNoSpace) then
            raise;
        end;
      finally
        FS.Free;
      end;
    finally
      Http.Free;
    end;

    if FCancelRequested then
    begin
      Cancelled := True;
      Exit;
    end;
    if FNoSpace then
    begin
      ErrorText := 'There is not enough free disk space for this download.';
      Exit;
    end;
    if (Resp = nil) or (Resp.StatusCode <> 200) then
    begin
      if Resp <> nil then
        ErrorText := Format('The server answered %d %s.', [Resp.StatusCode, Resp.StatusText])
      else
        ErrorText := 'No answer from the server.';
      Exit;
    end;

    // Complete? (the server's size)
    Size := FileSize64(Part);
    FLock.Enter;
    try
      Expected := FTotal;
    finally
      FLock.Leave;
    end;
    if (Expected > 0) and (Size <> Expected) then
    begin
      ErrorText := Format('The download is incomplete (%s of %s).',
        [CrispFormatMB(Size), CrispFormatMB(Expected)]);
      Exit;
    end;
    if Size <= 0 then
    begin
      ErrorText := 'The downloaded file is empty.';
      Exit;
    end;

    // Unchanged? (the published SHA-256)
    if (FSha256 <> '') and not SameText(FileSha256(Part), FSha256) then
    begin
      ErrorText := 'The downloaded file does not match its published SHA-256 ' +
        'checksum, so it was not used.';
      Exit;
    end;

    if FileExists(FDestFile) and not DeleteFile(FDestFile) then
    begin
      ErrorText := 'Could not replace ' + FDestFile + ' (is it in use?).';
      Exit;
    end;
    if not RenameFile(Part, FDestFile) then
    begin
      ErrorText := 'Could not write ' + FDestFile + '.';
      Exit;
    end;
    Succeeded := True;
  except
    on E : Exception do
      ErrorText := E.Message;
  end;
  finally
    // Never keep a partial file (also after an Exit above).
    if (not Succeeded) and FileExists(Part) then
      DeleteFile(Part);
  end;
end;

end.
