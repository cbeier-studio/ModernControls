unit ModernCard;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, ExtCtrls, Graphics, StdCtrls, Types, ModernPanel, ModernButton, ModernBadge;

type
  TModernCardPreview = (mcpText, mcpImage);

  TModernCardImageFit = (mcifCover, mcifContain, mcifCenter, mcifFitHeight,
    mcifFitWidth, mcifStretch);

  TModernCardPreviewPosition = (mcppCenter, mcppTop);
  TModernCardButton = (mcbOK, mcbCancel);
  TModernCardButtons = set of TModernCardButton;

const
  ModernCardAllButtons = [mcbOK, mcbCancel];

type
  TModernCard = class(TModernPanel)
  private
    FTitleLabel, FSubtitleLabel, FPreviewLabel, FFooterLabel: TModernPanelLabel;
    FPreviewImage: TImage;
    FOKButton, FCancelButton: TModernPanelAction;
    FShowButtons: TModernCardButtons;
    FPreviewImageFit: TModernCardImageFit;
    FPreviewPosition: TModernCardPreviewPosition;
    FPreviewMode: TModernCardPreview;
    FContentPadding, FPreviewSpacing: Integer;
    FTextFonts: TModernPanelTextFonts;
    FOnOKButtonClick, FOnCancelButtonClick: TNotifyEvent;
    function GetText(Index: Integer): TCaption;
    procedure SetText(Index: Integer; const AValue: TCaption);
    function GetPicture: TPicture;
    procedure SetPicture(AValue: TPicture);
    procedure SetPreviewImageFit(AValue: TModernCardImageFit);
    procedure SetPreviewMode(AValue: TModernCardPreview);
    procedure SetPreviewSpacing(AValue: Integer);
    procedure SetPreviewPosition(AValue: TModernCardPreviewPosition);
    procedure SetShowButtons(AValue: TModernCardButtons);
    function GetOKButton: TModernButton;
    function GetCancelButton: TModernButton;
    function GetOKButtonTone: TModernBadgeTone;
    function GetCancelButtonTone: TModernBadgeTone;
    procedure SetOKButtonTone(AValue: TModernBadgeTone);
    procedure SetCancelButtonTone(AValue: TModernBadgeTone);
    function HasPreview: Boolean;
    function PreviewSpacingPixels: Integer;
    function PreviewHeight(AWidth: Integer): Integer;
    procedure PreviewClip(out Bounds: TRect; out Radius: Integer);
    procedure SetContentPadding(AValue: Integer);
    procedure LayoutContent;
    procedure ContentChanged(Sender: TObject);
    function GetTextFont(Index: Integer): TFont;
    procedure SetTextFont(Index: Integer; Value: TFont);
    function StoreTextFont(Index: Integer): Boolean;
    procedure TextFontChanged(Sender: TObject);
    function GetPrimary: Boolean;
    procedure SetPrimary(AValue: Boolean);
    procedure OKButtonClick(Sender: TObject);
    procedure CancelButtonClick(Sender: TObject);
  protected
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Resize; override;
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure ThemeChanged; override;
    procedure SurfaceLayoutChanged; override;
    procedure FontChanged(Sender: TObject); override;
    class function GetControlClassDefaultSize: TSize; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property OKButton: TModernButton read GetOKButton;
    property CancelButton: TModernButton read GetCancelButton;
  published
    property ShowButtons: TModernCardButtons read FShowButtons write SetShowButtons default ModernCardAllButtons;
    property OKButtonTone: TModernBadgeTone read GetOKButtonTone write SetOKButtonTone default mbtPrimary;
    property CancelButtonTone: TModernBadgeTone read GetCancelButtonTone write SetCancelButtonTone default mbtNeutral;
    property PreviewSpacing: Integer read FPreviewSpacing write SetPreviewSpacing default 16;
    property PreviewPosition: TModernCardPreviewPosition read FPreviewPosition write SetPreviewPosition default mcppCenter;
    property TitleFont: TFont index 0 read GetTextFont write SetTextFont stored StoreTextFont;
    property SubtitleFont: TFont index 1 read GetTextFont write SetTextFont stored StoreTextFont;
    property PreviewFont: TFont index 2 read GetTextFont write SetTextFont stored StoreTextFont;
    property FooterFont: TFont index 3 read GetTextFont write SetTextFont stored StoreTextFont;
    property OKButtonFont: TFont index 4 read GetTextFont write SetTextFont stored StoreTextFont;
    property CancelButtonFont: TFont index 5 read GetTextFont write SetTextFont stored StoreTextFont;
    property Title: TCaption index 0 read GetText write SetText;
    property Subtitle: TCaption index 1 read GetText write SetText;
    property PreviewText: TCaption index 2 read GetText write SetText;
    property FooterText: TCaption index 3 read GetText write SetText;
    property Primary: Boolean read GetPrimary write SetPrimary default False;
    property OKButtonCaption: TCaption index 4 read GetText write SetText;
    property CancelButtonCaption: TCaption index 5 read GetText write SetText;
    property PreviewMode: TModernCardPreview read FPreviewMode write SetPreviewMode default mcpText;
    property PreviewImageFit: TModernCardImageFit read FPreviewImageFit write SetPreviewImageFit default mcifCover;
    property PreviewPicture: TPicture read GetPicture write SetPicture;
    property ContentPadding: Integer read FContentPadding write SetContentPadding default 16;
    property OnOKButtonClick: TNotifyEvent read FOnOKButtonClick write FOnOKButtonClick;
    property OnCancelButtonClick: TNotifyEvent read FOnCancelButtonClick write FOnCancelButtonClick;
    // Legacy names are read from existing forms and saved under the new names.
    property PrimaryCaption: TCaption index 4 read GetText write SetText stored False;
    property SecondaryCaption: TCaption index 5 read GetText write SetText stored False;
    property PrimaryFont: TFont index 4 read GetTextFont write SetTextFont stored False;
    property SecondaryFont: TFont index 5 read GetTextFont write SetTextFont stored False;
    property OnPrimaryClick: TNotifyEvent read FOnOKButtonClick write FOnOKButtonClick stored False;
    property OnSecondaryClick: TNotifyEvent read FOnCancelButtonClick write FOnCancelButtonClick stored False;
  end;

implementation

uses
  SysUtils, Math, LCLIntf, LCLType, ModernThemeManager;

type
  TCardPreviewImage = class(TImage)
  protected
    procedure Paint; override;
  public
    function DestRect: TRect; override;
  end;

function TCardPreviewImage.DestRect: TRect;
var
  Card: TModernCard;
  DrawWidth, DrawHeight, HeightAtFullWidth, WidthAtFullHeight: Integer;
begin
  if (Picture.Width <= 0) or (Picture.Height <= 0) then
    Exit(inherited DestRect);
  Card := TModernCard(Parent);
  DrawWidth := Width;
  DrawHeight := Height;
  HeightAtFullWidth := Max(1, MulDiv(Width, Picture.Height, Picture.Width));
  WidthAtFullHeight := Max(1, MulDiv(Height, Picture.Width, Picture.Height));
  case Card.PreviewImageFit of
    mcifCover:
      begin
        DrawWidth := Max(Width, WidthAtFullHeight);
        DrawHeight := Max(Height, HeightAtFullWidth);
      end;
    mcifContain:
      begin
        DrawWidth := Min(Width, WidthAtFullHeight);
        DrawHeight := Min(Height, HeightAtFullWidth);
      end;
    mcifCenter:
      begin
        DrawWidth := Card.Scale96ToFont(Picture.Width);
        DrawHeight := Card.Scale96ToFont(Picture.Height);
      end;
    mcifFitHeight: DrawWidth := WidthAtFullHeight;
    mcifFitWidth: DrawHeight := HeightAtFullWidth;
  end;
  Result := Rect(0, 0, DrawWidth, DrawHeight);
  Types.OffsetRect(Result, (Width - DrawWidth) div 2, (Height - DrawHeight) div 2);
end;

procedure TCardPreviewImage.Paint;
const
  ArcSteps = 8;
  CornerOrder: array[0..3] of TModernCorner = (mcTopLeft, mcTopRight, mcBottomRight, mcBottomLeft);
var
  Outline: array[0..4 * (ArcSteps + 1) - 1] of TPoint;
  Bounds: TRect;
  X, Y, CornerIndex, Step, PointCount, SavedDC, Radius: Integer;
  Card: TModernCard;
  Corners: TModernCorners;
  Target: TCanvas;
  Angle: Double;
  ClipRegion: HRGN;
  DC: HDC;
begin
  if not Visible or (Picture.Graphic = nil) or Picture.Graphic.Empty then Exit;
  Card := TModernCard(Parent);
  Card.PreviewClip(Bounds, Radius);
  Corners := Card.Corners;
  Types.OffsetRect(Bounds, -Left, -Top);
  Target := inherited Canvas;
  DC := Target.Handle;
  SavedDC := SaveDC(DC);
  try
    IntersectClipRect(DC, Max(0, Bounds.Left), Max(0, Bounds.Top),
      Min(Width, Bounds.Right), Min(Height, Bounds.Bottom));
    if (Radius > 0) and (Corners <> []) then
    begin
      PointCount := 0;
      for CornerIndex := 0 to 3 do
      begin
        if CornerIndex in [0, 3] then X := Bounds.Left else X := Bounds.Right;
        if CornerIndex in [0, 1] then Y := Bounds.Top else Y := Bounds.Bottom;
        if CornerOrder[CornerIndex] in Corners then
        begin
          if CornerIndex in [0, 3] then Inc(X, Radius) else Dec(X, Radius);
          if CornerIndex in [0, 1] then Inc(Y, Radius) else Dec(Y, Radius);
          for Step := 0 to ArcSteps do
          begin
            Angle := Pi * (2 + CornerIndex + Step / ArcSteps) / 2;
            Outline[PointCount] := Point(X + Round(Radius * Cos(Angle)), Y + Round(Radius * Sin(Angle)));
            Inc(PointCount);
          end;
        end
        else
        begin
          Outline[PointCount] := Point(X, Y);
          Inc(PointCount);
        end;
      end;
      ClipRegion := CreatePolygonRgn(@Outline[0], PointCount, WINDING);
      if ClipRegion <> 0 then
      try
        ExtSelectClipRgn(DC, ClipRegion, RGN_AND);
      finally
        DeleteObject(ClipRegion);
      end;
    end;
    inherited Paint;
  finally
    RestoreDC(DC, SavedDC);
    Target.Refresh;
  end;
end;

constructor TModernCard.Create(AOwner: TComponent);

  function CreateLabel: TModernPanelLabel;
  begin
    Result := TModernPanelLabel.Create(Self);
    Result.ControlStyle := Result.ControlStyle + [csNoDesignSelectable];
    Result.AutoSize := False;
    Result.Transparent := True;
    Result.ShowAccelChar := False;
    Result.Parent := Self;
  end;

  function CreateButton: TModernPanelAction;
  begin
    Result := TModernPanelAction.Create(Self);
    Result.ControlStyle := Result.ControlStyle + [csNoDesignSelectable];
    Result.Visible := False;
    Result.Parent := Self;
  end;

begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csAcceptsControls];
  FContentPadding := 16;
  FPreviewSpacing := 16;
  FShowButtons := ModernCardAllButtons;
  FTitleLabel := CreateLabel;
  FSubtitleLabel := CreateLabel;
  FPreviewLabel := CreateLabel;
  FPreviewLabel.WordWrap := True;
  FPreviewLabel.ControlStyle := FPreviewLabel.ControlStyle + [csNoDesignVisible];
  FFooterLabel := CreateLabel;
  FPreviewImage := TCardPreviewImage.Create(Self);
  FPreviewImage.ControlStyle := FPreviewImage.ControlStyle + [csNoDesignSelectable, csNoDesignVisible];
  FPreviewImage.Visible := False;
  FPreviewImage.Parent := Self;
  FPreviewImage.OnPictureChanged := @ContentChanged;
  FCancelButton := CreateButton;
  FCancelButton.Button.OnClick := @CancelButtonClick;
  FOKButton := CreateButton;
  FOKButton.Button.OnClick := @OKButtonClick;
  OKButtonTone := mbtPrimary;
  FTextFonts := TModernPanelTextFonts.Create(Self, @TextFontChanged);
  FTextFonts.Add(FTitleLabel, True, 0, mtsTitle);
  FTextFonts.Add(FSubtitleLabel);
  FTextFonts.Add(FPreviewLabel);
  FTextFonts.Add(FFooterLabel);
  FTextFonts.Add(FOKButton);
  FTextFonts.Add(FCancelButton);
  FTextFonts.Apply;
  LayoutContent;
end;

destructor TModernCard.Destroy;
begin
  FreeAndNil(FTextFonts);
  inherited Destroy;
end;

class function TModernCard.GetControlClassDefaultSize: TSize;
begin
  Result := Size(320, 240);
end;

function TModernCard.GetText(Index: Integer): TCaption;
begin
  case Index of
    0:
      Result := FTitleLabel.Caption;
    1:
      Result := FSubtitleLabel.Caption;
    2:
      Result := FPreviewLabel.Caption;
    3:
      Result := FFooterLabel.Caption;
    4:
      Result := FOKButton.Caption;
    5:
      Result := FCancelButton.Caption;
  end;
end;

procedure TModernCard.SetText(Index: Integer; const AValue: TCaption);
begin
  if GetText(Index) = AValue then
    Exit;
  case Index of
    0:
      FTitleLabel.Caption      := AValue;
    1:
      FSubtitleLabel.Caption   := AValue;
    2:
      FPreviewLabel.Caption    := AValue;
    3:
      FFooterLabel.Caption     := AValue;
    4:
      FOKButton.Caption   := AValue;
    5:
      FCancelButton.Caption := AValue;
  end;
  ContentChanged(Self);
end;

function TModernCard.GetPicture: TPicture;
begin
  Result := FPreviewImage.Picture;
end;

procedure TModernCard.SetPicture(AValue: TPicture);
begin
  FPreviewImage.Picture.Assign(AValue);
end;

procedure TModernCard.SetPreviewImageFit(AValue: TModernCardImageFit);
begin
  if FPreviewImageFit = AValue then Exit;
  FPreviewImageFit := AValue;
  FPreviewImage.Invalidate;
end;

procedure TModernCard.SetPreviewMode(AValue: TModernCardPreview);
begin
  if FPreviewMode = AValue then
    Exit;
  FPreviewMode := AValue;
  ContentChanged(Self);
end;

procedure TModernCard.SetPreviewSpacing(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FPreviewSpacing = AValue then Exit;
  FPreviewSpacing := AValue;
  ContentChanged(Self);
end;

procedure TModernCard.SetPreviewPosition(AValue: TModernCardPreviewPosition);
begin
  if FPreviewPosition = AValue then Exit;
  FPreviewPosition := AValue;
  ContentChanged(Self);
end;

procedure TModernCard.SetShowButtons(AValue: TModernCardButtons);
begin
  if FShowButtons = AValue then Exit;
  FShowButtons := AValue;
  ContentChanged(Self);
end;

function TModernCard.GetOKButton: TModernButton;
begin
  Result := FOKButton.Button;
end;

function TModernCard.GetCancelButton: TModernButton;
begin
  Result := FCancelButton.Button;
end;

function TModernCard.GetOKButtonTone: TModernBadgeTone;
begin
  Result := OKButton.Tone;
end;

function TModernCard.GetCancelButtonTone: TModernBadgeTone;
begin
  Result := CancelButton.Tone;
end;

procedure TModernCard.SetOKButtonTone(AValue: TModernBadgeTone);
begin
  OKButton.Tone := AValue;
end;

procedure TModernCard.SetCancelButtonTone(AValue: TModernBadgeTone);
begin
  CancelButton.Tone := AValue;
end;

function TModernCard.HasPreview: Boolean;
begin
  if FPreviewMode = mcpText then
    Result := PreviewText <> ''
  else
    Result := (FPreviewImage.Picture.Graphic <> nil) and not FPreviewImage.Picture.Graphic.Empty;
end;

function TModernCard.PreviewSpacingPixels: Integer;
begin
  if FPreviewMode = mcpText then
    Result := Scale96ToFont(FPreviewSpacing)
  else
    Result := 0;
end;

function TModernCard.PreviewHeight(AWidth: Integer): Integer;
begin
  if FPreviewMode = mcpImage then
    Result := MulDiv(AWidth, FPreviewImage.Picture.Height, Max(1, FPreviewImage.Picture.Width))
  else
    Result := FPreviewLabel.MeasureContent(Max(1, AWidth - 2 * PreviewSpacingPixels)).cy +
      2 * PreviewSpacingPixels;
end;

procedure TModernCard.PreviewClip(out Bounds: TRect; out Radius: Integer);
var
  Stroke: Integer;
begin
  Bounds := SurfaceRect;
  Stroke := 0;
  if EffectiveBorderColor <> clNone then Stroke := Max(1, Scale96ToFont(1));
  Radius := 0;
  if RoundedCorners then
    Radius := Max(0, Min(Scale96ToFont(CornerRadius),
      Min(Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top) div 2) - Stroke);
  InflateRect(Bounds, -Stroke, -Stroke);
end;

procedure TModernCard.SetContentPadding(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FContentPadding = AValue then
    Exit;
  FContentPadding := AValue;
  ContentChanged(Self);
end;

procedure TModernCard.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  // Constructor-owned controls are restored from the published content properties.
  for I := 0 to ControlCount - 1 do
    if (Controls[I].Owner = Root) and not ((Root = Self) and (csNoDesignSelectable in
      Controls[I].ControlStyle)) then
      Proc(Controls[I]);
end;

procedure TModernCard.Loaded;
begin
  inherited Loaded;
  ContentChanged(Self);
end;

procedure TModernCard.AdjustClientRect(var ARect: TRect);
begin
  inherited AdjustClientRect(ARect);
  InflateRect(ARect, -Scale96ToFont(FContentPadding), -Scale96ToFont(FContentPadding));
end;

procedure TModernCard.Resize;
begin
  LayoutContent;
  inherited Resize;
end;

procedure TModernCard.ThemeChanged;
begin
  inherited ThemeChanged;
  if FTextFonts <> nil then
  begin
    FTextFonts.Apply;
    ContentChanged(Self);
  end;
end;

procedure TModernCard.SurfaceLayoutChanged;
begin
  inherited SurfaceLayoutChanged;
  ContentChanged(Self);
end;

procedure TModernCard.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  if FTextFonts <> nil then
    FTextFonts.Apply;
  ContentChanged(Self);
end;

function TModernCard.GetTextFont(Index: Integer): TFont;
begin
  Result := FTextFonts.GetFont(Index);
end;

procedure TModernCard.SetTextFont(Index: Integer; Value: TFont);
begin
  FTextFonts.SetFont(Index, Value);
end;

function TModernCard.StoreTextFont(Index: Integer): Boolean;
begin
  Result := FTextFonts.IsCustomized(Index);
end;

procedure TModernCard.TextFontChanged(Sender: TObject);
begin
  ContentChanged(Self);
  Invalidate;
end;

procedure TModernCard.ContentChanged(Sender: TObject);
begin
  if (FTextFonts = nil) or ([csLoading, csDestroying] * ComponentState <> []) then
    Exit;
  InvalidatePreferredSize;
  if AutoSize then
    AdjustSize;
  LayoutContent;
end;

procedure TModernCard.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  Content, Button, Preview: TSize;
  ButtonWidth, ButtonHeight, Gap, PreviewWidth: Integer;
  Margins: TSize;

  procedure MeasureLabel(LabelControl: TModernPanelLabel; MinHeight, AfterGap: Integer);
  var
    Needed: TSize;
  begin
    if LabelControl.Caption = '' then
      Exit;
    Needed     := LabelControl.MeasureContent;
    Content.cx := Max(Content.cx, Needed.cx);
    Inc(Content.cy, Max(MinHeight, Needed.cy) + AfterGap);
  end;

  procedure MeasureButton(ButtonControl: TModernPanelAction);
  begin
    if ButtonControl.Caption = '' then
      Exit;
    ButtonControl.GetPreferredSize(ButtonWidth, ButtonHeight);
    if Button.cx > 0 then
      Inc(Button.cx, Gap);
    Inc(Button.cx, Max(Scale96ToFont(80), ButtonWidth));
    Button.cy := Max(Button.cy, ButtonHeight);
  end;

begin
  if FTextFonts = nil then
    Exit;
  Content := Size(0, 0);
  Button  := Size(0, 0);
  PreviewWidth := 0;
  Gap     := Scale96ToFont(8);
  MeasureLabel(FTitleLabel, Scale96ToFont(20), Gap);
  MeasureLabel(FSubtitleLabel, Scale96ToFont(20), Gap);
  MeasureLabel(FFooterLabel, Scale96ToFont(20), Gap);
  if HasPreview then
  begin
    if FPreviewMode = mcpText then
    begin
      Preview := FPreviewLabel.MeasureContent;
      PreviewWidth := Preview.cx + 2 * PreviewSpacingPixels;
      Inc(Content.cy, Preview.cy + 2 * PreviewSpacingPixels);
    end
    else
    begin
      PreviewWidth := Scale96ToFont(FPreviewImage.Picture.Width);
      Inc(Content.cy, Scale96ToFont(FPreviewImage.Picture.Height));
    end;
  end;
  if mcbOK in FShowButtons then MeasureButton(FOKButton);
  if mcbCancel in FShowButtons then MeasureButton(FCancelButton);
  if Button.cx > 0 then
  begin
    Content.cx := Max(Content.cx, Button.cx);
    Inc(Content.cy, Max(Scale96ToFont(32), Button.cy) + Gap);
  end;
  Margins := ContentMargins;
  if (FPreviewPosition = mcppTop) and HasPreview then
    Inc(Content.cy, Gap - Scale96ToFont(FContentPadding));
  PreferredWidth := Max(Max(1, Content.cx) + Margins.cx,
    PreviewWidth + Margins.cx - 2 * Scale96ToFont(FContentPadding));
  PreferredHeight := Max(1, Content.cy) + Margins.cy;
end;

procedure TModernCard.LayoutContent;
var
  LeftEdge, Gap, AvailableWidth, TopEdge, BottomEdge, ButtonHeight, OKWidth, CancelWidth,
  OKHeight, CancelHeight: Integer;
  HaveOK, HaveCancel: Boolean;
  Area, PreviewArea, Surface: TRect;

  function LabelHeight(ALabel: TModernPanelLabel): Integer;
  begin
    Result := 0;
    if ALabel.Caption <> '' then
      Result := Max(Scale96ToFont(20), ALabel.MeasureContent.cy) + Gap;
  end;

  procedure PlaceLabel(ALabel: TLabel; FromBottom: Boolean);
  var
    LabelWidth, LabelHeight: Integer;
  begin
    ALabel.Visible := (ALabel.Caption <> '') and (AvailableWidth > 0) and (BottomEdge > TopEdge);
    if not ALabel.Visible then
      Exit;
    ALabel.GetPreferredSize(LabelWidth, LabelHeight);
    LabelHeight := Min(BottomEdge - TopEdge, Max(Scale96ToFont(20), LabelHeight));
    if FromBottom then
    begin
      Dec(BottomEdge, LabelHeight);
      ALabel.SetBounds(LeftEdge, BottomEdge, AvailableWidth, LabelHeight);
      BottomEdge := Max(TopEdge, BottomEdge - Gap);
    end
    else
    begin
      ALabel.SetBounds(LeftEdge, TopEdge, AvailableWidth, LabelHeight);
      TopEdge := Min(BottomEdge, TopEdge + LabelHeight + Gap);
    end;
  end;

begin
  if (FOKButton = nil) or (csLoading in ComponentState) or (csDestroying in ComponentState) then
    Exit;
  Gap  := Scale96ToFont(8);
  Area := ClientRect;
  AdjustClientRect(Area);
  LeftEdge   := Area.Left;
  AvailableWidth := Max(0, Area.Right - LeftEdge);
  TopEdge    := Area.Top;
  BottomEdge := Max(TopEdge, Area.Bottom);

  DisableAlign;
  try
    FOKButton.GetPreferredSize(OKWidth, OKHeight);
    FCancelButton.GetPreferredSize(CancelWidth, CancelHeight);
    HaveOK := (mcbOK in FShowButtons) and (OKButtonCaption <> '');
    HaveCancel := (mcbCancel in FShowButtons) and (CancelButtonCaption <> '');
    if not HaveOK then OKHeight := 0;
    if not HaveCancel then CancelHeight := 0;
    ButtonHeight := Max(Scale96ToFont(32), Max(OKHeight, CancelHeight));
    FOKButton.Visible := HaveOK and (AvailableWidth > 0) and (BottomEdge - TopEdge >= ButtonHeight);
    FCancelButton.Visible := HaveCancel and (AvailableWidth > Ord(HaveOK) * (Gap + 1)) and
      (BottomEdge - TopEdge >= ButtonHeight);
    if FOKButton.Visible or FCancelButton.Visible then
    begin
      Dec(BottomEdge, ButtonHeight);
      if not FOKButton.Visible then
        OKWidth := 0
      else
      begin
        OKWidth := Min(Max(Scale96ToFont(80), OKWidth), AvailableWidth);
        if FCancelButton.Visible then
          OKWidth := Min(OKWidth, AvailableWidth - Gap -
            Min(Max(Scale96ToFont(80), CancelWidth), (AvailableWidth - Gap) div 2));
        FOKButton.SetBounds(LeftEdge + AvailableWidth - OKWidth,
          BottomEdge, OKWidth, ButtonHeight);
      end;
      if FCancelButton.Visible then
      begin
        if OKWidth > 0 then
          Inc(OKWidth, Gap);
        CancelWidth := Min(Max(Scale96ToFont(80), CancelWidth), AvailableWidth - OKWidth);
        FCancelButton.SetBounds(LeftEdge + AvailableWidth - OKWidth - CancelWidth,
          BottomEdge, CancelWidth, ButtonHeight);
      end;
      BottomEdge := Max(TopEdge, BottomEdge - Gap);
    end;

    Surface := SurfaceRect;
    PreviewArea := Rect(Surface.Left, TopEdge, Surface.Right, BottomEdge);
    if (FPreviewPosition = mcppTop) and HasPreview then
    begin
      PreviewArea.Top := Min(TopEdge, Surface.Top);
      PreviewArea.Bottom := Max(PreviewArea.Top, Min(
        PreviewArea.Top + PreviewHeight(Surface.Right - Surface.Left),
        BottomEdge - LabelHeight(FTitleLabel) - LabelHeight(FSubtitleLabel) -
        LabelHeight(FFooterLabel) - Gap));
      if not IsRectEmpty(PreviewArea) then
        TopEdge := PreviewArea.Bottom + Gap;
    end;
    PlaceLabel(FTitleLabel, False);
    PlaceLabel(FSubtitleLabel, False);
    PlaceLabel(FFooterLabel, True);
    if FPreviewPosition = mcppCenter then
    begin
      PreviewArea.Top := TopEdge;
      PreviewArea.Bottom := BottomEdge;
    end;
    InflateRect(PreviewArea, -PreviewSpacingPixels, -PreviewSpacingPixels);
    FPreviewLabel.Visible := HasPreview and (FPreviewMode = mcpText) and not IsRectEmpty(PreviewArea);
    FPreviewImage.Visible := HasPreview and (FPreviewMode = mcpImage) and not IsRectEmpty(PreviewArea);
    if FPreviewLabel.Visible then FPreviewLabel.BoundsRect := PreviewArea;
    if FPreviewImage.Visible then
    begin
      FPreviewImage.BoundsRect := PreviewArea;
      FPreviewImage.Invalidate;
    end;
  finally
    EnableAlign;
  end;
end;

function TModernCard.GetPrimary: Boolean;
begin
  Result := FOKButton.Button.Primary;
end;

procedure TModernCard.SetPrimary(AValue: Boolean);
begin
  FOKButton.Button.Primary := AValue;
end;

procedure TModernCard.OKButtonClick(Sender: TObject);
begin
  if Assigned(FOnOKButtonClick) then
    FOnOKButtonClick(Self);
end;

procedure TModernCard.CancelButtonClick(Sender: TObject);
begin
  if Assigned(FOnCancelButtonClick) then
    FOnCancelButtonClick(Self);
end;

end.
