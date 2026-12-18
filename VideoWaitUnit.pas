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
// VisualSubSync_Baguette 1.0.0: what VSS needs to know of a video before it
// works on it (duration, frame rate, keyframes), read without freezing.
//
// MediaInfo reads tens of MB of a big MKV. On a network share this takes a
// second or more, and much longer when the disk behind it is asleep. VSS did
// it in its main thread, several times for the same video: the windows were
// frozen. Here it is read in another thread, once for each video; when it
// takes time, a small window says so, with a Cancel button.

unit VideoWaitUnit;

interface

uses Windows, SysUtils, Types;

type
  TVideoInfo = record
    DurationMs : Integer;   // 0: unknown
    FrameRate : Double;     // 0: unknown
    VideoStreams : Integer;
    CodecHint : string;
    KeyFrames : TIntegerDynArray; // only when asked
    HasKeyFrames : Boolean;
  end;

// Runs Proc in another thread and waits for it. After a moment, a window with
// Text and Cancel. False: cancelled (Proc goes on alone: it must only use
// what it captured), or an exception in Proc.
// Percent: shown after Text, when there is one.
function RunWaiting(const Proc : TProc; const Text : string; const Percent : TFunc<Integer> = nil) : Boolean;

// The MD5 checksum of a video. False: cancelled, or Error says why
function VideoMD5(const VideoFile : string; out MD5, Error : string) : Boolean;

// False: no such file, or cancelled (Cancelled tells which)
function ReadVideoInfo(const VideoFile : string; WithKeyFrames : Boolean;
  out Info : TVideoInfo; out Cancelled : Boolean) : Boolean;

// The same for one file: is it there? False: cancelled
function ReadVideoExists(const VideoFile : string; out Exists : Boolean) : Boolean;

// MediaInfo_Open, light for an MKV or MP4: their header is enough. By default
// MediaInfo also goes through the video until it has seen every track: over
// 1 GB for a video with many subtitle tracks.
procedure OpenMediaInfo(Handle : Cardinal; const VideoFile : WideString);

// Tests only: each read of a video takes this much longer
var VideoWaitTestMs : Integer = 0;

implementation

uses Classes, System.Hash, Forms, Controls, StdCtrls, ExtCtrls, ActiveX, MediaInfoDll, SceneChangeUnit;

const
  QUIET_MS = 400; // no window for less than that
  WAIT_TEXT = 'Reading the video... This can take a while when it is on a network drive ' +
    'or on a disk that was asleep.';

type
  IDone = interface
    function Handle : THandle;
    procedure Finish(AOk : Boolean);
    function Ok : Boolean;
  end;

  TDone = class(TInterfacedObject, IDone)
  private
    FEvent : THandle;
    FOk : Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function Handle : THandle;
    procedure Finish(AOk : Boolean);
    function Ok : Boolean;
  end;

  TWaitForm = class(TForm)
  private
    FDone : IDone;
    FText : TLabel;
    FPercent : TFunc<Integer>;
    procedure TimerTick(Sender : TObject);
  end;

constructor TDone.Create;
begin
  inherited Create;
  FEvent := CreateEvent(nil, True, False, nil);
end;

destructor TDone.Destroy;
begin
  CloseHandle(FEvent);
  inherited;
end;

function TDone.Handle : THandle;
begin
  Result := FEvent;
end;

procedure TDone.Finish(AOk : Boolean);
begin
  FOk := AOk;
  SetEvent(FEvent);
end;

function TDone.Ok : Boolean;
begin
  Result := FOk;
end;

procedure TWaitForm.TimerTick(Sender : TObject);
begin
  if WaitForSingleObject(FDone.Handle, 0) = WAIT_OBJECT_0 then
    ModalResult := mrOk
  else if Assigned(FPercent) then
    FText.Caption := FText.Hint + Format(' %d%%', [FPercent()]);
end;

// The thread keeps its own reference to Done and to what Proc captured: it
// can end long after the window was cancelled.
procedure StartThread(const Proc : TProc; const Done : IDone);
begin
  TThread.CreateAnonymousThread(
    procedure
    var Ok : Boolean;
    begin
      Ok := False;
      CoInitialize(nil); // AVIFile
      try
        try
          if VideoWaitTestMs > 0 then
            Sleep(VideoWaitTestMs);
          Proc();
          Ok := True;
        except
          // Ok stays False
        end;
      finally
        CoUninitialize;
        Done.Finish(Ok);
      end;
    end).Start;
end;

function RunWaiting(const Proc : TProc; const Text : string; const Percent : TFunc<Integer>) : Boolean;
var Done : IDone;
    Dlg : TWaitForm;
    Lbl : TLabel;
    Btn : TButton;
    Timer : TTimer;
begin
  if GetCurrentThreadId <> MainThreadID then
  begin
    Proc();
    Exit(True);
  end;
  Done := TDone.Create;
  StartThread(Proc, Done);
  if WaitForSingleObject(Done.Handle, QUIET_MS) <> WAIT_OBJECT_0 then
  begin
    Dlg := TWaitForm.CreateNew(nil);
    try
      Dlg.FDone := Done;
      Dlg.BorderStyle := bsDialog;
      Dlg.BorderIcons := [];
      Dlg.Caption := 'Please wait';
      Dlg.Position := poScreenCenter;
      Dlg.ClientWidth := 420;
      Lbl := TLabel.Create(Dlg);
      Lbl.Parent := Dlg;
      Lbl.WordWrap := True;
      Lbl.SetBounds(12, 12, 396, 16);
      Lbl.Caption := Text;
      Lbl.Hint := Text;
      Dlg.FText := Lbl;
      Dlg.FPercent := Percent;
      Btn := TButton.Create(Dlg);
      Btn.Parent := Dlg;
      Btn.SetBounds(170, Lbl.Top + Lbl.Height + 14, 80, 26);
      Btn.Caption := 'Cancel';
      Btn.Cancel := True;
      Btn.ModalResult := mrCancel;
      Dlg.ClientHeight := Btn.Top + Btn.Height + 12;
      Timer := TTimer.Create(Dlg);
      Timer.Interval := 50;
      Timer.OnTimer := Dlg.TimerTick;
      if Dlg.ShowModal <> mrOk then
        Exit(False);
    finally
      Dlg.Free;
    end;
  end;
  Result := Done.Ok;
end;

//------------------------------------------------------------------------------

var
  Lock : TObject;
  // the last video read: its name, its size and its date
  CacheKey : string;
  CacheInfo : TVideoInfo;

function FileKey(const VideoFile : string) : string;
var A : TWin32FileAttributeData;
begin
  Result := '';
  if GetFileAttributesEx(PChar(VideoFile), GetFileExInfoStandard, @A) and
     (A.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY = 0) then
    Result := Format('%s|%d|%d|%d|%d', [LowerCase(VideoFile), A.nFileSizeHigh, A.nFileSizeLow,
      A.ftLastWriteTime.dwHighDateTime, A.ftLastWriteTime.dwLowDateTime]);
end;

procedure OpenMediaInfo(Handle : Cardinal; const VideoFile : WideString);
var Ext : string;

  procedure Open(const Speed : WideString);
  begin
    MediaInfo_Option(Handle, PWideChar(WideString('ParseSpeed')), PWideChar(Speed));
    MediaInfo_Open(Handle, PWideChar(VideoFile));
  end;

  function Missing(Kind : TMIStreamKind; const Name : WideString) : Boolean;
  begin
    Result := string(MediaInfo_Get(Handle, Kind, 0, PWideChar(Name), Info_Text, Info_Name)) = '';
  end;

begin
  Ext := LowerCase(ExtractFileExt(VideoFile));
  if (Ext = '.mkv') or (Ext = '.mp4') then
  begin
    Open('0');
    if not (Missing(Stream_Video, 'StreamCount') or Missing(Stream_Video, 'Duration') or
            Missing(Stream_Video, 'FrameRate') or Missing(Stream_Video, 'Width')) then
      Exit;
    // something is not in the header: the whole analysis
    MediaInfo_Close(Handle);
  end;
  Open('0.5'); // MediaInfo's default
end;

procedure AskMediaInfo(const VideoFile : string; var Info : TVideoInfo);
var H : Cardinal;

  function Get(Kind : TMIStreamKind; const Name : string) : string;
  begin
    Result := MediaInfo_Get(H, Kind, 0, PWideChar(WideString(Name)), Info_Text, Info_Name);
  end;

  function Number(const S : string) : Double;
  begin
    Result := StrToFloatDef(S, 0, TFormatSettings.Invariant);
  end;

begin
  if MediaInfoDLL_Load('MediaInfo.dll') <> True then
    Exit;
  H := MediaInfo_New();
  try
    OpenMediaInfo(H, VideoFile);
    Info.DurationMs := Round(Number(Get(Stream_Video, 'Duration')));
    if Info.DurationMs <= 0 then
      Info.DurationMs := Round(Number(Get(Stream_Audio, 'Duration')));
    Info.FrameRate := Number(Get(Stream_Video, 'FrameRate'));
    // FIX (1.0.0): a video cut without encoding it again: MediaInfo takes its
    // first frames for a rate of 300 and gives the real one apart
    if (Info.FrameRate <= 0) or (Info.FrameRate > 125) then
      if Number(Get(Stream_Video, 'FrameRate_Original')) > 0 then
        Info.FrameRate := Number(Get(Stream_Video, 'FrameRate_Original'));
    Info.VideoStreams := StrToIntDef(Get(Stream_Video, 'StreamCount'), 0);
    Info.CodecHint := Get(Stream_Video, 'CodecID/Hint');
    MediaInfo_Close(H);
  finally
    MediaInfo_Delete(H);
  end;
end;

function ReadVideoInfo(const VideoFile : string; WithKeyFrames : Boolean;
  out Info : TVideoInfo; out Cancelled : Boolean) : Boolean;
var Found : TVideoInfo;
    Exists, Finished : Boolean;
begin
  Found := Default(TVideoInfo);
  Exists := False;
  Finished := False;
  Result := RunWaiting(
    procedure
    var Key : string;
        Known : Boolean;
    begin
      try
        Key := FileKey(VideoFile);
        Exists := Key <> '';
        if not Exists then
          Exit;
        System.TMonitor.Enter(Lock);
        try
          Known := Key = CacheKey;
          if Known then
            Found := CacheInfo;
        finally
          System.TMonitor.Exit(Lock);
        end;
        if not Known then
          AskMediaInfo(VideoFile, Found);
        if WithKeyFrames and not Found.HasKeyFrames then
        begin
          try
            ExtractSceneChange(VideoFile, Found.KeyFrames);
          except
            Found.KeyFrames := nil;
          end;
          Found.HasKeyFrames := True;
        end;
        // nothing found (a share that failed...): asked again next time
        if Found.DurationMs > 0 then
        begin
          System.TMonitor.Enter(Lock);
          try
            CacheKey := Key;
            CacheInfo := Found;
          finally
            System.TMonitor.Exit(Lock);
          end;
        end;
      finally
        Finished := True;
      end;
    end,
    WAIT_TEXT);
  Cancelled := not Result and not Finished;
  Result := Result and Exists;
  if Result then
    Info := Found
  else
    Info := Default(TVideoInfo);
end;

function ReadVideoExists(const VideoFile : string; out Exists : Boolean) : Boolean;
var There : Boolean;
begin
  There := False;
  Result := RunWaiting(
    procedure
    begin
      There := FileKey(VideoFile) <> '';
    end, WAIT_TEXT);
  Exists := Result and There;
end;

// FIX (1.0.0): VSS was frozen while the whole video was read, with nothing on
// the screen and no way to stop.
function VideoMD5(const VideoFile : string; out MD5, Error : string) : Boolean;
var Stop : Boolean;
    Sum, Problem : string;
    Done, Size : Int64;
begin
  Stop := False;
  Done := 0;
  Size := 0;
  Result := RunWaiting(
    procedure
    var F : TFileStream;
        H : THashMD5;
        Buf : TBytes;
        n : Integer;
    begin
      try
        F := TFileStream.Create(VideoFile, fmOpenRead or fmShareDenyNone);
        try
          Size := F.Size;
          H := THashMD5.Create;
          SetLength(Buf, 1024 * 1024);
          while not Stop do
          begin
            n := F.Read(Buf[0], Length(Buf));
            if n <= 0 then
              Break;
            H.Update(Buf[0], n);
            Inc(Done, n);
          end;
          if Done = Size then
            Sum := H.HashAsString
          else
            Problem := 'the video could not be read to its end.';
        finally
          F.Free;
        end;
      except
        on E : Exception do
          Problem := E.Message;
      end;
    end,
    'Calculating the MD5 checksum of the video...',
    function : Integer
    begin
      Result := 0;
      if Size > 0 then
        Result := Integer(Done * 100 div Size);
    end);
  Stop := True;
  Error := '';
  MD5 := '';
  if Result then
  begin
    Error := Problem;
    MD5 := Sum;
    Result := Problem = '';
  end;
end;

initialization
  Lock := TObject.Create;

end.
