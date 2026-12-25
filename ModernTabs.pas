unit ModernTabs;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Controls, Graphics, ImgList, Menus, LCLType, LMessages, ModernBadge, ModernThemeManager, ModernPopupMenu;

type
  TModernTabStyle = (mtsBorder, mtsLift, mtsBox);
  TModernTabPosition = (mtpTop, mtpBottom, mtpLeft, mtpRight);
  TModernTabSizing = (mtsEqual, mtsContent);
  TModernTabsButtonPosition = (mtbpLeft, mtbpRight);

  TModernTabsOption = (mtoShowCloseButtons, mtoKeyboardTabSwitch, mtoDoChangeOnSetIndex, mtoDragReorder);
  TModernTabsOptions = set of TModernTabsOption;

const
  DefaultModernTabsOptions = [mtoShowCloseButtons, mtoKeyboardTabSwitch, mtoDoChangeOnSetIndex];

type
  TModernTabs = class;
  TModernTab = class;

  TModernTabBadge = class(TModernBadge)
  private
    FTab: TModernTab;
  protected
    procedure VisibleChanged; override;
    function GetOwner: TPersistent; override;
  public
    procedure Invalidate; override;
  published
    property Visible default False;
  end;

  TModernTab = class(TCollectionItem)
  private
    FCaption: string;
    FImageIndex: TImageIndex;
    FClosable: Boolean;
    FBadge: TModernTabBadge;
    function GetBadge: TModernTabBadge;
    procedure SetCaption(const Value: string);
    procedure SetImageIndex(Value: TImageIndex);
    procedure SetClosable(Value: Boolean);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property Badge: TModernTabBadge read GetBadge;
    property Closable: Boolean read FClosable write SetClosable default False;
  end;

  TModernTabCollection = class(TOwnedCollection)
  private
    function GetTab(Index: Integer): TModernTab;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    function Add: TModernTab;
    property Items[Index: Integer]: TModernTab read GetTab; default;
  end;

  TModernTabClickEvent = procedure(Sender: TObject; Index: Integer) of object;
  TModernTabChangingEvent = procedure(Sender: TObject; OldIndex, NewIndex: Integer;
    var AllowChange: Boolean) of object;
  TModernTabMoveEvent = procedure(Sender: TObject; OldIndex, NewIndex: Integer) of object;

  TModernTabClosingEvent = procedure(Sender: TObject; Index: Integer; var AllowClose: Boolean) of object;
  TModernTabClosedEvent = procedure(Sender: TObject; Index: Integer) of object;

  TModernTabs = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FTabs: TModernTabCollection;
    FImages: TCustomImageList;
    FImageLink: TChangeLink;
    FBodyPressedID: Integer;
    FClosePressedID: Integer;
    FHotClose: Boolean;
    FClosing: Boolean;
    FTabIndex, FHotIndex: Integer;
    FStyle: TModernTabStyle;
    FColors: array[0..8] of TColor;
    FMetrics: array[0..9] of Integer;
    FBorder: TPen;
    FTabPosition: TModernTabPosition;
    FTabSizing: TModernTabSizing;
    FButtonPosition: TModernTabsButtonPosition;
    FRoundedCorners, FTabDividers, FShowAddButton: Boolean;
    FAddHot, FAddPressed: Boolean;
    FLayoutValid, FExtentsValid: Boolean;
    FTabExtents: array of Integer;
    FTabRects: array of TRect;
    FAddRect, FOverflowRect: TRect;
    FLastFirstTab: Integer;
    FOnAddButtonClick: TNotifyEvent;
    FCloseActiveOnly: Boolean;
    FOptions: TModernTabsOptions;
    FMultiline, FFittingMultiline: Boolean;
    FMultilineCrossSize: Integer;
    FDragTabID: Integer;
    FDragStart: TPoint;
    FFirstTab, FLayoutTabCount: Integer;
    FOverflowMenu: TModernPopupMenu;
    FOverflowPressed, FOverflowHot: Boolean;
    FOnChange: TNotifyEvent;
    FChanging: Boolean;
    FOnChanging: TModernTabChangingEvent;
    FOnTabClick, FOnTabDblClick: TModernTabClickEvent;
    FOnTabMove: TModernTabMoveEvent;
    FOnTabClosing: TModernTabClosingEvent;
    FOnTabClosed: TModernTabClosedEvent;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure SetCloseActiveOnly(Value: Boolean);
    function GetMetric(Index: Integer): Integer;
    procedure SetMetric(Index, Value: Integer);
    function CanHitClose(Index, X, Y: Integer): Boolean;
    procedure SetTabs(Value: TModernTabCollection);
    procedure SetImages(Value: TCustomImageList);
    procedure ImagesChanged(Sender: TObject);
    procedure TabsChanged;
    procedure DoChange;
    function CloseRect(Index: Integer; const Bounds: TRect): TRect;
    procedure PaintTabContent(Index: Integer; const Bounds: TRect; Surface: TColor; const TextStyle: TTextStyle);
    procedure SetOptions(Value: TModernTabsOptions);
    procedure ChangeTabIndex(Value: Integer; NotifyChange: Boolean; AllowVeto: Boolean = True);
    procedure SetTabIndex(Value: Integer);
    procedure SetStyle(Value: TModernTabStyle);
    function GetAppearanceColor(Index: Integer): TColor;
    procedure SetAppearanceColor(Index: Integer; Value: TColor);
    procedure LayoutChanged(MeasureContent: Boolean = True);
    procedure EnsureLayout;
    procedure SetMultiline(Value: Boolean);
    procedure FitMultiline;
    function AdjacentLaneTab(Direction: Integer): Integer;
    procedure MeasureTabs;
    function Vertical: Boolean;
    function AxisRect(First, Last, CrossFirst, CrossLast: Integer): TRect;
    function TabEdge(const Bounds: TRect; Depth: Integer; ContentSide: Boolean): TRect;
    function ImageResolution: TScaledImageListResolution;
    function OutlineWidth: Integer;
    function TabRadius(const Area: TRect): Integer;
    procedure SetBorder(Value: TPen);
    procedure BorderChanged(Sender: TObject);
    procedure SetRoundedCorners(Value: Boolean);
    procedure SetTabDividers(Value: Boolean);
    procedure SetShowAddButton(Value: Boolean);
    procedure SetButtonPosition(Value: TModernTabsButtonPosition);
    procedure SetTabPosition(Value: TModernTabPosition);
    procedure SetTabSizing(Value: TModernTabSizing);
    procedure SetFirstTab(Value: Integer);
    procedure RevealSelection;
    function OverflowRect: TRect;
    procedure ShowOverflowMenu;
    procedure OverflowItemClick(Sender: TObject);
    function TabRect(Index: Integer): TRect;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    function TabAt(X, Y: Integer): Integer;
    class function GetControlClassDefaultSize: TSize; override;
    procedure Loaded; override;
    procedure ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    function BuildOverflowMenu: TPopupMenu;
    procedure Paint; override;
    procedure Resize; override;
    procedure FontChanged(Sender: TObject); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure CaptureChanged; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure EnabledChanged; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function CloseTab(Index: Integer): Boolean;
    procedure MoveTab(OldIndex, NewIndex: Integer);
    procedure FirstTab;
    procedure LastTab;
  published
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Multiline: Boolean read FMultiline write SetMultiline default False;
    property Options: TModernTabsOptions read FOptions write SetOptions default DefaultModernTabsOptions;
    property Tabs: TModernTabCollection read FTabs write SetTabs;
    property Images: TCustomImageList read FImages write SetImages;
    property TabIndex: Integer read FTabIndex write SetTabIndex default -1;
    property Style: TModernTabStyle read FStyle write SetStyle default mtsBorder;
    property AccentColor: TColor index 0 read GetAppearanceColor write SetAppearanceColor default clHighlight;
    property TrackColor: TColor index 1 read GetAppearanceColor write SetAppearanceColor default clBtnFace;
    property SelectedColor: TColor index 2 read GetAppearanceColor write SetAppearanceColor default clWindow;
    property LineColor: TColor index 3 read GetAppearanceColor write SetAppearanceColor default clBtnShadow;
    property SelectedTextColor: TColor index 4 read GetAppearanceColor write SetAppearanceColor default clDefault;
    property HoverTextColor: TColor index 5 read GetAppearanceColor write SetAppearanceColor default clDefault;
    property HoverColor: TColor index 6 read GetAppearanceColor write SetAppearanceColor default clNone;
    property CloseHoverColor: TColor index 7 read GetAppearanceColor write SetAppearanceColor default clDefault;
    property CloseHoverTextColor: TColor index 8 read GetAppearanceColor write SetAppearanceColor default
      clHighlightText;
    property Border: TPen read FBorder write SetBorder;
    property TabPosition: TModernTabPosition read FTabPosition write SetTabPosition default mtpTop;
    property TabSizing: TModernTabSizing read FTabSizing write SetTabSizing default mtsEqual;
    property ButtonPosition: TModernTabsButtonPosition read FButtonPosition
      write SetButtonPosition default mtbpRight;
    property ShowAddButton: Boolean read FShowAddButton write SetShowAddButton default False;
    property TabDividers: Boolean read FTabDividers write SetTabDividers default False;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property TabSpacing: Integer index 7 read GetMetric write SetMetric default 0;
    property ImagesWidth: Integer index 8 read GetMetric write SetMetric default 0;
    property TabWidth: Integer index 0 read GetMetric write SetMetric default 0;
    property MaxTabWidth: Integer index 9 read GetMetric write SetMetric default 0;
    property MinTabWidth: Integer index 6 read GetMetric write SetMetric default 88;
    property TabPadding: Integer index 1 read GetMetric write SetMetric default 8;
    property ContentGap: Integer index 2 read GetMetric write SetMetric default 4;
    property CornerRadius: Integer index 3 read GetMetric write SetMetric default 4;
    property IndicatorWidth: Integer index 4 read GetMetric write SetMetric default 2;
    property CloseButtonSize: Integer index 5 read GetMetric write SetMetric default 22;
    property CloseActiveOnly: Boolean read FCloseActiveOnly write SetCloseActiveOnly default False;
    property Align;
    property Anchors;
    property BorderSpacing;
    property Constraints;
    property Hint;
    property ShowHint;
    property ParentShowHint;
    property Color default clDefault;
    property Enabled;
    property Font;
    property ParentColor default True;
    property ParentFont;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property OnAddButtonClick: TNotifyEvent read FOnAddButtonClick write FOnAddButtonClick;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnChanging: TModernTabChangingEvent read FOnChanging write FOnChanging;
    property OnTabClick: TModernTabClickEvent read FOnTabClick write FOnTabClick;
    property OnTabDblClick: TModernTabClickEvent read FOnTabDblClick write FOnTabDblClick;
    property OnTabMove: TModernTabMoveEvent read FOnTabMove write FOnTabMove;
    property OnTabClosing: TModernTabClosingEvent read FOnTabClosing write FOnTabClosing;
    property OnTabClosed: TModernTabClosedEvent read FOnTabClosed write FOnTabClosed;
    property OnClick;
    property OnDblClick;
    property PopupMenu;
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
    property OnKeyDown;
    property OnKeyUp;
    property OnKeyPress;
    property OnUTF8KeyPress;
  end;

implementation

uses
  SysUtils, Math, RTLConsts, LCLIntf, LazUTF8, ModernButton, ModernComponentGuard;

type
  TModernTabBorder = class(TPen)
  public
    constructor Create; override;
  published
    property Color default clDefault;
    property Style default psClear;
  end;

constructor TModernTabBorder.Create;
begin
  inherited Create;
  Color := clDefault;
  Style := psClear;
end;

function TModernTabs.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernTabs.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
  if FOverflowMenu <> nil then
    FOverflowMenu.ThemeManager := AValue;
end;

procedure TModernTabBadge.Invalidate;
begin
  inherited Invalidate;
  if FTab <> nil then
    FTab.Changed(False);
end;

procedure TModernTabBadge.VisibleChanged;
begin
  inherited VisibleChanged;
  Invalidate;
end;

constructor TModernTab.Create(ACollection: TCollection);
begin
  FImageIndex := -1;
  FBadge := TModernTabBadge.Create(nil);
  FBadge.SetSubComponent(True);
  FBadge.Visible := False;
  FBadge.FTab    := Self;
  inherited Create(ACollection);
end;

destructor TModernTab.Destroy;
var
  OldCollection: TCollection;
begin
  OldCollection := Collection;
  if OldCollection <> nil then OldCollection.BeginUpdate;
  try
    // Remove the item from layout before releasing its badge.
    Collection := nil;
    if FBadge <> nil then FBadge.FTab := nil;
    FreeAndNil(FBadge);
    inherited Destroy;
  finally
    if OldCollection <> nil then OldCollection.EndUpdate;
  end;
end;

function TModernTabBadge.GetOwner: TPersistent;
begin
  Result := FTab;
end;

function TModernTab.GetBadge: TModernTabBadge;
var
  Host: TPersistent;
  Designing: Boolean;
begin
  Result := FBadge;
  if Result = nil then
    Exit;
  Host := nil;
  if Collection is TModernTabCollection then
    Host    := TModernTabCollection(Collection).GetOwner;
  Designing := (Host is TModernTabs) and (csDesigning in TModernTabs(Host).ComponentState);
  // Lazarus only expands component properties marked as designing. The badge
  // remains ownerless so FPC streams its properties inline with the item.
  if Designing <> (csDesigning in Result.ComponentState) then
    Result.SetDesigning(Designing);
end;

procedure TModernTab.SetCaption(const Value: string);
begin
  if FCaption = Value then
    Exit;
  FCaption := Value;
  Changed(False);
end;

procedure TModernTab.SetImageIndex(Value: TImageIndex);
begin
  if FImageIndex = Value then
    Exit;
  FImageIndex := Value;
  Changed(False);
end;

procedure TModernTab.SetClosable(Value: Boolean);
begin
  if FClosable = Value then
    Exit;
  FClosable := Value;
  Changed(False);
end;

function TModernTab.GetDisplayName: string;
begin
  Result := Caption;
  if Result = '' then
    Result := inherited GetDisplayName;
end;

procedure TModernTab.Assign(Source: TPersistent);
var
  Tab: TModernTab;
begin
  if not (Source is TModernTab) then
  begin
    inherited Assign(Source);
    Exit;
  end;
  Tab := TModernTab(Source);
  Collection.BeginUpdate;
  try
    Caption    := Tab.Caption;
    ImageIndex := Tab.ImageIndex;
    Closable   := Tab.Closable;
    Badge.Caption := Tab.Badge.Caption;
    Badge.Font.Assign(Tab.Badge.Font);
    Badge.Tone      := Tab.Badge.Tone;
    Badge.Variant   := Tab.Badge.Variant;
    Badge.BadgeSize := Tab.Badge.BadgeSize;
    Badge.GlyphKind := Tab.Badge.GlyphKind;
    Badge.Enabled   := Tab.Badge.Enabled;
    Badge.Visible   := Tab.Badge.Visible;
  finally
    Collection.EndUpdate;
  end;
end;

function TModernTabCollection.GetTab(Index: Integer): TModernTab;
begin
  Result := TModernTab(inherited Items[Index]);
end;

function TModernTabCollection.Add: TModernTab;
begin
  Result := TModernTab(inherited Add);
end;

procedure TModernTabCollection.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if GetOwner is TModernTabs then
    TModernTabs(GetOwner).TabsChanged;
end;

class function TModernTabs.GetControlClassDefaultSize: TSize;
begin
  Result := Size(264, 32);
end;

constructor TModernTabs.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FOptions := DefaultModernTabsOptions;
  FTabs      := TModernTabCollection.Create(Self, TModernTab);
  FBorder := TModernTabBorder.Create;
  FBorder.OnChange := @BorderChanged;
  FButtonPosition := mtbpRight;
  FRoundedCorners := True;
  FImageLink := TChangeLink.Create;
  FImageLink.OnChange := @ImagesChanged;
  FTabIndex  := -1;
  FDragTabID := -1;
  FHotIndex  := -1;
  FClosePressedID := -1;
  FBodyPressedID := -1;
  FColors[0] := clHighlight;
  FColors[1] := clBtnFace;
  FColors[2] := clWindow;
  FColors[3] := clBtnShadow;
  FColors[4] := clDefault;
  FColors[5] := clDefault;
  FColors[6] := clNone;
  FColors[7] := clDefault;
  FColors[8] := clHighlightText;
  FMetrics[1] := 8;
  FMetrics[2] := 4;
  FMetrics[3] := 4;
  FMetrics[4] := 2;
  FMetrics[5] := 22;
  FMetrics[6] := 88;
  Color      := clDefault;
  ParentColor := True;
  TabStop    := True;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

destructor TModernTabs.Destroy;
begin
  SetImages(nil);
  FImageLink.Free;
  FreeAndNil(FBorder);
  FreeAndNil(FTabs);
  inherited Destroy;
end;

procedure TModernTabs.SetTabs(Value: TModernTabCollection);
begin
  if Value <> FTabs then
    FTabs.Assign(Value);
end;

procedure TModernTabs.SetImages(Value: TCustomImageList);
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
  LayoutChanged;
end;

procedure TModernTabs.ImagesChanged(Sender: TObject);
begin
  LayoutChanged;
end;

procedure TModernTabs.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FImages) then
    SetImages(nil);
end;

procedure TModernTabs.TabsChanged;
var
  SelectionChanged: Boolean;
begin
  if (FTabs = nil) or (csDestroying in ComponentState) then Exit;
  SelectionChanged := False;
  if not (csLoading in ComponentState) and (FLayoutTabCount <> Tabs.Count) then
  begin
    FLayoutTabCount := Tabs.Count;
    if FTabIndex >= FLayoutTabCount then
    begin
      FTabIndex := FLayoutTabCount - 1;
      SelectionChanged := True;
    end;
  end;
  LayoutChanged;
  if SelectionChanged and (mtoDoChangeOnSetIndex in FOptions) then DoChange;
end;

procedure TModernTabs.DoChange;
begin
  if not FClosing and ([csLoading, csDesigning, csDestroying] * ComponentState = []) and Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernTabs.Loaded;
begin
  inherited Loaded;
  FTabIndex := EnsureRange(FTabIndex, -1, Tabs.Count - 1);
  FLayoutTabCount := Tabs.Count;
  LayoutChanged;
  Invalidate;
end;

procedure TModernTabs.ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double);
var
  Index: Integer;
begin
  inherited ScaleFontsPPI(AToPPI, AProportion);
  if FTabs = nil then
    Exit;
  FTabs.BeginUpdate;
  try
    for Index := 0 to FTabs.Count - 1 do
      DoScaleFontPPI(FTabs[Index].Badge.Font, AToPPI, AProportion);
  finally
    FTabs.EndUpdate;
  end;
end;

procedure TModernTabs.SetOptions(Value: TModernTabsOptions);
begin
  if FOptions = Value then Exit;
  FOptions := Value;
  if (FDragTabID >= 0) and not (mtoDragReorder in Value) then
  begin
    FDragTabID := -1;
    MouseCapture := False;
  end;
  LayoutChanged;
end;

procedure TModernTabs.SetTabIndex(Value: Integer);
begin
  ChangeTabIndex(Value, mtoDoChangeOnSetIndex in FOptions);
end;

procedure TModernTabs.ChangeTabIndex(Value: Integer; NotifyChange: Boolean; AllowVeto: Boolean);
var
  Allowed: Boolean;
  Guard: TModernComponentGuard;
  Target: TCollectionItem;
  OldIndex, OldID, TargetID: Integer;
begin
  if FChanging and AllowVeto then Exit;
  if not (csLoading in ComponentState) then
    Value := EnsureRange(Value, -1, Tabs.Count - 1);
  if FTabIndex = Value then
  begin
    if not (csLoading in ComponentState) then RevealSelection;
    Exit;
  end;
  if AllowVeto and not FClosing and Assigned(FOnChanging) and
    (ComponentState * [csLoading, csDesigning, csDestroying] = []) then
  begin
    OldIndex := FTabIndex;
    OldID := -1;
    if InRange(OldIndex, 0, Tabs.Count - 1) then OldID := Tabs[OldIndex].ID;
    TargetID := -1;
    if Value >= 0 then TargetID := Tabs[Value].ID;
    Allowed := True;
    Guard := TModernComponentGuard.Create(Self);
    FChanging := True;
    try
      FOnChanging(Self, OldIndex, Value, Allowed);
      if (Guard.Target = nil) or not Allowed or (FTabIndex <> OldIndex) then Exit;
      if (OldID >= 0) and
        (not InRange(OldIndex, 0, Tabs.Count - 1) or (Tabs[OldIndex].ID <> OldID)) then Exit;
      if TargetID >= 0 then
      begin
        Target := Tabs.FindItemID(TargetID);
        if Target = nil then Exit;
        Value := Target.Index;
      end;
    finally
      if Guard.Target <> nil then FChanging := False;
      Guard.Free;
    end;
  end;
  FTabIndex := Value;
  if not (csLoading in ComponentState) then RevealSelection;
  Invalidate;
  if NotifyChange then DoChange;
end;

function TModernTabs.CloseTab(Index: Integer): Boolean;
var
  Tab: TModernTab;
  Guard: TModernComponentGuard;
  ID, PreviousIndex, NextIndex: Integer;
  AllowClose, SelectionChanged: Boolean;
begin
  Result := False;
  if FClosing or not IsEnabled or ([csLoading, csDesigning, csDestroying] * ComponentState <> []) or
    (Index < 0) or (Index >= Tabs.Count) or not Tabs[Index].Closable then
    Exit;

  ID := Tabs[Index].ID;
  Guard := TModernComponentGuard.Create(Self);
  FClosing := True;
  PreviousIndex := TabIndex;
  SelectionChanged := False;
  try
    AllowClose := True;
    if Assigned(FOnTabClosing) then
      FOnTabClosing(Self, Index, AllowClose);
    if Guard.Target = nil then Exit;
    Tab := TModernTab(Tabs.FindItemID(ID));
    if not AllowClose or (Tab = nil) or not Tab.Closable then
      Exit;
    Index     := Tab.Index;
    NextIndex := TabIndex;
    SelectionChanged := NextIndex = Index;
    if NextIndex > Index then
      Dec(NextIndex);
    Tabs.Delete(Index);
    if Guard.Target = nil then Exit;
    TabIndex := NextIndex;
    Result   := True;
    if Assigned(FOnTabClosed) then
      FOnTabClosed(Self, Index);
  finally
    try
      if Guard.Target <> nil then
      begin
        FClosing := False;
        if SelectionChanged or (TabIndex <> PreviousIndex) then DoChange;
      end;
    finally
      Guard.Free;
    end;
  end;
end;

procedure TModernTabs.FirstTab;
begin
  if Tabs.Count > 0 then ChangeTabIndex(0, True);
end;

procedure TModernTabs.LastTab;
begin
  if Tabs.Count > 0 then ChangeTabIndex(Tabs.Count - 1, True);
end;

procedure TModernTabs.MoveTab(OldIndex, NewIndex: Integer);
var
  Moved, Selected: TCollectionItem;
  Guard: TModernComponentGuard;
  MovedID, SelectedID: Integer;
begin
  if (OldIndex = NewIndex) or not InRange(OldIndex, 0, Tabs.Count - 1) or
    not InRange(NewIndex, 0, Tabs.Count - 1) then Exit;
  Moved := Tabs[OldIndex];
  MovedID := Moved.ID;
  SelectedID := -1;
  if InRange(TabIndex, 0, Tabs.Count - 1) then SelectedID := Tabs[TabIndex].ID;
  Guard := TModernComponentGuard.Create(Self);
  try
    Moved.Index := NewIndex;
    if Guard.Target = nil then Exit;
    Selected := Tabs.FindItemID(SelectedID);
    if Selected <> nil then ChangeTabIndex(Selected.Index, True, False);
    if Guard.Target = nil then Exit;
    Moved := Tabs.FindItemID(MovedID);
    if (Moved <> nil) and (Moved.Index <> OldIndex) and Assigned(FOnTabMove) and
      (ComponentState * [csLoading, csDesigning, csDestroying] = []) then
      FOnTabMove(Self, OldIndex, Moved.Index);
  finally
    Guard.Free;
  end;
end;

procedure TModernTabs.SetStyle(Value: TModernTabStyle);
begin
  if FStyle = Value then
    Exit;
  FStyle := Value;
  LayoutChanged;
end;

function TModernTabs.GetAppearanceColor(Index: Integer): TColor;
begin
  Result := FColors[Index];
end;

procedure TModernTabs.SetAppearanceColor(Index: Integer; Value: TColor);
begin
  if FColors[Index] = Value then
    Exit;
  FColors[Index] := Value;
  Invalidate;
end;

function TModernTabs.GetMetric(Index: Integer): Integer;
begin
  Result := FMetrics[Index];
end;

procedure TModernTabs.SetMetric(Index, Value: Integer);
begin
  Value := EnsureRange(Value, 0, 4096);
  if FMetrics[Index] = Value then
    Exit;
  FMetrics[Index] := Value;
  LayoutChanged;
end;

procedure TModernTabs.SetCloseActiveOnly(Value: Boolean);
begin
  if FCloseActiveOnly = Value then
    Exit;
  FCloseActiveOnly := Value;
  FClosePressedID := -1;
  FHotClose := False;
  Invalidate;
end;

function TModernTabs.CanHitClose(Index, X, Y: Integer): Boolean;
begin
  Result := (Index >= 0) and (not CloseActiveOnly or (Index = TabIndex)) and
    PtInRect(CloseRect(Index, TabRect(Index)), Point(X, Y));
end;

procedure TModernTabs.SetBorder(Value: TPen);
begin
  if Value <> nil then
    FBorder.Assign(Value);
end;

procedure TModernTabs.BorderChanged(Sender: TObject);
begin
  LayoutChanged;
end;

procedure TModernTabs.SetRoundedCorners(Value: Boolean);
begin
  if FRoundedCorners = Value then
    Exit;
  FRoundedCorners := Value;
  Invalidate;
end;

procedure TModernTabs.SetTabDividers(Value: Boolean);
begin
  if FTabDividers = Value then
    Exit;
  FTabDividers := Value;
  Invalidate;
end;

procedure TModernTabs.SetShowAddButton(Value: Boolean);
begin
  if FShowAddButton = Value then
    Exit;
  FShowAddButton := Value;
  LayoutChanged(False);
end;

procedure TModernTabs.SetButtonPosition(Value: TModernTabsButtonPosition);
begin
  if FButtonPosition = Value then
    Exit;
  FButtonPosition := Value;
  LayoutChanged(False);
end;

procedure TModernTabs.SetTabPosition(Value: TModernTabPosition);
begin
  if FTabPosition = Value then
    Exit;
  FTabPosition := Value;
  LayoutChanged;
end;

procedure TModernTabs.SetTabSizing(Value: TModernTabSizing);
begin
  if FTabSizing = Value then
    Exit;
  FTabSizing := Value;
  LayoutChanged;
end;

procedure TModernTabs.LayoutChanged(MeasureContent: Boolean);
begin
  FLayoutValid := False;
  if MeasureContent then
    FExtentsValid := False;
  FHotIndex := -1;
  FHotClose := False;
  FClosePressedID := -1;
  FAddHot := False;
  FAddPressed := False;
  FOverflowHot := False;
  FOverflowPressed := False;
  if (FTabs <> nil) and not (csLoading in ComponentState) and
    not (csDestroying in ComponentState) then
  begin
    RevealSelection;
    FitMultiline;
  end;
  Invalidate;
end;

procedure TModernTabs.SetMultiline(Value: Boolean);
begin
  if FMultiline = Value then Exit;
  FMultiline := Value;
  FFirstTab := 0;
  LayoutChanged(False);
end;

procedure TModernTabs.FitMultiline;
begin
  if not FMultiline or FFittingMultiline or (FMultilineCrossSize <= 0) then Exit;
  FFittingMultiline := True;
  try
    if Vertical then
    begin
      if not (Align in [alTop, alBottom, alClient]) and
        not ((Align = alNone) and ([akLeft, akRight] <= Anchors)) and
        (ClientWidth <> FMultilineCrossSize) then
        Width := FMultilineCrossSize + Width - ClientWidth;
    end
    else if not (Align in [alLeft, alRight, alClient]) and
      not ((Align = alNone) and ([akTop, akBottom] <= Anchors)) and
      (ClientHeight <> FMultilineCrossSize) then
      Height := FMultilineCrossSize + Height - ClientHeight;
  finally
    FFittingMultiline := False;
  end;
end;

function TModernTabs.Vertical: Boolean;
begin
  Result := TabPosition in [mtpLeft, mtpRight];
end;

function TModernTabs.AxisRect(First, Last, CrossFirst, CrossLast: Integer): TRect;
begin
  if Vertical then
    Result := Rect(CrossFirst, First, CrossLast, Last)
  else
    Result := Rect(First, CrossFirst, Last, CrossLast);
end;

function TModernTabs.TabEdge(const Bounds: TRect; Depth: Integer; ContentSide: Boolean): TRect;
begin
  Result := Bounds;
  if Vertical then
  begin
    if (TabPosition = mtpLeft) = ContentSide then
      Result.Left := Max(Bounds.Left, Bounds.Right - Depth)
    else
      Result.Right := Min(Bounds.Right, Bounds.Left + Depth);
  end
  else
  begin
    if (TabPosition = mtpTop) = ContentSide then
      Result.Top := Max(Bounds.Top, Bounds.Bottom - Depth)
    else
      Result.Bottom := Min(Bounds.Bottom, Bounds.Top + Depth);
  end;
end;

function TModernTabs.ImageResolution: TScaledImageListResolution;
var
  LogicalWidth: Integer;
begin
  Result := Default(TScaledImageListResolution);
  if Images = nil then
    Exit;
  LogicalWidth := ImagesWidth;
  if LogicalWidth = 0 then
    LogicalWidth := Images.Width;
  Result := Images.ResolutionForPPI[LogicalWidth, Font.PixelsPerInch, GetCanvasScaleFactor];
end;

function TModernTabs.OutlineWidth: Integer;
begin
  Result := 0;
  if (FBorder <> nil) and (Border.Style <> psClear) and (Border.Color <> clNone) then
    Result := Scale96ToFont(Min(Border.Width, 4096));
end;

function TModernTabs.TabRadius(const Area: TRect): Integer;
begin
  Result := 0;
  if RoundedCorners then
    Result := Min(Scale96ToFont(CornerRadius),
      Max(0, Min(Area.Right - Area.Left, Area.Bottom - Area.Top) div 2));
end;

procedure TModernTabs.MeasureTabs;
var
  DC: HDC;
  MeasureCanvas: TCanvas;
  Glyph: TScaledImageListResolution;
  Tab: TModernTab;
  BadgeSize: TSize;
  Index, TextWidth, TextHeight, GlyphWidth, GlyphHeight, CloseSide,
    Gap, Padding, Stroke, Extent: Integer;
begin
  if FExtentsValid or (TabSizing <> mtsContent) then
    Exit;
  SetLength(FTabExtents, Tabs.Count);
  DC := GetDC(0);
  MeasureCanvas := nil;
  try
    if DC <> 0 then
    begin
      MeasureCanvas := TCanvas.Create;
      MeasureCanvas.Handle := DC;
    end;
    Glyph := ImageResolution;
    Gap := Scale96ToFont(ContentGap);
    Padding := Scale96ToFont(TabPadding);
    Stroke := OutlineWidth;
    for Index := 0 to Tabs.Count - 1 do
    begin
      Tab := Tabs[Index];
      TextWidth := 0;
      TextHeight := 0;
      if Tab.Caption <> '' then
      begin
        TextHeight := Max(1, Abs(Font.Height));
        TextWidth := UTF8Length(Tab.Caption) * Max(1, TextHeight div 2);
        if MeasureCanvas <> nil then
        begin
          MeasureCanvas.Font.Assign(Font);
          TextWidth := MeasureCanvas.TextWidth(Tab.Caption);
          TextHeight := MeasureCanvas.TextHeight(Tab.Caption);
        end;
      end;
      GlyphWidth := 0;
      GlyphHeight := 0;
      if Glyph.Valid and (Tab.ImageIndex >= 0) and (Tab.ImageIndex < Images.Count) then
      begin
        GlyphWidth := Glyph.Width;
        GlyphHeight := Glyph.Height;
      end;
      BadgeSize := Size(0, 0);
      if (Tab.FBadge <> nil) and Tab.Badge.Visible then
      begin
        if (MeasureCanvas <> nil) or (Tab.Badge.Caption = '') then
          BadgeSize := Tab.Badge.MeasureBadge(MeasureCanvas)
        else
        begin
          BadgeSize.cy := Max(1, Abs(Tab.Badge.Font.Height)) + Scale96ToFont(4);
          BadgeSize.cx := Max(BadgeSize.cy, UTF8Length(Tab.Badge.Caption) *
            Max(1, BadgeSize.cy div 2) + Scale96ToFont(8));
        end;
      end;
      CloseSide := 0;
      if (mtoShowCloseButtons in FOptions) and Tab.Closable then
        CloseSide := Scale96ToFont(CloseButtonSize);
      if CloseSide < Scale96ToFont(12) then
        CloseSide := 0;
      if Vertical then
        Extent := Max(Max(TextHeight, BadgeSize.cy), Max(GlyphHeight, CloseSide + Scale96ToFont(4))) + 2 * Gap
      else
      begin
        Extent := 2 * Padding + TextWidth + GlyphWidth + BadgeSize.cx;
        if (GlyphWidth > 0) and ((TextWidth > 0) or (BadgeSize.cx > 0)) then
          Inc(Extent, Gap);
        if (TextWidth > 0) and (BadgeSize.cx > 0) then
          Inc(Extent, Gap);
        if CloseSide > 0 then
          Inc(Extent, CloseSide + 2 * Scale96ToFont(3));
      end;
      FTabExtents[Index] := Max(1, Extent + 2 * Stroke);
    end;
    FExtentsValid := True;
  finally
    MeasureCanvas.Free;
    if DC <> 0 then
      ReleaseDC(0, DC);
  end;
end;

procedure TModernTabs.EnsureLayout;
var
  Axis, Cross, Inset, StartAt, FinishAt, AddSize, OverflowSize, Span,
    Count, Index, Last, Gap, Minimum, Maximum, Extent, AxisCursor, Offset, BaseSpan: Integer;
  Required: Int64;
  Overflow: Boolean;

  function NeededSize(Tab: Integer): Integer;
  begin
    if TabSizing = mtsContent then
      Result := Min(Maximum, FTabExtents[Tab])
    else
      Result := Minimum;
  end;

  function FitFrom(First: Integer): Integer;
  var
    Current: Integer;
    Occupied: Int64;
  begin
    Result := 0;
    if Span <= 0 then
      Exit;
    Occupied := 0;
    for Current := First to Count - 1 do
    begin
      if Current > First then
        Inc(Occupied, Gap);
      Inc(Occupied, NeededSize(Current));
      if (Current > First) and (Occupied > Span) then
        Break;
      Inc(Result);
    end;
  end;

  procedure LayoutLanes;
  var
    LaneStarts: array of Integer;
    Lane, LaneCount, First, FromAxis, AtAxis, EndAxis, LaneSpan,
      LaneGap, LaneCross, CrossStart, CrossEnd, AvailableCross, NaturalCross,
      Slots, Tab, SlotSize, Cap, TabCross, Delta: Integer;
    Image: TScaledImageListResolution;
  begin
    FFirstTab := 0;
    FLastFirstTab := 0;
    SetLength(LaneStarts, Count + 1);
    LaneCount := 1;
    First := FitFrom(0);
    if (First = 0) and (Count > 0) then First := 1;
    LaneStarts[1] := First;
    // Only the first lane shares its axis with the add button.
    Inc(Span, AddSize);
    while First < Count do
    begin
      Inc(First, Max(1, FitFrom(First)));
      Inc(LaneCount);
      LaneStarts[LaneCount] := First;
    end;
    LaneGap := Scale96ToFont(TabSpacing);
    if Vertical then
      NaturalCross := Scale96ToFont(120)
    else
    begin
      NaturalCross := Max(Scale96ToFont(32), Abs(Font.Height) + Scale96ToFont(8));
      Image := ImageResolution;
      if Image.Valid then NaturalCross := Max(NaturalCross, Image.Height + Scale96ToFont(8));
    end;
    // Keep the request within the LCL's bounds range, even for very large collections.
    FMultilineCrossSize := Min(High(SmallInt), 2 * Int64(Inset) +
      Int64(LaneCount) * NaturalCross + Int64(LaneCount - 1) * LaneGap);
    AvailableCross := Max(0, Cross - 2 * Inset);
    if LaneCount > 1 then
      LaneGap := Min(LaneGap, Max(0, AvailableCross - LaneCount) div (LaneCount - 1));
    LaneCross := AvailableCross - (LaneCount - 1) * LaneGap;
    SetLength(FTabRects, Count);
    for Lane := 0 to LaneCount - 1 do
    begin
      CrossStart := Inset + Int64(Lane) * LaneCross div LaneCount + Lane * LaneGap;
      CrossEnd := Inset + Int64(Lane + 1) * LaneCross div LaneCount + Lane * LaneGap;
      if TabPosition in [mtpBottom, mtpRight] then
      begin
        TabCross := Cross - CrossEnd;
        CrossEnd := Cross - CrossStart;
        CrossStart := TabCross;
      end;
      FromAxis := Inset;
      EndAxis := Axis - Inset;
      if (Lane = 0) and (AddSize > 0) then
        if ButtonPosition = mtbpLeft then Inc(FromAxis, AddSize)
        else Dec(EndAxis, AddSize);
      LaneSpan := Max(0, EndAxis - FromAxis);
      Slots := LaneStarts[Lane + 1] - LaneStarts[Lane];
      AtAxis := FromAxis;
      if (TabSizing = mtsEqual) and (Slots > 0) then
      begin
        Cap := Maximum;
        if TabWidth > 0 then Cap := Min(Cap, Max(Minimum, Scale96ToFont(TabWidth)));
        Delta := Min(Int64(Cap) * Slots, Max(0, LaneSpan - Int64(Slots - 1) * Gap));
      end
      else
        Delta := 0;
      for Tab := LaneStarts[Lane] to LaneStarts[Lane + 1] - 1 do
      begin
        if TabSizing = mtsEqual then
          SlotSize := Int64(Tab - LaneStarts[Lane] + 1) * Delta div Slots -
            Int64(Tab - LaneStarts[Lane]) * Delta div Slots
        else
          SlotSize := Min(NeededSize(Tab), Max(0, EndAxis - AtAxis));
        FTabRects[Tab] := AxisRect(AtAxis, AtAxis + SlotSize, CrossStart, CrossEnd);
        Inc(AtAxis, SlotSize);
        if Tab + 1 < LaneStarts[Lane + 1] then Inc(AtAxis, Gap);
      end;
      if (Lane = 0) and (AddSize > 0) then
      begin
        if ButtonPosition = mtbpLeft then AtAxis := Inset;
        FAddRect := AxisRect(AtAxis, AtAxis + AddSize, CrossStart, CrossEnd);
      end;
    end;
  end;

begin
  if FLayoutValid then
    Exit;
  SetLength(FTabRects, 0);
  FAddRect := Rect(0, 0, 0, 0);
  FOverflowRect := FAddRect;
  FMultilineCrossSize := 0;
  if FTabs = nil then
    Exit;
  MeasureTabs;
  Count := Tabs.Count;
  Axis := ClientWidth;
  Cross := ClientHeight;
  if Vertical then
  begin
    Axis := ClientHeight;
    Cross := ClientWidth;
  end;
  Inset := 0;
  if Style = mtsBox then
    Inset := Min(Max(OutlineWidth, Scale96ToFont(3)), Min(Max(0, Axis - 1), Cross) div 2);
  StartAt := Inset;
  FinishAt := Max(StartAt, Axis - Inset);
  AddSize := 0;
  if ShowAddButton then
  begin
    AddSize := Min(Scale96ToFont(28), FinishAt - StartAt);
    if Count > 0 then
      AddSize := Min(AddSize, (FinishAt - StartAt) div 2);
    if ButtonPosition = mtbpLeft then
      Inc(StartAt, AddSize)
    else
      Dec(FinishAt, AddSize);
  end;
  Span := FinishAt - StartAt;
  Gap := Scale96ToFont(TabSpacing);
  Maximum := High(Integer);
  if MaxTabWidth > 0 then Maximum := Max(1, Scale96ToFont(MaxTabWidth));
  Minimum := Min(Maximum, Max(1, Scale96ToFont(MinTabWidth)));
  if FMultiline and (Axis > 0) then
  begin
    LayoutLanes;
    FLayoutValid := True;
    Exit;
  end;
  Required := Int64(Max(0, Count - 1)) * Gap;
  if TabSizing = mtsContent then
    for Index := 0 to Count - 1 do
      Inc(Required, NeededSize(Index))
  else
    Inc(Required, Int64(Count) * Minimum);
  Overflow := (Count > 1) and (Required > Span);
  if Overflow then
  begin
    OverflowSize := Min(Scale96ToFont(28), Max(1, Span div 2));
    OverflowSize := Min(OverflowSize, Span);
    FOverflowRect := AxisRect(FinishAt - OverflowSize, FinishAt, Inset, Cross - Inset);
    Dec(Span, OverflowSize);
  end;
  FLastFirstTab := 0;
  if Overflow then
  begin
    FLastFirstTab := Count - 1;
    Required := NeededSize(Count - 1);
    while (FLastFirstTab > 0) and
      (Required + Gap + NeededSize(FLastFirstTab - 1) <= Span) do
    begin
      Dec(FLastFirstTab);
      Inc(Required, Gap + NeededSize(FLastFirstTab));
    end;
  end;
  FFirstTab := EnsureRange(FFirstTab, 0, FLastFirstTab);
  Last := Count;
  if Overflow then
    Last := FitFrom(FFirstTab);
  if Span = 0 then
    Last := 0;
  SetLength(FTabRects, Last);
  AxisCursor := StartAt;
  if (TabSizing = mtsEqual) and (Last > 0) then
  begin
    if (TabWidth > 0) and not Overflow then
      Span := Min(Int64(Span), Int64(Min(Maximum, Max(Minimum, Scale96ToFont(TabWidth)))) * Last +
        Int64(Last - 1) * Gap);
    BaseSpan := Min(Int64(Maximum) * Last, Max(0, Span - Int64(Last - 1) * Gap));
    for Index := 0 to Last - 1 do
    begin
      Offset := StartAt + Int64(Index + 1) * BaseSpan div Last + Int64(Index) * Gap;
      FTabRects[Index] := AxisRect(AxisCursor, Offset, Inset, Cross - Inset);
      AxisCursor := Offset + Gap;
    end;
    Dec(AxisCursor, Gap);
  end
  else
    for Index := 0 to Last - 1 do
    begin
      Extent := Min(NeededSize(FFirstTab + Index), StartAt + Span - AxisCursor);
      FTabRects[Index] := AxisRect(AxisCursor, AxisCursor + Extent, Inset, Cross - Inset);
      Inc(AxisCursor, Extent);
      if Index + 1 < Last then
        Inc(AxisCursor, Gap);
    end;
  if AddSize > 0 then
  begin
    if ButtonPosition = mtbpLeft then
      FAddRect := AxisRect(Inset, Inset + AddSize, Inset, Cross - Inset)
    else
    begin
      Offset := FinishAt;
      if not Overflow then
        Offset := AxisCursor;
      FAddRect := AxisRect(Offset, Offset + AddSize, Inset, Cross - Inset);
    end;
  end;
  FLayoutValid := True;
end;

procedure TModernTabs.SetFirstTab(Value: Integer);
begin
  EnsureLayout;
  Value := EnsureRange(Value, 0, FLastFirstTab);
  if FFirstTab = Value then
    Exit;
  FFirstTab := Value;
  FLayoutValid := False;
  FHotIndex := -1;
  FHotClose := False;
  FClosePressedID := -1;
  Invalidate;
end;

procedure TModernTabs.RevealSelection;
begin
  EnsureLayout;
  if (TabIndex < 0) or (Length(FTabRects) = 0) then
    Exit;
  if TabIndex < FFirstTab then
    SetFirstTab(TabIndex)
  else if TabIndex >= FFirstTab + Length(FTabRects) then
  begin
    if TabSizing = mtsEqual then
      SetFirstTab(TabIndex - Length(FTabRects) + 1)
    else
      SetFirstTab(TabIndex);
  end;
end;

procedure TModernTabs.Resize;
begin
  inherited Resize;
  LayoutChanged(False);
end;

procedure TModernTabs.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  LayoutChanged;
end;

function TModernTabs.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if Result then
    Exit;
  EnsureLayout;
  if IsEnabled and (FLastFirstTab > 0) and (Length(FTabRects) > 0) and (WheelDelta <> 0) then
  begin
    SetFirstTab(FFirstTab - Sign(WheelDelta));
    Exit(True);
  end;
end;

function TModernTabs.OverflowRect: TRect;
begin
  EnsureLayout;
  Result := FOverflowRect;
end;

procedure TModernTabs.ShowOverflowMenu;
var
  Bounds: TRect;
  Anchor: TPoint;
begin
  Bounds := OverflowRect;
  if Bounds.Right <= Bounds.Left then
    Exit;
  Anchor := ClientToScreen(Point(Bounds.Left, Bounds.Bottom));
  BuildOverflowMenu;
  FOverflowMenu.PopupComponent := Self;
  FOverflowMenu.Popup(Anchor.X, Anchor.Y);
end;

function TModernTabs.BuildOverflowMenu: TPopupMenu;
var
  Item: TMenuItem;
  Index: Integer;
begin
  if FOverflowMenu = nil then
  begin
    FOverflowMenu := TModernPopupMenu.Create(Self);
    FOverflowMenu.ThemeManager := ThemeManager;
  end;
  FOverflowMenu.Items.Clear;
  for Index := 0 to Tabs.Count - 1 do
  begin
    Item := TMenuItem.Create(FOverflowMenu);
    Item.Caption := StringReplace(Tabs[Index].Caption, '&', '&&', [rfReplaceAll]);
    if Item.Caption = '' then
      Item.Caption := IntToStr(Index + 1)
    else
    if Item.Caption = '-' then
      Item.Caption := '−';
    Item.Checked := Index = TabIndex;
    Item.Tag     := Tabs[Index].ID;
    Item.OnClick := @OverflowItemClick;
    FOverflowMenu.Items.Add(Item);
  end;
  Result := FOverflowMenu;
end;

procedure TModernTabs.OverflowItemClick(Sender: TObject);
var
  Tab: TCollectionItem;
begin
  Tab := Tabs.FindItemID(TMenuItem(Sender).Tag);
  if Tab <> nil then
    ChangeTabIndex(Tab.Index, True);
end;

function TModernTabs.TabRect(Index: Integer): TRect;
begin
  EnsureLayout;
  Dec(Index, FFirstTab);
  if (Index < 0) or (Index >= Length(FTabRects)) then
    Exit(Rect(0, 0, 0, 0));
  Result := FTabRects[Index];
end;

function TModernTabs.TabAt(X, Y: Integer): Integer;
var
  Slot: Integer;
begin
  EnsureLayout;
  for Slot := 0 to High(FTabRects) do
    if PtInRect(FTabRects[Slot], Point(X, Y)) then
      Exit(FFirstTab + Slot);
  Result := -1;
end;

function TModernTabs.CloseRect(Index: Integer; const Bounds: TRect): TRect;
var
  Side, Inset: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if not (mtoShowCloseButtons in FOptions) or (Index < 0) or (Index >= Tabs.Count) or not Tabs[Index].Closable then
    Exit;
  Inset := Scale96ToFont(3) + OutlineWidth;
  Side  := Min(Scale96ToFont(CloseButtonSize), Min(Bounds.Bottom - Bounds.Top - Scale96ToFont(4),
    Bounds.Right - Bounds.Left - 2 * Inset));
  if Side < Scale96ToFont(12) then
    Exit;
  Result.Left   := Bounds.Right - Side - Inset;
  Result.Top    := Bounds.Top + (Bounds.Bottom - Bounds.Top - Side) div 2;
  Result.Right  := Result.Left + Side;
  Result.Bottom := Result.Top + Side;
end;

procedure TModernTabs.PaintTabContent(Index: Integer; const Bounds: TRect; Surface: TColor;
  const TextStyle: TTextStyle);
var
  Tab: TModernTab;
  Content, CloseBox, Box: TRect;
  Glyph: TScaledImageListResolution;
  BadgeSize: TSize;
  GlyphWidth, BadgeWidth, TextWidth, BadgeGap, Gap, Available, X, Y, Arm: Integer;
  Ink, CloseFill: TColor;
  Palette: TModernTheme;
begin
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  Tab     := Tabs[Index];
  Ink     := Font.Color;
  if not IsEnabled then
    Ink := clGrayText
  else
  if (Index = FHotIndex) and not FHotClose then
  begin
    Ink := HoverTextColor;
    if Ink = clDefault then
      Ink := AccentColor;
  end
  else
  if Index = TabIndex then
  begin
    Ink := SelectedTextColor;
    if Ink = clDefault then
      if Style = mtsBorder then
        Ink := AccentColor
      else
        Ink := Font.Color;
  end;

  if Palette <> nil then
  begin
    Ink := Palette.TextColor;
    if (Index = TabIndex) and (Style = mtsBorder) then
      Ink := Palette.EffectiveAccentColor;
    if not IsEnabled then
      Ink := Palette.MutedTextColor;
  end;

  Content := Bounds;
  InflateRect(Content, -OutlineWidth, -OutlineWidth);
  InflateRect(Content, -Min(Scale96ToFont(TabPadding), (Bounds.Right - Bounds.Left) div 4), 0);
  CloseBox := CloseRect(Index, Bounds);
  if CloseBox.Right > CloseBox.Left then
    Content.Right := CloseBox.Left - Scale96ToFont(3);
  if (CloseBox.Right > CloseBox.Left) and (not CloseActiveOnly or (Index = TabIndex)) then
  begin
    if IsEnabled and (Index = FHotIndex) and FHotClose then
    begin
      CloseFill := CloseHoverColor;
      if CloseFill = clDefault then
        CloseFill := AccentColor;
      if Palette <> nil then
        CloseFill := Palette.SelectionColor;
      DrawModernRoundedRect(Canvas, CloseBox, TabRadius(CloseBox), 0,
        CloseFill, clNone, Surface, GetCanvasScaleFactor);
      Canvas.Pen.Color := CloseHoverTextColor;
      if Canvas.Pen.Color = clDefault then
        Canvas.Pen.Color := Ink;
      if Palette <> nil then
        Canvas.Pen.Color := Palette.TextColor;
    end
    else
      Canvas.Pen.Color := Ink;
    Canvas.Pen.Style := psSolid;
    Canvas.Pen.Width := Max(1, Scale96ToFont(1));
    X   := (CloseBox.Left + CloseBox.Right) div 2;
    Y   := (CloseBox.Top + CloseBox.Bottom) div 2;
    Arm := Max(2, (CloseBox.Right - CloseBox.Left) div 5);
    Canvas.Line(X - Arm, Y - Arm, X + Arm + 1, Y + Arm + 1);
    Canvas.Line(X - Arm, Y + Arm, X + Arm + 1, Y - Arm - 1);
  end;

  Available := Content.Right - Content.Left;
  if Available <= 0 then
    Exit;
  Gap := Scale96ToFont(ContentGap);
  GlyphWidth := 0;
  if (Images <> nil) and (Tab.ImageIndex >= 0) and (Tab.ImageIndex < Images.Count) then
  begin
    Glyph := ImageResolution;
    if Glyph.Valid and (Glyph.Width <= Available) and (Glyph.Height <= Content.Bottom - Content.Top) then
    begin
      GlyphWidth := Glyph.Width;
      if (Tab.Caption <> '') or Tab.Badge.Visible then
        Inc(GlyphWidth, Gap);
      GlyphWidth := Min(GlyphWidth, Available);
    end;
  end;

  BadgeWidth := 0;
  if Tab.Badge.Visible then
  begin
    BadgeSize    := Tab.Badge.MeasureBadge(Canvas);
    BadgeSize.cy := Min(BadgeSize.cy, Content.Bottom - Content.Top);
    if Tab.Caption = '' then
      BadgeWidth := Available - GlyphWidth
    else if TabSizing = mtsContent then
      BadgeWidth := Available - GlyphWidth - 1
    else
      BadgeWidth := (Available - GlyphWidth) div 2;
    BadgeWidth := Min(BadgeWidth, BadgeSize.cx);
    if BadgeWidth < BadgeSize.cy then
      BadgeWidth := 0;
  end;

  Canvas.Font.Assign(Font);
  Canvas.Font.Color := Ink;
  BadgeGap := 0;
  if (BadgeWidth > 0) and (Tab.Caption <> '') then
    BadgeGap := Min(Gap, Max(0, Available - GlyphWidth - BadgeWidth - 1));
  TextWidth := Min(Canvas.TextWidth(Tab.Caption), Available - GlyphWidth - BadgeWidth - BadgeGap);
  X := Content.Left + (Available - GlyphWidth - TextWidth - BadgeGap - BadgeWidth) div 2;

  if GlyphWidth > 0 then
    Glyph.Draw(Canvas, X, Content.Top + (Content.Bottom - Content.Top - Glyph.Height) div 2,
      Tab.ImageIndex, IsEnabled);
  Inc(X, GlyphWidth);
  if TextWidth > 0 then
  begin
    Box := Rect(X, Content.Top, X + TextWidth, Content.Bottom);
    Canvas.Brush.Style := bsClear;
    Canvas.TextRect(Box, Box.Left, Box.Top, Tab.Caption, TextStyle);
    Inc(X, TextWidth + BadgeGap);
  end;
  if BadgeWidth > 0 then
  begin
    Y   := Content.Top + (Content.Bottom - Content.Top - BadgeSize.cy) div 2;
    Box := Rect(X, Y, X + BadgeWidth, Y + BadgeSize.cy);
    Tab.Badge.DrawBadge(Canvas, Box, Surface, GetCanvasScaleFactor, IsEnabled, Palette);
  end;
end;

procedure TModernTabs.Paint;
var
  Index, Slot, LineWidth, Stroke, DividerAxis, DividerInset: Integer;
  Bounds, NextBounds, Strip: TRect;
  TextStyle: TTextStyle;
  BackColor, Surface, TrackFill, SelectionFill, HoverFill, AccentInk, LineInk,
    ButtonInk, ButtonHoverFill, ButtonHoverInk, BorderInk: TColor;
  Palette: TModernTheme;
  CanvasScale: Double;

  procedure PaintOutline(const Area: TRect; Fill, Edge, Background: TColor;
    PenWidth: Integer; PenStyle: TPenStyle);
  var
    Outline: TRect;
    Rounding: Integer;
  begin
    Rounding := TabRadius(Area);
    PenWidth := Min(PenWidth, Min(Area.Right - Area.Left, Area.Bottom - Area.Top) div 2);
    if (PenWidth <= 0) or (PenStyle = psSolid) then
    begin
      DrawModernRoundedRect(Canvas, Area, Rounding, PenWidth, Fill, Edge, Background, CanvasScale);
      Exit;
    end;
    DrawModernRoundedRect(Canvas, Area, Rounding, 0, Fill, clNone, Background, CanvasScale);
    Outline := Area;
    InflateRect(Outline, -(PenWidth div 2), -(PenWidth div 2));
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Color := Edge;
    Canvas.Pen.Width := PenWidth;
    Canvas.Pen.Style := PenStyle;
    if Rounding = 0 then
      Canvas.Rectangle(Outline)
    else
      Canvas.RoundRect(Outline.Left, Outline.Top, Outline.Right, Outline.Bottom, 2 * Rounding, 2 * Rounding);
    Canvas.Pen.Style := psSolid;
  end;

  procedure PaintLift(const Area: TRect);
  var
    Extended: TRect;
    SavedDC, ExtendBy: Integer;
    Edge: TColor;
    PenStyle: TPenStyle;
  begin
    Extended := Area;
    ExtendBy := Max(TabRadius(Area), Max(LineWidth, Stroke));
    case TabPosition of
      mtpTop: Inc(Extended.Bottom, ExtendBy);
      mtpBottom: Dec(Extended.Top, ExtendBy);
      mtpLeft: Inc(Extended.Right, ExtendBy);
      mtpRight: Dec(Extended.Left, ExtendBy);
    end;
    Edge := LineInk;
    PenStyle := psSolid;
    if Stroke > 0 then
    begin
      Edge := BorderInk;
      PenStyle := Border.Style;
    end;
    SavedDC := SaveDC(Canvas.Handle);
    try
      IntersectClipRect(Canvas.Handle, Area.Left, Area.Top, Area.Right, Area.Bottom);
      PaintOutline(Extended, SelectionFill, Edge, BackColor, Max(LineWidth, Stroke), PenStyle);
    finally
      RestoreDC(Canvas.Handle, SavedDC);
      Canvas.Refresh;
    end;
  end;

  procedure PaintButton(const Area: TRect; Hot, Add: Boolean);
  var
    X, Y, Arm: Integer;
    Ink: TColor;
  begin
    if IsRectEmpty(Area) then
      Exit;
    Ink := ButtonInk;
    if IsEnabled and Hot then
    begin
      DrawModernRoundedRect(Canvas, Area, TabRadius(Area), 0, ButtonHoverFill, clNone, Surface, CanvasScale);
      Ink := ButtonHoverInk;
    end;
    if Add then
    begin
      Arm := Min(Scale96ToFont(5), Min(Area.Right - Area.Left, Area.Bottom - Area.Top) div 3);
      if Arm < 1 then
        Exit;
      Canvas.Pen.Style := psSolid;
      Canvas.Pen.Width := LineWidth;
      Canvas.Pen.Color := Ink;
      X := (Area.Left + Area.Right) div 2;
      Y := (Area.Top + Area.Bottom) div 2;
      Canvas.Line(X - Arm, Y, X + Arm + 1, Y);
      Canvas.Line(X, Y - Arm, X, Y + Arm + 1);
    end
    else
    begin
      Canvas.Font.Assign(Font);
      Canvas.Font.Color := Ink;
      Canvas.Brush.Style := bsClear;
      Canvas.TextRect(Area, Area.Left, Area.Top, '…', TextStyle);
    end;
  end;

begin
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  BackColor := GetRGBColorResolvingParent;
  TrackFill := TrackColor;
  SelectionFill := SelectedColor;
  HoverFill := HoverColor;
  AccentInk := AccentColor;
  LineInk := LineColor;
  ButtonInk := Font.Color;
  if not IsEnabled then
    ButtonInk := clGrayText;
  ButtonHoverFill := AccentColor;
  ButtonHoverInk := clHighlightText;
  if Palette <> nil then
  begin
    BackColor := Palette.SurfaceColor;
    TrackFill := Palette.CanvasColor;
    SelectionFill := Palette.SelectionColor;
    HoverFill := Palette.HoverColor;
    AccentInk := Palette.EffectiveAccentColor;
    LineInk := Palette.EffectiveDividerColor;
    ButtonInk := Palette.TextColor;
    if not IsEnabled then
    begin
      ButtonInk := Palette.MutedTextColor;
      SelectionFill := Palette.EffectiveDividerColor;
      AccentInk := Palette.BorderColor;
    end;
    ButtonHoverFill := Palette.SelectionColor;
    ButtonHoverInk := Palette.TextColor;
  end
  else if not IsEnabled then
  begin
    AccentInk := clBtnShadow;
    if Style = mtsBox then
      Surface := TrackFill
    else
      Surface := BackColor;
    if ColorToRGB(Surface) <> ColorToRGB(clBtnFace) then
      SelectionFill := clBtnFace
    else
      SelectionFill := ModernBlendColor(Surface, clBtnShadow, 22);
  end;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := BackColor;
  Canvas.FillRect(ClientRect);
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;

  LineWidth := Max(1, Scale96ToFont(1));
  Stroke := OutlineWidth;
  BorderInk := Border.Color;
  if BorderInk = clDefault then
    BorderInk := LineInk;
  CanvasScale := GetCanvasScaleFactor;
  if Style = mtsBox then
    PaintOutline(ClientRect, TrackFill, BorderInk, BackColor, Stroke, Border.Style)
  else if Style = mtsLift then
  begin
    Canvas.Brush.Color := LineInk;
    Canvas.FillRect(TabEdge(ClientRect, LineWidth, True));
  end;

  Canvas.Font.Assign(Font);
  TextStyle := Canvas.TextStyle;
  TextStyle.Alignment := taCenter;
  TextStyle.Layout := tlCenter;
  TextStyle.SingleLine := True;
  TextStyle.EndEllipsis := True;
  TextStyle.Clipping := True;
  TextStyle.ShowPrefix := False;
  TextStyle.Opaque := False;
  EnsureLayout;
  for Slot := 0 to High(FTabRects) do
  begin
    Index := FFirstTab + Slot;
    Bounds := FTabRects[Slot];
    if IsRectEmpty(Bounds) then
      Continue;
    Surface := BackColor;
    if Style = mtsBox then
      Surface := TrackFill;
    if (Index <> TabIndex) and (Index = FHotIndex) and IsEnabled and (HoverFill <> clNone) then
    begin
      DrawModernRoundedRect(Canvas, Bounds, TabRadius(Bounds), 0, HoverFill, clNone, Surface, CanvasScale);
      Surface := HoverFill;
    end;
    if (Style = mtsBorder) and (Stroke > 0) then
      PaintOutline(Bounds, clNone, BorderInk, Surface, Stroke, Border.Style);
    if Index = TabIndex then
      case Style of
        mtsBorder:
        begin
          Canvas.Brush.Style := bsSolid;
          Canvas.Brush.Color := AccentInk;
          Canvas.FillRect(TabEdge(Bounds, Scale96ToFont(IndicatorWidth), True));
        end;
        mtsLift:
        begin
          PaintLift(Bounds);
          Surface := SelectionFill;
        end;
        mtsBox:
        begin
          PaintOutline(Bounds, SelectionFill, BorderInk, TrackFill, Stroke, Border.Style);
          Surface := SelectionFill;
        end;
      end;
    if TabDividers and (Slot < High(FTabRects)) and
      ((Vertical and (FTabRects[Slot + 1].Left = Bounds.Left)) or
      (not Vertical and (FTabRects[Slot + 1].Top = Bounds.Top))) then
    begin
      NextBounds := FTabRects[Slot + 1];
      if Vertical then
      begin
        DividerAxis := (Bounds.Bottom + NextBounds.Top - LineWidth) div 2;
        DividerInset := (Bounds.Right - Bounds.Left) div 4;
        Strip := AxisRect(DividerAxis, DividerAxis + LineWidth,
          Bounds.Left + DividerInset, Bounds.Right - DividerInset);
      end
      else
      begin
        DividerAxis := (Bounds.Right + NextBounds.Left - LineWidth) div 2;
        DividerInset := (Bounds.Bottom - Bounds.Top) div 4;
        Strip := AxisRect(DividerAxis, DividerAxis + LineWidth,
          Bounds.Top + DividerInset, Bounds.Bottom - DividerInset);
      end;
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := LineInk;
      Canvas.FillRect(Strip);
    end;
    PaintTabContent(Index, Bounds, Surface, TextStyle);
  end;
  Surface := BackColor;
  if Style = mtsBox then
    Surface := TrackFill;
  PaintButton(FOverflowRect, FOverflowHot, False);
  PaintButton(FAddRect, FAddHot, True);
end;

procedure TModernTabs.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
  Tab: TCollectionItem;
  Guard: TModernComponentGuard;
begin
  Guard := TModernComponentGuard.Create(Self);
  try
    inherited MouseDown(Button, Shift, X, Y);
    if Guard.Target = nil then Exit;
    if (Button <> mbLeft) or not IsEnabled or (csDesigning in ComponentState) then
      Exit;
    FClosePressedID := -1;
    FBodyPressedID := -1;
    FDragTabID := -1;
    if HandleAllocated and CanFocus then
      SetFocus;
    if Guard.Target = nil then Exit;
    EnsureLayout;
    FAddPressed := PtInRect(FAddRect, Point(X, Y));
    if FAddPressed then
    begin
      FOverflowPressed := False;
      Exit;
    end;
    FOverflowPressed := PtInRect(FOverflowRect, Point(X, Y));
    if FOverflowPressed then
      Exit;
    Index := TabAt(X, Y);
    if Index < 0 then
      Exit;
    if CanHitClose(Index, X, Y) then
      FClosePressedID := Tabs[Index].ID
    else
    begin
      FBodyPressedID := Tabs[Index].ID;
      if (mtoDragReorder in FOptions) and not (ssDouble in Shift) then
      begin
        FDragTabID := Tabs[Index].ID;
        FDragStart := Point(X, Y);
        if HandleAllocated then MouseCapture := True;
      end;
      ChangeTabIndex(Index, True);
      if (Guard.Target <> nil) and (ssDouble in Shift) then
      begin
        Tab := Tabs.FindItemID(FBodyPressedID);
        FBodyPressedID := -1;
        if (Tab <> nil) and Assigned(FOnTabDblClick) then FOnTabDblClick(Self, Tab.Index);
      end;
    end;
  finally
    Guard.Free;
  end;
end;

procedure TModernTabs.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  PressedID, Index: Integer;
  Guard: TModernComponentGuard;
begin
  Guard := TModernComponentGuard.Create(Self);
  try
    inherited MouseUp(Button, Shift, X, Y);
    if Guard.Target = nil then Exit;
    if (Button <> mbLeft) or not IsEnabled or (csDesigning in ComponentState) then
      Exit;
    if FDragTabID >= 0 then
    begin
      FDragTabID := -1;
      if HandleAllocated then MouseCapture := False;
    end;
    if FAddPressed then
    begin
      FAddPressed := False;
      EnsureLayout;
      if PtInRect(FAddRect, Point(X, Y)) and Assigned(FOnAddButtonClick) then
        FOnAddButtonClick(Self);
      Exit;
    end;
    if FOverflowPressed then
    begin
      FOverflowPressed := False;
      if PtInRect(OverflowRect, Point(X, Y)) then
        ShowOverflowMenu;
      Exit;
    end;
    PressedID := FClosePressedID;
    FClosePressedID := -1;
    Index     := TabAt(X, Y);
    if (PressedID >= 0) and (Index >= 0) and (Tabs[Index].ID = PressedID) and CanHitClose(Index, X, Y) then
    begin
      CloseTab(Index);
      Exit;
    end;
    PressedID := FBodyPressedID;
    FBodyPressedID := -1;
    if (PressedID >= 0) and (Index >= 0) and (Tabs[Index].ID = PressedID) and
      Assigned(FOnTabClick) then
      FOnTabClick(Self, Index);
  finally
    Guard.Free;
  end;
end;

procedure TModernTabs.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
  HotClose, OverflowHot, AddHot: Boolean;
  Dragged: TCollectionItem;
begin
  inherited MouseMove(Shift, X, Y);
  Index    := TabAt(X, Y);
  if (FDragTabID >= 0) and (mtoDragReorder in FOptions) and (ssLeft in Shift) and
    (Index >= 0) and ((Abs(X - FDragStart.X) >= Scale96ToFont(4)) or
    (Abs(Y - FDragStart.Y) >= Scale96ToFont(4))) then
  begin
    Dragged := Tabs.FindItemID(FDragTabID);
    if (Dragged <> nil) and (Dragged.Index <> Index) then
    begin
      FBodyPressedID := -1;
      FDragStart := Point(X, Y);
      MoveTab(Dragged.Index, Index);
      Exit;
    end;
  end;
  HotClose := CanHitClose(Index, X, Y);
  OverflowHot := PtInRect(FOverflowRect, Point(X, Y));
  AddHot := PtInRect(FAddRect, Point(X, Y));
  if (Index = FHotIndex) and (HotClose = FHotClose) and
    (OverflowHot = FOverflowHot) and (AddHot = FAddHot) then
    Exit;
  FAddHot := AddHot;
  FOverflowHot := OverflowHot;
  FHotIndex    := Index;
  FHotClose    := HotClose;
  Invalidate;
end;

procedure TModernTabs.CaptureChanged;
begin
  inherited CaptureChanged;
  if not MouseCapture then FDragTabID := -1;
end;

procedure TModernTabs.MouseLeave;
begin
  FAddHot := False;
  FOverflowHot := False;
  FHotIndex    := -1;
  Invalidate;
  inherited MouseLeave;
end;

procedure TModernTabs.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  if mtoKeyboardTabSwitch in FOptions then
  begin
    Message.Result := Message.Result or DLGC_WANTARROWS;
    if (Message.CharCode = VK_TAB) and (ssCtrl in GetKeyShiftState) then
      Message.Result := Message.Result or DLGC_WANTTAB;
  end;
end;

function TModernTabs.AdjacentLaneTab(Direction: Integer): Integer;
var
  Current, Candidate: TRect;
  Index, Across, Along, BestAcross, BestAlong: Integer;
begin
  Result := -1;
  Current := TabRect(TabIndex);
  if IsRectEmpty(Current) then Exit;
  BestAcross := High(Integer);
  BestAlong := High(Integer);
  for Index := 0 to High(FTabRects) do
  begin
    Candidate := FTabRects[Index];
    if IsRectEmpty(Candidate) then Continue;
    if Vertical then
    begin
      Across := (Candidate.Left - Current.Left) * Direction;
      Along := Abs(Candidate.Top + Candidate.Bottom - Current.Top - Current.Bottom);
    end
    else
    begin
      Across := (Candidate.Top - Current.Top) * Direction;
      Along := Abs(Candidate.Left + Candidate.Right - Current.Left - Current.Right);
    end;
    if (Across <= 0) or (Across > BestAcross) or
      ((Across = BestAcross) and (Along >= BestAlong)) then Continue;
    BestAcross := Across;
    BestAlong := Along;
    Result := Index;
  end;
end;

procedure TModernTabs.KeyDown(var Key: Word; Shift: TShiftState);
var
  Index: Integer;
begin
  inherited KeyDown(Key, Shift);
  if not IsEnabled then Exit;
  if (Key = VK_TAB) and ((Shift = [ssCtrl]) or (Shift = [ssCtrl, ssShift])) and
    (mtoKeyboardTabSwitch in FOptions) and (Tabs.Count > 0) then
  begin
    Key := 0;
    if ssShift in Shift then
      Index := (Max(0, TabIndex) + Tabs.Count - 1) mod Tabs.Count
    else
      Index := (TabIndex + 1) mod Tabs.Count;
    ChangeTabIndex(Index, True);
    Exit;
  end;
  if Shift <> [] then Exit;
  if (Key = VK_INSERT) and ShowAddButton and Assigned(FOnAddButtonClick) then
  begin
    Key := 0;
    FOnAddButtonClick(Self);
    Exit;
  end;
  if Tabs.Count = 0 then
    Exit;
  if (Key = VK_F4) and (Tabs.Count > 0) then
  begin
    if OverflowRect.Right > OverflowRect.Left then
    begin
      Key := 0;
      ShowOverflowMenu;
    end;
    Exit;
  end;
  if (Key = VK_DELETE) and (TabIndex >= 0) and Tabs[TabIndex].Closable then
  begin
    Key := 0;
    CloseTab(TabIndex);
    Exit;
  end;
  if not (mtoKeyboardTabSwitch in FOptions) then Exit;
  if FMultiline and ((Vertical and (Key in [VK_LEFT, VK_RIGHT])) or
    (not Vertical and (Key in [VK_UP, VK_DOWN]))) then
  begin
    Index := AdjacentLaneTab(2 * Ord(Key in [VK_RIGHT, VK_DOWN]) - 1);
    if Index >= 0 then
    begin
      Key := 0;
      ChangeTabIndex(Index, True);
    end;
    Exit;
  end;
  case Key of
    VK_HOME:
      Index := 0;
    VK_END:
      Index := Tabs.Count - 1;
    VK_LEFT, VK_UP:
    begin
      if (Key = VK_UP) <> Vertical then
        Exit;
      if TabIndex <= 0 then
        Index := Tabs.Count - 1
      else
        Index := TabIndex - 1;
    end;
    VK_RIGHT, VK_DOWN:
    begin
      if (Key = VK_DOWN) <> Vertical then
        Exit;
      Index := (TabIndex + 1) mod Tabs.Count;
    end;
    else
      Exit;
  end;
  Key      := 0;
  ChangeTabIndex(Index, True);
end;

procedure TModernTabs.EnabledChanged;
begin
  inherited EnabledChanged;
  FAddPressed := False;
  FAddHot := False;
  FOverflowPressed := False;
  FOverflowHot := False;
  FHotIndex := -1;
  FHotClose := False;
  FClosePressedID := -1;
  FBodyPressedID := -1;
  Invalidate;
end;

end.
