unit ModernSwitch;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Controls, Graphics, LCLType, LMessages, ModernThemeManager, ModernLabel;

type
  TModernSwitchLayout = (mslLeft, mslRight, mslTop, mslBottom);

  TModernSwitch = class(TCustomControl)
  private
    FCaptionLabel: TModernLabel;
    FShowCaption, FTransparent: Boolean;
    FCaptionChecked, FCaptionUnchecked: string;
    FLayout: TModernSwitchLayout;
    FThemeBinding: TModernControlTheme;
    FChecked, FSpaceDown, FClicking, FShowFocusBorder: Boolean;
    FColors: array[0..4] of TColor;
    FOnChange: TNotifyEvent;
    procedure SetShowCaption(Value: Boolean);
    procedure SetTransparent(Value: Boolean);
    procedure SetCaptionChecked(const Value: string);
    procedure SetCaptionUnchecked(const Value: string);
    procedure SetLayout(Value: TModernSwitchLayout);
    procedure UpdateCaption;
    procedure CaptionClick(Sender: TObject);
    procedure ContentChanged;
    procedure ContentRects(out SwitchRect, CaptionRect: TRect);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure SetChecked(Value: Boolean);
    procedure SetShowFocusBorder(Value: Boolean);
    function GetAppearanceColor(Index: Integer): TColor;
    procedure SetAppearanceColor(Index: Integer; Value: TColor);
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    function AcceptValueChange: Boolean; virtual;
    class function GetControlClassDefaultSize: TSize; override;
    procedure Paint; override;
    procedure SetColor(Value: TColor); override;
    {$IFDEF LCLCocoa}
    procedure CreateWnd; override;
    {$ENDIF}
    procedure Resize; override;
    procedure FontChanged(Sender: TObject); override;
    procedure Loaded; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure EnabledChanged; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Click; override;
  published
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Checked: Boolean read FChecked write SetChecked default False;
    property CheckedColor: TColor index 0 read GetAppearanceColor write SetAppearanceColor default clHighlight;
    property UncheckedColor: TColor index 1 read GetAppearanceColor write SetAppearanceColor default clBtnShadow;
    property ThumbColor: TColor index 2 read GetAppearanceColor write SetAppearanceColor default clWhite;
    property DisabledColor: TColor index 3 read GetAppearanceColor write SetAppearanceColor default clGrayText;
    property ShowFocusBorder: Boolean read FShowFocusBorder write SetShowFocusBorder default True;
    property FocusColor: TColor index 4 read GetAppearanceColor write SetAppearanceColor default clHighlight;
    property BorderSpacing;
    property Constraints;
    property AutoSize default False;
    property ShowCaption: Boolean read FShowCaption write SetShowCaption default False;
    property CaptionChecked: string read FCaptionChecked write SetCaptionChecked;
    property CaptionUnchecked: string read FCaptionUnchecked write SetCaptionUnchecked;
    property Layout: TModernSwitchLayout read FLayout write SetLayout default mslRight;
    property Font;
    property ParentFont;
    property Align;
    property Anchors;
    property BiDiMode;
    property ParentBiDiMode;
    property Color default clDefault;
    property ParentColor default True;
    property Transparent: Boolean read FTransparent write SetTransparent default False;
    property Enabled;
    property Hint;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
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
  Math, ModernButton;

class function TModernSwitch.GetControlClassDefaultSize: TSize;
begin
  Result := Size(56, 32);
end;

function TModernSwitch.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

function TModernSwitch.AcceptValueChange: Boolean;
begin
  Result := True;
end;

procedure TModernSwitch.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
  FCaptionLabel.ThemeManager := AValue;
end;

constructor TModernSwitch.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop];
  FLayout := mslRight;
  FCaptionChecked := 'On';
  FCaptionUnchecked := 'Off';
  FCaptionLabel := TModernLabel.Create(Self);
  FCaptionLabel.SetSubComponent(True);
  FCaptionLabel.ControlStyle := FCaptionLabel.ControlStyle +
    [csNoDesignVisible, csNoDesignSelectable];
  FCaptionLabel.Parent := Self;
  FCaptionLabel.AutoSize := False;
  FCaptionLabel.Transparent := True;
  FCaptionLabel.ShowAccelChar := False;
  FCaptionLabel.ParentFont := True;
  FCaptionLabel.Visible := False;
  FCaptionLabel.BoundsRect := Rect(0, 0, 0, 0);
  FCaptionLabel.OnClick := @CaptionClick;
  FColors[0] := clHighlight;
  FColors[1] := clBtnShadow;
  FColors[2] := clWhite;
  FColors[3] := clGrayText;
  FColors[4] := clHighlight;
  FShowFocusBorder := True;
  Color      := clDefault;
  ParentColor := True;
  ParentBackground := True;
  TabStop    := True;
  AccessibleRole := larCheckBox;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

procedure TModernSwitch.CaptionClick(Sender: TObject);
begin
  if CanFocus then SetFocus;
  Click;
end;

procedure TModernSwitch.SetShowCaption(Value: Boolean);
begin
  if FShowCaption = Value then Exit;
  FShowCaption := Value;
  ContentChanged;
end;

procedure TModernSwitch.SetCaptionChecked(const Value: string);
begin
  if FCaptionChecked = Value then Exit;
  FCaptionChecked := Value;
  ContentChanged;
end;

procedure TModernSwitch.SetCaptionUnchecked(const Value: string);
begin
  if FCaptionUnchecked = Value then Exit;
  FCaptionUnchecked := Value;
  ContentChanged;
end;

procedure TModernSwitch.SetLayout(Value: TModernSwitchLayout);
begin
  if FLayout = Value then Exit;
  FLayout := Value;
  ContentChanged;
end;

procedure TModernSwitch.CalculatePreferredSize(var PreferredWidth,
  PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  TextWidth, TextHeight, Gap: Integer;
begin
  PreferredWidth := Scale96ToFont(56);
  PreferredHeight := Scale96ToFont(32);
  if not ShowCaption then Exit;
  Canvas.Font := Font;
  TextWidth := Max(Canvas.TextWidth(CaptionChecked), Canvas.TextWidth(CaptionUnchecked));
  TextHeight := Canvas.TextHeight('Ag');
  Gap := Scale96ToFont(8);
  if TextWidth = 0 then Gap := 0;
  if Layout in [mslLeft, mslRight] then
  begin
    Inc(PreferredWidth, Gap + TextWidth);
    PreferredHeight := Max(PreferredHeight, TextHeight);
  end
  else
  begin
    PreferredWidth := Max(PreferredWidth, TextWidth);
    Inc(PreferredHeight, Gap + TextHeight);
  end;
end;

procedure TModernSwitch.ContentRects(out SwitchRect, CaptionRect: TRect);
var
  W, H, TextWidth, TextHeight, Gap, Total: Integer;
begin
  W := Min(ClientWidth, Scale96ToFont(56));
  H := Min(ClientHeight, Scale96ToFont(32));
  SwitchRect := Bounds((ClientWidth - W) div 2, (ClientHeight - H) div 2, W, H);
  CaptionRect := Rect(0, 0, 0, 0);
  if not ShowCaption then Exit;
  Canvas.Font := Font;
  TextWidth := Max(Canvas.TextWidth(CaptionChecked), Canvas.TextWidth(CaptionUnchecked));
  TextHeight := Canvas.TextHeight('Ag');
  Gap := Scale96ToFont(8);
  if TextWidth = 0 then Gap := 0;
  if Layout in [mslLeft, mslRight] then
  begin
    W := Min(W, Max(0, ClientWidth - Gap));
    TextWidth := Min(TextWidth, Max(0, ClientWidth - W - Gap));
    Total := W + Gap + TextWidth;
    SwitchRect.Left := (ClientWidth - Total) div 2;
    CaptionRect := Bounds(SwitchRect.Left + W + Gap,
      (ClientHeight - TextHeight) div 2, TextWidth, TextHeight);
    if Layout = mslLeft then
    begin
      CaptionRect.Left := SwitchRect.Left;
      CaptionRect.Right := CaptionRect.Left + TextWidth;
      Inc(SwitchRect.Left, TextWidth + Gap);
    end;
    SwitchRect.Right := SwitchRect.Left + W;
  end
  else
  begin
    H := Min(H, Max(0, ClientHeight - Gap));
    TextHeight := Min(TextHeight, Max(0, ClientHeight - H - Gap));
    Total := H + Gap + TextHeight;
    SwitchRect.Top := (ClientHeight - Total) div 2;
    CaptionRect := Bounds(0, SwitchRect.Top + H + Gap, ClientWidth, TextHeight);
    if Layout = mslTop then
    begin
      CaptionRect.Top := SwitchRect.Top;
      CaptionRect.Bottom := CaptionRect.Top + TextHeight;
      Inc(SwitchRect.Top, TextHeight + Gap);
    end;
    SwitchRect.Bottom := SwitchRect.Top + H;
  end;
end;

procedure TModernSwitch.UpdateCaption;
var
  SwitchRect, CaptionRect: TRect;
  CaptionText: string;
begin
  if FCaptionLabel = nil then Exit;
  if ShowCaption then
  begin
    if Checked then CaptionText := CaptionChecked
    else CaptionText := CaptionUnchecked;
  end
  else
    CaptionText := '';
  ContentRects(SwitchRect, CaptionRect);
  DisableAutoSizing;
  try
    if FCaptionLabel.Caption <> CaptionText then
      FCaptionLabel.Caption := CaptionText;
    if FCaptionLabel.Visible <> ShowCaption then
      FCaptionLabel.Visible := ShowCaption;
    if FCaptionLabel.Alignment <> taCenter then
      FCaptionLabel.Alignment := taCenter;
    if not EqualRect(FCaptionLabel.BoundsRect, CaptionRect) then
      FCaptionLabel.BoundsRect := CaptionRect;
  finally
    EnableAutoSizing;
  end;
end;

procedure TModernSwitch.ContentChanged;
begin
  InvalidatePreferredSize;
  AdjustSize;
  UpdateCaption;
  Invalidate;
end;

procedure TModernSwitch.Resize;
begin
  inherited Resize;
  UpdateCaption;
end;

procedure TModernSwitch.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  if FCaptionLabel <> nil then ContentChanged;
end;

procedure TModernSwitch.Loaded;
begin
  inherited Loaded;
  ContentChanged;
end;

procedure TModernSwitch.SetChecked(Value: Boolean);
begin
  if FChecked = Value then
    Exit;
  FChecked := Value;
  UpdateCaption;
  Invalidate;
  if not AcceptValueChange then Exit;
  if ([csLoading, csDesigning, csDestroying] * ComponentState = []) and Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernSwitch.SetShowFocusBorder(Value: Boolean);
begin
  if FShowFocusBorder = Value then
    Exit;
  FShowFocusBorder := Value;
  Invalidate;
end;

function TModernSwitch.GetAppearanceColor(Index: Integer): TColor;
begin
  Result := FColors[Index];
end;

procedure TModernSwitch.SetAppearanceColor(Index: Integer; Value: TColor);
begin
  if FColors[Index] = Value then
    Exit;
  FColors[Index] := Value;
  Invalidate;
end;

procedure TModernSwitch.Click;
begin
  if not IsEnabled or FClicking or (csDesigning in ComponentState) then
    Exit;
  FClicking := True;
  try
    Checked := not Checked;
    inherited Click;
  finally
    FClicking := False;
  end;
end;

procedure TModernSwitch.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and not (csDesigning in ComponentState) and CanFocus then
    SetFocus;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TModernSwitch.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTCHARS;
end;

procedure TModernSwitch.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (Key = VK_SPACE) and (Shift = []) then
  begin
    FSpaceDown := True;
    Key := 0;
  end;
end;

procedure TModernSwitch.KeyUp(var Key: Word; Shift: TShiftState);
var
  Activate: Boolean;
begin
  Activate := FSpaceDown;
  if Key = VK_SPACE then
    FSpaceDown := False;
  inherited KeyUp(Key, Shift);
  if (Key = VK_SPACE) and Activate then
  begin
    Key := 0;
    if Focused then
      Click;
  end;
end;

procedure TModernSwitch.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernSwitch.DoExit;
begin
  FSpaceDown := False;
  Invalidate;
  inherited DoExit;
end;

procedure TModernSwitch.EnabledChanged;
begin
  inherited EnabledChanged;
  FSpaceDown := False;
  Invalidate;
end;

procedure TModernSwitch.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  if FTransparent then ParentBackground := True;
end;

procedure TModernSwitch.SetTransparent(Value: Boolean);
begin
  if FTransparent = Value then Exit;
  FTransparent := Value;
  ParentBackground := Value or ParentColor;
  Invalidate;
end;

{$IFDEF LCLCocoa}
procedure TModernSwitch.CreateWnd;
begin
  inherited CreateWnd;
  PrepareModernAlphaWindow(Self);
end;
{$ENDIF}

procedure TModernSwitch.Paint;
var
  Track, Outline, Thumb, SwitchRect, CaptionRect: TRect;
  TrackWidth, TrackHeight, ThumbSize, Inset, FocusWidth: Integer;
  TrackFill, Stroke, ThumbInk, FocusInk: TColor;
  Palette: TModernTheme;
  StrokeWidth: Integer;
  CanvasScale: Double;
begin
  Palette  := TModernControlTheme.PaletteOf(FThemeBinding);
  ThumbInk := ThumbColor;
  FocusInk := FocusColor;
  if FTransparent then
    PaintModernParentBackground(Self, Canvas)
  else if not ParentColor then
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := GetRGBColorResolvingParent;
    Canvas.FillRect(ClientRect);
  end;

  ContentRects(SwitchRect, CaptionRect);
  FocusWidth  := Max(1, Scale96ToFont(2));
  TrackWidth  := Min(Scale96ToFont(48), SwitchRect.Right - SwitchRect.Left - 2 * FocusWidth);
  TrackHeight := Min(Scale96ToFont(22), Min(TrackWidth, SwitchRect.Bottom - SwitchRect.Top - 2 * FocusWidth));
  // Even diameters let the two semicircles meet on the center line.
  TrackHeight := (TrackHeight div 2) * 2;
  if TrackHeight < 2 then
    Exit;
  Track     := Bounds(SwitchRect.Left + (SwitchRect.Right - SwitchRect.Left - TrackWidth) div 2,
    SwitchRect.Top + (SwitchRect.Bottom - SwitchRect.Top - TrackHeight) div 2, TrackWidth, TrackHeight);
  CanvasScale := GetCanvasScaleFactor;
  TrackFill := UncheckedColor;
  if Checked then
    TrackFill := CheckedColor;
  if not IsEnabled then
    TrackFill := DisabledColor;
  if Palette <> nil then
  begin
    TrackFill := Palette.BorderColor;
    ThumbInk  := Palette.SurfaceColor;
    FocusInk  := Palette.FocusColor;
    if Checked then
    begin
      TrackFill := Palette.EffectiveAccentColor;
      ThumbInk  := Palette.EffectiveOnAccentColor;
    end;
    ;
    if not IsEnabled then
    begin
      TrackFill := Palette.CanvasColor;
      ThumbInk  := Palette.MutedTextColor;
    end;
  end;
  Outline     := Track;
  Stroke      := clNone;
  StrokeWidth := 0;
  if ShowFocusBorder and Focused and IsEnabled and (FocusInk <> clNone) then
  begin
    Stroke      := FocusInk;
    StrokeWidth := FocusWidth;
    InflateRect(Outline, StrokeWidth, StrokeWidth);
  end;
  // Sample the fill and stroke together so no background shows at their seam.
  DrawModernRoundedRect(Canvas, Outline, TrackHeight div 2 + StrokeWidth,
    StrokeWidth, TrackFill, Stroke, clNone, CanvasScale);

  Inset     := Min(Scale96ToFont(4), TrackHeight div 2 - 1);
  ThumbSize := TrackHeight - 2 * Inset;
  Thumb     := Bounds(Track.Left + Inset, Track.Top + Inset, ThumbSize, ThumbSize);
  if Checked xor UseRightToLeftAlignment then
    OffsetRect(Thumb, TrackWidth - TrackHeight, 0);
  DrawModernRoundedRect(Canvas, Thumb, ThumbSize div 2, 0, ThumbInk,
    clNone, clNone, CanvasScale);
end;

end.
