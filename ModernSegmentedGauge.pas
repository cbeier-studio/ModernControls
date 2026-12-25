unit ModernSegmentedGauge;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, LMessages, Forms, ModernThemeManager;

type
  TModernSegmentedGauge = class;
  TModernGaugeSegment = class;

  TModernGaugeSegmentEvent = procedure(Sender: TObject;
    Segment: TModernGaugeSegment) of object;
  TModernGaugeSegmentHintEvent = procedure(Sender: TObject;
    Segment: TModernGaugeSegment; var HintText: string) of object;

  TModernGaugeSegment = class(TCollectionItem)
  private
    FCaption: string;
    FValue: Double;
    FColor: TColor;
    FHint: string;
    FShowInLegend: Boolean;
    function StoreValue: Boolean;
    procedure SetCaption(const AValue: string);
    procedure SetValue(AValue: Double);
    procedure SetColor(AValue: TColor);
    procedure SetHint(const AValue: string);
    procedure SetShowInLegend(AValue: Boolean);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(ACollection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property Value: Double read FValue write SetValue stored StoreValue;
    property Color: TColor read FColor write SetColor default clDefault;
    property Hint: string read FHint write SetHint;
    property ShowInLegend: Boolean read FShowInLegend write SetShowInLegend default True;
  end;

  TModernGaugeSegments = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TModernGaugeSegment;
    procedure SetItem(Index: Integer; Value: TModernGaugeSegment);
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TModernSegmentedGauge);
    function Add: TModernGaugeSegment;
    function AddSegment(const ACaption: string; AValue: Double;
      AColor: TColor = clDefault; const AHint: string = ''): TModernGaugeSegment;
    property Items[Index: Integer]: TModernGaugeSegment read GetItem write SetItem; default;
  end;

  TModernSegmentedGauge = class(TGraphicControl)
  private
    FSegments: TModernGaugeSegments;
    FThemeBinding: TModernControlTheme;
    FMax: Double;
    FTrackColor: TColor;
    FBarHeight: Integer;
    FCornerRadius: Integer;
    FSegmentSpacing: Integer;
    FShowLegend: Boolean;
    FShowSegmentHints: Boolean;
    FShowRemainingCaption: Boolean;
    FRemainingCaption: string;
    FDisplayFormat: string;
    FHotIndex: Integer;
    FPressedIndex: Integer;
    FUpdateCount: Integer;
    FUpdatePending: Boolean;
    FLastLayoutWidth: Integer;
    FAdjustingHeight: Boolean;
    FOnSegmentClick: TModernGaugeSegmentEvent;
    FOnSegmentHint: TModernGaugeSegmentHintEvent;
    function StoreMax: Boolean;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure SetSegments(Value: TModernGaugeSegments);
    procedure SetMax(Value: Double);
    procedure SetTrackColor(Value: TColor);
    procedure SetBarHeight(Value: Integer);
    procedure SetCornerRadius(Value: Integer);
    procedure SetSegmentSpacing(Value: Integer);
    procedure SetShowLegend(Value: Boolean);
    procedure SetShowSegmentHints(Value: Boolean);
    procedure SetShowRemainingCaption(Value: Boolean);
    procedure SetRemainingCaption(const Value: string);
    procedure SetDisplayFormat(const Value: string);
    function GetTotalValue: Double;
    function GetRemainingValue: Double;
    function EffectiveMaxValue(ATotal: Double): Double;
    function FormatValue(AValue: Double): string;
    procedure SegmentsChanged;
    procedure ContentChanged;
    procedure SetHotIndex(Value: Integer);
    function SegmentAreaAt(X, Y: Integer; out Area: TRect): Integer;
    procedure CMHintShow(var Message: TCMHintShow); message CM_HINTSHOW;
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure DoAutoSize; override;
    procedure Resize; override;
    procedure Loaded; override;
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure BeginUpdate;
    procedure EndUpdate;
    function EffectiveSegmentColor(Index: Integer): TColor;
    function SegmentAt(X, Y: Integer): Integer;
    function LegendSegmentAt(X, Y: Integer): Integer;
    function SegmentHintText(Index: Integer): string;
    property TotalValue: Double read GetTotalValue;
    property RemainingValue: Double read GetRemainingValue;
    property HotSegmentIndex: Integer read FHotIndex;
  published
    property Align;
    property Anchors;
    property AutoSize default False;
    property BiDiMode;
    property BorderSpacing;
    property Constraints;
    property Enabled;
    property Font;
    property Hint;
    property ParentBiDiMode;
    property ParentFont;
    property ParentShowHint default False;
    property PopupMenu;
    property ShowHint default True;
    property Visible;
    property Segments: TModernGaugeSegments read FSegments write SetSegments;
    property Max: Double read FMax write SetMax stored StoreMax;
    property TrackColor: TColor read FTrackColor write SetTrackColor default clBtnShadow;
    property BarHeight: Integer read FBarHeight write SetBarHeight default 20;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property SegmentSpacing: Integer read FSegmentSpacing write SetSegmentSpacing default 1;
    property ShowLegend: Boolean read FShowLegend write SetShowLegend default True;
    property ShowSegmentHints: Boolean read FShowSegmentHints write SetShowSegmentHints default True;
    property ShowRemainingCaption: Boolean read FShowRemainingCaption
      write SetShowRemainingCaption default False;
    property RemainingCaption: string read FRemainingCaption write SetRemainingCaption;
    property DisplayFormat: string read FDisplayFormat write SetDisplayFormat;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnSegmentClick: TModernGaugeSegmentEvent read FOnSegmentClick write FOnSegmentClick;
    property OnSegmentHint: TModernGaugeSegmentHintEvent read FOnSegmentHint write FOnSegmentHint;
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
  Math, SysUtils, LCLIntf, LCLType, FPImage, GraphType, IntfGraphics, ModernButton;

const
  DefaultMaxValue = 100.0;
  SamplesPerAxis = 4;
  SampleCount = SamplesPerAxis * SamplesPerAxis;
  DefaultPaletteCount = 10;
  // Distinct, readable colors across both Light and Dark themes (in TColor BGR order).
  DefaultSegmentPalette: array[0..DefaultPaletteCount - 1] of TColor = (
    $3A45FF, // Coral Red    RGB(255,  69,  58)
    $0095FF, // Orange       RGB(255, 149,   0)
    $00CCFF, // Amber Yellow RGB(255, 204,   0)
    $59C734, // Green        RGB( 52, 199,  89)
    $C7B030, // Teal         RGB( 48, 176, 199)
    $FF840A, // Blue         RGB( 10, 132, 255)
    $DE52AF, // Purple       RGB(175,  82, 222)
    $5F37FF, // Pink         RGB(255,  55,  95)
    $938E8E, // Neutral Gray RGB(142, 142, 147)
    $5E84A2  // Warm Brown   RGB(162, 132,  94)
  );

type
  TSegmentRectInfo = record
    SegmentIndex: Integer;
    Rect: TRect;
  end;

  TLegendItemInfo = record
    SegmentIndex: Integer;
    DotRect: TRect;
    TextRect: TRect;
    ItemRect: TRect;
  end;

  TGaugeLayout = record
    BarRect: TRect;
    RemainingRect: TRect;
    BarSegments: array of TSegmentRectInfo;
    LegendItems: array of TLegendItemInfo;
    LegendHeight: Integer;
  end;

function CreateCornerImage(AWidth, AHeight: Integer): TLazIntfImage;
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

function HoverShadeColor(AFill: TColor): TColor;
var
  Target: Integer;

  function BlendChannel(AChannel: Byte): Byte;
  begin
    Result := (AChannel * 86 + Target * 14 + 50) div 100;
  end;

begin
  AFill := ColorToRGB(AFill);
  if ModernContrastColor(AFill) = clWhite then
    Target := 255
  else
    Target := 0;
  Result := RGBToColor(BlendChannel(Red(AFill)), BlendChannel(Green(AFill)),
    BlendChannel(Blue(AFill)));
end;

function MirrorRectInBounds(const ARect, ABounds: TRect): TRect;
begin
  Result := Rect(
    ABounds.Left + (ABounds.Right - ARect.Right),
    ARect.Top,
    ABounds.Left + (ABounds.Right - ARect.Left),
    ARect.Bottom
  );
end;

function SanitizeNonNegative(AValue: Double): Double;
begin
  if IsNan(AValue) or IsInfinite(AValue) or (AValue < 0) then
    Result := 0
  else
    Result := AValue;
end;

procedure ComputeGaugeLayout(Gauge: TModernSegmentedGauge; ACanvas: TCanvas;
  AWidth, AHeight: Integer; out Layout: TGaugeLayout);
var
  Total, EffMax, ExactW, BestFrac: Double;
  BarW, BarH, UsedW, EffSep, FillBudget, Allocated, MinEach: Integer;
  PosCount, I, K, CurX, CurY, BestIdx, RemStart, MaxW: Integer;
  DotSize, DotGap, ItemGap, RowGap, Gap, StartY, RowH, LineH, ItemW, ActualW: Integer;
  DotTop, TextL, LegendCount: Integer;
  PositiveIndices, Widths: array of Integer;
  Fractions: array of Double;
  TextSz: TSize;
  FullBounds: TRect;
  RTL: Boolean;
begin
  Layout.BarRect := Rect(0, 0, 0, 0);
  Layout.RemainingRect := Rect(0, 0, 0, 0);
  Layout.BarSegments := nil;
  Layout.LegendItems := nil;
  Layout.LegendHeight := 0;

  if (AWidth <= 0) or (AHeight <= 0) then
    Exit;

  RTL := Gauge.UseRightToLeftAlignment;
  BarW := AWidth;
  if Gauge.ShowLegend then
    BarH := Min(AHeight, Max(1, Gauge.Scale96ToForm(Gauge.BarHeight)))
  else
    BarH := AHeight;
  Layout.BarRect := Rect(0, 0, BarW, BarH);

  Total := Gauge.TotalValue;
  EffMax := Gauge.EffectiveMaxValue(Total);

  PosCount := 0;
  SetLength(PositiveIndices, Gauge.Segments.Count);
  for I := 0 to Gauge.Segments.Count - 1 do
    if Gauge.Segments[I].Value > 0 then
    begin
      PositiveIndices[PosCount] := I;
      Inc(PosCount);
    end;
  SetLength(PositiveIndices, PosCount);

  if (PosCount = 0) or (EffMax <= 0) then
    Layout.RemainingRect := Layout.BarRect
  else
  begin
    if Total >= EffMax then
      UsedW := BarW
    else
      UsedW := EnsureRange(Round(BarW * (Total / EffMax)), 0, BarW);
    if (Total > 0) and (UsedW = 0) then
      UsedW := 1;

    EffSep := 0;
    if Gauge.SegmentSpacing > 0 then
      EffSep := Max(1, Gauge.Scale96ToForm(Gauge.SegmentSpacing));
    if (PosCount > 1) and (Int64(EffSep) * (PosCount - 1) >= UsedW) then
      EffSep := 0;

    FillBudget := UsedW - EffSep * (PosCount - 1);
    SetLength(Widths, PosCount);
    SetLength(Fractions, PosCount);
    MinEach := 0;
    if FillBudget >= PosCount then
      MinEach := 1;

    Allocated := 0;
    for K := 0 to PosCount - 1 do
    begin
      ExactW := FillBudget * (Gauge.Segments[PositiveIndices[K]].Value / Total);
      Widths[K] := Max(MinEach, Floor(ExactW));
      Fractions[K] := ExactW - Floor(ExactW);
      Inc(Allocated, Widths[K]);
    end;

    // Distribute rounding remainder to segments with largest fractional parts.
    while Allocated < FillBudget do
    begin
      BestIdx := -1;
      BestFrac := -1.0;
      for K := 0 to PosCount - 1 do
        if Fractions[K] > BestFrac then
        begin
          BestFrac := Fractions[K];
          BestIdx := K;
        end;
      if BestIdx < 0 then
        Break;
      Inc(Widths[BestIdx]);
      Fractions[BestIdx] := -1.0;
      Inc(Allocated);
    end;

    // Trim surplus pixels when tiny segments were guaranteed minimum 1px width.
    while Allocated > FillBudget do
    begin
      BestIdx := -1;
      MaxW := MinEach;
      for K := 0 to PosCount - 1 do
        if Widths[K] > MaxW then
        begin
          MaxW := Widths[K];
          BestIdx := K;
        end;
      if BestIdx < 0 then
        Break;
      Dec(Widths[BestIdx]);
      Dec(Allocated);
    end;

    SetLength(Layout.BarSegments, PosCount);
    CurX := Layout.BarRect.Left;
    K := 0;
    for I := 0 to PosCount - 1 do
    begin
      if Widths[I] > 0 then
      begin
        Layout.BarSegments[K].SegmentIndex := PositiveIndices[I];
        Layout.BarSegments[K].Rect := Rect(CurX, Layout.BarRect.Top,
          CurX + Widths[I], Layout.BarRect.Bottom);
        Inc(CurX, Widths[I] + EffSep);
        Inc(K);
      end;
    end;
    SetLength(Layout.BarSegments, K);

    RemStart := Layout.BarRect.Left + UsedW;
    if RemStart < Layout.BarRect.Right then
    begin
      if (EffSep > 0) and (Layout.BarRect.Right - RemStart > EffSep) then
        Inc(RemStart, EffSep);
      Layout.RemainingRect := Rect(RemStart, Layout.BarRect.Top,
        Layout.BarRect.Right, Layout.BarRect.Bottom);
    end;

    if RTL then
    begin
      for K := 0 to High(Layout.BarSegments) do
        Layout.BarSegments[K].Rect := MirrorRectInBounds(Layout.BarSegments[K].Rect,
          Layout.BarRect);
      if Layout.RemainingRect.Right > Layout.RemainingRect.Left then
        Layout.RemainingRect := MirrorRectInBounds(Layout.RemainingRect, Layout.BarRect);
    end;
  end;

  if not Gauge.ShowLegend then
    Exit;

  Gap := Gauge.Scale96ToForm(8);
  DotSize := Max(6, Gauge.Scale96ToForm(10));
  DotGap := Max(2, Gauge.Scale96ToForm(6));
  ItemGap := Max(4, Gauge.Scale96ToForm(16));
  RowGap := Max(2, Gauge.Scale96ToForm(4));
  StartY := Layout.BarRect.Bottom + Gap;
  CurX := 0;
  CurY := StartY;
  RowH := 0;
  LegendCount := 0;
  FullBounds := Rect(0, 0, AWidth, AHeight);
  SetLength(Layout.LegendItems, Gauge.Segments.Count);

  for I := 0 to Gauge.Segments.Count - 1 do
  begin
    if (not Gauge.Segments[I].ShowInLegend) or (Gauge.Segments[I].Caption = '') then
      Continue;
    if ACanvas <> nil then
      TextSz := ACanvas.TextExtent(Gauge.Segments[I].Caption)
    else
      TextSz := Size(Length(Gauge.Segments[I].Caption) * Gauge.Scale96ToForm(7),
        Max(DotSize, Gauge.Scale96ToForm(14)));
    LineH := Max(DotSize, TextSz.cy);
    ItemW := DotSize + DotGap + TextSz.cx;
    if (CurX > 0) and (CurX + ItemW > AWidth) then
    begin
      CurX := 0;
      Inc(CurY, RowH + RowGap);
      RowH := 0;
    end;
    ActualW := ItemW;
    if CurX + ActualW > AWidth then
      ActualW := Max(DotSize, AWidth - CurX);
    DotTop := CurY + (LineH - DotSize) div 2;
    TextL := CurX + DotSize + DotGap;

    Layout.LegendItems[LegendCount].SegmentIndex := I;
    Layout.LegendItems[LegendCount].DotRect := Bounds(CurX, DotTop, DotSize, DotSize);
    Layout.LegendItems[LegendCount].TextRect := Rect(TextL, CurY,
      Max(TextL, CurX + ActualW), CurY + LineH);
    Layout.LegendItems[LegendCount].ItemRect := Rect(CurX, CurY,
      CurX + ActualW, CurY + LineH);

    if RTL then
    begin
      Layout.LegendItems[LegendCount].DotRect :=
        MirrorRectInBounds(Layout.LegendItems[LegendCount].DotRect, FullBounds);
      Layout.LegendItems[LegendCount].TextRect :=
        MirrorRectInBounds(Layout.LegendItems[LegendCount].TextRect, FullBounds);
      Layout.LegendItems[LegendCount].ItemRect :=
        MirrorRectInBounds(Layout.LegendItems[LegendCount].ItemRect, FullBounds);
    end;

    Inc(LegendCount);
    RowH := Max(RowH, LineH);
    Inc(CurX, ActualW + ItemGap);
  end;

  SetLength(Layout.LegendItems, LegendCount);
  if LegendCount > 0 then
    Layout.LegendHeight := (CurY + RowH) - StartY;
end;

{ TModernGaugeSegment }

constructor TModernGaugeSegment.Create(ACollection: TCollection);
begin
  FColor := clDefault;
  FShowInLegend := True;
  inherited Create(ACollection);
end;

procedure TModernGaugeSegment.Assign(Source: TPersistent);
var
  Item: TModernGaugeSegment;
begin
  if Source is TModernGaugeSegment then
  begin
    Item := TModernGaugeSegment(Source);
    FCaption := Item.Caption;
    FValue := Item.Value;
    FColor := Item.Color;
    FHint := Item.Hint;
    FShowInLegend := Item.ShowInLegend;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;

function TModernGaugeSegment.GetDisplayName: string;
begin
  if FCaption <> '' then
    Result := FCaption
  else
    Result := inherited GetDisplayName;
end;

function TModernGaugeSegment.StoreValue: Boolean;
begin
  Result := FValue <> 0;
end;

procedure TModernGaugeSegment.SetCaption(const AValue: string);
begin
  if FCaption = AValue then
    Exit;
  FCaption := AValue;
  Changed(False);
end;

procedure TModernGaugeSegment.SetValue(AValue: Double);
begin
  AValue := SanitizeNonNegative(AValue);
  if FValue = AValue then
    Exit;
  FValue := AValue;
  Changed(False);
end;

procedure TModernGaugeSegment.SetColor(AValue: TColor);
begin
  if FColor = AValue then
    Exit;
  FColor := AValue;
  Changed(False);
end;

procedure TModernGaugeSegment.SetHint(const AValue: string);
begin
  if FHint = AValue then
    Exit;
  FHint := AValue;
  Changed(False);
end;

procedure TModernGaugeSegment.SetShowInLegend(AValue: Boolean);
begin
  if FShowInLegend = AValue then
    Exit;
  FShowInLegend := AValue;
  Changed(False);
end;

{ TModernGaugeSegments }

constructor TModernGaugeSegments.Create(AOwner: TModernSegmentedGauge);
begin
  inherited Create(AOwner, TModernGaugeSegment);
end;

function TModernGaugeSegments.GetItem(Index: Integer): TModernGaugeSegment;
begin
  Result := TModernGaugeSegment(inherited Items[Index]);
end;

procedure TModernGaugeSegments.SetItem(Index: Integer; Value: TModernGaugeSegment);
begin
  inherited Items[Index] := Value;
end;

function TModernGaugeSegments.Add: TModernGaugeSegment;
begin
  Result := TModernGaugeSegment(inherited Add);
end;

function TModernGaugeSegments.AddSegment(const ACaption: string; AValue: Double;
  AColor: TColor; const AHint: string): TModernGaugeSegment;
begin
  BeginUpdate;
  try
    Result := Add;
    Result.Caption := ACaption;
    Result.Value := AValue;
    Result.Color := AColor;
    Result.Hint := AHint;
  finally
    EndUpdate;
  end;
end;

procedure TModernGaugeSegments.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if GetOwner is TModernSegmentedGauge then
    TModernSegmentedGauge(GetOwner).SegmentsChanged;
end;

{ TModernSegmentedGauge }

class function TModernSegmentedGauge.GetControlClassDefaultSize: TSize;
begin
  Result := Size(320, 44);
end;

constructor TModernSegmentedGauge.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSegments := TModernGaugeSegments.Create(Self);
  FMax := DefaultMaxValue;
  FTrackColor := clBtnShadow;
  FBarHeight := 20;
  FCornerRadius := 4;
  FSegmentSpacing := 1;
  FShowLegend := True;
  FShowSegmentHints := True;
  FShowRemainingCaption := False;
  FHotIndex := -1;
  FPressedIndex := -1;
  ParentShowHint := False;
  ShowHint := True;
  AccessibleRole := larProgressIndicator;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

destructor TModernSegmentedGauge.Destroy;
begin
  FreeAndNil(FSegments);
  inherited Destroy;
end;

procedure TModernSegmentedGauge.BeginUpdate;
begin
  Inc(FUpdateCount);
  FSegments.BeginUpdate;
end;

procedure TModernSegmentedGauge.EndUpdate;
begin
  if FUpdateCount = 0 then
    Exit;
  Dec(FUpdateCount);
  try
    FSegments.EndUpdate;
  finally
    if (FUpdateCount = 0) and FUpdatePending then
    begin
      FUpdatePending := False;
      ContentChanged;
    end;
  end;
end;

function TModernSegmentedGauge.StoreMax: Boolean;
begin
  Result := FMax <> DefaultMaxValue;
end;

function TModernSegmentedGauge.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernSegmentedGauge.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

procedure TModernSegmentedGauge.SetSegments(Value: TModernGaugeSegments);
begin
  if (Value <> nil) and (Value <> FSegments) then
    FSegments.Assign(Value);
end;

procedure TModernSegmentedGauge.SetMax(Value: Double);
begin
  Value := SanitizeNonNegative(Value);
  if FMax = Value then
    Exit;
  FMax := Value;
  ContentChanged;
end;

procedure TModernSegmentedGauge.SetTrackColor(Value: TColor);
begin
  if FTrackColor = Value then
    Exit;
  FTrackColor := Value;
  Invalidate;
end;

procedure TModernSegmentedGauge.SetBarHeight(Value: Integer);
begin
  Value := Math.Max(1, Value);
  if FBarHeight = Value then
    Exit;
  FBarHeight := Value;
  ContentChanged;
end;

procedure TModernSegmentedGauge.SetCornerRadius(Value: Integer);
begin
  Value := Math.Max(0, Value);
  if FCornerRadius = Value then
    Exit;
  FCornerRadius := Value;
  Invalidate;
end;

procedure TModernSegmentedGauge.SetSegmentSpacing(Value: Integer);
begin
  Value := Math.Max(0, Value);
  if FSegmentSpacing = Value then
    Exit;
  FSegmentSpacing := Value;
  Invalidate;
end;

procedure TModernSegmentedGauge.SetShowLegend(Value: Boolean);
begin
  if FShowLegend = Value then
    Exit;
  FShowLegend := Value;
  ContentChanged;
end;

procedure TModernSegmentedGauge.SetShowSegmentHints(Value: Boolean);
begin
  if FShowSegmentHints = Value then
    Exit;
  FShowSegmentHints := Value;
end;

procedure TModernSegmentedGauge.SetShowRemainingCaption(Value: Boolean);
begin
  if FShowRemainingCaption = Value then
    Exit;
  FShowRemainingCaption := Value;
  Invalidate;
end;

procedure TModernSegmentedGauge.SetRemainingCaption(const Value: string);
begin
  if FRemainingCaption = Value then
    Exit;
  FRemainingCaption := Value;
  Invalidate;
end;

procedure TModernSegmentedGauge.SetDisplayFormat(const Value: string);
begin
  if FDisplayFormat = Value then
    Exit;
  if Value <> '' then
    Format(Value, [0.0]);
  FDisplayFormat := Value;
  Invalidate;
end;

function TModernSegmentedGauge.GetTotalValue: Double;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FSegments.Count - 1 do
    Result := Result + FSegments[I].Value;
end;

function TModernSegmentedGauge.EffectiveMaxValue(ATotal: Double): Double;
begin
  if FMax > 0 then
    Result := Math.Max(FMax, ATotal)
  else
    Result := ATotal;
end;

function TModernSegmentedGauge.GetRemainingValue: Double;
var
  Total, EffMax: Double;
begin
  Total := GetTotalValue;
  EffMax := EffectiveMaxValue(Total);
  Result := Math.Max(0.0, EffMax - Total);
end;

function TModernSegmentedGauge.FormatValue(AValue: Double): string;
begin
  if FDisplayFormat = '' then
    Result := FormatFloat('0.##', AValue)
  else
    Result := Format(FDisplayFormat, [AValue]);
end;

function TModernSegmentedGauge.EffectiveSegmentColor(Index: Integer): TColor;
begin
  if (Index < 0) or (Index >= FSegments.Count) then
    Exit(clNone);
  Result := FSegments[Index].Color;
  if Result = clDefault then
    Result := DefaultSegmentPalette[Index mod DefaultPaletteCount];
end;

function TModernSegmentedGauge.SegmentHintText(Index: Integer): string;
var
  Seg: TModernGaugeSegment;
  EffMax, Percent: Double;
  ValueText: string;
begin
  if (Index < 0) or (Index >= FSegments.Count) then
    Exit('');
  Seg := FSegments[Index];
  if Seg.Hint <> '' then
    Exit(Seg.Hint);
  EffMax := EffectiveMaxValue(GetTotalValue);
  ValueText := FormatValue(Seg.Value);
  if EffMax > 0 then
  begin
    Percent := (Seg.Value / EffMax) * 100.0;
    if Seg.Caption <> '' then
      Result := Format('%s: %s (%.1f%%)', [Seg.Caption, ValueText, Percent])
    else
      Result := Format('%s (%.1f%%)', [ValueText, Percent]);
  end
  else
  if Seg.Caption <> '' then
    Result := Format('%s: %s', [Seg.Caption, ValueText])
  else
    Result := ValueText;
end;

procedure TModernSegmentedGauge.SegmentsChanged;
begin
  FHotIndex := -1;
  FPressedIndex := -1;
  ContentChanged;
end;

procedure TModernSegmentedGauge.ContentChanged;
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

procedure TModernSegmentedGauge.SetHotIndex(Value: Integer);
begin
  if FHotIndex = Value then
    Exit;
  FHotIndex := Value;
  Invalidate;
end;

procedure TModernSegmentedGauge.Loaded;
begin
  inherited Loaded;
  ContentChanged;
end;

procedure TModernSegmentedGauge.CalculatePreferredSize(
  var PreferredWidth, PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  Layout: TGaugeLayout;
  MeasuringCanvas: TCanvas;
  DC: HDC;
  LayoutWidth, BarH: Integer;
begin
  BarH := Math.Max(1, Scale96ToForm(FBarHeight));
  PreferredWidth := 0;
  PreferredHeight := BarH;
  if not FShowLegend then
    Exit;

  LayoutWidth := Width;
  if LayoutWidth <= 0 then
    LayoutWidth := Math.Max(1, Scale96ToForm(GetControlClassDefaultSize.CX));

  DC := GetDC(0);
  if DC <> 0 then
  try
    MeasuringCanvas := TCanvas.Create;
    try
      MeasuringCanvas.Handle := DC;
      MeasuringCanvas.Font.Assign(Font);
      ComputeGaugeLayout(Self, MeasuringCanvas, LayoutWidth, BarH, Layout);
    finally
      MeasuringCanvas.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end
  else
    ComputeGaugeLayout(Self, nil, LayoutWidth, BarH, Layout);

  if Layout.LegendHeight > 0 then
    PreferredHeight := BarH + Scale96ToForm(8) + Layout.LegendHeight;
end;

procedure TModernSegmentedGauge.DoAutoSize;
var
  PreferredWidth, PreferredHeight: Integer;
begin
  GetPreferredSize(PreferredWidth, PreferredHeight);
  if not HeightIsAnchored then
    SetBoundsKeepBase(Left, Top, Width, PreferredHeight);
end;

procedure TModernSegmentedGauge.Resize;
begin
  inherited Resize;
  if AutoSize and FShowLegend and not FAdjustingHeight and
    not (csLoading in ComponentState) and (Width <> FLastLayoutWidth) then
  begin
    FLastLayoutWidth := Width;
    FAdjustingHeight := True;
    try
      InvalidatePreferredSize;
      AdjustSize;
    finally
      FAdjustingHeight := False;
    end;
  end;
end;

function TModernSegmentedGauge.SegmentAt(X, Y: Integer): Integer;
var
  Layout: TGaugeLayout;
  K: Integer;
  Pt: TPoint;
begin
  Result := -1;
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  ComputeGaugeLayout(Self, nil, ClientWidth, ClientHeight, Layout);
  Pt := Point(X, Y);
  for K := 0 to High(Layout.BarSegments) do
    if PtInRect(Layout.BarSegments[K].Rect, Pt) then
      Exit(Layout.BarSegments[K].SegmentIndex);
end;

function TModernSegmentedGauge.LegendSegmentAt(X, Y: Integer): Integer;
var
  Layout: TGaugeLayout;
  MeasuringCanvas: TCanvas;
  DC: HDC;
  K: Integer;
  Pt: TPoint;
begin
  Result := -1;
  if (not FShowLegend) or (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  DC := GetDC(0);
  if DC <> 0 then
  try
    MeasuringCanvas := TCanvas.Create;
    try
      MeasuringCanvas.Handle := DC;
      MeasuringCanvas.Font.Assign(Font);
      ComputeGaugeLayout(Self, MeasuringCanvas, ClientWidth, ClientHeight, Layout);
    finally
      MeasuringCanvas.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end
  else
    ComputeGaugeLayout(Self, nil, ClientWidth, ClientHeight, Layout);

  Pt := Point(X, Y);
  for K := 0 to High(Layout.LegendItems) do
    if PtInRect(Layout.LegendItems[K].ItemRect, Pt) then
      Exit(Layout.LegendItems[K].SegmentIndex);
end;

function TModernSegmentedGauge.SegmentAreaAt(X, Y: Integer; out Area: TRect): Integer;
var
  Layout: TGaugeLayout;
  MeasuringCanvas: TCanvas;
  DC: HDC;
  K: Integer;
  Pt: TPoint;
begin
  Result := -1;
  Area := Rect(0, 0, 0, 0);
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;

  if FShowLegend then
  begin
    DC := GetDC(0);
    if DC <> 0 then
    try
      MeasuringCanvas := TCanvas.Create;
      try
        MeasuringCanvas.Handle := DC;
        MeasuringCanvas.Font.Assign(Font);
        ComputeGaugeLayout(Self, MeasuringCanvas, ClientWidth, ClientHeight, Layout);
      finally
        MeasuringCanvas.Free;
      end;
    finally
      ReleaseDC(0, DC);
    end
    else
      ComputeGaugeLayout(Self, nil, ClientWidth, ClientHeight, Layout);
  end
  else
    ComputeGaugeLayout(Self, nil, ClientWidth, ClientHeight, Layout);

  Pt := Point(X, Y);
  for K := 0 to High(Layout.BarSegments) do
    if PtInRect(Layout.BarSegments[K].Rect, Pt) then
    begin
      Area := Layout.BarSegments[K].Rect;
      Exit(Layout.BarSegments[K].SegmentIndex);
    end;

  for K := 0 to High(Layout.LegendItems) do
    if PtInRect(Layout.LegendItems[K].ItemRect, Pt) then
    begin
      Area := Layout.LegendItems[K].ItemRect;
      Exit(Layout.LegendItems[K].SegmentIndex);
    end;
end;

procedure TModernSegmentedGauge.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Area: TRect;
  PrevIndex, NewIndex: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  PrevIndex := FHotIndex;
  if IsEnabled then
    NewIndex := SegmentAreaAt(X, Y, Area)
  else
    NewIndex := -1;
  SetHotIndex(NewIndex);

  if (Parent = nil) or not Parent.HandleAllocated or not ShowHint or
    (Application = nil) or not Application.ShowHint or
    (Shift * [ssLeft, ssRight, ssMiddle] <> []) or
    (ComponentState * [csDesigning, csDestroying, csLoading] <> []) then
    Exit;

  // Trigger Application.ActivateHint explicitly because the Cocoa widgetset
  // cancels pending hints on mouse move instead of calling DoOnMouseMove.
  if FShowSegmentHints then
  begin
    if NewIndex >= 0 then
      Application.ActivateHint(ClientToScreen(Point(X, Y)), PrevIndex = NewIndex)
    else
    if PrevIndex >= 0 then
    begin
      if Hint <> '' then
        Application.ActivateHint(ClientToScreen(Point(X, Y)), False)
      else
        Application.CancelHint;
    end
    else
    if Hint <> '' then
      Application.ActivateHint(ClientToScreen(Point(X, Y)), True);
  end
  else
  if Hint <> '' then
    Application.ActivateHint(ClientToScreen(Point(X, Y)), True);
end;

procedure TModernSegmentedGauge.MouseDown(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Area: TRect;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) and IsEnabled then
    FPressedIndex := SegmentAreaAt(X, Y, Area)
  else
    FPressedIndex := -1;
end;

procedure TModernSegmentedGauge.MouseUp(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Area: TRect;
  ReleasedIndex: Integer;
begin
  inherited MouseUp(Button, Shift, X, Y);
  if (Button = mbLeft) and IsEnabled and (FPressedIndex >= 0) then
  begin
    ReleasedIndex := SegmentAreaAt(X, Y, Area);
    if (ReleasedIndex = FPressedIndex) and (ReleasedIndex < FSegments.Count) and
      Assigned(FOnSegmentClick) then
      FOnSegmentClick(Self, FSegments[ReleasedIndex]);
  end;
  FPressedIndex := -1;
end;

procedure TModernSegmentedGauge.MouseLeave;
begin
  inherited MouseLeave;
  FPressedIndex := -1;
  SetHotIndex(-1);
end;

procedure TModernSegmentedGauge.CMHintShow(var Message: TCMHintShow);
var
  Index: Integer;
  Area: TRect;
  Tip: string;
  Segment: TModernGaugeSegment;
begin
  if FShowSegmentHints then
  begin
    Index := SegmentAreaAt(Message.HintInfo^.CursorPos.X,
      Message.HintInfo^.CursorPos.Y, Area);
    if (Index >= 0) and (Index < FSegments.Count) then
    begin
      Segment := FSegments[Index];
      Tip := SegmentHintText(Index);
      if Assigned(FOnSegmentHint) then
        FOnSegmentHint(Self, Segment, Tip);
      Message.HintInfo^.HintStr := Tip;
      Message.HintInfo^.CursorRect := Area;
      if Tip <> '' then
        Message.Result := 0;
    end
    else
      Message.HintInfo^.CursorRect := Types.Bounds(Message.HintInfo^.CursorPos.X,
        Message.HintInfo^.CursorPos.Y, 1, 1);
  end;
  inherited CMHintShow(TLMessage(Message));
end;

procedure TModernSegmentedGauge.Paint;
var
  Palette: TModernTheme;
  TrackInk, SegInk, LegendInk, RemInk: TColor;
  Layout: TGaugeLayout;
  Radius, CornerPixels, BarW, BarH, K, SegIdx, Pad: Integer;
  CanvasScale: Double;
  RemText: string;
  TextSz: TSize;
  Style: TTextStyle;
  TrackFP: TFPColor;
  SegFPs: array of TFPColor;

  function BarColorAt(SampleX: Double; out SampleColor: TFPColor): Boolean;
  var
    I: Integer;
  begin
    for I := 0 to High(Layout.BarSegments) do
      if (SampleX >= Layout.BarSegments[I].Rect.Left) and
         (SampleX < Layout.BarSegments[I].Rect.Right) then
      begin
        SampleColor := SegFPs[I];
        Exit(True);
      end;
    if (Layout.RemainingRect.Right > Layout.RemainingRect.Left) and
       (SampleX >= Layout.RemainingRect.Left) and
       (SampleX < Layout.RemainingRect.Right) then
    begin
      SampleColor := TrackFP;
      Exit(True);
    end;
    SampleColor := colTransparent;
    Result := False;
  end;

  procedure FillBarPart(const R: TRect; AColor: TColor);
  var
    ClipR: TRect;
  begin
    if (R.Right <= R.Left) or (R.Bottom <= R.Top) then
      Exit;
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := AColor;
    if Radius <= 0 then
    begin
      Canvas.FillRect(R);
      Exit;
    end;
    // Fill only the three non-corner interior strips of BarRect so the four
    // rounded corners can be alpha-composited cleanly over any parent surface.
    if IntersectRect(ClipR, R, Rect(Layout.BarRect.Left + Radius, Layout.BarRect.Top,
      Layout.BarRect.Right - Radius, Layout.BarRect.Bottom)) then
      Canvas.FillRect(ClipR);
    if IntersectRect(ClipR, R, Rect(Layout.BarRect.Left, Layout.BarRect.Top + Radius,
      Layout.BarRect.Left + Radius, Layout.BarRect.Bottom - Radius)) then
      Canvas.FillRect(ClipR);
    if IntersectRect(ClipR, R, Rect(Layout.BarRect.Right - Radius, Layout.BarRect.Top + Radius,
      Layout.BarRect.Right, Layout.BarRect.Bottom - Radius)) then
      Canvas.FillRect(ClipR);
  end;

  procedure DrawRoundedCorner(OriginX, OriginY, CenterX, CenterY: Integer);
  var
    Image: TLazIntfImage;
    Bitmap: TBitmap;
    X, Y, SX, SY, Coverage: Integer;
    Step, SampleX, SampleY, DX, DY, RadiusSq: Double;
    SumR, SumG, SumB: Int64;
    SampleColor, Pixel: TFPColor;
  begin
    Step := Radius / CornerPixels;
    RadiusSq := Sqr(Double(Radius));
    Image := CreateCornerImage(CornerPixels, CornerPixels);
    try
      for Y := 0 to CornerPixels - 1 do
        for X := 0 to CornerPixels - 1 do
        begin
          SumR := 0;
          SumG := 0;
          SumB := 0;
          Coverage := 0;
          for SY := 0 to SamplesPerAxis - 1 do
            for SX := 0 to SamplesPerAxis - 1 do
            begin
              SampleX := OriginX + (X + (SX + 0.5) / SamplesPerAxis) * Step;
              SampleY := OriginY + (Y + (SY + 0.5) / SamplesPerAxis) * Step;
              DX := SampleX - CenterX;
              DY := SampleY - CenterY;
              if (Sqr(DX) + Sqr(DY) <= RadiusSq) and BarColorAt(SampleX, SampleColor) then
              begin
                Inc(SumR, SampleColor.Red);
                Inc(SumG, SampleColor.Green);
                Inc(SumB, SampleColor.Blue);
                Inc(Coverage);
              end;
            end;
          if Coverage = 0 then
            Pixel := colTransparent
          else
          begin
            Pixel.Red := (SumR + Coverage div 2) div Coverage;
            Pixel.Green := (SumG + Coverage div 2) div Coverage;
            Pixel.Blue := (SumB + Coverage div 2) div Coverage;
            Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
          end;
          Image.Colors[X, Y] := Pixel;
        end;
      Bitmap := TBitmap.Create;
      try
        Bitmap.LoadFromIntfImage(Image);
        if CornerPixels = Radius then
          Canvas.Draw(OriginX, OriginY, Bitmap)
        else
          Canvas.StretchDraw(Bounds(OriginX, OriginY, Radius, Radius), Bitmap);
      finally
        Bitmap.Free;
      end;
    finally
      Image.Free;
    end;
  end;

begin
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;

  Canvas.Font.Assign(Font);
  ComputeGaugeLayout(Self, Canvas, ClientWidth, ClientHeight, Layout);

  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  TrackInk := FTrackColor;
  if Palette <> nil then
    TrackInk := Palette.EffectiveButtonColor;

  BarW := Layout.BarRect.Right - Layout.BarRect.Left;
  BarH := Layout.BarRect.Bottom - Layout.BarRect.Top;
  CanvasScale := Math.Max(1.0, GetCanvasScaleFactor);

  if (BarW > 0) and (BarH > 0) then
  begin
    Radius := Round(Math.Min(Math.Min(BarW, BarH) div 2,
      FCornerRadius * (Scale96ToForm(96) / 96)));

    if (Layout.RemainingRect.Right > Layout.RemainingRect.Left) then
      FillBarPart(Layout.RemainingRect, TrackInk);

    SetLength(SegFPs, Length(Layout.BarSegments));
    for K := 0 to High(Layout.BarSegments) do
    begin
      SegIdx := Layout.BarSegments[K].SegmentIndex;
      SegInk := EffectiveSegmentColor(SegIdx);
      if IsEnabled and (SegIdx = FHotIndex) then
        SegInk := HoverShadeColor(SegInk);
      SegFPs[K] := TColorToFPColor(ColorToRGB(SegInk));
      FillBarPart(Layout.BarSegments[K].Rect, SegInk);
    end;

    if Radius > 0 then
    begin
      TrackFP := TColorToFPColor(ColorToRGB(TrackInk));
      CornerPixels := Math.Max(Radius, Round(Radius * CanvasScale));
      DrawRoundedCorner(Layout.BarRect.Left, Layout.BarRect.Top,
        Layout.BarRect.Left + Radius, Layout.BarRect.Top + Radius);
      DrawRoundedCorner(Layout.BarRect.Right - Radius, Layout.BarRect.Top,
        Layout.BarRect.Right - Radius, Layout.BarRect.Top + Radius);
      DrawRoundedCorner(Layout.BarRect.Left, Layout.BarRect.Bottom - Radius,
        Layout.BarRect.Left + Radius, Layout.BarRect.Bottom - Radius);
      DrawRoundedCorner(Layout.BarRect.Right - Radius, Layout.BarRect.Bottom - Radius,
        Layout.BarRect.Right - Radius, Layout.BarRect.Bottom - Radius);
    end;

    if FShowRemainingCaption and
       (Layout.RemainingRect.Right > Layout.RemainingRect.Left) then
    begin
      if FRemainingCaption <> '' then
        RemText := FRemainingCaption
      else
        RemText := FormatValue(RemainingValue);
      if RemText <> '' then
      begin
        Canvas.Font.Assign(Font);
        RemInk := ModernContrastColor(TrackInk);
        Canvas.Font.Color := RemInk;
        TextSz := Canvas.TextExtent(RemText);
        Pad := Math.Max(Radius, Scale96ToForm(6));
        if (Layout.RemainingRect.Right - Layout.RemainingRect.Left) >=
           (TextSz.cx + 2 * Pad) then
        begin
          Style := Canvas.TextStyle;
          Style.Alignment := taCenter;
          Style.Layout := tlCenter;
          Style.SingleLine := True;
          Style.Clipping := True;
          Style.ShowPrefix := False;
          Style.Opaque := False;
          Canvas.Brush.Style := bsClear;
          Canvas.TextRect(Layout.RemainingRect, Layout.RemainingRect.Left,
            Layout.RemainingRect.Top, RemText, Style);
        end;
      end;
    end;
  end;

  if FShowLegend and (Length(Layout.LegendItems) > 0) then
  begin
    Canvas.Font.Assign(Font);
    if Palette <> nil then
      LegendInk := Palette.TextColor
    else
      LegendInk := Font.Color;

    Style := Canvas.TextStyle;
    if UseRightToLeftAlignment then
      Style.Alignment := taRightJustify
    else
      Style.Alignment := taLeftJustify;
    Style.Layout := tlCenter;
    Style.SingleLine := True;
    Style.Clipping := True;
    Style.EndEllipsis := True;
    Style.ShowPrefix := False;
    Style.Opaque := False;

    for K := 0 to High(Layout.LegendItems) do
    begin
      if Layout.LegendItems[K].ItemRect.Top >= ClientHeight then
        Break;
      SegIdx := Layout.LegendItems[K].SegmentIndex;
      SegInk := EffectiveSegmentColor(SegIdx);
      if IsEnabled and (SegIdx = FHotIndex) then
        SegInk := HoverShadeColor(SegInk);

      DrawModernCircle(Canvas, Layout.LegendItems[K].DotRect, 0, clNone,
        SegInk, clNone, 0, 0, CanvasScale);

      if Palette <> nil then
      begin
        if IsEnabled and (SegIdx = FHotIndex) then
          Canvas.Font.Color := Palette.TextColor
        else
          Canvas.Font.Color := Palette.MutedTextColor;
      end
      else
        Canvas.Font.Color := LegendInk;

      Canvas.Brush.Style := bsClear;
      Canvas.TextRect(Layout.LegendItems[K].TextRect,
        Layout.LegendItems[K].TextRect.Left,
        Layout.LegendItems[K].TextRect.Top,
        FSegments[SegIdx].Caption, Style);
    end;
  end;
end;

end.
