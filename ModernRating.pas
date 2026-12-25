unit ModernRating;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, LCLType, LMessages, Forms, ModernThemeManager;

const
  ModernRatingMinCount = 3;
  ModernRatingMaxCount = 5;
  ModernRatingDefaultActiveColor = TColor($0095FF); // Warm amber RGB(255, 149, 0)

type
  TModernRatingSymbol = (mrsStar, mrsHeart, mrsCircle);

  TModernRating = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FSymbol: TModernRatingSymbol;
    FMax: Integer;
    FValue: Double;
    FHoverValue: Double;
    FPressInitialValue: Double;
    FAllowHalf: Boolean;
    FAllowClear: Boolean;
    FReadOnly: Boolean;
    FSymbolSize: Integer;
    FSymbolSpacing: Integer;
    FBorderWidth: Integer;
    FActiveColor: TColor;
    FInactiveColor: TColor;
    FHoverColor: TColor;
    FBorderColor: TColor;
    FDisabledColor: TColor;
    FFocusColor: TColor;
    FShowFocus: Boolean;
    FPressed: Boolean;
    FDragMoved: Boolean;
    FUpdateCount: Integer;
    FUpdatePending: Boolean;
    FOnChange: TNotifyEvent;
    function StoreValue: Boolean;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure SetSymbol(AValue: TModernRatingSymbol);
    procedure SetMax(AValue: Integer);
    procedure SetValue(AValue: Double);
    procedure SetAllowHalf(AValue: Boolean);
    procedure SetAllowClear(AValue: Boolean);
    procedure SetReadOnly(AValue: Boolean);
    procedure SetSymbolSize(AValue: Integer);
    procedure SetSymbolSpacing(AValue: Integer);
    procedure SetBorderWidth(AValue: Integer);
    procedure SetActiveColor(AValue: TColor);
    procedure SetInactiveColor(AValue: TColor);
    procedure SetHoverColor(AValue: TColor);
    procedure SetBorderColor(AValue: TColor);
    procedure SetDisabledColor(AValue: TColor);
    procedure SetFocusColor(AValue: TColor);
    procedure SetShowFocus(AValue: Boolean);
    procedure ReadLegacyShowFocusBorder(Reader: TReader);
    function NormalizeValue(AValue: Double): Double;
    function StepSize: Double;
    procedure MetricsChanged;
    procedure SetHoverValue(AValue: Double);
    procedure ApplyValue(AValue: Double; Notify: Boolean);
    function EffectiveSurfaceColor: TColor;
    function EffectiveActiveColor(APalette: TModernTheme): TColor;
    function EffectiveInactiveColor(AActive, ASurface: TColor): TColor;
    function EffectiveHoverColor(AActive: TColor): TColor;
    function EffectiveDisabledColor(APalette: TModernTheme): TColor;
    function EffectiveFocusColor(APalette: TModernTheme): TColor;
    function DragRatingAtX(X: Integer): Double;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
    procedure CMParentColorChanged(var Message: TLMessage); message CM_PARENTCOLORCHANGED;
  protected
    function AcceptValueChange: Boolean; virtual;
    class function GetControlClassDefaultSize: TSize; override;
    function EffectiveCanvasScale: Double; virtual;
    function IsFocusedForPaint: Boolean; virtual;
    procedure DefineProperties(Filer: TFiler); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure SetColor(Value: TColor); override;
    procedure Loaded; override;
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure EnabledChanged; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure BeginUpdate;
    procedure EndUpdate;
    procedure DrawRating(ACanvas: TCanvas; const ABounds: TRect;
      AValue: Double; ASurface: TColor; APPI: Integer; ACanvasScale: Double;
      AEnabled: Boolean; AInteractive: Boolean = False);
    function RatingAt(X, Y: Integer): Double;
    function SymbolRect(Index: Integer): TRect;
    property HoverValue: Double read FHoverValue;
    property ShowFocusBorder: Boolean read FShowFocus write SetShowFocus;
  published
    property Align;
    property Anchors;
    property AutoSize default False;
    property BiDiMode;
    property BorderSpacing;
    property Color default clDefault;
    property Constraints;
    property Enabled;
    property Hint;
    property ParentBiDiMode;
    property ParentColor default True;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property Symbol: TModernRatingSymbol read FSymbol write SetSymbol default mrsStar;
    property Max: Integer read FMax write SetMax default ModernRatingMaxCount;
    property Value: Double read FValue write SetValue stored StoreValue;
    property AllowHalf: Boolean read FAllowHalf write SetAllowHalf default False;
    property AllowClear: Boolean read FAllowClear write SetAllowClear default True;
    property ReadOnly: Boolean read FReadOnly write SetReadOnly default False;
    property SymbolSize: Integer read FSymbolSize write SetSymbolSize default 24;
    property SymbolSpacing: Integer read FSymbolSpacing write SetSymbolSpacing default 4;
    property ActiveColor: TColor read FActiveColor write SetActiveColor default ModernRatingDefaultActiveColor;
    property InactiveColor: TColor read FInactiveColor write SetInactiveColor default clDefault;
    property HoverColor: TColor read FHoverColor write SetHoverColor default clDefault;
    property BorderColor: TColor read FBorderColor write SetBorderColor default clNone;
    property BorderWidth: Integer read FBorderWidth write SetBorderWidth default 1;
    property DisabledColor: TColor read FDisabledColor write SetDisabledColor default clDefault;
    property ShowFocus: Boolean read FShowFocus write SetShowFocus default True;
    property FocusColor: TColor read FFocusColor write SetFocusColor default clDefault;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnClick;
    property OnDblClick;
    property OnContextPopup;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnUTF8KeyPress;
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
  end;

implementation

uses
  Math, SysUtils, FPImage, GraphType, IntfGraphics, ModernButton;

const
  MinSymbolSize = 8;
  MaxSymbolSize = 128;
  MaxSymbolSpacing = 64;
  MinBorderWidth = 1;
  MaxBorderWidth = 8;
  DefaultFocusPad = 4;
  CircleRadiusNorm = 0.88;
  StarOuterRadiusNorm = 0.96;
  StarInnerRatio = 0.42;
  HeartCubicSteps = 10;

type
  TPointD = record
    X, Y: Double;
  end;

  TPointDArray = array of TPointD;

  TRatingSymbolFill = (rsfEmpty, rsfHalf, rsfFull);

  TRatingLayout = record
    SymbolSize: Integer;
    SymbolSpacing: Integer;
    FocusPad: Integer;
    StripRect: TRect;
    FocusRect: TRect;
    SymbolRects: array of TRect;
  end;

var
  StarVertices: TPointDArray;
  HeartVertices: TPointDArray;

function EvalCubic(P0, P1, P2, P3, T: Double): Double; inline;
var
  U: Double;
begin
  U := 1.0 - T;
  Result := U * U * U * P0 + 3.0 * U * U * T * P1 + 3.0 * U * T * T * P2 + T * T * T * P3;
end;

procedure InitShapeVertices;
var
  I, K, Count: Integer;
  Angle, R, CenterYOffset, T, RawX, RawY, Scale, MidY: Double;
  RightHalf: array of TPointD;

  procedure AddRightPoint(AX, AY: Double);
  begin
    SetLength(RightHalf, Length(RightHalf) + 1);
    RightHalf[High(RightHalf)].X := (AX - 12.0) * Scale;
    RightHalf[High(RightHalf)].Y := (AY - MidY) * Scale;
  end;

begin
  // Five-pointed symmetric star pointing upward, visually centered vertically.
  SetLength(StarVertices, 10);
  CenterYOffset := (1.0 - Cos(Pi / 5.0)) * StarOuterRadiusNorm * 0.5;
  for I := 0 to 9 do
  begin
    Angle := -Pi * 0.5 + I * (Pi / 5.0);
    if (I and 1) = 0 then
      R := StarOuterRadiusNorm
    else
      R := StarOuterRadiusNorm * StarInnerRatio;
    StarVertices[I].X := R * Cos(Angle);
    StarVertices[I].Y := R * Sin(Angle) + CenterYOffset;
  end;

  // Symmetric Material-style heart built from its right-half cubic Bezier curves
  // in [2..22] x [3..21.35] and mirrored across X = 12 for exact half-point symmetry.
  Scale := 0.94 / 10.0;
  MidY := (3.0 + 21.35) * 0.5;
  SetLength(RightHalf, 0);

  // Top cleft point.
  AddRightPoint(12.0, 5.09);

  // Cubic 1: cleft (12, 5.09) -> lobe peak (16.5, 3.0).
  for K := 1 to HeartCubicSteps do
  begin
    T := K / HeartCubicSteps;
    RawX := EvalCubic(12.0, 13.09, 14.76, 16.5, T);
    RawY := EvalCubic(5.09, 3.81, 3.0, 3.0, T);
    AddRightPoint(RawX, RawY);
  end;

  // Cubic 2: lobe peak (16.5, 3.0) -> outer right curve (22.0, 8.5).
  for K := 1 to HeartCubicSteps do
  begin
    T := K / HeartCubicSteps;
    RawX := EvalCubic(16.5, 19.58, 22.0, 22.0, T);
    RawY := EvalCubic(3.0, 3.0, 5.42, 8.5, T);
    AddRightPoint(RawX, RawY);
  end;

  // Cubic 3: outer right (22.0, 8.5) -> lower taper (13.45, 20.04).
  for K := 1 to HeartCubicSteps do
  begin
    T := K / HeartCubicSteps;
    RawX := EvalCubic(22.0, 22.0, 18.6, 13.45, T);
    RawY := EvalCubic(8.5, 12.28, 15.36, 20.04, T);
    AddRightPoint(RawX, RawY);
  end;

  // Bottom tip.
  AddRightPoint(12.0, 21.35);

  // Assemble full closed polygon: right half top-to-bottom, then mirrored left half bottom-to-top.
  Count := Length(RightHalf);
  SetLength(HeartVertices, 2 * Count - 2);
  for I := 0 to Count - 1 do
    HeartVertices[I] := RightHalf[I];
  for I := 1 to Count - 2 do
  begin
    HeartVertices[Count - 1 + I].X := -RightHalf[Count - 1 - I].X;
    HeartVertices[Count - 1 + I].Y := RightHalf[Count - 1 - I].Y;
  end;
end;

function PolygonSignedDistance(PX, PY: Double; const Verts: TPointDArray): Double;
var
  I, J, N: Integer;
  AX, AY, BX, BY, EX, EY, WX, WY, DotWE, DotEE, T, DX, DY, DistSq, MinDistSq: Double;
  Inside: Boolean;
begin
  N := Length(Verts);
  MinDistSq := 1e30;
  Inside := False;
  J := N - 1;
  for I := 0 to N - 1 do
  begin
    AX := Verts[J].X;
    AY := Verts[J].Y;
    BX := Verts[I].X;
    BY := Verts[I].Y;

    EX := BX - AX;
    EY := BY - AY;
    WX := PX - AX;
    WY := PY - AY;
    DotEE := EX * EX + EY * EY;
    if DotEE > 1e-12 then
    begin
      DotWE := WX * EX + WY * EY;
      T := DotWE / DotEE;
      if T < 0.0 then
        T := 0.0
      else if T > 1.0 then
        T := 1.0;
    end
    else
      T := 0.0;

    DX := WX - EX * T;
    DY := WY - EY * T;
    DistSq := DX * DX + DY * DY;
    if DistSq < MinDistSq then
      MinDistSq := DistSq;

    if ((AY > PY) <> (BY > PY)) and
      (PX < (BX - AX) * (PY - AY) / (BY - AY) + AX) then
      Inside := not Inside;

    J := I;
  end;

  Result := Sqrt(MinDistSq);
  if Inside then
    Result := -Result;
end;

function ShapeSignedDistance(Symbol: TModernRatingSymbol; U, V: Double): Double; inline;
begin
  case Symbol of
    mrsCircle:
      Result := Sqrt(U * U + V * V) - CircleRadiusNorm;
    mrsHeart:
      Result := PolygonSignedDistance(U, V, HeartVertices);
  else
    Result := PolygonSignedDistance(U, V, StarVertices);
  end;
end;

function CreateSymbolImage(AWidth, AHeight: Integer): TLazIntfImage;
var
  Description: TRawImageDescription;
begin
  {$IFDEF LCLCocoa}
  Description.Init_BPP32_R8G8B8A8_BIO_TTB(AWidth, AHeight);
  {$ELSE}
  Description.Init_BPP32_B8G8R8A8_BIO_TTB(AWidth, AHeight);
  {$ENDIF}
  Result := TLazIntfImage.Create(0, 0);
  try
    Result.DataDescription := Description;
  except
    Result.Free;
    raise;
  end;
end;

function BlendColor(BaseColor, OverlayColor: TColor; OverlayPercent: Integer): TColor;
var
  R1, G1, B1, R2, G2, B2: Byte;
  P, InvP: Integer;
begin
  P := EnsureRange(OverlayPercent, 0, 100);
  InvP := 100 - P;
  RedGreenBlue(ColorToRGB(BaseColor), R1, G1, B1);
  RedGreenBlue(ColorToRGB(OverlayColor), R2, G2, B2);
  Result := RGBToColor(
    (R1 * InvP + R2 * P + 50) div 100,
    (G1 * InvP + G2 * P + 50) div 100,
    (B1 * InvP + B2 * P + 50) div 100);
end;

function BlendFPColor(const A, B: TFPColor; Factor: Double): TFPColor; inline;
var
  Inv: Double;
begin
  Inv := 1.0 - Factor;
  Result.Red := Round(A.Red * Inv + B.Red * Factor);
  Result.Green := Round(A.Green * Inv + B.Green * Factor);
  Result.Blue := Round(A.Blue * Inv + B.Blue * Factor);
  Result.Alpha := High(Word);
end;

function RenderSymbolBitmap(ASymbol: TModernRatingSymbol; DevSize: Integer;
  FillMode: TRatingSymbolFill; RTL: Boolean;
  const ActiveFP, InactiveFP, BorderFP: TFPColor;
  BorderPx: Double): TBitmap;
var
  Image: TLazIntfImage;
  X, Y: Integer;
  HalfDev, InvHalfDev, U, V, DPx, ShapeCov, InnerCov, BorderCov, ActiveFrac: Double;
  FillFP, Pixel: TFPColor;
begin
  Result := TBitmap.Create;
  Image := CreateSymbolImage(DevSize, DevSize);
  try
    HalfDev := DevSize * 0.5;
    InvHalfDev := 1.0 / HalfDev;
    for Y := 0 to DevSize - 1 do
    begin
      V := ((Y + 0.5) - HalfDev) * InvHalfDev;
      for X := 0 to DevSize - 1 do
      begin
        U := ((X + 0.5) - HalfDev) * InvHalfDev;
        DPx := ShapeSignedDistance(ASymbol, U, V) * HalfDev;
        ShapeCov := EnsureRange(0.5 - DPx, 0.0, 1.0);
        if ShapeCov <= 0.0 then
          Pixel := colTransparent
        else
        begin
          case FillMode of
            rsfEmpty:
              FillFP := InactiveFP;
            rsfFull:
              FillFP := ActiveFP;
          else
            begin
              ActiveFrac := EnsureRange(HalfDev - X, 0.0, 1.0);
              if RTL then
                ActiveFrac := 1.0 - ActiveFrac;
              FillFP := BlendFPColor(InactiveFP, ActiveFP, ActiveFrac);
            end;
          end;

          if BorderPx > 0.0 then
          begin
            InnerCov := EnsureRange(0.5 - (DPx + BorderPx), 0.0, 1.0);
            BorderCov := ShapeCov - InnerCov;
            Pixel.Red := EnsureRange(Round(
              (FillFP.Red * InnerCov + BorderFP.Red * BorderCov) / ShapeCov), 0, High(Word));
            Pixel.Green := EnsureRange(Round(
              (FillFP.Green * InnerCov + BorderFP.Green * BorderCov) / ShapeCov), 0, High(Word));
            Pixel.Blue := EnsureRange(Round(
              (FillFP.Blue * InnerCov + BorderFP.Blue * BorderCov) / ShapeCov), 0, High(Word));
            Pixel.Alpha := EnsureRange(Round(High(Word) * ShapeCov), 0, High(Word));
          end
          else
          begin
            Pixel := FillFP;
            Pixel.Alpha := EnsureRange(Round(High(Word) * ShapeCov), 0, High(Word));
          end;
        end;
        Image.Colors[X, Y] := Pixel;
      end;
    end;
    Result.LoadFromIntfImage(Image);
  finally
    Image.Free;
  end;
end;

procedure ComputeRatingLayout(Control: TModernRating; AWidth, AHeight: Integer;
  out Layout: TRatingLayout; APPI: Integer = 0);
var
  SymSize, SymGap, FocusPad, AvailW, AvailH, TotalW, StartX, StartY, I, LeftPos, IdealW: Integer;
  ScaleRatio: Double;
  RTL: Boolean;

  function ScaleMetric(AValue: Integer): Integer;
  begin
    if APPI > 0 then
      Result := (AValue * APPI + 48) div 96
    else
      Result := Control.Scale96ToForm(AValue);
  end;

begin
  Layout.SymbolSize := 0;
  Layout.SymbolSpacing := 0;
  Layout.FocusPad := 0;
  Layout.StripRect := Rect(0, 0, 0, 0);
  Layout.FocusRect := Rect(0, 0, 0, 0);
  SetLength(Layout.SymbolRects, Control.Max);
  for I := 0 to Control.Max - 1 do
    Layout.SymbolRects[I] := Rect(0, 0, 0, 0);

  if (AWidth <= 0) or (AHeight <= 0) then
    Exit;

  FocusPad := Math.Max(1, ScaleMetric(DefaultFocusPad));
  if (AWidth <= 2 * FocusPad) or (AHeight <= 2 * FocusPad) then
    FocusPad := 0;

  AvailW := Math.Max(1, AWidth - 2 * FocusPad);
  AvailH := Math.Max(1, AHeight - 2 * FocusPad);

  SymSize := Math.Max(1, ScaleMetric(Control.SymbolSize));
  SymGap := Math.Max(0, ScaleMetric(Control.SymbolSpacing));

  IdealW := Control.Max * SymSize + (Control.Max - 1) * SymGap;
  if IdealW > AvailW then
  begin
    ScaleRatio := AvailW / IdealW;
    SymSize := Math.Max(1, Floor(SymSize * ScaleRatio));
    SymGap := Math.Max(0, Floor(SymGap * ScaleRatio));
    while (Control.Max * SymSize + (Control.Max - 1) * SymGap > AvailW) and (SymGap > 0) do
      Dec(SymGap);
    if Control.Max * SymSize + (Control.Max - 1) * SymGap > AvailW then
      SymSize := Math.Max(1, (AvailW - (Control.Max - 1) * SymGap) div Control.Max);
  end;

  if SymSize > AvailH then
    SymSize := Math.Max(1, AvailH);

  TotalW := Control.Max * SymSize + (Control.Max - 1) * SymGap;
  StartX := (AWidth - TotalW) div 2;
  StartY := (AHeight - SymSize) div 2;
  RTL := Control.UseRightToLeftAlignment;

  for I := 0 to Control.Max - 1 do
  begin
    if RTL then
      LeftPos := StartX + (Control.Max - 1 - I) * (SymSize + SymGap)
    else
      LeftPos := StartX + I * (SymSize + SymGap);
    Layout.SymbolRects[I] := Bounds(LeftPos, StartY, SymSize, SymSize);
  end;

  Layout.SymbolSize := SymSize;
  Layout.SymbolSpacing := SymGap;
  Layout.FocusPad := FocusPad;
  Layout.StripRect := Bounds(StartX, StartY, TotalW, SymSize);
  Layout.FocusRect := Rect(
    Math.Max(0, StartX - FocusPad),
    Math.Max(0, StartY - FocusPad),
    Math.Min(AWidth, StartX + TotalW + FocusPad),
    Math.Min(AHeight, StartY + SymSize + FocusPad));
end;

{ TModernRating }

class function TModernRating.GetControlClassDefaultSize: TSize;
begin
  Result := Size(
    2 * DefaultFocusPad + ModernRatingMaxCount * 24 + (ModernRatingMaxCount - 1) * 4,
    2 * DefaultFocusPad + 24);
end;

function TModernRating.EffectiveCanvasScale: Double;
begin
  Result := Math.Max(1.0, GetCanvasScaleFactor);
end;

function TModernRating.IsFocusedForPaint: Boolean;
begin
  Result := Focused;
end;

function TModernRating.AcceptValueChange: Boolean;
begin
  Result := True;
end;

procedure TModernRating.ReadLegacyShowFocusBorder(Reader: TReader);
begin
  SetShowFocus(Reader.ReadBoolean);
end;

procedure TModernRating.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  Filer.DefineProperty('ShowFocusBorder', @ReadLegacyShowFocusBorder, nil, False);
end;

constructor TModernRating.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSymbol := mrsStar;
  FMax := ModernRatingMaxCount;
  FValue := 0.0;
  FHoverValue := -1.0;
  FPressInitialValue := 0.0;
  FAllowHalf := False;
  FAllowClear := True;
  FReadOnly := False;
  FSymbolSize := 24;
  FSymbolSpacing := 4;
  FBorderWidth := 1;
  FActiveColor := ModernRatingDefaultActiveColor;
  FInactiveColor := clDefault;
  FHoverColor := clDefault;
  FBorderColor := clNone;
  FDisabledColor := clDefault;
  FFocusColor := clDefault;
  FShowFocus := True;
  ControlStyle := ControlStyle - [csOpaque];
  Color := clDefault;
  ParentColor := True;
  ParentBackground := True;
  TabStop := True;
  AccessibleRole := larTrackBar;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

procedure TModernRating.BeginUpdate;
begin
  Inc(FUpdateCount);
end;

procedure TModernRating.EndUpdate;
begin
  if FUpdateCount = 0 then
    Exit;
  Dec(FUpdateCount);
  if (FUpdateCount = 0) and FUpdatePending then
  begin
    FUpdatePending := False;
    MetricsChanged;
  end;
end;

function TModernRating.StoreValue: Boolean;
begin
  Result := not SameValue(FValue, 0.0, 1e-6);
end;

function TModernRating.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernRating.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

function TModernRating.StepSize: Double;
begin
  if FAllowHalf then
    Result := 0.5
  else
    Result := 1.0;
end;

function TModernRating.NormalizeValue(AValue: Double): Double;
begin
  if IsNan(AValue) or IsInfinite(AValue) then
    Exit(0.0);
  if AValue <= 0.0 then
    Exit(0.0);
  if AValue >= FMax then
    Exit(FMax);
  if FAllowHalf then
    Result := Trunc(AValue * 2.0 + 0.5) * 0.5
  else
    Result := Trunc(AValue + 0.5);
  if Result > FMax then
    Result := FMax;
end;

procedure TModernRating.MetricsChanged;
begin
  if FUpdateCount > 0 then
  begin
    FUpdatePending := True;
    Exit;
  end;
  FUpdatePending := False;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernRating.SetHoverValue(AValue: Double);
begin
  if SameValue(FHoverValue, AValue, 1e-6) then
    Exit;
  FHoverValue := AValue;
  Invalidate;
end;

procedure TModernRating.ApplyValue(AValue: Double; Notify: Boolean);
var
  Normalized: Double;
begin
  if csLoading in ComponentState then
  begin
    if IsNan(AValue) or IsInfinite(AValue) then
      FValue := 0.0
    else
      FValue := AValue;
    Exit;
  end;

  Normalized := NormalizeValue(AValue);
  if SameValue(FValue, Normalized, 1e-6) then
    Exit;
  FValue := Normalized;
  Invalidate;
  if not AcceptValueChange then Exit;
  if Notify and ([csLoading, csDesigning, csDestroying] * ComponentState = []) and
    Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernRating.SetSymbol(AValue: TModernRatingSymbol);
begin
  if FSymbol = AValue then
    Exit;
  FSymbol := AValue;
  Invalidate;
end;

procedure TModernRating.SetMax(AValue: Integer);
begin
  AValue := EnsureRange(AValue, ModernRatingMinCount, ModernRatingMaxCount);
  if FMax = AValue then
    Exit;
  FMax := AValue;
  if not (csLoading in ComponentState) then
  begin
    FHoverValue := -1.0;
    ApplyValue(FValue, True);
  end;
  MetricsChanged;
end;

procedure TModernRating.SetValue(AValue: Double);
begin
  ApplyValue(AValue, True);
end;

procedure TModernRating.SetAllowHalf(AValue: Boolean);
begin
  if FAllowHalf = AValue then
    Exit;
  FAllowHalf := AValue;
  if not (csLoading in ComponentState) then
  begin
    FHoverValue := -1.0;
    ApplyValue(FValue, True);
  end;
  Invalidate;
end;

procedure TModernRating.SetAllowClear(AValue: Boolean);
begin
  if FAllowClear = AValue then
    Exit;
  FAllowClear := AValue;
end;

procedure TModernRating.SetReadOnly(AValue: Boolean);
begin
  if FReadOnly = AValue then
    Exit;
  FReadOnly := AValue;
  if FReadOnly then
  begin
    FPressed := False;
    FDragMoved := False;
    SetHoverValue(-1.0);
  end;
  Invalidate;
end;

procedure TModernRating.SetSymbolSize(AValue: Integer);
begin
  AValue := EnsureRange(AValue, MinSymbolSize, MaxSymbolSize);
  if FSymbolSize = AValue then
    Exit;
  FSymbolSize := AValue;
  MetricsChanged;
end;

procedure TModernRating.SetSymbolSpacing(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, MaxSymbolSpacing);
  if FSymbolSpacing = AValue then
    Exit;
  FSymbolSpacing := AValue;
  MetricsChanged;
end;

procedure TModernRating.SetBorderWidth(AValue: Integer);
begin
  AValue := EnsureRange(AValue, MinBorderWidth, MaxBorderWidth);
  if FBorderWidth = AValue then
    Exit;
  FBorderWidth := AValue;
  Invalidate;
end;

procedure TModernRating.SetActiveColor(AValue: TColor);
begin
  if FActiveColor = AValue then
    Exit;
  FActiveColor := AValue;
  Invalidate;
end;

procedure TModernRating.SetInactiveColor(AValue: TColor);
begin
  if FInactiveColor = AValue then
    Exit;
  FInactiveColor := AValue;
  Invalidate;
end;

procedure TModernRating.SetHoverColor(AValue: TColor);
begin
  if FHoverColor = AValue then
    Exit;
  FHoverColor := AValue;
  Invalidate;
end;

procedure TModernRating.SetBorderColor(AValue: TColor);
begin
  if FBorderColor = AValue then
    Exit;
  FBorderColor := AValue;
  Invalidate;
end;

procedure TModernRating.SetDisabledColor(AValue: TColor);
begin
  if FDisabledColor = AValue then
    Exit;
  FDisabledColor := AValue;
  Invalidate;
end;

procedure TModernRating.SetFocusColor(AValue: TColor);
begin
  if FFocusColor = AValue then
    Exit;
  FFocusColor := AValue;
  Invalidate;
end;

procedure TModernRating.SetShowFocus(AValue: Boolean);
begin
  if FShowFocus = AValue then
    Exit;
  FShowFocus := AValue;
  Invalidate;
end;

function TModernRating.EffectiveSurfaceColor: TColor;
begin
  if not ParentColor and (Color <> clDefault) then
    Result := ColorToRGB(Color)
  else
    Result := ColorToRGB(ModernParentSurfaceColor(Self));
end;

function TModernRating.EffectiveActiveColor(APalette: TModernTheme): TColor;
begin
  if FActiveColor <> clDefault then
    Result := FActiveColor
  else if APalette <> nil then
    Result := APalette.EffectiveAccentColor
  else
    Result := ModernRatingDefaultActiveColor;
end;

function TModernRating.EffectiveInactiveColor(AActive, ASurface: TColor): TColor;
var
  BlendPct: Integer;
begin
  if FInactiveColor <> clDefault then
    Result := FInactiveColor
  else
  begin
    if ModernContrastColor(ASurface) = clWhite then
      BlendPct := 28
    else
      BlendPct := 20;
    Result := BlendColor(ASurface, AActive, BlendPct);
  end;
end;

function TModernRating.EffectiveHoverColor(AActive: TColor): TColor;
begin
  if FHoverColor <> clDefault then
    Result := FHoverColor
  else
    Result := AActive;
end;

function TModernRating.EffectiveDisabledColor(APalette: TModernTheme): TColor;
begin
  if FDisabledColor <> clDefault then
    Result := FDisabledColor
  else if APalette <> nil then
    Result := APalette.MutedTextColor
  else
    Result := clGrayText;
end;

function TModernRating.EffectiveFocusColor(APalette: TModernTheme): TColor;
begin
  if FFocusColor <> clDefault then
    Result := FFocusColor
  else if APalette <> nil then
    Result := APalette.FocusColor
  else
    Result := clHighlight;
end;

procedure TModernRating.Loaded;
begin
  inherited Loaded;
  FMax := EnsureRange(FMax, ModernRatingMinCount, ModernRatingMaxCount);
  FValue := NormalizeValue(FValue);
  MetricsChanged;
end;

procedure TModernRating.CalculatePreferredSize(var PreferredWidth,
  PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  FocusPad, SymSize, SymGap: Integer;
begin
  FocusPad := Math.Max(1, Scale96ToForm(DefaultFocusPad));
  SymSize := Math.Max(1, Scale96ToForm(FSymbolSize));
  SymGap := Math.Max(0, Scale96ToForm(FSymbolSpacing));
  PreferredWidth := 2 * FocusPad + FMax * SymSize + (FMax - 1) * SymGap;
  PreferredHeight := 2 * FocusPad + SymSize;
end;

function TModernRating.SymbolRect(Index: Integer): TRect;
var
  Layout: TRatingLayout;
begin
  Result := Rect(0, 0, 0, 0);
  if (Index < 0) or (Index >= FMax) then
    Exit;
  ComputeRatingLayout(Self, ClientWidth, ClientHeight, Layout);
  if Index <= High(Layout.SymbolRects) then
    Result := Layout.SymbolRects[Index];
end;

function TModernRating.RatingAt(X, Y: Integer): Double;
var
  Layout: TRatingLayout;
  I: Integer;
  R: TRect;
  MidX: Double;
  RTL: Boolean;
begin
  Result := -1.0;
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  ComputeRatingLayout(Self, ClientWidth, ClientHeight, Layout);
  RTL := UseRightToLeftAlignment;
  for I := 0 to High(Layout.SymbolRects) do
  begin
    R := Layout.SymbolRects[I];
    if PtInRect(R, Point(X, Y)) then
    begin
      if not FAllowHalf then
        Exit(I + 1.0);
      MidX := (R.Left + R.Right) * 0.5;
      if not RTL then
      begin
        if (X + 0.5) < MidX then
          Exit(I + 0.5)
        else
          Exit(I + 1.0);
      end
      else
      begin
        if (X + 0.5) >= MidX then
          Exit(I + 0.5)
        else
          Exit(I + 1.0);
      end;
    end;
  end;
end;

function TModernRating.DragRatingAtX(X: Integer): Double;
var
  Layout: TRatingLayout;
  I: Integer;
  R: TRect;
  MidX: Double;
  RTL: Boolean;
begin
  Result := -1.0;
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  ComputeRatingLayout(Self, ClientWidth, ClientHeight, Layout);
  if Layout.SymbolSize <= 0 then
    Exit;
  RTL := UseRightToLeftAlignment;

  if not RTL then
  begin
    if X < Layout.StripRect.Left then
    begin
      if FAllowClear then
        Exit(0.0)
      else
        Exit(StepSize);
    end;
    if X >= Layout.StripRect.Right then
      Exit(FMax);
  end
  else
  begin
    if X >= Layout.StripRect.Right then
    begin
      if FAllowClear then
        Exit(0.0)
      else
        Exit(StepSize);
    end;
    if X < Layout.StripRect.Left then
      Exit(FMax);
  end;

  for I := 0 to High(Layout.SymbolRects) do
  begin
    R := Layout.SymbolRects[I];
    if (X >= R.Left) and (X < R.Right) then
    begin
      if not FAllowHalf then
        Exit(I + 1.0);
      MidX := (R.Left + R.Right) * 0.5;
      if not RTL then
      begin
        if (X + 0.5) < MidX then
          Exit(I + 0.5)
        else
          Exit(I + 1.0);
      end
      else
      begin
        if (X + 0.5) >= MidX then
          Exit(I + 0.5)
        else
          Exit(I + 1.0);
      end;
    end;

    // Between symbol I and I+1: map smoothly to symbol I + 1.
    if not RTL then
    begin
      if (I < High(Layout.SymbolRects)) and (X >= R.Right) and (X < Layout.SymbolRects[I + 1].Left) then
        Exit(I + 1.0);
    end
    else
    begin
      if (I < High(Layout.SymbolRects)) and (X < R.Left) and (X >= Layout.SymbolRects[I + 1].Right) then
        Exit(I + 1.0);
    end;
  end;
end;

procedure TModernRating.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Hit: Double;
begin
  inherited MouseMove(Shift, X, Y);
  if not IsEnabled or FReadOnly or (csDesigning in ComponentState) then
  begin
    FPressed := False;
    FDragMoved := False;
    SetHoverValue(-1.0);
    Exit;
  end;

  if FPressed and not (ssLeft in Shift) then
  begin
    FPressed := False;
    FDragMoved := False;
  end;

  if FPressed then
  begin
    Hit := DragRatingAtX(X);
    if (Hit >= 0.0) and not SameValue(Hit, FHoverValue, 1e-6) then
    begin
      FDragMoved := True;
      SetHoverValue(Hit);
    end;
  end
  else
    SetHoverValue(RatingAt(X, Y));
end;

procedure TModernRating.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  Hit: Double;
begin
  if (Button = mbLeft) and IsEnabled and not (csDesigning in ComponentState) and CanFocus then
    SetFocus;
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) and IsEnabled and not FReadOnly and not (csDesigning in ComponentState) then
  begin
    Hit := RatingAt(X, Y);
    if Hit > 0.0 then
    begin
      FPressed := True;
      FDragMoved := False;
      FPressInitialValue := FValue;
      SetHoverValue(Hit);
    end;
  end;
end;

procedure TModernRating.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  Target: Double;
begin
  inherited MouseUp(Button, Shift, X, Y);
  if (Button = mbLeft) and FPressed then
  begin
    FPressed := False;
    if IsEnabled and not FReadOnly and not (csDesigning in ComponentState) then
    begin
      if FDragMoved then
        Target := DragRatingAtX(X)
      else
        Target := RatingAt(X, Y);
      if Target >= 0.0 then
      begin
        if FAllowClear and not FDragMoved and (Target > 0.0) and
          SameValue(Target, FPressInitialValue, 1e-6) then
          ApplyValue(0.0, True)
        else
          ApplyValue(Target, True);
      end;
    end;
    // Clear hover preview after commit so the committed value (including clear-to-0)
    // is rendered immediately and preserved when the cursor leaves the control.
    SetHoverValue(-1.0);
    FDragMoved := False;
  end;
end;

procedure TModernRating.MouseLeave;
begin
  inherited MouseLeave;
  if not FPressed then
    SetHoverValue(-1.0);
end;

procedure TModernRating.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS or DLGC_WANTCHARS;
end;

procedure TModernRating.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := ParentColor or (Color = clNone);
end;

procedure TModernRating.CMParentColorChanged(var Message: TLMessage);
begin
  inherited;
  ParentBackground := ParentColor or (Color = clNone);
  Invalidate;
end;

procedure TModernRating.KeyDown(var Key: Word; Shift: TShiftState);
var
  Step, MinVal: Double;
  RTL: Boolean;
  Digit: Integer;
begin
  inherited KeyDown(Key, Shift);
  if not IsEnabled or FReadOnly or (Shift <> []) then
    Exit;

  Step := StepSize;
  if FAllowClear then
    MinVal := 0.0
  else
    MinVal := Step;
  RTL := UseRightToLeftAlignment;

  case Key of
    VK_RIGHT:
      begin
        if RTL then
        begin
          if FValue > 0.0 then
            ApplyValue(Math.Max(MinVal, FValue - Step), True);
        end
        else
          ApplyValue(Math.Min(FMax, FValue + Step), True);
        Key := 0;
      end;
    VK_LEFT:
      begin
        if RTL then
          ApplyValue(Math.Min(FMax, FValue + Step), True)
        else
        begin
          if FValue > 0.0 then
            ApplyValue(Math.Max(MinVal, FValue - Step), True);
        end;
        Key := 0;
      end;
    VK_UP:
      begin
        ApplyValue(Math.Min(FMax, FValue + Step), True);
        Key := 0;
      end;
    VK_DOWN:
      begin
        if FValue > 0.0 then
          ApplyValue(Math.Max(MinVal, FValue - Step), True);
        Key := 0;
      end;
    VK_HOME:
      begin
        ApplyValue(MinVal, True);
        Key := 0;
      end;
    VK_END:
      begin
        ApplyValue(FMax, True);
        Key := 0;
      end;
    VK_BACK, VK_DELETE, VK_0, VK_NUMPAD0:
      begin
        if FAllowClear then
          ApplyValue(0.0, True);
        Key := 0;
      end;
    VK_1..VK_5:
      begin
        Digit := Key - VK_0;
        if Digit <= FMax then
          ApplyValue(Digit, True);
        Key := 0;
      end;
    VK_NUMPAD1..VK_NUMPAD5:
      begin
        Digit := Key - VK_NUMPAD0;
        if Digit <= FMax then
          ApplyValue(Digit, True);
        Key := 0;
      end;
  end;
end;

procedure TModernRating.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernRating.DoExit;
begin
  FPressed := False;
  FDragMoved := False;
  SetHoverValue(-1.0);
  Invalidate;
  inherited DoExit;
end;

procedure TModernRating.EnabledChanged;
begin
  inherited EnabledChanged;
  if not Enabled then
  begin
    FPressed := False;
    FDragMoved := False;
    FHoverValue := -1.0;
  end;
  Invalidate;
end;

procedure TModernRating.DrawRating(ACanvas: TCanvas; const ABounds: TRect;
  AValue: Double; ASurface: TColor; APPI: Integer; ACanvasScale: Double;
  AEnabled, AInteractive: Boolean);
var
  Layout: TRatingLayout;
  Palette: TModernTheme;
  SurfaceInk, ActiveInk, InactiveInk, FillInk, BorderInk, FocusInk: TColor;
  ActiveFP, InactiveFP, BorderFP: TFPColor;
  DisplayVal, CanvasScale, BorderPx: Double;
  DevSize, I, FocusWidth, FocusRadius: Integer;
  RTL, IsHovering: Boolean;
  FillModes: array of TRatingSymbolFill;
  NeedMode: array[TRatingSymbolFill] of Boolean;
  Bitmaps: array[TRatingSymbolFill] of TBitmap;
  Mode: TRatingSymbolFill;
  R: TRect;
begin
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  SurfaceInk := ASurface;
  ComputeRatingLayout(Self, ABounds.Width, ABounds.Height, Layout, APPI);
  if Layout.SymbolSize <= 0 then
    Exit;

  CanvasScale := ACanvasScale;
  RTL := UseRightToLeftAlignment;
  IsHovering := AInteractive and AEnabled and not FReadOnly and (FHoverValue >= 0.0);

  if IsHovering then
    DisplayVal := FHoverValue
  else
    DisplayVal := NormalizeValue(AValue);

  if AEnabled then
  begin
    ActiveInk := EffectiveActiveColor(Palette);
    if IsHovering then
      FillInk := EffectiveHoverColor(ActiveInk)
    else
      FillInk := ActiveInk;
    InactiveInk := EffectiveInactiveColor(ActiveInk, SurfaceInk);
  end
  else
  begin
    FillInk := EffectiveDisabledColor(Palette);
    if FInactiveColor <> clDefault then
      InactiveInk := BlendColor(SurfaceInk, FillInk, 25)
    else
      InactiveInk := EffectiveInactiveColor(FillInk, SurfaceInk);
  end;

  BorderInk := FBorderColor;
  if (BorderInk <> clNone) and not AEnabled then
    BorderInk := FillInk;

  if BorderInk <> clNone then
    if APPI > 0 then
      BorderPx := Math.Max(1.0, ((FBorderWidth * APPI + 48) div 96) * CanvasScale)
    else
      BorderPx := Math.Max(1.0, Scale96ToForm(FBorderWidth) * CanvasScale)
  else
    BorderPx := 0.0;

  ActiveFP := TColorToFPColor(ColorToRGB(FillInk));
  InactiveFP := TColorToFPColor(ColorToRGB(InactiveInk));
  if BorderInk <> clNone then
    BorderFP := TColorToFPColor(ColorToRGB(BorderInk))
  else
    BorderFP := colTransparent;

  FillModes := nil;
  SetLength(FillModes, FMax);
  for Mode := Low(TRatingSymbolFill) to High(TRatingSymbolFill) do
  begin
    NeedMode[Mode] := False;
    Bitmaps[Mode] := nil;
  end;
  for I := 0 to FMax - 1 do
  begin
    if DisplayVal >= (I + 1.0 - 1e-6) then
      Mode := rsfFull
    else if FAllowHalf and (DisplayVal >= (I + 0.5 - 1e-6)) then
      Mode := rsfHalf
    else
      Mode := rsfEmpty;
    FillModes[I] := Mode;
    NeedMode[Mode] := True;
  end;

  DevSize := Math.Max(Layout.SymbolSize, Round(Layout.SymbolSize * CanvasScale));
  try
    for Mode := Low(TRatingSymbolFill) to High(TRatingSymbolFill) do
      if NeedMode[Mode] then
        Bitmaps[Mode] := RenderSymbolBitmap(FSymbol, DevSize, Mode, RTL,
          ActiveFP, InactiveFP, BorderFP, BorderPx);

    for I := 0 to FMax - 1 do
    begin
      R := Layout.SymbolRects[I];
      OffsetRect(R, ABounds.Left, ABounds.Top);
      Mode := FillModes[I];
      if DevSize = Layout.SymbolSize then
        ACanvas.Draw(R.Left, R.Top, Bitmaps[Mode])
      else
        ACanvas.StretchDraw(R, Bitmaps[Mode]);
    end;
  finally
    for Mode := Low(TRatingSymbolFill) to High(TRatingSymbolFill) do
      Bitmaps[Mode].Free;
  end;

  if AInteractive and FShowFocus and IsFocusedForPaint and AEnabled then
  begin
    FocusInk := EffectiveFocusColor(Palette);
    if (FocusInk <> clNone) and not IsRectEmpty(Layout.FocusRect) then
    begin
      FocusWidth := Math.Max(1, Scale96ToForm(2));
      FocusRadius := Math.Min(Scale96ToForm(6),
        Math.Min(Layout.FocusRect.Right - Layout.FocusRect.Left,
          Layout.FocusRect.Bottom - Layout.FocusRect.Top) div 2);
      OffsetRect(Layout.FocusRect, ABounds.Left, ABounds.Top);
      DrawModernRoundedRect(ACanvas, Layout.FocusRect, FocusRadius, FocusWidth,
        clNone, FocusInk, clNone, CanvasScale);
    end;
  end;
end;

procedure TModernRating.Paint;
var
  SurfaceInk: TColor;
begin
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  SurfaceInk := EffectiveSurfaceColor;
  if ParentColor then
  begin
    if ModernHasCustomParentSurface(Self) then
      PaintModernSurface(Canvas, ClientRect, ModernParentSurfaceColor(Self))
    else if (Color <> clDefault) and (Color <> clBtnFace) and (Color <> clNone) then
      PaintModernSurface(Canvas, ClientRect, GetRGBColorResolvingParent);
  end
  else if Color <> clNone then
    PaintModernSurface(Canvas, ClientRect, SurfaceInk);

  DrawRating(Canvas, ClientRect, FValue, SurfaceInk, 0, EffectiveCanvasScale,
    IsEnabled, True);
end;

initialization
  InitShapeVertices;

end.
