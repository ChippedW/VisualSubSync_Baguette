; Installer of VisualSubSync_Baguette, a fork of VisualSubSync (Inno Setup 6).
;
; VisualSubSync 2.0.0.0 has no installer in its sources; the old
; VisualSubSyncEnh.iss next to this file is Enhanced's (1.2.32, its own
; plug-ins and paths) and is kept for reference only.
;
; Before compiling:
;   - build the fork (..\bin\VisualSubSync.exe, Release);
;   - unzip the VSS 2 portable package into .\runtime (VisualSubSync.exe,
;     dict, jsplugin of the zip are not used: the fork's own are), so that
;     .\runtime\codecLav, .\runtime\mkvtoolnix, .\runtime\SE, .\runtime\web,
;     .\runtime\dict and the DLLs are there.
;
; An installed copy keeps its settings, presets of the user and data in
; %LOCALAPPDATA%\VisualSubSync_Baguette (the program sees unins000.exe next to it).
; Nothing is written next to the program and nothing of the user is removed
; on uninstall: only what VSS downloaded itself (see [UninstallDelete]).

#define MyAppName "VisualSubSync_Baguette"
; The project builds bin\VisualSubSync.exe; it is installed under the
; program's own name, so it is never mistaken for VSS 2's exe.
#define MySrcExeName "VisualSubSync.exe"
#define MyAppExeName "VisualSubSync_Baguette.exe"
#define Fork ".."
; The runtime folder can also be given on the command line:
; ISCC /DRuntime=<folder> VisualSubSync.iss
#ifndef Runtime
  #define Runtime "runtime"
#endif
#define MyAppVersion GetVersionNumbersString(AddBackslash(SourcePath) + Fork + "\bin\" + MySrcExeName)
; Shown to the user and in the setup file name: "0.9.1 beta" / "0.9.1-beta"
; (keep it the same as AppVersionText in GlobalUnit.pas).
#define MyAppDisplayVersion "0.9.6 beta"
#define MyAppFileVersion "0.9.6-beta"

[Setup]
AppId={{9BD93271-07D6-46CE-9670-7CE35B9820ED}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppDisplayVersion}
AppPublisher=VisualSubSync contributors
AppCopyright=Copyright (C) 2003-2026 Christophe Paris and contributors (GPL v2)
; Own folder: never installs over VSS 2, Enhanced or Spirit
DefaultDirName={autopf}\VisualSubSync_Baguette
; For the current user (no administrator rights, %LOCALAPPDATA%\Programs) by
; default, or for all users (Program Files) if chosen at the start. The file
; associations are always the user's (HKCU), like the program writes them.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog commandline
DefaultGroupName={#MyAppName}
AllowNoIcons=yes
LicenseFile={#Fork}\Copying.txt
OutputDir=output
OutputBaseFilename=VisualSubSync_Baguette-{#MyAppFileVersion}-Setup
Compression=lzma2/max
SolidCompression=yes
SetupIconFile={#Fork}\VisualSubSync.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName} {#MyAppDisplayVersion}
ChangesAssociations=yes
ShowLanguageDialog=auto

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[CustomMessages]
english.Assoc=Open these files with VisualSubSync_Baguette:
french.Assoc=Ouvrir ces fichiers avec VisualSubSync_Baguette :
english.AssocVssprj=VisualSubSync projects (.vssprj)
french.AssocVssprj=Projets VisualSubSync (.vssprj)
english.AssocSrt=SubRip subtitles (.srt)
french.AssocSrt=Sous-titres SubRip (.srt)
english.AssocAss=Advanced SubStation Alpha subtitles (.ass, .ssa)
french.AssocAss=Sous-titres Advanced SubStation Alpha (.ass, .ssa)
english.AssocVtt=WebVTT subtitles (.vtt)
french.AssocVtt=Sous-titres WebVTT (.vtt)

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "assoc_vssprj"; Description: "{cm:AssocVssprj}"; GroupDescription: "{cm:Assoc}"
Name: "assoc_srt"; Description: "{cm:AssocSrt}"; GroupDescription: "{cm:Assoc}"; Flags: unchecked
Name: "assoc_ass"; Description: "{cm:AssocAss}"; GroupDescription: "{cm:Assoc}"; Flags: unchecked
Name: "assoc_vtt"; Description: "{cm:AssocVtt}"; GroupDescription: "{cm:Assoc}"; Flags: unchecked

[InstallDelete]
; The plug-ins are the program's: the ones of an older version of this fork
; are removed first, so a renamed or dropped plug-in can't load twice or stay
; behind. (User plug-ins don't belong in the program folder.)
Type: files; Name: "{app}\jsplugin\*.js"
Type: files; Name: "{app}\jsplugin\common\*.js"
Type: files; Name: "{app}\jsplugin\general\*.js"
; Not needed any more: SQLite is built into the exe
Type: files; Name: "{app}\sqlite3.dll"
; Not needed any more: VSS reads and writes WebVTT, SBV and DFXP itself.
; Only the two files an older version installed (its folder only if empty).
Type: files; Name: "{app}\SE\SubtitleEdit.exe"
Type: files; Name: "{app}\SE\Settings.xml"
Type: dirifempty; Name: "{app}\SE"

[UninstallDelete]
; What VSS downloads itself, never the user's files or settings: CrispASR
; (one engine for "Translate with CrispASR" and "Transcribe the audio") with
; its models (MADLAD, Cohere Transcribe 2.0) when it is in one of VSS's own
; places (a CrispASR folder chosen elsewhere, e.g. Subtitle Edit's, is not
; touched).
Type: filesandordirs; Name: "{localappdata}\VisualSubSync_Baguette\CrispASR"
Type: filesandordirs; Name: "{app}\CrispASR"

[Files]
; The program (the fork)
Source: "{#Fork}\bin\{#MySrcExeName}"; DestDir: "{app}"; DestName: "{#MyAppExeName}"; Flags: ignoreversion
; Plug-ins, presets, French dictionary, documents (the fork)
Source: "{#Fork}\jsplugin\*"; DestDir: "{app}\jsplugin"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Fork}\presets\*.ini"; DestDir: "{app}\presets"; Flags: ignoreversion
Source: "{#Fork}\dict\*"; DestDir: "{app}\dict"; Flags: ignoreversion
Source: "{#Fork}\Copying.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Fork}\ATTRIBUTIONS.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Fork}\README.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Fork}\Readme_Sources.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Fork}\CHANGES.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Fork}\SPIRIT_FEATURES.md"; DestDir: "{app}"; Flags: ignoreversion
; Runtime files of VSS 2 (DLLs, codecs, ffmpeg / mkvtoolnix, web pages, dictionaries)
Source: "{#Runtime}\*.dll"; DestDir: "{app}"; Excludes: "sqlite3.dll"; Flags: ignoreversion
Source: "{#Runtime}\LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#Runtime}\codecLav\*"; DestDir: "{app}\codecLav"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Runtime}\mkvtoolnix\*"; DestDir: "{app}\mkvtoolnix"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Runtime}\web\*"; DestDir: "{app}\web"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#Runtime}\dict\*"; DestDir: "{app}\dict"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
; Same ProgIDs as Preferences > General (VisualSubSync_Baguette.Document...: not
; VSS 2's VisualSubSync.Document, which uninstalling would remove), in the
; user's classes and with the same command as the program writes them (exe
; path not quoted), so Preferences shows them ticked.
; "Open with" entries are always added; the default program only on request.
Root: HKCU; Subkey: "Software\Classes\.vssprj\OpenWithProgids"; ValueType: string; ValueName: "VisualSubSync_Baguette.Document"; ValueData: ""; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.srt\OpenWithProgids"; ValueType: string; ValueName: "VisualSubSync_Baguette.Document.srt"; ValueData: ""; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.ass\OpenWithProgids"; ValueType: string; ValueName: "VisualSubSync_Baguette.Document.ass"; ValueData: ""; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.ssa\OpenWithProgids"; ValueType: string; ValueName: "VisualSubSync_Baguette.Document.ssa"; ValueData: ""; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.vtt\OpenWithProgids"; ValueType: string; ValueName: "VisualSubSync_Baguette.Document.vtt"; ValueData: ""; Flags: uninsdeletevalue

Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document"; ValueType: string; ValueName: ""; ValueData: "VisualSubSync project"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},1"
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document\shell\open\command"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName} ""%1"""
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.srt"; ValueType: string; ValueName: ""; ValueData: "SubRip subtitles"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.srt\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},2"
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.srt\shell\open\command"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName} ""%1"""
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.ass"; ValueType: string; ValueName: ""; ValueData: "Advanced SubStation Alpha subtitles"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.ass\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},2"
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.ass\shell\open\command"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName} ""%1"""
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.ssa"; ValueType: string; ValueName: ""; ValueData: "SubStation Alpha subtitles"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.ssa\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},2"
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.ssa\shell\open\command"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName} ""%1"""
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.vtt"; ValueType: string; ValueName: ""; ValueData: "WebVTT subtitles"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.vtt\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},2"
Root: HKCU; Subkey: "Software\Classes\VisualSubSync_Baguette.Document.vtt\shell\open\command"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName} ""%1"""

; Default program, only for the ticked types (the previous one is put back
; on uninstall only if nothing else changed it: Inno keeps no copy, so the
; value is simply removed)
Root: HKCU; Subkey: "Software\Classes\.vssprj"; ValueType: string; ValueName: ""; ValueData: "VisualSubSync_Baguette.Document"; Flags: uninsdeletevalue; Tasks: assoc_vssprj
Root: HKCU; Subkey: "Software\Classes\.srt"; ValueType: string; ValueName: ""; ValueData: "VisualSubSync_Baguette.Document.srt"; Flags: uninsdeletevalue; Tasks: assoc_srt
Root: HKCU; Subkey: "Software\Classes\.ass"; ValueType: string; ValueName: ""; ValueData: "VisualSubSync_Baguette.Document.ass"; Flags: uninsdeletevalue; Tasks: assoc_ass
Root: HKCU; Subkey: "Software\Classes\.ssa"; ValueType: string; ValueName: ""; ValueData: "VisualSubSync_Baguette.Document.ssa"; Flags: uninsdeletevalue; Tasks: assoc_ass
Root: HKCU; Subkey: "Software\Classes\.vtt"; ValueType: string; ValueName: ""; ValueData: "VisualSubSync_Baguette.Document.vtt"; Flags: uninsdeletevalue; Tasks: assoc_vtt

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
