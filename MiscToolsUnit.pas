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

unit MiscToolsUnit;

interface

uses Classes, SysUtils, Graphics, Types, Richedit, TntCompatUnit, StdCtrls, IniFiles;

type
  TFileVersion = class
  private
    FFileParsed : Boolean;
    FFilename : string;
    FShortVersionString : string;
    FVersionString : string;
    FDisplayVersionString : string;
    function ParseFile : Boolean;
    function GetVersionString : string;
    function GetShortVersionString : string;
    function GetDisplayVersionString : string;
  public
    constructor Create(Filename : string);
  published
    property VersionString : string read GetVersionString;
    property ShortVersionString : string read GetShortVersionString;
    // Same 4-part version, but NEVER zero-padded (e.g. "2.0.0.2", not
    // "2.0.0.02"). VersionString's padding is intentional and load-bearing
    // elsewhere (e.g. the update-checker's string-based version compare),
    // so it stays as-is; this is purely for places that just want to show
    // the version to a person, like the window title.
    property DisplayVersionString : string read GetDisplayVersionString;
  end;

  procedure Constrain(var Value : Integer; MinValue, MaxValue : Integer);
  function TimeMsToString(const TimeMS: Integer; const DecimalSeparator : string = '.') : string;
  function TimeMsToSSAString(const TimeMS: Integer) : string;
  function TimeMsToCUE(const TimeMS: Integer) : string;

  function TimeStringToMS_SSA(Time : string) : Integer;
  function TimeStringToMs(const Time : string) : Integer;

  function IsTimeStampsLine(const Line : string; var Start, Stop : Integer) : Boolean;
  function StringConvertShrinkSpace(const s : WideString) : WideString;
  function StringConvertPipeToSpace(const s : WideString) : WideString;
  function StringConvertPipeToCRLF(const s : WideString) : WideString;
  function StringConvertPipeToBR(const s : WideString) : WideString;
  function StringConvertCRLFToPipe(const s : WideString) : WideString;
  function StringConvertCRLFToBR(const s : WideString) : WideString;
  function GetFileVersionString(Filename : string) : string;

  function PosStream(const SubString : string; Stream : TStream; StartPos : Integer = -1) : Integer;
  function PosStreamEx(const SubString : string; Stream : TStream; StartPos, StopPos : Integer) : Integer;

  function URLDecode(ASrc: string): string;
  // Fork (Unicode port): text to / from byte streams. A Char is 2 bytes
  // since Delphi 2009, so Write(s[1], Length(s)) wrote half the text.
  procedure StreamWriteUTF8(Stream : TStream; const S : string);
  function StreamReadAnsi(Stream : TStream; Count : Integer) : string;
  // URLDecode gives one Char per byte: those bytes read as UTF-8.
  function ByteCharsToUTF8String(const S : string) : string;

  function IsRegistryClassesRootKeyWritable : Boolean;
  procedure ShellRegisterExtension(Extension, AppName, DocType, Executable : string; IconIndex : Integer = -1);
  function ShellIsExtensionRegistered(Extension, AppName, DocType, Executable : string) : Boolean;
  procedure ShellUnRegisterExtension(Extension, AppName, DocType, Executable : string);

  function IsRegistryCurrentUserRootKeyWritable : Boolean;
  procedure ShellRegisterCurrentUserExtension(Extension, AppName, DocType, Executable : string; IconIndex : Integer = -1);
  function ShellIsCurrentUserExtensionRegistered(Extension, AppName, DocType, Executable : string) : Boolean;
  procedure ShellUnRegisterCurrentUserExtension(Extension, AppName, DocType, Executable : string);
  // FEATURE: "Create new VSS project" in the right-click menu of video
  // files - see the implementation for details.
  procedure ShellRegisterVideoContextMenu(const Executable : string);
  procedure ShellUnRegisterVideoContextMenu;
  function ShellIsVideoContextMenuRegistered(const Executable : string) : Boolean;

const
  // Command line switch used by that menu: VisualSubSync_Baguette.exe /newproject "video"
  NEW_PROJECT_SWITCH = '/newproject';

  function ReadLineStream(Stream : TStream; var s : string) : Boolean;
  function RPos(const Substr, S: WideString): Integer;

  function Font2String(Font : TFont) : string;
  procedure String2Font(s : string; Font : TFont);
  procedure String2FontNoSetColor(s : string; Font : TFont);
  procedure String2FontProperties(s : string; out Name : TFontName; out Size : Integer; out Style : TFontStyles; out Charset : TFontCharset; out Color : TColor);

  procedure TagSplit(const Text : WideString; var WordArray : TWideStringDynArray);
  function StripTags(const Text : WideString) : WideString;
  function StripText(const Text : WideString) : WideString;
  function StripTagsKeepNL(const Text : WideString) : WideString;

  function WideIsAbsolutePath(const Path : WideString) : Boolean;
  function WideMakeRelativePath(const BaseName, DestName : WideString) : WideString;
  function WideResolveRelativePath(const BaseName, DestName : WideString) : WideString;

  function ABGRColor2AssColorString(Input: Cardinal): WideString;
  function AssColorString2ABGR(Color: string): Cardinal;

  function GetUserApplicationDataFolder : WideString;
  function GetUserDocumentsFolder : WideString;
  function GetTemporaryFolder : WideString;
  function IsValidUTF8File(const Filename : WideString) : Boolean;

  function ExplodeW(const cSeparator: WideString; const vString: WideString; var WordArray : TWideStringDynArray): Integer;
  function Explode(const cSeparator: String; const vString: String; var WordArray : TStringDynArray): Integer;
  function Implode(const cSeparator: String; const cArray: TStringDynArray): String;

  function WideStringFind(const Offset : Integer; const S, Pattern: WideString;
    IgnoreCase: Boolean = False; WholeWord: Boolean = False): Integer;
  function WideStringCount(const S, Pattern: WideString;
    IgnoreCase: Boolean = False; WholeWord: Boolean = False): Integer;

  function ConvertSSAToSRT(Src : WideString) : WideString;
  function ConvertSRTToSSA(Src : WideString) : WideString;
  function ConvertNull(Src : WideString) : WideString;

  function SwapColor(Color : Integer) : Integer;

  function BinarySearch(IntArray : TIntegerDynArray; Value : Integer;
    Backward : Boolean = False) : Integer;

  procedure SaveToStreamWS(Stream : TStream; Value : WideString);
  procedure LoadFromStreamWS(Stream : TStream; out Value : WideString);
  procedure SaveToStreamInt(Stream : TStream; Value : Integer);
  procedure LoadFromStreamInt(Stream : TStream; out Value : Integer);

  // Some faster richedit function
  procedure SetRESelection(RichEdit : TTntRichEdit; Start, Len : Integer);
  procedure SetRESelectionColor(ARichEdit : TTntRichEdit; AColor : TColor);
  procedure SetReUnderline(ARichEdit: TTntRichEdit; Underline : Boolean);

  function WC2MB(S : WideString) : string; overload;
  function MB2WC(S : string) : WideString; overload;
  // FEATURE: ANSI conversion with an explicit code page (the project's
  // target language one), instead of the Windows system one - see the
  // implementation for details.
  function WC2MB(S : WideString; CodePage : Cardinal) : AnsiString; overload;
  function MB2WC(const S : AnsiString; CodePage : Cardinal) : WideString; overload;
  function CanBeStoredInCodePage(const S : WideString; CodePage : Cardinal) : Boolean;
  function LooksGreekANSI(const RawBytes : TBytes) : Boolean;

  procedure SetCheckedState(const checkBox : TCheckBox; const check : Boolean); overload;
  procedure SetCheckedState(const checkBox : TTntCheckBox; const check : Boolean); overload;

  function LeftPad(S: string; Ch: Char; Len: Integer): string;
  function RightPad(S: string; Ch: Char; Len: Integer): string;

  procedure SetOpenDialogPath(OpenDlg: TObject);

  function GetLayoutShortName: String;


  // FIX: makes an INI file Unicode (UTF-16 LE with BOM) before TIniFile
  // writes to it - see the implementation for details.
  procedure EnsureUnicodeIniFile(const Filename : WideString);

  // FIX (1.0.0): writes a file also when another program, or the device that
  // shares the folder (a NAS, a media player), keeps it open - see the
  // implementation. Raises EFCreateError when it cannot be written.
  procedure SaveStreamToFile(Src : TCustomMemoryStream; const Filename : string);
  procedure SaveAndFreeStream(Src : TCustomMemoryStream; const Filename : string);
  procedure SaveLinesToFile(Lines : TStrings; const Filename : string; Encoding : TEncoding);

type
  // FIX (1.0.0): the project file (.vssprj), read in one go and written in one
  // go by Save - see the implementation. Not saved without Save.
  TProjectIni = class(TMemIniFile)
  private
    FPath : string;
    FLoaded : TBytes;
  public
    constructor CreateFor(const AFilename : string);
    procedure Save;
  end;

  MyTTntStringList = class(TTntStringList)
  public
    LastFileCharSet: TTntStreamCharSet;
    procedure LoadFromStream_BOM(Stream: TStream; WithBOM: Boolean);
    procedure LoadFromStream(Stream: TStream); overload; override;
    // FIX: modern Delphi's TStrings.LoadFromFile(FileName) routes
    // internally through LoadFromStream(Stream, Encoding) - the
    // 2-parameter overload - not the 1-parameter one above. Without also
    // overriding this overload, our safe encoding auto-detection
    // (LoadFromStream_BOM, which correctly handles UTF-8-without-BOM)
    // was silently bypassed in favor of the base class's strict
    // TEncoding-based decoding, which throws EEncodingError on
    // UTF-8-without-BOM files containing bytes with no mapping in the
    // system ANSI codepage. The passed Encoding parameter is ignored -
    // our own detection logic figures out the real encoding regardless.
    procedure LoadFromStream(Stream: TStream; Encoding: TEncoding); overload; override;
  end;

// FEATURE (0.9.5): the mouse wheel scrolls the pages with a scroll bar
// (Preferences > AI, the AI panel in a short window), without ever changing
// a setting. Called once, at start.
procedure InstallPageWheel;

implementation

uses Windows, Registry, ShlObj, StrUtils, VFW, Main, GlobalUnit, Messages, Controls, Forms,
  ComCtrls, ExtCtrls;

// -----------------------------------------------------------------------------

procedure Constrain(var Value : Integer; MinValue, MaxValue : Integer);
begin
  if (MinValue <= MaxValue) then
  begin
    if (Value < MinValue) then
      Value := MinValue
    else if (Value > MaxValue) then
      Value := MaxValue;
  end;
end;

// -----------------------------------------------------------------------------

function TimeMsToString(const TimeMS: Integer; const DecimalSeparator : string) : string;
var
  hh, min, sec, ms: Integer;
begin
  ms := TimeMs div 1000;
  hh := ms div 3600;
  min := ms mod 3600 div 60;
  sec := ms mod 3600 mod 60;
  ms := TimeMS - (hh * 3600 * 1000) - (min * 60 * 1000) - (sec * 1000);
  Result := Format('%2.2d:%2.2d:%2.2d%s%3.3d', [hh, min, sec, DecimalSeparator, ms])
end;

// -----------------------------------------------------------------------------

function TimeMsToSSAString(const TimeMS: Integer) : string;
var
  hh, min, sec, ms, cs: Integer;
begin
  ms := TimeMs div 1000;
  hh := ms div 3600;
  min := ms mod 3600 div 60;
  sec := ms mod 3600 mod 60;
  ms := TimeMS - (hh * 3600 * 1000) - (min * 60 * 1000) - (sec * 1000);
  cs := ms div 10;
  Result := Format('%d:%2.2d:%2.2d%s%2.2d', [hh, min, sec, '.', cs])
end;

//------------------------------------------------------------------------------

function TimeStringToMs(const Time : string) : Integer;
  var h, m, s, ms: Integer;
begin
  Result := -1;
  // 00:50:06,969 or
  // 00:50:06.969
  // 123456789012
  if Length(Time) < 8 then
    Exit;
  if (Time[3] <> ':') or (Time[6] <> ':') then
    Exit;
  h := StrToIntDef(Copy(Time, 1,2),-1);
  if (h = -1) then
    Exit;
  m := StrToIntDef(Copy(Time, 4,2),-1);
  if (m = -1) then
    Exit;
  s := StrToIntDef(Copy(Time, 7,2),-1);
  if (s = -1) then
    Exit;
  ms := StrToIntDef(Copy(Time, 10,3),-1);
  if (ms = -1) then
    Exit;
  Result := h * 3600000 + m * 60000 + s * 1000 + ms;
end;

//------------------------------------------------------------------------------

function TimeStringToMS_SSA(Time : string) : Integer;
  var h, m, s, ms: Integer;
begin
  Result := -1;
  // 00:50:06.96
  // 123456789012
  if Length(Time) < 8 then
    Exit;
  if Time[2] = ':' then
    Time := '0' + Time;
  if (Time[3] <> ':') or (Time[6] <> ':') then
    Exit;
  h := StrToIntDef(Copy(Time, 1,2),-1);
  if (h = -1) then
    Exit;
  m := StrToIntDef(Copy(Time, 4,2),-1);
  if (m = -1) then
    Exit;
  s := StrToIntDef(Copy(Time, 7,2),-1);
  if (s = -1) then
    Exit;
  ms := StrToIntDef(Copy(Time, 10,2),-1);
  if (ms = -1) then
    Exit;
  Result := h * 3600000 + m * 60000 + s * 1000 + 10 * ms;
end;

// -----------------------------------------------------------------------------

function TimeMsToCUE(const TimeMS: Integer) : string;
var
  hh, min, sec, ms, ff: Integer;
begin
  ms := TimeMs div 1000;
  hh := ms div 3600;
  min := ms mod 3600 div 60;
  sec := ms mod 3600 mod 60;
  ms := TimeMS - (hh * 3600 * 1000) - (min * 60 * 1000) - (sec * 1000);
  ff := Round(ms / (1000 / 75));
  Result := Format('%2.2d:%2.2d:%2.2d', [min, sec, ff])
end;

//------------------------------------------------------------------------------

function IsTimeStampsLine(const Line : string; var Start, Stop : Integer) : Boolean;
var i : integer;
    SS : string;
begin
  Result := False;
  i := Pos('-->',Line);
  if i > 0 then
  begin
    SS := Trim(Copy(Line,1,i-1));
    Start := TimeStringToMs(SS);
    SS := Trim(Copy(Line,i+3,Length(Line)));
    Stop := TimeStringToMs(SS);
    Result := (Start <> -1) and (Stop <> -1);
  end
end;

//------------------------------------------------------------------------------

function StringConvertShrinkSpace(const s : WideString) : WideString;
var i : integer;
  LastSpace :  Boolean;
  AddSpace :  Boolean;
begin
  Result := '';
  LastSpace := True;
  AddSpace := False;
  for i:=1 to Length(s) do
  begin
    if (s[i] in [WideChar(' '), WideChar(#13), WideChar(#10), WideChar('|')]) then
    begin
      if not LastSpace then
        AddSpace := True;
      LastSpace := True;
    end
    else
    begin
      if AddSpace then
        Result := Result + ' ';
      AddSpace := False;
      Result := Result + s[i];
      LastSpace := False;
    end;
  end;
end;

//------------------------------------------------------------------------------

function StringConvertPipeToSpace(const s : WideString) : WideString;
var i : integer;
begin
  Result := '';
  for i:=1 to Length(s) do
  begin
    if (s[i] = '|') then
      Result := Result + ' '
    else
      Result := Result + s[i]
  end;
end;

//------------------------------------------------------------------------------

function StringConvertPipeToCRLF(const s : WideString) : WideString;
var i : integer;
begin
  Result := '';
  for i:=1 to Length(s) do
  begin
    if (s[i] = '|') then
      Result := Result + #13#10
    else
      Result := Result + s[i]
  end;
end;

//------------------------------------------------------------------------------

function StringConvertCRLFToPipe(const s : WideString) : WideString;
var i : integer;
begin
  Result := '';
  i := 1;
  while (i <= Length(s)) do
  begin
    if (s[i] = #13) then
    begin
      Result := Result + '|';
      Inc(i);
    end
    else
      Result := Result + s[i];
    Inc(i);
  end;
end;

//------------------------------------------------------------------------------

function StringConvertPipeToBR(const s : WideString) : WideString;
var i : integer;
begin
  Result := '';
  for i:=1 to Length(s) do
  begin
    if (s[i] = '|') then
      Result := Result + '<br>'
    else
      Result := Result + s[i]
  end;
end;

//------------------------------------------------------------------------------

function StringConvertCRLFToBR(const s : WideString) : WideString;
var i : integer;
begin
  Result := '';
  i := 1;
  while (i <= Length(s)) do
  begin
    if (s[i] = #13) then
    begin
      Result := Result + '<br>';
      Inc(i);
    end
    else
      Result := Result + s[i];
    Inc(i);
  end;
end;

//------------------------------------------------------------------------------

function GetFileVersionComponents(Filename : string; var c1, c2, c3, c4 : Integer) : Boolean;
var VersionInfoSize : Cardinal;
    dwHandle : Cardinal;
    VersionInfo : Pointer;
    VersionValue : PVSFixedFileInfo;
    VersionValueSize : Cardinal;
begin
  Result := False;
  c1 := 0; c2 := 0; c3 := 0; c4 := 0;
  VersionInfoSize := GetFileVersionInfoSize(PChar(Filename), dwHandle);
  if (VersionInfoSize > 0) then
  begin
    GetMem(VersionInfo, VersionInfoSize);
    if GetFileVersionInfo(PChar(Filename), dwHandle, VersionInfoSize, VersionInfo) then
    begin
      if VerQueryValue(VersionInfo, '\', Pointer(VersionValue), VersionValueSize) then
      begin
        Result := True;      
        c1 := VersionValue.dwFileVersionMS shr 16;
        c2 := VersionValue.dwFileVersionMS and $FFFF;
        c3 := VersionValue.dwFileVersionLS shr 16;
        c4 := VersionValue.dwFileVersionLS and $FFFF;
      end;
    end;
    FreeMem(VersionInfo, VersionInfoSize);
  end;
end;

//------------------------------------------------------------------------------

function GetFileVersionString(Filename : string) : string;
var c1, c2, c3, c4 : Integer;
begin
  if GetFileVersionComponents(Filename, c1, c2, c3, c4) then
    Result := Format('%d.%d.%d.%d', [c1, c2, c3, c4])
  else
    Result := '';
end;

//==============================================================================
// Class that keep the file version
//==============================================================================

constructor TFileVersion.Create(Filename : string);
begin
  FFileParsed := False;
  FFilename := Filename;
end;

//------------------------------------------------------------------------------

function TFileVersion.ParseFile : Boolean;
var c1, c2, c3, c4 : Integer;
begin
  Result := GetFileVersionComponents(FFilename, c1, c2, c3, c4);
  FFileParsed := True;
  if c4>9 then
    FVersionString := Format('%d.%d.%d.%d', [c1, c2, c3, c4])
  else FVersionString := Format('%d.%d.%d.0%d', [c1, c2, c3, c4]);
  FDisplayVersionString := Format('%d.%d.%d.%d', [c1, c2, c3, c4]);
  if c3 <> 0 then
    FShortVersionString := Format('%d.%d.%d', [c1, c2, c3])
  else
    FShortVersionString := Format('%d.%d', [c1, c2]);
end;

//------------------------------------------------------------------------------

function TFileVersion.GetVersionString : string;
begin
  if not FFileParsed then
    ParseFile;
  Result := FVersionString;
end;

//------------------------------------------------------------------------------

function TFileVersion.GetDisplayVersionString : string;
begin
  if not FFileParsed then
    ParseFile;
  Result := FDisplayVersionString;
end;

//------------------------------------------------------------------------------

function TFileVersion.GetShortVersionString : string;
begin
  if not FFileParsed then
    ParseFile;
  Result := FShortVersionString;
end;

//==============================================================================
// Equivalent of Pos but on TStream
//==============================================================================

procedure StreamWriteUTF8(Stream : TStream; const S : string);
var U : UTF8String;
begin
  U := UTF8String(S);
  if Length(U) > 0 then
    Stream.WriteBuffer(U[1], Length(U));
end;

function StreamReadAnsi(Stream : TStream; Count : Integer) : string;
var A : RawByteString;
begin
  Result := '';
  if Count <= 0 then
    Exit;
  SetLength(A, Count);
  SetLength(A, Stream.Read(A[1], Count));
  Result := UTF8ToString(A);
end;

function ByteCharsToUTF8String(const S : string) : string;
var A : RawByteString;
    i : Integer;
begin
  SetLength(A, Length(S));
  for i := 1 to Length(S) do
    A[i] := AnsiChar(Byte(Ord(S[i])));
  Result := UTF8ToString(A);
end;

// FIX (Unicode port, fork): the stream is read one BYTE at a time, into an
// AnsiChar (a Char is 2 bytes: its other byte was left as it was, so the
// marks were never found).
function PosStream(const SubString : string; Stream : TStream; StartPos : Integer = -1) : Integer;
var i : Integer;
    c : AnsiChar;
    OriginalPos : Int64;
begin
  Result := -1;
  OriginalPos := Stream.Position;
  if StartPos <> -1 then
    Stream.Seek(StartPos, soFromBeginning);
  i := 1;
  while (Stream.Read(c,1) = 1) do
  begin
    if SubString[i] = Char(c) then
    begin
      if (i = Length(SubString)) then
      begin
        Result := Stream.Position - i;
        Break;
      end;
      Inc(i);
    end
    else
      i := 1
  end;
  // Restore position
  Stream.Position := OriginalPos;
end;

// -----------------------------------------------------------------------------

function PosStreamEx(const SubString : string; Stream : TStream; StartPos, StopPos : Integer) : Integer;
var i : Integer;
    c : AnsiChar;
    OriginalPos : Int64;
    WalkLen : Integer;
begin
  Result := -1;
  OriginalPos := Stream.Position;
  Stream.Seek(StartPos, soFromBeginning);
  WalkLen := StopPos - StartPos;
  i := 1;
  while (Stream.Read(c,1) = 1) and (WalkLen > 0) do
  begin
    if SubString[i] = Char(c) then
    begin
      if (i = Length(SubString)) then
      begin
        Result := Stream.Position - i;
        Break;
      end;
      Inc(i);
    end
    else
      i := 1;
    Dec(WalkLen);
  end;
  // Restore position
  Stream.Position := OriginalPos;
end;

//==============================================================================

// From Indy components a bit modified
function URLDecode(ASrc: string): string;
var
  i: integer;
  ESC: string[2];
  CharCode: integer;
begin
  Result := '';
  ASrc := StringReplace(ASrc, '+', ' ', [rfReplaceAll]);
  i := 1;
  while i <= Length(ASrc) do
  begin
    if ASrc[i] <> '%' then
    begin
      Result := Result + ASrc[i]
    end
    else
    begin
      Inc(i); // skip the % char
      ESC := Copy(ASrc, i, 2); // Copy the escape code
      Inc(i, 1); // Then skip it.
      CharCode := StrToIntDef('$' + ESC, -1);
      if (CharCode > 0) and (CharCode < 256) then begin
        Result := Result + Char(CharCode);
      end;
    end;
    Inc(i);
  end;
end;

// =============================================================================
// Shell extension registration
// =============================================================================

function IsRegistryClassesRootKeyWritable : Boolean;
var hResultKey : HKEY;
    OpenResult :Integer;
begin
  OpenResult := RegOpenKeyEx(HKEY_CLASSES_ROOT, nil, 0, KEY_WRITE, hResultKey);
  if (OpenResult = ERROR_SUCCESS) then
  begin
    Result := True;
    RegCloseKey(hResultKey);
  end
  else
    Result := False;
end;

procedure ShellRegisterExtension(Extension, AppName, DocType, Executable : string; IconIndex : Integer);
var
  Reg: TRegistry;
  s : string;
begin
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CLASSES_ROOT;
    // Add extension
    Reg.OpenKey('.' + Extension, True);
    try
      s := Reg.ReadString('');
      if (s <> '') and (s <> AppName + '.' + DocType) then
      begin
        // Save key
        Reg.WriteString(AppName + '.sav', s);
      end;
      Reg.WriteString('', AppName + '.' + DocType);
    finally
      Reg.CloseKey;
    end;
    Reg.CreateKey(AppName + '.' + DocType);
    // Add command
    Reg.OpenKey(AppName + '.' + DocType + '\shell\open\command', True);
    try
      Reg.WriteString('', Executable + ' "%1"');
    finally
      Reg.CloseKey;
    end;
    if (IconIndex <> -1) then
    begin
      // Add icon
      Reg.OpenKey(AppName + '.' + DocType + '\DefaultIcon\', True);
      try
        Reg.WriteString('', Executable + ',' + IntToStr(IconIndex));
      finally
        Reg.CloseKey;
      end;
    end;
  finally
    Reg.Free;
  end;
  SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
end;

//------------------------------------------------------------------------------

function ShellIsExtensionRegistered(Extension, AppName, DocType, Executable : string) : Boolean;
var
  Reg: TRegistry;
  s : string;
begin
  Result := False;
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CLASSES_ROOT;
    if Reg.OpenKey('.' + Extension, False) = True then
    begin
      s := Reg.ReadString('');
      Reg.CloseKey;
      if (AppName + '.' + DocType) = s then
      begin
        if Reg.OpenKey(AppName + '.' + DocType + '\shell\open\command', False) = True then
        begin
          s := Reg.ReadString('');
          Reg.CloseKey;
          if (Executable + ' "%1"') = s then
            Result := True;
        end;
      end;
    end
  finally
    Reg.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure ShellUnRegisterExtension(Extension, AppName, DocType, Executable : string);
var
  Reg: TRegistry;
  s : string;
begin
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CLASSES_ROOT;
    if Reg.OpenKey('.' + Extension, False) = True then
    begin
      s := Reg.ReadString(AppName + '.sav');
      if (s <> '') then
      begin
        // restore
        Reg.WriteString('', s);
        // delete '.sav'
        Reg.DeleteValue(AppName + '.sav');
        Reg.CloseKey;
      end
      else
      begin
        // nothing to restore delete whole key
        Reg.CloseKey;
        Reg.DeleteKey('.' + Extension);
      end;
    end;
    // Delete our command key
    Reg.DeleteKey(AppName + '.' + DocType);
  finally
    Reg.Free;
  end;
end;

// =============================================================================
// Shell extension registration HKCU
// =============================================================================

function IsRegistryCurrentUserRootKeyWritable : Boolean;
var hResultKey : HKEY;
    OpenResult :Integer;
begin
  OpenResult := RegOpenKeyEx(HKEY_CURRENT_USER, nil, 0, KEY_WRITE, hResultKey);
  if (OpenResult = ERROR_SUCCESS) then
  begin
    Result := True;
    RegCloseKey(hResultKey);
  end
  else
    Result := False;
end;

//------------------------------------------------------------------------------

procedure ShellRegisterCurrentUserExtension(Extension, AppName, DocType, Executable : string; IconIndex : Integer);
const
  HKCUClassesRoot = '\Software\Classes\';
var
  Reg: TRegistry;
  s : string;
begin
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    // Add extension
    Reg.OpenKey(HKCUClassesRoot + '.' + Extension, True);
    try
      s := Reg.ReadString('');
      if (s <> '') and (s <> AppName + '.' + DocType) then
      begin
        // Save key
        Reg.WriteString(AppName + '.sav', s);
      end;
      Reg.WriteString('', AppName + '.' + DocType);
    finally
      Reg.CloseKey;
    end;
    Reg.CreateKey(HKCUClassesRoot + AppName + '.' + DocType);
    // Add command
    Reg.OpenKey(HKCUClassesRoot + AppName + '.' + DocType + '\shell\open\command', True);
    try
      Reg.WriteString('', Executable + ' "%1"');
    finally
      Reg.CloseKey;
    end;
    if (IconIndex <> -1) then
    begin
      // Add icon
      Reg.OpenKey(HKCUClassesRoot + AppName + '.' + DocType + '\DefaultIcon\', True);
      try
        Reg.WriteString('', Executable + ',' + IntToStr(IconIndex));
      finally
        Reg.CloseKey;
      end;
    end;
  finally
    Reg.Free;
  end;
  SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
end;

//------------------------------------------------------------------------------

function ShellIsCurrentUserExtensionRegistered(Extension, AppName, DocType, Executable : string) : Boolean;
const
  HKCUClassesRoot = '\Software\Classes\';
var
  Reg: TRegistry;
  s : string;
begin
  Result := False;
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKey(HKCUClassesRoot + '.' + Extension, False) = True then
    begin
      s := Reg.ReadString('');
      Reg.CloseKey;
      if (AppName + '.' + DocType) = s then
      begin
        if Reg.OpenKey(HKCUClassesRoot + AppName + '.' + DocType + '\shell\open\command', False) = True then
        begin
          s := Reg.ReadString('');
          Reg.CloseKey;
          if (Executable + ' "%1"') = s then
            Result := True;
        end;
      end;
    end
  finally
    Reg.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure ShellUnRegisterCurrentUserExtension(Extension, AppName, DocType, Executable : string);
const
  HKCUClassesRoot = '\Software\Classes\';
var
  Reg: TRegistry;
  s : string;
begin
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKey(HKCUClassesRoot + '.' + Extension, False) = True then
    begin
      s := Reg.ReadString(AppName + '.sav');
      if (s <> '') then
      begin
        // restore
        Reg.WriteString('', s);
        // delete '.sav'
        Reg.DeleteValue(AppName + '.sav');
        Reg.CloseKey;
      end
      else
      begin
        // nothing to restore delete whole key
        Reg.CloseKey;
        Reg.DeleteKey(HKCUClassesRoot + '.' + Extension);
      end;
    end;
    // Delete our command key
    Reg.DeleteKey(HKCUClassesRoot + AppName + '.' + DocType);
  finally
    Reg.Free;
  end;
  SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
end;

//------------------------------------------------------------------------------

// FEATURE: "Create new VSS project" in the right-click menu of video files
// (on Windows 11 it's under "Show more options"). Written for the current
// user only (HKCU, no administrator rights needed), under
// Software\Classes\SystemFileAssociations\.<ext>\shell - that adds a menu
// entry WITHOUT touching the program that opens the file on double click.
// Shown only when one file is selected (MultiSelectModel = Single), so a
// multi-selection never starts several VSS at once.
const
  VIDEO_CONTEXT_MENU_EXTENSIONS : array[0..7] of string =
    ('mkv', 'mp4', 'avi', 'mov', 'webm', 'wmv', 'ts', 'm2ts');
  VIDEO_CONTEXT_MENU_VERB = 'VisualSubSync_Baguette.CreateProject';
  VIDEO_CONTEXT_MENU_CAPTION = 'Create new VisualSubSync_Baguette project';

function VideoContextMenuKey(const Extension : string) : string;
begin
  Result := '\Software\Classes\SystemFileAssociations\.' + Extension +
    '\shell\' + VIDEO_CONTEXT_MENU_VERB;
end;

function VideoContextMenuCommand(const Executable : string) : string;
begin
  Result := '"' + Executable + '" ' + NEW_PROJECT_SWITCH + ' "%1"';
end;

procedure ShellRegisterVideoContextMenu(const Executable : string);
var
  Reg : TRegistry;
  i : Integer;
begin
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    for i := Low(VIDEO_CONTEXT_MENU_EXTENSIONS) to High(VIDEO_CONTEXT_MENU_EXTENSIONS) do
    begin
      if Reg.OpenKey(VideoContextMenuKey(VIDEO_CONTEXT_MENU_EXTENSIONS[i]), True) then
      try
        Reg.WriteString('', VIDEO_CONTEXT_MENU_CAPTION);
        Reg.WriteString('Icon', Executable + ',0');
        Reg.WriteString('MultiSelectModel', 'Single');
      finally
        Reg.CloseKey;
      end;
      if Reg.OpenKey(VideoContextMenuKey(VIDEO_CONTEXT_MENU_EXTENSIONS[i]) + '\command', True) then
      try
        Reg.WriteString('', VideoContextMenuCommand(Executable));
      finally
        Reg.CloseKey;
      end;
    end;
  finally
    Reg.Free;
  end;
  SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
end;

procedure ShellUnRegisterVideoContextMenu;
var
  Reg : TRegistry;
  i : Integer;
begin
  Reg := TRegistry.Create;
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    // Only our own verb key (and its "command" subkey) is removed - the
    // extension keys above it may hold other programs' entries.
    for i := Low(VIDEO_CONTEXT_MENU_EXTENSIONS) to High(VIDEO_CONTEXT_MENU_EXTENSIONS) do
      if Reg.KeyExists(VideoContextMenuKey(VIDEO_CONTEXT_MENU_EXTENSIONS[i])) then
        Reg.DeleteKey(VideoContextMenuKey(VIDEO_CONTEXT_MENU_EXTENSIONS[i]));
  finally
    Reg.Free;
  end;
  SHChangeNotify(SHCNE_ASSOCCHANGED, SHCNF_IDLIST, nil, nil);
end;

// True only if the entry exists AND points to this exe (so a copy of VSS in
// another folder shows the option as off, and turning it on re-points it).
function ShellIsVideoContextMenuRegistered(const Executable : string) : Boolean;
var
  Reg : TRegistry;
begin
  Result := False;
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly(VideoContextMenuKey(VIDEO_CONTEXT_MENU_EXTENSIONS[0]) + '\command') then
    try
      Result := SameText(Reg.ReadString(''), VideoContextMenuCommand(Executable));
    finally
      Reg.CloseKey;
    end;
  finally
    Reg.Free;
  end;
end;

// -----------------------------------------------------------------------------

function ReadLineStream(Stream : TStream; var s : string) : Boolean;
var c : Char;
begin
  s := '';
  while Stream.Read(c,1) = 1 do
  begin
    if (c = #10) then
      Break
    else if (c = #13) then
      Continue;
    s := s + c;
  end;
  Result := (Stream.Position = Stream.Size) and (s = '');
end;

// -----------------------------------------------------------------------------

function RPos(const Substr, S: WideString): Integer;
var i,j : integer;
begin
  i := Length(S);
  j := Length(Substr);
  while (i > 0) do
  begin
    if S[i] = Substr[j] then
    begin
      Dec(j);
      if j = 0 then
      begin
        Result := i;
        Exit;
      end;
    end
    else
      j := Length(Substr);
    Dec(i);
  end;
  Result := 0;
end;

// -----------------------------------------------------------------------------

function Font2String(Font : TFont) : string;
begin
  Result := Font.Name + ',' +
    IntToStr(Font.Size) + ',' +
    IntToStr(Byte(Font.Style)) + ',' +
    IntToStr(Byte(Font.Charset)) + ',' +
    ColorToString(Font.Color);
end;

// -----------------------------------------------------------------------------

procedure String2Font(s : string; Font : TFont);
var ea : TStringDynArray;
begin
  Explode(',', s, ea);
  if (Length(ea) = 5) and Assigned(Font) then
  begin
    Font.Name := Trim(ea[0]);
    Font.Size := StrToIntDef(Trim(ea[1]), 12);
    Font.Style := TFontStyles(Byte(StrToIntDef(Trim(ea[2]), 0)));
    Font.Charset := StrToIntDef(Trim(ea[3]), 0);
    Font.Color := StringToColor(Trim(ea[4]));
  end;
end;

// -----------------------------------------------------------------------------

procedure String2FontNoSetColor(s : string; Font : TFont);
var ea : TStringDynArray;
begin
  Explode(',', s, ea);
  if (Length(ea) = 5) and Assigned(Font) then
  begin
    Font.Name := Trim(ea[0]);
    Font.Size := StrToIntDef(Trim(ea[1]), 12);
    Font.Style := TFontStyles(Byte(StrToIntDef(Trim(ea[2]), 0)));
    Font.Charset := StrToIntDef(Trim(ea[3]), 0);
  end;
end;

// -----------------------------------------------------------------------------

procedure String2FontProperties(s : string; out Name : TFontName; out Size : Integer; out Style : TFontStyles; out Charset : TFontCharset; out Color : TColor);
var ea : TStringDynArray;
begin
  Explode(',', s, ea);
  if (Length(ea) = 5) then
  begin
    Name := Trim(ea[0]);
    Size := StrToIntDef(Trim(ea[1]), 12);
    Style := TFontStyles(Byte(StrToIntDef(Trim(ea[2]), 0)));
    Charset := StrToIntDef(Trim(ea[3]), 0);
    Color := StringToColor(Trim(ea[4]));
  end;
end;


// =============================================================================
// Implode/Explode from http://www.swissdelphicenter.ch/en/showcode.php?id=1326
// =============================================================================

function Implode(const cSeparator: String; const cArray: TStringDynArray): String;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to Length(cArray) -1 do begin
    Result := Result + cSeparator + cArray[i];
  end;
  System.Delete(Result, 1, Length(cSeparator));
end;

// -----------------------------------------------------------------------------

function ExplodeW(const cSeparator: WideString; const vString: WideString; var WordArray : TWideStringDynArray): Integer;
var
  i: Integer;
  S: WideString;
begin
  S := vString;
  SetLength(WordArray, 0);
  i := 0;
  while Pos(cSeparator, S) > 0 do begin
    SetLength(WordArray, Length(WordArray) + 1);
    WordArray[i] := Copy(S, 1, Pos(cSeparator, S) -1);
    Inc(i);
    S := Copy(S, Pos(cSeparator, S) + Length(cSeparator), Length(S));
  end;
  SetLength(WordArray, Length(WordArray) +1);
  WordArray[i] := Copy(S, 1, Length(S));

  if (Length(S) = 0) then
    Result := 0
  else
    Result := Length(WordArray);
end;


function Explode(const cSeparator: String; const vString: String; var WordArray : TStringDynArray): Integer;
var
  i: Integer;
  S: String;
begin
  S := vString;
  SetLength(WordArray, 0);
  i := 0;
  while Pos(cSeparator, S) > 0 do begin
    SetLength(WordArray, Length(WordArray) +1);
    WordArray[i] := Copy(S, 1, Pos(cSeparator, S) -1);
    Inc(i);
    S := Copy(S, Pos(cSeparator, S) + Length(cSeparator), Length(S));
  end;
  SetLength(WordArray, Length(WordArray) +1);
  WordArray[i] := Copy(S, 1, Length(S));

  if (Length(S) = 0) then
    Result := 0
  else
    Result := Length(WordArray);
end;

// -----------------------------------------------------------------------------

procedure TagSplit(const Text : WideString; var WordArray : TWideStringDynArray);
var
  i, i1 : integer;
  s : WideString;
  ssaType : Boolean;
begin
  SetLength(WordArray, 0);
  s := Text;
  ssaType := False;
  
  while (Length(s) > 0) do
  begin

    i1 := 0;
    for i:=1 to Length(s) do
    begin
      if (s[i] = '{') then
      begin
        if (i+2 < Length(s)) and
           (s[i+1] = '\') then
        begin
          i1 := i;
          ssaType := True;
          Break;
        end;
      end
      else
      if (s[i] = '<') then
      begin
        i1 := i;
        ssaType := False;        
        Break;
      end;
    end;

    i := i1;
    
    if (i > 0) then
    begin
      SetLength(WordArray, Length(WordArray)+1);
      WordArray[Length(WordArray)-1] := Copy(s, 1, i - 1);
      Delete(s, 1, i - 1);

      i1 := 0;
      if (ssaType = True) then
      begin
        for i:=1 to Length(s) do
        begin
          if (s[i] = '}') then
          begin
            i1 := i;
            Break;
          end
        end;
      end
      else
      begin
        for i:=1 to Length(s) do
        begin
          if (s[i] = '>') then
          begin
            i1 := i;
            Break;
          end
        end;
      end;

      i := i1;

      if(i > 0) then
      begin
        SetLength(WordArray, Length(WordArray)+1);
        WordArray[Length(WordArray)-1] := Copy(s, 1, i);
        Delete(s, 1, i);
      end
      else
      begin
        WordArray[Length(WordArray)-1] := WordArray[Length(WordArray)-1] + s;
        s := '';
      end;
    end
    else
    begin
      SetLength(WordArray, Length(WordArray)+1);
      WordArray[Length(WordArray)-1] := s;
      s := '';
    end;
  end;
end;

// -----------------------------------------------------------------------------

function StripTags(const Text : WideString) : WideString;
var i : Integer;
    WordArray : TWideStringDynArray;
begin
  TagSplit(Text, WordArray);
  Result := '';
  for i:=0 to Length(WordArray)-1 do
  begin
    if (i mod 2) = 0 then
      Result := Result + WordArray[i];
  end;
end;

function StripText(const Text : WideString) : WideString;
var i : Integer;
    WordArray : TWideStringDynArray;
begin
  TagSplit(Text, WordArray);
  Result := '';
  for i:=0 to Length(WordArray)-1 do
  begin
    if (i mod 2) = 1 then
      Result := Result + WordArray[i];
  end;
end;

// A strip tag that keep new lines inside tag
function StripTagsKeepNL(const Text: WideString) : WideString;
var i, NLCount, j : Integer;
    WordTagArray : TWideStringDynArray;
begin
  TagSplit(Text, WordTagArray);
  Result := '';  
  for i:=0 to Length(WordTagArray)-1 do
  begin
    if (i mod 2) = 0 then
    begin
      Result := Result + WordTagArray[i];
    end
    else
    begin
      // Check if there is new lines in tag
      NLCount := WideStringCount(WordTagArray[i], CRLF);
      for j := 0 to NLCount-1 do
      begin
        Result := Result + CRLF;
      end;
    end;
  end;
end;

// -----------------------------------------------------------------------------

// FIX: ExtractRelativePath only knows "\". A project opened as
// "C:/folder/x.vssprj" (forward slashes: command line, drag and drop from
// some programs) had its files saved as "..\folder\file" (the whole base
// taken as one folder name, and the drive dropped), so the next open looked
// for them in the wrong folder ("Can't open peak file"). Both paths are made
// full, with "\", first.
function WideMakeRelativePath(const BaseName, DestName : WideString) : WideString;
begin
  if Trim(DestName) = '' then
  begin
    Result := '';
    Exit;
  end;
  Result := WideExtractRelativePath(
    ExpandFileName(StringReplace(BaseName, '/', '\', [rfReplaceAll])),
    ExpandFileName(StringReplace(DestName, '/', '\', [rfReplaceAll])));
end;

// -----------------------------------------------------------------------------

function WideIsAbsolutePath(const Path : WideString) : Boolean;
begin
  Result := (Pos(WideString(':'), Path) = 2) or (Pos(WideString('\\'), Path) = 1);
end;

// -----------------------------------------------------------------------------

function WideResolvePath(Filename : WideString) : WideString;
var i, j, p : integer;
    PathElem : WideString;
begin
  i := 1;
  p := 1;
  Filename := StringReplace(Filename, '/', '\', [rfReplaceAll]);
  while (p <> 0) do
  begin
    p := PosEx('\', Filename, i);
    if (p > 0) then
      PathElem := Copy(Filename, i, p-i)
    else
      PathElem := Copy(Filename, i, Length(Filename));

    if (PathElem = '..') then
    begin
      j := Length(Result);
      while (j > 0) and (Result[j] <> '\') do
        Dec(j);
      Delete(Result, j, Length(Result));
    end
    else if (PathElem <> '.') and (PathElem <> '') then
      Result := Result + '\' + PathElem;
    i := p+1;
  end;
  // Remove slash at start
  Delete(Result, 1, 1);
  // Check for network path
  if (Pos(WideString('\\'), Filename) = 1) then
    Result := '\\' + Result; 
end;

// -----------------------------------------------------------------------------

function WideResolveRelativePath(const BaseName, DestName : WideString) : WideString;
begin
  if WideIsAbsolutePath(DestName) then
    Result := DestName
  else if (Length(Trim(DestName)) > 0) then
  begin
    Result := WideExtractFilePath(BaseName);
    Result := Result + DestName;
    Result := WideResolvePath(Result);
  end
  else
    Result := '';
end;

// -----------------------------------------------------------------------------

function ABGRColor2AssColorString(Input: Cardinal): WideString;
var
  R,G,B,A : Byte;
begin
  R := (Input and $000000FF);
  G := (Input and $0000FF00) shr 8;
  B := (Input and $00FF0000) shr 16;
  A := (Input and $FF000000) shr 24;
  Result := Format('&H%.2x%.2x%.2x%.2x', [A, B, G, R]);
end;

// -----------------------------------------------------------------------------

function AssColorString2ABGR(Color: string): Cardinal;
var ColorInt : Cardinal;
    R, G, B, A : Cardinal;
    CleanColor : string;
    Len : Cardinal;
begin
  ColorInt := 0;
  if (Length(Color) > 0) then
  begin
    // &HAABBGGRR& or &HAABBGGRR& or &HBBGGRR&
    if Pos('&H',Color) = 1 then
    begin
      // ASS hexadecimal color
      // &HAABBGGRR& or &HAABBGGRR& or &HBBGGRR&
      CleanColor := StringReplace(Color, '&', '', [rfReplaceAll]);
      CleanColor := StringReplace(CleanColor, 'H', '', [rfReplaceAll]);
      Len := Length(CleanColor);
      R := StrToIntDef('$' + Copy(CleanColor, Len-1, 2), 0);
      G := StrToIntDef('$' + Copy(CleanColor, Len-3, 2), 0);
      B := StrToIntDef('$' + Copy(CleanColor, Len-5, 2), 0);
      if (Len > 6) then
        A := StrToIntDef('$' + Copy(CleanColor, Len-7, 2), 0)
      else
        A := 0;
      ColorInt := (A shl 24) or (B shl 16) or (G shl 8) or R;
    end
    else
    begin
      // SSA/ASS decimal color
      // FIX: SSA files write colors as signed numbers (e.g. a BackColour
      // of -2147483640): put in a Cardinal, that raised a range check
      // error and the file could not be opened. The 32 bits are kept.
      ColorInt := Cardinal(StrToInt64Def(Trim(Color), 0) and $FFFFFFFF);
    end;
  end;
  Result := ColorInt;
end;

// -----------------------------------------------------------------------------

function GetUserApplicationDataFolder : WideString;
var FolderName : WideString;
begin
  SetLength(FolderName, MAX_PATH);
  if SHGetSpecialFolderPathW(0, @FolderName[1], CSIDL_APPDATA, False) then
    Result := PWideChar(@FolderName[1])
  else
    Result := '';
end;
// -----------------------------------------------------------------------------

function GetUserDocumentsFolder : WideString;
var FolderName : WideString;
begin
  SetLength(FolderName, MAX_PATH);
  if SHGetSpecialFolderPathW(0, @FolderName[1], CSIDL_PERSONAL, False) then
    Result := PWideChar(@FolderName[1])
  else
    Result := '';
end;
// -----------------------------------------------------------------------------

function GetTemporaryFolder : WideString;
var TmpFolderLen : Cardinal;
begin
  SetLength(Result, MAX_PATH);
  TmpFolderLen := GetTempPath(MAX_PATH, @Result[1]);
  if (TmpFolderLen > 0) then
    SetLength(Result, TmpFolderLen)
  else
    Result := '';
end;

// -----------------------------------------------------------------------------

// Strictly checks whether a file's raw bytes are well-formed UTF-8, with no
// dependency on a BOM being present. Used to catch UTF-8-without-BOM
// subtitle files (common - this app itself offers a "Save as UTF8" option
// when creating a project) that TStringList.LoadFromFile would otherwise
// silently misread as the system ANSI codepage: single-byte ANSI decoding
// never fails outright (every byte value maps to *some* character), so a
// Greek UTF-8 file misread that way doesn't raise an exception - it just
// produces garbled/mojibake text. MultiByteToWideChar with
// MB_ERR_INVALID_CHARS is a reliable, strict validity check: it fails
// (returns 0) unless every byte sequence in the file is genuinely valid
// UTF-8, so a real ANSI/Greek-codepage file (which is essentially never
// also valid UTF-8 for anything beyond plain ASCII) is correctly rejected.
function IsValidUTF8File(const Filename : WideString) : Boolean;
var
  Stream : TFileStream;
  Bytes : TBytes;
begin
  Result := False;
  Stream := TFileStream.Create(Filename, fmOpenRead or fmShareDenyWrite);
  try
    if Stream.Size = 0 then Exit;
    SetLength(Bytes, Stream.Size);
    Stream.ReadBuffer(Bytes[0], Stream.Size);
  finally
    Stream.Free;
  end;
  Result := MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS,
    PAnsiChar(@Bytes[0]), Length(Bytes), nil, 0) > 0;
end;

// -----------------------------------------------------------------------------

// Based on StringReplace
function WideStringFind(const Offset : Integer; const S, Pattern: WideString;
  IgnoreCase: Boolean = False; WholeWord: Boolean = False): Integer;

  function IsWordSeparator(WC: WideChar): Boolean;
  begin
    Result := (WC = WideChar(#0))
           or IsWideCharSpace(WC)
           or IsWideCharPunct(WC);
  end;

var
  SearchStr, Patt: WideString;
  Off: Integer;
  PrevChar, NextChar: WideChar;
begin
  Result := 0;
  if (Length(S) <= 0) then Exit;
  if (Length(Pattern) <= 0) then
  begin
    Result := 1;
    Exit;
  end;
  if IgnoreCase then
  begin
    SearchStr := WideUpperCase(S);
    Patt := WideUpperCase(Pattern);
  end else
  begin
    SearchStr := S;
    Patt := Pattern;
  end;
  Off := Offset;
  while (Off <= Length(SearchStr)) do
  begin
    Off := PosEx(Patt, SearchStr, Off);
    if Off = 0 then
    begin
      Break;
    end; // done

    if (WholeWord) then
    begin
      if (Off = 1) then
        PrevChar := WideChar(#0)
      else
        PrevChar := SearchStr[Off - 1];

      if Off + Length(Pattern) <= Length(SearchStr) then
        NextChar := SearchStr[Off + Length(Pattern)]
      else
        NextChar := WideChar(#0);

      if (not IsWordSeparator(PrevChar))
      or (not IsWordSeparator(NextChar)) then
      begin
        Off := Off + Length(Pattern);
        Continue;
      end;
    end;

    Result := Off;
    Break;
  end;
end;

// Based on StringReplace
function WideStringCount(const S, Pattern: WideString;
  IgnoreCase: Boolean = False; WholeWord: Boolean = False): Integer;

  function IsWordSeparator(WC: WideChar): Boolean;
  begin
    Result := (WC = WideChar(#0))
           or IsWideCharSpace(WC)
           or IsWideCharPunct(WC);
  end;

var
  SearchStr, Patt: WideString;
  Off: Integer;
  PrevChar, NextChar: WideChar;
begin
  Result := 0;
  if (Length(S) <= 0) then Exit;
  if (Length(Pattern) <= 0) then
  begin
    Result := 1;
    Exit;
  end;
  if IgnoreCase then
  begin
    SearchStr := WideUpperCase(S);
    Patt := WideUpperCase(Pattern);
  end else
  begin
    SearchStr := S;
    Patt := Pattern;
  end;
  Off := 1;
  while (Off <= Length(SearchStr)) do
  begin
    Off := PosEx(Patt, SearchStr, Off);
    if Off = 0 then
    begin
      Break;
    end; // done

    if (WholeWord) then
    begin
      if (Off = 1) then
        PrevChar := WideChar(#0)
      else
        PrevChar := SearchStr[Off - 1];

      if Off + Length(Pattern) <= Length(SearchStr) then
        NextChar := SearchStr[Off + Length(Pattern)]
      else
        NextChar := WideChar(#0);

      if (not IsWordSeparator(PrevChar))
      or (not IsWordSeparator(NextChar)) then
      begin
        Off := Off + Length(Pattern);
        Continue;
      end;
    end;

    Inc(Result);
    Inc(Off);
  end;
end;

// -----------------------------------------------------------------------------

// TODO : better convertion
// 1) convert SRT/SSA/XXX into an internal format
// 2) convert internal format into SRT/SSA/XXX
//
// font size: <font size="10"></font> <=> {\fs10}
// font color: <font color="#FF0000"></font> <=> {\1c&H000000&}

function ConvertSSAToSRT(Src : WideString) : WideString;
begin
  // Italic
  Result := StringReplace(Src, '{\i1}', '<i>', [rfReplaceAll]);
  Result := StringReplace(Result, '{\i0}', '</i>', [rfReplaceAll]);
  Result := StringReplace(Result, '{\i}', '</i>', [rfReplaceAll]);

  // Bold
  Result := StringReplace(Result, '{\b1}', '<b>', [rfReplaceAll]);
  Result := StringReplace(Result, '{\b0}', '</b>', [rfReplaceAll]);

  // Underline
  Result := StringReplace(Result, '{\u1}', '<u>', [rfReplaceAll]);
  Result := StringReplace(Result, '{\u0}', '</u>', [rfReplaceAll]);
end;

function ConvertSRTToSSA(Src : WideString) : WideString;
begin
  // Italic
  Result := StringReplace(Src, '<i>', '{\i1}', [rfReplaceAll]);
  Result := StringReplace(Result, '</i>', '{\i0}', [rfReplaceAll]);

  // Bold
  Result := StringReplace(Result, '<b>', '{\b1}', [rfReplaceAll]);
  Result := StringReplace(Result, '</b>', '{\b0}', [rfReplaceAll]);

  // Underline
  Result := StringReplace(Result, '<u>', '{\u1}', [rfReplaceAll]);
  Result := StringReplace(Result, '</u>', '{\u0}', [rfReplaceAll]);
end;

function ConvertNull(Src : WideString) : WideString;
begin
  Result := Src;
end;

// -----------------------------------------------------------------------------

function SwapColor(Color : Integer) : Integer;
begin
  Result := Color and $0000FF00;
  Result := Result or ((Color and $000000FF) shl 16);
  Result := Result or ((Color and $00FF0000) shr 16);
end;

// -----------------------------------------------------------------------------

function BinarySearch(IntArray : TIntegerDynArray; Value : Integer;
  Backward : Boolean = False) : Integer;
var Min, Mid, Max : Integer;
begin
  Min := Low(IntArray);
  Max := High(IntArray);
  Mid := (Max + Min) div 2;

  while (Min <= Max) do
  begin
    if (IntArray[Mid] < Value) then
      Min := Mid + 1
    else if (IntArray[Mid] > Value) then
      Max := Mid - 1
    else begin
      Result := Mid;
      Exit;
    end;
    Mid := (Max + Min) div 2;
  end;
  if Backward then
    Result := Max
  else
    Result := Min;
end;

// -----------------------------------------------------------------------------


procedure SaveToStreamWS(Stream : TStream; Value : WideString);
var SizeOfString : Integer;
begin
  SizeOfString := Length(Value);
  // Write the length of the WideString
  Stream.WriteBuffer(SizeOfString, SizeOf(SizeOfString));
  // Write the data
  Stream.WriteBuffer(Value[1], SizeOfString * SizeOf(WideChar));
end;

procedure LoadFromStreamWS(Stream : TStream; out Value : WideString);
var SizeOfString : Integer;
begin
  Stream.ReadBuffer(SizeOfString, SizeOf(SizeOfString));
  SetLength(Value, SizeOfString);
  Stream.ReadBuffer(Value[1], SizeOfString * SizeOf(WideChar));
end;

procedure SaveToStreamInt(Stream : TStream; Value : Integer);
begin
  Stream.WriteBuffer(Value, SizeOf(Value));
end;

procedure LoadFromStreamInt(Stream : TStream; out Value : Integer);
begin
  Stream.ReadBuffer(Value, SizeOf(Value));
end;

// -----------------------------------------------------------------------------

procedure SetRESelection(RichEdit : TTntRichEdit; Start, Len : Integer);
var cr : CHARRANGE;
begin
  cr.cpMin := Start;
  cr.cpMax := cr.cpMin + Len;
  RichEdit.Perform(EM_EXSETSEL, 0, Longint(@(cr)));
end;

procedure SetRESelectionColor(ARichEdit : TTntRichEdit; AColor : TColor);
var Format: CHARFORMAT2;
begin
  FillChar(Format, SizeOf(Format), 0);
  Format.cbSize := SizeOf(Format);
  Format.dwMask := CFM_COLOR;
  Format.crTextColor := ColorToRGB(AColor);
  ARichEdit.Perform(EM_SETCHARFORMAT, SCF_SELECTION, Longint(@Format));
end;

// Underline styles
const
  CFU_UNDERLINETHICK = 9;
  CFU_UNDERLINEWAVE = 8;
  CFU_UNDERLINEDASHDOTDOT = 7;
  CFU_UNDERLINEDASHDOT = 6;
  CFU_UNDERLINEDASH = 5;
  CFU_UNDERLINEDOTTED = 4;
  CFU_UNDERLINE = 1;
  CFU_UNDERLINENONE = 0;
  
const
  LF_FACESIZE_LOCAL = 32;

type
  // FIX: the bundled Delphi RTL's CHARFORMAT2 record is missing the
  // trailing bUnderlineColor field (added in RichEdit 8.0/msftedit.dll,
  // standard since Windows Vista - see MSDN CHARFORMAT2W). Declare our
  // own, complete version matching the official struct layout exactly
  // (natural/default alignment, same as the Win32 C struct - NOT packed)
  // so we can set bUnderlineColor correctly for a red squiggly
  // spell-check-style underline.
  TCharFormat2Full = record
    cbSize: UINT;
    dwMask: DWORD;
    dwEffects: DWORD;
    yHeight: LongInt;
    yOffset: LongInt;
    crTextColor: TColorRef;
    bCharSet: Byte;
    bPitchAndFamily: Byte;
    szFaceName: array[0..LF_FACESIZE_LOCAL-1] of WideChar;
    wWeight: Word;
    sSpacing: SmallInt;
    crBackColor: TColorRef;
    lcid: LCID;
    dwCookie: DWORD; // union with dwReserved in the C struct; only need one
    sStyle: SmallInt;
    wKerning: Word;
    bUnderlineType: Byte;
    bAnimation: Byte;
    bRevAuthor: Byte;
    bUnderlineColor: Byte;
  end;

procedure SetRECharFormat(ARichEdit: TTntRichEdit; AUnderlineType: Byte; AColor: Word);
var
  // The CHARFORMAT2 structure contains information about
  // character formatting in a rich edit control.
  Format: TCharFormat2Full;
begin
  FillChar(Format, SizeOf(Format), 0);
  with Format do
  begin
    cbSize := SizeOf(Format);
    // FIX: the previous code did "bUnderlineType := AUnderlineType or AColor"
    // (a commonly copy-pasted but incorrect online snippet). bUnderlineType
    // is a plain BYTE enum for the underline STYLE only (solid, dotted,
    // wave, etc.) - OR'ing a color value into it produces an invalid,
    // undefined style byte, which Windows silently falls back to
    // rendering as a plain solid underline in a default color (black).
    // The real Win32 CHARFORMAT2 API has a SEPARATE bUnderlineColor byte
    // field for this. AColor here is repurposed as that color index
    // (0=Black, 1=Blue, 2=Cyan, 3=LimeGreen, 4=Magenta, 5=Red, ...), and
    // dwEffects/dwMask must include CFE_UNDERLINE / CFM_UNDERLINE
    // alongside CFM_UNDERLINETYPE for it to take effect.
    dwMask := CFM_UNDERLINETYPE or CFM_UNDERLINE;
    // FIX: only set the CFE_UNDERLINE effect bit when we're actually
    // applying an underline (AUnderlineType <> CFU_UNDERLINENONE).
    // Previously dwEffects := CFE_UNDERLINE was set unconditionally, so
    // even the "clear formatting" calls (used on correctly-spelled words)
    // forced underline ON, underlining every word instead of just
    // misspellings. Per the CHARFORMAT2 docs: to turn a formatting
    // attribute OFF, set its bit in dwMask but leave it clear in
    // dwEffects.
    if AUnderlineType <> CFU_UNDERLINENONE then
      dwEffects := CFE_UNDERLINE
    else
      dwEffects := 0;
    bUnderlineType := AUnderlineType;
    bUnderlineColor := Byte(AColor);
    ARichEdit.Perform(EM_SETCHARFORMAT, SCF_SELECTION, Longint(@Format));
  end;
end;

procedure SetReUnderline(ARichEdit: TTntRichEdit; Underline : Boolean);
const
  CFU_UNDERLINECOLOR_RED = 5; // see color index list in SetRECharFormat's comment
begin
  if (Underline) then
    SetRECharFormat(ARichEdit, CFU_UNDERLINEWAVE, CFU_UNDERLINECOLOR_RED)
  else
    SetRECharFormat(ARichEdit, CFU_UNDERLINENONE, 0)
end;

// -------------------------------------------------------------------------------------------------

// FIX: WC2MB / MB2WC were written for Delphi 7, where "string" was an
// AnsiString (1 byte per character). In Delphi 12 "string" is a
// UnicodeString (2 bytes per character), so WC2MB wrote the ANSI bytes
// produced by WideCharToMultiByte two-per-character into the result and
// left the rest of the buffer as uninitialised memory. Every subtitle
// saved as ANSI (SRT, SSA/ASS, ... - and the temporary SRT used by the
// video preview) came out as "?" plus memory garbage; timings were fine.
// MB2WC had the same mistake in reverse.
//
// WC2MB now just returns the text unchanged: all its callers hand the
// result straight to WriteStringLnStream(s : AnsiString; ...), and that
// implicit UnicodeString -> AnsiString conversion already encodes it in
// the system ANSI code page - the same GetACP the old code used.
function WC2MB(S : WideString) : string;
begin
  Result := S;
end;

// MB2WC now does a real round trip through the system ANSI code page, so
// DetectCharsetDataLoss (WC2MB then MB2WC, compared with the original)
// correctly detects characters that can't be stored in ANSI.
// (MyTTntStringList.LoadFromStream_BOM no longer calls it - see there.)
function MB2WC(S : string) : WideString;
begin
  Result := WideString(string(AnsiString(S)));
end;

// FEATURE: encodes S as ANSI bytes in the given code page (e.g. 1253 for a
// Greek project, 1252 for an Italian one), so ANSI subtitle files are
// written with the SAME code page they are read with (the parsers decode
// ANSI files with the project's target language code page - see
// ReDecodeANSI in SRTParserUnit/SSAParserUnit), whatever the Windows
// language. The bytes are returned in a plain AnsiString on purpose: the
// subtitle writers pass it straight to WriteStringLnStream(s : AnsiString),
// same type, so Delphi copies the bytes as they are, with no conversion.
// Characters missing from the code page come out as '?' or a "best fit"
// look-alike - use CanBeStoredInCodePage first to detect that.
function WC2MB(S : WideString; CodePage : Cardinal) : AnsiString;
var Len : Integer;
begin
  Result := '';
  if Length(S) = 0 then
    Exit;
  Len := WideCharToMultiByte(CodePage, 0, PWideChar(S), Length(S), nil, 0, nil, nil);
  if Len <= 0 then
  begin
    // Unknown/unsupported code page: fall back to the system one rather
    // than losing the text altogether.
    Result := AnsiString(string(S));
    Exit;
  end;
  SetLength(Result, Len);
  WideCharToMultiByte(CodePage, 0, PWideChar(S), Length(S), PAnsiChar(Result), Len, nil, nil);
end;

// FEATURE: the reverse of WC2MB(S, CodePage) - decodes raw ANSI bytes
// written in the given code page.
function MB2WC(const S : AnsiString; CodePage : Cardinal) : WideString;
var Len : Integer;
begin
  Result := '';
  if Length(S) = 0 then
    Exit;
  Len := MultiByteToWideChar(CodePage, 0, PAnsiChar(S), Length(S), nil, 0);
  if Len <= 0 then
    Exit;
  SetLength(Result, Len);
  MultiByteToWideChar(CodePage, 0, PAnsiChar(S), Length(S), PWideChar(Result), Len);
end;

// FIX (0.9.4): True when ANSI bytes are Greek text (code page 1253): mostly
// letters from $C1 up (Greek), the accented vowels ($DC-$DF, $FC-$FE)
// frequent as in any Greek text, and no byte that does not exist in 1253
// (Cyrillic 1251 uses $FF and $D2), and almost no $C0 / $E0 (rare in Greek,
// the "a" of Cyrillic). Western texts are mostly a-z: not taken.
function LooksGreekANSI(const RawBytes : TBytes) : Boolean;
var i, Ascii, High, Accented, Rare : Integer;
    B : Byte;
begin
  Result := False;
  Ascii := 0; High := 0; Accented := 0; Rare := 0;
  for i := 0 to Length(RawBytes) - 1 do
  begin
    B := RawBytes[i];
    case B of
      Ord('A')..Ord('Z'), Ord('a')..Ord('z') : Inc(Ascii);
      // not in 1253
      $81, $88, $8A, $8C..$90, $98, $9A, $9C..$9F, $AA, $D2, $FF : Exit;
      $C0..$D1, $D3..$FE : Inc(High);
    end;
    if (B in [$DC..$DF, $FC..$FE]) then
      Inc(Accented);
    if (B = $C0) or (B = $E0) then
      Inc(Rare);
  end;
  Result := (High >= 20) and (High >= 2 * Ascii) and (Accented * 100 >= High * 3) and
    (Rare * 100 < High);
end;

// FEATURE: True when S survives a round trip through the given ANSI code
// page unchanged, i.e. saving it as ANSI in that code page loses nothing.
// A round trip (rather than just checking for '?') also catches "best fit"
// substitutions, e.g. a character silently replaced by a look-alike.
function CanBeStoredInCodePage(const S : WideString; CodePage : Cardinal) : Boolean;
begin
  Result := (MB2WC(WC2MB(S, CodePage), CodePage) = S);
end;

procedure MyTTntStringList.LoadFromStream_BOM(Stream: TStream; WithBOM: Boolean);
var
  DataLeft: Integer;
  StreamCharSet: TTntStreamCharSet;
  SW: WideString;
  SA: AnsiString;

begin
  BeginUpdate;
  try
    if WithBOM then
      StreamCharSet := AutoDetectCharacterSet(Stream)
    else
      StreamCharSet := csUnicode;
    LastFileCharSet := StreamCharSet;
    DataLeft := Stream.Size - Stream.Position;
    if (StreamCharSet in [csUnicode, csUnicodeSwapped]) then
    begin
      // BOM indicates Unicode text stream
      if DataLeft < SizeOf(WideChar) then
        SW := ''
      else begin
        SetLength(SW, DataLeft div SizeOf(WideChar));
        Stream.Read(PWideChar(SW)^, DataLeft);
        if StreamCharSet = csUnicodeSwapped then
          StrSwapByteOrder(PWideChar(SW));
      end;
      SetTextStr(SW);
    end
    else if StreamCharSet = csUtf8 then
    begin
      // BOM indicates UTF-8 text stream
      SetLength(SA, DataLeft div SizeOf(AnsiChar));
      Stream.Read(PAnsiChar(SA)^, DataLeft);
      SetTextStr(UTF8ToWideString(SA));
    end
    else
    begin
      // without byte order mark it is assumed that we are loading ANSI text
      SetLength(SA, DataLeft div SizeOf(AnsiChar));
      Stream.Read(PAnsiChar(SA)^, DataLeft);
      // FIX: check for UTF-8 without BOM strictly (MB_ERR_INVALID_CHARS, same
      // check as IsValidUTF8File) and never pass the text through an
      // AnsiString. The old code put the UTF-8 decoded text into an
      // AnsiString variable (TSA), so every character missing from the
      // system ANSI code page became "?" - e.g. the very common music note
      // or emojis even on Greek Windows, and ALL Greek text on non-Greek
      // Windows. It also relied on UTF8ToWideString returning an empty
      // string for invalid UTF-8, which isn't guaranteed.
      if (Length(SA) > 0) and
         (MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, PAnsiChar(SA),
            Length(SA), nil, 0) > 0) then
        SetTextStr(UTF8ToWideString(SA))
      else
        // Not valid UTF-8: real ANSI text. The AnsiString -> string
        // conversion decodes it with the system ANSI code page.
        SetTextStr(string(SA));
    end;
  finally
    EndUpdate;
  end;
end;

// -----------------------------------------------------------------------------

procedure MyTTntStringList.LoadFromStream(Stream: TStream);
begin
  LoadFromStream_BOM(Stream, True);
end;

// -----------------------------------------------------------------------------

procedure MyTTntStringList.LoadFromStream(Stream: TStream; Encoding: TEncoding);
begin
  // See the FIX comment on the class declaration: the passed Encoding is
  // intentionally ignored, since LoadFromStream_BOM already performs its
  // own safe, tolerant detection (BOM, UTF-8-without-BOM, ANSI fallback).
  LoadFromStream_BOM(Stream, True);
end;

// -----------------------------------------------------------------------------

procedure SetCheckedState(const checkBox : TCheckBox; const check : Boolean);
var
  onClickHandler : TNotifyEvent;
begin
  with checkBox do
  begin
    onClickHandler := OnClick;
    OnClick := nil;
    Checked := check;
    OnClick := onClickHandler;
  end;
end;

procedure SetCheckedState(const checkBox : TTntCheckBox; const check : Boolean);
var
  onClickHandler : TNotifyEvent;
begin
  with checkBox do
  begin
    onClickHandler := OnClick;
    OnClick := nil;
    Checked := check;
    OnClick := onClickHandler;
  end;
end;

function LeftPad(S: string; Ch: Char; Len: Integer): string;
var
  RestLen: Integer;
begin
  Result  := S;
  RestLen := Len - Length(s);
  if RestLen < 1 then Exit;
  Result := S + StringOfChar(Ch, RestLen);
end;

function RightPad(S: string; Ch: Char; Len: Integer): string;
var
  RestLen: Integer;
begin
  Result  := S;
  RestLen := Len - Length(s);
  if RestLen < 1 then Exit;
  Result := StringOfChar(Ch, RestLen) + S;
end;

// -----------------------------------------------------------------------------

procedure SetOpenDialogPath(OpenDlg: TObject);
begin
  TTntOpenDialog(OpenDlg).InitialDir := '';
  if WideDirectoryExists(MainForm.ConfigObject.DefaultPath) then
  begin
    if (MainForm.ConfigObject.ForceDefaultPath) or
       (not DirectoryExists(GetCurrentDir)) or
       (GetCurrentDir+'\' = ExtractFilePath(ParamStr(0))) then
    begin
      TTntOpenDialog(OpenDlg).InitialDir := MainForm.ConfigObject.DefaultPath;
    end;
    if MainForm.ConfigObject.ForceDefaultPath then
      TTntOpenDialog(OpenDlg).FileName := '';
  end;
end;

// -----------------------------------------------------------------------------

function GetLayoutShortName: String;
var
  LayoutName: array [0 .. KL_NAMELENGTH + 1] of Char;
  LangName: array [0 .. 1024] of Char;
begin
  Result := '??';
  if GetKeyboardLayoutName(@LayoutName) then
  begin
    if GetLocaleInfo(StrToInt('$' + StrPas(LayoutName)),
      LOCALE_SABBREVLANGNAME,
      @LangName, SizeOf(LangName) - 1) <> 0
    then Result := StrPas(LangName);
  end;
  Result := AnsiUpperCase(Copy(Result, 1, 2));
end;

// -----------------------------------------------------------------------------

// FIX (1.0.0): TFileStream.Create(fmCreate) wants the file for itself: it
// failed ("being used by another process") as soon as anything had the file
// open, even only to read it. Some devices that share a folder keep the files
// open long after they were written: a file VSS had made there could not be
// saved again. Now:
//  1. as before, the file for VSS alone;
//  2. if others only read it, written in place. Never when another program
//     has it open to write in it: one would undo what the other wrote;
//  3. tried again for 2 seconds (a program that has it only for a moment).
// The text is made in memory first: the file is only touched to write it.
procedure SaveStreamToFile(Src : TCustomMemoryStream; const Filename : string);
const
  TRY_MS = 2000;

  // 0, or the error of Windows
  function WriteTo(const AName : string; Share, Disposition : DWORD) : DWORD;
  var hFile : THandle;
      P : PByte;
      Left : Int64;
      Done : DWORD;
  begin
    Result := 0;
    hFile := CreateFileW(PWideChar(WideString(AName)), GENERIC_WRITE, Share, nil, Disposition,
      FILE_ATTRIBUTE_NORMAL, 0);
    if hFile = INVALID_HANDLE_VALUE then
      Exit(GetLastError);
    try
      // emptied first: refused here, the file is still whole
      if not SetEndOfFile(hFile) then
        Exit(GetLastError);
      P := Src.Memory;
      Left := Src.Size;
      while Left > 0 do
      begin
        if not WriteFile(hFile, P^, DWORD(Left), Done, nil) then
          Exit(GetLastError);
        if Done = 0 then
          Exit(ERROR_WRITE_FAULT);
        Inc(P, Done);
        Dec(Left, Done);
      end;
    finally
      CloseHandle(hFile);
    end;
  end;

  function IsHeld(Err : DWORD) : Boolean;
  begin
    Result := (Err = ERROR_SHARING_VIOLATION) or (Err = ERROR_LOCK_VIOLATION) or
      (Err = ERROR_USER_MAPPED_FILE);
  end;

var Err : DWORD;
    StartTick : UInt64;
begin
  StartTick := GetTickCount64;
  repeat
    Err := WriteTo(Filename, 0, CREATE_ALWAYS);
    if IsHeld(Err) then
      Err := WriteTo(Filename, FILE_SHARE_READ or FILE_SHARE_DELETE, OPEN_EXISTING);
    if Err = 0 then
      Exit;
    if not IsHeld(Err) then
      Break;
    Sleep(100);
  until GetTickCount64 - StartTick >= TRY_MS;
  if IsHeld(Err) then
    raise EFCreateError.CreateFmt('Cannot write the file "%s": another program, or the device that ' +
      'shares the folder, keeps it open.', [Filename])
  else
    raise EFCreateError.CreateFmt('Cannot create file "%s". %s', [Filename, SysErrorMessage(Err)]);
end;

procedure SaveAndFreeStream(Src : TCustomMemoryStream; const Filename : string);
begin
  try
    SaveStreamToFile(Src, Filename);
  finally
    Src.Free;
  end;
end;

procedure SaveLinesToFile(Lines : TStrings; const Filename : string; Encoding : TEncoding);
var MS : TMemoryStream;
begin
  MS := TMemoryStream.Create;
  try
    Lines.SaveToStream(MS, Encoding);
    SaveStreamToFile(MS, Filename);
  finally
    MS.Free;
  end;
end;

// -----------------------------------------------------------------------------

// FIX (1.0.0): TIniFile writes through Windows (WritePrivateProfileString),
// which reads the whole file and writes it again for each key: about 25 times
// for one save of the project. On a folder shared by some devices, the file
// could be gone for one of these times: Windows made a new one, with only the
// last keys (no video, no subtitles: "Can't open WAV file"). Here: read once,
// changed in memory, written once, with the keys VSS does not know kept.
constructor TProjectIni.CreateFor(const AFilename : string);
var Stream : TFileStream;
    Encoding : TEncoding;
    Lines : TStringList;
    Skip : Integer;
begin
  inherited Create('');
  // full path with "\": "C:/folder/x.vssprj" works too
  FPath := ExpandFileName(StringReplace(AFilename, '/', '\', [rfReplaceAll]));
  if not FileExists(FPath) then
    Exit;
  // Cannot be read: the exception goes up, so that Save never replaces a
  // project that could not be read
  Stream := TFileStream.Create(FPath, fmOpenRead or fmShareDenyNone);
  try
    SetLength(FLoaded, Stream.Size);
    if Length(FLoaded) > 0 then
      Stream.ReadBuffer(FLoaded[0], Length(FLoaded));
  finally
    Stream.Free;
  end;
  Encoding := nil;
  Skip := TEncoding.GetBufferEncoding(FLoaded, Encoding, TEncoding.ANSI);
  Lines := TStringList.Create;
  try
    Lines.Text := Encoding.GetString(FLoaded, Skip, Length(FLoaded) - Skip);
    SetStrings(Lines);
  finally
    Lines.Free;
  end;
end;

// UTF-16 with its BOM, as EnsureUnicodeIniFile: the older versions read it.
procedure TProjectIni.Save;
var Lines : TStringList;
    MS : TMemoryStream;
begin
  Lines := TStringList.Create;
  MS := TMemoryStream.Create;
  try
    GetStrings(Lines);
    Lines.SaveToStream(MS, TEncoding.Unicode);
    if FileExists(FPath) and (MS.Size = Length(FLoaded)) and
      CompareMem(MS.Memory, Pointer(FLoaded), MS.Size) then
      Exit; // nothing changed
    SaveStreamToFile(MS, FPath);
    SetLength(FLoaded, MS.Size);
    Move(MS.Memory^, FLoaded[0], MS.Size);
  finally
    MS.Free;
    Lines.Free;
  end;
end;

// -----------------------------------------------------------------------------

// FIX: file names with characters outside the system ANSI code page
// (Chinese/Japanese, or accented Latin letters on a Greek system) were saved in the
// .vssprj as "?", so on reopening the peak file and the subtitle file
// couldn't be found ("Can't open peak file"). TIniFile uses the Win32
// WritePrivateProfileStringW API, which writes Unicode only if the file
// already starts with a UTF-16 LE BOM - otherwise (new file, or an
// existing ANSI one) it silently converts everything to ANSI.
// This procedure is called right before a TIniFile writes:
//  - file doesn't exist: it's created empty, with just the UTF-16 LE BOM
//  - file is ANSI (no BOM, written by older versions) or UTF-8 with BOM:
//    it's converted to UTF-16 LE with BOM, keeping all its contents
//  - file is already UTF-16: nothing is done
// Reading needs nothing: GetPrivateProfileStringW reads both ANSI and
// UTF-16 files. Any error is ignored, and then TIniFile simply works
// exactly as before (ANSI).
procedure EnsureUnicodeIniFile(const Filename : WideString);
var
  Stream : TFileStream;
  Bytes, Preamble, TextBytes : TBytes;
  Size : Integer;
  Text : string;
  TmpFilename : string;
begin
  if Filename = '' then
    Exit;
  try
    Preamble := TEncoding.Unicode.GetPreamble; // FF FE

    if not FileExists(Filename) then
    begin
      Stream := TFileStream.Create(Filename, fmCreate);
      try
        Stream.WriteBuffer(Preamble[0], Length(Preamble));
      finally
        Stream.Free;
      end;
      Exit;
    end;

    Stream := TFileStream.Create(Filename, fmOpenRead or fmShareDenyWrite);
    try
      Size := Stream.Size;
      SetLength(Bytes, Size);
      if Size > 0 then
        Stream.ReadBuffer(Bytes[0], Size);
    finally
      Stream.Free;
    end;

    // Already UTF-16 (LE or BE BOM): the API handles it, nothing to do
    if (Size >= 2) and (((Bytes[0] = $FF) and (Bytes[1] = $FE)) or
                        ((Bytes[0] = $FE) and (Bytes[1] = $FF))) then
      Exit;

    if Size = 0 then
      Text := ''
    else if (Size >= 3) and (Bytes[0] = $EF) and (Bytes[1] = $BB) and (Bytes[2] = $BF) then
      Text := TEncoding.UTF8.GetString(Bytes, 3, Size - 3)
    else
      // Same code page the old ANSI writes used (the system one)
      Text := TEncoding.ANSI.GetString(Bytes);

    TextBytes := TEncoding.Unicode.GetBytes(Text);

    // Write to a temporary file first and then replace the original, so
    // an error halfway through never leaves a half-written project file.
    TmpFilename := Filename + '.tmp';
    Stream := TFileStream.Create(TmpFilename, fmCreate);
    try
      Stream.WriteBuffer(Preamble[0], Length(Preamble));
      if Length(TextBytes) > 0 then
        Stream.WriteBuffer(TextBytes[0], Length(TextBytes));
    finally
      Stream.Free;
    end;
    if not MoveFileEx(PChar(TmpFilename), PChar(string(Filename)),
      MOVEFILE_REPLACE_EXISTING or MOVEFILE_WRITE_THROUGH) then
      SysUtils.DeleteFile(TmpFilename);
  except
    // Leave the file as it is - TIniFile then writes ANSI, as before
  end;
end;

// -----------------------------------------------------------------------------
// FEATURE (0.9.5): the mouse wheel in the pages that scroll (a scroll box:
// Preferences > AI, the Translate / check tab of the AI panel in a short
// window). Before, the wheel did not move them; and the wheel can change a
// setting (a closed list, a number) under the mouse or with the focus. Over
// such a page now:
// - a list of lines or a text with its own scroll bar, under the mouse,
//   scrolls itself (the proposals, the detail...);
// - anything else under the mouse (a closed list, a box, a check box, a
//   label...): the page scrolls, and no setting changes;
// - an open list (a combo box dropped down) keeps the wheel, to choose in it.
// Elsewhere (the subtitles, the waveform, other windows) nothing changes.
type
  TPageWheel = class
  private
    FOld : TMessageEvent;
    procedure AppMessage(var Msg : TMsg; var Handled : Boolean);
  end;

var
  GPageWheel : TPageWheel = nil;

procedure TPageWheel.AppMessage(var Msg : TMsg; var Handled : Boolean);
var P : TPoint;
    C, X : TWinControl;
    SB : TScrollBox;
    Delta, NewPos : Integer;
begin
  if Assigned(FOld) then
    FOld(Msg, Handled);
  if Handled or (Msg.message <> WM_MOUSEWHEEL) then
    Exit;
  // an open list keeps the wheel
  if (Screen.ActiveControl is TCustomComboBox) and TCustomComboBox(Screen.ActiveControl).DroppedDown then
    Exit;
  P := Point(SmallInt(LoWord(Msg.lParam)), SmallInt(HiWord(Msg.lParam)));
  C := FindVCLWindow(P);
  SB := nil;
  X := C;
  while Assigned(X) and not Assigned(SB) do
  begin
    if X is TScrollBox then
      SB := TScrollBox(X);
    X := X.Parent;
  end;
  if not Assigned(SB) then
    Exit;
  Handled := True;
  // a list or a text that scrolls itself
  if (C <> SB) and ((C is TCustomListView) or (C is TCustomMemo) or (C is TCustomListBox) or
    (C is TCustomTreeView)) and C.HandleAllocated and
    ((GetWindowLong(C.Handle, GWL_STYLE) and WS_VSCROLL) <> 0) then
  begin
    SendMessage(C.Handle, WM_MOUSEWHEEL, Msg.wParam, Msg.lParam);
    Exit;
  end;
  // the page
  if not SB.VertScrollBar.IsScrollBarVisible then
    Exit;
  Delta := SmallInt(HiWord(Msg.wParam));
  NewPos := SB.VertScrollBar.Position - MulDiv(Delta, 3 * SB.ScaleValue(16), WHEEL_DELTA);
  if NewPos < 0 then
    NewPos := 0;
  SB.VertScrollBar.Position := NewPos;
end;

procedure InstallPageWheel;
begin
  if Assigned(GPageWheel) then
    Exit;
  GPageWheel := TPageWheel.Create;
  GPageWheel.FOld := Application.OnMessage;
  Application.OnMessage := GPageWheel.AppMessage;
end;

end.
// -----------------------------------------------------------------------------
