// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026

unit SRTParserUnit;

interface

uses Classes, Contnrs, TntCompatUnit, MiscToolsUnit;

type
  TSRTSubtitle = class
    Start, Stop : Integer;
    Text : WideString;
  end;
  
  TSRTParser = class
  private
    FIsUTF8 : Boolean;
    FAutoCorrectedFile : Boolean;
    FSubList : TObjectList;
    FGreekANSI : Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    function Load(Stream : TStream) : Integer; overload;
    function Load(Source : MyTTntStringList) : Integer; overload;
    function Load(Filename : WideString; ANSICodepage : Integer = 1253) : Integer; overload;

    function GetCount : Integer;
    function GetAt(Index : Integer) : TSRTSubtitle;
  published
    property IsUTF8 : Boolean read FIsUTF8;
    property AutoCorrectedFile : Boolean read FAutoCorrectedFile;
    // FIX (0.9.4): an ANSI file read as Greek (1253) whatever the language
    property GreekANSI : Boolean read FGreekANSI;
  end;

implementation

uses SysUtils, Windows;

// Helper: a file loaded as ANSI was decoded using the system's default
// ANSI codepage. If that codepage doesn't match the language the
// subtitle was actually written in (e.g. a German .srt opened on a
// non-Western-European Windows install, or vice versa for Greek), any
// byte with no mapping in the wrong codepage gets silently replaced with
// '?' during that first decode. This re-reads the file's raw bytes and
// redecodes them using the codepage for the project's configured target
// language (Preferences > Dictionary > "Target language"), fixing the
// garbled text.
function ReDecodeANSI(var Source : MyTTntStringList; const Filename : WideString; ANSICodepage : Integer) : Boolean;
var
  i : Integer;
  HasHighBytes : Boolean;
  RawBytes : TBytes;
  FS : TFileStream;
  DecodedText : WideString;
begin
  Result := False;
  // Only process if detected as ANSI
  if Source.LastFileCharSet <> csAnsi then
    Exit;

  if not FileExists(Filename) then
    Exit;

  // Read the file's raw bytes ourselves and check THOSE for high bytes
  // (0x80-0xFF), rather than scanning Source. By this point Source was
  // already decoded once by LoadFromFile using the system ANSI codepage
  // -- on a mismatched codepage, any byte with no mapping gets silently
  // replaced with '?' (0x3F) during that first decode. Checking the
  // already-loaded Source for high bytes would just be checking a string
  // full of '?' marks and never trigger the re-decode below, which is
  // exactly the bug: the very evidence we're looking for gets destroyed
  // before we get a chance to look at it.
  try
    FS := TFileStream.Create(Filename, fmOpenRead or fmShareDenyWrite);
    try
      SetLength(RawBytes, FS.Size);
      if FS.Size > 0 then
        FS.ReadBuffer(RawBytes[0], FS.Size);
    finally
      FS.Free;
    end;
  except
    Exit; // Can't read the file a second time, give up quietly
  end;

  HasHighBytes := False;
  for i := 0 to Length(RawBytes) - 1 do
  begin
    if RawBytes[i] >= $80 then
    begin
      HasHighBytes := True;
      Break;
    end;
  end;

  if not HasHighBytes then
    Exit; // Genuinely plain ASCII, nothing to fix

  // FIX (0.9.4): a Greek file in a project with no Greek language (and no
  // Greek preset) was read with the Western code page: gibberish
  if (ANSICodepage <> 1253) and LooksGreekANSI(RawBytes) then
  begin
    ANSICodepage := 1253;
    Result := True;
  end;

  try
    DecodedText := TEncoding.GetEncoding(ANSICodepage).GetString(RawBytes);
    if Length(DecodedText) > 0 then
    begin
      Source.Clear;
      Source.Text := DecodedText;
    end;
  except
    // On error, keep original load result
  end;
end;

// FIX: True if any line holds a non-ASCII character. Used to tell a real
// UTF-8-without-BOM file apart from a plain-ASCII one: pure ASCII is also
// "valid UTF-8", but such a file is better kept as it is (ANSI, no BOM)
// than silently turned into UTF-8 with BOM on the next save.
function ContainsNonASCII(Source : MyTTntStringList) : Boolean;
var i, j : Integer;
    S : string;
begin
  Result := False;
  for i := 0 to Source.Count-1 do
  begin
    S := Source[i];
    for j := 1 to Length(S) do
      if Ord(S[j]) > 127 then
      begin
        Result := True;
        Exit;
      end;
  end;
end;

constructor TSRTParser.Create;
begin
  FSubList := TObjectList.Create(True);
  FIsUTF8 := False;
  FAutoCorrectedFile := False;
end;

destructor TSRTParser.Destroy;
begin
  inherited;
  FreeAndNil(FSubList);
end;

function TSRTParser.GetCount : Integer;
begin
  Result := FSubList.Count;
end;

function TSRTParser.GetAt(Index : Integer) : TSRTSubtitle;
begin
  Result := TSRTSubtitle(FSubList[Index]);
end;

function TSRTParser.Load(Stream : TStream) : Integer;
var Source : MyTTntStringList;
begin
  Source := MyTTntStringList.Create;
  Source.LoadFromStream(Stream);
  Result := Load(Source);
  Source.Free;
end;

function TSRTParser.Load(Source : MyTTntStringList) : Integer;
var i, lineIndex : integer;
    Start, Stop, NextStart, NextStop : Integer;
    S, SubText : WideString;
    Sub : TSRTSubtitle;
begin
  // Note: Greek ANSI re-decoding happens in Load(Filename) overload
  // which has access to the original filename. Here we just proceed with
  // whatever Source was passed to us.

  FIsUTF8 := (Source.LastFileCharSet <> csAnsi);
  FAutoCorrectedFile := False;
  lineIndex := 0;

  // Add a blank line because TTntStringList is eating the last line
  // if it's blank. This is safe because we will trim the text later anyway.
  Source.Add('');

  // Skip lines until a timestamps line
  while (lineIndex < Source.Count) do
  begin
    S := Source[lineIndex];
    Inc(lineIndex);
    if IsTimeStampsLine(S, Start, Stop) then
      Break;
  end;

  while (lineIndex < Source.Count) do
  begin
    // Copy text until a timestamps line
    SubText := '';
    while (lineIndex < Source.Count) do
    begin
      S := Source[lineIndex];
      Inc(lineIndex);
      if IsTimeStampsLine(S, NextStart, NextStop) then
        Break;
      SubText := SubText + Trim(S) + CRLF;
    end;
    SubText := TrimRight(SubText);
    if (Start <> -1) and (Stop <> -1) then
    begin
      // Auto fix timestamp if this subtitle stop time is equal
      // to next subtitle start time
      if (Stop = NextStart) then
      begin
        FAutoCorrectedFile := True;
        Dec(Stop);
      end;
      // Remove the index line if any
      i := RPos(CRLF, SubText);
      if ((i > 0) and (StrToIntDef(Copy(SubText, i+2, MaxInt), -1) <> -1) and (lineIndex < Source.Count)) then
      begin
        Delete(SubText, i, MaxInt);
      end;
      Sub := TSRTSubtitle.Create;
      Sub.Start := Start;
      Sub.Stop := Stop;
      Sub.Text := Trim(SubText);

      FSubList.Add(Sub);
    end;
    Start := NextStart;
    Stop := NextStop;
  end;
  
  Result := FSubList.Count;
end;

function TSRTParser.Load(Filename : WideString; ANSICodepage : Integer) : Integer;
var Source : MyTTntStringList;
    ForcedUTF8 : Boolean;
begin
  Source := MyTTntStringList.Create;
  ForcedUTF8 := False;
  try
    // FIX: LoadFromFile with no explicit encoding auto-detects via BOM,
    // falling back to the system ANSI codepage if none is found. A
    // UTF-8-without-BOM file (common - this app itself offers a "Save as
    // UTF8" option when creating a project) can then contain byte
    // sequences with no mapping in that ANSI codepage, raising
    // EEncodingError and aborting the whole load. Retry explicitly as
    // UTF-8 in that case before giving up.
    try
      Source.LoadFromFile(Filename);
    except
      on EEncodingError do
      begin
        Source.LoadFromFile(Filename, TEncoding.UTF8);
        ForcedUTF8 := True;
      end;
    end;

    // FIX: the catch above only handles the case where misreading the file
    // as ANSI raised an exception outright. Real-world UTF-8-without-BOM
    // text (e.g. Greek) usually does NOT raise EEncodingError when misread
    // as ANSI - every byte value is still a valid single-byte ANSI
    // character, just the wrong one, so it silently produces garbled/
    // mojibake text instead of failing. If the file was auto-detected as
    // plain ANSI (no BOM found) but its raw bytes are actually well-formed
    // UTF-8, re-load it explicitly as UTF-8 instead of trusting the ANSI
    // guess.
    if (not ForcedUTF8) and (Source.LastFileCharSet = csAnsi) and IsValidUTF8File(Filename) then
    begin
      Source.LoadFromFile(Filename, TEncoding.UTF8);
      ForcedUTF8 := True;
    end;
  except
    Source.Free;
    raise;
  end;
  
  // If file was detected as ANSI but contains high-byte characters,
  // re-decode it with the target language's codepage to fix garbled text.
  // Skipped entirely when we already forced a UTF-8 reload above (whether
  // Source.LastFileCharSet itself gets updated to reflect an explicitly-
  // passed encoding isn't something to rely on either way) - that text is
  // already correct, and running this against it would corrupt it again by
  // pushing already-correct WideString content back through an ANSI
  // codepage.
  if not ForcedUTF8 then
    FGreekANSI := ReDecodeANSI(Source, Filename, ANSICodepage);
  
  Result := Load(Source);
  // FIX: MyTTntStringList ignores the encoding passed to LoadFromFile and
  // re-detects it from the BOM, so a UTF-8-without-BOM file still reports
  // LastFileCharSet = csAnsi and Load(Source) above marked it as ANSI. Now
  // that a loaded file keeps its own encoding (see LoadSubtitles in
  // main.pas), that would have saved it back as ANSI.
  if ForcedUTF8 and ContainsNonASCII(Source) then
    FIsUTF8 := True;
  Source.Free;
end;

end.
