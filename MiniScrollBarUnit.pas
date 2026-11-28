unit MiniScrollBarUnit;

interface

uses Windows, Messages, Classes, Controls, ExtCtrls, Graphics;

type
  // FIX: this used to be two separate *windowed* controls (TCustomPanel) --
  // TMiniScrollBar (the track) as a direct child window of TWAVDisplayer,
  // and TMiniScrollBarThumb (the draggable piece) as a child window of
  // that. Confirmed with WinInspector: hovering the track shows
  // TWAVDisplayer as its immediate parent HWND. Windows' own screen
  // compositing can end up repainting a child HWND as a side effect of its
  // parent repainting, even when our own code carefully restricts what WE
  // explicitly ask to be redrawn -- that only controls our own
  // invalidate/repaint calls, not what Windows itself decides to touch
  // for nested child windows during compositing.
  //
  // Removing the separate window(s) entirely -- drawing both the track
  // and the thumb directly onto TWAVDisplayer's own surface, as a single
  // non-windowed TGraphicControl -- removes that parent/child window
  // relationship altogether. There is nothing left for Windows to
  // recomposite independently; it's just pixels painted as part of
  // TWAVDisplayer's own single Paint pass.
  //
  // The public property/event surface (Min/Max/Position/PageSize/
  // OnChange/OnBeginScrolling/OnEndScrolling/SetPositionAndPageSize/
  // Height) is unchanged, so nothing in WAVDisplayerUnit.pas needs to
  // change other than two small additions -- see the comment on
  // ForwardMouseMove/ForwardMouseUp below for why those are needed now.
  TMiniScrollBar = class(TGraphicControl)
  private
    FTracking : Boolean;
    FThumbIsDown : Boolean;
    FTrackStartPointX : Integer;
    FMax, FMin : Integer;
    FPageSize : Integer;
    FPosition : Integer;
    FThumbMinSize : Integer;
    FOnChange : TNotifyEvent;
    FColorTrack : TColor;
    FColorNormal : TColor;
    FColorDown : TColor;
    FRepeatTimer : TTimer;
    FLastXOnMouse : Integer;
    FOnBeginScrolling : TNotifyEvent;
    FOnEndScrolling : TNotifyEvent;
    FThumbRect : TRect;

    procedure OnRepeatTimer(Sender: TObject);
    procedure UpdateThumbRect;
    procedure SetMax(Value : Integer);
    procedure SetMin(Value : Integer);
    procedure SetPageSize(Value : Integer);
    procedure SetPosition(Value : Integer);

  protected
    procedure Paint; override;
    procedure Resize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;

  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetPositionAndPageSize(NewPosition, NewPageSize : Integer);

    function IsTracking : Boolean;
    // A TGraphicControl has no window handle of its own, so it can't hold
    // real Win32 mouse capture -- while dragging the thumb, capture is
    // taken on Parent (TWAVDisplayer, which does have a real handle) so
    // that movement is still tracked correctly even when the mouse
    // strays outside this control's own small rectangle (normal while
    // dragging a thin scrollbar thumb). But that means Parent's own
    // MouseMove/MouseUp receive the messages during the drag, not this
    // control's -- these two methods are what TWAVDisplayer.MouseMove/
    // MouseUp call (see WAVDisplayerUnit.pas) to hand those events back
    // to whichever scrollbar is actually mid-drag.
    procedure ForwardMouseMove(Shift: TShiftState; X, Y: Integer);
    procedure ForwardMouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);

  published
    property Max : Integer read FMax write SetMax;
    property Min : Integer read FMin write SetMin;
    property PageSize : Integer read FPageSize write SetPageSize;
    property Position : Integer read FPosition write SetPosition;
    property OnChange : TNotifyEvent read FOnChange write FOnChange;
    property OnBeginScrolling : TNotifyEvent read FOnBeginScrolling write FOnBeginScrolling;
    property OnEndScrolling : TNotifyEvent read FOnEndScrolling write FOnEndScrolling;
    property Align;
    property Visible;
    property Height;
  end;

implementation

uses Math, MiscToolsUnit, SysUtils;

//------------------------------------------------------------------------------

constructor TMiniScrollBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FMax := 100;
  FMin := 0;
  FPosition := 10;
  FPageSize := 10;
  FThumbMinSize := 5;

  FColorTrack := clGray;
  FColorNormal := $00A56E3A;
  FColorDown := $00D5965E;

  FRepeatTimer := TTimer.Create(Self);
  FRepeatTimer.Enabled := False;
  FRepeatTimer.Interval := 150;
  FRepeatTimer.OnTimer := OnRepeatTimer;

  // Without this, Cursor stays at its default value (crDefault), which
  // in VCL means "defer to whatever cursor the parent control currently
  // has active" -- so hovering the scrollbar was showing whatever cursor
  // TWAVDisplayer happened to be using at that moment instead of a plain
  // arrow. This makes the scrollbar's own cursor explicit, regardless of
  // what's active anywhere else on the waveform.
  Cursor := crArrow;
end;

//------------------------------------------------------------------------------

destructor TMiniScrollBar.Destroy;
begin
  FreeAndNil(FRepeatTimer);
  inherited;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.Paint;
begin
  // Track background, then the thumb on top -- both in the same Paint
  // pass, onto the same canvas. This single pass is what replaces the
  // old two-separate-windows arrangement.
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := FColorTrack;
  Canvas.FillRect(ClientRect);

  if (FMax <> FMin) then
  begin
    if FThumbIsDown then
      Canvas.Brush.Color := FColorDown
    else
      Canvas.Brush.Color := FColorNormal;
    Canvas.FillRect(FThumbRect);
  end;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.Resize;
begin
  inherited;
  UpdateThumbRect;
end;

//------------------------------------------------------------------------------

function TMiniScrollBar.IsTracking : Boolean;
begin
  Result := FTracking;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.OnRepeatTimer(Sender: TObject);
begin
  // Are we on the thumb ?
  if (FLastXOnMouse >= FThumbRect.Left) and (FLastXOnMouse <= FThumbRect.Right) then
  begin
    FRepeatTimer.Enabled := False;
    Exit;
  end;

  if FLastXOnMouse > FThumbRect.Left then
    Position := Position + PageSize
  else if FLastXOnMouse < FThumbRect.Left then
    Position := Position - PageSize;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  if (FMax = FMin) then
    Exit;

  if (X >= FThumbRect.Left) and (X <= FThumbRect.Right) then
  begin
    // Clicked on the thumb itself -- start a drag.
    if ssLeft in Shift then
    begin
      FTracking := True;
      FThumbIsDown := True;
      FTrackStartPointX := X;
      // No manual SetCapture here -- TGraphicControl already keeps
      // receiving MouseMove/MouseUp automatically for the rest of this
      // drag, even once the cursor strays outside our own small
      // rectangle, via VCL's own built-in child-control capture
      // mechanism (the same reason any draggable TGraphicControl -- a
      // custom slider, a TSpeedButton, etc. -- never needs to call
      // SetCapture itself). Doing it manually on top of that conflicted
      // with VCL's own bookkeeping and broke dragging entirely.
      if Assigned(FOnBeginScrolling) then
        FOnBeginScrolling(Self);
      Invalidate;
    end;
  end
  else
  begin
    // Clicked on the track -- page towards the click, repeating while
    // held (same behaviour as before).
    if Assigned(FOnBeginScrolling) then
      FOnBeginScrolling(Self);
    if X > FThumbRect.Left then
      Position := Position + PageSize
    else if X < FThumbRect.Left then
      Position := Position - PageSize;
    if Assigned(FOnChange) then
      FOnChange(Self);
    FLastXOnMouse := X;
    FRepeatTimer.Enabled := True;
  end;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  FLastXOnMouse := X;
  if FTracking then
    ForwardMouseMove(Shift, X, Y);
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.ForwardMouseMove(Shift: TShiftState; X, Y: Integer);
var NewLeft, NewPos, ThumbWidth : Integer;
begin
  if not FTracking then Exit;

  ThumbWidth := FThumbRect.Right - FThumbRect.Left;
  NewLeft := FThumbRect.Left + (X - FTrackStartPointX);
  Constrain(NewLeft, 0, Width - ThumbWidth);

  if (NewLeft <> FThumbRect.Left) then
  begin
    FThumbRect.Left := NewLeft;
    FThumbRect.Right := NewLeft + ThumbWidth;
    FTrackStartPointX := X;

    NewPos := MulDiv(NewLeft, (FMax - FMin + 1) - Math.Max(1, FPageSize), Width - ThumbWidth) + FMin;
    Constrain(NewPos, FMin, FMax - Math.Max(FPageSize - 1, 0));
    FPosition := NewPos;

    Invalidate;
    if Assigned(FOnChange) then
      FOnChange(Self);
  end;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  if FTracking then
    ForwardMouseUp(Button, Shift, X, Y)
  else
    FRepeatTimer.Enabled := False;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.ForwardMouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if not FTracking then Exit;
  FTracking := False;
  FThumbIsDown := False;
  FRepeatTimer.Enabled := False;
  Invalidate;
  if Assigned(FOnEndScrolling) then
    FOnEndScrolling(Self);
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.SetMax(Value : Integer);
begin
  if Value <> FMax then
  begin
    FMax := Value;
    UpdateThumbRect;
  end;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.SetMin(Value : Integer);
begin
  if Value <> FMin then
  begin
    FMin := Value;
    UpdateThumbRect;
  end;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.SetPageSize(Value : Integer);
begin
  Constrain(Value, 0, FMax - FMin + 1);
  if Value <> FPageSize then
  begin
    FPageSize := Value;
    UpdateThumbRect;
  end;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.SetPosition(Value : Integer);
begin
  Constrain(Value, FMin, FMax - Math.Max(FPageSize-1, 0));
  if Value <> FPosition then
  begin
    FPosition := Value;
    UpdateThumbRect;
  end;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.SetPositionAndPageSize(NewPosition, NewPageSize : Integer);
begin
  Constrain(NewPageSize, 0, FMax - FMin + 1);
  Constrain(NewPosition, FMin, FMax - Math.Max(NewPageSize-1, 0));
  if (NewPageSize <> FPageSize) or (NewPosition <> FPosition) then
  begin
    FPageSize := NewPageSize;
    FPosition := NewPosition;
    UpdateThumbRect;
  end;
end;

//------------------------------------------------------------------------------

procedure TMiniScrollBar.UpdateThumbRect;
var NewThumbWidth, NewLeft, MaxMin : Integer;
begin
  MaxMin := FMax - FMin + 1;
  if FPageSize = 0 then
    NewThumbWidth := FThumbMinSize
  else
  begin
    NewThumbWidth := MulDiv(FPageSize, Width, MaxMin);
    if NewThumbWidth < FThumbMinSize then
      NewThumbWidth := FThumbMinSize;
  end;

  NewLeft := MulDiv(FPosition - FMin, Width - NewThumbWidth, MaxMin - Math.Max(1, FPageSize));
  Constrain(NewLeft, 0, Width - NewThumbWidth);

  FThumbRect := Rect(NewLeft, 0, NewLeft + NewThumbWidth, Height);
  Invalidate;
end;

//------------------------------------------------------------------------------
end.
