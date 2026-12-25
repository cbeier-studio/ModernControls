unit ModernBadge;

{$mode objfpc}{$H+}
{$modeswitch nestedprocvars}

interface

uses
  Classes, Controls, Graphics, Types, ModernThemeManager;

type
  TModernBadgeTone = (mbtNeutral, mbtPrimary, mbtSecondary, mbtAccent,
    mbtInfo, mbtSuccess, mbtWarning, mbtError, mbtCustom);
  TModernBadgeVariant = (mbvSoft, mbvSolid, mbvOutline, mbvGhost);
  TModernBadgeSize = (mbsExtraSmall, mbsSmall, mbsMedium, mbsLarge, mbsExtraLarge);

  TModernBadgeGlyphKind = (mbgNone, mbgCircle, mbgSquare, mbgTriangleUp,
    mbgTriangleDown, mbgStar, mbgCheckmark, mbgChevronUp, mbgChevronDown,
    mbgError, mbgInfo, mbgWarning, mbgSuccess, mbgAlert, mbgCross, mbgPlus,
    mbgMinus, mbgArrowUp, mbgArrowDown, mbgArrowTrendUp, mbgArrowTrendDown);

  TModernBadge = class(TGraphicControl)
  private
    FThemeBinding: TModernControlTheme;
    FTone: TModernBadgeTone;
    FBadgeColor: TColor;
    FVariant: TModernBadgeVariant;
    FBadgeSize: TModernBadgeSize;
    FGlyphKind: TModernBadgeGlyphKind;
    procedure SetGlyphKind(Value: TModernBadgeGlyphKind);
    procedure ApplyBadgeFont(ACanvas: TCanvas);
    procedure DrawGlyph(ACanvas: TCanvas; const Area: TRect; Ink: TColor; CanvasScale: Double);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure SetBadgeColor(Value: TColor);
    procedure SetTone(Value: TModernBadgeTone);
    procedure SetVariant(Value: TModernBadgeVariant);
    procedure SetBadgeSize(Value: TModernBadgeSize);
  protected
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure TextChanged; override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    function MeasureBadge(ACanvas: TCanvas): TSize;
    procedure DrawBadge(ACanvas: TCanvas; const Bounds: TRect; SurfaceColor: TColor;
      CanvasScale: Double = 1); overload;
    procedure DrawBadge(ACanvas: TCanvas; const Bounds: TRect; SurfaceColor: TColor;
      CanvasScale: Double; HostEnabled: Boolean); overload;
    procedure DrawBadge(ACanvas: TCanvas; const Bounds: TRect; SurfaceColor: TColor;
      CanvasScale: Double; HostEnabled: Boolean; HostPalette: TModernTheme); overload;
  published
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Align;
    property Anchors;
    property AutoSize default True;
    property BorderSpacing;
    property Caption;
    property Color: TColor read FBadgeColor write SetBadgeColor default clDefault;
    property Constraints;
    property Enabled;
    property Font;
    property Hint;
    property ParentShowHint;
    property ShowHint;
    property ParentFont;
    property Visible;
    property Tone: TModernBadgeTone read FTone write SetTone default mbtNeutral;
    property Variant: TModernBadgeVariant read FVariant write SetVariant default mbvSoft;
    property GlyphKind: TModernBadgeGlyphKind read FGlyphKind write SetGlyphKind default mbgNone;
    property BadgeSize: TModernBadgeSize read FBadgeSize write SetBadgeSize default mbsMedium;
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
  end;

function ModernToneColor(Tone: TModernBadgeTone; Palette: TModernTheme; SurfaceColor: TColor): TColor;

procedure ResolveModernBadgeVariant(Variant: TModernBadgeVariant; SurfaceColor, Ink,
  SolidTextColor: TColor; out Fill, Stroke, TextColor: TColor);

implementation

uses
  Math, Forms, LCLIntf, LCLType, ModernButton;

const
  BadgeHeight: array[TModernBadgeSize] of Integer = (14, 17, 20, 24, 28);
  BadgePadding: array[TModernBadgeSize] of Integer = (4, 6, 8, 10, 12);
  DotSize: array[TModernBadgeSize] of Integer = (6, 8, 10, 12, 14);
  LightTone: array[mbtNeutral..mbtError] of TColor =
    ($635551, $9B4248, $803F79, $73601F, $8D5724, $436424, $005179, $1E26B3);
  DarkTone: array[mbtNeutral..mbtError] of TColor =
    ($C9BAB7, $E09BA7, $E2ABDD, $DACB87, $FFCCA3, $AFD79C, $75C8F1, $ABB4FF);

function TModernBadge.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernBadge.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

function Brightness(Color: TColor): Integer;
begin
  Result := (299 * Red(Color) + 587 * Green(Color) + 114 * Blue(Color)) div 1000;
end;

constructor TModernBadge.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csSetCaption];
  FBadgeColor  := clDefault;
  FBadgeSize   := mbsMedium;
  SetInitialBounds(0, 0, 72, 20);
  AutoSize := True;
end;

function ModernToneColor(Tone: TModernBadgeTone; Palette: TModernTheme; SurfaceColor: TColor): TColor;
begin
  if Tone = mbtCustom then
    Tone := mbtNeutral;
  Result := clDefault;
  if Palette <> nil then
  begin
    SurfaceColor := Palette.SurfaceColor;
    case Tone of
      mbtNeutral:
        Result := Palette.TextColor;
      mbtPrimary:
        Result := Palette.EffectiveAccentColor;
      mbtSecondary:
        Result := Palette.SecondaryColor;
      mbtAccent:
        Result := Palette.PrimaryColor;
      mbtInfo:
        Result := Palette.InfoColor;
      mbtSuccess:
        Result := Palette.SuccessColor;
      mbtWarning:
        Result := Palette.WarningColor;
      mbtError:
        Result := Palette.ErrorColor;
    end;
  end;
  if (Result = clDefault) or (Result = clNone) then
  begin
    if Brightness(ColorToRGB(SurfaceColor)) < 128 then
      Result := DarkTone[Tone]
    else
      Result := LightTone[Tone];
  end;
end;

function ModernSolidBadgeTextColor(Tone: TModernBadgeTone;
  Palette: TModernTheme; Fill: TColor): TColor;
begin
  Result := clDefault;
  if Palette <> nil then
    case Tone of
      mbtPrimary: Result := Palette.AccentTextColor;
      mbtSecondary: Result := Palette.SecondaryTextColor;
      mbtAccent: Result := Palette.PrimaryTextColor;
      mbtInfo: Result := Palette.InfoTextColor;
      mbtSuccess: Result := Palette.SuccessTextColor;
      mbtWarning: Result := Palette.WarningTextColor;
      mbtError: Result := Palette.ErrorTextColor;
    end;
  if (Result = clDefault) or (Result = clNone) then
    Result := ModernContrastColor(Fill);
end;

procedure ResolveModernBadgeVariant(Variant: TModernBadgeVariant; SurfaceColor, Ink,
  SolidTextColor: TColor; out Fill, Stroke, TextColor: TColor);
begin
  SurfaceColor := ColorToRGB(SurfaceColor);
  Ink := ColorToRGB(Ink);
  Fill := clNone;
  Stroke := clNone;
  TextColor := Ink;
  case Variant of
    mbvSoft:
    begin
      Fill := RGBToColor((88 * Red(SurfaceColor) + 12 * Red(Ink)) div 100,
        (88 * Green(SurfaceColor) + 12 * Green(Ink)) div 100,
        (88 * Blue(SurfaceColor) + 12 * Blue(Ink)) div 100);
      Stroke := Ink;
    end;
    mbvSolid:
    begin
      Fill := Ink;
      TextColor := SolidTextColor;
    end;
    mbvOutline:
      Stroke := Ink;
  end;
end;

procedure TModernBadge.SetBadgeColor(Value: TColor);
begin
  if FBadgeColor = Value then
    Exit;
  FBadgeColor := Value;
  if Tone = mbtCustom then
    Invalidate;
end;

procedure TModernBadge.SetTone(Value: TModernBadgeTone);
begin
  if FTone = Value then
    Exit;
  FTone := Value;
  Invalidate;
end;

procedure TModernBadge.SetVariant(Value: TModernBadgeVariant);
begin
  if FVariant = Value then
    Exit;
  FVariant := Value;
  Invalidate;
end;

procedure TModernBadge.SetBadgeSize(Value: TModernBadgeSize);
begin
  if FBadgeSize = Value then
    Exit;
  FBadgeSize := Value;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernBadge.TextChanged;
begin
  inherited TextChanged;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernBadge.SetGlyphKind(Value: TModernBadgeGlyphKind);
begin
  if FGlyphKind = Value then Exit;
  FGlyphKind := Value;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernBadge.ApplyBadgeFont(ACanvas: TCanvas);
var
  PointSize: Integer;
begin
  ACanvas.Font.Assign(Font);
  if not (BadgeSize in [mbsExtraSmall, mbsSmall]) then Exit;
  PointSize := Font.Size;
  if (PointSize = 0) and (Screen <> nil) then PointSize := Screen.SystemFont.Size;
  if PointSize = 0 then PointSize := 10;
  ACanvas.Font.Size := Max(1, PointSize - 1 - Ord(BadgeSize = mbsExtraSmall));
end;

procedure TModernBadge.DrawGlyph(ACanvas: TCanvas; const Area: TRect;
  Ink: TColor; CanvasScale: Double);
type
  TGlyphPoint = record
    X, Y: Double;
  end;
  TGlyphSegment = record
    Start: TPoint;
    DX, DY, InverseLengthSquared: Double;
  end;
var
  Segments: array[0..7] of TGlyphSegment;
  Polygon: array[0..9] of TGlyphPoint;
  SegmentCount, VertexCount, Side, Direction, I: Integer;
  StrokeRadius, RingRadius, Angle, Radius: Double;
  Small, Symmetric: Boolean;

  procedure AddPath(const Points: array of TPoint);
  var
    Index: Integer;
  begin
    for Index := 0 to High(Points) - 1 do
    begin
      with Segments[SegmentCount] do
      begin
        Start := Points[Index];
        DX := Points[Index + 1].X - Start.X;
        DY := Points[Index + 1].Y - Start.Y;
        InverseLengthSquared := 1 / (Sqr(DX) + Sqr(DY));
      end;
      Inc(SegmentCount);
    end;
  end;

  procedure SetPolygon(const Points: array of TPoint);
  var
    Index: Integer;
  begin
    VertexCount := Length(Points);
    for Index := 0 to High(Points) do
    begin
      Polygon[Index].X := Points[Index].X;
      Polygon[Index].Y := Points[Index].Y;
    end;
  end;

  function Covered(X, Y: Double): Boolean;
  var
    Index, Previous: Integer;
    LocalX, LocalY, Projection, PX, PY: Double;
  begin
    PX := X;
    if Symmetric then PX := Abs(PX);
    PY := Y * Direction;
    if RingRadius > 0 then
    begin
      if Sqr(PX) + Sqr(PY) <= Sqr(RingRadius + StrokeRadius) then
        if (GlyphKind = mbgCircle) or
          (Sqr(PX) + Sqr(PY) >= Sqr(RingRadius - StrokeRadius)) then
          Exit(True);
    end;
    for Index := 0 to SegmentCount - 1 do
      with Segments[Index] do
      begin
        LocalX := PX - Start.X;
        LocalY := PY - Start.Y;
        Projection := EnsureRange((LocalX * DX + LocalY * DY) * InverseLengthSquared, 0.0, 1.0);
        if Sqr(LocalX - Projection * DX) + Sqr(LocalY - Projection * DY) <=
          Sqr(StrokeRadius) then
          Exit(True);
      end;
    Result := False;
    Previous := VertexCount - 1;
    for Index := 0 to VertexCount - 1 do
    begin
      if (Polygon[Index].Y > PY) <> (Polygon[Previous].Y > PY) then
        if PX < Polygon[Index].X + (PY - Polygon[Index].Y) *
          (Polygon[Previous].X - Polygon[Index].X) /
          (Polygon[Previous].Y - Polygon[Index].Y) then
          Result := not Result;
      Previous := Index;
    end;
  end;

begin
  Side := Area.Right - Area.Left;
  if Side < 4 then
    Exit;
  Small := Side <= Scale96ToFont(DotSize[mbsSmall]);
  StrokeRadius := Max(0.8, 10.0 * Scale96ToFont(1) / Side);
  // Define opposite directions by reflecting the same geometry about the center.
  Direction := 1;
  if GlyphKind in [mbgTriangleDown, mbgChevronDown, mbgArrowDown, mbgArrowTrendDown] then
    Direction := -1;
  Symmetric := not (GlyphKind in [mbgCheckmark, mbgSuccess, mbgArrowTrendUp, mbgArrowTrendDown]);
  SegmentCount := 0;
  VertexCount := 0;
  RingRadius := 0;
  case GlyphKind of
    mbgNone: Exit;
    mbgSquare:
      begin
        ACanvas.Brush.Style := bsSolid;
        ACanvas.Brush.Color := Ink;
        ACanvas.FillRect(Area);
        Exit;
      end;
    mbgCircle:
      RingRadius := 9 - StrokeRadius;
    mbgTriangleUp, mbgTriangleDown:
      SetPolygon([Point(0, -8), Point(9, 7), Point(-9, 7)]);
    mbgStar:
      begin
        VertexCount := Length(Polygon);
        for I := 0 to High(Polygon) do
        begin
          Angle := I * Pi / 5;
          Radius := 9;
          if Odd(I) then
          begin
            Radius := 4;
            if Small then Radius := 5;
          end;
          Polygon[I].X := Radius * Sin(Angle);
          Polygon[I].Y := -Radius * Cos(Angle);
        end;
      end;
    mbgCheckmark:
      AddPath([Point(-7, 0), Point(-2, 5), Point(7, -5)]);
    mbgCross:
      begin
        AddPath([Point(-6, -6), Point(6, 6)]);
        AddPath([Point(-6, 6), Point(6, -6)]);
      end;
    mbgSuccess, mbgError, mbgInfo, mbgAlert, mbgWarning:
      begin
        // Leave room for a distinct mark inside the outline at 6 and 8 px.
        if Small then StrokeRadius := StrokeRadius * 0.78;
        if GlyphKind = mbgWarning then
          AddPath([Point(0, -8), Point(8, 7), Point(-8, 7), Point(0, -8)])
        else
          RingRadius := 9 - StrokeRadius;
        case GlyphKind of
          mbgSuccess:
            AddPath([Point(-4, 0), Point(-1, 3), Point(4, -3)]);
          mbgError:
            begin
              AddPath([Point(-3, -3), Point(3, 3)]);
              AddPath([Point(-3, 3), Point(3, -3)]);
            end;
          mbgInfo:
            begin
              AddPath([Point(0, -5), Point(0, -4)]);
              AddPath([Point(0, 0), Point(0, 4)]);
            end;
          else
            begin
              if GlyphKind = mbgWarning then
              begin
                AddPath([Point(0, -3), Point(0, -1)]);
                AddPath([Point(0, 3), Point(0, 4)]);
              end
              else
              begin
                AddPath([Point(0, -4), Point(0, 0)]);
                AddPath([Point(0, 4), Point(0, 5)]);
              end;
            end;
        end;
      end;
    mbgChevronUp, mbgChevronDown:
      AddPath([Point(-7, 3), Point(0, -4), Point(7, 3)]);
    mbgPlus, mbgMinus:
      begin
        AddPath([Point(-7, 0), Point(7, 0)]);
        if GlyphKind = mbgPlus then AddPath([Point(0, -7), Point(0, 7)]);
      end;
    mbgArrowUp, mbgArrowDown:
      begin
        AddPath([Point(0, -7), Point(0, 7)]);
        AddPath([Point(-5, -2), Point(0, -7), Point(5, -2)]);
      end;
    mbgArrowTrendUp, mbgArrowTrendDown:
      if Small then
      begin
        AddPath([Point(-7, 5), Point(7, -5)]);
        AddPath([Point(1, -5), Point(7, -5), Point(7, 1)]);
      end
      else
      begin
        AddPath([Point(-8, 5), Point(-3, 0), Point(1, 3), Point(8, -5)]);
        AddPath([Point(3, -5), Point(8, -5), Point(8, 0)]);
      end;
  end;

  DrawModernGlyphMask(ACanvas, Area, Ink, CanvasScale, @Covered);
end;

function TModernBadge.MeasureBadge(ACanvas: TCanvas): TSize;
var
  TextSize: TSize;
begin
  if (Caption = '') and (GlyphKind = mbgNone) then
  begin
    Result.cx := Scale96ToFont(DotSize[BadgeSize]);
    Result.cy := Result.cx;
    Exit;
  end;
  TextSize := Size(0, 0);
  if (Caption <> '') and (ACanvas <> nil) then
  begin
    ApplyBadgeFont(ACanvas);
    TextSize := ACanvas.TextExtent(Caption);
  end;
  if GlyphKind <> mbgNone then
  begin
    Inc(TextSize.cx, Scale96ToFont(DotSize[BadgeSize] + 4 * Ord(Caption <> '')));
    TextSize.cy := Max(TextSize.cy, Scale96ToFont(DotSize[BadgeSize]));
  end;
  Result.cy := Max(Scale96ToFont(BadgeHeight[BadgeSize]), TextSize.cy + Scale96ToFont(4));
  Result.cx := Max(Result.cy, TextSize.cx + 2 * Scale96ToFont(BadgePadding[BadgeSize]));
end;

procedure TModernBadge.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  Size: TSize;
  MeasuringCanvas: TCanvas;
  DC: HDC;
begin
  if Caption = '' then
    Size := MeasureBadge(nil)
  else
  begin
    if (Parent = nil) or not Parent.HandleAllocated then
      Exit;
    DC := GetDC(0);
    if DC = 0 then
      Exit;
    try
      MeasuringCanvas := TCanvas.Create;
      try
        MeasuringCanvas.Handle := DC;
        Size := MeasureBadge(MeasuringCanvas);
      finally
        MeasuringCanvas.Free;
      end;
    finally
      ReleaseDC(0, DC);
    end;
  end;
  PreferredWidth  := Size.cx;
  PreferredHeight := Size.cy;
end;

procedure TModernBadge.DrawBadge(ACanvas: TCanvas; const Bounds: TRect; SurfaceColor: TColor; CanvasScale: Double);
begin
  DrawBadge(ACanvas, Bounds, SurfaceColor, CanvasScale, True);
end;

procedure TModernBadge.DrawBadge(ACanvas: TCanvas; const Bounds: TRect; SurfaceColor: TColor;
  CanvasScale: Double; HostEnabled: Boolean);
begin
  DrawBadge(ACanvas, Bounds, SurfaceColor, CanvasScale, HostEnabled, nil);
end;

procedure TModernBadge.DrawBadge(ACanvas: TCanvas; const Bounds: TRect; SurfaceColor: TColor;
  CanvasScale: Double; HostEnabled: Boolean; HostPalette: TModernTheme);
var
  Ink, Fill, Stroke, TextColor: TColor;
  Box, GlyphBox: TRect;
  Side, GlyphSide, Gap, GroupWidth, X, Y: Integer;
  Palette: TModernTheme;
  DrawEnabled, DotOnly: Boolean;
begin
  Box  := Bounds;
  Side := Min(Box.Right - Box.Left, Box.Bottom - Box.Top);
  if Side <= 0 then
    Exit;
  if (SurfaceColor = clNone) or (SurfaceColor = clDefault) then
    SurfaceColor := clBtnFace;
  SurfaceColor   := ColorToRGB(SurfaceColor);

  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if ThemeManager = nil then
    Palette := HostPalette;
  DrawEnabled := IsEnabled and HostEnabled;
  DotOnly := (Caption = '') and (GlyphKind = mbgNone);
  if (Tone = mbtCustom) and (Color <> clDefault) and (Color <> clNone) then
    Ink := ColorToRGB(Color)
  else
    Ink := ColorToRGB(ModernToneColor(Tone, Palette, SurfaceColor));
  if not DrawEnabled then
  begin
    Ink := ColorToRGB(clGrayText);
    if (Palette <> nil) and (Palette.MutedTextColor <> clDefault) and
      (Palette.MutedTextColor <> clNone) then
      Ink := ColorToRGB(Palette.MutedTextColor);
  end;
  TextColor := Ink;
  if (Variant = mbvSolid) and not DotOnly then
  begin
    if DrawEnabled then
      TextColor := ModernSolidBadgeTextColor(Tone, Palette, Ink)
    else
      TextColor := ModernContrastColor(Ink);
  end;
  ResolveModernBadgeVariant(Variant, SurfaceColor, Ink, TextColor, Fill, Stroke, TextColor);
  if DotOnly then
  begin
    Side      := Min(Side, Scale96ToFont(DotSize[BadgeSize]));
    Box.Left  := Box.Left + (Box.Right - Box.Left - Side) div 2;
    Box.Top   := Box.Top + (Box.Bottom - Box.Top - Side) div 2;
    Box.Right := Box.Left + Side;
    Box.Bottom := Box.Top + Side;
    if Variant = mbvGhost then
      Fill := Ink;
  end;
  DrawModernRoundedRect(ACanvas, Box, Side div 2, Max(1, Scale96ToFont(1)),
    Fill, Stroke, clNone, CanvasScale);
  if DotOnly then Exit;
  InflateRect(Box, -Scale96ToFont(BadgePadding[BadgeSize]), 0);
  if Box.Right <= Box.Left then Exit;
  ApplyBadgeFont(ACanvas);
  if GlyphKind <> mbgNone then
  begin
    GlyphSide := Min(Side, Min(Box.Right - Box.Left, Scale96ToFont(DotSize[BadgeSize])));
    Gap := Scale96ToFont(4) * Ord(Caption <> '');
    GroupWidth := Min(Box.Right - Box.Left, GlyphSide + Gap + ACanvas.TextWidth(Caption));
    X := Box.Left + (Box.Right - Box.Left - GroupWidth) div 2;
    Y := Box.Top + (Box.Bottom - Box.Top - GlyphSide) div 2;
    GlyphBox := Types.Bounds(X, Y, GlyphSide, GlyphSide);
    DrawGlyph(ACanvas, GlyphBox, TextColor, CanvasScale);
    Box.Left := GlyphBox.Right + Gap;
    Box.Right := X + GroupWidth;
  end;
  if (Caption = '') or (Box.Right <= Box.Left) then Exit;
  ACanvas.Font.Color  := TextColor;
  ACanvas.Brush.Style := bsClear;
  DrawText(ACanvas.Handle, PChar(Caption), Length(Caption), Box,
    DT_SINGLELINE or DT_CENTER or DT_VCENTER or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

procedure TModernBadge.Paint;
var
  SurfaceColor: TColor;
begin
  SurfaceColor := clBtnFace;
  if Parent <> nil then
    SurfaceColor := Parent.GetRGBColorResolvingParent;
  DrawBadge(Canvas, ClientRect, SurfaceColor, GetCanvasScaleFactor);
end;

end.
