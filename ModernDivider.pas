unit ModernDivider;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, ModernThemeManager;

type
  TModernDividerOrientation = (mdoHorizontal, mdoVertical);
  TModernDividerCaptionPosition = (mdcpStart, mdcpCenter, mdcpEnd);

  TModernDivider = class(TGraphicControl)
  private
    FOrientation: TModernDividerOrientation;
    FCaptionPosition: TModernDividerCaptionPosition;
    FLineColor: TColor;
    FThickness: Integer;
    FInset: Integer;
    FCaptionGap: Integer;
    FThemeBinding: TModernControlTheme;
    procedure MetricsChanged;
    function ScaleLogical(Value: Integer): Integer;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure SetOrientation(Value: TModernDividerOrientation);
    procedure SetCaptionPosition(Value: TModernDividerCaptionPosition);
    procedure SetLineColor(Value: TColor);
    procedure SetThickness(Value: Integer);
    procedure SetInset(Value: Integer);
    procedure SetCaptionGap(Value: Integer);
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure TextChanged; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Align;
    property Anchors;
    property AutoSize default False;
    property BorderSpacing;
    property Caption;
    property Constraints;
    property Font;
    property ParentFont;
    property DragCursor;
    property DragMode;
    property PopupMenu;
    property Visible;
    property Orientation: TModernDividerOrientation read FOrientation write SetOrientation default mdoHorizontal;
    property CaptionPosition: TModernDividerCaptionPosition read FCaptionPosition
      write SetCaptionPosition default mdcpCenter;
    property LineColor: TColor read FLineColor write SetLineColor default clBtnShadow;
    property Thickness: Integer read FThickness write SetThickness default 1;
    property Inset: Integer read FInset write SetInset default 0;
    property CaptionGap: Integer read FCaptionGap write SetCaptionGap default 8;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnChangeBounds;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnMouseWheelHorz;
    property OnMouseWheelLeft;
    property OnMouseWheelRight;
    property OnStartDrag;
    property OnPaint;
    property OnResize;
  end;

implementation

uses
  Forms, Math, LCLIntf, LCLType;

class function TModernDivider.GetControlClassDefaultSize: TSize;
begin
  Result := Size(160, 24);
end;

constructor TModernDivider.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csSetCaption, csOpaque];
  FCaptionPosition := mdcpCenter;
  FLineColor  := clBtnShadow;
  FThickness  := 1;
  FCaptionGap := 8;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

function TModernDivider.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernDivider.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

procedure TModernDivider.SetOrientation(Value: TModernDividerOrientation);
begin
  if FOrientation = Value then
    Exit;
  FOrientation := Value;
  MetricsChanged;
end;

procedure TModernDivider.SetCaptionPosition(Value: TModernDividerCaptionPosition);
begin
  if FCaptionPosition = Value then
    Exit;
  FCaptionPosition := Value;
  Invalidate;
end;

procedure TModernDivider.SetLineColor(Value: TColor);
begin
  if FLineColor = Value then
    Exit;
  FLineColor := Value;
  Invalidate;
end;

procedure TModernDivider.SetThickness(Value: Integer);
begin
  Value := Max(1, Value);
  if FThickness = Value then
    Exit;
  FThickness := Value;
  MetricsChanged;
end;

procedure TModernDivider.SetInset(Value: Integer);
begin
  Value := Max(0, Value);
  if FInset = Value then
    Exit;
  FInset := Value;
  Invalidate;
end;

procedure TModernDivider.SetCaptionGap(Value: Integer);
begin
  Value := Max(0, Value);
  if FCaptionGap = Value then
    Exit;
  FCaptionGap := Value;
  Invalidate;
end;

procedure TModernDivider.TextChanged;
begin
  inherited TextChanged;
  MetricsChanged;
end;

procedure TModernDivider.MetricsChanged;
begin
  InvalidatePreferredSize;
  if AutoSize then
    AdjustSize;
  Invalidate;
end;

function TModernDivider.ScaleLogical(Value: Integer): Integer;
begin
  if GetParentDesignControl(Self) <> nil then
    Result := Scale96ToForm(Value)
  else
    Result := Value;
end;

procedure TModernDivider.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  CrossSize: Integer;
  MeasuringCanvas: TCanvas;
  DC: HDC;
begin
  CrossSize := Max(1, ScaleLogical(Min(FThickness, High(SmallInt))));
  if Caption <> '' then
  begin
    DC := GetDC(0);
    if DC <> 0 then
    try
      MeasuringCanvas := TCanvas.Create;
      try
        MeasuringCanvas.Handle := DC;
        MeasuringCanvas.Font.Assign(Font);
        if Orientation = mdoHorizontal then
          CrossSize := Max(CrossSize, MeasuringCanvas.TextHeight(Caption))
        else
          CrossSize := Max(CrossSize, MeasuringCanvas.TextWidth(Caption));
      finally
        MeasuringCanvas.Free;
      end;
    finally
      ReleaseDC(0, DC);
    end;
  end;
  PreferredWidth := 0;
  PreferredHeight := 0;
  if Orientation = mdoHorizontal then
    PreferredHeight := CrossSize
  else
    PreferredWidth := CrossSize;
end;

procedure TModernDivider.Paint;
var
  AxisLength, CrossLength, First, Last, Stroke, CrossStart: Integer;
  Gap, LabelLength, LabelStart: Integer;
  Area: TRect;
  Extent: TSize;
  Style: TTextStyle;
  Palette: TModernTheme;
  StrokeColor: TColor;

  function ScaleMetric(Value, Limit: Integer): Integer;
  begin
    Result := Min(Limit, ScaleLogical(Min(Value, High(SmallInt))));
  end;

  procedure DrawSegment(SegmentStart, SegmentEnd: Integer);
  begin
    if (SegmentStart >= SegmentEnd) or (StrokeColor = clNone) then
      Exit;
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := StrokeColor;
    if FOrientation = mdoHorizontal then
      Canvas.FillRect(Rect(SegmentStart, CrossStart, SegmentEnd, CrossStart + Stroke))
    else
      Canvas.FillRect(Rect(CrossStart, SegmentStart, CrossStart + Stroke, SegmentEnd));
  end;

begin
  if (Width <= 0) or (Height <= 0) then
    Exit;
  AxisLength  := Width;
  CrossLength := Height;
  if FOrientation = mdoVertical then
  begin
    AxisLength  := Height;
    CrossLength := Width;
  end;
  First := ScaleMetric(FInset, AxisLength div 2);
  Last  := AxisLength - First;
  if First >= Last then
    Exit;
  Stroke     := Max(1, ScaleMetric(FThickness, CrossLength));
  CrossStart := (CrossLength - Stroke) div 2;

  StrokeColor := FLineColor;
  Canvas.Font.Assign(Font);
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    StrokeColor := Palette.EffectiveDividerColor;
    Canvas.Font.Color := Palette.MutedTextColor;
  end;

  if Caption = '' then
  begin
    DrawSegment(First, Last);
    inherited Paint;
    Exit;
  end;

  Extent      := Canvas.TextExtent(Caption);
  LabelLength := Extent.cx;
  if FOrientation = mdoVertical then
    LabelLength := Extent.cy;
  LabelLength   := Min(LabelLength, Last - First);
  LabelStart    := First;
  case FCaptionPosition of
    mdcpCenter:
      LabelStart := First + (Last - First - LabelLength) div 2;
    mdcpEnd:
      LabelStart := Last - LabelLength;
  end;
  Gap := ScaleMetric(FCaptionGap, AxisLength);
  DrawSegment(First, LabelStart - Gap);
  DrawSegment(LabelStart + LabelLength + Min(Gap, Last - LabelStart - LabelLength), Last);

  if FOrientation = mdoHorizontal then
    Area := Rect(LabelStart, 0, LabelStart + LabelLength, Height)
  else
    Area := Rect(0, LabelStart, Width, LabelStart + LabelLength);
  Style := Canvas.TextStyle;
  Style.Alignment   := taCenter;
  Style.Layout      := tlCenter;
  Style.SingleLine  := True;
  Style.Clipping    := True;
  Style.ShowPrefix  := False;
  Style.Opaque      := False;
  Style.EndEllipsis := True;
  Canvas.Brush.Style := bsClear;
  Canvas.TextRect(Area, Area.Left, Area.Top, Caption, Style);
  inherited Paint;
end;

end.
