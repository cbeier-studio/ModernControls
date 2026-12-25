unit ModernSplitButton;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Buttons, Controls, Graphics, GraphType, ImgList, Menus, LMessages,
  ModernBadge, ModernThemeManager;

type
  TModernSplitButtonPart = (msbpNone, msbpPrimary, msbpDropDown);

  TModernSplitButton = class(TCustomControl)
  private
    FDoubleClickGuard: PBoolean;
    FDropDownMenu: TPopupMenu;
    FPrimary, FDown, FRoundedCorners: Boolean;
    FButtonGlyph: TButtonGlyph;
    FImages: TCustomImageList;
    FImageChangeLink: TChangeLink;
    FImageWidth: Integer;
    FImageIndexes: array[TButtonState] of TImageIndex;
    FTone: TModernBadgeTone;
    FDropDownWidth, FDropDownSpacing, FCornerRadius: Integer;
    FHotPart, FPressedPart: TModernSplitButtonPart;
    FThemeBinding: TModernControlTheme;
    FColors: array[0..3] of TColor;
    function GetGlyph: TBitmap;
    procedure SetGlyph(Value: TBitmap);
    function IsGlyphStored: Boolean;
    procedure SetImages(Value: TCustomImageList);
    procedure ImageChanged(Sender: TObject);
    function GetImageIndex(State: TButtonState): TImageIndex;
    procedure SetImageIndex(State: TButtonState; Value: TImageIndex);
    procedure SetImageWidth(Value: Integer);
    procedure SetDown(Value: Boolean);
    procedure UpdateContentMetrics;
    function ResolveImage(State: TButtonState; out Resolution: TScaledImageListResolution;
      out Index: Integer; out Effect: TGraphicsDrawEffect): Boolean;
    procedure PaintButton;
    procedure PaintPrimaryContent(const Bounds: TRect; Ink: TColor);
    function ScaleMetric(Value: Integer): Integer;
    function GetPartBounds(Part: TModernSplitButtonPart): TRect;
    function HitTest(X, Y: Integer): TModernSplitButtonPart;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    function GetStateColor(Index: Integer): TColor;
    procedure SetStateColor(Index: Integer; Value: TColor);
    procedure SetTone(Value: TModernBadgeTone);
    procedure SetPrimary(AValue: Boolean);
    procedure SetDropDownMenu(Value: TPopupMenu);
    procedure SetDropDownWidth(Value: Integer);
    procedure SetDropDownSpacing(Value: Integer);
    procedure SetRoundedCorners(Value: Boolean);
    procedure SetColor(Value: TColor); override;
    procedure SetCornerRadius(Value: Integer);
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    {$IFDEF LCLCocoa}
    procedure CreateWnd; override;
{$ENDIF}
    procedure Paint; override;
    procedure TextChanged; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure CaptureChanged; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Click; override;
    procedure DropDown;
  published
    property Align;
    property Anchors;
    property AutoSize default False;
    property BiDiMode;
    property BorderSpacing;
    property Caption;
    property Color default clBtnFace;
    property Constraints;
    property Enabled;
    property Font;
    property Hint;
    property ParentBiDiMode;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property Tone: TModernBadgeTone read FTone write SetTone default mbtNeutral;
    property Primary: Boolean read FPrimary write SetPrimary default False;
    property Down: Boolean read FDown write SetDown default False;
    property Glyph: TBitmap read GetGlyph write SetGlyph stored IsGlyphStored;
    property Images: TCustomImageList read FImages write SetImages;
    property ImageIndex: TImageIndex index bsUp read GetImageIndex write SetImageIndex default -1;
    property ImageWidth: Integer read FImageWidth write SetImageWidth default 0;
    property DisabledImageIndex: TImageIndex index bsDisabled read GetImageIndex write SetImageIndex default -1;
    property HotImageIndex: TImageIndex index bsHot read GetImageIndex write SetImageIndex default -1;
    property PressedImageIndex: TImageIndex index bsDown read GetImageIndex write SetImageIndex default -1;
    property SelectedImageIndex: TImageIndex index bsExclusive read GetImageIndex write SetImageIndex default -1;
    property DropDownMenu: TPopupMenu read FDropDownMenu write SetDropDownMenu;
    property DropDownWidth: Integer read FDropDownWidth write SetDropDownWidth default 28;
    property DropDownSpacing: Integer read FDropDownSpacing write SetDropDownSpacing default 2;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property HoverColor: TColor index 0 read GetStateColor write SetStateColor default clBtnHighlight;
    property PressedColor: TColor index 1 read GetStateColor write SetStateColor default clBtnShadow;
    property DisabledColor: TColor index 2 read GetStateColor write SetStateColor default clBtnFace;
    property BorderColor: TColor index 3 read GetStateColor write SetStateColor default clBtnShadow;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnClick;
    property OnDblClick;
    property OnContextPopup;
    property OnPaint;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
    property OnChangeBounds;
  end;

implementation

uses
  Math, Forms, LCLType, LCLIntf, ModernButton;

class function TModernSplitButton.GetControlClassDefaultSize: TSize;
begin
  Result := Size(144, 32);
end;

constructor TModernSplitButton.Create(AOwner: TComponent);
var
  State: TButtonState;
begin
  inherited Create(AOwner);
  FButtonGlyph     := TButtonGlyph.Create;
  FButtonGlyph.IsDesigning := csDesigning in ComponentState;
  FButtonGlyph.OnChange := @ImageChanged;
  FImageChangeLink := TChangeLink.Create;
  FImageChangeLink.OnChange := @ImageChanged;
  for State := Low(TButtonState) to High(TButtonState) do
    FImageIndexes[State] := -1;
  ControlStyle := ControlStyle - [csClickEvents, csCaptureMouse] + [csDoubleClicks];
  Color      := clBtnFace;
  ParentBackground := True;
  ControlStyle := ControlStyle - [csOpaque];
  FColors[0] := clBtnHighlight;
  FColors[1] := clBtnShadow;
  FColors[2] := clBtnFace;
  FColors[3] := clBtnShadow;
  FDropDownWidth := 28;
  FDropDownSpacing := 2;
  FCornerRadius := 4;
  FRoundedCorners := True;
  TabStop    := True;
  SetBounds(0, 0, GetControlClassDefaultSize.cx, GetControlClassDefaultSize.cy);
end;

destructor TModernSplitButton.Destroy;
begin
  if FDoubleClickGuard <> nil then FDoubleClickGuard^ := False;
  SetDropDownMenu(nil);
  SetImages(nil);
  FImageChangeLink.Free;
  FButtonGlyph.Free;
  TModernControlTheme.Bind(Self, FThemeBinding, nil);
  inherited Destroy;
end;

function TModernSplitButton.GetGlyph: TBitmap;
begin
  Result := FButtonGlyph.Glyph;
end;

procedure TModernSplitButton.SetGlyph(Value: TBitmap);
begin
  FButtonGlyph.Glyph := Value;
end;

function TModernSplitButton.IsGlyphStored: Boolean;
begin
  Result := not Glyph.Empty;
end;

procedure TModernSplitButton.SetImages(Value: TCustomImageList);
begin
  if FImages = Value then
    Exit;
  if FImages <> nil then
  begin
    FImages.UnRegisterChanges(FImageChangeLink);
    FImages.RemoveFreeNotification(Self);
  end;
  FImages := Value;
  if FImages <> nil then
  begin
    FImages.FreeNotification(Self);
    FImages.RegisterChanges(FImageChangeLink);
  end;
  UpdateContentMetrics;
end;

procedure TModernSplitButton.ImageChanged(Sender: TObject);
begin
  UpdateContentMetrics;
end;

function TModernSplitButton.GetImageIndex(State: TButtonState): TImageIndex;
begin
  Result := FImageIndexes[State];
end;

procedure TModernSplitButton.SetImageIndex(State: TButtonState; Value: TImageIndex);
begin
  if FImageIndexes[State] = Value then
    Exit;
  FImageIndexes[State] := Value;
  UpdateContentMetrics;
end;

procedure TModernSplitButton.SetImageWidth(Value: Integer);
begin
  Value := Max(0, Value);
  if FImageWidth = Value then
    Exit;
  FImageWidth := Value;
  UpdateContentMetrics;
end;

procedure TModernSplitButton.SetDown(Value: Boolean);
begin
  if FDown = Value then
    Exit;
  FDown := Value;
  Invalidate;
end;

function TModernSplitButton.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernSplitButton.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

function TModernSplitButton.GetStateColor(Index: Integer): TColor;
begin
  Result := FColors[Index];
end;

procedure TModernSplitButton.SetStateColor(Index: Integer; Value: TColor);
begin
  if FColors[Index] = Value then
    Exit;
  FColors[Index] := Value;
  Invalidate;
end;

procedure TModernSplitButton.SetDropDownWidth(Value: Integer);
begin
  Value := EnsureRange(Value, 1, High(SmallInt));
  if FDropDownWidth = Value then
    Exit;
  FDropDownWidth := Value;
  UpdateContentMetrics;
end;

procedure TModernSplitButton.SetDropDownSpacing(Value: Integer);
begin
  Value := EnsureRange(Value, 0, High(SmallInt));
  if FDropDownSpacing = Value then
    Exit;
  FDropDownSpacing := Value;
end;

procedure TModernSplitButton.SetRoundedCorners(Value: Boolean);
begin
  if FRoundedCorners = Value then
    Exit;
  FRoundedCorners := Value;
  Invalidate;
end;

procedure TModernSplitButton.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := True;
  ControlStyle     := ControlStyle - [csOpaque];
end;

{$IFDEF LCLCocoa}
procedure TModernSplitButton.CreateWnd;
begin
  inherited CreateWnd;
  PrepareModernAlphaWindow(Self);
end;
{$ENDIF}

procedure TModernSplitButton.SetCornerRadius(Value: Integer);
begin
  Value := EnsureRange(Value, 0, High(SmallInt));
  if FCornerRadius = Value then
    Exit;
  FCornerRadius := Value;
  Invalidate;
end;

procedure TModernSplitButton.SetDropDownMenu(Value: TPopupMenu);
begin
  if FDropDownMenu = Value then
    Exit;
  if FDropDownMenu <> nil then
  begin
    if FDropDownMenu.PopupComponent = Self then
      FDropDownMenu.PopupComponent := nil;
    FDropDownMenu.RemoveFreeNotification(Self);
  end;
  FDropDownMenu := Value;
  if FDropDownMenu <> nil then
    FDropDownMenu.FreeNotification(Self);
  Invalidate;
end;

procedure TModernSplitButton.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then
    Exit;
  if AComponent = FImages then
    SetImages(nil);
  if AComponent = FDropDownMenu then
  begin
    FDropDownMenu := nil;
    Invalidate;
  end;
end;

function TModernSplitButton.ScaleMetric(Value: Integer): Integer;
begin
  if GetParentDesignControl(Self) = nil then
    Exit(Value);
  Result := Scale96ToForm(Value);
end;

function TModernSplitButton.GetPartBounds(Part: TModernSplitButtonPart): TRect;
var
  SplitWidth: Integer;
begin
  Result     := ClientRect;
  SplitWidth := Min(ScaleMetric(FDropDownWidth), ClientWidth div 2);
  if UseRightToLeftAlignment then
  begin
    if Part = msbpDropDown then
      Result.Right := SplitWidth
    else
      Result.Left  := SplitWidth;
  end
  else
  begin
    if Part = msbpDropDown then
      Result.Left  := ClientWidth - SplitWidth
    else
      Result.Right := ClientWidth - SplitWidth;
  end;
end;

function TModernSplitButton.HitTest(X, Y: Integer): TModernSplitButtonPart;
begin
  Result := msbpNone;
  if PtInRect(GetPartBounds(msbpPrimary), Point(X, Y)) then
    Result := msbpPrimary
  else
  if (FDropDownMenu <> nil) and PtInRect(GetPartBounds(msbpDropDown), Point(X, Y)) then
    Result := msbpDropDown;
end;

procedure TModernSplitButton.SetTone(Value: TModernBadgeTone);
begin
  if FTone = Value then
    Exit;
  FTone := Value;
  Invalidate;
end;

procedure TModernSplitButton.SetPrimary(AValue: Boolean);
begin
  if FPrimary = AValue then
    Exit;
  FPrimary := AValue;
  Invalidate;
end;

procedure TModernSplitButton.UpdateContentMetrics;
begin
  if csDestroying in ComponentState then
    Exit;
  InvalidatePreferredSize;
  if AutoSize then
    AdjustSize;
  Invalidate;
end;

function TModernSplitButton.ResolveImage(State: TButtonState; out Resolution: TScaledImageListResolution;
  out Index: Integer; out Effect: TGraphicsDrawEffect): Boolean;
begin
  Index := -1;
  if FImages <> nil then
  begin
    Resolution := FImages.ResolutionForPPI[ImageWidth, Font.PixelsPerInch, GetCanvasScaleFactor];
    Index      := FImageIndexes[State];
    Effect     := gdeNormal;
    if (Index < 0) or not Resolution.Valid or (Index >= Resolution.Count) then
    begin
      Index := ImageIndex;
      if State = bsDisabled then
        Effect := gdeDisabled;
    end;
  end;
  if (Index < 0) or not Resolution.Valid or (Index >= Resolution.Count) then
    FButtonGlyph.GetImageIndexAndEffect(State, Font.PixelsPerInch,
      GetCanvasScaleFactor, Resolution, Index, Effect);
  Result := (Index >= 0) and Resolution.Valid and (Index < Resolution.Count);
end;

procedure TModernSplitButton.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  Bitmap: TBitmap;
  TextSize, ImageSize: TSize;
  State: TButtonState;
  Resolution: TScaledImageListResolution;
  Effect: TGraphicsDrawEffect;
  Index, MenuWidth, ContentWidth: Integer;
begin
  TextSize := Size(0, 0);
  if Caption <> '' then
  begin
    Bitmap := TBitmap.Create;
    try
      Bitmap.SetSize(1, 1);
      Bitmap.Canvas.Font.Assign(Font);
      TextSize := Bitmap.Canvas.TextExtent(Caption);
    finally
      Bitmap.Free;
    end;
  end;

  ImageSize := Size(0, 0);
  // Keep the same bounds when the active image changes with interaction.
  if FButtonGlyph <> nil then
    for State := Low(TButtonState) to High(TButtonState) do
      if ResolveImage(State, Resolution, Index, Effect) then
      begin
        ImageSize.cx := Max(ImageSize.cx, Resolution.Width);
        ImageSize.cy := Max(ImageSize.cy, Resolution.Height);
      end;

  MenuWidth    := ScaleMetric(DropDownWidth);
  ContentWidth := TextSize.cx + ImageSize.cx + 2 * ScaleMetric(8);
  if (TextSize.cx > 0) and (ImageSize.cx > 0) then
    Inc(ContentWidth, ScaleMetric(4));
  // Hit testing reserves at most half the control for the menu.
  PreferredWidth  := MenuWidth + Max(MenuWidth, ContentWidth);
  PreferredHeight := Max(ScaleMetric(GetControlClassDefaultSize.cy), Max(TextSize.cy, ImageSize.cy) +
    2 * ScaleMetric(4));
end;

procedure TModernSplitButton.PaintPrimaryContent(const Bounds: TRect; Ink: TColor);
var
  Area, TextBounds: TRect;
  State: TButtonState;
  Resolution: TScaledImageListResolution;
  Effect: TGraphicsDrawEffect;
  Index, Padding, AvailableWidth, TextWidth, Gap, X, Y, SavedDC: Integer;
  Style: TTextStyle;
begin
  Area    := Bounds;
  Padding := Min(ScaleMetric(8), (Area.Right - Area.Left) div 2);
  InflateRect(Area, -Padding, 0);
  AvailableWidth := Area.Right - Area.Left;
  if AvailableWidth <= 0 then
    Exit;

  State := bsUp;
  if not IsEnabled then
    State := bsDisabled
  else
  if (FHotPart = msbpPrimary) and (FPressedPart = msbpPrimary) then
    State := bsDown
  else
  if Down then
    State := bsExclusive
  else
  if FHotPart = msbpPrimary then
    State := bsHot;

  Canvas.Font.Assign(Font);
  Canvas.Font.Color := Ink;
  TextBounds := Area;
  if ResolveImage(State, Resolution, Index, Effect) then
  begin
    Gap := ScaleMetric(4);
    if Caption = '' then
      Gap     := 0;
    TextWidth := Min(Canvas.TextWidth(Caption), Max(0, AvailableWidth - Resolution.Width - Gap));
    if TextWidth = 0 then
      Gap := 0;
    X     := Area.Left + (AvailableWidth - Resolution.Width - Gap - TextWidth) div 2;
    Y     := Area.Top + (Area.Bottom - Area.Top - Resolution.Height) div 2;
    TextBounds.Left := X + Resolution.Width + Gap;
    TextBounds.Right := TextBounds.Left + TextWidth;
    if UseRightToLeftAlignment then
    begin
      TextBounds.Left  := X;
      TextBounds.Right := X + TextWidth;
      Inc(X, TextWidth + Gap);
    end;
    SavedDC := SaveDC(Canvas.Handle);
    try
      IntersectClipRect(Canvas.Handle, Area.Left, Area.Top, Area.Right, Area.Bottom);
      Resolution.Draw(Canvas, X, Y, Index, Effect);
    finally
      RestoreDC(Canvas.Handle, SavedDC);
    end;
  end;

  if (Caption = '') or (TextBounds.Right <= TextBounds.Left) then
    Exit;
  Style := Canvas.TextStyle;
  Style.Alignment := taCenter;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.Clipping := True;
  Style.EndEllipsis := True;
  Style.ShowPrefix := False;
  Style.RightToLeft := UseRightToLeftReading;
  Canvas.Brush.Style := bsClear;
  Canvas.TextRect(TextBounds, TextBounds.Left, TextBounds.Top, Caption, Style);
end;

procedure TModernSplitButton.Paint;
begin
  PaintButton;
  inherited Paint;
end;

procedure TModernSplitButton.PaintButton;
var
  Palette: TModernTheme;
  Backdrop, Surface, Hover, Pressed, Disabled, Border, Ink, Muted: TColor;
  Fill, Stroke, Divider, EmphasisFill, EmphasisInk: TColor;
  Part: TModernSplitButtonPart;
  R: TRect;
  Radius, HalfSpan, HalfDepth, DividerX: Integer;
  ButtonPressed, ButtonHot, UseEmphasis: Boolean;
begin
  Backdrop := ModernParentSurfaceColor(Self);
  Surface  := GetRGBColorResolvingParent;
  Hover    := HoverColor;
  Pressed  := PressedColor;
  Disabled := DisabledColor;
  Border   := BorderColor;
  Ink      := Font.Color;
  if Ink = clDefault then
    Ink   := clBtnText;
  Muted   := clGrayText;
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    Surface  := Palette.EffectiveButtonColor;
    Hover    := Palette.HoverColor;
    Pressed  := Palette.SelectionColor;
    Disabled := Palette.CanvasColor;
    if Border <> clNone then
      Border := Palette.BorderColor;
    Ink      := Palette.TextColor;
    Muted    := Palette.MutedTextColor;
  end;

  UseEmphasis := IsEnabled and ModernButtonEmphasis(Tone, Primary, Palette, Backdrop, EmphasisFill, EmphasisInk);
  Divider     := Border;
  if (Palette <> nil) and (Border <> clNone) then
    Divider := Palette.EffectiveDividerColor;
  if UseEmphasis and (Border <> clNone) then
    Divider := EmphasisInk;

  ButtonHot := FHotPart <> msbpNone;
  ButtonPressed := Down or (ButtonHot and (FHotPart = FPressedPart));
  Fill   := Surface;
  Stroke := Border;
  if not IsEnabled then
  begin
    Fill := Disabled;
    Ink  := Muted;
  end
  else
  if UseEmphasis then
  begin
    Fill := EmphasisFill;
    Ink  := EmphasisInk;
    if (Tone <> mbtNeutral) and (ButtonHot or ButtonPressed) then
      Fill := ModernButtonToneShade(Fill, Ink, ButtonPressed);
    if Stroke <> clNone then
    begin
      Stroke := Fill;
      if ButtonHot or ButtonPressed then
        Stroke := Ink;
    end;
  end
  else
  if ButtonPressed then
    Fill := Pressed
  else
  if ButtonHot then
    Fill := Hover
  else
  if (Palette <> nil) and (Palette.ButtonColor <> clDefault) and (Palette.ButtonColor <> clNone) then
    Ink := ModernContrastColor(Fill);

  Radius := 0;
  if RoundedCorners then
    Radius := Min(ScaleMetric(Min(FCornerRadius, Max(ClientWidth, ClientHeight))),
      Min(ClientWidth, ClientHeight) div 2);
  {$IFDEF LCLCocoa}
  if Radius > 0 then ClearModernAlphaWindow(Self);
{$ELSE}
  if Radius > 0 then
    PaintModernSurface(Canvas, ClientRect, Backdrop);
  {$ENDIF}
  DrawModernRoundedRect(Canvas, ClientRect, Radius, Max(1, ScaleMetric(1)),
    Fill, Stroke, clNone, GetCanvasScaleFactor);

  for Part := msbpPrimary to msbpDropDown do
  begin
    R := GetPartBounds(Part);
    if (R.Right <= R.Left) or (R.Bottom <= R.Top) then
      Continue;
    if Part = msbpPrimary then
      PaintPrimaryContent(R, Ink)
    else
    begin
      HalfSpan  := Min(ScaleMetric(4), (R.Right - R.Left - 2) div 2);
      HalfDepth := Min(ScaleMetric(2), (R.Bottom - R.Top - 2) div 2);
      if (HalfSpan > 0) and (HalfDepth > 0) then
        DrawModernChevron(Canvas, R, HalfSpan, HalfDepth, Max(1, ScaleMetric(1)),
          Ink, mcdDown, GetCanvasScaleFactor);
    end;
  end;

  if Divider <> clNone then
  begin
    R := GetPartBounds(msbpDropDown);
    if R.Right <= R.Left then
      Exit;
    DividerX := R.Left;
    if UseRightToLeftAlignment then
      DividerX := R.Right;
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := Divider;
    Canvas.FillRect(DividerX, 0, DividerX + Max(1, ScaleMetric(1)), ClientHeight);
  end;
end;

procedure TModernSplitButton.TextChanged;
begin
  inherited TextChanged;
  UpdateContentMetrics;
end;

procedure TModernSplitButton.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernSplitButton.DoExit;
begin
  FPressedPart := msbpNone;
  if MouseCapture then
    MouseCapture := False;
  Invalidate;
  inherited DoExit;
end;

procedure TModernSplitButton.CaptureChanged;
begin
  if not MouseCapture then
  begin
    FPressedPart := msbpNone;
    Invalidate;
  end;
  inherited CaptureChanged;
end;

procedure TModernSplitButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  DoubleClick, Alive: Boolean;
  PreviousGuard: PBoolean;
begin
  if (Button = mbLeft) and IsEnabled then
  begin
    if CanFocus then
      SetFocus;
    FHotPart     := HitTest(X, Y);
    FPressedPart := FHotPart;
    if (FPressedPart <> msbpNone) and HandleAllocated then
      MouseCapture := True;
    Invalidate;
  end;
  DoubleClick := (Button = mbLeft) and (ssDouble in Shift) and
    (FPressedPart <> msbpNone) and Assigned(OnDblClick);
  if not DoubleClick then
  begin
    inherited MouseDown(Button, Shift, X, Y);
    Exit;
  end;
  Alive := True;
  PreviousGuard := FDoubleClickGuard;
  FDoubleClickGuard := @Alive;
  try
    inherited MouseDown(Button, Shift, X, Y);
    if Alive and IsEnabled then DblClick;
  finally
    if Alive then FDoubleClickGuard := PreviousGuard
    else if PreviousGuard <> nil then PreviousGuard^ := False;
  end;
end;

procedure TModernSplitButton.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Part: TModernSplitButtonPart;
begin
  Part := HitTest(X, Y);
  if Part <> FHotPart then
  begin
    FHotPart := Part;
    Invalidate;
  end;
  inherited MouseMove(Shift, X, Y);
end;

procedure TModernSplitButton.MouseLeave;
begin
  FHotPart := msbpNone;
  Invalidate;
  inherited MouseLeave;
end;

procedure TModernSplitButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Part: TModernSplitButtonPart;
begin
  Part := msbpNone;
  if Button = mbLeft then
  begin
    FHotPart := HitTest(X, Y);
    if FHotPart = FPressedPart then
      Part := FPressedPart;
    FPressedPart := msbpNone;
    if MouseCapture then
      MouseCapture := False;
    Invalidate;
  end;
  inherited MouseUp(Button, Shift, X, Y);
  case Part of
    msbpPrimary:
      Click;
    msbpDropDown:
      DropDown;
  end;
end;

procedure TModernSplitButton.Click;
begin
  if IsEnabled then
    inherited Click;
end;

procedure TModernSplitButton.DropDown;
var
  Origin: TPoint;
begin
  if not IsEnabled or (FDropDownMenu = nil) or (Parent = nil) then
    Exit;
  Origin := ClientToScreen(Point(0, ClientHeight + ScaleMetric(FDropDownSpacing)));
  FDropDownMenu.PopupComponent := Self;
  FDropDownMenu.PopUp(Origin.X, Origin.Y);
end;

procedure TModernSplitButton.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if not IsEnabled then
    Exit;
  if ((Shift = []) and (Key in [VK_F4, VK_DOWN])) or ((Shift = [ssAlt]) and (Key = VK_DOWN)) then
  begin
    Key := 0;
    DropDown;
  end
  else
  if (Shift = []) and (Key in [VK_RETURN, VK_SPACE]) then
  begin
    Key := 0;
    Click;
  end;
end;

procedure TModernSplitButton.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS or DLGC_WANTCHARS;
  if Message.CharCode = VK_RETURN then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

end.
