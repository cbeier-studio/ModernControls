unit ModernPanel;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, ExtCtrls, StdCtrls, Graphics, Types, LCLType, LMessages, ModernThemeManager, ModernButton, ModernLabel;

type
  TModernPanelLabel = class(TModernLabel)
  private
    FMuted: Boolean;
    procedure SetMuted(AValue: Boolean);
  protected
    function ThemeTextColor(APalette: TModernTheme): TColor; override;
  public
    property Muted: Boolean read FMuted write SetMuted;
    function MeasureContent(AMaxWidth: Integer = 32767): TSize;
  end;

  TModernPanelTextFonts = class
  private
  type
    TEntry = record
      Control: TControl;
      Font: TFont;
      Bold, Customized: Boolean;
      SizeOffset: Integer;
      TextStyle: TModernTextStyle;
    end;
  private
    FEntries: array of TEntry;
    FOwner: TWinControl;
    FOnChange: TNotifyEvent;
    FUpdating: Boolean;
    procedure FontChanged(Sender: TObject);
  public
    constructor Create(AOwner: TWinControl; AOnChange: TNotifyEvent);
    destructor Destroy; override;
    procedure Add(AControl: TControl; ABold: Boolean = False; ASizeOffset: Integer = 0;
      ATextStyle: TModernTextStyle = mtsDefault);
    procedure Apply;
    function IsCustomized(Index: Integer): Boolean;
    function GetFont(Index: Integer): TFont;
    procedure SetFont(Index: Integer; Value: TFont);
  end;

  { Hosts a graphic ModernButton in the tab order of a card or stat box. }
  TModernPanelAction = class(TCustomControl)
  private
    FButton: TModernButton;
    FCustomFont: Boolean;
    procedure ButtonMouseDown(Sender: TObject; MouseButton: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    procedure Paint; override;
    procedure TextChanged; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    property Button: TModernButton read FButton;
  end;

  TModernPanelDecorationPosition = (mpdpTop, mpdpBottom, mpdpLeft, mpdpRight);

  TModernPanelEdge = (mpeBottom, mpeTop, mpeLeft, mpeRight);
  TModernPanelEdges = set of TModernPanelEdge;

const
  ModernAllPanelEdges = [mpeBottom, mpeTop, mpeLeft, mpeRight];

type
  TModernPanel = class(TCustomPanel)
  private
    FBorderColor: TColor;
    FCornerRadius: Integer;
    FEdgeBorders: TModernPanelEdges;
    FCorners: TModernCorners;
    FShadow, FShowBorder, FRoundedCorners, FShowDecoration: Boolean;
    FDecorationPosition: TModernPanelDecorationPosition;
    FDecorationColor: TColor;
    FDecorationSize: Integer;
    FThemeBinding: TModernControlTheme;
    FTone: TModernSurfaceTone;
    procedure SetShowDecoration(AValue: Boolean);
    procedure SetDecorationPosition(AValue: TModernPanelDecorationPosition);
    procedure SetDecorationColor(AValue: TColor);
    procedure SetDecorationSize(AValue: Integer);
    procedure DecorationChanged;
    function DecorationPixels(const Bounds: TRect): Integer;
    function ParentSurfaceColor: TColor;
    procedure ThemeBindingChanged(Sender: TObject);
    procedure SetTone(Value: TModernSurfaceTone);
    function GetThemeManager: TModernThemeManager;
    procedure SetEdgeBorders(Value: TModernPanelEdges);
    procedure SetBorderColor(AValue: TColor);
    procedure SetCorners(Value: TModernCorners);
    procedure SetCornerRadius(AValue: Integer);
    procedure SetShowBorder(AValue: Boolean);
    procedure SetRoundedCorners(AValue: Boolean);
    procedure SetShadow(AValue: Boolean);
    function ShadowSigma: Double;
    procedure InsetForShadow(var Bounds: TRect);
  protected
    procedure SetThemeManager(AValue: TModernThemeManager); virtual;
    function Palette: TModernTheme;
    procedure ThemeChanged; virtual;
    function SurfaceTopInset: Integer; virtual;
    function GetSurfaceHeader(out Bottom: Integer; out Fill: TColor): Boolean; virtual;
    function SurfaceRect: TRect;
    function ContentMargins: TSize;
    function VisibleBorderEdges: TModernPanelEdges;
    function EffectiveBorderColor: TColor; virtual;
    function EffectiveDecorationColor: TColor; virtual;
    procedure SurfaceLayoutChanged; virtual;
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure EraseBackground(DC: HDC); override;
    procedure SetColor(Value: TColor); override;
    {$IFDEF LCLCocoa}
    procedure CreateWnd; override;
{$ENDIF}
    procedure Paint; override;
    class function GetControlClassDefaultSize: TSize; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Invalidate; override;
    function EffectiveSurfaceColor: TColor; virtual;
  published
    property Align;
    property Anchors;
    property AutoSize;
    property BorderSpacing;
    property BorderWidth;
    property ChildSizing;
    property Constraints;
    property Color default clWindow;
    property Enabled;
    property Font;
    property ParentColor default False;
    property ParentFont;
    property Hint;
    property ParentShowHint;
    property ShowHint;
    property PopupMenu;
    property TabOrder;
    property Visible;
    property BorderColor: TColor read FBorderColor write SetBorderColor default clDefault;
    property EdgeBorders: TModernPanelEdges read FEdgeBorders write SetEdgeBorders default ModernAllPanelEdges;
    property ShowBorder: Boolean read FShowBorder write SetShowBorder default True;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property Corners: TModernCorners read FCorners write SetCorners default ModernAllCorners;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 12;
    property ShowDecoration: Boolean read FShowDecoration write SetShowDecoration default False;
    property DecorationPosition: TModernPanelDecorationPosition read FDecorationPosition
      write SetDecorationPosition default mpdpLeft;
    property DecorationColor: TColor read FDecorationColor write SetDecorationColor default clDefault;
    property DecorationSize: Integer read FDecorationSize write SetDecorationSize default 4;
    property Shadow: Boolean read FShadow write SetShadow default False;
    property Tone: TModernSurfaceTone read FTone write SetTone default mstMiddleSurface;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnChangeBounds;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnResize;
  end;

implementation

uses
  ModernPageControl,
  Math, Forms, LCLIntf;

type
  TPanelFontAccess = class(TControl);

constructor TModernPanelTextFonts.Create(AOwner: TWinControl; AOnChange: TNotifyEvent);
begin
  inherited Create;
  FOwner    := AOwner;
  FOnChange := AOnChange;
end;

destructor TModernPanelTextFonts.Destroy;
var
  I: Integer;
begin
  for I := 0 to High(FEntries) do
    FEntries[I].Font.Free;
  inherited Destroy;
end;

procedure TModernPanelLabel.SetMuted(AValue: Boolean);
begin
  if FMuted = AValue then
    Exit;
  FMuted := AValue;
  Invalidate;
end;

function TModernPanelLabel.ThemeTextColor(APalette: TModernTheme): TColor;
begin
  if FMuted then
    Result := APalette.MutedTextColor
  else
    Result := inherited ThemeTextColor(APalette);
end;

function TModernPanelLabel.MeasureContent(AMaxWidth: Integer): TSize;
var
  DC: HDC;
  PreviousFont: HGDIOBJ;
  TextBounds: TRect;
  Flags: Cardinal;
begin
  Result := Size(0, 0);
  DC     := GetDC(0);
  if DC = 0 then
    Exit;
  try
    PreviousFont := SelectObject(DC, HGDIOBJ(Font.Reference.Handle));
    try
      TextBounds := Rect(0, 0, AMaxWidth, 32767);
      Flags      := DT_CALCRECT or DT_EXPANDTABS or DT_NOPREFIX;
      if WordWrap then
        Flags := Flags or DT_WORDBREAK;
      if UseRightToLeftReading then
        Flags := Flags or DT_RTLREADING;
      DrawText(DC, PChar(Caption), Length(Caption), TextBounds, Flags);
      Result := Size(TextBounds.Right, TextBounds.Bottom);
    finally
      SelectObject(DC, PreviousFont);
    end;
  finally
    ReleaseDC(0, DC);
  end;
end;

procedure TModernPanelTextFonts.Add(AControl: TControl; ABold: Boolean; ASizeOffset: Integer; ATextStyle: TModernTextStyle);
begin
  SetLength(FEntries, Length(FEntries) + 1);
  with FEntries[High(FEntries)] do
  begin
    Control := AControl;
    Font    := TFont.Create;
    Font.OnChange := @FontChanged;
    Bold    := ABold;
    SizeOffset := ASizeOffset;
    TextStyle := ATextStyle;
  end;
end;

procedure TModernPanelTextFonts.Apply;
var
  I, PointSize: Integer;
  Theme: TModernTheme;
begin
  Theme := TModernPanel(FOwner).Palette;
  FUpdating := True;
  try
    for I := 0 to High(FEntries) do
      with FEntries[I] do
      begin
        if Customized then
          Font.PixelsPerInch := FOwner.Font.PixelsPerInch
        else
        begin
          Font.Assign(FOwner.Font);
          if Bold then
            Font.Style := Font.Style + [fsBold];
          if TextStyle <> mtsDefault then
          begin
            if Theme <> nil then
              Font.Size := Theme.StyleFonts[TextStyle].Size
            else
              Font.Size := ModernDefaultStyleFontSizes[TextStyle];
          end;
          if SizeOffset <> 0 then
          begin
            PointSize := Font.Size;
            if (PointSize = 0) and (Screen <> nil) then
              PointSize := Screen.SystemFont.Size;
            if PointSize = 0 then PointSize := 10;
            Font.Size := Max(1, PointSize + SizeOffset);
          end;
        end;
        TPanelFontAccess(Control).Font.Assign(Font);
        if Control is TModernPanelAction then
          TModernPanelAction(Control).FCustomFont := Customized;
      end;
  finally
    FUpdating := False;
  end;
end;

procedure TModernPanelTextFonts.FontChanged(Sender: TObject);
var
  I: Integer;
begin
  if FUpdating or (csDestroying in FOwner.ComponentState) then
    Exit;
  for I := 0 to High(FEntries) do
    if FEntries[I].Font = Sender then
    begin
      FEntries[I].Customized := True;
      TPanelFontAccess(FEntries[I].Control).Font.Assign(FEntries[I].Font);
      if FEntries[I].Control is TModernPanelAction then
        TModernPanelAction(FEntries[I].Control).FCustomFont := True;
      FOnChange(FOwner);
      Exit;
    end;
end;

function TModernPanelTextFonts.IsCustomized(Index: Integer): Boolean;
begin
  Result := FEntries[Index].Customized;
end;

function TModernPanelTextFonts.GetFont(Index: Integer): TFont;
begin
  Result := FEntries[Index].Font;
end;

procedure TModernPanelTextFonts.SetFont(Index: Integer; Value: TFont);
begin
  if Value <> nil then
  begin
    FEntries[Index].Font.Assign(Value);
    Exit;
  end;
  if not FEntries[Index].Customized then
    Exit;
  FEntries[Index].Customized := False;
  Apply;
  FOnChange(FOwner);
end;

type
  TPanelChild = class(TControl);

  TPanelActionButton = class(TModernButton)
  protected
    function EffectiveSymbolColor(ALocalColor: TColor): TColor; override;
    procedure Paint; override;
  end;

function TPanelActionButton.EffectiveSymbolColor(ALocalColor: TColor): TColor;
begin
  if ((ThemeManager = nil) or (ThemeManager.CurrentTheme = nil)) and IsEnabled and
    (ALocalColor <> clDefault) and (Parent is TModernPanelAction) and TModernPanelAction(Parent).FCustomFont then
    Exit(ALocalColor);
  Result := inherited EffectiveSymbolColor(ALocalColor);
end;

procedure TPanelActionButton.Paint;
var
  Area: TRect;
begin
  inherited Paint;
  if not IsEnabled or not TModernPanelAction(Parent).Focused then
    Exit;
  Area := ClientRect;
  InflateRect(Area, -2, -2);
  if not IsRectEmpty(Area) then
  begin
    Canvas.Pen.Color := EffectiveSymbolColor(Font.Color);
    Canvas.DrawFocusRect(Area);
  end;
end;

constructor TModernPanelAction.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := (ControlStyle + [csNoDesignSelectable]) - [csNoFocus];
  TabStop      := True;
  AccessibleRole := larButton;
  FButton      := TPanelActionButton.Create(Self);
  FButton.ControlStyle := FButton.ControlStyle + [csNoDesignSelectable];
  FButton.Transparent := True;
  FButton.Parent := Self;
  FButton.Align := alClient;
  FButton.OnMouseDown := @ButtonMouseDown;
end;

procedure TModernPanelAction.Paint;
begin
  if Parent is TModernPanel then
    Canvas.Brush.Color := TModernPanel(Parent).EffectiveSurfaceColor
  else
    Canvas.Brush.Color := GetRGBColorResolvingParent;
  Canvas.Brush.Style := bsSolid;
  Canvas.FillRect(ClientRect);
end;

procedure TModernPanelAction.TextChanged;
begin
  inherited TextChanged;
  if FButton <> nil then
    FButton.Caption := Caption;
  AccessibleName    := Caption;
  InvalidatePreferredSize;
end;

procedure TModernPanelAction.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  DC: HDC;
  Measure: TCanvas;
  CaptionSize: TSize;
begin
  if FButton = nil then
    Exit;
  if HandleAllocated then
  begin
    FButton.GetPreferredSize(PreferredWidth, PreferredHeight, False, WithThemeSpace);
    Exit;
  end;
  // The host may be laid out before it has a parent window.
  CaptionSize := Size(0, 0);
  DC := GetDC(0);
  if DC <> 0 then
  try
    Measure := TCanvas.Create;
    try
      Measure.Handle := DC;
      Measure.Font.Assign(FButton.Font);
      CaptionSize := Measure.TextExtent(FButton.Caption);
    finally
      Measure.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end;
  PreferredWidth  := CaptionSize.CX + Scale96ToFont(16);
  PreferredHeight := CaptionSize.CY + Scale96ToFont(8);
end;

procedure TModernPanelAction.DoEnter;
begin
  inherited DoEnter;
  FButton.Invalidate;
end;

procedure TModernPanelAction.DoExit;
begin
  inherited DoExit;
  FButton.Invalidate;
end;

procedure TModernPanelAction.ButtonMouseDown(Sender: TObject; MouseButton: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if (MouseButton = mbLeft) and CanFocus then
    SetFocus;
end;

procedure TModernPanelAction.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  if Message.CharCode in [VK_RETURN, VK_SPACE] then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

procedure TModernPanelAction.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (Shift <> []) or not (Key in [VK_RETURN, VK_SPACE]) then
    Exit;
  Key := 0;
  if FButton.IsEnabled then
    FButton.Click;
end;

constructor TModernPanel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  BevelOuter := bvNone;
  ParentColor := False;
  Color := clWindow;
  ParentBackground := True;
  FBorderColor := clDefault;
  FDecorationPosition := mpdpLeft;
  FDecorationColor := clDefault;
  FDecorationSize := 4;
  FCornerRadius := 12;
  FCorners := ModernAllCorners;
  FEdgeBorders := ModernAllPanelEdges;
  FShowBorder := True;
  FRoundedCorners := True;
end;

class function TModernPanel.GetControlClassDefaultSize: TSize;
begin
  Result := Size(240, 120);
end;

function TModernPanel.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernPanel.SetThemeManager(AValue: TModernThemeManager);
var
  I: Integer;
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue, @ThemeBindingChanged);
  for I := 0 to ControlCount - 1 do
    if Controls[I] is TModernPanelAction then
      TModernPanelAction(Controls[I]).Button.ThemeManager := AValue
    else if Controls[I] is TModernPanelLabel then
      TModernPanelLabel(Controls[I]).ThemeManager := AValue;
end;

procedure TModernPanel.ThemeBindingChanged(Sender: TObject);
begin
  ThemeChanged;
  Invalidate;
end;

procedure TModernPanel.ThemeChanged;
begin
end;

function TModernPanel.Palette: TModernTheme;
begin
  Result := TModernControlTheme.PaletteOf(FThemeBinding);
end;

procedure TModernPanel.SetEdgeBorders(Value: TModernPanelEdges);
begin
  if FEdgeBorders = Value then Exit;
  FEdgeBorders := Value;
  DecorationChanged;
end;

function TModernPanel.VisibleBorderEdges: TModernPanelEdges;
begin
  if EffectiveBorderColor = clNone then Exit([]);
  if RoundedCorners then Result := ModernAllPanelEdges
  else Result := FEdgeBorders;
end;

procedure TModernPanel.SetBorderColor(AValue: TColor);
begin
  if FBorderColor = AValue then
    Exit;
  FBorderColor := AValue;
  DecorationChanged;
end;

procedure TModernPanel.SetShowBorder(AValue: Boolean);
begin
  if FShowBorder = AValue then
    Exit;
  FShowBorder := AValue;
  DecorationChanged;
end;

procedure TModernPanel.SetRoundedCorners(AValue: Boolean);
begin
  if FRoundedCorners = AValue then
    Exit;
  FRoundedCorners := AValue;
  DecorationChanged;
end;

procedure TModernPanel.Invalidate;
var
  I: Integer;
begin
  inherited Invalidate;
  if csDestroying in ComponentState then
    Exit;
  for I := 0 to ControlCount - 1 do
    if TPanelChild(Controls[I]).ParentColor or (csParentBackground in Controls[I].ControlStyle) then
      Controls[I].Invalidate;
end;

procedure TModernPanel.SetCorners(Value: TModernCorners);
begin
  if FCorners = Value then Exit;
  FCorners := Value;
  DecorationChanged;
end;

procedure TModernPanel.SetCornerRadius(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FCornerRadius = AValue then
    Exit;
  FCornerRadius := AValue;
  DecorationChanged;
end;

procedure TModernPanel.SetShadow(AValue: Boolean);
begin
  if FShadow = AValue then
    Exit;
  FShadow := AValue;
  InvalidatePreferredSize;
  DoAdjustClientRectChange;
  Realign;
  SurfaceLayoutChanged;
  Invalidate;
end;

procedure TModernPanel.SetShowDecoration(AValue: Boolean);
begin
  if FShowDecoration = AValue then
    Exit;
  FShowDecoration := AValue;
  DecorationChanged;
end;

procedure TModernPanel.SetDecorationPosition(AValue: TModernPanelDecorationPosition);
begin
  if FDecorationPosition = AValue then
    Exit;
  FDecorationPosition := AValue;
  DecorationChanged;
end;

procedure TModernPanel.SetDecorationColor(AValue: TColor);
begin
  if FDecorationColor = AValue then
    Exit;
  if (FDecorationColor = clNone) or (AValue = clNone) then
  begin
    FDecorationColor := AValue;
    DecorationChanged;
  end
  else
  begin
    FDecorationColor := AValue;
    Invalidate;
  end;
end;

procedure TModernPanel.SetDecorationSize(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, High(SmallInt));
  if FDecorationSize = AValue then
    Exit;
  FDecorationSize := AValue;
  DecorationChanged;
end;

procedure TModernPanel.SurfaceLayoutChanged;
begin
end;

procedure TModernPanel.DecorationChanged;
begin
  InvalidatePreferredSize;
  DoAdjustClientRectChange;
  Realign;
  SurfaceLayoutChanged;
  Invalidate;
end;

function TModernPanel.DecorationPixels(const Bounds: TRect): Integer;
var
  CrossSize, Pixels: Integer;
begin
  if not FShowDecoration or (FDecorationColor = clNone) then
    Exit(0);
  if FDecorationPosition in [mpdpTop, mpdpBottom] then
    CrossSize := Bounds.Bottom - Bounds.Top
  else
    CrossSize := Bounds.Right - Bounds.Left;
  Pixels := FDecorationSize;
  if GetParentDesignControl(Self) <> nil then
    Pixels := Scale96ToForm(Pixels);
  Result := EnsureRange(Pixels, 0, Max(0, CrossSize));
end;

function TModernPanel.ShadowSigma: Double;
begin
  Result := 2.4 * Scale96ToFont(96) / 96;
end;

procedure TModernPanel.InsetForShadow(var Bounds: TRect);
var
  Margin: Integer;
begin
  if not FShadow then
    Exit;
  Margin := Ceil(3 * ShadowSigma);
  InflateRect(Bounds, -Margin, -Margin);
  Bounds.Right  := Max(Bounds.Left, Bounds.Right);
  Bounds.Bottom := Max(Bounds.Top, Bounds.Bottom - Scale96ToFont(3));
end;

function TModernPanel.SurfaceTopInset: Integer;
begin
  Result := 0;
end;

function TModernPanel.GetSurfaceHeader(out Bottom: Integer; out Fill: TColor): Boolean;
begin
  Result := False;
end;

function TModernPanel.SurfaceRect: TRect;
begin
  Result := ClientRect;
  InsetForShadow(Result);
  Result.Top := Min(Result.Bottom, Result.Top + SurfaceTopInset);
end;

procedure TModernPanel.AdjustClientRect(var ARect: TRect);
var
  Size: Integer;
begin
  inherited AdjustClientRect(ARect);
  InsetForShadow(ARect);
  ARect.Top := Min(ARect.Bottom, ARect.Top + SurfaceTopInset);
  Size := DecorationPixels(ARect);
  case FDecorationPosition of
    mpdpTop: Inc(ARect.Top, Size);
    mpdpBottom: Dec(ARect.Bottom, Size);
    mpdpLeft: Inc(ARect.Left, Size);
    mpdpRight: Dec(ARect.Right, Size);
  end;
end;

function TModernPanel.ContentMargins: TSize;
const
  ProbeSize = MaxInt div 2;
var
  Probe: TRect;
begin
  Probe := Rect(0, 0, ProbeSize, ProbeSize);
  AdjustClientRect(Probe);
  Result := Size(ProbeSize - (Probe.Right - Probe.Left), ProbeSize - (Probe.Bottom - Probe.Top));
end;

procedure TModernPanel.SetTone(Value: TModernSurfaceTone);
var
  I: Integer;
begin
  if FTone = Value then Exit;
  FTone := Value;
  Invalidate;
  // Child windows may paint against the panel's effective background.
  for I := 0 to ControlCount - 1 do Controls[I].Invalidate;
end;

function TModernPanel.EffectiveSurfaceColor: TColor;
var
  Theme: TModernThemeManager;
begin
  Theme := ThemeManager;
  if (Theme <> nil) and (Theme.CurrentTheme <> nil) then
    case FTone of
      mstTopSurface: Exit(Theme.TopSurfaceColor);
      mstMiddleSurface: Exit(Theme.SurfaceColor);
      mstBottomSurface: Exit(Theme.BottomSurfaceColor);
      mstPrimarySurface: Exit(Theme.PrimarySurfaceColor);
      mstSecondarySurface: Exit(Theme.SecondarySurfaceColor);
      mstCustom: ;
    end;
  if ParentColor and (Parent <> nil) then
    Result := ParentSurfaceColor
  else
    Result := GetRGBColorResolvingParent;
end;

function TModernPanel.EffectiveBorderColor: TColor;
var
  Theme: TModernTheme;
begin
  if not ShowBorder then
    Exit(clNone);
  Result := FBorderColor;
  if Result = clDefault then
  begin
    Theme := Palette;
    if Theme <> nil then
      Result := Theme.EffectiveDividerColor
    else
      Result := clBtnShadow;
  end;
end;

function TModernPanel.EffectiveDecorationColor: TColor;
var
  Theme: TModernTheme;
begin
  Result := FDecorationColor;
  if Result = clDefault then
  begin
    Theme := Palette;
    if Theme <> nil then
      Result := Theme.EffectiveAccentColor
    else
      Result := clHighlight;
  end;
end;

function TModernPanel.ParentSurfaceColor: TColor;
begin
  Result := ModernParentSurfaceColor(Self);
end;

procedure TModernPanel.EraseBackground(DC: HDC);
{$IFDEF LCLCocoa}
begin
  // Paint clears the backing layer before drawing the surface and shadow.
{$ELSE}
var
  BackgroundBrush: HBRUSH;
begin
  if DC = 0 then
    Exit;
  // Widgetsets may request a flat erase when native parent painting is unavailable.
  BackgroundBrush := CreateSolidBrush(ColorToRGB(ParentSurfaceColor));
  try
    LCLIntf.FillRect(DC, ClientRect, BackgroundBrush);
  finally
    DeleteObject(BackgroundBrush);
  end;
{$ENDIF}
end;

procedure TModernPanel.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  // LCL disables parent background painting when the surface color changes.
  ParentBackground := True;
  ControlStyle     := ControlStyle - [csOpaque];
end;

{$IFDEF LCLCocoa}
procedure TModernPanel.CreateWnd;
begin
  inherited CreateWnd;
  PrepareModernAlphaWindow(Self);
end;
{$ENDIF}

procedure TModernPanel.Paint;
var
  Stroke, EdgeInk, DecorationInk, HeaderFill, BodyFill: TColor;
  Body, Strip: TRect;
  Radius, MaxRadius, Size, SavedDC, HeaderBottom, EdgeWidth: Integer;
  CanvasScale: Double;

  procedure PaintBand(Top, Bottom: Integer; Fill: TColor);
  var
    ClipDC: Integer;
  begin
    if Top >= Bottom then Exit;
    ClipDC := SaveDC(Canvas.Handle);
    if ClipDC = 0 then Exit;
    try
      IntersectClipRect(Canvas.Handle, Body.Left, Top, Body.Right, Bottom);
      DrawModernRoundedRect(Canvas, Body, Radius, Max(1, Scale96ToFont(1)),
        Fill, Stroke, clNone, CanvasScale, FCorners);
    finally
      RestoreDC(Canvas.Handle, ClipDC);
      Canvas.Refresh;
    end;
  end;

begin
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  Stroke := EffectiveBorderColor;
  EdgeInk := clNone;
  if not RoundedCorners and (FEdgeBorders <> ModernAllPanelEdges) then
  begin
    EdgeInk := Stroke;
    Stroke := clNone;
  end;

  {$IFDEF LCLCocoa}
  if (csDesigning in ComponentState) and (Parent is TModernTabSheet) then
    PaintModernSurface(Canvas, ClientRect, ParentSurfaceColor)
  else
    ClearModernAlphaWindow(Self);
  {$ELSE}
  if FShadow or (SurfaceTopInset > 0) or (RoundedCorners and (FCorners <> []) and (FCornerRadius > 0)) then
    PaintModernSurface(Canvas, ClientRect, ParentSurfaceColor);
  {$ENDIF}
  Body := SurfaceRect;
  if IsRectEmpty(Body) then
    Exit;
  CanvasScale := GetCanvasScaleFactor;
  MaxRadius   := Min(Body.Right - Body.Left, Body.Bottom - Body.Top) div 2;
  Radius      := 0;
  if RoundedCorners and (FCorners <> []) then
    Radius := Min(Scale96ToFont(Min(FCornerRadius, MaxRadius * 2)), MaxRadius);
  if FShadow then
  begin
    DrawModernRoundedShadow(Canvas, Body, ClientRect, Radius, Scale96ToFont(3),
      ShadowSigma, 0.36, CanvasScale, FCorners);
  end;
  BodyFill := EffectiveSurfaceColor;
  if GetSurfaceHeader(HeaderBottom, HeaderFill) then
  begin
    HeaderBottom := EnsureRange(HeaderBottom, Body.Top, Body.Bottom);
    PaintBand(Body.Top, HeaderBottom, HeaderFill);
    PaintBand(HeaderBottom, Body.Bottom, BodyFill);
  end
  else
    DrawModernRoundedRect(Canvas, Body, Radius, Max(1, Scale96ToFont(1)),
      BodyFill, Stroke, clNone, CanvasScale, FCorners);
  if EdgeInk <> clNone then
  begin
    EdgeWidth := Min(MaxRadius, Max(1, Scale96ToFont(1)));
    if mpeTop in FEdgeBorders then
      PaintModernSurface(Canvas, Rect(Body.Left, Body.Top, Body.Right, Body.Top + EdgeWidth), EdgeInk);
    if mpeBottom in FEdgeBorders then
      PaintModernSurface(Canvas, Rect(Body.Left, Body.Bottom - EdgeWidth, Body.Right, Body.Bottom), EdgeInk);
    if mpeLeft in FEdgeBorders then
      PaintModernSurface(Canvas, Rect(Body.Left, Body.Top, Body.Left + EdgeWidth, Body.Bottom), EdgeInk);
    if mpeRight in FEdgeBorders then
      PaintModernSurface(Canvas, Rect(Body.Right - EdgeWidth, Body.Top, Body.Right, Body.Bottom), EdgeInk);
  end;
  Size := DecorationPixels(Body);
  if Size = 0 then
    Exit;
  DecorationInk := EffectiveDecorationColor;
  Strip := Body;
  case FDecorationPosition of
    mpdpTop: Strip.Bottom := Strip.Top + Size;
    mpdpBottom: Strip.Top := Strip.Bottom - Size;
    mpdpLeft: Strip.Right := Strip.Left + Size;
    mpdpRight: Strip.Left := Strip.Right - Size;
  end;
  SavedDC := SaveDC(Canvas.Handle);
  try
    IntersectClipRect(Canvas.Handle, Strip.Left, Strip.Top, Strip.Right, Strip.Bottom);
    DrawModernRoundedRect(Canvas, Body, Radius, 0, DecorationInk,
      clNone, clNone, CanvasScale, FCorners);
  finally
    RestoreDC(Canvas.Handle, SavedDC);
    Canvas.Refresh;
  end;
end;

end.
