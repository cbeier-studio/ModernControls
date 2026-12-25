unit ModernSlider;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, LMessages, LCLType, ModernThemeManager;

type
  TModernSliderOrientation = (msloHorizontal, msloVertical);
  TModernSliderLayout = (mslLeft, mslRight, mslAbove, mslBelow);

  TModernSlider = class(TCustomControl)
  private
    FMin, FMax, FValue, FEndValue, FStep: Integer;
    FRangeMode, FEndActive, FDragging, FChooseDirection: Boolean;
    FDragOffset: Integer;
    FTrackColor, FBarColor, FThumbColor, FThumbBorderColor: TColor;
    FThumbBorderWidth: Integer;
    FOrientation: TModernSliderOrientation;
    FLayout: TModernSliderLayout;
    FShowTickMarks, FShowCaption, FCaptionSizeValid, FShowButtons: Boolean;
    FTickInterval, FTickSize, FTickWidth: Integer;
    FTickColor: TColor;
    FCaptionSize: TSize;
    FOnChange: TNotifyEvent;
    FThemeBinding: TModernControlTheme;
    procedure SetMin(AValue: Integer);
    procedure SetMax(AValue: Integer);
    procedure SetValue(AValue: Integer);
    procedure SetEndValue(AValue: Integer);
    procedure SetStep(AValue: Integer);
    procedure SetTrackColor(AValue: TColor);
    procedure SetBarColor(AValue: TColor);
    procedure SetThumbColor(AValue: TColor);
    procedure SetThumbBorderColor(AValue: TColor);
    procedure SetThumbBorderWidth(AValue: Integer);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure UpdateValues(AValue, AEndValue: Integer);
    procedure StopDrag;
    procedure MoveThumb(AValue: Int64);
    procedure SetOrientation(AValue: TModernSliderOrientation);
    procedure SetLayout(AValue: TModernSliderLayout);
    procedure SetShowTickMarks(AValue: Boolean);
    procedure SetShowCaption(AValue: Boolean);
    procedure SetShowButtons(AValue: Boolean);
    procedure SetTickInterval(AValue: Integer);
    procedure SetTickSize(AValue: Integer);
    procedure SetTickWidth(AValue: Integer);
    procedure SetTickColor(AValue: TColor);
    procedure MetricsChanged;
    function ScaleLogical(Value: Integer): Integer;
    function CaptionSize: TSize;
    function Reversed: Boolean;
    procedure SliderGeometry(out CaptionArea, DecreaseArea, IncreaseArea: TRect; out AxisStart, AxisEnd,
      CrossCenter, Radius: Integer);
    function ValueToAxis(AValue, AxisStart, AxisEnd: Integer): Integer;
    function AxisToValue(Position, AxisStart, AxisEnd: Integer): Integer;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    procedure SetRangeMode(AValue: Boolean); virtual;
    procedure DoChange; virtual;
    function CanAdjust: Boolean; virtual;
    function SliderBackground: TColor; virtual;
    class function GetControlClassDefaultSize: TSize; override;
    procedure Loaded; override;
    procedure FontChanged(Sender: TObject); override;
    procedure DoAutoSize; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure SetColor(Value: TColor); override;
    procedure Paint; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure CaptureChanged; override;
    procedure EnabledChanged; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure EraseBackground(DC: HDC); override;
    procedure SetLimits(AMin, AMax: Integer);
    procedure SetRange(AStart, AEnd: Integer);
  published
    property Align;
    property AutoSize default False;
    property Anchors;
    property BiDiMode;
    property BorderSpacing;
    property Color default clBtnFace;
    property Constraints;
    property Enabled;
    property Font;
    property ParentFont;
    property Hint;
    property ParentBiDiMode;
    property ParentColor default True;
    property ParentShowHint;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property Min: Integer read FMin write SetMin default 0;
    property Max: Integer read FMax write SetMax default 100;
    property Value: Integer read FValue write SetValue default 0;
    property EndValue: Integer read FEndValue write SetEndValue default 100;
    property RangeMode: Boolean read FRangeMode write SetRangeMode default False;
    property ShowButtons: Boolean read FShowButtons write SetShowButtons default False;
    property Step: Integer read FStep write SetStep default 1;
    property TrackColor: TColor read FTrackColor write SetTrackColor default clBtnShadow;
    property BarColor: TColor read FBarColor write SetBarColor default clHighlight;
    property ThumbColor: TColor read FThumbColor write SetThumbColor default clWindow;
    property ThumbBorderColor: TColor read FThumbBorderColor write SetThumbBorderColor default clHighlight;
    property ThumbBorderWidth: Integer read FThumbBorderWidth write SetThumbBorderWidth default 2;
    property Orientation: TModernSliderOrientation read FOrientation write SetOrientation default msloHorizontal;
    property ShowTickMarks: Boolean read FShowTickMarks write SetShowTickMarks default False;
    property TickInterval: Integer read FTickInterval write SetTickInterval default 0;
    property TickSize: Integer read FTickSize write SetTickSize default 4;
    property TickWidth: Integer read FTickWidth write SetTickWidth default 1;
    property TickColor: TColor read FTickColor write SetTickColor default clDefault;
    property ShowCaption: Boolean read FShowCaption write SetShowCaption default False;
    property Layout: TModernSliderLayout read FLayout write SetLayout default mslAbove;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnClick;
    property OnDblClick;
    property OnContextPopup;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnResize;
    property OnChangeBounds;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyUp;
    property OnKeyPress;
    property OnUTF8KeyPress;
  end;

implementation

uses
  Math, SysUtils, Forms, LCLIntf, ModernButton;

const
  SliderThumbRadius = 8;

class function TModernSlider.GetControlClassDefaultSize: TSize;
begin
  Result := Size(180, 32);
end;

constructor TModernSlider.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FMax      := 100;
  FEndValue := 100;
  FStep     := 1;
  FTrackColor := clBtnShadow;
  FBarColor := clHighlight;
  FThumbColor := clWindow;
  FThumbBorderColor := clHighlight;
  FThumbBorderWidth := 2;
  FLayout := mslAbove;
  FTickSize := 4;
  FTickWidth := 1;
  FTickColor := clDefault;
  Color     := clBtnFace;
  ParentColor := True;
  TabStop   := True;
  AccessibleRole := larTrackBar;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

procedure TModernSlider.UpdateValues(AValue, AEndValue: Integer);
begin
  if not (csLoading in ComponentState) then
  begin
    AValue    := EnsureRange(AValue, FMin, FMax);
    AEndValue := EnsureRange(AEndValue, FMin, FMax);
    if FRangeMode then
      AEndValue := Math.Max(AValue, AEndValue);
  end;
  if (FValue = AValue) and (FEndValue = AEndValue) then
    Exit;
  FValue    := AValue;
  FEndValue := AEndValue;
  Invalidate;
  DoChange;
end;

procedure TModernSlider.DoChange;
begin
  if Assigned(FOnChange) and (ComponentState * [csLoading, csDesigning, csDestroying] = []) then
    FOnChange(Self);
end;

procedure TModernSlider.SetLimits(AMin, AMax: Integer);
begin
  FMin := AMin;
  FMax := AMax;
  if not (csLoading in ComponentState) then
    FMax := Math.Max(FMin, FMax);
  MetricsChanged;
  UpdateValues(FValue, FEndValue);
end;

procedure TModernSlider.SetMin(AValue: Integer);
begin
  SetLimits(AValue, FMax);
end;

procedure TModernSlider.SetMax(AValue: Integer);
begin
  if csLoading in ComponentState then
    SetLimits(FMin, AValue)
  else
    SetLimits(Math.Min(FMin, AValue), AValue);
end;

procedure TModernSlider.SetValue(AValue: Integer);
begin
  if FRangeMode and not (csLoading in ComponentState) then
    AValue := Math.Min(AValue, FEndValue);
  UpdateValues(AValue, FEndValue);
end;

procedure TModernSlider.SetEndValue(AValue: Integer);
begin
  UpdateValues(FValue, AValue);
end;

procedure TModernSlider.SetRange(AStart, AEnd: Integer);
begin
  UpdateValues(Math.Min(AStart, AEnd), Math.Max(AStart, AEnd));
end;

procedure TModernSlider.SetShowButtons(AValue: Boolean);
begin
  if FShowButtons = AValue then Exit;
  FShowButtons := AValue;
  StopDrag;
  Invalidate;
end;

procedure TModernSlider.SetStep(AValue: Integer);
begin
  FStep := Math.Max(1, AValue);
end;

procedure TModernSlider.SetRangeMode(AValue: Boolean);
begin
  if FRangeMode = AValue then
    Exit;
  StopDrag;
  FRangeMode := AValue;
  FEndActive := False;
  MetricsChanged;
  UpdateValues(FValue, FEndValue);
end;

procedure TModernSlider.Loaded;
begin
  FMax      := Math.Max(FMin, FMax);
  FValue    := EnsureRange(FValue, FMin, FMax);
  FEndValue := EnsureRange(FEndValue, FMin, FMax);
  if FRangeMode then
    FEndValue := Math.Max(FValue, FEndValue);
  inherited Loaded;
  ParentBackground := Color = clNone;
  MetricsChanged;
end;

procedure TModernSlider.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := Color = clNone;
end;

procedure TModernSlider.EraseBackground(DC: HDC);
begin
  if Color <> clNone then
    inherited EraseBackground(DC);
end;

procedure TModernSlider.SetTrackColor(AValue: TColor);
begin
  FTrackColor := AValue;
  Invalidate;
end;

procedure TModernSlider.SetBarColor(AValue: TColor);
begin
  FBarColor := AValue;
  Invalidate;
end;

procedure TModernSlider.SetThumbColor(AValue: TColor);
begin
  FThumbColor := AValue;
  Invalidate;
end;

procedure TModernSlider.SetThumbBorderColor(AValue: TColor);
begin
  FThumbBorderColor := AValue;
  Invalidate;
end;

procedure TModernSlider.SetThumbBorderWidth(AValue: Integer);
begin
  AValue := Math.Max(0, AValue);
  if FThumbBorderWidth = AValue then
    Exit;
  FThumbBorderWidth := AValue;
  Invalidate;
end;

function TModernSlider.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernSlider.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

procedure TModernSlider.SetOrientation(AValue: TModernSliderOrientation);
begin
  if FOrientation = AValue then
    Exit;
  StopDrag;
  FOrientation := AValue;
  MetricsChanged;
end;

procedure TModernSlider.SetLayout(AValue: TModernSliderLayout);
begin
  if FLayout = AValue then
    Exit;
  StopDrag;
  FLayout := AValue;
  MetricsChanged;
end;

procedure TModernSlider.SetShowTickMarks(AValue: Boolean);
begin
  if FShowTickMarks = AValue then
    Exit;
  StopDrag;
  FShowTickMarks := AValue;
  MetricsChanged;
end;

procedure TModernSlider.SetShowCaption(AValue: Boolean);
begin
  if FShowCaption = AValue then
    Exit;
  StopDrag;
  FShowCaption := AValue;
  MetricsChanged;
end;

procedure TModernSlider.SetTickInterval(AValue: Integer);
begin
  FTickInterval := Math.Max(0, AValue);
  Invalidate;
end;

procedure TModernSlider.SetTickSize(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, High(SmallInt));
  if FTickSize = AValue then
    Exit;
  StopDrag;
  FTickSize := AValue;
  MetricsChanged;
end;

procedure TModernSlider.SetTickWidth(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, High(SmallInt));
  if FTickWidth = AValue then
    Exit;
  StopDrag;
  FTickWidth := AValue;
  MetricsChanged;
end;

procedure TModernSlider.SetTickColor(AValue: TColor);
begin
  FTickColor := AValue;
  Invalidate;
end;

procedure TModernSlider.MetricsChanged;
begin
  FCaptionSizeValid := False;
  InvalidatePreferredSize;
  if AutoSize and not (csLoading in ComponentState) then
    AdjustSize;
  Invalidate;
end;

procedure TModernSlider.FontChanged(Sender: TObject);
begin
  FCaptionSizeValid := False;
  inherited FontChanged(Sender);
end;

function TModernSlider.CaptionSize: TSize;
var
  DC: HDC;
  MeasuringCanvas: TCanvas;
  Digits, DigitWidth, I: Integer;
begin
  if not FCaptionSizeValid then
  begin
    Digits := Math.Max(Length(IntToStr(Abs(Int64(FMin)))), Length(IntToStr(Abs(Int64(FMax)))));
    FCaptionSize := Size(Digits * ScaleLogical(8), Math.Max(1, Abs(Font.Height)));
    DC := GetDC(0);
    if DC <> 0 then
    try
      MeasuringCanvas := TCanvas.Create;
      try
        MeasuringCanvas.Handle := DC;
        MeasuringCanvas.Font.Assign(Font);
        DigitWidth := 0;
        for I := 0 to 9 do
          DigitWidth := Math.Max(DigitWidth, MeasuringCanvas.TextWidth(IntToStr(I)));
        FCaptionSize.cx := Digits * DigitWidth;
        if FMin < 0 then
          Inc(FCaptionSize.cx, MeasuringCanvas.TextWidth('-'));
        if FRangeMode then
          FCaptionSize.cx := 2 * FCaptionSize.cx + MeasuringCanvas.TextWidth(' - ');
        FCaptionSize.cy := MeasuringCanvas.TextHeight('Mg');
      finally
        MeasuringCanvas.Free;
      end;
    finally
      ReleaseDC(0, DC);
    end;
    FCaptionSizeValid := True;
  end;
  Result := FCaptionSize;
end;

function TModernSlider.ScaleLogical(Value: Integer): Integer;
begin
  if GetParentDesignControl(Self) <> nil then
    Result := Scale96ToForm(Value)
  else
    Result := Value;
end;

procedure TModernSlider.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  CrossSize: Integer;
  TextSize: TSize;
begin
  CrossSize := ScaleLogical(32);
  if FShowTickMarks and (FTickSize > 0) and (FTickWidth > 0) then
    Inc(CrossSize, ScaleLogical(FTickSize + 2));
  if FShowCaption then
  begin
    TextSize := CaptionSize;
    if (FOrientation = msloHorizontal) and (FLayout in [mslAbove, mslBelow]) then
      Inc(CrossSize, TextSize.cy + ScaleLogical(2))
    else if (FOrientation = msloVertical) and (FLayout in [mslLeft, mslRight]) then
      Inc(CrossSize, TextSize.cx + ScaleLogical(2))
    else if FOrientation = msloHorizontal then
      CrossSize := Math.Max(CrossSize, TextSize.cy)
    else
      CrossSize := Math.Max(CrossSize, TextSize.cx);
  end;
  PreferredWidth := 0;
  PreferredHeight := 0;
  if FOrientation = msloHorizontal then
    PreferredHeight := Math.Max(1, CrossSize)
  else
    PreferredWidth := Math.Max(1, CrossSize);
end;

procedure TModernSlider.DoAutoSize;
var
  PreferredWidth, PreferredHeight, NewLeft, NewTop: Integer;
begin
  GetPreferredSize(PreferredWidth, PreferredHeight);
  NewLeft := Left;
  NewTop := Top;
  if FOrientation = msloHorizontal then
  begin
    if HeightIsAnchored or (PreferredHeight = Height) then
      Exit;
    if akBottom in Anchors then
      Inc(NewTop, Height - PreferredHeight);
    SetBoundsKeepBase(NewLeft, NewTop, Width, PreferredHeight);
  end
  else
  begin
    if WidthIsAnchored or (PreferredWidth = Width) then
      Exit;
    if akRight in Anchors then
      Inc(NewLeft, Width - PreferredWidth);
    SetBoundsKeepBase(NewLeft, NewTop, PreferredWidth, Height);
  end;
end;

function TModernSlider.Reversed: Boolean;
begin
  Result := (FOrientation = msloVertical) or UseRightToLeftAlignment;
end;

procedure TModernSlider.SliderGeometry(out CaptionArea, DecreaseArea, IncreaseArea: TRect; out AxisStart,
  AxisEnd, CrossCenter, Radius: Integer);
var
  TextSize: TSize;
  Rail: TRect;
  Reserved, Gap, TickBand, RailWidth, RailHeight, Inset, ButtonSize: Integer;
  FirstButton, LastButton: TRect;
begin
  Rail := ClientRect;
  CaptionArea := Rect(0, 0, 0, 0);
  Gap := ScaleLogical(2);
  if FShowCaption then
  begin
    TextSize := CaptionSize;
    CaptionArea := Rail;
    case FLayout of
      mslLeft, mslRight:
      begin
        Reserved := Math.Min(TextSize.cx, Math.Max(0, ClientWidth - Gap - ScaleLogical(16)));
        if FLayout = mslLeft then
        begin
          CaptionArea.Right := Reserved;
          Rail.Left := Math.Min(Rail.Right, Reserved + Gap);
        end
        else
        begin
          CaptionArea.Left := ClientWidth - Reserved;
          Rail.Right := Math.Max(Rail.Left, CaptionArea.Left - Gap);
        end;
      end;
      mslAbove, mslBelow:
      begin
        Reserved := Math.Min(TextSize.cy, Math.Max(0, ClientHeight - Gap - ScaleLogical(16)));
        if FLayout = mslAbove then
        begin
          CaptionArea.Bottom := Reserved;
          Rail.Top := Math.Min(Rail.Bottom, Reserved + Gap);
        end
        else
        begin
          CaptionArea.Top := ClientHeight - Reserved;
          Rail.Bottom := Math.Max(Rail.Top, CaptionArea.Top - Gap);
        end;
      end;
    end;
  end;
  if FShowTickMarks and (FTickSize > 0) and (FTickWidth > 0) then
  begin
    TickBand := ScaleLogical(FTickSize + 2);
    if FOrientation = msloHorizontal then
      Dec(Rail.Bottom, Math.Min(TickBand, Math.Max(0, Rail.Bottom - Rail.Top - ScaleLogical(16))))
    else
      Dec(Rail.Right, Math.Min(TickBand, Math.Max(0, Rail.Right - Rail.Left - ScaleLogical(16))));
  end;
  DecreaseArea := Rect(0, 0, 0, 0);
  IncreaseArea := DecreaseArea;
  if FShowButtons and not FRangeMode then
  begin
    if FOrientation = msloHorizontal then
    begin
      ButtonSize := Math.Min(ScaleLogical(24), (Rail.Width - ScaleLogical(18)) div 2);
      if ButtonSize >= ScaleLogical(8) then
      begin
        FirstButton := Rect(Rail.Left, Rail.Top, Rail.Left + ButtonSize, Rail.Bottom);
        LastButton := Rect(Rail.Right - ButtonSize, Rail.Top, Rail.Right, Rail.Bottom);
        Inc(Rail.Left, ButtonSize);
        Dec(Rail.Right, ButtonSize);
      end;
    end
    else
    begin
      ButtonSize := Math.Min(ScaleLogical(24), (Rail.Height - ScaleLogical(18)) div 2);
      if ButtonSize >= ScaleLogical(8) then
      begin
        FirstButton := Rect(Rail.Left, Rail.Top, Rail.Right, Rail.Top + ButtonSize);
        LastButton := Rect(Rail.Left, Rail.Bottom - ButtonSize, Rail.Right, Rail.Bottom);
        Inc(Rail.Top, ButtonSize);
        Dec(Rail.Bottom, ButtonSize);
      end;
    end;
    if ButtonSize >= ScaleLogical(8) then
      if Reversed then
      begin
        DecreaseArea := LastButton;
        IncreaseArea := FirstButton;
      end
      else
      begin
        DecreaseArea := FirstButton;
        IncreaseArea := LastButton;
      end;
  end;
  RailWidth := Rail.Right - Rail.Left;
  RailHeight := Rail.Bottom - Rail.Top;
  Radius := Math.Min(ScaleLogical(SliderThumbRadius), Math.Min(RailWidth, RailHeight) div 2);
  if FOrientation = msloHorizontal then
  begin
    Inset := Math.Min(Math.Max(0, RailWidth - 1) div 2, Radius + ScaleLogical(3));
    AxisStart := Rail.Left + Inset;
    AxisEnd := Math.Max(AxisStart, Rail.Right - 1 - Inset);
    CrossCenter := Rail.Top + RailHeight div 2;
  end
  else
  begin
    Inset := Math.Min(Math.Max(0, RailHeight - 1) div 2, Radius + ScaleLogical(3));
    AxisStart := Rail.Top + Inset;
    AxisEnd := Math.Max(AxisStart, Rail.Bottom - 1 - Inset);
    CrossCenter := Rail.Left + RailWidth div 2;
  end;
end;

function TModernSlider.ValueToAxis(AValue, AxisStart, AxisEnd: Integer): Integer;
var
  Offset, Span: Integer;
  ValueSpan: Int64;
begin
  Span := AxisEnd - AxisStart;
  ValueSpan := Int64(FMax) - FMin;
  Offset := 0;
  if ValueSpan > 0 then
    Offset := (Span * (Int64(AValue) - FMin) + ValueSpan div 2) div ValueSpan;
  if Reversed then
    Offset := Span - Offset;
  Result := AxisStart + Offset;
end;

function TModernSlider.AxisToValue(Position, AxisStart, AxisEnd: Integer): Integer;
var
  Offset, Span: Integer;
begin
  Span := AxisEnd - AxisStart;
  if Span <= 0 then
  begin
    if FEndActive then
      Exit(FEndValue);
    Exit(FValue);
  end;
  Offset := EnsureRange(Position - AxisStart, 0, Span);
  if Reversed then
    Offset := Span - Offset;
  Result := FMin + ((Int64(FMax) - FMin) * Offset + Span div 2) div Span;
end;

function TModernSlider.SliderBackground: TColor;
begin
  if Color = clNone then Exit(clNone);
  if ParentColor and (Parent <> nil) then
    Result := ModernParentSurfaceColor(Self)
  else
    Result := GetRGBColorResolvingParent;
end;

procedure TModernSlider.Paint;
var
  Palette: TModernTheme;
  Background, TrackInk, BarInk, ThumbInk, BorderInk, FocusInk, TickInk, CaptionInk: TColor;
  CaptionArea, DecreaseArea, IncreaseArea: TRect;
  Radius, TrackWidth, Center, AxisStart, AxisEnd, StartPosition, EndPosition,
    CaptionPosition, CaptionLength: Integer;
  CanvasScale: Double;
  CaptionText: string;
  TextStyle: TTextStyle;

  procedure DrawStepButton(const Area: TRect; Increase: Boolean);
  var
    X, Y, HalfSpan, HalfStroke: Integer;
  begin
    HalfSpan := Math.Min(ScaleLogical(5), Math.Min(Area.Width, Area.Height) div 2);
    HalfStroke := Math.Min(ScaleLogical(1), HalfSpan div 2);
    if HalfStroke < 1 then Exit;
    X := (Area.Left + Area.Right) div 2;
    Y := (Area.Top + Area.Bottom) div 2;
    DrawModernRoundedRect(Canvas, Rect(X - HalfSpan, Y - HalfStroke,
      X + HalfSpan, Y + HalfStroke), HalfStroke, 0, CaptionInk, clNone, clNone, CanvasScale);
    if Increase then
      DrawModernRoundedRect(Canvas, Rect(X - HalfStroke, Y - HalfSpan,
        X + HalfStroke, Y + HalfSpan), HalfStroke, 0, CaptionInk, clNone, clNone, CanvasScale);
  end;

  function AxisBounds(Axis, Cross, AxisSize, CrossSize: Integer): TRect;
  begin
    if FOrientation = msloHorizontal then
      Result := Bounds(Axis, Cross, AxisSize, CrossSize)
    else
      Result := Bounds(Cross, Axis, CrossSize, AxisSize);
  end;

  procedure DrawBar(A, B: Integer; Ink: TColor);
  var
    Length: Integer;
  begin
    Length := Abs(B - A);
    if Length = 0 then
      Exit;
    DrawModernRoundedRect(Canvas, AxisBounds(Math.Min(A, B), Center - TrackWidth div 2, Length, TrackWidth),
      Math.Min(TrackWidth, Length) div 2, 0, Ink, clNone, clNone, CanvasScale);
  end;

  procedure DrawThumb(Position: Integer; Active: Boolean);
  var
    FocusRadius, BorderWidth: Integer;
  begin
    if Active and Focused and IsEnabled then
    begin
      FocusRadius := Radius + ScaleLogical(2);
      DrawModernRoundedRect(Canvas, AxisBounds(Position - FocusRadius, Center - FocusRadius,
        2 * FocusRadius, 2 * FocusRadius), FocusRadius, ScaleLogical(1),
        clNone, FocusInk, clNone, CanvasScale);
    end;
    BorderWidth := 0;
    if BorderInk <> clNone then
      BorderWidth := Math.Min(Radius, ScaleLogical(Math.Min(SliderThumbRadius, ThumbBorderWidth)));
    DrawModernRoundedRect(Canvas, AxisBounds(Position - Radius, Center - Radius, 2 * Radius, 2 * Radius),
      Radius, BorderWidth, ThumbInk, BorderInk, clNone, CanvasScale);
  end;

  procedure DrawTicks;
  var
    Size, Width, Cross, Limit, MaxTicks: Integer;
    ValueSpan, Interval, Offset: Int64;

    procedure DrawTick(Position: Integer);
    begin
      Canvas.FillRect(AxisBounds(Position - Width div 2, Cross, Width, Size));
    end;

  begin
    if not FShowTickMarks or (FTickSize = 0) or (FTickWidth = 0) or (TickInk = clNone) then
      Exit;
    if FOrientation = msloHorizontal then
      Limit := ClientHeight
    else
      Limit := ClientWidth;
    if not IsRectEmpty(CaptionArea) then
    begin
      if (FOrientation = msloHorizontal) and (FLayout = mslBelow) then
        Limit := CaptionArea.Top
      else if (FOrientation = msloVertical) and (FLayout = mslRight) then
        Limit := CaptionArea.Left;
    end;
    Cross := Center + Radius + ScaleLogical(2);
    Size := Math.Min(ScaleLogical(FTickSize), Limit - Cross);
    if Size <= 0 then
      Exit;
    Width := Math.Max(1, ScaleLogical(FTickWidth));
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := TickInk;
    DrawTick(ValueToAxis(FMin, AxisStart, AxisEnd));
    ValueSpan := Int64(FMax) - FMin;
    if (ValueSpan = 0) or (AxisStart = AxisEnd) then
      Exit;
    MaxTicks := Math.Max(1, (AxisEnd - AxisStart) div Math.Max(Width + 1, ScaleLogical(8)));
    Interval := FTickInterval;
    if Interval = 0 then
      Interval := Math.Max(Int64(1), (ValueSpan + Math.Min(10, MaxTicks) - 1) div Math.Min(10, MaxTicks))
    else if ValueSpan div Interval > MaxTicks then
      Interval := Interval * ((ValueSpan + Interval * MaxTicks - 1) div (Interval * MaxTicks));
    Offset := Interval;
    while Offset < ValueSpan do
    begin
      DrawTick(ValueToAxis(Integer(FMin + Offset), AxisStart, AxisEnd));
      Inc(Offset, Interval);
    end;
    DrawTick(ValueToAxis(FMax, AxisStart, AxisEnd));
  end;

begin
  Background := SliderBackground;
  if Background <> clNone then
    PaintModernSurface(Canvas, ClientRect, Background);
  SliderGeometry(CaptionArea, DecreaseArea, IncreaseArea, AxisStart, AxisEnd, Center, Radius);
  if Radius <= 0 then
    Exit;
  TrackWidth := Math.Max(1, Math.Min(ScaleLogical(6), 2 * Radius));
  CanvasScale := GetCanvasScaleFactor;
  TrackInk := TrackColor;
  BarInk := BarColor;
  ThumbInk := ThumbColor;
  BorderInk := ThumbBorderColor;
  FocusInk := clHighlight;
  TickInk := TickColor;
  CaptionInk := Font.Color;
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    TrackInk := Palette.SelectionColor;
    BarInk := Palette.EffectiveAccentColor;
    ThumbInk := Palette.SurfaceColor;
    if BorderInk <> clNone then
      BorderInk := Palette.EffectiveAccentColor;
    FocusInk := Palette.FocusColor;
    CaptionInk := Palette.TextColor;
  end;
  if not IsEnabled then
  begin
    TrackInk := clBtnFace;
    BarInk := clGrayText;
    ThumbInk := clBtnFace;
    if BorderInk <> clNone then
      BorderInk := clGrayText;
    CaptionInk := clGrayText;
    if Palette <> nil then
    begin
      TrackInk := Palette.SurfaceColor;
      BarInk := Palette.MutedTextColor;
      ThumbInk := Palette.SurfaceColor;
      if BorderInk <> clNone then
        BorderInk := BarInk;
      CaptionInk := Palette.MutedTextColor;
    end;
  end;
  if TickInk = clDefault then
  begin
    TickInk := clGrayText;
    if Palette <> nil then
      TickInk := Palette.MutedTextColor;
  end;

  DrawStepButton(DecreaseArea, False);
  DrawStepButton(IncreaseArea, True);
  DrawBar(AxisStart, AxisEnd, TrackInk);
  StartPosition := ValueToAxis(FValue, AxisStart, AxisEnd);
  if FRangeMode then
    EndPosition := ValueToAxis(FEndValue, AxisStart, AxisEnd)
  else
    EndPosition := ValueToAxis(FMin, AxisStart, AxisEnd);
  DrawBar(StartPosition, EndPosition, BarInk);
  DrawTicks;
  CaptionPosition := StartPosition;
  if FEndActive then
  begin
    DrawThumb(StartPosition, False);
    DrawThumb(EndPosition, True);
    CaptionPosition := EndPosition;
  end
  else
  begin
    if FRangeMode then
      DrawThumb(EndPosition, False);
    DrawThumb(StartPosition, True);
  end;

  if IsRectEmpty(CaptionArea) then
    Exit;
  CaptionText := IntToStr(FValue);
  if FRangeMode then
    CaptionText := CaptionText + ' - ' + IntToStr(FEndValue);
  Canvas.Font.Assign(Font);
  Canvas.Font.Color := CaptionInk;
  if (FOrientation = msloHorizontal) and (FLayout in [mslAbove, mslBelow]) then
  begin
    CaptionLength := Math.Min(ClientWidth, Canvas.TextWidth(CaptionText) + 2);
    CaptionArea.Left := EnsureRange(CaptionPosition - CaptionLength div 2, 0, ClientWidth - CaptionLength);
    CaptionArea.Right := CaptionArea.Left + CaptionLength;
  end
  else if (FOrientation = msloVertical) and (FLayout in [mslLeft, mslRight]) then
  begin
    CaptionLength := Math.Min(ClientHeight, Canvas.TextHeight(CaptionText));
    CaptionArea.Top := EnsureRange(CaptionPosition - CaptionLength div 2, 0, ClientHeight - CaptionLength);
    CaptionArea.Bottom := CaptionArea.Top + CaptionLength;
  end;
  TextStyle := Canvas.TextStyle;
  TextStyle.Alignment := taCenter;
  TextStyle.Layout := tlCenter;
  TextStyle.SingleLine := True;
  TextStyle.Clipping := True;
  TextStyle.EndEllipsis := True;
  TextStyle.Opaque := False;
  TextStyle.ShowPrefix := False;
  Canvas.Brush.Style := bsClear;
  Canvas.TextRect(CaptionArea, CaptionArea.Left, CaptionArea.Top, CaptionText, TextStyle);
end;

procedure TModernSlider.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernSlider.DoExit;
begin
  StopDrag;
  Invalidate;
  inherited DoExit;
end;

procedure TModernSlider.StopDrag;
begin
  FDragging := False;
  FChooseDirection := False;
  if MouseCapture then
    MouseCapture := False;
end;

procedure TModernSlider.CaptureChanged;
begin
  if not MouseCapture then
  begin
    FDragging := False;
    FChooseDirection := False;
  end;
  inherited CaptureChanged;
end;

procedure TModernSlider.EnabledChanged;
begin
  if not IsEnabled then
    StopDrag;
  Invalidate;
  inherited EnabledChanged;
end;

procedure TModernSlider.MoveThumb(AValue: Int64);
var
  NewValue: Integer;
begin
  NewValue := EnsureRange(AValue, Int64(FMin), Int64(FMax));
  if FEndActive then
    SetEndValue(NewValue)
  else
    SetValue(NewValue);
end;

procedure TModernSlider.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS or DLGC_WANTCHARS;
end;

function TModernSlider.CanAdjust: Boolean;
begin
  Result := IsEnabled;
end;

procedure TModernSlider.KeyDown(var Key: Word; Shift: TShiftState);
var
  CurrentValue, HorizontalStep: Integer;
  Target: Int64;
begin
  inherited KeyDown(Key, Shift);
  if not CanAdjust or (Shift <> []) then
    Exit;
  if (Key = VK_SPACE) and FRangeMode then
  begin
    StopDrag;
    FEndActive := not FEndActive;
    Invalidate;
    Key := 0;
    Exit;
  end;
  CurrentValue := FValue;
  if FEndActive then
    CurrentValue := FEndValue;
  HorizontalStep := FStep;
  if UseRightToLeftAlignment then
    HorizontalStep := -HorizontalStep;
  case Key of
    VK_LEFT:
      Target := Int64(CurrentValue) - HorizontalStep;
    VK_RIGHT:
      Target := Int64(CurrentValue) + HorizontalStep;
    VK_DOWN:
      Target := Int64(CurrentValue) - FStep;
    VK_UP:
      Target := Int64(CurrentValue) + FStep;
    VK_HOME:
      Target := FMin;
    VK_END:
      Target := FMax;
    else
      Exit;
  end;
  Key := 0;
  MoveThumb(Target);
end;

procedure TModernSlider.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  CaptionArea, DecreaseArea, IncreaseArea: TRect;
  AxisStart, AxisEnd, Center, Radius, Position, CrossPosition,
    StartPosition, EndPosition, StartDistance, EndDistance, ThumbPosition: Integer;
  OnThumb: Boolean;
  CurrentValue: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button <> mbLeft) or not CanAdjust or (csDesigning in ComponentState) then
    Exit;
  if CanFocus then
    SetFocus;
  if not IsEnabled then
    Exit;
  SliderGeometry(CaptionArea, DecreaseArea, IncreaseArea, AxisStart, AxisEnd, Center, Radius);
  if PtInRect(DecreaseArea, Point(X, Y)) or PtInRect(IncreaseArea, Point(X, Y)) then
  begin
    CurrentValue := IfThen(FEndActive, FEndValue, FValue);
    if PtInRect(DecreaseArea, Point(X, Y)) then
      MoveThumb(Int64(CurrentValue) - FStep)
    else
      MoveThumb(Int64(CurrentValue) + FStep);
    Exit;
  end;
  Position := X;
  CrossPosition := Y;
  if FOrientation = msloVertical then
  begin
    Position := Y;
    CrossPosition := X;
  end;
  StartPosition := ValueToAxis(FValue, AxisStart, AxisEnd);
  EndPosition := ValueToAxis(FEndValue, AxisStart, AxisEnd);
  StartDistance := Abs(Position - StartPosition);
  EndDistance := Abs(Position - EndPosition);
  if FRangeMode and (StartPosition = EndPosition) and (Position <> StartPosition) then
    FEndActive := (Position > StartPosition) xor Reversed
  else if FRangeMode and (StartDistance <> EndDistance) then
    FEndActive := EndDistance < StartDistance;
  ThumbPosition := StartPosition;
  if FEndActive then
    ThumbPosition := EndPosition;
  OnThumb := (Abs(Position - ThumbPosition) <= Radius) and (Abs(CrossPosition - Center) <= Radius);
  FDragOffset := 0;
  if OnThumb then
    FDragOffset := Position - ThumbPosition;
  FChooseDirection := FRangeMode and (StartPosition = EndPosition) and OnThumb;
  if HandleAllocated then
    MouseCapture := True;
  FDragging := True;
  Invalidate;
  if not FChooseDirection and (FDragOffset = 0) and (Position <> ThumbPosition) then
    MoveThumb(AxisToValue(Position, AxisStart, AxisEnd));
end;

procedure TModernSlider.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  CaptionArea, DecreaseArea, IncreaseArea: TRect;
  AxisStart, AxisEnd, Center, Radius, Target, ThumbPosition, Position: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  if not FDragging or not CanAdjust then
    Exit;
  SliderGeometry(CaptionArea, DecreaseArea, IncreaseArea, AxisStart, AxisEnd, Center, Radius);
  Position := X;
  if FOrientation = msloVertical then
    Position := Y;
  Dec(Position, FDragOffset);
  ThumbPosition := ValueToAxis(IfThen(FEndActive, FEndValue, FValue), AxisStart, AxisEnd);
  if Position = ThumbPosition then
    Exit;
  Target := AxisToValue(Position, AxisStart, AxisEnd);
  if FChooseDirection then
  begin
    FEndActive := (Position > ThumbPosition) xor Reversed;
    FChooseDirection := False;
    Invalidate;
  end;
  MoveThumb(Target);
end;

procedure TModernSlider.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    StopDrag;
  inherited MouseUp(Button, Shift, X, Y);
end;

end.
