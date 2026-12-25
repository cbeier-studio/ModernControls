unit ModernCheckBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Math, Controls, Graphics, StdCtrls, LCLType, LCLIntf, LMessages, ModernThemeManager;

type
  TModernCheckBoxChangingEvent = procedure(Sender: TObject; NewState: TCheckBoxState; var Allow: Boolean) of object;

  TModernCheckBox = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FState: TCheckBoxState;
    FAllowGrayed, FReadOnly, FChanging, FSpaceDown: Boolean;
    FShowFocusBorder: Boolean;
    FBoxColor, FBorderColor, FCheckedColor, FMarkColor, FFocusColor: TColor;
    FCornerRadius: Integer;
    FOnChanging: TModernCheckBoxChangingEvent;
    FOnChange: TNotifyEvent;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure CMParentColorChanged(var Message: TLMessage); message CM_PARENTCOLORCHANGED;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
    function GetChecked: Boolean;
    procedure SetChecked(Value: Boolean);
    procedure SetCornerRadius(Value: Integer);
    procedure SetShowFocusBorder(Value: Boolean);
    function GetAppearanceColor(Index: Integer): TColor;
    procedure SetAppearanceColor(Index: Integer; Value: TColor);
  protected
    procedure SetState(Value: TCheckBoxState); virtual;
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure TextChanged; override;
    procedure EnabledChanged; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
    function DialogChar(var Message: TLMKey): Boolean; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Click; override;
  published
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property State: TCheckBoxState read FState write SetState default cbUnchecked;
    property Checked: Boolean read GetChecked write SetChecked stored False;
    property AllowGrayed: Boolean read FAllowGrayed write FAllowGrayed default False;
    property ReadOnly: Boolean read FReadOnly write FReadOnly default False;
    property BoxColor: TColor index 0 read GetAppearanceColor write SetAppearanceColor default clWindow;
    property BorderColor: TColor index 1 read GetAppearanceColor write SetAppearanceColor default clBtnShadow;
    property CheckedColor: TColor index 2 read GetAppearanceColor write SetAppearanceColor default clHighlight;
    property MarkColor: TColor index 3 read GetAppearanceColor write SetAppearanceColor default clHighlightText;
    property ShowFocusBorder: Boolean read FShowFocusBorder write SetShowFocusBorder default False;
    property FocusColor: TColor index 4 read GetAppearanceColor write SetAppearanceColor default clHighlight;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property Caption;
    property Align;
    property Anchors;
    property AutoSize;
    property BorderSpacing;
    property Color default clDefault;
    property Constraints;
    property ParentColor default True;
    property Enabled;
    property Font;
    property ParentFont;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property OnChanging: TModernCheckBoxChangingEvent read FOnChanging write FOnChanging;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnClick;
    property OnEnter;
    property OnExit;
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
    property OnKeyPress;
    property OnUTF8KeyPress;
  end;

procedure DrawModernCheckBox(Canvas: TCanvas; const Box: TRect; AState: TCheckBoxState;
  AEnabled: Boolean; Palette: TModernTheme; Diameter, Stroke, MarkStroke: Integer;
  BoxColor: TColor = clWindow; BorderColor: TColor = clBtnShadow; CheckedColor: TColor = clHighlight;
  MarkColor: TColor = clHighlightText);

implementation

uses Forms, ModernPanel{$IFDEF MSWINDOWS}, ModernButton{$ENDIF};

function TModernCheckBox.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernCheckBox.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

constructor TModernCheckBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FBoxColor := clWindow;
  FBorderColor := clBtnShadow;
  FCheckedColor := clHighlight;
  FMarkColor := clHighlightText;
  FFocusColor := clHighlight;
  FCornerRadius := 4;
  Color   := clDefault;
  ParentColor := True;
  ParentBackground := True;
  TabStop := True;
  AccessibleRole := larCheckBox;
  SetInitialBounds(0, 0, 144, 32);
end;

function TModernCheckBox.GetChecked: Boolean;
begin
  Result := State = cbChecked;
end;

procedure TModernCheckBox.SetChecked(Value: Boolean);
begin
  if Value then
    State := cbChecked
  else
    State := cbUnchecked;
end;

procedure TModernCheckBox.SetState(Value: TCheckBoxState);
begin
  if FState = Value then
    Exit;
  FState := Value;
  Invalidate;
  if ([csLoading, csDesigning, csDestroying] * ComponentState = []) and Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernCheckBox.Click;
var
  NextState, Previous: TCheckBoxState;
  Allow: Boolean;
begin
  if not IsEnabled or ReadOnly or FChanging or (csDesigning in ComponentState) then
    Exit;
  Previous := State;
  case Previous of
    cbUnchecked:
      NextState := cbChecked;
    cbChecked:
      if AllowGrayed then
        NextState := cbGrayed
      else
        NextState := cbUnchecked;
    else
      NextState := cbUnchecked;
  end;
  Allow     := True;
  FChanging := True;
  try
    if Assigned(FOnChanging) then
      FOnChanging(Self, NextState, Allow);
    if not Allow or not IsEnabled or ReadOnly or (State <> Previous) or
      ((NextState = cbGrayed) and not AllowGrayed) then
      Exit;
    State := NextState;
    if State = NextState then
      inherited Click;
  finally
    FChanging := False;
  end;
end;

procedure TModernCheckBox.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and not (csDesigning in ComponentState) and CanFocus then
    SetFocus;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TModernCheckBox.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTCHARS;
end;

procedure TModernCheckBox.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (Key = VK_SPACE) and (Shift = []) then
  begin
    FSpaceDown := True;
    Key := 0;
  end;
end;

procedure TModernCheckBox.KeyUp(var Key: Word; Shift: TShiftState);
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

function TModernCheckBox.DialogChar(var Message: TLMKey): Boolean;
begin
  Result := IsAccel(Message.CharCode, Caption) and IsEnabled and CanFocus;
  if Result then
  begin
    SetFocus;
    Click;
  end
  else
    Result := inherited DialogChar(Message);
end;

procedure TModernCheckBox.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernCheckBox.DoExit;
begin
  FSpaceDown := False;
  Invalidate;
  inherited DoExit;
end;

procedure TModernCheckBox.EnabledChanged;
begin
  inherited EnabledChanged;
  FSpaceDown := False;
  Invalidate;
end;

procedure TModernCheckBox.TextChanged;
begin
  inherited TextChanged;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernCheckBox.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  TextSize: TRect;
begin
  PreferredWidth  := Scale96ToFont(24);
  PreferredHeight := Scale96ToFont(18);
  if (Caption = '') or not HandleAllocated then
    Exit;
  Canvas.Font.Assign(Font);
  TextSize := Rect(0, 0, 0, 0);
  DrawText(Canvas.Handle, PChar(Caption), Length(Caption), TextSize,
    DT_CALCRECT or DT_SINGLELINE);
  Inc(PreferredWidth, Scale96ToFont(8) + TextSize.Right);
  PreferredHeight := Max(PreferredHeight, TextSize.Bottom);
end;

procedure TModernCheckBox.SetCornerRadius(Value: Integer);
begin
  Value := EnsureRange(Value, 0, 8);
  if FCornerRadius = Value then
    Exit;
  FCornerRadius := Value;
  Invalidate;
end;

procedure TModernCheckBox.CMParentColorChanged(var Message: TLMessage);
begin
  inherited;
  ParentBackground := ParentColor;
  Invalidate;
end;

procedure TModernCheckBox.SetShowFocusBorder(Value: Boolean);
begin
  if FShowFocusBorder = Value then
    Exit;
  FShowFocusBorder := Value;
  Invalidate;
end;

function TModernCheckBox.GetAppearanceColor(Index: Integer): TColor;
begin
  case Index of
    0:
      Result := FBoxColor;
    1:
      Result := FBorderColor;
    2:
      Result := FCheckedColor;
    3:
      Result := FMarkColor;
    else
      Result := FFocusColor;
  end;
end;

procedure TModernCheckBox.SetAppearanceColor(Index: Integer; Value: TColor);
begin
  if GetAppearanceColor(Index) = Value then
    Exit;
  case Index of
    0:
      FBoxColor     := Value;
    1:
      FBorderColor  := Value;
    2:
      FCheckedColor := Value;
    3:
      FMarkColor    := Value;
    4:
      FFocusColor   := Value;
  end;
  Invalidate;
end;

procedure DrawModernCheckBox(Canvas: TCanvas; const Box: TRect; AState: TCheckBoxState;
  AEnabled: Boolean; Palette: TModernTheme; Diameter, Stroke, MarkStroke: Integer; BoxColor: TColor;
  BorderColor: TColor; CheckedColor: TColor; MarkColor: TColor);
var
  X, Y, Side: Integer;
  Fill, Border, Mark: TColor;
begin
  X    := Box.Left;
  Y    := Box.Top;
  Side := Box.Right - Box.Left;
  if Side <= 0 then
    Exit;
  Fill   := BoxColor;
  Border := BorderColor;
  Mark   := MarkColor;
  if AState <> cbUnchecked then
  begin
    Fill   := CheckedColor;
    Border := CheckedColor;
  end;
  if not AEnabled then
  begin
    Fill   := clBtnFace;
    Border := clBtnShadow;
    Mark   := clGrayText;
  end;
  if Palette <> nil then
  begin
    Fill   := Palette.SurfaceColor;
    Border := Palette.BorderColor;
    Mark   := Palette.TextColor;
    if AState <> cbUnchecked then
    begin
      Fill   := Palette.SelectionColor;
      Border := Palette.EffectiveAccentColor;
    end;
    if not AEnabled then
    begin
      Fill   := Palette.CanvasColor;
      Border := Palette.BorderColor;
      Mark   := Palette.MutedTextColor;
    end;
  end;
  Canvas.Pen.Width := Stroke;
  Canvas.Pen.Color := Border;
  Canvas.Pen.Style := psSolid;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Fill;
  Diameter := Min(Side, Diameter);
  {$IFDEF MSWINDOWS}
  DrawModernRoundedRect(Canvas, Box, Diameter div 2, Stroke, Fill, Border);
  {$ELSE}
  if Diameter > 0 then Canvas.RoundRect(Box, Diameter, Diameter)
  else Canvas.Rectangle(Box);
{$ENDIF}

  Canvas.Pen.Color := Mark;
  Canvas.Pen.Width := MarkStroke;
  if AState = cbChecked then
  {$IFDEF MSWINDOWS}
    DrawModernCheckMark(Canvas, Box, Canvas.Pen.Width, Mark)
  {$ELSE}
    Canvas.Polyline([Point(X + Side * 4 div 16, Y + Side * 8 div 16),
      Point(X + Side * 7 div 16, Y + Side * 11 div 16),
      Point(X + Side * 12 div 16, Y + Side * 5 div 16)])
{$ENDIF}
  else
  if AState = cbGrayed then
  {$IFDEF MSWINDOWS}
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := Mark;
    Canvas.FillRect(X + Side div 4, Y + (Side - Canvas.Pen.Width) div 2,
      X + Side - Side div 4, Y + (Side - Canvas.Pen.Width) div 2 + Canvas.Pen.Width);
  end;
  {$ELSE}
    Canvas.Line(X + Side div 4, Y + Side div 2, X + Side * 3 div 4, Y + Side div 2);
{$ENDIF}

end;

procedure TModernCheckBox.Paint;
var
  Box: TRect;
  X, Y, Side, Inset, Stroke: Integer;
  FocusInk: TColor;
  Palette: TModernTheme;
  RTL: Boolean;
begin
  Palette  := TModernControlTheme.PaletteOf(FThemeBinding);
  FocusInk := FocusColor;
  if Palette <> nil then
    FocusInk := Palette.FocusColor;
  if ParentColor and (Parent is TModernPanel) then
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := TModernPanel(Parent).EffectiveSurfaceColor;
    Canvas.FillRect(ClientRect);
  end
  else
  if not ParentColor or ((Color <> clDefault) and (Color <> clBtnFace)) then
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := GetRGBColorResolvingParent;
    Canvas.FillRect(ClientRect);
  end;

  Inset := Scale96ToFont(4);
  Side  := Min(Scale96ToFont(16), Min(ClientWidth - 2 * Inset, ClientHeight - 2 * Scale96ToFont(1)));
  if Side <= 0 then
    Exit;
  RTL := UseRightToLeftAlignment;
  X   := Inset;
  if RTL then
    X    := ClientWidth - Inset - Side;
  Y      := (ClientHeight - Side) div 2;
  Box    := Rect(X, Y, X + Side, Y + Side);
  Stroke := Max(1, Scale96ToFont(1));
  DrawModernCheckBox(Canvas, Box, State, IsEnabled, Palette,
    2 * Scale96ToFont(CornerRadius), Stroke,
    Max(1, Scale96ToFont(2)), BoxColor, BorderColor, CheckedColor, MarkColor);

  Canvas.Font.Assign(Font);
  if not IsEnabled then
    Canvas.Font.Color := clGrayText;
  if Palette <> nil then
  begin
    Canvas.Font.Color := Palette.TextColor;
    if not IsEnabled then
      Canvas.Font.Color := Palette.MutedTextColor;
  end;
  Canvas.Brush.Style := bsClear;
  Box := ClientRect;
  InflateRect(Box, -Inset, 0);
  if RTL then
    Box.Right := X - Scale96ToFont(8)
  else
    Box.Left  := X + Side + Scale96ToFont(8);
  if (Caption <> '') and (Box.Right > Box.Left) then
  begin
    if RTL then
      DrawText(Canvas.Handle, PChar(Caption), Length(Caption), Box,
        DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS or DT_RIGHT or DT_RTLREADING)
    else
      DrawText(Canvas.Handle, PChar(Caption), Length(Caption), Box,
        DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS);
  end;
  if ShowFocusBorder and Focused and IsEnabled and (FocusInk <> clNone) then
  begin
    Canvas.Pen.Color := FocusInk;
    Canvas.Pen.Width := Stroke;
    Canvas.Rectangle(0, 0, ClientWidth, ClientHeight);
  end;
end;

initialization
  RegisterClass(TModernCheckBox);

end.
