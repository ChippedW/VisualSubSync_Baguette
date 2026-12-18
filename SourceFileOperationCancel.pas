// -----------------------------------------------------------------------------
//  VisualSubSync
// -----------------------------------------------------------------------------
//  Copyright (C) 2003 Christophe Paris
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

unit SourceFileOperationCancel;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ComCtrls, Math,
  StdCtrls,
  ExtCtrls, TntCompatUnit, WAVDisplayerUnit;

type
  TSourceFileOperationCancel = class(TForm)
    VideoSourceOperationExecuteCancel: TTntButton;
    StartTimer: TTimer;
    FFMpegOutputProgressBar: TTntProgressBar;
    FFMpegOutputMessage: TLabel;
    FakeWavDisplayerPanel: TPanel;
    procedure StartTimerTimer(Sender: TObject);
    procedure VideoSourceOperationExecuteCancelClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  protected
  private
    { Private declarations }
    WAVDisplayer : TWAVDisplayer;
    FlagCancelExecute : Bool;
    // Fork: the progress of the peak file, on the same bar (the window looked
    // frozen: nothing moved and no message was handled meanwhile).
    procedure PeakFileProgress(Sender : TObject; EventType : TPeakFileCreationEventType;
      Param : Integer);
    Procedure ExecuteFFMpeg(const Command: string; const Parameters: string; TotalDuration: LongWord; const Timeout: DWORD);
    Procedure ExecuteMkvMerge(const Command: string; const Parameters: string; const Timeout: DWORD);
  public
    { Public declarations }
    ExitForced : Boolean;
    FFMpegPath, MkvMergePath : String;
    FFMpegPathCommand, MkvMergePathCommand : String;
    GeneratePeek, PeekFileGenerated : Boolean;
    OutputFile : String;
    DurationMs : LongWord;
    // 1.0.0: the video ffmpeg reads (the "-i" of FFMpegPathCommand) and what it
    // needs of it (NET_WHOLE_VIDEO or the audio track), read by VSS when it is
    // on a network share (see NetVideoUnit). Empty: ffmpeg reads it itself.
    NetVideoFile : string;
    NetAudioTrack : Integer;
  end;

implementation

Uses ProjectUnit, NetVideoUnit;

{$R *.dfm}

function GetFileSizeEx(hFile: THandle; var FileSize: Int64): BOOL; stdcall;
  external kernel32;

// A program that was stopped may still hold its file for a moment: the caller
// deletes it next
procedure WaitEnded(Process : THandle);
var T : UInt64;
begin
  T := GetTickCount64;
  while (WaitForSingleObject(Process, 50) = WAIT_TIMEOUT) and (GetTickCount64 - T < 10000) do
    Application.ProcessMessages;
end;

Procedure TSourceFileOperationCancel.ExecuteFFMpeg(const Command: string; const Parameters: string;
  TotalDuration : LongWord; const Timeout: DWORD);

const
  InheritHandleSecurityAttributes: TSecurityAttributes =
    (nLength: SizeOf(TSecurityAttributes); bInheritHandle: True);

var
  hReadStdout, hWriteStdout: THandle;
  si: TStartupInfo;
  pi: TProcessInformation;
  WaitRes, BytesRead: DWORD;
  FileSize: Int64;
  AnsiBuffer: array [0 .. 1024 - 1] of AnsiChar;
  TimePosition : LongWord;
  HH,MM,SS,P : Integer;
  LoadWAVOK : Boolean;
  Feed : TNetVideoFeed;
  RunParameters : string;
  FeedFailed : Boolean;
  ExitCode : DWORD;

begin
  FlagCancelExecute := False;
  PeekFileGenerated := False;
  Feed := nil;
  FeedFailed := False;
  RunParameters := Parameters;
  if (NetVideoFile <> '') and NetVideoWanted(NetVideoFile) and
     (Pos('-i "' + NetVideoFile + '"', Parameters) > 0) then
  begin
    Feed := TNetVideoFeed.Create(NetVideoFile, NetAudioTrack);
    RunParameters := StringReplace(Parameters, '-i "' + NetVideoFile + '"', '-i pipe:0', []);
  end;

  Win32Check(CreatePipe(hReadStdout, hWriteStdout,
    @InheritHandleSecurityAttributes, 0));
  try
    //si := Default (TStartupInfo);
    FillChar(si, SizeOf(TStartupInfo), 0);
    si.lpTitle := PChar('FFMpeg');
    si.cb := SizeOf(TStartupInfo);
    si.dwFlags := STARTF_USESTDHANDLES;
    si.hStdOutput := hWriteStdout;
    si.hStdError := hWriteStdout;
    if Assigned(Feed) then
      si.hStdInput := Feed.StdInput;
    // FIX: the program path is quoted. Unquoted, a path with spaces (the
    // Program Files folder...) was cut at the first space when a file of that
    // name existed ("C:\Program" for "C:\Program Files\..."): that file was run
    // instead, or the launch failed with "%1 is not a valid Win32 application".
    Win32Check(CreateProcess(nil, PChar('"' + Command + '" ' + RunParameters), nil, nil,
      True, CREATE_NO_WINDOW, nil, nil, si, pi));
    FullSpeed(pi.hProcess);
    if Assigned(Feed) then
      Feed.Start;
    try
      while True do
      begin
        WaitRes := WaitForSingleObject(pi.hProcess, 100);
        Win32Check(WaitRes <> WAIT_FAILED);
        Application.ProcessMessages; // also while ffmpeg says nothing yet
        while True do
        begin
          Win32Check(GetFileSizeEx(hReadStdout, FileSize));
          if FileSize = 0 then
          begin
            break;
          end;
          Win32Check(ReadFile(hReadStdout, AnsiBuffer, SizeOf(AnsiBuffer) - 1,
            BytesRead, nil));
          if BytesRead = 0 then
          begin
            break;
          end;
          AnsiBuffer[BytesRead] := #0;
          OemToAnsi(AnsiBuffer, AnsiBuffer);
          // FIX: ffmpeg writes "time=N/A" until it has output a frame (the
          // recent ffmpeg VSS 2 ships does it at the start of an operation,
          // and all along when the start is after the end of the video).
          // StrToInt raised an error there, which skipped the Close below:
          // the window stayed open for good and Cancel did nothing. Only a
          // real hh:mm:ss moves the progress bar now.
          P := Pos('time=', LowerCase(string(AnsiBuffer)));
          if P > 0 then
            begin
              HH := StrToIntDef(copy(string(AnsiBuffer), P + 5, 2), -1);
              MM := StrToIntDef(copy(string(AnsiBuffer), P + 8, 2), -1);
              SS := StrToIntDef(copy(string(AnsiBuffer), P + 11, 2), -1);
              if (HH >= 0) and (MM >= 0) and (SS >= 0) and (TotalDuration > 0) then
              begin
                TimePosition := (HH*3600+MM*60+SS)*1000;
                FFMpegOutputProgressBar.Position := Min(100, Round(TimePosition / TotalDuration * 100));
                if FFMpegOutputProgressBar.Position > 0 then FFMpegOutputProgressBar.Visible := True;
              end;
              FFMpegOutputMessage.Caption := string(AnsiBuffer);
            end;
          Application.ProcessMessages;
        end;
        if (WaitRes = WAIT_OBJECT_0) Or FlagCancelExecute then
        begin
          break;
        end;
      end;
      if Assigned(Feed) and not FlagCancelExecute then
      begin
        if not GetExitCodeProcess(pi.hProcess, ExitCode) then
          ExitCode := 1;
        FeedFailed := (ExitCode <> 0) or Feed.Failed;
      end;
    finally
      TerminateProcess(pi.hProcess,0);
      WaitEnded(pi.hProcess);
      TerminateProcess(pi.hThread,0);
      CloseHandle(pi.hProcess);
      CloseHandle(pi.hThread);
    end;
  finally
    CloseHandle(hReadStdout);
    CloseHandle(hWriteStdout);
    Feed.Free;
  end;
  // The video could not be read to its end by VSS: ffmpeg starts again, on
  // the file itself.
  if FeedFailed then
  begin
    NetVideoFile := '';
    ExecuteFFMpeg(Command, Parameters, TotalDuration, Timeout);
    Exit;
  end;

  ExitForced := False;
  if FlagCancelExecute then
  begin
    ExitForced := True;
  end
  else
  if GeneratePeek = True then
    begin
     FFMpegOutputMessage.Caption := 'Creating the peak file, please wait...';
     VideoSourceOperationExecuteCancel.Enabled := False; // ffmpeg is over: nothing to stop
     FFMpegOutputProgressBar.Position := 0;
     Application.ProcessMessages;
     // FIX: LoadWAV takes the .peak file already there, when there is one: asked
     // again, for another audio track for instance, VSS kept the old waveform.
     if FileExists(OutputFile) and FileExists(ChangeFileExt(OutputFile, '.peak')) then
       SysUtils.DeleteFile(ChangeFileExt(OutputFile, '.peak'));
     WAVDisplayer := TWAVDisplayer.Create(nil);
     WAVDisplayer.Left := 0;
     WAVDisplayer.Top := 0;
     WAVDisplayer.Width := FakeWavDisplayerPanel.Width;
     WAVDisplayer.Height := FakeWavDisplayerPanel.Height - 12;
     WAVDisplayer.Align := alClient;
     WAVDisplayer.Parent := FakeWavDisplayerPanel;
     WAVDisplayer.OnPeakFileCreation := PeakFileProgress;
     if WAVDisplayer.LoadWAV(Outputfile) then
     begin
      PeekFileGenerated := True;
     end;
     WAVDisplayer.Free;
  end;

  Close;
end;

Procedure TSourceFileOperationCancel.ExecuteMkvMerge(const Command: string; const Parameters: string; const Timeout: DWORD);

const
  InheritHandleSecurityAttributes: TSecurityAttributes =
    (nLength: SizeOf(TSecurityAttributes); bInheritHandle: True);

var
  hReadStdout, hWriteStdout: THandle;
  si: TStartupInfo;
  pi: TProcessInformation;
  WaitRes, BytesRead: DWORD;
  FileSize: Int64;
  AnsiBuffer: array [0 .. 1024 - 1] of AnsiChar;
  Progress : Integer;
  ProgressOutput : String;

begin
  FlagCancelExecute := False;
  // FIX (1.0.0): a local ExitForced hid the one of the window, the only one
  // the caller reads: after Cancel, VSS said "Operation complete" and the cut
  // video stayed.
  ExitForced := False;

  Win32Check(CreatePipe(hReadStdout, hWriteStdout,
    @InheritHandleSecurityAttributes, 0));
  try
    //si := Default (TStartupInfo);
    FillChar(si, SizeOf(TStartupInfo), 0);
    si.lpTitle := PChar('MkvMerge');
    si.cb := SizeOf(TStartupInfo);
    si.dwFlags := STARTF_USESTDHANDLES;
    si.hStdOutput := hWriteStdout;
    si.hStdError := hWriteStdout;
    // FIX: the program path is quoted. Unquoted, a path with spaces (the
    // Program Files folder...) was cut at the first space when a file of that
    // name existed ("C:\Program" for "C:\Program Files\..."): that file was run
    // instead, or the launch failed with "%1 is not a valid Win32 application".
    Win32Check(CreateProcess(nil, PChar('"' + Command + '" ' + Parameters), nil, nil,
      True, CREATE_NO_WINDOW, nil, nil, si, pi));
    FullSpeed(pi.hProcess);
    try
      while True do
      begin
        WaitRes := WaitForSingleObject(pi.hProcess, Timeout);
        Win32Check(WaitRes <> WAIT_FAILED);
        Application.ProcessMessages;
        while True do
        begin
          Win32Check(GetFileSizeEx(hReadStdout, FileSize));
          if FileSize = 0 then
          begin
            break;
          end;
          Win32Check(ReadFile(hReadStdout, AnsiBuffer, SizeOf(AnsiBuffer) - 1,
            BytesRead, nil));
          if BytesRead = 0 then
          begin
            break;
          end;
          AnsiBuffer[BytesRead] := #0;
          OemToAnsi(AnsiBuffer, AnsiBuffer);
          if (length(string(AnsiBuffer)) < 15) AND (Pos('progress:', LowerCase(string(AnsiBuffer))) > 0) then
            begin
              try
               ProgressOutput := LowerCase(string(AnsiBuffer));
               ProgressOutput := StringReplace(ProgressOutput,'progress:','',[rfIgnoreCase]);
               ProgressOutput := StringReplace(ProgressOutput,'%','',[rfIgnoreCase]);
               Progress := StrToInt(trim(ProgressOutput));
               FFMpegOutputProgressBar.Position := Round(Progress / 100 * 100);
              except
              end;
              if FFMpegOutputProgressBar.Position > 0 then FFMpegOutputProgressBar.Visible := True;
              FFMpegOutputMessage.Caption := string(AnsiBuffer);
            end;
          Application.ProcessMessages;
        end;
        if (WaitRes = WAIT_OBJECT_0) Or FlagCancelExecute then
        begin
          FFMpegOutputProgressBar.Visible := False;
          break;
        end;
      end;
    finally
      TerminateProcess(pi.hProcess,0);
      WaitEnded(pi.hProcess);
      TerminateProcess(pi.hThread,0);
      CloseHandle(pi.hProcess);
      CloseHandle(pi.hThread);
    end;
  finally
    CloseHandle(hReadStdout);
    CloseHandle(hWriteStdout);
  end;
  ExitForced := False;
  if FlagCancelExecute then
  begin
    ExitForced := True;
  end;
  Close;
end;

procedure TSourceFileOperationCancel.PeakFileProgress(Sender : TObject;
  EventType : TPeakFileCreationEventType; Param : Integer);
begin
  if EventType <> pfcevtProgress then
    Exit;
  FFMpegOutputProgressBar.Visible := True;
  FFMpegOutputProgressBar.Position := Param;
  Application.ProcessMessages;
end;

procedure TSourceFileOperationCancel.StartTimerTimer(Sender: TObject);
begin
 StartTimer.Enabled := False;
 if (FFMpegPath <> '') AND (FFMpegPathCommand <> '') then
   ExecuteFFMpeg(FFMpegPath, FFMpegPathCommand, DurationMs, 100);
 if (MkvMergePath <> '') AND (MkvMergePathCommand <> '') then
   ExecuteMkvMerge(MkvMergePath, MkvMergePathCommand, 100);
end;

procedure TSourceFileOperationCancel.VideoSourceOperationExecuteCancelClick(
  Sender: TObject);
begin
  FlagCancelExecute := True;
end;

procedure TSourceFileOperationCancel.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
 Action := caFree;
end;

end.


