unit ModernButton;

{$mode objfpc}{$H+}
{$modeswitch nestedprocvars}
{$IFDEF LCLCocoa}{$modeswitch objectivec1}{$ENDIF}

interface

uses
  Classes, Types, Buttons, Controls, Graphics, Menus, ModernBadge, ModernThemeManager, IntfGraphics;

type
  TModernChevronDirection = (mcdDown, mcdUp, mcdLeft, mcdRight);
  TModernButtonBadgePosition = (
    mbbpRight,
    mbbpLeft,
    mbbpTop,
    mbbpBottom,
    mbbpTopRight,
    mbbpTopLeft,
    mbbpBottomRight,
    mbbpBottomLeft
  );

  TModernButton = class(TSpeedButton)
  private
    FThemeBinding: TModernControlTheme;
    FBadge: TModernBadge;
    FBadgeFont: TFont;
    FCustomBadgeFont: Boolean;
    FUpdatingBadgeFont: Boolean;
    FBadgePosition: TModernButtonBadgePosition;
    FDropDownMenu: TPopupMenu;
    FShowDropDownArrow: Boolean;
    FShowImage: Boolean;
    FLastSurface: TColor;
    FStateColors: array[0..2] of TColor;
    FBorderColor: TColor;
    FCornerRadius, FEmbeddedCornerRadius: Integer;
    FRoundedCorners, FPrimary: Boolean;
    FTone: TModernBadgeTone;
    procedure SetTone(Value: TModernBadgeTone);
    procedure SetPrimary(AValue: Boolean);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure SetDropDownMenu(AValue: TPopupMenu);
    procedure SetShowDropDownArrow(AValue: Boolean);
    procedure SetShowImage(AValue: Boolean);
    function GetShowBadge: Boolean;
    procedure SetShowBadge(AValue: Boolean);
    procedure SetBadgePosition(AValue: TModernButtonBadgePosition);
    function GetBadgeSize: TModernBadgeSize;
    procedure SetBadgeSize(AValue: TModernBadgeSize);
    function GetBadgeCaption: TCaption;
    procedure SetBadgeCaption(const AValue: TCaption);
    function GetBadgeColor: TColor;
    procedure SetBadgeColor(AValue: TColor);
    procedure SetBadgeFont(AValue: TFont);
    function StoreBadgeFont: Boolean;
    procedure SyncBadgeFont;
    procedure BadgeFontChanged(Sender: TObject);
    function GetBadgeTone: TModernBadgeTone;
    procedure SetBadgeTone(AValue: TModernBadgeTone);
    function GetBadgeVariant: TModernBadgeVariant;
    procedure SetBadgeVariant(AValue: TModernBadgeVariant);
    procedure UpdateContentMetrics;
    function HasVisibleImage: Boolean;
    function HasMainContent: Boolean;
    function IsInlineBadgePosition: Boolean;
    function EffectiveBadgePosition: TModernButtonBadgePosition;
    function DropDownArrowWidth: Integer;
    function MeasureBadgeSize(ACanvas: TCanvas): TSize;
    procedure PaintCornerBadge;
    procedure PaintButtonFace(const Bounds: TRect; out Surface: TColor);
    function GetStateColor(AIndex: Integer): TColor;
    procedure SetStateColor(AIndex: Integer; AValue: TColor);
    procedure SetBorderColor(AValue: TColor);
    procedure SetCornerRadius(AValue: Integer);
    procedure SetRoundedCorners(AValue: Boolean);
  protected
    function HasDropDownArrow: Boolean; virtual;
    procedure PaintChevron(const Bounds: TRect; HalfWidth, HalfHeight, StrokeWidth: Integer;
      StrokeColor: TColor; PointsUp: Boolean);
    function CurrentTheme: TModernTheme;
    function EffectiveSymbolColor(ALocalColor: TColor): TColor; virtual;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure Loaded; override;
    procedure FontChanged(Sender: TObject); override;
    function GetGlyphSize(Drawing: Boolean; PaintRect: TRect): TSize; override;
    function DrawGlyph(ACanvas: TCanvas; const AClient: TRect; const AOffset: TPoint;
      AState: TButtonState; ATransparent: Boolean; BiDiFlags: Longint): TRect; override;
    procedure Paint; override;
    procedure PaintBackground(var PaintRect: TRect); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double); override;
    procedure Click; override;
    procedure DropDown; virtual;
    procedure SetEmbeddedCornerRadius(Value: Integer);
  published
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Tone: TModernBadgeTone read FTone write SetTone default mbtNeutral;
    property Primary: Boolean read FPrimary write SetPrimary default False;
    property DropDownMenu: TPopupMenu read FDropDownMenu write SetDropDownMenu;
    property ShowDropDownArrow: Boolean read FShowDropDownArrow write SetShowDropDownArrow default True;
    property ShowImage: Boolean read FShowImage write SetShowImage default True;
    property ShowBadge: Boolean read GetShowBadge write SetShowBadge default False;
    property BadgePosition: TModernButtonBadgePosition read FBadgePosition write SetBadgePosition default mbbpRight;
    property BadgeSize: TModernBadgeSize read GetBadgeSize write SetBadgeSize default mbsMedium;
    property BadgeCaption: TCaption read GetBadgeCaption write SetBadgeCaption;
    property BadgeColor: TColor read GetBadgeColor write SetBadgeColor default clDefault;
    property BadgeFont: TFont read FBadgeFont write SetBadgeFont stored StoreBadgeFont;
    property BadgeTone: TModernBadgeTone read GetBadgeTone write SetBadgeTone default mbtNeutral;
    property BadgeVariant: TModernBadgeVariant read GetBadgeVariant write SetBadgeVariant default mbvSoft;
    property HoverColor: TColor index 0 read GetStateColor write SetStateColor default clBtnHighlight;
    property PressedColor: TColor index 1 read GetStateColor write SetStateColor default clBtnShadow;
    property DisabledColor: TColor index 2 read GetStateColor write SetStateColor default clBtnFace;
    property BorderColor: TColor read FBorderColor write SetBorderColor default clBtnShadow;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
  end;

type
  TModernCorner = (mcTopLeft, mcTopRight, mcBottomLeft, mcBottomRight);
  TModernCorners = set of TModernCorner;

const
  ModernDropDownArrowWidth = 16;
  ModernAllCorners = [mcTopLeft, mcTopRight, mcBottomLeft, mcBottomRight];

type
  TModernGlyphCoverage = function(X, Y: Double): Boolean is nested;

function CreateModernAlphaImage(Width, Height: Integer): TLazIntfImage;
procedure DrawModernGlyphMask(Canvas: TCanvas; const Area: TRect; Ink: TColor;
  CanvasScale: Double; Covers: TModernGlyphCoverage);

procedure DrawModernRoundedRect(Canvas: TCanvas; const Bounds: TRect; Radius, StrokeWidth: Integer;
  FillColor, StrokeColor: TColor; BackdropColor: TColor = clNone; CanvasScale: Double = 1;
  Rounded: TModernCorners = ModernAllCorners);
procedure DrawModernRoundedShadow(Canvas: TCanvas; const Bounds, Clip: TRect; Radius, OffsetY: Integer;
  Sigma, Opacity, CanvasScale: Double; Rounded: TModernCorners = ModernAllCorners);
procedure DrawModernChevron(Canvas: TCanvas; const Bounds: TRect; HalfSpan, HalfDepth, StrokeWidth: Integer;
  StrokeColor: TColor; Direction: TModernChevronDirection; CanvasScale: Double = 1);

procedure DrawModernTriangle(Canvas: TCanvas; const A, B, C: TPoint; FillColor, BackdropColor: TColor;
  CanvasScale: Double = 1);

procedure DrawModernCheckMark(Canvas: TCanvas; const Bounds: TRect; StrokeWidth: Integer; MarkColor: TColor); overload;
procedure DrawModernCheckMark(Canvas: TCanvas; const Bounds: TRect; StrokeWidth: Integer; MarkColor: TColor; CanvasScale: Double); overload;

procedure DrawModernCircle(Canvas: TCanvas; const Bounds: TRect; StrokeWidth: Integer;
  TrackColor, FillColor, ArcColor: TColor; StartAngle, Sweep, CanvasScale: Double);

procedure DrawModernCross(Canvas: TCanvas; const Bounds: TRect; HalfSpan, StrokeWidth: Integer;
  StrokeColor: TColor; CanvasScale: Double);

procedure DrawModernMagnifier(Canvas: TCanvas; const Bounds: TRect; StrokeColor: TColor; CanvasScale: Double);
procedure DrawModernClock(Canvas: TCanvas; const Bounds: TRect; StrokeColor: TColor; CanvasScale: Double);

{$IFDEF LCLCocoa}
procedure PrepareModernAlphaWindow(Control: TWinControl);
procedure ClearModernAlphaWindow(Control: TWinControl);
{$ENDIF}

function ModernParentSurfaceColor(Control: TControl): TColor;
function ModernHasCustomParentSurface(Control: TControl): Boolean;
function ModernBlendColor(Base, Overlay: TColor; OverlayPercent: Integer): TColor;
procedure PaintModernParentBackground(Control: TCustomControl; Canvas: TCanvas);
procedure PaintModernSurface(Canvas: TCanvas; const Bounds: TRect; Surface: TColor);

function ModernButtonEmphasis(Tone: TModernBadgeTone; Primary: Boolean; Palette: TModernTheme;
  Backdrop: TColor; out Fill, Ink: TColor): Boolean;
function ModernButtonToneShade(Fill, Ink: TColor; Pressed: Boolean): TColor;

implementation

uses SysUtils, Math, TypInfo, FPImage, GraphType, ModernEdit, ModernPanel, ModernScrollBox, ModernStatusBar
  {$IFDEF LCLCocoa}, CocoaAll{$ELSE}, LCLIntf, LCLType{$ENDIF};

{$IFDEF LCLCocoa}
procedure PrepareModernAlphaWindow(Control: TWinControl);
var
  View: Pointer;
begin
  View := Pointer(Control.Handle);
  while (View <> nil) and NSView(View).isKindOfClass(NSScrollView) do
  begin
    NSScrollView(View).setDrawsBackground(False);
    View := Pointer(NSScrollView(View).documentView);
  end;
  if View <> nil then NSView(View).setWantsLayer(True);
end;

procedure ClearModernAlphaWindow(Control: TWinControl);
begin
  if Control.HandleAllocated and (NSGraphicsContext.currentContext <> nil) then
    NSRectFillUsingOperation(NSMakeRect(0, 0, Control.ClientWidth, Control.ClientHeight),
      NSCompositeClear);
end;
{$ENDIF}

function ModernParentSurfaceColor(Control: TControl): TColor;
var
  Parent: TWinControl;
  PanelClass: TClass;
  Background: TObject;
  ColorProperty: PPropInfo;
  Surface: TColor;
begin
  Parent := Control.Parent;
  if Parent <> nil then
  begin
    PanelClass := Parent.ClassType;
    while (PanelClass <> nil) and not PanelClass.ClassNameIs('TCustomBCPanel') do
      PanelClass := PanelClass.ClassParent;
    if PanelClass <> nil then
    begin
      // Read the optional BGRAControls panel surface without a package dependency.
      Background := GetObjectProp(Parent, 'Background', TPersistent);
      if Background <> nil then
      begin
        ColorProperty := GetPropInfo(Background, 'Color', [tkInteger]);
        if ColorProperty <> nil then
        begin
          Surface := TColor(GetOrdProp(Background, ColorProperty));
          if (Surface <> clDefault) and (Surface <> clNone) then Exit(Surface);
        end;
      end;
    end;
  end;
  if Parent is TModernStatusBar then
    Result := TModernStatusBar(Parent).PanelSurfaceColor(Control)
  else
  if Parent is TModernPanel then
    Result := TModernPanel(Parent).EffectiveSurfaceColor
  else
  if Parent is TModernScrollBox then
    Result := TModernScrollBox(Parent).EffectiveBackgroundColor
  else
  if Parent <> nil then
    Result := Parent.GetRGBColorResolvingParent
  else
    Result := clBtnFace;
end;

function ModernHasCustomParentSurface(Control: TControl): Boolean;
var
  Parent: TWinControl;
begin
  Result := False;
  if Control = nil then
    Exit;
  Parent := Control.Parent;
  Result := (Parent is TModernStatusBar) or (Parent is TModernPanel) or
    (Parent is TModernScrollBox) or
    ((Parent <> nil) and (Parent.Parent is TModernScrollBox));
end;

function ModernBlendColor(Base, Overlay: TColor; OverlayPercent: Integer): TColor;
var
  R1, G1, B1, R2, G2, B2: Byte;
  P, InvP: Integer;
begin
  P := EnsureRange(OverlayPercent, 0, 100);
  InvP := 100 - P;
  RedGreenBlue(ColorToRGB(Base), R1, G1, B1);
  RedGreenBlue(ColorToRGB(Overlay), R2, G2, B2);
  Result := RGBToColor(
    (R1 * InvP + R2 * P + 50) div 100,
    (G1 * InvP + G2 * P + 50) div 100,
    (B1 * InvP + B2 * P + 50) div 100);
end;

procedure PaintModernSurface(Canvas: TCanvas; const Bounds: TRect; Surface: TColor);
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Surface;
  Canvas.FillRect(Bounds);
end;

{$IFNDEF LCLCocoa}
type
  TModernParentPaintAccess = class(TCustomControl);
{$ENDIF}

procedure PaintModernParentBackground(Control: TCustomControl; Canvas: TCanvas);
{$IFNDEF LCLCocoa}
var
  Origin: TPoint;
  DC: HDC;
  SavedDC: Integer;
{$ENDIF}
begin
  {$IFDEF LCLCocoa}
  ClearModernAlphaWindow(Control);
  {$ELSE}
  if not (Control.Parent is TCustomControl) then Exit;
  // Native theme erasing can omit the custom-painted client surface.
  PaintModernSurface(Canvas, Control.ClientRect, ModernParentSurfaceColor(Control));
  DC := Canvas.Handle;
  SavedDC := SaveDC(DC);
  if SavedDC = 0 then Exit;
  try
    IntersectClipRect(DC, 0, 0, Control.ClientWidth, Control.ClientHeight);
    Origin := Control.Parent.ScreenToClient(Control.ClientToScreen(Point(0, 0)));
    if MoveWindowOrgEx(DC, -Origin.X, -Origin.Y) then
      TModernParentPaintAccess(Control.Parent).PaintWindow(DC);
  finally
    RestoreDC(DC, SavedDC);
    Canvas.Refresh;
  end;
  {$ENDIF}
end;

type
  TButtonClickGuard = class(TComponent)
  public
    Button: TModernButton;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  end;

procedure TButtonClickGuard.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent = Button) then
    Button := nil;
  inherited Notification(AComponent, Operation);
end;

function TModernButton.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernButton.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

procedure TModernButton.UpdateContentMetrics;
begin
  if (csLoading in ComponentState) or (csDestroying in ComponentState) then
    Exit;
  InvalidatePreferredSize;
  if AutoSize then
    AdjustSize;
  Invalidate;
end;

procedure TModernButton.SetDropDownMenu(AValue: TPopupMenu);
begin
  if FDropDownMenu = AValue then
    Exit;
  if FDropDownMenu <> nil then
  begin
    if FDropDownMenu.PopupComponent = Self then
      FDropDownMenu.PopupComponent := nil;
    FDropDownMenu.RemoveFreeNotification(Self);
  end;
  FDropDownMenu := AValue;
  if FDropDownMenu <> nil then
    FDropDownMenu.FreeNotification(Self);
  UpdateContentMetrics;
end;

procedure TModernButton.SetShowDropDownArrow(AValue: Boolean);
begin
  if FShowDropDownArrow = AValue then
    Exit;
  FShowDropDownArrow := AValue;
  if FDropDownMenu <> nil then
    UpdateContentMetrics;
end;

procedure TModernButton.SetShowImage(AValue: Boolean);
begin
  if FShowImage = AValue then
    Exit;
  FShowImage := AValue;
  UpdateContentMetrics;
end;

function TModernButton.GetShowBadge: Boolean;
begin
  Result := (FBadge <> nil) and FBadge.Visible;
end;

procedure TModernButton.SetShowBadge(AValue: Boolean);
begin
  if (FBadge = nil) or (FBadge.Visible = AValue) then
    Exit;
  FBadge.Visible := AValue;
  UpdateContentMetrics;
end;

procedure TModernButton.SetBadgePosition(AValue: TModernButtonBadgePosition);
begin
  if FBadgePosition = AValue then
    Exit;
  FBadgePosition := AValue;
  if ShowBadge then
    UpdateContentMetrics;
end;

function TModernButton.GetBadgeSize: TModernBadgeSize;
begin
  if FBadge <> nil then
    Result := FBadge.BadgeSize
  else
    Result := mbsMedium;
end;

procedure TModernButton.SetBadgeSize(AValue: TModernBadgeSize);
begin
  if (FBadge = nil) or (FBadge.BadgeSize = AValue) then
    Exit;
  FBadge.BadgeSize := AValue;
  if ShowBadge then
    UpdateContentMetrics;
end;

function TModernButton.GetBadgeCaption: TCaption;
begin
  if FBadge <> nil then
    Result := FBadge.Caption
  else
    Result := '';
end;

procedure TModernButton.SetBadgeCaption(const AValue: TCaption);
begin
  if (FBadge = nil) or (FBadge.Caption = AValue) then
    Exit;
  FBadge.Caption := AValue;
  if ShowBadge then
    UpdateContentMetrics;
end;

function TModernButton.GetBadgeColor: TColor;
begin
  if FBadge <> nil then
    Result := FBadge.Color
  else
    Result := clDefault;
end;

procedure TModernButton.SetBadgeColor(AValue: TColor);
begin
  if (FBadge = nil) or (FBadge.Color = AValue) then
    Exit;
  FBadge.Color := AValue;
  if ShowBadge and (BadgeTone = mbtCustom) then
    Invalidate;
end;

procedure TModernButton.SetBadgeFont(AValue: TFont);
begin
  if AValue <> nil then
  begin
    FBadgeFont.Assign(AValue);
    Exit;
  end;
  if not FCustomBadgeFont then
    Exit;
  FCustomBadgeFont := False;
  SyncBadgeFont;
  if ShowBadge then
    UpdateContentMetrics;
end;

function TModernButton.StoreBadgeFont: Boolean;
begin
  Result := FCustomBadgeFont;
end;

procedure TModernButton.SyncBadgeFont;
begin
  if (FBadgeFont = nil) or FUpdatingBadgeFont then
    Exit;
  FUpdatingBadgeFont := True;
  try
    if FCustomBadgeFont then
      FBadgeFont.PixelsPerInch := Font.PixelsPerInch
    else
      FBadgeFont.Assign(Font);
  finally
    FUpdatingBadgeFont := False;
  end;
  if FBadge <> nil then
    FBadge.Font.Assign(FBadgeFont);
end;

procedure TModernButton.BadgeFontChanged(Sender: TObject);
begin
  if FUpdatingBadgeFont or (csDestroying in ComponentState) then
    Exit;
  FCustomBadgeFont := True;
  if FBadge <> nil then
    FBadge.Font.Assign(FBadgeFont);
  if ShowBadge and not (csLoading in ComponentState) then
    UpdateContentMetrics;
end;

function TModernButton.GetBadgeTone: TModernBadgeTone;
begin
  if FBadge <> nil then
    Result := FBadge.Tone
  else
    Result := mbtNeutral;
end;

procedure TModernButton.SetBadgeTone(AValue: TModernBadgeTone);
begin
  if (FBadge = nil) or (FBadge.Tone = AValue) then
    Exit;
  FBadge.Tone := AValue;
  if ShowBadge then
    Invalidate;
end;

function TModernButton.GetBadgeVariant: TModernBadgeVariant;
begin
  if FBadge <> nil then
    Result := FBadge.Variant
  else
    Result := mbvSoft;
end;

procedure TModernButton.SetBadgeVariant(AValue: TModernBadgeVariant);
begin
  if (FBadge = nil) or (FBadge.Variant = AValue) then
    Exit;
  FBadge.Variant := AValue;
  if ShowBadge then
    Invalidate;
end;

function TModernButton.HasDropDownArrow: Boolean;
begin
  Result := FShowDropDownArrow and (FDropDownMenu <> nil);
end;

function TModernButton.HasVisibleImage: Boolean;
var
  GlyphSz: TSize;
begin
  if not FShowImage then
    Exit(False);
  GlyphSz := GetGlyphSize(False, Rect(0, 0, 0, 0));
  Result := (GlyphSz.cx > 0) and (GlyphSz.cy > 0);
end;

function TModernButton.HasMainContent: Boolean;
begin
  Result := HasVisibleImage or (ShowCaption and (Caption <> ''));
end;

function TModernButton.IsInlineBadgePosition: Boolean;
begin
  Result := FBadgePosition in [mbbpRight, mbbpLeft, mbbpTop, mbbpBottom];
end;

function TModernButton.EffectiveBadgePosition: TModernButtonBadgePosition;
begin
  Result := FBadgePosition;
  if not UseRightToLeftAlignment then
    Exit;
  case Result of
    mbbpRight:       Result := mbbpLeft;
    mbbpLeft:        Result := mbbpRight;
    mbbpTopRight:    Result := mbbpTopLeft;
    mbbpTopLeft:     Result := mbbpTopRight;
    mbbpBottomRight: Result := mbbpBottomLeft;
    mbbpBottomLeft:  Result := mbbpBottomRight;
  end;
end;

function TModernButton.DropDownArrowWidth: Integer;
begin
  Result := Scale96ToFont(ModernDropDownArrowWidth);
end;

function TModernButton.MeasureBadgeSize(ACanvas: TCanvas): TSize;
var
  SavedFont: TFont;
  Bitmap: TBitmap;
begin
  Result := Size(0, 0);
  if FBadge = nil then
    Exit;
  SyncBadgeFont;
  if FBadge.Caption = '' then
  begin
    Result := FBadge.MeasureBadge(nil);
    Exit;
  end;
  if ACanvas <> nil then
  begin
    SavedFont := TFont.Create;
    try
      SavedFont.Assign(ACanvas.Font);
      Result := FBadge.MeasureBadge(ACanvas);
    finally
      ACanvas.Font.Assign(SavedFont);
      SavedFont.Free;
    end;
    Exit;
  end;
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(1, 1);
    Result := FBadge.MeasureBadge(Bitmap.Canvas);
  finally
    Bitmap.Free;
  end;
end;

procedure TModernButton.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FDropDownMenu) then
  begin
    FDropDownMenu := nil;
    UpdateContentMetrics;
  end;
end;

procedure TModernButton.Loaded;
begin
  inherited Loaded;
  SyncBadgeFont;
  InvalidatePreferredSize;
  if AutoSize then
    AdjustSize;
  Invalidate;
end;

procedure TModernButton.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  SyncBadgeFont;
  if ShowBadge and not (csLoading in ComponentState) and not (csDestroying in ComponentState) then
    UpdateContentMetrics;
end;

procedure TModernButton.ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double);
begin
  inherited ScaleFontsPPI(AToPPI, AProportion);
  if FBadgeFont <> nil then
  begin
    FUpdatingBadgeFont := True;
    try
      if FCustomBadgeFont then
        DoScaleFontPPI(FBadgeFont, AToPPI, AProportion)
      else
        FBadgeFont.Assign(Font);
    finally
      FUpdatingBadgeFont := False;
    end;
    if FBadge <> nil then
      FBadge.Font.Assign(FBadgeFont);
  end;
end;

function TModernButton.GetGlyphSize(Drawing: Boolean; PaintRect: TRect): TSize;
begin
  if not FShowImage then
  begin
    Result.cx := 0;
    Result.cy := 0;
    Exit;
  end;
  Result := inherited GetGlyphSize(Drawing, PaintRect);
end;

function TModernButton.DrawGlyph(ACanvas: TCanvas; const AClient: TRect; const AOffset: TPoint;
  AState: TButtonState; ATransparent: Boolean; BiDiFlags: Longint): TRect;
begin
  if not FShowImage then
  begin
    Result := Rect(0, 0, 0, 0);
    Exit;
  end;
  Result := inherited DrawGlyph(ACanvas, AClient, AOffset, AState, ATransparent, BiDiFlags);
end;

procedure TModernButton.Click;
var
  Guard: TButtonClickGuard;
begin
  if (FDropDownMenu = nil) or not IsEnabled then
  begin
    inherited Click;
    Exit;
  end;
  Guard := TButtonClickGuard.Create(nil);
  try
    Guard.Button := Self;
    FreeNotification(Guard);
    inherited Click;
    if (Guard.Button <> nil) and Guard.Button.IsEnabled and
      (Guard.Button.FDropDownMenu <> nil) and not (csDestroying in Guard.Button.ComponentState) then
      Guard.Button.DropDown;
  finally
    if Guard.Button <> nil then
      Guard.Button.RemoveFreeNotification(Guard);
    Guard.Free;
  end;
end;

procedure TModernButton.DropDown;
var
  Origin: TPoint;
begin
  if not IsEnabled or (FDropDownMenu = nil) or (Parent = nil) then
    Exit;
  Origin := ClientToScreen(Point(0, ClientHeight + Scale96ToFont(2)));
  FDropDownMenu.PopupComponent := Self;
  FDropDownMenu.PopUp(Origin.X, Origin.Y);
end;

const
  SamplesPerAxis = 4;
  SampleCount    = SamplesPerAxis * SamplesPerAxis;

function CreateModernAlphaImage(Width, Height: Integer): TLazIntfImage;
var
  Description: TRawImageDescription;
begin
  // Cocoa premultiplies RGBA when importing a raster with alpha.
  {$IFDEF LCLCocoa}
  Description.Init_BPP32_R8G8B8A8_BIO_TTB(Width, Height);
{$ELSE}
  Description.Init_BPP32_B8G8R8A8_BIO_TTB(Width, Height);
  {$ENDIF}
  Result := TLazIntfImage.Create(0, 0);
  try
    Result.DataDescription := Description;
  except
    Result.Free;
    raise;
  end;
end;

constructor TModernButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FStateColors[0] := clBtnHighlight;
  FStateColors[1] := clBtnShadow;
  FStateColors[2] := clBtnFace;
  FBorderColor := clBtnShadow;
  FCornerRadius := 4;
  FEmbeddedCornerRadius := -1;
  FRoundedCorners := True;
  FShowDropDownArrow := True;
  FShowImage := True;
  FBadgePosition := mbbpRight;
  FLastSurface := clBtnFace;
  FBadgeFont := TFont.Create;
  FBadgeFont.Assign(Font);
  FBadgeFont.OnChange := @BadgeFontChanged;
  FBadge := TModernBadge.Create(Self);
  FBadge.ControlStyle := FBadge.ControlStyle - [csSetCaption];
  FBadge.AutoSize := False;
  FBadge.Visible := False;
  SyncBadgeFont;
end;

destructor TModernButton.Destroy;
begin
  SetDropDownMenu(nil);
  TModernControlTheme.Bind(Self, FThemeBinding, nil);
  FreeAndNil(FBadgeFont);
  inherited Destroy;
end;

function TModernButton.GetStateColor(AIndex: Integer): TColor;
begin
  Result := FStateColors[AIndex];
end;

procedure TModernButton.SetStateColor(AIndex: Integer; AValue: TColor);
begin
  if FStateColors[AIndex] = AValue then
    Exit;
  FStateColors[AIndex] := AValue;
  Invalidate;
end;

procedure TModernButton.SetBorderColor(AValue: TColor);
begin
  if FBorderColor = AValue then
    Exit;
  FBorderColor := AValue;
  Invalidate;
end;

procedure TModernButton.SetCornerRadius(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, High(SmallInt));
  if FCornerRadius = AValue then
    Exit;
  FCornerRadius := AValue;
  Invalidate;
end;

procedure TModernButton.SetEmbeddedCornerRadius(Value: Integer);
begin
  if FEmbeddedCornerRadius = Value then
    Exit;
  FEmbeddedCornerRadius := Value;
  Invalidate;
end;

procedure TModernButton.SetRoundedCorners(AValue: Boolean);
begin
  if FRoundedCorners = AValue then
    Exit;
  FRoundedCorners := AValue;
  Invalidate;
end;

procedure DrawModernGlyphMask(Canvas: TCanvas; const Area: TRect; Ink: TColor;
  CanvasScale: Double; Covers: TModernGlyphCoverage);
const
  SamplesPerAxis = 4;
  SampleCount = Sqr(SamplesPerAxis);
var
  Side, Pixels, X, Y, SX, SY, Coverage: Integer;
  Step, SampleX, SampleY: Double;
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  Pixel: TFPColor;
begin
  Side := Area.Width;
  if (Side <= 0) or (Ink = clNone) then Exit;
  Pixels := Max(Side, Round(Side * CanvasScale));
  Step := 10.0 / (Pixels * SamplesPerAxis);
  Pixel := TColorToFPColor(ColorToRGB(Ink));
  Image := CreateModernAlphaImage(Pixels, Pixels);
  try
    for Y := 0 to Pixels - 1 do
      for X := 0 to Pixels - 1 do
      begin
        Coverage := 0;
        for SY := 0 to SamplesPerAxis - 1 do
        begin
          SampleY := (2 * (Y * SamplesPerAxis + SY) + 1 - Pixels * SamplesPerAxis) * Step;
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            SampleX := (2 * (X * SamplesPerAxis + SX) + 1 - Pixels * SamplesPerAxis) * Step;
            if Covers(SampleX, SampleY) then Inc(Coverage);
          end;
        end;
        Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
        Image.Colors[X, Y] := Pixel;
      end;
    Bitmap := TBitmap.Create;
    try
      Bitmap.LoadFromIntfImage(Image);
      if Pixels = Side then Canvas.Draw(Area.Left, Area.Top, Bitmap)
      else Canvas.StretchDraw(Area, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

procedure DrawModernRoundedRect(Canvas: TCanvas; const Bounds: TRect; Radius, StrokeWidth: Integer;
  FillColor, StrokeColor, BackdropColor: TColor; CanvasScale: Double; Rounded: TModernCorners);
var
  CornerImages: array[0..3] of TLazIntfImage;
  Corners: array[0..3] of TBitmap;
  Fill, Stroke, Backdrop, Pixel: TFPColor;
  X, Y, SX, SY, I, Inner, Outer, FillCount, StrokeCount, Coverage, BackdropCount: Integer;
  DX, DY, DistanceSquared, InnerPixels: Double;
  CornerPixels: Integer;

  procedure SolidRect(L, T, R, B: Integer; AColor: TColor);
  begin
    if (AColor = clNone) or (L >= R) or (T >= B) then
      Exit;
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := AColor;
    Canvas.FillRect(L, T, R, B);
  end;

  procedure DrawSquareCorner(X, Y, Index: Integer);
  var
    EdgeX, EdgeY: Integer;
  begin
    SolidRect(X, Y, X + Radius, Y + Radius, FillColor);
    EdgeX := X;
    EdgeY := Y;
    if Odd(Index) then Inc(EdgeX, Radius - StrokeWidth);
    if Index >= 2 then Inc(EdgeY, Radius - StrokeWidth);
    SolidRect(EdgeX, Y, EdgeX + StrokeWidth, Y + Radius, StrokeColor);
    SolidRect(X, EdgeY, X + Radius, EdgeY + StrokeWidth, StrokeColor);
  end;

begin
  if (FillColor = clNone) and (StrokeColor = clNone) then
    Exit;
  if StrokeColor = clNone then
    StrokeWidth := 0;
  StrokeWidth := EnsureRange(StrokeWidth, 0, Min(Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top) div 2);
  if Rounded = [] then Radius := 0;
  Inner    := Max(0, Radius - StrokeWidth);
  Fill     := TColorToFPColor(ColorToRGB(FillColor));
  Stroke   := TColorToFPColor(ColorToRGB(StrokeColor));
  Backdrop := TColorToFPColor(ColorToRGB(BackdropColor));

  SolidRect(Bounds.Left + Radius, Bounds.Top, Bounds.Right - Radius,
    Bounds.Bottom, FillColor);
  SolidRect(Bounds.Left, Bounds.Top + Radius, Bounds.Left + Radius,
    Bounds.Bottom - Radius, FillColor);
  SolidRect(Bounds.Right - Radius, Bounds.Top + Radius, Bounds.Right,
    Bounds.Bottom - Radius, FillColor);
  SolidRect(Bounds.Left + Radius, Bounds.Top, Bounds.Right - Radius,
    Bounds.Top + StrokeWidth, StrokeColor);
  SolidRect(Bounds.Left + Radius, Bounds.Bottom - StrokeWidth, Bounds.Right - Radius,
    Bounds.Bottom, StrokeColor);
  SolidRect(Bounds.Left, Bounds.Top + Radius, Bounds.Left + StrokeWidth,
    Bounds.Bottom - Radius, StrokeColor);
  SolidRect(Bounds.Right - StrokeWidth, Bounds.Top + Radius, Bounds.Right,
    Bounds.Bottom - Radius, StrokeColor);
  if Radius = 0 then
    Exit;

  // Finish opaque fills before compositing the corner masks.
  for I := Low(Corners) to High(Corners) do
    if not (TModernCorner(I) in Rounded) then
    begin
      X := Bounds.Left;
      Y := Bounds.Top;
      if Odd(I) then X := Bounds.Right - Radius;
      if I >= 2 then Y := Bounds.Bottom - Radius;
      DrawSquareCorner(X, Y, I);
    end;

  // Sample in device pixels while keeping the destination in canvas coordinates.
  CornerPixels := Max(Radius, Round(Radius * CanvasScale));
  InnerPixels  := Inner * (CornerPixels / Radius);
  FillChar(Corners, SizeOf(Corners), 0);
  FillChar(CornerImages, SizeOf(CornerImages), 0);
  try
    for I := Low(Corners) to High(Corners) do
      if TModernCorner(I) in Rounded then
      begin
        Corners[I]      := TBitmap.Create;
        CornerImages[I] := CreateModernAlphaImage(CornerPixels, CornerPixels);
      end;
    for Y := 0 to CornerPixels - 1 do
      for X := 0 to CornerPixels - 1 do
      begin
        Outer     := 0;
        FillCount := 0;
        for SY := 0 to SamplesPerAxis - 1 do
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            DX := CornerPixels - X - (SX + 0.5) / SamplesPerAxis;
            DY := CornerPixels - Y - (SY + 0.5) / SamplesPerAxis;
            DistanceSquared := Sqr(DX) + Sqr(DY);
            if DistanceSquared <= Sqr(Double(CornerPixels)) then
              Inc(Outer);
            if DistanceSquared <= Sqr(InnerPixels) then
              Inc(FillCount);
          end;
        StrokeCount := Outer - FillCount;
        if FillColor = clNone then
          FillCount   := 0;
        Coverage      := FillCount + StrokeCount;
        BackdropCount := 0;
        if BackdropColor <> clNone then
        begin
          BackdropCount := SampleCount - Coverage;
          Coverage      := SampleCount;
        end;
        Pixel := colTransparent;
        if Coverage > 0 then
        begin
          Pixel.Red   := (Fill.Red * FillCount + Stroke.Red * StrokeCount + Backdrop.Red * BackdropCount) div
            Coverage;
          Pixel.Green := (Fill.Green * FillCount + Stroke.Green * StrokeCount +
            Backdrop.Green * BackdropCount) div Coverage;
          Pixel.Blue  := (Fill.Blue * FillCount + Stroke.Blue * StrokeCount + Backdrop.Blue *
            BackdropCount) div Coverage;
          Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
        end;
        if CornerImages[0] <> nil then CornerImages[0].Colors[X, Y] := Pixel;
        if CornerImages[1] <> nil then CornerImages[1].Colors[CornerPixels - 1 - X, Y] := Pixel;
        if CornerImages[2] <> nil then CornerImages[2].Colors[X, CornerPixels - 1 - Y] := Pixel;
        if CornerImages[3] <> nil then
          CornerImages[3].Colors[CornerPixels - 1 - X, CornerPixels - 1 - Y] := Pixel;
      end;
    for I := Low(Corners) to High(Corners) do
      if Corners[I] <> nil then
      begin
        Corners[I].LoadFromIntfImage(CornerImages[I]);
        X := Bounds.Left;
        Y := Bounds.Top;
        if Odd(I) then X := Bounds.Right - Radius;
        if I >= 2 then Y := Bounds.Bottom - Radius;
        if CornerPixels = Radius then
          Canvas.Draw(X, Y, Corners[I])
        else
          Canvas.StretchDraw(Rect(X, Y, X + Radius, Y + Radius), Corners[I]);
      end;
  finally
    for I := Low(Corners) to High(Corners) do
    begin
      CornerImages[I].Free;
      Corners[I].Free;
    end;
  end;
end;

procedure DrawModernRoundedShadow(Canvas: TCanvas; const Bounds, Clip: TRect; Radius, OffsetY: Integer;
  Sigma, Opacity, CanvasScale: Double; Rounded: TModernCorners);
var
  Area: TRect;
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  Kernel, Mask, Horizontal: array of Single;
  Pixel: TFPColor;
  W, H, X, Y, K, Reach, Padding: Integer;
  Scale, DX, DY, PX, PY, L, T, R, B, Curve, CornerCurve, Distance, Sum, Weight: Double;
  Corner: TModernCorner;
begin
  if (Sigma <= 0) or (Opacity <= 0) or (Bounds.Right <= Bounds.Left) or (Bounds.Bottom <= Bounds.Top) then
    Exit;
  Padding := Ceil(3 * Sigma);
  Area    := Bounds;
  OffsetRect(Area, 0, OffsetY);
  InflateRect(Area, Padding, Padding);
  if not IntersectRect(Area, Area, Clip) then
    Exit;
  Scale := Max(1.0, CanvasScale);
  W     := Ceil((Area.Right - Area.Left) * Scale);
  H     := Ceil((Area.Bottom - Area.Top) * Scale);
  Sigma := Sigma * Scale;
  Reach := Ceil(3 * Sigma);

  SetLength(Kernel, 2 * Reach + 1);
  Weight := 0;
  for K := -Reach to Reach do
  begin
    Kernel[K + Reach] := Exp(-0.5 * Sqr(K / Sigma));
    Weight := Weight + Kernel[K + Reach];
  end;
  for K := 0 to High(Kernel) do
    Kernel[K] := Kernel[K] / Weight;

  L     := (Bounds.Left - Area.Left) * Scale;
  T     := (Bounds.Top + OffsetY - Area.Top) * Scale;
  R     := (Bounds.Right - Area.Left) * Scale;
  B     := (Bounds.Bottom + OffsetY - Area.Top) * Scale;
  Curve := EnsureRange(Radius * Scale, 0.0, Min(R - L, B - T) / 2);
  SetLength(Mask, W * H);
  SetLength(Horizontal, W * H);
  for Y := 0 to H - 1 do
    for X := 0 to W - 1 do
    begin
      PX := X + 0.5;
      PY := Y + 0.5;
      CornerCurve := Curve;
      if Rounded <> ModernAllCorners then
      begin
        Corner := TModernCorner(Ord(PX >= (L + R) / 2) + 2 * Ord(PY >= (T + B) / 2));
        if not (Corner in Rounded) then CornerCurve := 0;
      end;
      DX := Max(L + CornerCurve - PX, PX - (R - CornerCurve));
      DY := Max(T + CornerCurve - PY, PY - (B - CornerCurve));
      Distance := Sqrt(Sqr(Max(0.0, DX)) + Sqr(Max(0.0, DY))) + Min(0.0, Max(DX, DY));
      Mask[Y * W + X] := EnsureRange(CornerCurve + 0.5 - Distance, 0.0, 1.0);
    end;
  for Y := 0 to H - 1 do
    for X := 0 to W - 1 do
    begin
      Sum := 0;
      for K := Max(-Reach, -X) to Min(Reach, W - 1 - X) do
        Sum := Sum + Mask[Y * W + X + K] * Kernel[K + Reach];
      Horizontal[Y * W + X] := Sum;
    end;

  Image := CreateModernAlphaImage(W, H);
  try
    Pixel := colBlack;
    for Y := 0 to H - 1 do
      for X := 0 to W - 1 do
      begin
        Sum := 0;
        for K := Max(-Reach, -Y) to Min(Reach, H - 1 - Y) do
          Sum := Sum + Horizontal[(Y + K) * W + X] * Kernel[K + Reach];
        Pixel.Alpha := Round(High(Word) * EnsureRange(Opacity * Sum, 0.0, 1.0));
        Image.Colors[X, Y] := Pixel;
      end;
    Bitmap := TBitmap.Create;
    try
      Bitmap.LoadFromIntfImage(Image);
      if Scale = 1 then
        Canvas.Draw(Area.Left, Area.Top, Bitmap)
      else
        Canvas.StretchDraw(Area, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

procedure TModernButton.PaintChevron(const Bounds: TRect; HalfWidth, HalfHeight, StrokeWidth: Integer;
  StrokeColor: TColor; PointsUp: Boolean);
begin
  if PointsUp then
    DrawModernChevron(Canvas, Bounds, HalfWidth, HalfHeight, StrokeWidth, StrokeColor, mcdUp, GetCanvasScaleFactor)
  else
    DrawModernChevron(Canvas, Bounds, HalfWidth, HalfHeight, StrokeWidth,
      StrokeColor, mcdDown, GetCanvasScaleFactor);
end;

procedure DrawModernCross(Canvas: TCanvas; const Bounds: TRect; HalfSpan, StrokeWidth: Integer;
  StrokeColor: TColor; CanvasScale: Double);
var
  Area: TRect;
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  Ink, Pixel: TFPColor;
  W, H, X, Y, SX, SY, Coverage: Integer;
  CenterX, CenterY, DX, DY, Projection, StrokeRadiusSquared: Double;
begin
  if (HalfSpan < 1) or (StrokeWidth < 1) then
    Exit;
  CenterX := (Bounds.Left + Bounds.Right) / 2;
  CenterY := (Bounds.Top + Bounds.Bottom) / 2;
  Area    := Rect(Floor(CenterX - HalfSpan - StrokeWidth / 2), Floor(CenterY - HalfSpan - StrokeWidth / 2),
    Ceil(CenterX + HalfSpan + StrokeWidth / 2), Ceil(CenterY + HalfSpan + StrokeWidth / 2));
  if not IntersectRect(Area, Area, Bounds) then
    Exit;
  W     := Max(1, Round((Area.Right - Area.Left) * CanvasScale));
  H     := Max(1, Round((Area.Bottom - Area.Top) * CanvasScale));
  StrokeRadiusSquared := Sqr(StrokeWidth / 2);
  Image := CreateModernAlphaImage(W, H);
  try
    Ink := TColorToFPColor(ColorToRGB(StrokeColor));
    for Y := 0 to H - 1 do
      for X := 0 to W - 1 do
      begin
        Coverage := 0;
        for SY := 0 to SamplesPerAxis - 1 do
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            // Reflection into one quadrant gives both diagonals identical coverage.
            DX := Abs(Area.Left + (X + (SX + 0.5) / SamplesPerAxis) * (Area.Right - Area.Left) /
              W - CenterX);
            DY := Abs(Area.Top + (Y + (SY + 0.5) / SamplesPerAxis) * (Area.Bottom - Area.Top) /
              H - CenterY);
            Projection := Min(HalfSpan, (DX + DY) / 2);
            if Sqr(DX - Projection) + Sqr(DY - Projection) <= StrokeRadiusSquared then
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
      Canvas.StretchDraw(Area, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

procedure DrawModernMagnifier(Canvas: TCanvas; const Bounds: TRect; StrokeColor: TColor; CanvasScale: Double);
var
  Area: TRect;
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  Pixel: TFPColor;
  Size, Pixels, X, Y, SX, SY, Coverage: Integer;
  U, V, DistanceSquared, Projection: Double;
const
  LensCenter   = 0.375;
  InnerRadius  = 0.203125;
  OuterRadius  = 0.296875;
  HandleStart  = 0.546875;
  HandleEnd    = 0.875;
  StrokeRadius = 0.046875;
begin
  Size := Min(Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top);
  if Size < 6 then
    Exit;
  Area.Left := Bounds.Left + (Bounds.Right - Bounds.Left - Size) div 2;
  Area.Top := Bounds.Top + (Bounds.Bottom - Bounds.Top - Size) div 2;
  Area.Right := Area.Left + Size;
  Area.Bottom := Area.Top + Size;
  Pixels := Max(Size, Round(Size * CanvasScale));
  Image := CreateModernAlphaImage(Pixels, Pixels);
  try
    Pixel := TColorToFPColor(ColorToRGB(StrokeColor));
    for Y := 0 to Pixels - 1 do
      for X := 0 to Pixels - 1 do
      begin
        Coverage := 0;
        for SY := 0 to SamplesPerAxis - 1 do
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            U := (X + (SX + 0.5) / SamplesPerAxis) / Pixels;
            V := (Y + (SY + 0.5) / SamplesPerAxis) / Pixels;
            DistanceSquared := Sqr(U - LensCenter) + Sqr(V - LensCenter);
            Projection := EnsureRange((U + V) / 2, HandleStart, HandleEnd);
            if ((DistanceSquared >= Sqr(InnerRadius)) and (DistanceSquared <= Sqr(OuterRadius))) or
              (Sqr(U - Projection) + Sqr(V - Projection) <= Sqr(StrokeRadius)) then
              Inc(Coverage);
          end;
        Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
        Image.Colors[X, Y] := Pixel;
      end;
    Bitmap := TBitmap.Create;
    try
      Bitmap.LoadFromIntfImage(Image);
      Canvas.StretchDraw(Area, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

procedure DrawModernClock(Canvas: TCanvas; const Bounds: TRect; StrokeColor: TColor; CanvasScale: Double);
var
  Area: TRect;
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  StrokeFP, Pixel: TFPColor;
  Size, Pixels, X, Y, SX, SY, Coverage: Integer;
  U, V, DistSq, HandRadiusSq, MinHandY, HourHandX: Double;
const
  Center       = 0.5;
  OuterRadius  = 0.46;
  StrokeWidth  = 0.09375;
  InnerRadius  = OuterRadius - StrokeWidth;
  HandRadius   = StrokeWidth * 0.5;
  MinHandTop   = 0.22;
  HourHandEnd  = 0.72;
begin
  Size := Min(Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top);
  if (Size < 6) or (StrokeColor = clNone) then
    Exit;
  Area.Left := Bounds.Left + (Bounds.Right - Bounds.Left - Size) div 2;
  Area.Top := Bounds.Top + (Bounds.Bottom - Bounds.Top - Size) div 2;
  Area.Right := Area.Left + Size;
  Area.Bottom := Area.Top + Size;
  Pixels := Max(Size, Round(Size * Max(1.0, CanvasScale)));
  HandRadiusSq := Sqr(HandRadius);
  Image := CreateModernAlphaImage(Pixels, Pixels);
  try
    StrokeFP := TColorToFPColor(ColorToRGB(StrokeColor));
    for Y := 0 to Pixels - 1 do
      for X := 0 to Pixels - 1 do
      begin
        Coverage := 0;
        for SY := 0 to SamplesPerAxis - 1 do
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            U := (X + (SX + 0.5) / SamplesPerAxis) / Pixels;
            V := (Y + (SY + 0.5) / SamplesPerAxis) / Pixels;
            DistSq := Sqr(U - Center) + Sqr(V - Center);
            MinHandY := EnsureRange(V, MinHandTop, Center);
            HourHandX := EnsureRange(U, Center, HourHandEnd);
            if ((DistSq >= Sqr(InnerRadius)) and (DistSq <= Sqr(OuterRadius))) or
              (Sqr(U - Center) + Sqr(V - MinHandY) <= HandRadiusSq) or
              (Sqr(U - HourHandX) + Sqr(V - Center) <= HandRadiusSq) then
              Inc(Coverage);
          end;
        if Coverage = 0 then
          Image.Colors[X, Y] := colTransparent
        else
        begin
          Pixel := StrokeFP;
          Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
          Image.Colors[X, Y] := Pixel;
        end;
      end;
    Bitmap := TBitmap.Create;
    try
      Bitmap.LoadFromIntfImage(Image);
      if Pixels = Size then
        Canvas.Draw(Area.Left, Area.Top, Bitmap)
      else
        Canvas.StretchDraw(Area, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

procedure DrawModernCircle(Canvas: TCanvas; const Bounds: TRect; StrokeWidth: Integer;
  TrackColor, FillColor, ArcColor: TColor; StartAngle, Sweep, CanvasScale: Double);
var
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  Track, Fill, Arc, Pixel: TFPColor;
  X, Y, SX, SY, Side, Pixels, TrackCount, FillCount, ArcCount, Coverage: Integer;
  Radius, Inner, Step, DX, DY, Distance, Angle, CapRadius: Double;
  StartX, StartY, EndX, EndY: Double;
begin
  Side := Min(Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top);
  if Side < 1 then
    Exit;
  Pixels := Max(Side, Round(Side * CanvasScale));
  Step  := Side / Pixels;
  Radius := Side / 2;
  Inner := Max(0, Radius - StrokeWidth);
  CapRadius := (Radius - Inner) / 2;
  StartX := Sin(StartAngle) * (Radius - CapRadius);
  StartY := -Cos(StartAngle) * (Radius - CapRadius);
  EndX  := Sin(StartAngle + Sweep) * (Radius - CapRadius);
  EndY  := -Cos(StartAngle + Sweep) * (Radius - CapRadius);
  Track := TColorToFPColor(ColorToRGB(TrackColor));
  Fill  := TColorToFPColor(ColorToRGB(FillColor));
  Arc   := TColorToFPColor(ColorToRGB(ArcColor));
  Image := CreateModernAlphaImage(Pixels, Pixels);
  try
    for Y := 0 to Pixels - 1 do
      for X := 0 to Pixels - 1 do
      begin
        FillCount  := 0;
        TrackCount := 0;
        ArcCount   := 0;
        for SY := 0 to SamplesPerAxis - 1 do
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            DX := (X + (SX + 0.5) / SamplesPerAxis) * Step - Radius;
            DY := (Y + (SY + 0.5) / SamplesPerAxis) * Step - Radius;
            Distance := Sqr(DX) + Sqr(DY);
            if Distance > Sqr(Radius) then
              Continue;
            if (ArcColor <> clNone) and (Sweep > 0) then
            begin
              if Distance >= Sqr(Inner) then
              begin
                Angle := ArcTan2(DX, -DY);
                if Angle < 0 then
                  Angle := Angle + 2 * Pi;
                Angle   := Angle - StartAngle;
                if Angle < 0 then
                  Angle := Angle + 2 * Pi;
                if Angle <= Sweep then
                begin
                  Inc(ArcCount);
                  Continue;
                end;
              end;
              if (Sqr(DX - StartX) + Sqr(DY - StartY) <= Sqr(CapRadius)) or
                (Sqr(DX - EndX) + Sqr(DY - EndY) <= Sqr(CapRadius)) then
              begin
                Inc(ArcCount);
                Continue;
              end;
            end;
            if Distance >= Sqr(Inner) then
            begin
              if TrackColor <> clNone then
                Inc(TrackCount);
            end
            else
            if FillColor <> clNone then
              Inc(FillCount);
          end;
        Coverage := TrackCount + FillCount + ArcCount;
        Pixel    := colTransparent;
        if Coverage > 0 then
        begin
          Pixel.Red   := (Track.Red * TrackCount + Fill.Red * FillCount + Arc.Red * ArcCount) div Coverage;
          Pixel.Green := (Track.Green * TrackCount + Fill.Green * FillCount + Arc.Green * ArcCount) div Coverage;
          Pixel.Blue  := (Track.Blue * TrackCount + Fill.Blue * FillCount + Arc.Blue * ArcCount) div Coverage;
          Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
        end;
        Image.Colors[X, Y] := Pixel;
      end;
    Bitmap := TBitmap.Create;
    try
      Bitmap.LoadFromIntfImage(Image);
      Canvas.StretchDraw(Bounds, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

procedure DrawModernChevron(Canvas: TCanvas; const Bounds: TRect; HalfSpan, HalfDepth, StrokeWidth: Integer;
  StrokeColor: TColor; Direction: TModernChevronDirection; CanvasScale: Double);
var
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  PixelWidth, PixelHeight: Integer;
  StepX, StepY: Double;
  Pixel: TFPColor;
  Area: TRect;
  CenterX, CenterY, DX, DY, OffsetY, Projection, LengthSquared, StrokeRadiusSquared, Sign, SampleX, SampleY: Double;
  Horizontal: Boolean;
  X, Y, SX, SY, Coverage, StrokeMargin, HalfWidth, HalfHeight: Integer;
begin
  if (HalfSpan < 1) or (HalfDepth < 1) then
    Exit;
  Horizontal := Direction in [mcdLeft, mcdRight];
  HalfWidth  := HalfSpan;
  HalfHeight := HalfDepth;
  if Horizontal then
  begin
    HalfWidth  := HalfDepth;
    HalfHeight := HalfSpan;
  end;
  CenterX := (Bounds.Left + Bounds.Right) / 2;
  CenterY := (Bounds.Top + Bounds.Bottom) / 2;
  StrokeMargin := (StrokeWidth + 1) div 2;
  Area := Rect(Max(Bounds.Left, Floor(CenterX - HalfWidth - StrokeMargin)),
    Max(Bounds.Top, Floor(CenterY - HalfHeight - StrokeMargin)), Min(Bounds.Right,
    Ceil(CenterX + HalfWidth + StrokeMargin)), Min(Bounds.Bottom, Ceil(CenterY + HalfHeight + StrokeMargin)));
  Sign := 1;
  if Direction in [mcdUp, mcdLeft] then
    Sign  := -1;
  OffsetY := 2.0 * HalfDepth;
  LengthSquared := Sqr(Double(HalfSpan)) + Sqr(OffsetY);
  StrokeRadiusSquared := Sqr(StrokeWidth / 2);
  Pixel   := TColorToFPColor(ColorToRGB(StrokeColor));
  if (Area.Right <= Area.Left) or (Area.Bottom <= Area.Top) then
    Exit;
  PixelWidth := Max(Area.Right - Area.Left, Round((Area.Right - Area.Left) * CanvasScale));
  PixelHeight := Max(Area.Bottom - Area.Top, Round((Area.Bottom - Area.Top) * CanvasScale));
  StepX := (Area.Right - Area.Left) / PixelWidth;
  StepY := (Area.Bottom - Area.Top) / PixelHeight;
  Image := CreateModernAlphaImage(PixelWidth, PixelHeight);
  try
    for Y := 0 to PixelHeight - 1 do
      for X := 0 to PixelWidth - 1 do
      begin
        Coverage := 0;
        for SY := 0 to SamplesPerAxis - 1 do
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            // Reflect both halves onto the same segment for identical coverage.
            SampleX := Area.Left + (X + (SX + 0.5) / SamplesPerAxis) * StepX - CenterX;
            SampleY := Area.Top + (Y + (SY + 0.5) / SamplesPerAxis) * StepY - CenterY;
            if Horizontal then
            begin
              DX := Abs(SampleY);
              DY := Sign * SampleX - HalfDepth;
            end
            else
            begin
              DX := Abs(SampleX);
              DY := Sign * SampleY - HalfDepth;
            end;
            Projection := EnsureRange((DX * HalfSpan - DY * OffsetY) / LengthSquared, 0.0, 1.0);
            if Sqr(DX - Projection * HalfSpan) + Sqr(DY + Projection * OffsetY) <=
              StrokeRadiusSquared then
              Inc(Coverage);
          end;
        Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
        Image.Colors[X, Y] := Pixel;
      end;
    Bitmap := TBitmap.Create;
    try
      Bitmap.LoadFromIntfImage(Image);
      if (StepX = 1) and (StepY = 1) then
        Canvas.Draw(Area.Left, Area.Top, Bitmap)
      else
        Canvas.StretchDraw(Area, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

procedure DrawModernTriangle(Canvas: TCanvas; const A, B, C: TPoint; FillColor, BackdropColor: TColor;
  CanvasScale: Double);
var
  Bounds: TRect;
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  PixelWidth, PixelHeight: Integer;
  StepX, StepY: Double;
  Fill, Backdrop, Pixel: TFPColor;
  X, Y, SX, SY, Coverage: Integer;
  PX, PY: Double;

  function Edge(const Start, Finish: TPoint): Double;
  begin
    Result := (Finish.X - Start.X) * (PY - Start.Y) - (Finish.Y - Start.Y) * (PX - Start.X);
  end;

  function ContainsSample: Boolean;
  var
    AB, BC, CA: Double;
  begin
    AB     := Edge(A, B);
    BC     := Edge(B, C);
    CA     := Edge(C, A);
    Result := ((AB >= 0) and (BC >= 0) and (CA >= 0)) or ((AB <= 0) and (BC <= 0) and (CA <= 0));
  end;

begin
  if FillColor = clNone then
    Exit;
  Bounds   := Rect(Min(A.X, Min(B.X, C.X)), Min(A.Y, Min(B.Y, C.Y)), Max(A.X, Max(B.X, C.X)),
    Max(A.Y, Max(B.Y, C.Y)));
  Fill     := TColorToFPColor(ColorToRGB(FillColor));
  Backdrop := TColorToFPColor(ColorToRGB(BackdropColor));
  if (Bounds.Right <= Bounds.Left) or (Bounds.Bottom <= Bounds.Top) then
    Exit;
  PixelWidth := Max(Bounds.Right - Bounds.Left, Round((Bounds.Right - Bounds.Left) * CanvasScale));
  PixelHeight := Max(Bounds.Bottom - Bounds.Top, Round((Bounds.Bottom - Bounds.Top) * CanvasScale));
  StepX := (Bounds.Right - Bounds.Left) / PixelWidth;
  StepY := (Bounds.Bottom - Bounds.Top) / PixelHeight;
  Image := CreateModernAlphaImage(PixelWidth, PixelHeight);
  try
    for Y := 0 to PixelHeight - 1 do
      for X := 0 to PixelWidth - 1 do
      begin
        Coverage := 0;
        for SY := 0 to SamplesPerAxis - 1 do
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            PX := Bounds.Left + (X + (SX + 0.5) / SamplesPerAxis) * StepX;
            PY := Bounds.Top + (Y + (SY + 0.5) / SamplesPerAxis) * StepY;
            if ContainsSample then
              Inc(Coverage);
          end;
        Pixel := Fill;
        if BackdropColor = clNone then
          Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount
        else
        begin
          Pixel.Red   := (Fill.Red * Coverage + Backdrop.Red * (SampleCount - Coverage)) div SampleCount;
          Pixel.Green := (Fill.Green * Coverage + Backdrop.Green * (SampleCount - Coverage)) div SampleCount;
          Pixel.Blue  := (Fill.Blue * Coverage + Backdrop.Blue * (SampleCount - Coverage)) div SampleCount;
        end;
        Image.Colors[X, Y] := Pixel;
      end;
    Bitmap := TBitmap.Create;
    try
      Bitmap.LoadFromIntfImage(Image);
      if (StepX = 1) and (StepY = 1) then
        Canvas.Draw(Bounds.Left, Bounds.Top, Bitmap)
      else
        Canvas.StretchDraw(Bounds, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

procedure DrawModernCheckMark(Canvas: TCanvas; const Bounds: TRect; StrokeWidth: Integer; MarkColor: TColor);
begin
  DrawModernCheckMark(Canvas, Bounds, StrokeWidth, MarkColor, 1);
end;

procedure DrawModernCheckMark(Canvas: TCanvas; const Bounds: TRect; StrokeWidth: Integer; MarkColor: TColor; CanvasScale: Double);
var
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  Pixel: TFPColor;
  Side, Pixels, X, Y, SX, SY, Coverage: Integer;
  SampleX, SampleY, StrokeRadiusSquared: Double;

  function CoversSegment(AX, AY, BX, BY: Double): Boolean;
  var
    DX, DY, PX, PY, Projection: Double;
  begin
    DX     := BX - AX;
    DY     := BY - AY;
    PX     := SampleX - AX;
    PY     := SampleY - AY;
    Projection := EnsureRange((PX * DX + PY * DY) / (Sqr(DX) + Sqr(DY)), 0.0, 1.0);
    Result := Sqr(PX - Projection * DX) + Sqr(PY - Projection * DY) <= StrokeRadiusSquared;
  end;

begin
  Side := Bounds.Right - Bounds.Left;
  if (Side <= 0) or (MarkColor = clNone) then
    Exit;
  StrokeRadiusSquared := Sqr(StrokeWidth * 8.0 / Side);
  Pixel := TColorToFPColor(ColorToRGB(MarkColor));
  Pixels := Max(Side, Round(Side * CanvasScale));
  Image := CreateModernAlphaImage(Pixels, Pixels);
  try
    for Y := 0 to Pixels - 1 do
      for X := 0 to Pixels - 1 do
      begin
        Coverage := 0;
        for SY := 0 to SamplesPerAxis - 1 do
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            SampleX := (X + (SX + 0.5) / SamplesPerAxis) * 16 / Pixels;
            SampleY := (Y + (SY + 0.5) / SamplesPerAxis) * 16 / Pixels;
            if CoversSegment(4, 8, 7, 11) or CoversSegment(7, 11, 12, 5) then
              Inc(Coverage);
          end;
        Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
        Image.Colors[X, Y] := Pixel;
      end;
    Bitmap := TBitmap.Create;
    try
      Bitmap.LoadFromIntfImage(Image);
      if Pixels = Side then
        Canvas.Draw(Bounds.Left, Bounds.Top, Bitmap)
      else
        Canvas.StretchDraw(Bounds, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

function ModernButtonEmphasis(Tone: TModernBadgeTone; Primary: Boolean; Palette: TModernTheme;
  Backdrop: TColor; out Fill, Ink: TColor): Boolean;
begin
  if Tone <> mbtNeutral then
  begin
    Fill := ModernToneColor(Tone, Palette, Backdrop);
    Ink  := ModernContrastColor(Fill);
    if (Tone = mbtPrimary) and (Palette <> nil) and (Palette.EffectiveAccentColor <> clNone) then
      Ink := Palette.EffectiveOnAccentColor;
    Exit(True);
  end;
  Result := (Palette <> nil) and Primary and (Palette.EffectiveAccentColor <> clNone);
  if Result then
  begin
    Fill := Palette.EffectiveAccentColor;
    Ink  := Palette.EffectiveOnAccentColor;
  end;
end;

function ModernButtonToneShade(Fill, Ink: TColor; Pressed: Boolean): TColor;
var
  Target, Weight: Integer;

  function Shade(Channel: Byte): Byte;
  begin
    Result := (Channel * (100 - Weight) + Target * Weight + 50) div 100;
  end;

begin
  Fill   := ColorToRGB(Fill);
  Target := 0;
  if ModernContrastColor(Ink) = clWhite then
    Target := 255;
  Weight   := 10;
  if Pressed then
    Weight := 20;
  Result   := RGBToColor(Shade(Red(Fill)), Shade(Green(Fill)), Shade(Blue(Fill)));
end;

function TModernButton.CurrentTheme: TModernTheme;
begin
  Result := TModernControlTheme.PaletteOf(FThemeBinding);
  if (ThemeManager = nil) and (Parent is TModernEdit) then
    Result := TModernEdit(Parent).CurrentTheme;
end;

procedure TModernButton.SetTone(Value: TModernBadgeTone);
begin
  if FTone = Value then
    Exit;
  FTone := Value;
  Invalidate;
end;

procedure TModernButton.SetPrimary(AValue: Boolean);
begin
  if FPrimary = AValue then
    Exit;
  FPrimary := AValue;
  Invalidate;
end;

function TModernButton.EffectiveSymbolColor(ALocalColor: TColor): TColor;
var
  Palette: TModernTheme;
  Background, EmphasisFill, EmphasisInk: TColor;

  function Luma(AColor: TColor): Integer;
  begin
    AColor := ColorToRGB(AColor);
    Result := (299 * Red(AColor) + 587 * Green(AColor) + 114 * Blue(AColor)) div 1000;
  end;

begin
  Palette    := CurrentTheme;
  Background := clBtnFace;
  if Parent <> nil then
    Background := ModernParentSurfaceColor(Self);
  if IsEnabled and ModernButtonEmphasis(Tone, Primary, Palette, Background, EmphasisFill, EmphasisInk) then
    Exit(EmphasisInk);
  if Palette <> nil then
  begin
    Result := Palette.TextColor;
    if not IsEnabled then
      Result := Palette.MutedTextColor
    else
    if (Palette.ButtonColor <> clDefault) and (Palette.ButtonColor <> clNone) and (FState = bsUp) and not Flat then
      Result := ModernContrastColor(Palette.ButtonColor);
    if Flat and (FState in [bsUp, bsDisabled]) and not (Parent is TModernEdit) then
    begin
      // Flat buttons leave the parent visible in these states.
      if Abs(Luma(Background) - Luma(Result)) < 96 then
        if Luma(Background) < 128 then
          Result := clWhite
        else
          Result := clBlack;
    end;
    Exit;
  end;
  if not IsEnabled then
    Exit(clGrayText);
  if ALocalColor = clDefault then
    Exit(clBtnText);
  Result := ALocalColor;
end;

procedure TModernButton.PaintButtonFace(const Bounds: TRect; out Surface: TColor);
var
  FillColor, StrokeColor, EmphasisFill, EmphasisInk: TColor;
  UseEmphasis: Boolean;
  Palette: TModernTheme;
  Radius, MaxRadius: Integer;
begin
  if (Bounds.Right <= Bounds.Left) or (Bounds.Bottom <= Bounds.Top) then
    Exit;

  Surface := ModernParentSurfaceColor(Self);
  Palette := CurrentTheme;
  if (Palette <> nil) and (Parent is TModernEdit) then
    Surface := TModernEdit(Parent).EffectiveBackgroundColor;
  if not Transparent then
    PaintModernSurface(Canvas, Bounds, Surface);

  UseEmphasis := IsEnabled and ModernButtonEmphasis(Tone, Primary, Palette, Surface, EmphasisFill, EmphasisInk);
  if Flat and (FState in [bsUp, bsDisabled]) and not UseEmphasis then
    Exit;
  case FState of
    bsDisabled:
      FillColor := DisabledColor;
    bsDown, bsExclusive:
      FillColor := PressedColor;
    bsHot:
      FillColor := HoverColor;
    else
      FillColor := Color;
  end;
  if Palette <> nil then
    case FState of
      bsDisabled:
        FillColor := Palette.CanvasColor;
      bsDown, bsExclusive:
        FillColor := Palette.SelectionColor;
      bsHot:
        FillColor := Palette.HoverColor;
      else
        FillColor := Palette.EffectiveButtonColor;
    end;
  if UseEmphasis then
  begin
    FillColor := EmphasisFill;
    if (Tone <> mbtNeutral) and (FState in [bsHot, bsDown, bsExclusive]) then
      FillColor := ModernButtonToneShade(FillColor, EmphasisInk, FState in [bsDown, bsExclusive]);
  end;
  if FillColor = clDefault then
    FillColor := Color;
  if FillColor = clDefault then
    FillColor := GetRGBColorResolvingParent;

  if FillColor <> clNone then
    Surface := FillColor;
  Canvas.Brush.Style := bsSolid;
  if FillColor = clNone then
    Canvas.Brush.Style := bsClear
  else
    Canvas.Brush.Color := FillColor;
  Canvas.Pen.Width := 1;
  Canvas.Pen.Style := psSolid;
  StrokeColor      := BorderColor;
  if (Palette <> nil) and (StrokeColor <> clNone) then
    StrokeColor := Palette.BorderColor;
  if UseEmphasis and (StrokeColor <> clNone) then
  begin
    StrokeColor := FillColor;
    if FState in [bsHot, bsDown, bsExclusive] then
      StrokeColor := EmphasisInk;
  end;
  if StrokeColor = clDefault then
    StrokeColor := clBtnShadow;
  if StrokeColor = clNone then
    Canvas.Pen.Style := psClear
  else
    Canvas.Pen.Color := StrokeColor;

  MaxRadius := Min(Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top) div 2;
  Radius    := 0;
  if RoundedCorners then
  begin
    if (CornerRadius = 4) and (FEmbeddedCornerRadius >= 0) then
      Radius := Min(MaxRadius, FEmbeddedCornerRadius)
    else
      Radius := Min(MaxRadius, Scale96ToForm(CornerRadius));
  end;
  if Radius > 0 then
    DrawModernRoundedRect(Canvas, Bounds, Radius, 1, FillColor, StrokeColor,
      clNone, GetCanvasScaleFactor)
  else
    Canvas.Rectangle(Bounds);
  Canvas.Brush.Style := bsClear;
end;

procedure TModernButton.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  BadgeSz: TSize;
  Gap, CornerInset: Integer;
  MainContent: Boolean;
begin
  inherited CalculatePreferredSize(PreferredWidth, PreferredHeight, WithThemeSpace);
  if not ShowBadge and not HasDropDownArrow then
    Exit;

  MainContent := HasMainContent;
  Gap := Scale96ToFont(4);
  if ShowBadge and (FBadge <> nil) then
  begin
    BadgeSz := MeasureBadgeSize(nil);
    if IsInlineBadgePosition then
    begin
      if FBadgePosition in [mbbpTop, mbbpBottom] then
      begin
        PreferredWidth := Max(PreferredWidth, BadgeSz.cx + 2 * Gap);
        if MainContent then
          Inc(PreferredHeight, BadgeSz.cy + Gap)
        else
          PreferredHeight := Max(PreferredHeight, BadgeSz.cy + 2 * Gap);
      end
      else
      begin
        if MainContent then
          Inc(PreferredWidth, BadgeSz.cx + Gap)
        else
          PreferredWidth := Max(PreferredWidth, BadgeSz.cx + 2 * Gap);
        PreferredHeight := Max(PreferredHeight, BadgeSz.cy + 2 * Gap);
      end;
    end
    else
    begin
      CornerInset := Scale96ToFont(3);
      PreferredWidth := Max(PreferredWidth, BadgeSz.cx + 2 * CornerInset);
      PreferredHeight := Max(PreferredHeight, BadgeSz.cy + 2 * CornerInset);
    end;
  end;

  if HasDropDownArrow then
  begin
    if MainContent or (ShowBadge and IsInlineBadgePosition) then
      Inc(PreferredWidth, DropDownArrowWidth)
    else
      PreferredWidth := Max(PreferredWidth, Scale96ToFont(20));
    PreferredHeight := Max(PreferredHeight, Scale96ToFont(16));
  end;
end;

procedure TModernButton.PaintCornerBadge;
var
  BadgeSz: TSize;
  BadgeRect: TRect;
  SavedFont: TFont;
  Inset: Integer;
  Pos: TModernButtonBadgePosition;
begin
  if (FBadge = nil) or not ShowBadge or (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  SavedFont := TFont.Create;
  try
    SavedFont.Assign(Canvas.Font);
    BadgeSz := MeasureBadgeSize(Canvas);
    Canvas.Font.Assign(SavedFont);
    Inset := Scale96ToFont(3);
    if (BadgeSz.cx + 2 * Inset > ClientWidth) or (BadgeSz.cy + 2 * Inset > ClientHeight) then
      Inset := Scale96ToFont(1);
    if (BadgeSz.cx + 2 * Inset > ClientWidth) or (BadgeSz.cy + 2 * Inset > ClientHeight) then
      Exit;
    Pos := EffectiveBadgePosition;
    case Pos of
      mbbpTopLeft:
      begin
        BadgeRect.Left := Inset;
        BadgeRect.Top := Inset;
      end;
      mbbpTopRight:
      begin
        BadgeRect.Left := ClientWidth - Inset - BadgeSz.cx;
        BadgeRect.Top := Inset;
      end;
      mbbpBottomLeft:
      begin
        BadgeRect.Left := Inset;
        BadgeRect.Top := ClientHeight - Inset - BadgeSz.cy;
      end;
      mbbpBottomRight:
      begin
        BadgeRect.Left := ClientWidth - Inset - BadgeSz.cx;
        BadgeRect.Top := ClientHeight - Inset - BadgeSz.cy;
      end;
      else
        Exit;
    end;
    BadgeRect.Right := BadgeRect.Left + BadgeSz.cx;
    BadgeRect.Bottom := BadgeRect.Top + BadgeSz.cy;
    FBadge.DrawBadge(Canvas, BadgeRect, FLastSurface, GetCanvasScaleFactor, IsEnabled, CurrentTheme);
  finally
    Canvas.Font.Assign(SavedFont);
    SavedFont.Free;
  end;
end;

procedure TModernButton.Paint;
var
  OldColor: TColor;
  OldOnChange: TNotifyEvent;
begin
  FLastSurface := ModernParentSurfaceColor(Self);
  if ((CurrentTheme = nil) and (Tone = mbtNeutral)) or not ShowCaption or (Caption = '') then
    inherited Paint
  else
  begin
    // TSpeedButton selects native caption colors when Font matches SystemFont.
    // Keep its layout and draw with the palette color without changing streamed font state.
    OldColor      := Font.Color;
    OldOnChange   := Font.OnChange;
    Font.OnChange := nil;
    try
      Font.Color := EffectiveSymbolColor(OldColor);
      inherited Paint;
    finally
      Font.Color    := OldColor;
      Font.OnChange := OldOnChange;
    end;
  end;
  if ShowBadge and not IsInlineBadgePosition then
    PaintCornerBadge;
end;

procedure TModernButton.PaintBackground(var PaintRect: TRect);
var
  Surface, ArrowColor: TColor;
  BadgeSz: TSize;
  BadgeRect, ArrowRect: TRect;
  SavedFont: TFont;
  Gap, ContentWidth, ContentHeight, ArrowStrip, EdgePad, ChevronBox, Stroke, HalfSpan, HalfDepth: Integer;
  BadgePos: TModernButtonBadgePosition;
  MainContent, HasInlineBadge: Boolean;
begin
  if (PaintRect.Right <= PaintRect.Left) or (PaintRect.Bottom <= PaintRect.Top) then
    Exit;
  PaintButtonFace(PaintRect, Surface);
  FLastSurface := Surface;
  if (CurrentTheme <> nil) or (Tone <> mbtNeutral) then
    Canvas.Font.Color := EffectiveSymbolColor(Font.Color);

  MainContent := HasMainContent;
  HasInlineBadge := ShowBadge and (FBadge <> nil) and IsInlineBadgePosition;

  if HasDropDownArrow then
  begin
    ArrowColor := EffectiveSymbolColor(Font.Color);
    Stroke := Max(1, Scale96ToFont(1));
    if not MainContent and not HasInlineBadge then
    begin
      HalfSpan := Min(Scale96ToFont(4), (PaintRect.Right - PaintRect.Left - Stroke - 2) div 2);
      HalfDepth := Min(Scale96ToFont(2), (PaintRect.Bottom - PaintRect.Top - Stroke - 2) div 2);
      if (HalfSpan >= 1) and (HalfDepth >= 1) then
        DrawModernChevron(Canvas, PaintRect, HalfSpan, HalfDepth, Stroke,
          ArrowColor, mcdDown, GetCanvasScaleFactor);
    end
    else
    begin
      ArrowStrip := Min(DropDownArrowWidth, PaintRect.Right - PaintRect.Left);
      EdgePad := Scale96ToFont(4);
      ChevronBox := Scale96ToFont(10);
      if UseRightToLeftAlignment then
      begin
        ArrowRect := Rect(PaintRect.Left + EdgePad, PaintRect.Top,
          Min(PaintRect.Right, PaintRect.Left + EdgePad + ChevronBox), PaintRect.Bottom);
        Inc(PaintRect.Left, ArrowStrip);
      end
      else
      begin
        ArrowRect := Rect(Max(PaintRect.Left, PaintRect.Right - EdgePad - ChevronBox),
          PaintRect.Top, PaintRect.Right - EdgePad, PaintRect.Bottom);
        Dec(PaintRect.Right, ArrowStrip);
      end;
      if PaintRect.Right < PaintRect.Left then
        PaintRect.Right := PaintRect.Left;
      HalfSpan := Min(Scale96ToFont(4), (ArrowRect.Right - ArrowRect.Left - Stroke) div 2);
      HalfDepth := Min(Scale96ToFont(2), (ArrowRect.Bottom - ArrowRect.Top - Stroke - 2) div 2);
      if (HalfSpan >= 1) and (HalfDepth >= 1) then
        DrawModernChevron(Canvas, ArrowRect, HalfSpan, HalfDepth, Stroke,
          ArrowColor, mcdDown, GetCanvasScaleFactor);
    end;
  end;

  if not HasInlineBadge or (PaintRect.Right <= PaintRect.Left) or (PaintRect.Bottom <= PaintRect.Top) then
    Exit;

  SavedFont := TFont.Create;
  try
    SavedFont.Assign(Canvas.Font);
    BadgeSz := MeasureBadgeSize(Canvas);
    Canvas.Font.Assign(SavedFont);
    if not MainContent then
    begin
      if (BadgeSz.cx > PaintRect.Right - PaintRect.Left) or
        (BadgeSz.cy > PaintRect.Bottom - PaintRect.Top) then
        Exit;
      BadgeRect.Left := (PaintRect.Left + PaintRect.Right - BadgeSz.cx) div 2;
      BadgeRect.Top := (PaintRect.Top + PaintRect.Bottom - BadgeSz.cy) div 2;
      BadgeRect.Right := BadgeRect.Left + BadgeSz.cx;
      BadgeRect.Bottom := BadgeRect.Top + BadgeSz.cy;
      FBadge.DrawBadge(Canvas, BadgeRect, Surface, GetCanvasScaleFactor, IsEnabled, CurrentTheme);
      Exit;
    end;

    Gap := Scale96ToFont(4);
    BadgePos := EffectiveBadgePosition;
    inherited CalculatePreferredSize(ContentWidth, ContentHeight, False);
    if BadgePos in [mbbpLeft, mbbpRight] then
    begin
      ContentWidth := Min(ContentWidth, PaintRect.Right - PaintRect.Left - BadgeSz.cx - Gap);
      if (ContentWidth <= 0) or (BadgeSz.cy > PaintRect.Bottom - PaintRect.Top) then
        Exit;
      PaintRect.Left := PaintRect.Left + (PaintRect.Right - PaintRect.Left - ContentWidth -
        BadgeSz.cx - Gap) div 2;
      BadgeRect.Left := PaintRect.Left;
      if BadgePos = mbbpRight then
        BadgeRect.Left := PaintRect.Left + ContentWidth + Gap
      else
        Inc(PaintRect.Left, BadgeSz.cx + Gap);
      PaintRect.Right := PaintRect.Left + ContentWidth;
      BadgeRect.Top   := (PaintRect.Top + PaintRect.Bottom - BadgeSz.cy) div 2;
    end
    else
    begin
      ContentHeight := Min(ContentHeight, PaintRect.Bottom - PaintRect.Top - BadgeSz.cy - Gap);
      if (ContentHeight <= 0) or (BadgeSz.cx > PaintRect.Right - PaintRect.Left) then
        Exit;
      PaintRect.Top := PaintRect.Top + (PaintRect.Bottom - PaintRect.Top - ContentHeight - BadgeSz.cy - Gap) div 2;
      BadgeRect.Top := PaintRect.Top;
      if BadgePos = mbbpBottom then
        BadgeRect.Top := PaintRect.Top + ContentHeight + Gap
      else
        Inc(PaintRect.Top, BadgeSz.cy + Gap);
      PaintRect.Bottom := PaintRect.Top + ContentHeight;
      BadgeRect.Left   := (PaintRect.Left + PaintRect.Right - BadgeSz.cx) div 2;
    end;
    BadgeRect.Right  := BadgeRect.Left + BadgeSz.cx;
    BadgeRect.Bottom := BadgeRect.Top + BadgeSz.cy;
    FBadge.DrawBadge(Canvas, BadgeRect, Surface, GetCanvasScaleFactor, IsEnabled, CurrentTheme);
  finally
    Canvas.Font.Assign(SavedFont);
    SavedFont.Free;
  end;
end;

end.
