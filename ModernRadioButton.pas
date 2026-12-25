unit ModernRadioButton;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Math, Controls, Graphics, LCLType, LCLIntf, LMessages, ModernThemeManager;

type
  TModernRadioButton = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FChecked, FSpaceDown: Boolean;
    FGroupIndex: Integer;
    FShowFocusBorder: Boolean;
    FCircleColor, FBorderColor, FCheckedColor, FDotColor, FFocusColor: TColor;
    FOnChange: TNotifyEvent;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure ExcludeSiblings;
    function InSameGroup(Control: TControl): Boolean;
    procedure SetGroupIndex(Value: Integer);
    procedure SelectAdjacent(Direction: Integer);
    procedure CMParentColorChanged(var Message: TLMessage); message CM_PARENTCOLORCHANGED;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
    procedure SetChecked(Value: Boolean);
    procedure SetShowFocusBorder(Value: Boolean);
    function GetAppearanceColor(Index: Integer): TColor;
    procedure SetAppearanceColor(Index: Integer; Value: TColor);
  protected
    procedure Paint; override;
    procedure Loaded; override;
    procedure SetParent(NewParent: TWinControl); override;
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
    property Checked: Boolean read FChecked write SetChecked default False;
    property GroupIndex: Integer read FGroupIndex write SetGroupIndex default 0;
    property CircleColor: TColor index 0 read GetAppearanceColor write SetAppearanceColor default clWindow;
    property BorderColor: TColor index 1 read GetAppearanceColor write SetAppearanceColor default clBtnShadow;
    property CheckedColor: TColor index 2 read GetAppearanceColor write SetAppearanceColor default clHighlight;
    property DotColor: TColor index 3 read GetAppearanceColor write SetAppearanceColor default clHighlight;
    property ShowFocusBorder: Boolean read FShowFocusBorder write SetShowFocusBorder default False;
    property FocusColor: TColor index 4 read GetAppearanceColor write SetAppearanceColor default clHighlight;
    property Caption;
    property Align;
    property Anchors;
    property AutoSize;
    property BorderSpacing;
    property BiDiMode;
    property ParentBiDiMode;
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

implementation

uses Forms, ModernPanel{$IFDEF MSWINDOWS}, ModernButton{$ENDIF};

const
  RadioIndicatorSize = 16;
  RadioAutoSizeInset = 1;

function TModernRadioButton.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernRadioButton.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

constructor TModernRadioButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FCircleColor := clWindow;
  FBorderColor := clBtnShadow;
  FCheckedColor := clHighlight;
  FDotColor := clHighlight;
  FFocusColor := clHighlight;
  Color   := clDefault;
  ParentColor := True;
  ParentBackground := True;
  TabStop := True;
  AccessibleRole := larRadioButton;
  SetInitialBounds(0, 0, 144, 32);
end;

function TModernRadioButton.InSameGroup(Control: TControl): Boolean;
begin
  Result := (Control is TModernRadioButton) and (Control <> Self) and
    (TModernRadioButton(Control).GroupIndex = GroupIndex);
end;

procedure TModernRadioButton.ExcludeSiblings;
var
  I: Integer;
  Sibling: TModernRadioButton;
begin
  if not FChecked or (Parent = nil) or (csLoading in ComponentState) then
    Exit;
  for I := 0 to Parent.ControlCount - 1 do
    if InSameGroup(Parent.Controls[I]) then
    begin
      Sibling := TModernRadioButton(Parent.Controls[I]);
      if Sibling.FChecked then
      begin
        Sibling.FChecked := False;
        Sibling.Invalidate;
      end;
    end;
end;

procedure TModernRadioButton.SetChecked(Value: Boolean);
begin
  if FChecked = Value then
    Exit;
  FChecked := Value;
  ExcludeSiblings;
  Invalidate;
  if ([csLoading, csDesigning, csDestroying] * ComponentState = []) and Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernRadioButton.SetGroupIndex(Value: Integer);
begin
  if FGroupIndex = Value then
    Exit;
  FGroupIndex := Value;
  ExcludeSiblings;
end;

procedure TModernRadioButton.SetParent(NewParent: TWinControl);
begin
  inherited SetParent(NewParent);
  ExcludeSiblings;
end;

procedure TModernRadioButton.Loaded;
begin
  inherited Loaded;
  ExcludeSiblings;
end;

procedure TModernRadioButton.Click;
begin
  if not IsEnabled or (csDesigning in ComponentState) then
    Exit;
  Checked := True;
  inherited Click;
end;

procedure TModernRadioButton.SelectAdjacent(Direction: Integer);
var
  I, Start, Offset, Count: Integer;
  Candidate: TModernRadioButton;
begin
  if Parent = nil then
    Exit;
  Count := Parent.ControlCount;
  Start := 0;
  while (Start < Count) and (Parent.Controls[Start] <> Self) do
    Inc(Start);
  for Offset := 1 to Count - 1 do
  begin
    I := (Start + Direction * Offset + Count) mod Count;
    if not InSameGroup(Parent.Controls[I]) then
      Continue;
    Candidate := TModernRadioButton(Parent.Controls[I]);
    if not Candidate.CanFocus then
      Continue;
    Candidate.SetFocus;
    if Candidate.Focused then
      Candidate.Click;
    Exit;
  end;
end;

procedure TModernRadioButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and not (csDesigning in ComponentState) and CanFocus then
    SetFocus;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TModernRadioButton.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTCHARS or DLGC_WANTARROWS;
end;

procedure TModernRadioButton.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (Key = VK_SPACE) and (Shift = []) then
  begin
    FSpaceDown := True;
    Key := 0;
  end
  else
  if Shift = [] then
    case Key of
      VK_LEFT, VK_UP:
      begin
        Key := 0;
        SelectAdjacent(-1);
      end;
      VK_RIGHT, VK_DOWN:
      begin
        Key := 0;
        SelectAdjacent(1);
      end;
    end;
end;

procedure TModernRadioButton.KeyUp(var Key: Word; Shift: TShiftState);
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

function TModernRadioButton.DialogChar(var Message: TLMKey): Boolean;
begin
  Result := IsAccel(Message.CharCode, Caption) and IsEnabled and CanFocus;
  if Result then
  begin
    SetFocus;
    if Focused then
      Click;
  end
  else
    Result := inherited DialogChar(Message);
end;

procedure TModernRadioButton.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernRadioButton.DoExit;
begin
  FSpaceDown := False;
  Invalidate;
  inherited DoExit;
end;

procedure TModernRadioButton.EnabledChanged;
begin
  inherited EnabledChanged;
  FSpaceDown := False;
  Invalidate;
end;

procedure TModernRadioButton.TextChanged;
begin
  inherited TextChanged;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernRadioButton.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  TextSize: TRect;
begin
  PreferredWidth  := Scale96ToFont(24);
  PreferredHeight := Scale96ToFont(RadioIndicatorSize) + 2 * Scale96ToFont(RadioAutoSizeInset);
  if (Caption = '') or not HandleAllocated then
    Exit;
  Canvas.Font.Assign(Font);
  TextSize := Rect(0, 0, 0, 0);
  DrawText(Canvas.Handle, PChar(Caption), Length(Caption), TextSize,
    DT_CALCRECT or DT_SINGLELINE);
  Inc(PreferredWidth, Scale96ToFont(8) + TextSize.Right);
  PreferredHeight := Max(PreferredHeight, TextSize.Bottom);
end;

procedure TModernRadioButton.CMParentColorChanged(var Message: TLMessage);
begin
  inherited;
  ParentBackground := ParentColor;
  Invalidate;
end;

procedure TModernRadioButton.SetShowFocusBorder(Value: Boolean);
begin
  if FShowFocusBorder = Value then
    Exit;
  FShowFocusBorder := Value;
  Invalidate;
end;

function TModernRadioButton.GetAppearanceColor(Index: Integer): TColor;
begin
  case Index of
    0:
      Result := FCircleColor;
    1:
      Result := FBorderColor;
    2:
      Result := FCheckedColor;
    3:
      Result := FDotColor;
    else
      Result := FFocusColor;
  end;
end;

procedure TModernRadioButton.SetAppearanceColor(Index: Integer; Value: TColor);
begin
  if GetAppearanceColor(Index) = Value then
    Exit;
  case Index of
    0:
      FCircleColor  := Value;
    1:
      FBorderColor  := Value;
    2:
      FCheckedColor := Value;
    3:
      FDotColor     := Value;
    4:
      FFocusColor   := Value;
  end;
  Invalidate;
end;

procedure TModernRadioButton.Paint;
var
  Box: TRect;
  X, Y, Side, DotInset, VerticalInset, Inset, Stroke, TextOverflow: Integer;
  Fill, Border, Mark, FocusInk: TColor;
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
  VerticalInset := Inset;
  if AutoSize then VerticalInset := Scale96ToFont(RadioAutoSizeInset);
  VerticalInset := Min(VerticalInset, Max(0, (ClientHeight - Scale96ToFont(12)) div 2));
  Side := Min(Scale96ToFont(RadioIndicatorSize), Min(ClientWidth - 2 * Inset,
    ClientHeight - 2 * VerticalInset));
  if Side <= 0 then
    Exit;
  RTL := UseRightToLeftAlignment;
  X   := Inset;
  if RTL then
    X    := ClientWidth - Inset - Side;
  Y      := (ClientHeight - Side) div 2;
  Box    := Rect(X, Y, X + Side, Y + Side);
  Fill   := CircleColor;
  Border := BorderColor;
  Mark   := DotColor;
  if Checked then
    Border := CheckedColor;
  if not IsEnabled then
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
    if Checked then
    begin
      Border := Palette.EffectiveAccentColor;
      Mark   := Palette.EffectiveAccentColor;
    end;
    if not IsEnabled then
    begin
      Fill   := Palette.CanvasColor;
      Border := Palette.BorderColor;
      Mark   := Palette.MutedTextColor;
    end;
  end;
  Stroke := Max(1, Scale96ToFont(1));
  Canvas.Pen.Width := Stroke;
  Canvas.Pen.Color := Border;
  Canvas.Pen.Style := psSolid;
  Canvas.Brush.Color := Fill;
  {$IFDEF MSWINDOWS}
  DrawModernRoundedRect(Canvas, Box, Side div 2, Stroke, Fill, Border);
  {$ELSE}
  Canvas.Ellipse(Box.Left, Box.Top, Box.Right, Box.Bottom);
{$ENDIF}
  if Checked and (Side > 2 * Stroke) then
  begin
    DotInset := Max(Stroke, Side div 4);
    InflateRect(Box, -DotInset, -DotInset);
    Canvas.Pen.Style   := psClear;
    Canvas.Brush.Color := Mark;
    {$IFDEF MSWINDOWS}
    DrawModernRoundedRect(Canvas, Box, (Side - 2 * DotInset) div 2, 0, Mark, clNone);
    {$ELSE}
    Canvas.Ellipse(Box.Left, Box.Top, Box.Right, Box.Bottom);
{$ENDIF}
    Canvas.Pen.Style := psSolid;
  end;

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
    TextOverflow := Max(0, Canvas.TextHeight(Caption) - Box.Height);
    InflateRect(Box, 0, (TextOverflow + 1) div 2);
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
  RegisterClass(TModernRadioButton);

end.
