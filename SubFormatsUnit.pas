// Fork: WebVTT, YouTube SBV and DFXP (Netflix Timed Text, TTML) subtitles,
// read and written by VSS itself. Before, Subtitle Edit (SE\SubtitleEdit.exe,
// which needs the .NET Framework 4) converted them from and to SRT.
//
// The text of a subtitle is kept as in a SRT of VSS: <i> <b> <u>
// <font color="...">, {\anN} at its start for its place on the screen, CRLF
// between its lines.
//
// What Subtitle Edit 3.5.4 got wrong, and is done here:
// - WebVTT written: "&", "<" and "-->" were left in the text (the format
//   forbids them: a player drops the rest of the line, or the subtitle), and
//   <font color> was kept (not a WebVTT tag): now &amp; &lt; &gt;, and the
//   colours WebVTT knows by name (<c.yellow>...), the others dropped (the
//   text stays).
// - DFXP written: <u> was written as text ("<u>under</u>" on the screen).
// - WebVTT read: the tags <c.x>, <v Name>, <i.x>, the karaoke times and the
//   entities (&amp; &lt; &gt; &nbsp;) were left in the text; "line:0" (at
//   the top) was missed.
// - DFXP read: the indentation of the file came into the text, the styles of
//   <p> and the styles that use other styles were lost (italics), the space
//   between two <span> was lost, and the time of a <div> was not added to
//   the times of its <p>.
unit SubFormatsUnit;

interface

uses SysUtils, Classes;

type
  TSubFmtItem = record
    StartMs, StopMs : Integer;
    Text : string;
  end;
  TSubFmtItems = TArray<TSubFmtItem>;

// .vtt, .sbv, .dfxp or .ttml: a format read here (.srt is read by VSS).
function SubFmtCanRead(const FileName : string) : Boolean;
// Reads a .srt, .vtt, .sbv, .dfxp or .ttml file.
function SubFmtReadFile(const FileName : string; out Items : TSubFmtItems;
  out ErrorText : string) : Boolean;
function SubFmtToSrt(const Items : TSubFmtItems) : string;
function SubFmtToVtt(const Items : TSubFmtItems) : string;
function SubFmtToSbv(const Items : TSubFmtItems) : string;
function SubFmtToDfxp(const Items : TSubFmtItems; const Title, Lang : string) : string;
// Reads InFile and writes OutFile, each in the format of its extension
// (.srt .vtt .sbv .dfxp .ttml), in UTF-8 with a BOM. OutFile is written
// whole or not at all (a file of that name is replaced only at the end).
function SubFmtConvertFile(const InFile, OutFile : string; out ErrorText : string;
  const Lang : string = '') : Boolean;

implementation

uses Windows, Math, StrUtils, IOUtils, Variants, System.Generics.Collections,
  Xml.XMLDoc, Xml.XMLIntf, Xml.xmldom, Xml.Win.msxmldom, SRTParserUnit, MiscToolsUnit;

const
  CRLF = #13#10;

// -----------------------------------------------------------------------------
// Common
// -----------------------------------------------------------------------------

function AllDigits(const S : string) : Boolean;
var i : Integer;
begin
  Result := (S <> '');
  for i := 1 to Length(S) do
    if not CharInSet(S[i], ['0'..'9']) then
      Exit(False);
end;

function ExtOf(const FileName : string) : string;
begin
  Result := LowerCase(ExtractFileExt(FileName));
end;

function SubFmtCanRead(const FileName : string) : Boolean;
var E : string;
begin
  E := ExtOf(FileName);
  Result := (E = '.vtt') or (E = '.sbv') or (E = '.dfxp') or (E = '.ttml');
end;

// The text of a file: UTF-8 or UTF-16 with a BOM, UTF-8 without one, else
// the ANSI code page of Windows.
function ReadTextFile(const FileName : string; out Text, ErrorText : string) : Boolean;
var Bytes : TBytes;
    Enc : TEncoding;
    Off : Integer;
begin
  Result := False;
  try
    Bytes := TFile.ReadAllBytes(FileName);
  except
    on E : Exception do
    begin
      ErrorText := 'Cannot read "' + FileName + '" (' + E.Message + ').';
      Exit;
    end;
  end;
  Enc := nil;
  Off := TEncoding.GetBufferEncoding(Bytes, Enc);
  if (Off = 0) then
  begin
    if IsValidUTF8File(FileName) then
      Enc := TEncoding.UTF8
    else
      Enc := TEncoding.ANSI;
  end;
  Text := Enc.GetString(Bytes, Off, Length(Bytes) - Off);
  Result := True;
end;

function SplitLines(const S : string) : TArray<string>;
var T : string;
begin
  T := StringReplace(S, #13#10, #10, [rfReplaceAll]);
  T := StringReplace(T, #13, #10, [rfReplaceAll]);
  Result := T.Split([#10]);
end;

// The lines of a text, without the empty ones (an empty line ends a
// subtitle in SRT, WebVTT and SBV) and without their spaces at the end.
function NoEmptyLines(const S : string) : string;
var L : TArray<string>;
    i : Integer;
    T : string;
begin
  Result := '';
  L := SplitLines(S);
  for i := 0 to High(L) do
  begin
    T := TrimRight(L[i]);
    if (Trim(T) = '') then
      Continue;
    if (Result <> '') then
      Result := Result + CRLF;
    Result := Result + T;
  end;
end;

// "hh:mm:ss.ttt", "mm:ss.ttt" (WebVTT) or "h:mm:ss.ttt" (SBV), a comma taken
// for the dot. -1 if it is not a time.
function ParseClock(const S : string) : Integer;
var P : TArray<string>;
    H, M, Sec, Ms, i : Integer;
    F, Frac : string;
begin
  Result := -1;
  P := Trim(S).Split([':']);
  if (Length(P) = 3) then
  begin
    if not (AllDigits(P[0]) and AllDigits(P[1])) or (Length(P[0]) > 3) then
      Exit;
    H := StrToInt(P[0]);
    M := StrToInt(P[1]);
    F := P[2];
  end
  else if (Length(P) = 2) then
  begin
    if not AllDigits(P[0]) then
      Exit;
    H := 0;
    M := StrToInt(P[0]);
    F := P[1];
  end
  else
    Exit;
  if (M > 59) or (H > 500) then
    Exit;
  F := StringReplace(F, ',', '.', []);
  i := Pos('.', F);
  if (i = 0) then
  begin
    Frac := '';
  end
  else
  begin
    Frac := Copy(F, i + 1, MaxInt);
    F := Copy(F, 1, i - 1);
    if not AllDigits(Frac) then
      Exit;
  end;
  if not AllDigits(F) or (Length(F) > 2) then
    Exit;
  Sec := StrToInt(F);
  if (Sec > 59) then
    Exit;
  Frac := Copy(Frac + '000', 1, 3);
  Ms := StrToInt(Frac);
  Result := ((H * 60 + M) * 60 + Sec) * 1000 + Ms;
end;

function XmlEscape(const S : string) : string;
begin
  Result := StringReplace(S, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
end;

// The characters XML 1.0 forbids (control characters, half of a surrogate
// pair alone) are dropped: one of them makes the whole file unreadable.
function XmlText(const S : string) : string;
var i : Integer;
    C : Char;
    R : string;
begin
  R := '';
  i := 1;
  while (i <= Length(S)) do
  begin
    C := S[i];
    if (C >= #$D800) and (C <= #$DBFF) and (i < Length(S)) and (S[i + 1] >= #$DC00) and (S[i + 1] <= #$DFFF) then
    begin
      R := R + C + S[i + 1];
      Inc(i, 2);
      Continue;
    end;
    if not (((C < #$20) and (C <> #9)) or ((C >= #$D800) and (C <= #$DFFF)) or (C = #$FFFE) or (C = #$FFFF)) then
      R := R + C;
    Inc(i);
  end;
  Result := XmlEscape(R);
end;

function XmlAttrEscape(const S : string) : string;
begin
  Result := StringReplace(XmlText(S), '"', '&quot;', [rfReplaceAll]);
end;

// -----------------------------------------------------------------------------
// The text of a SRT, cut into pieces: text, line breaks, tags. The tags are
// put in order: one closed in the wrong order closes the ones opened after
// it, which are opened again after it; the ones left open are closed at the
// end; a closing tag that has no opening one is dropped.
// -----------------------------------------------------------------------------

type
  TTagKind = (tkI, tkB, tkU, tkFont);
  TTokKind = (okText, okBreak, okOpen, okClose);
  TTok = record
    Kind : TTokKind;
    Tag : TTagKind;
    Text : string;   // the text, or the colour of <font>
  end;

function FontColor(const Inner : string) : string;
var Low : string;
    i, j : Integer;
    Q : Char;
begin
  Result := '';
  Low := LowerCase(Inner);
  i := Pos('color', Low);
  if (i = 0) then
    Exit;
  i := i + 5;
  while (i <= Length(Inner)) and CharInSet(Inner[i], [' ', #9]) do
    Inc(i);
  if (i > Length(Inner)) or (Inner[i] <> '=') then
    Exit;
  Inc(i);
  while (i <= Length(Inner)) and CharInSet(Inner[i], [' ', #9]) do
    Inc(i);
  if (i > Length(Inner)) then
    Exit;
  if CharInSet(Inner[i], ['"', '''']) then
  begin
    Q := Inner[i];
    j := PosEx(Q, Inner, i + 1);
    if (j = 0) then
      j := Length(Inner) + 1;
    Result := Copy(Inner, i + 1, j - i - 1);
  end
  else
  begin
    j := i;
    while (j <= Length(Inner)) and not CharInSet(Inner[j], [' ', #9]) do
      Inc(j);
    Result := Copy(Inner, i, j - i);
  end;
  Result := Trim(Result);
end;

function TokenizeSrt(const S : string; out AnPos : Integer) : TArray<TTok>;
var L : TList<TTok>;
    i, j : Integer;
    Inner, Low, Name : string;
    Closing : Boolean;

  procedure Add(K : TTokKind; T : TTagKind; const Txt : string);
  var Tok : TTok;
  begin
    if (K = okText) and (L.Count > 0) and (L.Last.Kind = okText) then
    begin
      Tok := L.Last;
      Tok.Text := Tok.Text + Txt;
      L[L.Count - 1] := Tok;
      Exit;
    end;
    Tok.Kind := K;
    Tok.Tag := T;
    Tok.Text := Txt;
    L.Add(Tok);
  end;

begin
  AnPos := 0;
  L := TList<TTok>.Create;
  try
    i := 1;
    while (i <= Length(S)) do
    begin
      if (S[i] = #13) or (S[i] = #10) then
      begin
        if (S[i] = #13) and (i < Length(S)) and (S[i + 1] = #10) then
          Inc(i);
        Add(okBreak, tkI, '');
        Inc(i);
        Continue;
      end;
      if (S[i] = '{') and (i < Length(S)) and (S[i + 1] = '\') then
      begin
        j := PosEx('}', S, i);
        if (j > 0) then
        begin
          Inner := Copy(S, i + 2, j - i - 2);
          if (AnPos = 0) and (Length(Inner) = 3) and SameText(Copy(Inner, 1, 2), 'an') and
            CharInSet(Inner[3], ['1'..'9']) then
            AnPos := Ord(Inner[3]) - Ord('0');
          i := j + 1;
          Continue;
        end;
      end;
      if (S[i] = '<') then
      begin
        j := PosEx('>', S, i);
        if (j > 0) then
        begin
          Inner := Trim(Copy(S, i + 1, j - i - 1));
          Low := LowerCase(Inner);
          Closing := (Low <> '') and (Low[1] = '/');
          if Closing then
            Low := Trim(Copy(Low, 2, MaxInt));
          Name := Low;
          if (Pos(' ', Name) > 0) then
            Name := Copy(Name, 1, Pos(' ', Name) - 1);
          if (Low = 'i') or (Low = 'b') or (Low = 'u') then
          begin
            if Closing then
              Add(okClose, TTagKind(Pos(Low, 'ibu') - 1), '')
            else
              Add(okOpen, TTagKind(Pos(Low, 'ibu') - 1), '');
            i := j + 1;
            Continue;
          end;
          if (Name = 'font') then
          begin
            if Closing then
              Add(okClose, tkFont, '')
            else
              Add(okOpen, tkFont, FontColor(Copy(Inner, 5, MaxInt)));
            i := j + 1;
            Continue;
          end;
        end;
      end;
      Add(okText, tkI, S[i]);
      Inc(i);
    end;
    Result := L.ToArray;
  finally
    L.Free;
  end;
end;

function NormalizeTags(const T : TArray<TTok>) : TArray<TTok>;
var Stack : TList<TTok>;
    Outp : TList<TTok>;
    i, k, m : Integer;
    Tok, C : TTok;
    Reopen : TArray<TTok>;
begin
  Stack := TList<TTok>.Create;
  Outp := TList<TTok>.Create;
  try
    for i := 0 to High(T) do
    begin
      Tok := T[i];
      if (Tok.Kind = okOpen) then
      begin
        Stack.Add(Tok);
        Outp.Add(Tok);
      end
      else if (Tok.Kind = okClose) then
      begin
        k := Stack.Count - 1;
        while (k >= 0) and (Stack[k].Tag <> Tok.Tag) do
          Dec(k);
        if (k < 0) then
          Continue;
        SetLength(Reopen, Stack.Count - 1 - k);
        for m := Stack.Count - 1 downto k do
        begin
          C.Kind := okClose;
          C.Tag := Stack[m].Tag;
          C.Text := '';
          Outp.Add(C);
          if (m > k) then
            Reopen[m - k - 1] := Stack[m];
        end;
        Stack.Count := k;
        for m := 0 to High(Reopen) do
        begin
          Stack.Add(Reopen[m]);
          Outp.Add(Reopen[m]);
        end;
      end
      else
        Outp.Add(Tok);
    end;
    for m := Stack.Count - 1 downto 0 do
    begin
      C.Kind := okClose;
      C.Tag := Stack[m].Tag;
      C.Text := '';
      Outp.Add(C);
    end;
    // A tag closed right after it is opened ("<b></b>") is dropped.
    m := 0;
    while (m < Outp.Count - 1) do
      if (Outp[m].Kind = okOpen) and (Outp[m + 1].Kind = okClose) and (Outp[m].Tag = Outp[m + 1].Tag) then
      begin
        Outp.Delete(m + 1);
        Outp.Delete(m);
        if (m > 0) then
          Dec(m);
      end
      else
        Inc(m);
    Result := Outp.ToArray;
  finally
    Outp.Free;
    Stack.Free;
  end;
end;

// "#rrggbb" for "#rgb", "#rrggbb", "#rrggbbaa" or "rgb(r,g,b)", the name in
// lower case for a name; '' for white (the colour of a subtitle anyway).
function NormColor(const C : string) : string;
var V, H : string;
    P : TArray<string>;
    i, n : Integer;
begin
  V := LowerCase(Trim(C));
  V := StringReplace(V, ' ', '', [rfReplaceAll]);
  Result := V;
  if StartsStr('#', V) then
  begin
    H := Copy(V, 2, MaxInt);
    for i := 1 to Length(H) do
      if not CharInSet(H[i], ['0'..'9', 'a'..'f']) then
        Exit('');
    if (Length(H) = 3) then
      H := H[1] + H[1] + H[2] + H[2] + H[3] + H[3]
    else if (Length(H) = 8) then
      H := Copy(H, 1, 6)
    else if (Length(H) <> 6) then
      Exit('');
    Result := '#' + H;
  end
  else if StartsStr('rgb(', V) or StartsStr('rgba(', V) then
  begin
    P := Copy(V, Pos('(', V) + 1, Pos(')', V) - Pos('(', V) - 1).Split([',']);
    if (Length(P) < 3) then
      Exit('');
    Result := '#';
    for i := 0 to 2 do
    begin
      n := StrToIntDef(P[i], -1);
      if (n < 0) or (n > 255) then
        Exit('');
      Result := Result + LowerCase(IntToHex(n, 2));
    end;
  end;
  if (Result = '#ffffff') or (Result = 'white') then
    Result := '';
end;

// The class of WebVTT for a colour ('' if it has none).
function VttColorClass(const C : string) : string;
const
  HEX : array[0..7] of string = ('#ffffff', '#00ff00', '#00ffff', '#ff0000',
    '#ffff00', '#ff00ff', '#0000ff', '#000000');
  NAMES : array[0..7] of string = ('white', 'lime', 'cyan', 'red', 'yellow',
    'magenta', 'blue', 'black');
var V : string;
    i : Integer;
begin
  Result := '';
  V := LowerCase(Trim(C));
  if StartsStr('#', V) or StartsStr('rgb', V) then
  begin
    V := NormColor(V);
    if (V = '') then
      V := '#ffffff';
  end;
  if (V = 'aqua') then
    V := 'cyan'
  else if (V = 'fuchsia') then
    V := 'magenta';
  for i := 0 to 7 do
    if (V = HEX[i]) or (V = NAMES[i]) then
      Exit(NAMES[i]);
end;

// A colour of TTML ('' if it is not one).
function TtmlColor(const C : string) : string;
const
  NAMES : array[0..18] of string = ('transparent', 'black', 'silver', 'gray',
    'white', 'maroon', 'red', 'purple', 'fuchsia', 'magenta', 'green', 'lime',
    'olive', 'yellow', 'navy', 'blue', 'teal', 'aqua', 'cyan');
var V : string;
    i : Integer;
begin
  Result := '';
  V := LowerCase(Trim(C));
  // '' for white too: a subtitle is white anyway.
  if StartsStr('#', V) or StartsStr('rgb', V) then
    Exit(NormColor(V));
  if (V = 'white') then
    Exit('');
  for i := 0 to High(NAMES) do
    if (V = NAMES[i]) then
      Exit(V);
end;

// -----------------------------------------------------------------------------
// Writing
// -----------------------------------------------------------------------------

function SubFmtToSrt(const Items : TSubFmtItems) : string;
var SB : TStringBuilder;
    i : Integer;
begin
  SB := TStringBuilder.Create;
  try
    for i := 0 to High(Items) do
    begin
      SB.Append(IntToStr(i + 1)).Append(CRLF);
      SB.Append(TimeMsToString(Items[i].StartMs, ',')).Append(' --> ')
        .Append(TimeMsToString(Items[i].StopMs, ',')).Append(CRLF);
      SB.Append(NoEmptyLines(Items[i].Text)).Append(CRLF);
      SB.Append(CRLF);
    end;
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

// The settings of a cue for {\anN}, as Subtitle Edit wrote them.
function VttSettings(An : Integer) : string;
begin
  case An of
    1 : Result := ' position:20%';
    3 : Result := ' position:80%';
    4 : Result := ' position:20% line:50%';
    5 : Result := ' line:50%';
    6 : Result := ' position:80% line:50%';
    7 : Result := ' position:20% line:20%';
    8 : Result := ' line:20%';
    9 : Result := ' position:80% line:20%';
  else
    Result := '';
  end;
end;

function SrtTextToVtt(const Text : string; out An : Integer) : string;
const TAGS : array[TTagKind] of string = ('i', 'b', 'u', 'c');
var T : TArray<TTok>;
    Emitted : TList<Boolean>;
    i : Integer;
    Cls : string;
begin
  T := NormalizeTags(TokenizeSrt(Text, An));
  Result := '';
  Emitted := TList<Boolean>.Create;
  try
    for i := 0 to High(T) do
      case T[i].Kind of
        okText : Result := Result + XmlEscape(T[i].Text);
        okBreak : Result := Result + CRLF;
        okOpen :
          if (T[i].Tag = tkFont) then
          begin
            Cls := VttColorClass(T[i].Text);
            Emitted.Add(Cls <> '');
            if (Cls <> '') then
              Result := Result + '<c.' + Cls + '>';
          end
          else
          begin
            Emitted.Add(True);
            Result := Result + '<' + TAGS[T[i].Tag] + '>';
          end;
        okClose :
          begin
            if Emitted.Last then
              Result := Result + '</' + TAGS[T[i].Tag] + '>';
            Emitted.Delete(Emitted.Count - 1);
          end;
      end;
  finally
    Emitted.Free;
  end;
  Result := NoEmptyLines(Result);
end;

function SubFmtToVtt(const Items : TSubFmtItems) : string;
var SB : TStringBuilder;
    i, An : Integer;
    Txt : string;
begin
  SB := TStringBuilder.Create;
  try
    SB.Append('WEBVTT').Append(CRLF).Append(CRLF);
    for i := 0 to High(Items) do
    begin
      Txt := SrtTextToVtt(Items[i].Text, An);
      SB.Append(TimeMsToString(Items[i].StartMs, '.')).Append(' --> ')
        .Append(TimeMsToString(Items[i].StopMs, '.')).Append(VttSettings(An)).Append(CRLF);
      if (Txt <> '') then
        SB.Append(Txt).Append(CRLF);
      SB.Append(CRLF);
    end;
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

function SbvTime(Ms : Integer) : string;
begin
  Result := Format('%d:%.2d:%.2d.%.3d', [Ms div 3600000, Ms div 60000 mod 60,
    Ms div 1000 mod 60, Ms mod 1000]);
end;

// The text as Subtitle Edit wrote it (tags kept), without the codes between
// braces ({\an8}...): SBV has no place on the screen.
function SrtTextToSbv(const Text : string) : string;
var i, j : Integer;
begin
  Result := '';
  i := 1;
  while (i <= Length(Text)) do
  begin
    if (Text[i] = '{') and (i < Length(Text)) and (Text[i + 1] = '\') then
    begin
      j := PosEx('}', Text, i);
      if (j > 0) then
      begin
        i := j + 1;
        Continue;
      end;
    end;
    Result := Result + Text[i];
    Inc(i);
  end;
  Result := NoEmptyLines(Result);
end;

function SubFmtToSbv(const Items : TSubFmtItems) : string;
var SB : TStringBuilder;
    i : Integer;
    Txt : string;
begin
  SB := TStringBuilder.Create;
  try
    for i := 0 to High(Items) do
    begin
      if (i > 0) then
        SB.Append(CRLF);
      SB.Append(SbvTime(Items[i].StartMs)).Append(',').Append(SbvTime(Items[i].StopMs)).Append(CRLF);
      Txt := SrtTextToSbv(Items[i].Text);
      if (Txt <> '') then
        SB.Append(Txt).Append(CRLF);
    end;
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

function SrtTextToTtml(const Text : string; out An : Integer) : string;
var T : TArray<TTok>;
    Emitted : TList<Boolean>;
    i : Integer;
    Col : string;
begin
  // No empty line, as in the other formats.
  T := NormalizeTags(TokenizeSrt(NoEmptyLines(Text), An));
  Result := '';
  Emitted := TList<Boolean>.Create;
  try
    for i := 0 to High(T) do
      case T[i].Kind of
        okText : Result := Result + XmlText(T[i].Text);
        okBreak : Result := Result + '<br/>';
        okOpen :
          begin
            Emitted.Add(True);
            case T[i].Tag of
              tkI : Result := Result + '<span tts:fontStyle="italic">';
              tkB : Result := Result + '<span tts:fontWeight="bold">';
              tkU : Result := Result + '<span tts:textDecoration="underline">';
              tkFont :
                begin
                  Col := TtmlColor(T[i].Text);
                  Emitted[Emitted.Count - 1] := (Col <> '');
                  if (Col <> '') then
                    Result := Result + '<span tts:color="' + XmlAttrEscape(Col) + '">';
                end;
            end;
          end;
        okClose :
          begin
            if Emitted.Last then
              Result := Result + '</span>';
            Emitted.Delete(Emitted.Count - 1);
          end;
      end;
  finally
    Emitted.Free;
  end;
end;

function SubFmtToDfxp(const Items : TSubFmtItems; const Title, Lang : string) : string;
var SB : TStringBuilder;
    i, An : Integer;
    Txt, Region, L : string;
begin
  L := Trim(Lang);
  if (L = '') then
    L := 'en';
  SB := TStringBuilder.Create;
  try
    SB.Append('<?xml version="1.0" encoding="utf-8"?>').Append(CRLF);
    SB.Append('<tt xmlns="http://www.w3.org/ns/ttml" xmlns:ttm="http://www.w3.org/ns/ttml#metadata"' +
      ' xmlns:tts="http://www.w3.org/ns/ttml#styling" xml:lang="' + XmlAttrEscape(L) + '">').Append(CRLF);
    SB.Append('  <head>').Append(CRLF);
    SB.Append('    <metadata>').Append(CRLF);
    SB.Append('      <ttm:title>' + XmlText(Title) + '</ttm:title>').Append(CRLF);
    SB.Append('    </metadata>').Append(CRLF);
    SB.Append('    <styling>').Append(CRLF);
    SB.Append('      <style tts:fontStyle="normal" tts:fontWeight="normal" xml:id="s1" tts:color="white"' +
      ' tts:fontFamily="Arial" tts:fontSize="100%"></style>').Append(CRLF);
    SB.Append('    </styling>').Append(CRLF);
    SB.Append('    <layout>').Append(CRLF);
    SB.Append('      <region tts:extent="80% 40%" tts:origin="10% 10%" tts:displayAlign="before"' +
      ' tts:textAlign="center" xml:id="topCenter" />').Append(CRLF);
    SB.Append('      <region tts:extent="80% 40%" tts:origin="10% 50%" tts:displayAlign="after"' +
      ' tts:textAlign="center" xml:id="bottomCenter" />').Append(CRLF);
    SB.Append('    </layout>').Append(CRLF);
    SB.Append('  </head>').Append(CRLF);
    SB.Append('  <body>').Append(CRLF);
    SB.Append('    <div style="s1" xml:id="d1">').Append(CRLF);
    for i := 0 to High(Items) do
    begin
      Txt := SrtTextToTtml(Items[i].Text, An);
      if (An >= 7) then
        Region := 'topCenter'
      else
        Region := 'bottomCenter';
      SB.Append('      <p xml:id="p' + IntToStr(i + 1) + '" begin="' + TimeMsToString(Items[i].StartMs, '.') +
        '" end="' + TimeMsToString(Items[i].StopMs, '.') + '" region="' + Region + '">' + Txt + '</p>').Append(CRLF);
    end;
    SB.Append('    </div>').Append(CRLF);
    SB.Append('  </body>').Append(CRLF);
    SB.Append('</tt>').Append(CRLF);
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

// -----------------------------------------------------------------------------
// Reading WebVTT and SBV
// -----------------------------------------------------------------------------

function VttTag(const Inner : string; out Closing : Boolean; out Name, Classes : string) : Boolean;
var Low : string;
    i : Integer;
begin
  Low := LowerCase(Trim(Inner));
  Closing := (Low <> '') and (Low[1] = '/');
  if Closing then
    Low := Copy(Low, 2, MaxInt);
  i := 1;
  while (i <= Length(Low)) and CharInSet(Low[i], ['a'..'z']) do
    Inc(i);
  Name := Copy(Low, 1, i - 1);
  Classes := '';
  if (i <= Length(Low)) and (Low[i] = '.') then
  begin
    Classes := Copy(Low, i + 1, MaxInt);
    if (Pos(' ', Classes) > 0) then
      Classes := Copy(Classes, 1, Pos(' ', Classes) - 1);
  end;
  Result := (Name = 'i') or (Name = 'b') or (Name = 'u') or (Name = 'c') or
    (Name = 'v') or (Name = 'lang') or (Name = 'ruby') or (Name = 'rt');
  if Result and (i <= Length(Low)) and not CharInSet(Low[i], ['.', ' ', #9]) then
    Result := False;
end;

function CodePoint(n : Integer; out Ch : string) : Boolean;
begin
  Result := (n > 0) and (n <= $10FFFF) and not ((n >= $D800) and (n <= $DFFF));
  if not Result then
    Exit;
  if (n > $FFFF) then
    Ch := Char($D800 + ((n - $10000) shr 10)) + Char($DC00 + ((n - $10000) and $3FF))
  else
    Ch := Char(n);
end;

function VttEntity(const S : string; var i : Integer; out Ch : string) : Boolean;
var j, n : Integer;
    E : string;
begin
  Result := False;
  j := PosEx(';', S, i);
  if (j = 0) or (j - i > 10) then
    Exit;
  E := Copy(S, i + 1, j - i - 1);
  if (E = 'amp') then Ch := '&'
  else if (E = 'lt') then Ch := '<'
  else if (E = 'gt') then Ch := '>'
  else if (E = 'nbsp') then Ch := #$00A0
  else if (E = 'lrm') then Ch := #$200E
  else if (E = 'rlm') then Ch := #$200F
  else if (E = 'quot') then Ch := '"'
  else if (E = 'apos') then Ch := ''''
  else if StartsText('#x', E) then
  begin
    n := StrToIntDef('$' + Copy(E, 3, MaxInt), -1);
    if not CodePoint(n, Ch) then
      Exit;
  end
  else if StartsStr('#', E) and AllDigits(Copy(E, 2, MaxInt)) then
  begin
    n := StrToIntDef(Copy(E, 2, MaxInt), -1);
    if not CodePoint(n, Ch) then
      Exit;
  end
  else
    Exit;
  i := j + 1;
  Result := True;
end;

function VttTextToSrt(const S : string) : string;
var CStack : TList<Boolean>;
    i, j, k : Integer;
    Closing : Boolean;
    Name, Cls, Col, Ch : string;
    Parts : TArray<string>;
begin
  Result := '';
  CStack := TList<Boolean>.Create;
  try
    i := 1;
    while (i <= Length(S)) do
    begin
      if (S[i] = '<') then
      begin
        j := PosEx('>', S, i);
        if (j > 0) then
        begin
          // A time (karaoke): dropped.
          if (j > i + 1) and CharInSet(S[i + 1], ['0'..'9']) and (ParseClock(Copy(S, i + 1, j - i - 1)) >= 0) then
          begin
            i := j + 1;
            Continue;
          end;
          if VttTag(Copy(S, i + 1, j - i - 1), Closing, Name, Cls) then
          begin
            if (Name = 'i') or (Name = 'b') or (Name = 'u') then
            begin
              if Closing then
                Result := Result + '</' + Name + '>'
              else
                Result := Result + '<' + Name + '>';
            end
            else if (Name = 'c') then
            begin
              if Closing then
              begin
                if (CStack.Count > 0) then
                begin
                  if CStack.Last then
                    Result := Result + '</font>';
                  CStack.Delete(CStack.Count - 1);
                end;
              end
              else
              begin
                Col := '';
                Parts := Cls.Split(['.']);
                for k := 0 to High(Parts) do
                  if (Col = '') and (VttColorClass(Parts[k]) <> '') and (Parts[k] <> 'white') then
                    Col := VttColorClass(Parts[k]);
                CStack.Add(Col <> '');
                if (Col <> '') then
                  Result := Result + '<font color="' + Col + '">';
              end;
            end;
            // <v Name>, <lang>, <ruby>, <rt>: the tag goes, the text stays.
            i := j + 1;
            Continue;
          end;
        end;
      end
      else if (S[i] = '&') then
      begin
        if VttEntity(S, i, Ch) then
        begin
          Result := Result + Ch;
          Continue;
        end;
      end;
      Result := Result + S[i];
      Inc(i);
    end;
    for k := CStack.Count - 1 downto 0 do
      if CStack[k] then
        Result := Result + '</font>';
  finally
    CStack.Free;
  end;
end;

// {\anN} for the settings of a cue (0: the bottom middle, the default).
function VttSettingsAn(const Settings : string) : Integer;
var Toks : TArray<string>;
    k, Row, Col : Integer;
    V : string;
    F : Double;
    FS : TFormatSettings;
begin
  FS := TFormatSettings.Invariant;
  Row := 1;
  Col := 2;
  Toks := Settings.Split([' ', #9], TStringSplitOptions.ExcludeEmpty);
  for k := 0 to High(Toks) do
  begin
    V := LowerCase(Toks[k]);
    if StartsStr('line:', V) then
    begin
      V := Copy(V, 6, MaxInt);
      if (Pos(',', V) > 0) then
        V := Copy(V, 1, Pos(',', V) - 1);
      if EndsStr('%', V) then
      begin
        if TryStrToFloat(Copy(V, 1, Length(V) - 1), F, FS) then
        begin
          if (F < 35) then Row := 7
          else if (F <= 65) then Row := 4;
        end;
      end
      else if AllDigits(V) then
        Row := 7;   // a line counted from the top (line:0 = the top line)
    end
    else if StartsStr('position:', V) then
    begin
      V := Copy(V, 10, MaxInt);
      if (Pos(',', V) > 0) then
        V := Copy(V, 1, Pos(',', V) - 1);
      if EndsStr('%', V) and TryStrToFloat(Copy(V, 1, Length(V) - 1), F, FS) then
      begin
        if (F < 35) then Col := 1
        else if (F > 65) then Col := 3;
      end;
    end;
  end;
  Result := Row + Col - 1;
  if (Result = 2) then
    Result := 0;
end;

function ReadVtt(const Text : string; out Items : TSubFmtItems; out ErrorText : string) : Boolean;
var L : TArray<string>;
    List : TList<TSubFmtItem>;
    i, n, t, p, k, An : Integer;
    Block : TArray<string>;
    It : TSubFmtItem;
    Rest, EndStr, Payload, First : string;
begin
  Result := False;
  L := SplitLines(Text);
  List := TList<TSubFmtItem>.Create;
  try
    i := 0;
    // The header: "WEBVTT" and what follows it up to the first empty line.
    if (Length(L) > 0) and StartsStr('WEBVTT', TrimLeft(L[0])) then
      while (i <= High(L)) and (Trim(L[i]) <> '') do
        Inc(i);
    while (i <= High(L)) do
    begin
      while (i <= High(L)) and (Trim(L[i]) = '') do
        Inc(i);
      n := i;
      while (n <= High(L)) and (Trim(L[n]) <> '') do
        Inc(n);
      Block := Copy(L, i, n - i);
      i := n;
      if (Length(Block) = 0) then
        Continue;
      First := Trim(Block[0]);
      if (First = 'NOTE') or StartsStr('NOTE ', First) or StartsStr('NOTE'#9, First) or
        (First = 'STYLE') or (First = 'REGION') then
        Continue;
      t := -1;
      if (Pos('-->', Block[0]) > 0) then
        t := 0
      else if (Length(Block) > 1) and (Pos('-->', Block[1]) > 0) then
        t := 1;
      if (t < 0) then
        Continue;
      p := Pos('-->', Block[t]);
      It.StartMs := ParseClock(Copy(Block[t], 1, p - 1));
      Rest := Trim(Copy(Block[t], p + 3, MaxInt));
      k := 1;
      while (k <= Length(Rest)) and not CharInSet(Rest[k], [' ', #9]) do
        Inc(k);
      EndStr := Copy(Rest, 1, k - 1);
      It.StopMs := ParseClock(EndStr);
      if (It.StartMs < 0) or (It.StopMs < 0) then
        Continue;
      Payload := '';
      for k := t + 1 to High(Block) do
      begin
        if (Payload <> '') then
          Payload := Payload + CRLF;
        Payload := Payload + TrimRight(Block[k]);
      end;
      It.Text := Trim(VttTextToSrt(Payload));
      An := VttSettingsAn(Copy(Rest, Length(EndStr) + 1, MaxInt));
      if (An > 0) then
        It.Text := '{\an' + IntToStr(An) + '}' + It.Text;
      List.Add(It);
    end;
    Items := List.ToArray;
    Result := True;
  finally
    List.Free;
  end;
end;

function ReadSbv(const Text : string; out Items : TSubFmtItems; out ErrorText : string) : Boolean;
var L : TArray<string>;
    List : TList<TSubFmtItem>;
    i, p : Integer;
    It : TSubFmtItem;
    S : string;
begin
  Result := False;
  L := SplitLines(Text);
  List := TList<TSubFmtItem>.Create;
  try
    i := 0;
    while (i <= High(L)) do
    begin
      S := Trim(L[i]);
      Inc(i);
      p := Pos(',', S);
      if (p = 0) then
        Continue;
      It.StartMs := ParseClock(Copy(S, 1, p - 1));
      It.StopMs := ParseClock(Copy(S, p + 1, MaxInt));
      if (It.StartMs < 0) or (It.StopMs < 0) then
        Continue;
      It.Text := '';
      while (i <= High(L)) and (Trim(L[i]) <> '') do
      begin
        if (It.Text <> '') then
          It.Text := It.Text + CRLF;
        It.Text := It.Text + Trim(L[i]);
        Inc(i);
      end;
      List.Add(It);
    end;
    Items := List.ToArray;
    Result := True;
  finally
    List.Free;
  end;
end;

// -----------------------------------------------------------------------------
// Reading DFXP / TTML
// -----------------------------------------------------------------------------

type
  TTtStyle = record
    Italic, Bold, Under : Integer;    // -1: not set, 0: no, 1: yes
    ColorSet : Boolean;
    Color : string;                   // '' = white, the colour of a subtitle anyway
  end;

  TTtRun = record
    Brk : Boolean;
    Text : string;
    St : TTtStyle;
  end;

  TTtRegion = record
    OriginY, ExtentH : Double;        // percent of the height, -1 if not given
    Align : string;                   // displayAlign, '' if not given
  end;

  TTtReader = class
  private
    FStyles : TDictionary<string, IXMLNode>;
    FRegions : TDictionary<string, TTtRegion>;
    FFps, FTickRate, FHeightPx, FRows : Double;
    FItems : TList<TSubFmtItem>;
    function Attr(N : IXMLNode; const Name : string) : string;
    function OwnStyle(N : IXMLNode; Depth : Integer) : TTtStyle;
    function ParseTime(const S : string; out Ms : Double) : Boolean;
    function Percent(const V : string; Total : Double) : Double;
    function RegionOf(N : IXMLNode) : TTtRegion;
    function IsTop(const R : TTtRegion) : Boolean;
    procedure Walk(N : IXMLNode; const St : TTtStyle; Runs : TList<TTtRun>);
    procedure ReadP(P : IXMLNode; const St : TTtStyle; ParentBegin, ParentEnd : Double; const RegionId : string);
    procedure ReadContainer(N : IXMLNode; const St : TTtStyle; ParentBegin, ParentEnd : Double; const RegionId : string);
    procedure ReadHead(N : IXMLNode);
  public
    constructor Create;
    destructor Destroy; override;
    function Read(Root : IXMLNode; out Items : TSubFmtItems; out ErrorText : string) : Boolean;
  end;

function EmptyStyle : TTtStyle;
begin
  Result.Italic := -1;
  Result.Bold := -1;
  Result.Under := -1;
  Result.ColorSet := False;
  Result.Color := '';
end;

procedure MergeStyle(var A : TTtStyle; const B : TTtStyle);
begin
  if (B.Italic >= 0) then A.Italic := B.Italic;
  if (B.Bold >= 0) then A.Bold := B.Bold;
  if (B.Under >= 0) then A.Under := B.Under;
  if B.ColorSet then
  begin
    A.ColorSet := True;
    A.Color := B.Color;
  end;
end;

constructor TTtReader.Create;
begin
  inherited;
  FStyles := TDictionary<string, IXMLNode>.Create;
  FRegions := TDictionary<string, TTtRegion>.Create;
  FItems := TList<TSubFmtItem>.Create;
end;

destructor TTtReader.Destroy;
begin
  FItems.Free;
  FRegions.Free;
  FStyles.Free;
  inherited;
end;

function TTtReader.Attr(N : IXMLNode; const Name : string) : string;
var i : Integer;
    A : IXMLNode;
begin
  Result := '';
  if (N = nil) or (N.NodeType <> ntElement) then
    Exit;
  for i := 0 to N.AttributeNodes.Count - 1 do
  begin
    A := N.AttributeNodes[i];
    if SameText(A.LocalName, Name) then
      Exit(Trim(VarToStr(A.NodeValue)));
  end;
end;

// The style of an element: the styles it names (style="s1 s2"), then its
// own attributes.
function TTtReader.OwnStyle(N : IXMLNode; Depth : Integer) : TTtStyle;
var Refs : TArray<string>;
    i : Integer;
    S : IXMLNode;
    V : string;
    Toks : TArray<string>;
begin
  Result := EmptyStyle;
  if (Depth > 10) then
    Exit;
  Refs := Attr(N, 'style').Split([' ', #9], TStringSplitOptions.ExcludeEmpty);
  for i := 0 to High(Refs) do
    if FStyles.TryGetValue(Refs[i], S) then
      MergeStyle(Result, OwnStyle(S, Depth + 1));
  V := LowerCase(Attr(N, 'fontStyle'));
  if (V = 'italic') or (V = 'oblique') then Result.Italic := 1
  else if (V = 'normal') then Result.Italic := 0;
  V := LowerCase(Attr(N, 'fontWeight'));
  if (V = 'bold') then Result.Bold := 1
  else if (V = 'normal') then Result.Bold := 0;
  V := LowerCase(Attr(N, 'textDecoration'));
  if (V <> '') then
  begin
    Toks := V.Split([' '], TStringSplitOptions.ExcludeEmpty);
    for i := 0 to High(Toks) do
      if (Toks[i] = 'underline') then Result.Under := 1
      else if (Toks[i] = 'nounderline') or (Toks[i] = 'none') then Result.Under := 0;
  end;
  V := Attr(N, 'color');
  if (V <> '') then
  begin
    Result.ColorSet := True;
    Result.Color := NormColor(V);
  end;
end;

function TTtReader.ParseTime(const S : string; out Ms : Double) : Boolean;
var V, Num : string;
    P : TArray<string>;
    F, Sec, Frames : Double;
    Mult : Double;
    FS : TFormatSettings;
begin
  Result := False;
  FS := TFormatSettings.Invariant;
  V := Trim(S);
  if (V = '') then
    Exit;
  if (Pos(':', V) > 0) then
  begin
    P := V.Split([':']);
    if (Length(P) < 3) or (Length(P) > 4) or not AllDigits(P[0]) or not AllDigits(P[1]) then
      Exit;
    if not TryStrToFloat(P[2], Sec, FS) or (Sec < 0) then
      Exit;
    Frames := 0;
    if (Length(P) = 4) then
      if not TryStrToFloat(P[3], Frames, FS) or (Frames < 0) then
        Exit;
    Ms := ((StrToInt(P[0]) * 60 + StrToInt(P[1])) * 60 + Sec + Frames / FFps) * 1000;
    Exit(True);
  end;
  if EndsText('ms', V) then
  begin
    Num := Copy(V, 1, Length(V) - 2);
    Mult := 1;
  end
  else
  begin
    Num := Copy(V, 1, Length(V) - 1);
    case LowerCase(V[Length(V)])[1] of
      'h' : Mult := 3600000;
      'm' : Mult := 60000;
      's' : Mult := 1000;
      'f' : Mult := 1000 / FFps;
      't' : Mult := 1000 / FTickRate;
    else
      Exit;
    end;
  end;
  if (Num = '') or not CharInSet(Num[1], ['0'..'9', '.']) or not TryStrToFloat(Num, F, FS) or (F < 0) then
    Exit;
  Ms := F * Mult;
  Result := True;
end;

// "10%" or "100px" (of Total pixels) or "2c" (of Total rows), in percent;
// -1 if it can't be told.
function TTtReader.Percent(const V : string; Total : Double) : Double;
var F : Double;
    FS : TFormatSettings;
begin
  Result := -1;
  FS := TFormatSettings.Invariant;
  if EndsStr('%', V) then
  begin
    if TryStrToFloat(Copy(V, 1, Length(V) - 1), F, FS) then
      Result := F;
  end
  else if EndsStr('px', V) and (Total > 0) then
  begin
    if TryStrToFloat(Copy(V, 1, Length(V) - 2), F, FS) then
      Result := F * 100 / Total;
  end;
end;

function TTtReader.RegionOf(N : IXMLNode) : TTtRegion;
var P : TArray<string>;
begin
  Result.OriginY := -1;
  Result.ExtentH := -1;
  Result.Align := LowerCase(Attr(N, 'displayAlign'));
  P := Attr(N, 'origin').Split([' ', #9], TStringSplitOptions.ExcludeEmpty);
  if (Length(P) = 2) then
  begin
    if EndsStr('c', P[1]) and (FRows > 0) then
      Result.OriginY := Percent(Copy(P[1], 1, Length(P[1]) - 1) + '%', 0) * 100 / FRows
    else
      Result.OriginY := Percent(P[1], FHeightPx);
  end;
  P := Attr(N, 'extent').Split([' ', #9], TStringSplitOptions.ExcludeEmpty);
  if (Length(P) = 2) then
  begin
    if EndsStr('c', P[1]) and (FRows > 0) then
      Result.ExtentH := Percent(Copy(P[1], 1, Length(P[1]) - 1) + '%', 0) * 100 / FRows
    else
      Result.ExtentH := Percent(P[1], FHeightPx);
  end;
end;

// At the top of the screen: the text of the region is in its upper half.
function TTtReader.IsTop(const R : TTtRegion) : Boolean;
var Y : Double;
begin
  Result := False;
  if (R.OriginY < 0) and (R.Align = '') then
    Exit;
  Y := Max(R.OriginY, 0);
  if (R.Align = 'after') then
  begin
    if (R.ExtentH >= 0) then
      Result := (Y + R.ExtentH <= 50);
  end
  else if (R.Align = 'center') then
  begin
    if (R.ExtentH >= 0) then
      Result := (Y + R.ExtentH / 2 < 35);
  end
  else
    Result := (Y < 50);
end;

procedure TTtReader.ReadHead(N : IXMLNode);
var i : Integer;
    C : IXMLNode;
    Ln, Id : string;
begin
  if (N = nil) or (N.NodeType <> ntElement) then
    Exit;
  for i := 0 to N.ChildNodes.Count - 1 do
  begin
    C := N.ChildNodes[i];
    if (C.NodeType <> ntElement) then
      Continue;
    Ln := LowerCase(C.LocalName);
    Id := Attr(C, 'id');
    if (Ln = 'style') and (Id <> '') then
      FStyles.AddOrSetValue(Id, C)
    else if (Ln = 'region') and (Id <> '') then
      FRegions.AddOrSetValue(Id, RegionOf(C))
    else
      ReadHead(C);
  end;
end;

procedure TTtReader.Walk(N : IXMLNode; const St : TTtStyle; Runs : TList<TTtRun>);
var i : Integer;
    C : IXMLNode;
    R : TTtRun;
    S2 : TTtStyle;
    Ln : string;
begin
  for i := 0 to N.ChildNodes.Count - 1 do
  begin
    C := N.ChildNodes[i];
    case C.NodeType of
      ntText, ntCData :
        begin
          R.Brk := False;
          R.Text := VarToStr(C.NodeValue);
          R.St := St;
          Runs.Add(R);
        end;
      ntElement :
        begin
          Ln := LowerCase(C.LocalName);
          if (Ln = 'br') then
          begin
            R.Brk := True;
            R.Text := '';
            R.St := St;
            Runs.Add(R);
          end
          else if (Ln = 'metadata') or (Ln = 'set') or (Ln = 'image') then
            Continue
          else
          begin
            S2 := St;
            MergeStyle(S2, OwnStyle(C, 0));
            Walk(C, S2, Runs);
          end;
        end;
    end;
  end;
end;

// The text of a <p> as in a SRT. Spaces, tabs and line ends of the file
// are one space; none at the start or the end of a line.
function RunsToSrt(Runs : TList<TTtRun>) : string;
type TOpen = record Tag : Char; Color : string; end;
var i, k, m : Integer;
    Clean : TList<TTtRun>;
    R : TTtRun;
    T : string;
    LastSpace : Boolean;
    Stack : TList<TOpen>;
    O : TOpen;
    Want : array[0..3] of Boolean;

  procedure TrimEnd;
  var j : Integer;
      X : TTtRun;
  begin
    j := Clean.Count - 1;
    while (j >= 0) and not Clean[j].Brk do
    begin
      X := Clean[j];
      if (X.Text <> '') then
      begin
        if (X.Text[Length(X.Text)] = ' ') then
        begin
          X.Text := Copy(X.Text, 1, Length(X.Text) - 1);
          Clean[j] := X;
        end;
        Exit;
      end;
      Dec(j);
    end;
  end;

  function Satisfied(const Op : TOpen; const St : TTtStyle) : Boolean;
  begin
    case Op.Tag of
      'i' : Result := (St.Italic = 1);
      'b' : Result := (St.Bold = 1);
      'u' : Result := (St.Under = 1);
    else
      Result := (St.Color <> '') and (St.Color = Op.Color);
    end;
  end;

begin
  Result := '';
  Clean := TList<TTtRun>.Create;
  Stack := TList<TOpen>.Create;
  try
    LastSpace := True;
    for i := 0 to Runs.Count - 1 do
    begin
      R := Runs[i];
      if R.Brk then
      begin
        TrimEnd;
        Clean.Add(R);
        LastSpace := True;
        Continue;
      end;
      T := '';
      for k := 1 to Length(R.Text) do
        if CharInSet(R.Text[k], [' ', #9, #10, #13]) then
        begin
          if not LastSpace then
            T := T + ' ';
          LastSpace := True;
        end
        else
        begin
          T := T + R.Text[k];
          LastSpace := False;
        end;
      if (T <> '') then
      begin
        R.Text := T;
        Clean.Add(R);
      end;
    end;
    TrimEnd;

    for i := 0 to Clean.Count - 1 do
    begin
      R := Clean[i];
      if R.Brk then
      begin
        Result := Result + CRLF;
        Continue;
      end;
      if (R.Text = '') then
        Continue;
      // Close what this text isn't (and what was opened after it).
      k := 0;
      while (k < Stack.Count) and Satisfied(Stack[k], R.St) do
        Inc(k);
      for m := Stack.Count - 1 downto k do
      begin
        case Stack[m].Tag of
          'i' : Result := Result + '</i>';
          'b' : Result := Result + '</b>';
          'u' : Result := Result + '</u>';
        else
          Result := Result + '</font>';
        end;
        Stack.Delete(m);
      end;
      // Open what it is and isn't open yet.
      Want[0] := (R.St.Italic = 1);
      Want[1] := (R.St.Bold = 1);
      Want[2] := (R.St.Under = 1);
      Want[3] := (R.St.Color <> '');
      for m := 0 to Stack.Count - 1 do
        case Stack[m].Tag of
          'i' : Want[0] := False;
          'b' : Want[1] := False;
          'u' : Want[2] := False;
        else
          Want[3] := False;
        end;
      if Want[3] then
      begin
        O.Tag := 'f'; O.Color := R.St.Color; Stack.Add(O);
        Result := Result + '<font color="' + R.St.Color + '">';
      end;
      if Want[1] then
      begin
        O.Tag := 'b'; O.Color := ''; Stack.Add(O);
        Result := Result + '<b>';
      end;
      if Want[0] then
      begin
        O.Tag := 'i'; O.Color := ''; Stack.Add(O);
        Result := Result + '<i>';
      end;
      if Want[2] then
      begin
        O.Tag := 'u'; O.Color := ''; Stack.Add(O);
        Result := Result + '<u>';
      end;
      Result := Result + R.Text;
    end;
    for m := Stack.Count - 1 downto 0 do
      case Stack[m].Tag of
        'i' : Result := Result + '</i>';
        'b' : Result := Result + '</b>';
        'u' : Result := Result + '</u>';
      else
        Result := Result + '</font>';
      end;
  finally
    Stack.Free;
    Clean.Free;
  end;
  Result := NoEmptyLines(Result);
end;

procedure TTtReader.ReadP(P : IXMLNode; const St : TTtStyle; ParentBegin, ParentEnd : Double; const RegionId : string);
var B, E, D : Double;
    S2 : TTtStyle;
    Runs : TList<TTtRun>;
    It : TSubFmtItem;
    Rid : string;
    R : TTtRegion;
    i : Integer;
    Top : Boolean;
begin
  if not ParseTime(Attr(P, 'begin'), B) then
    Exit;
  B := ParentBegin + B;
  if ParseTime(Attr(P, 'end'), E) then
    E := ParentBegin + E
  else if ParseTime(Attr(P, 'dur'), D) then
    E := B + D
  else if (ParentEnd >= 0) then
    E := ParentEnd
  else
    Exit;
  S2 := St;
  MergeStyle(S2, OwnStyle(P, 0));
  Runs := TList<TTtRun>.Create;
  try
    Walk(P, S2, Runs);
    It.Text := RunsToSrt(Runs);
  finally
    Runs.Free;
  end;
  // Its place: its own region, or the one of a <div>, or of its first <span>
  // (ffmpeg puts it there), or the place given on the <p> itself.
  Rid := Attr(P, 'region');
  if (Rid = '') then
    Rid := RegionId;
  if (Rid = '') then
    for i := 0 to P.ChildNodes.Count - 1 do
      if (P.ChildNodes[i].NodeType = ntElement) and (Attr(P.ChildNodes[i], 'region') <> '') then
      begin
        Rid := Attr(P.ChildNodes[i], 'region');
        Break;
      end;
  Top := False;
  if (Attr(P, 'origin') <> '') or (Attr(P, 'displayAlign') <> '') then
    Top := IsTop(RegionOf(P))
  else if (Rid <> '') and FRegions.TryGetValue(Rid, R) then
    Top := IsTop(R);
  if Top then
    It.Text := '{\an8}' + It.Text;
  It.StartMs := Round(B);
  It.StopMs := Round(E);
  FItems.Add(It);
end;

procedure TTtReader.ReadContainer(N : IXMLNode; const St : TTtStyle; ParentBegin, ParentEnd : Double; const RegionId : string);
var i : Integer;
    C : IXMLNode;
    B, E : Double;
    S2 : TTtStyle;
    Rid, Ln : string;
begin
  for i := 0 to N.ChildNodes.Count - 1 do
  begin
    C := N.ChildNodes[i];
    if (C.NodeType <> ntElement) then
      Continue;
    Ln := LowerCase(C.LocalName);
    if (Ln = 'p') then
      ReadP(C, St, ParentBegin, ParentEnd, RegionId)
    else if (Ln = 'div') then
    begin
      B := 0;
      if ParseTime(Attr(C, 'begin'), B) then
        B := ParentBegin + B
      else
        B := ParentBegin;
      if ParseTime(Attr(C, 'end'), E) then
        E := ParentBegin + E
      else
        E := ParentEnd;
      S2 := St;
      MergeStyle(S2, OwnStyle(C, 0));
      Rid := Attr(C, 'region');
      if (Rid = '') then
        Rid := RegionId;
      ReadContainer(C, S2, B, E, Rid);
    end;
  end;
end;

function TTtReader.Read(Root : IXMLNode; out Items : TSubFmtItems; out ErrorText : string) : Boolean;
var i : Integer;
    C, Body : IXMLNode;
    V : string;
    P : TArray<string>;
    F, F2, Sub, Bg, En : Double;
    FS : TFormatSettings;
    St : TTtStyle;
    Arr : TArray<TSubFmtItem>;
    j : Integer;
    Tmp : TSubFmtItem;
begin
  Result := False;
  FS := TFormatSettings.Invariant;
  // Frames and ticks.
  FFps := 30;
  if TryStrToFloat(Attr(Root, 'frameRate'), F, FS) and (F > 0) then
    FFps := F;
  P := Attr(Root, 'frameRateMultiplier').Split([' '], TStringSplitOptions.ExcludeEmpty);
  if (Length(P) = 2) and TryStrToFloat(P[0], F, FS) and TryStrToFloat(P[1], F2, FS) and (F > 0) and (F2 > 0) then
    FFps := FFps * F / F2;
  Sub := 1;
  if TryStrToFloat(Attr(Root, 'subFrameRate'), F, FS) and (F > 0) then
    Sub := F;
  if TryStrToFloat(Attr(Root, 'tickRate'), F, FS) and (F > 0) then
    FTickRate := F
  else if (Attr(Root, 'frameRate') <> '') then
    FTickRate := FFps * Sub
  else
    FTickRate := 1;
  // The size of the screen, for the places given in pixels or in rows.
  FHeightPx := 0;
  P := Attr(Root, 'extent').Split([' '], TStringSplitOptions.ExcludeEmpty);
  if (Length(P) = 2) and EndsStr('px', P[1]) and TryStrToFloat(Copy(P[1], 1, Length(P[1]) - 2), F, FS) then
    FHeightPx := F;
  FRows := 15;
  P := Attr(Root, 'cellResolution').Split([' '], TStringSplitOptions.ExcludeEmpty);
  if (Length(P) = 2) and TryStrToFloat(P[1], F, FS) and (F > 0) then
    FRows := F;

  Body := nil;
  for i := 0 to Root.ChildNodes.Count - 1 do
  begin
    C := Root.ChildNodes[i];
    if (C.NodeType <> ntElement) then
      Continue;
    V := LowerCase(C.LocalName);
    if (V = 'head') then
      ReadHead(C)
    else if (V = 'body') then
      Body := C;
  end;
  if (Body = nil) then
  begin
    ErrorText := 'it has no <body>.';
    Exit;
  end;
  St := OwnStyle(Body, 0);
  Bg := 0;
  if not ParseTime(Attr(Body, 'begin'), Bg) then
    Bg := 0;
  En := -1;
  if ParseTime(Attr(Body, 'end'), En) then
    En := Bg + En
  else
    En := -1;
  ReadContainer(Body, St, Bg, En, Attr(Body, 'region'));

  // In the order of their times (the order of the file if equal).
  Arr := FItems.ToArray;
  for i := 1 to High(Arr) do
  begin
    Tmp := Arr[i];
    j := i - 1;
    while (j >= 0) and (Arr[j].StartMs > Tmp.StartMs) do
    begin
      Arr[j + 1] := Arr[j];
      Dec(j);
    end;
    Arr[j + 1] := Tmp;
  end;
  Items := Arr;
  Result := True;
end;

// MSXML: "<reason>\r\nLine: <n>\r\n<the XML>\r\nURL: <file>": the reason
// and the line number only
function XmlErrorReason(const Msg : string) : string;
var L : TArray<string>;
    i : Integer;
    S : string;
begin
  L := Msg.Replace(#13, '').Split([#10]);
  Result := '';
  for i := 0 to High(L) do
  begin
    S := Trim(L[i]);
    if S = '' then
      Continue;
    if Result = '' then
      Result := S
    else if StartsText('Line:', S) then
    begin
      Result := Result + ' ' + LowerCase(Copy(S, 1, 1)) + Copy(S, 2, MaxInt);
      Break;
    end;
  end;
  if Result = '' then
    Result := 'unknown error';
end;

function ReadTtml(const FileName : string; out Items : TSubFmtItems; out ErrorText : string) : Boolean;
var Doc : IXMLDocument;
    R : TTtReader;
    Why : string;
begin
  Result := False;
  try
    Doc := TXMLDocument.Create(nil);
    Doc.ParseOptions := [poPreserveWhiteSpace];
    Doc.LoadFromFile(FileName);
    Doc.Active := True;
  except
    on E : Exception do
    begin
      // the parser's message also holds the line of XML and the file URL:
      // only its first line and the line number are kept
      ErrorText := '"' + ExtractFileName(FileName) + '" is not a valid XML file (' + XmlErrorReason(E.Message) + ').';
      Exit;
    end;
  end;
  if (Doc.DocumentElement = nil) or not SameText(Doc.DocumentElement.LocalName, 'tt') then
  begin
    ErrorText := '"' + ExtractFileName(FileName) + '" is not a Timed Text file (DFXP / TTML): it doesn''t start with <tt>.';
    Exit;
  end;
  R := TTtReader.Create;
  try
    Result := R.Read(Doc.DocumentElement, Items, Why);
    if not Result then
      ErrorText := '"' + ExtractFileName(FileName) + '" can''t be read: ' + Why;
  finally
    R.Free;
  end;
end;

// -----------------------------------------------------------------------------
// Files
// -----------------------------------------------------------------------------

function ReadSrt(const FileName : string; out Items : TSubFmtItems; out ErrorText : string) : Boolean;
var P : TSRTParser;
    i : Integer;
begin
  Result := False;
  P := TSRTParser.Create;
  try
    try
      P.Load(FileName, GetACP);
    except
      on E : Exception do
      begin
        ErrorText := 'Cannot read "' + FileName + '" (' + E.Message + ').';
        Exit;
      end;
    end;
    SetLength(Items, P.GetCount);
    for i := 0 to P.GetCount - 1 do
    begin
      Items[i].StartMs := P.GetAt(i).Start;
      Items[i].StopMs := P.GetAt(i).Stop;
      Items[i].Text := P.GetAt(i).Text;
    end;
    Result := True;
  finally
    P.Free;
  end;
end;

function SubFmtReadFile(const FileName : string; out Items : TSubFmtItems;
  out ErrorText : string) : Boolean;
var E, Text : string;
begin
  Result := False;
  Items := nil;
  ErrorText := '';
  if not FileExists(FileName) then
  begin
    ErrorText := '"' + FileName + '" doesn''t exist.';
    Exit;
  end;
  E := ExtOf(FileName);
  if (E = '.srt') then
    Result := ReadSrt(FileName, Items, ErrorText)
  else if (E = '.dfxp') or (E = '.ttml') then
    Result := ReadTtml(FileName, Items, ErrorText)
  else if (E = '.vtt') or (E = '.sbv') then
  begin
    if not ReadTextFile(FileName, Text, ErrorText) then
      Exit;
    if (E = '.vtt') then
      Result := ReadVtt(Text, Items, ErrorText)
    else
      Result := ReadSbv(Text, Items, ErrorText);
  end
  else
    ErrorText := 'The format of "' + ExtractFileName(FileName) + '" is not known (.srt, .vtt, .sbv, .dfxp or .ttml).';
  if Result and (E <> '.srt') and (Length(Items) = 0) then
  begin
    ErrorText := 'No subtitle found in "' + ExtractFileName(FileName) + '".';
    Result := False;
  end;
end;

function WriteUtf8File(const FileName, Text : string; out ErrorText : string) : Boolean;
var Tmp : string;
    FS : TFileStream;
    B : TBytes;
const BOM : array[0..2] of Byte = ($EF, $BB, $BF);
begin
  Result := False;
  Tmp := FileName + '.vsstmp';
  try
    FS := TFileStream.Create(Tmp, fmCreate);
    try
      FS.WriteBuffer(BOM, 3);
      B := TEncoding.UTF8.GetBytes(Text);
      if (Length(B) > 0) then
        FS.WriteBuffer(B[0], Length(B));
    finally
      FS.Free;
    end;
  except
    on E : Exception do
    begin
      SysUtils.DeleteFile(Tmp);
      ErrorText := 'Cannot write "' + FileName + '" (' + E.Message + ').';
      Exit;
    end;
  end;
  if not MoveFileEx(PChar(Tmp), PChar(FileName), MOVEFILE_REPLACE_EXISTING) then
  begin
    ErrorText := 'Cannot write "' + FileName + '" (' + SysErrorMessage(GetLastError) + ').';
    SysUtils.DeleteFile(Tmp);
    Exit;
  end;
  Result := True;
end;

function SubFmtConvertFile(const InFile, OutFile : string; out ErrorText : string;
  const Lang : string) : Boolean;
var Items : TSubFmtItems;
    E, S : string;
begin
  Result := False;
  E := ExtOf(OutFile);
  if (E <> '.srt') and (E <> '.vtt') and (E <> '.sbv') and (E <> '.dfxp') and (E <> '.ttml') then
  begin
    ErrorText := 'The format of "' + ExtractFileName(OutFile) + '" is not known (.srt, .vtt, .sbv, .dfxp or .ttml).';
    Exit;
  end;
  if not SubFmtReadFile(InFile, Items, ErrorText) then
    Exit;
  if (E = '.srt') then
    S := SubFmtToSrt(Items)
  else if (E = '.vtt') then
    S := SubFmtToVtt(Items)
  else if (E = '.sbv') then
    S := SubFmtToSbv(Items)
  else
    S := SubFmtToDfxp(Items, ChangeFileExt(ExtractFileName(OutFile), ''), Lang);
  Result := WriteUtf8File(OutFile, S, ErrorText);
end;

end.
