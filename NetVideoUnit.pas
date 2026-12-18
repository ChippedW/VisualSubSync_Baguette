// -----------------------------------------------------------------------------
//  VisualSubSync
// -----------------------------------------------------------------------------
//  This Program is free software; you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation; either version 2, or (at your option)
//  any later version.
//
//  This Program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with GNU Make; see the file COPYING.  If not, write to
//  the Free Software Foundation, 675 Mass Ave, Cambridge, MA 02139, USA.
//  http://www.gnu.org/copyleft/gpl.html
// -----------------------------------------------------------------------------
// VisualSubSync_Baguette 1.0.0: a video on a network share, read faster.
//
// ffmpeg reads a file 32 KB at a time, one request after the other: on a
// network share, most of the time goes in waiting for the answers. And to get
// the sound of an MKV, it reads the whole video. Here VSS reads the MKV
// itself and gives it to ffmpeg through its standard input ("-i pipe:0"):
//  - the whole file, in blocks of 1 MB, 4 at a time; or
//  - for the sound of a big video (25 Mbit/s or more): only the header and
//    the blocks of the audio track; the pictures are jumped over.
// Only for an MKV / WebM on a network drive. When anything goes wrong, Failed
// is True and the caller runs ffmpeg on the file itself, as before.

unit NetVideoUnit;

interface

uses Windows, SysUtils, Classes;

const
  NET_OFF = -2;         // AudioTrack: ffmpeg reads the file itself
  NET_WHOLE_VIDEO = -1; // AudioTrack: every track is needed

type
  TNetVideoFeed = class
  private
    FFileName : string;
    FAudioTrack : Integer;
    FPipeRead, FPipeWrite : THandle;
    FWriter : TThread;
    FReaders : array of TThread;
    FStop, FFailed, FJumped : Boolean;
    FLock : TObject;
    FSize : Int64;
    FNextRead, FNextWrite : Int64;
    FPos : Int64; // where the reading of the file is (GetPercent)
    FSlot : array of TBytes;
    FSlotLen : array of Integer;  // -1: not read yet
    function GetFailed : Boolean;
    function GetPercent : Integer;
    function Send(const Buf; Len : Integer) : Boolean;
    procedure ReadBlocks;
    procedure SendWhole;
    function SendAudio : Boolean;
    procedure Write;
  public
    // AudioTrack: the audio track wanted (0 = the first one), or NET_WHOLE_VIDEO
    constructor Create(const FileName : string; AudioTrack : Integer);
    destructor Destroy; override;
    // After CreateProcess, whether it worked or not
    procedure Start;
    // For StartupInfo.hStdInput (the handle is inheritable)
    property StdInput : THandle read FPipeRead;
    // The file could not be read to its end. Call it once ffmpeg has ended.
    property Failed : Boolean read GetFailed;
    property Jumped : Boolean read FJumped;
    // How much of the file is read
    property Percent : Integer read GetPercent;
  end;

// Is this video on a network drive, in a container that can be piped?
function NetVideoWanted(const FileName : string) : Boolean;

// Windows slows down programs with no window, and those of a window behind
// the others ("efficiency mode"): up to 14 times slower. Full speed for the
// programs VSS starts and waits for. Nothing on a Windows that cannot do it.
procedure FullSpeed(Process : THandle);

// Tests only: 1 = as if every file were on the network, 2 = and always jump,
// 3 = and the read stops halfway.
var NetVideoTest : Integer = 0;

implementation

const
  BLOCK = 1024 * 1024;
  READERS = 4;
  SLOTS = 16;
  JUMP_BYTES_PER_SEC = 25000000 div 8;

function CancelSynchronousIo(hThread : THandle) : BOOL; stdcall; external kernel32;
function GetFileSizeEx(hFile: THandle; var FileSize: Int64): BOOL; stdcall;
  external kernel32;

procedure FullSpeed(Process : THandle);
type
  TPowerThrottling = record Version, ControlMask, StateMask : ULONG; end;
  TSetProcessInformation = function(hProcess : THandle; InfoClass : Integer; Info : Pointer;
    Size : DWORD) : BOOL; stdcall;
const
  ProcessPowerThrottling = 4;
var P : TSetProcessInformation;
    T : TPowerThrottling;
begin
  @P := GetProcAddress(GetModuleHandle(kernel32), 'SetProcessInformation');
  if not Assigned(P) then
    Exit;
  T.Version := 1;
  T.ControlMask := 1; // execution speed: decided here...
  T.StateMask := 0;   // ... not slowed down
  P(Process, ProcessPowerThrottling, @T, SizeOf(T));
end;

function NetVideoWanted(const FileName : string) : Boolean;
var Ext, Root : string;
begin
  Ext := LowerCase(ExtractFileExt(FileName));
  Result := (Ext = '.mkv') or (Ext = '.webm');
  if NetVideoTest < 0 then
    Result := False;
  if (not Result) or (NetVideoTest > 0) then
    Exit;
  Root := ExtractFileDrive(ExpandFileName(FileName));
  Result := (Root <> '') and (GetDriveType(PChar(IncludeTrailingPathDelimiter(Root))) = DRIVE_REMOTE);
end;

function OpenVideo(const FileName : string) : THandle;
begin
  Result := CreateFile(PChar(FileName), GENERIC_READ,
    FILE_SHARE_READ or FILE_SHARE_WRITE or FILE_SHARE_DELETE, nil, OPEN_EXISTING,
    FILE_ATTRIBUTE_NORMAL, 0);
end;

// Len bytes at Pos (fewer only at the end of the file); -1 = error
function ReadAt(F : THandle; Pos : Int64; var Buf; Len : Integer) : Integer;
var Got : DWORD;
    P : PByte;
begin
  Result := 0;
  P := @Buf;
  if not SetFilePointerEx(F, Pos, nil, FILE_BEGIN) then
    Exit(-1);
  while Result < Len do
  begin
    if not ReadFile(F, P^, Len - Result, Got, nil) then
      Exit(-1);
    if Got = 0 then
      Exit;
    Inc(P, Got);
    Inc(Result, Integer(Got));
  end;
end;

//------------------------------------------------------------------------------

constructor TNetVideoFeed.Create(const FileName : string; AudioTrack : Integer);
var SA : TSecurityAttributes;
begin
  inherited Create;
  FFileName := FileName;
  FAudioTrack := AudioTrack;
  FLock := TObject.Create;
  SA.nLength := SizeOf(SA);
  SA.lpSecurityDescriptor := nil;
  SA.bInheritHandle := True;
  if not CreatePipe(FPipeRead, FPipeWrite, @SA, BLOCK) then
    RaiseLastOSError;
  // not for ffmpeg: it would never see the end of the file
  SetHandleInformation(FPipeWrite, HANDLE_FLAG_INHERIT, 0);
end;

procedure TNetVideoFeed.Start;
begin
  // ours is closed: writing fails as soon as ffmpeg has ended
  CloseHandle(FPipeRead);
  FPipeRead := 0;
  FWriter := TThread.CreateAnonymousThread(Write);
  FWriter.FreeOnTerminate := False;
  FWriter.Start;
end;

destructor TNetVideoFeed.Destroy;
var i : Integer;
begin
  if Assigned(FLock) then
  begin
    TMonitor.Enter(FLock);
    FStop := True;
    TMonitor.PulseAll(FLock);
    TMonitor.Exit(FLock);
  end;
  if FPipeRead <> 0 then
    CloseHandle(FPipeRead);
  if Assigned(FWriter) then
  begin
    // ffmpeg has ended, so its write has failed; should another program still
    // hold the pipe, the write is stopped
    while WaitForSingleObject(FWriter.Handle, 300) = WAIT_TIMEOUT do
      CancelSynchronousIo(FWriter.Handle);
    FWriter.Free;
  end;
  for i := 0 to High(FReaders) do
  begin
    FReaders[i].WaitFor;
    FReaders[i].Free;
  end;
  if FPipeWrite <> 0 then
    CloseHandle(FPipeWrite);
  FLock.Free;
  inherited;
end;

function TNetVideoFeed.GetPercent : Integer;
begin
  Result := 0;
  if FSize > 0 then
    Result := Integer(FPos * 100 div FSize);
end;

function TNetVideoFeed.GetFailed : Boolean;
begin
  if Assigned(FWriter) then
    FWriter.WaitFor;
  Result := FFailed;
end;

// False: ffmpeg has ended, or FStop
function TNetVideoFeed.Send(const Buf; Len : Integer) : Boolean;
var Done : DWORD;
    P : PByte;
begin
  P := @Buf;
  while (Len > 0) and not FStop do
  begin
    if not WriteFile(FPipeWrite, P^, Len, Done, nil) then
      Exit(False);
    Inc(P, Done);
    Dec(Len, Integer(Done));
  end;
  Result := not FStop;
end;

procedure TNetVideoFeed.Write;
var F : THandle;
    Whole : Boolean;
begin
  try
    F := OpenVideo(FFileName);
    if F = INVALID_HANDLE_VALUE then
    begin
      FFailed := True;
      Exit;
    end;
    if not GetFileSizeEx(F, FSize) then
      FFailed := True;
    CloseHandle(F);
    Whole := True;
    if (not FFailed) and (FAudioTrack >= 0) then
      Whole := not SendAudio;
    if Whole and not FFailed then
      SendWhole;
  except
    FFailed := True;
  end;
  // the end of the file, for ffmpeg
  CloseHandle(FPipeWrite);
  FPipeWrite := 0;
end;

//------------------------------------------------------------------------------
// The whole file: READERS threads read the next blocks, sent in order

procedure TNetVideoFeed.ReadBlocks;
var F : THandle;
    Idx : Int64;
    S, Got, Try_ : Integer;
begin
  F := OpenVideo(FFileName);
  try
    while True do
    begin
      TMonitor.Enter(FLock);
      try
        while (not FStop) and (FNextRead - FNextWrite >= SLOTS) do
          TMonitor.Wait(FLock, INFINITE);
        if FStop or (FNextRead * BLOCK >= FSize) then
          Exit;
        Idx := FNextRead;
        Inc(FNextRead);
      finally
        TMonitor.Exit(FLock);
      end;
      S := Idx mod SLOTS;
      Got := -1;
      for Try_ := 1 to 3 do
      begin
        if F <> INVALID_HANDLE_VALUE then
          Got := ReadAt(F, Idx * BLOCK, FSlot[S][0], BLOCK);
        if (Got >= 0) or FStop then
          Break;
        Sleep(500);
        if F <> INVALID_HANDLE_VALUE then
          CloseHandle(F);
        F := OpenVideo(FFileName);
      end;
      TMonitor.Enter(FLock);
      FSlotLen[S] := Got;
      if Got < 0 then
        FSlotLen[S] := 0; // shorter than the file: SendWhole sees it
      TMonitor.PulseAll(FLock);
      TMonitor.Exit(FLock);
    end;
  finally
    if F <> INVALID_HANDLE_VALUE then
      CloseHandle(F);
  end;
end;

procedure TNetVideoFeed.SendWhole;
var i, S, Len, Want : Integer;
begin
  SetLength(FSlot, SLOTS);
  SetLength(FSlotLen, SLOTS);
  for i := 0 to SLOTS - 1 do
  begin
    SetLength(FSlot[i], BLOCK);
    FSlotLen[i] := -1;
  end;
  SetLength(FReaders, READERS);
  for i := 0 to READERS - 1 do
  begin
    FReaders[i] := TThread.CreateAnonymousThread(ReadBlocks);
    FReaders[i].FreeOnTerminate := False;
    FReaders[i].Start;
  end;
  try
    while FNextWrite * BLOCK < FSize do
    begin
      S := FNextWrite mod SLOTS;
      TMonitor.Enter(FLock);
      try
        while (not FStop) and (FSlotLen[S] < 0) do
          TMonitor.Wait(FLock, INFINITE);
        if FStop then
          Exit;
        Len := FSlotLen[S];
      finally
        TMonitor.Exit(FLock);
      end;
      Want := BLOCK;
      if FSize - FNextWrite * BLOCK < Want then
        Want := Integer(FSize - FNextWrite * BLOCK);
      if (Len < Want) or ((NetVideoTest = 3) and (FNextWrite * BLOCK > FSize div 2)) then
      begin
        FFailed := True;
        Exit;
      end;
      if not Send(FSlot[S][0], Want) then
        Exit; // ffmpeg has ended: its exit code says the rest
      TMonitor.Enter(FLock);
      FSlotLen[S] := -1;
      Inc(FNextWrite);
      FPos := FNextWrite * BLOCK;
      if FPos > FSize then
        FPos := FSize;
      TMonitor.PulseAll(FLock);
      TMonitor.Exit(FLock);
    end;
  finally
    TMonitor.Enter(FLock);
    FStop := True;
    TMonitor.PulseAll(FLock);
    TMonitor.Exit(FLock);
  end;
end;

//------------------------------------------------------------------------------
// The sound only. An MKV is a tree of elements (id, size, content): the
// header (Info, Tracks) is sent as it is, then each Cluster with its time and
// the blocks of the wanted track. The sizes of the Segment and of the
// Clusters, which change, are sent as "unknown", as in a live MKV.
// False: nothing was sent, the whole file has to be.

function TNetVideoFeed.SendAudio : Boolean;
const
  AHEAD = 8 * 1024;
  CLUSTER_ID : array[0..3] of Byte = ($1F, $43, $B6, $75);
  UNKNOWN : array[0..7] of Byte = ($01, $FF, $FF, $FF, $FF, $FF, $FF, $FF);
var
  F : THandle;
  Buf, Head : TBytes;
  BufPos, Pos, ElemStart, ClusterEnd, ElemEnd, SegEnd, Size, Dur : Int64;
  BufLen, HeadLen, Track : Integer;
  Id, Scale : Cardinal;
  Duration, Seconds : Double;
  Sent, SeenInfo, SeenTracks, Wanted : Boolean;

  procedure Need(Len : Integer);
  var Ask : Integer;
  begin
    if (Pos >= BufPos) and (Pos + Len <= BufPos + BufLen) then
      Exit;
    Ask := Len;
    if Ask < AHEAD then
      Ask := AHEAD;
    if Length(Buf) < Ask then
      SetLength(Buf, Ask);
    BufPos := Pos;
    BufLen := ReadAt(F, Pos, Buf[0], Ask);
    if BufLen < Len then
      raise EReadError.Create('MKV: the file could not be read');
  end;

  function B(At : Integer) : Byte;
  begin
    Result := Buf[Integer(Pos - BufPos) + At];
  end;

  // An id (kept whole) or a size (without its length mark; -1 = unknown)
  function VInt(IsId : Boolean) : Int64;
  var First, Mask : Byte;
      Len, i : Integer;
      AllOnes : Boolean;
  begin
    Need(1);
    First := B(0);
    Len := 1;
    Mask := $80;
    while (Len <= 8) and (First and Mask = 0) do
    begin
      Mask := Mask shr 1;
      Inc(Len);
    end;
    if (Len > 8) or (IsId and (Len > 4)) then
      raise EReadError.Create('MKV: not an element');
    Need(Len);
    if IsId then
      Result := First
    else
      Result := First and (Mask - 1);
    AllOnes := (First and (Mask - 1)) = Mask - 1;
    for i := 1 to Len - 1 do
    begin
      AllOnes := AllOnes and (B(i) = $FF);
      Result := (Result shl 8) or B(i);
    end;
    if AllOnes and not IsId then
      Result := -1;
    Inc(Pos, Len);
  end;

  procedure Element;
  begin
    ElemStart := Pos;
    Id := Cardinal(VInt(True));
    Size := VInt(False);
    ElemEnd := Pos + Size;
  end;

  function UInt(Len : Integer) : Int64;
  var i : Integer;
  begin
    Need(Len);
    Result := 0;
    for i := 0 to Len - 1 do
      Result := (Result shl 8) or B(i);
    Inc(Pos, Len);
  end;

  procedure AddHead(const Data; Len : Integer);
  begin
    if HeadLen + Len > Length(Head) then
      SetLength(Head, (HeadLen + Len) * 2);
    Move(Data, Head[HeadLen], Len);
    Inc(HeadLen, Len);
  end;

  // the element as it is in the file
  procedure CopyToHead;
  begin
    Pos := ElemStart;
    Need(Integer(ElemEnd - ElemStart));
    AddHead(Buf[Integer(Pos - BufPos)], Integer(ElemEnd - ElemStart));
  end;

  procedure ReadInfo(InfoEnd : Int64);
  var S4 : Single;
      I4 : Integer;
      D8 : Double;
      Id2 : Cardinal;
      Size2 : Int64;
  begin
    while Pos < InfoEnd do
    begin
      Id2 := Cardinal(VInt(True));
      Size2 := VInt(False);
      if (Id2 = $2AD7B1) and (Size2 <= 8) then
        Scale := Cardinal(UInt(Integer(Size2)))
      else if (Id2 = $4489) and (Size2 = 4) then
      begin
        I4 := Integer(UInt(4));
        Move(I4, S4, 4);
        Duration := S4;
      end
      else if (Id2 = $4489) and (Size2 = 8) then
      begin
        Dur := UInt(8);
        Move(Dur, D8, 8);
        Duration := D8;
      end
      else
        Inc(Pos, Size2);
    end;
  end;

  // Track := the number of the wanted audio track
  procedure ReadTracks(TracksEnd : Int64);
  var EntryEnd, Size2, Size3 : Int64;
      Id2 : Cardinal;
      Number, Kind, AudioIndex : Integer;
  begin
    AudioIndex := 0;
    while Pos < TracksEnd do
    begin
      Id2 := Cardinal(VInt(True));
      Size2 := VInt(False);
      EntryEnd := Pos + Size2;
      if Id2 = $AE then
      begin
        Number := -1;
        Kind := -1;
        while Pos < EntryEnd do
        begin
          Id2 := Cardinal(VInt(True));
          Size3 := VInt(False);
          if (Id2 = $D7) and (Size3 <= 4) then
            Number := Integer(UInt(Integer(Size3)))
          else if (Id2 = $83) and (Size3 <= 4) then
            Kind := Integer(UInt(Integer(Size3)))
          else
            Inc(Pos, Size3);
        end;
        if Kind = 2 then
        begin
          if AudioIndex = FAudioTrack then
            Track := Number;
          Inc(AudioIndex);
        end;
      end;
      Pos := EntryEnd;
    end;
  end;

begin
  Result := False;
  F := OpenVideo(FFileName);
  if F = INVALID_HANDLE_VALUE then
    Exit;
  Sent := False;
  try
    try
      Pos := 0; BufPos := 0; BufLen := 0; HeadLen := 0;
      Track := -1; Scale := 1000000; Duration := 0;
      SeenInfo := False; SeenTracks := False;
      Element;
      if (Id <> $1A45DFA3) or (Size < 0) or (Size > BLOCK) then
        Exit;
      CopyToHead;
      Pos := ElemEnd;
      Element;
      if Id <> $18538067 then
        Exit;
      SegEnd := FSize;
      if (Size >= 0) and (ElemEnd < SegEnd) then
        SegEnd := ElemEnd;
      AddHead(Buf[Integer(ElemStart - BufPos)], 4);
      AddHead(UNKNOWN, 8);

      while Pos < SegEnd do
      begin
        if FStop then
          Exit(True);
        Element;
        if Size < 0 then
        begin
          // a live MKV: too rare to be worth it
          if Sent then
            raise EReadError.Create('MKV: a size is unknown');
          Exit;
        end;
        if ElemEnd > FSize then
          raise EReadError.Create('MKV: cut file');
        if ((Id = $1549A966) or (Id = $1654AE6B)) and not Sent then
        begin
          if Size > 16 * BLOCK then
            Exit;
          CopyToHead;
          Pos := ElemEnd - Size;
          if Id = $1549A966 then
          begin
            ReadInfo(ElemEnd);
            SeenInfo := True;
          end
          else
          begin
            ReadTracks(ElemEnd);
            SeenTracks := True;
          end;
        end
        else if Id = $1F43B675 then
        begin
          if not Sent then
          begin
            Seconds := Duration * Scale / 1e9;
            if (not SeenInfo) or (not SeenTracks) or (Track < 0) or (Seconds <= 0) then
              Exit;
            if (FSize / Seconds < JUMP_BYTES_PER_SEC) and (NetVideoTest < 2) then
              Exit; // small pictures: reading everything is faster
            Sent := True;
            FJumped := True;
            if not Send(Head[0], HeadLen) then
              Exit(True);
          end;
          ClusterEnd := ElemEnd;
          HeadLen := 0;
          AddHead(CLUSTER_ID, 4);
          AddHead(UNKNOWN, 8);
          while Pos < ClusterEnd do
          begin
            Element;
            if (Size < 0) or (ElemEnd > ClusterEnd) then
              raise EReadError.Create('MKV: wrong cluster');
            Wanted := Id = $E7;
            if Id = $A3 then
              Wanted := VInt(False) = Track
            else if Id = $A0 then
            begin
              // the Block is the first element of its group, or nearly
              Dur := ElemEnd;
              while (Pos < Dur) and not Wanted do
              begin
                Id := Cardinal(VInt(True));
                Size := VInt(False);
                if Id = $A1 then
                begin
                  Wanted := VInt(False) = Track;
                  Break;
                end;
                Inc(Pos, Size);
              end;
              ElemEnd := Dur;
            end;
            if Wanted then
              CopyToHead;
            Pos := ElemEnd;
          end;
          if (NetVideoTest = 3) and (Pos > FSize div 2) then
            raise EReadError.Create('test');
          if not Send(Head[0], HeadLen) then
            Exit(True);
          ElemEnd := ClusterEnd;
          FPos := ClusterEnd;
        end;
        Pos := ElemEnd;
      end;
      Result := Sent;
    except
      // part of it is sent: the caller starts again with the file itself
      if Sent then
        FFailed := True;
      Result := Sent;
    end;
  finally
    CloseHandle(F);
  end;
end;

end.
