unit ModernSplitter;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, ExtCtrls, Graphics, ModernThemeManager;

type
  TModernSplitter = class(TSplitter)
  private
    FGripColor: TColor;
    FGripLength: Integer;
    FHoverColor: TColor;
    FMouseInside: Boolean;
    FThemeBinding: TModernControlTheme;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure SetGripColor(Value: TColor);
    procedure SetGripLength(Value: Integer);
    procedure SetHoverColor(Value: TColor);
  protected
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure Paint; override;
  published
    property Enabled;
    property GripColor: TColor read FGripColor write SetGripColor default clBtnShadow;
    property GripLength: Integer read FGripLength write SetGripLength default 24;
    property HoverColor: TColor read FHoverColor write SetHoverColor default clBtnHighlight;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
  public
    constructor Create(AOwner: TComponent); override;
  end;

implementation

uses
  Forms, Math, Types;

constructor TModernSplitter.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FGripColor := clBtnShadow;
  FGripLength := 24;
  FHoverColor := clBtnHighlight;
end;

function TModernSplitter.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernSplitter.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

procedure TModernSplitter.SetGripColor(Value: TColor);
begin
  if FGripColor = Value then
    Exit;
  FGripColor := Value;
  Invalidate;
end;

procedure TModernSplitter.SetGripLength(Value: Integer);
begin
  Value := EnsureRange(Value, 0, High(SmallInt));
  if FGripLength = Value then
    Exit;
  FGripLength := Value;
  Invalidate;
end;

procedure TModernSplitter.SetHoverColor(Value: TColor);
begin
  if FHoverColor = Value then
    Exit;
  FHoverColor := Value;
  Invalidate;
end;

procedure TModernSplitter.MouseEnter;
begin
  inherited MouseEnter;
  FMouseInside := not (csDesigning in ComponentState);
  Invalidate;
end;

procedure TModernSplitter.MouseLeave;
begin
  inherited MouseLeave;
  FMouseInside := False;
  Invalidate;
end;

procedure TModernSplitter.Paint;
var
  Background, Grip, HotBackground: TColor;
  Palette: TModernTheme;
  Area: TRect;
  GripWidth, GripHeight, X, Y: Integer;

  function ScaleMetric(Value: Integer): Integer;
  begin
    if GetParentDesignControl(Self) <> nil then
      Result := Max(1, Scale96ToForm(Value))
    else
      Result := Max(1, Scale96ToScreen(Value));
  end;

begin
  if Assigned(OnPaint) then
  begin
    inherited Paint;
    Exit;
  end;

  Area := ClientRect;
  if IsRectEmpty(Area) then
    Exit;

  Background := Color;
  if Background = clDefault then
    Background := clBtnFace;
  Grip := FGripColor;
  HotBackground := FHoverColor;
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    Background := Palette.SurfaceColor;
    HotBackground := Palette.HoverColor;
    Grip := Palette.EffectiveDividerColor;
    if Enabled and FMouseInside then
      Grip := Palette.EffectiveAccentColor;
  end;
  if Enabled and FMouseInside and (HotBackground <> clNone) then
    Background := HotBackground;

  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Background;
  Canvas.FillRect(Area);
  if Beveled and (Area.Right >= 2) and (Area.Bottom >= 2) then
    Canvas.Frame3d(Area, Min(ScaleMetric(1), Min(Area.Right, Area.Bottom) div 2), bvRaised);

  if (FGripLength = 0) or (Grip = clNone) or IsRectEmpty(Area) then
    Exit;
  if ResizeAnchor in [akLeft, akRight] then
  begin
    GripWidth := ScaleMetric(2);
    GripHeight := ScaleMetric(FGripLength);
  end
  else
  begin
    GripWidth := ScaleMetric(FGripLength);
    GripHeight := ScaleMetric(2);
  end;
  GripWidth := EnsureRange(GripWidth, 1, Area.Right - Area.Left);
  GripHeight := EnsureRange(GripHeight, 1, Area.Bottom - Area.Top);
  X := Area.Left + (Area.Right - Area.Left - GripWidth) div 2;
  Y := Area.Top + (Area.Bottom - Area.Top - GripHeight) div 2;
  Canvas.Brush.Color := Grip;
  Canvas.Brush.Style := bsSolid;
  Canvas.FillRect(X, Y, X + GripWidth, Y + GripHeight);
end;

end.
