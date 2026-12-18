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

// Fork: scene change detection to the frame, built in (no Python).
// ffmpeg (VSS's own) decodes every frame in 128x72 RGB, and each pair of frames is compared with
//   - HSV histograms + luminance difference + edge change ratio,
//   - the structure (high-pass detail correlation, light-insensitive).
// A cut is a clear peak against the neighbouring frames, or a structure
// break on one frame only, or the whole picture changing at once on a calm
// background. Flashes and light changes are rejected (same structure, or
// the picture before comes back 1 to 3 frames later).
// The image operations follow OpenCV's (cvtColor RGB2HSV / RGB2GRAY,
// calcHist, GaussianBlur, Canny, dilate, resize INTER_AREA), so the
// results match an OpenCV implementation of the same calculation.

unit SceneCutUnit;

// Checked with range and overflow checks on; off here for speed.
{$R-}{$Q-}{$O+}

interface

uses
  Windows, SysUtils, Classes;

type
  TSceneCut = record
    Frame : Integer;
    TimeMs : Integer;
    Score : Double;
    Sure : Boolean;
  end;
  TSceneCutArray = array of TSceneCut;

  // Called every few frames with the video time reached, in seconds from
  // StartMs. Returns False to cancel.
  TSceneCutProgress = reference to function(Seconds : Double) : Boolean;

// Detects the cuts of VideoFile with ffmpeg. LengthMs <= 0: the whole video
// (StartMs ignored); else only StartMs .. StartMs + LengthMs (cut times are
// still video times). FrameRate is only used for the progress and when
// ffmpeg gives no timestamp (0 = 24).
function DetectSceneCuts(const FFmpegExe, VideoFile : string;
  StartMs, LengthMs : Integer; FrameRate : Double; Progress : TSceneCutProgress;
  out Cuts : TSceneCutArray; out ErrorText : string; out Cancelled : Boolean) : Boolean;

// The same with a progress window and a Cancel button.
function DetectSceneCutsWithProgress(ParentWnd : HWND; const FFmpegExe, VideoFile : string;
  StartMs, LengthMs, DurationMs : Integer; FrameRate : Double; const Title : string;
  out Cuts : TSceneCutArray; out ErrorText : string; out Cancelled : Boolean) : Boolean;

// VSS's .scenechange format.
function WriteSceneChangeFile(const FileName : string; const Cuts : TSceneCutArray) : Boolean;

implementation

uses
  Math, Forms, Controls, StdCtrls, ComCtrls, NetVideoUnit, MiscToolsUnit;

const
  W = 128;
  H = 72;
  NPIX = W * H;
  FRAME_BYTES = NPIX * 3;
  // detection defaults
  RATIO = 3.0;
  MIN_SCORE = 0.20;
  FLASH_FRAMES = 3;
  MIN_GAP = 2;
  WINDOW = 2;
  RING = FLASH_FRAMES + 2;

type
  TFeat = record
    Hist : array[0..2, 0..15] of Double;
    Gray : array[0..NPIX - 1] of Single;
    Blur : array[0..NPIX - 1] of Single;
    Edges, EdgesD : array[0..NPIX - 1] of Boolean;
    EdgeCount : Integer;
    Blocks : array[0..31, 0..2] of Single;
  end;
  PFeat = ^TFeat;

  TSCProgressForm = class(TForm)
  public
    Bar : TProgressBar;
    Lbl : TLabel;
    Btn : TButton;
    CancelRequested : Boolean;
    procedure CancelClick(Sender : TObject);
    procedure DoCloseQuery(Sender : TObject; var CanClose : Boolean);
  end;

var
  TablesReady : Boolean = False;
  SDiv, HDiv, HBin : array[0..255] of Integer;
  G5 : array[-2..2] of Double;
  G49 : array[-24..24] of Double;
  // work buffers (main thread only)
  B8, Bl8 : array[0..NPIX - 1] of Integer;
  DX, DY, Mag : array[0..NPIX - 1] of Integer;
  CMap : array[0..NPIX - 1] of Byte;
  Stack : array[0..NPIX - 1] of Integer;
  TmpI : array[0..NPIX - 1] of Integer;
  TmpD : array[0..NPIX - 1] of Double;
  B5 : array[0..NPIX - 1] of Double;
  VsyncArgs : string = '';
  XR : array[-24..W + 23] of Integer;
  YR : array[-24..H + 23] of Integer;
  XC : array[-1..W] of Integer;
  YC : array[-1..H] of Integer;

function FloorShr12(x : Integer) : Integer; inline;
begin
  if x >= 0 then
    Result := x shr 12
  else
    Result := -((-x + 4095) shr 12);
end;

function R101(i, n : Integer) : Integer; inline;
begin
  if i < 0 then
    i := -i;
  if i >= n then
    i := 2 * n - 2 - i;
  Result := i;
end;

function Clampi(i, n : Integer) : Integer; inline;
begin
  if i < 0 then
    Result := 0
  else if i >= n then
    Result := n - 1
  else
    Result := i;
end;

procedure InitTables;
var i : Integer;
    a, s : Double;
begin
  if TablesReady then
    Exit;
  SDiv[0] := 0;
  HDiv[0] := 0;
  for i := 1 to 255 do
  begin
    // OpenCV: saturate_cast<int>((255 << 12) / (1. * i)), round half even
    SDiv[i] := Round((255 shl 12) / (1.0 * i));
    HDiv[i] := Round((180 shl 12) / (6.0 * i));
  end;
  // calcHist, 16 bins over [0, 180): cvFloor(j * a)
  a := 16 / 180;
  for i := 0 to 255 do
  begin
    HBin[i] := Floor(i * a);
    if HBin[i] > 15 then
      HBin[i] := -1;
  end;
  G5[-2] := 1 / 16; G5[-1] := 4 / 16; G5[0] := 6 / 16; G5[1] := 4 / 16; G5[2] := 1 / 16;
  // getGaussianKernel(49, 6): ksize = round(6 * 4 * 2 + 1) | 1 for float images
  s := 0;
  for i := -24 to 24 do
  begin
    G49[i] := Exp(-0.5 / 36 * i * i);
    s := s + G49[i];
  end;
  for i := -24 to 24 do
    G49[i] := G49[i] / s;
  for i := -24 to W + 23 do
    XR[i] := R101(i, W);
  for i := -24 to H + 23 do
    YR[i] := R101(i, H);
  for i := -1 to W do
    XC[i] := Clampi(i, W);
  for i := -1 to H do
    YC[i] := Clampi(i, H);
  TablesReady := True;
end;

function MagAt(x, y : Integer) : Integer; inline;
begin
  if (x < 0) or (x >= W) or (y < 0) or (y >= H) then
    Result := 0
  else
    Result := Mag[y * W + x];
end;

procedure ComputeFeatures(const Rgb : array of Byte; var F : TFeat);
var p, x, y, r, g, b, v, vmin, diff, s, hh, k, c, m, xs, ys, ax, ay, tg22x, tg67x, sg,
    sp, q, nx, ny, bx, by, sum : Integer;
    cnt : array[0..2, 0..15] of Integer;
    tot : Double;
    cand : Boolean;
    t : Double;
    prod, scale : Single;
begin
  InitTables;
  FillChar(cnt, SizeOf(cnt), 0);
  // HSV histograms and gray, as cvtColor (8 bits, fixed point)
  for p := 0 to NPIX - 1 do
  begin
    r := Rgb[p * 3];
    g := Rgb[p * 3 + 1];
    b := Rgb[p * 3 + 2];
    v := Max(b, Max(g, r));
    vmin := Min(b, Min(g, r));
    diff := v - vmin;
    s := (diff * SDiv[v] + 2048) shr 12;
    if v = r then
      hh := g - b
    else if v = g then
      hh := b - r + 2 * diff
    else
      hh := r - g + 4 * diff;
    hh := FloorShr12(hh * HDiv[diff] + 2048);
    if hh < 0 then
      hh := hh + 180;
    if (hh >= 0) and (hh <= 255) and (HBin[hh] >= 0) then
      Inc(cnt[0, HBin[hh]]);
    Inc(cnt[1, s shr 4]);
    Inc(cnt[2, v shr 4]);
    B8[p] := (r * 4899 + g * 9617 + b * 1868 + 8192) shr 14;
    F.Gray[p] := B8[p];
  end;
  for c := 0 to 2 do
  begin
    tot := 0;
    for k := 0 to 15 do
      tot := tot + cnt[c, k];
    for k := 0 to 15 do
      F.Hist[c, k] := cnt[c, k] / (tot + 1e-9);
  end;

  // GaussianBlur 3x3 (8 bits, bit-exact: [1 2 1]/4 twice, rounded at the end)
  for y := 0 to H - 1 do
    for x := 0 to W - 1 do
      TmpI[y * W + x] := B8[y * W + XR[x - 1]] + 2 * B8[y * W + x] + B8[y * W + XR[x + 1]];
  for y := 0 to H - 1 do
    for x := 0 to W - 1 do
      Bl8[y * W + x] := (TmpI[YR[y - 1] * W + x] + 2 * TmpI[y * W + x] +
                         TmpI[YR[y + 1] * W + x] + 8) shr 4;

  // Canny(60, 140): Sobel 3x3 (border replicate), L1 magnitude
  for y := 0 to H - 1 do
    for x := 0 to W - 1 do
    begin
      p := y * W + x;
      DX[p] := (Bl8[YC[y - 1] * W + XC[x + 1]] - Bl8[YC[y - 1] * W + XC[x - 1]]) +
               2 * (Bl8[y * W + XC[x + 1]] - Bl8[y * W + XC[x - 1]]) +
               (Bl8[YC[y + 1] * W + XC[x + 1]] - Bl8[YC[y + 1] * W + XC[x - 1]]);
      DY[p] := (Bl8[YC[y + 1] * W + XC[x - 1]] - Bl8[YC[y - 1] * W + XC[x - 1]]) +
               2 * (Bl8[YC[y + 1] * W + x] - Bl8[YC[y - 1] * W + x]) +
               (Bl8[YC[y + 1] * W + XC[x + 1]] - Bl8[YC[y - 1] * W + XC[x + 1]]);
      Mag[p] := Abs(DX[p]) + Abs(DY[p]);
    end;
  // non-maximum suppression (OpenCV's integer test) and thresholds
  sp := 0;
  for y := 0 to H - 1 do
    for x := 0 to W - 1 do
    begin
      p := y * W + x;
      m := Mag[p];
      cand := False;
      if m > 60 then
      begin
        xs := DX[p];
        ys := DY[p];
        ax := Abs(xs);
        ay := Abs(ys) shl 15;
        tg22x := ax * 13573;
        if ay < tg22x then
          cand := (m > MagAt(x - 1, y)) and (m >= MagAt(x + 1, y))
        else
        begin
          tg67x := tg22x + (ax shl 16);
          if ay > tg67x then
            cand := (m > MagAt(x, y - 1)) and (m >= MagAt(x, y + 1))
          else
          begin
            if (xs xor ys) < 0 then
              sg := -1
            else
              sg := 1;
            cand := (m > MagAt(x - sg, y - 1)) and (m > MagAt(x + sg, y + 1));
          end;
        end;
      end;
      if cand then
      begin
        if m > 140 then
        begin
          CMap[p] := 2;
          Stack[sp] := p;
          Inc(sp);
        end
        else
          CMap[p] := 0;
      end
      else
        CMap[p] := 1;
    end;
  // hysteresis, 8-connected
  while sp > 0 do
  begin
    Dec(sp);
    p := Stack[sp];
    x := p mod W;
    y := p div W;
    for ny := y - 1 to y + 1 do
      for nx := x - 1 to x + 1 do
        if (nx >= 0) and (nx < W) and (ny >= 0) and (ny < H) then
        begin
          q := ny * W + nx;
          if CMap[q] = 0 then
          begin
            CMap[q] := 2;
            Stack[sp] := q;
            Inc(sp);
          end;
        end;
  end;
  F.EdgeCount := 0;
  for p := 0 to NPIX - 1 do
  begin
    F.Edges[p] := CMap[p] = 2;
    if F.Edges[p] then
      Inc(F.EdgeCount);
  end;
  // dilate 3x3
  for y := 0 to H - 1 do
    for x := 0 to W - 1 do
    begin
      cand := False;
      for ny := Max(0, y - 1) to Min(H - 1, y + 1) do
        for nx := Max(0, x - 1) to Min(W - 1, x + 1) do
          if F.Edges[ny * W + nx] then
            cand := True;
      F.EdgesD[y * W + x] := cand;
    end;

  // 8x4 blocks: resize INTER_AREA (integer scale: mean of 16x18, float, round)
  scale := 1 / 288;
  for by := 0 to 3 do
    for bx := 0 to 7 do
      for c := 0 to 2 do
      begin
        sum := 0;
        for y := by * 18 to by * 18 + 17 do
          for x := bx * 16 to bx * 16 + 15 do
            Inc(sum, Rgb[(y * W + x) * 3 + c]);
        prod := sum * scale;
        F.Blocks[by * 8 + bx, c] := Round(prod);
      end;

  // structure: GaussianBlur 5x5 - GaussianBlur sigma 6 (float, reflect 101)
  for y := 0 to H - 1 do
    for x := 0 to W - 1 do
    begin
      t := 0;
      for k := -2 to 2 do
        t := t + G5[k] * F.Gray[y * W + XR[x + k]];
      TmpD[y * W + x] := t;
    end;
  for y := 0 to H - 1 do
    for x := 0 to W - 1 do
    begin
      t := 0;
      for k := -2 to 2 do
        t := t + G5[k] * TmpD[YR[y + k] * W + x];
      B5[y * W + x] := t;
    end;
  for y := 0 to H - 1 do
    for x := 0 to W - 1 do
    begin
      t := G49[0] * F.Gray[y * W + x];
      for k := 1 to 24 do
        t := t + G49[k] * (F.Gray[y * W + XR[x - k]] + F.Gray[y * W + XR[x + k]]);
      TmpD[y * W + x] := t;
    end;
  for y := 0 to H - 1 do
    for x := 0 to W - 1 do
    begin
      t := G49[0] * TmpD[y * W + x];
      for k := 1 to 24 do
        t := t + G49[k] * (TmpD[YR[y - k] * W + x] + TmpD[YR[y + k] * W + x]);
      F.Blur[y * W + x] := B5[y * W + x] - t;
    end;
end;

// Median of the 16 zones' detail correlation; False = picture without any
// detail.
function Structure(const A, B : TFeat; out Value : Double) : Boolean;
var zx, zy, x, y, p, n, i, j : Integer;
    r : array[0..15] of Double;
    ma, mb, saa, sbb, sab, da, db, sa, sb, tmp : Double;
begin
  n := 0;
  for zy := 0 to 3 do
    for zx := 0 to 3 do
    begin
      ma := 0;
      mb := 0;
      for y := zy * 18 to zy * 18 + 17 do
        for x := zx * 32 to zx * 32 + 31 do
        begin
          p := y * W + x;
          ma := ma + A.Blur[p];
          mb := mb + B.Blur[p];
        end;
      ma := ma / 576;
      mb := mb / 576;
      saa := 0;
      sbb := 0;
      sab := 0;
      for y := zy * 18 to zy * 18 + 17 do
        for x := zx * 32 to zx * 32 + 31 do
        begin
          p := y * W + x;
          da := A.Blur[p] - ma;
          db := B.Blur[p] - mb;
          saa := saa + da * da;
          sbb := sbb + db * db;
          sab := sab + da * db;
        end;
      sa := Sqrt(saa / 576);
      sb := Sqrt(sbb / 576);
      if (sa < 0.6) and (sb < 0.6) then
        Continue
      else if (Min(sa, sb) < 0.6) and (Max(sa, sb) > 3.0) then
        r[n] := 0
      else if Min(sa, sb) < 1e-3 then
        r[n] := 0
      else
        r[n] := sab / Sqrt(saa * sbb);
      Inc(n);
    end;
  Result := n > 0;
  Value := 1;
  if not Result then
    Exit;
  for i := 1 to n - 1 do
  begin
    tmp := r[i];
    j := i - 1;
    while (j >= 0) and (r[j] > tmp) do
    begin
      r[j + 1] := r[j];
      Dec(j);
    end;
    r[j + 1] := tmp;
  end;
  if Odd(n) then
    Value := r[n div 2]
  else
    Value := (r[n div 2 - 1] + r[n div 2]) / 2;
end;

function Coverage(const A, B : TFeat) : Double;
var i, c, n : Integer;
    d : Double;
begin
  n := 0;
  for i := 0 to 31 do
  begin
    d := 0;
    for c := 0 to 2 do
      d := Max(d, Abs(A.Blocks[i, c] - B.Blocks[i, c]));
    if d > 2.0 then
      Inc(n);
  end;
  Result := n / 32;
end;

function Distance(const A, B : TFeat) : Double;
var c, k, p, na, nb, outc, inc_ : Integer;
    dh, dl, de, s, o, ii : Double;
begin
  dh := 0;
  for c := 0 to 2 do
  begin
    s := 0;
    for k := 0 to 15 do
      s := s + Abs(A.Hist[c, k] - B.Hist[c, k]);
    dh := dh + 0.5 * s;
  end;
  dh := dh / 3;
  s := 0;
  for p := 0 to NPIX - 1 do
    s := s + Abs(A.Gray[p] - B.Gray[p]);
  dl := s / NPIX / 255.0;
  na := A.EdgeCount;
  nb := B.EdgeCount;
  if na + nb < 40 then
    de := 0
  else
  begin
    outc := 0;
    inc_ := 0;
    for p := 0 to NPIX - 1 do
    begin
      if A.Edges[p] and not B.EdgesD[p] then
        Inc(outc);
      if B.Edges[p] and not A.EdgesD[p] then
        Inc(inc_);
    end;
    o := outc / Max(na, 1);
    ii := inc_ / Max(nb, 1);
    de := Max(o, ii) * Min(1.0, Min(na, nb) / 250.0);
  end;
  Result := 0.45 * dh + 1.6 * dl + 0.35 * de;
end;

// --- ffmpeg ------------------------------------------------------------------

function RunQuiet(const CmdLine : string) : DWORD;
var si : TStartupInfo;
    pi : TProcessInformation;
    Cmd : string;
begin
  Result := DWORD(-1);
  FillChar(si, SizeOf(si), 0);
  si.cb := SizeOf(si);
  Cmd := CmdLine;
  UniqueString(Cmd);
  if not CreateProcess(nil, PChar(Cmd), nil, nil, False, CREATE_NO_WINDOW, nil, nil, si, pi) then
    Exit;
  WaitForSingleObject(pi.hProcess, 15000);
  GetExitCodeProcess(pi.hProcess, Result);
  CloseHandle(pi.hThread);
  CloseHandle(pi.hProcess);
end;

// -fps_mode (ffmpeg >= 5.1) or -vsync (older): keep every frame as it is.
function GetVsyncArgs(const FFmpegExe : string) : string;
begin
  if VsyncArgs = '' then
  begin
    if RunQuiet('"' + FFmpegExe + '" -hide_banner -v error -f lavfi -i nullsrc=s=16x16:d=0.1 ' +
       '-fps_mode passthrough -f null -') = 0 then
      VsyncArgs := '-fps_mode passthrough'
    else
      VsyncArgs := '-vsync passthrough';
  end;
  Result := VsyncArgs;
end;

// pts_time of each "showinfo" line, in order (one per frame).
procedure ReadShowinfoTimes(const LogFile : string; var Times : TArray<Double>; out Count : Integer;
  out LastLines : string);
var L : TStringList;
    i, p, e : Integer;
    S, Num : string;
    v : Double;
begin
  Count := 0;
  LastLines := '';
  L := TStringList.Create;
  try
    try
      L.LoadFromFile(LogFile, TEncoding.ANSI);
    except
      Exit;
    end;
    SetLength(Times, L.Count);
    for i := 0 to L.Count - 1 do
    begin
      S := L[i];
      if Pos('showinfo', S) = 0 then
        Continue;
      p := Pos('pts_time:', S);
      if p = 0 then
        Continue;
      p := p + 9;
      while (p <= Length(S)) and (S[p] = ' ') do
        Inc(p);
      e := p;
      while (e <= Length(S)) and CharInSet(S[e], ['0'..'9', '.', '-']) do
        Inc(e);
      Num := Copy(S, p, e - p);
      if TryStrToFloat(Num, v, TFormatSettings.Invariant) then
      begin
        Times[Count] := v;
        Inc(Count);
      end;
    end;
    for i := Max(0, L.Count - 4) to L.Count - 1 do
      if Pos('showinfo', L[i]) = 0 then
        LastLines := LastLines + L[i] + #13#10;
  finally
    L.Free;
  end;
end;

// Feed: the video, read by VSS for ffmpeg (network share, see NetVideoUnit)
function DetectCuts(const FFmpegExe, VideoFile : string; Feed : TNetVideoFeed;
  StartMs, LengthMs : Integer; FrameRate : Double; Progress : TSceneCutProgress;
  out Cuts : TSceneCutArray; out ErrorText : string; out Cancelled : Boolean) : Boolean;
const
  InheritSA : TSecurityAttributes = (nLength : SizeOf(TSecurityAttributes); bInheritHandle : True);
var
  hRead, hWrite, hLog : THandle;
  si : TStartupInfo;
  pi : TProcessInformation;
  Cmd, LogFile, Seek, LastLines, Source : string;
  Buf : TBytes;
  Got, Rd, Avail : DWORD;
  Feats : array[0..RING - 1] of PFeat;
  n, Cap, i, j, k, NTimes, Slot : Integer;
  S1, Cov, St, StC, Act : TArray<Double>;
  StNan : TArray<Boolean>;
  Back : array[2..FLASH_FRAMES + 1] of TArray<Double>;
  Times : TArray<Double>;
  Ended : Boolean;
  sv, local, lm, rm, localRaw, thr, mx, t : Double;
  cntNb, cntL, cntR, cntRaw : Integer;
  oneSide, strong, subtle, structCut, agitated, flash, burst, sure : Boolean;
  med3 : array[0..2] of Double;

  function Median3(a, b, c : Double) : Double;
  begin
    Result := Max(Min(a, b), Min(Max(a, b), c));
  end;

  // numpy's median of 4 values: mean of the two middle ones
  function Median4(a, b, c, d : Double) : Double;
  begin
    Result := (a + b + c + d - Min(Min(a, b), Min(c, d)) - Max(Max(a, b), Max(c, d))) / 2;
  end;

  procedure Grow;
  var kk : Integer;
  begin
    if n < Cap then
      Exit;
    Cap := Cap * 2;
    SetLength(S1, Cap);
    SetLength(Cov, Cap);
    SetLength(St, Cap);
    SetLength(StNan, Cap);
    for kk := 2 to FLASH_FRAMES + 1 do
      SetLength(Back[kk], Cap);
  end;

begin
  Result := False;
  Cancelled := False;
  ErrorText := '';
  SetLength(Cuts, 0);
  if FrameRate <= 0 then
    FrameRate := 24;
  if not FileExists(FFmpegExe) then
  begin
    ErrorText := 'ffmpeg was not found: ' + FFmpegExe;
    Exit;
  end;
  InitTables;

  Seek := '';
  if LengthMs > 0 then
    Seek := Format('-ss %.3f -t %.3f ', [StartMs / 1000, LengthMs / 1000], TFormatSettings.Invariant)
  else
    StartMs := 0;
  Source := VideoFile;
  if Assigned(Feed) then
    Source := 'pipe:0';
  Cmd := Format('"%s" -nostdin -hide_banner -loglevel info %s-i "%s" -map 0:v:0 -an -sn -dn %s ' +
    '-vf scale=%d:%d:flags=area,showinfo -pix_fmt rgb24 -f rawvideo -',
    [FFmpegExe, Seek, Source, GetVsyncArgs(FFmpegExe), W, H]);
  LogFile := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    Format('vss_scenecut_%d.log', [GetCurrentProcessId]);

  hLog := CreateFile(PChar(LogFile), GENERIC_WRITE, FILE_SHARE_READ, @InheritSA, CREATE_ALWAYS,
    FILE_ATTRIBUTE_TEMPORARY, 0);
  if hLog = INVALID_HANDLE_VALUE then
  begin
    ErrorText := 'Could not create ' + LogFile;
    Exit;
  end;
  if not CreatePipe(hRead, hWrite, @InheritSA, 1024 * 1024) then
  begin
    CloseHandle(hLog);
    ErrorText := 'CreatePipe failed';
    Exit;
  end;
  SetHandleInformation(hRead, HANDLE_FLAG_INHERIT, 0);
  FillChar(si, SizeOf(si), 0);
  si.cb := SizeOf(si);
  si.dwFlags := STARTF_USESTDHANDLES;
  si.hStdInput := 0;
  if Assigned(Feed) then
    si.hStdInput := Feed.StdInput;
  si.hStdOutput := hWrite;
  si.hStdError := hLog;
  UniqueString(Cmd);
  if not CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil, nil, si, pi) then
  begin
    ErrorText := 'Could not run ffmpeg: ' + SysErrorMessage(GetLastError);
    CloseHandle(hRead);
    CloseHandle(hWrite);
    CloseHandle(hLog);
    Exit;
  end;
  CloseHandle(hWrite);
  CloseHandle(hLog);
  FullSpeed(pi.hProcess);
  if Assigned(Feed) then
    Feed.Start;

  for k := 0 to RING - 1 do
    New(Feats[k]);
  SetLength(Buf, FRAME_BYTES);
  n := 0;
  Cap := 4096;
  SetLength(S1, Cap);
  SetLength(Cov, Cap);
  SetLength(St, Cap);
  SetLength(StNan, Cap);
  for k := 2 to FLASH_FRAMES + 1 do
    SetLength(Back[k], Cap);
  try
    try
      Ended := False;
      while not Ended do
      begin
        // one frame
        Got := 0;
        while Got < FRAME_BYTES do
        begin
          // FIX (1.0.0): nothing yet (a video slow to start, on a network
          // share): the window goes on answering, Cancel too
          while (not Cancelled) and PeekNamedPipe(hRead, nil, 0, nil, @Avail, nil) and (Avail = 0) do
          begin
            if Assigned(Progress) and not Progress(n / FrameRate) then
              Cancelled := True
            else
              Sleep(5);
          end;
          if Cancelled then
            Exit;
          // Blocking read: returns as soon as ffmpeg has written something,
          // and fails (broken pipe) once ffmpeg has ended and all is read.
          if not ReadFile(hRead, Buf[Got], FRAME_BYTES - Got, Rd, nil) or (Rd = 0) then
          begin
            Ended := True;
            Break;
          end;
          Inc(Got, Rd);
        end;
        if Got < FRAME_BYTES then
          Break;

        Grow;
        Slot := n mod RING;
        ComputeFeatures(Buf, Feats[Slot]^);
        if n = 0 then
        begin
          S1[n] := 0;
          Cov[n] := 0;
          St[n] := 1;
          StNan[n] := False;
        end
        else
        begin
          S1[n] := Distance(Feats[(n - 1) mod RING]^, Feats[Slot]^);
          Cov[n] := Coverage(Feats[(n - 1) mod RING]^, Feats[Slot]^);
          StNan[n] := not Structure(Feats[(n - 1) mod RING]^, Feats[Slot]^, St[n]);
        end;
        for k := 2 to FLASH_FRAMES + 1 do
          if n >= k then
            Back[k][n] := Distance(Feats[(n - k) mod RING]^, Feats[Slot]^)
          else
            Back[k][n] := 1.0;
        Inc(n);
        if (n mod 8 = 0) and Assigned(Progress) and not Progress(n / FrameRate) then
        begin
          Cancelled := True;
          Exit;
        end;
      end;
    finally
      if WaitForSingleObject(pi.hProcess, 0) <> WAIT_OBJECT_0 then
        TerminateProcess(pi.hProcess, 1);
      WaitForSingleObject(pi.hProcess, 5000);
      CloseHandle(pi.hThread);
      CloseHandle(pi.hProcess);
      CloseHandle(hRead);
      for k := 0 to RING - 1 do
        Dispose(Feats[k]);
    end;

    ReadShowinfoTimes(LogFile, Times, NTimes, LastLines);
  finally
    DeleteFile(LogFile);
  end;

  if n < 2 then
  begin
    ErrorText := 'No picture decoded in ' + VideoFile + '.' + #13#10 + Trim(LastLines);
    Exit;
  end;

  // --- the decision ---
  SetLength(StC, n);
  SetLength(Act, n);
  for i := 0 to n - 1 do
  begin
    if StNan[i] then
      StC[i] := 1.0
    else
      StC[i] := St[i];
    if (StC[i] >= 0.9) and (S1[i] >= MIN_SCORE) then
      Act[i] := S1[i] * 0.2
    else
      Act[i] := S1[i];
  end;
  for i := 1 to n - 1 do
  begin
    sv := S1[i];
    local := 0; cntNb := 0;
    localRaw := 0; cntRaw := 0;
    for j := i - WINDOW to i + WINDOW do
      if (j <> i) and (j >= 1) and (j < n) then
      begin
        local := local + Act[j];
        Inc(cntNb);
        localRaw := localRaw + S1[j];
        Inc(cntRaw);
      end;
    if cntNb > 0 then local := local / cntNb else local := 0;
    if cntRaw > 0 then localRaw := localRaw / cntRaw else localRaw := 0;
    lm := 0; cntL := 0;
    for j := i - WINDOW to i - 1 do
      if j >= 1 then
      begin
        lm := lm + Act[j];
        Inc(cntL);
      end;
    if cntL > 0 then lm := lm / cntL else lm := 0;
    rm := 0; cntR := 0;
    for j := i + 1 to i + WINDOW do
      if j < n then
      begin
        rm := rm + Act[j];
        Inc(cntR);
      end;
    if cntR > 0 then rm := rm / cntR else rm := 0;

    oneSide := (sv >= RATIO * Min(lm, rm)) and (sv >= 1.35 * Max(lm, rm));
    strong := (sv >= MIN_SCORE) and ((sv >= RATIO * local) or (sv - local >= 0.6) or oneSide);
    subtle := (sv >= 0.04) and (localRaw < 0.02) and (sv >= 6 * localRaw) and (Cov[i] >= 0.9);
    structCut := False;
    if (i >= 3) and (i < n - 3) and (not StNan[i]) and (St[i] < 0.2) and (sv >= 0.05) and
       (sv >= 1.5 * local) then
    begin
      mx := -1;
      for j := Max(1, i - 2) to Min(n - 1, i + 2) do
        mx := Max(mx, Act[j]);
      med3[0] := Median3(StC[i - 3], StC[i - 2], StC[i - 1]);
      med3[1] := Median3(StC[i + 1], StC[i + 2], StC[i + 3]);
      structCut := (sv >= mx) and (med3[0] > 0.6) and (med3[1] > 0.5);
    end;
    // cut between two very agitated shots (gunfight, fall, fight): the motion
    // raises the whole neighbourhood, so the distance peak is less clear than
    // for "strong"; but the structure breaks completely on this frame alone,
    // and each shot stays consistent with itself (median structure of the 4
    // neighbours >= 0.35)
    agitated := False;
    if not (strong or subtle or structCut) and (i >= 2) and (i < n - 2) and
       (sv >= MIN_SCORE) and (not StNan[i]) and (St[i] < 0.1) and (sv >= 2 * local) and
       (sv >= 1.5 * Max(Max(Act[i - 2], Act[i - 1]), Max(Act[i + 1], Act[i + 2]))) then
      agitated := Median4(StC[i - 2], StC[i - 1], StC[i + 1], StC[i + 2]) >= 0.35;
    if not (strong or subtle or structCut or agitated) then
      Continue;
    // same composition, only the light changes: not a cut
    if (not StNan[i]) and (St[i] >= 0.45) and not subtle then
      Continue;
    // flash: the picture before the "cut" comes back 1 to 3 frames later
    flash := False;
    if strong then
      thr := Max(MIN_SCORE * 0.6, 0.35 * sv)
    else
      thr := 0.35 * sv;
    if structCut and not strong then
      thr := 0.35 * sv;
    for k := 2 to FLASH_FRAMES + 1 do
    begin
      j := i + k - 1;
      if (j < n) and (Back[k][j] < thr) then
      begin
        flash := True;
        Break;
      end;
    end;
    for k := 2 to FLASH_FRAMES + 1 do
      if (not flash) and (i - k >= 0) and (Back[k][i] < thr) and (S1[i - k + 1] >= 0.35 * sv) then
        flash := True;
    if flash then
      Continue;
    burst := False;
    for j := Max(1, i - 3) to Min(n, i + 4) - 1 do
      if (j <> i) and (S1[j] >= 0.5 * sv) then
        burst := True;
    sure := (strong or structCut) and (not burst) and (not StNan[i]) and (St[i] < 0.25);
    if i < NTimes then
      t := Times[i]
    else
      t := i / FrameRate;
    if (Length(Cuts) > 0) and (i - Cuts[High(Cuts)].Frame < MIN_GAP) then
    begin
      if sv > Cuts[High(Cuts)].Score then
      begin
        Cuts[High(Cuts)].Frame := i;
        Cuts[High(Cuts)].TimeMs := Round(StartMs + t * 1000);
        Cuts[High(Cuts)].Score := sv;
        Cuts[High(Cuts)].Sure := False;
      end;
      Continue;
    end;
    SetLength(Cuts, Length(Cuts) + 1);
    Cuts[High(Cuts)].Frame := i;
    Cuts[High(Cuts)].TimeMs := Round(StartMs + t * 1000);
    Cuts[High(Cuts)].Score := sv;
    Cuts[High(Cuts)].Sure := sure;
  end;
  Result := True;
end;

function WriteSceneChangeFile(const FileName : string; const Cuts : TSceneCutArray) : Boolean;
var L : TStringList;
    i, ms : Integer;
begin
  L := TStringList.Create;
  try
    L.LineBreak := #13#10;
    L.Add('SceneChangeFormatVersion=1');
    for i := 0 to High(Cuts) do
    begin
      ms := Cuts[i].TimeMs;
      if ms < 0 then
        ms := 0;
      L.Add(Format('%.2d:%.2d:%.2d.%.3d', [ms div 3600000, (ms div 60000) mod 60,
        (ms div 1000) mod 60, ms mod 1000]));
    end;
    try
      L.WriteBOM := False;
      SaveLinesToFile(L, FileName, TEncoding.ASCII);
      Result := True;
    except
      Result := False;
    end;
  finally
    L.Free;
  end;
end;

{ TSCProgressForm }

procedure TSCProgressForm.CancelClick(Sender : TObject);
begin
  CancelRequested := True;
  Btn.Enabled := False;
  Lbl.Caption := 'Cancelling...';
end;

procedure TSCProgressForm.DoCloseQuery(Sender : TObject; var CanClose : Boolean);
begin
  CancelRequested := True;
  CanClose := False;
end;

function MsToClock(ms : Int64) : string;
begin
  Result := Format('%d:%.2d:%.2d', [ms div 3600000, (ms div 60000) mod 60, (ms div 1000) mod 60]);
end;

function DetectSceneCuts(const FFmpegExe, VideoFile : string;
  StartMs, LengthMs : Integer; FrameRate : Double; Progress : TSceneCutProgress;
  out Cuts : TSceneCutArray; out ErrorText : string; out Cancelled : Boolean) : Boolean;
var Feed : TNetVideoFeed;
begin
  // 1.0.0: the whole of a video on a network share is read by VSS (faster,
  // see NetVideoUnit); when that fails, ffmpeg reads it itself as before.
  if (LengthMs <= 0) and NetVideoWanted(VideoFile) then
  begin
    Feed := TNetVideoFeed.Create(VideoFile, NET_WHOLE_VIDEO);
    try
      Result := DetectCuts(FFmpegExe, VideoFile, Feed, StartMs, LengthMs, FrameRate, Progress,
        Cuts, ErrorText, Cancelled);
      if Cancelled or (Result and not Feed.Failed) then
        Exit;
    finally
      Feed.Free;
    end;
  end;
  Result := DetectCuts(FFmpegExe, VideoFile, nil, StartMs, LengthMs, FrameRate, Progress,
    Cuts, ErrorText, Cancelled);
end;

function DetectSceneCutsWithProgress(ParentWnd : HWND; const FFmpegExe, VideoFile : string;
  StartMs, LengthMs, DurationMs : Integer; FrameRate : Double; const Title : string;
  out Cuts : TSceneCutArray; out ErrorText : string; out Cancelled : Boolean) : Boolean;
var Dlg : TSCProgressForm;
    Total : Integer;
    LastTick : DWORD;
begin
  if LengthMs > 0 then
    Total := LengthMs
  else
    Total := DurationMs;
  Dlg := TSCProgressForm.CreateNew(nil);
  try
    Dlg.BorderStyle := bsDialog;
    Dlg.BorderIcons := [];
    Dlg.Caption := Title;
    Dlg.ClientWidth := 420;
    Dlg.ClientHeight := 104;
    Dlg.Position := poMainFormCenter;
    Dlg.OnCloseQuery := Dlg.DoCloseQuery;
    Dlg.Lbl := TLabel.Create(Dlg);
    Dlg.Lbl.Parent := Dlg;
    Dlg.Lbl.SetBounds(12, 12, 396, 16);
    Dlg.Lbl.Caption := 'Decoding the video...';
    Dlg.Bar := TProgressBar.Create(Dlg);
    Dlg.Bar.Parent := Dlg;
    Dlg.Bar.SetBounds(12, 36, 396, 18);
    Dlg.Bar.Max := 1000;
    Dlg.Btn := TButton.Create(Dlg);
    Dlg.Btn.Parent := Dlg;
    Dlg.Btn.SetBounds(170, 66, 80, 26);
    Dlg.Btn.Caption := 'Cancel';
    Dlg.Btn.OnClick := Dlg.CancelClick;
    if ParentWnd <> 0 then
      EnableWindow(ParentWnd, False);
    Dlg.Show;
    Application.ProcessMessages;
    LastTick := 0;
    try
      Result := DetectSceneCuts(FFmpegExe, VideoFile, StartMs, LengthMs, FrameRate,
        function(Seconds : Double) : Boolean
        begin
          if GetTickCount - LastTick > 100 then
          begin
            LastTick := GetTickCount;
            if Total > 0 then
            begin
              Dlg.Bar.Position := Min(1000, Round(Seconds * 1000 / Total * 1000));
              Dlg.Lbl.Caption := 'Detecting scene changes: ' + MsToClock(Round(Seconds * 1000)) +
                ' / ' + MsToClock(Total);
            end
            else
              Dlg.Lbl.Caption := 'Detecting scene changes: ' + MsToClock(Round(Seconds * 1000));
            Application.ProcessMessages;
          end;
          Result := not Dlg.CancelRequested;
        end,
        Cuts, ErrorText, Cancelled);
    finally
      if ParentWnd <> 0 then
        EnableWindow(ParentWnd, True);
    end;
  finally
    Dlg.Free;
  end;
  if ParentWnd <> 0 then
    SetForegroundWindow(ParentWnd);
end;

end.
