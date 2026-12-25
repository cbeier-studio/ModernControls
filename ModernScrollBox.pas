unit ModernScrollBox;

{$mode objfpc}{$H+}
{$IFDEF LCLCocoa}{$modeswitch objectivec1}{$ENDIF}

interface

uses
  Classes, Types, Controls, Forms, Graphics, LCLType, LMessages,
  ModernScrollBar, ModernThemeManager;

type
  TModernScrollBox = class;

  TModernScrollBoxBorder = class(TPen)
  published
    property Color default clDefault;
  end;

  TModernScrollBoxViewport = class(TCustomControl)
  private
    FScrollBox: TModernScrollBox;
  protected
    procedure AlignControls(AControl: TControl; var ARect: TRect); override;
    function GetLogicalClientRect: TRect; override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    function DoMouseWheelHorz(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
  public
    constructor Create(AOwner: TModernScrollBox); reintroduce;
  end;

  TModernScrollBoxScrollBar = class(TControlScrollBar)
  private
    FOwner: TModernScrollBox;
    FModernPage, FModernRange: Integer;
    procedure SetMetrics(ARange, APage, APosition: Integer);
  protected
    procedure ControlUpdateScrollBars; override;
    function GetAutoScroll: Boolean; override;
    function GetHorzScrollBar: TControlScrollBar; override;
    function GetPage: TScrollBarInc; override;
    function GetPosition: Integer; override;
    function GetRange: Integer; override;
    function GetSize: Integer; override;
    function GetVertScrollBar: TControlScrollBar; override;
    function HandleAllocated: Boolean; override;
    procedure InternalSetRange(const AValue: Integer); override;
    function IsRangeStored: Boolean; override;
    function ScrollBarShouldBeVisible: Boolean; override;
    procedure SetPage(const AValue: TScrollBarInc); override;
    procedure SetRange(const AValue: Integer); override;
  public
    constructor Create(AOwner: TModernScrollBox; AKind: TScrollBarKind);
    function IsScrollBarVisible: Boolean; override;
  end;

  TModernScrollBox = class(TCustomControl)
  private
    FAutoScroll: Boolean;
    FBorder: TPen;
    FCornerRadius: Integer;
    FIsUpdatingScrollBars: Boolean;
    FLastBackground: TColor;
    FThemedBackground: Boolean;
    FThemeBinding: TModernControlTheme;
    FShowBorder, FRoundedCorners: Boolean;
    FHorzScrollBar, FVertScrollBar: TModernScrollBoxScrollBar;
    FHorizontalScrollBar, FVerticalScrollBar: TModernScrollBar;
    FViewport: TModernScrollBoxViewport;
    function ChildHost: TWinControl;
    function GetContentChildSizing: TControlChildSizing;
    function GetHorzScrollBar: TControlScrollBar;
    function GetThemeManager: TModernThemeManager;
    function GetVertScrollBar: TControlScrollBar;
    function NativeScrollBarVisible(Horizontal: Boolean): Boolean;
    procedure HideNativeScrollBars;
    procedure InvalidateScrollContent;
    procedure LayoutScrollBars;
    function ContentInset: Integer;
    procedure ScrollBarChanged(Sender: TObject);
    function ScrollableBackgroundRect: TRect;
    procedure SetAutoScroll(Value: Boolean);
    function GetBorderColor: TColor;
    function BorderWidth: Integer;
    procedure SetBorder(Value: TPen);
    procedure BorderChanged(Sender: TObject);
    procedure SetBorderColor(Value: TColor);
    procedure ReadLegacyBorderStyle(Reader: TReader);
    procedure SetCornerRadius(Value: Integer);
    procedure SetContentChildSizing(Value: TControlChildSizing);
    procedure SetHorzScrollBar(Value: TControlScrollBar);
    procedure SetRoundedCorners(Value: Boolean);
    procedure SetShowBorder(Value: Boolean);
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure SetVertScrollBar(Value: TControlScrollBar);
    procedure UpdateModernScrollBars;
  protected
    procedure DefineProperties(Filer: TFiler); override;
    procedure AlignControls(AControl: TControl; var ARect: TRect); override;
    procedure CMBiDiModeChanged(var Message: TLMessage); message CM_BIDIMODECHANGED;
    {$IFDEF LCLCocoa}
    procedure CreateWnd; override;
{$ENDIF}
    procedure DoOnResize; override;
    procedure EnabledChanged; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure SetNativeScrollPosition(Horizontal: Boolean; Position: Integer);
    class function GetControlClassDefaultSize: TSize; override;
    function GetLogicalClientRect: TRect; override;
    procedure Loaded; override;
    procedure Paint; override;
    procedure SetAutoSize(Value: Boolean); override;
    procedure SetColor(Value: TColor); override;
    procedure SetParent(NewParent: TWinControl); override;
    procedure VisibleChanged; override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    function DoMouseWheelHorz(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure WMHScroll(var Message: TLMHScroll); message LM_HScroll;
    procedure WMVScroll(var Message: TLMVScroll); message LM_VScroll;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure EraseBackground(DC: HDC); override;
    procedure Invalidate; override;
    procedure InsertControl(AControl: TControl; Index: Integer); override;
    function EffectiveBackgroundColor: TColor; virtual;
    procedure ScrollBy(DeltaX, DeltaY: Integer); override;
    procedure ScrollInView(AControl: TControl);
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;
    procedure UpdateScrollBars;
    property Content: TModernScrollBoxViewport read FViewport;
  published
    property Align;
    property Anchors;
    property AutoScroll: Boolean read FAutoScroll write SetAutoScroll default True;
    property AutoSize;
    property BiDiMode;
    property BorderSpacing;
    property Border: TPen read FBorder write SetBorder;
    property ChildSizing: TControlChildSizing read GetContentChildSizing write SetContentChildSizing;
    property ClientHeight;
    property ClientWidth;
    property Color nodefault;
    property Constraints;
    property DockSite;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property Font;
    property HorzScrollBar: TControlScrollBar read GetHorzScrollBar write SetHorzScrollBar;
    property ParentBackground default True;
    property ParentBiDiMode;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property VertScrollBar: TControlScrollBar read GetVertScrollBar write SetVertScrollBar;
    property Visible;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property BorderColor: TColor read GetBorderColor write SetBorderColor stored False;
    property ShowBorder: Boolean read FShowBorder write SetShowBorder default True;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 12;
    property OnChangeBounds;
    property OnClick;
    property OnConstrainedResize;
    property OnContextPopup;
    property OnDblClick;
    property OnDockDrop;
    property OnDockOver;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnGetSiteInfo;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnMouseWheelHorz;
    property OnMouseWheelLeft;
    property OnMouseWheelRight;
    property OnPaint;
    property OnResize;
    property OnStartDock;
    property OnStartDrag;
    property OnUnDock;
  end;

{$IFDEF LCLCocoa}
function ModernMouseWheelAlreadyHandled: Boolean;
{$ENDIF}
function RouteModernChildMouseWheel(Control: TControl; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; Handled: Boolean): Boolean;

implementation

uses
  SysUtils, Math, LCLIntf, ModernButton
  {$IFDEF LCLCocoa}, CocoaAll{$ENDIF};

{$IFDEF LCLCocoa}
var
  HandledWheelEvent: Pointer;
  HandledWheelTime: NSTimeInterval;

function CurrentWheelEvent: NSEvent;
begin
  Result := NSApplication.sharedApplication.currentEvent;
  if (Result <> nil) and (Result.type_ <> NSScrollWheel) then
    Result := nil;
end;

function ModernMouseWheelAlreadyHandled: Boolean;
var
  Event: NSEvent;
begin
  Event := CurrentWheelEvent;
  Result := (Event <> nil) and (Pointer(Event) = HandledWheelEvent) and
    (Event.timestamp = HandledWheelTime);
end;

{$ENDIF}

function RouteModernChildMouseWheel(Control: TControl; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; Handled: Boolean): Boolean;
var
  Host: TWinControl;
  {$IFDEF LCLCocoa}
  Event: NSEvent;
  {$ENDIF}
begin
  Result := Handled;
  if WheelDelta = 0 then
    Exit;
  Host := Control.Parent;
  while (Host <> nil) and not Result do
  begin
    if Host is TModernScrollBox then
      Result := TModernScrollBox(Host).DoMouseWheel(Shift, WheelDelta,
        Control.ClientToParent(MousePos, Host));
    Host := Host.Parent;
  end;
  {$IFDEF LCLCocoa}
  // Cocoa can forward a handled event through the enclosing native scroll views.
  if Result then
  begin
    Event := CurrentWheelEvent;
    if Event <> nil then
    begin
      HandledWheelEvent := Pointer(Event);
      HandledWheelTime := Event.timestamp;
    end;
  end;
  {$ENDIF}
end;

constructor TModernScrollBoxViewport.Create(AOwner: TModernScrollBox);
begin
  FScrollBox := AOwner;
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csAcceptsControls, csParentBackground];
  BorderStyle := bsNone;
  ParentBackground := True;
  TabStop := False;
end;

procedure TModernScrollBoxViewport.AlignControls(AControl: TControl; var ARect: TRect);
begin
  inherited AlignControls(AControl, ARect);
  if FScrollBox <> nil then
    FScrollBox.UpdateScrollBars;
end;

function TModernScrollBoxViewport.GetLogicalClientRect: TRect;
begin
  Result := ClientRect;
  if (FScrollBox = nil) or (FScrollBox.FHorzScrollBar = nil) or (FScrollBox.FVertScrollBar = nil) then
    Exit;
  if FScrollBox.FHorzScrollBar.Visible then
    Result.Right := Max(Result.Right, FScrollBox.FHorzScrollBar.Range);
  if FScrollBox.FVertScrollBar.Visible then
    Result.Bottom := Max(Result.Bottom, FScrollBox.FVertScrollBar.Range);
  Types.OffsetRect(Result, -FScrollBox.FHorzScrollBar.Position, -FScrollBox.FVertScrollBar.Position);
end;

function TModernScrollBoxViewport.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
begin
  Result := FScrollBox.DoMouseWheel(Shift, WheelDelta, MousePos);
end;

function TModernScrollBoxViewport.DoMouseWheelHorz(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
begin
  Result := FScrollBox.DoMouseWheelHorz(Shift, WheelDelta, MousePos);
end;

constructor TModernScrollBoxScrollBar.Create(AOwner: TModernScrollBox; AKind: TScrollBarKind);
begin
  FOwner := AOwner;
  inherited Create(AOwner, AKind);
  FModernPage := 80;
end;

procedure TModernScrollBoxScrollBar.ControlUpdateScrollBars;
begin
  if FOwner <> nil then
    FOwner.UpdateScrollBars;
end;

function TModernScrollBoxScrollBar.GetAutoScroll: Boolean;
begin
  Result := False;
end;

function TModernScrollBoxScrollBar.GetHorzScrollBar: TControlScrollBar;
begin
  Result := FOwner.FHorzScrollBar;
end;

function TModernScrollBoxScrollBar.GetVertScrollBar: TControlScrollBar;
begin
  Result := FOwner.FVertScrollBar;
end;

function TModernScrollBoxScrollBar.HandleAllocated: Boolean;
begin
  Result := False;
end;

function TModernScrollBoxScrollBar.GetPage: TScrollBarInc;
begin
  Result := EnsureRange(FModernPage, Low(TScrollBarInc), High(TScrollBarInc));
end;

function TModernScrollBoxScrollBar.GetPosition: Integer;
begin
  Result := FPosition;
end;

function TModernScrollBoxScrollBar.GetRange: Integer;
begin
  Result := FModernRange;
end;

function TModernScrollBoxScrollBar.GetSize: Integer;
begin
  if Kind = sbHorizontal then
    Result := FOwner.FHorizontalScrollBar.Height
  else
    Result := FOwner.FVerticalScrollBar.Width;
end;

function TModernScrollBoxScrollBar.ScrollBarShouldBeVisible: Boolean;
begin
  Result := FOwner.NativeScrollBarVisible(Kind = sbHorizontal);
end;

function TModernScrollBoxScrollBar.IsScrollBarVisible: Boolean;
begin
  Result := False;
end;

procedure TModernScrollBoxScrollBar.SetMetrics(ARange, APage, APosition: Integer);
var
  Maximum: Integer;
begin
  InternalSetRange(Max(0, ARange));
  SetPage(EnsureRange(Max(1, APage), Low(TScrollBarInc), High(TScrollBarInc)));
  Maximum   := Max(0, FModernRange - FModernPage);
  APosition := EnsureRange(APosition, 0, Maximum);
  if APosition <> FPosition then
    SetPosition(APosition)
  else
    FPosition := APosition;
end;

procedure TModernScrollBoxScrollBar.InternalSetRange(const AValue: Integer);
begin
  FModernRange := Max(0, AValue);
  inherited InternalSetRange(FModernRange);
end;

function TModernScrollBoxScrollBar.IsRangeStored: Boolean;
begin
  Result := not FOwner.FAutoScroll;
end;

procedure TModernScrollBoxScrollBar.SetPage(const AValue: TScrollBarInc);
begin
  if FModernPage = AValue then
    Exit;
  FModernPage := AValue;
  ControlUpdateScrollBars;
end;

procedure TModernScrollBoxScrollBar.SetRange(const AValue: Integer);
begin
  if not (csLoading in FOwner.ComponentState) then
    FOwner.AutoScroll := False;
  inherited SetRange(AValue);
end;

constructor TModernScrollBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FAutoScroll    := True;
  FBorder := TModernScrollBoxBorder.Create;
  FBorder.Color := clDefault;
  FBorder.OnChange := @BorderChanged;
  FCornerRadius  := 12;
  FShowBorder    := True;
  FRoundedCorners := True;
  ControlStyle   := ControlStyle + [csAcceptsControls, csCaptureMouse, csClickEvents,
    csDoubleClicks, csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop, csParentBackground] - [csOpaque];
  FHorzScrollBar := TModernScrollBoxScrollBar.Create(Self, sbHorizontal);
  FVertScrollBar := TModernScrollBoxScrollBar.Create(Self, sbVertical);
  FViewport      := TModernScrollBoxViewport.Create(Self);
  FViewport.Name := 'Content';
  FViewport.SetSubComponent(True);
  // Keep the named component for legacy form references, even in the designer.
  if ChildHost = FViewport then
    FViewport.Parent := Self;
  FHorizontalScrollBar := TModernScrollBar.Create(Self);
  FHorizontalScrollBar.SetSubComponent(True);
  FHorizontalScrollBar.Kind := sbHorizontal;
  FHorizontalScrollBar.ParentBiDiMode := False;
  FHorizontalScrollBar.TabStop := False;
  FHorizontalScrollBar.Visible := False;
  FHorizontalScrollBar.OnChange := @ScrollBarChanged;
  FVerticalScrollBar := TModernScrollBar.Create(Self);
  FVerticalScrollBar.SetSubComponent(True);
  FVerticalScrollBar.Kind := sbVertical;
  FVerticalScrollBar.ParentBiDiMode := False;
  FVerticalScrollBar.TabStop := False;
  FVerticalScrollBar.Visible := False;
  FVerticalScrollBar.OnChange := @ScrollBarChanged;
  ParentBackground := True;
  BorderStyle := bsNone;
  with GetControlClassDefaultSize do
    SetInitialBounds(0, 0, CX, CY);
end;

destructor TModernScrollBox.Destroy;
begin
  FreeAndNil(FVerticalScrollBar);
  FreeAndNil(FHorizontalScrollBar);
  FreeAndNil(FViewport);
  FreeAndNil(FVertScrollBar);
  FreeAndNil(FHorzScrollBar);
  FreeAndNil(FBorder);
  inherited Destroy;
end;

class function TModernScrollBox.GetControlClassDefaultSize: TSize;
begin
  Result := Size(150, 150);
end;

function TModernScrollBox.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

function TModernScrollBox.ChildHost: TWinControl;
begin
  if (csDesigning in ComponentState) or (FViewport = nil) then
    Result := Self
  else
    Result := FViewport;
end;

function TModernScrollBox.GetContentChildSizing: TControlChildSizing;
begin
  if ChildHost = Self then
    Result := inherited ChildSizing
  else
    Result := FViewport.ChildSizing;
end;

procedure TModernScrollBox.SetContentChildSizing(Value: TControlChildSizing);
begin
  GetContentChildSizing.Assign(Value);
end;

function TModernScrollBox.GetHorzScrollBar: TControlScrollBar;
begin
  Result := FHorzScrollBar;
end;

function TModernScrollBox.GetVertScrollBar: TControlScrollBar;
begin
  Result := FVertScrollBar;
end;

procedure TModernScrollBox.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
  if FHorizontalScrollBar <> nil then
    FHorizontalScrollBar.ThemeManager := Value;
  if FVerticalScrollBar <> nil then
    FVerticalScrollBar.ThemeManager := Value;
end;

procedure TModernScrollBox.SetHorzScrollBar(Value: TControlScrollBar);
begin
  if Value <> nil then
    FHorzScrollBar.Assign(Value);
end;

procedure TModernScrollBox.SetVertScrollBar(Value: TControlScrollBar);
begin
  if Value <> nil then
    FVertScrollBar.Assign(Value);
end;

procedure TModernScrollBox.SetAutoScroll(Value: Boolean);
begin
  if FAutoScroll = Value then
    Exit;
  FAutoScroll := Value;
  if not Value then
  begin
    FHorzScrollBar.SetMetrics(0, 80, 0);
    FVertScrollBar.SetMetrics(0, 80, 0);
  end;
  UpdateScrollBars;
end;

procedure TModernScrollBox.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  Filer.DefineProperty('BorderStyle', @ReadLegacyBorderStyle, nil, False);
end;

procedure TModernScrollBox.ReadLegacyBorderStyle(Reader: TReader);
begin
  Reader.ReadIdent;
end;

procedure TModernScrollBox.SetBorder(Value: TPen);
begin
  FBorder.Assign(Value);
end;

procedure TModernScrollBox.BorderChanged(Sender: TObject);
begin
  UpdateScrollBars;
  Invalidate;
end;

function TModernScrollBox.GetBorderColor: TColor;
begin
  Result := FBorder.Color;
end;

procedure TModernScrollBox.SetBorderColor(Value: TColor);
begin
  FBorder.Color := Value;
end;

function TModernScrollBox.BorderWidth: Integer;
begin
  Result := 0;
  if FShowBorder and (FBorder <> nil) and
    (FBorder.Style <> psClear) and (FBorder.Color <> clNone) then
    Result := Min(Min(ClientWidth, ClientHeight) div 2,
      Max(1, Scale96ToFont(Min(FBorder.Width, High(SmallInt)))));
end;

procedure TModernScrollBox.SetShowBorder(Value: Boolean);
begin
  if FShowBorder = Value then
    Exit;
  FShowBorder := Value;
  UpdateScrollBars;
  Invalidate;
end;

procedure TModernScrollBox.SetRoundedCorners(Value: Boolean);
begin
  if FRoundedCorners = Value then
    Exit;
  FRoundedCorners := Value;
  UpdateScrollBars;
  Invalidate;
end;

procedure TModernScrollBox.SetCornerRadius(Value: Integer);
begin
  Value := Max(0, Value);
  if FCornerRadius = Value then
    Exit;
  FCornerRadius := Value;
  UpdateScrollBars;
  Invalidate;
end;

procedure TModernScrollBox.SetAutoSize(Value: Boolean);
begin
  if AutoSize = Value then
    Exit;
  if Value then
    ControlStyle := ControlStyle - [csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop]
  else
    ControlStyle := ControlStyle + [csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop];
  inherited SetAutoSize(Value);
end;

procedure TModernScrollBox.HideNativeScrollBars;
begin
  if not HandleAllocated then
    Exit;
  LCLIntf.ShowScrollBar(Handle, SB_HORZ, False);
  LCLIntf.ShowScrollBar(Handle, SB_VERT, False);
end;

function TModernScrollBox.NativeScrollBarVisible(Horizontal: Boolean): Boolean;
begin
  if Horizontal then
    Result := (FHorizontalScrollBar <> nil) and FHorizontalScrollBar.Visible
  else
    Result := (FVerticalScrollBar <> nil) and FVerticalScrollBar.Visible;
end;

procedure TModernScrollBox.InvalidateScrollContent;
var
  I: Integer;
  Host: TWinControl;

  procedure InvalidateControl(AControl: TControl);
  var
    J: Integer;
  begin
    AControl.Invalidate;
    if AControl is TWinControl then
      for J := 0 to TWinControl(AControl).ControlCount - 1 do
        InvalidateControl(TWinControl(AControl).Controls[J]);
  end;

begin
  Host := ChildHost;
  for I := 0 to Host.ControlCount - 1 do
    InvalidateControl(Host.Controls[I]);
end;

function TModernScrollBox.ContentInset: Integer;
var
  Area: TRect;
  Radius: Integer;
begin
  Area := inherited GetClientRect;
  Radius := 0;
  if FRoundedCorners then
    Radius := Min(Scale96ToFont(FCornerRadius), Min(Area.Right - Area.Left, Area.Bottom - Area.Top) div 2);
  // Keep the rectangular viewport inside the circular corner arcs.
  Result   := Ceil(Radius * (1 - 1 / Sqrt(2)));
  Inc(Result, BorderWidth);
  Result := Min(Result, Max(0, Min(Area.Right - Area.Left, Area.Bottom - Area.Top) div 2));
end;

procedure TModernScrollBox.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  if ChildHost = Self then
    inherited GetChildren(Proc, Root)
  else
    for I := 0 to FViewport.ControlCount - 1 do
      if FViewport.Controls[I].Owner = Root then
        Proc(FViewport.Controls[I]);
end;

procedure TModernScrollBox.InsertControl(AControl: TControl; Index: Integer);
begin
  if (AControl = FViewport) or (ChildHost = Self) then
    inherited InsertControl(AControl, Index)
  else
    FViewport.InsertControl(AControl, Min(Index, FViewport.ControlCount));
end;

procedure TModernScrollBox.LayoutScrollBars;
var
  Area: TRect;
  OriginPoint: TPoint;
  VWidth, HHeight, BorderInset, CornerInset: Integer;
  VTopInset, VBottomInset, HLeftInset, HRightInset: Integer;
begin
  if (FHorizontalScrollBar = nil) or (FVerticalScrollBar = nil) or (Parent = nil) then
    Exit;
  Area := inherited GetClientRect;
  OriginPoint := Parent.ScreenToClient(ClientOrigin);
  VWidth      := FVerticalScrollBar.Width;
  HHeight     := FHorizontalScrollBar.Height;
  BorderInset := BorderWidth;
  CornerInset := 0;
  if FRoundedCorners then
    CornerInset := Min(Scale96ToFont(FCornerRadius), Min(Area.Right - Area.Left, Area.Bottom - Area.Top) div 2);
  VTopInset     := BorderInset + CornerInset;
  VBottomInset  := BorderInset;
  if not FHorizontalScrollBar.Visible then
    Inc(VBottomInset, CornerInset);
  HLeftInset  := BorderInset + CornerInset;
  HRightInset := BorderInset;
  if not FVerticalScrollBar.Visible then
    Inc(HRightInset, CornerInset);
  FVerticalScrollBar.SetBounds(
    OriginPoint.X + Area.Right - VWidth - BorderInset,
    OriginPoint.Y + VTopInset, VWidth,
    Max(0, Area.Bottom - Area.Top - VTopInset - VBottomInset - Ord(FHorizontalScrollBar.Visible) * HHeight));
  FHorizontalScrollBar.SetBounds(
    OriginPoint.X + HLeftInset,
    OriginPoint.Y + Area.Bottom - HHeight - BorderInset,
    Max(0, Area.Right - Area.Left - HLeftInset - HRightInset - Ord(FVerticalScrollBar.Visible) * VWidth), HHeight);
end;

procedure TModernScrollBox.UpdateModernScrollBars;
var
  BaseArea: TRect;
  ContentWidth, ContentHeight, ViewWidth, ViewHeight: Integer;
  FixedWidth, AnchoredWidth, PreferredWidth, PreferredHeight: Integer;
  HorizontalVisible, VerticalVisible: Boolean;
  Child: TControl;
  Host: TWinControl;
  BarThickness: Integer;
  Pass, I, Extent, Inset, OldRange, RightSpacing: Integer;
begin
  if FIsUpdatingScrollBars or (FHorzScrollBar = nil) or (FVertScrollBar = nil) or
    (FHorizontalScrollBar = nil) or (FVerticalScrollBar = nil) or (FViewport = nil) or
    (ComponentState * [csLoading, csDestroying] <> []) then
    Exit;
  Host := ChildHost;
  FIsUpdatingScrollBars := True;
  try
    if Host = Self then
      FViewport.Parent := nil
    else
      FViewport.Parent := Self;
    ContentWidth    := 0;
    ContentHeight   := 0;
    FixedWidth      := 0;
    AnchoredWidth   := 0;
    PreferredWidth  := 0;
    PreferredHeight := 0;
    if FAutoScroll then
    begin
      for I := 0 to Host.ControlCount - 1 do
        if Host.Controls[I].Visible then
        begin
          Child := Host.Controls[I];
          RightSpacing := Max(ChildSizing.LeftRightSpacing,
            Child.BorderSpacing.GetSideSpace(akRight));
          Extent := Child.Left + FHorzScrollBar.Position + Child.Width + RightSpacing;
          if (Child.Align in [alTop, alBottom, alClient]) or ((akLeft in Child.Anchors) and
            (akRight in Child.Anchors) and (Child.AnchorSideRight.Control = Host) and
            (Child.AnchorSideRight.Side = asrBottom)) then
            AnchoredWidth := Max(AnchoredWidth, Extent)
          else
            FixedWidth    := Max(FixedWidth, Extent);
          Extent := Child.Top + FVertScrollBar.Position + Child.Height +
            Max(ChildSizing.TopBottomSpacing, Child.BorderSpacing.GetSideSpace(akBottom));
          ContentHeight := Max(ContentHeight, Extent);
        end;
      if AnchoredWidth > 0 then
      begin
        Host.InvalidatePreferredSize;
        Host.GetPreferredSize(PreferredWidth, PreferredHeight, True, False);
      end;
    end
    else
    begin
      ContentWidth  := FHorzScrollBar.Range;
      ContentHeight := FVertScrollBar.Range;
    end;
    BarThickness := 0;
    if FVerticalScrollBar.Visible then
      BarThickness := FVerticalScrollBar.Width;
    BaseArea := inherited GetClientRect;
    Inset := ContentInset;
    InflateRect(BaseArea, -Inset, -Inset);
    ViewWidth  := Max(0, BaseArea.Right - BaseArea.Left - BarThickness);
    ViewHeight := Max(0, BaseArea.Bottom - BaseArea.Top - Ord(FHorizontalScrollBar.Visible) *
      FHorizontalScrollBar.Height);
    // Stretchable children must not make their previous layout width permanent.
    if FAutoScroll then
      ContentWidth    := Max(FixedWidth, Min(AnchoredWidth, Max(PreferredWidth, ViewWidth)));
    HorizontalVisible := FHorzScrollBar.Visible and Visible and (ContentWidth > ViewWidth);
    VerticalVisible   := FVertScrollBar.Visible and Visible and (ContentHeight > ViewHeight);
    for Pass := 0 to 1 do
    begin
      ViewWidth  := Max(0, BaseArea.Right - BaseArea.Left - Ord(VerticalVisible) * FVerticalScrollBar.Width);
      ViewHeight := Max(0, BaseArea.Bottom - BaseArea.Top - Ord(HorizontalVisible) *
        FHorizontalScrollBar.Height);
      if FAutoScroll then
        ContentWidth    := Max(FixedWidth, Min(AnchoredWidth, Max(PreferredWidth, ViewWidth)));
      HorizontalVisible := FHorzScrollBar.Visible and Visible and (ContentWidth > ViewWidth);
      VerticalVisible   := FVertScrollBar.Visible and Visible and (ContentHeight > ViewHeight);
    end;
    FHorizontalScrollBar.Visible := HorizontalVisible;
    FVerticalScrollBar.Visible := VerticalVisible;
    ViewWidth  := Max(0, BaseArea.Right - BaseArea.Left - Ord(VerticalVisible) * FVerticalScrollBar.Width);
    ViewHeight := Max(0, BaseArea.Bottom - BaseArea.Top - Ord(HorizontalVisible) * FHorizontalScrollBar.Height);
    if Host = FViewport then
      FViewport.SetBounds(Inset, Inset, ViewWidth, ViewHeight);
    OldRange := FHorzScrollBar.Range;
    FHorzScrollBar.SetMetrics(ContentWidth, Max(1, ViewWidth),
      FHorzScrollBar.Position);
    FVertScrollBar.SetMetrics(ContentHeight, Max(1, ViewHeight),
      FVertScrollBar.Position);
    // A changed logical range can affect anchors even when the viewport did not resize.
    if (AnchoredWidth > 0) and (OldRange <> FHorzScrollBar.Range) then
      Host.Realign;
    FHorizontalScrollBar.SetParams(FHorzScrollBar.Position, 0,
      Max(0, FHorzScrollBar.Range - 1),
      FHorzScrollBar.Page);
    FVerticalScrollBar.SetParams(FVertScrollBar.Position, 0,
      Max(0, FVertScrollBar.Range - 1),
      FVertScrollBar.Page);
    FHorizontalScrollBar.SmallChange := FHorzScrollBar.Increment;
    FVerticalScrollBar.SmallChange := FVertScrollBar.Increment;
    FHorizontalScrollBar.LargeChange :=
      EnsureRange(ViewWidth, 1, High(TScrollBarInc));
    FVerticalScrollBar.LargeChange :=
      EnsureRange(ViewHeight, 1, High(TScrollBarInc));
    FHorizontalScrollBar.Enabled  := Enabled;
    FVerticalScrollBar.Enabled    := Enabled;
    FHorizontalScrollBar.BiDiMode := BiDiMode;
    FVerticalScrollBar.BiDiMode   := BiDiMode;
    LayoutScrollBars;
  finally
    FIsUpdatingScrollBars := False;
  end;
  HideNativeScrollBars;
end;

procedure TModernScrollBox.UpdateScrollBars;
begin
  UpdateModernScrollBars;
end;

procedure TModernScrollBox.ScrollBarChanged(Sender: TObject);
begin
  if FIsUpdatingScrollBars then
    Exit;
  if Sender = FHorizontalScrollBar then
    SetNativeScrollPosition(True, FHorizontalScrollBar.Position)
  else
  if Sender = FVerticalScrollBar then
    SetNativeScrollPosition(False, FVerticalScrollBar.Position);
  LayoutScrollBars;
  HideNativeScrollBars;
  Invalidate;
end;

function TModernScrollBox.ScrollableBackgroundRect: TRect;
begin
  Result := ClientRect;
  Result.Right := Max(Result.Right, FHorzScrollBar.Range);
  Result.Bottom := Max(Result.Bottom, FVertScrollBar.Range);
end;

procedure TModernScrollBox.SetNativeScrollPosition(Horizontal: Boolean; Position: Integer);
var
  Bar: TModernScrollBoxScrollBar;
  WasUpdating: Boolean;
begin
  WasUpdating := FIsUpdatingScrollBars;
  FIsUpdatingScrollBars := True;
  try
    if Horizontal then
      Bar := FHorzScrollBar
    else
      Bar := FVertScrollBar;
    Bar.Position := Position;
    if Horizontal then
      FHorizontalScrollBar.Position := Bar.Position
    else
      FVerticalScrollBar.Position   := Bar.Position;
  finally
    HideNativeScrollBars;
    FIsUpdatingScrollBars := WasUpdating;
  end;
end;

procedure TModernScrollBox.AlignControls(AControl: TControl; var ARect: TRect);
begin
  inherited AlignControls(AControl, ARect);
  UpdateScrollBars;
end;

procedure TModernScrollBox.DoOnResize;
begin
  inherited DoOnResize;
  UpdateScrollBars;
end;

procedure TModernScrollBox.EnabledChanged;
begin
  inherited EnabledChanged;
  if FHorizontalScrollBar <> nil then
    FHorizontalScrollBar.Enabled := Enabled;
  if FVerticalScrollBar <> nil then
    FVerticalScrollBar.Enabled := Enabled;
end;

procedure TModernScrollBox.CMBiDiModeChanged(var Message: TLMessage);
begin
  inherited CMBiDiModeChanged(Message);
  if FHorizontalScrollBar <> nil then
    FHorizontalScrollBar.BiDiMode := BiDiMode;
  if FVerticalScrollBar <> nil then
    FVerticalScrollBar.BiDiMode := BiDiMode;
  LayoutScrollBars;
end;

function TModernScrollBox.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  OldPosition, Steps, Delta: Integer;
begin
  {$IFDEF LCLCocoa}
  if ModernMouseWheelAlreadyHandled then
    Exit(True);
  {$ENDIF}
  OldPosition := FVertScrollBar.Position;
  if FVerticalScrollBar.Visible and Enabled and (WheelDelta <> 0) then
  begin
    Steps := Max(1, Abs(WheelDelta) div 120);
    Delta := Max(1, FVertScrollBar.Increment) * Steps * Sign(WheelDelta);
    SetNativeScrollPosition(False, OldPosition - Delta);
  end;
  Result := FVertScrollBar.Position <> OldPosition;
  if not Result then
    Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
end;

function TModernScrollBox.DoMouseWheelHorz(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  OldPosition, Steps, Delta: Integer;
begin
  OldPosition := FHorzScrollBar.Position;
  if FHorizontalScrollBar.Visible and Enabled and (WheelDelta <> 0) then
  begin
    Steps := Max(1, Abs(WheelDelta) div 120);
    Delta := Max(1, FHorzScrollBar.Increment) * Steps * Sign(WheelDelta);
    SetNativeScrollPosition(True, OldPosition - Delta);
  end;
  Result := FHorzScrollBar.Position <> OldPosition;
  if not Result then
    Result := inherited DoMouseWheelHorz(Shift, WheelDelta, MousePos);
end;

procedure TModernScrollBox.WMHScroll(var Message: TLMHScroll);
begin
  FHorzScrollBar.ScrollHandler(Message);
  UpdateScrollBars;
end;

procedure TModernScrollBox.WMVScroll(var Message: TLMVScroll);
begin
  FVertScrollBar.ScrollHandler(Message);
  UpdateScrollBars;
end;

procedure TModernScrollBox.SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
begin
  inherited SetBounds(ALeft, ATop, AWidth, AHeight);
  UpdateScrollBars;
end;

procedure TModernScrollBox.SetParent(NewParent: TWinControl);
begin
  inherited SetParent(NewParent);
  if FHorizontalScrollBar <> nil then
  begin
    FHorizontalScrollBar.Parent := NewParent;
    FVerticalScrollBar.Parent   := NewParent;
    if NewParent <> nil then
    begin
      FVerticalScrollBar.Width    := Scale96ToFont(17);
      FHorizontalScrollBar.Height := Scale96ToFont(17);
    end;
    UpdateScrollBars;
  end;
end;

function TModernScrollBox.GetLogicalClientRect: TRect;
begin
  Result := inherited GetLogicalClientRect;
  if (csDesigning in ComponentState) and (FHorzScrollBar <> nil) and
    (FVertScrollBar <> nil) then
  begin
    if FHorzScrollBar.Visible then
      Result.Right := Max(Result.Right, FHorzScrollBar.Range);
    if FVertScrollBar.Visible then
      Result.Bottom := Max(Result.Bottom, FVertScrollBar.Range);
    Types.OffsetRect(Result, -FHorzScrollBar.Position, -FVertScrollBar.Position);
  end;
end;

procedure TModernScrollBox.Loaded;
var
  Host, OldAnchorTarget: TWinControl;
  I: Integer;
  Kind: TAnchorKind;
begin
  inherited Loaded;
  Host := ChildHost;
  if Host = Self then
    OldAnchorTarget := FViewport
  else
    OldAnchorTarget := Self;
  Host.DisableAutoSizing;
  try
    for I := 0 to Host.ControlCount - 1 do
      for Kind := Low(TAnchorKind) to High(TAnchorKind) do
        if Host.Controls[I].AnchorSide[Kind].Control = OldAnchorTarget then
          Host.Controls[I].AnchorSide[Kind].Control := Host;
  finally
    Host.EnableAutoSizing;
  end;
  UpdateScrollBars;
end;

procedure TModernScrollBox.VisibleChanged;
begin
  inherited VisibleChanged;
  UpdateScrollBars;
end;

function TModernScrollBox.EffectiveBackgroundColor: TColor;
var
  Palette: TModernTheme;
begin
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
    Result := ColorToRGB(Palette.CanvasColor)
  else
    Result := GetRGBColorResolvingParent;
end;

procedure TModernScrollBox.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  if TModernControlTheme.PaletteOf(FThemeBinding) <> nil then
    Invalidate;
end;

procedure TModernScrollBox.Invalidate;
var
  Background: TColor;
  Themed, BackgroundChanged: Boolean;
begin
  if csDestroying in ComponentState then
    Exit;
  Themed     := TModernControlTheme.PaletteOf(FThemeBinding) <> nil;
  Background := EffectiveBackgroundColor;
  BackgroundChanged := (Themed <> FThemedBackground) or (Background <> FLastBackground);
  if Themed or FThemedBackground then
    Brush.Color     := Background;
  FThemedBackground := Themed;
  FLastBackground   := Background;
  if FViewport <> nil then
    FViewport.Color := Background;
  inherited Invalidate;
  if BackgroundChanged then
    InvalidateScrollContent;
end;

procedure TModernScrollBox.ScrollBy(DeltaX, DeltaY: Integer);
begin
  if ChildHost = FViewport then
    FViewport.ScrollBy(DeltaX, DeltaY)
  else
    inherited ScrollBy(DeltaX, DeltaY);
  UpdateScrollBars;
  if ((DeltaX <> 0) or (DeltaY <> 0)) and (TModernControlTheme.PaletteOf(FThemeBinding) <> nil) then
  begin
    Invalidate;
    InvalidateScrollContent;
  end;
end;

procedure TModernScrollBox.ScrollInView(AControl: TControl);
var
  ControlRect: TRect;
  OffsetPoint: TPoint;
  Host: TWinControl;
begin
  Host := ChildHost;
  if (AControl = nil) or not Host.IsParentOf(AControl) then
    Exit;
  ControlRect := Rect(0, 0, AControl.Width, AControl.Height);
  OffsetPoint := AControl.ClientToParent(Point(0, 0), Host);
  Types.OffsetRect(ControlRect, OffsetPoint.X, OffsetPoint.Y);
  if FHorizontalScrollBar.Visible then
    if ControlRect.Left < 0 then
      FHorzScrollBar.Position := FHorzScrollBar.Position + ControlRect.Left
    else
    if ControlRect.Right > Host.ClientWidth then
    begin
      if ControlRect.Right - ControlRect.Left > Host.ClientWidth then
        ControlRect.Right     := ControlRect.Left + Host.ClientWidth;
      FHorzScrollBar.Position := FHorzScrollBar.Position + ControlRect.Right - Host.ClientWidth;
    end;
  if FVerticalScrollBar.Visible then
    if ControlRect.Top < 0 then
      FVertScrollBar.Position := FVertScrollBar.Position + ControlRect.Top
    else
    if ControlRect.Bottom > Host.ClientHeight then
    begin
      if ControlRect.Bottom - ControlRect.Top > Host.ClientHeight then
        ControlRect.Bottom    := ControlRect.Top + Host.ClientHeight;
      FVertScrollBar.Position := FVertScrollBar.Position + ControlRect.Bottom - Host.ClientHeight;
    end;
end;

{$IFDEF LCLCocoa}
procedure TModernScrollBox.CreateWnd;
begin
  inherited CreateWnd;
  PrepareModernAlphaWindow(Self);
  UpdateScrollBars;
end;
{$ENDIF}

procedure TModernScrollBox.EraseBackground(DC: HDC);
var
  Background: HBRUSH;
begin
  if DC = 0 then
    Exit;
  {$IFDEF LCLCocoa}
  if FRoundedCorners then
  begin
    inherited EraseBackground(DC);
    Exit;
  end;
{$ENDIF}
  if TModernControlTheme.PaletteOf(FThemeBinding) <> nil then
  begin
    Background := LCLIntf.CreateSolidBrush(EffectiveBackgroundColor);
    try
      LCLIntf.FillRect(DC, ClientRect, Background);
    finally
      LCLIntf.DeleteObject(Background);
    end;
  end
  else
    inherited EraseBackground(DC);
end;

procedure TModernScrollBox.Paint;
var
  Body: TRect;
  Stroke: TColor;
  Theme: TModernTheme;
  Radius, MaximumRadius, StrokeWidth: Integer;
  CanvasScale: Double;
  Scrollable, VisibleBody: TRect;
begin
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  Stroke := FBorder.Color;
  Theme  := TModernControlTheme.PaletteOf(FThemeBinding);
  if BorderWidth = 0 then
    Stroke := clNone
  else
  if Stroke = clDefault then
    if Theme <> nil then
      Stroke := Theme.EffectiveDividerColor
    else
      Stroke := clBtnShadow;
  {$IFDEF LCLCocoa}
  if FRoundedCorners then ClearModernAlphaWindow(Self)
  else PaintModernSurface(Canvas, ClientRect, ModernParentSurfaceColor(Self));
{$ELSE}
  PaintModernSurface(Canvas, ClientRect, ModernParentSurfaceColor(Self));
  {$ENDIF}
  Body := inherited GetClientRect;
  Scrollable  := ScrollableBackgroundRect;
  VisibleBody := Body;
  if Scrollable.Right > VisibleBody.Right then
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := EffectiveBackgroundColor;
    Canvas.FillRect(Rect(VisibleBody.Right, 0, Scrollable.Right, Scrollable.Bottom));
  end;
  if Scrollable.Bottom > VisibleBody.Bottom then
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := EffectiveBackgroundColor;
    Canvas.FillRect(Rect(0, VisibleBody.Bottom, VisibleBody.Right, Scrollable.Bottom));
  end;
  CanvasScale := GetCanvasScaleFactor;
  MaximumRadius := Min(Body.Right - Body.Left, Body.Bottom - Body.Top) div 2;
  Radius := 0;
  if FRoundedCorners then
    Radius := Min(Scale96ToFont(Min(FCornerRadius, MaximumRadius * 2)), MaximumRadius);
  StrokeWidth := Min(BorderWidth, MaximumRadius);
  if FBorder.Style = psSolid then
    DrawModernRoundedRect(Canvas, Body, Radius, StrokeWidth,
      EffectiveBackgroundColor, Stroke, clNone, CanvasScale)
  else
  begin
    DrawModernRoundedRect(Canvas, Body, Radius, 0,
      EffectiveBackgroundColor, clNone, clNone, CanvasScale);
    if (Stroke <> clNone) and (StrokeWidth > 0) then
    begin
      Canvas.Pen.Assign(FBorder);
      Canvas.Pen.Color := Stroke;
      Canvas.Pen.Width := StrokeWidth;
      Canvas.Brush.Style := bsClear;
      InflateRect(Body, -(StrokeWidth div 2), -(StrokeWidth div 2));
      if Radius > 0 then
        Canvas.RoundRect(Body.Left, Body.Top, Body.Right, Body.Bottom, 2 * Radius, 2 * Radius)
      else
        Canvas.Rectangle(Body);
    end;
  end;
  inherited Paint;
end;

end.
