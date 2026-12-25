unit ModernNavDrawer;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Controls, Graphics, ImgList, Forms, LMessages, Menus,
  ModernThemeManager, ModernBadge, ModernButton, ModernAvatar, ModernPopupMenu, ModernEdit;

type
  TModernNavDrawer = class;
  TModernNavPart = class;
  TModernNavOverflowMode = (nomMenu, nomScroll);

  TModernNavBadge = class(TPersistent)
  private
    FOwner: TPersistent;
    FVisible: Boolean;
    FCaption: string;
    FTone: TModernBadgeTone;
    FOnChange: TNotifyEvent;
    procedure SetVisible(Value: Boolean);
    procedure SetCaption(const Value: string);
    procedure SetTone(Value: TModernBadgeTone);
    procedure Changed;
  protected
    function GetOwner: TPersistent; override;
  public
    constructor Create(AOwner: TPersistent);
    procedure Assign(Source: TPersistent); override;
  published
    property Visible: Boolean read FVisible write SetVisible default False;
    property Caption: string read FCaption write SetCaption;
    property Tone: TModernBadgeTone read FTone write SetTone default mbtNeutral;
  end;

  TModernNavAvatar = class(TModernAvatar)
  private
    FDrawer: TModernNavDrawer;
    FPart: TModernNavPart;
    procedure CMHitTest(var Message: TLMessage); message CM_HITTEST;
  protected
    procedure DefineProperties(Filer: TFiler); override;
    function GetOwner: TPersistent; override;
    procedure VisibleChanged; override;
  public
    procedure Invalidate; override;
  published
    property Left stored False;
    property Top stored False;
    property Width stored False;
    property Height stored False;
  end;

  TModernNavActionButton = class(TModernButton)
  private
    FLegacyAvatar: TPicture;
    FPainting: Boolean;
    function GetLegacyAvatar: TPicture;
    procedure ReadLegacyTitle(Reader: TReader);
    procedure ReadLegacySubtitle(Reader: TReader);
    function StoreImages: Boolean;
    function StoreThemeManager: Boolean;
    procedure ConvertLegacyAvatar;
  protected
    procedure DefineProperties(Filer: TFiler); override;
    function RealGetText: TCaption; override;
    procedure Paint; override;
    procedure FontChanged(Sender: TObject); override;
    procedure VisibleChanged; override;
  public
    destructor Destroy; override;
    procedure Click; override;
  published
    property Visible default False;
    property Tone default mbtPrimary;
    property Images stored StoreImages;
    property ThemeManager stored StoreThemeManager;
    property Left stored False;
    property Top stored False;
    property Width stored False;
    property Height stored False;
    property Avatar: TPicture read GetLegacyAvatar stored False;
  end;

  TModernNavPart = class(TPersistent)
  private
    FDrawer: TModernNavDrawer;
    FVisible: Boolean;
    FTitle, FSubtitle: string;
    FAvatar: TModernNavAvatar;
    FImageIndex: TImageIndex;
    FBadge: TModernNavBadge;
    function GetAvatar: TModernNavAvatar;
    procedure SetVisible(Value: Boolean);
    procedure SetText(Index: Integer; const Value: string);
    procedure SetImageIndex(Value: TImageIndex);
    procedure SetBadge(Value: TModernNavBadge);
    procedure PartChanged(Sender: TObject);
  protected
    function GetOwner: TPersistent; override;
  public
    constructor Create(ADrawer: TModernNavDrawer);
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    property Drawer: TModernNavDrawer read FDrawer;
  published
    property Visible: Boolean read FVisible write SetVisible default False;
    property Title: string index 0 read FTitle write SetText;
    property Subtitle: string index 1 read FSubtitle write SetText;
    property Avatar: TModernNavAvatar read GetAvatar;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property Badge: TModernNavBadge read FBadge write SetBadge;
  end;

  TModernNavMenuPart = class(TModernNavPart)
  private
    FDropDownMenu: TPopupMenu;
    procedure SetDropDownMenu(Value: TPopupMenu);
  public
    procedure Assign(Source: TPersistent); override;
  published
    property DropDownMenu: TPopupMenu read FDropDownMenu write SetDropDownMenu;
  end;

  TModernNavItem = class(TCollectionItem)
  private
    FCaption: string;
    FShortCaption: string;
    FSection: string;
    FBadge: TModernNavBadge;
    FEnabled: Boolean;
    FImageIndex: TImageIndex;
    procedure SetSection(const Value: string);
    procedure SetBadge(Value: TModernNavBadge);
    procedure BadgeChanged(Sender: TObject);
    procedure SetCaption(const Value: string);
    procedure SetShortCaption(const Value: string);
    procedure SetEnabled(Value: Boolean);
    procedure SetImageIndex(Value: TImageIndex);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property Section: string read FSection write SetSection;
    property Badge: TModernNavBadge read FBadge write SetBadge;
    property ShortCaption: string read FShortCaption write SetShortCaption;
    property Enabled: Boolean read FEnabled write SetEnabled default True;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
  end;

  TModernNavItems = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TModernNavItem;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    function Add: TModernNavItem;
    property Items[Index: Integer]: TModernNavItem read GetItem; default;
  end;

  TModernNavNavigateEvent = procedure(Sender: TObject; Index: Integer) of object;

  TModernNavDrawer = class(TCustomControl)
  private
    FItems: TModernNavItems;
    FOverflowMode: TModernNavOverflowMode;
    FOverflowMenu: TModernPopupMenu;
    FImages: TCustomImageList;
    FImageLink: TChangeLink;
    FThemeBinding: TModernControlTheme;
    FSelectedId, FLoadedIndex, FFocusIndex, FHotIndex, FPressedIndex: Integer;
    FFirstVisible, FExpandedWidth, FCollapsedWidth: Integer;
    FHeaderSpacing, FFooterSpacing: Integer;
    FPadding: TModernEditPadding;
    FCollapsed, FAllowCollapse, FShowBorder: Boolean;
    FParts: array[0..2] of TModernNavPart;
    FActionButton: TModernNavActionButton;
    FUpdatingChildren: Boolean;
    FOnHeaderClick, FOnActionClick, FOnFooterClick: TNotifyEvent;
    FTitle: string;
    FOnNavigate: TModernNavNavigateEvent;
    FStateFonts: array[0..1] of TFont;
    FParentStateFont: array[0..1] of Boolean;
    FScalingStateFonts: Boolean;
    FSelectionColor, FSelectionTextColor: TColor;
    procedure SetPart(Index: Integer; Value: TModernNavPart);
    function GetMenuPart(Index: Integer): TModernNavMenuPart;
    procedure SetMenuPart(Index: Integer; Value: TModernNavMenuPart);
    procedure ActivateMenuPart(Target: Integer; Menu: TPopupMenu; const OnPartClick: TNotifyEvent);
    procedure SetAllowCollapse(Value: Boolean);
    procedure SetShowBorder(Value: Boolean);
    procedure SetPadding(Value: TModernEditPadding);
    procedure PaddingChanged(Sender: TObject);
    function ContentBounds: TRect;
    procedure SetHeaderSpacing(Value: Integer);
    procedure SetFooterSpacing(Value: Integer);
    function HasImage(Value: TImageIndex): Boolean;
    function HasAvatar(Part: TModernNavPart): Boolean;
    function AvatarBounds(Part: TModernNavPart; const Row: TRect): TRect;
    procedure UpdateEmbeddedLayout;
    function PartHeight(Index: Integer): Integer;
    function FixedBounds(Target: Integer): TRect;
    function ItemsBounds: TRect;
    procedure SetOverflowMode(Value: TModernNavOverflowMode);
    function ItemLimit(out MoreBounds: TRect): Integer;
    procedure ShowOverflowMenu;
    procedure OverflowItemClick(Sender: TObject);
    function SectionHeight(Index: Integer): Integer;
    function ItemBounds(Index: Integer; var Y: Integer): TRect;
    function CanActivate(Target: Integer): Boolean;
    procedure Activate(Target: Integer);
    procedure MoveFocus(Start, Step: Integer);
    procedure LayoutChanged;
    function GetStateFont(Index: Integer): TFont;
    procedure SetStateFont(Index: Integer; Value: TFont);
    function GetParentStateFont(Index: Integer): Boolean;
    procedure SetParentStateFont(Index: Integer; Value: Boolean);
    function StoreStateFont(Index: Integer): Boolean;
    procedure StateFontChanged(Sender: TObject);
    procedure SetSelectionColor(Value: TColor);
    procedure SetSelectionTextColor(Value: TColor);
    procedure SetItems(Value: TModernNavItems);
    procedure ItemsChanged;
    procedure SetImages(Value: TCustomImageList);
    procedure ImagesChanged(Sender: TObject);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    function GetSelectedIndex: Integer;
    procedure SetSelectedIndex(Value: Integer);
    procedure SetTitle(const Value: string);
    procedure SetCollapsed(Value: Boolean);
    procedure SetExpandedWidth(Value: Integer);
    procedure SetCollapsedWidth(Value: Integer);
    procedure ApplyWidth;
    function ScaleMetric(Value: Integer): Integer;
    function ImageResolution: TScaledImageListResolution;
    function RowHeight: Integer;
    function LastFirstVisible(const Viewport: TRect): Integer;
    procedure ScrollTo(Value: Integer);
    procedure Reveal(Index: Integer);
    function HitTest(X, Y: Integer; out Bounds: TRect): Integer;
    function CanNavigate(Index: Integer): Boolean;
    procedure Navigate(Index: Integer);
    procedure CMHintShow(var Message: TCMHintShow); message CM_HINTSHOW;
    procedure CMFontChanged(var Message: TLMessage); message CM_FONTCHANGED;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure Resize; override;
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double); override;
  published
    property Align;
    property Anchors;
    property BorderSpacing;
    property Color;
    property Constraints;
    property Enabled;
    property Font;
    property Hint;
    property ParentColor;
    property ParentFont;
    property ShowHint default True;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property Title: string read FTitle write SetTitle nodefault;
    property TitleFont: TFont index 0 read GetStateFont write SetStateFont stored StoreStateFont;
    property SelectedFont: TFont index 1 read GetStateFont write SetStateFont stored StoreStateFont;
    property ParentTitleFont: Boolean index 0 read GetParentStateFont write SetParentStateFont default True;
    property ParentSelectedFont: Boolean index 1 read GetParentStateFont write SetParentStateFont default True;
    property SelectionColor: TColor read FSelectionColor write SetSelectionColor default clHighlight;
    property SelectionTextColor: TColor read FSelectionTextColor write SetSelectionTextColor default clHighlightText;
    property Items: TModernNavItems read FItems write SetItems;
    property OverflowMode: TModernNavOverflowMode read FOverflowMode write SetOverflowMode default nomMenu;
    property Images: TCustomImageList read FImages write SetImages;
    property SelectedIndex: Integer read GetSelectedIndex write SetSelectedIndex default -1;
    property ExpandedWidth: Integer read FExpandedWidth write SetExpandedWidth default 240;
    property CollapsedWidth: Integer read FCollapsedWidth write SetCollapsedWidth default 64;
    property AllowCollapse: Boolean read FAllowCollapse write SetAllowCollapse default True;
    property ShowBorder: Boolean read FShowBorder write SetShowBorder default True;
    property Padding: TModernEditPadding read FPadding write SetPadding;
    property HeaderSpacing: Integer read FHeaderSpacing write SetHeaderSpacing default 4;
    property FooterSpacing: Integer read FFooterSpacing write SetFooterSpacing default 4;
    property Header: TModernNavMenuPart index 0 read GetMenuPart write SetMenuPart;
    property ActionButton: TModernNavActionButton read FActionButton;
    property Footer: TModernNavMenuPart index 2 read GetMenuPart write SetMenuPart;
    property OnHeaderClick: TNotifyEvent read FOnHeaderClick write FOnHeaderClick;
    property OnActionClick: TNotifyEvent read FOnActionClick write FOnActionClick;
    property OnFooterClick: TNotifyEvent read FOnFooterClick write FOnFooterClick;
    property Collapsed: Boolean read FCollapsed write SetCollapsed default False;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnNavigate: TModernNavNavigateEvent read FOnNavigate write FOnNavigate;
    property OnChangeBounds;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnUTF8KeyPress;
    property OnResize;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
  end;

implementation

uses
  Math, LCLType, LCLIntf, LazUTF8;

const
  NoTarget     = -4;
  ToggleTarget = -3;
  HeaderTarget = -2;
  ActionTarget = -1;
  FooterTarget = -5;
  MoreTarget   = -6;
  ActionGap    = 8;

resourcestring
  SNavigation = 'Navigation';
  SMoreDestinations = 'More destinations';
  SExpandNavigation = 'Expand navigation';
  SCollapseNavigation = 'Collapse navigation';

constructor TModernNavBadge.Create(AOwner: TPersistent);
begin
  inherited Create;
  FOwner := AOwner;
end;

function TModernNavBadge.GetOwner: TPersistent;
begin
  Result := FOwner;
end;

procedure TModernNavBadge.Assign(Source: TPersistent);
begin
  if Source is TModernNavBadge then
  begin
    FVisible := TModernNavBadge(Source).Visible;
    FCaption := TModernNavBadge(Source).Caption;
    FTone := TModernNavBadge(Source).Tone;
    Changed;
  end
  else
    inherited Assign(Source);
end;

procedure TModernNavBadge.Changed;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernNavBadge.SetVisible(Value: Boolean);
begin
  if FVisible = Value then
    Exit;
  FVisible := Value;
  Changed;
end;

procedure TModernNavBadge.SetCaption(const Value: string);
begin
  if FCaption = Value then
    Exit;
  FCaption := Value;
  Changed;
end;

procedure TModernNavBadge.SetTone(Value: TModernBadgeTone);
begin
  if FTone = Value then
    Exit;
  FTone := Value;
  Changed;
end;

type
  TNavPictureAccess = class(TPicture);

procedure TModernNavAvatar.CMHitTest(var Message: TLMessage);
begin
  Message.Result := 0;
end;

procedure TModernNavAvatar.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  // Older forms stored a TPicture directly under Header.Avatar and Footer.Avatar.
  if Filer is TReader then
    TNavPictureAccess(Picture).DefineProperties(Filer);
end;

function TModernNavAvatar.GetOwner: TPersistent;
begin
  Result := FPart;
end;

procedure TModernNavAvatar.Invalidate;
begin
  inherited Invalidate;
  if FDrawer <> nil then
    FDrawer.LayoutChanged;
end;

procedure TModernNavAvatar.VisibleChanged;
begin
  inherited VisibleChanged;
  if FDrawer <> nil then
    FDrawer.LayoutChanged;
end;

function TModernNavActionButton.GetLegacyAvatar: TPicture;
begin
  if FLegacyAvatar = nil then
    FLegacyAvatar := TPicture.Create;
  Result := FLegacyAvatar;
end;

procedure TModernNavActionButton.ReadLegacyTitle(Reader: TReader);
begin
  Caption := Reader.ReadString;
end;

procedure TModernNavActionButton.ReadLegacySubtitle(Reader: TReader);
begin
  Hint := Reader.ReadString;
end;

procedure TModernNavActionButton.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  Filer.DefineProperty('Title', @ReadLegacyTitle, nil, False);
  Filer.DefineProperty('Subtitle', @ReadLegacySubtitle, nil, False);
end;

procedure TModernNavActionButton.ConvertLegacyAvatar;
begin
  if (FLegacyAvatar <> nil) and (FLegacyAvatar.Graphic <> nil) and Glyph.Empty then
    Glyph.Assign(FLegacyAvatar.Graphic);
  FreeAndNil(FLegacyAvatar);
end;

destructor TModernNavActionButton.Destroy;
begin
  FreeAndNil(FLegacyAvatar);
  inherited Destroy;
end;

function TModernNavActionButton.StoreImages: Boolean;
begin
  Result := (Images <> nil) and
    (not (Owner is TModernNavDrawer) or (Images <> TModernNavDrawer(Owner).Images));
end;

function TModernNavActionButton.StoreThemeManager: Boolean;
begin
  Result := (ThemeManager <> nil) and (not (Owner is TModernNavDrawer) or
    (ThemeManager <> TModernNavDrawer(Owner).ThemeManager));
end;

function TModernNavActionButton.RealGetText: TCaption;
begin
  Result := inherited RealGetText;
  if not FPainting or not (Owner is TModernNavDrawer) or
    not TModernNavDrawer(Owner).Collapsed then
    Exit;
  if not Glyph.Empty or ((Images <> nil) and (ImageIndex >= 0) and
    (ImageIndex < Images.Count)) then
    Result := ''
  else
    Result := UTF8Copy(Result, 1, 1);
end;

procedure TModernNavActionButton.Paint;
begin
  FPainting := True;
  try
    inherited Paint;
  finally
    FPainting := False;
  end;
end;

procedure TModernNavActionButton.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  if Owner is TModernNavDrawer then
    TModernNavDrawer(Owner).LayoutChanged;
end;

procedure TModernNavActionButton.VisibleChanged;
begin
  inherited VisibleChanged;
  if Owner is TModernNavDrawer then
    TModernNavDrawer(Owner).LayoutChanged;
end;

procedure TModernNavActionButton.Click;
var
  Drawer: TModernNavDrawer;
begin
  if (Owner is TModernNavDrawer) and not Assigned(OnClick) and (Action = nil) then
  begin
    Drawer := TModernNavDrawer(Owner);
    if Assigned(Drawer.FOnActionClick) then
    begin
      Drawer.FOnActionClick(Drawer);
      Exit;
    end;
  end;
  inherited Click;
end;

constructor TModernNavPart.Create(ADrawer: TModernNavDrawer);
begin
  inherited Create;
  FDrawer := ADrawer;
  FImageIndex := -1;
  // An ownerless subcomponent streams inline under its TPersistent part.
  FAvatar := TModernNavAvatar.Create(nil);
  FAvatar.FDrawer := ADrawer;
  FAvatar.FPart := Self;
  FAvatar.SetSubComponent(True);
  FAvatar.ControlStyle := FAvatar.ControlStyle + [csNoDesignSelectable];
  FAvatar.SetBounds(0, 0, 0, 0);
  FAvatar.Parent := ADrawer;
  if (ADrawer <> nil) and (csDesigning in ADrawer.ComponentState) then
    FAvatar.SetDesigning(True);
  FBadge := TModernNavBadge.Create(Self);
  FBadge.FOnChange := @PartChanged;
end;

destructor TModernNavPart.Destroy;
begin
  if FAvatar <> nil then
  begin
    FAvatar.FDrawer := nil;
    FAvatar.FPart := nil;
  end;
  FAvatar.Free;
  FBadge.Free;
  inherited Destroy;
end;

function TModernNavPart.GetOwner: TPersistent;
begin
  Result := FDrawer;
end;

function TModernNavPart.GetAvatar: TModernNavAvatar;
var
  Designing: Boolean;
begin
  Result := FAvatar;
  if Result = nil then
    Exit;
  Designing := (FDrawer <> nil) and (csDesigning in FDrawer.ComponentState);
  // Lazarus only expands component properties marked as designing. The avatar
  // remains ownerless so FPC streams its properties inline with the part.
  if Designing <> (csDesigning in Result.ComponentState) then
    Result.SetDesigning(Designing);
end;

procedure TModernNavPart.Assign(Source: TPersistent);
var
  Part: TModernNavPart;
begin
  if Source is TModernNavPart then
  begin
    Part := TModernNavPart(Source);
    if Part = Self then
      Exit;
    FVisible := Part.Visible;
    FTitle := Part.Title;
    FSubtitle := Part.Subtitle;
    FImageIndex := Part.ImageIndex;
    FAvatar.Picture.Assign(Part.Avatar.Picture);
    FAvatar.Initials := Part.Avatar.Initials;
    FAvatar.Shape := Part.Avatar.Shape;
    FAvatar.Presence := Part.Avatar.Presence;
    FAvatar.Visible := Part.Avatar.Visible;
    FAvatar.Color := Part.Avatar.Color;
    FAvatar.Font.Assign(Part.Avatar.Font);
    FAvatar.ParentFont := Part.Avatar.ParentFont;
    FAvatar.ThemeManager := Part.Avatar.ThemeManager;
    FBadge.Assign(Part.Badge);
  end
  else
    inherited Assign(Source);
end;

procedure TModernNavPart.PartChanged(Sender: TObject);
begin
  FDrawer.LayoutChanged;
end;

procedure TModernNavPart.SetVisible(Value: Boolean);
begin
  if FVisible = Value then
    Exit;
  FVisible := Value;
  PartChanged(Self);
end;

procedure TModernNavPart.SetText(Index: Integer; const Value: string);
begin
  if Index = 0 then
  begin
    if FTitle = Value then
      Exit;
    FTitle := Value;
  end
  else
  begin
    if FSubtitle = Value then
      Exit;
    FSubtitle := Value;
  end;
  PartChanged(Self);
end;

procedure TModernNavPart.SetImageIndex(Value: TImageIndex);
begin
  if FImageIndex = Value then
    Exit;
  FImageIndex := Value;
  PartChanged(Self);
end;

procedure TModernNavPart.SetBadge(Value: TModernNavBadge);
begin
  if (Value <> nil) and (Value <> FBadge) then
    FBadge.Assign(Value);
end;

procedure TModernNavMenuPart.Assign(Source: TPersistent);
begin
  inherited Assign(Source);
  if Source is TModernNavMenuPart then
    DropDownMenu := TModernNavMenuPart(Source).DropDownMenu;
end;

procedure TModernNavMenuPart.SetDropDownMenu(Value: TPopupMenu);
var
  Previous: TPopupMenu;
begin
  if FDropDownMenu = Value then
    Exit;
  Previous := FDropDownMenu;
  FDropDownMenu := Value;
  if (Previous <> nil) and (Previous <> FDrawer.Header.DropDownMenu) and
    (Previous <> FDrawer.Footer.DropDownMenu) then
    Previous.RemoveFreeNotification(FDrawer);
  if Value <> nil then
    Value.FreeNotification(FDrawer);
  PartChanged(Self);
end;

function SolidFillTextColor(Fill: TColor): TColor;
begin
  Fill := ColorToRGB(Fill);
  if 299 * Red(Fill) + 587 * Green(Fill) + 114 * Blue(Fill) >= 145000 then
    Result := clBlack
  else
    Result := clWhite;
end;

constructor TModernNavItem.Create(ACollection: TCollection);
begin
  FEnabled    := True;
  FImageIndex := -1;
  FBadge := TModernNavBadge.Create(Self);
  FBadge.FOnChange := @BadgeChanged;
  inherited Create(ACollection);
end;

destructor TModernNavItem.Destroy;
begin
  inherited Destroy;
  FBadge.Free;
end;

procedure TModernNavItem.BadgeChanged(Sender: TObject);
begin
  Changed(False);
end;

procedure TModernNavItem.SetBadge(Value: TModernNavBadge);
begin
  if (Value <> nil) and (Value <> FBadge) then
    FBadge.Assign(Value);
end;

procedure TModernNavItem.SetSection(const Value: string);
begin
  if FSection = Value then
    Exit;
  FSection := Value;
  Changed(False);
end;

procedure TModernNavItem.Assign(Source: TPersistent);
var
  Item: TModernNavItem;
begin
  if Source is TModernNavItem then
  begin
    Item     := TModernNavItem(Source);
    FCaption := Item.Caption;
    FShortCaption := Item.ShortCaption;
    FEnabled := Item.Enabled;
    FImageIndex := Item.ImageIndex;
    FSection := Item.Section;
    FBadge.Assign(Item.Badge);
  end
  else
    inherited Assign(Source);
end;

function TModernNavItem.GetDisplayName: string;
begin
  Result := Caption;
  if Result = '' then
    Result := inherited GetDisplayName;
end;

procedure TModernNavItem.SetCaption(const Value: string);
begin
  if FCaption = Value then
    Exit;
  FCaption := Value;
  Changed(False);
end;

procedure TModernNavItem.SetShortCaption(const Value: string);
begin
  if FShortCaption = Value then
    Exit;
  FShortCaption := Value;
  Changed(False);
end;

procedure TModernNavItem.SetEnabled(Value: Boolean);
begin
  if FEnabled = Value then
    Exit;
  FEnabled := Value;
  Changed(False);
end;

procedure TModernNavItem.SetImageIndex(Value: TImageIndex);
begin
  if FImageIndex = Value then
    Exit;
  FImageIndex := Value;
  Changed(False);
end;

function TModernNavItems.Add: TModernNavItem;
begin
  Result := TModernNavItem(inherited Add);
end;

function TModernNavItems.GetItem(Index: Integer): TModernNavItem;
begin
  Result := TModernNavItem(inherited Items[Index]);
end;

procedure TModernNavItems.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  TModernNavDrawer(GetOwner).ItemsChanged;
end;

class function TModernNavDrawer.GetControlClassDefaultSize: TSize;
begin
  Result := Size(240, 320);
end;

constructor TModernNavDrawer.Create(AOwner: TComponent);
var
  I: Integer;
begin
  inherited Create(AOwner);
  FSelectedId := -1;
  FLoadedIndex := -1;
  FFocusIndex := ToggleTarget;
  FHotIndex := NoTarget;
  FPressedIndex := NoTarget;
  FExpandedWidth := GetControlClassDefaultSize.CX;
  FCollapsedWidth := 64;
  FPadding := TModernEditPadding.Create(@PaddingChanged);
  FHeaderSpacing := 4;
  FFooterSpacing := 4;
  FTitle := SNavigation;
  FAllowCollapse := True;
  FShowBorder := True;
  FParts[0] := TModernNavMenuPart.Create(Self);
  FParts[2] := TModernNavMenuPart.Create(Self);
  FSelectionColor := clHighlight;
  FSelectionTextColor := clHighlightText;
  for I := Low(FStateFonts) to High(FStateFonts) do
  begin
    FParentStateFont[I] := True;
    FStateFonts[I]      := TFont.Create;
    FStateFonts[I].OnChange := @StateFontChanged;
  end;
  FItems     := TModernNavItems.Create(Self, TModernNavItem);
  FActionButton := TModernNavActionButton.Create(Self);
  FActionButton.SetSubComponent(True);
  FActionButton.ControlStyle := FActionButton.ControlStyle + [csNoDesignSelectable];
  FActionButton.Visible := False;
  FActionButton.Tone := mbtPrimary;
  FActionButton.Parent := Self;
  FImageLink := TChangeLink.Create;
  FImageLink.OnChange := @ImagesChanged;
  Color      := clWindow;
  TabStop    := True;
  ShowHint   := True;
  SetInitialBounds(0, 0, FExpandedWidth, GetControlClassDefaultSize.CY);
end;

destructor TModernNavDrawer.Destroy;
var
  I: Integer;
begin
  for I := Low(FStateFonts) to High(FStateFonts) do
    FreeAndNil(FStateFonts[I]);
  FreeAndNil(FOverflowMenu);
  FreeAndNil(FActionButton);
  SetImages(nil);
  FImageLink.Free;
  FreeAndNil(FItems);
  FreeAndNil(FPadding);
  for I := Low(FParts) to High(FParts) do
    FreeAndNil(FParts[I]);
  inherited Destroy;
end;

procedure TModernNavDrawer.Loaded;
begin
  inherited Loaded;
  FActionButton.ConvertLegacyAvatar;
  ApplyWidth;
  SetSelectedIndex(FLoadedIndex);
  LayoutChanged;
end;

procedure TModernNavDrawer.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  Control: TControl;
  I: Integer;
begin
  for I := 0 to ControlCount - 1 do
  begin
    Control := Controls[I];
    if (Control.Owner = Root) and (Control <> FActionButton) and
      (Control <> Header.Avatar) and (Control <> Footer.Avatar) then
      Proc(Control);
  end;
end;

procedure TModernNavDrawer.SetItems(Value: TModernNavItems);
begin
  if FItems <> Value then
    FItems.Assign(Value);
end;

procedure TModernNavDrawer.ItemsChanged;
begin
  if FItems = nil then
    Exit;
  if GetSelectedIndex = -1 then
    FSelectedId := -1;
  if FFocusIndex >= 0 then
    FFocusIndex := NoTarget;
  LayoutChanged;
end;

procedure TModernNavDrawer.SetImages(Value: TCustomImageList);
var
  Previous: TCustomImageList;
begin
  if FImages = Value then
    Exit;
  if FImages <> nil then
  begin
    FImages.UnRegisterChanges(FImageLink);
    FImages.RemoveFreeNotification(Self);
  end;
  Previous := FImages;
  FImages := Value;
  if FImages <> nil then
  begin
    FImages.FreeNotification(Self);
    FImages.RegisterChanges(FImageLink);
  end;
  if (FActionButton <> nil) and
    ((FActionButton.Images = nil) or (FActionButton.Images = Previous)) then
    FActionButton.Images := Value;
  ImagesChanged(Self);
end;

procedure TModernNavDrawer.ImagesChanged(Sender: TObject);
begin
  LayoutChanged;
end;

procedure TModernNavDrawer.Notification(AComponent: TComponent; Operation: TOperation);
var
  MenuRemoved: Boolean;
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then
    Exit;
  if AComponent = FImages then
    SetImages(nil);
  MenuRemoved := False;
  if (Header <> nil) and (AComponent = Header.DropDownMenu) then
  begin
    Header.FDropDownMenu := nil;
    MenuRemoved := True;
  end;
  if (Footer <> nil) and (AComponent = Footer.DropDownMenu) then
  begin
    Footer.FDropDownMenu := nil;
    MenuRemoved := True;
  end;
  if MenuRemoved then
    LayoutChanged;
end;

function TModernNavDrawer.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernNavDrawer.SetThemeManager(Value: TModernThemeManager);
var
  Previous: TModernThemeManager;
begin
  Previous := ThemeManager;
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
  if FOverflowMenu <> nil then
    FOverflowMenu.ThemeManager := Value;
  if (ActionButton <> nil) and ((ActionButton.ThemeManager = nil) or
    (ActionButton.ThemeManager = Previous)) then
    ActionButton.ThemeManager := Value;
  if (Header <> nil) and ((Header.Avatar.ThemeManager = nil) or
    (Header.Avatar.ThemeManager = Previous)) then
    Header.Avatar.ThemeManager := Value;
  if (Footer <> nil) and ((Footer.Avatar.ThemeManager = nil) or
    (Footer.Avatar.ThemeManager = Previous)) then
    Footer.Avatar.ThemeManager := Value;
end;

function TModernNavDrawer.GetSelectedIndex: Integer;
var
  Item: TCollectionItem;
begin
  if csLoading in ComponentState then
    Exit(FLoadedIndex);
  Result := -1;
  if FSelectedId < 0 then
    Exit;
  Item := FItems.FindItemID(FSelectedId);
  if Item <> nil then
    Result := Item.Index;
end;

procedure TModernNavDrawer.SetSelectedIndex(Value: Integer);
begin
  if csLoading in ComponentState then
  begin
    FLoadedIndex := Value;
    Exit;
  end;
  FSelectedId := -1;
  if (Value >= 0) and (Value < FItems.Count) then
  begin
    FSelectedId := FItems[Value].ID;
    Reveal(Value);
  end;
  if Focused then
  begin
    if CanActivate(Value) then
      FFocusIndex := Value
    else if CanNavigate(Value) and CanActivate(MoreTarget) then
      FFocusIndex := MoreTarget
    else
      MoveFocus(ToggleTarget, 1);
  end;
  Invalidate;
end;

function TModernNavDrawer.GetStateFont(Index: Integer): TFont;
begin
  Result := FStateFonts[Index];
end;

procedure TModernNavDrawer.SetStateFont(Index: Integer; Value: TFont);
begin
  if Value = nil then
    SetParentStateFont(Index, True)
  else
  begin
    FStateFonts[Index].Assign(Value);
    SetParentStateFont(Index, False);
  end;
end;

function TModernNavDrawer.GetParentStateFont(Index: Integer): Boolean;
begin
  Result := FParentStateFont[Index];
end;

procedure TModernNavDrawer.SetParentStateFont(Index: Integer; Value: Boolean);
begin
  if FParentStateFont[Index] = Value then
    Exit;
  FParentStateFont[Index] := Value;
  FPressedIndex := NoTarget;
  FHotIndex     := NoTarget;
  ScrollTo(FFirstVisible);
  Invalidate;
end;

function TModernNavDrawer.StoreStateFont(Index: Integer): Boolean;
begin
  Result := not FParentStateFont[Index];
end;

procedure TModernNavDrawer.StateFontChanged(Sender: TObject);
var
  I: Integer;
begin
  if FScalingStateFonts then
    Exit;
  for I := Low(FStateFonts) to High(FStateFonts) do
    if FStateFonts[I] = Sender then
      FParentStateFont[I] := False;
  FPressedIndex := NoTarget;
  FHotIndex     := NoTarget;
  ScrollTo(FFirstVisible);
  Invalidate;
end;

procedure TModernNavDrawer.ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double);
var
  I: Integer;
begin
  inherited ScaleFontsPPI(AToPPI, AProportion);
  FScalingStateFonts := True;
  try
    for I := Low(FStateFonts) to High(FStateFonts) do
      if FStateFonts[I] <> nil then
        FStateFonts[I].PixelsPerInch := AToPPI;
  finally
    FScalingStateFonts := False;
  end;
  ScrollTo(FFirstVisible);
  Invalidate;
end;

procedure TModernNavDrawer.SetSelectionColor(Value: TColor);
begin
  if FSelectionColor = Value then
    Exit;
  FSelectionColor := Value;
  Invalidate;
end;

procedure TModernNavDrawer.SetSelectionTextColor(Value: TColor);
begin
  if FSelectionTextColor = Value then
    Exit;
  FSelectionTextColor := Value;
  Invalidate;
end;

procedure TModernNavDrawer.SetTitle(const Value: string);
begin
  if FTitle = Value then
    Exit;
  FTitle := Value;
  LayoutChanged;
end;

procedure TModernNavDrawer.SetCollapsed(Value: Boolean);
begin
  if FCollapsed = Value then
    Exit;
  FCollapsed := Value;
  ApplyWidth;
  LayoutChanged;
end;

procedure TModernNavDrawer.SetPart(Index: Integer; Value: TModernNavPart);
begin
  if (Value <> nil) and (Value <> FParts[Index]) then
    FParts[Index].Assign(Value);
end;

function TModernNavDrawer.GetMenuPart(Index: Integer): TModernNavMenuPart;
begin
  Result := TModernNavMenuPart(FParts[Index]);
end;

procedure TModernNavDrawer.SetMenuPart(Index: Integer; Value: TModernNavMenuPart);
begin
  SetPart(Index, Value);
end;

procedure TModernNavDrawer.SetAllowCollapse(Value: Boolean);
begin
  if FAllowCollapse = Value then
    Exit;
  FAllowCollapse := Value;
  LayoutChanged;
end;

procedure TModernNavDrawer.SetShowBorder(Value: Boolean);
begin
  if FShowBorder = Value then
    Exit;
  FShowBorder := Value;
  Invalidate;
end;

procedure TModernNavDrawer.SetPadding(Value: TModernEditPadding);
begin
  if Value <> nil then FPadding.Assign(Value);
end;

procedure TModernNavDrawer.PaddingChanged(Sender: TObject);
begin
  LayoutChanged;
end;

function TModernNavDrawer.ContentBounds: TRect;
begin
  Result := ClientRect;
  if FPadding = nil then Exit;
  Result.Left := Min(Result.Right, ScaleMetric(Min(High(SmallInt), FPadding.Left)));
  Result.Top := Min(Result.Bottom, ScaleMetric(Min(High(SmallInt), FPadding.Top)));
  Result.Right := Max(Result.Left, Result.Right - ScaleMetric(Min(High(SmallInt), FPadding.Right)));
  Result.Bottom := Max(Result.Top, Result.Bottom - ScaleMetric(Min(High(SmallInt), FPadding.Bottom)));
end;

procedure TModernNavDrawer.SetHeaderSpacing(Value: Integer);
begin
  Value := Max(0, Value);
  if FHeaderSpacing = Value then
    Exit;
  FHeaderSpacing := Value;
  LayoutChanged;
end;

procedure TModernNavDrawer.SetFooterSpacing(Value: Integer);
begin
  Value := Max(0, Value);
  if FFooterSpacing = Value then
    Exit;
  FFooterSpacing := Value;
  LayoutChanged;
end;

procedure TModernNavDrawer.LayoutChanged;
begin
  if FUpdatingChildren or (FItems = nil) or (csDestroying in ComponentState) then
    Exit;
  UpdateEmbeddedLayout;
  FHotIndex := NoTarget;
  FPressedIndex := NoTarget;
  ScrollTo(FFirstVisible);
  if Focused then
  begin
    if CanActivate(FFocusIndex) then
      Reveal(FFocusIndex)
    else if (FFocusIndex >= 0) and CanActivate(MoreTarget) then
      FFocusIndex := MoreTarget
    else
      MoveFocus(ToggleTarget, 1);
  end;
  Invalidate;
end;

procedure TModernNavDrawer.SetExpandedWidth(Value: Integer);
begin
  FExpandedWidth := Max(32, Value);
  if not Collapsed then
    ApplyWidth;
end;

procedure TModernNavDrawer.SetCollapsedWidth(Value: Integer);
begin
  FCollapsedWidth := Max(32, Value);
  if Collapsed then
    ApplyWidth;
end;

procedure TModernNavDrawer.ApplyWidth;
begin
  if csLoading in ComponentState then
    Exit;
  FPressedIndex := NoTarget;
  FHotIndex     := NoTarget;
  if Collapsed then
    Width := ScaleMetric(FCollapsedWidth)
  else
    Width := ScaleMetric(FExpandedWidth);
end;

function TModernNavDrawer.ScaleMetric(Value: Integer): Integer;
var
  DesignControl: TCustomDesignControl;
begin
  DesignControl := GetParentDesignControl(Self);
  if (DesignControl = nil) or (DesignControl.PixelsPerInch <= 0) then
    Exit(Value);
  Result := MulDiv(Value, DesignControl.PixelsPerInch, 96);
end;

function TModernNavDrawer.ImageResolution: TScaledImageListResolution;
begin
  Result := FImages.ResolutionForPPI[FImages.Width, ScaleMetric(96), GetCanvasScaleFactor];
end;

function TModernNavDrawer.RowHeight: Integer;
begin
  Result := Max(ScaleMetric(40), Abs(Font.Height) + ScaleMetric(12));
  if not Collapsed and not ParentTitleFont and (FStateFonts[0] <> nil) then
    Result := Max(Result, Abs(TitleFont.Height) + ScaleMetric(12));
  if not ParentSelectedFont and (FStateFonts[1] <> nil) then
    Result := Max(Result, Abs(SelectedFont.Height) + ScaleMetric(12));
  if (FImages <> nil) and (FImages.Count > 0) then
    Result := Max(Result, ImageResolution.Height + ScaleMetric(12));
end;

function TModernNavDrawer.HasImage(Value: TImageIndex): Boolean;
begin
  Result := (FImages <> nil) and (Value >= 0) and (Value < FImages.Count)
    and ImageResolution.Valid;
end;

function TModernNavDrawer.HasAvatar(Part: TModernNavPart): Boolean;
begin
  Result := Part.Avatar.Visible and ((Part.Avatar.Initials <> '') or
    (Part.Avatar.Presence <> mapNone) or ((Part.Avatar.Picture.Graphic <> nil) and
    not Part.Avatar.Picture.Graphic.Empty));
end;

function TModernNavDrawer.AvatarBounds(Part: TModernNavPart; const Row: TRect): TRect;
var
  Inset, Side, X: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if IsRectEmpty(Row) or not HasAvatar(Part) then
    Exit;
  Inset := ScaleMetric(16);
  if Collapsed then
    Inset := ScaleMetric(10);
  Side := Min(ScaleMetric(32), Min(Row.Bottom - Row.Top - ScaleMetric(4),
    Row.Right - Row.Left - 2 * Inset));
  if Side <= 0 then
    Exit;
  X := Row.Left + Inset;
  if Collapsed then
    X := (Row.Left + Row.Right - Side) div 2;
  Result := Bounds(X, (Row.Top + Row.Bottom - Side) div 2, Side, Side);
end;

procedure TModernNavDrawer.UpdateEmbeddedLayout;
var
  R: TRect;
begin
  if FUpdatingChildren or (FActionButton = nil) or (Header = nil) or
    (Footer = nil) or (ComponentState * [csLoading, csDestroying] <> []) then
    Exit;
  FUpdatingChildren := True;
  try
    R := AvatarBounds(Header, FixedBounds(HeaderTarget));
    Header.Avatar.SetBounds(R.Left, R.Top, R.Right - R.Left, R.Bottom - R.Top);
    R := AvatarBounds(Footer, FixedBounds(FooterTarget));
    Footer.Avatar.SetBounds(R.Left, R.Top, R.Right - R.Left, R.Bottom - R.Top);
    R := FixedBounds(ActionTarget);
    InflateRect(R, -ScaleMetric(8), -ScaleMetric(2));
    ActionButton.AutoSize := False;
    ActionButton.SetBounds(R.Left, R.Top, Max(0, R.Right - R.Left),
      Max(0, R.Bottom - R.Top));
  finally
    FUpdatingChildren := False;
  end;
end;

function TModernNavDrawer.PartHeight(Index: Integer): Integer;
var
  Part: TModernNavPart;
begin
  Result := 0;
  if Index = 1 then
  begin
    if (FActionButton <> nil) and FActionButton.Visible then
      Result := Max(RowHeight, Abs(FActionButton.Font.Height) + ScaleMetric(12));
    Exit;
  end;
  Part := FParts[Index];
  if (Part = nil) or not Part.Visible then
    Exit;
  if Collapsed and not HasAvatar(Part) and not HasImage(Part.ImageIndex) then
    Exit;
  Result := RowHeight;
  if not Collapsed and (Part.Subtitle <> '') then
    Result := Max(Result, 2 * (Abs(Font.Height) + ScaleMetric(4)) + ScaleMetric(8));
end;

function TModernNavDrawer.FixedBounds(Target: Integer): TRect;
var
  TitleBottom, HeaderBottom, FooterTop, ActionTop, ActionHeight, Available, HeaderGap: Integer;
  Area: TRect;
begin
  Area := ContentBounds;
  TitleBottom := Area.Top;
  if AllowCollapse or (not Collapsed and (Title <> '')) then
    TitleBottom := Min(Area.Bottom, Area.Top + RowHeight);
  FooterTop := Max(TitleBottom, Area.Bottom - PartHeight(2));
  HeaderBottom := Min(FooterTop, TitleBottom + PartHeight(0));
  case Target of
    ToggleTarget: Result := Rect(Area.Left, Area.Top, Area.Right, TitleBottom);
    HeaderTarget: Result := Rect(Area.Left, TitleBottom, Area.Right, HeaderBottom);
    ActionTarget:
    begin
      ActionHeight := PartHeight(1);
      ActionTop := HeaderBottom;
      if ActionHeight > 0 then
      begin
        Available := Max(0, FooterTop - HeaderBottom - ActionHeight);
        HeaderGap := 0;
        if HeaderBottom > TitleBottom then
          HeaderGap := Min(ScaleMetric(FHeaderSpacing), Available);
        Inc(ActionTop, HeaderGap + Min(ScaleMetric(ActionGap),
          (Available - HeaderGap) div 2));
      end;
      Result := Rect(Area.Left, ActionTop, Area.Right, Min(FooterTop, ActionTop + ActionHeight));
    end;
    FooterTarget: Result := Rect(Area.Left, FooterTop, Area.Right, Area.Bottom);
    else Result := Rect(0, 0, 0, 0);
  end;
end;

function TModernNavDrawer.ItemsBounds: TRect;
var
  HeaderBounds, ActionBounds, FooterBounds: TRect;
begin
  HeaderBounds := FixedBounds(HeaderTarget);
  ActionBounds := FixedBounds(ActionTarget);
  FooterBounds := FixedBounds(FooterTarget);
  Result := Rect(ActionBounds.Left, ActionBounds.Bottom, ActionBounds.Right, FooterBounds.Top);
  if not IsRectEmpty(ActionBounds) then
    Result.Top := Min(Result.Bottom, Result.Top + ScaleMetric(ActionGap))
  else if not IsRectEmpty(HeaderBounds) then
    Result.Top := Min(Result.Bottom, Result.Top + ScaleMetric(FHeaderSpacing));
  if not IsRectEmpty(FooterBounds) then
    Result.Bottom := Max(Result.Top, Result.Bottom - ScaleMetric(FFooterSpacing));
end;

procedure TModernNavDrawer.SetOverflowMode(Value: TModernNavOverflowMode);
begin
  if FOverflowMode = Value then
    Exit;
  FOverflowMode := Value;
  FFirstVisible := 0;
  LayoutChanged;
end;

function TModernNavDrawer.ItemLimit(out MoreBounds: TRect): Integer;
var
  Viewport: TRect;
  Y, MoreTop, Index, RowSize: Integer;
begin
  MoreBounds := Rect(0, 0, 0, 0);
  if OverflowMode = nomScroll then
    Exit(FItems.Count);

  Viewport := ItemsBounds;
  if IsRectEmpty(Viewport) then
    Exit(0);
  RowSize := RowHeight;
  Y := Viewport.Top;
  MoreTop := Max(Viewport.Top, Viewport.Bottom - RowSize);
  // Keep the last full destination that fits with room for the menu trigger.
  Result := 0;
  for Index := 0 to FItems.Count - 1 do
  begin
    Inc(Y, SectionHeight(Index) + RowSize);
    if Y > Viewport.Bottom then
    begin
      MoreBounds := Rect(Viewport.Left, MoreTop, Viewport.Right, Viewport.Bottom);
      Exit;
    end;
    if Y <= MoreTop then
      Result := Index + 1;
  end;
  Result := FItems.Count;
end;

procedure TModernNavDrawer.ShowOverflowMenu;
var
  Bounds: TRect;
  Origin: TPoint;
  Index, FirstHidden: Integer;
  Entry: TMenuItem;
  Destination: TModernNavItem;
begin
  FirstHidden := ItemLimit(Bounds);
  if IsRectEmpty(Bounds) then
    Exit;
  if FOverflowMenu = nil then
  begin
    FOverflowMenu := TModernPopupMenu.Create(Self);
    FOverflowMenu.ThemeManager := ThemeManager;
  end;
  FOverflowMenu.Items.Clear;
  FOverflowMenu.Images := Images;
  for Index := FirstHidden to FItems.Count - 1 do
  begin
    Destination := FItems[Index];
    Entry := TMenuItem.Create(FOverflowMenu);
    Entry.Caption := StringReplace(Destination.Caption, '&', '&&', [rfReplaceAll]);
    if Entry.Caption = '' then
      Entry.Caption := IntToStr(Index + 1)
    else if Entry.Caption = '-' then
      Entry.Caption := '−';
    Entry.Enabled := Destination.Enabled;
    Entry.Checked := Index = SelectedIndex;
    if HasImage(Destination.ImageIndex) then
      Entry.ImageIndex := Destination.ImageIndex;
    Entry.Tag := Destination.ID;
    Entry.OnClick := @OverflowItemClick;
    FOverflowMenu.Items.Add(Entry);
  end;
  Bounds.Left := 0;
  Bounds.Right := ClientWidth;
  Origin := ClientToScreen(Point(0, 0));
  Types.OffsetRect(Bounds, Origin.X, Origin.Y);
  FOverflowMenu.PopupComponent := Self;
  FOverflowMenu.PopUpBeside(Bounds);
end;

procedure TModernNavDrawer.OverflowItemClick(Sender: TObject);
var
  Destination: TCollectionItem;
begin
  Destination := FItems.FindItemID(TMenuItem(Sender).Tag);
  if Destination <> nil then
    Navigate(Destination.Index);
end;

function TModernNavDrawer.SectionHeight(Index: Integer): Integer;
var
  Viewport: TRect;
begin
  Result := 0;
  if FItems[Index].Section = '' then
    Exit;
  if (Index > 0) and (FItems[Index - 1].Section = FItems[Index].Section) then
    Exit;
  if Collapsed then
    Result := ScaleMetric(8)
  else
    Result := Max(ScaleMetric(24), Abs(Font.Height) + ScaleMetric(6));
  Viewport := ItemsBounds;
  Result := Min(Result, Max(0, Viewport.Bottom - Viewport.Top - RowHeight));
end;

function TModernNavDrawer.ItemBounds(Index: Integer; var Y: Integer): TRect;
begin
  Inc(Y, SectionHeight(Index));
  Result := ContentBounds;
  Result.Top := Y;
  Result.Bottom := Y + RowHeight;
  Y := Result.Bottom;
end;

function TModernNavDrawer.LastFirstVisible(const Viewport: TRect): Integer;
var
  Remaining, RowSize: Integer;
begin
  RowSize := RowHeight;
  Remaining := Viewport.Height;
  Result := Max(0, FItems.Count - 1);
  while Result > 0 do
  begin
    Dec(Remaining, RowSize + SectionHeight(Result));
    if Remaining < RowSize + SectionHeight(Result - 1) then Break;
    Dec(Result);
  end;
end;

procedure TModernNavDrawer.ScrollTo(Value: Integer);
begin
  if (FItems = nil) or (OverflowMode <> nomScroll) then Exit;
  Value := EnsureRange(Value, 0, LastFirstVisible(ItemsBounds));
  if FFirstVisible = Value then
    Exit;
  FFirstVisible := Value;
  FHotIndex := NoTarget;
  FPressedIndex := NoTarget;
  Invalidate;
end;

procedure TModernNavDrawer.Reveal(Index: Integer);
var
  Viewport: TRect;
  First, Remaining, RowSize: Integer;
begin
  if (OverflowMode <> nomScroll) or (Index < 0) or (Index >= FItems.Count) then
    Exit;
  if Index < FFirstVisible then
  begin
    ScrollTo(Index);
    Exit;
  end;
  Viewport := ItemsBounds;
  RowSize := RowHeight;
  Remaining := Viewport.Bottom - Viewport.Top - RowSize - SectionHeight(Index);
  First := Index;
  while (First > FFirstVisible) and (Remaining >= RowSize + SectionHeight(First - 1)) do
  begin
    Dec(First);
    Dec(Remaining, RowSize + SectionHeight(First));
  end;
  ScrollTo(First);
end;

procedure TModernNavDrawer.Resize;
begin
  inherited Resize;
  LayoutChanged;
end;

function TModernNavDrawer.HitTest(X, Y: Integer; out Bounds: TRect): Integer;
var
  CursorY, Index, Limit: Integer;
  Viewport, MoreBounds: TRect;
begin
  Result := NoTarget;
  if not PtInRect(ClientRect, Point(X, Y)) then
    Exit;
  for Index := ToggleTarget to ActionTarget do
  begin
    Bounds := FixedBounds(Index);
    if PtInRect(Bounds, Point(X, Y)) then
    begin
      if (Index <> ToggleTarget) or AllowCollapse then
        Result := Index;
      Exit;
    end;
  end;
  Bounds := FixedBounds(FooterTarget);
  if PtInRect(Bounds, Point(X, Y)) then
    Exit(FooterTarget);

  Viewport := ItemsBounds;
  Limit := ItemLimit(MoreBounds);
  if PtInRect(MoreBounds, Point(X, Y)) then
  begin
    Bounds := MoreBounds;
    Exit(MoreTarget);
  end;
  CursorY := Viewport.Top;
  for Index := FFirstVisible to Limit - 1 do
  begin
    if (CursorY > Y) or (CursorY >= Viewport.Bottom) then
      Break;
    Bounds := ItemBounds(Index, CursorY);
    Bounds.Bottom := Min(Bounds.Bottom, Viewport.Bottom);
    if PtInRect(Bounds, Point(X, Y)) then
      Exit(Index);
  end;
end;

function TModernNavDrawer.CanActivate(Target: Integer): Boolean;
var
  MoreBounds: TRect;
begin
  Result := False;
  if not Enabled then
    Exit;
  case Target of
    ToggleTarget: Result := AllowCollapse;
    HeaderTarget: Result := (Header.DropDownMenu <> nil) or Assigned(FOnHeaderClick);
    ActionTarget: Result := (FActionButton <> nil) and FActionButton.Enabled;
    FooterTarget: Result := (Footer.DropDownMenu <> nil) or Assigned(FOnFooterClick);
    MoreTarget:
    begin
      ItemLimit(MoreBounds);
      Exit(not IsRectEmpty(MoreBounds));
    end;
    0..MaxInt: Exit(CanNavigate(Target) and (Target < ItemLimit(MoreBounds))
      and not IsRectEmpty(ItemsBounds));
  end;
  if Result then
    Result := not IsRectEmpty(FixedBounds(Target));
end;

procedure TModernNavDrawer.ActivateMenuPart(Target: Integer; Menu: TPopupMenu;
  const OnPartClick: TNotifyEvent);
var
  Bounds: TRect;
  Anchor: TPoint;
begin
  if Menu <> nil then
  begin
    Bounds := FixedBounds(Target);
    Anchor := ClientToScreen(Point(Bounds.Right, Bounds.Top));
    Menu.PopupComponent := Self;
    Menu.PopUp(Anchor.X, Anchor.Y);
  end
  else if Assigned(OnPartClick) then
    OnPartClick(Self);
end;

procedure TModernNavDrawer.Activate(Target: Integer);
begin
  if not CanActivate(Target) then
    Exit;
  FFocusIndex := Target;
  Invalidate;
  case Target of
    ToggleTarget: Collapsed := not Collapsed;
    HeaderTarget: ActivateMenuPart(Target, Header.DropDownMenu, FOnHeaderClick);
    ActionTarget: ActionButton.Click;
    FooterTarget: ActivateMenuPart(Target, Footer.DropDownMenu, FOnFooterClick);
    MoreTarget: ShowOverflowMenu;
    else Navigate(Target);
  end;
end;

procedure TModernNavDrawer.MoveFocus(Start, Step: Integer);
var
  Position, Target, Limit: Integer;
  MoreBounds: TRect;
begin
  Position := Start;
  Limit := ItemLimit(MoreBounds);
  while (Position >= ToggleTarget) and (Position <= Limit + 1) do
  begin
    Target := Position;
    if Position = Limit then
      Target := MoreTarget
    else if Position = Limit + 1 then
      Target := FooterTarget;
    if ((Target >= 0) and CanNavigate(Target) and not IsRectEmpty(ItemsBounds))
      or ((Target < 0) and CanActivate(Target)) then
    begin
      FFocusIndex := Target;
      Reveal(Target);
      Invalidate;
      Exit;
    end;
    Inc(Position, Step);
  end;
  if not CanActivate(FFocusIndex) then
    FFocusIndex := NoTarget;
end;

function TModernNavDrawer.CanNavigate(Index: Integer): Boolean;
begin
  Result := Enabled and (FItems <> nil) and (Index >= 0) and (Index < FItems.Count) and FItems[Index].Enabled;
end;

procedure TModernNavDrawer.Navigate(Index: Integer);
begin
  if not CanNavigate(Index) then
    Exit;
  SelectedIndex := Index;
  if Assigned(FOnNavigate) then
    FOnNavigate(Self, Index);
end;

procedure TModernNavDrawer.Paint;
var
  Palette: TModernTheme;
  Background, Ink, Muted, Hover, Selection, SelectedInk, Accent, Border: TColor;
  Style: TTextStyle;
  Index, Selected, RowPadding, IconCenter, Y, SectionTop, SectionBottom, SavedDC: Integer;
  Viewport, Bounds, MoreBounds: TRect;
  Limit: Integer;

  procedure DrawText(const Area: TRect; const Value: string);
  begin
    if (Value <> '') and not IsRectEmpty(Area) then
      Canvas.TextRect(Area, Area.Left, Area.Top, Value, Style);
  end;

  procedure DrawScrollIndicator(Direction: TModernChevronDirection);
  var
    Indicator: TRect;
    W, H, Stroke, Span, Depth: Integer;
  begin
    W := Min(ScaleMetric(12), Viewport.Width);
    H := Min(ScaleMetric(12), Viewport.Height div 2);
    Stroke := Max(1, ScaleMetric(1));
    Span := Min(ScaleMetric(3), (W - Stroke) div 2);
    Depth := Min(ScaleMetric(2), (H - Stroke) div 2);
    if (Span < 1) or (Depth < 1) then Exit;
    Indicator := Rect(Viewport.Right - W, Viewport.Top, Viewport.Right, Viewport.Top + H);
    if UseRightToLeftAlignment then
      Types.OffsetRect(Indicator, Viewport.Left - Indicator.Left, 0);
    if Direction = mcdDown then Types.OffsetRect(Indicator, 0, Viewport.Bottom - Indicator.Bottom);
    PaintModernSurface(Canvas, Indicator, Background);
    DrawModernChevron(Canvas, Indicator, Span, Depth, Stroke, Ink,
      Direction, GetCanvasScaleFactor);
  end;

  procedure DrawBadge(Badge: TModernNavBadge; var TextBounds: TRect;
    const Row: TRect; Surface: TColor);
  var
    BadgeBounds: TRect;
    BadgeColor, PreviousInk: TColor;
    BadgeWidth, BadgeHeight: Integer;
  begin
    if not Badge.Visible then
      Exit;
    BadgeColor := ModernToneColor(Badge.Tone, Palette, Surface);
    BadgeHeight := ScaleMetric(8);
    BadgeWidth := BadgeHeight;
    if not Collapsed and (Badge.Caption <> '') then
    begin
      BadgeHeight := Max(ScaleMetric(16), Canvas.TextHeight(Badge.Caption) + ScaleMetric(2));
      BadgeWidth := Canvas.TextWidth(Badge.Caption) + 2 * RowPadding;
    end;
    BadgeHeight := Min(BadgeHeight, Row.Bottom - Row.Top);
    BadgeWidth := Min(BadgeWidth, Max(0, TextBounds.Right - TextBounds.Left) div 2);
    if (BadgeWidth <= 0) or (BadgeHeight <= 0) then
      Exit;
    BadgeBounds := Rect(TextBounds.Right - BadgeWidth,
      (Row.Top + Row.Bottom - BadgeHeight) div 2, TextBounds.Right, 0);
    if Collapsed then
      BadgeBounds.Top := Row.Top;
    BadgeBounds.Bottom := BadgeBounds.Top + BadgeHeight;
    DrawModernRoundedRect(Canvas, BadgeBounds, BadgeHeight div 2, 0, BadgeColor,
      clNone, Surface, GetCanvasScaleFactor);
    if not Collapsed then
    begin
      PreviousInk := Canvas.Font.Color;
      Canvas.Font.Color := SolidFillTextColor(BadgeColor);
      Style.Alignment := taCenter;
      InflateRect(BadgeBounds, -ScaleMetric(3), 0);
      DrawText(BadgeBounds, Badge.Caption);
      Style.Alignment := taLeftJustify;
      Canvas.Font.Color := PreviousInk;
      TextBounds.Right := TextBounds.Right - BadgeWidth - RowPadding;
    end;
  end;

  procedure DrawRow(Target: Integer; const Row: TRect);
  var
    R, TextBounds, SubtitleBounds, AvatarArea: TRect;
    Item: TModernNavItem;
    Part: TModernNavPart;
    Badge: TModernNavBadge;
    ImageIndex: TImageIndex;
    LabelText, Subtitle: string;
    Active, DrawAvatar, DrawImage: Boolean;
    CenterY, Offset, ImageLeft, ImageWidth, ImageHeight: Integer;
    ImageScale: Double;
    Fill: TColor;
    Glyph: TScaledImageListResolution;
  begin
    if IsRectEmpty(Row) then
      Exit;
    R := Row;
    if Collapsed then
      InflateRect(R, -ScaleMetric(2), -ScaleMetric(2))
    else
      InflateRect(R, -RowPadding, -ScaleMetric(2));
    if IsRectEmpty(R) then
      Exit;
    Active := ((Target >= 0) and (Target = Selected)) or
      ((Target = MoreTarget) and (Selected >= Limit));
    Canvas.Font.Assign(Font);
    Canvas.Font.Color := Ink;
    Fill := Background;
    if Target = ActionTarget then
    begin
      if Focused and (FFocusIndex = Target) and CanActivate(Target) then
      begin
        InflateRect(R, ScaleMetric(2), ScaleMetric(1));
        Canvas.Brush.Style := bsClear;
        Canvas.Pen.Color := Accent;
        Canvas.Pen.Width := Max(1, ScaleMetric(1));
        Canvas.Rectangle(R);
      end;
      Exit;
    end;
    if (Target = ToggleTarget) and not ParentTitleFont then
    begin
      Canvas.Font.Assign(TitleFont);
      if (Palette <> nil) or (TitleFont.Color = clDefault) then
        Canvas.Font.Color := Ink;
    end;
    if (Target = FHotIndex) and CanActivate(Target) then
      Fill := Hover;
    if Active then
    begin
      if IsEnabled and ((Target < 0) or CanNavigate(Target)) then
      begin
        Fill := Selection;
        Canvas.Font.Color := SelectedInk;
      end
      else
      begin
        if Palette <> nil then
          Fill := Palette.EffectiveDividerColor
        else if ColorToRGB(Background) <> ColorToRGB(clBtnFace) then
          Fill := clBtnFace
        else
          Fill := ModernBlendColor(Background, clBtnShadow, 22);
        Canvas.Font.Color := Muted;
      end;
      if ParentSelectedFont then
        Canvas.Font.Style := Font.Style + [fsBold]
      else
        Canvas.Font.Assign(SelectedFont);
      if IsEnabled and ((Target < 0) or CanNavigate(Target)) then
        Canvas.Font.Color := SelectedInk
      else
        Canvas.Font.Color := Muted;
    end;
    if Fill <> Background then
    begin
      Offset := Min(ScaleMetric(4), Min(R.Right - R.Left, R.Bottom - R.Top) div 2);
      DrawModernRoundedRect(Canvas, R, Offset, 0, Fill, clNone, Background,
        GetCanvasScaleFactor);
    end;
    if Active then
    begin
      Canvas.Brush.Style := bsSolid;
      if not IsEnabled or ((Target >= 0) and not CanNavigate(Target)) then
      begin
        if Palette <> nil then
          Canvas.Brush.Color := Palette.BorderColor
        else
          Canvas.Brush.Color := clBtnShadow;
      end
      else
      begin
        Canvas.Brush.Color := Accent;
        if Palette = nil then
          Canvas.Brush.Color := SelectedInk;
      end;
      Canvas.FillRect(Rect(R.Left + ScaleMetric(2), R.Top + RowPadding,
        R.Left + ScaleMetric(5), R.Bottom - RowPadding));
    end;
    if not IsEnabled or ((Target >= 0) and not CanNavigate(Target)) then
      Canvas.Font.Color := Muted;

    TextBounds := R;
    if Collapsed then
      InflateRect(TextBounds, -ScaleMetric(2), 0)
    else
      InflateRect(TextBounds, -RowPadding, 0);
    Style.Alignment := taLeftJustify;
    CenterY := (Row.Top + Row.Bottom) div 2;
    if Target = ToggleTarget then
    begin
      if AllowCollapse then
      begin
        Canvas.AntialiasingMode := amOn;
        Canvas.Pen.Style := psSolid;
        Canvas.Pen.Width := Max(1, ScaleMetric(1));
        Canvas.Pen.Color := Canvas.Font.Color;
        Offset := ScaleMetric(7);
        Canvas.Line(IconCenter - Offset, CenterY - ScaleMetric(4),
          IconCenter + Offset, CenterY - ScaleMetric(4));
        Canvas.Line(IconCenter - Offset, CenterY, IconCenter + Offset, CenterY);
        Canvas.Line(IconCenter - Offset, CenterY + ScaleMetric(4),
          IconCenter + Offset, CenterY + ScaleMetric(4));
        TextBounds.Left := IconCenter + ScaleMetric(20);
      end;
      if not Collapsed then
        DrawText(TextBounds, Title);
    end
    else if Target = MoreTarget then
    begin
      if Collapsed then
      begin
        Style.Alignment := taCenter;
        DrawText(R, '⋯');
      end
      else
        DrawText(TextBounds, SMoreDestinations + '…');
    end
    else
    begin
      Part := nil;
      Subtitle := '';
      case Target of
        HeaderTarget: Part := Header;
        FooterTarget: Part := Footer;
      end;
      if Part = nil then
      begin
        Item := Items[Target];
        LabelText := Item.Caption;
        ImageIndex := Item.ImageIndex;
        Badge := Item.Badge;
        if Collapsed and (Item.ShortCaption <> '') then
          LabelText := Item.ShortCaption;
      end
      else
      begin
        LabelText := Part.Title;
        Subtitle := Part.Subtitle;
        ImageIndex := Part.ImageIndex;
        Badge := Part.Badge;
      end;
      DrawAvatar := False;
      if Part <> nil then
      begin
        AvatarArea := AvatarBounds(Part, Row);
        DrawAvatar := not IsRectEmpty(AvatarArea);
        if DrawAvatar and not Collapsed then
          TextBounds.Left := AvatarArea.Right + RowPadding;
      end;
      if not Collapsed then
        DrawBadge(Badge, TextBounds, R, Fill);
      DrawImage := not DrawAvatar and HasImage(ImageIndex) and
        (TextBounds.Width > 0) and (R.Height > 0);
      if DrawImage then
      begin
        Glyph := ImageResolution;
        ImageScale := Min(1.0, Min(TextBounds.Width / Glyph.Width, R.Height / Glyph.Height));
        ImageWidth := Max(1, Floor(Glyph.Width * ImageScale));
        ImageHeight := Max(1, Floor(Glyph.Height * ImageScale));
        ImageLeft := TextBounds.Left;
        if Collapsed then
          ImageLeft := IconCenter - ImageWidth div 2;
        Glyph.StretchDraw(Canvas, ImageIndex, Rect(ImageLeft, CenterY - ImageHeight div 2,
          ImageLeft + ImageWidth, CenterY - ImageHeight div 2 + ImageHeight),
          Enabled and ((Part <> nil) or CanNavigate(Target)));
        Inc(TextBounds.Left, ImageWidth + RowPadding);
      end;
      if Collapsed and (Part = nil) then
      begin
        TextBounds := R;
        DrawBadge(Badge, TextBounds, R, Fill);
      end;
      if Collapsed then
      begin
        if not DrawAvatar and not DrawImage and (Part = nil) then
        begin
          Style.Alignment := taCenter;
          if Item.ShortCaption = '' then
            LabelText := UTF8Copy(LabelText, 1, 1);
          DrawText(R, LabelText);
        end;
      end
      else
      begin
        if Subtitle <> '' then
        begin
          SubtitleBounds := TextBounds;
          SubtitleBounds.Top := CenterY;
          TextBounds.Bottom := CenterY;
          Canvas.Font.Style := Canvas.Font.Style + [fsBold];
          DrawText(TextBounds, LabelText);
          Canvas.Font.Style := Font.Style;
          if Palette <> nil then
            Canvas.Font.Color := Muted;
          DrawText(SubtitleBounds, Subtitle);
        end
        else
          DrawText(TextBounds, LabelText);
      end;
    end;
    if Focused and (FFocusIndex = Target) and CanActivate(Target) then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.Pen.Color := Accent;
      if Active then
        Canvas.Pen.Color := Canvas.Font.Color;
      Canvas.Pen.Width := Max(1, ScaleMetric(1));
      InflateRect(R, -1, -1);
      Canvas.Rectangle(R);
    end;
  end;

begin
  Background := GetRGBColorResolvingParent;
  Ink := Font.Color;
  Muted := clGrayText;
  Hover := clBtnFace;
  Selection := SelectionColor;
  SelectedInk := SelectionTextColor;
  Accent := clHighlight;
  Border := clBtnShadow;
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    Background := Palette.SurfaceColor;
    Ink := Palette.TextColor;
    Muted := Palette.MutedTextColor;
    Hover := Palette.HoverColor;
    Selection := Palette.SelectionColor;
    SelectedInk := Palette.TextColor;
    Accent := Palette.EffectiveAccentColor;
    Border := Palette.BorderColor;
  end;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Background;
  Canvas.Pen.Style := psSolid;
  Canvas.FillRect(ClientRect);

  RowPadding := ScaleMetric(8);
  Bounds := ContentBounds;
  IconCenter := Bounds.Left + Bounds.Width div 2;
  if not Collapsed then
    IconCenter := Bounds.Left + Min(Bounds.Width, ScaleMetric(CollapsedWidth)) div 2;
  Selected := SelectedIndex;
  Style := Canvas.TextStyle;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.Clipping := True;
  Style.Opaque := False;
  Style.ShowPrefix := False;
  Style.EndEllipsis := True;

  for Index := ToggleTarget to ActionTarget do
    DrawRow(Index, FixedBounds(Index));
  Viewport := ItemsBounds;
  Limit := ItemLimit(MoreBounds);
  if not IsRectEmpty(Viewport) then
  begin
    SavedDC := SaveDC(Canvas.Handle);
    try
      IntersectClipRect(Canvas.Handle, Viewport.Left, Viewport.Top,
        Viewport.Right, Viewport.Bottom);
      Y := Viewport.Top;
      for Index := FFirstVisible to Limit - 1 do
      begin
        if Y >= Viewport.Bottom then
          Break;
        SectionTop := Y;
        Bounds := ItemBounds(Index, Y);
        SectionBottom := Min(Bounds.Top, Viewport.Bottom);
        if SectionBottom > SectionTop then
        begin
          if Collapsed then
          begin
            Canvas.Pen.Color := Border;
            Canvas.Pen.Width := Max(1, ScaleMetric(1));
            Canvas.Line(Viewport.Left + RowPadding, (SectionTop + SectionBottom) div 2,
              Viewport.Right - RowPadding, (SectionTop + SectionBottom) div 2);
          end
          else
          begin
            Canvas.Font.Assign(Font);
            Canvas.Font.Color := Ink;
            if Palette <> nil then
              Canvas.Font.Color := Muted;
            Canvas.Font.Style := Font.Style + [fsBold];
            Style.Alignment := taLeftJustify;
            DrawText(Rect(Viewport.Left + 2 * RowPadding, SectionTop, Viewport.Right - RowPadding, SectionBottom),
              Items[Index].Section);
          end;
        end;
        Bounds.Bottom := Min(Bounds.Bottom, Viewport.Bottom);
        DrawRow(Index, Bounds);
      end;
    finally
      RestoreDC(Canvas.Handle, SavedDC);
      Canvas.Refresh;
    end;
  end;
  if (OverflowMode = nomScroll) and not IsRectEmpty(Viewport) then
  begin
    if FFirstVisible > 0 then DrawScrollIndicator(mcdUp);
    if FFirstVisible < LastFirstVisible(Viewport) then DrawScrollIndicator(mcdDown);
  end;
  DrawRow(MoreTarget, MoreBounds);
  DrawRow(FooterTarget, FixedBounds(FooterTarget));
  if FShowBorder then
  begin
    Canvas.Pen.Width := Max(1, ScaleMetric(1));
    Canvas.Pen.Color := Border;
    Canvas.Line(ClientWidth - 1, 0, ClientWidth - 1, ClientHeight);
  end;
end;

procedure TModernNavDrawer.CMHintShow(var Message: TCMHintShow);
var
  Info: PHintInfo;
  Index: Integer;
  Bounds: TRect;
begin
  Info := Message.HintInfo;
  Index := HitTest(Info^.CursorPos.X, Info^.CursorPos.Y, Bounds);
  case Index of
    ToggleTarget:
      if Collapsed then
        Info^.HintStr := SExpandNavigation
      else
        Info^.HintStr := SCollapseNavigation;
    HeaderTarget: Info^.HintStr := Header.Title;
    ActionTarget: Info^.HintStr := ActionButton.Caption;
    FooterTarget: Info^.HintStr := Footer.Title;
    MoreTarget: Info^.HintStr := SMoreDestinations;
    0..MaxInt: Info^.HintStr := FItems[Index].Caption;
    else
      inherited CMHintShow(TLMessage(Message));
      Exit;
  end;
  Info^.CursorRect := Bounds;
  Message.Result := Ord(Info^.HintStr = '');
  inherited CMHintShow(TLMessage(Message));
end;

procedure TModernNavDrawer.CMFontChanged(var Message: TLMessage);
begin
  inherited;
  LayoutChanged;
end;

procedure TModernNavDrawer.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS or DLGC_WANTCHARS;
end;

procedure TModernNavDrawer.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
  Bounds: TRect;
begin
  inherited MouseMove(Shift, X, Y);
  Index := HitTest(X, Y, Bounds);
  if Index = FHotIndex then
    Exit;
  FHotIndex := Index;
  Invalidate;
end;

procedure TModernNavDrawer.MouseLeave;
begin
  inherited MouseLeave;
  FHotIndex := NoTarget;
  Invalidate;
end;

procedure TModernNavDrawer.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Bounds: TRect;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button <> mbLeft) or not Enabled then
    Exit;
  FPressedIndex := HitTest(X, Y, Bounds);
  if CanFocus then
    SetFocus;
end;

procedure TModernNavDrawer.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Target: Integer;
  Bounds: TRect;
begin
  inherited MouseUp(Button, Shift, X, Y);
  if Button <> mbLeft then
    Exit;
  Target := FPressedIndex;
  FPressedIndex := NoTarget;
  if (Target <> HitTest(X, Y, Bounds)) or not Enabled then
    Exit;
  Activate(Target);
end;

function TModernNavDrawer.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  Previous: Integer;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if Result or not Enabled or (WheelDelta = 0) or (OverflowMode <> nomScroll) then
    Exit;
  Previous := FFirstVisible;
  ScrollTo(Previous - Sign(WheelDelta) * Max(1, Abs(WheelDelta) div 120));
  Result := Previous <> FFirstVisible;
end;

procedure TModernNavDrawer.DoEnter;
begin
  FFocusIndex := SelectedIndex;
  if not CanActivate(FFocusIndex) then
  begin
    if (FFocusIndex >= 0) and CanActivate(MoreTarget) then
      FFocusIndex := MoreTarget
    else
      MoveFocus(ToggleTarget, 1);
  end;
  Reveal(FFocusIndex);
  Invalidate;
  inherited DoEnter;
end;

procedure TModernNavDrawer.DoExit;
begin
  Invalidate;
  inherited DoExit;
end;

procedure TModernNavDrawer.KeyDown(var Key: Word; Shift: TShiftState);
var
  Position, Limit: Integer;
  MoreBounds: TRect;
begin
  inherited KeyDown(Key, Shift);
  if not Enabled or (Shift <> []) then
    Exit;
  Position := FFocusIndex;
  Limit := ItemLimit(MoreBounds);
  if Position = MoreTarget then
    Position := Limit
  else if Position = FooterTarget then
    Position := Limit + 1
  else if (Position = NoTarget) and (Key = VK_UP) then
    Position := Limit + 2;
  case Key of
    VK_HOME: MoveFocus(ToggleTarget, 1);
    VK_END: MoveFocus(Limit + 1, -1);
    VK_UP: MoveFocus(Position - 1, -1);
    VK_DOWN: MoveFocus(Position + 1, 1);
    VK_LEFT, VK_RIGHT:
    begin
      if not AllowCollapse then
        Exit;
      Collapsed := Key = VK_LEFT;
    end;
    VK_RETURN, VK_SPACE: Activate(FFocusIndex);
    else Exit;
  end;
  Key := 0;
end;

initialization
  RegisterClass(TModernNavDrawer);

end.
