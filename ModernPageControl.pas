unit ModernPageControl;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Controls, Graphics, LMessages, ImgList, ModernTabs, ModernThemeManager;

type
  TModernPageControl = class;

  TModernTabSheet = class(TCustomControl)
  private
    FPageColor: TColor;
    FImageIndex: TImageIndex;
    FTabVisible: Boolean;
    function GetPageControl: TModernPageControl;
    function GetPageIndex: Integer;
    procedure SetPageControl(Value: TModernPageControl);
    procedure SetPageIndex(Value: Integer);
    procedure SetImageIndex(Value: TImageIndex);
    procedure SetTabVisible(Value: Boolean);
    procedure UpdateTab;
    procedure SetPageColor(Value: TColor);
    procedure UpdateSurfaceColor;
    function PageBorderWidth: Integer;
  protected
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure Paint; override;
    procedure TextChanged; override;
    procedure SetParent(NewParent: TWinControl); override;
    procedure SetVisible(Value: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    property PageControl: TModernPageControl read GetPageControl write SetPageControl;
    property PageIndex: Integer read GetPageIndex write SetPageIndex;
  published
    property Caption;
    property ChildSizing;
    property Color: TColor read FPageColor write SetPageColor default clDefault;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property TabVisible: Boolean read FTabVisible write SetTabVisible default True;
    property OnEnter;
    property OnExit;
  end;

  TModernPageControl = class(TCustomControl)
  private
    FStrip: TModernTabs;
    FDesignTabPressed: Boolean;
    FActivePage: TModernTabSheet;
    FLoadingIndex: Integer;
    FStripSize: Integer;
    FPageColor: TColor;
    FShowTabs, FShowPageBorder: Boolean;
    FSyncing, FChanging: Boolean;
    FThemeBinding: TModernControlTheme;
    FOnChanging: TModernTabChangingEvent;
    FOnChange: TNotifyEvent;
    function GetPageCount: Integer;
    function GetPage(Index: Integer): TModernTabSheet;
    function GetActivePageIndex: Integer;
    procedure SetActivePageIndex(Value: Integer);
    procedure SetActivePage(Value: TModernTabSheet);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure SetPageColor(Value: TColor);
    procedure UpdatePageColor(Sender: TObject);
    procedure SetShowTabs(Value: Boolean);
    procedure SetShowPageBorder(Value: Boolean);
    procedure InvalidatePages;
    function DesignTabAt(X, Y: Integer): Integer;
    procedure CMDesignHitTest(var Message: TLMMouse); message CM_DESIGNHITTEST;
    procedure SetStripSize(Value: Integer);
    procedure UpdateStripBounds;
    procedure SyncPages;
    function PageAtTab(Index: Integer): TModernTabSheet;
    procedure StripChange(Sender: TObject);
    function GetStyle: TModernTabStyle;
    procedure SetStyle(Value: TModernTabStyle);
    function GetTabPosition: TModernTabPosition;
    procedure SetTabPosition(Value: TModernTabPosition);
    function GetTabSizing: TModernTabSizing;
    procedure SetTabSizing(Value: TModernTabSizing);
    function GetRoundedCorners: Boolean;
    procedure SetRoundedCorners(Value: Boolean);
    function GetTabDividers: Boolean;
    procedure SetTabDividers(Value: Boolean);
    function GetTabWidth: Integer;
    procedure SetTabWidth(Value: Integer);
    function GetMinTabWidth: Integer;
    procedure SetMinTabWidth(Value: Integer);
    function GetMaxTabWidth: Integer;
    procedure SetMaxTabWidth(Value: Integer);
    function GetTabSpacing: Integer;
    procedure SetTabSpacing(Value: Integer);
    function GetTabPadding: Integer;
    procedure SetTabPadding(Value: Integer);
    function GetCornerRadius: Integer;
    procedure SetCornerRadius(Value: Integer);
    function GetAccentColor: TColor;
    procedure SetAccentColor(Value: TColor);
    function GetTrackColor: TColor;
    procedure SetTrackColor(Value: TColor);
    function GetSelectedColor: TColor;
    procedure SetSelectedColor(Value: TColor);
    function GetLineColor: TColor;
    procedure SetLineColor(Value: TColor);
    function GetSelectedTextColor: TColor;
    procedure SetSelectedTextColor(Value: TColor);
    function GetHoverColor: TColor;
    procedure SetHoverColor(Value: TColor);
    function GetHoverTextColor: TColor;
    procedure SetHoverTextColor(Value: TColor);
    function GetImages: TCustomImageList;
    procedure SetImages(Value: TCustomImageList);
    function GetImagesWidth: Integer;
    procedure SetImagesWidth(Value: Integer);
  protected
    procedure Loaded; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure FontChanged(Sender: TObject); override;
    procedure DoAutoAdjustLayout(const AMode: TLayoutAdjustmentPolicy;
      const AXProportion, AYProportion: Double); override;
    function ChildClassAllowed(ChildClass: TClass): Boolean; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure InsertControl(AControl: TControl; Index: Integer); override;
    procedure RemoveControl(AControl: TControl); override;
    procedure ShowControl(AControl: TControl); override;
    function AddTabSheet: TModernTabSheet;
    function IndexOfPage(Page: TModernTabSheet): Integer;
    property PageCount: Integer read GetPageCount;
    property Pages[Index: Integer]: TModernTabSheet read GetPage;
    property ActivePage: TModernTabSheet read FActivePage write SetActivePage;
  published
    property ActivePageIndex: Integer read GetActivePageIndex write SetActivePageIndex default -1;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property PageColor: TColor read FPageColor write SetPageColor default clDefault;
    property ShowPageBorder: Boolean read FShowPageBorder write SetShowPageBorder default False;
    property ShowTabs: Boolean read FShowTabs write SetShowTabs default True;
    property StripSize: Integer read FStripSize write SetStripSize default 32;
    property Style: TModernTabStyle read GetStyle write SetStyle default mtsBorder;
    property TabPosition: TModernTabPosition read GetTabPosition write SetTabPosition default mtpTop;
    property TabSizing: TModernTabSizing read GetTabSizing write SetTabSizing default mtsEqual;
    property RoundedCorners: Boolean read GetRoundedCorners write SetRoundedCorners default True;
    property TabDividers: Boolean read GetTabDividers write SetTabDividers default False;
    property TabWidth: Integer read GetTabWidth write SetTabWidth default 0;
    property MinTabWidth: Integer read GetMinTabWidth write SetMinTabWidth default 88;
    property MaxTabWidth: Integer read GetMaxTabWidth write SetMaxTabWidth default 0;
    property TabSpacing: Integer read GetTabSpacing write SetTabSpacing default 0;
    property TabPadding: Integer read GetTabPadding write SetTabPadding default 8;
    property CornerRadius: Integer read GetCornerRadius write SetCornerRadius default 4;
    property AccentColor: TColor read GetAccentColor write SetAccentColor default clHighlight;
    property TrackColor: TColor read GetTrackColor write SetTrackColor default clBtnFace;
    property SelectedColor: TColor read GetSelectedColor write SetSelectedColor default clWindow;
    property LineColor: TColor read GetLineColor write SetLineColor default clBtnShadow;
    property SelectedTextColor: TColor read GetSelectedTextColor write SetSelectedTextColor default clDefault;
    property HoverColor: TColor read GetHoverColor write SetHoverColor default clNone;
    property HoverTextColor: TColor read GetHoverTextColor write SetHoverTextColor default clDefault;
    property Images: TCustomImageList read GetImages write SetImages;
    property ImagesWidth: Integer read GetImagesWidth write SetImagesWidth default 0;
    property Align;
    property Anchors;
    property BorderSpacing;
    property Constraints;
    property Enabled;
    property Font;
    property ParentFont;
    property TabOrder;
    property Visible;
    property OnChanging: TModernTabChangingEvent read FOnChanging write FOnChanging;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

implementation

uses
  LCLStrConsts, LCLType, Math, SysUtils, ModernComponentGuard, ModernButton;

type
  TPageTabStrip = class(TModernTabs)
  public
    function IndexAt(X, Y: Integer): Integer;
  end;

function TPageTabStrip.IndexAt(X, Y: Integer): Integer;
begin
  Result := TabAt(X, Y);
end;

constructor TModernTabSheet.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csAcceptsControls, csDesignFixedBounds,
    csNoDesignVisible, csNoFocus];
  FImageIndex := -1;
  FTabVisible := True;
  Align := alClient;
  FPageColor := clDefault;
  UpdateSurfaceColor;
  Visible := False;
end;

procedure TModernTabSheet.SetParent(NewParent: TWinControl);
begin
  inherited SetParent(NewParent);
  if not (csDestroying in ComponentState) then UpdateSurfaceColor;
end;

procedure TModernTabSheet.SetPageColor(Value: TColor);
begin
  if FPageColor = Value then Exit;
  FPageColor := Value;
  UpdateSurfaceColor;
end;

procedure TModernTabSheet.UpdateSurfaceColor;
var
  Surface: TColor;
  Index: Integer;
begin
  Surface := FPageColor;
  if Surface = clDefault then
  begin
    if PageControl <> nil then Surface := PageControl.Color
    else Surface := clWindow;
  end;
  if inherited Color = Surface then Exit;
  inherited Color := Surface;
  for Index := 0 to ControlCount - 1 do
    Controls[Index].Invalidate;
end;

function TModernTabSheet.GetPageControl: TModernPageControl;
begin
  if Parent is TModernPageControl then
    Result := TModernPageControl(Parent)
  else
    Result := nil;
end;

procedure TModernTabSheet.SetPageControl(Value: TModernPageControl);
begin
  Parent := Value;
end;

function TModernTabSheet.GetPageIndex: Integer;
begin
  if PageControl <> nil then
    Result := PageControl.IndexOfPage(Self)
  else
    Result := -1;
end;

procedure TModernTabSheet.SetPageIndex(Value: Integer);
var
  Host: TModernPageControl;
begin
  Host := PageControl;
  if (Host = nil) or (Value < 0) or (Value >= Host.PageCount) or
    (Value = PageIndex) then Exit;
  Host.SetControlIndex(Self, Host.GetControlIndex(Host.Pages[Value]));
  Host.SyncPages;
end;

procedure TModernTabSheet.UpdateTab;
begin
  if PageControl <> nil then
    PageControl.SyncPages;
end;

procedure TModernTabSheet.TextChanged;
begin
  inherited TextChanged;
  UpdateTab;
end;

procedure TModernTabSheet.SetVisible(Value: Boolean);
begin
  if PageControl <> nil then
    Value := PageControl.ActivePage = Self;
  if Value then
    ControlStyle := ControlStyle - [csNoDesignVisible]
  else
    ControlStyle := ControlStyle + [csNoDesignVisible];
  inherited SetVisible(Value);
end;

function TModernTabSheet.PageBorderWidth: Integer;
begin
  Result := 0;
  if (PageControl <> nil) and PageControl.ShowPageBorder then
    Result := Max(1, Scale96ToFont(1));
end;

procedure TModernTabSheet.AdjustClientRect(var ARect: TRect);
var
  Inset: Integer;
begin
  inherited AdjustClientRect(ARect);
  Inset := PageBorderWidth;
  ARect.Left := Min(ARect.Right, ARect.Left + Inset);
  ARect.Top := Min(ARect.Bottom, ARect.Top + Inset);
  ARect.Right := Max(ARect.Left, ARect.Right - Inset);
  ARect.Bottom := Max(ARect.Top, ARect.Bottom - Inset);
end;

procedure TModernTabSheet.Paint;
var
  Ink: TColor;
  Palette: TModernTheme;
  Stroke: Integer;
begin
  PaintModernSurface(Canvas, ClientRect, GetColorResolvingParent);
  inherited Paint;
  Stroke := PageBorderWidth;
  if Stroke = 0 then Exit;
  Ink := PageControl.LineColor;
  Palette := TModernControlTheme.PaletteOf(PageControl.FThemeBinding);
  if Palette <> nil then Ink := Palette.EffectiveDividerColor;
  DrawModernRoundedRect(Canvas, ClientRect, 0, Stroke, clNone, Ink);
end;

procedure TModernTabSheet.SetImageIndex(Value: TImageIndex);
begin
  if FImageIndex = Value then Exit;
  FImageIndex := Value;
  UpdateTab;
end;

procedure TModernTabSheet.SetTabVisible(Value: Boolean);
begin
  if FTabVisible = Value then Exit;
  FTabVisible := Value;
  UpdateTab;
end;

constructor TModernPageControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FLoadingIndex := -1;
  FStripSize := 32;
  FShowTabs := True;
  FPageColor := clDefault;
  UpdatePageColor(nil);
  SetInitialBounds(0, 0, 320, 200);
  FStrip := TPageTabStrip.Create(Self);
  FStrip.ControlStyle := FStrip.ControlStyle + [csNoDesignVisible, csNoDesignSelectable];
  FStrip.Options := [mtoKeyboardTabSwitch, mtoDoChangeOnSetIndex];
  FStrip.OnChange := @StripChange;
  FStrip.Parent := Self;
  UpdateStripBounds;
end;

function TModernPageControl.ChildClassAllowed(ChildClass: TClass): Boolean;
begin
  Result := (ChildClass <> nil) and
    (ChildClass.InheritsFrom(TModernTabSheet) or
      ((ChildClass = TPageTabStrip) and (FStrip <> nil) and (FStrip.Parent = nil)));
end;

function TModernPageControl.DesignTabAt(X, Y: Integer): Integer;
begin
  Result := -1;
  if (FStrip <> nil) and FStrip.Visible and PtInRect(FStrip.BoundsRect, Point(X, Y)) then
    Result := TPageTabStrip(FStrip).IndexAt(X - FStrip.Left, Y - FStrip.Top);
end;

procedure TModernPageControl.CMDesignHitTest(var Message: TLMMouse);
begin
  Message.Result := 0;
  // Let the IDE handle mouse-up so it can clear its selection gesture.
  if (Message.Keys and (MK_LBUTTON or MK_RBUTTON or MK_MBUTTON)) <> MK_LBUTTON then
    FDesignTabPressed := False
  else
    Message.Result := Ord(FDesignTabPressed or
      (DesignTabAt(Message.XPos, Message.YPos) >= 0));
end;

procedure TModernPageControl.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  if (csDesigning in ComponentState) and (Button = mbLeft) then
  begin
    Index := DesignTabAt(X, Y);
    if Index >= 0 then
    begin
      FDesignTabPressed := True;
      ActivePage := PageAtTab(Index);
      Exit;
    end;
  end;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TModernPageControl.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  Index: Integer;
begin
  for Index := 0 to PageCount - 1 do
    if Pages[Index].Owner = Root then
      Proc(Pages[Index]);
end;

procedure TModernPageControl.InsertControl(AControl: TControl; Index: Integer);
begin
  if (AControl <> FStrip) and not (AControl is TModernTabSheet) then
    raise EInvalidOperation.CreateFmt(rsControlClassCantContainChildClass,
      [ClassName, AControl.ClassName]);
  inherited InsertControl(AControl, Index);
  if AControl is TModernTabSheet then SyncPages;
end;

procedure TModernPageControl.RemoveControl(AControl: TControl);
begin
  if AControl = FActivePage then FActivePage := nil;
  if AControl = FStrip then FStrip := nil;
  inherited RemoveControl(AControl);
  if AControl is TModernTabSheet then SyncPages;
end;

procedure TModernPageControl.ShowControl(AControl: TControl);
begin
  if (AControl is TModernTabSheet) and not FSyncing and
    not (csLoading in ComponentState) then
    ActivePage := TModernTabSheet(AControl);
  inherited ShowControl(AControl);
end;

function TModernPageControl.GetPageCount: Integer;
begin
  Result := ControlCount;
  if (FStrip <> nil) and (FStrip.Parent = Self) then Dec(Result);
end;

function TModernPageControl.GetPage(Index: Integer): TModernTabSheet;
var
  ControlIndex: Integer;
begin
  if Index >= 0 then
    for ControlIndex := 0 to ControlCount - 1 do
      if Controls[ControlIndex] is TModernTabSheet then
      begin
        if Index = 0 then Exit(TModernTabSheet(Controls[ControlIndex]));
        Dec(Index);
      end;
  Result := nil;
end;

function TModernPageControl.IndexOfPage(Page: TModernTabSheet): Integer;
var
  Index: Integer;
begin
  for Index := 0 to PageCount - 1 do
    if Pages[Index] = Page then Exit(Index);
  Result := -1;
end;

function TModernPageControl.AddTabSheet: TModernTabSheet;
var
  SheetOwner: TComponent;
begin
  SheetOwner := Owner;
  if SheetOwner = nil then SheetOwner := Self;
  Result := TModernTabSheet.Create(SheetOwner);
  try
    Result.PageControl := Self;
  except
    Result.Free;
    raise;
  end;
end;

function TModernPageControl.GetActivePageIndex: Integer;
begin
  Result := IndexOfPage(FActivePage);
end;

procedure TModernPageControl.SetActivePageIndex(Value: Integer);
begin
  if csLoading in ComponentState then
    FLoadingIndex := Value
  else if (Value >= 0) and (Value < PageCount) then
    ActivePage := Pages[Value];
end;

procedure TModernPageControl.SetActivePage(Value: TModernTabSheet);
var
  HostGuard, PageGuard: TModernComponentGuard;
  AllowChange: Boolean;
begin
  if FSyncing or FChanging or (Value = nil) or (Value = FActivePage) or
    (Value.PageControl <> Self) or not Value.TabVisible then Exit;
  HostGuard := TModernComponentGuard.Create(Self);
  PageGuard := TModernComponentGuard.Create(Value);
  FChanging := True;
  try
    AllowChange := True;
    if Assigned(FOnChanging) and not (csDesigning in ComponentState) then
      FOnChanging(Self, ActivePageIndex, Value.PageIndex, AllowChange);
    if (HostGuard.Target = nil) or (PageGuard.Target = nil) or not AllowChange or
      (Value.PageControl <> Self) or not Value.TabVisible then Exit;
    FActivePage := Value;
    SyncPages;
    if (HostGuard.Target <> nil) and Assigned(FOnChange) and
      not (csDesigning in ComponentState) then
      FOnChange(Self);
  finally
    if HostGuard.Target <> nil then FChanging := False;
    PageGuard.Free;
    HostGuard.Free;
  end;
end;

function TModernPageControl.PageAtTab(Index: Integer): TModernTabSheet;
var
  PageIndex: Integer;
begin
  for PageIndex := 0 to PageCount - 1 do
  begin
    Result := Pages[PageIndex];
    if not Result.TabVisible then Continue;
    if Index = 0 then Exit;
    Dec(Index);
  end;
  Result := nil;
end;

procedure TModernPageControl.StripChange(Sender: TObject);
var
  Guard: TModernComponentGuard;
begin
  if FSyncing then Exit;
  Guard := TModernComponentGuard.Create(Self);
  try
    try
      ActivePage := PageAtTab(FStrip.TabIndex);
    finally
      // Restore the highlight when a callback aborts the selection.
      if Guard.Target <> nil then SyncPages;
    end;
  finally
    Guard.Free;
  end;
end;

procedure TModernPageControl.SyncPages;
var
  Index, TabIndex, ActiveTab: Integer;
  Page: TModernTabSheet;
  Tab: TModernTab;
begin
  if FSyncing or (FStrip = nil) or
    (ComponentState * [csLoading, csDestroying] <> []) then Exit;
  FSyncing := True;
  DisableAutoSizing;
  try
    if (FActivePage = nil) or not FActivePage.TabVisible then
      FActivePage := PageAtTab(0);
    TabIndex := 0;
    ActiveTab := -1;
    FStrip.Tabs.BeginUpdate;
    try
      for Index := 0 to PageCount - 1 do
      begin
        Page := Pages[Index];
        Page.Visible := Page = FActivePage;
        if not Page.TabVisible then Continue;
        if TabIndex < FStrip.Tabs.Count then
          Tab := FStrip.Tabs[TabIndex]
        else
          Tab := FStrip.Tabs.Add;
        Tab.Caption := Page.Caption;
        Tab.ImageIndex := Page.ImageIndex;
        if Page = FActivePage then ActiveTab := TabIndex;
        Inc(TabIndex);
      end;
      while FStrip.Tabs.Count > TabIndex do
        FStrip.Tabs.Delete(FStrip.Tabs.Count - 1);
    finally
      FStrip.Tabs.EndUpdate;
    end;
    FStrip.TabIndex := ActiveTab;
    FStrip.Visible := FShowTabs and (TabIndex > 0);
  finally
    try
      EnableAutoSizing;
    finally
      FSyncing := False;
    end;
  end;
end;

procedure TModernPageControl.Loaded;
begin
  inherited Loaded;
  FActivePage := Pages[FLoadingIndex];
  SyncPages;
  UpdateStripBounds;
end;

function TModernPageControl.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernPageControl.SetThemeManager(Value: TModernThemeManager);
begin
  FStrip.ThemeManager := Value;
  TModernControlTheme.Bind(Self, FThemeBinding, Value, @UpdatePageColor);
end;

procedure TModernPageControl.SetPageColor(Value: TColor);
begin
  if FPageColor = Value then Exit;
  FPageColor := Value;
  UpdatePageColor(nil);
end;

procedure TModernPageControl.UpdatePageColor(Sender: TObject);
var
  Index: Integer;
  Palette: TModernTheme;
begin
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if FPageColor <> clDefault then
    Color := FPageColor
  else if Palette <> nil then
    Color := Palette.WindowColor
  else
    Color := clWindow;
  for Index := 0 to PageCount - 1 do
    Pages[Index].UpdateSurfaceColor;
  InvalidatePages;
end;

procedure TModernPageControl.InvalidatePages;
var
  Index: Integer;
begin
  for Index := 0 to PageCount - 1 do
    Pages[Index].Invalidate;
end;

procedure TModernPageControl.SetShowPageBorder(Value: Boolean);
var
  Index: Integer;
begin
  if FShowPageBorder = Value then Exit;
  FShowPageBorder := Value;
  for Index := 0 to PageCount - 1 do
    Pages[Index].DoAdjustClientRectChange;
  InvalidatePages;
end;

procedure TModernPageControl.SetShowTabs(Value: Boolean);
begin
  if FShowTabs = Value then Exit;
  FShowTabs := Value;
  SyncPages;
end;

procedure TModernPageControl.SetStripSize(Value: Integer);
begin
  Value := EnsureRange(Value, 1, 4096);
  if FStripSize = Value then Exit;
  FStripSize := Value;
  UpdateStripBounds;
end;

procedure TModernPageControl.UpdateStripBounds;
var
  Size: Integer;
begin
  if FStrip = nil then Exit;
  Size := Max(Scale96ToFont(FStripSize), Abs(Font.Height) + Scale96ToFont(8));
  DisableAutoSizing;
  try
    case FStrip.TabPosition of
      mtpTop, mtpBottom:
        begin
          if FStrip.TabPosition = mtpTop then FStrip.Align := alTop
          else FStrip.Align := alBottom;
          FStrip.Height := Size;
        end;
      mtpLeft, mtpRight:
        begin
          if FStrip.TabPosition = mtpLeft then FStrip.Align := alLeft
          else FStrip.Align := alRight;
          FStrip.Width := Size;
        end;
    end;
  finally
    EnableAutoSizing;
  end;
end;

procedure TModernPageControl.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  UpdateStripBounds;
end;

procedure TModernPageControl.DoAutoAdjustLayout(const AMode: TLayoutAdjustmentPolicy;
  const AXProportion, AYProportion: Double);
begin
  inherited DoAutoAdjustLayout(AMode, AXProportion, AYProportion);
  UpdateStripBounds;
end;

function TModernPageControl.GetStyle: TModernTabStyle;
begin
  Result := FStrip.Style;
end;

procedure TModernPageControl.SetStyle(Value: TModernTabStyle);
begin
  FStrip.Style := Value;
end;

function TModernPageControl.GetTabPosition: TModernTabPosition;
begin
  Result := FStrip.TabPosition;
end;

procedure TModernPageControl.SetTabPosition(Value: TModernTabPosition);
begin
  FStrip.TabPosition := Value;
  UpdateStripBounds;
end;

function TModernPageControl.GetTabSizing: TModernTabSizing;
begin
  Result := FStrip.TabSizing;
end;

procedure TModernPageControl.SetTabSizing(Value: TModernTabSizing);
begin
  FStrip.TabSizing := Value;
end;

function TModernPageControl.GetRoundedCorners: Boolean;
begin
  Result := FStrip.RoundedCorners;
end;

procedure TModernPageControl.SetRoundedCorners(Value: Boolean);
begin
  FStrip.RoundedCorners := Value;
end;

function TModernPageControl.GetTabDividers: Boolean;
begin
  Result := FStrip.TabDividers;
end;

procedure TModernPageControl.SetTabDividers(Value: Boolean);
begin
  FStrip.TabDividers := Value;
end;

function TModernPageControl.GetTabWidth: Integer;
begin
  Result := FStrip.TabWidth;
end;

procedure TModernPageControl.SetTabWidth(Value: Integer);
begin
  FStrip.TabWidth := Value;
end;

function TModernPageControl.GetMinTabWidth: Integer;
begin
  Result := FStrip.MinTabWidth;
end;

procedure TModernPageControl.SetMinTabWidth(Value: Integer);
begin
  FStrip.MinTabWidth := Value;
end;

function TModernPageControl.GetMaxTabWidth: Integer;
begin
  Result := FStrip.MaxTabWidth;
end;

procedure TModernPageControl.SetMaxTabWidth(Value: Integer);
begin
  FStrip.MaxTabWidth := Value;
end;

function TModernPageControl.GetTabSpacing: Integer;
begin
  Result := FStrip.TabSpacing;
end;

procedure TModernPageControl.SetTabSpacing(Value: Integer);
begin
  FStrip.TabSpacing := Value;
end;

function TModernPageControl.GetTabPadding: Integer;
begin
  Result := FStrip.TabPadding;
end;

procedure TModernPageControl.SetTabPadding(Value: Integer);
begin
  FStrip.TabPadding := Value;
end;

function TModernPageControl.GetCornerRadius: Integer;
begin
  Result := FStrip.CornerRadius;
end;

procedure TModernPageControl.SetCornerRadius(Value: Integer);
begin
  FStrip.CornerRadius := Value;
end;

function TModernPageControl.GetAccentColor: TColor;
begin
  Result := FStrip.AccentColor;
end;

procedure TModernPageControl.SetAccentColor(Value: TColor);
begin
  FStrip.AccentColor := Value;
end;

function TModernPageControl.GetTrackColor: TColor;
begin
  Result := FStrip.TrackColor;
end;

procedure TModernPageControl.SetTrackColor(Value: TColor);
begin
  FStrip.TrackColor := Value;
end;

function TModernPageControl.GetSelectedColor: TColor;
begin
  Result := FStrip.SelectedColor;
end;

procedure TModernPageControl.SetSelectedColor(Value: TColor);
begin
  FStrip.SelectedColor := Value;
end;

function TModernPageControl.GetLineColor: TColor;
begin
  Result := FStrip.LineColor;
end;

procedure TModernPageControl.SetLineColor(Value: TColor);
begin
  FStrip.LineColor := Value;
  InvalidatePages;
end;

function TModernPageControl.GetSelectedTextColor: TColor;
begin
  Result := FStrip.SelectedTextColor;
end;

procedure TModernPageControl.SetSelectedTextColor(Value: TColor);
begin
  FStrip.SelectedTextColor := Value;
end;

function TModernPageControl.GetHoverColor: TColor;
begin
  Result := FStrip.HoverColor;
end;

procedure TModernPageControl.SetHoverColor(Value: TColor);
begin
  FStrip.HoverColor := Value;
end;

function TModernPageControl.GetHoverTextColor: TColor;
begin
  Result := FStrip.HoverTextColor;
end;

procedure TModernPageControl.SetHoverTextColor(Value: TColor);
begin
  FStrip.HoverTextColor := Value;
end;

function TModernPageControl.GetImages: TCustomImageList;
begin
  Result := FStrip.Images;
end;

procedure TModernPageControl.SetImages(Value: TCustomImageList);
begin
  FStrip.Images := Value;
end;

function TModernPageControl.GetImagesWidth: Integer;
begin
  Result := FStrip.ImagesWidth;
end;

procedure TModernPageControl.SetImagesWidth(Value: Integer);
begin
  FStrip.ImagesWidth := Value;
end;

initialization
  RegisterClasses([TModernPageControl, TModernTabSheet]);

end.
