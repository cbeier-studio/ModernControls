unit ModernHyperlink;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Controls, Graphics, ImgList, LCLType, LMessages, ModernThemeManager;

type
  TModernHyperlink = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FURL: string;
    FActivationKey: Word;
    FShowFocusBorder: Boolean;
    FHoverFont: TFont;
    FGlyph: TBitmap;
    FImages: TCustomImageList;
    FImageLink: TChangeLink;
    FImageIndex, FImageWidth: Integer;
    FDisabledColor: TColor;
    procedure SetGlyph(Value: TBitmap);
    procedure SetImages(Value: TCustomImageList);
    procedure SetImageIndex(Value: Integer);
    procedure SetImageWidth(Value: Integer);
    procedure ContentChanged(Sender: TObject);
    function ResolveImage(out Resolution: TScaledImageListResolution): TSize;
    procedure SetHoverFont(Value: TFont);
    procedure SetDisabledColor(Value: TColor);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure SetShowFocusBorder(Value: Boolean);
    procedure CMParentColorChanged(var Message: TLMessage); message CM_PARENTCOLORCHANGED;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    class function GetControlClassDefaultSize: TSize; override;
    procedure TextChanged; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure ChangeScale(Multiplier, Divider: Integer); override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure Loaded; override;
    {$IFDEF LCLCocoa}
    procedure CreateWnd; override;
    {$ENDIF}
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure EnabledChanged; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Click; override;
  published
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property URL: string read FURL write FURL;
    property AutoSize default False;
    property Glyph: TBitmap read FGlyph write SetGlyph;
    property Images: TCustomImageList read FImages write SetImages;
    property ImageIndex: Integer read FImageIndex write SetImageIndex default -1;
    property ImageWidth: Integer read FImageWidth write SetImageWidth default 0;
    property HoverFont: TFont read FHoverFont write SetHoverFont;
    property DisabledColor: TColor read FDisabledColor write SetDisabledColor default clDefault;
    property Align;
    property Anchors;
    property BiDiMode;
    property BorderSpacing;
    property Caption;
    property Color default clDefault;
    property Constraints;
    property Cursor default crHandPoint;
    property Enabled;
    property Font;
    property Hint;
    property ParentBiDiMode;
    property ParentColor default True;
    property ParentFont;
    property ParentShowHint;
    property ShowFocusBorder: Boolean read FShowFocusBorder write SetShowFocusBorder default True;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property OnClick;
    property OnKeyDown;
    property OnKeyUp;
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
    property OnEnter;
    property OnExit;
    property OnKeyPress;
    property OnUTF8KeyPress;
  end;

implementation

uses
  Math, SysUtils, LCLIntf, ModernButton;

class function TModernHyperlink.GetControlClassDefaultSize: TSize;
begin
  Result := Size(160, 32);
end;

function TModernHyperlink.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernHyperlink.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

constructor TModernHyperlink.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FHoverFont := TFont.Create;
  FHoverFont.OnChange := @ContentChanged;
  FGlyph  := TBitmap.Create;
  FGlyph.OnChange := @ContentChanged;
  FImageLink := TChangeLink.Create;
  FImageLink.OnChange := @ContentChanged;
  FImageIndex := -1;
  FDisabledColor := clDefault;
  Color   := clDefault;
  ParentColor := True;
  ParentBackground := True;
  Cursor  := crHandPoint;
  AccessibleRole := larButton;
  TabStop := True;
  FShowFocusBorder := True;
  SetBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

destructor TModernHyperlink.Destroy;
begin
  SetImages(nil);
  FreeAndNil(FImageLink);
  FreeAndNil(FGlyph);
  FreeAndNil(FHoverFont);
  inherited Destroy;
end;

procedure TModernHyperlink.SetHoverFont(Value: TFont);
begin
  FHoverFont.Assign(Value);
end;

procedure TModernHyperlink.SetGlyph(Value: TBitmap);
begin
  FGlyph.Assign(Value);
end;

procedure TModernHyperlink.SetImages(Value: TCustomImageList);
begin
  if FImages = Value then
    Exit;
  if FImages <> nil then
  begin
    FImages.UnRegisterChanges(FImageLink);
    FImages.RemoveFreeNotification(Self);
  end;
  FImages := Value;
  if FImages <> nil then
  begin
    FImages.FreeNotification(Self);
    FImages.RegisterChanges(FImageLink);
  end;
  ContentChanged(Self);
end;

procedure TModernHyperlink.SetImageIndex(Value: Integer);
begin
  if FImageIndex = Value then
    Exit;
  FImageIndex := Value;
  ContentChanged(Self);
end;

procedure TModernHyperlink.SetImageWidth(Value: Integer);
begin
  Value := Max(0, Value);
  if FImageWidth = Value then
    Exit;
  FImageWidth := Value;
  ContentChanged(Self);
end;

procedure TModernHyperlink.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FImages) then
    SetImages(nil);
end;

function TModernHyperlink.ResolveImage(out Resolution: TScaledImageListResolution): TSize;
begin
  Resolution := Default(TScaledImageListResolution);
  if (FImages <> nil) and (FImageIndex >= 0) and (FImageIndex < FImages.Count) then
  begin
    Resolution := FImages.ResolutionForPPI[FImageWidth, Font.PixelsPerInch, GetCanvasScaleFactor];
    if Resolution.Valid then
      Exit(Resolution.Size);
  end;
  Result := Size(0, 0);
  if (FGlyph <> nil) and not FGlyph.Empty then
    Result := Size(Max(1, Scale96ToFont(FGlyph.Width)), Max(1, Scale96ToFont(FGlyph.Height)));
end;

procedure TModernHyperlink.ContentChanged(Sender: TObject);
begin
  InvalidatePreferredSize;
  if AutoSize and not (csDestroying in ComponentState) then
    AdjustSize;
  Invalidate;
end;

procedure TModernHyperlink.SetDisabledColor(Value: TColor);
begin
  if FDisabledColor = Value then
    Exit;
  FDisabledColor := Value;
  Invalidate;
end;

procedure TModernHyperlink.ChangeScale(Multiplier, Divider: Integer);
begin
  if (FHoverFont <> nil) and (FHoverFont.Height <> 0) and (Multiplier <> Divider) then
    FHoverFont.Height := MulDiv(FHoverFont.Height, Multiplier, Divider);
  inherited ChangeScale(Multiplier, Divider);
end;

procedure TModernHyperlink.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  DC: HDC;
  MeasuringCanvas: TCanvas;
  TextSize, HoverSize, ImageSize: TSize;
  Resolution: TScaledImageListResolution;
begin
  DC := GetDC(0);
  if DC = 0 then
    Exit;
  try
    MeasuringCanvas := TCanvas.Create;
    try
      MeasuringCanvas.Handle := DC;
      MeasuringCanvas.Font.Assign(Font);
      TextSize := MeasuringCanvas.TextExtent(Caption);
      if (FHoverFont <> nil) and not FHoverFont.IsDefault then
      begin
        MeasuringCanvas.Font.Assign(FHoverFont);
        HoverSize   := MeasuringCanvas.TextExtent(Caption);
        TextSize.cx := Max(TextSize.cx, HoverSize.cx);
        TextSize.cy := Max(TextSize.cy, HoverSize.cy);
      end;
      ImageSize      := ResolveImage(Resolution);
      PreferredWidth := TextSize.cx + ImageSize.cx + 2 * Scale96ToFont(4);
      if (ImageSize.cx > 0) and (Caption <> '') then
        Inc(PreferredWidth, Scale96ToFont(4));
      PreferredHeight := Max(1, Max(TextSize.cy, ImageSize.cy));
    finally
      MeasuringCanvas.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end;
end;

procedure TModernHyperlink.MouseEnter;
begin
  Invalidate;
  inherited MouseEnter;
end;

procedure TModernHyperlink.MouseLeave;
begin
  Invalidate;
  inherited MouseLeave;
end;

procedure TModernHyperlink.SetShowFocusBorder(Value: Boolean);
begin
  if FShowFocusBorder = Value then
    Exit;
  FShowFocusBorder := Value;
  Invalidate;
end;

procedure TModernHyperlink.TextChanged;
begin
  inherited TextChanged;
  AccessibleName := Caption;
  InvalidatePreferredSize;
  if AutoSize and not (csDestroying in ComponentState) then
    AdjustSize;
  Invalidate;
end;

procedure TModernHyperlink.CMParentColorChanged(var Message: TLMessage);
begin
  inherited;
  ParentBackground := ParentColor;
end;

procedure TModernHyperlink.Loaded;
begin
  inherited Loaded;
  ParentBackground := ParentColor;
end;

{$IFDEF LCLCocoa}
procedure TModernHyperlink.CreateWnd;
begin
  inherited CreateWnd;
  PrepareModernAlphaWindow(Self);
end;
{$ENDIF}

procedure TModernHyperlink.Paint;
var
  TextBounds, ImageBounds: TRect;
  ImageSize: TSize;
  Resolution: TScaledImageListResolution;
  ImageX, ImageY: Integer;
  Style: TTextStyle;
  Palette: TModernTheme;
  Hovered: Boolean;
begin
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if ParentColor then
    PaintModernParentBackground(Self, Canvas)
  else
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := GetRGBColorResolvingParent;
    Canvas.FillRect(ClientRect);
  end;
  Canvas.Brush.Style := bsClear;
  Hovered := IsEnabled and MouseInClient and (FHoverFont <> nil) and not FHoverFont.IsDefault;
  if Hovered then
    Canvas.Font.Assign(FHoverFont)
  else
    Canvas.Font.Assign(Font);
  if IsEnabled then
  begin
    if Palette <> nil then
      Canvas.Font.Color := Palette.EffectiveAccentColor
    else
    if Canvas.Font.Color = clDefault then
      Canvas.Font.Color := clHighlight;
  end
  else
  if Palette <> nil then
    Canvas.Font.Color := Palette.MutedTextColor
  else
  if FDisabledColor = clDefault then
    Canvas.Font.Color := clGrayText
  else
    Canvas.Font.Color := FDisabledColor;

  TextBounds := ClientRect;
  InflateRect(TextBounds, -Scale96ToFont(4), -Ord(not AutoSize));
  if IsRectEmpty(TextBounds) then
    Exit;
  ImageSize := ResolveImage(Resolution);
  if (ImageSize.cx > 0) and (ImageSize.cx <= TextBounds.Right - TextBounds.Left) and
    (ImageSize.cy <= TextBounds.Bottom - TextBounds.Top) then
  begin
    ImageY := (ClientHeight - ImageSize.cy) div 2;
    if UseRightToLeftAlignment then
    begin
      ImageX := TextBounds.Right - ImageSize.cx;
      TextBounds.Right := ImageX - Scale96ToFont(4);
    end
    else
    begin
      ImageX := TextBounds.Left;
      TextBounds.Left := ImageX + ImageSize.cx + Scale96ToFont(4);
    end;
    if Resolution.Valid then
      Resolution.Draw(Canvas, ImageX, ImageY, FImageIndex, IsEnabled)
    else
    begin
      ImageBounds := Bounds(ImageX, ImageY, ImageSize.cx, ImageSize.cy);
      Canvas.StretchDraw(ImageBounds, FGlyph);
    end;
  end;
  Style := Canvas.TextStyle;
  Style.Opaque := False;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.Clipping := True;
  Style.ShowPrefix := False;
  Style.RightToLeft := UseRightToLeftReading;
  if UseRightToLeftAlignment then
    Style.Alignment := taRightJustify
  else
    Style.Alignment := taLeftJustify;
  if not IsRectEmpty(TextBounds) then
    Canvas.TextRect(TextBounds, TextBounds.Left, TextBounds.Top, Caption, Style);
  if ShowFocusBorder and Focused and IsEnabled then
    if Palette = nil then
      Canvas.DrawFocusRect(ClientRect)
    else
    if Palette.FocusColor <> clNone then
    begin
      Canvas.Pen.Style := psSolid;
      Canvas.Pen.Width := Scale96ToFont(1);
      Canvas.Pen.Color := Palette.FocusColor;
      Canvas.Rectangle(ClientRect);
    end;
end;

procedure TModernHyperlink.Click;
begin
  if not IsEnabled or ([csDesigning, csLoading, csDestroying] * ComponentState <> []) then
    Exit;
  if Assigned(OnClick) then
    inherited Click
  else
  if FURL <> '' then
    OpenURL(FURL);
end;

procedure TModernHyperlink.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and not (csDesigning in ComponentState) and CanFocus then
    SetFocus;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TModernHyperlink.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  if Message.CharCode in [VK_RETURN, VK_SPACE] then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

procedure TModernHyperlink.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (Key in [VK_RETURN, VK_SPACE]) and (Shift = []) and Focused and IsEnabled then
  begin
    if FActivationKey = 0 then
      FActivationKey := Key;
    Key := 0;
  end;
end;

procedure TModernHyperlink.KeyUp(var Key: Word; Shift: TShiftState);
var
  Activate: Boolean;
  ReleasedKey: Word;
begin
  ReleasedKey := Key;
  inherited KeyUp(Key, Shift);
  if (FActivationKey = 0) or (ReleasedKey <> FActivationKey) then
    Exit;
  Activate := Key = ReleasedKey;
  FActivationKey := 0;
  if Activate then
  begin
    Key := 0;
    if Focused then
      Click;
  end;
end;

procedure TModernHyperlink.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernHyperlink.DoExit;
begin
  FActivationKey := 0;
  Invalidate;
  inherited DoExit;
end;

procedure TModernHyperlink.EnabledChanged;
begin
  inherited EnabledChanged;
  FActivationKey := 0;
  Invalidate;
end;

end.
