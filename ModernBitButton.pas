unit ModernBitButton;

{$mode objfpc}{$H+}
{$modeswitch nestedprocvars}

interface

uses
  Classes, Types, ActnList, Buttons, Controls, Forms, Graphics, GraphType, ImgList,
  Menus, LMessages, ModernBadge, ModernButton, ModernThemeManager;

type
  TModernBitButton = class;

  TModernBitButtonActionLink = class(TWinControlActionLink)
  protected
    FClientButton: TModernBitButton;
    procedure AssignClient(AClient: TObject); override;
    procedure SetChecked(Value: Boolean); override;
    procedure SetGroupIndex(Value: Integer); override;
    procedure SetImageIndex(Value: Integer); override;
  public
    function IsCheckedLinked: Boolean; override;
    function IsGroupIndexLinked: Boolean; override;
    function IsImageIndexLinked: Boolean; override;
  end;

  TModernBitButton = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FBadge: TModernBadge;
    FBadgeFont: TFont;
    FCustomBadgeFont: Boolean;
    FUpdatingBadgeFont: Boolean;
    FBadgePosition: TModernButtonBadgePosition;
    FDropDownMenu: TPopupMenu;
    FShowDropDownArrow: Boolean;
    FShowImage: Boolean;
    FLastSurface: TColor;
    FButtonGlyph: TButtonGlyph;
    FImages: TCustomImageList;
    FImageChangeLink: TChangeLink;
    FImageWidth: Integer;
    FImageIndexes: array[TButtonState] of TImageIndex;
    FStateColors: array[0..2] of TColor;
    FBorderColor: TColor;
    FFocusColor: TColor;
    FCornerRadius: Integer;
    FRoundedCorners: Boolean;
    FPrimary: Boolean;
    FTone: TModernBadgeTone;
    FFlat: Boolean;
    FTransparent: Boolean;
    FShowCaption: Boolean;
    FShowAccelChar: Boolean;
    FShowFocus: Boolean;
    FAlignment: TAlignment;
    FLayout: TButtonLayout;
    FMargin: Integer;
    FSpacing: Integer;
    FGroupIndex: Integer;
    FAllowAllUp: Boolean;
    FDown: Boolean;
    FDownLoaded: Boolean;
    FDefault: Boolean;
    FCancel: Boolean;
    FActive: Boolean;
    FModalResult: TModalResult;
    FKind: TBitBtnKind;
    FCaptionLoaded, FModalResultLoaded: Boolean;
    FRolesUpdateLocked: Boolean;
    FMouseInControl: Boolean;
    FPressed: Boolean;
    FSpaceDown: Boolean;
    function GetThemeManager: TModernThemeManager;
    procedure SetKind(Value: TBitBtnKind);
    function KindGlyphSide: Integer;
    procedure PaintKindGlyph(const Area: TRect; Ink: TColor);
    function GetKindCaption: TCaption;
    procedure SetKindCaption(const Value: TCaption);
    function StoreKindCaption: Boolean;
    function StoreModalResult: Boolean;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure SetDropDownMenu(AValue: TPopupMenu);
    procedure SetShowDropDownArrow(AValue: Boolean);
    procedure SetShowImage(AValue: Boolean);
    function GetShowBadge: Boolean;
    procedure SetShowBadge(AValue: Boolean);
    procedure SetBadgePosition(AValue: TModernButtonBadgePosition);
    function GetBadgeSize: TModernBadgeSize;
    procedure SetBadgeSize(AValue: TModernBadgeSize);
    function GetBadgeCaption: TCaption;
    procedure SetBadgeCaption(const AValue: TCaption);
    function GetBadgeColor: TColor;
    procedure SetBadgeColor(AValue: TColor);
    procedure SetBadgeFont(AValue: TFont);
    function StoreBadgeFont: Boolean;
    procedure SyncBadgeFont;
    procedure BadgeFontChanged(Sender: TObject);
    function GetBadgeTone: TModernBadgeTone;
    procedure SetBadgeTone(AValue: TModernBadgeTone);
    function GetBadgeVariant: TModernBadgeVariant;
    procedure SetBadgeVariant(AValue: TModernBadgeVariant);
    function GetGlyph: TBitmap;
    procedure SetGlyph(AValue: TBitmap);
    function IsGlyphStored: Boolean;
    function GetNumGlyphs: TNumGlyphs;
    procedure SetNumGlyphs(AValue: TNumGlyphs);
    function GetGlyphShowMode: TGlyphShowMode;
    procedure SetGlyphShowMode(AValue: TGlyphShowMode);
    procedure SetImages(AValue: TCustomImageList);
    procedure ImageChanged(Sender: TObject);
    function GetImageIndex(AState: TButtonState): TImageIndex;
    procedure SetImageIndex(AState: TButtonState; AValue: TImageIndex);
    procedure SetImageWidth(AValue: Integer);
    function GetStateColor(AIndex: Integer): TColor;
    procedure SetStateColor(AIndex: Integer; AValue: TColor);
    procedure SetBorderColor(AValue: TColor);
    procedure SetFocusColor(AValue: TColor);
    procedure SetCornerRadius(AValue: Integer);
    procedure SetRoundedCorners(AValue: Boolean);
    procedure SetPrimary(AValue: Boolean);
    procedure SetTone(AValue: TModernBadgeTone);
    procedure SetFlat(AValue: Boolean);
    procedure SetTransparent(AValue: Boolean);
    procedure SetShowCaption(AValue: Boolean);
    procedure SetShowAccelChar(AValue: Boolean);
    procedure SetShowFocus(AValue: Boolean);
    procedure SetAlignment(AValue: TAlignment);
    procedure SetLayout(AValue: TButtonLayout);
    procedure SetMargin(AValue: Integer);
    procedure SetSpacing(AValue: Integer);
    procedure SetGroupIndex(AValue: Integer);
    procedure SetAllowAllUp(AValue: Boolean);
    procedure SetDown(AValue: Boolean);
    procedure SetDefault(AValue: Boolean);
    procedure SetCancel(AValue: Boolean);
    procedure SetModalResult(AValue: TModalResult);
    procedure UpdateExclusive;
    procedure UpdateDefaultCancel;
    procedure UpdateFocus(AFocused: Boolean);
    function HasDropDownArrow: Boolean;
    function HasVisibleImage(AState: TButtonState): Boolean;
    function HasMainContent(AState: TButtonState): Boolean;
    function IsInlineBadgePosition: Boolean;
    function EffectiveBadgePosition: TModernButtonBadgePosition;
    function DropDownArrowWidth: Integer;
    function MeasureBadgeSize(ACanvas: TCanvas): TSize;
    function ResolveImage(AState: TButtonState; out AResolution: TScaledImageListResolution;
      out AIndex: Integer; out AEffect: TGraphicsDrawEffect): Boolean;
    procedure MeasureGlyphAndCaption(ACanvas: TCanvas; AState: TButtonState;
      out AGlyphSize, ATextSize, ATotalSize: TSize; out AEffectiveSpacing: Integer);
    function EffectiveFocusColor(APalette: TModernTheme): TColor;
    procedure PaintButtonFace(const ABounds: TRect; AState: TButtonState;
      out ASurface, AInk: TColor);
    procedure PaintCornerBadge;
    procedure CMUIActivate(var Message: TLMessage); message CM_UIACTIVATE;
    procedure CMParentColorChanged(var Message: TLMessage); message CM_PARENTCOLORCHANGED;
    procedure CMAppShowBtnGlyphChanged(var Message: TLMessage); message CM_APPSHOWBTNGLYPHCHANGED;
    procedure WMSetFocus(var Message: TLMSetFocus); message LM_SETFOCUS;
    procedure WMKillFocus(var Message: TLMKillFocus); message LM_KILLFOCUS;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    class function GetControlClassDefaultSize: TSize; override;
    function GetActionLinkClass: TControlActionLinkClass; override;
    procedure ActionChange(Sender: TObject; CheckDefaults: Boolean); override;
    function CurrentTheme: TModernTheme;
    procedure UpdateContentMetrics;
    function ScaleMetric(AValue: Integer): Integer;
    function MeasureCaption(ACanvas: TCanvas): TSize; virtual;
    function MeasureCaptionForWidth(ACanvas: TCanvas; AMaxWidth: Integer): TSize; virtual;
    procedure DrawCaption(const ARect: TRect; const AStyle: TTextStyle); virtual;
    procedure PaintContent(const ABounds: TRect; AState: TButtonState; AInk: TColor); virtual;
    function CurrentState: TButtonState; virtual;
    function AdjustStateFill(AState: TButtonState; Fill, RestFill: TColor): TColor; virtual;
    function EffectiveImageIndex: Integer; virtual;
    function EffectiveCanvasScale: Double; virtual;
    function IsFocusedForPaint: Boolean; virtual;
    function EffectiveSymbolColor(ALocalColor: TColor; AState: TButtonState): TColor; virtual;
    procedure SetParent(NewParent: TWinControl); override;
    procedure SetColor(Value: TColor); override;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure Paint; override;
    procedure TextChanged; override;
    procedure FontChanged(Sender: TObject); override;
    procedure EnabledChanged; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure CaptureChanged; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
    function DialogChar(var Message: TLMKey): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double); override;
    procedure Click; override;
    procedure DropDown; virtual;
    procedure ExecuteDefaultAction; override;
    procedure ExecuteCancelAction; override;
    procedure ActiveDefaultControlChanged(NewControl: TControl); override;
    procedure UpdateRolesForForm; override;
    property Active: Boolean read FActive;
  published
    property Action;
    property Align;
    property Alignment: TAlignment read FAlignment write SetAlignment default taCenter;
    property AllowAllUp: Boolean read FAllowAllUp write SetAllowAllUp default False;
    property Anchors;
    property AutoSize default False;
    property BadgeCaption: TCaption read GetBadgeCaption write SetBadgeCaption;
    property BadgeColor: TColor read GetBadgeColor write SetBadgeColor default clDefault;
    property BadgeFont: TFont read FBadgeFont write SetBadgeFont stored StoreBadgeFont;
    property BadgePosition: TModernButtonBadgePosition read FBadgePosition write SetBadgePosition default mbbpRight;
    property BadgeSize: TModernBadgeSize read GetBadgeSize write SetBadgeSize default mbsMedium;
    property BadgeTone: TModernBadgeTone read GetBadgeTone write SetBadgeTone default mbtNeutral;
    property BadgeVariant: TModernBadgeVariant read GetBadgeVariant write SetBadgeVariant default mbvSoft;
    property BiDiMode;
    property BorderColor: TColor read FBorderColor write SetBorderColor default clBtnShadow;
    property BorderSpacing;
    property Cancel: Boolean read FCancel write SetCancel default False;
    property Caption: TCaption read GetKindCaption write SetKindCaption stored StoreKindCaption;
    property Color default clBtnFace;
    property Constraints;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property Default: Boolean read FDefault write SetDefault default False;
    property DisabledColor: TColor index 2 read GetStateColor write SetStateColor default clBtnFace;
    property DisabledImageIndex: TImageIndex index bsDisabled read GetImageIndex write SetImageIndex default -1;
    property Down: Boolean read FDown write SetDown default False;
    property DragCursor;
    property DragKind;
    property DragMode;
    property DropDownMenu: TPopupMenu read FDropDownMenu write SetDropDownMenu;
    property Enabled;
    property Flat: Boolean read FFlat write SetFlat default False;
    property FocusColor: TColor read FFocusColor write SetFocusColor default clDefault;
    property Font;
    property Glyph: TBitmap read GetGlyph write SetGlyph stored IsGlyphStored;
    property GlyphShowMode: TGlyphShowMode read GetGlyphShowMode write SetGlyphShowMode default gsmAlways;
    property GroupIndex: Integer read FGroupIndex write SetGroupIndex default 0;
    property Hint;
    property HotImageIndex: TImageIndex index bsHot read GetImageIndex write SetImageIndex default -1;
    property HoverColor: TColor index 0 read GetStateColor write SetStateColor default clBtnHighlight;
    property ImageIndex: TImageIndex index bsUp read GetImageIndex write SetImageIndex default -1;
    property Images: TCustomImageList read FImages write SetImages;
    property ImageWidth: Integer read FImageWidth write SetImageWidth default 0;
    property Layout: TButtonLayout read FLayout write SetLayout default blGlyphLeft;
    property Margin: Integer read FMargin write SetMargin default -1;
    property Kind: TBitBtnKind read FKind write SetKind default bkCustom;
    property ModalResult: TModalResult read FModalResult write SetModalResult stored StoreModalResult;
    property NumGlyphs: TNumGlyphs read GetNumGlyphs write SetNumGlyphs default 1;
    property ParentBiDiMode;
    property ParentColor default False;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property PressedColor: TColor index 1 read GetStateColor write SetStateColor default clBtnShadow;
    property PressedImageIndex: TImageIndex index bsDown read GetImageIndex write SetImageIndex default -1;
    property Primary: Boolean read FPrimary write SetPrimary default False;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property SelectedImageIndex: TImageIndex index bsExclusive read GetImageIndex write SetImageIndex default -1;
    property ShowAccelChar: Boolean read FShowAccelChar write SetShowAccelChar default True;
    property ShowBadge: Boolean read GetShowBadge write SetShowBadge default False;
    property ShowCaption: Boolean read FShowCaption write SetShowCaption default True;
    property ShowDropDownArrow: Boolean read FShowDropDownArrow write SetShowDropDownArrow default True;
    property ShowFocus: Boolean read FShowFocus write SetShowFocus default True;
    property ShowHint;
    property ShowImage: Boolean read FShowImage write SetShowImage default True;
    property Spacing: Integer read FSpacing write SetSpacing default 4;
    property TabOrder;
    property TabStop default True;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Tone: TModernBadgeTone read FTone write SetTone default mbtNeutral;
    property Transparent: Boolean read FTransparent write SetTransparent default False;
    property Visible;
    property OnChangeBounds;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnResize;
    property OnStartDrag;
    property OnUTF8KeyPress;
  end;

implementation

uses
  SysUtils, Math, LCLIntf, LCLType, LCLProc;

type
  TModernButtonGlyphAccess = class(TButtonGlyph);

  TBitButtonClickGuard = class(TComponent)
  public
    Button: TModernBitButton;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  end;

procedure TBitButtonClickGuard.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent = Button) then
    Button := nil;
  inherited Notification(AComponent, Operation);
end;

{ TModernBitButtonActionLink }

procedure TModernBitButtonActionLink.AssignClient(AClient: TObject);
begin
  inherited AssignClient(AClient);
  FClientButton := AClient as TModernBitButton;
end;

function TModernBitButtonActionLink.IsCheckedLinked: Boolean;
begin
  Result := inherited IsCheckedLinked and (FClientButton.GroupIndex <> 0) and
    FClientButton.AllowAllUp and
    (FClientButton.Down = (Action as TCustomAction).Checked);
end;

function TModernBitButtonActionLink.IsGroupIndexLinked: Boolean;
begin
  Result := (Action is TCustomAction) and
    (FClientButton.GroupIndex = (Action as TCustomAction).GroupIndex);
end;

function TModernBitButtonActionLink.IsImageIndexLinked: Boolean;
begin
  Result := inherited IsImageIndexLinked and
    (FClientButton.ImageIndex = (Action as TCustomAction).ImageIndex);
end;

procedure TModernBitButtonActionLink.SetChecked(Value: Boolean);
begin
  if IsCheckedLinked then
    FClientButton.Down := Value;
end;

procedure TModernBitButtonActionLink.SetGroupIndex(Value: Integer);
begin
  if IsGroupIndexLinked then
    FClientButton.GroupIndex := Value;
end;

procedure TModernBitButtonActionLink.SetImageIndex(Value: Integer);
begin
  if IsImageIndexLinked then
    FClientButton.ImageIndex := Value;
end;

{ TModernBitButton }

class function TModernBitButton.GetControlClassDefaultSize: TSize;
begin
  Result := Size(75, 30);
end;

constructor TModernBitButton.Create(AOwner: TComponent);
var
  State: TButtonState;
begin
  inherited Create(AOwner);
  FButtonGlyph := TButtonGlyph.Create;
  FButtonGlyph.IsDesigning := csDesigning in ComponentState;
  FButtonGlyph.ShowMode := gsmAlways;
  FButtonGlyph.OnChange := @ImageChanged;
  FImageChangeLink := TChangeLink.Create;
  FImageChangeLink.OnChange := @ImageChanged;
  for State := Low(TButtonState) to High(TButtonState) do
    FImageIndexes[State] := -1;

  ControlStyle := ControlStyle - [csClickEvents, csDoubleClicks, csCaptureMouse, csOpaque] +
    [csHasDefaultAction, csHasCancelAction];
  Color := clBtnFace;
  ParentColor := False;
  ParentBackground := True;
  TabStop := True;
  AccessibleRole := larButton;

  FStateColors[0] := clBtnHighlight;
  FStateColors[1] := clBtnShadow;
  FStateColors[2] := clBtnFace;
  FBorderColor := clBtnShadow;
  FFocusColor := clDefault;
  FCornerRadius := 4;
  FRoundedCorners := True;
  FTone := mbtNeutral;
  FShowDropDownArrow := True;
  FShowImage := True;
  FShowCaption := True;
  FShowAccelChar := True;
  FShowFocus := True;
  FBadgePosition := mbbpRight;
  FLastSurface := clBtnFace;
  FAlignment := taCenter;
  FLayout := blGlyphLeft;
  FMargin := -1;
  FSpacing := 4;
  FModalResult := mrNone;

  FBadgeFont := TFont.Create;
  FBadgeFont.Assign(Font);
  FBadgeFont.OnChange := @BadgeFontChanged;
  FBadge := TModernBadge.Create(Self);
  FBadge.ControlStyle := FBadge.ControlStyle - [csSetCaption];
  FBadge.AutoSize := False;
  FBadge.Visible := False;
  SyncBadgeFont;

  SetInitialBounds(0, 0, GetControlClassDefaultSize.cx, GetControlClassDefaultSize.cy);
end;

destructor TModernBitButton.Destroy;
var
  Form: TCustomForm;
begin
  Form := GetParentForm(Self);
  if Form <> nil then
  begin
    FRolesUpdateLocked := True;
    try
      if Form.ActiveDefaultControl = Self then
        Form.ActiveDefaultControl := nil;
      if Form.DefaultControl = Self then
        Form.DefaultControl := nil;
      if Form.CancelControl = Self then
        Form.CancelControl := nil;
    finally
      FRolesUpdateLocked := False;
    end;
  end;
  SetDropDownMenu(nil);
  SetImages(nil);
  FImageChangeLink.Free;
  FButtonGlyph.Free;
  TModernControlTheme.Bind(Self, FThemeBinding, nil);
  FreeAndNil(FBadgeFont);
  inherited Destroy;
end;

function TModernBitButton.GetActionLinkClass: TControlActionLinkClass;
begin
  Result := TModernBitButtonActionLink;
end;

procedure TModernBitButton.ActionChange(Sender: TObject; CheckDefaults: Boolean);
var
  Act: TCustomAction;
begin
  inherited ActionChange(Sender, CheckDefaults);
  if Sender is TCustomAction then
  begin
    Act := TCustomAction(Sender);
    if not CheckDefaults or (GroupIndex = 0) then
      GroupIndex := Act.GroupIndex;
    if not CheckDefaults or not Down then
      Down := Act.Checked;
    if (Act.ActionList <> nil) and (Act.ActionList.Images <> nil) and
      (Act.ImageIndex >= 0) and (Act.ImageIndex < Act.ActionList.Images.Count) then
    begin
      if not CheckDefaults or (Images = nil) then
        Images := Act.ActionList.Images;
      if not CheckDefaults or (ImageIndex = -1) then
        ImageIndex := Act.ImageIndex;
    end;
  end;
end;

function TModernBitButton.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernBitButton.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

function TModernBitButton.CurrentTheme: TModernTheme;
begin
  Result := TModernControlTheme.PaletteOf(FThemeBinding);
end;

function TModernBitButton.EffectiveCanvasScale: Double;
begin
  Result := Max(1.0, GetCanvasScaleFactor);
end;

function TModernBitButton.IsFocusedForPaint: Boolean;
begin
  Result := Focused;
end;

function TModernBitButton.ScaleMetric(AValue: Integer): Integer;
begin
  if GetParentDesignControl(Self) = nil then
    Exit(AValue);
  Result := Scale96ToForm(AValue);
end;

procedure TModernBitButton.SetDropDownMenu(AValue: TPopupMenu);
begin
  if FDropDownMenu = AValue then
    Exit;
  if FDropDownMenu <> nil then
  begin
    if FDropDownMenu.PopupComponent = Self then
      FDropDownMenu.PopupComponent := nil;
    FDropDownMenu.RemoveFreeNotification(Self);
  end;
  FDropDownMenu := AValue;
  if FDropDownMenu <> nil then
    FDropDownMenu.FreeNotification(Self);
  UpdateContentMetrics;
end;

procedure TModernBitButton.SetShowDropDownArrow(AValue: Boolean);
begin
  if FShowDropDownArrow = AValue then
    Exit;
  FShowDropDownArrow := AValue;
  if FDropDownMenu <> nil then
    UpdateContentMetrics;
end;

procedure TModernBitButton.SetShowImage(AValue: Boolean);
begin
  if FShowImage = AValue then
    Exit;
  FShowImage := AValue;
  UpdateContentMetrics;
end;

function TModernBitButton.GetShowBadge: Boolean;
begin
  Result := (FBadge <> nil) and FBadge.Visible;
end;

procedure TModernBitButton.SetShowBadge(AValue: Boolean);
begin
  if (FBadge = nil) or (FBadge.Visible = AValue) then
    Exit;
  FBadge.Visible := AValue;
  UpdateContentMetrics;
end;

procedure TModernBitButton.SetBadgePosition(AValue: TModernButtonBadgePosition);
begin
  if FBadgePosition = AValue then
    Exit;
  FBadgePosition := AValue;
  if ShowBadge then
    UpdateContentMetrics;
end;

function TModernBitButton.GetBadgeSize: TModernBadgeSize;
begin
  if FBadge <> nil then
    Result := FBadge.BadgeSize
  else
    Result := mbsMedium;
end;

procedure TModernBitButton.SetBadgeSize(AValue: TModernBadgeSize);
begin
  if (FBadge = nil) or (FBadge.BadgeSize = AValue) then
    Exit;
  FBadge.BadgeSize := AValue;
  if ShowBadge then
    UpdateContentMetrics;
end;

function TModernBitButton.GetBadgeCaption: TCaption;
begin
  if FBadge <> nil then
    Result := FBadge.Caption
  else
    Result := '';
end;

procedure TModernBitButton.SetBadgeCaption(const AValue: TCaption);
begin
  if (FBadge = nil) or (FBadge.Caption = AValue) then
    Exit;
  FBadge.Caption := AValue;
  if ShowBadge then
    UpdateContentMetrics;
end;

function TModernBitButton.GetBadgeColor: TColor;
begin
  if FBadge <> nil then
    Result := FBadge.Color
  else
    Result := clDefault;
end;

procedure TModernBitButton.SetBadgeColor(AValue: TColor);
begin
  if (FBadge = nil) or (FBadge.Color = AValue) then
    Exit;
  FBadge.Color := AValue;
  if ShowBadge and (BadgeTone = mbtCustom) then
    Invalidate;
end;

procedure TModernBitButton.SetBadgeFont(AValue: TFont);
begin
  if AValue <> nil then
  begin
    FBadgeFont.Assign(AValue);
    Exit;
  end;
  if not FCustomBadgeFont then
    Exit;
  FCustomBadgeFont := False;
  SyncBadgeFont;
  if ShowBadge then
    UpdateContentMetrics;
end;

function TModernBitButton.StoreBadgeFont: Boolean;
begin
  Result := FCustomBadgeFont;
end;

procedure TModernBitButton.SyncBadgeFont;
begin
  if (FBadgeFont = nil) or FUpdatingBadgeFont then
    Exit;
  FUpdatingBadgeFont := True;
  try
    if FCustomBadgeFont then
      FBadgeFont.PixelsPerInch := Font.PixelsPerInch
    else
      FBadgeFont.Assign(Font);
  finally
    FUpdatingBadgeFont := False;
  end;
  if FBadge <> nil then
    FBadge.Font.Assign(FBadgeFont);
end;

procedure TModernBitButton.BadgeFontChanged(Sender: TObject);
begin
  if FUpdatingBadgeFont or (csDestroying in ComponentState) then
    Exit;
  FCustomBadgeFont := True;
  if FBadge <> nil then
    FBadge.Font.Assign(FBadgeFont);
  if ShowBadge and not (csLoading in ComponentState) then
    UpdateContentMetrics;
end;

function TModernBitButton.GetBadgeTone: TModernBadgeTone;
begin
  if FBadge <> nil then
    Result := FBadge.Tone
  else
    Result := mbtNeutral;
end;

procedure TModernBitButton.SetBadgeTone(AValue: TModernBadgeTone);
begin
  if (FBadge = nil) or (FBadge.Tone = AValue) then
    Exit;
  FBadge.Tone := AValue;
  if ShowBadge then
    Invalidate;
end;

function TModernBitButton.GetBadgeVariant: TModernBadgeVariant;
begin
  if FBadge <> nil then
    Result := FBadge.Variant
  else
    Result := mbvSoft;
end;

procedure TModernBitButton.SetBadgeVariant(AValue: TModernBadgeVariant);
begin
  if (FBadge = nil) or (FBadge.Variant = AValue) then
    Exit;
  FBadge.Variant := AValue;
  if ShowBadge then
    Invalidate;
end;

function TModernBitButton.GetGlyph: TBitmap;
begin
  Result := FButtonGlyph.Glyph;
end;

procedure TModernBitButton.SetGlyph(AValue: TBitmap);
begin
  FButtonGlyph.Glyph := AValue;
  UpdateContentMetrics;
end;

function TModernBitButton.IsGlyphStored: Boolean;
var
  Act: TCustomAction;
begin
  if Action is TCustomAction then
  begin
    Act := TCustomAction(Action);
    if (Act.ActionList <> nil) and (Act.ActionList.Images <> nil) and
      (Act.ImageIndex >= 0) and (Act.ImageIndex < Act.ActionList.Images.Count) then
      Exit(False);
  end;
  Result := (FButtonGlyph <> nil) and (FButtonGlyph.Glyph <> nil) and
    (not FButtonGlyph.Glyph.Empty) and (FButtonGlyph.Glyph.Width > 0) and
    (FButtonGlyph.Glyph.Height > 0);
end;

function TModernBitButton.GetNumGlyphs: TNumGlyphs;
begin
  Result := FButtonGlyph.NumGlyphs;
end;

procedure TModernBitButton.SetNumGlyphs(AValue: TNumGlyphs);
begin
  if FButtonGlyph.NumGlyphs = AValue then
    Exit;
  FButtonGlyph.NumGlyphs := AValue;
  UpdateContentMetrics;
end;

function TModernBitButton.GetGlyphShowMode: TGlyphShowMode;
begin
  Result := FButtonGlyph.ShowMode;
end;

procedure TModernBitButton.SetGlyphShowMode(AValue: TGlyphShowMode);
begin
  if FButtonGlyph.ShowMode = AValue then
    Exit;
  FButtonGlyph.ShowMode := AValue;
  UpdateContentMetrics;
end;

procedure TModernBitButton.SetImages(AValue: TCustomImageList);
begin
  if FImages = AValue then
    Exit;
  if FImages <> nil then
  begin
    FImages.UnRegisterChanges(FImageChangeLink);
    FImages.RemoveFreeNotification(Self);
  end;
  FImages := AValue;
  if FImages <> nil then
  begin
    FImages.FreeNotification(Self);
    FImages.RegisterChanges(FImageChangeLink);
  end;
  UpdateContentMetrics;
end;

procedure TModernBitButton.ImageChanged(Sender: TObject);
begin
  UpdateContentMetrics;
end;

function TModernBitButton.GetImageIndex(AState: TButtonState): TImageIndex;
begin
  Result := FImageIndexes[AState];
end;

procedure TModernBitButton.SetImageIndex(AState: TButtonState; AValue: TImageIndex);
begin
  if FImageIndexes[AState] = AValue then
    Exit;
  FImageIndexes[AState] := AValue;
  UpdateContentMetrics;
end;

procedure TModernBitButton.SetImageWidth(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FImageWidth = AValue then
    Exit;
  FImageWidth := AValue;
  UpdateContentMetrics;
end;

function TModernBitButton.GetStateColor(AIndex: Integer): TColor;
begin
  Result := FStateColors[AIndex];
end;

procedure TModernBitButton.SetStateColor(AIndex: Integer; AValue: TColor);
begin
  if FStateColors[AIndex] = AValue then
    Exit;
  FStateColors[AIndex] := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetBorderColor(AValue: TColor);
begin
  if FBorderColor = AValue then
    Exit;
  FBorderColor := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetFocusColor(AValue: TColor);
begin
  if FFocusColor = AValue then
    Exit;
  FFocusColor := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetCornerRadius(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, High(SmallInt));
  if FCornerRadius = AValue then
    Exit;
  FCornerRadius := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetRoundedCorners(AValue: Boolean);
begin
  if FRoundedCorners = AValue then
    Exit;
  FRoundedCorners := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetPrimary(AValue: Boolean);
begin
  if FPrimary = AValue then
    Exit;
  FPrimary := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetTone(AValue: TModernBadgeTone);
begin
  if FTone = AValue then
    Exit;
  FTone := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetFlat(AValue: Boolean);
begin
  if FFlat = AValue then
    Exit;
  FFlat := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetTransparent(AValue: Boolean);
begin
  if FTransparent = AValue then
    Exit;
  FTransparent := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetShowCaption(AValue: Boolean);
begin
  if FShowCaption = AValue then
    Exit;
  FShowCaption := AValue;
  UpdateContentMetrics;
end;

procedure TModernBitButton.SetShowAccelChar(AValue: Boolean);
begin
  if FShowAccelChar = AValue then
    Exit;
  FShowAccelChar := AValue;
  UpdateContentMetrics;
end;

procedure TModernBitButton.SetShowFocus(AValue: Boolean);
begin
  if FShowFocus = AValue then
    Exit;
  FShowFocus := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetAlignment(AValue: TAlignment);
begin
  if FAlignment = AValue then
    Exit;
  FAlignment := AValue;
  Invalidate;
end;

procedure TModernBitButton.SetLayout(AValue: TButtonLayout);
begin
  if FLayout = AValue then
    Exit;
  FLayout := AValue;
  UpdateContentMetrics;
end;

procedure TModernBitButton.SetMargin(AValue: Integer);
begin
  if AValue < -1 then
    AValue := -1;
  if FMargin = AValue then
    Exit;
  FMargin := AValue;
  UpdateContentMetrics;
end;

procedure TModernBitButton.SetSpacing(AValue: Integer);
begin
  if AValue < -1 then
    AValue := -1;
  if FSpacing = AValue then
    Exit;
  FSpacing := AValue;
  UpdateContentMetrics;
end;

procedure TModernBitButton.SetGroupIndex(AValue: Integer);
begin
  if FGroupIndex = AValue then
    Exit;
  FGroupIndex := AValue;
  if FGroupIndex = 0 then
    FDown := False;
  UpdateExclusive;
  Invalidate;
end;

procedure TModernBitButton.SetAllowAllUp(AValue: Boolean);
begin
  if FAllowAllUp = AValue then
    Exit;
  FAllowAllUp := AValue;
  UpdateExclusive;
end;

procedure TModernBitButton.SetDown(AValue: Boolean);
begin
  if csLoading in ComponentState then
  begin
    FDownLoaded := AValue;
    Exit;
  end;
  if FGroupIndex = 0 then
    AValue := False;
  if FDown = AValue then
    Exit;
  if FDown and not FAllowAllUp then
    Exit;
  FDown := AValue;
  if FDown then
    UpdateExclusive;
  Invalidate;
end;

procedure TModernBitButton.UpdateExclusive;
var
  I: Integer;
  Sibling: TControl;
  Other: TModernBitButton;
begin
  if (FGroupIndex = 0) or (Parent = nil) then
    Exit;
  for I := 0 to Parent.ControlCount - 1 do
  begin
    Sibling := Parent.Controls[I];
    if (Sibling <> Self) and (Sibling is TModernBitButton) then
    begin
      Other := TModernBitButton(Sibling);
      if Other.FGroupIndex = FGroupIndex then
      begin
        Other.FAllowAllUp := FAllowAllUp;
        if FDown and Other.FDown then
        begin
          Other.FDown := False;
          Other.Invalidate;
        end;
      end;
    end;
  end;
end;

procedure TModernBitButton.SetDefault(AValue: Boolean);
var
  Form: TCustomForm;
begin
  if FDefault = AValue then
    Exit;
  FDefault := AValue;
  Form := GetParentForm(Self);
  if Assigned(Form) then
  begin
    if AValue then
      Form.DefaultControl := Self
    else if Form.DefaultControl = Self then
      Form.DefaultControl := nil;
    if Form.ActiveDefaultControl = nil then
      FActive := FDefault;
  end
  else
    FActive := FDefault;
  Invalidate;
end;

procedure TModernBitButton.SetCancel(AValue: Boolean);
var
  Form: TCustomForm;
begin
  if FCancel = AValue then
    Exit;
  FCancel := AValue;
  Form := GetParentForm(Self);
  if Assigned(Form) then
  begin
    if AValue then
      Form.CancelControl := Self
    else if Form.CancelControl = Self then
      Form.CancelControl := nil;
  end;
end;

procedure TModernBitButton.SetKind(Value: TBitBtnKind);
begin
  if FKind = Value then Exit;
  FKind := Value;
  if not (csLoading in ComponentState) then
  begin
    if FKind <> bkCustom then
    begin
      Text := GetButtonCaption(BitBtnImages[FKind]);
      ModalResult := BitBtnModalResults[FKind];
    end;
    ImageChanged(Self);
  end;
end;

function TModernBitButton.GetKindCaption: TCaption;
begin
  Result := Text;
end;

procedure TModernBitButton.SetKindCaption(const Value: TCaption);
begin
  if csLoading in ComponentState then FCaptionLoaded := True;
  Text := Value;
end;

function TModernBitButton.StoreKindCaption: Boolean;
begin
  if FKind = bkCustom then Result := IsCaptionStored
  else Result := Caption <> GetButtonCaption(BitBtnImages[FKind]);
end;

function TModernBitButton.StoreModalResult: Boolean;
begin
  Result := ModalResult <> BitBtnModalResults[FKind];
end;

function TModernBitButton.KindGlyphSide: Integer;
begin
  Result := 0;
  if (FKind <> bkCustom) and FShowImage and TModernButtonGlyphAccess(FButtonGlyph).CanShow then
    Result := Max(1, Scale96ToFont(Max(16, ImageWidth)));
end;

procedure TModernBitButton.PaintKindGlyph(const Area: TRect; Ink: TColor);
const
  StrokeRadius = 0.95;
  RingRadius = 7.8;
type
  TSegment = record
    Origin, Delta: TPoint;
    InverseLengthSquared: Double;
  end;
var
  Segments: array[0..15] of TSegment;
  SegmentCount: Integer;
  Ring: Boolean;

  procedure AddPath(const Points: array of TPoint);
  var
    I, LengthSquared: Integer;
  begin
    for I := 0 to High(Points) - 1 do
      with Segments[SegmentCount] do
      begin
        Origin := Points[I];
        Delta := Point(Points[I + 1].X - Origin.X, Points[I + 1].Y - Origin.Y);
        LengthSquared := Sqr(Delta.X) + Sqr(Delta.Y);
        InverseLengthSquared := 0;
        if LengthSquared > 0 then InverseLengthSquared := 1 / LengthSquared;
        Inc(SegmentCount);
      end;
  end;

  function Covered(X, Y: Double): Boolean;
  var
    I: Integer;
    RelX, RelY, Projected, DistanceSquared: Double;
  begin
    if Ring then
    begin
      DistanceSquared := Sqr(X) + Sqr(Y);
      if (DistanceSquared >= Sqr(RingRadius - StrokeRadius)) and
        (DistanceSquared <= Sqr(RingRadius + StrokeRadius)) then Exit(True);
    end;
    if (FKind = bkAbort) and (Abs(X) <= 2.5) and (Abs(Y) <= 2.5) then Exit(True);
    for I := 0 to SegmentCount - 1 do
      with Segments[I] do
      begin
        RelX := X - Origin.X;
        RelY := Y - Origin.Y;
        Projected := EnsureRange((RelX * Delta.X + RelY * Delta.Y) * InverseLengthSquared, 0.0, 1.0);
        if Sqr(RelX - Projected * Delta.X) + Sqr(RelY - Projected * Delta.Y) <= Sqr(StrokeRadius) then
          Exit(True);
      end;
    Result := False;
  end;

begin
  SegmentCount := 0;
  Ring := FKind in [bkCancel, bkHelp, bkNo, bkYes];
  case FKind of
    bkCustom: Exit;
    bkAbort:
      AddPath([Point(-3, -8), Point(3, -8), Point(8, -3), Point(8, 3),
        Point(3, 8), Point(-3, 8), Point(-8, 3), Point(-8, -3), Point(-3, -8)]);
    bkAll:
      begin
        AddPath([Point(-8, -5), Point(-6, -3), Point(-3, -6)]);
        AddPath([Point(-8, 3), Point(-6, 5), Point(-3, 2)]);
        AddPath([Point(1, -4), Point(8, -4)]);
        AddPath([Point(1, 4), Point(8, 4)]);
      end;
    bkCancel:
      begin
        AddPath([Point(-3, -3), Point(3, 3)]);
        AddPath([Point(-3, 3), Point(3, -3)]);
      end;
    bkClose:
      begin
        AddPath([Point(-6, -6), Point(6, 6)]);
        AddPath([Point(-6, 6), Point(6, -6)]);
      end;
    bkHelp:
      begin
        AddPath([Point(-3, -2), Point(-3, -3), Point(-1, -5), Point(1, -5),
          Point(3, -3), Point(3, -2), Point(0, 0), Point(0, 1)]);
        AddPath([Point(0, 4), Point(0, 4)]);
      end;
    bkIgnore:
      begin
        AddPath([Point(-7, -6), Point(0, 0), Point(-7, 6)]);
        AddPath([Point(-1, -6), Point(6, 0), Point(-1, 6)]);
        AddPath([Point(8, -6), Point(8, 6)]);
      end;
    bkNo:
      AddPath([Point(-4, 0), Point(4, 0)]);
    bkNoToAll:
      begin
        AddPath([Point(-3, -8), Point(8, -8), Point(8, 4)]);
        AddPath([Point(-8, -4), Point(4, -4), Point(4, 8), Point(-8, 8), Point(-8, -4)]);
        AddPath([Point(-5, 2), Point(1, 2)]);
      end;
    bkOK:
      AddPath([Point(-7, 0), Point(-2, 5), Point(7, -5)]);
    bkRetry:
      begin
        AddPath([Point(7, 1), Point(5, 6), Point(0, 8), Point(-5, 6),
          Point(-8, 1), Point(-7, -4), Point(-3, -7), Point(2, -8), Point(7, -4)]);
        AddPath([Point(7, -8), Point(7, -4), Point(3, -4)]);
      end;
    bkYes:
      AddPath([Point(-4, 0), Point(-1, 3), Point(4, -3)]);
    bkYesToAll:
      begin
        AddPath([Point(-8, -2), Point(-5, 1), Point(1, -5)]);
        AddPath([Point(-3, 3), Point(0, 6), Point(8, -2)]);
      end;
  end;
  DrawModernGlyphMask(Canvas, Area, Ink, EffectiveCanvasScale, @Covered);
end;

procedure TModernBitButton.SetModalResult(AValue: TModalResult);
begin
  if csLoading in ComponentState then FModalResultLoaded := True;
  if FModalResult = AValue then
    Exit;
  FModalResult := AValue;
end;

procedure TModernBitButton.UpdateRolesForForm;
var
  Form: TCustomForm;
  NewRoles: TControlRolesForForm;
begin
  if FRolesUpdateLocked then
    Exit;
  Form := GetParentForm(Self);
  if not Assigned(Form) then
    Exit;
  NewRoles := Form.GetRolesForControl(Self);
  Default := crffDefault in NewRoles;
  Cancel := crffCancel in NewRoles;
end;

procedure TModernBitButton.UpdateDefaultCancel;
var
  Form: TCustomForm;
begin
  Form := GetParentForm(Self);
  if Assigned(Form) then
  begin
    FRolesUpdateLocked := True;
    try
      if FDefault then
        Form.DefaultControl := Self;
      if FCancel then
        Form.CancelControl := Self;
    finally
      FRolesUpdateLocked := False;
    end;
    if Form.ActiveDefaultControl = nil then
      FActive := FDefault
    else
      FActive := Form.ActiveDefaultControl = Self;
  end
  else
    FActive := FDefault;
  Invalidate;
end;

procedure TModernBitButton.ActiveDefaultControlChanged(NewControl: TControl);
var
  PrevActive: Boolean;
  Form: TCustomForm;
begin
  PrevActive := FActive;
  Form := GetParentForm(Self);
  if NewControl = Self then
  begin
    FActive := True;
    if Form <> nil then
      Form.ActiveDefaultControl := Self;
  end
  else if NewControl <> nil then
    FActive := False
  else
  begin
    FActive := FDefault;
    if (Form <> nil) and (Form.ActiveDefaultControl = Self) then
      Form.ActiveDefaultControl := nil;
  end;
  if PrevActive <> FActive then
    Invalidate;
end;

procedure TModernBitButton.UpdateFocus(AFocused: Boolean);
var
  Form: TCustomForm;
begin
  Form := GetParentForm(Self);
  if Form = nil then
    Exit;
  if AFocused then
  begin
    if (Form.ActiveControl = Self) or Focused then
      ActiveDefaultControlChanged(Self)
    else
      ActiveDefaultControlChanged(Form.ActiveControl);
  end
  else
    ActiveDefaultControlChanged(nil);
end;

procedure TModernBitButton.SetParent(NewParent: TWinControl);
var
  OldForm, NewForm: TCustomForm;
begin
  if Parent = NewParent then
    Exit;
  OldForm := GetParentForm(Self);
  if NewParent <> nil then
    NewForm := GetParentForm(NewParent)
  else
    NewForm := nil;
  if (OldForm <> nil) and (OldForm <> NewForm) then
  begin
    FRolesUpdateLocked := True;
    try
      if OldForm.ActiveDefaultControl = Self then
        OldForm.ActiveDefaultControl := nil;
      if OldForm.DefaultControl = Self then
        OldForm.DefaultControl := nil;
      if OldForm.CancelControl = Self then
        OldForm.CancelControl := nil;
    finally
      FRolesUpdateLocked := False;
    end;
  end;
  inherited SetParent(NewParent);
  if not (csLoading in ComponentState) and not (csDestroying in ComponentState) then
    UpdateDefaultCancel;
end;

procedure TModernBitButton.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := True;
  ControlStyle := ControlStyle - [csOpaque];
end;

procedure TModernBitButton.CreateWnd;
begin
  inherited CreateWnd;
  {$IFDEF LCLCocoa}
  PrepareModernAlphaWindow(Self);
  {$ENDIF}
  UpdateDefaultCancel;
end;

procedure TModernBitButton.Loaded;
begin
  inherited Loaded;
  if FKind <> bkCustom then
  begin
    if not FCaptionLoaded then Text := GetButtonCaption(BitBtnImages[FKind]);
    if not FModalResultLoaded then ModalResult := BitBtnModalResults[FKind];
  end;
  FCaptionLoaded := False;
  FModalResultLoaded := False;
  SyncBadgeFont;
  if FDownLoaded then
  begin
    FDownLoaded := False;
    SetDown(True);
  end;
  UpdateDefaultCancel;
  InvalidatePreferredSize;
  if AutoSize then
    AdjustSize;
  Invalidate;
end;

procedure TModernBitButton.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then
    Exit;
  if AComponent = FImages then
    SetImages(nil)
  else if AComponent = FDropDownMenu then
  begin
    FDropDownMenu := nil;
    UpdateContentMetrics;
  end;
end;

procedure TModernBitButton.ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double);
begin
  inherited ScaleFontsPPI(AToPPI, AProportion);
  if FBadgeFont <> nil then
  begin
    FUpdatingBadgeFont := True;
    try
      if FCustomBadgeFont then
        DoScaleFontPPI(FBadgeFont, AToPPI, AProportion)
      else
        FBadgeFont.Assign(Font);
    finally
      FUpdatingBadgeFont := False;
    end;
    if FBadge <> nil then
      FBadge.Font.Assign(FBadgeFont);
  end;
end;

procedure TModernBitButton.UpdateContentMetrics;
begin
  if (csLoading in ComponentState) or (csDestroying in ComponentState) then
    Exit;
  InvalidatePreferredSize;
  if AutoSize then
    AdjustSize;
  Invalidate;
end;

function TModernBitButton.HasDropDownArrow: Boolean;
begin
  Result := FShowDropDownArrow and (FDropDownMenu <> nil);
end;

function TModernBitButton.AdjustStateFill(AState: TButtonState; Fill, RestFill: TColor): TColor;
begin
  Result := Fill;
end;

function TModernBitButton.HasVisibleImage(AState: TButtonState): Boolean;
var
  Resolution: TScaledImageListResolution;
  ImgIndex: Integer;
  Effect: TGraphicsDrawEffect;
begin
  if FKind <> bkCustom then Exit(KindGlyphSide > 0);
  Result := FShowImage and ResolveImage(AState, Resolution, ImgIndex, Effect) and
    (Resolution.Width > 0) and (Resolution.Height > 0);
end;

function TModernBitButton.HasMainContent(AState: TButtonState): Boolean;
begin
  Result := HasVisibleImage(AState) or (ShowCaption and (Caption <> ''));
end;

function TModernBitButton.IsInlineBadgePosition: Boolean;
begin
  Result := FBadgePosition in [mbbpRight, mbbpLeft, mbbpTop, mbbpBottom];
end;

function TModernBitButton.EffectiveBadgePosition: TModernButtonBadgePosition;
begin
  Result := FBadgePosition;
  if not UseRightToLeftAlignment then
    Exit;
  case Result of
    mbbpRight:       Result := mbbpLeft;
    mbbpLeft:        Result := mbbpRight;
    mbbpTopRight:    Result := mbbpTopLeft;
    mbbpTopLeft:     Result := mbbpTopRight;
    mbbpBottomRight: Result := mbbpBottomLeft;
    mbbpBottomLeft:  Result := mbbpBottomRight;
  end;
end;

function TModernBitButton.DropDownArrowWidth: Integer;
begin
  Result := ScaleMetric(16);
end;

function TModernBitButton.MeasureBadgeSize(ACanvas: TCanvas): TSize;
var
  SavedFont: TFont;
  Bitmap: TBitmap;
begin
  Result := Size(0, 0);
  if FBadge = nil then
    Exit;
  SyncBadgeFont;
  if FBadge.Caption = '' then
  begin
    Result := FBadge.MeasureBadge(nil);
    Exit;
  end;
  if ACanvas <> nil then
  begin
    SavedFont := TFont.Create;
    try
      SavedFont.Assign(ACanvas.Font);
      Result := FBadge.MeasureBadge(ACanvas);
    finally
      ACanvas.Font.Assign(SavedFont);
      SavedFont.Free;
    end;
    Exit;
  end;
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(1, 1);
    Result := FBadge.MeasureBadge(Bitmap.Canvas);
  finally
    Bitmap.Free;
  end;
end;

function TModernBitButton.CurrentState: TButtonState;
begin
  if not IsEnabled then
    Exit(bsDisabled);
  if (FMouseInControl and FPressed) or FSpaceDown then
    Exit(bsDown);
  if FDown then
    Exit(bsExclusive);
  if FMouseInControl then
    Exit(bsHot);
  Result := bsUp;
end;

function TModernBitButton.EffectiveImageIndex: Integer;
begin
  Result := ImageIndex;
end;

function TModernBitButton.ResolveImage(AState: TButtonState;
  out AResolution: TScaledImageListResolution; out AIndex: Integer;
  out AEffect: TGraphicsDrawEffect): Boolean;
begin
  AIndex := -1;
  AEffect := gdeNormal;
  if not FShowImage or (FKind <> bkCustom) then Exit(False);
  if FImages <> nil then
  begin
    AResolution := FImages.ResolutionForPPI[ImageWidth, Font.PixelsPerInch, EffectiveCanvasScale];
    AIndex := FImageIndexes[AState];
    if AState = bsUp then
      AIndex := EffectiveImageIndex;
    if (AIndex < 0) or not AResolution.Valid or (AIndex >= AResolution.Count) then
    begin
      AIndex := EffectiveImageIndex;
      if AState = bsDisabled then
        AEffect := gdeDisabled;
    end;
  end;
  if ((AIndex < 0) or not AResolution.Valid or (AIndex >= AResolution.Count)) and
    (FButtonGlyph <> nil) then
    FButtonGlyph.GetImageIndexAndEffect(AState, Font.PixelsPerInch,
      EffectiveCanvasScale, AResolution, AIndex, AEffect);
  Result := (AIndex >= 0) and AResolution.Valid and (AIndex < AResolution.Count);
end;

function TModernBitButton.MeasureCaption(ACanvas: TCanvas): TSize;
var
  DisplayText: string;
begin
  if not ShowCaption or (Caption = '') then
    Exit(Size(0, 0));
  DisplayText := Caption;
  if ShowAccelChar then
    DeleteAmpersands(DisplayText);
  if DisplayText = '' then
    Exit(Size(0, 0));
  Result := ACanvas.TextExtent(DisplayText);
end;

function TModernBitButton.MeasureCaptionForWidth(ACanvas: TCanvas;
  AMaxWidth: Integer): TSize;
begin
  Result := MeasureCaption(ACanvas);
end;

procedure TModernBitButton.MeasureGlyphAndCaption(ACanvas: TCanvas; AState: TButtonState;
  out AGlyphSize, ATextSize, ATotalSize: TSize; out AEffectiveSpacing: Integer);
var
  Resolution: TScaledImageListResolution;
  Effect: TGraphicsDrawEffect;
  ImgIndex: Integer;
begin
  ATextSize := MeasureCaption(ACanvas);
  AGlyphSize := Size(KindGlyphSide, KindGlyphSide);
  if ResolveImage(AState, Resolution, ImgIndex, Effect) then
    AGlyphSize := Size(Resolution.Width, Resolution.Height);

  if (AGlyphSize.cx > 0) and (ATextSize.cx > 0) then
  begin
    if FSpacing < 0 then
      AEffectiveSpacing := ScaleMetric(4)
    else
      AEffectiveSpacing := ScaleMetric(FSpacing);
  end
  else
    AEffectiveSpacing := 0;

  if Layout in [blGlyphTop, blGlyphBottom] then
  begin
    ATotalSize.cx := Max(AGlyphSize.cx, ATextSize.cx);
    ATotalSize.cy := AGlyphSize.cy + ATextSize.cy + AEffectiveSpacing;
  end
  else
  begin
    ATotalSize.cx := AGlyphSize.cx + ATextSize.cx + AEffectiveSpacing;
    ATotalSize.cy := Max(AGlyphSize.cy, ATextSize.cy);
  end;
end;

procedure TModernBitButton.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  Bitmap: TBitmap;
  TextSize, ImageSize, BadgeSz: TSize;
  State: TButtonState;
  Resolution: TScaledImageListResolution;
  Effect: TGraphicsDrawEffect;
  ImgIndex, EffectiveSpacing, PadX, PadY, Gap, CornerInset: Integer;
  MainContent: Boolean;
begin
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(1, 1);
    Bitmap.Canvas.Font.Assign(Font);
    TextSize := MeasureCaption(Bitmap.Canvas);

    ImageSize := Size(KindGlyphSide, KindGlyphSide);
    if FShowImage and (FButtonGlyph <> nil) then
      for State := Low(TButtonState) to High(TButtonState) do
        if ResolveImage(State, Resolution, ImgIndex, Effect) then
        begin
          ImageSize.cx := Max(ImageSize.cx, Resolution.Width);
          ImageSize.cy := Max(ImageSize.cy, Resolution.Height);
        end;

    if (ImageSize.cx > 0) and (TextSize.cx > 0) then
    begin
      if FSpacing < 0 then
        EffectiveSpacing := ScaleMetric(4)
      else
        EffectiveSpacing := ScaleMetric(FSpacing);
    end
    else
      EffectiveSpacing := 0;

    if Layout in [blGlyphTop, blGlyphBottom] then
    begin
      PreferredWidth := Max(ImageSize.cx, TextSize.cx);
      PreferredHeight := ImageSize.cy + TextSize.cy + EffectiveSpacing;
    end
    else
    begin
      PreferredWidth := ImageSize.cx + TextSize.cx + EffectiveSpacing;
      PreferredHeight := Max(ImageSize.cy, TextSize.cy);
    end;

    MainContent := (ImageSize.cx > 0) or (TextSize.cx > 0);
    if FMargin >= 0 then
    begin
      PadX := ScaleMetric(FMargin);
      PadY := ScaleMetric(Max(4, Min(FMargin, 8)));
    end
    else
    begin
      PadX := ScaleMetric(10);
      PadY := ScaleMetric(5);
    end;
    if MainContent then
    begin
      Inc(PreferredWidth, 2 * PadX);
      Inc(PreferredHeight, 2 * PadY);
    end;

    Gap := ScaleMetric(4);
    if ShowBadge and (FBadge <> nil) then
    begin
      BadgeSz := MeasureBadgeSize(Bitmap.Canvas);
      if IsInlineBadgePosition then
      begin
        if FBadgePosition in [mbbpTop, mbbpBottom] then
        begin
          PreferredWidth := Max(PreferredWidth, BadgeSz.cx + 2 * Gap);
          if MainContent then
            Inc(PreferredHeight, BadgeSz.cy + Gap)
          else
            PreferredHeight := Max(PreferredHeight, BadgeSz.cy + 2 * Gap);
        end
        else
        begin
          if MainContent then
            Inc(PreferredWidth, BadgeSz.cx + Gap)
          else
            PreferredWidth := Max(PreferredWidth, BadgeSz.cx + 2 * Gap);
          PreferredHeight := Max(PreferredHeight, BadgeSz.cy + 2 * Gap);
        end;
      end
      else
      begin
        CornerInset := ScaleMetric(3);
        PreferredWidth := Max(PreferredWidth, BadgeSz.cx + 2 * CornerInset);
        PreferredHeight := Max(PreferredHeight, BadgeSz.cy + 2 * CornerInset);
      end;
    end;

    if HasDropDownArrow then
    begin
      if MainContent or (ShowBadge and IsInlineBadgePosition) then
        Inc(PreferredWidth, DropDownArrowWidth)
      else
        PreferredWidth := Max(PreferredWidth, ScaleMetric(20));
      PreferredHeight := Max(PreferredHeight, ScaleMetric(16));
    end;
  finally
    Bitmap.Free;
  end;

  PreferredWidth := Max(ScaleMetric(24), PreferredWidth);
  PreferredHeight := Max(ScaleMetric(26), PreferredHeight);
end;

function TModernBitButton.EffectiveFocusColor(APalette: TModernTheme): TColor;
begin
  if FFocusColor <> clDefault then
    Exit(FFocusColor);
  if APalette <> nil then
    Exit(APalette.FocusColor);
  Result := clHighlight;
end;

function TModernBitButton.EffectiveSymbolColor(ALocalColor: TColor; AState: TButtonState): TColor;
var
  Palette: TModernTheme;
  Background, EmphasisFill, EmphasisInk: TColor;

  function Luma(AColor: TColor): Integer;
  begin
    AColor := ColorToRGB(AColor);
    Result := (299 * Red(AColor) + 587 * Green(AColor) + 114 * Blue(AColor)) div 1000;
  end;

begin
  Palette := CurrentTheme;
  Background := ModernParentSurfaceColor(Self);
  if IsEnabled and ModernButtonEmphasis(Tone, Primary, Palette, Background, EmphasisFill, EmphasisInk) then
    Exit(EmphasisInk);
  if Palette <> nil then
  begin
    Result := Palette.TextColor;
    if not IsEnabled then
      Result := Palette.MutedTextColor
    else if (Palette.ButtonColor <> clDefault) and (Palette.ButtonColor <> clNone) and
      (AState = bsUp) and not Flat then
      Result := ModernContrastColor(Palette.ButtonColor);
    if Flat and (AState in [bsUp, bsDisabled]) then
    begin
      if Abs(Luma(Background) - Luma(Result)) < 96 then
        if Luma(Background) < 128 then
          Result := clWhite
        else
          Result := clBlack;
    end;
    Exit;
  end;
  if not IsEnabled then
    Exit(clGrayText);
  if ALocalColor = clDefault then
    Exit(clBtnText);
  Result := ALocalColor;
end;

procedure TModernBitButton.PaintButtonFace(const ABounds: TRect; AState: TButtonState;
  out ASurface, AInk: TColor);
var
  Backdrop, FillColor, RestFill, StrokeColor, EmphasisFill, EmphasisInk, FocusInk: TColor;
  UseEmphasis, FocusedPaint, ShowDefaultRing: Boolean;
  Palette: TModernTheme;
  Radius, MaxRadius, StrokeWidth, InnerRadius: Integer;
  InnerBounds: TRect;
  CanvasScale: Double;
begin
  Backdrop := ModernParentSurfaceColor(Self);
  ASurface := Backdrop;
  Palette := CurrentTheme;
  CanvasScale := EffectiveCanvasScale;
  AInk := EffectiveSymbolColor(Font.Color, AState);

  if (ABounds.Right <= ABounds.Left) or (ABounds.Bottom <= ABounds.Top) then
    Exit;

  MaxRadius := Min(ABounds.Right - ABounds.Left, ABounds.Bottom - ABounds.Top) div 2;
  Radius := 0;
  if RoundedCorners then
    Radius := Min(MaxRadius, ScaleMetric(FCornerRadius));

  {$IFDEF LCLCocoa}
  if (Radius > 0) or Flat or Transparent then
    ClearModernAlphaWindow(Self);
  {$ELSE}
  if not Transparent or (Radius > 0) or Flat then
    PaintModernSurface(Canvas, ABounds, Backdrop);
  {$ENDIF}

  UseEmphasis := IsEnabled and ModernButtonEmphasis(Tone, Primary, Palette, Backdrop, EmphasisFill, EmphasisInk);
  FocusedPaint := ShowFocus and IsFocusedForPaint and IsEnabled;
  ShowDefaultRing := IsEnabled and FActive and not FocusedPaint;
  FocusInk := EffectiveFocusColor(Palette);

  if Flat and (AState in [bsUp, bsDisabled]) and not UseEmphasis then
  begin
    if (FocusedPaint or ShowDefaultRing) and (FocusInk <> clNone) then
    begin
      StrokeWidth := Max(2, ScaleMetric(2));
      DrawModernRoundedRect(Canvas, ABounds, Radius, StrokeWidth, clNone, FocusInk,
        clNone, CanvasScale);
    end;
    Exit;
  end;

  case AState of
    bsDisabled:
      FillColor := DisabledColor;
    bsDown, bsExclusive:
      FillColor := PressedColor;
    bsHot:
      FillColor := HoverColor;
    else
      FillColor := Color;
  end;
  if Palette <> nil then
    case AState of
      bsDisabled:
        FillColor := Palette.CanvasColor;
      bsDown, bsExclusive:
        FillColor := Palette.SelectionColor;
      bsHot:
        FillColor := Palette.HoverColor;
      else
        FillColor := Palette.EffectiveButtonColor;
    end;

  if UseEmphasis then
  begin
    FillColor := EmphasisFill;
    if AState in [bsHot, bsDown, bsExclusive] then
      FillColor := ModernButtonToneShade(FillColor, EmphasisInk, AState in [bsDown, bsExclusive]);
  end;

  if FillColor = clDefault then
    FillColor := Color;
  if FillColor = clDefault then
    FillColor := GetRGBColorResolvingParent;

  if UseEmphasis then
    RestFill := EmphasisFill
  else if Palette <> nil then
    RestFill := Palette.EffectiveButtonColor
  else
    RestFill := Color;
  if (RestFill = clDefault) or (RestFill = clNone) then
    RestFill := Backdrop;
  FillColor := AdjustStateFill(AState, FillColor, RestFill);

  if FillColor <> clNone then
    ASurface := FillColor;

  StrokeWidth := Max(1, ScaleMetric(1));
  StrokeColor := BorderColor;
  if (Palette <> nil) and (StrokeColor <> clNone) then
    StrokeColor := Palette.BorderColor;
  if UseEmphasis and (StrokeColor <> clNone) then
  begin
    StrokeColor := FillColor;
    if AState in [bsHot, bsDown, bsExclusive] then
      StrokeColor := EmphasisInk;
  end;
  if StrokeColor = clDefault then
    StrokeColor := clBtnShadow;

  if FocusedPaint and (FocusInk <> clNone) then
  begin
    StrokeWidth := Max(2, ScaleMetric(2));
    StrokeColor := FocusInk;
  end
  else if ShowDefaultRing then
  begin
    StrokeWidth := Max(2, ScaleMetric(2));
    if UseEmphasis then
      StrokeColor := ModernButtonToneShade(FillColor, EmphasisInk, True)
    else if (Palette <> nil) and (Palette.EffectiveAccentColor <> clNone) then
      StrokeColor := Palette.EffectiveAccentColor
    else if FocusInk <> clNone then
      StrokeColor := FocusInk;
  end;

  if Radius > 0 then
    DrawModernRoundedRect(Canvas, ABounds, Radius, StrokeWidth, FillColor, StrokeColor,
      clNone, CanvasScale)
  else
  begin
    if FillColor <> clNone then
    begin
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := FillColor;
      Canvas.FillRect(ABounds);
    end;
    if (StrokeColor <> clNone) and (StrokeWidth > 0) then
      DrawModernRoundedRect(Canvas, ABounds, 0, StrokeWidth, clNone, StrokeColor,
        clNone, CanvasScale);
  end;

  // Keep focus clearly visible when FillColor matches FocusColor (e.g. Primary/Tone button).
  if FocusedPaint and UseEmphasis and (FocusInk <> clNone) and
    (ColorToRGB(StrokeColor) = ColorToRGB(FillColor)) then
  begin
    InnerBounds := ABounds;
    InflateRect(InnerBounds, -StrokeWidth, -StrokeWidth);
    if (InnerBounds.Right > InnerBounds.Left) and (InnerBounds.Bottom > InnerBounds.Top) then
    begin
      InnerRadius := Max(0, Radius - StrokeWidth);
      DrawModernRoundedRect(Canvas, InnerBounds, InnerRadius, Max(1, ScaleMetric(1)),
        clNone, EmphasisInk, clNone, CanvasScale);
    end;
  end;

  Canvas.Brush.Style := bsClear;
end;

procedure TModernBitButton.PaintContent(const ABounds: TRect; AState: TButtonState; AInk: TColor);
var
  Area, TextRect: TRect;
  Resolution: TScaledImageListResolution;
  Effect: TGraphicsDrawEffect;
  ImgIndex, EffectiveSpacing, PadX, PadY, PressOffset, TextWidth: Integer;
  GlyphSize, TextSize, TotalSize: TSize;
  HasGlyph, HasText: Boolean;
  EffLayout: TButtonLayout;
  OriginX, OriginY, GlyphX, GlyphY, TextX, TextY, SavedDC: Integer;
  Style: TTextStyle;
begin
  if (ABounds.Right <= ABounds.Left) or (ABounds.Bottom <= ABounds.Top) then
    Exit;

  Area := ABounds;
  if FMargin >= 0 then
  begin
    PadX := Min(ScaleMetric(FMargin), (Area.Right - Area.Left) div 2);
    PadY := Min(ScaleMetric(Max(2, Min(FMargin, 6))), (Area.Bottom - Area.Top) div 2);
  end
  else
  begin
    PadX := Min(ScaleMetric(6), (Area.Right - Area.Left) div 2);
    PadY := Min(ScaleMetric(2), (Area.Bottom - Area.Top) div 2);
  end;
  InflateRect(Area, -PadX, -PadY);
  if (Area.Right <= Area.Left) or (Area.Bottom <= Area.Top) then
    Exit;

  Canvas.Font.Assign(Font);
  Canvas.Font.Color := AInk;

  HasGlyph := ResolveImage(AState, Resolution, ImgIndex, Effect);
  if HasGlyph then
    GlyphSize := Size(Resolution.Width, Resolution.Height)
  else
    GlyphSize := Size(KindGlyphSide, KindGlyphSide);
  HasGlyph := GlyphSize.cx > 0;

  EffectiveSpacing := 0;
  if HasGlyph then
  begin
    if FSpacing < 0 then
      EffectiveSpacing := ScaleMetric(4)
    else
      EffectiveSpacing := ScaleMetric(FSpacing);
  end;

  EffLayout := BidiAdjustButtonLayout(UseRightToLeftReading, FLayout);
  TextWidth := Area.Right - Area.Left;
  if EffLayout in [blGlyphLeft, blGlyphRight] then
    TextWidth := Max(0, TextWidth - GlyphSize.cx - EffectiveSpacing);
  TextSize := MeasureCaptionForWidth(Canvas, TextWidth);
  HasText := (TextSize.cx > 0) and (TextSize.cy > 0);
  if not HasText then
    EffectiveSpacing := 0;

  TextSize.cx := Min(TextSize.cx, TextWidth);
  if EffLayout in [blGlyphTop, blGlyphBottom] then
  begin
    TotalSize.cx := Max(GlyphSize.cx, TextSize.cx);
    TotalSize.cy := GlyphSize.cy + TextSize.cy + EffectiveSpacing;
  end
  else
  begin
    TotalSize.cx := GlyphSize.cx + TextSize.cx + EffectiveSpacing;
    TotalSize.cy := Max(GlyphSize.cy, TextSize.cy);
  end;

  case FAlignment of
    taLeftJustify:
      OriginX := Area.Left;
    taRightJustify:
      OriginX := Area.Right - TotalSize.cx;
    else
      OriginX := Area.Left + (Area.Right - Area.Left - TotalSize.cx) div 2;
  end;
  OriginY := Area.Top + (Area.Bottom - Area.Top - TotalSize.cy) div 2;

  PressOffset := 0;
  if AState = bsDown then
    PressOffset := ScaleMetric(1);

  GlyphX := OriginX;
  GlyphY := OriginY;
  TextX := OriginX;
  TextY := OriginY;

  case EffLayout of
    blGlyphLeft:
      begin
        GlyphX := OriginX;
        GlyphY := Area.Top + (Area.Bottom - Area.Top - GlyphSize.cy) div 2;
        TextX := GlyphX + GlyphSize.cx + EffectiveSpacing;
        TextY := Area.Top + (Area.Bottom - Area.Top - TextSize.cy) div 2;
      end;
    blGlyphRight:
      begin
        TextX := OriginX;
        TextY := Area.Top + (Area.Bottom - Area.Top - TextSize.cy) div 2;
        GlyphX := TextX + TextSize.cx + EffectiveSpacing;
        GlyphY := Area.Top + (Area.Bottom - Area.Top - GlyphSize.cy) div 2;
      end;
    blGlyphTop:
      begin
        GlyphX := OriginX + (TotalSize.cx - GlyphSize.cx) div 2;
        GlyphY := OriginY;
        TextX := OriginX + (TotalSize.cx - Min(TextSize.cx, Area.Right - Area.Left)) div 2;
        TextY := GlyphY + GlyphSize.cy + EffectiveSpacing;
      end;
    blGlyphBottom:
      begin
        TextX := OriginX + (TotalSize.cx - Min(TextSize.cx, Area.Right - Area.Left)) div 2;
        TextY := OriginY;
        GlyphX := OriginX + (TotalSize.cx - GlyphSize.cx) div 2;
        GlyphY := TextY + TextSize.cy + EffectiveSpacing;
      end;
  end;

  Inc(GlyphX, PressOffset);
  Inc(GlyphY, PressOffset);
  Inc(TextX, PressOffset);
  Inc(TextY, PressOffset);

  SavedDC := SaveDC(Canvas.Handle);
  try
    IntersectClipRect(Canvas.Handle, Area.Left, Area.Top, Area.Right, Area.Bottom);
    if HasGlyph then
      if FKind <> bkCustom then
        PaintKindGlyph(Bounds(GlyphX, GlyphY, GlyphSize.cx, GlyphSize.cy), AInk)
      else
        Resolution.Draw(Canvas, GlyphX, GlyphY, ImgIndex, Effect);

    if HasText then
    begin
      if EffLayout in [blGlyphTop, blGlyphBottom] then
        TextRect := Rect(Area.Left, TextY, Area.Right, Min(Area.Bottom, TextY + TextSize.cy + 2))
      else
        TextRect := Rect(TextX, Area.Top + PressOffset,
          Min(Area.Right, TextX + TextSize.cx + 1), Area.Bottom + PressOffset);

      if (TextRect.Right > TextRect.Left) and (TextRect.Bottom > TextRect.Top) then
      begin
        Style := Canvas.TextStyle;
        if EffLayout in [blGlyphTop, blGlyphBottom] then
          Style.Alignment := FAlignment
        else
          Style.Alignment := taLeftJustify;
        Style.Layout := tlCenter;
        Style.SingleLine := True;
        Style.Clipping := True;
        Style.EndEllipsis := True;
        Style.ShowPrefix := FShowAccelChar;
        Style.RightToLeft := UseRightToLeftReading;
        Canvas.Brush.Style := bsClear;
        DrawCaption(TextRect, Style);
      end;
    end;
  finally
    RestoreDC(Canvas.Handle, SavedDC);
  end;
end;

procedure TModernBitButton.DrawCaption(const ARect: TRect; const AStyle: TTextStyle);
var
  TextRect: TRect;
begin
  TextRect := ARect;
  Canvas.TextRect(TextRect, TextRect.Left, TextRect.Top, Caption, AStyle);
end;

procedure TModernBitButton.PaintCornerBadge;
var
  BadgeSz: TSize;
  BadgeRect: TRect;
  SavedFont: TFont;
  Inset: Integer;
  Pos: TModernButtonBadgePosition;
begin
  if (FBadge = nil) or not ShowBadge or (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  SavedFont := TFont.Create;
  try
    SavedFont.Assign(Canvas.Font);
    BadgeSz := MeasureBadgeSize(Canvas);
    Canvas.Font.Assign(SavedFont);
    Inset := ScaleMetric(3);
    if (BadgeSz.cx + 2 * Inset > ClientWidth) or (BadgeSz.cy + 2 * Inset > ClientHeight) then
      Inset := ScaleMetric(1);
    if (BadgeSz.cx + 2 * Inset > ClientWidth) or (BadgeSz.cy + 2 * Inset > ClientHeight) then
      Exit;
    Pos := EffectiveBadgePosition;
    case Pos of
      mbbpTopLeft:
      begin
        BadgeRect.Left := Inset;
        BadgeRect.Top := Inset;
      end;
      mbbpTopRight:
      begin
        BadgeRect.Left := ClientWidth - Inset - BadgeSz.cx;
        BadgeRect.Top := Inset;
      end;
      mbbpBottomLeft:
      begin
        BadgeRect.Left := Inset;
        BadgeRect.Top := ClientHeight - Inset - BadgeSz.cy;
      end;
      mbbpBottomRight:
      begin
        BadgeRect.Left := ClientWidth - Inset - BadgeSz.cx;
        BadgeRect.Top := ClientHeight - Inset - BadgeSz.cy;
      end;
      else
        Exit;
    end;
    BadgeRect.Right := BadgeRect.Left + BadgeSz.cx;
    BadgeRect.Bottom := BadgeRect.Top + BadgeSz.cy;
    FBadge.DrawBadge(Canvas, BadgeRect, FLastSurface, EffectiveCanvasScale, IsEnabled, CurrentTheme);
  finally
    Canvas.Font.Assign(SavedFont);
    SavedFont.Free;
  end;
end;

procedure TModernBitButton.Paint;
var
  State: TButtonState;
  Surface, Ink: TColor;
  ContentRect, BadgeRect, ArrowRect: TRect;
  BadgeSz, GlyphSize, TextSize, TotalSize: TSize;
  SavedFont: TFont;
  Gap, ContentW, ContentH, EffSpacing: Integer;
  ArrowStrip, EdgePad, ChevronBox, Stroke, HalfSpan, HalfDepth: Integer;
  BadgePos: TModernButtonBadgePosition;
  MainContent, HasInlineBadge: Boolean;
begin
  State := CurrentState;
  ContentRect := ClientRect;
  PaintButtonFace(ContentRect, State, Surface, Ink);
  FLastSurface := Surface;

  MainContent := HasMainContent(State);
  HasInlineBadge := ShowBadge and (FBadge <> nil) and IsInlineBadgePosition;

  if HasDropDownArrow then
  begin
    Stroke := Max(1, ScaleMetric(1));
    if not MainContent and not HasInlineBadge then
    begin
      HalfSpan := Min(ScaleMetric(4), (ContentRect.Right - ContentRect.Left - Stroke - 2) div 2);
      HalfDepth := Min(ScaleMetric(2), (ContentRect.Bottom - ContentRect.Top - Stroke - 2) div 2);
      if (HalfSpan >= 1) and (HalfDepth >= 1) then
        DrawModernChevron(Canvas, ContentRect, HalfSpan, HalfDepth, Stroke,
          Ink, mcdDown, EffectiveCanvasScale);
    end
    else
    begin
      ArrowStrip := Min(DropDownArrowWidth, ContentRect.Right - ContentRect.Left);
      EdgePad := ScaleMetric(4);
      ChevronBox := ScaleMetric(10);
      if UseRightToLeftAlignment then
      begin
        ArrowRect := Rect(ContentRect.Left + EdgePad, ContentRect.Top,
          Min(ContentRect.Right, ContentRect.Left + EdgePad + ChevronBox), ContentRect.Bottom);
        Inc(ContentRect.Left, ArrowStrip);
      end
      else
      begin
        ArrowRect := Rect(Max(ContentRect.Left, ContentRect.Right - EdgePad - ChevronBox),
          ContentRect.Top, ContentRect.Right - EdgePad, ContentRect.Bottom);
        Dec(ContentRect.Right, ArrowStrip);
      end;
      if ContentRect.Right < ContentRect.Left then
        ContentRect.Right := ContentRect.Left;
      HalfSpan := Min(ScaleMetric(4), (ArrowRect.Right - ArrowRect.Left - Stroke) div 2);
      HalfDepth := Min(ScaleMetric(2), (ArrowRect.Bottom - ArrowRect.Top - Stroke - 2) div 2);
      if (HalfSpan >= 1) and (HalfDepth >= 1) then
        DrawModernChevron(Canvas, ArrowRect, HalfSpan, HalfDepth, Stroke,
          Ink, mcdDown, EffectiveCanvasScale);
    end;
  end;

  if HasInlineBadge and (ContentRect.Right > ContentRect.Left) and (ContentRect.Bottom > ContentRect.Top) then
  begin
    SavedFont := TFont.Create;
    try
      SavedFont.Assign(Canvas.Font);
      Canvas.Font.Assign(Font);
      MeasureGlyphAndCaption(Canvas, State, GlyphSize, TextSize, TotalSize, EffSpacing);
      BadgeSz := MeasureBadgeSize(Canvas);
      Canvas.Font.Assign(SavedFont);

      if not MainContent then
      begin
        if (BadgeSz.cx <= ContentRect.Right - ContentRect.Left) and
          (BadgeSz.cy <= ContentRect.Bottom - ContentRect.Top) then
        begin
          BadgeRect.Left := (ContentRect.Left + ContentRect.Right - BadgeSz.cx) div 2;
          BadgeRect.Top := (ContentRect.Top + ContentRect.Bottom - BadgeSz.cy) div 2;
          BadgeRect.Right := BadgeRect.Left + BadgeSz.cx;
          BadgeRect.Bottom := BadgeRect.Top + BadgeSz.cy;
          FBadge.DrawBadge(Canvas, BadgeRect, Surface, EffectiveCanvasScale, IsEnabled, CurrentTheme);
        end;
      end
      else
      begin
        Gap := ScaleMetric(4);
        BadgePos := EffectiveBadgePosition;
        ContentW := TotalSize.cx + 2 * ScaleMetric(6);
        ContentH := TotalSize.cy + 2 * ScaleMetric(2);

        if BadgePos in [mbbpLeft, mbbpRight] then
        begin
          ContentW := Min(ContentW, ContentRect.Right - ContentRect.Left - BadgeSz.cx - Gap);
          if (ContentW > 0) and (BadgeSz.cy <= ContentRect.Bottom - ContentRect.Top) then
          begin
            ContentRect.Left := ContentRect.Left +
              (ContentRect.Right - ContentRect.Left - ContentW - BadgeSz.cx - Gap) div 2;
            BadgeRect.Left := ContentRect.Left;
            if BadgePos = mbbpRight then
              BadgeRect.Left := ContentRect.Left + ContentW + Gap
            else
              Inc(ContentRect.Left, BadgeSz.cx + Gap);
            ContentRect.Right := ContentRect.Left + ContentW;
            BadgeRect.Top := (ContentRect.Top + ContentRect.Bottom - BadgeSz.cy) div 2;
            BadgeRect.Right := BadgeRect.Left + BadgeSz.cx;
            BadgeRect.Bottom := BadgeRect.Top + BadgeSz.cy;
            FBadge.DrawBadge(Canvas, BadgeRect, Surface, EffectiveCanvasScale, IsEnabled, CurrentTheme);
          end;
        end
        else
        begin
          ContentH := Min(ContentH, ContentRect.Bottom - ContentRect.Top - BadgeSz.cy - Gap);
          if (ContentH > 0) and (BadgeSz.cx <= ContentRect.Right - ContentRect.Left) then
          begin
            ContentRect.Top := ContentRect.Top +
              (ContentRect.Bottom - ContentRect.Top - ContentH - BadgeSz.cy - Gap) div 2;
            BadgeRect.Top := ContentRect.Top;
            if BadgePos = mbbpBottom then
              BadgeRect.Top := ContentRect.Top + ContentH + Gap
            else
              Inc(ContentRect.Top, BadgeSz.cy + Gap);
            ContentRect.Bottom := ContentRect.Top + ContentH;
            BadgeRect.Left := (ContentRect.Left + ContentRect.Right - BadgeSz.cx) div 2;
            BadgeRect.Right := BadgeRect.Left + BadgeSz.cx;
            BadgeRect.Bottom := BadgeRect.Top + BadgeSz.cy;
            FBadge.DrawBadge(Canvas, BadgeRect, Surface, EffectiveCanvasScale, IsEnabled, CurrentTheme);
          end;
        end;
        PaintContent(ContentRect, State, Ink);
      end;
    finally
      Canvas.Font.Assign(SavedFont);
      SavedFont.Free;
    end;
  end
  else
    PaintContent(ContentRect, State, Ink);

  if ShowBadge and not IsInlineBadgePosition then
    PaintCornerBadge;
end;

procedure TModernBitButton.TextChanged;
begin
  inherited TextChanged;
  UpdateContentMetrics;
end;

procedure TModernBitButton.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  SyncBadgeFont;
  UpdateContentMetrics;
end;

procedure TModernBitButton.EnabledChanged;
begin
  inherited EnabledChanged;
  if not IsEnabled then
  begin
    FPressed := False;
    FSpaceDown := False;
    FMouseInControl := False;
    if MouseCapture then
      MouseCapture := False;
  end;
  Invalidate;
end;

procedure TModernBitButton.DoEnter;
begin
  UpdateFocus(True);
  Invalidate;
  inherited DoEnter;
end;

procedure TModernBitButton.DoExit;
begin
  FPressed := False;
  FSpaceDown := False;
  if MouseCapture then
    MouseCapture := False;
  UpdateFocus(False);
  Invalidate;
  inherited DoExit;
end;

procedure TModernBitButton.CaptureChanged;
begin
  if not MouseCapture then
  begin
    FPressed := False;
    Invalidate;
  end;
  inherited CaptureChanged;
end;

procedure TModernBitButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and IsEnabled then
  begin
    if CanFocus then
      SetFocus;
    FMouseInControl := PtInRect(ClientRect, Point(X, Y));
    FPressed := FMouseInControl;
    if FPressed and HandleAllocated then
      MouseCapture := True;
    Invalidate;
  end;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TModernBitButton.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Inside: Boolean;
begin
  Inside := PtInRect(ClientRect, Point(X, Y));
  if Inside <> FMouseInControl then
  begin
    FMouseInControl := Inside;
    Invalidate;
  end;
  inherited MouseMove(Shift, X, Y);
end;

procedure TModernBitButton.MouseLeave;
begin
  if FMouseInControl then
  begin
    FMouseInControl := False;
    Invalidate;
  end;
  inherited MouseLeave;
end;

procedure TModernBitButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  DoClick, Inside: Boolean;
begin
  DoClick := False;
  if Button = mbLeft then
  begin
    Inside := PtInRect(ClientRect, Point(X, Y));
    DoClick := FPressed and Inside;
    FPressed := False;
    FMouseInControl := Inside;
    if MouseCapture then
      MouseCapture := False;
    Invalidate;
  end;
  inherited MouseUp(Button, Shift, X, Y);
  if DoClick and IsEnabled then
    Click;
end;

procedure TModernBitButton.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if not IsEnabled or (Key = 0) then
    Exit;
  if (FDropDownMenu <> nil) and
    (((Shift = []) and (Key = VK_F4)) or ((Shift = [ssAlt]) and (Key = VK_DOWN))) then
  begin
    Key := 0;
    DropDown;
  end
  else if (Shift = []) and (Key = VK_SPACE) then
  begin
    FSpaceDown := True;
    Key := 0;
    Invalidate;
  end
  else if (Shift = []) and (Key = VK_RETURN) then
  begin
    Key := 0;
    Click;
  end;
end;

procedure TModernBitButton.KeyUp(var Key: Word; Shift: TShiftState);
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
    Invalidate;
    if IsEnabled and (Focused or IsFocusedForPaint) then
      Click;
  end;
end;

function TModernBitButton.DialogChar(var Message: TLMKey): Boolean;
begin
  if ShowAccelChar and ShowCaption and IsAccel(Message.CharCode, Caption) and
    IsEnabled and Visible and CanFocus then
  begin
    SetFocus;
    Click;
    Result := True;
  end
  else
    Result := inherited DialogChar(Message);
end;

procedure TModernBitButton.Click;
var
  Form: TCustomForm;
  Guard: TBitButtonClickGuard;
begin
  if FGroupIndex <> 0 then
  begin
    if not FDown then
      SetDown(True)
    else if FAllowAllUp then
      SetDown(False);
  end;
  if FModalResult <> mrNone then
  begin
    Form := GetParentForm(Self);
    if Form <> nil then
      Form.ModalResult := FModalResult;
  end;
  if (FDropDownMenu = nil) or not IsEnabled then
  begin
    inherited Click;
    Exit;
  end;
  Guard := TBitButtonClickGuard.Create(nil);
  try
    Guard.Button := Self;
    FreeNotification(Guard);
    inherited Click;
    if (Guard.Button <> nil) and Guard.Button.IsEnabled and
      (Guard.Button.FDropDownMenu <> nil) and not (csDestroying in Guard.Button.ComponentState) then
      Guard.Button.DropDown;
  finally
    if Guard.Button <> nil then
      Guard.Button.RemoveFreeNotification(Guard);
    Guard.Free;
  end;
end;

procedure TModernBitButton.DropDown;
var
  Origin: TPoint;
begin
  if not IsEnabled or (FDropDownMenu = nil) or (Parent = nil) then
    Exit;
  Origin := ClientToScreen(Point(0, ClientHeight + ScaleMetric(2)));
  FDropDownMenu.PopupComponent := Self;
  FDropDownMenu.PopUp(Origin.X, Origin.Y);
end;

procedure TModernBitButton.ExecuteDefaultAction;
begin
  if (FActive or FDefault) and IsEnabled and Visible then
    Click;
end;

procedure TModernBitButton.ExecuteCancelAction;
begin
  if FCancel and IsEnabled and Visible then
    Click;
end;

procedure TModernBitButton.CMUIActivate(var Message: TLMessage);
begin
  UpdateFocus(True);
  Invalidate;
end;

procedure TModernBitButton.CMParentColorChanged(var Message: TLMessage);
begin
  inherited;
  Invalidate;
end;

procedure TModernBitButton.CMAppShowBtnGlyphChanged(var Message: TLMessage);
begin
  if (FButtonGlyph <> nil) and (FButtonGlyph.ShowMode = gsmApplication) then
  begin
    FButtonGlyph.Refresh;
    UpdateContentMetrics;
  end;
end;

procedure TModernBitButton.WMSetFocus(var Message: TLMSetFocus);
begin
  inherited;
  UpdateFocus(True);
  Invalidate;
end;

procedure TModernBitButton.WMKillFocus(var Message: TLMKillFocus);
begin
  inherited;
  if Message.FocusedWnd <> Handle then
    UpdateFocus(False);
  Invalidate;
end;

procedure TModernBitButton.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  if Message.CharCode = VK_RETURN then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

end.
