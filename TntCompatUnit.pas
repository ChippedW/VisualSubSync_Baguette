unit TntCompatUnit;

// -----------------------------------------------------------------------------
// TntCompatUnit
// -----------------------------------------------------------------------------
// This unit replaces the old external "Tnt Unicode Controls" library, which is
// no longer needed: modern Delphi (RAD Studio 12.1) already has native Unicode
// support built into every standard VCL control and every SysUtils function.
//
// This unit gives back all the same class names (TTntButton, TTntEdit, ...)
// and all the same helper function names (WideFileExists, WideLowerCase, ...)
// that the original code expects, but implemented as trivial wrappers around
// the modern, native, Unicode-aware equivalents. This means the rest of the
// project (main.pas, PreferencesFormUnit.pas, etc.) does not need to change
// at every call site -- it only needs to "use" this unit instead of the old
// TntXxx ones.
// -----------------------------------------------------------------------------

interface

uses
  Windows, SysUtils, StrUtils, Classes, Controls, Forms, Graphics, Menus, Dialogs,
  StdCtrls, ComCtrls, ExtCtrls, Buttons, CheckLst, ActnList, StdActns, Clipbrd;

const
  CRLF: WideString = #13#10;

type
  // ---------------------------------------------------------------------
  // Component classes: trivial subclasses so the class-name lookup used
  // when reading .dfm files succeeds (a plain "type TTntButton = TButton"
  // alias would NOT work for this, because it wouldn't register a class
  // with the name "TTntButton" for the form-streaming system to find).
  // ---------------------------------------------------------------------
  TTntButton         = class(TButton)         end;
  TTntCheckBox       = class(TCheckBox)       end;
  TTntComboBox       = class(TComboBox)       end;
  TTntEdit           = class(TEdit)           end;
  TTntLabel          = class(TLabel)          end;
  TTntPanel          = class(TPanel)          end;
  TTntRichEdit       = class(TRichEdit)       end;
  TTntSpeedButton    = class(TSpeedButton)    end;
  TTntSplitter       = class(TSplitter)       end;
  TTntTrackBar       = class(TTrackBar)       end;
  TTntUpDown         = class(TUpDown)         end;
  TTntMainMenu       = class(TMainMenu)       end;
  TTntMenuItem       = class(TMenuItem)       end;
  TTntPopupMenu      = class(TPopupMenu)      end;
  TTntOpenDialog     = class(TOpenDialog)     end;
  TTntSaveDialog     = class(TSaveDialog)     end;
  TTntActionList     = class(TActionList)     end;
  TTntAction         = class(TAction)         end;
  TTntEditCut        = class(TEditCut)        end;
  TTntEditDelete     = class(TEditDelete)     end;
  TTntEditSelectAll  = class(TEditSelectAll)  end;
  TTntBevel          = class(TBevel)          end;
  TTntCheckListBox   = class(TCheckListBox)   end;
  TTntGroupBox       = class(TGroupBox)       end;
  TTntListBox        = class(TListBox)        end;
  TTntListView       = class(TListView)       end;
  TTntMemo           = class(TMemo)           end;
  TTntPageControl    = class(TPageControl)    end;
  TTntProgressBar    = class(TProgressBar)    end;
  TTntRadioButton    = class(TRadioButton)    end;
  TTntRadioGroup     = class(TRadioGroup)     end;
  TTntShape          = class(TShape)          end;
  TTntStaticText     = class(TStaticText)     end;
  TTntStatusBar      = class(TStatusBar)      end;
  TTntTabSheet       = class(TTabSheet)       end;
  TTntForm           = class(TForm)           end;

  // TTntStringList / TTntStrings: TStringList is already fully Unicode in
  // modern Delphi, so a real (non-visual) alias is fine here -- no .dfm
  // class-name lookup is ever involved for these two.
  TTntStrings    = TStrings;
  TTntStringList = TStringList;

  // Likewise: plain non-visual aliases, never streamed from a .dfm.
  TTntFileStream = TFileStream;
  TTntListItem   = TListItem;

  // Old Tnt library's stream character-set auto-detection (BOM sniffing).
  TTntStreamCharSet = (csAscii, csAnsi, csUnicode, csUnicodeSwapped, csUtf8);

  // Used by the old Tnt-based FindFirst/FindNext/FindClose wrappers below.
  TSearchRecW = TSearchRec;

procedure RegisterTntCompatClasses;

function TntApplication: TApplication;

// Native TClipboard already handles Unicode text natively via .AsText;
// this helper just gives back the old Tnt-style ".AsWideText" name so
// existing call sites (TntClipboard.AsWideText) do not need to change.
type
  TClipboardHelper = class helper for TClipboard
  private
    function GetAsWideText: WideString;
    procedure SetAsWideText(const Value: WideString);
  public
    property AsWideText: WideString read GetAsWideText write SetAsWideText;
  end;

function TntClipboard: TClipboard;

function AutoDetectCharacterSet(Stream: TStream): TTntStreamCharSet;

function IsWideCharDigit(C: WideChar): Boolean;
function IsWideCharUpper(C: WideChar): Boolean;
function IsWideCharSpace(C: WideChar): Boolean;
function IsWideCharPunct(C: WideChar): Boolean;

// Swaps the byte order of each WideChar in a null-terminated buffer in place
// (used for "big-endian" / byte-order-swapped Unicode text streams).
procedure StrSwapByteOrder(P: PWideChar);

// VirtualTreeView (old versions) provided a convenience AlphaBlend overload
// that blends a solid color rectangle onto a canvas with constant alpha.
// This was removed in V8; this reimplements the one mode this project uses.
type
  TVTBlendMode = (bmConstantAlpha, bmPerPixelAlpha, bmMasterAlpha, bmConstantAlphaAndColor);

procedure AlphaBlend(Target, Source: HDC; R: TRect; Origin: TPoint;
  Mode: TVTBlendMode; Constant: Byte; Bias: TColor = 0); overload;

// Old Tnt library's WideStringReplace supported an extra "WholeWord" option
// that standard StringReplace does not have; this reimplements that behaviour.
function StringReplaceWholeWord(const S, OldPattern, NewPattern: WideString;
  Flags: TReplaceFlags; WholeWord: Boolean): WideString;

// ---------------------------------------------------------------------
// Wide* helper functions: modern SysUtils already does all of this
// natively, so each of these is a one-line pass-through.
// ---------------------------------------------------------------------
function WideFileExists(const FileName: WideString): Boolean;
function WideDirectoryExists(const Dir: WideString): Boolean;
function WideLowerCase(const S: WideString): WideString;
function WideUpperCase(const S: WideString): WideString;
function WideChangeFileExt(const FileName, Ext: WideString): WideString;
function WideExtractFileExt(const FileName: WideString): WideString;
function WideExtractFilePath(const FileName: WideString): WideString;
function WideExtractFileDir(const FileName: WideString): WideString;
function WideExtractFileName(const FileName: WideString): WideString;
function WideExtractRelativePath(const BaseName, DestName: WideString): WideString;
function WideIncludeTrailingBackslash(const S: WideString): WideString;
function WideIncludeTrailingPathDelimiter(const S: WideString): WideString;
function WideFormat(const Fmt: WideString; const Args: array of const): WideString;
function WideCompareText(const S1, S2: WideString): Integer;
function WideCompareStr(const S1, S2: WideString): Integer;
function WideRenameFile(const OldName, NewName: WideString): Boolean;
function WideForceDirectories(const Dir: WideString): Boolean;
function WideCopyFile(const Existing, NewName: WideString; FailIfExists: Boolean): Boolean;
function WideSetCurrentDir(const Dir: WideString): Boolean;
function WideParamStr(Index: Integer): WideString;
function WideCreateDir(const Dir: WideString): Boolean;
function WideFileIsReadOnly(const FileName: WideString): Boolean;
function WideCharToString(P: PWideChar): WideString;
function WideFindFirst(const Path: WideString; Attr: Integer; var F: TSearchRecW): Integer;
function WideFindNext(var F: TSearchRecW): Integer;
procedure WideFindClose(var F: TSearchRecW);

implementation

{ ---- component class registration (needed so the .dfm form-streaming
       system can look these classes up by name) ---- }

procedure RegisterTntCompatClasses;
begin
  RegisterClasses([
    TTntButton, TTntCheckBox, TTntComboBox, TTntEdit, TTntLabel, TTntPanel,
    TTntRichEdit, TTntSpeedButton, TTntSplitter, TTntTrackBar, TTntUpDown,
    TTntMainMenu, TTntMenuItem, TTntPopupMenu, TTntOpenDialog, TTntSaveDialog,
    TTntActionList, TTntAction, TTntEditCut, TTntEditDelete, TTntEditSelectAll,
    TTntBevel, TTntCheckListBox, TTntGroupBox, TTntListBox, TTntListView,
    TTntMemo, TTntPageControl, TTntProgressBar, TTntRadioButton, TTntRadioGroup,
    TTntShape, TTntStaticText, TTntStatusBar, TTntTabSheet, TTntForm
  ]);
end;

function TntApplication: TApplication;
begin
  Result := Forms.Application;
end;

var
  GAlphaBlendMemBitmap: TBitmap = nil;

// FIX: this used to Create/Free a brand new TBitmap (and its underlying
// GDI bitmap handle) on every single call. PaintMinimumBlank calls this
// very frequently while the mouse hovers over a subtitle gap (many times
// per second), which was churning through GDI resources fast enough to
// intermittently starve OTHER controls' painting elsewhere in the app
// (observed: the mini-scrollbar thumb flashing the wrong color, even
// though its own Color property and Paint were never actually touched).
// Reusing one cached bitmap, only resizing it when the requested
// dimensions actually change, avoids that GDI churn entirely.
procedure AlphaBlend(Target, Source: HDC; R: TRect; Origin: TPoint;
  Mode: TVTBlendMode; Constant: Byte; Bias: TColor = 0);
var
  BlendFunc: TBlendFunction;
  W, H: Integer;
begin
  W := R.Right - R.Left;
  H := R.Bottom - R.Top;
  if (W <= 0) or (H <= 0) then Exit;

  if not Assigned(GAlphaBlendMemBitmap) then
  begin
    GAlphaBlendMemBitmap := TBitmap.Create;
    GAlphaBlendMemBitmap.PixelFormat := pf32bit;
  end;

  if (GAlphaBlendMemBitmap.Width <> W) or (GAlphaBlendMemBitmap.Height <> H) then
  begin
    GAlphaBlendMemBitmap.Width := W;
    GAlphaBlendMemBitmap.Height := H;
  end;

  GAlphaBlendMemBitmap.Canvas.Brush.Color := Bias;
  GAlphaBlendMemBitmap.Canvas.Brush.Style := bsSolid;
  GAlphaBlendMemBitmap.Canvas.FillRect(Rect(0, 0, W, H));

  BlendFunc.BlendOp := AC_SRC_OVER;
  BlendFunc.BlendFlags := 0;
  BlendFunc.SourceConstantAlpha := Constant;
  BlendFunc.AlphaFormat := 0;

  Windows.AlphaBlend(Target, R.Left, R.Top, W, H,
    GAlphaBlendMemBitmap.Canvas.Handle, 0, 0, W, H, BlendFunc);
end;

function TClipboardHelper.GetAsWideText: WideString;
begin
  Result := Self.AsText;
end;

procedure TClipboardHelper.SetAsWideText(const Value: WideString);
begin
  Self.AsText := Value;
end;

function TntClipboard: TClipboard;
begin
  Result := Clipbrd.Clipboard;
end;

function AutoDetectCharacterSet(Stream: TStream): TTntStreamCharSet;
var
  B: array[0..2] of Byte;
  N: Integer;
  StartPos: Int64;
begin
  StartPos := Stream.Position;
  FillChar(B, SizeOf(B), 0);
  N := Stream.Read(B, 3);
  if (N >= 2) and (B[0] = $FF) and (B[1] = $FE) then
  begin
    Result := csUnicode;
    Stream.Position := StartPos + 2;
  end
  else if (N >= 2) and (B[0] = $FE) and (B[1] = $FF) then
  begin
    Result := csUnicodeSwapped;
    Stream.Position := StartPos + 2;
  end
  else if (N >= 3) and (B[0] = $EF) and (B[1] = $BB) and (B[2] = $BF) then
  begin
    Result := csUtf8;
    Stream.Position := StartPos + 3;
  end
  else
  begin
    Result := csAnsi;
    Stream.Position := StartPos;
  end;
end;

function IsWideCharDigit(C: WideChar): Boolean;
var
  CharTypes: array[0..0] of Word;
begin
  Result := False;
  if GetStringTypeExW(LOCALE_USER_DEFAULT, CT_CTYPE1, @C, 1, CharTypes) then
    Result := (CharTypes[0] and C1_DIGIT) <> 0;
end;

function IsWideCharUpper(C: WideChar): Boolean;
var
  CharTypes: array[0..0] of Word;
begin
  Result := False;
  if GetStringTypeExW(LOCALE_USER_DEFAULT, CT_CTYPE1, @C, 1, CharTypes) then
    Result := (CharTypes[0] and C1_UPPER) <> 0;
end;

function IsWideCharSpace(C: WideChar): Boolean;
var
  CharTypes: array[0..0] of Word;
begin
  Result := False;
  if GetStringTypeExW(LOCALE_USER_DEFAULT, CT_CTYPE1, @C, 1, CharTypes) then
    Result := (CharTypes[0] and C1_SPACE) <> 0;
end;

function IsWideCharPunct(C: WideChar): Boolean;
var
  CharTypes: array[0..0] of Word;
begin
  Result := False;
  if GetStringTypeExW(LOCALE_USER_DEFAULT, CT_CTYPE1, @C, 1, CharTypes) then
    Result := (CharTypes[0] and C1_PUNCT) <> 0;
end;

procedure StrSwapByteOrder(P: PWideChar);
var
  PW: PWord;
begin
  if P = nil then Exit;
  PW := PWord(P);
  while PW^ <> 0 do
  begin
    PW^ := (Lo(PW^) shl 8) or Hi(PW^);
    Inc(PW);
  end;
end;

function StringReplaceWholeWord(const S, OldPattern, NewPattern: WideString;
  Flags: TReplaceFlags; WholeWord: Boolean): WideString;
var
  SearchStr, Patt: WideString;
  Offset, FoundPos, PattLen: Integer;
  IsWordBefore, IsWordAfter: Boolean;
begin
  if (not WholeWord) or (OldPattern = '') then
  begin
    Result := StringReplace(S, OldPattern, NewPattern, Flags);
    Exit;
  end;

  if rfIgnoreCase in Flags then
  begin
    SearchStr := WideUpperCase(S);
    Patt := WideUpperCase(OldPattern);
  end
  else
  begin
    SearchStr := S;
    Patt := OldPattern;
  end;

  PattLen := Length(Patt);
  Result := '';
  Offset := 1;
  while Offset <= Length(S) do
  begin
    FoundPos := PosEx(Patt, SearchStr, Offset);
    if FoundPos = 0 then
    begin
      Result := Result + Copy(S, Offset, MaxInt);
      Break;
    end;

    IsWordBefore := (FoundPos > 1) and IsCharAlphaNumericW(S[FoundPos - 1]);
    IsWordAfter := (FoundPos + PattLen <= Length(S)) and IsCharAlphaNumericW(S[FoundPos + PattLen]);

    if (not IsWordBefore) and (not IsWordAfter) then
    begin
      Result := Result + Copy(S, Offset, FoundPos - Offset) + NewPattern;
      Offset := FoundPos + PattLen;
      if not (rfReplaceAll in Flags) then
      begin
        Result := Result + Copy(S, Offset, MaxInt);
        Exit;
      end;
    end
    else
    begin
      Result := Result + Copy(S, Offset, FoundPos - Offset + 1);
      Offset := FoundPos + 1;
    end;
  end;
end;

{ ---- Wide* helper functions ---- }

function WideFileExists(const FileName: WideString): Boolean;
begin
  Result := FileExists(FileName);
end;

function WideDirectoryExists(const Dir: WideString): Boolean;
begin
  Result := DirectoryExists(Dir);
end;

function WideLowerCase(const S: WideString): WideString;
begin
  Result := LowerCase(S);
end;

function WideUpperCase(const S: WideString): WideString;
begin
  Result := UpperCase(S);
end;

function WideChangeFileExt(const FileName, Ext: WideString): WideString;
begin
  Result := ChangeFileExt(FileName, Ext);
end;

function WideExtractFileExt(const FileName: WideString): WideString;
begin
  Result := ExtractFileExt(FileName);
end;

function WideExtractFilePath(const FileName: WideString): WideString;
begin
  Result := ExtractFilePath(FileName);
end;

function WideExtractFileDir(const FileName: WideString): WideString;
begin
  Result := ExtractFileDir(FileName);
end;

function WideExtractFileName(const FileName: WideString): WideString;
begin
  Result := ExtractFileName(FileName);
end;

function WideExtractRelativePath(const BaseName, DestName: WideString): WideString;
begin
  Result := ExtractRelativePath(BaseName, DestName);
end;

function WideIncludeTrailingBackslash(const S: WideString): WideString;
begin
  Result := IncludeTrailingPathDelimiter(S);
end;

function WideIncludeTrailingPathDelimiter(const S: WideString): WideString;
begin
  Result := IncludeTrailingPathDelimiter(S);
end;

function WideFormat(const Fmt: WideString; const Args: array of const): WideString;
begin
  Result := Format(Fmt, Args);
end;

function WideCompareText(const S1, S2: WideString): Integer;
begin
  Result := CompareText(S1, S2);
end;

function WideCompareStr(const S1, S2: WideString): Integer;
begin
  Result := CompareStr(S1, S2);
end;

function WideRenameFile(const OldName, NewName: WideString): Boolean;
begin
  Result := RenameFile(OldName, NewName);
end;

function WideForceDirectories(const Dir: WideString): Boolean;
begin
  Result := ForceDirectories(Dir);
end;

function WideCopyFile(const Existing, NewName: WideString; FailIfExists: Boolean): Boolean;
begin
  Result := Windows.CopyFile(PWideChar(Existing), PWideChar(NewName), FailIfExists);
end;

function WideSetCurrentDir(const Dir: WideString): Boolean;
begin
  Result := SetCurrentDir(Dir);
end;

function WideParamStr(Index: Integer): WideString;
begin
  Result := ParamStr(Index);
end;

function WideCreateDir(const Dir: WideString): Boolean;
begin
  Result := CreateDir(Dir);
end;

function WideFileIsReadOnly(const FileName: WideString): Boolean;
var
  Attr: Integer;
begin
  Attr := FileGetAttr(FileName);
  Result := (Attr >= 0) and ((Attr and SysUtils.faReadOnly) <> 0);
end;

function WideCharToString(P: PWideChar): WideString;
begin
  Result := WideString(P);
end;

function WideFindFirst(const Path: WideString; Attr: Integer; var F: TSearchRecW): Integer;
begin
  Result := SysUtils.FindFirst(Path, Attr, F);
end;

function WideFindNext(var F: TSearchRecW): Integer;
begin
  Result := SysUtils.FindNext(F);
end;

procedure WideFindClose(var F: TSearchRecW);
begin
  SysUtils.FindClose(F);
end;

initialization

finalization
  FreeAndNil(GAlphaBlendMemBitmap);

end.
