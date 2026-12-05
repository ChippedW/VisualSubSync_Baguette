// -----------------------------------------------------------------------------
//  VisualSubSync fork, 2026
//
//  Clean the SDH of the VO: removes what is written
//  for the deaf and hard of hearing before translating:
//    - sound descriptions in brackets, even over several lines;
//    - speaker names: [John] ..., JOHN: ..., a name alone on its line;
//    - descriptions in parentheses, upper or lower case: (SIGHS), (laughs);
//    - song lyrics (lines with a music note), unless KeepSongs;
//    - BBC style (detected): sound effects in capitals without brackets;
//    - lines and subtitles left empty, empty tags, orphan dashes;
//    - a second turn that starts in the middle of a line is cleaned as a
//      line of its own.
//  Keeps italics, spoken text and the timings of the kept subtitles.
//  "Dash = new speaker" (Amazon / Netflix, detected) becomes the dialogue
//  convention ("- a / - b", no dash for one person), and "dash on the second
//  person only" (BBC) gets its first dash.
//
//  This program is free software; you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation; either version 2 of the License, or
//  (at your option) any later version.
// -----------------------------------------------------------------------------
unit SdhCleanUnit;

interface

type
  TSdhCue = record
    Start, Stop : Integer;
    Lines : TArray<string>;
  end;

  TSdhReport = record
    Total, Kept, Removed, Changed : Integer;
    CapsSound, SpeakerChangeDashes : Boolean;
    SecondSpeakerDashes : Integer;
  end;

function CleanSdhCues(const Input : TArray<TSdhCue>; KeepSongs : Boolean;
  out Report : TSdhReport) : TArray<TSdhCue>;
function CleanSdhText(const Lines : TArray<string>; KeepSongs, CapsSound : Boolean) : TArray<string>;

implementation

uses SysUtils, StrUtils, System.RegularExpressions;

const
  // Upper case letters A-Z and accented capitals, lower case likewise
  // (PCRE escapes keep this file ASCII).
  UP = 'A-Z\x{00C0}-\x{00D6}\x{00D8}-\x{00DE}';
  UP_ALL = 'A-Z\x{00C0}-\x{00DD}';
  LOW_ALL = 'a-z\x{00E0}-\x{00FF}';
  QUOTES = '\x22\x{201C}\x{201D}';
  MUSIC1 = #$266A;
  MUSIC2 = #$266B;
  DASH_RE = '^(\{[^}]*\})?(<i>)?\s*-\s*';

// re.sub with \1..\9 in the template (a group that did not take part is
// empty, as in Python). MaxCount = 0: all.
function RxSub(const S, Pattern, Template : string; Opt : TRegExOptions = [];
  MaxCount : Integer = 0) : string;
var R : TRegEx;
    M : TMatch;
    P, N, i, G : Integer;
    Rep : string;
begin
  R := TRegEx.Create(Pattern, Opt);
  Result := '';
  P := 1;
  N := 0;
  M := R.Match(S);
  while M.Success do
  begin
    Rep := '';
    i := 1;
    while i <= Length(Template) do
    begin
      if (Template[i] = '\') and (i < Length(Template)) and CharInSet(Template[i+1], ['0'..'9']) then
      begin
        G := Ord(Template[i+1]) - Ord('0');
        if (G < M.Groups.Count) and M.Groups[G].Success then
          Rep := Rep + M.Groups[G].Value;
        Inc(i, 2);
      end
      else
      begin
        Rep := Rep + Template[i];
        Inc(i);
      end;
    end;
    Result := Result + Copy(S, P, M.Index - P) + Rep;
    P := M.Index + M.Length;
    Inc(N);
    if (MaxCount > 0) and (N >= MaxCount) then
      Break;
    M := M.NextMatch;
  end;
  Result := Result + Copy(S, P, MaxInt);
end;

function Rx(const S, Pattern : string; Opt : TRegExOptions = []) : Boolean;
begin
  Result := TRegEx.IsMatch(S, Pattern, Opt);
end;

function StripTags(const S : string) : string;
begin
  Result := RxSub(S, '<[^>]+>|\{[^}]*\}', '');
end;

// Python's str.strip(Chars)
function StripChars(const S, Chars : string) : string;
var a, b : Integer;
begin
  a := 1;
  b := Length(S);
  while (a <= b) and (Pos(S[a], Chars) > 0) do Inc(a);
  while (b >= a) and (Pos(S[b], Chars) > 0) do Dec(b);
  Result := Copy(S, a, b - a + 1);
end;

function JoinLines(const L : TArray<string>; const Sep : string) : string;
var i : Integer;
begin
  Result := '';
  for i := 0 to High(L) do
  begin
    if i > 0 then
      Result := Result + Sep;
    Result := Result + L[i];
  end;
end;

function SplitLines(const S : string) : TArray<string>;
begin
  if S = '' then
    Result := nil
  else
    Result := S.Split([#10]);
end;

procedure AddLine(var L : TArray<string>; const S : string);
begin
  SetLength(L, Length(L) + 1);
  L[High(L)] := S;
end;

// Line without lower case, at least two capitals, not a very short word
// alone ("OK.", "TV").
function CapsOnly(const X : string) : Boolean;
var S : string;
begin
  S := StripChars(Trim(StripTags(X)), ' -');
  Result := Rx(S, '^(?=.*[' + UP_ALL + '].*[' + UP_ALL + '])[^' + LOW_ALL + ']*$') and
    not Rx(S, '^[A-Z]{1,3}[.!?,]*$');
end;

// A music described between music notes, not a song: "<note> tense music
// <note>", "<note> "Title" by X playing <note>".
function IsMusicDescription(const X : string) : Boolean;
begin
  Result := Rx(StripTags(X), '^\s*-?\s*[' + MUSIC1 + MUSIC2 + ']+\s*[' + LOW_ALL + QUOTES + '][^' + MUSIC1 + MUSIC2 +
    ']*\b(music|song|playing|plays|continues|fades|humming|hums|whistling|vocalizing|instrumental)\b[^' +
    MUSIC1 + MUSIC2 + UP_ALL + ']*[' + MUSIC1 + MUSIC2 + ']*\s*$');
end;

function CleanSdhText(const Lines : TArray<string>; KeepSongs, CapsSound : Boolean) : TArray<string>;
var T, X, Joined, PosTag : string;
    L, TL, OutL : TArray<string>;
    i, DashesBefore, Opens, Closes, DashCount : Integer;
    NoSpaceDash : Boolean;
begin
  // 0. a second turn that starts in the middle of a line
  // ("should this moment arise. - (MUSIC PLAYING)", "Is it-- - (BEEPING)")
  // goes on its own line, so the steps below see it as a line of its own.
  // Only after the end of a sentence, a description or "--", and before
  // a capital, a bracket or a music note: "I was - you know - there" stays.
  T := RxSub(JoinLines(Lines, #10), '([.?!\x{2026}' + QUOTES + '\])' + MUSIC1 + MUSIC2 +
    ']|--)[ \t]+-[ \t]+(?=[\[(' + MUSIC1 + MUSIC2 + '<' + UP + '])', '\1' + #10 + '- ');
  TL := SplitLines(T);
  DashesBefore := 0;
  for i := 0 to High(TL) do
    if Rx(TL[i], '^(\{[^}]*\})?(<i>)?\s*-') then
      Inc(DashesBefore);
  // the dash style of the subtitle ("-text" or "- text") and its position
  // ({\an8}: at the top), kept when the line that had them is removed
  NoSpaceDash := Rx(T, '(^|\n)(\{[^}]*\})?(<i>)?-[^\s-]') and not Rx(T, '(^|\n)(\{[^}]*\})?(<i>)?-\s');
  PosTag := '';
  if Rx(T, '\{\\an\d\}') then
    PosTag := TRegEx.Match(T, '\{\\an\d\}').Value;

  // 1. brackets (also over several lines), and a bracket never closed
  T := RxSub(T, '\[[^\]]*\]', '');
  T := RxSub(T, '\[[^\]\n]*$', '', [roMultiLine]);
  // 2. descriptions in parentheses: (SIGHS) (laughs) (in Spanish)
  // (a song title in quotes too: ("BLUE JEANS" BY X PLAYING))
  T := RxSub(T, '\((?:[' + QUOTES + ']?[A-Z][A-Z0-9 ,.''\x{2019}' + QUOTES + '\n-]*|[a-z][a-z ,''-]{0,40})\)', '');
  T := RxSub(T, '\([' + QUOTES + ']?[A-Z][A-Z0-9 ,.''\x{2019}' + QUOTES + '-]*$', '', [roMultiLine]);
  // 3. speaker names in capitals followed by ":"
  T := RxSub(T, '(^|\n|<i>|- ?)\s*[' + UP + '][' + UP + '0-9 .''&' + QUOTES + '-]{1,40}(?:\s*\([^)]*\))?:\s+', '\1');
  // 3b. a name alone on its line above the text ("SERENA (OVER CELL PHONE)")
  TL := SplitLines(T);
  if Length(TL) > 1 then
  begin
    L := nil;
    for i := 0 to High(TL) do
      if not ((i < High(TL)) and Rx(TL[i], '^\s*(<i>)?\s*[' + UP + '][' + UP + ' .''&' + QUOTES +
        '-]{1,40}\s*(\([^)]*\))?\s*(</i>)?\s*$')) then
        AddLine(L, TL[i]);
    TL := L;
  end;
  // 3c. BBC style: sound effects and labels in capitals without brackets
  if CapsSound then
  begin
    L := nil;
    for i := 0 to High(TL) do
      if not CapsOnly(TL[i]) then
        AddLine(L, TL[i]);
    TL := L;
  end;
  // 4. songs and jingles. Songs kept: a music described between music notes
  // (in lower case: "tense music", or a title: '"Title" by X playing') is
  // not a song.
  // (on one line, or a whole subtitle: "<note> "Title" / by X playing <note>")
  if IsMusicDescription(JoinLines(TL, ' ')) then
    TL := nil;
  L := nil;
  for i := 0 to High(TL) do
    if not IsMusicDescription(TL[i]) then
      AddLine(L, TL[i]);
  TL := L;
  if not KeepSongs then
  begin
    L := nil;
    for i := 0 to High(TL) do
      if (Pos(MUSIC1, TL[i]) = 0) and (Pos(MUSIC2, TL[i]) = 0) then
        AddLine(L, TL[i]);
    TL := L;
  end;
  OutL := nil;
  for i := 0 to High(TL) do
  begin
    X := RxSub(TL[i], '<(i|b|u)>\s*</\1>', '');
    X := Trim(RxSub(X, '\s{2,}', ' '));
    X := RxSub(X, '(<i>|<b>|\{[^}]*\})\s+', '\1');
    X := RxSub(X, '(<i>|\{[^}]*\})-\s*', '\1- ');
    // (music notes alone are not a song: what a removed description leaves)
    if StripChars(Trim(StripTags(X)), ' -' + MUSIC1 + MUSIC2) <> '' then
      AddLine(OutL, X);
  end;
  // 5. italics cut by a removed line
  Joined := JoinLines(OutL, #10);
  Opens := TRegEx.Matches(Joined, '<i>').Count;
  Closes := TRegEx.Matches(Joined, '</i>').Count;
  if Closes > Opens then
    Joined := '<i>' + Joined
  else if Opens > Closes then
    Joined := Joined + '</i>';
  OutL := SplitLines(Joined);
  // 6. one person left: no dialogue dash (only when a line with a dash was
  // removed; otherwise it is the "no dash on the first line" convention)
  DashCount := 0;
  for i := 0 to High(OutL) do
    if Rx(OutL[i], '^(\{[^}]*\})?(<i>)?-') then
      Inc(DashCount);
  if (DashCount = 1) and (DashesBefore >= 2) and (Length(OutL) <= 2) then
    for i := 0 to High(OutL) do
      OutL[i] := RxSub(OutL[i], '^(\{[^}]*\})?(<i>)?-\s*', '\1\2');
  if NoSpaceDash then
    for i := 0 to High(OutL) do
      OutL[i] := RxSub(OutL[i], '^(\{[^}]*\})?(<i>)?-\s+', '\1\2-');
  if (PosTag <> '') and (Length(OutL) > 0) and (Pos(PosTag, JoinLines(OutL, #10)) = 0) then
    OutL[0] := PosTag + OutL[0];
  Result := OutL;
end;

// Dashes mark a new speaker rather than a dialogue: many subtitles have a
// dash on their first (or only) line only.
function ChangeMarkerConvention(const Cues : TArray<TSdhCue>) : Boolean;
var i, j, Dashed, Marker : Integer;
    Has, Rest : Boolean;
begin
  Dashed := 0;
  Marker := 0;
  for i := 0 to High(Cues) do
  begin
    Has := False;
    for j := 0 to High(Cues[i].Lines) do
      if Rx(Cues[i].Lines[j], DASH_RE) then
        Has := True;
    if not Has then
      Continue;
    Inc(Dashed);
    Rest := False;
    for j := 1 to High(Cues[i].Lines) do
      if Rx(Cues[i].Lines[j], DASH_RE) then
        Rest := True;
    if Rx(Cues[i].Lines[0], DASH_RE) and not Rest then
      Inc(Marker);
  end;
  Result := (Dashed >= 20) and (Marker >= 0.3 * Dashed);
end;

// Dash = start of a turn -> one person: no dash; several: "- " in front of
// each turn, the first line included (it goes on from the previous one).
function ToDialogueConvention(const T : TArray<string>) : TArray<string>;
var k, Count : Integer;
    IsStart : TArray<Boolean>;
begin
  Result := Copy(T);
  SetLength(IsStart, Length(T));
  Count := 0;
  for k := 0 to High(T) do
  begin
    IsStart[k] := (k = 0) or Rx(T[k], DASH_RE);
    if Rx(T[k], DASH_RE) then
      Inc(Count);
  end;
  if Count = 0 then
    Exit;
  Count := 0;
  for k := 0 to High(T) do
    if IsStart[k] then
      Inc(Count);
  if Count = 1 then
  begin
    Result[0] := RxSub(T[0], DASH_RE, '\1\2');
    Exit;
  end;
  for k := 0 to High(T) do
    if IsStart[k] then
    begin
      if Rx(T[k], DASH_RE) then
        Result[k] := RxSub(T[k], DASH_RE, '\1\2- ')
      else
        Result[k] := RxSub(T[k], '^(\{[^}]*\})?(<i>)?', '\1\2- ', [], 1);
    end;
end;

function CleanSdhCues(const Input : TArray<TSdhCue>; KeepSongs : Boolean;
  out Report : TSdhReport) : TArray<TSdhCue>;
var i, j, Caps : Integer;
    Cue : TSdhCue;
    NewLines : TArray<string>;
    Found : Boolean;
    L : string;
begin
  FillChar(Report, SizeOf(Report), 0);
  Report.Total := Length(Input);
  // BBC style when at least 3% of the subtitles have a sound effect line in
  // capitals without brackets, parentheses or a colon ("INSECTS CHIRP").
  Caps := 0;
  for i := 0 to High(Input) do
  begin
    Found := False;
    for j := 0 to High(Input[i].Lines) do
    begin
      L := Input[i].Lines[j];
      if CapsOnly(L) and (Length(Trim(L).Split([' '], TStringSplitOptions.ExcludeEmpty)) >= 2) and
        not Rx(L, '[\[\]():' + MUSIC1 + ']') then
        Found := True;
    end;
    if Found then
      Inc(Caps);
  end;
  Report.CapsSound := (Length(Input) > 0) and (Caps >= 0.03 * Length(Input));

  Result := nil;
  for i := 0 to High(Input) do
  begin
    NewLines := CleanSdhText(Input[i].Lines, KeepSongs, Report.CapsSound);
    if Length(NewLines) = 0 then
    begin
      Inc(Report.Removed);
      Continue;
    end;
    if JoinLines(NewLines, #10) <> JoinLines(Input[i].Lines, #10) then
      Inc(Report.Changed);
    Cue.Start := Input[i].Start;
    Cue.Stop := Input[i].Stop;
    Cue.Lines := NewLines;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Cue;
  end;

  if ChangeMarkerConvention(Result) then
  begin
    Report.SpeakerChangeDashes := True;
    for i := 0 to High(Result) do
      Result[i].Lines := ToDialogueConvention(Result[i].Lines);
  end
  else
  begin
    // "Dash on the second person only" (BBC): the first line, a finished
    // sentence, is the other person -> dash added.
    for i := 0 to High(Result) do
      if (Length(Result[i].Lines) = 2) and Rx(Result[i].Lines[1], DASH_RE) and
        not Rx(Result[i].Lines[0], DASH_RE) and
        Rx(Result[i].Lines[0], '[.?!\x{2026}"]\s*(</i>)?\s*$') then
      begin
        Result[i].Lines[0] := RxSub(Result[i].Lines[0], '^(\{[^}]*\})?(<i>)?', '\1\2- ', [], 1);
        Result[i].Lines[1] := RxSub(Result[i].Lines[1], DASH_RE, '\1\2- ');
        Inc(Report.SecondSpeakerDashes);
      end;
  end;
  Report.Kept := Length(Result);
end;

end.
