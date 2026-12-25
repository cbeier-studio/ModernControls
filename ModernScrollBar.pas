unit ModernScrollBar;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Controls, Graphics, Forms, StdCtrls, ExtCtrls, LCLType, LMessages,
  ModernThemeManager;

type
  TModernScrollBarPart = (msbpNone, msbpDecrease, msbpTrackBefore,
    msbpThumb, msbpTrackAfter, msbpIncrease);

  TModernScrollBar = class(TCustomControl)
  private
    FKind: TScrollBarKind;
    FMin, FMax, FPosition, FPageSize: Integer;
    FSmallChange, FLargeChange: TScrollBarInc;
    FTrackColor, FThumbColor, FButtonColor, FHoverColor, FPressedColor, FArrowColor, FBorderColor: TColor;
    FCornerRadius, FThumbThickness, FHoverThumbThickness: Integer;
    FThemeBinding: TModernControlTheme;
    FHotPart, FPressedPart: TModernScrollBarPart;
    FDragging, FMouseInside: Boolean;
    FDragOffset, FPreviewPosition: Integer;
    FThumbTracking: Boolean;
    FRepeatPart: TModernScrollBarPart;
    FRepeatPoint: TPoint;
    FRepeatTimer: TTimer;
    FOnChange: TNotifyEvent;
    FOnScroll: TScrollEvent;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure SetKind(Value: TScrollBarKind);
    procedure SetMin(Value: Integer);
    procedure SetMax(Value: Integer);
    procedure SetPosition(Value: Integer);
    procedure SetThumbTracking(Value: Boolean);
    procedure SetPageSize(Value: Integer);
    procedure SetTrackColor(Value: TColor);
    procedure SetThumbColor(Value: TColor);
    procedure SetButtonColor(Value: TColor);
    procedure SetHoverColor(Value: TColor);
    procedure SetPressedColor(Value: TColor);
    procedure SetArrowColor(Value: TColor);
    procedure SetBorderColor(Value: TColor);
    procedure SetCornerRadius(Value: Integer);
    procedure SetThumbThickness(Value: Integer);
    procedure SetHoverThumbThickness(Value: Integer);
    function AxisLength: Integer;
    function AxisSize: Integer;
    function ButtonLength: Integer;
    function TrackLength: Integer;
    function EffectiveScrollMax: Integer;
    function PartAt(X, Y: Integer): TModernScrollBarPart;
    function PartBounds(Part: TModernScrollBarPart): TRect;
    function PositionToThumbStart(Value: Integer): Integer;
    function PointerToPosition(X, Y: Integer): Integer;
    procedure Change;
    procedure Scroll(ScrollCode: TScrollCode; var ScrollPos: Integer);
    procedure ApplyScroll(ScrollCode: TScrollCode; NewPos: Integer);
    procedure SetPressedPart(Part: TModernScrollBarPart);
    procedure ScrollPart(Part: TModernScrollBarPart);
    procedure StartRepeat(Part: TModernScrollBarPart);
    procedure StopRepeat;
    procedure RepeatScroll(Sender: TObject);
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure Loaded; override;
    procedure Paint; override;
    procedure Resize; override;
    procedure EnabledChanged; override;
    procedure MouseEnter; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure CaptureChanged; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetParams(APosition, AMin, AMax, APageSize: Integer);
    procedure SetParams(APosition, AMin, AMax: Integer);
    property DraggingThumb: Boolean read FDragging;
  published
    property Align;
    property Anchors;
    property BiDiMode;
    property BorderSpacing;
    property Constraints;
    property Enabled;
    property Kind: TScrollBarKind read FKind write SetKind default sbHorizontal;
    property LargeChange: TScrollBarInc read FLargeChange write FLargeChange default 1;
    property Max: Integer read FMax write SetMax default 100;
    property Min: Integer read FMin write SetMin default 0;
    property PageSize: Integer read FPageSize write SetPageSize default 0;
    property Position: Integer read FPosition write SetPosition default 0;
    property ThumbTracking: Boolean read FThumbTracking write SetThumbTracking default True;
    property SmallChange: TScrollBarInc read FSmallChange write FSmallChange default 1;
    property TabOrder;
    property TabStop default False;
    property Visible;
    property TrackColor: TColor read FTrackColor write SetTrackColor default clBtnFace;
    property ThumbColor: TColor read FThumbColor write SetThumbColor default clBtnShadow;
    property ButtonColor: TColor read FButtonColor write SetButtonColor default clBtnFace;
    property HoverColor: TColor read FHoverColor write SetHoverColor default clBtnHighlight;
    property PressedColor: TColor read FPressedColor write SetPressedColor default clHighlight;
    property ArrowColor: TColor read FArrowColor write SetArrowColor default clBtnText;
    property BorderColor: TColor read FBorderColor write SetBorderColor default clNone;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 8;
    property ThumbThickness: Integer read FThumbThickness write SetThumbThickness default 5;
    property HoverThumbThickness: Integer read FHoverThumbThickness write SetHoverThumbThickness default 9;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Hint;
    property ParentBiDiMode;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnScroll: TScrollEvent read FOnScroll write FOnScroll;
    property OnClick;
    property OnDblClick;
    property OnContextPopup;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnResize;
    property OnChangeBounds;
    property OnUTF8KeyPress;
  end;

implementation

uses
  Math, SysUtils, ModernButton;

class function TModernScrollBar.GetControlClassDefaultSize: TSize;
begin
  Result := Size(121, 17);
end;

constructor TModernScrollBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FMax    := 100;
  FThumbTracking := True;
  FSmallChange := 1;
  FLargeChange := 1;
  FTrackColor := clBtnFace;
  FThumbColor := clBtnShadow;
  FButtonColor := clBtnFace;
  FHoverColor := clBtnHighlight;
  FPressedColor := clHighlight;
  FArrowColor := clBtnText;
  FBorderColor := clNone;
  FCornerRadius := 8;
  FThumbThickness := 5;
  FHoverThumbThickness := 9;
  TabStop := False;
  FRepeatTimer := TTimer.Create(Self);
  FRepeatTimer.Enabled := False;
  FRepeatTimer.OnTimer := @RepeatScroll;
  AccessibleRole := larScrollBar;
  // Release explicit capture after MouseUp commits the drag.
  ControlStyle := (ControlStyle + [csOpaque]) - [csAcceptsControls, csSetCaption, csCaptureMouse];
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX,
    GetControlClassDefaultSize.CY);
end;

procedure TModernScrollBar.Change;
begin
  Invalidate;
  if (ComponentState * [csLoading, csDestroying] = []) and Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernScrollBar.Scroll(ScrollCode: TScrollCode; var ScrollPos: Integer);
begin
  if Assigned(FOnScroll) then
    FOnScroll(Self, ScrollCode, ScrollPos);
end;

function TModernScrollBar.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernScrollBar.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

procedure TModernScrollBar.SetKind(Value: TScrollBarKind);
var
  OldWidth, OldHeight: Integer;
begin
  if FKind = Value then
    Exit;
  OldWidth  := Width;
  OldHeight := Height;
  FKind     := Value;
  if not (csLoading in ComponentState) then
    SetBounds(Left, Top, OldHeight, OldWidth);
  Invalidate;
end;

procedure TModernScrollBar.SetParams(APosition, AMin, AMax, APageSize: Integer);
var
  OldPosition: Integer;
begin
  if AMax < AMin then
    raise EInvalidOperation.Create('Scroll bar minimum exceeds its maximum.');
  OldPosition := FPosition;
  FMin      := AMin;
  FMax      := AMax;
  FPageSize := Math.Max(0, APageSize);
  FPosition := EnsureRange(APosition, FMin, FMax);
  if FPosition <> OldPosition then
    Change
  else
    Invalidate;
end;

procedure TModernScrollBar.SetParams(APosition, AMin, AMax: Integer);
begin
  SetParams(APosition, AMin, AMax, FPageSize);
end;

procedure TModernScrollBar.SetMin(Value: Integer);
begin
  if Value > FMax then
    raise EInvalidOperation.Create('Scroll bar minimum exceeds its maximum.');
  SetParams(FPosition, Value, FMax, FPageSize);
end;

procedure TModernScrollBar.SetMax(Value: Integer);
begin
  if Value < FMin then
    raise EInvalidOperation.Create('Scroll bar maximum is below its minimum.');
  SetParams(FPosition, FMin, Value, FPageSize);
end;

procedure TModernScrollBar.SetPosition(Value: Integer);
begin
  SetParams(Value, FMin, FMax, FPageSize);
end;

procedure TModernScrollBar.SetThumbTracking(Value: Boolean);
begin
  if FThumbTracking = Value then
    Exit;
  FThumbTracking := Value;
  FPreviewPosition := FPosition;
  Invalidate;
end;

procedure TModernScrollBar.SetPageSize(Value: Integer);
begin
  SetParams(FPosition, FMin, FMax, Value);
end;

procedure TModernScrollBar.Loaded;
begin
  if FMax < FMin then
    FMax    := FMin;
  FPageSize := Math.Max(0, FPageSize);
  FPosition := EnsureRange(FPosition, FMin, FMax);
  inherited Loaded;
  Invalidate;
end;

procedure TModernScrollBar.SetTrackColor(Value: TColor);
begin
  if FTrackColor = Value then
    Exit;
  FTrackColor := Value;
  Invalidate;
end;

procedure TModernScrollBar.SetThumbColor(Value: TColor);
begin
  if FThumbColor = Value then
    Exit;
  FThumbColor := Value;
  Invalidate;
end;

procedure TModernScrollBar.SetButtonColor(Value: TColor);
begin
  if FButtonColor = Value then
    Exit;
  FButtonColor := Value;
  Invalidate;
end;

procedure TModernScrollBar.SetHoverColor(Value: TColor);
begin
  if FHoverColor = Value then
    Exit;
  FHoverColor := Value;
  Invalidate;
end;

procedure TModernScrollBar.SetPressedColor(Value: TColor);
begin
  if FPressedColor = Value then
    Exit;
  FPressedColor := Value;
  Invalidate;
end;

procedure TModernScrollBar.SetArrowColor(Value: TColor);
begin
  if FArrowColor = Value then
    Exit;
  FArrowColor := Value;
  Invalidate;
end;

procedure TModernScrollBar.SetBorderColor(Value: TColor);
begin
  if FBorderColor = Value then
    Exit;
  FBorderColor := Value;
  Invalidate;
end;

procedure TModernScrollBar.SetCornerRadius(Value: Integer);
begin
  Value := Math.Max(0, Value);
  if FCornerRadius = Value then
    Exit;
  FCornerRadius := Value;
  Invalidate;
end;

procedure TModernScrollBar.SetThumbThickness(Value: Integer);
begin
  Value := Math.Max(1, Value);
  if FThumbThickness = Value then
    Exit;
  FThumbThickness := Value;
  Invalidate;
end;

procedure TModernScrollBar.SetHoverThumbThickness(Value: Integer);
begin
  Value := Math.Max(1, Value);
  if FHoverThumbThickness = Value then
    Exit;
  FHoverThumbThickness := Value;
  Invalidate;
end;

function TModernScrollBar.AxisLength: Integer;
begin
  if FKind = sbHorizontal then
    Result := ClientWidth
  else
    Result := ClientHeight;
end;

function TModernScrollBar.AxisSize: Integer;
begin
  if FKind = sbHorizontal then
    Result := ClientHeight
  else
    Result := ClientWidth;
end;

function TModernScrollBar.ButtonLength: Integer;
begin
  Result := Math.Min(Scale96ToForm(17), Math.Min(AxisLength div 2, AxisSize));
  Result := Math.Max(0, Result);
end;

function TModernScrollBar.TrackLength: Integer;
begin
  Result := Math.Max(0, AxisLength - 2 * ButtonLength);
end;

function TModernScrollBar.EffectiveScrollMax: Integer;
begin
  Result := FMax;
  if FPageSize > 0 then
    Result := Math.Max(FMin, FMax - FPageSize + 1);
end;

function TModernScrollBar.PositionToThumbStart(Value: Integer): Integer;
var
  ThumbLength, Travel: Integer;
  Range: Int64;
begin
  Range := Int64(EffectiveScrollMax) - FMin;
  if FPageSize <= 0 then
    ThumbLength := Math.Min(Scale96ToForm(32), TrackLength)
  else
    ThumbLength := EnsureRange((TrackLength * Math.Max(1, Math.Min(FPageSize, FMax - FMin + 1))) div
      Math.Max(1, FMax - FMin + 1), Math.Min(Scale96ToForm(8), TrackLength), TrackLength);
  Travel := TrackLength - ThumbLength;
  if (Range = 0) or (Travel <= 0) then
    Exit(ButtonLength);
  if UseRightToLeftAlignment and (FKind = sbHorizontal) then
    Result := ButtonLength + (Travel * (Int64(EffectiveScrollMax) - EnsureRange(Value, FMin,
      EffectiveScrollMax)) + Range div 2) div Range
  else
    Result := ButtonLength + (Travel * (Int64(EnsureRange(Value, FMin, EffectiveScrollMax)) - FMin) +
      Range div 2) div Range;
end;

function TModernScrollBar.PartBounds(Part: TModernScrollBarPart): TRect;
var
  Button, ThumbLength, Start, Thickness, CrossOffset: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  Button := ButtonLength;
  case Part of
    msbpDecrease:
      if FKind = sbHorizontal then
      begin
        if UseRightToLeftAlignment then
          Result := Rect(ClientWidth - Button, 0, ClientWidth, ClientHeight)
        else
          Result := Rect(0, 0, Button, ClientHeight);
      end
      else
        Result := Rect(0, 0, ClientWidth, Button);
    msbpIncrease:
      if FKind = sbHorizontal then
      begin
        if UseRightToLeftAlignment then
          Result := Rect(0, 0, Button, ClientHeight)
        else
          Result := Rect(ClientWidth - Button, 0, ClientWidth, ClientHeight);
      end
      else
        Result := Rect(0, ClientHeight - Button, ClientWidth, ClientHeight);
    msbpThumb:
    begin
      if FPageSize <= 0 then
        ThumbLength := Math.Min(Scale96ToForm(32), TrackLength)
      else
        ThumbLength := EnsureRange((TrackLength * Math.Max(1, Math.Min(FPageSize, FMax - FMin + 1))) div
          Math.Max(1, FMax - FMin + 1), Math.Min(Scale96ToForm(8), TrackLength), TrackLength);
      if FDragging and not FThumbTracking then
        Start := PositionToThumbStart(FPreviewPosition)
      else
        Start := PositionToThumbStart(FPosition);
      if FMouseInside or FDragging or Focused then
        Thickness := FHoverThumbThickness
      else
        Thickness := FThumbThickness;
      Thickness := Math.Min(AxisSize, Scale96ToForm(Thickness));
      CrossOffset := (AxisSize - Thickness) div 2;
      if FKind = sbHorizontal then
        Result := Rect(Start, CrossOffset, Start + ThumbLength, CrossOffset + Thickness)
      else
        Result := Rect(CrossOffset, Start, CrossOffset + Thickness, Start + ThumbLength);
    end;
    msbpTrackBefore:
    begin
      Result := PartBounds(msbpThumb);
      if FKind = sbHorizontal then
        Result := Rect(Button, 0, Result.Left, ClientHeight)
      else
        Result := Rect(0, Button, ClientWidth, Result.Top);
    end;
    msbpTrackAfter:
    begin
      Result := PartBounds(msbpThumb);
      if FKind = sbHorizontal then
        Result := Rect(Result.Right, 0, ClientWidth - Button, ClientHeight)
      else
        Result := Rect(0, Result.Bottom, ClientWidth, ClientHeight - Button);
    end;
  end;
end;

function TModernScrollBar.PartAt(X, Y: Integer): TModernScrollBarPart;
var
  P: TModernScrollBarPart;
begin
  for P := msbpDecrease to msbpIncrease do
    if PtInRect(PartBounds(P), Point(X, Y)) then
      Exit(P);
  Result := msbpNone;
end;

function TModernScrollBar.PointerToPosition(X, Y: Integer): Integer;
var
  AxisPoint, ThumbLength, ThumbTravel: Integer;
  Range, Offset: Int64;
  R: TRect;
begin
  R := PartBounds(msbpThumb);
  if FKind = sbHorizontal then
  begin
    AxisPoint   := X - FDragOffset;
    ThumbLength := R.Right - R.Left;
  end
  else
  begin
    AxisPoint   := Y - FDragOffset;
    ThumbLength := R.Bottom - R.Top;
  end;
  ThumbTravel := TrackLength - ThumbLength;
  if ThumbTravel <= 0 then
    Exit(FMin);
  Offset := EnsureRange(AxisPoint - ButtonLength, 0, ThumbTravel);
  Range  := Int64(EffectiveScrollMax) - FMin;
  if UseRightToLeftAlignment and (FKind = sbHorizontal) then
    Offset := ThumbTravel - Offset;
  Result   := FMin + (Range * Offset + ThumbTravel div 2) div ThumbTravel;
end;

procedure TModernScrollBar.ApplyScroll(ScrollCode: TScrollCode; NewPos: Integer);
var
  ScrollPos: Integer;
begin
  ScrollPos := EnsureRange(NewPos, FMin, EffectiveScrollMax);
  Scroll(ScrollCode, ScrollPos);
  Position := ScrollPos;
end;

procedure TModernScrollBar.SetPressedPart(Part: TModernScrollBarPart);
begin
  if FPressedPart = Part then
    Exit;
  FPressedPart := Part;
  Invalidate;
end;

procedure TModernScrollBar.ScrollPart(Part: TModernScrollBarPart);
begin
  case Part of
    msbpDecrease: ApplyScroll(scLineUp, FPosition - FSmallChange);
    msbpIncrease: ApplyScroll(scLineDown, FPosition + FSmallChange);
    msbpTrackBefore, msbpTrackAfter:
      if (Part = msbpTrackBefore) xor (UseRightToLeftAlignment and (FKind = sbHorizontal)) then
        ApplyScroll(scPageUp, FPosition - FLargeChange)
      else
        ApplyScroll(scPageDown, FPosition + FLargeChange);
  end;
end;

procedure TModernScrollBar.StartRepeat(Part: TModernScrollBarPart);
begin
  if not IsEnabled or not (Part in [msbpDecrease, msbpIncrease, msbpTrackBefore, msbpTrackAfter]) then
    Exit;
  FRepeatPart := Part;
  FRepeatTimer.Interval := 350;
  FRepeatTimer.Enabled := True;
end;

procedure TModernScrollBar.StopRepeat;
begin
  FRepeatTimer.Enabled := False;
  FRepeatPart := msbpNone;
end;

procedure TModernScrollBar.RepeatScroll(Sender: TObject);
var
  OldPosition: Integer;
begin
  FRepeatTimer.Interval := 60;
  OldPosition := FPosition;
  if not MouseCapture then
  begin
    StopRepeat;
    SetPressedPart(msbpNone);
    Exit;
  end;
  if (FRepeatPart = msbpNone) or
    (PartAt(FRepeatPoint.X, FRepeatPoint.Y) <> FRepeatPart) then
  begin
    StopRepeat;
    Exit;
  end;
  ScrollPart(FRepeatPart);
  if FPosition = OldPosition then
    StopRepeat;
end;

procedure TModernScrollBar.Paint;
var
  Palette: TModernTheme;
  TrackInk, ThumbInk, HoverInk, PressedInk, ArrowInk, BorderInk: TColor;
  P: TModernScrollBarPart;
  R: TRect;
  Ink: TColor;
  Radius: Integer;
  CanvasScale: Double;
  Points: array[0..2] of TPoint;

  procedure DrawArrow(const BoundsRect: TRect; Increase: Boolean);
  var
    CX, CY, Half, Offset: Integer;
    Direction: Integer;
  begin
    if (BoundsRect.Right <= BoundsRect.Left) or (BoundsRect.Bottom <= BoundsRect.Top) then
      Exit;
    CX     := (BoundsRect.Left + BoundsRect.Right) div 2;
    CY     := (BoundsRect.Top + BoundsRect.Bottom) div 2;
    Half   := Math.Max(1, Math.Min(Scale96ToForm(3), Math.Min(BoundsRect.Right - BoundsRect.Left,
      BoundsRect.Bottom - BoundsRect.Top) div 3));
    Offset := Half * 2;
    Direction := 1;
    if UseRightToLeftAlignment and (FKind = sbHorizontal) then
      Direction := -1;
    if FKind = sbHorizontal then
    begin
      if not Increase then
        Direction := -Direction;
      Points[0]   := Point(CX - Direction * Half, CY - Offset);
      Points[1]   := Point(CX + Direction * Half, CY);
      Points[2]   := Point(CX - Direction * Half, CY + Offset);
    end
    else
    begin
      Direction := 1;
      if not Increase then
        Direction := -1;
      Points[0]   := Point(CX - Offset, CY - Direction * Half);
      Points[1]   := Point(CX, CY + Direction * Half);
      Points[2]   := Point(CX + Offset, CY - Direction * Half);
    end;
    Canvas.Brush.Color := ArrowInk;
    Canvas.Pen.Color   := ArrowInk;
    Canvas.Polygon(Points);
  end;

begin
  TrackInk   := FTrackColor;
  ThumbInk   := FThumbColor;
  HoverInk   := FHoverColor;
  PressedInk := FPressedColor;
  ArrowInk   := FArrowColor;
  BorderInk  := FBorderColor;
  Palette    := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    TrackInk   := Palette.CanvasColor;
    ThumbInk   := Palette.MutedTextColor;
    HoverInk   := Palette.BorderColor;
    PressedInk := Palette.TextColor;
    ArrowInk   := Palette.TextColor;
    if FBorderColor <> clNone then
      BorderInk := Palette.EffectiveDividerColor
    else
      BorderInk := clNone;
  end;
  if not Enabled then
  begin
    TrackInk  := clBtnFace;
    ThumbInk  := clBtnShadow;
    ArrowInk  := clGrayText;
    BorderInk := clBtnShadow;
    if Palette <> nil then
    begin
      TrackInk  := Palette.CanvasColor;
      ThumbInk  := Palette.MutedTextColor;
      ArrowInk  := Palette.MutedTextColor;
      BorderInk := Palette.EffectiveDividerColor;
    end;
  end;
  Canvas.Brush.Color := TrackInk;
  Canvas.Pen.Style   := psClear;
  Canvas.FillRect(ClientRect);
  CanvasScale := GetCanvasScaleFactor;
  Radius      := Math.Min(Scale96ToForm(FCornerRadius), AxisSize div 2);
  for P := msbpDecrease to msbpIncrease do
  begin
    R := PartBounds(P);
    if IsRectEmpty(R) then
      Continue;
    case P of
      msbpDecrease, msbpIncrease:
        Continue;
      msbpThumb:
      begin
        Ink := ThumbInk;
        if Enabled and (FPressedPart = P) then
          Ink := PressedInk
        else
        if Enabled and (FMouseInside or Focused) then
          Ink := HoverInk;
        DrawModernRoundedRect(Canvas, R, Math.Min(Radius, Math.Min(R.Right - R.Left, R.Bottom - R.Top) div 2),
          0, Ink, clNone, clNone, CanvasScale);
      end;
      else
        Continue;
    end;
  end;
  if FMouseInside and Enabled then
  begin
    DrawArrow(PartBounds(msbpDecrease), False);
    DrawArrow(PartBounds(msbpIncrease), True);
  end;
  if FMouseInside and (BorderInk <> clNone) then
  begin
    Canvas.Pen.Style   := psSolid;
    Canvas.Pen.Color   := BorderInk;
    Canvas.Brush.Style := bsClear;
    Canvas.Rectangle(0, 0, ClientWidth, ClientHeight);
    Canvas.Brush.Style := bsSolid;
  end;
end;

procedure TModernScrollBar.Resize;
begin
  inherited Resize;
  Invalidate;
end;

procedure TModernScrollBar.EnabledChanged;
begin
  FMouseInside := False;
  FHotPart     := msbpNone;
  StopRepeat;
  if not Enabled then
  begin
    FDragging := False;
    MouseCapture := False;
  end;
  SetPressedPart(msbpNone);
  inherited EnabledChanged;
end;

procedure TModernScrollBar.MouseEnter;
begin
  inherited MouseEnter;
  FMouseInside := True;
  Invalidate;
end;

procedure TModernScrollBar.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Part: TModernScrollBarPart;
begin
  inherited MouseMove(Shift, X, Y);
  if FDragging then
  begin
    if FThumbTracking then
      ApplyScroll(scTrack, PointerToPosition(X, Y))
    else
    begin
      FPreviewPosition := PointerToPosition(X, Y);
      Invalidate;
    end;
    Exit;
  end;
  FRepeatPoint := Point(X, Y);
  Part := PartAt(X, Y);
  if (FRepeatPart <> msbpNone) and (Part <> FRepeatPart) then
    StopRepeat;
  if FHotPart = Part then
    Exit;
  FHotPart := Part;
  Invalidate;
end;

procedure TModernScrollBar.MouseLeave;
begin
  inherited MouseLeave;
  FMouseInside := False;
  FHotPart     := msbpNone;
  Invalidate;
end;

procedure TModernScrollBar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Part: TModernScrollBarPart;
  R: TRect;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button <> mbLeft) or not Enabled then
    Exit;
  Part := PartAt(X, Y);
  SetPressedPart(Part);
  if Part = msbpThumb then
  begin
    R := PartBounds(Part);
    if FKind = sbHorizontal then
      FDragOffset := X - R.Left
    else
      FDragOffset := Y - R.Top;
    FPreviewPosition := FPosition;
    FDragging := True;
    MouseCapture := True;
  end
  else if Part in [msbpDecrease, msbpIncrease, msbpTrackBefore, msbpTrackAfter] then
  begin
    FRepeatPoint := Point(X, Y);
    ScrollPart(Part);
    MouseCapture := True;
    StartRepeat(Part);
  end;
end;

procedure TModernScrollBar.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  if Button <> mbLeft then
    Exit;
  StopRepeat;
  if FDragging then
  begin
    ApplyScroll(scPosition, PointerToPosition(X, Y));
    ApplyScroll(scEndScroll, FPosition);
  end;
  FDragging    := False;
  MouseCapture := False;
  SetPressedPart(msbpNone);
end;

procedure TModernScrollBar.CaptureChanged;
begin
  inherited CaptureChanged;
  if not MouseCapture then
  begin
    FDragging := False;
    StopRepeat;
    SetPressedPart(msbpNone);
  end;
end;

procedure TModernScrollBar.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernScrollBar.DoExit;
begin
  FDragging    := False;
  MouseCapture := False;
  StopRepeat;
  SetPressedPart(msbpNone);
  Invalidate;
  inherited DoExit;
end;

procedure TModernScrollBar.KeyDown(var Key: Word; Shift: TShiftState);
begin
  if not Enabled then
  begin
    inherited KeyDown(Key, Shift);
    Exit;
  end;
  case Key of
    VK_LEFT:
      if FKind = sbHorizontal then
        ApplyScroll(scLineUp, FPosition - FSmallChange);
    VK_UP:
      if FKind = sbVertical then
        ApplyScroll(scLineUp, FPosition - FSmallChange);
    VK_RIGHT:
      if FKind = sbHorizontal then
        ApplyScroll(scLineDown, FPosition + FSmallChange);
    VK_DOWN:
      if FKind = sbVertical then
        ApplyScroll(scLineDown, FPosition + FSmallChange);
    VK_PRIOR:
      ApplyScroll(scPageUp, FPosition - FLargeChange);
    VK_NEXT:
      ApplyScroll(scPageDown, FPosition + FLargeChange);
    VK_HOME:
      ApplyScroll(scTop, FMin);
    VK_END:
      ApplyScroll(scBottom, EffectiveScrollMax);
    else
    begin
      inherited KeyDown(Key, Shift);
      Exit;
    end;
  end;
  inherited KeyDown(Key, Shift);
end;

function TModernScrollBar.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  Step, WheelSteps, OldPosition: Integer;
begin
  OldPosition := FPosition;
  Step := Math.Max(1, FSmallChange);
  WheelSteps := Math.Max(1, Abs(WheelDelta) div 120);
  if WheelDelta <> 0 then
    ApplyScroll(scTrack, FPosition - Step * WheelSteps * Sign(WheelDelta));
  Result := FPosition <> OldPosition;
  if not Result then
    Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
end;

procedure TModernScrollBar.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  Message.Result := DLGC_WANTARROWS or DLGC_WANTCHARS;
end;

end.
