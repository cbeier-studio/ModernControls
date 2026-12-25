unit ModernBreadcrumb;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, Menus, LCLType, LMessages,
  ModernThemeManager, ModernPopupMenu;

type
  TModernBreadcrumbItem = class(TCollectionItem)
  private
    FCaption: string;
    FEnabled: Boolean;
    procedure SetCaption(const Value: string);
    procedure SetEnabled(Value: Boolean);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(ACollection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property Enabled: Boolean read FEnabled write SetEnabled default True;
  end;

  TModernBreadcrumbItems = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TModernBreadcrumbItem;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    function Add: TModernBreadcrumbItem;
    property Items[Index: Integer]: TModernBreadcrumbItem read GetItem; default;
  end;

  TModernBreadcrumbNavigateEvent = procedure(Sender: TObject; Index: Integer) of object;

  TModernBreadcrumb = class(TCustomControl)
  private
  type
    TSegment = record
      Index: Integer;
      Bounds: TRect;
    end;
    TSegments = array of TSegment;
  private
    FItems: TModernBreadcrumbItems;
    FMenu: TModernPopupMenu;
    FMenuValid: Boolean;
    FFocusIndex, FHotIndex, FPressedIndex: Integer;
    FThemeBinding: TModernControlTheme;
    FOnNavigate: TModernBreadcrumbNavigateEvent;
    procedure SetItems(Value: TModernBreadcrumbItems);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure ItemsChanged;
    function BuildLayout: TSegments;
    function SegmentAt(X, Y: Integer): Integer;
    function CanActivate(Index: Integer): Boolean;
    procedure Activate(Index: Integer);
    procedure OverflowClick(Sender: TObject);
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure Paint; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Align;
    property Anchors;
    property BorderSpacing;
    property Color;
    property Constraints;
    property Enabled;
    property Font;
    property Hint;
    property Items: TModernBreadcrumbItems read FItems write SetItems;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Visible;
    property OnChangeBounds;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnUTF8KeyPress;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnNavigate: TModernBreadcrumbNavigateEvent read FOnNavigate write FOnNavigate;
    property OnResize;
  end;

implementation

uses
  Math, SysUtils, ModernButton;

const
  OverflowIndex = -1;
  NoIndex = -2;
  OverflowCaption = '…';

constructor TModernBreadcrumbItem.Create(ACollection: TCollection);
begin
  inherited Create(ACollection);
  FEnabled := True;
end;

procedure TModernBreadcrumbItem.Assign(Source: TPersistent);
var
  Item: TModernBreadcrumbItem;
begin
  if Source is TModernBreadcrumbItem then
  begin
    Item     := TModernBreadcrumbItem(Source);
    FCaption := Item.Caption;
    FEnabled := Item.Enabled;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;

function TModernBreadcrumbItem.GetDisplayName: string;
begin
  Result := Caption;
  if Result = '' then
    Result := inherited GetDisplayName;
end;

procedure TModernBreadcrumbItem.SetCaption(const Value: string);
begin
  if Value = FCaption then
    Exit;
  FCaption := Value;
  Changed(False);
end;

procedure TModernBreadcrumbItem.SetEnabled(Value: Boolean);
begin
  if Value = FEnabled then
    Exit;
  FEnabled := Value;
  Changed(False);
end;

function TModernBreadcrumbItems.Add: TModernBreadcrumbItem;
begin
  Result := TModernBreadcrumbItem(inherited Add);
end;

function TModernBreadcrumbItems.GetItem(Index: Integer): TModernBreadcrumbItem;
begin
  Result := TModernBreadcrumbItem(inherited Items[Index]);
end;

procedure TModernBreadcrumbItems.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  TModernBreadcrumb(GetOwner).ItemsChanged;
end;

class function TModernBreadcrumb.GetControlClassDefaultSize: TSize;
begin
  Result := Size(360, 32);
end;

constructor TModernBreadcrumb.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FItems    := TModernBreadcrumbItems.Create(Self, TModernBreadcrumbItem);
  FMenu     := TModernPopupMenu.Create(Self);
  FMenu.ThemeManager := ThemeManager;
  FFocusIndex := NoIndex;
  FHotIndex := NoIndex;
  FPressedIndex := NoIndex;
  Color     := clDefault;
  ParentColor := True;
  TabStop   := True;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

destructor TModernBreadcrumb.Destroy;
begin
  FreeAndNil(FItems);
  inherited Destroy;
end;

procedure TModernBreadcrumb.SetItems(Value: TModernBreadcrumbItems);
begin
  if Value <> FItems then
    FItems.Assign(Value);
end;

procedure TModernBreadcrumb.ItemsChanged;
begin
  FMenuValid    := False;
  FFocusIndex   := NoIndex;
  FHotIndex     := NoIndex;
  FPressedIndex := NoIndex;
  if not (csDestroying in ComponentState) then
    Invalidate;
end;

function TModernBreadcrumb.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernBreadcrumb.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
  if FMenu <> nil then
    FMenu.ThemeManager := Value;
end;

function TModernBreadcrumb.BuildLayout: TSegments;
var
  Widths: array of Integer;
  Last, I, X, Padding, Gap, Total, OverflowWidth, CurrentReserve: Integer;

  procedure AddSegment(Index, SegmentWidth: Integer);
  var
    N: Integer;
  begin
    N := Length(Result);
    SetLength(Result, N + 1);
    Result[N].Index  := Index;
    Result[N].Bounds := Rect(X, 0, X + SegmentWidth, ClientHeight);
    Inc(X, SegmentWidth + Gap);
  end;

begin
  Result := nil;
  if (FItems = nil) or (FItems.Count = 0) or (ClientWidth <= 0) then
    Exit;
  Last    := FItems.Count - 1;
  Padding := Scale96ToForm(8);
  Gap     := Scale96ToForm(12);
  Canvas.Font.Assign(Font);
  Widths := nil;
  SetLength(Widths, FItems.Count);
  Total := Last * Gap;
  for I := 0 to Last do
  begin
    if I = Last then
      Canvas.Font.Style := Font.Style + [fsBold];
    Widths[I] := Canvas.TextWidth(FItems[I].Caption) + 2 * Padding;
    Inc(Total, Widths[I]);
  end;
  Canvas.Font.Style := Font.Style;
  X := 0;
  if Total <= ClientWidth then
  begin
    for I := 0 to Last do
      AddSegment(I, Widths[I]);
    Exit;
  end;
  if Last > 0 then
  begin
    OverflowWidth  := Canvas.TextWidth(OverflowCaption) + 2 * Padding;
    CurrentReserve := Min(Widths[Last], Scale96ToForm(80));
    if ClientWidth >= OverflowWidth + Gap + CurrentReserve then
    begin
      if (Last > 1) and (ClientWidth >= Widths[0] + 2 * Gap + OverflowWidth + CurrentReserve) then
        AddSegment(0, Widths[0]);
      AddSegment(OverflowIndex, OverflowWidth);
    end;
  end;
  AddSegment(Last, Min(Widths[Last], ClientWidth - X));
end;

function TModernBreadcrumb.CanActivate(Index: Integer): Boolean;
begin
  Result := Enabled and (Index = OverflowIndex);
  if Enabled and (Index >= 0) and (Index < FItems.Count - 1) then
    Result := FItems[Index].Enabled;
end;

function TModernBreadcrumb.SegmentAt(X, Y: Integer): Integer;
var
  Segment: TSegment;
begin
  for Segment in BuildLayout do
    if PtInRect(Segment.Bounds, Point(X, Y)) then
      Exit(Segment.Index);
  Result := NoIndex;
end;

procedure TModernBreadcrumb.Paint;
var
  Layout: TSegments;
  Palette: TModernTheme;
  Background, Ink, Muted, Hover, FocusColor: TColor;
  Style: TTextStyle;
  Bounds: TRect;
  I, Index, ChevronSize, Padding: Integer;
  LabelText: string;
  FocusTarget: Integer;
begin
  Background := GetRGBColorResolvingParent;
  Ink     := Font.Color;
  Muted   := clGrayText;
  Hover   := clBtnFace;
  FocusColor := clHighlight;
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    Background := Palette.SurfaceColor;
    Ink   := Palette.TextColor;
    Muted := Palette.MutedTextColor;
    Hover := Palette.HoverColor;
    FocusColor := Palette.FocusColor;
  end;
  Canvas.Brush.Color := Background;
  Canvas.FillRect(ClientRect);

  Layout      := BuildLayout;
  FocusTarget := NoIndex;
  for I := 0 to High(Layout) do
    if CanActivate(Layout[I].Index) then
    begin
      if FocusTarget = NoIndex then
        FocusTarget := Layout[I].Index;
      if Layout[I].Index = FFocusIndex then
      begin
        FocusTarget := FFocusIndex;
        Break;
      end;
    end;
  Padding     := Scale96ToForm(8);
  ChevronSize := Scale96ToForm(3);
  for I := 0 to High(Layout) do
  begin
    Index  := Layout[I].Index;
    Bounds := Layout[I].Bounds;
    if I > 0 then
    begin
      DrawModernChevron(Canvas, Rect(Layout[I - 1].Bounds.Right, 0, Bounds.Left, ClientHeight),
        ChevronSize, Max(1, Scale96ToForm(2)), Max(1, Scale96ToForm(1)),
        Muted, mcdRight, GetCanvasScaleFactor);
    end;
    if (Index = FHotIndex) and CanActivate(Index) then
    begin
      Canvas.Brush.Color := Hover;
      Canvas.FillRect(Bounds);
    end;
    Canvas.Font.Assign(Font);
    Canvas.Font.Color := Ink;
    if (Palette <> nil) and CanActivate(Index) then
      Canvas.Font.Color := Palette.EffectiveAccentColor;
    if Index = OverflowIndex then
      LabelText := OverflowCaption
    else
    begin
      LabelText := FItems[Index].Caption;
      if Index = FItems.Count - 1 then
        Canvas.Font.Style := Font.Style + [fsBold];
      if not FItems[Index].Enabled then
        Canvas.Font.Color := Muted;
    end;
    if not Enabled then
      Canvas.Font.Color := Muted;
    if CanActivate(Index) and (Index = FHotIndex) then
      Canvas.Font.Style := Canvas.Font.Style + [fsUnderline];
    InflateRect(Bounds, -Padding, 0);
    if Bounds.Right > Bounds.Left then
    begin
      Style := Canvas.TextStyle;
      Style.Layout := tlCenter;
      Style.SingleLine := True;
      Style.Opaque := False;
      Style.Clipping := True;
      Style.ShowPrefix := False;
      Style.EndEllipsis := True;
      Canvas.TextRect(Bounds, Bounds.Left, 0, LabelText, Style);
    end;
    if Focused and (Index = FocusTarget) then
    begin
      Bounds := Layout[I].Bounds;
      InflateRect(Bounds, -1, -1);
      Canvas.Pen.Color   := FocusColor;
      Canvas.Brush.Style := bsClear;
      Canvas.Rectangle(Bounds);
      Canvas.Brush.Style := bsSolid;
    end;
  end;
  if Focused and (FocusTarget = NoIndex) then
  begin
    Canvas.Pen.Color   := FocusColor;
    Canvas.Brush.Style := bsClear;
    Canvas.Rectangle(ClientRect);
    Canvas.Brush.Style := bsSolid;
  end;
end;

procedure TModernBreadcrumb.OverflowClick(Sender: TObject);
begin
  if FMenuValid then
    Activate(TMenuItem(Sender).Tag);
end;

procedure TModernBreadcrumb.Activate(Index: Integer);
var
  Layout: TSegments;
  FirstHidden, I: Integer;
  Item: TMenuItem;
  Origin: TPoint;
begin
  if not CanActivate(Index) then
    Exit;
  if Index <> OverflowIndex then
  begin
    if Assigned(FOnNavigate) then
      FOnNavigate(Self, Index);
    Exit;
  end;

  Layout := BuildLayout;
  if Length(Layout) < 2 then
    Exit;
  I := High(Layout) - 1;
  if Layout[I].Index <> OverflowIndex then
    Exit;
  Origin      := ClientToScreen(Point(Layout[I].Bounds.Left, ClientHeight));
  FirstHidden := I;
  FMenuValid  := False;
  FMenu.Items.Clear;
  for I := FirstHidden to FItems.Count - 2 do
  begin
    Item     := TMenuItem.Create(FMenu);
    Item.Caption := StringReplace(FItems[I].Caption, '&', '&&', [rfReplaceAll]);
    if Item.Caption = '' then
      Item.Caption := IntToStr(I + 1)
    else if Item.Caption = '-' then
      Item.Caption := '−';
    Item.Enabled := FItems[I].Enabled;
    Item.Tag := I;
    Item.OnClick := @OverflowClick;
    FMenu.Items.Add(Item);
  end;
  FMenuValid := True;
  FMenu.PopupComponent := Self;
  FMenu.PopUp(Origin.X, Origin.Y);
end;

procedure TModernBreadcrumb.DoEnter;
var
  Segment: TSegment;
begin
  FFocusIndex := NoIndex;
  for Segment in BuildLayout do
    if CanActivate(Segment.Index) then
    begin
      FFocusIndex := Segment.Index;
      Break;
    end;
  Invalidate;
  inherited DoEnter;
end;

procedure TModernBreadcrumb.DoExit;
begin
  FPressedIndex := NoIndex;
  Invalidate;
  inherited DoExit;
end;

procedure TModernBreadcrumb.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button <> mbLeft then
    Exit;
  Index := SegmentAt(X, Y);
  if not CanActivate(Index) then
    Exit;
  if CanFocus then
    SetFocus;
  Index := SegmentAt(X, Y);
  if not CanActivate(Index) then
    Exit;
  FPressedIndex := Index;
  FFocusIndex   := Index;
  Invalidate;
end;

procedure TModernBreadcrumb.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Pressed: Integer;
begin
  inherited MouseUp(Button, Shift, X, Y);
  if Button <> mbLeft then
    Exit;
  Pressed := FPressedIndex;
  FPressedIndex := NoIndex;
  if Pressed = SegmentAt(X, Y) then
    Activate(Pressed);
end;

procedure TModernBreadcrumb.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  Index := SegmentAt(X, Y);
  if not CanActivate(Index) then
    Index := NoIndex;
  if Index <> FHotIndex then
  begin
    FHotIndex := Index;
    Invalidate;
  end;
  inherited MouseMove(Shift, X, Y);
end;

procedure TModernBreadcrumb.MouseLeave;
begin
  FHotIndex := NoIndex;
  Invalidate;
  inherited MouseLeave;
end;

procedure TModernBreadcrumb.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS or DLGC_WANTCHARS;
end;

procedure TModernBreadcrumb.KeyDown(var Key: Word; Shift: TShiftState);
var
  Layout: TSegments;
  I, First, Last, Current, Target: Integer;
begin
  inherited KeyDown(Key, Shift);
  if (Shift <> []) or not Enabled then
    Exit;
  if not (Key in [VK_LEFT, VK_RIGHT, VK_HOME, VK_END, VK_RETURN, VK_SPACE]) then
    Exit;

  Layout  := BuildLayout;
  First   := -1;
  Last    := -1;
  Current := -1;
  for I := 0 to High(Layout) do
    if CanActivate(Layout[I].Index) then
    begin
      if First < 0 then
        First := I;
      Last    := I;
      if Layout[I].Index = FFocusIndex then
        Current := I;
    end;
  if First < 0 then
    Exit;
  if Current < 0 then
    Current := First;
  Target    := Current;
  case Key of
    VK_HOME:
      Target := First;
    VK_END:
      Target := Last;
    VK_LEFT:
      for I := Current - 1 downto First do
        if CanActivate(Layout[I].Index) then
        begin
          Target := I;
          Break;
        end;
    VK_RIGHT:
      for I := Current + 1 to Last do
        if CanActivate(Layout[I].Index) then
        begin
          Target := I;
          Break;
        end;
    VK_RETURN, VK_SPACE:
    begin
      Key := 0;
      Activate(Layout[Current].Index);
      Exit;
    end;
  end;
  FFocusIndex := Layout[Target].Index;
  Key := 0;
  Invalidate;
end;

initialization
  RegisterClass(TModernBreadcrumb);

end.
