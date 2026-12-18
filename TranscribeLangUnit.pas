unit TranscribeLangUnit;

// FEATURE (1.0.2): "Keep only some languages" of "Transcribe the audio".
// A video transcribed in Automatic (several languages) gets one language per
// subtitle, from the text of the subtitle: fastText LID-176 (Facebook,
// CC BY-SA 3.0), in the GGUF of CrispASR's converter
// (cstr/fasttext-lid176-GGUF, F16, 66 MB), read here: VSS is 32-bit and
// CrispASR's own text LID (64-bit DLL) loads the model again for each line.
// The forward pass is the one of CrispASR's lid_fasttext.cpp (MIT): for each
// word, its row if it is in the vocabulary and the rows of its character
// n-grams (2 to 4, fastText's FNV-1a hash), then the row of </s>; the mean of
// these rows; then the hierarchical softmax of the 176 languages.
//
// Then the subtitles are sorted (TrSortLanguages):
//   - a subtitle decides alone when it has 10 letters or more (a Chinese,
//     Japanese or Korean character counts for 3) and fastText gives one of
//     the languages of the video at 60 % or more, or another language at
//     95 % or more;
//   - the others take the language of their neighbours that decide alone
//     (the 5 nearest on each side within 60 s, else up to 29 within 180 s,
//     the nearest weighing most);
//   - a subtitle written mostly in Arabic, Greek, Chinese or Korean letters
//     takes that language, when it is one of the languages of the video.
// The languages of the video: the one to keep and the others given, else
// the 14 languages of the model.
// Measured on 4,522 subtitles of 26 videos (13 in one language, 13 mixing
// two): 39 in the wrong language. The transcription itself writes a few
// sentences in the wrong language right after a change of language: so the
// subtitles next to each change to or from the language kept (1 on each
// side, or 2) are kept too, and listed to check.

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections;

const
  // the model, downloaded into <transcription folder>\models (TranscribeUnit)
  TR_LID_NAME = 'fasttext-lid176-f16.gguf';
  TR_LID_TITLE = 'fastText LID-176';
  TR_LID_URL = 'https://huggingface.co/cstr/fasttext-lid176-GGUF/resolve/main/' + TR_LID_NAME;
  TR_LID_SHA256 = '58e6a90a35cb60595c2fd8d612625767f947c34182de0ff0e9890fbf37b2b79f';
  TR_LID_SIZE = 65909248;
  // the ini (section TR_INI_SECTION): the last choices
  TR_INI_KEEP_ON = 'KeepOnlySomeLanguages'; // the option is on
  TR_INI_KEEP_LANG = 'KeepLanguages';        // the languages kept (fr,it)
  TR_INI_OTHER_LANGS = 'OtherLanguages';   // codes, ',' between
  TR_INI_KEEP_MARGIN = 'KeepMargin';       // 1 or 2

type
  TTrLidModel = class
  private
    FFile : TFileStream;
    FEmbStart : Int64;   // the rows of the words and n-grams (F16)
    FDim, FWordCount, FLabelCount, FMinN, FMaxN : Integer;
    FBucket : Cardinal;
    FLabels : TArray<string>;
    FWords : TDictionary<string, Integer>;
    FOut : TArray<Single>;  // the rows of the tree (FLabelCount x FDim)
    FPathStart, FPaths : TArray<Integer>;
    FCodes : TArray<ShortInt>;
    FRow : TArray<Word>;
    procedure AddRow(Row : Integer; var Sum : TArray<Single>; var Count : Integer);
  public
    // raises an exception (in plain words) when the file cannot be read
    constructor Create(const FileName : string);
    destructor Destroy; override;
    // the language of Text ('en', 'fr'...) and how sure (0..1); '' when
    // there is no text
    function Predict(const Text : string; out Conf : Single) : string;
  end;

  // what becomes of a subtitle
  TTrLangState = (tlsKept, tlsRemoved, tlsToCheck);

  TTrLangLine = record
    StartMs, StopMs : Integer;
    Text : string;
    Found : string;   // the language given by fastText
    Conf : Single;
    Lang : string;    // the language decided (neighbours and letters)
    State : TTrLangState;
  end;

  // The subtitles to check: kept next to the VO (<vo>.languages), so that
  // they can be checked later (Edit > Check the languages of the VO).
  TTrLangCheckState = (tlcToCheck, tlcKept, tlcRemoved);
  TTrLangItem = record
    StartMs, StopMs : Integer;
    Lang : string;  // the language decided
    State : TTrLangCheckState;
    Text : string;
  end;

// Sorts Lines (Text, StartMs, Found, Conf set; in time order): sets Lang and
// State. Keep: the languages kept (one or more); Others: the other
// languages of the video (when they are not known: all the languages the
// transcription knows); Margin: 1 or 2 subtitles kept on each side of a
// change between a language kept and one taken out (tlsToCheck when not
// kept). Only the RTL here: tested alone.
procedure TrSortLanguages(var Lines : TArray<TTrLangLine>; const Keep : TArray<string>;
  const Others : TArray<string>; Margin : Integer);

function TrLanguagesFile(const VOFile : string) : string;
function TrWriteLangItems(const FileName : string; const Items : TArray<TTrLangItem>;
  out ErrorText : string) : Boolean;
function TrReadLangItems(const FileName : string; out Items : TArray<TTrLangItem>) : Boolean;
function TrLangToCheck(const Items : TArray<TTrLangItem>) : Integer;

implementation

uses
  System.Math, System.Character;

{$Q-}{$R-}

//------------------------------------------------------------------------------
// The model

const
  GGUF_STRING = 8;
  GGUF_ARRAY = 9;
  GGML_F16 = 1;
  GGML_I8 = 24;
  GGML_I32 = 26;

function HalfToSingle(H : Word) : Single;
var S, E, M : Cardinal;
    Bits : Cardinal;
begin
  S := (H shr 15) and 1;
  E := (H shr 10) and $1F;
  M := H and $3FF;
  if E = 0 then
  begin
    if M = 0 then
      Bits := S shl 31
    else
    begin
      // subnormal: m * 2^-24
      Result := M * 5.9604644775390625E-8;
      if S = 1 then
        Result := -Result;
      Exit;
    end;
  end
  else if E = 31 then
    Bits := (S shl 31) or $7F800000 or (M shl 13)
  else
    Bits := (S shl 31) or ((E + 112) shl 23) or (M shl 13);
  Result := PSingle(@Bits)^;
end;

// fastText's FNV-1a: each byte as a signed char
function FastTextHash(const B : RawByteString) : Cardinal;
var i : Integer;
begin
  Result := 2166136261;
  for i := 1 to Length(B) do
  begin
    Result := Result xor Cardinal(Integer(ShortInt(Ord(B[i]))));
    Result := Result * 16777619;
  end;
end;

constructor TTrLidModel.Create(const FileName : string);
var Align : Cardinal;
    TensorCount, KVCount, i, j : Int64;
    Key, Loss : string;
    Name : string;
    Dims : TArray<Int64>;
    Typ : Cardinal;
    Offs : Int64;
    DataStart : Int64;
    EmbOff, OutOff, OffOff, PathOff, CodeOff : Int64;
    EmbType, OutType : Cardinal;
    NPaths : Integer;
    W : TArray<Word>;
    WordList : TArray<string>;

  function U32 : Cardinal;
  begin
    FFile.ReadBuffer(Result, 4);
  end;

  function U64 : Int64;
  begin
    FFile.ReadBuffer(Result, 8);
  end;

  function Str : string;
  var N : Int64;
      B : RawByteString;
  begin
    N := U64;
    if (N < 0) or (N > 1 shl 20) then
      raise Exception.Create('bad string');
    SetLength(B, N);
    if N > 0 then
      FFile.ReadBuffer(B[1], N);
    SetCodePage(B, CP_UTF8, False);
    Result := UTF8ToString(B);
  end;

  procedure Skip(T : Cardinal);
  var N, k : Int64;
      ET : Cardinal;
  begin
    case T of
      0, 1, 7 : FFile.Seek(1, soCurrent);
      2, 3 : FFile.Seek(2, soCurrent);
      4, 5, 6 : FFile.Seek(4, soCurrent);
      10, 11, 12 : FFile.Seek(8, soCurrent);
      GGUF_STRING : Str;
      GGUF_ARRAY :
        begin
          ET := U32;
          N := U64;
          for k := 1 to N do
            Skip(ET);
        end;
    else
      raise Exception.Create('bad value type');
    end;
  end;

  function StrArray(T : Cardinal) : TArray<string>;
  var N, k : Int64;
  begin
    if (T <> GGUF_ARRAY) or (U32 <> GGUF_STRING) then
      raise Exception.Create('bad array');
    N := U64;
    SetLength(Result, N);
    for k := 0 to N - 1 do
      Result[k] := Str;
  end;

  function Num(T : Cardinal) : Int64;
  var C : Cardinal;
  begin
    case T of
      4, 5 :
        begin
          C := U32;
          Result := C;
        end;
      10, 11 : Result := U64;
    else
      raise Exception.Create('bad number');
    end;
  end;

begin
  inherited Create;
  FWords := TDictionary<string, Integer>.Create;
  try
    FFile := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
    if U32 <> $46554747 then // 'GGUF'
      raise Exception.Create('not a GGUF file');
    U32; // version
    TensorCount := U64;
    KVCount := U64;
    Align := 32;
    Loss := '';
    for i := 1 to KVCount do
    begin
      Key := Str;
      Typ := U32;
      if Key = 'general.alignment' then
        Align := Num(Typ)
      else if Key = 'lid_fasttext.dim' then
        FDim := Num(Typ)
      else if Key = 'lid_fasttext.bucket' then
        FBucket := Num(Typ)
      else if Key = 'lid_fasttext.n_words' then
        FWordCount := Num(Typ)
      else if Key = 'lid_fasttext.n_labels' then
        FLabelCount := Num(Typ)
      else if Key = 'lid_fasttext.minn' then
        FMinN := Num(Typ)
      else if Key = 'lid_fasttext.maxn' then
        FMaxN := Num(Typ)
      else if Key = 'lid_fasttext.loss' then
      begin
        if Typ <> GGUF_STRING then
          raise Exception.Create('bad loss');
        Loss := Str;
      end
      else if Key = 'lid_fasttext.labels' then
        FLabels := StrArray(Typ)
      else if Key = 'lid_fasttext.words' then
        WordList := StrArray(Typ)
      else
        Skip(Typ);
    end;
    if (Loss <> 'hs') or (FDim <= 0) or (FDim > 1024) or (FBucket = 0) or (FMinN <= 0) or
      (FMaxN < FMinN) or (Length(FLabels) <> FLabelCount) or (Length(WordList) <> FWordCount) then
      raise Exception.Create('not the fastText LID-176 model');
    EmbOff := -1; OutOff := -1; OffOff := -1; PathOff := -1; CodeOff := -1;
    EmbType := 0; OutType := 0; NPaths := 0;
    for i := 1 to TensorCount do
    begin
      Name := Str;
      SetLength(Dims, U32);
      for j := 0 to High(Dims) do
        Dims[j] := U64;
      Typ := U32;
      Offs := U64;
      if Name = 'lid_fasttext.embedding.weight' then
      begin
        EmbOff := Offs;
        EmbType := Typ;
        if (Length(Dims) <> 2) or (Dims[0] <> FDim) or (Dims[1] <> Int64(FWordCount) + FBucket) then
          raise Exception.Create('bad embedding');
      end
      else if Name = 'lid_fasttext.output.weight' then
      begin
        OutOff := Offs;
        OutType := Typ;
        if (Length(Dims) <> 2) or (Dims[0] <> FDim) or (Dims[1] <> FLabelCount) then
          raise Exception.Create('bad output');
      end
      else if Name = 'lid_fasttext.hs_path_offsets' then
      begin
        OffOff := Offs;
        if (Typ <> GGML_I32) or (Dims[0] <> FLabelCount + 1) then
          raise Exception.Create('bad tree');
      end
      else if Name = 'lid_fasttext.hs_paths' then
      begin
        PathOff := Offs;
        NPaths := Dims[0];
        if Typ <> GGML_I32 then
          raise Exception.Create('bad tree');
      end
      else if Name = 'lid_fasttext.hs_codes' then
      begin
        CodeOff := Offs;
        if (Typ <> GGML_I8) or (Dims[0] <> NPaths) then
          raise Exception.Create('bad tree');
      end;
    end;
    if (EmbOff < 0) or (OutOff < 0) or (OffOff < 0) or (PathOff < 0) or (CodeOff < 0) or
      (EmbType <> GGML_F16) or (OutType <> GGML_F16) then
      raise Exception.Create('not the fastText LID-176 model');
    DataStart := (FFile.Position + Align - 1) div Align * Align;
    FEmbStart := DataStart + EmbOff;
    if FEmbStart + (Int64(FWordCount) + FBucket) * FDim * 2 > FFile.Size then
      raise Exception.Create('the file is incomplete');
    // the tree and its rows, in memory
    SetLength(W, FLabelCount * FDim);
    FFile.Position := DataStart + OutOff;
    FFile.ReadBuffer(W[0], Length(W) * 2);
    SetLength(FOut, Length(W));
    for i := 0 to High(W) do
      FOut[i] := HalfToSingle(W[i]);
    SetLength(FPathStart, FLabelCount + 1);
    FFile.Position := DataStart + OffOff;
    FFile.ReadBuffer(FPathStart[0], Length(FPathStart) * 4);
    SetLength(FPaths, NPaths);
    SetLength(FCodes, NPaths);
    if NPaths > 0 then
    begin
      FFile.Position := DataStart + PathOff;
      FFile.ReadBuffer(FPaths[0], NPaths * 4);
      FFile.Position := DataStart + CodeOff;
      FFile.ReadBuffer(FCodes[0], NPaths);
    end;
    for i := 0 to FLabelCount do
      if (FPathStart[i] < 0) or (FPathStart[i] > NPaths) or ((i > 0) and (FPathStart[i] < FPathStart[i - 1])) then
        raise Exception.Create('bad tree');
    for i := 0 to NPaths - 1 do
      if (FPaths[i] < 0) or (FPaths[i] >= FLabelCount) then
        raise Exception.Create('bad tree');
    for i := 0 to High(WordList) do
      FWords.AddOrSetValue(WordList[i], i);
    SetLength(FRow, FDim);
  except
    on E : Exception do
    begin
      FreeAndNil(FFile);
      FreeAndNil(FWords);
      raise Exception.Create('The language finder (' + ExtractFileName(FileName) + ') could not be read (' +
        E.Message + '). Download it again.');
    end;
  end;
end;

destructor TTrLidModel.Destroy;
begin
  FFile.Free;
  FWords.Free;
  inherited;
end;

procedure TTrLidModel.AddRow(Row : Integer; var Sum : TArray<Single>; var Count : Integer);
var k : Integer;
begin
  FFile.Position := FEmbStart + Int64(Row) * FDim * 2;
  FFile.ReadBuffer(FRow[0], FDim * 2);
  for k := 0 to FDim - 1 do
    Sum[k] := Sum[k] + HalfToSingle(FRow[k]);
  Inc(Count);
end;

function TTrLidModel.Predict(const Text : string; out Conf : Single) : string;
var Tokens : TArray<string>;
    Tok, S : string;
    B, G : RawByteString;
    Sum : TArray<Single>;
    Count, i, j, n, L, Id, k, p, Best : Integer;
    Node : TArray<Single>;
    Done : TArray<Boolean>;
    Logit : TArray<Double>;
    Acc, Mx, Total, X, V : Double;
begin
  Result := '';
  Conf := 0;
  S := Text;
  for i := 1 to Length(S) do
    if CharInSet(S[i], [#9, #10, #11, #12, #13, #0]) then
      S[i] := ' ';
  Tokens := S.Split([' '], TStringSplitOptions.ExcludeEmpty);
  if Length(Tokens) = 0 then
    Exit;
  SetLength(Sum, FDim);
  Count := 0;
  for Tok in Tokens do
  begin
    if FWords.TryGetValue(Tok, Id) then
      AddRow(Id, Sum, Count);
    // the character n-grams of <word>, over UTF-8 characters
    B := UTF8Encode('<' + Tok + '>');
    L := Length(B);
    for i := 1 to L do
    begin
      if (Ord(B[i]) and $C0) = $80 then
        Continue;
      G := '';
      j := i;
      n := 1;
      while (j <= L) and (n <= FMaxN) do
      begin
        G := G + B[j];
        Inc(j);
        while (j <= L) and ((Ord(B[j]) and $C0) = $80) do
        begin
          G := G + B[j];
          Inc(j);
        end;
        // not "<" or ">" alone
        if (n >= FMinN) and not ((n = 1) and ((i = 1) or (j > L))) then
          AddRow(FWordCount + Integer(FastTextHash(G) mod FBucket), Sum, Count);
        Inc(n);
      end;
    end;
  end;
  AddRow(0, Sum, Count); // </s>
  for k := 0 to FDim - 1 do
    Sum[k] := Sum[k] / Count;
  // the hierarchical softmax: each node of the tree once
  SetLength(Node, FLabelCount);
  SetLength(Done, FLabelCount);
  SetLength(Logit, FLabelCount);
  for i := 0 to FLabelCount - 1 do
  begin
    V := 0;
    for p := FPathStart[i] to FPathStart[i + 1] - 1 do
    begin
      j := FPaths[p];
      if not Done[j] then
      begin
        Acc := 0;
        for k := 0 to FDim - 1 do
          Acc := Acc + FOut[j * FDim + k] * Sum[k];
        Node[j] := Acc;
        Done[j] := True;
      end;
      X := (2 * FCodes[p] - 1) * Node[j];
      // log(sigmoid(x)), stable
      if X >= 0 then
        V := V - Ln(1 + Exp(-X))
      else
        V := V + X - Ln(1 + Exp(X));
    end;
    Logit[i] := V;
  end;
  Mx := Logit[0];
  Best := 0;
  for i := 1 to FLabelCount - 1 do
    if Logit[i] > Mx then
    begin
      Mx := Logit[i];
      Best := i;
    end;
  Total := 0;
  for i := 0 to FLabelCount - 1 do
    Total := Total + Exp(Logit[i] - Mx);
  Conf := 1 / Total;
  Result := FLabels[Best];
end;

//------------------------------------------------------------------------------
// Sorting

function NormLang(const L : string) : string;
var p : Integer;
begin
  if L = 'iw' then
    Exit('he');
  Result := L;
  p := Pos('-', Result);
  if p > 0 then
    Result := Copy(Result, 1, p - 1);
end;

function IsCjk(C : Char) : Boolean;
begin
  Result := ((C >= #$3040) and (C <= #$30FF)) or ((C >= #$3400) and (C <= #$9FFF)) or
    ((C >= #$AC00) and (C <= #$D7AF));
end;

// the letters and digits, a Chinese, Japanese or Korean character for 3
function TextSize(const S : string) : Integer;
var C : Char;
begin
  Result := 0;
  for C in S do
  begin
    if C.IsLetterOrDigit or (C = '_') then
      Inc(Result);
    if IsCjk(C) then
      Inc(Result, 2);
  end;
end;

// Arabic, Greek, Chinese or Korean: the language whose letters are more than
// half of the letters ('' = none)
function ScriptLang(const S : string; const Allowed : TArray<string>) : string;
const
  LANGS : array[0..3] of string = ('ar', 'el', 'zh', 'ko');
var C : Char;
    Count : array[0..3] of Integer;
    Letters, k : Integer;

  function IsIn(const L : string) : Boolean;
  var A : string;
  begin
    Result := False;
    for A in Allowed do
      if A = L then
        Exit(True);
  end;

begin
  Result := '';
  FillChar(Count, SizeOf(Count), 0);
  Letters := 0;
  for C in S do
  begin
    if C.IsLetterOrDigit or (C = '_') then
      Inc(Letters);
    if (C >= #$0600) and (C <= #$06FF) then Inc(Count[0])
    else if (C >= #$0370) and (C <= #$03FF) then Inc(Count[1])
    else if (C >= #$4E00) and (C <= #$9FFF) then Inc(Count[2])
    else if (C >= #$AC00) and (C <= #$D7AF) then Inc(Count[3]);
  end;
  for k := 0 to 3 do
    if (Count[k] * 2 > Letters) and IsIn(LANGS[k]) then
      Result := LANGS[k];
end;

procedure TrSortLanguages(var Lines : TArray<TTrLangLine>; const Keep : TArray<string>;
  const Others : TArray<string>; Margin : Integer);
var Allowed : TArray<string>;
    Kept : TArray<Boolean>;
    Lab : TArray<string>;
    Sure : TArray<Boolean>;
    VLang : TArray<string>;
    VWeight : TArray<Double>;
    Edge : TArray<Boolean>;
    i, j, d, k, n, Best : Integer;
    S : string;

  function InList(const L : string; const List : TArray<string>) : Boolean;
  var A : string;
  begin
    Result := False;
    for A in List do
      if A = L then
        Exit(True);
  end;

  function InAllowed(const L : string) : Boolean;
  begin
    Result := InList(L, Allowed);
  end;

  procedure Vote(const L : string; W : Double);
  var q : Integer;
  begin
    for q := 0 to High(VLang) do
      if VLang[q] = L then
      begin
        VWeight[q] := VWeight[q] + W;
        Exit;
      end;
    VLang := VLang + [L];
    VWeight := VWeight + [W];
  end;

begin
  n := Length(Lines);
  // the languages of the video
  Allowed := nil;
  for S in Keep do
    if (S <> '') and not InAllowed(S) then
      Allowed := Allowed + [S];
  for S in Others do
    if (S <> '') and not InAllowed(S) then
      Allowed := Allowed + [S];
  SetLength(Lab, n);
  SetLength(Sure, n);
  for i := 0 to n - 1 do
  begin
    Lab[i] := NormLang(Lines[i].Found);
    Sure[i] := (TextSize(Lines[i].Text) >= 10) and (((Lines[i].Conf >= 0.6) and InAllowed(Lab[i])) or
      ((Lines[i].Conf >= 0.95) and not InAllowed(Lab[i])));
  end;
  for i := 0 to n - 1 do
  begin
    if Sure[i] then
      Lines[i].Lang := Lab[i]
    else
    begin
      VLang := nil;
      VWeight := nil;
      for d := 1 to 29 do
      begin
        for k := 0 to 1 do
        begin
          j := IfThen(k = 0, i - d, i + d);
          if (j >= 0) and (j < n) and Sure[j] and
            (Abs(Lines[j].StartMs - Lines[i].StartMs) < IfThen(d < 6, 60000, 180000)) then
            Vote(Lab[j], 1 / d);
        end;
        if (d = 5) and (Length(VLang) > 0) then
          Break;
      end;
      if Length(VLang) = 0 then
        Lines[i].Lang := Lab[i]
      else
      begin
        Best := 0;
        for k := 1 to High(VLang) do
          if VWeight[k] > VWeight[Best] then
            Best := k;
        Lines[i].Lang := VLang[Best];
      end;
    end;
    S := ScriptLang(Lines[i].Text, Allowed);
    if S <> '' then
      Lines[i].Lang := S;
  end;
  // kept: the languages kept, and Margin subtitles on each side of a change
  // between a language kept and one taken out
  SetLength(Kept, n);
  for i := 0 to n - 1 do
    Kept[i] := InList(Lines[i].Lang, Keep);
  SetLength(Edge, n);
  for i := 1 to n - 1 do
    if Kept[i] <> Kept[i - 1] then
      for j := Max(0, i - Margin) to Min(n, i + Margin) - 1 do
        Edge[j] := True;
  for i := 0 to n - 1 do
    if Kept[i] then
      Lines[i].State := tlsKept
    else if Edge[i] then
      Lines[i].State := tlsToCheck
    else
      Lines[i].State := tlsRemoved;
end;

//------------------------------------------------------------------------------
// The subtitles to check

const
  LANG_HEADER = 'VSS languages 1';

function TrLanguagesFile(const VOFile : string) : string;
begin
  Result := ChangeFileExt(VOFile, '.languages');
end;

function OneLine(const S : string) : string;
begin
  Result := StringReplace(StringReplace(S, #13#10, '|', [rfReplaceAll]), #10, '|', [rfReplaceAll]);
  Result := StringReplace(Result, #9, ' ', [rfReplaceAll]);
end;

function TrWriteLangItems(const FileName : string; const Items : TArray<TTrLangItem>;
  out ErrorText : string) : Boolean;
var L : TStringList;
    It : TTrLangItem;
begin
  Result := False;
  ErrorText := '';
  L := TStringList.Create;
  try
    L.Add(LANG_HEADER);
    for It in Items do
      L.Add(Format('%d'#9'%d'#9'%s'#9'%d'#9'%s', [It.StartMs, It.StopMs, It.Lang, Ord(It.State), OneLine(It.Text)]));
    try
      L.SaveToFile(FileName, TEncoding.UTF8);
      Result := True;
    except
      on E : Exception do
        ErrorText := 'Could not write ' + FileName + ': ' + E.Message;
    end;
  finally
    L.Free;
  end;
end;

function TrReadLangItems(const FileName : string; out Items : TArray<TTrLangItem>) : Boolean;
var L : TStringList;
    P : TArray<string>;
    It : TTrLangItem;
    i, St : Integer;
begin
  Result := False;
  Items := nil;
  if not FileExists(FileName) then
    Exit;
  L := TStringList.Create;
  try
    try
      L.LoadFromFile(FileName, TEncoding.UTF8);
    except
      Exit;
    end;
    if (L.Count = 0) or (L[0] <> LANG_HEADER) then
      Exit;
    for i := 1 to L.Count - 1 do
    begin
      P := L[i].Split([#9]);
      if Length(P) < 5 then
        Continue;
      It := Default(TTrLangItem);
      if not TryStrToInt(P[0], It.StartMs) or not TryStrToInt(P[1], It.StopMs) or
        not TryStrToInt(P[3], St) or (St < 0) or (St > Ord(High(TTrLangCheckState))) then
        Continue;
      It.Lang := P[2];
      It.State := TTrLangCheckState(St);
      It.Text := StringReplace(P[4], '|', #13#10, [rfReplaceAll]);
      Items := Items + [It];
    end;
    Result := True;
  finally
    L.Free;
  end;
end;

function TrLangToCheck(const Items : TArray<TTrLangItem>) : Integer;
var It : TTrLangItem;
begin
  Result := 0;
  for It in Items do
    if It.State = tlcToCheck then
      Inc(Result);
end;

end.
