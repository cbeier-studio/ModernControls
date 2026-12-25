unit ModernProgressRing;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, ExtCtrls, ModernThemeManager, ModernBadge;

type
  TModernProgressRing = class(TGraphicControl)
  private
    FThemeBinding: TModernControlTheme;
    FTrackColor: TColor;
    FBarColor: TColor;
    FTone: TModernBadgeTone;
    FThickness: Integer;
    FAnimationTimer: TTimer;
    FAnimationStart: QWord;
    FIndeterminate: Boolean;
    FShowPercentage: Boolean;
    FMin, FMax: Integer;
    FPosition: Integer;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure SetTrackColor(Value: TColor);
    procedure SetBarColor(Value: TColor);
    procedure SetTone(Value: TModernBadgeTone);
    procedure SetThickness(Value: Integer);
    procedure SetMin(Value: Integer);
    procedure SetMax(Value: Integer);
    procedure SetPosition(Value: Integer);
    procedure ClampPosition;
    procedure SetIndeterminate(Value: Boolean);
    procedure SetShowPercentage(Value: Boolean);
    procedure Animate(Sender: TObject);
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure Loaded; override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Align;
    property Anchors;
    property BiDiMode;
    property BorderSpacing;
    property Constraints;
    property Font;
    property ParentFont;
    property Hint;
    property ParentBiDiMode;
    property ParentShowHint;
    property ShowHint;
    property Visible;
    property TrackColor: TColor read FTrackColor write SetTrackColor default clBtnShadow;
    property BarColor: TColor read FBarColor write SetBarColor default clHighlight;
    property Thickness: Integer read FThickness write SetThickness default 4;
    property Tone: TModernBadgeTone read FTone write SetTone default mbtNeutral;
    property Indeterminate: Boolean read FIndeterminate write SetIndeterminate default False;
    property ShowPercentage: Boolean read FShowPercentage write SetShowPercentage default False;
    property Min: Integer read FMin write SetMin default 0;
    property Max: Integer read FMax write SetMax default 100;
    property Position: Integer read FPosition write SetPosition default 0;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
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

implementation

uses
  Forms, Math, SysUtils, ModernButton;

const
  FullCircle      = 360 * 16;
  AnimationPeriod = 1000;

class function TModernProgressRing.GetControlClassDefaultSize: TSize;
begin
  Result := Size(48, 48);
end;

constructor TModernProgressRing.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FTrackColor := clBtnShadow;
  FBarColor := clHighlight;
  FThickness := 4;
  FMax := 100;
  AccessibleRole := larProgressIndicator;
  FAnimationTimer := TTimer.Create(Self);
  FAnimationTimer.Enabled := False;
  FAnimationTimer.Interval := 16;
  FAnimationTimer.OnTimer := @Animate;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

function TModernProgressRing.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernProgressRing.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

procedure TModernProgressRing.SetTrackColor(Value: TColor);
begin
  if FTrackColor = Value then
    Exit;
  FTrackColor := Value;
  Invalidate;
end;

procedure TModernProgressRing.SetBarColor(Value: TColor);
begin
  if FBarColor = Value then
    Exit;
  FBarColor := Value;
  Invalidate;
end;

procedure TModernProgressRing.SetTone(Value: TModernBadgeTone);
begin
  if FTone = Value then
    Exit;
  FTone := Value;
  Invalidate;
end;

procedure TModernProgressRing.SetThickness(Value: Integer);
begin
  Value := Math.Max(1, Value);
  if FThickness = Value then
    Exit;
  FThickness := Value;
  Invalidate;
end;

procedure TModernProgressRing.ClampPosition;
begin
  FPosition := EnsureRange(FPosition, FMin, FMax);
end;

procedure TModernProgressRing.SetMin(Value: Integer);
begin
  if FMin = Value then Exit;
  FMin := Value;
  if not (csLoading in ComponentState) then
  begin
    FMax := Math.Max(FMin, FMax);
    ClampPosition;
  end;
  Invalidate;
end;

procedure TModernProgressRing.SetMax(Value: Integer);
begin
  if FMax = Value then Exit;
  FMax := Value;
  if not (csLoading in ComponentState) then
  begin
    FMin := Math.Min(FMin, FMax);
    ClampPosition;
  end;
  Invalidate;
end;

procedure TModernProgressRing.SetPosition(Value: Integer);
begin
  if not (csLoading in ComponentState) then
    Value := EnsureRange(Value, FMin, FMax);
  if FPosition = Value then
    Exit;
  FPosition := Value;
  Invalidate;
end;

procedure TModernProgressRing.SetIndeterminate(Value: Boolean);
begin
  if FIndeterminate = Value then
    Exit;
  FIndeterminate := Value;
  FAnimationTimer.Enabled := False;
  Invalidate;
end;

procedure TModernProgressRing.SetShowPercentage(Value: Boolean);
begin
  if FShowPercentage = Value then
    Exit;
  FShowPercentage := Value;
  Invalidate;
end;

procedure TModernProgressRing.Animate(Sender: TObject);
begin
  if (Parent <> nil) and IsVisible then
    Invalidate
  else
    FAnimationTimer.Enabled := False;
end;

procedure TModernProgressRing.Loaded;
begin
  inherited Loaded;
  FMax := Math.Max(FMin, FMax);
  ClampPosition;
  Invalidate;
end;

procedure TModernProgressRing.Paint;
var
  Palette: TModernTheme;
  Host: TCustomDesignControl;
  PPI: Integer;
  TrackInk, BarInk, SurfaceInk: TColor;
  RingBounds: TRect;
  Diameter, Stroke, StartAngle, Sweep: Integer;
  Percentage: String;
  TextSize: TSize;
  Elapsed: QWord;
  Progress, Span: Int64;

  Style: TTextStyle;
begin
  Diameter := Math.Min(ClientWidth, ClientHeight);
  if Diameter < 3 then
    Exit;
  if Diameter >= 5 then
    Dec(Diameter, 2);
  Host := GetParentDesignControl(Self);
  PPI  := 96;
  if Host <> nil then
    PPI      := Host.PixelsPerInch;
  Stroke     := Round(EnsureRange(FThickness * (PPI / 96), 1.0, (Diameter - 1) div 2));
  RingBounds := Bounds((ClientWidth - Diameter) div 2, (ClientHeight - Diameter) div 2, Diameter, Diameter);

  TrackInk := TrackColor;
  BarInk   := BarColor;
  Palette  := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    TrackInk := Palette.SelectionColor;
    BarInk   := Palette.EffectiveAccentColor;
  end;

  SurfaceInk := ModernParentSurfaceColor(Self);
  if Tone <> mbtNeutral then
    BarInk := ModernToneColor(Tone, Palette, SurfaceInk);

  Progress := Int64(Position) - Min;
  Span := Math.Max(Int64(1), Int64(Max) - Min);
  StartAngle := 0;
  if Indeterminate then
  begin
    Sweep := FullCircle div 4;
    if not FAnimationTimer.Enabled and (Parent <> nil) and IsVisible and
      ([csLoading, csDesigning, csDestroying] * ComponentState = []) then
    begin
      FAnimationStart := GetTickCount64;
      FAnimationTimer.Enabled := True;
    end;
    if FAnimationTimer.Enabled then
    begin
      Elapsed    := (GetTickCount64 - FAnimationStart) mod AnimationPeriod;
      StartAngle := Integer(Elapsed * FullCircle div AnimationPeriod);
    end;
  end
  else
    Sweep := Integer((Int64(FullCircle) * Progress) div Span);

  if Sweep = FullCircle then
  begin
    TrackInk := BarInk;
    Sweep    := 0;
  end;
  DrawModernCircle(Canvas, RingBounds, Stroke, TrackInk, clNone, BarInk,
    StartAngle * (2 * Pi / FullCircle), Sweep * (2 * Pi / FullCircle), GetCanvasScaleFactor);

  if not ShowPercentage or Indeterminate then
    Exit;
  Percentage := IntToStr((Progress * 100) div Span) + '%';
  Canvas.Font.Assign(Font);
  if Palette <> nil then
    Canvas.Font.Color := Palette.TextColor;
  Canvas.Brush.Style := bsClear;
  Style    := Canvas.TextStyle;
  Style.Opaque := False;
  Canvas.TextStyle := Style;
  TextSize := Canvas.TextExtent(Percentage);
  if Hypot(TextSize.CX, TextSize.CY) <= Diameter - 2 * Stroke - 2 then
    Canvas.TextOut((ClientWidth - TextSize.CX) div 2,
      (ClientHeight - TextSize.CY) div 2, Percentage);
end;

end.
