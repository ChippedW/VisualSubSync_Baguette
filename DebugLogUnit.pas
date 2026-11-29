// -----------------------------------------------------------------------------
//  VisualSubSync fork, 2026
//
//  Debug log, for bug reports. Off by default: Preferences > General >
//  "Write a debug log". When on, the program writes debug.log in the
//  settings folder (next to VisualSubSync.ini): the program version and
//  Windows version, each action, each window shown, projects opened and
//  closed, the lines of the Log window (plugin errors) and every error
//  message of the program with its code address (to look up in the .map
//  file of the same build). Each line also says whether the Windows heaps
//  are still valid, which shows when memory got damaged before a crash.
//  Nothing is sent anywhere: the user sends the file if they want to.
//  Based on VSS 2's heap corruption diagnostic, which always wrote to
//  %TEMP%\vss_crash_debug.log.
//
//  This program is free software; you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation; either version 2 of the License, or
//  (at your option) any later version.
// -----------------------------------------------------------------------------

unit DebugLogUnit;

interface

uses SysUtils;

const
  DEBUG_LOG_NAME = 'debug.log';

// Turns the log on (Folder = settings folder, with or without a trailing
// backslash) or off. VersionText goes in the first line.
procedure DiagSetEnabled(Enabled : Boolean; const Folder, VersionText : string);
function DiagEnabled : Boolean;
// The log file of that folder (whether the log is on or not).
function DiagLogFileOf(const Folder : string) : string;
// One line in the log (does nothing when the log is off).
procedure DiagLog(const Msg : string);
// An error message of the program, with its code address.
procedure DiagLogException(E : Exception; Addr : Pointer);
// Once a second: logs once when the heaps are first found damaged.
procedure DiagHeapCheck;

implementation

uses Windows, Classes;

var
  GDiagLogFilename : string = '';
  GDiagHeapWasOK : Boolean = True;

// Declared here directly (not the Winapi.Windows versions) so the parameter
// types are exactly what the code below passes.
function DiagGetProcessHeaps(NumberOfHeaps : DWORD; ProcessHeaps : Pointer) : DWORD;
  stdcall; external 'kernel32.dll' name 'GetProcessHeaps';
function DiagHeapValidate(hHeap : THandle; dwFlags : DWORD; lpMem : Pointer) : BOOL;
  stdcall; external 'kernel32.dll' name 'HeapValidate';

function DiagHeapsOK : Boolean;
var Heaps : array[0..255] of THandle;
    Count : DWORD;
    n, i : Integer;
begin
  Result := True;
  try
    Count := DiagGetProcessHeaps(Length(Heaps), @Heaps[0]);
    if Count > DWORD(Length(Heaps)) then
      Count := Length(Heaps);
    n := Integer(Count);
    for i := 0 to n - 1 do
      if not DiagHeapValidate(Heaps[i], 0, nil) then
      begin
        Result := False;
        Exit;
      end;
  except
    // Never let the log itself break anything.
  end;
end;

function DiagEnabled : Boolean;
begin
  Result := GDiagLogFilename <> '';
end;

function DiagLogFileOf(const Folder : string) : string;
begin
  Result := IncludeTrailingPathDelimiter(Folder) + DEBUG_LOG_NAME;
end;

procedure DiagLog(const Msg : string);
var FS : TFileStream;
    Line : UTF8String;
    HeapState : string;
begin
  try
    if GDiagLogFilename = '' then
      Exit;
    if DiagHeapsOK then
      HeapState := 'heap OK     '
    else
      HeapState := 'HEAP CORRUPT';
    Line := UTF8String(FormatDateTime('dd/mm hh:nn:ss.zzz', Now) + '  [' +
      HeapState + ']  ' + Msg + #13#10);
    if SysUtils.FileExists(GDiagLogFilename) then
      FS := TFileStream.Create(GDiagLogFilename, fmOpenReadWrite or fmShareDenyNone)
    else
      FS := TFileStream.Create(GDiagLogFilename, fmCreate or fmShareDenyNone);
    try
      FS.Seek(0, soEnd);
      if Length(Line) > 0 then
        FS.WriteBuffer(Line[1], Length(Line));
    finally
      FS.Free;
    end;
  except
    // Never let the log itself break anything.
  end;
end;

procedure DiagSetEnabled(Enabled : Boolean; const Folder, VersionText : string);
var NewName, OldName : string;
    ExeDate : TDateTime;
    SR : TSearchRec;
begin
  try
    if not Enabled then
    begin
      if GDiagLogFilename <> '' then
        DiagLog('================ debug log turned off ================');
      GDiagLogFilename := '';
      Exit;
    end;
    NewName := DiagLogFileOf(Folder);
    if NewName = GDiagLogFilename then
      Exit;
    // Keep the log from growing forever: over 5 MB, the old one becomes
    // debug.old.log (the previous .old is replaced).
    if SysUtils.FindFirst(NewName, faAnyFile, SR) = 0 then
    begin
      if SR.Size > 5 * 1024 * 1024 then
      begin
        OldName := ChangeFileExt(NewName, '.old.log');
        SysUtils.DeleteFile(OldName);
        SysUtils.RenameFile(NewName, OldName);
      end;
      SysUtils.FindClose(SR);
    end;
    GDiagLogFilename := NewName;
    GDiagHeapWasOK := True;
    if not SysUtils.FileAge(ParamStr(0), ExeDate) then
      ExeDate := 0;
    DiagLog('================ START ' + VersionText + ' (exe built ' +
      FormatDateTime('dd/mm/yyyy hh:nn:ss', ExeDate) + '), ' +
      TOSVersion.ToString + ' ================');
  except
  end;
end;

procedure DiagLogException(E : Exception; Addr : Pointer);
begin
  if (GDiagLogFilename = '') or not Assigned(E) then
    Exit;
  // Offset in the code section, as the .map file writes it ("0001:...").
  DiagLog(Format('ERROR %s: %s (address 0001:%.8x)', [E.ClassName,
    StringReplace(E.Message, #13#10, ' ', [rfReplaceAll]),
    NativeUInt(Addr) - NativeUInt(HInstance) - $1000]));
end;

procedure DiagHeapCheck;
begin
  if (GDiagLogFilename <> '') and GDiagHeapWasOK and not DiagHeapsOK then
  begin
    GDiagHeapWasOK := False;
    DiagLog('*** 1-second check: heap damage FIRST DETECTED ***');
  end;
end;

end.
