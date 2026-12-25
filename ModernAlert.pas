unit ModernAlert;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, ImgList, LCLType, LMessages,
  ModernPanel, ModernButton, ModernThemeManager;

type
  TModernAlertKind = (makNeutral, makInfo, makSuccess, makWarning, makError);

  TModernAlert = class(TModernPanel)
  private
    FKind: TModernAlertKind;
    FTitle: TCaption;
    FTitleFont: TFont;
    FCustomTitleFont: Boolean;
    FUpdatingTitleFont: Boolean;
    FImages: TCustomImageList;
    FImageLink: TChangeLink;
    FImageIndex: TImageIndex;
    FImageWidth: Integer;
    FShowIcon: Boolean;
    FGlyph: TBitmap;
    FClosable: Boolean;
    FContentPadding: Integer;
    FLastLayoutWidth: Integer;
    FUpdatingAutoSize: Boolean;
    FCloseButton: TModernButton;
    FOnClose: TNotifyEvent;
    procedure SetGlyph(Value: TBitmap);
    procedure SetKind(AValue: TModernAlertKind);
    procedure SetTitle(const AValue: TCaption);
    procedure SetTitleFont(AValue: TFont);
    function StoreTitleFont: Boolean;
    procedure SyncTitleFont;
    procedure TitleFontChanged(Sender: TObject);
    procedure SetImages(AValue: TCustomImageList);
    procedure SetImageIndex(AValue: TImageIndex);
    procedure SetImageWidth(AValue: Integer);
    procedure SetShowIcon(AValue: Boolean);
    procedure SetClosable(AValue: Boolean);
    procedure SetContentPadding(AValue: Integer);
    procedure ImagesChanged(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure SyncCloseButtonColors;
    procedure UpdateCloseButton;
    procedure ContentChanged;
    procedure CMBiDiModeChanged(var Message: TLMessage); message CM_BIDIMODECHANGED;
    function BaseSurfaceColor: TColor;
    function DisabledInkColor: TColor;
    function SemanticAccentColor: TColor;
    function EffectiveIconColor: TColor;
    function EffectiveCloseSymbolColor: TColor;
    function EffectiveTitleColor: TColor;
    function EffectiveCaptionColor: TColor;
    function HasListIcon: Boolean;
    function IconRenderSize: TSize;
    function CloseButtonSize: Integer;
    function CloseButtonRect(const AContentArea: TRect): TRect;
    function TextDrawFlags(AWrap: Boolean): Cardinal;
    function MeasureTextRect(ADC: HDC; AFont: TFont; const AText: string;
      AMaxWidth: Integer; AWrap: Boolean): TSize;
    procedure ComputeLayout(const AContentArea: TRect; ADC: HDC;
      out AIconRect, ATitleRect, ACaptionRect, ACloseRect: TRect);
    procedure DrawSemanticIcon(const ABounds: TRect; AIconColor: TColor;
      ACanvasScale: Double);
  protected
    function EffectiveBorderColor: TColor; override;
    function EffectiveDecorationColor: TColor; override;
    procedure SurfaceLayoutChanged; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure DoAutoSize; override;
    procedure FontChanged(Sender: TObject); override;
    procedure TextChanged; override;
    procedure Loaded; override;
    procedure Resize; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure Paint; override;
    class function GetControlClassDefaultSize: TSize; override;
    property CloseButton: TModernButton read FCloseButton;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Invalidate; override;
    procedure Close;
    function EffectiveSurfaceColor: TColor; override;
  published
    property BiDiMode;
    property Caption;
    property Color default clDefault;
    property CornerRadius default 8;
    property ParentBiDiMode;
    property Kind: TModernAlertKind read FKind write SetKind default makNeutral;
    property Title: TCaption read FTitle write SetTitle;
    property TitleFont: TFont read FTitleFont write SetTitleFont stored StoreTitleFont;
    property Images: TCustomImageList read FImages write SetImages;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property ImageWidth: Integer read FImageWidth write SetImageWidth default 0;
    property Glyph: TBitmap read FGlyph write SetGlyph;
    property ShowIcon: Boolean read FShowIcon write SetShowIcon default True;
    property Closable: Boolean read FClosable write SetClosable default False;
    property ContentPadding: Integer read FContentPadding write SetContentPadding default 12;
    property OnClose: TNotifyEvent read FOnClose write FOnClose;
  end;

implementation

uses
  SysUtils, Math, LCLIntf, FPImage, GraphType, IntfGraphics, ModernBadge;

const
  DefaultIconSize = 20;
  DefaultIconGap = 12;
  DefaultTextGap = 4;
  DefaultCloseSize = 24;
  DefaultCloseGap = 8;
  SamplesPerAxis = 4;
  SampleCount = SamplesPerAxis * SamplesPerAxis;

type
  TAlertCloseButton = class(TModernButton)
  protected
    function EffectiveSymbolColor(ALocalColor: TColor): TColor; override;
    procedure Paint; override;
  end;

function ColorBrightness(AColor: TColor): Integer;
var
  RGBColor: TColor;
begin
  RGBColor := ColorToRGB(AColor);
  Result := (299 * Red(RGBColor) + 587 * Green(RGBColor) + 114 * Blue(RGBColor)) div 1000;
end;

function BlendColors(ABase, AOverlay: TColor; AOverlayPercent: Integer): TColor;
var
  BaseRGB, OverlayRGB: TColor;
  BasePercent: Integer;
begin
  AOverlayPercent := EnsureRange(AOverlayPercent, 0, 100);
  BasePercent := 100 - AOverlayPercent;
  BaseRGB := ColorToRGB(ABase);
  OverlayRGB := ColorToRGB(AOverlay);
  Result := RGBToColor(
    (BasePercent * Red(BaseRGB) + AOverlayPercent * Red(OverlayRGB) + 50) div 100,
    (BasePercent * Green(BaseRGB) + AOverlayPercent * Green(OverlayRGB) + 50) div 100,
    (BasePercent * Blue(BaseRGB) + AOverlayPercent * Blue(OverlayRGB) + 50) div 100
  );
end;

function CreateIconAlphaImage(AWidth, AHeight: Integer): TLazIntfImage;
var
  Description: TRawImageDescription;
begin
  Description.Init_BPP32_B8G8R8A8_BIO_TTB(AWidth, AHeight);
  Result := TLazIntfImage.Create(AWidth, AHeight, [riqfRGB, riqfAlpha]);
  try
    Result.DataDescription := Description;
  except
    Result.Free;
    raise;
  end;
end;

function PointToSegmentDistSq(PX, PY, AX, AY, BX, BY: Double): Double;
var
  DX, DY, LenSq, T: Double;
begin
  DX := BX - AX;
  DY := BY - AY;
  LenSq := Sqr(DX) + Sqr(DY);
  if LenSq <= 0 then
    Exit(Sqr(PX - AX) + Sqr(PY - AY));
  T := EnsureRange(((PX - AX) * DX + (PY - AY) * DY) / LenSq, 0.0, 1.0);
  Result := Sqr(PX - (AX + T * DX)) + Sqr(PY - (AY + T * DY));
end;

function PointInTriangle(PX, PY, AX, AY, BX, BY, CX, CY: Double): Boolean;
var
  D1, D2, D3: Double;
  HasNeg, HasPos: Boolean;
begin
  D1 := (PX - BX) * (AY - BY) - (AX - BX) * (PY - BY);
  D2 := (PX - CX) * (BY - CY) - (BX - CX) * (PY - CY);
  D3 := (PX - AX) * (CY - AY) - (CX - AX) * (PY - AY);
  HasNeg := (D1 < 0) or (D2 < 0) or (D3 < 0);
  HasPos := (D1 > 0) or (D2 > 0) or (D3 > 0);
  Result := not (HasNeg and HasPos);
end;

function SampleSemanticIcon(AKind: TModernAlertKind; U, V: Double): Boolean;
const
  CircleRadiusSq = 0.45 * 0.45;
  TriAX = 0.50; TriAY = 0.16;
  TriBX = 0.14; TriBY = 0.80;
  TriCX = 0.86; TriCY = 0.80;
  TriCornerRadiusSq = 0.08 * 0.08;
var
  HalfWidth: Double;
  OuterHit, CutoutHit: Boolean;
begin
  case AKind of
    makNeutral:
      begin
        // Notification bell silhouette.
        OuterHit :=
          // Top handle loop
          (Sqr(U - 0.50) + Sqr(V - 0.14) <= Sqr(0.055)) or
          // Upper dome
          ((V <= 0.42) and (Sqr(U - 0.50) + Sqr(V - 0.42) <= Sqr(0.25))) or
          // Flared lip bar
          (PointToSegmentDistSq(U, V, 0.19, 0.70, 0.81, 0.70) <= Sqr(0.055)) or
          // Clapper below lip
          ((V >= 0.785) and (Sqr(U - 0.50) + Sqr(V - 0.82) <= Sqr(0.085)));
        if not OuterHit and (V >= 0.42) and (V <= 0.70) then
        begin
          HalfWidth := 0.25 + (0.30 - 0.25) * ((V - 0.42) / (0.70 - 0.42));
          OuterHit := Abs(U - 0.50) <= HalfWidth;
        end;
        Result := OuterHit;
      end;
    makInfo:
      begin
        OuterHit := Sqr(U - 0.50) + Sqr(V - 0.50) <= CircleRadiusSq;
        if not OuterHit then
          Exit(False);
        CutoutHit :=
          (Sqr(U - 0.50) + Sqr(V - 0.30) <= Sqr(0.058)) or
          (PointToSegmentDistSq(U, V, 0.50, 0.46, 0.50, 0.71) <= Sqr(0.054));
        Result := not CutoutHit;
      end;
    makSuccess:
      begin
        OuterHit := Sqr(U - 0.50) + Sqr(V - 0.50) <= CircleRadiusSq;
        if not OuterHit then
          Exit(False);
        CutoutHit :=
          (PointToSegmentDistSq(U, V, 0.30, 0.52, 0.44, 0.66) <= Sqr(0.058)) or
          (PointToSegmentDistSq(U, V, 0.44, 0.66, 0.72, 0.36) <= Sqr(0.058));
        Result := not CutoutHit;
      end;
    makWarning:
      begin
        OuterHit :=
          PointInTriangle(U, V, TriAX, TriAY, TriBX, TriBY, TriCX, TriCY) or
          (PointToSegmentDistSq(U, V, TriAX, TriAY, TriBX, TriBY) <= TriCornerRadiusSq) or
          (PointToSegmentDistSq(U, V, TriBX, TriBY, TriCX, TriCY) <= TriCornerRadiusSq) or
          (PointToSegmentDistSq(U, V, TriCX, TriCY, TriAX, TriAY) <= TriCornerRadiusSq);
        if not OuterHit then
          Exit(False);
        CutoutHit :=
          (PointToSegmentDistSq(U, V, 0.50, 0.35, 0.50, 0.57) <= Sqr(0.052)) or
          (Sqr(U - 0.50) + Sqr(V - 0.72) <= Sqr(0.056));
        Result := not CutoutHit;
      end;
    makError:
      begin
        OuterHit := Sqr(U - 0.50) + Sqr(V - 0.50) <= CircleRadiusSq;
        if not OuterHit then
          Exit(False);
        CutoutHit :=
          (PointToSegmentDistSq(U, V, 0.34, 0.34, 0.66, 0.66) <= Sqr(0.058)) or
          (PointToSegmentDistSq(U, V, 0.66, 0.34, 0.34, 0.66) <= Sqr(0.058));
        Result := not CutoutHit;
      end;
  else
    Result := False;
  end;
end;

function ToneForAlertKind(AKind: TModernAlertKind): TModernBadgeTone;
begin
  case AKind of
    makInfo: Result := mbtInfo;
    makSuccess: Result := mbtSuccess;
    makWarning: Result := mbtWarning;
    makError: Result := mbtError;
  else
    Result := mbtNeutral;
  end;
end;

{ TAlertCloseButton }

function TAlertCloseButton.EffectiveSymbolColor(ALocalColor: TColor): TColor;
begin
  if Parent is TModernAlert then
    Result := TModernAlert(Parent).EffectiveCloseSymbolColor
  else
    Result := inherited EffectiveSymbolColor(ALocalColor);
end;

procedure TAlertCloseButton.Paint;
var
  Span, Stroke: Integer;
begin
  inherited Paint;
  Stroke := Max(1, Scale96ToFont(1));
  Span := Min(Scale96ToFont(4), (Min(ClientWidth, ClientHeight) - Stroke) div 2);
  if Span >= 1 then
    DrawModernCross(Canvas, ClientRect, Span, Stroke,
      EffectiveSymbolColor(Font.Color), GetCanvasScaleFactor);
end;

{ TModernAlert }

constructor TModernAlert.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csAcceptsControls];
  Color := clDefault;
  CornerRadius := 8;
  FKind := makNeutral;
  FShowIcon := True;
  FClosable := False;
  FContentPadding := 12;
  FImageIndex := -1;
  FImageWidth := 0;
  FGlyph := TBitmap.Create;
  FGlyph.OnChange := @ImagesChanged;
  FImageLink := TChangeLink.Create;
  FImageLink.OnChange := @ImagesChanged;
  FTitleFont := TFont.Create;
  FTitleFont.OnChange := @TitleFontChanged;
  FCloseButton := TAlertCloseButton.Create(Self);
  FCloseButton.ControlStyle := FCloseButton.ControlStyle + [csNoDesignSelectable];
  FCloseButton.Flat := True;
  FCloseButton.Transparent := True;
  FCloseButton.BorderColor := clNone;
  FCloseButton.RoundedCorners := True;
  FCloseButton.CornerRadius := 4;
  FCloseButton.Visible := False;
  FCloseButton.AccessibleRole := larButton;
  FCloseButton.AccessibleName := 'Close';
  FCloseButton.OnClick := @CloseButtonClick;
  FCloseButton.Parent := Self;
  SyncTitleFont;
  SyncCloseButtonColors;
end;

procedure TModernAlert.SetGlyph(Value: TBitmap);
begin
  FGlyph.Assign(Value);
end;

destructor TModernAlert.Destroy;
begin
  FreeAndNil(FGlyph);
  SetImages(nil);
  FreeAndNil(FCloseButton);
  FreeAndNil(FImageLink);
  FreeAndNil(FTitleFont);
  inherited Destroy;
end;

class function TModernAlert.GetControlClassDefaultSize: TSize;
begin
  Result := Size(320, 64);
end;

procedure TModernAlert.SetKind(AValue: TModernAlertKind);
begin
  if FKind = AValue then
    Exit;
  FKind := AValue;
  Invalidate;
end;

procedure TModernAlert.SetTitle(const AValue: TCaption);
begin
  if FTitle = AValue then
    Exit;
  FTitle := AValue;
  ContentChanged;
end;

procedure TModernAlert.SetTitleFont(AValue: TFont);
begin
  if AValue <> nil then
  begin
    FTitleFont.Assign(AValue);
    Exit;
  end;
  if not FCustomTitleFont then
    Exit;
  FCustomTitleFont := False;
  SyncTitleFont;
  ContentChanged;
end;

function TModernAlert.StoreTitleFont: Boolean;
begin
  Result := FCustomTitleFont;
end;

procedure TModernAlert.SyncTitleFont;
begin
  if (FTitleFont = nil) or FUpdatingTitleFont then
    Exit;
  FUpdatingTitleFont := True;
  try
    if FCustomTitleFont then
      FTitleFont.PixelsPerInch := Font.PixelsPerInch
    else
    begin
      FTitleFont.Assign(Font);
      FTitleFont.Style := FTitleFont.Style + [fsBold];
    end;
  finally
    FUpdatingTitleFont := False;
  end;
end;

procedure TModernAlert.TitleFontChanged(Sender: TObject);
begin
  if FUpdatingTitleFont or (csDestroying in ComponentState) then
    Exit;
  FCustomTitleFont := True;
  if not (csLoading in ComponentState) then
    ContentChanged;
end;

procedure TModernAlert.SetImages(AValue: TCustomImageList);
begin
  if FImages = AValue then
    Exit;
  if FImages <> nil then
  begin
    FImages.UnRegisterChanges(FImageLink);
    FImages.RemoveFreeNotification(Self);
  end;
  FImages := AValue;
  if FImages <> nil then
  begin
    FImages.FreeNotification(Self);
    FImages.RegisterChanges(FImageLink);
  end;
  ImagesChanged(Self);
end;

procedure TModernAlert.SetImageIndex(AValue: TImageIndex);
begin
  AValue := Max(-1, AValue);
  if FImageIndex = AValue then
    Exit;
  FImageIndex := AValue;
  ImagesChanged(Self);
end;

procedure TModernAlert.SetImageWidth(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FImageWidth = AValue then
    Exit;
  FImageWidth := AValue;
  ImagesChanged(Self);
end;

procedure TModernAlert.SetShowIcon(AValue: Boolean);
begin
  if FShowIcon = AValue then
    Exit;
  FShowIcon := AValue;
  ContentChanged;
end;

procedure TModernAlert.SetClosable(AValue: Boolean);
begin
  if FClosable = AValue then
    Exit;
  FClosable := AValue;
  ContentChanged;
end;

procedure TModernAlert.SetContentPadding(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FContentPadding = AValue then
    Exit;
  FContentPadding := AValue;
  ContentChanged;
end;

procedure TModernAlert.ImagesChanged(Sender: TObject);
begin
  ContentChanged;
end;

procedure TModernAlert.Close;
begin
  if not Visible or ([csLoading, csDesigning, csDestroying] * ComponentState <> []) then
    Exit;
  Visible := False;
  if Assigned(FOnClose) then
    FOnClose(Self);
end;

procedure TModernAlert.CloseButtonClick(Sender: TObject);
begin
  if not IsEnabled or not FClosable or
    ([csLoading, csDesigning, csDestroying] * ComponentState <> []) then
    Exit;
  Close;
end;

procedure TModernAlert.SyncCloseButtonColors;
var
  Surface, Accent: TColor;
begin
  if (FCloseButton = nil) or (csDestroying in ComponentState) then
    Exit;
  Surface := EffectiveSurfaceColor;
  Accent := EffectiveIconColor;
  FCloseButton.HoverColor := BlendColors(Surface, Accent, 16);
  FCloseButton.PressedColor := BlendColors(Surface, Accent, 26);
end;

procedure TModernAlert.UpdateCloseButton;
var
  ContentArea, CloseRect: TRect;
begin
  if (FCloseButton = nil) or ([csLoading, csDestroying] * ComponentState <> []) then
    Exit;
  SyncCloseButtonColors;
  DisableAlign;
  try
    if not FClosable then
    begin
      FCloseButton.Visible := False;
      Exit;
    end;
    ContentArea := ClientRect;
    AdjustClientRect(ContentArea);
    CloseRect := CloseButtonRect(ContentArea);
    FCloseButton.Visible := not IsRectEmpty(CloseRect);
    if FCloseButton.Visible and (FCloseButton.BoundsRect <> CloseRect) then
      FCloseButton.BoundsRect := CloseRect;
  finally
    EnableAlign;
  end;
end;

procedure TModernAlert.ContentChanged;
begin
  if (FTitleFont = nil) or ([csLoading, csDestroying] * ComponentState <> []) then
    Exit;
  InvalidatePreferredSize;
  if AutoSize and not FUpdatingAutoSize then
  begin
    FUpdatingAutoSize := True;
    try
      AdjustSize;
    finally
      FUpdatingAutoSize := False;
    end;
  end;
  UpdateCloseButton;
  Invalidate;
end;

procedure TModernAlert.CMBiDiModeChanged(var Message: TLMessage);
begin
  inherited;
  UpdateCloseButton;
  Invalidate;
end;

procedure TModernAlert.SurfaceLayoutChanged;
begin
  inherited SurfaceLayoutChanged;
  UpdateCloseButton;
end;

procedure TModernAlert.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  // Constructor-owned controls are restored from published properties.
  for I := 0 to ControlCount - 1 do
    if (Controls[I].Owner = Root) and not ((Root = Self) and
      (csNoDesignSelectable in Controls[I].ControlStyle)) then
      Proc(Controls[I]);
end;

procedure TModernAlert.Invalidate;
begin
  SyncCloseButtonColors;
  inherited Invalidate;
  if (FCloseButton <> nil) and FCloseButton.Visible and not (csDestroying in ComponentState) then
    FCloseButton.Invalidate;
end;

procedure TModernAlert.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FImages) then
    SetImages(nil);
end;

procedure TModernAlert.Loaded;
begin
  inherited Loaded;
  SyncTitleFont;
  ContentChanged;
end;

procedure TModernAlert.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  SyncTitleFont;
  ContentChanged;
end;

procedure TModernAlert.TextChanged;
begin
  inherited TextChanged;
  ContentChanged;
end;

procedure TModernAlert.Resize;
begin
  inherited Resize;
  if AutoSize and WidthIsAnchored and not FUpdatingAutoSize and
    ([csLoading, csDestroying] * ComponentState = []) and
    (Width <> FLastLayoutWidth) then
  begin
    FLastLayoutWidth := Width;
    FUpdatingAutoSize := True;
    try
      InvalidatePreferredSize;
      AdjustSize;
    finally
      FUpdatingAutoSize := False;
    end;
  end;
  UpdateCloseButton;
end;

procedure TModernAlert.AdjustClientRect(var ARect: TRect);
var
  Pad: Integer;
begin
  inherited AdjustClientRect(ARect);
  Pad := Scale96ToFont(FContentPadding);
  InflateRect(ARect, -Pad, -Pad);
  ARect.Right := Max(ARect.Left, ARect.Right);
  ARect.Bottom := Max(ARect.Top, ARect.Bottom);
end;

function TModernAlert.BaseSurfaceColor: TColor;
var
  Theme: TModernTheme;
begin
  Theme := Palette;
  if Theme <> nil then
    Result := ColorToRGB(Theme.SurfaceColor)
  else if ParentColor then
    Result := ColorToRGB(ModernParentSurfaceColor(Self))
  else
    Result := ColorToRGB(clWindow);
end;

function TModernAlert.DisabledInkColor: TColor;
var
  Theme: TModernTheme;
begin
  Theme := Palette;
  if Theme <> nil then
    Result := ColorToRGB(Theme.MutedTextColor)
  else
    Result := ColorToRGB(clGrayText);
end;

function TModernAlert.SemanticAccentColor: TColor;
var
  Theme: TModernTheme;
  Base: TColor;
begin
  Theme := Palette;
  Base := BaseSurfaceColor;
  if FKind = makNeutral then
  begin
    if Theme <> nil then
      Result := ColorToRGB(Theme.MutedTextColor)
    else
      Result := ColorToRGB(ModernToneColor(mbtNeutral, nil, Base));
  end
  else
    Result := ColorToRGB(ModernToneColor(ToneForAlertKind(FKind), Theme, Base));
end;

function TModernAlert.EffectiveSurfaceColor: TColor;
var
  Base, Accent: TColor;
  IsDark: Boolean;
  TintPercent: Integer;
begin
  if Color <> clDefault then
    Exit(ColorToRGB(Color));
  Base := BaseSurfaceColor;
  IsDark := ColorBrightness(Base) < 128;
  if not IsEnabled then
  begin
    if IsDark then
      TintPercent := 10
    else
      TintPercent := 8;
    Exit(BlendColors(Base, DisabledInkColor, TintPercent));
  end;
  Accent := SemanticAccentColor;
  if FKind = makNeutral then
  begin
    if IsDark then
      TintPercent := 8
    else
      TintPercent := 6;
  end
  else
  begin
    if IsDark then
      TintPercent := 16
    else
      TintPercent := 12;
  end;
  Result := BlendColors(Base, Accent, TintPercent);
end;

function TModernAlert.EffectiveBorderColor: TColor;
var
  Theme: TModernTheme;
  Base: TColor;
begin
  if not ShowBorder then
    Exit(clNone);
  if BorderColor <> clDefault then
    Exit(BorderColor);
  Base := BaseSurfaceColor;
  if not IsEnabled then
    Exit(BlendColors(Base, DisabledInkColor, 35));
  if FKind = makNeutral then
  begin
    Theme := Palette;
    if Theme <> nil then
      Result := Theme.EffectiveDividerColor
    else
      Result := BlendColors(Base, SemanticAccentColor, 35);
  end
  else
    Result := BlendColors(Base, SemanticAccentColor, 48);
end;

function TModernAlert.EffectiveDecorationColor: TColor;
begin
  if DecorationColor <> clDefault then
    Exit(DecorationColor);
  if not IsEnabled then
    Exit(DisabledInkColor);
  Result := SemanticAccentColor;
end;

function TModernAlert.EffectiveIconColor: TColor;
begin
  if not IsEnabled then
    Exit(DisabledInkColor);
  Result := SemanticAccentColor;
end;

function TModernAlert.EffectiveCloseSymbolColor: TColor;
begin
  Result := EffectiveIconColor;
end;

function TModernAlert.EffectiveTitleColor: TColor;
var
  Theme: TModernTheme;
begin
  if not IsEnabled then
    Exit(DisabledInkColor);
  Theme := Palette;
  if (Theme = nil) and FCustomTitleFont and (FTitleFont.Color <> clDefault) then
    Exit(FTitleFont.Color);
  if FKind = makNeutral then
  begin
    if Theme <> nil then
      Result := Theme.TextColor
    else if Font.Color <> clDefault then
      Result := Font.Color
    else
      Result := ModernContrastColor(EffectiveSurfaceColor);
  end
  else
    Result := SemanticAccentColor;
end;

function TModernAlert.EffectiveCaptionColor: TColor;
var
  Theme: TModernTheme;
begin
  if not IsEnabled then
    Exit(DisabledInkColor);
  Theme := Palette;
  if (Theme = nil) and (Font.Color <> clDefault) then
    Exit(Font.Color);
  if Theme <> nil then
    Result := Theme.TextColor
  else
    Result := ModernContrastColor(EffectiveSurfaceColor);
end;

function TModernAlert.HasListIcon: Boolean;
begin
  Result := (FImages <> nil) and (FImageIndex >= 0) and (FImageIndex < FImages.Count);
end;

function TModernAlert.IconRenderSize: TSize;
var
  ImageWidthPx, Side: Integer;
begin
  if not FShowIcon then
    Exit(Size(0, 0));
  if (FGlyph <> nil) and not FGlyph.Empty then
  begin
    Side := FImageWidth;
    if Side = 0 then
      Side := FGlyph.Width;
    ImageWidthPx := Max(1, Scale96ToFont(Side));
    Exit(Size(ImageWidthPx, Max(1, Int64(FGlyph.Height) * ImageWidthPx div FGlyph.Width)));
  end;
  if HasListIcon then
  begin
    Result := FImages.SizeForPPI[0, Font.PixelsPerInch];
    if (FImageWidth > 0) and (Result.cx > 0) then
    begin
      ImageWidthPx := Scale96ToFont(FImageWidth);
      Result.cy := Max(1, Int64(Result.cy) * ImageWidthPx div Result.cx);
      Result.cx := ImageWidthPx;
    end;
    Exit;
  end;
  if FImageWidth > 0 then
    Side := Max(1, Scale96ToFont(FImageWidth))
  else
    Side := Max(1, Scale96ToFont(DefaultIconSize));
  Result := Size(Side, Side);
end;

function TModernAlert.CloseButtonSize: Integer;
begin
  if not FClosable then
    Exit(0);
  Result := Max(1, Scale96ToFont(DefaultCloseSize));
end;

function TModernAlert.CloseButtonRect(const AContentArea: TRect): TRect;
var
  AreaW, AreaH, Side, CloseLeft: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if not FClosable then
    Exit;
  AreaW := AContentArea.Right - AContentArea.Left;
  AreaH := AContentArea.Bottom - AContentArea.Top;
  if (AreaW <= 0) or (AreaH <= 0) then
    Exit;
  Side := Min(CloseButtonSize, Min(AreaW, AreaH));
  if Side <= 0 then
    Exit;
  if UseRightToLeftAlignment then
    CloseLeft := AContentArea.Left
  else
    CloseLeft := AContentArea.Right - Side;
  Result := Bounds(CloseLeft, AContentArea.Top, Side, Side);
end;

function TModernAlert.TextDrawFlags(AWrap: Boolean): Cardinal;
begin
  Result := DT_EXPANDTABS or DT_NOPREFIX;
  if AWrap then
    Result := Result or DT_WORDBREAK;
  if UseRightToLeftAlignment then
    Result := Result or DT_RIGHT
  else
    Result := Result or DT_LEFT;
  if UseRightToLeftReading then
    Result := Result or DT_RTLREADING;
end;

function TModernAlert.MeasureTextRect(ADC: HDC; AFont: TFont; const AText: string;
  AMaxWidth: Integer; AWrap: Boolean): TSize;
var
  PreviousFont: HGDIOBJ;
  Bounds: TRect;
  Flags: Cardinal;
begin
  Result := Size(0, 0);
  if (ADC = 0) or (AText = '') or (AFont = nil) then
    Exit;
  PreviousFont := SelectObject(ADC, HGDIOBJ(AFont.Reference.Handle));
  try
    if AWrap and (AMaxWidth > 0) then
      Bounds := Rect(0, 0, AMaxWidth, 0)
    else
      Bounds := Rect(0, 0, 32767, 32767);
    Flags := TextDrawFlags(AWrap and (AMaxWidth > 0)) or DT_CALCRECT;
    DrawText(ADC, PChar(AText), Length(AText), Bounds, Flags);
    Result := Size(Max(0, Bounds.Right - Bounds.Left), Max(0, Bounds.Bottom - Bounds.Top));
  finally
    SelectObject(ADC, PreviousFont);
  end;
end;

procedure TModernAlert.ComputeLayout(const AContentArea: TRect; ADC: HDC;
  out AIconRect, ATitleRect, ACaptionRect, ACloseRect: TRect);
var
  IconSz, TitleSz, CaptionSz, FirstLineSz: TSize;
  AreaW, AreaH, IconGap, TextGap, CloseGap, CloseW, TextLeft, TextRight, TextAvailW: Integer;
  TextBlockH, BlockTop, IconLeft, IconTop, FirstLineH, IconMaxW: Integer;
  HasTitle, HasCaption, HasText, HasIcon, HasClose, IsRTL: Boolean;
begin
  AIconRect := Rect(0, 0, 0, 0);
  ATitleRect := Rect(0, 0, 0, 0);
  ACaptionRect := Rect(0, 0, 0, 0);
  ACloseRect := Rect(0, 0, 0, 0);
  AreaW := AContentArea.Right - AContentArea.Left;
  AreaH := AContentArea.Bottom - AContentArea.Top;
  if (AreaW <= 0) or (AreaH <= 0) then
    Exit;

  HasTitle := FTitle <> '';
  HasCaption := Caption <> '';
  HasText := HasTitle or HasCaption;
  ACloseRect := CloseButtonRect(AContentArea);
  HasClose := not IsRectEmpty(ACloseRect);
  CloseW := ACloseRect.Right - ACloseRect.Left;

  CloseGap := 0;
  if HasClose and HasText then
    CloseGap := Scale96ToFont(DefaultCloseGap);

  IconMaxW := Max(0, AreaW - CloseW - Ord(HasClose) * Scale96ToFont(DefaultCloseGap));
  IconSz := IconRenderSize;
  HasIcon := (IconSz.cx > 0) and (IconSz.cy > 0) and (IconMaxW > 0);
  if HasIcon then
  begin
    if IconSz.cx > IconMaxW then
    begin
      IconSz.cy := Max(1, Int64(IconSz.cy) * IconMaxW div IconSz.cx);
      IconSz.cx := IconMaxW;
    end;
    if IconSz.cy > AreaH then
    begin
      IconSz.cx := Max(1, Int64(IconSz.cx) * AreaH div IconSz.cy);
      IconSz.cy := AreaH;
    end;
  end;

  IconGap := 0;
  if HasIcon and HasText then
    IconGap := Scale96ToFont(DefaultIconGap);
  TextGap := 0;
  if HasTitle and HasCaption then
    TextGap := Scale96ToFont(DefaultTextGap);

  IsRTL := UseRightToLeftAlignment;
  if IsRTL then
  begin
    if HasClose then
      TextLeft := Min(AContentArea.Right, ACloseRect.Right + CloseGap)
    else
      TextLeft := AContentArea.Left;
    if HasIcon then
    begin
      IconLeft := AContentArea.Right - IconSz.cx;
      TextRight := Max(TextLeft, IconLeft - IconGap);
    end
    else
    begin
      IconLeft := AContentArea.Right;
      TextRight := AContentArea.Right;
    end;
  end
  else
  begin
    if HasIcon then
    begin
      IconLeft := AContentArea.Left;
      TextLeft := Min(AContentArea.Right, IconLeft + IconSz.cx + IconGap);
    end
    else
    begin
      IconLeft := AContentArea.Left;
      TextLeft := AContentArea.Left;
    end;
    if HasClose then
      TextRight := Max(TextLeft, ACloseRect.Left - CloseGap)
    else
      TextRight := AContentArea.Right;
  end;

  TextAvailW := Max(0, TextRight - TextLeft);
  TitleSz := Size(0, 0);
  CaptionSz := Size(0, 0);
  FirstLineH := 0;

  if HasText and (TextAvailW > 0) then
  begin
    if HasTitle then
    begin
      TitleSz := MeasureTextRect(ADC, FTitleFont, FTitle, TextAvailW, True);
      FirstLineSz := MeasureTextRect(ADC, FTitleFont, 'Ag', 0, False);
      FirstLineH := FirstLineSz.cy;
    end;
    if HasCaption then
    begin
      CaptionSz := MeasureTextRect(ADC, Font, Caption, TextAvailW, True);
      if FirstLineH = 0 then
      begin
        FirstLineSz := MeasureTextRect(ADC, Font, 'Ag', 0, False);
        FirstLineH := FirstLineSz.cy;
      end;
    end;
  end;

  TextBlockH := TitleSz.cy + TextGap + CaptionSz.cy;
  if not HasText then
  begin
    if HasIcon then
    begin
      IconTop := AContentArea.Top + Max(0, (AreaH - IconSz.cy) div 2);
      AIconRect := Bounds(IconLeft, IconTop, IconSz.cx, IconSz.cy);
    end;
    Exit;
  end;

  BlockTop := AContentArea.Top + Max(0, (AreaH - Max(IconSz.cy, TextBlockH)) div 2);
  if HasIcon then
  begin
    if TextBlockH <= IconSz.cy then
    begin
      IconTop := BlockTop;
      BlockTop := IconTop + (IconSz.cy - TextBlockH) div 2;
    end
    else
      IconTop := BlockTop + Max(0, (FirstLineH - IconSz.cy) div 2);
    IconTop := EnsureRange(IconTop, AContentArea.Top, Max(AContentArea.Top, AContentArea.Bottom - IconSz.cy));
    AIconRect := Bounds(IconLeft, IconTop, IconSz.cx, IconSz.cy);
  end;

  if HasTitle and (TextAvailW > 0) and (BlockTop < AContentArea.Bottom) then
  begin
    ATitleRect := Rect(TextLeft, BlockTop, TextRight, Min(AContentArea.Bottom, BlockTop + TitleSz.cy));
    Inc(BlockTop, TitleSz.cy + TextGap);
  end;

  if HasCaption and (TextAvailW > 0) and (BlockTop < AContentArea.Bottom) then
    ACaptionRect := Rect(TextLeft, BlockTop, TextRight, Min(AContentArea.Bottom, BlockTop + CaptionSz.cy));
end;

procedure TModernAlert.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  DC: HDC;
  Margins, IconSz, TitleSz, CaptionSz: TSize;
  IconGap, TextGap, CloseSz, CloseGap, SideUsedW, TextW, TextH, InnerW, InnerH, ConstraintW: Integer;
  HasTitle, HasCaption, WrapToWidth: Boolean;
begin
  if FTitleFont = nil then
    Exit;
  FLastLayoutWidth := Width;
  Margins := ContentMargins;
  IconSz := IconRenderSize;
  CloseSz := CloseButtonSize;
  HasTitle := FTitle <> '';
  HasCaption := Caption <> '';
  IconGap := 0;
  if (IconSz.cx > 0) and (HasTitle or HasCaption) then
    IconGap := Scale96ToFont(DefaultIconGap);
  CloseGap := 0;
  if (CloseSz > 0) and (HasTitle or HasCaption or (IconSz.cx > 0)) then
    CloseGap := Scale96ToFont(DefaultCloseGap);
  TextGap := 0;
  if HasTitle and HasCaption then
    TextGap := Scale96ToFont(DefaultTextGap);

  SideUsedW := IconSz.cx + IconGap + CloseGap + CloseSz;
  WrapToWidth := WidthIsAnchored and (Width > 0);
  if WrapToWidth then
    TextW := Max(1, Width - Margins.cx - SideUsedW)
  else
    TextW := 0;

  TitleSz := Size(0, 0);
  CaptionSz := Size(0, 0);
  DC := GetDC(0);
  if DC <> 0 then
  try
    if HasTitle then
      TitleSz := MeasureTextRect(DC, FTitleFont, FTitle, TextW, WrapToWidth);
    if HasCaption then
      CaptionSz := MeasureTextRect(DC, Font, Caption, TextW, WrapToWidth);

    if not WrapToWidth and (Constraints.MaxWidth > 0) then
    begin
      ConstraintW := Constraints.MaxWidth;
      if SideUsedW + Max(TitleSz.cx, CaptionSz.cx) + Margins.cx > ConstraintW then
      begin
        WrapToWidth := True;
        TextW := Max(1, ConstraintW - Margins.cx - SideUsedW);
        if HasTitle then
          TitleSz := MeasureTextRect(DC, FTitleFont, FTitle, TextW, True);
        if HasCaption then
          CaptionSz := MeasureTextRect(DC, Font, Caption, TextW, True);
      end;
    end;
  finally
    ReleaseDC(0, DC);
  end;

  TextH := TitleSz.cy + TextGap + CaptionSz.cy;
  InnerH := Max(Max(IconSz.cy, CloseSz), TextH);
  if InnerH <= 0 then
    InnerH := Max(1, Scale96ToFont(DefaultIconSize));

  if WidthIsAnchored then
    PreferredWidth := Constraints.MinWidth
  else
  begin
    InnerW := SideUsedW + Max(TitleSz.cx, CaptionSz.cx);
    PreferredWidth := Max(1, InnerW) + Margins.cx;
  end;
  PreferredHeight := Max(1, InnerH) + Margins.cy;
end;

procedure TModernAlert.DoAutoSize;
var
  PreferredWidth, PreferredHeight, NewWidth, NewHeight: Integer;
begin
  PreferredWidth := 0;
  PreferredHeight := 0;
  GetPreferredSize(PreferredWidth, PreferredHeight, True);
  NewWidth := Width;
  NewHeight := Height;
  if not WidthIsAnchored and (PreferredWidth > 0) then
    NewWidth := PreferredWidth;
  if not HeightIsAnchored and (PreferredHeight > 0) then
    NewHeight := PreferredHeight;
  NewWidth := Constraints.MinMaxWidth(NewWidth);
  NewHeight := Constraints.MinMaxHeight(NewHeight);
  SetBoundsKeepBase(Left, Top, NewWidth, NewHeight);
end;

procedure TModernAlert.DrawSemanticIcon(const ABounds: TRect; AIconColor: TColor;
  ACanvasScale: Double);
var
  Side, Pixels, X, Y, SX, SY, Coverage: Integer;
  U, V: Double;
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  Ink, Pixel: TFPColor;
  DrawArea: TRect;
begin
  Side := Min(ABounds.Right - ABounds.Left, ABounds.Bottom - ABounds.Top);
  if Side < 1 then
    Exit;
  DrawArea := Bounds(
    ABounds.Left + (ABounds.Right - ABounds.Left - Side) div 2,
    ABounds.Top + (ABounds.Bottom - ABounds.Top - Side) div 2,
    Side, Side
  );
  Pixels := Max(Side, Round(Side * Max(1.0, ACanvasScale)));
  Ink := TColorToFPColor(ColorToRGB(AIconColor));
  Image := CreateIconAlphaImage(Pixels, Pixels);
  try
    for Y := 0 to Pixels - 1 do
      for X := 0 to Pixels - 1 do
      begin
        Coverage := 0;
        for SY := 0 to SamplesPerAxis - 1 do
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            U := (X + (SX + 0.5) / SamplesPerAxis) / Pixels;
            V := (Y + (SY + 0.5) / SamplesPerAxis) / Pixels;
            if SampleSemanticIcon(FKind, U, V) then
              Inc(Coverage);
          end;
        Pixel := colTransparent;
        if Coverage > 0 then
        begin
          Pixel := Ink;
          Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
        end;
        Image.Colors[X, Y] := Pixel;
      end;
    Bitmap := TBitmap.Create;
    try
      Bitmap.LoadFromIntfImage(Image);
      if Pixels = Side then
        Canvas.Draw(DrawArea.Left, DrawArea.Top, Bitmap)
      else
        Canvas.StretchDraw(DrawArea, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

procedure TModernAlert.Paint;
var
  ContentArea, IconRect, TitleRect, CaptionRect, CloseRect, DrawRect: TRect;
  SavedDC: Integer;
  Resolution: TScaledImageListResolution;
  Flags: Cardinal;
begin
  inherited Paint;
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  ContentArea := ClientRect;
  AdjustClientRect(ContentArea);
  if IsRectEmpty(ContentArea) then
    Exit;

  ComputeLayout(ContentArea, Canvas.Handle, IconRect, TitleRect, CaptionRect, CloseRect);

  SavedDC := SaveDC(Canvas.Handle);
  try
    IntersectClipRect(Canvas.Handle, ContentArea.Left, ContentArea.Top,
      ContentArea.Right, ContentArea.Bottom);

    if FShowIcon and not IsRectEmpty(IconRect) then
    begin
      if not FGlyph.Empty then
        Canvas.StretchDraw(IconRect, FGlyph)
      else if HasListIcon then
      begin
        Resolution := FImages.ResolutionForPPI[FImageWidth, Font.PixelsPerInch, GetCanvasScaleFactor];
        Resolution.StretchDraw(Canvas, FImageIndex, IconRect, IsEnabled);
      end
      else
        DrawSemanticIcon(IconRect, EffectiveIconColor, GetCanvasScaleFactor);
    end;

    Flags := TextDrawFlags(True);
    Canvas.Brush.Style := bsClear;

    if (FTitle <> '') and not IsRectEmpty(TitleRect) then
    begin
      Canvas.Font.Assign(FTitleFont);
      Canvas.Font.Color := EffectiveTitleColor;
      DrawRect := TitleRect;
      DrawText(Canvas.Handle, PChar(FTitle), Length(FTitle), DrawRect, Flags);
    end;

    if (Caption <> '') and not IsRectEmpty(CaptionRect) then
    begin
      Canvas.Font.Assign(Font);
      Canvas.Font.Color := EffectiveCaptionColor;
      DrawRect := CaptionRect;
      DrawText(Canvas.Handle, PChar(Caption), Length(Caption), DrawRect, Flags);
    end;
  finally
    RestoreDC(Canvas.Handle, SavedDC);
    Canvas.Refresh;
  end;
end;

end.
