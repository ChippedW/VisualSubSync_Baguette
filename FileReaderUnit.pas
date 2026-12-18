unit FileReaderUnit;

interface

uses SysUtils, Classes;

type
  TFileReader = class
  private
    FFileHandle : THandle;
    FPos : Int64;       // the reading position
    FBuf : TBytes;      // a copy of the file from FBufPos
    FBufPos : Int64;
    FBufLen : Integer;
  public
    constructor Create(const Filename : WideString);
    destructor Destroy; override;
    function Read(var Buffer; const Count: Longint) : Longint;
    function Seek(const Offset: Int64; const Origin: TSeekOrigin): Int64;
    function Tell : Int64;
    function Size : Int64;
  end;

implementation

uses Windows;

const
  BUF_SIZE = 256 * 1024;
  JUMP_SIZE = 4 * 1024;

// =============================================================================


constructor TFileReader.Create(const Filename : WideString);
begin
  FFileHandle := CreateFileW(PWideChar(Filename), GENERIC_READ,
    FILE_SHARE_READ+FILE_SHARE_WRITE, nil, OPEN_EXISTING, 0, 0);

  if FFileHandle = INVALID_HANDLE_VALUE then
    raise Exception.CreateFmt('Can''t open file %s',[Filename]);
  SetLength(FBuf, BUF_SIZE);
end;

// -----------------------------------------------------------------------------

// FIX (1.0.0): read through a buffer. The readers of MKV, MP4 and FLV files ask
// for a few bytes at a time, often one: each was a request to the disk. On a
// network share, each is an answer to wait for: minutes for the keyframes of a
// big MKV (VSS frozen meanwhile). The position is kept here, not by Windows.
function TFileReader.Read(var Buffer; const Count: Longint) : Longint;
var P : PByte;
    Left, Part : Integer;
    Got : DWORD;

  function ReadHere(var Dest; Len : DWORD) : Boolean;
  var Where : Int64;
  begin
    Got := 0;
    Result := SetFilePointerEx(FFileHandle, FPos, @Where, FILE_BEGIN) and
      ReadFile(FFileHandle, Dest, Len, Got, nil) and (Got > 0);
  end;

begin
  Result := 0;
  P := @Buffer;
  Left := Count;
  while Left > 0 do
  begin
    if (FPos >= FBufPos) and (FPos < FBufPos + FBufLen) then
    begin
      Part := Integer(FBufPos + FBufLen - FPos);
      if Part > Left then
        Part := Left;
      Move(FBuf[Integer(FPos - FBufPos)], P^, Part);
    end
    else if Left >= BUF_SIZE then
    begin
      if not ReadHere(P^, Left) then
        Exit;
      Part := Got;
    end
    else
    begin
      // after a jump, little is read: the next one may be far away too
      if (FBufLen > 0) and (FPos = FBufPos + FBufLen) then
        Part := BUF_SIZE
      else
        Part := JUMP_SIZE;
      if Part < Left then
        Part := BUF_SIZE;
      FBufLen := 0;
      if not ReadHere(FBuf[0], Part) then
        Exit;
      FBufPos := FPos;
      FBufLen := Got;
      Continue;
    end;
    Inc(P, Part);
    Inc(FPos, Part);
    Inc(Result, Part);
    Dec(Left, Part);
  end;
end;

// -----------------------------------------------------------------------------

function TFileReader.Seek(const Offset: Int64; const Origin: TSeekOrigin): Int64;
var NewPos : Int64;
begin
  case Origin of
    soCurrent: NewPos := FPos + Offset;
    soEnd: NewPos := Size + Offset;
  else
    NewPos := Offset;
  end;
  if NewPos < 0 then
    Exit(-1);
  FPos := NewPos;
  Result := FPos;
end;

// -----------------------------------------------------------------------------

function TFileReader.Tell : Int64;
begin
  Result := FPos;
end;

// -----------------------------------------------------------------------------

function TFileReader.Size : Int64;
var
  FileSize: array[0..1] of Cardinal absolute Result;
begin
  Result := -1;
  FileSize[0] := GetFileSize(FFileHandle, @FileSize[1]);
  if (FileSize[0] = INVALID_HANDLE_VALUE) then
    Result := -1;
end;

// -----------------------------------------------------------------------------

destructor TFileReader.Destroy;
begin
  if (FFileHandle <> INVALID_HANDLE_VALUE) then
    CloseHandle(FFileHandle);
  FFileHandle := INVALID_HANDLE_VALUE;
end;

// =============================================================================


end.
