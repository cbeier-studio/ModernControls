unit ModernExpandPanel;

{$mode objfpc}{$H+}

interface

uses Classes, Types, Controls, LMessages, ModernPanel, ModernGroupBox;

type
  TModernExpandPanel = class(TModernGroupBox)
  private
    FCollapsed, FChangingHeight: Boolean;
    FExpandedHeight: Integer;
    FPanelRelativeChildren: Boolean;
    FContent: TModernPanel;
    FOnChange: TNotifyEvent;
    function ChildContainer: TWinControl;
    procedure InsetContent(var Area: TRect);
    procedure ReadPanelRelativeChildren(Reader: TReader);
    procedure WritePanelRelativeChildren(Writer: TWriter);
    procedure RestoreChildLayout;
    function CollapsedHeight: Integer;
    procedure SetCollapsed(Value: Boolean);
    procedure ApplyHeight;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    function HeaderDividerVisible: Boolean; override;
    function ProtectContentBorder: Boolean; override;
    function ChildTopLimit: Integer; override;
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure DefineProperties(Filer: TFiler); override;
    function HeaderCaptionBounds: TRect; override;
    procedure HeaderChanged; override;
    procedure SurfaceLayoutChanged; override;
    function GetChildParent: TComponent; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Paint; override;
    procedure Loaded; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;
    procedure InsertControl(AControl: TControl; Index: Integer); override;
    property Content: TModernPanel read FContent;
  published
    property Collapsed: Boolean read FCollapsed write SetCollapsed default False;
    property ExpandedHeight: Integer read FExpandedHeight write FExpandedHeight default 0;
    property TabStop default True;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

implementation

uses Math, Graphics, Forms, LCLType, ModernButton,
  ModernComponentGuard;

const
  ContentInset = 4;

type
  TExpandPanelContent = class(TModernPanel)
  public
    function EffectiveSurfaceColor: TColor; override;
  end;

function TExpandPanelContent.EffectiveSurfaceColor: TColor;
begin
  if Parent is TModernExpandPanel then
    Result := TModernExpandPanel(Parent).EffectiveSurfaceColor
  else
    Result := inherited EffectiveSurfaceColor;
end;

constructor TModernExpandPanel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  TabStop := True;
  FContent := TExpandPanelContent.Create(Self);
  FContent.Name := 'Content';
  FContent.ControlStyle := FContent.ControlStyle + [csNoDesignSelectable, csNoDesignVisible];
  FContent.ShowBorder := False;
  FContent.RoundedCorners := False;
  FContent.BorderSpacing.Around := Scale96ToFont(ContentInset);
  FContent.Visible := not (csDesigning in ComponentState);
  FContent.Align := alClient;
  // The Anchor Editor lists named siblings, including hidden controls.
  if not (csDesigning in ComponentState) then FContent.Parent := Self;
end;

function TModernExpandPanel.HeaderDividerVisible: Boolean;
begin
  Result := not Collapsed;
end;

function TModernExpandPanel.HeaderCaptionBounds: TRect;
begin
  Result := inherited HeaderCaptionBounds;
  if UseRightToLeftAlignment then Inc(Result.Left, Scale96ToFont(18))
  else Dec(Result.Right, Scale96ToFont(18));
end;

procedure TModernExpandPanel.InsetContent(var Area: TRect);
var
  Spacing: TRect;
  Inset: Integer;
begin
  if csDesigning in ComponentState then
  begin
    Inset := Scale96ToFont(ContentInset);
    Spacing := Rect(Inset, Inset, Inset, Inset);
  end
  else
  begin
    if FContent = nil then Exit;
    FContent.BorderSpacing.GetSpaceAround(Spacing);
  end;
  Inc(Area.Left, Spacing.Left);
  Inc(Area.Top, Spacing.Top);
  Area.Right := Max(Area.Left, Area.Right - Spacing.Right);
  Area.Bottom := Max(Area.Top, Area.Bottom - Spacing.Bottom);
end;

procedure TModernExpandPanel.AdjustClientRect(var ARect: TRect);
begin
  inherited AdjustClientRect(ARect);
  if csDesigning in ComponentState then InsetContent(ARect);
end;

function TModernExpandPanel.ProtectContentBorder: Boolean;
begin
  Result := False;
end;

function TModernExpandPanel.ChildTopLimit: Integer;
var
  Area: TRect;
begin
  if not (csDesigning in ComponentState) then Exit(inherited ChildTopLimit);
  Area := ClientRect;
  AdjustClientRect(Area);
  Result := Area.Top;
end;

function TModernExpandPanel.CollapsedHeight: Integer;
var
  Area: TRect;
begin
  Area := Rect(0, 0, MaxInt div 2, MaxInt div 2);
  inherited AdjustClientRect(Area);
  Result := MaxInt div 2 - (Area.Bottom - Area.Top);
end;

function TModernExpandPanel.ChildContainer: TWinControl;
begin
  if csDesigning in ComponentState then
    Result := Self
  else
    Result := FContent;
end;

function TModernExpandPanel.GetChildParent: TComponent;
begin
  Result := ChildContainer;
end;

procedure TModernExpandPanel.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  Container: TWinControl;
  Child: TControl;
  I: Integer;
begin
  Container := ChildContainer;
  for I := 0 to Container.ControlCount - 1 do
  begin
    Child := Container.Controls[I];
    if (Child <> FContent) and (Child.Owner = Root) then
      Proc(Child);
  end;
end;

procedure TModernExpandPanel.InsertControl(AControl: TControl; Index: Integer);
begin
  if (FContent <> nil) and (AControl <> FContent) and (ChildContainer = FContent) then
    FContent.InsertControl(AControl, Min(Index, FContent.ControlCount))
  else
    inherited InsertControl(AControl, Index);
end;

procedure TModernExpandPanel.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  // Older forms store child bounds relative to the internal content panel.
  Filer.DefineProperty('PanelRelativeChildren', @ReadPanelRelativeChildren,
    @WritePanelRelativeChildren, csDesigning in ComponentState);
end;

procedure TModernExpandPanel.ReadPanelRelativeChildren(Reader: TReader);
begin
  FPanelRelativeChildren := Reader.ReadBoolean;
end;

procedure TModernExpandPanel.WritePanelRelativeChildren(Writer: TWriter);
begin
  Writer.WriteBoolean(True);
end;

procedure TModernExpandPanel.RestoreChildLayout;
var
  Container, PreviousParent: TWinControl;
  Child: TControl;
  Area: TRect;
  Kind: TAnchorKind;
  I, OffsetX, OffsetY: Integer;
begin
  Container := ChildContainer;
  if Container = Self then PreviousParent := FContent else PreviousParent := Self;
  OffsetX := 0;
  OffsetY := 0;
  if FPanelRelativeChildren <> (Container = Self) then
  begin
    Area := ClientRect;
    inherited AdjustClientRect(Area);
    InsetContent(Area);
    OffsetX := Area.Left;
    OffsetY := Area.Top;
    if Container = FContent then
    begin
      OffsetX := -OffsetX;
      OffsetY := -OffsetY;
    end;
  end;
  for I := 0 to Container.ControlCount - 1 do
  begin
    Child := Container.Controls[I];
    if Child = FContent then Continue;
    if (OffsetX <> 0) or (OffsetY <> 0) then
      Child.SetBounds(Child.Left + OffsetX, Child.Top + OffsetY, Child.Width, Child.Height);
    for Kind := Low(TAnchorKind) to High(TAnchorKind) do
      if Child.AnchorSide[Kind].Control = PreviousParent then
        Child.AnchorSide[Kind].Control := Container;
  end;
  FPanelRelativeChildren := Container = Self;
end;

procedure TModernExpandPanel.SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
begin
  if FCollapsed and not FChangingHeight and not (csLoading in ComponentState) then
    AHeight := CollapsedHeight;
  inherited SetBounds(ALeft, ATop, AWidth, AHeight);
end;

procedure TModernExpandPanel.ApplyHeight;
begin
  if FChangingHeight or (ComponentState * [csLoading, csDestroying] <> []) then Exit;
  FChangingHeight := True;
  try
    FContent.Visible := not FCollapsed and (ChildContainer = FContent);
    if FCollapsed then Height := CollapsedHeight
    else if FExpandedHeight > 0 then Height := Scale96ToFont(FExpandedHeight);
  finally
    FChangingHeight := False;
  end;
end;

procedure TModernExpandPanel.SetCollapsed(Value: Boolean);
var
  Host: TCustomForm;
  Guard: TModernComponentGuard;
begin
  if FCollapsed = Value then Exit;
  Guard := TModernComponentGuard.Create(Self);
  try
    if Value and not (csLoading in ComponentState) then
    begin
      FExpandedHeight := Max(1, MulDiv(Height, 96, Scale96ToFont(96)));
      Host := GetParentForm(Self);
      if (Host <> nil) and ContainsControl(Host.ActiveControl) and CanFocus then SetFocus;
      if Guard.Target = nil then Exit;
    end;
    FCollapsed := Value;
    ApplyHeight;
    if Guard.Target = nil then Exit;
    Invalidate;
    if (ComponentState * [csLoading, csDesigning, csDestroying] = []) and
      Assigned(FOnChange) then FOnChange(Self);
  finally
    Guard.Free;
  end;
end;

procedure TModernExpandPanel.Loaded;
begin
  if csDesigning in ComponentState then FContent.Parent := nil;
  RestoreChildLayout;
  inherited Loaded;
  if FCollapsed and (FExpandedHeight <= 0) then
    FExpandedHeight := Max(1, MulDiv(Height, 96, Scale96ToFont(96)));
  ApplyHeight;
end;

procedure TModernExpandPanel.HeaderChanged;
begin
  inherited HeaderChanged;
  if FCollapsed then ApplyHeight;
end;

procedure TModernExpandPanel.SurfaceLayoutChanged;
begin
  inherited SurfaceLayoutChanged;
  if FCollapsed then ApplyHeight;
end;

procedure TModernExpandPanel.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernExpandPanel.DoExit;
begin
  Invalidate;
  inherited DoExit;
end;

procedure TModernExpandPanel.Paint;
var
  Area, Chevron: TRect;
  Ink: TColor;
  Direction: TModernChevronDirection;
begin
  inherited Paint;
  Area := inherited HeaderBounds;
  Chevron := Area;
  if UseRightToLeftAlignment then Chevron.Right := Chevron.Left + Scale96ToFont(28)
  else Chevron.Left := Chevron.Right - Scale96ToFont(28);
  Ink := HeaderTextColor;
  if Collapsed then Direction := mcdDown else Direction := mcdUp;
  DrawModernChevron(Canvas, Chevron, Scale96ToFont(4), Scale96ToFont(2),
    Max(1, Scale96ToFont(1)), Ink, Direction, GetCanvasScaleFactor);
  if Focused and not IsRectEmpty(Area) then
  begin
    InflateRect(Area, -Scale96ToFont(3), -Scale96ToFont(3));
    Canvas.DrawFocusRect(Area);
  end;
end;

procedure TModernExpandPanel.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Guard: TModernComponentGuard;
begin
  Guard := TModernComponentGuard.Create(Self);
  try
    if (Button = mbLeft) and IsEnabled and not (csDesigning in ComponentState) and
      PtInRect(inherited HeaderBounds, Types.Point(X, Y)) then
    begin
      if CanFocus then SetFocus;
      if Guard.Target = nil then Exit;
      Collapsed := not Collapsed;
    end;
    if Guard.Target <> nil then inherited MouseDown(Button, Shift, X, Y);
  finally
    Guard.Free;
  end;
end;

procedure TModernExpandPanel.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  if Message.CharCode in [VK_RETURN, VK_SPACE] then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

procedure TModernExpandPanel.KeyDown(var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) and (Key in [VK_SPACE, VK_RETURN]) and Focused and IsEnabled then
  begin
    Key := 0;
    Collapsed := not Collapsed;
  end
  else inherited KeyDown(Key, Shift);
end;

end.
