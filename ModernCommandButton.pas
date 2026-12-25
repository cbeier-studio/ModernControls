unit ModernCommandButton;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Controls, Graphics, Buttons, ModernBitButton;

type
  TModernCommandButton = class(TModernBitButton)
  private
    FDescription: TCaption;
    FDescriptionFont: TFont;
    FCustomDescriptionFont: Boolean;
    FDescriptionWordWrap: Boolean;
    FSelectable: Boolean;
    FSelected: Boolean;
    FShowChevron: Boolean;
    function ChevronWidth: Integer;
    function MeasureDescription(ACanvas: TCanvas; AMaxWidth: Integer): TSize;
    procedure SetDescriptionFont(Value: TFont);
    procedure DescriptionFontChanged(Sender: TObject);
    function StoreDescriptionFont: Boolean;
    procedure SyncDescriptionFont;
    procedure ApplyDescriptionFont(ACanvas: TCanvas);
    procedure SetDescription(const Value: TCaption);
    procedure SetDescriptionWordWrap(Value: Boolean);
    procedure SetSelected(Value: Boolean);
    procedure SetShowChevron(Value: Boolean);
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure FontChanged(Sender: TObject); override;
    procedure ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double); override;
    function CurrentState: TButtonState; override;
    function MeasureCaption(ACanvas: TCanvas): TSize; override;
    function MeasureCaptionForWidth(ACanvas: TCanvas; AMaxWidth: Integer): TSize; override;
    procedure DrawCaption(const ARect: TRect; const AStyle: TTextStyle); override;
    procedure PaintContent(const ABounds: TRect; AState: TButtonState; AInk: TColor); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Click; override;
  published
    property Alignment default taLeftJustify;
    property Flat default True;
    property Spacing default 8;
    property Description: TCaption read FDescription write SetDescription;
    property DescriptionFont: TFont read FDescriptionFont write SetDescriptionFont
      stored StoreDescriptionFont;
    property DescriptionWordWrap: Boolean read FDescriptionWordWrap
      write SetDescriptionWordWrap default False;
    property Selectable: Boolean read FSelectable write FSelectable default False;
    property Selected: Boolean read FSelected write SetSelected default False;
    property ShowChevron: Boolean read FShowChevron write SetShowChevron default True;
  end;

implementation

uses
  Math, SysUtils, LCLIntf, LCLType, ModernButton;

constructor TModernCommandButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDescriptionFont := TFont.Create;
  SyncDescriptionFont;
  FShowChevron := True;
  Flat := True;
  Alignment := taLeftJustify;
  Spacing := 8;
end;

destructor TModernCommandButton.Destroy;
begin
  FreeAndNil(FDescriptionFont);
  inherited Destroy;
end;

procedure TModernCommandButton.SetDescriptionFont(Value: TFont);
begin
  if Value <> nil then FDescriptionFont.Assign(Value);
end;

procedure TModernCommandButton.DescriptionFontChanged(Sender: TObject);
begin
  FCustomDescriptionFont := True;
  UpdateContentMetrics;
end;

function TModernCommandButton.StoreDescriptionFont: Boolean;
begin
  Result := FCustomDescriptionFont;
end;

procedure TModernCommandButton.SyncDescriptionFont;
begin
  if (FDescriptionFont = nil) or FCustomDescriptionFont then Exit;
  FDescriptionFont.OnChange := nil;
  try
    FDescriptionFont.Assign(Font);
    FDescriptionFont.Color := clDefault;
  finally
    FDescriptionFont.OnChange := @DescriptionFontChanged;
  end;
end;

procedure TModernCommandButton.FontChanged(Sender: TObject);
begin
  SyncDescriptionFont;
  inherited FontChanged(Sender);
end;

procedure TModernCommandButton.ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double);
begin
  inherited ScaleFontsPPI(AToPPI, AProportion);
  if (FDescriptionFont = nil) or not FCustomDescriptionFont then Exit;
  FDescriptionFont.OnChange := nil;
  try
    DoScaleFontPPI(FDescriptionFont, AToPPI, AProportion);
  finally
    FDescriptionFont.OnChange := @DescriptionFontChanged;
  end;
  UpdateContentMetrics;
end;

procedure TModernCommandButton.ApplyDescriptionFont(ACanvas: TCanvas);
var
  Ink: TColor;
begin
  if (FDescriptionFont = nil) or not FCustomDescriptionFont then Exit;
  Ink := ACanvas.Font.Color;
  ACanvas.Font.Assign(FDescriptionFont);
  if (FDescriptionFont.Color = clDefault) or not IsEnabled then
    ACanvas.Font.Color := Ink;
end;

class function TModernCommandButton.GetControlClassDefaultSize: TSize;
begin
  Result := Size(280, 60);
end;

procedure TModernCommandButton.SetDescription(const Value: TCaption);
begin
  if FDescription = Value then Exit;
  FDescription := Value;
  AccessibleDescription := Value;
  UpdateContentMetrics;
end;

procedure TModernCommandButton.SetDescriptionWordWrap(Value: Boolean);
begin
  if FDescriptionWordWrap = Value then Exit;
  FDescriptionWordWrap := Value;
  UpdateContentMetrics;
end;

procedure TModernCommandButton.SetSelected(Value: Boolean);
begin
  if FSelected = Value then Exit;
  FSelected := Value;
  Invalidate;
end;

procedure TModernCommandButton.SetShowChevron(Value: Boolean);
begin
  if FShowChevron = Value then Exit;
  FShowChevron := Value;
  UpdateContentMetrics;
end;

procedure TModernCommandButton.Click;
begin
  if not IsEnabled or (ComponentState * [csDesigning, csDestroying] <> []) then Exit;
  if Selectable then
    Selected := True;
  inherited Click;
end;

function TModernCommandButton.CurrentState: TButtonState;
begin
  Result := inherited CurrentState;
  if Selected and (Result in [bsUp, bsHot]) then
    Result := bsExclusive;
end;

function TModernCommandButton.ChevronWidth: Integer;
begin
  if ShowChevron then
    Result := ScaleMetric(26)
  else
    Result := 0;
end;

function TModernCommandButton.MeasureDescription(ACanvas: TCanvas;
  AMaxWidth: Integer): TSize;
var
  TextBounds: TRect;
  Flags, WrapWidth: Integer;
  SavedFont: TFont;
begin
  if not ShowCaption or (Description = '') then Exit(Size(0, 0));
  SavedFont := nil;
  if FCustomDescriptionFont then
  begin
    SavedFont := TFont.Create;
    SavedFont.Assign(ACanvas.Font);
  end;
  try
    ApplyDescriptionFont(ACanvas);
    Result := ACanvas.TextExtent(Description);
    if not DescriptionWordWrap then Exit;
    WrapWidth := Min(AMaxWidth, Max(1, Result.cx));
    if WrapWidth <= 0 then Exit(Size(0, 0));

    TextBounds := Rect(0, 0, WrapWidth, 0);
    Flags := DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX;
    if UseRightToLeftReading then Flags := Flags or DT_RTLREADING;
    DrawText(ACanvas.GetUpdatedHandle([csHandleValid, csFontValid]),
      PChar(FDescription), Length(FDescription), TextBounds, Flags);
    Result := Size(WrapWidth, TextBounds.Bottom);
  finally
    if SavedFont <> nil then
    begin
      ACanvas.Font.Assign(SavedFont);
      SavedFont.Free;
    end;
  end;
end;

function TModernCommandButton.MeasureCaption(ACanvas: TCanvas): TSize;
begin
  Result := MeasureCaptionForWidth(ACanvas, MaxInt);
end;

function TModernCommandButton.MeasureCaptionForWidth(ACanvas: TCanvas;
  AMaxWidth: Integer): TSize;
var
  SavedStyle: TFontStyles;
  DetailSize: TSize;
begin
  SavedStyle := ACanvas.Font.Style;
  ACanvas.Font.Style := SavedStyle + [fsBold];
  try
    Result := inherited MeasureCaption(ACanvas);
  finally
    ACanvas.Font.Style := SavedStyle;
  end;
  DetailSize := MeasureDescription(ACanvas, AMaxWidth);
  if DetailSize.cy = 0 then Exit;
  Result.cx := Max(Result.cx, DetailSize.cx);
  if Result.cy > 0 then
    Inc(Result.cy, ScaleMetric(2));
  Inc(Result.cy, DetailSize.cy);
end;

procedure TModernCommandButton.DrawCaption(const ARect: TRect; const AStyle: TTextStyle);
var
  SavedStyle: TFontStyles;
  Style: TTextStyle;
  TextRect: TRect;
  TitleHeight, DetailHeight, Gap, BlockTop: Integer;
begin
  SavedStyle := Canvas.Font.Style;
  DetailHeight := MeasureDescription(Canvas, ARect.Right - ARect.Left).cy;
  Gap := 0;
  Canvas.Font.Style := SavedStyle + [fsBold];
  try
    TitleHeight := inherited MeasureCaption(Canvas).cy;
    if (TitleHeight > 0) and (DetailHeight > 0) then Gap := ScaleMetric(2);
    BlockTop := ARect.Top + Max(0, (ARect.Bottom - ARect.Top -
      TitleHeight - Gap - DetailHeight) div 2);
    Style := AStyle;
    Style.Layout := tlTop;
    if TitleHeight > 0 then
    begin
      TextRect := Rect(ARect.Left, BlockTop, ARect.Right,
        Min(ARect.Bottom, BlockTop + TitleHeight));
      inherited DrawCaption(TextRect, Style);
    end;
  finally
    Canvas.Font.Style := SavedStyle;
  end;
  if DetailHeight = 0 then Exit;
  TextRect := ARect;
  TextRect.Top := BlockTop + TitleHeight + Gap;
  if TextRect.Top >= TextRect.Bottom then Exit;
  Style.ShowPrefix := False;
  if DescriptionWordWrap then
  begin
    Style.SingleLine := False;
    Style.WordBreak := True;
    Style.EndEllipsis := False;
  end;
  ApplyDescriptionFont(Canvas);
  Canvas.TextRect(TextRect, TextRect.Left, TextRect.Top, Description, Style);
end;

procedure TModernCommandButton.PaintContent(const ABounds: TRect;
  AState: TButtonState; AInk: TColor);
var
  ContentRect, ChevronRect: TRect;
  Strip, Stroke, HalfSpan, HalfDepth: Integer;
begin
  ContentRect := ABounds;
  Strip := Min(ChevronWidth, Max(0, ABounds.Right - ABounds.Left));
  Dec(ContentRect.Right, Strip);
  inherited PaintContent(ContentRect, AState, AInk);
  if Strip = 0 then Exit;
  ChevronRect := Rect(ContentRect.Right, ABounds.Top, ABounds.Right, ABounds.Bottom);
  Stroke := Max(1, ScaleMetric(2));
  HalfSpan := Min(ScaleMetric(5), (ChevronRect.Bottom - ChevronRect.Top - Stroke) div 2);
  HalfDepth := Min(ScaleMetric(3), (Strip - Stroke) div 2);
  if (HalfSpan > 0) and (HalfDepth > 0) then
    DrawModernChevron(Canvas, ChevronRect, HalfSpan, HalfDepth, Stroke,
      AInk, mcdRight, EffectiveCanvasScale);
end;

procedure TModernCommandButton.CalculatePreferredSize(var PreferredWidth,
  PreferredHeight: Integer; WithThemeSpace: Boolean);
begin
  inherited CalculatePreferredSize(PreferredWidth, PreferredHeight, WithThemeSpace);
  Inc(PreferredWidth, ChevronWidth);
  PreferredHeight := Max(PreferredHeight, ScaleMetric(40));
end;

end.
