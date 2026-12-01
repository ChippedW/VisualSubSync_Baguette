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
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
// -----------------------------------------------------------------------------

unit GlobalUnit;

interface

uses MiscToolsUnit, Forms, WAVDisplayerUnit, ProjectUnit, SysUtils;

type
  TContext = class
    Parent : TContext;
    function GetFieldValue(Name : string; var Found : Boolean) : string; virtual; abstract;
  end;

  TGlobalContext = class(TContext)
    WavAverageBytePerSecond : Integer;
    SubList : TRangeList;
    CurrentProject : TVSSProject;
    function GetFieldValue(Name : string; var Found : Boolean) : string; override;
  end;

  procedure CheckBackupDirectory;
  procedure CheckDictDirectory;
  procedure Deploy;
  // Fork: the version shown to the user (window title, About...):
  // "0.9.0 beta", from the exe's version and APP_VERSION_LABEL.
  function AppVersionText : string;
  // Fork (FIX 0.9.4): the AIs are numbered 0-5 (settings, code), but
  // listed in this order: subscriptions first, then the API keys, then a
  // server. AIListPos / AIFromListPos convert between the two.
  function AIListPos(Provider : Integer) : Integer;
  function AIFromListPos(Pos : Integer) : Integer;
  function AIListCaption(Pos : Integer) : string;

const
  AI_PROVIDER_COUNT = 6;
  // Fork: '' for a final release.
  APP_VERSION_LABEL = 'beta';
  // FIX (user data folder, 20/11/2026): name of VSS's own folder in
  // %LOCALAPPDATA%, used by an installed copy (setup / Store).
  // Fork (27/11/2026): was 'VisualSubSync2', the folder of VSS 2 itself;
  // VisualSubSync_Baguette has its own so it never shares settings with
  // a VSS 2 installed on the same computer.
  USER_DATA_FOLDER_NAME = 'VisualSubSync_Baguette';

var
  // FIX (user data folder, 20/11/2026): the ONE folder that holds the
  // user's own files (VisualSubSync.ini, perso.dic, the translation
  // memory), with a trailing backslash. Portable copy: next to the exe.
  // Installed copy (setup / Store): %LOCALAPPDATA%\VisualSubSync_Baguette.
  // Decided once at startup - see InitUserDataPath.
  g_UserDataPath : WideString;
  // True when installed by the setup (unins000.exe next to the exe) or
  // from the Microsoft Store.
  g_IsInstalled : Boolean = False;
  // Fork: window title and the name the file associations are registered
  // under (distinct from VSS 2's 'VisualSubSync').
  ApplicationName : string = 'VisualSubSync_Baguette';
  g_ApplicationVersion : TFileVersion;
  g_GlobalContext : TGlobalContext;
  // Synchronization object from application<->web server threads
  g_WebRWSynchro : TMultiReadExclusiveWriteSynchronizer;
  g_BackupDirectory : WideString;
  g_AppDataBackupDirectory : WideString;
  g_PluginPath : WideString;
  g_ApplicationPath : WideString;
  g_PresetsPath : WideString;
  g_DictPath : WideString;
  g_AppDataDictPath : WideString;
  g_WavExtractorGraphDebugInfo : WideString;
  g_VideoGraphDebugInfo : WideString;
  g_AudioGraphDebugInfo : WideString;
  // enhanced Flag
  IsEnhanced : Boolean = False;
  // universal app enviroment
  IsUniversalAppEnviroment : Boolean = False;
  {$IFNDEF enhanced}
  RootAppData : String = 'VisualSubSync';
  {$ELSE}
  // Was just 'VisualSubSyncEnh' -- that name is shared by anyone building
  // the upstream Red5goahead/VisualSubSync-Enhanced project (which this
  // fork descends from), not unique to this fansubbers.gr build. Two
  // separate "Enhanced" installs (e.g. this fork vs. a plain upstream
  // build used elsewhere) would both land in the exact same AppData
  // folder and silently overwrite each other's settings/dictionary/
  // backups -- which is exactly what happened. The full "Enhanced" name
  // (matching the app's own window title) is different from upstream's
  // short default, so it no longer collides with that specific case.
  // Fork (27/11/2026): VisualSubSync_Baguette, so the temporary folders
  // are not those of an installed VSS Enhanced either.
  RootAppData : String = 'VisualSubSync_Baguette';
  {$ENDIF}

implementation

uses TntCompatUnit, KAZip, HTTPSend, Classes, Windows, ShlObj, IniFiles;

function TGlobalContext.GetFieldValue(Name : string; var Found : Boolean) : string;
begin
  Found := True;
  if (Name = 'version') then
    Result := g_ApplicationVersion.VersionString
  else if (Name = 'project-filename') then
    Result := ExtractFileName(CurrentProject.Filename)
  else
    Found := False
end;

const
  AI_LIST_ORDER : array[0..5] of Integer = (3, 5, 0, 1, 2, 4);
  AI_PROVIDER_CAPTION : array[0..5] of string = (
    'Claude (API key, paid separately)', 'ChatGPT (API key, paid separately)',
    'Gemini (API key)', 'Claude (your subscription, Claude Code)',
    'Server (Ollama, LM Studio, OpenRouter...)', 'ChatGPT (your subscription, Codex)');

function AIListPos(Provider : Integer) : Integer;
var i : Integer;
begin
  Result := -1;
  for i := Low(AI_LIST_ORDER) to High(AI_LIST_ORDER) do
    if AI_LIST_ORDER[i] = Provider then
      Exit(i);
end;

function AIFromListPos(Pos : Integer) : Integer;
begin
  if (Pos >= Low(AI_LIST_ORDER)) and (Pos <= High(AI_LIST_ORDER)) then
    Result := AI_LIST_ORDER[Pos]
  else
    Result := -1;
end;

function AIListCaption(Pos : Integer) : string;
begin
  Result := AI_PROVIDER_CAPTION[AIFromListPos(Pos)];
end;

function AppVersionText : string;
begin
  Result := g_ApplicationVersion.DisplayVersionString;
  // 0.9.0.0 -> 0.9.0
  if (Length(Result) > 6) and (Copy(Result, Length(Result) - 1, 2) = '.0') then
    Delete(Result, Length(Result) - 1, 2);
  if APP_VERSION_LABEL <> '' then
    Result := Result + ' ' + APP_VERSION_LABEL;
end;

{$IFNDEF enhanced}
procedure CheckBackupDirectory;
begin
  if WideDirectoryExists(g_AppDataBackupDirectory) then
    begin
      g_BackupDirectory := g_AppDataBackupDirectory;
      Exit;
    end;
  if not WideDirectoryExists(g_BackupDirectory) then
    WideForceDirectories(g_BackupDirectory);
end;
{$ELSE}
procedure CheckBackupDirectory;
begin
  g_BackupDirectory := g_AppDataBackupDirectory;
end;
{$ENDIF}

procedure CheckDictDirectory;
begin
  if WideDirectoryExists(g_AppDataDictPath) then
    g_DictPath := g_AppDataDictPath;
end;

{$IFNDEF enhanced}
procedure Deploy;
 var KAZip : TKAZip;
begin
  // deploy folder -> default config archive is extracted into the
  // application data VisualSubSync folder on first run
  if WideFileExists(WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\deploy\default.zip') then
   if not WideFileExists(WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\VisualSubSync.ini') then
     begin
      KAZip := TKAZip.Create(nil);
      KAZip.OverwriteAction := oaOverwrite;
      KAZip.Open(WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\deploy\default.zip');
      KAZip.ExtractAll(WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData);
      KAZip.Close;
     end;
  // deploy folder -> perso archive will be extract to application data into VisualSubSync\dict folder
  if WideFileExists(WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\deploy\perso.zip') then
   if not WideFileExists(WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\dict\perso.dic') then
     begin
      KAZip := TKAZip.Create(nil);
      KAZip.OverwriteAction := oaOverwrite;
      KAZip.Open(WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\deploy\perso.zip');
      KAZip.ExtractAll(WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\dict');
      KAZip.Close;
     end;
end;
{$ELSE}
procedure Deploy;
begin
  // deploy folder -> default ini/dict files are copied to application data
  // on first run into the VisualSubSyncEnh folder
  if WideFileExists(WideIncludeTrailingBackslash(g_ApplicationPath) + 'deploy\VisualSubSync.ini') then
   if not WideFileExists(WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\VisualSubSync.ini') then
     begin
      WideCopyFile(WideIncludeTrailingBackslash(g_ApplicationPath) + 'deploy\VisualSubSync.ini',
        WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\VisualSubSync.ini', False);
     end;
  // deploy folder -> perso archive will be extract to application data into VisualSubSyncEnh folder
  if WideFileExists(WideIncludeTrailingBackslash(g_ApplicationPath) + 'deploy\perso.dic') then
   if not WideFileExists(WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\perso.dic') then
     begin
      WideCopyFile(WideIncludeTrailingBackslash(g_ApplicationPath) + 'deploy\perso.dic',
        WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\perso.dic', False);
     end;
end;
{$ENDIF}

// FIX (user data folder, 20/11/2026) ----------------------------------------
// Replaces the old IsPortable guess (which, besides, returned an undefined
// value in one of its cases) and the old "deploy" folder copies: there is
// now ONE folder for the user's files, decided here once at startup.

// %LOCALAPPDATA%\ (with a trailing backslash), '' if unknown.
function GetLocalAppDataFolder : WideString;
var Buf : array[0..MAX_PATH] of WideChar;
begin
  Result := '';
  FillChar(Buf, SizeOf(Buf), 0);
  if SHGetFolderPathW(0, CSIDL_LOCAL_APPDATA, 0, 0, @Buf[0]) = S_OK then
    Result := IncludeTrailingPathDelimiter(string(PWideChar(@Buf[0])));
end;

// The only reliable test is to try: create a small file, then delete it
// (a Program Files folder is not flagged read-only, yet a standard user
// cannot write there).
function CanWriteToFolder(const Folder : WideString) : Boolean;
var TestName : string;
    S : TFileStream;
begin
  Result := False;
  if (Folder = '') or not DirectoryExists(Folder) then
    Exit;
  TestName := IncludeTrailingPathDelimiter(Folder) + 'vss_write_test_' +
    IntToStr(GetCurrentProcessId) + '.tmp';
  try
    S := TFileStream.Create(TestName, fmCreate);
    S.Free;
    Result := True;
  except
    Result := False;
  end;
  if Result then
    SysUtils.DeleteFile(TestName);
end;

// Removes an old copy if it is there (ignores files it may not delete,
// e.g. inside Program Files).
procedure DeleteOldFile(const Filename : WideString);
begin
  if FileExists(Filename) then
    SysUtils.DeleteFile(Filename);
end;

// Installed copy only, at every start (cheap once done): moves the user's
// files left next to the exe (the setup's starter ini, a copy saved by an
// older build of this fork) into g_UserDataPath. A file already in the new
// folder is never replaced, and the old copy is then removed (inside
// Program Files a standard user cannot remove it - the setup does).
// Fork (27/11/2026): only the program's OWN folder is looked at. The
// folders of other VSS programs (%APPDATA%\VisualSubSyncEnhanced,
// %LOCALAPPDATA%\VisualSubSync2, their CrispASR folder) belong to VSS
// Enhanced / VSS 2, which may be installed alongside: they are never read,
// moved or deleted.
procedure MigrateOldUserData;
var OldApp : WideString;

  procedure TakeFile(const Name : string);
  begin
    if (not FileExists(g_UserDataPath + Name)) and FileExists(OldApp + Name) then
      CopyFileW(PWideChar(OldApp + Name), PWideChar(g_UserDataPath + Name), True);
    if FileExists(g_UserDataPath + Name) then
      DeleteOldFile(OldApp + Name);
  end;

begin
  OldApp := g_ApplicationPath;
  // Same folder: nothing to move (cannot happen for an installed copy).
  if SameText(OldApp, g_UserDataPath) then
    Exit;
  try
    TakeFile('VisualSubSync.ini');
    TakeFile('perso.dic');
    // Saved styles (Style window, StyleFormUnit.pas): kept next to the ini.
    TakeFile('StorageStyles.ass');
    // Translation memory: the database and its SQLite companion files
    // (-wal, -shm) must all come from the SAME folder.
    if (not FileExists(g_UserDataPath + 'VSS_TranslationMemory.db')) and
      FileExists(OldApp + 'VSS_TranslationMemory.db') then
    begin
      if FileExists(OldApp + 'VSS_TranslationMemory.db-wal') then
        CopyFileW(PWideChar(OldApp + 'VSS_TranslationMemory.db-wal'),
          PWideChar(g_UserDataPath + 'VSS_TranslationMemory.db-wal'), True);
      if FileExists(OldApp + 'VSS_TranslationMemory.db-shm') then
        CopyFileW(PWideChar(OldApp + 'VSS_TranslationMemory.db-shm'),
          PWideChar(g_UserDataPath + 'VSS_TranslationMemory.db-shm'), True);
      CopyFileW(PWideChar(OldApp + 'VSS_TranslationMemory.db'),
        PWideChar(g_UserDataPath + 'VSS_TranslationMemory.db'), True);
    end;
    if FileExists(g_UserDataPath + 'VSS_TranslationMemory.db') then
    begin
      DeleteOldFile(OldApp + 'VSS_TranslationMemory.db');
      DeleteOldFile(OldApp + 'VSS_TranslationMemory.db-wal');
      DeleteOldFile(OldApp + 'VSS_TranslationMemory.db-shm');
    end;
  except
    // Never stop the program from starting because of the move.
  end;
end;

procedure InitUserDataPath;
var LocalRoot : WideString;
begin
  g_IsInstalled := IsUniversalAppEnviroment or
    FileExists(g_ApplicationPath + 'unins000.exe');
  if (not g_IsInstalled) and CanWriteToFolder(g_ApplicationPath) then
    // Portable: everything stays with the program (e.g. on a USB stick).
    g_UserDataPath := g_ApplicationPath
  else
  begin
    // Installed (or a portable copy in a folder it cannot write to).
    LocalRoot := GetLocalAppDataFolder;
    if LocalRoot = '' then
      LocalRoot := IncludeTrailingPathDelimiter(GetUserApplicationDataFolder);
    g_UserDataPath := LocalRoot + USER_DATA_FOLDER_NAME + '\';
    try
      ForceDirectories(g_UserDataPath);
    except
    end;
    if g_IsInstalled then
      MigrateOldUserData;
  end;
  // The built-in browser keeps its data (cache, sign-ins) in
  // %LOCALAPPDATA%\VisualSubSync_Baguette\WebView2 for every copy, portable too
  // (main.dfm, UserDataFolder): make sure the parent folder exists.
  LocalRoot := GetLocalAppDataFolder;
  if LocalRoot <> '' then
    try
      ForceDirectories(LocalRoot + USER_DATA_FOLDER_NAME);
    except
    end;
  // perso.dic is no longer shipped: the program starts an empty one.
  if not FileExists(g_UserDataPath + 'perso.dic') then
    try
      TFileStream.Create(g_UserDataPath + 'perso.dic', fmCreate).Free;
    except
    end;
end;

initialization
  g_ApplicationPath := WideIncludeTrailingBackslash(WideExtractFilePath(TntApplication.ExeName));
  {$IFDEF enhanced}
  IsEnhanced := True;
  if Pos('windowsapp', lowercase(g_ApplicationPath)) > 0 then
  begin
    IsUniversalAppEnviroment := True;
    RootAppData := '';
  end;
  if not WideDirectoryExists(WideIncludeTrailingBackslash(GetUserDocumentsFolder) + 'VisualSubSync_Baguette\Backup\') then
   begin
     WideForceDirectories(WideIncludeTrailingBackslash(GetUserDocumentsFolder) + 'VisualSubSync_Baguette\Backup\');
   end;
  {$ELSE}
  IsEnhanced := False;
  IsUniversalAppEnviroment := False;
  {$ENDIF}
  // FIX (user data folder, 20/11/2026): replaces the old %APPDATA% folder
  // creation and the "deploy" copies (Deploy is no longer called).
  InitUserDataPath;
  g_ApplicationVersion := TFileVersion.Create(Application.ExeName);
  g_GlobalContext := TGlobalContext.Create;
  g_WebRWSynchro := TMultiReadExclusiveWriteSynchronizer.Create;
  g_BackupDirectory := g_ApplicationPath + 'Backup\';
  {$IFNDEF enhanced}
  g_AppDataBackupDirectory := WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\Backup\';
  {$ELSE}
  g_AppDataBackupDirectory := WideIncludeTrailingBackslash(GetUserDocumentsFolder) + 'VisualSubSync_Baguette\Backup\';
  {$ENDIF}
  CheckBackupDirectory;
  g_PluginPath := g_ApplicationPath + 'jsplugin\';
  g_PresetsPath := g_ApplicationPath + 'presets\';
  {$IFNDEF enhanced}
  g_DictPath := g_ApplicationPath + 'dict\';
  g_AppDataDictPath := WideIncludeTrailingBackslash(GetUserApplicationDataFolder) + RootAppData + '\dict\';
  {$ELSE}
  g_DictPath := g_ApplicationPath + 'dict\';
  // FIX (user data folder, 20/11/2026): perso.dic is in the user data
  // folder (next to the exe for a portable copy).
  g_AppDataDictPath := g_UserDataPath;
  {$ENDIF}
  CheckDictDirectory;

finalization
  g_WebRWSynchro.Free;
  g_WebRWSynchro := nil;
  g_GlobalContext.Free;
  g_GlobalContext := nil;
  g_ApplicationVersion.Free;
  g_ApplicationVersion := nil;

end.

