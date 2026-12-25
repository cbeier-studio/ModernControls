unit ModernProgressBar;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, ExtCtrls, ModernThemeManager, ModernBadge;

type
  TModernProgressOrientation = (mpoHorizontal, mpoVertical,
    mpoTopToBottom, mpoRightToLeft);
  TModernProgressLayout = (mplLeft, mplCenter, mplRight);

  TModernProgressBar = class(TGraphicControl)
  private
    FAnimationTimer: TTimer;
    FAnimationStart: QWord;
    FIndeterminate: Boolean;
    FThemeBinding: TModernControlTheme;
    FTrackColor: TColor;
    FBarColor: TColor;
    FTone: TModernBadgeTone;
    FCornerRadius: Integer;
    FMin: Integer;
    FMax: Integer;
    FPosition: Integer;
    FOrientation: TModernProgressOrientation;
    FLayout: TModernProgressLayout;
    FShowCaption: Boolean;
    FDisplayFormat: string;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure SetTrackColor(Value: TColor);
    procedure SetBarColor(Value: TColor);
    procedure SetTone(Value: TModernBadgeTone);
    procedure SetCornerRadius(Value: Integer);
    procedure SetMin(Value: Integer);
    procedure SetMax(Value: Integer);
    procedure SetPosition(Value: Integer);
    procedure SetOrientation(Value: TModernProgressOrientation);
    procedure SetLayout(Value: TModernProgressLayout);
    procedure SetShowCaption(Value: Boolean);
    procedure SetDisplayFormat(const Value: string);
    procedure ContentChanged;
    function CaptionText: string;
    procedure ClampPosition;
    procedure SetIndeterminate(Value: Boolean);
    procedure Animate(Sender: TObject);
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure DoAutoSize; override;
    procedure Loaded; override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Align;
    property Anchors;
    property AutoSize default False;
    property BiDiMode;
    property BorderSpacing;
    property Constraints;
    property Font;
    property Hint;
    property ParentBiDiMode;
    property ParentFont;
    property ParentShowHint;
    property ShowHint;
    property Visible;
    property TrackColor: TColor read FTrackColor write SetTrackColor default clBtnShadow;
    property BarColor: TColor read FBarColor write SetBarColor default clHighlight;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property Tone: TModernBadgeTone read FTone write SetTone default mbtNeutral;
    property Indeterminate: Boolean read FIndeterminate write SetIndeterminate default False;
    property Orientation: TModernProgressOrientation read FOrientation write SetOrientation default mpoHorizontal;
    property ShowCaption: Boolean read FShowCaption write SetShowCaption default False;
    property Layout: TModernProgressLayout read FLayout write SetLayout default mplRight;
    property DisplayFormat: string read FDisplayFormat write SetDisplayFormat;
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

procedure DrawModernProgressTrack(Canvas: TCanvas; const Track: TRect;
  Radius, FillStart, FillLength: Integer; TrackInk, BarInk: TColor;
  CanvasScale: Double; Vertical, ReverseDirection: Boolean);

implementation

uses
  Math, SysUtils, LCLIntf, LCLType, ModernButton;

const
  AnimationPeriod = 1600;

class function TModernProgressBar.GetControlClassDefaultSize: TSize;
begin
  Result := Size(160, 8);
end;

constructor TModernProgressBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FTrackColor := clBtnShadow;
  FBarColor := clHighlight;
  FCornerRadius := 4;
  FMax    := 100;
  FLayout := mplRight;
  AccessibleRole := larProgressIndicator;
  FAnimationTimer := TTimer.Create(Self);
  FAnimationTimer.Enabled := False;
  FAnimationTimer.Interval := 16;
  FAnimationTimer.OnTimer := @Animate;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

function TModernProgressBar.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernProgressBar.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

procedure TModernProgressBar.SetTrackColor(Value: TColor);
begin
  if FTrackColor = Value then
    Exit;
  FTrackColor := Value;
  Invalidate;
end;

procedure TModernProgressBar.SetBarColor(Value: TColor);
begin
  if FBarColor = Value then
    Exit;
  FBarColor := Value;
  Invalidate;
end;

procedure TModernProgressBar.SetTone(Value: TModernBadgeTone);
begin
  if FTone = Value then
    Exit;
  FTone := Value;
  Invalidate;
end;

procedure TModernProgressBar.SetCornerRadius(Value: Integer);
begin
  Value := Math.Max(0, Value);
  if FCornerRadius = Value then
    Exit;
  FCornerRadius := Value;
  Invalidate;
end;

procedure TModernProgressBar.ClampPosition;
begin
  FPosition := EnsureRange(FPosition, FMin, FMax);
end;

procedure TModernProgressBar.ContentChanged;
begin
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

function TModernProgressBar.CaptionText: string;
begin
  if FDisplayFormat = '' then
    Result := IntToStr(FPosition)
  else
    Result := Format(FDisplayFormat, [FPosition]);
end;

procedure TModernProgressBar.SetMin(Value: Integer);
begin
  if FMin = Value then
    Exit;
  FMin := Value;
  if not (csLoading in ComponentState) then
  begin
    FMax := Math.Max(FMin, FMax);
    ClampPosition;
  end;
  ContentChanged;
end;

procedure TModernProgressBar.SetMax(Value: Integer);
begin
  if FMax = Value then
    Exit;
  FMax := Value;
  if not (csLoading in ComponentState) then
  begin
    FMin := Math.Min(FMin, FMax);
    ClampPosition;
  end;
  ContentChanged;
end;

procedure TModernProgressBar.SetPosition(Value: Integer);
begin
  if not (csLoading in ComponentState) then
    Value := EnsureRange(Value, FMin, FMax);
  if FPosition = Value then
    Exit;
  FPosition := Value;
  ContentChanged;
end;

procedure TModernProgressBar.SetOrientation(Value: TModernProgressOrientation);
begin
  if FOrientation = Value then
    Exit;
  FOrientation := Value;
  ContentChanged;
end;

procedure TModernProgressBar.SetLayout(Value: TModernProgressLayout);
begin
  if FLayout = Value then
    Exit;
  FLayout := Value;
  ContentChanged;
end;

procedure TModernProgressBar.SetShowCaption(Value: Boolean);
begin
  if FShowCaption = Value then
    Exit;
  FShowCaption := Value;
  ContentChanged;
end;

procedure TModernProgressBar.SetDisplayFormat(const Value: string);
begin
  if FDisplayFormat = Value then
    Exit;
  if Value <> '' then
    Format(Value, [FPosition]);
  FDisplayFormat := Value;
  ContentChanged;
end;

procedure TModernProgressBar.SetIndeterminate(Value: Boolean);
begin
  if FIndeterminate = Value then
    Exit;
  FIndeterminate := Value;
  FAnimationTimer.Enabled := False;
  ContentChanged;
end;

procedure TModernProgressBar.Animate(Sender: TObject);
begin
  if (Parent <> nil) and IsVisible then
    Invalidate
  else
    FAnimationTimer.Enabled := False;
end;

procedure TModernProgressBar.Loaded;
begin
  FMax := Math.Max(FMin, FMax);
  ClampPosition;
  inherited Loaded;
  ContentChanged;
end;

procedure TModernProgressBar.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  TextSize: TSize;
  MeasuringCanvas: TCanvas;
  DC: HDC;
  CrossSize: Integer;
begin
  CrossSize := Math.Max(1, Scale96ToForm(8));
  if FShowCaption then
  begin
    DC := GetDC(0);
    if DC <> 0 then
    try
      MeasuringCanvas := TCanvas.Create;
      try
        MeasuringCanvas.Handle := DC;
        MeasuringCanvas.Font.Assign(Font);
        TextSize := MeasuringCanvas.TextExtent(CaptionText);
        if FOrientation in [mpoVertical, mpoTopToBottom] then
          CrossSize := Math.Max(CrossSize, TextSize.cx)
        else
          CrossSize := Math.Max(CrossSize, TextSize.cy);
      finally
        MeasuringCanvas.Free;
      end;
    finally
      ReleaseDC(0, DC);
    end;
  end;
  if FOrientation in [mpoVertical, mpoTopToBottom] then
  begin
    PreferredWidth  := CrossSize;
    PreferredHeight := 0;
  end
  else
  begin
    PreferredWidth  := 0;
    PreferredHeight := CrossSize;
  end;
end;

procedure TModernProgressBar.DoAutoSize;
var
  PreferredWidth, PreferredHeight: Integer;
begin
  GetPreferredSize(PreferredWidth, PreferredHeight);
  if FOrientation in [mpoVertical, mpoTopToBottom] then
  begin
    if not WidthIsAnchored then
      SetBoundsKeepBase(Left, Top, PreferredWidth, Height);
  end
  else
  if not HeightIsAnchored then
    SetBoundsKeepBase(Left, Top, Width, PreferredHeight);
end;

procedure DrawModernProgressTrack(Canvas: TCanvas; const Track: TRect;
  Radius, FillStart, FillLength: Integer; TrackInk, BarInk: TColor;
  CanvasScale: Double; Vertical, ReverseDirection: Boolean);
var
  Fill: TRect;
  AxisLength, CrossLength, FillRadius, Inset: Integer;
begin
  if Vertical then
  begin
    AxisLength := Track.Height;
    CrossLength := Track.Width;
  end
  else
  begin
    AxisLength := Track.Width;
    CrossLength := Track.Height;
  end;
  if (AxisLength > 0) and (FillLength = AxisLength) then
  begin
    DrawModernRoundedRect(Canvas, Track, Radius, 0, BarInk, clNone,
      clNone, CanvasScale);
  end;
  if (AxisLength > 0) and (FillLength < AxisLength) then
  begin
    DrawModernRoundedRect(Canvas, Track, Radius, 0, TrackInk, clNone,
      clNone, CanvasScale);
    if FillLength > 0 then
    begin
      FillRadius := Math.Min(Radius, FillLength div 2);
      Inset      := Radius - FillRadius;
      if ReverseDirection then
        FillStart := AxisLength - FillLength - FillStart;
      if Vertical then
        Fill := Bounds(Track.Left + Inset, Track.Top + FillStart, Math.Max(1, CrossLength - 2 * Inset),
          FillLength)
      else
        Fill := Bounds(Track.Left + FillStart, Track.Top + Inset, FillLength,
          Math.Max(1, CrossLength - 2 * Inset));
      DrawModernRoundedRect(Canvas, Fill, FillRadius, 0, BarInk, clNone,
        clNone, CanvasScale);
    end;
  end;
end;

procedure TModernProgressBar.Paint;
var
  Palette: TModernTheme;
  TrackInk, BarInk, SurfaceInk: TColor;
  Track, LabelRect: TRect;
  Radius, FillLength, FillStart, Travel: Integer;
  AxisLength, CrossLength, LabelLength, Gap, TrackThickness: Integer;
  Elapsed: QWord;
  CanvasScale: Double;
  Vertical, ReverseDirection, DrawCaption: Boolean;
  CaptionValue: string;
  TextSize: TSize;
  Style: TTextStyle;
begin
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  Track    := ClientRect;
  Vertical := FOrientation in [mpoVertical, mpoTopToBottom];
  ReverseDirection := (FOrientation in [mpoVertical, mpoRightToLeft]);
  if FOrientation = mpoHorizontal then
    ReverseDirection := UseRightToLeftAlignment;
  DrawCaption := FShowCaption and not FIndeterminate;
  if FShowCaption and FIndeterminate and (FLayout <> mplCenter) then
    DrawCaption := True;
  CaptionValue  := '';
  LabelRect     := Rect(0, 0, 0, 0);
  if DrawCaption then
  begin
    Canvas.Font.Assign(Font);
    if not FIndeterminate then
      CaptionValue := CaptionText;
    if FIndeterminate then
      TextSize := Canvas.TextExtent(CaptionText)
    else
      TextSize := Canvas.TextExtent(CaptionValue);
    Gap := Math.Max(1, Scale96ToForm(4));
    if FLayout <> mplCenter then
    begin
      if Vertical then
      begin
        LabelLength := Math.Min(ClientHeight, TextSize.cy);
        if FLayout = mplLeft then
        begin
          LabelRect := Rect(0, 0, ClientWidth, LabelLength);
          Track.Top := Math.Min(ClientHeight, LabelLength + Gap);
        end
        else
        begin
          LabelRect    := Rect(0, ClientHeight - LabelLength, ClientWidth, ClientHeight);
          Track.Bottom := Math.Max(0, ClientHeight - LabelLength - Gap);
        end;
        TrackThickness := Math.Min(ClientWidth, Math.Max(1, Scale96ToForm(8)));
        Track.Left     := (ClientWidth - TrackThickness) div 2;
        Track.Right    := Track.Left + TrackThickness;
      end
      else
      begin
        LabelLength := Math.Min(ClientWidth, TextSize.cx);
        if FLayout = mplLeft then
        begin
          LabelRect  := Rect(0, 0, LabelLength, ClientHeight);
          Track.Left := Math.Min(ClientWidth, LabelLength + Gap);
        end
        else
        begin
          LabelRect   := Rect(ClientWidth - LabelLength, 0, ClientWidth, ClientHeight);
          Track.Right := Math.Max(0, ClientWidth - LabelLength - Gap);
        end;
        TrackThickness := Math.Min(ClientHeight, Math.Max(1, Scale96ToForm(8)));
        Track.Top      := (ClientHeight - TrackThickness) div 2;
        Track.Bottom   := Track.Top + TrackThickness;
      end;
    end
    else
      LabelRect := ClientRect;
  end;
  if Vertical then
  begin
    AxisLength  := Track.Bottom - Track.Top;
    CrossLength := Track.Right - Track.Left;
  end
  else
  begin
    AxisLength  := Track.Right - Track.Left;
    CrossLength := Track.Bottom - Track.Top;
  end;
  Radius      := Round(Math.Min(Math.Min(AxisLength, CrossLength) div 2, FCornerRadius * (Scale96ToForm(96) / 96)));
  CanvasScale := GetCanvasScaleFactor;
  TrackInk    := TrackColor;
  BarInk      := BarColor;
  Palette     := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    TrackInk := Palette.SelectionColor;
    BarInk   := Palette.EffectiveAccentColor;
  end;
  SurfaceInk := ModernParentSurfaceColor(Self);
  if Tone <> mbtNeutral then
    BarInk := ModernToneColor(Tone, Palette, SurfaceInk);

  FillStart := 0;
  if Indeterminate then
  begin
    FillLength := Math.Min(AxisLength, Math.Max(1, Math.Max(2 * Radius, AxisLength div 3)));
    Travel     := AxisLength - FillLength;
    if (Travel > 0) and not FAnimationTimer.Enabled and (Parent <> nil) and IsVisible and
      ([csLoading, csDesigning, csDestroying] * ComponentState = []) then
    begin
      FAnimationStart := GetTickCount64;
      FAnimationTimer.Enabled := True;
    end;
    if Travel = 0 then
      FAnimationTimer.Enabled := False;
    if FAnimationTimer.Enabled then
    begin
      Elapsed   := (GetTickCount64 - FAnimationStart) mod AnimationPeriod;
      Elapsed   := Math.Min(Elapsed, AnimationPeriod - Elapsed);
      FillStart := Integer(Elapsed * QWord(Travel) div (AnimationPeriod div 2));
    end;
  end
  else
  if FMax = FMin then
    FillLength := 0
  else
    FillLength := (Int64(AxisLength) * (Int64(Position) - FMin) + (Int64(FMax) - FMin) div 2) div
      (Int64(FMax) - FMin);
  if (Radius > 0) or FShowCaption then
    PaintModernSurface(Canvas, ClientRect, SurfaceInk);
  DrawModernProgressTrack(Canvas, Track, Radius, FillStart, FillLength,
    TrackInk, BarInk, CanvasScale, Vertical, ReverseDirection);
  if DrawCaption and (CaptionValue <> '') then
  begin
    Canvas.Font.Assign(Font);
    if Palette <> nil then
      Canvas.Font.Color := Palette.TextColor;
    Style := Canvas.TextStyle;
    Style.Alignment := taCenter;
    Style.Layout := tlCenter;
    Style.SingleLine := True;
    Style.Clipping := True;
    Style.ShowPrefix := False;
    Style.Opaque := False;
    Canvas.Brush.Style := bsClear;
    Canvas.TextRect(LabelRect, LabelRect.Left, LabelRect.Top, CaptionValue, Style);
  end;
end;

end.
