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

{
  Updates:

  13 aug 2004 (committed by Kaiousama)

  + Two SelectionModes : Cooledit-like (default) and SSA-like
  + MouseWheel performs Time scrolling
  + Shift_Wheel performs Vertical zoom the waveform
  + Ctrl_Wheel performs Horizontal zoom the waveform
  * PlayRange2() overloaded with PlayRange
  * ZoomRange2() overloaded with ZoomRange
}

unit WAVDisplayerUnit;

interface

uses Windows, Messages, Classes, Controls, Graphics, WAVFileUnit,
  Math, ExtCtrls, Renderer, MiniScrollBarUnit, MMSystem, Types, Forms,
  Winapi.GDIPOBJ;

type
  TWavColors = record
    WAV_COLOR : TColor;
    WAV_BACK_COLOR : TColor;
    RANGE_COLOR_1 : TColor;
    RANGE_COLOR_2 : TColor;
    RANGE_COLOR_NOT_EDITABLE : TColor;
    CURSOR_COLOR : TColor;
    SC_COLOR : TColor;
  end;

  TRange = class
  public
    StartTime : Integer;
    StopTime : Integer;
    SubTime : TIntegerDynArray;

    MarkColor : TColor;
    IconIndex : Integer;

    procedure Assign(const Range : TRange); virtual;
    procedure SaveToStream(Stream : TStream); virtual;
    procedure LoadFromStream(Stream : TStream); virtual;

    procedure AddSubTime(const NewTime : Integer);
    procedure ClearSubTimes;
    procedure DelSubTimeAt(const Idx : Integer);
    // !!! Indexes used below are index of the interval between markers !!!
    function  GetSubTimeRange(const PosMS : Integer; Range : TRange) : Integer;
    procedure GetSubTimeRangeAt(const Idx : Integer; Range : TRange);
    function UpdateSubTimeFromText(const Text : WideString) : Boolean;
    function SetTimes(Start,Stop : Integer) : Boolean; // Return true if changed
    function ToString : string;
    function GetDuration : Integer;
    function GetMiddle : Integer;
  end;

  TRangeFactory = class
    function CreateRange : TRange; virtual;
    function CreateRangeSS(Start, Stop : Integer) : TRange; virtual;
  end;

  TRangeList = class
  private
    FList : TList;
    FSearchStartAt : Integer;
    FSearchIdx : Integer;
    FSearchExpandBy : Integer;
    FEditable : Boolean;

    function GetItem(const Index: Integer) : TRange;
    function GetCount : Integer;

  public
    constructor Create;
    destructor Destroy; override;
    function Add(const Range : TRange) : Integer;
    function AddAndReturnSibling(const Range : TRange) : TRange;
    procedure AddAtEnd(const Range : TRange);
    procedure FullSort;
    function FindInsertPos(const Range : TRange) : Integer; overload;
    function FindInsertPos(const Start, Stop : Integer) : Integer; overload;
    function GetRangeIdxAt(const PosMs : Integer) : Integer;
    procedure Delete(const Index : Integer);
    function IndexOf(const Range : TRange) : Integer;
    procedure Move(const CurIndex, NewIndex: Integer);
    procedure Clear;
    function FindFirstRangeAt(const PosMs : Integer; const ExpandBy : Integer = 0) : TRange;
    function FindNextRange : TRange;
    property Count : Integer read GetCount;
    property Ranges[const Index: Integer]: TRange read GetItem; default;
    property Editable : Boolean read FEditable write FEditable;
  end;

  // ----------

  TPeak = record
    Max : SmallInt;
    Min : Smallint;
  end;
  PPeak = ^TPeak;

  // ----------

  TSilentRangeInfo = class
    Start, Stop : Integer;
    RmsSum : Double;
    RmsCount : Integer;
  end;

  TSelectionMode = (smCoolEdit, smSSA);
  TMouseWheelModifier = (mwmShift = Ord(ssShift), mwmAlt = Ord(ssAlt), mwmCtrl = Ord(ssCtrl), mwmNone);

  TUpdateViewFlag = (uvfCursor, uvfSelection, uvfRange, uvfPosition, uvfPageSize, uvfPlayCursor);
  TUpdateViewFlags = set of TUpdateViewFlag;

  TPeakFileCreationEventType = (pfcevtStart, pfcevtProgress, pfcevtStop);
  TPeakFileCreationEvent = procedure (Sender: TObject;
    EventType : TPeakFileCreationEventType; Param : Integer) of object;

  TDynamicEditMode = (demNone, demStart, demStop, demKaraoke);

  TKaraokeTimeChangedEvent = procedure (Sender: TObject; Range : TRange; SubTimeIndex, OldTime : Integer) of object;
  TSelectedKaraokeRangeEvent = procedure (Sender: TObject; Range : TRange) of object;
  TSelectedRangeEvent = procedure (Sender: TObject; Range : TRange; IsDynamic : Boolean) of object;
  TSubtitleChangedEvent = procedure (Sender: TObject; OldStart, OldStop : Integer; NeedSort : Boolean) of object;
  TCustomDrawRange = procedure (Sender: TObject; ACanvas: TCanvas; Range : TRange; Rect : TRect) of object;
  TRangeTimeStampDblClickEvent = procedure (Sender: TObject; Range : TRange) of object;

  TMinBlankInfoPart = (mbipStart, mbipStop, mbipInvalid);
  TMinBlankInfo = class(TObject)
  private
    Range : TRange;
    Part : TMinBlankInfoPart;
  public
    constructor Create;
    function Exists : Boolean;
    function SetInfo(NewRange : TRange; NewPart : TMinBlankInfoPart) : Boolean;
    function GetStart(MinBlankTime : Integer) : Integer;
    function GetStop(MinBlankTime : Integer) : Integer;
    function GetSnappingPoint(MinBlankTime : Integer) : Integer;
  end;

  // TEMP DIAGNOSTIC / OPTIMIZATION - remove together with the rest of the
  // temporary diagnostic code once the disappearing/overlapping subtitle
  // text issue is fully tracked down. Caches an already-composited
  // scene-change safety-zone strip (covering the whole visible width for
  // one band - VO or Text) so it can be reused via a cheap BitBlt on
  // frames where nothing relevant has changed, instead of calling the
  // fragile AlphaBlend again for every scene change on every mouse move.
  TSceneChangeStripCache = record
    Bitmap : TGPBitmap;
    PositionMs, RangeTop, RangeBottom, StripWidth : Integer;
    // FIX: zoom level the strip was built at - a zoom that keeps the same
    // left edge (same PositionMs) still moves every highlight on screen.
    PageSizeMs : Integer;
    // FIX: which of the visible scene changes had their safety zone drawn
    // ('1') or hidden because they fall well inside a subtitle ('0') - see
    // GetSceneChangeFilterSignature. Moving a subtitle's start/stop can
    // change that, so the strip must be rebuilt when this differs.
    FilterSignature : string;
    Valid : Boolean;
    // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. See
    // OVERLAY_CACHE_STALE_MS.
    LastRebuildTick : Cardinal;
  end;

  TWAVDisplayer = class(TCustomControl)
  private
    { Private declarations }
    FPeakTab : array of TPeak;
    FPeakTabSize : Cardinal;
    FSamplesPerPeak : Cardinal;

    FOffscreen : TBitmap;
    FOffscreenWAV : TBitmap;

    FRangeList : TRangeList;
    FRangeListVO : TRangeList;
    FDisplayRangeLists : TList;
    FCursorMs : Integer;
    FPlayCursorMs : Integer;
    FOldPlayCursorMs : Integer;
    FAutoScrolling : Boolean;
    FPreviousAutoScrolling : Boolean;
    FPreviousAutoScrollingSaved : Boolean;
    FPositionMs : Integer;
    FPageSizeMs : Integer;
    FLengthMs : Integer;
    FVerticalScaling : Integer; // 1..800%

    FOldPositionMs : Integer; // Used to optimize drawing
    FOldPageSizeMs : Integer;

    FSelection : TRange;
    FSelectionOrigin : Integer;
    FSelMode : TSelectionMode;
    FScrollOrigin : Integer;
    FSelectedRange : TRange;
    FNeedToSortSelectedSub : Boolean;

    FScrollBar : TMiniScrollBar;

    FOnCursorChange : TNotifyEvent;
    FOnPlayCursorChange : TNotifyEvent;
    FOnSelectionChange : TNotifyEvent;
    FOnViewChange : TNotifyEvent;
    FOnSelectedRange : TSelectedRangeEvent;
    FOnSelectedRangeChange : TNotifyEvent;
    FOnSelectedRangeChanged : TSubtitleChangedEvent;
    FOnPeakFileCreation : TPeakFileCreationEvent;
    FOnAutoScrollChange : TNotifyEvent;
    FOnStartPlaying : TNotifyEvent;
    FOnStopPlaying : TNotifyEvent;
    FOnKaraokeChange : TNotifyEvent;
    FOnKaraokeChanged : TKaraokeTimeChangedEvent;
    FOnSelectedKaraokeRange : TSelectedKaraokeRangeEvent;
    FOnCustomDrawRange: TCustomDrawRange;
    FOnRangeStartDblClick : TRangeTimeStampDblClickEvent;
    FOnRangeStopDblClick : TRangeTimeStampDblClickEvent;
    FOnVerticalScalingWheel : TNotifyEvent;

    FRenderer : TRenderer;
    FUpdateCursorTimer : TTimer;
    FIsPlaying : Boolean;
    FPeakDataLoaded : Boolean;
    FWavFormat : TWaveFormatEx;
    FResourceErrorShown : Boolean;

    FWheelTimeScroll, FWheelVZoom, FWheelHZoom : TMouseWheelModifier;
    FMouseIsDown : Boolean; // this fix WAVDisplay refresh bug when double clicking title bar

    // FIX: throttles the immediate (synchronous) redraw MouseMove forces
    // while dragging, to roughly 30 times/sec instead of once per raw
    // mouse-move message (which can fire far more often than that,
    // repeating the fragile AlphaBlend-based redraw dozens of times/sec -
    // implicated in the WAV redraw EOutOfResources issue). Between
    // throttled frames the redraw still happens, just via a queued
    // Invalidate instead of a forced-immediate Repaint, so nothing is
    // ever skipped - only how urgently each individual frame is drawn.
    FLastDragRedrawTick : Cardinal;

    // TEMP DIAGNOSTIC - remove alongside the rest, once the disappearing/
    // overlapping subtitle text issue is fully tracked down. A separate,
    // independent 1-second timer (not tied to WAV redraws at all) that
    // watches for a sudden GDI/USER object count jump - logs happened at
    // %TEMP%\vss_wav_debug.log up to now while translating (no WAV
    // activity) could easily land minutes apart, far too coarse to match
    // against what the user was doing at the time. This catches a jump
    // within about a second of it happening, regardless of what part of
    // the app is in use.
    FResourceJumpTimer : TTimer;
    FLastCheckedGDI, FLastCheckedUSER : Cardinal;
    // TEMP DIAGNOSTIC - remove alongside the rest. Counts seconds (this
    // timer already runs once/sec) up to 60, for the periodic GDI/USER
    // trend log - separate from the jump-detection log above, meant to
    // reveal a slow, steady climb over hours rather than sudden jumps.
    FTrendLogSecondCounter : Integer;

    FDisplayRuler : Boolean;
    FDisplayRulerHeight : Integer;

    FDynamicEditMode : TDynamicEditMode;
    FDynamicSelRange : TRange;
    FDynamicSelRangeOld : TRange;
    FDynamicEditTime : Integer;

    FSelectedKaraokeIndex : Integer; // Index of the range, 0 -> [StartTime,SubTime[0]]
    FSelectedKaraokeRange : TRange;

    FEnableMouseAntiOverlapping : Boolean;
    FMinSelTime : Integer;
    FMaxSelTime : Integer;

    FRangeOldStart, FRangeOldStop : Integer; // Range time before dynamic modificaion
    FOldKaraokeSubTime : Integer;

    FSceneChangeList : TIntegerDynArray;
    FSceneChangeStartOffset, FSceneChangeStopOffset, FSceneChangeFilterOffset : Integer;
    FSceneChangeEnabled : Boolean;
    FMinimumBlank : Integer; // Minimum blank between subtitle in ms
    FMinBlankInfo1, FMinBlankInfo2 : TMinBlankInfo;
    FShowMinimumBlank : Boolean;
    FSnappingEnabled : Boolean;

    // TEMP DIAGNOSTIC / OPTIMIZATION - remove together with the rest of
    // the temporary diagnostic code once the disappearing/overlapping
    // subtitle text issue is fully tracked down. Caches the last
    // alpha-blended min-blank indicator per slot (1 and 2), so repeated
    // redraws at the same on-screen position can reuse it via a cheap
    // BitBlt instead of calling AlphaBlend again - see PaintMinimumBlank.
    // GDI+ (TGPBitmap) instead of a plain VCL TBitmap: confirmed via the
    // debug log that repeated TBitmap.SetSize/CopyRect on these caches was
    // the actual EOutOfResources failure point - a VCL TBitmap's backing
    // HBITMAP is allocated from the shared, size-limited Desktop Heap,
    // while a TGPBitmap's pixel buffer lives in regular process memory.
    FMinBlank1CacheBitmap : TGPBitmap;
    FMinBlank1CacheX1, FMinBlank1CacheY1, FMinBlank1CacheX2, FMinBlank1CacheY2 : Integer;
    FMinBlank1CacheValid : Boolean;
    // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. See
    // OVERLAY_CACHE_STALE_MS.
    FMinBlank1CacheLastRebuildTick : Cardinal;
    FMinBlank2CacheBitmap : TGPBitmap;
    FMinBlank2CacheX1, FMinBlank2CacheY1, FMinBlank2CacheX2, FMinBlank2CacheY2 : Integer;
    FMinBlank2CacheValid : Boolean;
    // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. See
    // OVERLAY_CACHE_STALE_MS.
    FMinBlank2CacheLastRebuildTick : Cardinal;
    // Sized to 4 as a safety margin - in practice there are at most 2
    // bands (VO + Text), but this avoids any risk of an out-of-range
    // index if that ever changes.
    FSceneChangeStripCache : array[0..3] of TSceneChangeStripCache;
    // TEMP DIAGNOSTIC / OPTIMIZATION - remove together with the rest of
    // the temporary diagnostic code once the disappearing/overlapping
    // subtitle text issue is fully tracked down. Confirmed via the debug
    // log to be the cause of an actual freeze (not just a visual glitch):
    // PaintRange used to create a brand new TBitmap for the "Clock
    // synchro" icon on every single repaint. Each IconIndex's bitmap is
    // now created and loaded only once and reused - see PaintRange.
    FIconBitmapCache : array of TBitmap;
    // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. Shared
    // circuit-breaker state for the min-blank and scene-change overlay
    // caches - see OVERLAY_CACHE_FAILURE_BURST_THRESHOLD.
    FOverlayCacheFailureCount : Integer;
    FOverlayCacheFailureWindowStart : Cardinal;
    FOverlayCacheCooldownUntil : Cardinal;

    procedure DrawAlphaRect(ACanvas : TCanvas; t1, t2 : Integer; y1, y2 : Integer);
    // TEMP DIAGNOSTIC / OPTIMIZATION - remove together with the rest of
    // the temporary diagnostic code once the disappearing/overlapping
    // subtitle text issue is fully tracked down.
    function OverlayCacheInCooldown : Boolean;
    procedure RegisterOverlayCacheFailure;
    procedure PaintMinimumBlankSlot(ACanvas : TCanvas; t1, t2, y1, y2 : Integer;
      var CacheBitmap : TGPBitmap; var CacheX1, CacheY1, CacheX2, CacheY2 : Integer;
      var CacheValid : Boolean; var CacheLastRebuildTick : Cardinal);
    procedure PaintWavOnCanvas(ACanvas : TCanvas; TryOptimize : Boolean);
    procedure PaintOnCanvas(ACanvas : TCanvas);
    procedure PaintRulerOnCanvas(ACanvas : TCanvas);
    procedure PaintAlternateWavColor(ACanvas : TCanvas; x1, x2 : Integer);
    procedure PaintSceneChange(ACanvas : TCanvas; ARangeList : TRangeList; rangeTop, rangeBottom, BandIndex : Integer);
    function GetSceneChangeFilterSignature(ARangeList : TRangeList) : string;
    procedure PaintMinimumBlank(ACanvas : TCanvas; rangeTop, rangeBottom : Integer);
    procedure PaintRange(ACanvas : TCanvas; ARangeList : TRangeList;
      rangeTop, rangeBottom : Integer; DrawTopHLine, DrawBottomHLine : Boolean);
    procedure PaintSelection(ACanvas : TCanvas);
    procedure PaintCursor(ACanvas : TCanvas);
    procedure PaintPlayCursor(ACanvas : TCanvas);
    function GetDisplayRangeListAt(y : Integer) : TRangeList;

    procedure CreatePeakTab(WAVFile : TWAVFile);
    function NormalizePeakTab(NormFactor : Double) : Boolean;
    function PixelToTime(const Pixel : Integer) : Integer;
    function TimeToPixel(const Time : Integer) : Integer;
    procedure SetScrollBar(Value : TMiniScrollBar);
    procedure OnScrollBarChange(Sender: TObject);
    function GetPositionMs : Integer;
    procedure InternalOnStopPlaying(Sender : TObject);
    procedure OnUpdateCursor(Sender : TObject);
    // TEMP DIAGNOSTIC - remove alongside the rest.
    procedure OnResourceJumpTimer(Sender : TObject);

    procedure SetSelectedRange(Value : TRange);
    procedure SetSelectedRangeEx(Value : TRange; UpdateDisplay : Boolean = True);
    procedure SetPlayCursorPos(NewPos : Integer);
    procedure SetAutoScroll(const Value : Boolean);
    procedure SetAutoScrollInternal(const Value : Boolean);
    procedure RestoreAutoScroll;
    procedure SetVerticalScaling(Value : Integer);
    procedure ChangeVerticalScaling(Value : Integer; FromWheel : Boolean);
    function CheckSubtitleForDynamicSelection(Range : TRange;
      CursorPosMs, RangeSelWindow : Integer; X,Y : Integer; ARangeList : TRangeList) : Boolean;

    procedure MouseDownSSA(Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; var UpdateFlags : TUpdateViewFlags; ARangeList : TRangeList);
    procedure MouseDownCoolEdit(Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer; var UpdateFlags : TUpdateViewFlags; ARangeList : TRangeList);

    function GetWavCanvasHeight : Integer;
    function IsFilteredSceneChange(SceneChange : Integer; ARangeList : TRangeList) : Boolean;

    function SetMinBlankOnIdx(Idx : Integer; ARangeList : TRangeList) : Boolean;
    function SetMinBlankAt(TimeMs : Integer; ARangeList : TRangeList) : Boolean;

    function FindSnappingPoint(PosMs : Integer; ARangeList : TRangeList) : Integer;
    function FindCorrectedSnappingPoint(PosMs : Integer; ARangeList : TRangeList) : Integer;

    procedure SetLengthMs(LenghtMs : Integer);

  protected
    procedure DblClick; override;
    procedure DoContextPopup(MousePos: TPoint; var Handled: Boolean); override;
    function DoMouseWheelUp(Shift: TShiftState; MousePos: TPoint): Boolean; override;
    function DoMouseWheelDown(Shift: TShiftState; MousePos: TPoint): Boolean; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    // FIX: if Windows cancels the mouse mode mid-drag (e.g. a modal dialog
    // pops up, the app loses focus, etc.), it sends CM_CANCELMODE instead
    // of the usual button-up message -- MouseUp is never called at all in
    // that case, so without this handler the cursor clip set during a
    // karaoke-edge drag (ClipCursor in MouseDownCoolEdit/MouseDownSSA)
    // and the mouse capture would both be left stuck permanently, with no
    // remaining code path able to release them.
    procedure CMCancelMode(var Msg: TMessage); message CM_CANCELMODE;
    procedure WM_EraseBKGND(var Msg: TWMEraseBkgnd); message WM_ERASEBKGND;
    // FIX: setting Cursor := crArrow directly on FScrollBar (a
    // TGraphicControl, see MiniScrollBarUnit.pas) had no effect --
    // whatever WM_SETCURSOR handling is happening here isn't picking up
    // a child graphic control's own Cursor property the way it normally
    // would for a windowed child. Handling it explicitly here instead:
    // if the mouse is within FScrollBar's bounds, force a plain arrow
    // and mark the message handled, bypassing whatever default cursor
    // logic would otherwise apply to the rest of the waveform.
    procedure WMSetCursor(var Msg: TWMSetCursor); message WM_SETCURSOR;
    procedure Paint; override;
    procedure Resize; override;

  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function LoadWAV(filename : WideString) : Boolean;
    procedure Close;
    function GetCursorPos : Integer;
    procedure SetCursorPos(NewPos : Integer);
    function GetPlayCursorPos : Integer;
    function AddRange(NewRange : TRange; UpdateDisplay : Boolean = True) : Integer;
    procedure ZoomRange(const Range : TRange); overload;
    procedure ZoomRange(const Start, Stop : Integer); overload;
    procedure ZoomCenteredOn(const Center, PageSize : Integer);
    procedure ZoomAll;
    procedure ZoomIn;
    procedure ZoomOut;
    procedure ZoomAndSelectRange(const Range : TRange);
    procedure SetPageSizeMs(NewPageSize : Integer);
    procedure SetPositionMs(NewPosition : Integer);
    procedure DeleteRangeAt(const Pos : Integer; const UpdateDisplay : Boolean = True);
    procedure DeleteRangeAtIdx(const Idx : Integer; const UpdateDisplay : Boolean = True);

    procedure PlayRange(const Range : TRange; const Loop : Boolean = False); overload;
    procedure PlayRange(const Start, Stop : Integer; const Loop : Boolean = False); overload;
    procedure Pause;
    procedure UpdatePlayRange(const Start, Stop : Integer);
    procedure Stop;
    function SelectionIsEmpty : Boolean;
    procedure UpdateView(UpdateViewFlags : TUpdateViewFlags; Immediate : Boolean = True);
    procedure InvalidateWavAreaOnly;
    procedure RepaintWavAreaOnly;
    function RedirectedMousewheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint) : Boolean;
    procedure SetRenderer(Renderer : TRenderer);
    procedure ClearSelection;
    function GetWAVAverageBytePerSecond : Integer;

    procedure SelectNextKaraoke;
    procedure SelectPreviousKaraoke;
    procedure SelecteKaraoke(Range : TRange; Index : Integer);

    procedure Scroll(ViewPercent : Integer);
    procedure SetSceneChangeList(SceneChangeList : TIntegerDynArray);

    procedure ClearRangeList;
    procedure ClearRangeListVO;

    procedure DetectSilentZone(List : TList; Threshold : Integer;
      WinSizeMS : Integer);

    procedure ClearPeakData;
    function IsPeakDataLoaded : Boolean;
    procedure ShowVO(Show : Boolean);
    procedure ShiftPeakData(moveforward:boolean);

    property RangeList : TRangeList read FRangeList;
    property RangeListVO : TRangeList read FRangeListVO;
    property SelectedRange : TRange read FSelectedRange write SetSelectedRange;
    property Selection : TRange read FSelection;
    property KaraokeSelectedIndex : Integer read FSelectedKaraokeIndex;
    property KaraokeSelectedRange : TRange read FSelectedKaraokeRange;

    procedure UpdateColors;
    procedure InvalidateOverlayCaches;

  published
    { Published declarations }
    property OnCursorChange : TNotifyEvent read FOnCursorChange write FOnCursorChange;
    property OnPlayCursorChange : TNotifyEvent read FOnPlayCursorChange write FOnPlayCursorChange;
    property OnSelectionChange : TNotifyEvent read FOnSelectionChange write FOnSelectionChange;
    property OnViewChange : TNotifyEvent read FOnViewChange write FOnViewChange;
    property OnSelectedRange : TSelectedRangeEvent read FOnSelectedRange write FOnSelectedRange;
    property OnSelectedRangeChange : TNotifyEvent read FOnSelectedRangeChange write FOnSelectedRangeChange;
    property OnSelectedRangeChanged : TSubtitleChangedEvent read FOnSelectedRangeChanged write FOnSelectedRangeChanged;
    property OnPeakFileCreation : TPeakFileCreationEvent read FOnPeakFileCreation write FOnPeakFileCreation;
    property OnAutoScrollChange : TNotifyEvent read FOnAutoScrollChange write FOnAutoScrollChange;
    property OnStartPlaying : TNotifyEvent read FOnStartPlaying write FOnStartPlaying;
    property OnStopPlaying : TNotifyEvent read FOnStopPlaying write FOnStopPlaying;
    property OnKaraokeChange : TNotifyEvent read FOnKaraokeChange write FOnKaraokeChange;
    property OnKaraokeChanged : TKaraokeTimeChangedEvent read FOnKaraokeChanged write FOnKaraokeChanged;
    property OnSelectedKaraokeRange : TSelectedKaraokeRangeEvent read FOnSelectedKaraokeRange write FOnSelectedKaraokeRange;
    property OnCustomDrawRange : TCustomDrawRange read FOnCustomDrawRange write FOnCustomDrawRange;
    property OnRangeStartDblClick : TRangeTimeStampDblClickEvent read FOnRangeStartDblClick write FOnRangeStartDblClick;
    property OnRangeStopDblClick : TRangeTimeStampDblClickEvent read FOnRangeStopDblClick write FOnRangeStopDblClick;
    // FIX (0.9.5): the vertical zoom changed with the mouse wheel
    property OnVerticalScalingWheel : TNotifyEvent read FOnVerticalScalingWheel write FOnVerticalScalingWheel;

    property Align;
    property Anchors;
    property AutoScrolling : Boolean read FAutoScrolling write SetAutoScroll;
    property IsPlaying : Boolean read FIsPlaying;
    property Enabled;
    property Length : Integer read FLengthMs write SetLengthMs;
    property EnableMouseAntiOverlapping : Boolean read FEnableMouseAntiOverlapping write FEnableMouseAntiOverlapping;
    property MinimumBlank : Integer read FMinimumBlank write FMinimumBlank;
    property PageSize : Integer read FPageSizeMs;
    property PopupMenu;
    property Position : Integer read FPositionMs;
    property SelMode : TSelectionMode read FSelMode write FSelMode default smCoolEdit;
    property VerticalScaling : Integer read FVerticalScaling write SetVerticalScaling;
    property Visible;
    property WheelTimeScroll : TMouseWheelModifier read FWheelTimeScroll write FWheelTimeScroll default mwmNone;
    property WheelVZoom : TMouseWheelModifier read FWheelVZoom write FWheelVZoom default mwmShift;
    property WheelHZoom : TMouseWheelModifier read FWheelHZoom write FWheelHZoom default mwmCtrl;
    property SceneChangeEnabled : Boolean read FSceneChangeEnabled write FSceneChangeEnabled;
    property SceneChangeStartOffset : Integer read FSceneChangeStartOffset write FSceneChangeStartOffset;
    property SceneChangeStopOffset : Integer read FSceneChangeStopOffset write FSceneChangeStopOffset;
    property SceneChangeFilterOffset : Integer read FSceneChangeFilterOffset write FSceneChangeFilterOffset;
    property ShowMinimumBlank : Boolean read FShowMinimumBlank write FShowMinimumBlank;
    property SnappingEnabled : Boolean read FSnappingEnabled write FSnappingEnabled;
    property RulerHeight : Integer read FDisplayRulerHeight; 
  end;

function CompareRanges(R1, R2: TRange): Integer;
function CompareRangesTotal(R1, R2: TRange): Integer;
procedure KaraSplit(const Text : WideString; var WordArray : TWideStringDynArray;
  var TimeArray : TIntegerDynArray);
procedure KaraSplit2(const Text : WideString; var WordArray : TWideStringDynArray;
  var TimeArray : TIntegerDynArray);

implementation

uses SysUtils, MiscToolsUnit, TntCompatUnit, VirtualTrees, VirtualTrees.Types, Main, SubStructUnit,
  Winapi.GDIPAPI;

// TEMP DIAGNOSTIC - forward declaration so DrawAlphaRect (below) can call
// this before its full body is reached further down in the file. Remove
// this line together with the rest of the temporary diagnostic code once
// the disappearing/overlapping subtitle text issue is fully tracked down.
procedure LogWavDiagnostic(const Msg : WideString); forward;
function GetCurrentGDICount : Cardinal; forward;
function GetCurrentUSERCount : Cardinal; forward;
function GetDesktopHeapSizeKB : Cardinal; forward;
function GetSecondsSinceAppStart : Integer; forward;

// TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. Used by the
// min-blank and scene-change overlay caches below: instead of requiring an
// exact on-screen position match to reuse a cached strip (which almost
// never holds during playback auto-scroll, forcing a fresh, fragile
// AlphaBlend/TBitmap.SetSize+CopyRect on nearly every frame), a cache up
// to this many ms old is reused as-is even if the position moved slightly.
// The visible cost is the overlay briefly trailing a few pixels behind
// during fast scroll - imperceptible - in exchange for far fewer of the
// GDI calls that were causing EOutOfResources during playback.
//
// FIX: set to 0 - i.e. the tolerance is now OFF (GetTickCount - tick is a
// Cardinal and can never be < 0), so a cached overlay is reused only when
// the position hasn't changed at all. The 100 ms tolerance made scene-change
// markers and min-blank zones visibly "jump" while scrolling with the mouse
// wheel: drawn at the old position for a moment while the waveform had
// already moved, then snapping to the right place (reported by a user; the
// old VSS Enhanced 1.2.33 never had it). EOutOfResources itself was solved
// for good by the move to GDI+ (TGPBitmap), so the tolerance is no longer
// needed. If resource problems ever come back, raising this value again
// restores the old behaviour.
const
  OVERLAY_CACHE_STALE_MS = 0;

// TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. Safety net
// for the case the overlay cache staleness tolerance above doesn't
// prevent: a dense burst of EOutOfResources failures (confirmed via the
// debug log to be capable of escalating into a full application freeze
// - the redraw retry loop kept hammering the same failing GDI calls,
// frame after frame, with no pause). If several failures happen in a
// short window, drawing of the affected overlay (min-blank / scene-change)
// is skipped entirely for a short cooldown, giving the system a chance
// to recover instead of continuing to retry. The visible cost is that
// overlay briefly disappearing for up to OVERLAY_CACHE_COOLDOWN_MS -
// annoying but harmless, instead of a frozen application.
const
  OVERLAY_CACHE_FAILURE_BURST_THRESHOLD = 5;
  OVERLAY_CACHE_FAILURE_BURST_WINDOW_MS = 500;
  OVERLAY_CACHE_COOLDOWN_MS = 1500;

// TEMP DIAGNOSTIC - remove alongside the rest. Declared here, ahead of
// GAppStartTime further down, because it's referenced directly (not just
// through a forward-declared function) inside UpdateView, which appears
// earlier in the file - a plain variable, unlike a forward-declared
// routine, must be declared before its first use.
var
  GLastHeapLogTime : TDateTime;

const
  //WAV_COLOR : TColor = $00A7F24A;
  //WAV_BACK_COLOR : TColor = clBlack;
  ZERO_LINE_COLOR : TColor = $00518B0A;
  //RANGE_COLOR_1 : TColor = $003333FF;
  //RANGE_COLOR_2 : TColor = $00FF8000;
  //RANGE_COLOR_NOT_EDITABLE : TColor = $00C0C0C0;
  RULER_BACK_COLOR : TColor = $00514741;
  RULER_TOP_BOTTOM_LINE_COLOR : TColor = $00BEB5AE;
  RULER_TEXT_COLOR : TColor = $00E0E0E0;
  RULER_TEXT_SHADOW_COLOR : TColor = clBlack;
  //CURSOR_COLOR : TColor = clYellow;
  DISABLED_BACK_COLOR : TColor = clGray;

var
  WAV_COLOR : TColor;
  WAV_BACK_COLOR : TColor;
  RANGE_COLOR_1 : TColor;
  RANGE_COLOR_2 : TColor;
  RANGE_COLOR_NOT_EDITABLE : TColor;
  CURSOR_COLOR : TColor;
  SC_COLOR : TColor;

// =============================================================================

procedure KaraSplit(const Text : WideString; var WordArray : TWideStringDynArray;
  var TimeArray : TIntegerDynArray);
var
  i, i1, i2 : integer;
  s : WideString;
begin
  SetLength(WordArray, 0);
  SetLength(TimeArray, 0);
  s := Text;
  while (Length(s) > 0) do
  begin
    i1 := Pos(WideString('{\k'), s);
    i2 := Pos(WideString('{\K'), s);
    if (i1 = 0) or (i2 = 0) then
      i := i1 + i2
    else
      i := Min(i1, i2);
    if (i > 0) then
    begin
      SetLength(WordArray, Length(WordArray)+1);
      WordArray[Length(WordArray)-1] := Copy(s, 1, i-1);
      Delete(s, 1, i-1);
      i := Pos('}', s);
      if(i > 0) then
      begin
        SetLength(TimeArray, Length(TimeArray)+1);
        TimeArray[Length(TimeArray)-1] := StrToIntDef(Copy(s, 4, i-4),0);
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

// ------

// include tag in text
procedure KaraSplit2(const Text : WideString; var WordArray : TWideStringDynArray;
  var TimeArray : TIntegerDynArray);
var
  i, i1, i2 : integer;
  s : WideString;
begin
  SetLength(WordArray, 0);
  SetLength(TimeArray, 0);
  s := Text;
  while (Length(s) > 0) do
  begin
    i1 := Pos(WideString('{\k'), s);
    i2 := Pos(WideString('{\K'), s);
    if (i1 = 0) or (i2 = 0) then
      i := i1 + i2
    else
      i := Min(i1, i2);
    if (i > 0) then
    begin
      SetLength(WordArray, Length(WordArray)+1);
      WordArray[Length(WordArray)-1] := Copy(s, 1, i + Length('{\k') - 1);
      Delete(s, 1, i + Length('{\k') - 1);
      i := Pos('}', s);
      if(i > 0) then
      begin
        SetLength(TimeArray, Length(TimeArray)+1);
        TimeArray[Length(TimeArray)-1] := StrToIntDef(Copy(s, 1, i-1),0);
        Delete(s, 1, i-1);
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

// =============================================================================

constructor TMinBlankInfo.Create;
begin
  inherited;
  Range := nil;
end;

function TMinBlankInfo.Exists : Boolean;
begin
  Result := Assigned(Range);
end;

function TMinBlankInfo.SetInfo(NewRange : TRange; NewPart : TMinBlankInfoPart) : Boolean;
begin
  Result := False;
  if (Range <> NewRange) then
  begin
    Range := NewRange;
    Result := True; // Changed
  end;
  if (Part <> NewPart) then
  begin
    Part := NewPart;
    Result := True; // Changed
  end;
end;

function TMinBlankInfo.GetStart(MinBlankTime : Integer): Integer;
begin
  if (Part = mbipStart) then
    Result := Range.StartTime - MinBlankTime
  else
    Result := Range.StopTime;
end;

function TMinBlankInfo.GetStop(MinBlankTime : Integer) : Integer;
begin
  if (Part = mbipStart) then
    Result := Range.StartTime
  else
    Result := Range.StopTime + MinBlankTime;
end;

function TMinBlankInfo.GetSnappingPoint(MinBlankTime : Integer) : Integer;
begin
  if (Part = mbipStart) then
    Result := GetStart(MinBlankTime)
  else
    Result := GetStop(MinBlankTime);
end;

// =============================================================================

procedure TRange.Assign(const Range : TRange);
var i : integer;
begin
  Self.StartTime := Range.StartTime;
  Self.StopTime := Range.StopTime;
  SetLength(Self.SubTime, Length(Range.SubTime));
  for i := Low(Range.SubTime) to High(Range.SubTime) do
  begin
    Self.SubTime[i] := Range.SubTime[i];
  end;
end;


procedure TRange.SaveToStream(Stream : TStream);
begin
  SaveToStreamInt(Stream, StartTime);
  SaveToStreamInt(Stream, StopTime);
end;

procedure TRange.LoadFromStream(Stream : TStream);
begin
  LoadFromStreamInt(Stream, StartTime);
  LoadFromStreamInt(Stream, StopTime);
end;

// -----------------------------------------------------------------------------

procedure TRange.AddSubTime(const NewTime : Integer);
var i, InsertIdx : integer;
begin
  // Search the insertion place
  InsertIdx := 0;
  while (InsertIdx < Length(SubTime)) do
  begin
    if(SubTime[InsertIdx] > NewTime) then
      Break;
    Inc(InsertIdx);
  end;
  // Make place for our new element
  SetLength(SubTime, Length(SubTime)+1);
  // Move elements
  for i:=Length(SubTime)-2 downto InsertIdx do
  begin
    SubTime[i+1] := SubTime[i];
  end;
  // Insert new one
  SubTime[InsertIdx] := NewTime;
end;

// -----------------------------------------------------------------------------

procedure TRange.ClearSubTimes;
begin
  SetLength(SubTime,0);
end;

// -----------------------------------------------------------------------------

procedure TRange.DelSubTimeAt(const Idx : Integer);
var i : Integer;
begin
  // Move elements
  for i:=Idx to Length(SubTime)-2 do
  begin
    SubTime[i] := SubTime[i+1];
  end;
  // Trunc array
  SetLength(SubTime, Length(SubTime)-1);
end;

// -----------------------------------------------------------------------------

function TRange.GetSubTimeRange(const PosMS : Integer; Range : TRange) : Integer;
var i, KStart, KStop : Integer;
begin
  Result := -1;
  if(Length(SubTime) <= 0) or (PosMS < StartTime) or (PosMS > StopTime) then
    Exit;

  KStart := -1;
  KStop := -1;
  for i:=0 to Length(SubTime)-1 do
  begin
    if(PosMS < SubTime[i]) then
    begin
      Result := i;
      if (i > 0) then
        KStart := SubTime[i-1]
      else
        KStart := StartTime;
      KStop := SubTime[i];
      Break;
    end;
  end;
  if (KStart = -1) then
  begin
    Result := Length(SubTime);
    KStart := SubTime[Length(SubTime)-1];
    KStop := StopTime;
  end;
  if Assigned(Range) then
  begin
    Range.StartTime := KStart;
    Range.StopTime := KStop;
  end;
end;

// -----------------------------------------------------------------------------

procedure TRange.GetSubTimeRangeAt(const Idx : Integer; Range : TRange);
begin
  // Return Index of the range,
  // For example :
  // - GetSubTimeRangeAt(0,...) -> [StartTime, SubTime[0]]
  // - GetSubTimeRangeAt(1,...) -> [SubTime[0], SubTime[1]]
  // - GetSubTimeRangeAt(n,...) -> [SubTime[n-1], StopTime] (n = Length(SubTime))

  if (Length(SubTime) <= 0) or (Idx < 0) or (Idx > Length(SubTime)) then
    Exit;

  if (Idx = 0) then
  begin
    Range.StartTime := StartTime;
    Range.StopTime := SubTime[0];
  end
  else if (Idx = Length(SubTime)) then
  begin
    Range.StartTime := SubTime[Idx-1];
    Range.StopTime := StopTime;
  end
  else
  begin
    Range.StartTime := SubTime[Idx-1];
    Range.StopTime := SubTime[Idx];
  end;
end;

// -----------------------------------------------------------------------------

// TODO : move this in another class

function TRange.UpdateSubTimeFromText(const Text : WideString) : Boolean;
var
  WordArray : TWideStringDynArray;
  KTimeArray : TIntegerDynArray;
  AbsTimeArray : TIntegerDynArray;
  AccuTime : Integer;
  i : Integer;
  AreTimesDifferent : Boolean;
begin
  // Parse text
  KaraSplit(Text, WordArray, KTimeArray);

  if Length(KTimeArray) = 0 then
  begin
    if Length(SubTime) > 0 then
    begin
      ClearSubTimes;
      Result := True;
    end
    else
      Result := True;
    Exit;
  end;

  // Convert \k time (we forget last time)
  SetLength(AbsTimeArray, Length(KTimeArray)-1);
  AccuTime := StartTime;
  for i:=0 to Length(KTimeArray)-2 do
  begin
    AccuTime := AccuTime + (KTimeArray[i] * 10);
    AbsTimeArray[i] := AccuTime;
  end;

  // Compare times array
  AreTimesDifferent := False;
  if (Length(AbsTimeArray) <> Length(SubTime)) then
  begin
    // Length mismatch
    AreTimesDifferent := True;
  end
  else
  begin
    i := 0;
    while (i < Length(AbsTimeArray)) do
    begin
      if (AbsTimeArray[i] <> SubTime[i]) then
      begin
        AreTimesDifferent := True;
        Break;
      end;
      Inc(i);
    end;
  end;

  if (AreTimesDifferent = True) then
  begin
    // Update array
    SetLength(SubTime, Length(AbsTimeArray));
    for i:=0 to Length(AbsTimeArray)-1 do
      SubTime[i] := AbsTimeArray[i];
  end;

  Result := AreTimesDifferent;
end;

function TRange.SetTimes(Start, Stop : Integer) : Boolean; // Return true if changed
begin
  Result := False;
  if (Self.StartTime <> Start) then
  begin
    Self.StartTime := Start;
    Result := True;
  end;
  if (Self.StopTime <> Stop) then
  begin
    Self.StopTime := Stop;
    Result := True;
  end;
end;

function TRange.ToString : string;
begin
  Result := Format('[%d,%d]', [StartTime, StopTime]);
end;

function TRange.GetDuration : Integer;
begin
  Result := StopTime - StartTime;
end;

function TRange.GetMiddle : Integer;
begin
  Result := StartTime + (GetDuration div 2);
end;

// =============================================================================

function TRangeFactory.CreateRange : TRange;
begin
  Result := TRange.Create;
end;

//------------------------------------------------------------------------------

function TRangeFactory.CreateRangeSS(Start, Stop : Integer) : TRange;
begin
  Result := CreateRange;
  if (Start <= Stop) then
  begin
    Result.StartTime := Start;
    Result.StopTime := Stop;
  end
  else
  begin
    Result.StartTime := Stop;
    Result.StopTime := Start;
  end;
end;

// =============================================================================

constructor TRangeList.Create;
begin
  FList := TList.Create;
  FEditable := True;
end;

//------------------------------------------------------------------------------

destructor TRangeList.Destroy;
begin
  Clear;
  FList.Free;
  inherited;
end;

//------------------------------------------------------------------------------

function TRangeList.Add(const Range : TRange) : Integer;
begin
  Result := FindInsertPos(Range);
  FList.Insert(Result, Range);
end;

//------------------------------------------------------------------------------

function TRangeList.AddAndReturnSibling(const Range : TRange) : TRange;
var InsertPos : Integer;
begin
  InsertPos := FindInsertPos(Range);
  if(InsertPos >= 0) and (InsertPos < FList.Count) then
    Result := FList[InsertPos]
  else
    Result := nil;
  FList.Insert(InsertPos,Range);
end;

//------------------------------------------------------------------------------

procedure TRangeList.AddAtEnd(const Range : TRange);
begin
  FList.Add(Range);
end;

//------------------------------------------------------------------------------

function TRangeList.GetCount : Integer;
begin
  Result := FList.Count;
end;

//------------------------------------------------------------------------------

function CompareRanges(R1, R2: TRange): Integer;
begin
  if not Assigned(R1) or not Assigned(R2) then
  begin
    Result := 0;
    Exit;
  end;
  if R1.StartTime < R2.StartTime then
    Result := 1
  else if R1.StartTime > R2.StartTime then
    Result := -1
  else
  begin
    if R1.StopTime < R2.StopTime then
      Result := 1
    else if R1.StopTime > R2.StopTime then
      Result := -1
    else
      Result := 0
  end;
end;

//------------------------------------------------------------------------------

// FIX (fork): total order for the full sorts. Two subtitles with exactly the
// same start and stop compared equal, and the range list (TList.Sort,
// quicksort) and the subtitle list (VirtualStringTree.Sort) could then put
// them in a different order. Everything that uses Node.Index as a range list
// index (set time, undo, ...) then acted on the other subtitle. Ties are now
// broken by object address, the same way in both sorts. The binary searches
// (FindInsertPos) still use CompareRanges.
function CompareRangesTotal(R1, R2: TRange): Integer;
begin
  Result := CompareRanges(R1,R2);
  if (Result = 0) and Assigned(R1) and Assigned(R2) and (R1 <> R2) then
  begin
    if NativeUInt(R1) < NativeUInt(R2) then
      Result := 1
    else
      Result := -1;
  end;
end;

function CompareRangesFullsort(R1, R2: TRange): Integer;
begin
  Result := -CompareRangesTotal(R1,R2);
end;

//------------------------------------------------------------------------------

function TRangeList.FindInsertPos(const Range : TRange) : Integer;
var Min,Mid,Max : integer;
    RangeCursor : TRange;
    CompareResult : Integer;
begin
  Min := 0;
  Max := FList.Count-1;
  Mid := (Max+Min) div 2;

  while (Min <= Max) do
  begin
    RangeCursor := TRange(FList[Mid]);
    CompareResult := CompareRanges(RangeCursor,Range);
    if CompareResult = 1 then // RangeCursor < Range
      Min := Mid+1
    else if CompareResult = -1 then // RangeCursor > Range
      Max := Mid-1
    else // r = Range
    begin
      Result := Mid;
      Exit;
    end;
    Mid := (Max+Min) div 2;
  end;
  
  Result := Min;
end;

//------------------------------------------------------------------------------

function TRangeList.FindInsertPos(const Start,Stop : Integer) : Integer;
var Range : TRange;
begin
  Range := TRange.Create;
  Range.StartTime := Start;
  if Stop = -1 then
    Range.StopTime := Start + 1
  else
    Range.StopTime := Stop;
  Result := FindInsertPos(Range);
  Range.Free;
end;

//------------------------------------------------------------------------------

function TRangeList.GetRangeIdxAt(const PosMs : Integer) : Integer;
var r : TRange;
    i : Integer;
begin
  Result := -1;
  if FList.Count = 0 then
    Exit;
  i := FindInsertPos(PosMs, -1);
  Constrain(i, 0, FList.Count-1);
  while (i >= 0) do
  begin
    r := FList[i];
    if (r.StartTime <= PosMs) and (r.StopTime >= PosMs) then
    begin
      Result := i;
      Exit;
    end;
    Dec(i);
  end;
end;

//------------------------------------------------------------------------------

function TRangeList.GetItem(const Index: Integer): TRange;
begin
  Result := TRange(FList.Items[Index]);
end;

//------------------------------------------------------------------------------

procedure TRangeList.FullSort;
begin
  FList.Sort(@CompareRangesFullsort);
end;

//------------------------------------------------------------------------------

procedure TRangeList.Delete(const Index : Integer);
var Range : TRange; 
begin
  if (Index >= 0) and (Index < FList.Count) then
  begin
    Range := FList[Index];
    FList.Delete(Index);
    Range.Free;
  end;
end;

//------------------------------------------------------------------------------

function TRangeList.IndexOf(const Range : TRange) : Integer;
begin
  Result := FList.IndexOf(Range);
end;

//------------------------------------------------------------------------------

procedure TRangeList.Move(const CurIndex, NewIndex: Integer);
begin
  FList.Move(CurIndex, NewIndex);
end;

//------------------------------------------------------------------------------

procedure TRangeList.Clear;
var i : Integer;
begin
  for i:=0 to FList.Count-1 do
  begin
    TRange(FList[i]).Free;
  end;
  FList.Clear;
end;

//------------------------------------------------------------------------------

function TRangeList.FindFirstRangeAt(const PosMs : Integer; const ExpandBy : Integer) : TRange;
begin
  if FList.Count = 0 then
  begin
    Result := nil;
    Exit;
  end;
  FSearchStartAt := PosMs;
  FSearchExpandBy := ExpandBy;
  FSearchIdx := FindInsertPos(FSearchStartAt - FSearchExpandBy, -1);
  Constrain(FSearchIdx, 0, FList.Count-1);
  while (FSearchIdx > 0) and
        (TRange(FList[FSearchIdx]).StopTime > (FSearchStartAt + FSearchExpandBy)) do
  begin
    Dec(FSearchIdx);
  end;
  Result := FindNextRange;
end;

//------------------------------------------------------------------------------

function TRangeList.FindNextRange : TRange;
var Range : TRange;
begin
  Result := nil;
  while (FSearchIdx >= 0) and (FSearchIdx < FList.Count) do
  begin
    Range := FList[FSearchIdx];
    Inc(FSearchIdx);
    if((Range.StartTime - FSearchExpandBy) > FSearchStartAt) then
      Exit
    else if ((Range.StartTime - FSearchExpandBy) <= FSearchStartAt) and
            ((Range.StopTime + FSearchExpandBy) >= FSearchStartAt) then
    begin
      Result := Range;
      Exit;
    end;
  end;
end;

// =============================================================================

constructor TWAVDisplayer.Create(AOwner: TComponent);
var MiniSB : TMiniScrollBar;
    i : Integer;
begin
  inherited Create(AOwner);
  BevelInner := bvNone;
  BevelOuter := bvNone;
  DoubleBuffered := True;

  TabStop := True;
  FSelectionOrigin := -1;
  FScrollOrigin := -1;  
  FDynamicEditMode := demNone;
  FDynamicSelRange := nil;
  FDynamicSelRangeOld := nil;
  FSelectedKaraokeIndex := -1;
  FSelectedKaraokeRange := nil;
  FMouseIsDown := False;
  FMinSelTime := -1;
  FMaxSelTime := -1;

  FRenderer := nil;
  
  FOffscreen := TBitmap.Create;
  FOffscreen.PixelFormat := pf32bit; // for faster drawing
  FOffscreenWAV := TBitmap.Create;
  FOffscreenWAV.PixelFormat := pf32bit; // for faster drawing

  FRangeList := TRangeList.Create;
  FRangeListVO := TRangeList.Create;
  FRangeListVO.Editable := False;
  FDisplayRangeLists := TList.Create;
  FDisplayRangeLists.Add(FRangeList);
  FSelection := TRange.Create;
  FSelection.StartTime := 0;
  FSelection.StopTime := 0;
  FNeedToSortSelectedSub := False;

  FLengthMs := 0;
  FSceneChangeStartOffset := 130;
  FSceneChangeStopOffset := 130;
  FSceneChangeFilterOffset := 250;
  FSceneChangeEnabled := True;
  FMinimumBlank := 1;
  FShowMinimumBlank := True;
  FMinBlankInfo1 := TMinBlankInfo.Create;
  FMinBlankInfo2 := TMinBlankInfo.Create;
  // TEMP DIAGNOSTIC / OPTIMIZATION - remove together with the rest of the
  // temporary diagnostic code once the disappearing/overlapping subtitle
  // text issue is fully tracked down. These small cache bitmaps let
  // PaintMinimumBlank reuse a previously alpha-blended result via a cheap
  // BitBlt instead of calling the (apparently fragile) AlphaBlend again
  // on every single mouse-move redraw while dragging near a neighbour.
  // GDI+ (TGPBitmap): created here at a throwaway 1x1 placeholder size -
  // the real size is only known once PaintMinimumBlankSlot/PaintSceneChange
  // first actually rebuild the cache, which replaces this placeholder with
  // a properly sized one (a TGPBitmap can't be resized in place).
  FMinBlank1CacheBitmap := TGPBitmap.Create(1, 1, PixelFormat32bppRGB);
  FMinBlank1CacheValid := False;
  FMinBlank2CacheBitmap := TGPBitmap.Create(1, 1, PixelFormat32bppRGB);
  FMinBlank2CacheValid := False;
  for i := 0 to 3 do
  begin
    FSceneChangeStripCache[i].Bitmap := TGPBitmap.Create(1, 1, PixelFormat32bppRGB);
    FSceneChangeStripCache[i].Valid := False;
  end;
  FSnappingEnabled := True;
  FEnableMouseAntiOverlapping := False;
  
  FUpdateCursorTimer := TTimer.Create(nil);
  FUpdateCursorTimer.Enabled := False;
  FUpdateCursorTimer.Interval := 30; // was 40, then 20 - settled on 30 for smoother cursor motion
  FUpdateCursorTimer.OnTimer := OnUpdateCursor;

  // TEMP DIAGNOSTIC - remove alongside the rest, once the disappearing/
  // overlapping subtitle text issue is fully tracked down. One line per
  // app start, with the full date (the rest of the log only has hh:nn:ss)
  // so session length and "how many hours of continuous work before it
  // needed a restart" can be read directly off the log.
  LogWavDiagnostic('=== APP START ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + ' ===');

  // TEMP DIAGNOSTIC - remove alongside the rest, once the disappearing/
  // overlapping subtitle text issue is fully tracked down. Independent of
  // any WAV activity, so it keeps watching even while the person is just
  // translating text with the WAV display sitting idle.
  FLastCheckedGDI := GetCurrentGDICount;
  FLastCheckedUSER := GetCurrentUSERCount;
  FResourceJumpTimer := TTimer.Create(nil);
  FResourceJumpTimer.Enabled := True;
  FResourceJumpTimer.Interval := 1000;
  FResourceJumpTimer.OnTimer := OnResourceJumpTimer;

  FIsPlaying := False;
  FPeakDataLoaded := False;
  FVerticalScaling := 100;
  FDisplayRuler := True;
  FDisplayRulerHeight := 20;

  FWheelTimeScroll := mwmNone;
  FWheelVZoom := mwmShift;
  FWheelHZoom := mwmCtrl;

  MiniSB := TMiniScrollBar.Create(Self);
  MiniSB.Parent := Self;
  MiniSB.Height := 12;
  MiniSB.Align := alBottom;
  SetScrollBar(MiniSB);

end;

//------------------------------------------------------------------------------

destructor TWAVDisplayer.Destroy;
var i : Integer;
begin
  FPeakTab := nil;
  FUpdateCursorTimer.Enabled := False;
  FUpdateCursorTimer.Free;
  // TEMP DIAGNOSTIC - remove alongside the rest.
  FResourceJumpTimer.Enabled := False;
  FResourceJumpTimer.Free;
  FSelection.Free;
  FRangeList.Free;
  FRangeListVO.Free;
  FDisplayRangeLists.Free;
  FOffscreenWAV.Free;
  FOffscreen.Free;
  FMinBlankInfo1.Free;
  FMinBlankInfo2.Free;
  FMinBlank1CacheBitmap.Free;
  FMinBlank2CacheBitmap.Free;
  for i := 0 to 3 do
    FSceneChangeStripCache[i].Bitmap.Free;
  // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest.
  for i := 0 to System.Length(FIconBitmapCache) - 1 do
    FIconBitmapCache[i].Free;

  inherited;
end;

//------------------------------------------------------------------------------

// FIX: the cached scene-change strips and minimum-blank indicators (see
// PaintSceneChange / PaintMinimumBlankSlot) only notice changes of
// position, zoom, size and subtitle times. Colours, scene-change offsets
// and the minimum blank - all changed at once by a preset, or by OK in
// Preferences - were not noticed, so the old look stayed on screen until
// the waveform was scrolled (reported by a user). This marks them all
// stale, so the next paint rebuilds them; nothing else is touched.
procedure TWAVDisplayer.InvalidateOverlayCaches;
var i : Integer;
begin
  FMinBlank1CacheValid := False;
  FMinBlank2CacheValid := False;
  for i := Low(FSceneChangeStripCache) to High(FSceneChangeStripCache) do
    FSceneChangeStripCache[i].Valid := False;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.UpdateColors;
begin
  // The cached strips also hold the old colours - see InvalidateOverlayCaches.
  InvalidateOverlayCaches;
  WAV_COLOR := MainForm.ConfigObject.WavColors.WAV_COLOR;
  WAV_BACK_COLOR := MainForm.ConfigObject.WavColors.WAV_BACK_COLOR;
  RANGE_COLOR_1 := MainForm.ConfigObject.WavColors.RANGE_COLOR_1;
  RANGE_COLOR_2 := MainForm.ConfigObject.WavColors.RANGE_COLOR_2;
  RANGE_COLOR_NOT_EDITABLE := MainForm.ConfigObject.WavColors.RANGE_COLOR_NOT_EDITABLE;
  CURSOR_COLOR := MainForm.ConfigObject.WavColors.CURSOR_COLOR;
  SC_COLOR := MainForm.ConfigObject.WavColors.SC_COLOR;
  Self.UpdateView([uvfPageSize]);
end;
 
//------------------------------------------------------------------------------

procedure TWAVDisplayer.WM_EraseBKGND(var Msg: TWMEraseBkgnd);
begin
  Msg.Result := 1;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.WMSetCursor(var Msg: TWMSetCursor);
var P : TPoint;
begin
  if Assigned(FScrollBar) then
  begin
    Windows.GetCursorPos(P);
    P := ScreenToClient(P);
    if PtInRect(FScrollBar.BoundsRect, P) then
    begin
      Windows.SetCursor(Screen.Cursors[crArrow]);
      Msg.Result := 1;
      Exit;
    end;
  end;
  inherited;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintWavOnCanvas(ACanvas : TCanvas; TryOptimize : Boolean);
var x, y1, y2 : Integer;
    x1_update, x2_update, x_optim : Integer;
    x_scaled : Cardinal;
    PeaksPerPixelScaled : Double;
    StartPositionInPeaks : Double;
    Middle : Integer;
    i : Integer;
    PeakMax, PeakMin : Integer;
    Rect : TRect;
    RectHeight : Integer;
begin
  if (not FPeakDataLoaded) then
  begin
    // Paint whole background only
    ACanvas.Brush.Color := WAV_BACK_COLOR;
    ACanvas.FillRect(ClientRect);
    Exit;
  end;

  PeaksPerPixelScaled := (((FPageSizeMs / 1000.0) * FWavFormat.nSamplesPerSec) / FSamplesPerPeak) / Width;
  StartPositionInPeaks := ((FPositionMs / 1000.0) * FWavFormat.nSamplesPerSec) / FSamplesPerPeak;

  x1_update := 0;
  x2_update := Width;

  if TryOptimize and (FOldPageSizeMs = FPageSizeMs) then
  begin
    // Calculate intersection between old and new view, and update only the new part
    if (FPositionMs > FOldPositionMs) then
    begin
      x_optim := TimeToPixel(FPositionMs - FOldPositionMs);
      x2_update := Width;
      x1_update := x2_update - x_optim;
      Constrain(x1_update, 0, Width);
      if (x1_update <> 0) then
        BitBlt(ACanvas.Handle, 0, 0, x1_update, Height,
          ACanvas.Handle, x_optim, 0, SRCCOPY);
    end
    else
    begin
      x_optim := TimeToPixel(FOldPositionMs - FPositionMs);
      x1_update := 0;
      x2_update := x_optim;
      Constrain(x2_update, 0, Width);
      if (x2_update <> Width) then
        BitBlt(ACanvas.Handle, x_optim, 0, Width-x_optim, Height,
          ACanvas.Handle, 0, 0, SRCCOPY);
    end;
  end;

  Rect := ClientRect;
  Rect.Left := x1_update;
  Rect.Right := x2_update;
  Rect.Bottom := Rect.Bottom - FScrollBar.Height;
  if FDisplayRuler then
    Rect.Bottom := Rect.Bottom - FDisplayRulerHeight;

  RectHeight := Rect.Bottom - Rect.Top;
  Middle := Rect.Top + (RectHeight div 2);

  // Back
  ACanvas.Brush.Color := WAV_BACK_COLOR;
  ACanvas.FillRect(Rect);

  // Wave
  ACanvas.Pen.Color := WAV_COLOR;
  ACanvas.Pen.Style := psSolid;
  ACanvas.Pen.Mode := pmCopy;

  // TODO : when using huge zoom, use wav data directly if available
  {if (PeaksPerPixelScaled < 1.0) then
  begin

  end;}

  for x:=x1_update to x2_update do
  begin
    x_scaled := Round((x * PeaksPerPixelScaled) + StartPositionInPeaks);

    //assert(x_scaled < FPeakTabSize);
    if (x_scaled >= FPeakTabSize) then
      x_scaled := FPeakTabSize - 1;

    // calculate peak from x_scaled to next x_scaled
    PeakMax := FPeakTab[x_scaled].Max;
    PeakMin := FPeakTab[x_scaled].Min;
    for i:= x_scaled+1 to Min(Round(((x+1)*PeaksPerPixelScaled)+StartPositionInPeaks),FPeakTabSize)-1 do
    begin
      if FPeakTab[i].Max > PeakMax then
        PeakMax := FPeakTab[i].Max;
      if FPeakTab[i].Min < PeakMin then
        PeakMin := FPeakTab[i].Min;
    end;

    y1 := Round((((PeakMax * FVerticalScaling) / 100) * RectHeight) / 65536);
    y2 := Round((((PeakMin * FVerticalScaling) / 100) * RectHeight) / 65536);

    ACanvas.MoveTo(x, Middle-y1);
    ACanvas.LineTo(x, Middle-y2);
  end;

  // 0 line
  ACanvas.Pen.Color := ZERO_LINE_COLOR;
  ACanvas.MoveTo(0, Middle);
  ACanvas.LineTo(Width, Middle);

  PaintAlternateWavColor(ACanvas, x1_update, x2_update);
end;


//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintAlternateWavColor(ACanvas : TCanvas; x1, x2 : Integer);
type
   pRGBQuadArray = ^TRGBQuadArray;
   TRGBQuadArray = array[Word] of TRGBQuad;
var i, CanvasHeight, y1, y2 : Integer;
    SubCanvasHeight : Double;
    Row : pRGBQuadArray;
    line, pixel : Cardinal;
    WAVColorRGB : Integer;
const NewColor : TRGBQuad = (rgbBlue: 88; rgbGreen: 127; rgbRed: 39; rgbReserved: 0);
begin
  CanvasHeight := GetWavCanvasHeight;
  SubCanvasHeight := CanvasHeight / FDisplayRangeLists.Count;
  WAVColorRGB := ((WAV_COLOR and $000000FF) shl 16) or
    ((WAV_COLOR and $0000FF00) shr 0) or
    ((WAV_COLOR and $00FF0000) shr 16);

  for i := 0 to FDisplayRangeLists.Count-1 do
  begin
    y1 := Round(SubCanvasHeight * i);
    y2 := Round(SubCanvasHeight * (i+1));
    if ((i mod 2) = 1) then
    begin
      for line := y1 to y2-1 do
      begin
        Row := FOffscreenWAV.Scanline[line];
        for pixel := x1 to x2 DO
        begin
          if Integer(Row[pixel]) = WAVColorRGB then
          begin
            if GetBValue(WAV_COLOR)-40 > 0 then
              Row[pixel].rgbBlue := GetBValue(WAV_COLOR)-40
            else Row[pixel].rgbBlue := 0;
            if GetGValue(WAV_COLOR)-40 > 0 then
              Row[pixel].rgbGreen := GetGValue(WAV_COLOR)-40
            else Row[pixel].rgbGreen := 0;
            if GetRValue(WAV_COLOR)-40 > 0 then
              Row[pixel].rgbRed   := GetRValue(WAV_COLOR)-40
            else Row[pixel].rgbRed := 0;
            Row[pixel].rgbReserved := 0;
          end;
        end;
      end;
    end;
  end;
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.GetWavCanvasHeight : Integer;
begin
  Result := Height - FScrollBar.Height;
  if FDisplayRuler then
    Result := Result - FDisplayRulerHeight;
end;

//------------------------------------------------------------------------------

function TimeMsToShortString(TimeMS: Cardinal; Precision : Cardinal) : string;
var
  hour, min, sec, ms: Cardinal;
begin
  ms := TimeMs div 1000;
  hour := ms div 3600;
  min := (ms div 60) - (hour * 60);
  sec := ms mod 60;
  ms := (TimeMS - (hour * 3600 * 1000) - (min * 60 * 1000) - (sec * 1000)) div Precision;

  Result:='';
  if (hour > 0) then
    if (ms > 0) then
      Result := Format('%d:%.2d:%.2d.%d', [hour, min, sec, ms])
    else
      Result := Format('%d:%.2d:%.2d', [hour, min, sec])
  else if (min > 0) then
  begin
    if (ms > 0) then
      Result := Result + Format('%d:%.2d.%d', [min, sec, ms])
    else
      Result := Result + Format('%d:%.2d', [min, sec]);
  end
  else
    Result := Result +  Format('%d.%d', [sec, ms])
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.IsFilteredSceneChange(SceneChange : Integer; ARangeList : TRangeList) : Boolean;
var pos : Integer;
    range : TRange;
begin
  Result := False;
  pos := ARangeList.GetRangeIdxAt(SceneChange);
  if (pos >= 0) and (pos < ARangeList.GetCount) and (FSceneChangeFilterOffset > 0) then
  begin
    range := ARangeList[pos];
    Result := (SceneChange > range.StartTime + FSceneChangeFilterOffset) and
      (SceneChange < range.StopTime - FSceneChangeFilterOffset);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.DrawAlphaRect(ACanvas : TCanvas; t1, t2 : Integer; y1, y2 : Integer);
var x1, x2 : Integer;
    r : TRect;
begin
  x1 := TimeToPixel(t1 - FPositionMs);
  x2 := TimeToPixel(t2 - FPositionMs);

  Constrain(x1, 0, Width);
  Constrain(x2, 0, Width);
  r.Left := x1;
  r.Right := x2;
  r.Top := y1;
  r.Bottom := y2;

  // TEMP DIAGNOSTIC - remove once the disappearing/overlapping subtitle
  // text issue is fully tracked down. AlphaBlend can fail (and the VCL
  // wraps that failure as EOutOfResources) if the rect it's given has an
  // invalid width or height, e.g. r.Right < r.Left. Logging the exact
  // rect values right here, at the only place that knows them, tells us
  // whether that's really what's happening.
  try
    AlphaBlend(ACanvas.Handle, ACanvas.Handle, r,
      Point(0,0), bmConstantAlphaAndColor, 80, ACanvas.Pen.Color);
  except
    on E: Exception do
    begin
      LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
        ' DrawAlphaRect FAILED (' + E.ClassName + '): ' + E.Message +
        ' | AppUptimeSec=' + IntToStr(GetSecondsSinceAppStart) +
        ' t1=' + IntToStr(t1) +
        ' t2=' + IntToStr(t2) + ' x1=' + IntToStr(x1) + ' x2=' + IntToStr(x2) +
        ' y1=' + IntToStr(y1) + ' y2=' + IntToStr(y2) +
        ' rect(L=' + IntToStr(r.Left) + ',T=' + IntToStr(r.Top) +
        ',R=' + IntToStr(r.Right) + ',B=' + IntToStr(r.Bottom) + ')' +
        ' width=' + IntToStr(r.Right - r.Left) + ' height=' + IntToStr(r.Bottom - r.Top));
      raise; // preserve existing behaviour - UpdateView's retry loop still handles this
    end;
  end;
end;

//------------------------------------------------------------------------------

// FIX: the cached scene-change strip (FSceneChangeStripCache) was reused
// whenever position, zoom and size were unchanged - but whether a safety
// zone is drawn also depends on the subtitles' times (IsFilteredSceneChange
// hides it when the scene change falls well inside a subtitle). Moving a
// subtitle's start/stop near or away from a scene change therefore left the
// old zones on screen until File > Reload (reported by a user, sometimes
// only one of the two bands - Subtitles / VO - was refreshed).
// This returns one character per visible scene change: '1' if its zone is
// drawn, '0' if it's hidden. Plain arithmetic, no drawing, so it's cheap
// enough to check on every repaint; the strip is rebuilt only when it
// actually changes, keeping the cache effective during mouse moves.
function TWAVDisplayer.GetSceneChangeFilterSignature(ARangeList : TRangeList) : string;
var i, SceneChange : Integer;
begin
  Result := '';
  if (FSceneChangeStopOffset + FSceneChangeStartOffset <= 0) then
    Exit; // no zones are ever drawn
  for i := Low(FSceneChangeList) to High(FSceneChangeList) do
  begin
    SceneChange := FSceneChangeList[i];
    if (SceneChange >= FPositionMs - FSceneChangeStopOffset) and
       (SceneChange <= FPositionMs + FPageSizeMs + FSceneChangeStartOffset) then
    begin
      if IsFilteredSceneChange(SceneChange, ARangeList) then
        Result := Result + '0'
      else
        Result := Result + '1';
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintSceneChange(ACanvas : TCanvas; ARangeList : TRangeList; rangeTop, rangeBottom, BandIndex : Integer);
var i, SceneChange, x, w, h : Integer;
    FilterSignature : string;
    VisibleSceneChangeCount : Integer;
    BlitGraphics : TGPGraphics;
    CacheGraphics : TGPGraphics;
    DestHDC : HDC;
begin
  if FSceneChangeEnabled then
  begin
    ACanvas.Pen.Color := SC_COLOR;
    ACanvas.Pen.Style := psSolid;
    ACanvas.Pen.Mode := pmCopy;

    w := Width;
    h := rangeBottom - rangeTop;
    FilterSignature := GetSceneChangeFilterSignature(ARangeList);

    // TEMP DIAGNOSTIC / OPTIMIZATION - remove together with the rest of
    // the temporary diagnostic code once the disappearing/overlapping
    // subtitle text issue is fully tracked down. Reuse the cached strip
    // (built the last time this band's scene-change highlights were
    // drawn) when the scroll position and canvas dimensions haven't
    // changed - this avoids repeating the fragile AlphaBlend call on
    // every single mouse-move redraw, the same idea already applied to
    // the min-blank indicator above. New: if only the position (FPositionMs)
    // has moved - e.g. auto-scroll during playback - but the strip's
    // dimensions are unchanged and the cache isn't older than
    // OVERLAY_CACHE_STALE_MS, it's still reused as-is rather than rebuilt;
    // the markers trail a few pixels behind for up to that long, then
    // self-correct on the next rebuild. See OVERLAY_CACHE_STALE_MS.
    if FSceneChangeStripCache[BandIndex].Valid and
       (FSceneChangeStripCache[BandIndex].RangeTop = rangeTop) and
       (FSceneChangeStripCache[BandIndex].RangeBottom = rangeBottom) and
       (FSceneChangeStripCache[BandIndex].StripWidth = w) and
       (FSceneChangeStripCache[BandIndex].PageSizeMs = FPageSizeMs) and
       (FSceneChangeStripCache[BandIndex].FilterSignature = FilterSignature) and
       ((FSceneChangeStripCache[BandIndex].PositionMs = FPositionMs) or
        (GetTickCount - FSceneChangeStripCache[BandIndex].LastRebuildTick < OVERLAY_CACHE_STALE_MS)) then
    begin
      if (w > 0) and (h > 0) then
      begin
        BlitGraphics := TGPGraphics.Create(ACanvas.Handle);
        try
          BlitGraphics.DrawImage(FSceneChangeStripCache[BandIndex].Bitmap, 0, rangeTop, w, h);
        finally
          BlitGraphics.Free;
        end;
      end;
    end
    else if OverlayCacheInCooldown then
    begin
      // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. See
      // OVERLAY_CACHE_FAILURE_BURST_THRESHOLD.
      FSceneChangeStripCache[BandIndex].Valid := False; // force a real rebuild once the cooldown ends
    end
    else
    begin
      VisibleSceneChangeCount := 0;
      for i := Low(FSceneChangeList) to High(FSceneChangeList) do
      begin
        SceneChange := FSceneChangeList[i];
        if (SceneChange >= FPositionMs - FSceneChangeStopOffset) and
           (SceneChange <= FPositionMs + FPageSizeMs + FSceneChangeStartOffset) then
        begin
          Inc(VisibleSceneChangeCount);
          if (FSceneChangeStopOffset + FSceneChangeStartOffset > 0) and
             (not IsFilteredSceneChange(SceneChange, ARangeList))  then
          begin
            DrawAlphaRect(ACanvas, SceneChange - FSceneChangeStartOffset,
              SceneChange + FSceneChangeStopOffset, rangeTop, rangeBottom);
          end;
        end;
      end;

      if (w > 0) and (h > 0) then
      begin
        // TEMP DIAGNOSTIC - remove alongside the rest, once the disappearing/
        // overlapping subtitle text issue is fully tracked down. DrawAlphaRect
        // already logs on its own AlphaBlend failures, but the last debug log
        // showed zero hits there despite thousands of EOutOfResources - so the
        // real failure point must be here instead: TBitmap.SetSize/CopyRect
        // building the scene-change strip cache. Logging the bitmap size and
        // how many scene-change markers are currently visible pins down
        // exactly what's being allocated at the moment of failure.
        // GDI+: same reasoning and pattern as PaintMinimumBlankSlot - a
        // TGPBitmap can't be resized in place, so a fresh one is created
        // at the new size, then the just-drawn pixels are captured into it
        // via TGPGraphics.Create(image) -> GetHDC -> plain BitBlt -> ReleaseHDC.
        try
          FreeAndNil(FSceneChangeStripCache[BandIndex].Bitmap);
          FSceneChangeStripCache[BandIndex].Bitmap := TGPBitmap.Create(w, h, PixelFormat32bppRGB);
          CacheGraphics := TGPGraphics.Create(FSceneChangeStripCache[BandIndex].Bitmap);
          try
            DestHDC := CacheGraphics.GetHDC;
            try
              Windows.BitBlt(DestHDC, 0, 0, w, h, ACanvas.Handle, 0, rangeTop, SRCCOPY);
            finally
              CacheGraphics.ReleaseHDC(DestHDC);
            end;
          finally
            CacheGraphics.Free;
          end;
        except
          on E: Exception do
          begin
            RegisterOverlayCacheFailure;
            LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
              ' PaintSceneChange cache build FAILED (' + E.ClassName + '): ' + E.Message +
              ' | AppUptimeSec=' + IntToStr(GetSecondsSinceAppStart) +
              ' BandIndex=' + IntToStr(BandIndex) +
              ' w=' + IntToStr(w) + ' h=' + IntToStr(h) +
              ' VisibleSceneChangeCount=' + IntToStr(VisibleSceneChangeCount) +
              ' MouseDown=' + BoolToStr(FMouseIsDown, True) +
              ' Playing=' + BoolToStr(FIsPlaying, True));
            raise; // preserve existing behaviour - UpdateView's retry loop still handles this
          end;
        end;
        FSceneChangeStripCache[BandIndex].PositionMs := FPositionMs;
        FSceneChangeStripCache[BandIndex].RangeTop := rangeTop;
        FSceneChangeStripCache[BandIndex].RangeBottom := rangeBottom;
        FSceneChangeStripCache[BandIndex].StripWidth := w;
        FSceneChangeStripCache[BandIndex].PageSizeMs := FPageSizeMs;
        FSceneChangeStripCache[BandIndex].FilterSignature := FilterSignature;
        FSceneChangeStripCache[BandIndex].Valid := True;
        // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest.
        FSceneChangeStripCache[BandIndex].LastRebuildTick := GetTickCount;
      end
      else
        FSceneChangeStripCache[BandIndex].Valid := False;
    end;

    // Scene-change marker lines are cheap (plain MoveTo/LineTo, not
    // AlphaBlend) so these are still drawn fresh every single frame.
    for i := Low(FSceneChangeList) to High(FSceneChangeList) do
    begin
      SceneChange := FSceneChangeList[i];
      if (SceneChange >= FPositionMs - FSceneChangeStopOffset) and
         (SceneChange <= FPositionMs + FPageSizeMs + FSceneChangeStartOffset) then
      begin
        x := TimeToPixel(SceneChange - FPositionMs);
        ACanvas.MoveTo(x, rangeTop);
        ACanvas.LineTo(x, rangeBottom);
      end;
    end;
  end;
end;

//------------------------------------------------------------------------------

// TEMP DIAGNOSTIC / OPTIMIZATION - remove together with the rest of the
// temporary diagnostic code once the disappearing/overlapping subtitle
// text issue is fully tracked down. Shared safety net for the min-blank
// and scene-change overlay caches - see OVERLAY_CACHE_FAILURE_BURST_THRESHOLD.
function TWAVDisplayer.OverlayCacheInCooldown : Boolean;
begin
  Result := (FOverlayCacheCooldownUntil <> 0) and
            (GetTickCount < FOverlayCacheCooldownUntil);
end;

procedure TWAVDisplayer.RegisterOverlayCacheFailure;
var Now : Cardinal;
begin
  Now := GetTickCount;
  if (FOverlayCacheFailureWindowStart = 0) or
     (Now - FOverlayCacheFailureWindowStart > OVERLAY_CACHE_FAILURE_BURST_WINDOW_MS) then
  begin
    // starting a new window
    FOverlayCacheFailureWindowStart := Now;
    FOverlayCacheFailureCount := 1;
  end
  else
    Inc(FOverlayCacheFailureCount);

  if (FOverlayCacheFailureCount >= OVERLAY_CACHE_FAILURE_BURST_THRESHOLD) and
     (not OverlayCacheInCooldown) then
  begin
    FOverlayCacheCooldownUntil := Now + OVERLAY_CACHE_COOLDOWN_MS;
    LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', SysUtils.Now) +
      ' Overlay cache circuit breaker TRIPPED - pausing min-blank/scene-change' +
      ' redraws for ' + IntToStr(OVERLAY_CACHE_COOLDOWN_MS) + 'ms' +
      ' | AppUptimeSec=' + IntToStr(GetSecondsSinceAppStart) +
      ' FailureCount=' + IntToStr(FOverlayCacheFailureCount));
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintMinimumBlankSlot(ACanvas : TCanvas; t1, t2, y1, y2 : Integer;
  var CacheBitmap : TGPBitmap; var CacheX1, CacheY1, CacheX2, CacheY2 : Integer;
  var CacheValid : Boolean; var CacheLastRebuildTick : Cardinal);
var x1, x2, w, h : Integer;
    BlitGraphics : TGPGraphics;
    CacheGraphics : TGPGraphics;
    DestHDC : HDC;
begin
  x1 := TimeToPixel(t1 - FPositionMs);
  x2 := TimeToPixel(t2 - FPositionMs);
  Constrain(x1, 0, Width);
  Constrain(x2, 0, Width);
  w := x2 - x1;
  h := y2 - y1;

  // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. Exact
  // position match (e.g. paused, nothing moved) still reuses the cache
  // indefinitely, same as before. New: if the position shifted (e.g.
  // auto-scroll during playback) but the size is unchanged and the cache
  // isn't older than OVERLAY_CACHE_STALE_MS, still reuse it - just drawn
  // at the current x1/y1 instead of rebuilding. See OVERLAY_CACHE_STALE_MS.
  // GDI+ note: CacheBitmap is now a TGPBitmap - reused via TGPGraphics.
  // DrawImage instead of TCanvas.CopyRect, which only works on VCL
  // TBitmap.Canvas.
  if CacheValid and (x1 = CacheX1) and (y1 = CacheY1) and (x2 = CacheX2) and (y2 = CacheY2) then
  begin
    if (w > 0) and (h > 0) then
    begin
      BlitGraphics := TGPGraphics.Create(ACanvas.Handle);
      try
        BlitGraphics.DrawImage(CacheBitmap, x1, y1, w, h);
      finally
        BlitGraphics.Free;
      end;
    end;
    Exit;
  end;

  if CacheValid and (w = CacheX2 - CacheX1) and (h = CacheY2 - CacheY1) and
     (GetTickCount - CacheLastRebuildTick < OVERLAY_CACHE_STALE_MS) then
  begin
    if (w > 0) and (h > 0) then
    begin
      BlitGraphics := TGPGraphics.Create(ACanvas.Handle);
      try
        BlitGraphics.DrawImage(CacheBitmap, x1, y1, w, h);
      finally
        BlitGraphics.Free;
      end;
    end;
    CacheX1 := x1; CacheY1 := y1; CacheX2 := x2; CacheY2 := y2;
    Exit;
  end;

  // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. Circuit
  // breaker: after a burst of failures, skip this overlay entirely for a
  // short cooldown instead of continuing to hit the same failing GDI
  // calls every frame. See OVERLAY_CACHE_FAILURE_BURST_THRESHOLD.
  if OverlayCacheInCooldown then
  begin
    CacheValid := False; // force a real rebuild once the cooldown ends
    Exit;
  end;

  ACanvas.Pen.Color := clWhite;
  DrawAlphaRect(ACanvas, t1, t2, y1, y2);

  if (w > 0) and (h > 0) then
  begin
    // TEMP DIAGNOSTIC - remove alongside the rest, once the disappearing/
    // overlapping subtitle text issue is fully tracked down. GDI+: a
    // TGPBitmap can't be resized in place like TBitmap.SetSize, so a
    // fresh one is created at the new size, then the just-drawn pixels
    // are captured into it via the standard GDI+/GDI interop pattern
    // (TGPGraphics.Create(image) -> GetHDC -> plain BitBlt -> ReleaseHDC).
    // This is the actual, confirmed EOutOfResources failure point (see
    // the debug log) - moving the cache bitmap itself to GDI+ (regular
    // process memory) instead of a VCL TBitmap (shared Desktop Heap) is
    // the point of this whole change.
    try
      FreeAndNil(CacheBitmap);
      CacheBitmap := TGPBitmap.Create(w, h, PixelFormat32bppRGB);
      CacheGraphics := TGPGraphics.Create(CacheBitmap);
      try
        DestHDC := CacheGraphics.GetHDC;
        try
          Windows.BitBlt(DestHDC, 0, 0, w, h, ACanvas.Handle, x1, y1, SRCCOPY);
        finally
          CacheGraphics.ReleaseHDC(DestHDC);
        end;
      finally
        CacheGraphics.Free;
      end;
    except
      on E: Exception do
      begin
        RegisterOverlayCacheFailure;
        LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
          ' PaintMinimumBlankSlot cache build FAILED (' + E.ClassName + '): ' + E.Message +
          ' | AppUptimeSec=' + IntToStr(GetSecondsSinceAppStart) +
          ' w=' + IntToStr(w) + ' h=' + IntToStr(h) +
          ' MouseDown=' + BoolToStr(FMouseIsDown, True) +
          ' Playing=' + BoolToStr(FIsPlaying, True));
        raise; // preserve existing behaviour - UpdateView's retry loop still handles this
      end;
    end;
    CacheX1 := x1; CacheY1 := y1; CacheX2 := x2; CacheY2 := y2;
    CacheValid := True;
    // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest.
    CacheLastRebuildTick := GetTickCount;
  end
  else
    CacheValid := False;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintMinimumBlank(ACanvas : TCanvas; rangeTop, rangeBottom : Integer);
begin
  if ShowMinimumBlank then
  begin
    if (FMinBlankInfo1.Exists) then
    begin
      PaintMinimumBlankSlot(ACanvas, FMinBlankInfo1.GetStart(FMinimumBlank),
        FMinBlankInfo1.GetStop(FMinimumBlank), rangeTop, rangeBottom,
        FMinBlank1CacheBitmap, FMinBlank1CacheX1, FMinBlank1CacheY1,
        FMinBlank1CacheX2, FMinBlank1CacheY2, FMinBlank1CacheValid,
        FMinBlank1CacheLastRebuildTick);
    end
    else
      FMinBlank1CacheValid := False;

    if (FMinBlankInfo2.Exists) then
    begin
      PaintMinimumBlankSlot(ACanvas, FMinBlankInfo2.GetStart(FMinimumBlank),
        FMinBlankInfo2.GetStop(FMinimumBlank), rangeTop, rangeBottom,
        FMinBlank2CacheBitmap, FMinBlank2CacheX1, FMinBlank2CacheY1,
        FMinBlank2CacheX2, FMinBlank2CacheY2, FMinBlank2CacheValid,
        FMinBlank2CacheLastRebuildTick);
    end
    else
      FMinBlank2CacheValid := False;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintRange(ACanvas : TCanvas; ARangeList : TRangeList;
  rangeTop, rangeBottom : Integer; DrawTopHLine, DrawBottomHLine : Boolean);
var i, j : Integer;
    r : TRange;
    x1, x2, y1, y2 : Integer;
    yy1, yy2 : Integer;
    ShowStart, ShowStop, FullHLines : Boolean;
    CanvasHeightDiv10 : Integer;
    CanvasHeight : Integer;
    CustomDrawRect : TRect;
begin
  CanvasHeight := GetWavCanvasHeight;
  CanvasHeightDiv10 := (rangeBottom - rangeTop) div 10;
  y1 := rangeTop + CanvasHeightDiv10;
  y2 := rangeBottom - CanvasHeightDiv10;
  yy1 := rangeTop;
  yy2 := rangeBottom;

  // TODO improvement : this is very slow when lot's of range are on screen
  // We should do this in 2 pass to group ranges, and use another color

  ACanvas.Pen.Mode := pmCopy;
  ACanvas.Brush.Style := bsClear;
  for i:=0 to ARangeList.Count-1 do
  begin
    r := ARangeList[i];
    if not MainForm.ConfigObject.ShowSpecialTagSubs And
       (copy(TSubtitleRange(r).Text,1,1) = '{') And (pos('}',TSubtitleRange(r).Text) > -1) then
      continue;
    x1 := -1; x2 := -1;
    if (r.StartTime >= FPositionMs) and (r.StartTime <= FPositionMs + FPageSizeMs) then
    begin
      x1 := TimeToPixel(r.StartTime - FPositionMs);
    end;
    if (r.StopTime >= FPositionMs) and (r.StopTime <= FPositionMs + FPageSizeMs) then
    begin
      x2 := TimeToPixel(r.StopTime - FPositionMs);
    end;

    ShowStart := (x1 <> -1);
    ShowStop := (x2 <> -1) and (x2 <> x1);
    FullHLines := (r.StartTime < FPositionMs) and (r.StopTime > FPositionMs + FPageSizeMs);

    if ARangeList.Editable then
    begin
      if (ShowStart or ShowStop or FullHLines) then
      begin
        if (i mod 2) = 0 then
          ACanvas.Pen.Color := RANGE_COLOR_1
        else
          ACanvas.Pen.Color := RANGE_COLOR_2;
      end;
    end
    else
    begin
      ACanvas.Pen.Color := RANGE_COLOR_NOT_EDITABLE;
    end;

    //set the coordinates properly if scenechange is displayed
    if SceneChangeEnabled and (System.Length(FSceneChangeList) > 0) and
       MainForm.ConfigObject.ImproveVisibilitySC then
    begin
      if (rangeTop < CanvasHeight div 2) then yy1:=y1;
      if (rangeBottom-1 > CanvasHeight div 2) then yy2:=y2;
    end;

    //if subs contains a position tag change the top / bottom line
    if (AnsiPos('{\a', TSubtitleRange(r).Text) > 0) and
       (AnsiPos('}', TSubtitleRange(r).Text) > 0) and
       MainForm.ConfigObject.ImproveReadabilityTag then
    begin
      y1 := y1 + 3;
      y2 := y2 - 3;
      yy1 := yy1 + 3;
      yy2 := yy2 - 3;
    end;

    // Paint start time
    if ShowStart then
    begin
      if (FDynamicEditMode = demStart) and (FDynamicSelRange = r) then
        ACanvas.Pen.Style := psSolid
      else
        ACanvas.Pen.Style := psDot;
      ACanvas.MoveTo(x1, yy1);
      ACanvas.LineTo(x1, yy2);
    end;

    // Paint stop time
    if ShowStop then
    begin
      if (FDynamicEditMode = demStop) and (FDynamicSelRange = r) then
        ACanvas.Pen.Style := psSolid
      else
        ACanvas.Pen.Style := psDot;
      ACanvas.MoveTo(x2, yy1);
      ACanvas.LineTo(x2, yy2);
    end;

    // Draw the top and bottom horizontal lines
    if FullHLines then
    begin
      x1 := 0;
      x2 := Width-1;
    end;
    if ((x1 <> -1) or (x2 <> -1)) then
    begin
      if (x1 = -1) then
        x1 := 0
      else if (x2 = -1) then
        x2 := Width-1;
      ACanvas.Pen.Style := psSolid;
      ACanvas.Pen.Width := 2;
      // Draw top h-line
      if DrawTopHLine then
      begin
        ACanvas.MoveTo(x1, y1);
        ACanvas.LineTo(x2, y1);
      end;
      // Draw bottom h-line
      if DrawBottomHLine then
      begin
        ACanvas.MoveTo(x1, y2);
        ACanvas.LineTo(x2, y2);
      end;
      ACanvas.Pen.Width := 1;

      // Custom draw
      if Assigned(FOnCustomDrawRange) and ((x2 - x1) > 10) then
      begin
        CustomDrawRect.Top := y1;
        CustomDrawRect.Left := x1;
        CustomDrawRect.Right := x2;
        CustomDrawRect.Bottom := y2;

        //if subs contains a position tag change the text position
        if (AnsiPos('{\a', TSubtitleRange(r).Text) > 0) and
           (AnsiPos('}', TSubtitleRange(r).Text) > 0) and
            MainForm.ConfigObject.ImproveReadabilityTag then
        begin
          if (rangeTop < CanvasHeight div 2) then CustomDrawRect.Top := CustomDrawRect.Top + ACanvas.Font.Size*4;
          if (rangeBottom-1 > CanvasHeight div 2) then CustomDrawRect.Bottom := CustomDrawRect.Bottom - ACanvas.Font.Size*4;
        end;

        FOnCustomDrawRange(Self, ACanvas, r, CustomDrawRect);
      end;

      // Karaoke
      if (System.Length(r.SubTime) > 0) then
      begin
        for j:=0 to System.Length(r.SubTime)-1 do
        begin
          if (r.SubTime[j] >= FPositionMs) and
             (r.SubTime[j] <= FPositionMs + FPageSizeMs) and
             (r.SubTime[j] >= r.StartTime) and
             (r.SubTime[j] <= r.StopTime) then
          begin
            x1 := TimeToPixel(r.SubTime[j] - FPositionMs);
            if (FDynamicEditMode = demKaraoke) and
               (FDynamicEditTime = j) and
               (FDynamicSelRange = r) then
            begin
              ACanvas.Pen.Style := psSolid
            end
            else
            begin
              ACanvas.Pen.Style := psDot;
            end;
            ACanvas.MoveTo(x1, y1);
            ACanvas.LineTo(x1, y2);
          end;
        end;
      end;

      // Draw mark zone
      if r.MarkColor <> 0 then
      begin
        ACanvas.Brush.Color := r.MarkColor;
        ACanvas.Brush.Style := bsFDiagonal;
        SetBkColor(ACanvas.Handle, WAV_BACK_COLOR);
        if MainForm.ConfigObject.SwapSubVO then
          ACanvas.FillRect(Rect(x1+2,rangeTop+5,x2-1,y1-2))
        else
          ACanvas.FillRect(Rect(x1+2,y2+2,x2-1,RangeBottom-5));
        ACanvas.Brush.Style := bsClear;
      end;

      // Draw Clock synchro
      if r.IconIndex > 0 then
      begin
        // TEMP DIAGNOSTIC / OPTIMIZATION - remove together with the rest of
        // the temporary diagnostic code once the disappearing/overlapping
        // subtitle text issue is fully tracked down. This used to create a
        // brand new TBitmap on every single repaint (every mouse move over
        // the waveform) - confirmed via the debug log as the source of an
        // actual freeze (EOutOfResources: "invalid handle" while
        // MouseDown=True, then the log went silent and the app stopped
        // responding). The bitmap for each IconIndex is now created and
        // loaded only once and reused - same caching pattern already used
        // above for the min-blank and scene-change indicators.
        if r.IconIndex > System.Length(FIconBitmapCache) then
          SetLength(FIconBitmapCache, r.IconIndex);
        // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. Same
        // circuit breaker as the min-blank/scene-change caches: if this is
        // still nil (first use, or a previous attempt failed) and we're in
        // a cooldown, skip drawing the icon this frame rather than retrying
        // the same failing GDI calls. See OVERLAY_CACHE_FAILURE_BURST_THRESHOLD.
        if (FIconBitmapCache[r.IconIndex-1] = nil) and (not OverlayCacheInCooldown) then
        begin
          try
            FIconBitmapCache[r.IconIndex-1] := TBitmap.Create;
            MainForm.ImageListWavDisplayer.GetBitmap(r.IconIndex-1, FIconBitmapCache[r.IconIndex-1]);
            FIconBitmapCache[r.IconIndex-1].Transparent := True;
            FIconBitmapCache[r.IconIndex-1].TransparentColor := clBlack;
          except
            on E: Exception do
            begin
              RegisterOverlayCacheFailure;
              LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
                ' PaintRange icon-bitmap FAILED (' + E.ClassName + '): ' + E.Message +
                ' | AppUptimeSec=' + IntToStr(GetSecondsSinceAppStart) +
                ' IconIndex=' +
                IntToStr(r.IconIndex) + ' GDI=' + IntToStr(GetCurrentGDICount) +
                ' USER=' + IntToStr(GetCurrentUSERCount));
              FreeAndNil(FIconBitmapCache[r.IconIndex-1]); // don't leave a half-built entry cached as "ready"
              raise; // preserve existing behaviour - UpdateView's retry loop still handles this
            end;
          end;
        end;
        if FIconBitmapCache[r.IconIndex-1] <> nil then
          ACanvas.Draw(x1+10, y2-70, FIconBitmapCache[r.IconIndex-1]);
      end;
    end;

    //restore y if subs contains a position tag
    if (AnsiPos('{\a', TSubtitleRange(r).Text) > 0) and
       (AnsiPos('}', TSubtitleRange(r).Text) > 0) and
       MainForm.ConfigObject.ImproveReadabilityTag then
    begin
      y1 := y1 - 3;
      y2 := y2 + 3;
      yy1 := yy1 - 3;
      yy2 := yy2 + 3;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintSelection(ACanvas : TCanvas);
var x1, x2 : Integer;
    CanvasHeight : Integer;
    SelRect : TRect;
begin
  CanvasHeight := GetWavCanvasHeight;

  // Selection
  if (FSelection.StopTime > 0) then
  begin
    ACanvas.Pen.Color := clWhite;
    ACanvas.Pen.Mode := pmXor;
    ACanvas.Pen.Style := psSolid;

    x1 := TimeToPixel(FSelection.StartTime - FPositionMs);
    x2 := TimeToPixel(FSelection.StopTime - FPositionMs);

    if (x1 = x2) then
    begin
      if (FSelection.StartTime >= FPositionMs) and
       (FSelection.StartTime <= FPositionMs + FPageSizeMs) then
      begin
        // points are on each other and in the display range
        ACanvas.MoveTo(x1, 0);
        ACanvas.LineTo(x1, CanvasHeight);
      end;
    end
    else
    begin
      Constrain(x1, 0, Width);
      Constrain(x2, 0, Width);
      if (x1 <> x2) then
      begin
        SelRect := ClientRect;
        SelRect.Left := x1;
        SelRect.Right := x2+1;
        SelRect.Bottom := SelRect.Bottom - FScrollBar.Height;
        if FDisplayRuler then
          SelRect.Bottom := SelRect.Bottom - FDisplayRulerHeight;
        InvertRect(ACanvas.Handle, SelRect);
      end;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintCursor(ACanvas : TCanvas);
var x : Integer;
    CanvasHeight : Integer;
begin
  CanvasHeight := GetWavCanvasHeight;
  // Cursor
  if (FCursorMs >= FPositionMs) and (FCursorMs <= FPositionMs + FPageSizeMs) then
  begin
    ACanvas.Pen.Color := CURSOR_COLOR;
    ACanvas.Pen.Style := psDot;
    ACanvas.Pen.Mode := pmXor;
    x := TimeToPixel(FCursorMs - FPositionMs);
    ACanvas.MoveTo(x, 0);
    ACanvas.LineTo(x, CanvasHeight);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintPlayCursor(ACanvas : TCanvas);
var x : Integer;
    CanvasHeight : Integer;
begin
  CanvasHeight := GetWavCanvasHeight;
  // Play Cursor
  if FIsPlaying then
  begin
    if (FPlayCursorMs >= FPositionMs) and (FPlayCursorMs <= FPositionMs + FPageSizeMs) then
    begin
      ACanvas.Pen.Color := clWhite;
      ACanvas.Pen.Style := psSolid;
      ACanvas.Pen.Mode := pmXor;
      x := TimeToPixel(FPlayCursorMs - FPositionMs);
      ACanvas.MoveTo(x, 0);
      ACanvas.LineTo(x, CanvasHeight);
    end;
  end;
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.GetDisplayRangeListAt(y : Integer) : TRangeList;
var i, CanvasHeight : Integer;
    SubCanvasHeight : Double;
begin
  CanvasHeight := GetWavCanvasHeight;
  SubCanvasHeight := CanvasHeight / FDisplayRangeLists.Count;
  i := Floor(y / SubCanvasHeight);
  Constrain(i, 0, FDisplayRangeLists.Count-1);
  Result := FDisplayRangeLists[FDisplayRangeLists.Count - i - 1];
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintOnCanvas(ACanvas : TCanvas);
var i, CanvasHeight, y1, y2 : Integer;
    SubCanvasHeight : Double;
    DrawTopHLine, DrawBottomHLine : Boolean;
begin
  CanvasHeight := GetWavCanvasHeight;
  SubCanvasHeight := CanvasHeight / FDisplayRangeLists.Count;
  //OutputDebugString(PChar(Format('FDynamicEditMode = %d, FSelectionOrigin = %d, FCursorMs = %d, FDynamicSelRange = %p, SelStartTime = %d',
  //  [Ord(FDynamicEditMode), FSelectionOrigin, FCursorMs, Pointer(FDynamicSelRange), FSelection.StartTime])));

  for i := 0 to FDisplayRangeLists.Count-1 do
  begin
    y1 := Round(SubCanvasHeight * i);
    y2 := Round(SubCanvasHeight * (i+1));
    PaintSceneChange(ACanvas, FDisplayRangeLists[FDisplayRangeLists.Count - i - 1], y1, y2, i);
  end;

  PaintMinimumBlank(ACanvas, 0, CanvasHeight);

  if (FDisplayRangeLists.Count = 2) and MainForm.ConfigObject.SwapSubVO then
  begin
    if FDisplayRangeLists.IndexOf(FRangeList)<FDisplayRangeLists.IndexOf(FRangeListVO) then
    begin
      FDisplayRangeLists.Remove(FRangeList);
      FDisplayRangeLists.Add(FRangeList);
    end;
  end;

  if (FDisplayRangeLists.Count = 2) and (not MainForm.ConfigObject.SwapSubVO) then
  begin
    if FDisplayRangeLists.IndexOf(FRangeList)>FDisplayRangeLists.IndexOf(FRangeListVO) then
    begin
      FDisplayRangeLists.Remove(FRangeListVO);
      FDisplayRangeLists.Add(FRangeListVO);
    end;
  end;

  for i := 0 to FDisplayRangeLists.Count-1 do
  begin
    y1 := Round(SubCanvasHeight * i);
    y2 := Round(SubCanvasHeight * (i+1));
    DrawTopHLine := (i = 0);
    DrawBottomHLine := (i = (FDisplayRangeLists.Count-1));
    PaintRange(ACanvas, FDisplayRangeLists[FDisplayRangeLists.Count - i - 1], y1, y2, DrawTopHLine, DrawBottomHLine);
  end;

  PaintSelection(ACanvas);

  PaintCursor(ACanvas);
  PaintPlayCursor(ACanvas);
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PaintRulerOnCanvas(ACanvas : TCanvas);
var PosRect : TRect;
    PosString : string;
    p, x, x1, x2, MaxPosStep, StepMs, StepLog : Integer;
begin

  if FDisplayRuler then
  begin
    PosRect := ClientRect;
    PosRect.Bottom := PosRect.Bottom - FScrollBar.Height;
    PosRect.Top := PosRect.Bottom - FDisplayRulerHeight;

    // Draw background
    ACanvas.Brush.Style := bsSolid;
    ACanvas.Brush.Color := RULER_BACK_COLOR;
    ACanvas.FillRect(PosRect);

    // Draw horizontal line at top and bottom
    ACanvas.Pen.Mode := pmCopy;
    ACanvas.Pen.Style := psSolid;
    ACanvas.Pen.Color := RULER_TOP_BOTTOM_LINE_COLOR;
    ACanvas.MoveTo(0, PosRect.Top);
    ACanvas.LineTo(Width, PosRect.Top);
    ACanvas.MoveTo(0, PosRect.Bottom-1);
    ACanvas.LineTo(Width, PosRect.Bottom-1);

    // Set the text font
    ACanvas.Pen.Color := RULER_TEXT_COLOR;
    ACanvas.Pen.Style := psSolid;
    ACanvas.Font.Name := 'Times New Roman';
    ACanvas.Font.Color := RULER_TEXT_COLOR;
    ACanvas.Font.Size := 8;
    ACanvas.Brush.Style := bsClear;

    // Do some little calculation to try to show "round" time
    // FIX: guard against MaxPosStep ending up 0 (e.g. if Width is
    // momentarily 0/very small during a transitional paint, such as right
    // after loading a new WAV file). Without this guard, the following
    // division by MaxPosStep produces Infinity, and Round(Infinity) raises
    // a range check error.
    MaxPosStep := Round(Width / (ACanvas.TextWidth('0:00:00.0') * 2));
    if MaxPosStep <= 0 then
      MaxPosStep := 1;
    StepMs := Round(FPageSizeMs / MaxPosStep);
    if StepMs <= 0 then
      StepMs := 1;
    StepLog := Trunc(Power(10, Trunc(Log10(StepMs))));
    if StepLog <= 0 then
      StepLog := 1;
    StepMs := StepMs div StepLog * StepLog;
    if StepMs <= 0 then
      StepMs := StepLog;

    p := (FPositionMs div StepMs * StepMs);
    while (p < FPositionMs + FPageSizeMs) do
    begin
      // Draw main division
      x := TimeToPixel(p - FPositionMs);
      ACanvas.MoveTo(x, PosRect.Top + 1);
      ACanvas.LineTo(x, PosRect.Top + 5);
      PosString := TimeMsToShortString(p, StepLog);
      // Calculate text coordinate
      x1 := x - (ACanvas.TextWidth(PosString) div 2);
      // Draw text shadow
      ACanvas.Font.Color := RULER_TEXT_SHADOW_COLOR;
      ACanvas.TextOut(x1 + 2, PosRect.Top + 4 + 2, PosString);
      // Draw text
      ACanvas.Font.Color := RULER_TEXT_COLOR;
      ACanvas.TextOut(x1, PosRect.Top + 4, PosString);
      // Draw subdivision
      x2 := x + TimeToPixel(StepMs div 2);
      ACanvas.MoveTo(x2, PosRect.Top + 1);
      ACanvas.LineTo(x2, PosRect.Top + 3);
      p := p + StepMs;
    end;
  end;
end;

//------------------------------------------------------------------------------

// TEMP DIAGNOSTIC HELPERS - remove once the disappearing/overlapping
// subtitle text issue is fully tracked down. GetGuiResources asks Windows
// directly how many GDI and USER objects THIS process currently holds -
// this is the same number the Task Manager "GDI Objects"/"USER Objects"
// columns show, but read at the exact moment of a failure instead of on
// Task Manager's own ~1 second sampling, which can easily miss a brief
// spike. GR_GDIOBJECTS and GR_USEROBJECTS are the two separate Windows
// resource pools; each has its own ~10000 per-process ceiling.
function GetCurrentGDICount : Cardinal;
begin
  Result := GetGuiResources(GetCurrentProcess, GR_GDIOBJECTS);
end;

function GetCurrentUSERCount : Cardinal;
begin
  Result := GetGuiResources(GetCurrentProcess, GR_USEROBJECTS);
end;

// TEMP DIAGNOSTIC HELPER - remove once the disappearing/overlapping
// subtitle text issue is fully tracked down. GR_GDIOBJECTS/GR_USEROBJECTS
// (above) measure HANDLE COUNTS, which stayed flat throughout the last
// investigation and don't explain the recurring EOutOfResources - a
// process can run out of desktop heap SPACE from oversized/numerous GDI
// object *contents* (e.g. large offscreen bitmaps) well before it runs out
// of handle count. UOI_HEAPSIZE queries the desktop heap's actual size in
// KB directly, instead of the count-based proxy - see
// https://learn.microsoft.com/windows/win32/api/winuser/nf-winuser-getuserobjectinformationa
function GetDesktopHeapSizeKB : Cardinal;
const
  UOI_HEAPSIZE = 5;
var
  hDesk : THandle;
  BytesNeeded : DWORD;
begin
  Result := 0;
  hDesk := THandle(GetThreadDesktop(GetCurrentThreadId));
  if hDesk = 0 then Exit;
  if not GetUserObjectInformation(hDesk, UOI_HEAPSIZE, @Result, SizeOf(Result), BytesNeeded) then
    Result := 0;
end;

// TEMP DIAGNOSTIC HELPER - remove once the disappearing/overlapping
// subtitle text issue is fully tracked down. Writes straight to a plain
// text file (Windows Temp folder, always writable regardless of where the
// app itself is installed) instead of going through the app's own
// LogForm - that needed pulling in another unit here that turned out to
// clash with something elsewhere in the compile chain. A silent try/except
// around the file I/O means this diagnostic code itself can never be the
// cause of a crash, whatever goes wrong with it.
procedure LogWavDiagnostic(const Msg : WideString);
var
  LogFile : TextFile;
  LogPath : WideString;
begin
  try
    LogPath := GetEnvironmentVariable('TEMP') + '\vss_wav_debug.log';
    AssignFile(LogFile, LogPath);
    if FileExists(LogPath) then
      Append(LogFile)
    else
      Rewrite(LogFile);
    try
      WriteLn(LogFile, Msg);
    finally
      CloseFile(LogFile);
    end;
  except
    // Diagnostic logging must never itself be the cause of a problem.
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.UpdateView(UpdateViewFlags : TUpdateViewFlags; Immediate : Boolean = True);
var
  NewOffscreenWidth, NewOffscreenHeight : Integer;
  PaintRetryCount : Integer;
begin
  if (UpdateViewFlags = []) then
    Exit;

  // FIX: if the control's own Height is momentarily smaller than
  // FScrollBar.Height (e.g. while dragging the splitter that controls the
  // waveform panel's height, or briefly during any resize), this
  // subtraction goes negative or zero. TBitmap can't hold a negative/zero
  // size, which silently breaks FOffscreen/FOffscreenWAV -- everything
  // (waveform, ruler, mini-scrollbar) then draws nothing until some later
  // resize happens to land on a valid size again (e.g. triggered by mouse
  // movement). Clamping to a 1px minimum avoids that failure mode entirely.
  NewOffscreenWidth := Width;
  NewOffscreenHeight := Height - FScrollBar.Height;
  if NewOffscreenWidth < 1 then NewOffscreenWidth := 1;
  if NewOffscreenHeight < 1 then NewOffscreenHeight := 1;

  try
    FOffscreenWAV.Width := NewOffscreenWidth;
    FOffscreenWAV.Height := NewOffscreenHeight;
    FOffscreen.Width := FOffscreenWAV.Width;
    FOffscreen.Height := FOffscreenWAV.Height;
  except
    // FIX: if any of the 4 lines above fails partway through (e.g. a
    // transient EOutOfResources), the bitmaps are left with
    // mismatched/stale dimensions - every subsequent redraw then retries
    // the SAME failed resize and fails again, identically, forever (this
    // is why the error became 100% reproducible on every mouse move over
    // the waveform afterwards, instead of a one-off). Recovering here by
    // fully recreating both bitmaps from scratch, instead of trying to
    // resize the possibly-corrupted existing ones, gives every future
    // redraw attempt a genuinely clean slate to work from.
    FreeAndNil(FOffscreen);
    FreeAndNil(FOffscreenWAV);
    FOffscreen := TBitmap.Create;
    FOffscreen.PixelFormat := pf32bit;
    FOffscreenWAV := TBitmap.Create;
    FOffscreenWAV.PixelFormat := pf32bit;
    // Best-effort retry against the fresh bitmaps. If it fails again even
    // here, that's a genuinely persistent problem, not a corrupted state -
    // stay quiet, the next redraw attempt will simply try again from this
    // same clean baseline instead of a broken one.
    try
      FOffscreenWAV.Width := NewOffscreenWidth;
      FOffscreenWAV.Height := NewOffscreenHeight;
      FOffscreen.Width := NewOffscreenWidth;
      FOffscreen.Height := NewOffscreenHeight;
    except
    end;
    raise; // preserve the original error for MouseMove/OnUpdateCursor's existing handling
  end;

  if (FLengthMs = 0) then
  begin
    FOffscreen.Canvas.Brush.Color := DISABLED_BACK_COLOR;
    FOffscreen.Canvas.FillRect(FOffscreen.Canvas.ClipRect);
    Invalidate;
    Exit;
  end;

  FOffscreenWAV.Canvas.Lock;

  if (uvfPageSize in UpdateViewFlags) then
  begin
    // We need to recalculate all
    PaintWavOnCanvas(FOffscreenWAV.Canvas, False);
    FOldPositionMs := FPositionMs;
    FOldPageSizeMs := FPageSizeMs;
    PaintRulerOnCanvas(FOffscreenWAV.Canvas);
  end
  else if (uvfPosition in UpdateViewFlags) then
  begin
    // Maybe we can draw only a part of the WAV
    PaintWavOnCanvas(FOffscreenWAV.Canvas, True);
    FOldPositionMs := FPositionMs;
    FOldPageSizeMs := FPageSizeMs;
    PaintRulerOnCanvas(FOffscreenWAV.Canvas);
  end;

  // Copy Wav
  FOffscreen.Canvas.Lock;

  FOffscreen.Canvas.Draw(0, 0, FOffscreenWAV);
  FOffscreenWAV.Canvas.Unlock;

  // Add selection, range, cursor
  // FIX: PaintOnCanvas can hit the same transient EOutOfResources already
  // handled for the offscreen bitmap resize above (see the "FIX" comment
  // a few lines up) - but this time via AlphaBlend calls inside
  // DrawAlphaRect (PaintSceneChange / PaintMinimumBlank), which had no
  // protection. Unhandled, it propagated all the way up through
  // ZoomAndSelectRange to the default exception handler, showing a
  // blocking "Out of system resources" dialog - confirmed via a live
  // debug session (Call Stack: DrawAlphaRect -> PaintMinimumBlank ->
  // PaintOnCanvas -> UpdateView -> ZoomRange -> ZoomAndSelectRange ->
  // vtvSubsListDblClick).
  //
  // FIX (follow-up): simply swallowing the exception avoided the crash,
  // but PaintOnCanvas draws ranges/subtitle text in a loop - if the error
  // hits partway through, whatever hadn't been drawn yet (e.g. one
  // particular subtitle's text box) was silently missing from this frame,
  // while everything drawn before the error stayed. That incomplete frame
  // was then shown as-is; it only got fixed by luck once some later
  // redraw (e.g. the next MouseMove) happened not to hit the same transient
  // error. Retrying a few times *within this same call*, restoring the
  // clean WAV background before each attempt (so a partial alpha-blended
  // overlay from the failed attempt isn't drawn a second time on top of
  // itself), means the frame that actually reaches the screen is complete
  // in the near-totality of cases, instead of depending on the user
  // happening to move the mouse afterwards.
  try
    PaintRetryCount := 0;
    repeat
      try
        PaintOnCanvas(FOffscreen.Canvas);
        if PaintRetryCount > 0 then
        begin
          // TEMP DIAGNOSTIC LOGGING - remove once the disappearing/
          // overlapping subtitle text issue is fully tracked down.
          // Confirms a retry actually recovered things (as opposed to
          // succeeding on the first try, which never gets logged, to
          // keep the log focused on the interesting cases only).
          if PaintRetryCount = 1 then
            LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
              ' WAV redraw: recovered after 1 retry')
          else
            LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
              ' WAV redraw: recovered after ' + IntToStr(PaintRetryCount) + ' retries');
        end;

        // TEMP DIAGNOSTIC LOGGING - remove once the disappearing/
        // overlapping subtitle text issue is fully tracked down. Logs the
        // desktop heap size on ordinary, successful frames too (not just
        // at failure time), gated to at most once every 10 seconds so a
        // long session doesn't flood the log - this is what lets us see
        // whether the heap is climbing steadily *before* any failure ever
        // shows up, rather than only getting a snapshot once things are
        // already breaking.
        if (Now - GLastHeapLogTime) * 24 * 60 * 60 >= 10 then
        begin
          GLastHeapLogTime := Now;
          LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
            ' WAV redraw OK - HeapKB=' + IntToStr(GetDesktopHeapSizeKB) +
            ' GDI=' + IntToStr(GetCurrentGDICount) +
            ' USER=' + IntToStr(GetCurrentUSERCount) +
            ' MouseDown=' + BoolToStr(FMouseIsDown, True) +
            ' Playing=' + BoolToStr(FIsPlaying, True) +
            ' AppUptimeSec=' + IntToStr(GetSecondsSinceAppStart));
        end;

        break;
      except
        on E: EOutOfResources do
        begin
          Inc(PaintRetryCount);
          // TEMP DIAGNOSTIC LOGGING - remove once the disappearing/
          // overlapping subtitle text issue is fully tracked down.
          // GDI/USER counts and desktop heap size are read right here, at
          // the moment of the failure itself, so the log shows the real
          // levels instead of an estimate from Task Manager's slower
          // sampling. HeapKB is the direct measurement (see
          // GetDesktopHeapSizeKB) - GDI/USER stayed flat throughout the
          // last investigation, so this is what we actually need to know
          // this time.
          if PaintRetryCount > 2 then
            LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
              ' WAV redraw: EOutOfResources on attempt ' + IntToStr(PaintRetryCount) +
              ' - GIVING UP, frame left incomplete' +
              ' - HeapKB=' + IntToStr(GetDesktopHeapSizeKB) +
              ' GDI=' + IntToStr(GetCurrentGDICount) +
              ' USER=' + IntToStr(GetCurrentUSERCount) +
              ' MouseDown=' + BoolToStr(FMouseIsDown, True) +
              ' Playing=' + BoolToStr(FIsPlaying, True) +
              ' AppUptimeSec=' + IntToStr(GetSecondsSinceAppStart))
          else
            LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
              ' WAV redraw: EOutOfResources on attempt ' + IntToStr(PaintRetryCount) +
              ' - retrying' +
              ' - HeapKB=' + IntToStr(GetDesktopHeapSizeKB) +
              ' GDI=' + IntToStr(GetCurrentGDICount) +
              ' USER=' + IntToStr(GetCurrentUSERCount) +
              ' MouseDown=' + BoolToStr(FMouseIsDown, True) +
              ' Playing=' + BoolToStr(FIsPlaying, True) +
              ' AppUptimeSec=' + IntToStr(GetSecondsSinceAppStart));
          if PaintRetryCount > 2 then
            break; // give up quietly, same as before - a later redraw will retry
          FOffscreen.Canvas.Draw(0, 0, FOffscreenWAV);
        end;
      end;
    until False;
  finally
    FOffscreen.Canvas.Unlock;
  end;
  // TODO : separate cursors painting, and use xor tricks to paint cursors

  // FIX: rapid mouse movement over subtitle gaps (min-blank hover) was
  // calling this with only [uvfRange] set, many times per second. Forcing
  // a synchronous Repaint every time caused visible flickering, especially
  // in the ruler area below, even though its content never changed.
  // For that case, invalidate only the waveform sub-rectangle (explicitly
  // excluding the ruler's screen area) so the OS repaint this triggers
  // physically cannot touch the ruler's pixels at all -- not just "batch"
  // requests via a plain Invalidate, but fully isolate the two areas.
  //
  // The same applies when Immediate is True and only uvfRange is set --
  // e.g. dragging a subtitle's start/stop time. That still needs the
  // repaint to happen synchronously (real-time feedback while dragging),
  // but a plain Repaint hits the *entire* control including the
  // mini-scrollbar below, which a range-only update never actually
  // redraws internally -- flickering it on every single mouse-move for
  // no visual reason. RepaintWavAreaOnly gives the same immediacy while
  // constraining the actual screen repaint to the WAV sub-rect only.
  if Immediate then
  begin
    if (UpdateViewFlags = [uvfRange]) then
      RepaintWavAreaOnly
    else
      Repaint;
  end
  else
    InvalidateWavAreaOnly;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.InvalidateWavAreaOnly;
var
  R : TRect;
begin
  R := ClientRect;
  R.Bottom := GetWavCanvasHeight; // excludes ruler and scrollbar entirely
  Windows.InvalidateRect(Handle, @R, False);
end;

// Same restricted rect as InvalidateWavAreaOnly (WAV area only, ruler and
// mini-scrollbar excluded), but forces the repaint to happen synchronously
// right away via UpdateWindow instead of waiting for the next message-loop
// idle point -- for callers (dragging a subtitle's start/stop time) that
// need real-time visual feedback as the mouse moves, not just eventually.
// Safe to restrict to this sub-rect here specifically because a plain
// [uvfRange] update (no uvfPageSize/uvfPosition) never touches the ruler
// or rebuilds the waveform bitmap internally either -- it only repaints
// the range/selection/cursor overlay onto the already-cached WAV bitmap
// -- so constraining the actual screen repaint to match doesn't skip
// anything that would otherwise have been redrawn.
procedure TWAVDisplayer.RepaintWavAreaOnly;
var
  R : TRect;
begin
  R := ClientRect;
  R.Bottom := GetWavCanvasHeight;
  Windows.InvalidateRect(Handle, @R, False);
  Windows.UpdateWindow(Handle);
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.Paint;
var NewWidth, NewHeight : Integer;
    CopyRect : TRect;
begin
  NewWidth := Width;
  NewHeight := Height - FScrollBar.Height;
  if NewWidth < 1 then NewWidth := 1;
  if NewHeight < 1 then NewHeight := 1;
  if (FOffscreen.Width <> NewWidth) or (FOffscreen.Height <> NewHeight) then
  begin
    UpdateView([uvfPageSize]);
  end;

  // FIX: Canvas.ClipRect (driven by the OS's reported update/invalid
  // region) was, at least on some repaints, extending past FOffscreen's
  // actual height -- which covers only the waveform+ruler area, not the
  // mini-scrollbar row below it. Copying using that oversized rect could
  // paint stray/undefined pixel data over the scrollbar's thumb, visible
  // as it flashing a wrong color, even though the thumb's own Color
  // property and Paint were never touched. Clamp explicitly so this can
  // never happen regardless of what the OS-reported ClipRect claims.
  CopyRect := Canvas.ClipRect;
  if CopyRect.Bottom > FOffscreen.Height then
    CopyRect.Bottom := FOffscreen.Height;
  if CopyRect.Right > FOffscreen.Width then
    CopyRect.Right := FOffscreen.Width;

  Canvas.CopyRect(CopyRect, FOffscreen.Canvas, CopyRect);
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.FindSnappingPoint(PosMs : Integer; ARangeList : TRangeList) : Integer;
var Candidate : Integer;
    SnappingDistanceTime : Integer;
    Idx, IdxForward, IdxBackward : Integer;
    DistForward, DistBackward : Integer;
const SNAPPING_DISTANCE_PIXEL : Integer = 8;
begin
  Result := -1;
  Candidate := -1;

  SnappingDistanceTime := PixelToTime(SNAPPING_DISTANCE_PIXEL);

  if (FMinimumBlank > 0) then
  begin
    if (FMinBlankInfo1.Exists) then
    begin
      Candidate := FMinBlankInfo1.GetSnappingPoint(FMinimumBlank);
      if Abs(Candidate - PosMs) <= SnappingDistanceTime then
      begin
        Result := Candidate;
        Exit;
      end;
    end;

    if (FMinBlankInfo2.Exists) then
    begin
      Candidate := FMinBlankInfo2.GetSnappingPoint(FMinimumBlank);
      if Abs(Candidate - PosMs) <= SnappingDistanceTime then
      begin
        Result := Candidate;
        Exit;
      end;
    end;
  end;

  if FSceneChangeEnabled and (System.Length(FSceneChangeList) > 0) then
  begin
    Idx := BinarySearch(FSceneChangeList, PosMs);

    // Search forward for a not filtered scene change
    IdxForward := Idx;
    while (IdxForward < System.Length(FSceneChangeList))
           and IsFilteredSceneChange(FSceneChangeList[IdxForward], ARangeList) do
    begin
      Inc(IdxForward);
    end;

    // Search backward for a not filtered scene change
    IdxBackward := Idx - 1;
    while (IdxBackward >= 0) and IsFilteredSceneChange(FSceneChangeList[IdxBackward], ARangeList) do
    begin
      Dec(IdxBackward);
    end;

    if (FSelectionOrigin = -1) then
    begin
      // Choose the closest one
      if (IdxForward < System.Length(FSceneChangeList)) and (IdxBackward >= 0) then
      begin
        DistForward := FSceneChangeList[IdxForward] - FSceneChangeStartOffset - PosMs;
        DistBackward := PosMs - FSceneChangeList[IdxBackward] + FSceneChangeStopOffset;

        if (DistForward < DistBackward) then
          Candidate := FSceneChangeList[IdxForward] - FSceneChangeStartOffset
        else
          Candidate := FSceneChangeList[IdxBackward] + FSceneChangeStopOffset;
      end
      else if (IdxBackward >= 0) then
      begin
        Candidate := FSceneChangeList[IdxBackward] + FSceneChangeStopOffset;
      end
      else if (IdxForward < System.Length(FSceneChangeList)) then
      begin
        Candidate := FSceneChangeList[IdxForward] - FSceneChangeStartOffset;
      end;

      if (Candidate <> -1) and (Abs(Candidate - PosMs) <= SnappingDistanceTime) then
      begin
        Result := Candidate;
      end;
    end
    else
    begin
      // Check forward
      if (IdxForward < System.Length(FSceneChangeList)) and (FSelectionOrigin < FSceneChangeList[IdxForward]) then
      begin
        Candidate := FSceneChangeList[IdxForward] - FSceneChangeStartOffset;
        if Abs(Candidate - PosMs) <= SnappingDistanceTime then
        begin
          Result := Candidate;
          Exit;
        end;
      end;

      // Check backward
      if (IdxBackward >= 0) and (FSelectionOrigin > FSceneChangeList[IdxBackward]) then
      begin
        Candidate := FSceneChangeList[IdxBackward] + FSceneChangeStopOffset;
        if Abs(Candidate - PosMs) <= SnappingDistanceTime then
        begin
          Result := Candidate;
          Exit;
        end;
      end;
    end;
  end;
end;

function TWAVDisplayer.FindCorrectedSnappingPoint(PosMs : Integer; ARangeList : TRangeList) : Integer;
begin
  Result := FindSnappingPoint(PosMs, ARangeList);
  if (Result = -1) or (not FEnableMouseAntiOverlapping) then
  begin
    Exit;
  end;

  // Do a correction here
  if (FMinSelTime <> -1) and (Result < FMinSelTime) then
    Result := FMinSelTime;

  if (FMaxSelTime <> -1) and (Result > FMaxSelTime) then
    Result := FMaxSelTime;
end;



//------------------------------------------------------------------------------

procedure TWAVDisplayer.MouseDownCoolEdit(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer; var UpdateFlags : TUpdateViewFlags; ARangeList : TRangeList);
var NewCursorPos : Integer;
    ClipKaraokeRect , ClipSubRect : TRect;
    x1, x2, i, SnappingPos : Integer;
begin
  if (ssLeft in Shift) then
  begin

    if (FDynamicEditMode = demKaraoke) and Assigned(FDynamicSelRange) then
    begin
      if (FDynamicEditTime >= 0) and (FDynamicEditTime < System.Length(FDynamicSelRange.SubTime)) then
      begin
        FOldKaraokeSubTime := FDynamicSelRange.SubTime[FDynamicEditTime];
        // Re-adjust mouse cursor position
        X := TimeToPixel(FDynamicSelRange.SubTime[FDynamicEditTime] - FPositionMs);
        Windows.SetCursorPos(X + ClientOrigin.X, Y + ClientOrigin.Y);
        // Limit mouse cursor position
        if (FDynamicEditTime = 0) then
          x1 := TimeToPixel(FDynamicSelRange.StartTime - FPositionMs)
        else
          x1 := TimeToPixel(FDynamicSelRange.SubTime[FDynamicEditTime-1] - FPositionMs);

        if (FDynamicEditTime < System.Length(FDynamicSelRange.SubTime)-1) then
          x2 := TimeToPixel(FDynamicSelRange.SubTime[FDynamicEditTime+1] - FPositionMs)
        else
          x2 := TimeToPixel(FDynamicSelRange.StopTime - FPositionMs);

        ClipKaraokeRect.Left := (x1 + 3);
        ClipKaraokeRect.Right := (x2 - 2);
        ClipKaraokeRect.Top := 0;
        ClipKaraokeRect.Bottom := Height;
        // Convert in screen coordinate
        OffsetRect(ClipKaraokeRect, ClientOrigin.X, ClientOrigin.Y);
        ClipCursor(@ClipKaraokeRect);
      end;
      Exit;
    end;

    if(FSelectedKaraokeIndex <> -1) then
    begin
      FSelectedKaraokeIndex := -1;
      FSelectedKaraokeRange := nil;
      if Assigned(FOnSelectedKaraokeRange) then
        FOnSelectedKaraokeRange(Self, nil);
    end;

    // Re-adjust mouse cursor position
    if (FDynamicEditMode = demStart) or (FDynamicEditMode = demStop) then
    begin
      X := TimeToPixel(FDynamicEditTime - FPositionMs);
      Windows.SetCursorPos(X + ClientOrigin.X, Y + ClientOrigin.Y);
    end;
    NewCursorPos := PixelToTime(X) + FPositionMs;

    // Snapping
    if (not (ssCtrl in Shift)) and (FDynamicEditMode <> demKaraoke) and (FSnappingEnabled) then
    begin
      SnappingPos := FindCorrectedSnappingPoint(NewCursorPos, ARangeList);
      if (SnappingPos <> -1) then
      begin
        NewCursorPos := SnappingPos;
      end
    end;

    if (ssShift in Shift) or (FDynamicEditMode = demStart) or (FDynamicEditMode = demStop) then
    begin
      if Assigned(FDynamicSelRange) and (FDynamicSelRange <> FSelectedRange) then
      begin
        SetSelectedRangeEx(FDynamicSelRange, False);
        Include(UpdateFlags, uvfSelection);
        if Assigned(FOnSelectedRange) then
          FOnSelectedRange(Self, FSelectedRange, True);
      end;

      // Selection modification using shift key
      if (NewCursorPos > FSelection.StartTime + ((FSelection.StopTime - FSelection.StartTime) div 2)) then
      begin
        // We are close to the end of the selection
        if SelectionIsEmpty then
        begin
          if (NewCursorPos > FCursorMs) then
          begin
            FSelection.StopTime := NewCursorPos;
            FSelection.StartTime := FCursorMs;
          end else begin
            FSelection.StopTime := FCursorMs;
            FSelection.StartTime := NewCursorPos;
          end;
        end
        else
          FSelection.StopTime := NewCursorPos;
        FSelectionOrigin := FSelection.StartTime;
      end else begin
        // We are close to the start of the selection
        FSelection.StartTime := NewCursorPos;
        FSelectionOrigin := FSelection.StopTime;
      end;
      if Assigned(FSelectedRange) then
      begin
        FNeedToSortSelectedSub := True;
        FRangeOldStart := FSelectedRange.StartTime;
        FRangeOldStop := FSelectedRange.StopTime;
        FSelectedRange.StartTime := FSelection.StartTime;
        FSelectedRange.StopTime := FSelection.StopTime;
        Include(UpdateFlags, uvfRange);
        if Assigned(FOnSelectedRangeChange) and (FDynamicEditMode = demNone) then
          FOnSelectedRangeChange(Self);
      end;
      if Assigned(FOnSelectionChange) then
        FOnSelectionChange(Self);
      Include(UpdateFlags, uvfSelection);
    end else begin
      if (FSelection.StartTime <> FSelection.StopTime) then
        Include(UpdateFlags, uvfSelection); // clear selection
      FSelectionOrigin := NewCursorPos;
      SetSelectedRangeEx(nil, False);
    end;

    if (FEnableMouseAntiOverlapping = True) then
    begin
      // Clip mouse left/right position to avoid overlapp on previous/next subtitle
      x1 := 0;
      x2 := Width;
      FMinSelTime := -1;
      FMaxSelTime := -1;
      i := ARangeList.FindInsertPos(NewCursorPos,-1);
      if (i >= 0) then
      begin
        if Assigned(FSelectedRange) then
        begin
          if(NewCursorPos = FSelectedRange.StartTime) then
          begin
            if (i > 0) then
            begin
              FMinSelTime := ARangeList[i-1].StopTime + 1;
              x1 := TimeToPixel(FMinSelTime - FPositionMs);
            end;
            FMaxSelTime := FSelectedRange.StopTime - 1;
            x2 := TimeToPixel(FMaxSelTime - FPositionMs);
          end
          else
          begin
            // TODO : better change stop when ovelapping on next sub ???
            FMinSelTime := FSelectedRange.StartTime + 1;
            x1 := TimeToPixel(FMinSelTime - FPositionMs );
            if(i < ARangeList.Count) then
            begin
              FMaxSelTime := ARangeList[i].StartTime - 1;
              x2 := TimeToPixel(FMaxSelTime - FPositionMs);
            end;
          end;
        end
        else
        begin
          if (i > 0) and
             (NewCursorPos >= ARangeList[i-1].StartTime) and
             (NewCursorPos <= ARangeList[i-1].StopTime) then
          begin
            // Selection only INSIDE subtitle range
          end
          else
          begin
            // Selection only OUTSIDE subtitle range
            if (i > 0) then
            begin
              FMinSelTime := ARangeList[i-1].StopTime  + 1;
              x1 := TimeToPixel(FMinSelTime - FPositionMs);
            end;
            if(i < ARangeList.Count) then
            begin
              FMaxSelTime := ARangeList[i].StartTime - 1;
              x2 := TimeToPixel(FMaxSelTime - FPositionMs);
            end;
          end;
        end;
      end;
      Constrain(x1, 0, Width);
      Constrain(x2, 0, Width);
      // allow the cursor to go a bit further than allowed, we will do the real
      // clipping based on FMinSelTime and FMaxSelTime.
      ClipSubRect.Left := x1-2;
      ClipSubRect.Right := x2+3;
      ClipSubRect.Top := 0;
      ClipSubRect.Bottom := Height;
      // Convert in screen coordinate
      OffsetRect(ClipSubRect, ClientOrigin.X, ClientOrigin.Y);
      ClipCursor(@ClipSubRect);
    end;

    if (FCursorMs <> NewCursorPos) and (FDynamicEditMode = demNone) then
    begin
      FCursorMs := NewCursorPos;
      if Assigned(FOnCursorChange) then
        FOnCursorChange(Self);
      Include(UpdateFlags, uvfCursor);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.MouseDownSSA(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer; var UpdateFlags : TUpdateViewFlags; ARangeList : TRangeList);
var NewCursorPos : Integer;
    SnappingPos : Integer;
begin
  NewCursorPos := PixelToTime(X) + FPositionMs;
  if(FSelectedKaraokeIndex <> -1) then
  begin
    FSelectedKaraokeIndex := -1;
    FSelectedKaraokeRange := nil;
    if Assigned(FOnSelectedKaraokeRange) then
      FOnSelectedKaraokeRange(Self, nil);
  end;

  // Snapping
  if (not (ssCtrl in Shift)) and (FSnappingEnabled) then
  begin
    SnappingPos := FindCorrectedSnappingPoint(NewCursorPos, ARangeList);
    if (SnappingPos <> -1) then
    begin
      NewCursorPos := SnappingPos;
    end
  end;

  if (ssLeft in Shift) then
  begin
    if SelectionIsEmpty then
    begin
      if (NewCursorPos < FCursorMs) then
      begin
        FSelection.StartTime := NewCursorPos;
        FSelection.StopTime := FCursorMs;
        FSelectionOrigin := FCursorMs;
      end
      else
        FSelectionOrigin := NewCursorPos;
    end
    else
    begin
      if (NewCursorPos < FSelection.StopTime) then
      begin
        FSelection.StartTime := NewCursorPos;
        FSelectionOrigin := FSelection.StopTime;
      end
      else
      begin
        FSelectionOrigin := NewCursorPos;
        SetSelectedRangeEx(nil, False);
      end;
    end;
  end;

  if (ssRight in Shift) and (not(ssShift in Shift)) then
  begin
    if SelectionIsEmpty then
    begin
      if (NewCursorPos > FCursorMs) then
      begin
        FSelection.StopTime := NewCursorPos;
        FSelection.StartTime := FCursorMs;
        FSelectionOrigin := FCursorMs;
      end
      else
        FSelectionOrigin := NewCursorPos;
    end
    else
    begin
      if (NewCursorPos > FSelection.StartTime) then
      begin
        FSelection.StopTime := NewCursorPos;
        FSelectionOrigin := FSelection.StartTime;
      end
      else
      begin
        FSelectionOrigin := NewCursorPos;
        SetSelectedRangeEx(nil, False);
      end;
    end;
  end;

  if (ssRight in Shift) or (ssLeft in Shift) then
  begin
    if Assigned(FSelectedRange) then
    begin
      FNeedToSortSelectedSub := True;
      FRangeOldStart := FSelectedRange.StartTime;
      FRangeOldStop := FSelectedRange.StopTime;
      FSelectedRange.StartTime := FSelection.StartTime;
      FSelectedRange.StopTime := FSelection.StopTime;
      Include(UpdateFlags, uvfRange);
      if Assigned(FOnSelectedRangeChange) then
        FOnSelectedRangeChange(Self);
    end;
    if Assigned(FOnSelectionChange) then
      FOnSelectionChange(Self);
    Include(UpdateFlags, uvfSelection);
  end;

  if (FCursorMs <> NewCursorPos) and (not (ssMiddle in Shift)) then
  begin
    FCursorMs := NewCursorPos;
    if Assigned(FOnCursorChange) then
      FOnCursorChange(Self);
    Include(UpdateFlags, uvfCursor);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var UpdateFlags : TUpdateViewFlags;
    ARangeList : TRangeList;
begin
  inherited;
  UpdateFlags := [];

  if (ssDouble in Shift) or (FLengthMs = 0) then
    Exit;

  if (not InRange(X, 0, Width)) then
    Exit;

  FMouseIsDown := True;

  ARangeList := GetDisplayRangeListAt(Y);
  Case FSelMode of
    smCoolEdit : MouseDownCoolEdit(Button, Shift, X, Y, UpdateFlags, ARangeList);
    smSSA : MouseDownSSA(Button, Shift, X, Y, UpdateFlags, ARangeList);
  end; // case

  if (ssMiddle in Shift) then // Middle button = precision time scrolling activated
  begin
    Cursor := crHandPoint;
    MouseCapture := True;
    FScrollOrigin := PixelToTime(X);
  end;

  UpdateView(UpdateFlags);
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.CheckSubtitleForDynamicSelection(Range : TRange;
  CursorPosMs, RangeSelWindow : Integer; X,Y : Integer; ARangeList : TRangeList) : Boolean;
var NewDynamicEditMode : TDynamicEditMode;
    i : Integer;
    CanvasHeight : Integer;
    y1, y2 : Integer;
begin
  Result := False;
  NewDynamicEditMode := demNone;

  if (((Range.StopTime - Range.StartTime) / RangeSelWindow) > 2) then
  begin
    CanvasHeight := GetWavCanvasHeight;
    if (Y > 0) and (Y < CanvasHeight) then
    begin
      if (Abs(CursorPosMs - Range.StartTime) < RangeSelWindow) then
      begin
        NewDynamicEditMode := demStart;
        FDynamicEditTime := Range.StartTime;
      end
      else if (Abs(Range.StopTime - CursorPosMs) < RangeSelWindow) then
      begin
        NewDynamicEditMode := demStop;
        FDynamicEditTime := Range.StopTime;
      end
      else
      begin
        // Karaoke check
        //CanvasHeight := GetWavCanvasHeight;
        y1 := CanvasHeight div 10;
        y2 := (CanvasHeight * 9) div 10;
        if (Y > y1) and (Y < y2) then
        begin
          // todo : search for the closer time
          for i:=0 to System.Length(Range.SubTime)-1 do
          begin
            if(Abs(CursorPosMs - Range.SubTime[i]) < RangeSelWindow) then
            begin
              NewDynamicEditMode := demKaraoke;
              FDynamicEditTime := i;
              Break;
            end;
          end;
        end;
      end;
    end;
  end;

  if (NewDynamicEditMode <> demNone) then
  begin
    Result := True;
    Cursor := crHSplit;
    FDynamicEditMode := NewDynamicEditMode;
    FDynamicSelRangeOld := FDynamicSelRange;
    if (Range <> FSelection) then
      FDynamicSelRange := Range
    else if Assigned(FSelectedRange) then
      FDynamicSelRange := FSelectedRange
    else
      FDynamicSelRange := nil;
  end;

  if (FDynamicSelRange <> FDynamicSelRangeOld) then
  begin
    if Assigned(FDynamicSelRange) and ((FDynamicEditMode = demStart) or (FDynamicEditMode = demStop)) then
    begin
      SetMinBlankAt(FDynamicSelRange.StartTime, ARangeList)
    end;
    // FIX: this is called from within MouseMove while just hovering (not
    // dragging) near a subtitle's start/end edge -- same reasoning as the
    // throttled call at the end of MouseMove itself applies here.
    //
    // FIX (follow-up, then reverted): forcing Immediate := True here
    // removed the natural throttling Windows does on rapid successive
    // InvalidateRect calls (deferred/coalesced into fewer actual paints).
    // It did close the small staleness window this was meant to fix, but
    // made every micro mouse-move near an edge trigger an immediate,
    // synchronous full redraw instead - a big jump in how often the
    // expensive PaintOnCanvas path runs during ordinary hovering. That
    // appears to have made the existing rare transient redraw issue *more*
    // likely to hit, not less - a subsequent report showed a much more
    // severe symptom (overlapping/garbled text from multiple frames at
    // once) than the original single-frame staleness this was chasing.
    // Reverted back to the original conditional value while this gets
    // investigated further, rather than risk trading a small cosmetic
    // flicker for something worse.
    UpdateView([uvfRange], FMouseIsDown);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.MouseMove(Shift: TShiftState; X, Y: Integer);
const
  // ~30 redraws/sec while dragging - see the FIX comment further below,
  // at the throttled UpdateView call, for the full explanation.
  MIN_DRAG_REDRAW_INTERVAL_MS = 33;
var NewCursorPos, CursorPosMs, SnappingPos : Integer;
    ScrollDiff : Integer;
    DiffMuliplier : Integer;
    UpdateFlags : TUpdateViewFlags;
    RangeUnder : TRange;
    RangeSelWindow : Integer;
    ARangeList : TRangeList;
begin
  inherited;

  if (ssDouble in Shift) or (FLengthMs = 0) then
    Exit;

  // Wrapped in try/except for the same reason as the "FIX" comment on
  // MouseUp below: this handler runs continuously while dragging (editing
  // a subtitle's timing, resizing a selection, etc.) and can trigger a
  // redraw/bitmap resize on every mouse pixel moved. If that redraw ever
  // fails with a transient EOutOfResources (Windows briefly refusing a GDI
  // allocation - observed in practice, unrelated to any leak in this app;
  // see the "Out of system resources" investigation), the exception used
  // to abort MouseMove with the drag state (FMouseIsDown, mouse capture,
  // ClipCursor) still fully engaged and nothing left to release it -
  // leaving the mouse feeling "stuck" inside the waveform, since the
  // modal error dialog disables the window and can swallow the button-up
  // that follows. Catching it here, cleaning up exactly like a cancelled
  // drag (same fields as MouseUp/CMCancelMode), and re-raising preserves
  // the original error message while guaranteeing the drag always ends
  // cleanly, transient failure or not.
  try
    UpdateFlags := [];

  ARangeList := GetDisplayRangeListAt(Y);

  if (FMouseIsDown) then
  begin
    case FSelMode of
    smCoolEdit :
      begin
        if (ssLeft in Shift) then
        begin
          Constrain(X, 0, Width);
          NewCursorPos := PixelToTime(X) + FPositionMs;

          // Make sur to clip selection
          if(FMinSelTime <> -1) then
          begin
            Constrain(NewCursorPos, FMinSelTime, MaxInt);
          end;
          if(FMaxSelTime <> -1) then
          begin
            Constrain(NewCursorPos, 0, FMaxSelTime);
          end;

          // Snapping
          if (not (ssCtrl in Shift)) and (FDynamicEditMode <> demKaraoke) and (FSnappingEnabled) then
          begin
            SnappingPos := FindCorrectedSnappingPoint(NewCursorPos, ARangeList);
            if (SnappingPos <> -1) then
            begin
              NewCursorPos := SnappingPos;
            end;
          end;

          if (FDynamicEditMode = demKaraoke) and Assigned(FDynamicSelRange) then
          begin
            if (FDynamicEditTime >= 0) and (FDynamicEditTime < System.Length(FDynamicSelRange.SubTime)) then
            begin
              FDynamicSelRange.SubTime[FDynamicEditTime] := NewCursorPos;
              Include(UpdateFlags, uvfRange);
              if (FSelectedKaraokeIndex <> -1) then
              begin
                // Update selection according to selected karaoke range
                FDynamicSelRange.GetSubTimeRangeAt(FSelectedKaraokeIndex, FSelection);
                if Assigned(FOnSelectionChange) then
                  FOnSelectionChange(Self);
                if Assigned(FOnKaraokeChange) then
                  FOnKaraokeChange(Self);
                Include(UpdateFlags, uvfSelection);
              end;
            end;
          end;

          if (FSelectionOrigin <> -1) and (FSelectionOrigin <> NewCursorPos) then
          begin
            // Update selection
            if (NewCursorPos > FSelectionOrigin) then
            begin
                FSelection.StartTime := FSelectionOrigin;
                FSelection.StopTime := NewCursorPos;
            end else begin
                FSelection.StartTime := NewCursorPos;
                FSelection.StopTime := FSelectionOrigin;
            end;
            if Assigned(FSelectedRange) then
            begin
              FNeedToSortSelectedSub := True;
              if (FSelectedRange.StartTime <> FSelection.StartTime) or
                 (FSelectedRange.StopTime <> FSelection.StopTime) then
              begin
                FSelectedRange.StartTime := FSelection.StartTime;
                FSelectedRange.StopTime := FSelection.StopTime;
                Include(UpdateFlags, uvfRange);
                if Assigned(FOnSelectedRangeChange) then
                  FOnSelectedRangeChange(Self);
              end;
            end;
            if Assigned(FOnSelectionChange) then
              FOnSelectionChange(Self);
            Include(UpdateFlags, uvfSelection);
          end;

          if (FCursorMs <> NewCursorPos) and (FDynamicEditMode = demNone) then
          begin
            FCursorMs := NewCursorPos;
            if Assigned(FOnCursorChange) then
              FOnCursorChange(Self);
            Include(UpdateFlags,uvfCursor);
          end;
        end;
      end;

    smSSA :
      begin
        if (ssLeft in Shift) or (ssRight in Shift) then
        begin
          Constrain(X, 0, Width);
          NewCursorPos := PixelToTime(X) + FPositionMs;
          
          // Snapping
          if (not (ssCtrl in Shift)) and (FSnappingEnabled) then
          begin
            SnappingPos := FindCorrectedSnappingPoint(NewCursorPos, ARangeList);
            if (SnappingPos <> -1) then
            begin
              NewCursorPos := SnappingPos;
            end
          end;

          if (FCursorMs <> NewCursorPos) then
          begin
            FCursorMs := NewCursorPos;

            if (FSelectionOrigin <> -1) then
            begin
              // Update selection
              if (FCursorMs > FSelectionOrigin) then
              begin
                  FSelection.StartTime := FSelectionOrigin;
                  FSelection.StopTime := FCursorMs;
              end else begin
                  FSelection.StartTime := FCursorMs;
                  FSelection.StopTime := FSelectionOrigin;
              end;
              if Assigned(FSelectedRange) then
              begin
                FNeedToSortSelectedSub := True;
                FSelectedRange.StartTime := FSelection.StartTime;
                FSelectedRange.StopTime := FSelection.StopTime;
                Include(UpdateFlags,uvfRange);
                if Assigned(FOnSelectedRangeChange) then
                  FOnSelectedRangeChange(Self);
              end;
              if Assigned(FOnSelectionChange) then
                FOnSelectionChange(Self);
              Include(UpdateFlags,uvfSelection);
            end;

            if Assigned(FOnCursorChange) then
              FOnCursorChange(Self);
            Include(UpdateFlags,uvfCursor);
          end;
        end;
      end;
    end; // case

    if (ssMiddle in Shift) then
    begin
      // pseudo "pixel accurate" scrolling
      SetAutoScrollInternal(False);
      if (ssShift in Shift) then DiffMuliplier := 4 else DiffMuliplier := 1;
      ScrollDiff := PixelToTime(X) - FScrollOrigin;
      SetPositionMs(FPositionMs - (ScrollDiff*DiffMuliplier));
      FScrollOrigin := PixelToTime(X);
    end;
  end
  else if (ARangeList.Editable) then
  begin
    Constrain(X, 0, Width);
    CursorPosMs := PixelToTime(X) + FPositionMs;

    // "Dynamic selection"
    if (FSelMode = smCoolEdit) and (Shift = []) then
    begin
      // Find a subtitle under the mouse
      RangeSelWindow := PixelToTime(4);
      if (RangeSelWindow < 1) then RangeSelWindow := 1;

      // First pass : check only inside sub
      RangeUnder := ARangeList.FindFirstRangeAt(CursorPosMs, 0);
      while Assigned(RangeUnder) do
      begin
        if CheckSubtitleForDynamicSelection(RangeUnder, CursorPosMs, RangeSelWindow, X, Y, ARangeList) then
          Exit;
        RangeUnder := ARangeList.FindNextRange;
      end;

      // 2nd pass : Wider search
      RangeSelWindow := PixelToTime(2);
      if (RangeSelWindow < 1) then RangeSelWindow := 1;
      RangeUnder := ARangeList.FindFirstRangeAt(CursorPosMs, RangeSelWindow);
      while Assigned(RangeUnder) do
      begin
        if CheckSubtitleForDynamicSelection(RangeUnder, CursorPosMs, RangeSelWindow, X, Y, ARangeList) then
          Exit;
        RangeUnder := ARangeList.FindNextRange;
      end;

      // Check selection
      if (not SelectionIsEmpty) then
      begin
        RangeSelWindow := PixelToTime(4);
        if (RangeSelWindow < 1) then RangeSelWindow := 1;
        if CheckSubtitleForDynamicSelection(FSelection, CursorPosMs, RangeSelWindow, X, Y, ARangeList) then
          Exit;
      end;
    end;
    
    if SetMinBlankAt(CursorPosMs, ARangeList) then
    begin
      Include(UpdateFlags, uvfRange);
    end;
    Cursor := crIBeam;
    FDynamicEditMode := demNone;
    FDynamicSelRangeOld := FDynamicSelRange;
    FDynamicSelRange := nil;
    if (FDynamicSelRange <> FDynamicSelRangeOld) then
    begin
      Include(UpdateFlags, uvfRange);
    end;
  end
  else
  begin
    // To clear min blank info
    if SetMinBlankAt(-1, ARangeList) then
    begin
      Include(UpdateFlags, uvfRange);
    end;
    Cursor := crIBeam;
    FDynamicEditMode := demNone;
    FDynamicSelRangeOld := FDynamicSelRange;
    FDynamicSelRange := nil;
    if (FDynamicSelRange <> FDynamicSelRangeOld) then
    begin
      Include(UpdateFlags, uvfRange);
    end;
  end;

  // Hover-only updates (mouse button NOT down -- e.g. moving over a
  // subtitle gap to show/hide the min-blank shadow, or hovering near a
  // subtitle's start/end edge to show a resize cursor) can fire very
  // rapidly as the mouse moves, so let them batch via Invalidate instead
  // of forcing an immediate Repaint every time. Actual dragging keeps the
  // previous immediate behavior, since that needs instant visual feedback.
  //
  // FIX: while actively dragging, cap how often that immediate redraw is
  // allowed to happen (~30/sec, MIN_DRAG_REDRAW_INTERVAL_MS below) rather
  // than forcing one on every single raw mouse-move message - Windows can
  // deliver far more of those per second than are ever visible to the
  // eye, and each one was repeating the same fragile AlphaBlend-based
  // redraw. Frames that arrive faster than the cap still update via a
  // queued Invalidate (nothing is lost, nothing is skipped) - only the
  // forced-synchronous redraw is rate-limited. See the "Out of system
  // resources" investigation this addresses.
  if FMouseIsDown and (GetTickCount - FLastDragRedrawTick < MIN_DRAG_REDRAW_INTERVAL_MS) then
    UpdateView(UpdateFlags, False)
  else
  begin
    UpdateView(UpdateFlags, FMouseIsDown);
    if FMouseIsDown then
      FLastDragRedrawTick := GetTickCount;
  end;
  except
    // Same cleanup as the "finally" block in MouseUp / CMCancelMode below -
    // see the comment at the top of this try block for why this exists.
    Cursor := crIBeam;
    MouseCapture := False;
    FMouseIsDown := False;
    FDynamicEditMode := demNone;
    FDynamicSelRange := nil;
    FSelectionOrigin := -1;
    FScrollOrigin := -1;
    FMinSelTime := -1;
    FMaxSelTime := -1;
    ClipCursor(nil);
    raise; // Preserve the original error - we're only ensuring cleanup, not hiding the problem.
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var ARangeList :TRangeList;
begin
  inherited;

  // FIX: everything below that releases the mouse (MouseCapture := False)
  // and unlocks the cursor (ClipCursor(nil)) used to sit at the very end
  // of this handler, unprotected. ClipCursor is set during a karaoke-edge
  // drag (see MouseDownCoolEdit/MouseDownSSA) to physically confine the
  // cursor to the screen area between the neighbouring markers -- if
  // *anything* above raised an exception before reaching the release
  // lines (a nil ARangeList, a throwing FOnSelectedRangeChanged/
  // FOnKaraokeChanged callback, etc.), the mouse capture and the cursor
  // clip were both left in place permanently: the user's cursor stays
  // physically locked inside the waveform with no way to click out of
  // it, since there is no other code path in this unit that ever calls
  // ClipCursor(nil) again. Wrapping the release in try/finally guarantees
  // it always runs, regardless of what happens above it.
  try
    ARangeList := GetDisplayRangeListAt(Y);

    //TODO : Add user setting for anti-empty-selection
    if ((FSelection.StopTime - FSelection.StartTime) < 40) and
      (not (Assigned(FSelectedRange) or Assigned(FDynamicSelRange) or
      Assigned(FSelectedKaraokeRange))) then
    begin
      ClearSelection;
    end;

    // The selected sub has changed, we need to keep range list sorted
    if FNeedToSortSelectedSub then
    begin
      if Assigned(FOnSelectedRangeChanged) and
         Assigned(FSelectedRange) then
      begin
        FOnSelectedRangeChanged(Self, FRangeOldStart, FRangeOldStop, FNeedToSortSelectedSub);
      end;
      // Make sure we keep the list sorted internally
      if Assigned(ARangeList) then
        ARangeList.FullSort;
      FNeedToSortSelectedSub := False;
    end;

      // TODO : auto clear karoke timing that are out of subtitle bound ???

    if (FDynamicEditMode = demKaraoke) and
       Assigned(FDynamicSelRange) and
       Assigned(FOnKaraokeChanged) then
    begin
      FOnKaraokeChanged(Self, FDynamicSelRange, FDynamicEditTime, FOldKaraokeSubTime);
    end;

    {
    if ((FDynamicEditMode = demStart) or
        (FDynamicEditMode = demStop)) and
       Assigned(FDynamicSelRange) and
       Assigned(FOnSelectedRangeChanged) then
    begin
      FOnSelectedRangeChanged(Self);
    end;
    }
  finally
    FSelectionOrigin := -1;
    FScrollOrigin := -1;
    FRangeOldStart := -1;
    FRangeOldStop := -1;
    FOldKaraokeSubTime := -1;
    Cursor := crIBeam;
    MouseCapture := False;
    FMouseIsDown := False;
    FDynamicEditMode := demNone;
    FDynamicSelRange := nil;
    FMinSelTime := -1;
    FMaxSelTime := -1;
    ClipCursor(nil);
  end;

  // FIX: guarantees the final frame after a drag is always fully, exactly
  // correct - the last MouseMove of a drag can legitimately have been
  // throttled (see MIN_DRAG_REDRAW_INTERVAL_MS there), which queues a
  // repaint rather than forcing one immediately. That queued repaint
  // reliably happens on its own almost immediately in practice, but this
  // makes it explicit and certain rather than relying on that timing,
  // costing nothing since the drag has already ended.
  Invalidate;

  // TODO : make this configurable (disabled for now)
  //RestoreAutoScroll;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.CMCancelMode(var Msg: TMessage);
begin
  inherited;
  // Same release logic as the "finally" block in MouseUp -- see the
  // comment on the declaration above for why this is needed. Only do
  // anything if a drag was actually in progress, so this is a no-op in
  // the overwhelmingly common case of just moving the mouse around.
  if FMouseIsDown then
  begin
    Cursor := crIBeam;
    MouseCapture := False;
    FMouseIsDown := False;
    FDynamicEditMode := demNone;
    FDynamicSelRange := nil;
    FSelectionOrigin := -1;
    FScrollOrigin := -1;
    FMinSelTime := -1;
    FMaxSelTime := -1;
    ClipCursor(nil);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.DblClick;
var idx : Integer;
    Range : TRange;
    MouseCursorPT : TPoint;
    CanvasHeight, y1, y2 : Integer;
    ARangeList :TRangeList;
begin
  inherited;

  // Disable subtitle selection for SSA mode
  if (FLengthMs = 0) or (SelMode = smSSA) then
    Exit;

  Windows.GetCursorPos(MouseCursorPT);
  MouseCursorPT := ScreenToClient(MouseCursorPT);
  ARangeList := GetDisplayRangeListAt(MouseCursorPT.Y);

  if (not ARangeList.Editable) then
    Exit;

  // Detect double click on start or stop timestamp
  if Assigned(FDynamicSelRange) then
  begin
    Case FDynamicEditMode of
    demStart :
      if Assigned(FOnRangeStartDblClick) then
      begin
        FOnRangeStartDblClick(Self, FDynamicSelRange);
        Exit;
      end;
    demStop :
      if Assigned(FOnRangeStopDblClick) then
      begin
        FOnRangeStopDblClick(Self, FDynamicSelRange);
        Exit;
      end;
    end;
  end;

  idx := ARangeList.GetRangeIdxAt(FCursorMs);
  if (idx = -1) then
    Exit;

  Range := ARangeList[idx];

  // Karaoke subtime selection
  if (System.Length(Range.SubTime) > 0) then
  begin
    CanvasHeight := GetWavCanvasHeight;
    y1 := CanvasHeight div 10;
    y2 := (CanvasHeight * 9) div 10;
    if (MouseCursorPT.Y > y1) and (MouseCursorPT.Y < y2) then
    begin
      FSelectedKaraokeIndex := Range.GetSubTimeRange(FCursorMs, FSelection);
      UpdateView([uvfSelection,uvfRange]);
      if Assigned(FOnSelectionChange) then
        FOnSelectionChange(Self);
      if Assigned(FOnSelectedKaraokeRange) then
        FOnSelectedKaraokeRange(Self, Range);
      FSelectedRange := nil;
      FSelectedKaraokeRange := Range;
      Exit;
    end
  end;

  // Full subtitle selection
  SetSelectedRangeEx(Range, False);
  UpdateView([uvfSelection, uvfRange]);
  if Assigned(FOnSelectedRange) then
    FOnSelectedRange(Self, FSelectedRange, False);
end;

//------------------------------------------------------------------------------

function Single2SmallInt(Value : Single) : SmallInt;
var i : Integer;
begin
  i := Round(Value * 32767);
  if (i > 32767) then i := 32767;
  if (i < -32768) then i := -32768;
  Result := i;
end;

procedure TWAVDisplayer.CreatePeakTab(WAVFile : TWAVFile);
var
    Buffer8 : TByteDynArray;
    Buffer16 : TSmallIntDynArray;
    Buffer32 : TSingleDynArray;
    i, j : Integer;
    PeakMax, PeakMin : SmallInt;
    PeakMax8, PeakMin8 : Byte;
    PeakMax32, PeakMin32 : Single;
    PeakMaxMax, PeakMinMin : SmallInt;
    MaxAbsoluteValue : Integer;
    NormFactor : Double;
    // FIX: the WAV file is read 1 MB at a time. It was read 10 ms of sound at
    // a time (160 bytes for the 8 kHz mono WAV VSS makes): hundreds of
    // thousands of reads, each one a round trip when the file is on a network
    // share - minutes instead of a second or two, the window not responding.
    ReadCache : TBytes;
    ReadCacheLen, ReadCachePos : Integer;
    LastPercent : Integer;

    procedure ReadWAVData(Dest : PByte; Count : Integer);
    var n : Integer;
    begin
      while Count > 0 do
      begin
        if ReadCachePos >= ReadCacheLen then
        begin
          ReadCacheLen := WAVFile.Read(Pointer(ReadCache), System.Length(ReadCache));
          ReadCachePos := 0;
          if ReadCacheLen <= 0 then
          begin
            ReadCacheLen := 0;
            Exit; // end of the file: the rest stays at zero
          end;
        end;
        n := Min(Count, ReadCacheLen - ReadCachePos);
        Move(ReadCache[ReadCachePos], Dest^, n);
        Inc(Dest, n);
        Inc(ReadCachePos, n);
        Dec(Count, n);
      end;
    end;

    // Once per percent, not once per 10 ms of sound.
    procedure NotifyProgress(Index : Integer);
    var Percent : Integer;
    begin
      if not Assigned(FOnPeakFileCreation) then
        Exit;
      Percent := (Int64(Index) * 100) div Integer(FPeakTabSize);
      if Percent = LastPercent then
        Exit;
      LastPercent := Percent;
      FOnPeakFileCreation(Self, pfcevtProgress, Percent);
    end;

begin
  SetLength(ReadCache, 1024 * 1024);
  ReadCacheLen := 0;
  ReadCachePos := 0;
  LastPercent := -1;
  if Assigned(FOnPeakFileCreation) then
    FOnPeakFileCreation(Self,pfcevtStart,0);

  // Get 1 peak value every ~10ms
  FSamplesPerPeak := WAVFile.SamplesPerSecond div 100;
  // Defensive guard: avoid a crash/Infinity if the WAV format header is
  // ever malformed (zero channels or an unusable sample rate).
  if (FSamplesPerPeak = 0) or (WAVFile.Channels = 0) then
  begin
    FPeakTabSize := 0;
    FPeakTab := nil;
    if Assigned(FOnPeakFileCreation) then
      FOnPeakFileCreation(Self,pfcevtStop,0);
    Exit;
  end;
  FPeakTabSize := Ceil((WAVFile.SamplesCount / FSamplesPerPeak) / WAVFile.Channels);
  // Allocate the big peak tab
  FPeakTab := nil;
  SetLength(FPeakTab, FPeakTabSize);

// WAV Data format  Maximum value    Minimum value	    Midpoint value
//     8-bit PCM	  255 (0xFF)       0	                128 (0x80)
//     16-bit PCM	  32,767 (0x7FFF)  - 32,768 (0x8000)	0

  PeakMaxMax := -32768;
  PeakMinMin := 32767;

  if (WAVFile.BitsPerSample = 8) then
  begin
    // Allocate the small buffer
    SetLength(Buffer8, FSamplesPerPeak * WAVFile.Channels);
    for i:=0 to FPeakTabSize-1 do
    begin
      ZeroMemory(Buffer8, FSamplesPerPeak * SizeOf(Shortint) * WAVFile.Channels);
      ReadWAVData(PByte(Buffer8), FSamplesPerPeak * SizeOf(Shortint) * WAVFile.Channels);
      PeakMax8 := 0;
      PeakMin8 := 255;
      for j:=0 to (FSamplesPerPeak * WAVFile.Channels)-1 do
      begin
        if Buffer8[j] > PeakMax8 then
          PeakMax8 := Buffer8[j];
        if Buffer8[j] < PeakMin8 then
          PeakMin8 := Buffer8[j];
      end;
      // Convert 8 bits to 16 bits
      PeakMax := ((PeakMax8 - 128) shl 8);
      PeakMin := ((PeakMin8 - 128) shl 8);

      FPeakTab[i].Max := PeakMax;
      FPeakTab[i].Min := PeakMin;

      if (PeakMax > PeakMaxMax) then
        PeakMaxMax := PeakMax;
      if (PeakMin < PeakMinMin) then
        PeakMinMin := PeakMin;

      NotifyProgress(i);
    end;
  end
  else if (WAVFile.BitsPerSample = 16) then
  begin
    // Allocate the small buffer
    SetLength(Buffer16, FSamplesPerPeak * WAVFile.Channels);
    for i:=0 to FPeakTabSize-1 do
    begin
      ZeroMemory(Buffer16, FSamplesPerPeak * SizeOf(SmallInt) * WAVFile.Channels);
      ReadWAVData(PByte(Buffer16), FSamplesPerPeak * SizeOf(SmallInt) * WAVFile.Channels);
      PeakMax := -32768;
      PeakMin := 32767;
      for j:=0 to (FSamplesPerPeak * WAVFile.Channels)-1 do
      begin
        if Buffer16[j] > PeakMax then
          PeakMax := Buffer16[j];
        if Buffer16[j] < PeakMin then
          PeakMin := Buffer16[j];
      end;
      FPeakTab[i].Max := PeakMax;
      FPeakTab[i].Min := PeakMin;

      if PeakMax > PeakMaxMax then
        PeakMaxMax := PeakMax;
      if PeakMin < PeakMinMin then
        PeakMinMin := PeakMin;

      NotifyProgress(i);
    end;
  end
  else if (WAVFile.BitsPerSample = 32) then
  begin
    // Allocate the small buffer
    SetLength(Buffer32, FSamplesPerPeak * WAVFile.Channels);
    for i:=0 to FPeakTabSize-1 do
    begin
      ZeroMemory(Buffer32, FSamplesPerPeak * SizeOf(Single) * WAVFile.Channels);
      ReadWAVData(PByte(Buffer32), FSamplesPerPeak * SizeOf(Single) * WAVFile.Channels);
      PeakMax32 := -1.0;
      PeakMin32 := 1.0;
      for j:=0 to (FSamplesPerPeak * WAVFile.Channels)-1 do
      begin
        if Buffer32[j] > PeakMax32 then
          PeakMax32 := Buffer32[j];
        if Buffer32[j] < PeakMin32 then
          PeakMin32 := Buffer32[j];
      end;
      // Convert 32 bits float to 16 bits integer
      PeakMax := Single2SmallInt(PeakMax32);
      PeakMin := Single2SmallInt(PeakMin32);

      FPeakTab[i].Max := PeakMax;
      FPeakTab[i].Min := PeakMin;

      if PeakMax > PeakMaxMax then
        PeakMaxMax := PeakMax;
      if PeakMin < PeakMinMin then
        PeakMinMin := PeakMin;

      NotifyProgress(i);
    end;
  end;
  // Calc. normalize factor
  MaxAbsoluteValue := Max(Abs(PeakMaxMax), Abs(PeakMinMin));
  // FIX: guard against divide-by-zero (e.g. fully silent audio), which
  // would otherwise produce an Infinity NormFactor and trigger a range
  // check error when applied to the (SmallInt) peak values below.
  if (MaxAbsoluteValue = 0) then
    NormFactor := 1.0
  else
    NormFactor := 32768.0 / MaxAbsoluteValue;
  // Normalize peak tab
  NormalizePeakTab(NormFactor);
  Buffer8 := nil;
  Buffer16 := nil;
  if Assigned(FOnPeakFileCreation) then
    FOnPeakFileCreation(Self,pfcevtStop,0);
end;


//------------------------------------------------------------------------------

function TWAVDisplayer.NormalizePeakTab(NormFactor : Double) : Boolean;
var i, MaxAbsoluteValue, Value : Integer;
begin
  Result := False;
  if (NormFactor = -1) then
  begin
    MaxAbsoluteValue := 0;
    // First pass, calculate normalization factor
    for i:=0 to FPeakTabSize-1 do
    begin
      Value := FPeakTab[i].Max;
      if (Value > MaxAbsoluteValue) then
        MaxAbsoluteValue := Value;
      Value := -FPeakTab[i].Min;
      if (Value > MaxAbsoluteValue) then
        MaxAbsoluteValue := Value;
    end;
    // FIX: guard against divide-by-zero (e.g. fully silent audio).
    if (MaxAbsoluteValue = 0) then
      NormFactor := 1.0
    else
      NormFactor := 32768.0 / MaxAbsoluteValue;
  end;
  if (NormFactor > 1.1) then
  begin
    // Apply normalization factor
    for i:=0 to FPeakTabSize-1 do
    begin
      // FIX: clamp to SmallInt range ([-32768,32767]) before assignment.
      // NormFactor can push a value past SmallInt bounds (e.g. a quiet
      // clip with a small true peak gets a large NormFactor), which
      // would otherwise trigger a range check error on assignment to
      // FPeakTab[i].Max/Min (both SmallInt fields).
      Value := Round(FPeakTab[i].Max * NormFactor);
      if Value > 32767 then Value := 32767
      else if Value < -32768 then Value := -32768;
      FPeakTab[i].Max := Value;

      Value := Round(FPeakTab[i].Min * NormFactor);
      if Value > 32767 then Value := 32767
      else if Value < -32768 then Value := -32768;
      FPeakTab[i].Min := Value;
    end;
    Result := True;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.DetectSilentZone(List : TList; Threshold : Integer;
  WinSizeMS : Integer);
var WinPeaks : Integer;
    i, j : Integer;
    SampleLen, PeakLen, Sum, Rms : Double;
    Start, Stop : Int64;
    SilentRange : TSilentRangeInfo;
begin
  SilentRange := nil;
  SampleLen := (1.0 / FWavFormat.nSamplesPerSec);
  PeakLen := SampleLen * FSamplesPerPeak;
  WinPeaks := Ceil((WinSizeMS / 1000.0) / PeakLen);
  i := 0;
  j := 0;
  Sum := 0;
  while (i < FPeakTabSize) do
  begin
    Sum := Sum + (FPeakTab[i].Max * FPeakTab[i].Max);
    if (j = (WinPeaks-1)) then
    begin
      Rms := Sqrt(Sum / j);
      if (Rms < Threshold) then
      begin
        Start := Round((i - j) * PeakLen * 1000.0);
        Stop := Round(i * PeakLen * 1000.0);
        if Assigned(SilentRange) then
        begin
          // Simply increase previous zone
          SilentRange.Stop := Stop;
          SilentRange.RmsSum := SilentRange.RmsSum + Rms;
          Inc(SilentRange.RmsCount);
        end
        else
        begin
          // Add new zone
          SilentRange := TSilentRangeInfo.Create;
          SilentRange.Start := Start;
          SilentRange.Stop := Stop;
          SilentRange.RmsSum := Rms;
          SilentRange.RmsCount := 1;
          List.Add(SilentRange);
        end;
      end
      else
      begin
        SilentRange := nil;
      end;
      j := 0;
      Sum := 0;
    end;
    Inc(j);
    Inc(i);
  end;
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.LoadWAV(filename : WideString) : Boolean;
var PeakFilename : WideString;
    PeakFS : TTntFileStream;
    // FIX (Delphi 12.1 port): PeakFileIDRead/PeakFileID are written and read
    // via WriteBuffer/ReadBuffer using System.Length(...) as a raw BYTE
    // count. In legacy Delphi "string" = AnsiString (1 byte/char), so this
    // was correct. In Delphi 12.1 "string" = UnicodeString (2 bytes/char),
    // so only half of the 8-character 'PeakFile' signature gets written
    // (and read back), corrupting the .peak cache file header. AnsiString
    // restores the original, correct byte-for-byte behavior.
    PeakFileIDRead : AnsiString;
    PeakFileVerRead : Cardinal;
    WAVFile : TWAVFile;
    HDRSize : Integer;
    CreatePeakFile : Boolean;
    Normalized : Boolean;
    LengthMs : Integer;
const
    PeakFileID : AnsiString = 'PeakFile';
    PeakFileVer : Cardinal = $0100;

    procedure SavePeakFile;
    var MS : TMemoryStream;
    begin
      MS := TMemoryStream.Create; // 1.0.0: see SaveStreamToFile
      MS.WriteBuffer(PeakFileID[1], System.Length(PeakFileID));
      MS.WriteBuffer(PeakFileVer, SizeOf(PeakFileVer));
      MS.WriteBuffer(LengthMs, SizeOf(FLengthMs));
      MS.WriteBuffer(FWavFormat.nSamplesPerSec, SizeOf(FWavFormat.nSamplesPerSec));
      MS.WriteBuffer(FWavFormat.nChannels, SizeOf(FWavFormat.nChannels));
      MS.WriteBuffer(FWavFormat.wBitsPerSample, SizeOf(FWavFormat.wBitsPerSample));
      MS.WriteBuffer(FSamplesPerPeak, SizeOf(FSamplesPerPeak));
      MS.WriteBuffer(FPeakTabSize, SizeOf(FPeakTabSize));
      MS.WriteBuffer(FPeakTab[0], FPeakTabSize*SizeOf(TPeak));
      SaveAndFreeStream(MS, PeakFilename);
    end;
begin
  ClearPeakData;
  FPeakDataLoaded := False;
  CreatePeakFile := True;

  // Search for a "peak" file with the same name
  PeakFilename := WideChangeFileExt(filename,'.peak');
  if WideFileExists(PeakFilename) then
  begin
    // TODO : check if the wav file match, if it exists

    // Load peak file
    PeakFS := TTntFileStream.Create(PeakFilename, fmOpenRead or fmShareDenyWrite);

    // Check filesize, we need at least
    HDRSize := System.Length(PeakFileID) + SizeOf(PeakFileVerRead) + SizeOf(FLengthMs) +
      SizeOf(FWavFormat.nSamplesPerSec) + SizeOf(FWavFormat.nChannels) +
      SizeOf(FWavFormat.wBitsPerSample) + SizeOf(FSamplesPerPeak) +
      SizeOf(FPeakTabSize);

    if (PeakFS.Size > HDRSize) then
    begin
      SetLength(PeakFileIDRead, System.Length(PeakFileID));
      PeakFS.ReadBuffer(PeakFileIDRead[1], System.Length(PeakFileID));
      PeakFS.ReadBuffer(PeakFileVerRead, SizeOf(PeakFileVerRead));
      PeakFS.ReadBuffer(LengthMs, SizeOf(LengthMs));
      PeakFS.ReadBuffer(FWavFormat.nSamplesPerSec, SizeOf(FWavFormat.nSamplesPerSec));
      PeakFS.ReadBuffer(FWavFormat.nChannels, SizeOf(FWavFormat.nChannels));
      PeakFS.ReadBuffer(FWavFormat.wBitsPerSample, SizeOf(FWavFormat.wBitsPerSample));
      PeakFS.ReadBuffer(FSamplesPerPeak, SizeOf(FSamplesPerPeak));
      PeakFS.ReadBuffer(FPeakTabSize, SizeOf(FPeakTabSize));
      FPeakTab := nil;
      SetLength(FPeakTab, FPeakTabSize);
      PeakFS.Read(FPeakTab[0], FPeakTabSize * SizeOf(TPeak));
      PeakFS.Free;

      Normalized := NormalizePeakTab(-1);
      if Normalized then
      begin
        // rewrite normalized data
        SavePeakFile;
      end;

      CreatePeakFile := False;
    end;
  end;

  if CreatePeakFile then
  begin
    // No peak file
    if not WideFileExists(filename) then
    begin
      Result := False;
      Exit;
    end;
    WAVFile := TWAVFile.Create;
    if (WAVFile.Open(filename) = False) then
    begin
      WAVFile.Free;
      Result := False;
      Exit;
    end;
      
    LengthMs := WAVFile.Duration;
    FWavFormat := WAVFile.GetWaveFormatEx^;
    // Create the "peak" file
    CreatePeakTab(WAVFile);
    // Save it
    SavePeakFile;
    WAVFile.Close;
    WAVFile.Free;
  end;
  
  SetLengthMs(LengthMs);
  FPeakDataLoaded := True;

  Result := True;
  Cursor := crIBeam;
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.PixelToTime(const Pixel : Integer) : Integer;
begin
  if FPageSizeMs = 0 then
    Result := 0
  else
    Result := Round( Pixel * (FPageSizeMs / Width) );
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.TimeToPixel(const Time : Integer) : Integer;
begin
  if FPageSizeMs = 0 then
    Result := 0
  else
    Result := Round(Time / (FPageSizeMs / Width));
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.GetCursorPos : Integer;
begin
  Result := FCursorMs;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetCursorPos(NewPos : Integer);
begin
  Constrain(NewPos, 0, FLengthMs);
  if FCursorMs <> NewPos then
  begin
    FCursorMs := NewPos;
    UpdateView([uvfCursor]);
    if Assigned(FOnCursorChange) then
      FOnCursorChange(Self);
  end;
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.GetPlayCursorPos : Integer;
begin
  Result := FPlayCursorMs;
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.AddRange(NewRange : TRange; UpdateDisplay : Boolean) : Integer;
begin
  Result := FRangeList.Add(NewRange);
  if UpdateDisplay then
    UpdateView([uvfRange]);
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetScrollBar(Value : TMiniScrollBar);
begin
  if Value <> FScrollBar then
  begin
    FScrollBar := Value;
    FScrollBar.Min := 0;
    FScrollBar.Max := FLengthMs;
    FScrollBar.Position := 0;
    FScrollBar.PageSize := FLengthMs;
    FScrollBar.OnChange := OnScrollBarChange;    
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.OnScrollBarChange(Sender: TObject);
begin
  SetAutoScroll(False);
  FPositionMs := GetPositionMs;
  UpdateView([uvfPosition]);
  if Assigned(FOnViewChange) then
    FOnViewChange(Self);
end;

//------------------------------------------------------------------------------

// Called only internally when the scroll bar change
function TWAVDisplayer.GetPositionMs : Integer;
begin
  if (FScrollBar.Position + FPageSizeMs - 1) > FLengthMs then
    Result := (FLengthMs - FPageSizeMs)
  else
    Result := FScrollBar.Position;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetPositionMs(NewPosition : Integer);
begin
  Constrain(NewPosition, 0, FLengthMs - FPageSizeMs);
  if NewPosition <> FPositionMs then
  begin
    FPositionMs := NewPosition;
    FScrollBar.Position := FPositionMs;
    // FIX: during playback with auto-scroll, this fires repeatedly to
    // keep the view following the play cursor - and every call here
    // changes FPositionMs, which is exactly the cache key the
    // scene-change strip cache (PaintSceneChange) relies on, so each of
    // these calls was already guaranteed to invalidate that cache and
    // force a full, uncached AlphaBlend redraw. Immediate defaulting to
    // True on top of that forced it synchronously, every time. Matches
    // the ~70% Playing=True share seen across the "Out of system
    // resources" failures in Trias's log - this is very likely the main
    // contributor. Same fix as MemoSubtitleTextChange/MouseMove/ApplyDelay.
    UpdateView([uvfPosition], False);
    if Assigned(FOnViewChange) then
      FOnViewChange(Self);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetPageSizeMs(NewPageSize : Integer);
begin
  Constrain(NewPageSize, 0, FLengthMs);
  if FPageSizeMs <> NewPageSize then
  begin
    FPageSizeMs := NewPageSize;
    FPositionMs := GetPositionMs;
    FScrollBar.PageSize := FPageSizeMs;
    UpdateView([uvfPageSize]);
    if Assigned(FOnViewChange) then
      FOnViewChange(Self);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ZoomRange(const Range : TRange);
var NewPosition, NewPageSize : Integer;
    UpdateFlags : TUpdateViewFlags;
begin
  if (Range.StartTime >= Range.StopTime) then
    Exit;

  NewPageSize := Range.StopTime - Range.StartTime;
  if (NewPageSize < 100) then
  begin
    NewPageSize := 100; // Zoom to 100ms max
    NewPosition := Range.StartTime + ((Range.StopTime - Range.StartTime - NewPageSize) div 2);
  end
  else
  begin
    Constrain(NewPageSize, 0, FLengthMs);
    NewPosition := Range.StartTime;
  end;

  Constrain(NewPosition, 0, FLengthMs - NewPageSize);
  FScrollBar.SetPositionAndPageSize(NewPosition, NewPageSize);

  UpdateFlags := [];
  if (NewPosition <> FPositionMs) or (NewPageSize <> FPageSizeMs) then
  begin
    if(NewPageSize <> FPageSizeMs) then
      Include(UpdateFlags,uvfPageSize);
    FPageSizeMs := NewPageSize;
    if(NewPosition <> FPositionMs) then
      Include(UpdateFlags,uvfPosition);
    FPositionMs := NewPosition;
    UpdateView(UpdateFlags);
    if Assigned(FOnViewChange) then
      FOnViewChange(Self);    
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ZoomRange(const Start, Stop : Integer);
var Range : TRange;
begin
  Range := TRange.Create;
  Range.StartTime := Start;
  Range.StopTime := Stop;
  ZoomRange(Range);
  Range.Free;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ZoomCenteredOn(const Center, PageSize : Integer);
var Range : TRange;
begin
  Range := TRange.Create;
  Range.StartTime := Center - (PageSize div 2);
  Range.StopTime :=  Center + (PageSize div 2);
  ZoomRange(Range);
  Range.Free;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ZoomAll;
var Range : TRange;
begin
  Range := TRange.Create;
  Range.StartTime := 0;
  Range.StopTime := FLengthMs;
  ZoomRange(Range);
  Range.Free;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ZoomIn;
var Range : TRange;
begin
  // Zoom on (PageSize / 3) centered
  Range := TRange.Create;
  Range.StartTime := FPositionMs + Round(FPageSizeMs / 3);
  Range.StopTime := FPositionMs + Round((FPageSizeMs / 3) * 2);
  ZoomRange(Range);
  Range.Free;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ZoomOut;
var Range : TRange;
begin
  // Zoom on (3 * PageSize) centered
  Range := TRange.Create;
  Range.StartTime := FPositionMs - FPageSizeMs;
  Range.StopTime := FPositionMs + (FPageSizeMs * 2);
  ZoomRange(Range);
  Range.Free;  
end;

//------------------------------------------------------------------------------

function NoKeyModifierIn(Shift: TShiftState) : Boolean;
begin
  Result := not ((ssShift in Shift) or (ssAlt in Shift) or (ssCtrl in Shift));
end;

function TWAVDisplayer.DoMouseWheelUp(Shift: TShiftState; MousePos: TPoint): Boolean;
type
  ByteSet = Set of 0..7;
var
  RelativePos : TPoint;
  Range : TRange;
  NewPageSize, MouseCursorPosTime, NewMouseCursorPosTime : Integer;
  bShift: ByteSet absolute Shift;
  ScrollAmount : Integer;
begin
  Result := True;
  RelativePos := ScreenToClient(MousePos);
  if not InRange(RelativePos.X, 0, Width) then Exit;

  // default:  
  // Ctrl + Wheel  = Horizontal Zoom
  // Shift + Wheel = Vertical Zoom
  // Wheel only    = Time scrolling
  if ((FWheelHZoom = mwmNone) and NoKeyModifierIn(Shift)) or (Ord(FWheelHZoom) in bShift) then
  begin
    NewPageSize := Round(FPageSizeMs * 80 / 100);

    MouseCursorPosTime := PixelToTime(RelativePos.X) + FPositionMs;
    // convert pixel to time in new time representation
    NewMouseCursorPosTime := Round( RelativePos.X * (NewPageSize / Width) );

    Range := TRange.Create;
    Range.StartTime := MouseCursorPosTime - NewMouseCursorPosTime;
    Range.StopTime := MouseCursorPosTime + (NewPageSize - NewMouseCursorPosTime);
    ZoomRange(Range);
    FreeAndNil(Range);
  end
  else if ((FWheelVZoom = mwmNone) and NoKeyModifierIn(Shift)) or (Ord(FWheelVZoom) in bShift) then
  begin
    // FIX (0.9.5): VSS 2 stopped at 400 % (and then the wheel did nothing
    // in either way above it, after the Vertical scaling window); 5 % a
    // notch, 25 % from 200 %
    if FVerticalScaling < 200 then
      ChangeVerticalScaling(FVerticalScaling + 5, True)
    else
      ChangeVerticalScaling(FVerticalScaling + 25, True);
  end
  else if ((FWheelTimeScroll = mwmNone) and NoKeyModifierIn(Shift)) or (Ord(FWheelTimeScroll) in bShift) then
  begin
    ScrollAmount := Round(FPageSizeMs / 4); // scroll amount = 1/4 of visible interval
    if (ScrollAmount = 0) then ScrollAmount := 1;
    SetPositionMs(FPositionMs - ScrollAmount);
  end
  else
    Exit;

  UpdateView([uvfPageSize]);
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.DoMouseWheelDown(Shift: TShiftState; MousePos: TPoint): Boolean;
type
  ByteSet = Set of 0..7;
var
  RelativePos : TPoint;
  Range : TRange;
  NewPageSize, MouseCursorPosTime, NewMouseCursorPosTime : Integer;
  bShift: ByteSet absolute Shift;
  ScrollAmount : Integer;
begin
  Result := True;
  RelativePos := ScreenToClient(MousePos);
  if not InRange(RelativePos.X, 0, Width) then Exit;

  // default:
  // Ctrl + Wheel  = Horizontal Zoom
  // Shift + Wheel = Vertical Zoom
  // Wheel only    = Time scrolling

  if ((FWheelHZoom = mwmNone) and NoKeyModifierIn(Shift)) or (Ord(FWheelHZoom) in bShift) then
  begin
    NewPageSize := Round(FPageSizeMs * 125 / 100);

    MouseCursorPosTime := PixelToTime(RelativePos.X) + FPositionMs;
    // convert pixel to time in new time representation
    NewMouseCursorPosTime := Round( RelativePos.X * (NewPageSize / Width) );

    Range := TRange.Create;
    Range.StartTime := MouseCursorPosTime - NewMouseCursorPosTime;
    Range.StopTime := MouseCursorPosTime + (NewPageSize - NewMouseCursorPosTime);
    ZoomRange(Range);
    FreeAndNil(Range);
  end
  else if ((FWheelVZoom = mwmNone) and NoKeyModifierIn(Shift)) or (Ord(FWheelVZoom) in bShift) then
  begin
    // FIX (0.9.5): VSS 2 went down to 0 % (a flat line); see above
    if FVerticalScaling > 200 then
      ChangeVerticalScaling(FVerticalScaling - 25, True)
    else
      ChangeVerticalScaling(FVerticalScaling - 5, True);
  end
  else if ((FWheelTimeScroll = mwmNone) and NoKeyModifierIn(Shift)) or (Ord(FWheelTimeScroll) in bShift) then
  begin
    ScrollAmount := Round(FPageSizeMs / 4); // scroll amount = 1/4 of visible interval
    if (ScrollAmount = 0) then ScrollAmount := 1;
    SetPositionMs(FPositionMs + ScrollAmount);
  end
  else
    Exit;
    
  UpdateView([uvfPageSize]); // Refresh waveform
end;

//------------------------------------------------------------------------------


procedure TWAVDisplayer.DeleteRangeAt(const Pos : Integer; const UpdateDisplay : Boolean);
var Idx : Integer;
begin
  Idx := FRangeList.GetRangeIdxAt(Pos);
  if Idx <> -1 then
  begin
    DeleteRangeAtIdx(Idx);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.DeleteRangeAtIdx(const Idx : Integer; const UpdateDisplay : Boolean);
begin
  if (Idx < 0) or (Idx >= FRangeList.Count) then
    Exit;
  if (FRangeList[Idx] = FSelectedRange) then
  begin
    SetSelectedRangeEx(nil, False);
  end;
  if FMinBlankInfo1.Exists and (FMinBlankInfo1.Range = FRangeList[Idx]) then
  begin
    FMinBlankInfo1.SetInfo(nil, mbipInvalid);
  end;
  if FMinBlankInfo2.Exists and (FMinBlankInfo2.Range = FRangeList[Idx]) then
  begin
    FMinBlankInfo2.SetInfo(nil, mbipInvalid);
  end;
  FRangeList.Delete(Idx);
  if (UpdateDisplay) then
    UpdateView([uvfRange]);
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PlayRange(const Range : TRange; const Loop : Boolean);
begin
  PlayRange(Range.StartTime,Range.StopTime, Loop);
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.PlayRange(const Start, Stop : Integer; const Loop : Boolean);
begin
  // Fork: nothing to play without an open renderer (e.g. just after the
  // project properties were changed): before, VSS thought it was playing
  // and its cursor timer read the closed renderer (access violations).
  if not Assigned(FRenderer) or not FRenderer.IsOpen then
    Exit;
  if Assigned(FOnStartPlaying) then
    FOnStartPlaying(Self);
  FRenderer.OnStopPlaying := InternalOnStopPlaying;
  FRenderer.PlayRange(Start, Stop, Loop);
  FUpdateCursorTimer.Enabled := True;
  if MainForm.ConfigObject.QuickSmartSilentZonePanels then
   begin
    MainForm.TabSheetSilentZone.TabVisible := False;
    MainForm.TabSheetSmartDesynch.TabVisible := False;
   end;
  FIsPlaying := True;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.UpdatePlayRange(const Start, Stop : Integer);
begin
  if FIsPlaying and Assigned(FRenderer) then
    FRenderer.UpdatePlayRange(Start,Stop);
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.Stop;
begin
  if Assigned(FRenderer) then
    FRenderer.Stop;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.InternalOnStopPlaying(Sender : TObject);
begin
  FUpdateCursorTimer.Enabled := False;
  FIsPlaying := False;
  UpdateView([uvfPlayCursor]); // hide the play cursor
  if MainForm.ConfigObject.QuickSmartSilentZonePanels then
    begin
      MainForm.TabSheetSilentZone.TabVisible := True;
      MainForm.TabSheetSmartDesynch.TabVisible := True;
    end;
  if Assigned(FOnStopPlaying) then
    FOnStopPlaying(Self);
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.SelectionIsEmpty : Boolean;
begin
  Result := (FSelection.StopTime = 0);  
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetPlayCursorPos(NewPos : Integer);
begin
  Constrain(NewPos, 0, FLengthMs);
  if FPlayCursorMs <> NewPos then
  begin
    FOldPlayCursorMs := FPlayCursorMs;
    FPlayCursorMs := NewPos;
    if Assigned(FOnPlayCursorChange) then
      FOnPlayCursorChange(Self);
    // TODO : maybe we could do a nice smooth scrolling
    if (FAutoScrolling = True) and
       (FMouseIsDown = False) and
       ((NewPos < FPositionMs) or (FPlayCursorMs > (FPositionMs + FPageSizeMs))) then
    begin
      // Keep 1/8 of the previous display
      SetPositionMs(NewPos - (FPageSizeMs div 8))
    end
    else
      // FIX: this fires up to ~33 times/second during playback (driven by
      // a 30ms timer - was 40ms/~25, then briefly 20ms/~50, settled on 30ms
      // for smoother visible cursor motion). Forcing an immediate
      // synchronous Repaint on every single one of those was likely the
      // real source of the persistent mini-scrollbar flicker -- it
      // happens throughout playback, not just around subtitle boundaries.
      // Batch it like hover updates.
      UpdateView([uvfPlayCursor], False)
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.OnUpdateCursor(Sender : TObject);
begin
  // This timer fires up to ~33 times/second during playback (30ms
  // interval). If a redraw ever fails with a transient EOutOfResources
  // (see the "Out of system resources" investigation), letting the
  // exception propagate here means EVERY subsequent tick throws again too
  // - each one popping its own modal dialog, stacking dozens of them
  // before the user can react (this is exactly what was observed). Unlike
  // a direct user action (e.g. MouseMove), missing one automatic cursor
  // redraw is harmless and invisible - the next tick just redraws at the
  // (by then newer) position anyway. So we swallow the error here instead
  // of re-raising it, but still surface it once per episode (not 33 times
  // a second) so a genuinely persistent problem doesn't go completely
  // unnoticed.
  try
    if not Assigned(FRenderer) or not FRenderer.IsOpen then
    begin
      FUpdateCursorTimer.Enabled := False;
      FIsPlaying := False;
      Exit;
    end;
    SetPlayCursorPos(FRenderer.GetPosition);
    FResourceErrorShown := False;
  except
    on E: Exception do
    begin
      if not FResourceErrorShown then
      begin
        FResourceErrorShown := True;
        Application.HandleException(E);
      end;
      // else: already told the user once this episode - stay quiet and
      // keep trying on the next tick.
    end;
  end;
end;

//------------------------------------------------------------------------------

// TEMP DIAGNOSTIC - remove alongside the rest, once the disappearing/
// overlapping subtitle text issue is fully tracked down. Runs every
// second regardless of what the user is doing (translating text,
// browsing WordReference, idle, etc.) - a sudden jump larger than the
// threshold gets logged immediately, with roughly 1-second precision on
// when it happened, instead of waiting for (and being blurred by) the
// existing 10-second periodic log.
procedure TWAVDisplayer.OnResourceJumpTimer(Sender : TObject);
const
  JUMP_THRESHOLD = 10;
  TREND_LOG_INTERVAL_SEC = 60;
var
  CurrentGDI, CurrentUSER : Cardinal;
begin
  CurrentGDI := GetCurrentGDICount;
  CurrentUSER := GetCurrentUSERCount;

  if (CurrentGDI > FLastCheckedGDI + JUMP_THRESHOLD) or
     (CurrentUSER > FLastCheckedUSER + JUMP_THRESHOLD) then
  begin
    LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
      ' *** JUMP DETECTED *** GDI ' + IntToStr(FLastCheckedGDI) + ' -> ' + IntToStr(CurrentGDI) +
      ' (+' + IntToStr(Integer(CurrentGDI) - Integer(FLastCheckedGDI)) + ')' +
      ', USER ' + IntToStr(FLastCheckedUSER) + ' -> ' + IntToStr(CurrentUSER) +
      ' (+' + IntToStr(Integer(CurrentUSER) - Integer(FLastCheckedUSER)) + ')' +
      ' MouseDown=' + BoolToStr(FMouseIsDown, True) +
      ' Playing=' + BoolToStr(FIsPlaying, True) +
      ' AppUptimeSec=' + IntToStr(GetSecondsSinceAppStart));
  end;

  FLastCheckedGDI := CurrentGDI;
  FLastCheckedUSER := CurrentUSER;

  // TEMP DIAGNOSTIC - remove alongside the rest. Unlike the jump check
  // above (which only fires on a sudden change), this fires every 60
  // seconds unconditionally, from app start, regardless of whether
  // anything looks wrong - meant to reveal a slow, steady climb over
  // hours of continuous use that no single jump would ever trigger on.
  Inc(FTrendLogSecondCounter);
  if FTrendLogSecondCounter >= TREND_LOG_INTERVAL_SEC then
  begin
    FTrendLogSecondCounter := 0;
    LogWavDiagnostic(FormatDateTime('hh:nn:ss.zzz', Now) +
      ' TREND GDI=' + IntToStr(CurrentGDI) + ' USER=' + IntToStr(CurrentUSER) +
      ' MouseDown=' + BoolToStr(FMouseIsDown, True) +
      ' Playing=' + BoolToStr(FIsPlaying, True) +
      ' AppUptimeSec=' + IntToStr(GetSecondsSinceAppStart));
  end;

  // TEMP DIAGNOSTIC / OPTIMIZATION - remove alongside the rest. Without
  // this, once the overlay circuit breaker (see
  // OVERLAY_CACHE_FAILURE_BURST_THRESHOLD) pauses the min-blank/scene-
  // change overlays, they only come back once something else triggers a
  // repaint (e.g. mouse movement over the waveform) - confirmed to be a
  // real problem: the overlay can be left showing nothing for a long time
  // if nothing else happens to repaint it. This nudges a lightweight,
  // queued repaint every second unconditionally, so the overlay recovers
  // on its own within about a second of a cooldown ending, with no user
  // interaction needed.
  UpdateView([uvfRange], False);
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.RedirectedMousewheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint) : Boolean;
var ClientPos : TPoint;
begin
  ClientPos := Self.ScreenToClient(MousePos);
  if (WheelDelta <> 0) and PtInRect(Self.ClientRect,ClientPos) then
  begin
    if (WheelDelta > 0) then
      DoMouseWheelUp(Shift,MousePos)
    else
      DoMouseWheelDown(Shift,MousePos);
    Result := True;
  end
  else
  begin
    Result := False;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetSelectedRange(Value : TRange);
begin
  SetSelectedRangeEx(Value);
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.SetMinBlankOnIdx(Idx : Integer; ARangeList : TRangeList) : Boolean;
var ChangedInStep : Boolean;
begin
  Result := False;

  if (Idx > 0) then
  begin
    ChangedInStep := FMinBlankInfo1.SetInfo(ARangeList[Idx - 1], mbipStop);
  end
  else
  begin
    ChangedInStep := FMinBlankInfo1.SetInfo(nil, mbipInvalid);
  end;
  Result := Result or ChangedInStep;

  if (Idx < ARangeList.Count-1) then
  begin
    ChangedInStep := FMinBlankInfo2.SetInfo(ARangeList[Idx + 1], mbipStart);
  end
  else
  begin
    ChangedInStep := FMinBlankInfo2.SetInfo(nil, mbipInvalid);
  end;
  Result := Result or ChangedInStep;
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.SetMinBlankAt(TimeMs : Integer; ARangeList : TRangeList) : Boolean;
var idx : Integer;
    ChangedInStep : Boolean;
begin
  Result := False;

  if (not ARangeList.Editable) then
  begin
    Result := FMinBlankInfo1.SetInfo(nil, mbipInvalid) or FMinBlankInfo2.SetInfo(nil, mbipInvalid);
    Exit;
  end;

  idx := ARangeList.GetRangeIdxAt(TimeMs);
  if (idx <> -1) then
  begin
    ChangedInStep := SetMinBlankOnIdx(idx, ARangeList);
    Result := Result or ChangedInStep;
  end
  else
  begin
    idx := ARangeList.FindInsertPos(TimeMs, -1);
    if (idx > 0) then
    begin
      ChangedInStep := FMinBlankInfo1.SetInfo(ARangeList[Idx - 1], mbipStop);
    end
    else
    begin
      ChangedInStep := FMinBlankInfo1.SetInfo(nil, mbipInvalid);
    end;
    Result := Result or ChangedInStep;

    if (idx < ARangeList.Count) then
    begin
      ChangedInStep := FMinBlankInfo2.SetInfo(ARangeList[Idx], mbipStart);
    end
    else
    begin
      ChangedInStep := FMinBlankInfo2.SetInfo(nil, mbipInvalid);
    end;
    Result := Result or ChangedInStep;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetSelectedRangeEx(Value : TRange; UpdateDisplay : Boolean);
begin
  // Make sure to reset selection if Value is nil
  if (Value = nil) then
  begin
    FSelection.StartTime := 0;
    FSelection.StopTime := 0;
  end;

  if (FSelectedRange <> Value) then
  begin
    FSelectedRange := Value;
    if (FSelectedRange <> nil) then
    begin
      FSelection.StartTime := FSelectedRange.StartTime;
      FSelection.StopTime := FSelectedRange.StopTime;
      // TODO : VO
      SetMinBlankAt(FSelectedRange.StartTime, FRangeList);
    end;

    if UpdateDisplay then
      UpdateView([uvfSelection, uvfRange]);
    if Assigned(FOnSelectionChange) then
      FOnSelectionChange(Self);
    //if Assigned(FOnSelectedRange) then
    //  FOnSelectedRange(Self);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ZoomAndSelectRange(const Range : TRange);
var TmpRange : TRange;
    RangeLen : Integer;
    DisplayLen : Integer;
    OldPos, OldPageSize : Integer;
const
    MinDisplayLen : Integer = 10000; // display minimum 10 seconds
begin
  TmpRange := TRange.Create;
  RangeLen := Range.StopTime - Range.StartTime;
  DisplayLen := Max(RangeLen, MinDisplayLen);
  DisplayLen := Round(DisplayLen * 1.2);

  TmpRange.StartTime := Range.StartTime + (RangeLen div 2) - (DisplayLen div 2);
  TmpRange.StopTime := Range.StartTime + (RangeLen div 2) + (DisplayLen div 2);

  OldPageSize := FPageSizeMs;
  OldPos := FPositionMs;
  SetSelectedRangeEx(Range, False);
  ZoomRange(TmpRange);
  if (OldPageSize = FPageSizeMs) and (OldPos = FPositionMs) then
    UpdateView([uvfSelection,uvfRange]);
  TmpRange.Free;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetRenderer(Renderer : TRenderer);
var WasPaused : Boolean;
begin
  WasPaused := False;
  if FIsPlaying then
  begin
    WasPaused := (not FUpdateCursorTimer.Enabled);
    FRenderer.Pause;
    Renderer.CopyState(FRenderer);
    FRenderer.Stop(False);
  end;
  if (FRenderer <> Renderer) then
  begin
    FRenderer := Renderer;
  end;
  if FIsPlaying and not WasPaused then
    FRenderer.Resume;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ClearSelection;
begin
  SetSelectedRangeEx(nil, False);
  if Assigned(FOnSelectionChange) then
    FOnSelectionChange(Self);
  UpdateView([uvfSelection,uvfRange]);
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetAutoScrollInternal(const Value : Boolean);
begin
  if (Value <> FAutoScrolling) then
  begin
    FPreviousAutoScrolling := FAutoScrolling;
    FPreviousAutoScrollingSaved := True;
    FAutoScrolling := Value;
    if Assigned(FOnAutoScrollChange) then
      FOnAutoScrollChange(Self);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetAutoScroll(const Value : Boolean);
begin
  FPreviousAutoScrollingSaved := False;
  if (Value <> FAutoScrolling) then
  begin
    FAutoScrolling := Value;
    if Assigned(FOnAutoScrollChange) then
      FOnAutoScrollChange(Self);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.RestoreAutoScroll;
begin
  if FPreviousAutoScrollingSaved then
  begin
    SetAutoScrollInternal(FPreviousAutoScrolling);
    FPreviousAutoScrollingSaved := False;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.Close;
begin
  ClearRangeList;
  ClearRangeListVO;

  if Assigned(FRenderer) then
  begin
    FRenderer.Stop;
    FRenderer := nil;
  end;

  FPeakDataLoaded := False;
  FPeakTab := nil;
  FPeakTabSize := 0;
  FSamplesPerPeak := 0;

  FPageSizeMs := 0;
  FPositionMs := 0;
  FSelection.StartTime := 0;
  FSelection.StopTime := 0;
  SetSelectedRangeEx(nil, False);
  FCursorMs := 0;
  FPlayCursorMs := 0;
  FLengthMs := 0;

  ZeroMemory(@FWavFormat,SizeOf(FWavFormat));

  FScrollBar.Min := 0;
  FScrollBar.Max := 0;
  FScrollBar.Position := 0;
  FScrollBar.PageSize := 0;

  UpdateView([uvfPageSize]);
  if Assigned(FOnSelectionChange) then
    FOnSelectionChange(Self);
  if Assigned(FOnViewChange) then
    FOnViewChange(Self);
  if Assigned(FOnCursorChange) then
    FOnCursorChange(Self);

  Cursor := crDefault;
end;

//------------------------------------------------------------------------------

function TWAVDisplayer.GetWAVAverageBytePerSecond : Integer;
begin
  Result := FWavFormat.nSamplesPerSec * FWavFormat.nChannels *
    (FWavFormat.wBitsPerSample div 8);
end;

//------------------------------------------------------------------------------

// FIX (0.9.5): the vertical zoom (View > Vertical scaling, Shift + wheel)
// changed nothing on screen in the fork: the waveform was drawn again at
// the new size, then covered by the strip kept by the scene change cache
// (InvalidateOverlayCaches), taken at the old size, as the position and
// the page did not change. 50 to 800 % as the Vertical scaling window
// (VSS 2: the wheel went down to 0 %, a flat line, and up to 400 % only).
procedure TWAVDisplayer.ChangeVerticalScaling(Value : Integer; FromWheel : Boolean);
begin
  Constrain(Value, 50, 800);
  if (Value <> FVerticalScaling) then
  begin
    FVerticalScaling := Value;
    InvalidateOverlayCaches;
    if FromWheel and Assigned(FOnVerticalScalingWheel) then
      FOnVerticalScalingWheel(Self);
  end;
end;

procedure TWAVDisplayer.SetVerticalScaling(Value : Integer);
begin
  Constrain(Value, 50, 800);
  if (Value <> FVerticalScaling) then
  begin
    ChangeVerticalScaling(Value, False);
    UpdateView([uvfPageSize]); // redraw all
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.DoContextPopup(MousePos: TPoint; var Handled: Boolean);
begin
  inherited DoContextPopup(MousePos, Handled);
  // Because R_Click was used for other duties
  Handled := Handled or ((FSelMode = smSSA) and (GetKeyState(VK_SHIFT) >= 0));
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SelectNextKaraoke;
var Idx : Integer;
    Range : TRange;
begin
  if Assigned(KaraokeSelectedRange) then
  begin
    if (KaraokeSelectedIndex < System.Length(KaraokeSelectedRange.SubTime)) then
    begin
      SelecteKaraoke(FSelectedKaraokeRange, FSelectedKaraokeIndex + 1);
    end
    else
    begin
      // Go to next sub and select karaokeindex 0
      Idx := FRangeList.IndexOf(FSelectedKaraokeRange) + 1;
      if (Idx < FRangeList.Count) then
      begin
        Range := FRangeList[Idx];
        if (System.Length(Range.SubTime) > 0) then
        begin
          SelecteKaraoke(Range, 0);
        end;
      end;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SelectPreviousKaraoke;
var Idx : Integer;
    Range : TRange;
begin
  if Assigned(FSelectedKaraokeRange) then
  begin
    if (KaraokeSelectedIndex > 0) then
    begin
      SelecteKaraoke(FSelectedKaraokeRange, FSelectedKaraokeIndex - 1);
    end
    else
    begin
      // Go to previous sub and select last karaokeindex
      Idx := FRangeList.IndexOf(FSelectedKaraokeRange) - 1;
      if (Idx >= 0) then
      begin
        Range := FRangeList[Idx];
        if (System.Length(Range.SubTime) > 0) then
        begin
          SelecteKaraoke(Range, System.Length(Range.SubTime));
        end;
      end;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SelecteKaraoke(Range : TRange; Index : Integer);
begin
  FSelectedKaraokeIndex := Index;
  FSelectedKaraokeRange := Range;
  if Assigned(Range) then
  begin
    FSelectedKaraokeRange.GetSubTimeRangeAt(FSelectedKaraokeIndex, FSelection);
  end;
  UpdateView([uvfSelection,uvfRange]);
  if Assigned(FOnSelectionChange) then
    FOnSelectionChange(Self);
  if Assigned(FOnSelectedKaraokeRange) then
    FOnSelectedKaraokeRange(Self, FSelectedKaraokeRange);
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.Resize;
begin
  inherited;
  // Fix repaint bug: explicitly force the offscreen bitmaps to be
  // regenerated at the new size right away, rather than relying on
  // Paint's own mismatch-detection (which requires Paint to actually run
  // again on its own -- in some resize scenarios that doesn't reliably
  // happen immediately, leaving the waveform/ruler/mini-scrollbar blank
  // until something else, like mouse movement, eventually forces a
  // repaint).
  UpdateView([uvfPageSize]);
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.Pause;
begin
  if FUpdateCursorTimer.Enabled then
  begin
    FUpdateCursorTimer.Enabled := False;
    if Assigned(FRenderer) then
      FRenderer.Pause;
    if MainForm.ConfigObject.QuickSmartSilentZonePanels then
     begin
      MainForm.TabSheetSilentZone.TabVisible := True;
      MainForm.TabSheetSmartDesynch.TabVisible := True;
     end;
  end
  else
  begin
    if not Assigned(FRenderer) or not FRenderer.IsOpen then
      Exit;
    FUpdateCursorTimer.Enabled := True;
    FRenderer.Resume;
    if MainForm.ConfigObject.QuickSmartSilentZonePanels then
      begin
        MainForm.TabSheetSilentZone.TabVisible := False;
        MainForm.TabSheetSmartDesynch.TabVisible := False;
      end;
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.Scroll(ViewPercent : Integer);
var ScrollOffsetMs : Integer;
begin
  ScrollOffsetMs := Round(FPageSizeMs / 100.0 * ViewPercent);
  SetPositionMs(GetPositionMs + ScrollOffsetMs);
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetSceneChangeList(SceneChangeList : TIntegerDynArray);
var i : Integer;
begin
  // FIX: the cached scene-change strips (see PaintSceneChange) were only
  // rebuilt when the view scrolled or resized, so after an insert/delete
  // (and their undo/redo, and load/clear - every path comes through here)
  // the old highlights stayed painted until the waveform was scrolled.
  for i := Low(FSceneChangeStripCache) to High(FSceneChangeStripCache) do
    FSceneChangeStripCache[i].Valid := False;
  SetLength(FSceneChangeList, System.Length(SceneChangeList));
  if (System.Length(FSceneChangeList) > 0) then
  begin
    CopyMemory(@FSceneChangeList[0], @SceneChangeList[0],
      System.Length(SceneChangeList) * SizeOf(Integer));
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ClearRangeList;
begin
  FMinBlankInfo1.SetInfo(nil, mbipInvalid);
  FMinBlankInfo2.SetInfo(nil, mbipInvalid);
  FRangeList.Clear;
  ClearSelection;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ClearRangeListVO;
begin
  FRangeListVO.Clear;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.SetLengthMs(LenghtMs : Integer);
begin
  if FPeakDataLoaded then
    Exit;
  if (FLengthMs <> LenghtMs) then
  begin
    FLengthMs := LenghtMs;
    if (FPositionMs + FPageSizeMs > LenghtMs) then
    begin
      if (FPageSizeMs < LenghtMs) then
      begin
        FPositionMs := LenghtMs - FPageSizeMs;
      end
      else
      begin
        FPositionMs := 0;
        FPageSizeMs := LenghtMs;
      end;
    end;

    FScrollBar.Max := LenghtMs;
    FScrollBar.PageSize := FPageSizeMs;
    FScrollBar.Position := FPositionMs;
    
    UpdateView([uvfPageSize]);
    if Assigned(FOnSelectionChange) then
      FOnSelectionChange(Self);
    if Assigned(FOnViewChange) then
      FOnViewChange(Self);
  end;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ClearPeakData;
begin
  FPeakDataLoaded := False;
  FPeakTab := nil;
  FPeakTabSize := 0;
  FSamplesPerPeak := 0;
  ZeroMemory(@FWavFormat,SizeOf(FWavFormat));
end;

procedure TWAVDisplayer.ShiftPeakData(moveforward:boolean);
 const
  Shift = 1;
 var
  I,MemFPeakTabSize:Cardinal;
  FPeakTabBackup : array of TPeak;
  ReferencePositionPeak:Cardinal;
begin

 if (FCursorMs=0) Or (FLengthMs=0) or (FPeakTabSize=0) then Exit;

 FPeakTabBackup := nil;
 SetLength(FPeakTabBackup,FPeakTabSize);

 ReferencePositionPeak := Trunc(FCursorMs / FLengthMs * FPeakTabSize);

 for I:= 0 to FPeakTabSize-1 do
  begin
   FPeakTabBackup[I].Min := FPeakTab[I].Min;
   FPeakTabBackup[I].Max := FPeakTab[I].Max;
  end;

 for I:= 0 to ReferencePositionPeak do
  begin
   FPeakTab[I].Min := FPeakTabBackup[I].Min;
   FPeakTab[I].Max := FPeakTabBackup[I].Max;
  end;

 if moveforward then
  begin
   for I:= ReferencePositionPeak to ReferencePositionPeak+Shift do
    begin
     FPeakTab[I].Min := 0;
     FPeakTab[I].Max := 0;
    end;
   for I:= ReferencePositionPeak+Shift to FPeakTabSize-1 do
    begin
     FPeakTab[I].Min := FPeakTabBackup[I-Shift].Min;
     FPeakTab[I].Max := FPeakTabBackup[I-Shift].Max;
    end;
  end
 else
  begin
   for I:= ReferencePositionPeak+Shift to FPeakTabSize-1 do
    begin
     FPeakTab[I-Shift].Min := FPeakTabBackup[I].Min;
     FPeakTab[I-Shift].Max := FPeakTabBackup[I].Max;
    end;
   for I:= FPeakTabSize-1 downto FPeakTabSize-1-Shift do
    begin
     FPeakTab[I].Min := 0;
     FPeakTab[I].Max := 0;
    end;
  end;

 FPeakTabBackup := nil;

 // FIX (0.9.5): the shifted waveform was not seen (VSS 2): the strip
 // kept by the scene change cache covered it, as the position and the page
 // did not change (see ChangeVerticalScaling)
 InvalidateOverlayCaches;
 UPDateView([uvfPageSize]);

end;

//------------------------------------------------------------------------------

function TWAVDisplayer.IsPeakDataLoaded : Boolean;
begin
  Result := FPeakDataLoaded;
end;

//------------------------------------------------------------------------------

procedure TWAVDisplayer.ShowVO(Show : Boolean);
begin
  if Show then
  begin
    if (FDisplayRangeLists.IndexOf(FRangeListVO) = -1) then
      FDisplayRangeLists.Add(FRangeListVO);
  end
  else
  begin
    FDisplayRangeLists.Remove(FRangeListVO)
  end;
end;

// TEMP DIAGNOSTIC - remove once the disappearing/overlapping subtitle
// text issue is fully tracked down. Records the moment this unit (and
// so, for practical purposes, the app) started up, so diagnostic log
// entries can report how long the process had actually been running
// before a failure occurred - telling us whether the problem needs a
// long warm-up period or can happen soon after a fresh launch.
var
  GAppStartTime : TDateTime;

function GetSecondsSinceAppStart : Integer;
begin
  Result := Round((Now - GAppStartTime) * 24 * 60 * 60);
end;

//------------------------------------------------------------------------------

initialization
  GAppStartTime := Now;
  GLastHeapLogTime := 0;

end.
//------------------------------------------------------------------------------


