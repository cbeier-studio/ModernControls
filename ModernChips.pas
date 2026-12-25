unit ModernChips;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, Graphics, ImgList, StdCtrls, Types, LCLType, LMessages,
  ModernThemeManager, ModernEdit, ModernScrollBox, Menus;

type
  TModernChipKind = (mckAssist, mckFilter, mckInput, mckSuggestion);
  TModernChipsLayout = (mclWrap, mclHorizontal);

  TCustomModernChips = class;
  TModernChipColorMode = (mccSingleColor, mccPalette);

  TModernChipColor = class(TCollectionItem)
  private
    FColor: TColor;
    procedure SetColor(Value: TColor);
  public
    constructor Create(ACollection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
  published
    property Color: TColor read FColor write SetColor default clDefault;
  end;

  TModernChipColors = class(TOwnedCollection)
  private
    function GetColor(Index: Integer): TModernChipColor;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TPersistent);
    function Add: TModernChipColor;
    property Items[Index: Integer]: TModernChipColor read GetColor; default;
  end;

  TModernChip = class(TCustomControl)
  private
    FKind: TModernChipKind;
    FSelected, FRemovable, FElevated, FHovered: Boolean;
    FImages: TCustomImageList;
    FImageIndex: TImageIndex;
    FThemeBinding: TModernControlTheme;
    FOnRemove, FOnChipSelected, FOnChipRemoved: TNotifyEvent;
    FHost: TCustomModernChips;
    FID: string;
    FData: Pointer;
    FIndex, FColorIndex, FCornerRadius, FPadding: Integer;
    FShowBorder, FAddedNotified: Boolean;
    FStateColors: array[0..5] of TColor;
    FGlyph: TBitmap;
    FImageWidth: Integer;
    FOnSelect: TNotifyEvent;
    FImageLink: TChangeLink;
    FRemovalSerial: PtrInt;
    function EffectiveStateColor(Index: Integer): TColor;
    function GetStateColor(Index: Integer): TColor;
    procedure SetStateColor(Index: Integer; Value: TColor);
    procedure SetMetric(Index, Value: Integer);
    procedure SetColorIndex(Value: Integer);
    procedure SetShowBorder(Value: Boolean);
    procedure SetGlyph(Value: TBitmap);
    procedure SetImageWidth(Value: Integer);
    procedure ImageChanged(Sender: TObject);
    function BitmapSize: TSize;
    procedure MetricsChanged;
    procedure RequestRemove;
    procedure SetKind(Value: TModernChipKind);
    procedure SetSelected(Value: Boolean);
    procedure SetRemovable(Value: Boolean);
    procedure SetElevated(Value: Boolean);
    procedure SetImages(Value: TCustomImageList);
    procedure SetImageIndex(Value: TImageIndex);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
    function ShadowInsets: TRect;
    function BodyRect: TRect;
    function CloseWidth: Integer;
    function HasImage: Boolean;
  protected
    procedure Paint; override;
    procedure SetColor(Value: TColor); override;
    {$IFDEF LCLCocoa}procedure CreateWnd; override;{$ENDIF}
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure TextChanged; override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Click; override;
    property Data: Pointer read FData write FData;
  published
    property SelectedBorderColor: TColor index 0 read GetStateColor write SetStateColor default clDefault;
    property SelectedFillColor: TColor index 1 read GetStateColor write SetStateColor default clDefault;
    property SelectedTextColor: TColor index 2 read GetStateColor write SetStateColor default clDefault;
    property UnselectedBorderColor: TColor index 3 read GetStateColor write SetStateColor default clDefault;
    property UnselectedFillColor: TColor index 4 read GetStateColor write SetStateColor default clDefault;
    property UnselectedTextColor: TColor index 5 read GetStateColor write SetStateColor default clDefault;
    property ID: string read FID write FID;
    property Index: Integer read FIndex write FIndex default -1;
    property ColorIndex: Integer read FColorIndex write SetColorIndex default -1;
    property ShowBorder: Boolean read FShowBorder write SetShowBorder default True;
    property CornerRadius: Integer index 0 read FCornerRadius write SetMetric default 8;
    property Padding: Integer index 1 read FPadding write SetMetric default 12;
    property OnSelect: TNotifyEvent read FOnSelect write FOnSelect;
    property OnChipSelected: TNotifyEvent read FOnChipSelected write FOnChipSelected;
    property OnChipRemoved: TNotifyEvent read FOnChipRemoved write FOnChipRemoved;
    property Kind: TModernChipKind read FKind write SetKind default mckAssist;
    property Selected: Boolean read FSelected write SetSelected default False;
    property Removable: Boolean read FRemovable write SetRemovable default False;
    property Elevated: Boolean read FElevated write SetElevated default False;
    property Glyph: TBitmap read FGlyph write SetGlyph;
    property ImageWidth: Integer read FImageWidth write SetImageWidth default 0;
    property Images: TCustomImageList read FImages write SetImages;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnRemove: TNotifyEvent read FOnRemove write FOnRemove;
    property Align;
    property Anchors;
    property AutoSize default True;
    property BorderSpacing;
    property Caption;
    property Constraints;
    property Enabled;
    property Font;
    property ParentFont;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnClick;
    property OnDblClick;
    property OnContextPopup;
    property OnResize;
    property OnChangeBounds;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyUp;
    property OnKeyPress;
    property OnUTF8KeyPress;
    property PopupMenu;
    property Hint;
    property ShowHint;
    property ParentShowHint;
  end;

  TModernChipClickEvent = procedure(Sender: TObject; Index: Integer; Chip: TModernChip) of object;

  TModernChipArray = array of TModernChip;
  TModernChipIDs = array of string;

  TCustomModernChips = class(TCustomControl)
  private
    FItems: TStringList;
    FViewport: TWinControl;
    FPanelScroll: TModernScrollBox;
    FChips: TFPList;
    FNextRemovalSerial: PtrInt;
    FMaxChips: Integer;
    FDelimiter: Char;
    FLayout: TModernChipsLayout;
    FKind: TModernChipKind;
    FThemeBinding: TModernControlTheme;
    FOnChange: TNotifyEvent;
    FOnChipClick, FOnChipAdded, FOnChipRemoved: TModernChipClickEvent;
    FStateColors: array[0..5] of TColor;
    FRemovedChips: TFPList;
    function GetStateColor(Index: Integer): TColor;
    procedure SetStateColor(Index: Integer; Value: TColor);
    procedure ApplyChipStyle(Chip: TModernChip); virtual;
    procedure ChipMetricsChanged;
    procedure DispatchChanges(Added, Removed: TFPList);
    function AcceptToken(const Value: string): Boolean; virtual;
    procedure SelectionChanging(Chip: TModernChip; Value: Boolean); virtual;
    function CanSelectChip: Boolean; virtual;
  private
    FArranging, FFieldHovered: Boolean;
    FEditOffset: Integer;
    procedure SetItems(Value: TStrings);
    function GetItems: TStrings;
    procedure SetMaxChips(Value: Integer);
    procedure SetDelimiter(Value: Char);
    function GetDelimitedText: string;
    procedure SetDelimitedText(const Value: string);
    procedure SetLayout(Value: TModernChipsLayout);
    procedure SetKind(Value: TModernChipKind);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure ItemsChanged;
    procedure SyncChips;
    procedure Arrange;
    procedure ChipFocused(Sender: TObject);
    procedure FocusChanged(Sender: TObject);
    procedure ArrangeEditor(Gap: Integer);
    procedure ChipKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure RemoveChip(Sender: TObject);
    procedure DeleteQueuedChip(Serial: PtrInt);
    function GetChip(Index: Integer): TModernChip;
    procedure UpdateColors;
    procedure ConnectChildEvents(Child: TWinControl);
    procedure ChildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ChildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ChildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure ChildMouseEnter(Sender: TObject);
    procedure ChildMouseLeave(Sender: TObject);
    procedure ChildMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint; var Handled: Boolean);
    procedure ChildClick(Sender: TObject);
    procedure ChildDblClick(Sender: TObject);
    procedure ChildContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure ChildKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ChildKeyPress(Sender: TObject; var Key: Char);
    procedure ChildUTF8KeyPress(Sender: TObject; var UTF8Key: TUTF8Char);
  protected
    FEditor: TModernEdit;
    FMinEditWidth: Integer;
    function AcceptValueChange: Boolean; virtual;
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Paint; override;
    procedure Resize; override;
    procedure FontChanged(Sender: TObject); override;
    procedure EnabledChanged; override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    property ChipKind: TModernChipKind read FKind write SetKind default mckAssist;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Invalidate; override;
    function AddChip(const Value: string): Boolean; overload;
    function AddChip(const Value, ID: string): Boolean; overload;
    procedure DeleteChip(Index: Integer);
    procedure Clear;
    function ToJSONArray: string;
    procedure FromJSONArray(const Value: string);
    function ToCSV: string;
    procedure FromCSV(const Value: string);
    property Chips[Index: Integer]: TModernChip read GetChip;
  published
    property SelectedBorderColor: TColor index 0 read GetStateColor write SetStateColor default clDefault;
    property SelectedFillColor: TColor index 1 read GetStateColor write SetStateColor default clDefault;
    property SelectedTextColor: TColor index 2 read GetStateColor write SetStateColor default clDefault;
    property UnselectedBorderColor: TColor index 3 read GetStateColor write SetStateColor default clDefault;
    property UnselectedFillColor: TColor index 4 read GetStateColor write SetStateColor default clDefault;
    property UnselectedTextColor: TColor index 5 read GetStateColor write SetStateColor default clDefault;
    property OnChipAdded: TModernChipClickEvent read FOnChipAdded write FOnChipAdded;
    property OnChipRemoved: TModernChipClickEvent read FOnChipRemoved write FOnChipRemoved;
    property Items: TStrings read GetItems write SetItems;
    property DelimitedText: string read GetDelimitedText write SetDelimitedText stored False;
    property Delimiter: Char read FDelimiter write SetDelimiter default ',';
    property MaxChips: Integer read FMaxChips write SetMaxChips default 0;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnChipClick: TModernChipClickEvent read FOnChipClick write FOnChipClick;
    property Align;
    property Anchors;
    property BorderSpacing;
    property Color default clWindow;
    property Enabled;
    property Font;
    property ParentFont;
    property TabOrder;
    property Visible;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnClick;
    property OnDblClick;
    property OnContextPopup;
    property OnResize;
    property OnChangeBounds;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyUp;
    property OnKeyPress;
    property OnUTF8KeyPress;
    property PopupMenu;
    property Hint;
    property ShowHint;
    property ParentShowHint;
    property ParentColor;
    property Constraints;
  end;

  TModernChipsPanel = class(TCustomModernChips)
  private
    FChipCornerRadius, FChipPadding, FChipSpacing: Integer;
    FMultiSelect, FSelectable: Boolean;
    FColorMode: TModernChipColorMode;
    FColorPalette: TModernChipColors;
    procedure SetChipMetric(Index, Value: Integer);
    procedure SetMultiSelect(Value: Boolean);
    procedure SetSelectable(Value: Boolean);
    procedure SetColorMode(Value: TModernChipColorMode);
    procedure SetColorPalette(Value: TModernChipColors);
    procedure StylesChanged;
    procedure SelectMatching(const Value: string; ByID, Selected: Boolean);
  protected
    procedure ApplyChipStyle(Chip: TModernChip); override;
    procedure SelectionChanging(Chip: TModernChip; Value: Boolean); override;
    function CanSelectChip: Boolean; override;
    function CanAutoSize(var NewWidth, NewHeight: Integer): Boolean; override;
    procedure DoAutoSize; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function SelectedChips: TModernChipArray;
    function SelectedIDs: TModernChipIDs; overload;
    procedure SelectedIDs(Destination: TStrings); overload;
    procedure ClearSelection;
    procedure SelectByCaption(const Value: string; Selected: Boolean = True);
    procedure SelectByCaptions(Captions: TStrings);
    procedure SelectByID(const ID: string; Selected: Boolean = True);
    procedure SelectByIDs(IDs: TStrings);
  published
    property Layout: TModernChipsLayout read FLayout write SetLayout default mclWrap;
    property ChipKind: TModernChipKind read FKind write SetKind default mckFilter;
    property ChipCornerRadius: Integer index 0 read FChipCornerRadius write SetChipMetric default 8;
    property ChipPadding: Integer index 1 read FChipPadding write SetChipMetric default 12;
    property ChipSpacing: Integer index 2 read FChipSpacing write SetChipMetric default 4;
    property MultiSelect: Boolean read FMultiSelect write SetMultiSelect default False;
    property Selectable: Boolean read FSelectable write SetSelectable default True;
    property ColorPalette: TModernChipColors read FColorPalette write SetColorPalette;
    property ColorMode: TModernChipColorMode read FColorMode write SetColorMode default mccSingleColor;
    property AutoSize default False;
  end;

  TModernChipsEdit = class(TCustomModernChips)
  private
    FOnTextChange, FOnEditingDone: TNotifyEvent;
    FOnValidate: TModernEditValidateEvent;
    FInvalidTokens, FAutoCompleteTokens: TStringList;
    FAutoCompleteMinChars: Integer;
    function GetTokens(Index: Integer): TStrings;
    procedure SetTokens(Index: Integer; Value: TStrings);
    procedure SetAutoCompleteMinChars(Value: Integer);
    procedure TokensChanged(Sender: TObject);
    procedure PendingTextChanged(Sender: TObject);
    procedure PendingEditingDone(Sender: TObject);
    procedure ValidatePending(Sender: TObject; var Value: string; var Accept: Boolean; var ErrorMessage: string);
    procedure EditorKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditorUTF8KeyPress(Sender: TObject; var UTF8Key: TUTF8Char);
    procedure SetMinEditWidth(Value: Integer);
    function GetAppearance: TModernEditAppearance;
    procedure SetAppearance(Value: TModernEditAppearance);
    function GetBorder: TPen;
    procedure SetBorder(Value: TPen);
    function GetPadding: TModernEditPadding;
    procedure SetPadding(Value: TModernEditPadding);
    function GetAlignment: TAlignment;
    procedure SetAlignment(Value: TAlignment);
    function GetLayout: TTextLayout;
    procedure SetLayout(Value: TTextLayout);
    function GetRoundedCorners: Boolean;
    procedure SetRoundedCorners(Value: Boolean);
    function GetFocusColor: TColor;
    procedure SetFocusColor(Value: TColor);
    function GetTextHintColor: TColor;
    procedure SetTextHintColor(Value: TColor);
    function GetSelectionColor: TColor;
    procedure SetSelectionColor(Value: TColor);
    function GetSelectionTextColor: TColor;
    procedure SetSelectionTextColor(Value: TColor);
    function GetInactiveSelectionColor: TColor;
    procedure SetInactiveSelectionColor(Value: TColor);
    function GetInvalidColor: TColor;
    procedure SetInvalidColor(Value: TColor);
    function GetReadOnly: Boolean;
    procedure SetReadOnly(Value: Boolean);
    function GetMaxLength: Integer;
    procedure SetMaxLength(Value: Integer);
    function GetHideSelection: Boolean;
    procedure SetHideSelection(Value: Boolean);
    function GetAutoSelect: Boolean;
    procedure SetAutoSelect(Value: Boolean);
    function GetCharCase: TEditCharCase;
    procedure SetCharCase(Value: TEditCharCase);
    function GetPasswordChar: Char;
    procedure SetPasswordChar(Value: Char);
    function GetDefaultContextMenu: Boolean;
    procedure SetDefaultContextMenu(Value: Boolean);
    function GetCaretColor: TColor;
    procedure SetCaretColor(Value: TColor);
    function GetCaretWidth: Integer;
    procedure SetCaretWidth(Value: Integer);
    function GetCaretBlinkInterval: Integer;
    procedure SetCaretBlinkInterval(Value: Integer);
    function GetUseSystemCaretBlink: Boolean;
    procedure SetUseSystemCaretBlink(Value: Boolean);
    function GetText: TCaption;
    procedure SetText(const Value: TCaption);
    function GetTextHint: TTranslateString;
    procedure SetTextHint(const Value: TTranslateString);
    function GetInputCursor: TCursor;
    procedure SetInputCursor(Value: TCursor);
    function GetInputAccessibleName: TCaption;
    procedure SetInputAccessibleName(Value: TCaption);
    function GetInputAccessibleDescription: TCaption;
    procedure SetInputAccessibleDescription(Value: TCaption);
    function GetInputAccessibleRole: TLazAccessibilityRole;
    procedure SetInputAccessibleRole(Value: TLazAccessibilityRole);
    function GetInputTabStop: Boolean;
    procedure SetInputTabStop(Value: Boolean);
  protected
    function AcceptToken(const Value: string): Boolean; override;
    function CanAutoSize(var NewWidth, NewHeight: Integer): Boolean; override;
    procedure DoAutoSize; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function CommitText: Boolean;
    procedure ClearValidation;
    function HasInvalidText: Boolean;
    function GetValidationMessage: string;
    procedure SetFocus; override;
    property Invalid: Boolean read HasInvalidText;
    property ValidationMessage: string read GetValidationMessage;
  published
    property InvalidTokens: TStrings index 0 read GetTokens write SetTokens;
    property AutoCompleteTokens: TStrings index 1 read GetTokens write SetTokens;
    property AutoCompleteMinChars: Integer read FAutoCompleteMinChars write SetAutoCompleteMinChars default 1;
    property Appearance: TModernEditAppearance read GetAppearance write SetAppearance;
    property Border: TPen read GetBorder write SetBorder;
    property Padding: TModernEditPadding read GetPadding write SetPadding;
    property Alignment: TAlignment read GetAlignment write SetAlignment default taLeftJustify;
    property Layout: TTextLayout read GetLayout write SetLayout default tlCenter;
    property RoundedCorners: Boolean read GetRoundedCorners write SetRoundedCorners default True;
    property FocusColor: TColor read GetFocusColor write SetFocusColor default clHighlight;
    property TextHintColor: TColor read GetTextHintColor write SetTextHintColor default clGrayText;
    property SelectionColor: TColor read GetSelectionColor write SetSelectionColor default clHighlight;
    property SelectionTextColor: TColor read GetSelectionTextColor write SetSelectionTextColor default clHighlightText;
    property InactiveSelectionColor: TColor read GetInactiveSelectionColor
      write SetInactiveSelectionColor default clBtnFace;
    property InvalidColor: TColor read GetInvalidColor write SetInvalidColor default clRed;
    property ReadOnly: Boolean read GetReadOnly write SetReadOnly default False;
    property MaxLength: Integer read GetMaxLength write SetMaxLength default 0;
    property HideSelection: Boolean read GetHideSelection write SetHideSelection default True;
    property AutoSelect: Boolean read GetAutoSelect write SetAutoSelect default False;
    property CharCase: TEditCharCase read GetCharCase write SetCharCase default ecNormal;
    property PasswordChar: Char read GetPasswordChar write SetPasswordChar default #0;
    property DefaultContextMenu: Boolean read GetDefaultContextMenu write SetDefaultContextMenu default True;
    property CaretColor: TColor read GetCaretColor write SetCaretColor default clDefault;
    property CaretWidth: Integer read GetCaretWidth write SetCaretWidth default 1;
    property CaretBlinkInterval: Integer read GetCaretBlinkInterval write SetCaretBlinkInterval default 500;
    property UseSystemCaretBlink: Boolean read GetUseSystemCaretBlink write SetUseSystemCaretBlink default False;
    property AutoSize default False;
    property TabStop: Boolean read GetInputTabStop write SetInputTabStop default True;
    property Cursor: TCursor read GetInputCursor write SetInputCursor default crIBeam;
    property AccessibleName: TCaption read GetInputAccessibleName write SetInputAccessibleName;
    property AccessibleDescription: TCaption read GetInputAccessibleDescription write SetInputAccessibleDescription;
    property AccessibleRole: TLazAccessibilityRole read GetInputAccessibleRole
      write SetInputAccessibleRole default larTextEditorSingleline;
    property OnTextChange: TNotifyEvent read FOnTextChange write FOnTextChange;
    property OnEditingDone: TNotifyEvent read FOnEditingDone write FOnEditingDone;
    property OnValidate: TModernEditValidateEvent read FOnValidate write FOnValidate;
    property Text: TCaption read GetText write SetText;
    property TextHint: TTranslateString read GetTextHint write SetTextHint;
    property MinEditWidth: Integer read FMinEditWidth write SetMinEditWidth default 96;
  end;

implementation

uses
  SysUtils, Math, FPJSON, JSONParser, CSVDocument, LCLIntf, LazUTF8, ExtCtrls, ModernButton, ModernPanel, ModernEditUnicode;

resourcestring
  rsModernChipInvalidToken = 'This value is not allowed.';

const
  ChipShadowSigma   = 1.6;
  ChipShadowOffset  = 2;
  ChipShadowOpacity = 0.40;

type
  TChipClickGuard = class(TComponent)
  public
    Host: TCustomModernChips;
    Chip: TModernChip;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  end;

  TChipsEventControl = class(TWinControl);

  TChipsPanelScrollBox = class(TModernScrollBox)
  public
    function EffectiveBackgroundColor: TColor; override;
  end;

  TChipsInput = class(TModernEdit)
  private
    function Host: TCustomModernChips;
  protected
    procedure PaintFieldFrame; override;
    function ContentArea: TRect; override;
    function MeasureTextHeight: Integer; override;
    procedure MetricsChanged(Sender: TObject); override;
    function GetPopupMenu: TPopupMenu; override;
    function FieldHovered: Boolean; override;
    procedure CompleteTyping(var Source, Value: string; Caret: Integer); override;
  public
    procedure PaintHostFrame;
    procedure Invalidate; override;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  end;

  TModernChipStrings = class(TStringList)
  private
    FControl: TCustomModernChips;
    function IsFull: Boolean;
    function Updating: Boolean;
  protected
    procedure Changed; override;
    procedure InsertItem(Index: Integer; const S: string); override;
    procedure ExchangeItems(Index1, Index2: Integer); override;
    procedure Put(Index: Integer; const S: string); override;
  public
    procedure Delete(Index: Integer); override;
    procedure Clear; override;
    procedure Exchange(Index1, Index2: Integer); override;
    procedure Move(CurIndex, NewIndex: Integer); override;
    function Add(const S: string): Integer; override;
    function AddObject(const S: string; AObject: TObject): Integer; override;
    procedure Insert(Index: Integer; const S: string); override;
    {$if FPC_FULLVERSION >= 30204}
    procedure InsertObject(Index: Integer; const S: string; AObject: TObject); override;
    {$endif}
  end;

procedure TChipClickGuard.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then
    Exit;
  if AComponent = Host then
    Host := nil;
  if AComponent = Chip then
    Chip := nil;
end;

constructor TModernChipColor.Create(ACollection: TCollection);
begin
  inherited Create(ACollection);
  FColor := clDefault;
end;

procedure TModernChipColor.SetColor(Value: TColor);
begin
  if FColor = Value then Exit;
  FColor := Value;
  Changed(False);
end;

procedure TModernChipColor.Assign(Source: TPersistent);
begin
  if Source is TModernChipColor then Color := TModernChipColor(Source).Color
  else inherited Assign(Source);
end;

constructor TModernChipColors.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TModernChipColor);
end;

function TModernChipColors.Add: TModernChipColor;
begin
  Result := TModernChipColor(inherited Add);
end;

function TModernChipColors.GetColor(Index: Integer): TModernChipColor;
begin
  Result := TModernChipColor(inherited Items[Index]);
end;

procedure TModernChipColors.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if GetOwner is TModernChipsPanel then TModernChipsPanel(GetOwner).StylesChanged;
end;

function TModernChip.EffectiveStateColor(Index: Integer): TColor;
begin
  Result := FStateColors[Index];
  if (Result = clDefault) and (FHost <> nil) then Result := FHost.FStateColors[Index];
end;

function TModernChip.GetStateColor(Index: Integer): TColor;
begin
  Result := FStateColors[Index];
end;

procedure TModernChip.SetStateColor(Index: Integer; Value: TColor);
begin
  if FStateColors[Index] = Value then Exit;
  FStateColors[Index] := Value;
  Invalidate;
end;

procedure TModernChip.MetricsChanged;
begin
  InvalidatePreferredSize;
  AdjustSize;
  if FHost <> nil then FHost.ChipMetricsChanged;
  Invalidate;
end;

procedure TModernChip.SetMetric(Index, Value: Integer);
begin
  Value := Max(0, Value);
  case Index of
    0: begin
      if FCornerRadius = Value then Exit;
      FCornerRadius := Value;
    end;
    1: begin
      if FPadding = Value then Exit;
      FPadding := Value;
    end;
  end;
  MetricsChanged;
end;

procedure TModernChip.SetColorIndex(Value: Integer);
begin
  if FColorIndex = Value then Exit;
  FColorIndex := Value;
  Invalidate;
end;

procedure TModernChip.SetShowBorder(Value: Boolean);
begin
  if FShowBorder = Value then Exit;
  FShowBorder := Value;
  Invalidate;
end;

procedure TModernChip.RequestRemove;
var Guard: TChipClickGuard;
begin
  Guard := TChipClickGuard.Create(nil);
  try
    Guard.Chip := Self;
    FreeNotification(Guard);
    if Assigned(FOnRemove) then FOnRemove(Self);
    if (Guard.Chip <> nil) and (FHost = nil) and Assigned(FOnChipRemoved) then
      FOnChipRemoved(Self);
  finally
    Guard.Free;
  end;
end;

procedure TChipsInput.CompleteTyping(var Source, Value: string; Caret: Integer);
var
  Index: Integer;
  Item, Prefix, Suffix, Completed: string;
  Boundaries: TModernGraphemeBoundaries;
  Edit: TModernChipsEdit;
begin
  if not (Host is TModernChipsEdit) then Exit;
  Edit := TModernChipsEdit(Host);
  if (Caret <> UTF8Length(Value)) or (Edit.FAutoCompleteTokens = nil) or (PasswordChar <> #0) or
    (UTF8Length(Value) < Edit.FAutoCompleteMinChars) or (Value = '') then
    Exit;
  Prefix := UTF8LowerCase(Value);
  for Index := 0 to Edit.FAutoCompleteTokens.Count - 1 do
  begin
    Item := Edit.FAutoCompleteTokens[Index];
    if UTF8LowerCase(UTF8Copy(Item, 1, Caret)) <> Prefix then
      Continue;
    if not Edit.AcceptToken(Item) then Continue;
    Boundaries := ModernGraphemeBoundaries(Item);
    if Boundaries[ModernBoundaryIndex(Boundaries, Caret, False)] <> Caret then
      Continue;
    Suffix := UTF8Copy(Item, Caret + 1, MaxInt);
    if (Pos(#10, Suffix) > 0) or (Pos(#13, Suffix) > 0) then
      Continue;
    Completed := Suffix;
    case CharCase of
      ecUpperCase:
        Completed := UTF8UpperCase(Suffix);
      ecLowerCase:
        Completed := UTF8LowerCase(Suffix);
    end;
    if (MaxLength > 0) and (Caret + UTF8Length(Completed) > MaxLength) then
      Continue;
    Source := Source + Suffix;
    Value  := Value + Completed;
    Exit;
  end;
end;

function TChipsInput.Host: TCustomModernChips;
begin
  Result := TCustomModernChips(Owner);
end;

function TChipsInput.FieldHovered: Boolean;
begin
  Result := Host.FFieldHovered;
end;

procedure TChipsInput.Invalidate;
begin
  inherited Invalidate;
  if (Owner <> nil) and (Host.FEditor = Self) and not (csDestroying in Host.ComponentState) then
    Host.Invalidate;
end;

procedure TChipsInput.PaintHostFrame;
var
  Backdrop: TColor;
begin
  Backdrop := ModernParentSurfaceColor(Host);
  DrawFieldFrame(Host.Canvas, Host.ClientRect, Backdrop,
    Host.ContainsControl(Screen.ActiveControl), Host.GetCanvasScaleFactor);
end;

procedure TChipsInput.PaintFieldFrame;
begin
  Canvas.Brush.Color := EffectiveBackgroundColor;
  Canvas.Brush.Style := bsSolid;
  Canvas.FillRect(ClientRect);
end;

function TChipsInput.ContentArea: TRect;
begin
  Result := ClientRect;
end;

function TChipsInput.MeasureTextHeight: Integer;
begin
  if HandleAllocated then
    Result := inherited MeasureTextHeight
  else
    Result := Abs(EffectiveFont.Height);
end;

procedure TChipsInput.MetricsChanged(Sender: TObject);
begin
  inherited MetricsChanged(Sender);
  if (Host <> nil) and (Host.FEditor = Self) and not (csDestroying in Host.ComponentState) then
  begin
    Host.InvalidatePreferredSize;
    if Host.AutoSize then
      Host.AdjustSize;
    Host.Arrange;
    Host.Invalidate;
  end;
end;

function TChipsInput.GetPopupMenu: TPopupMenu;
begin
  Result := nil;
  if Owner <> nil then
    Result := Host.PopupMenu;
  if Result = nil then
    Result := inherited GetPopupMenu;
end;

procedure TChipsInput.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  if (Message.CharCode = VK_RETURN) and (Text <> '') then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

procedure TModernChipStrings.Put(Index: Integer; const S: string);
begin
  if not FControl.AcceptToken(S) then raise EListError.Create('Invalid chip token');
  inherited Put(Index, S);
end;

procedure TModernChipStrings.InsertItem(Index: Integer; const S: string);
begin
  BeginUpdate;
  try
    inherited InsertItem(Index, S);
    FControl.FChips.Insert(Index, nil);
  finally
    EndUpdate;
  end;
end;

procedure TModernChipStrings.Delete(Index: Integer);
var Chip: TModernChip;
begin
  CheckIndex(Index);
  BeginUpdate;
  try
    Chip := TModernChip(FControl.FChips[Index]);
    FControl.FChips.Delete(Index);
    if Chip <> nil then
    begin
      Chip.FIndex := Index;
      Chip.FHost := nil;
      Chip.Visible := False;
      FControl.FRemovedChips.Add(Chip);
    end;
    inherited Delete(Index);
  finally
    EndUpdate;
  end;
end;

procedure TModernChipStrings.Clear;
begin
  BeginUpdate;
  try
    while Count > 0 do Delete(Count - 1);
  finally
    EndUpdate;
  end;
end;

procedure TModernChipStrings.ExchangeItems(Index1, Index2: Integer);
begin
  inherited ExchangeItems(Index1, Index2);
  FControl.FChips.Exchange(Index1, Index2);
end;

procedure TModernChipStrings.Exchange(Index1, Index2: Integer);
begin
  CheckIndex(Index1);
  CheckIndex(Index2);
  BeginUpdate;
  try
    FControl.FChips.Exchange(Index1, Index2);
    inherited Exchange(Index1, Index2);
  finally
    EndUpdate;
  end;
end;

procedure TModernChipStrings.Move(CurIndex, NewIndex: Integer);
var Direction: Integer;
begin
  CheckIndex(CurIndex);
  CheckIndex(NewIndex);
  if CurIndex = NewIndex then Exit;
  if CurIndex < NewIndex then Direction := 1 else Direction := -1;
  BeginUpdate;
  try
    while CurIndex <> NewIndex do
    begin
      Exchange(CurIndex, CurIndex + Direction);
      Inc(CurIndex, Direction);
    end;
  finally
    EndUpdate;
  end;
end;

function TModernChipStrings.Updating: Boolean;
begin
  Result := UpdateCount > 0;
end;

function TModernChipStrings.IsFull: Boolean;
begin
  Result := not (csLoading in FControl.ComponentState) and (FControl.MaxChips > 0) and (Count >= FControl.MaxChips);
end;

procedure TModernChipStrings.Changed;
begin
  inherited Changed;
  if UpdateCount = 0 then
    FControl.ItemsChanged;
end;

function TModernChipStrings.Add(const S: string): Integer;
begin
  if IsFull or not FControl.AcceptToken(S) then
    Exit(-1);
  Result := inherited Add(S);
end;

function TModernChipStrings.AddObject(const S: string; AObject: TObject): Integer;
begin
  if IsFull or not FControl.AcceptToken(S) then
    Exit(-1);
  Result := inherited AddObject(S, AObject);
end;

procedure TModernChipStrings.Insert(Index: Integer; const S: string);
begin
  if not FControl.AcceptToken(S) then raise EListError.Create('Invalid chip token');
  if IsFull then
  begin
    {$if FPC_FULLVERSION < 30204}
    // The old RTL writes Objects[Index] immediately after Insert returns.
    raise EListError.Create('Chip limit reached');
    {$else}
    Exit;
{$endif}
  end;
  inherited Insert(Index, S);
end;

{$if FPC_FULLVERSION >= 30204}
procedure TModernChipStrings.InsertObject(Index: Integer; const S: string; AObject: TObject);
begin
  if not IsFull then
    inherited InsertObject(Index, S, AObject);
end;
{$endif}

constructor TModernChip.Create(AOwner: TComponent);
var I: Integer;
begin
  inherited Create(AOwner);
  ParentBackground := True;
  ControlStyle := ControlStyle + [csSetCaption] - [csClickEvents, csOpaque];
  FGlyph := TBitmap.Create;
  FGlyph.OnChange := @ImageChanged;
  FImageLink := TChangeLink.Create;
  FImageLink.OnChange := @ImageChanged;
  FImageIndex := -1;
  FIndex := -1;
  FColorIndex := -1;
  FCornerRadius := 8;
  FPadding := 12;
  FShowBorder := True;
  for I := 0 to High(FStateColors) do FStateColors[I] := clDefault;
  TabStop := True;
  SetInitialBounds(0, 0, 96, 32);
  AutoSize := True;
end;

destructor TModernChip.Destroy;
begin
  if FImages <> nil then
    FImages.UnRegisterChanges(FImageLink);
  FreeAndNil(FImageLink);
  FreeAndNil(FGlyph);
  inherited Destroy;
end;

procedure TModernChip.SetGlyph(Value: TBitmap);
begin
  FGlyph.Assign(Value);
end;

procedure TModernChip.SetImageWidth(Value: Integer);
begin
  Value := Max(0, Value);
  if FImageWidth = Value then Exit;
  FImageWidth := Value;
  MetricsChanged;
end;

procedure TModernChip.ImageChanged(Sender: TObject);
begin
  MetricsChanged;
end;

function TModernChip.BitmapSize: TSize;
var
  Width96: Integer;
begin
  Result := Size(0, 0);
  if (FGlyph = nil) or FGlyph.Empty then Exit;
  Width96 := FImageWidth;
  if Width96 = 0 then Width96 := FGlyph.Width;
  Result.cx := Max(1, Scale96ToFont(Width96));
  Result.cy := Max(1, Int64(FGlyph.Height) * Result.cx div FGlyph.Width);
end;

procedure TModernChip.SetKind(Value: TModernChipKind);
begin
  if FKind = Value then
    Exit;
  FKind := Value;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernChip.SetSelected(Value: Boolean);
var Guard: TChipClickGuard;
begin
  if FSelected = Value then Exit;
  if (FHost <> nil) and Value and not FHost.CanSelectChip then Exit;
  Guard := TChipClickGuard.Create(nil);
  try
    Guard.Chip := Self;
    FreeNotification(Guard);
    FSelected := Value;
    if FHost <> nil then FHost.SelectionChanging(Self, Value);
    if Guard.Chip = nil then Exit;
    MetricsChanged;
    if Guard.Chip = nil then Exit;
    if Assigned(FOnChipSelected) then FOnChipSelected(Self);
    if (Guard.Chip <> nil) and Value and FSelected and Assigned(FOnSelect) then FOnSelect(Self);
  finally
    Guard.Free;
  end;
end;

procedure TModernChip.SetRemovable(Value: Boolean);
begin
  if FRemovable = Value then
    Exit;
  FRemovable := Value;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernChip.SetElevated(Value: Boolean);
begin
  if FElevated = Value then
    Exit;
  FElevated := Value;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernChip.SetImages(Value: TCustomImageList);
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
  MetricsChanged;
end;

procedure TModernChip.SetImageIndex(Value: TImageIndex);
begin
  if FImageIndex = Value then
    Exit;
  FImageIndex := Value;
  MetricsChanged;
end;

procedure TModernChip.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FImages) then
    SetImages(nil);
end;

function TModernChip.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernChip.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

function TModernChip.HasImage: Boolean;
begin
  Result := (FImages <> nil) and (FImageIndex >= 0) and (FImageIndex < FImages.Count);
end;

function TModernChip.ShadowInsets: TRect;
var
  BlurPadding: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if not FElevated then
    Exit;
  BlurPadding := Ceil(3 * ChipShadowSigma * Scale96ToFont(96) / 96);
  Result      := Rect(BlurPadding, BlurPadding, BlurPadding, BlurPadding + Scale96ToFont(ChipShadowOffset));
end;

function TModernChip.BodyRect: TRect;
var
  Insets: TRect;
begin
  Insets := ShadowInsets;
  Result := Rect(Insets.Left, Insets.Top, ClientWidth - Insets.Right, ClientHeight - Insets.Bottom);
end;

procedure TModernChip.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := True;
  ControlStyle     := ControlStyle - [csOpaque];
end;

{$IFDEF LCLCocoa}
procedure TModernChip.CreateWnd;
begin
  inherited CreateWnd;
  PrepareModernAlphaWindow(Self);
end;
{$ENDIF}

function TModernChip.CloseWidth: Integer;
begin
  Result := 0;
  if FRemovable then
    Result := Scale96ToFont(28);
end;

procedure TModernChip.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  Measure: TCanvas;
  DC: HDC;
  WidthOfText, HeightOfText: Integer;
  Resolution: TScaledImageListResolution;
  GlyphSize: TSize;
  Insets: TRect;
begin
  WidthOfText := UTF8Length(Caption) * Scale96ToFont(8);
  HeightOfText := Abs(Font.Height);
  DC := GetDC(0);
  if DC <> 0 then
  try
    Measure := TCanvas.Create;
    try
      Measure.Handle := DC;
      Measure.Font.Assign(Font);
      WidthOfText  := Measure.TextWidth(Caption);
      HeightOfText := Measure.TextHeight('Mg');
    finally
      Measure.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end;
  PreferredHeight := Max(Scale96ToFont(32), HeightOfText + Scale96ToFont(8));
  PreferredWidth  := 2 * Scale96ToFont(FPadding) + WidthOfText + CloseWidth;
  if (FKind = mckFilter) and FSelected then
    Inc(PreferredWidth, Scale96ToFont(18))
  else
  begin
    GlyphSize := BitmapSize;
    if GlyphSize.cx > 0 then
    begin
      Inc(PreferredWidth, GlyphSize.cx + Scale96ToFont(6));
      PreferredHeight := Max(PreferredHeight, GlyphSize.cy + Scale96ToFont(8));
    end
    else if HasImage then
    begin
      Resolution := FImages.ResolutionForPPI[FImageWidth, Scale96ToFont(96), GetCanvasScaleFactor];
      Inc(PreferredWidth, Resolution.Width + Scale96ToFont(6));
      PreferredHeight := Max(PreferredHeight, Resolution.Height + Scale96ToFont(8));
    end;
  end;
  Insets := ShadowInsets;
  Inc(PreferredWidth, Insets.Left + Insets.Right);
  Inc(PreferredHeight, Insets.Top + Insets.Bottom);
end;

procedure TModernChip.TextChanged;
begin
  inherited TextChanged;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernChip.Paint;
var
  Palette: TModernTheme;
  Fill, Border, Ink, Backdrop, HostBg: TColor;
  Resolution: TScaledImageListResolution;
  GlyphSize: TSize;
  PaintSelected: Boolean;
  Bounds, Body: TRect;
  Style: TTextStyle;
  Radius, MidY, X, Mark: Integer;
  CanvasScale: Double;
begin
  PaintSelected := FSelected or ((FHost is TModernChipsEdit) and Focused and IsEnabled);
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  Fill    := clWindow;
  Border  := clGray;
  Ink     := Font.Color;
  if PaintSelected then
    Fill := $F2DBE8
  else
  if FHovered or FElevated then
    Fill := clBtnFace;
  if Palette <> nil then
  begin
    Fill   := Palette.SurfaceColor;
    Border := Palette.BorderColor;
    Ink    := Palette.TextColor;
    if PaintSelected then
      Fill := Palette.SelectionColor
    else
    if FHovered or FElevated then
      Fill := Palette.HoverColor;
    if not IsEnabled then
      Ink := Palette.MutedTextColor;
    if Focused then
      Border := Palette.FocusColor;
  end
  else
  if not IsEnabled then
    Ink := clGrayText
  else
  if Focused then
    Border := clHighlight;

  if (FHost is TModernChipsEdit) and not PaintSelected then
  begin
    if TModernChipsEdit(FHost).FEditor <> nil then
      HostBg := ColorToRGB(TModernChipsEdit(FHost).FEditor.EffectiveBackgroundColor)
    else
      HostBg := ColorToRGB(FHost.GetRGBColorResolvingParent);
    if Palette <> nil then
    begin
      Fill := Palette.EffectiveButtonColor;
      if ColorToRGB(Fill) = HostBg then
        Fill := ModernBlendColor(HostBg, Palette.TextColor, 10);
      if FHovered or FElevated then
      begin
        if (ColorToRGB(Palette.HoverColor) <> ColorToRGB(Fill)) and
          (ColorToRGB(Palette.HoverColor) <> HostBg) then
          Fill := Palette.HoverColor
        else
          Fill := ModernBlendColor(Fill, Palette.TextColor, 8);
      end;
    end
    else
    begin
      if ColorToRGB(clBtnFace) <> HostBg then
        Fill := clBtnFace
      else
        Fill := ModernBlendColor(HostBg, ModernContrastColor(HostBg), 10);
      if FHovered or FElevated then
        Fill := ModernBlendColor(Fill, ModernContrastColor(Fill), 8);
    end;
  end;

  if PaintSelected then
  begin
    if (FHost is TModernChipsPanel) then
      with TModernChipsPanel(FHost) do
        if (FColorMode = mccPalette) and (FColorPalette.Count > 0) then
        begin
          if FColorIndex >= 0 then Mark := FColorIndex else Mark := FIndex;
          if FColorPalette[Max(0, Mark) mod FColorPalette.Count].Color <> clDefault then
            Fill := FColorPalette[Max(0, Mark) mod FColorPalette.Count].Color;
        end;
    if EffectiveStateColor(0) <> clDefault then Border := EffectiveStateColor(0);
    if EffectiveStateColor(1) <> clDefault then Fill := EffectiveStateColor(1);
    if EffectiveStateColor(2) <> clDefault then Ink := EffectiveStateColor(2);
  end
  else
  begin
    if EffectiveStateColor(3) <> clDefault then Border := EffectiveStateColor(3);
    if EffectiveStateColor(4) <> clDefault then Fill := EffectiveStateColor(4);
    if EffectiveStateColor(5) <> clDefault then Ink := EffectiveStateColor(5);
  end;
  if not FShowBorder then Border := clNone;

  Backdrop := clNone;
  if Parent is TCustomPanel then
  begin
    Canvas.Brush.Style := bsSolid;
    if Parent is TModernPanel then
      Backdrop := TModernPanel(Parent).EffectiveSurfaceColor
    else
      Backdrop := Parent.GetRGBColorResolvingParent;
    Canvas.Brush.Color := Backdrop;
    Canvas.FillRect(ClientRect);
  end
  {$IFDEF LCLCocoa}
  else
    ClearModernAlphaWindow(Self)
{$ENDIF}
  ;
  Body := BodyRect;
  if (Body.Right <= Body.Left) or (Body.Bottom <= Body.Top) then
    Exit;
  Radius := Min(Scale96ToFont(FCornerRadius), Min(Body.Right - Body.Left, Body.Bottom - Body.Top) div 2);
  MidY   := (Body.Top + Body.Bottom) div 2;
  CanvasScale := GetCanvasScaleFactor;
  if FElevated then
  begin
    DrawModernRoundedShadow(Canvas, Body, ClientRect, Radius, Scale96ToFont(ChipShadowOffset),
      ChipShadowSigma * Scale96ToFont(96) / 96, ChipShadowOpacity, CanvasScale);
    Backdrop := clNone;
  end;
  DrawModernRoundedRect(Canvas, Body, Radius,
    Max(1, Scale96ToFont(1)), Fill, Border, Backdrop, CanvasScale);

  X    := Body.Left + Scale96ToFont(FPadding);
  Canvas.AntialiasingMode := amOn;
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Width := Max(1, Scale96ToFont(1));
  Canvas.Pen.Color := Ink;
  Mark := Scale96ToFont(4);
  if (FKind = mckFilter) and FSelected then
  begin
    Canvas.Polyline([Point(X, MidY), Point(X + Mark, MidY + Mark), Point(X + Mark * 3, MidY - Mark)]);
    Inc(X, Scale96ToFont(18));
  end
  else
  begin
    GlyphSize := BitmapSize;
    if GlyphSize.cx > 0 then
    begin
      Canvas.StretchDraw(Types.Bounds(X, MidY - GlyphSize.cy div 2, GlyphSize.cx, GlyphSize.cy), FGlyph);
      Inc(X, GlyphSize.cx + Scale96ToFont(6));
    end
    else if HasImage then
    begin
      Resolution := FImages.ResolutionForPPI[FImageWidth, Scale96ToFont(96), GetCanvasScaleFactor];
      Resolution.Draw(Canvas, X, MidY - Resolution.Height div 2, FImageIndex, IsEnabled);
      Inc(X, Resolution.Width + Scale96ToFont(6));
    end;
  end;

  Canvas.Font.Assign(Font);
  Canvas.Font.Color := Ink;
  Bounds := Rect(X, Body.Top, Max(X, Body.Right - Scale96ToFont(FPadding) - CloseWidth), Body.Bottom);
  Style  := Canvas.TextStyle;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.Clipping := True;
  Style.EndEllipsis := True;
  Style.ShowPrefix := False;
  Style.Opaque := False;
  Canvas.TextRect(Bounds, X, Body.Top, Caption, Style);
  if FRemovable then
  begin
    X := Body.Right - CloseWidth div 2;
    Canvas.Line(X - Mark, MidY - Mark, X + Mark + 1, MidY + Mark + 1);
    Canvas.Line(X - Mark, MidY + Mark, X + Mark + 1, MidY - Mark - 1);
  end;
end;

procedure TModernChip.MouseEnter;
begin
  inherited MouseEnter;
  FHovered := True;
  Invalidate;
end;

procedure TModernChip.MouseLeave;
begin
  inherited MouseLeave;
  FHovered := False;
  Invalidate;
end;

procedure TModernChip.Click;
var Guard: TChipClickGuard;
begin
  if not IsEnabled then Exit;
  Guard := TChipClickGuard.Create(nil);
  try
    Guard.Chip := Self;
    FreeNotification(Guard);
    if FKind = mckFilter then Selected := not Selected;
    if Guard.Chip <> nil then inherited Click;
  finally
    Guard.Free;
  end;
end;

procedure TModernChip.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Body: TRect;
begin
  inherited MouseUp(Button, Shift, X, Y);
  Body := BodyRect;
  if not IsEnabled or (Button <> mbLeft) or not PtInRect(Body, Point(X, Y)) then
    Exit;
  if FRemovable and (X >= Body.Right - CloseWidth) then
  begin
    RequestRemove;
  end
  else
  begin
    if CanFocus then
      SetFocus;
    Click;
  end;
end;

procedure TModernChip.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  if FHost is TModernChipsEdit then
    Message.Result := Message.Result or DLGC_WANTARROWS;
  if Message.CharCode in [VK_RETURN, VK_SPACE] then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

procedure TModernChip.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (Key = 0) or not IsEnabled or (Shift <> []) then
    Exit;
  case Key of
    VK_SPACE, VK_RETURN:
    begin
      Key := 0;
      Click;
    end;
    VK_DELETE, VK_BACK:
      if FRemovable and ((not (FHost is TModernChipsEdit)) or Focused) then
      begin
        Key := 0;
        RequestRemove;
      end;
  end;
end;

function TChipsPanelScrollBox.EffectiveBackgroundColor: TColor;
var
  Palette: TModernTheme;
begin
  if ThemeManager <> nil then
  begin
    Palette := ThemeManager.CurrentTheme;
    if Palette <> nil then
      Exit(ColorToRGB(Palette.SurfaceColor));
  end;
  Result := inherited EffectiveBackgroundColor;
end;

constructor TCustomModernChips.Create(AOwner: TComponent);
var
  I: Integer;
  EditorViewport: TScrollBox;
begin
  inherited Create(AOwner);
  { Arrange owns the inset viewport position. Letting LCL AutoSize move it
    makes the next Resize pass move it back and restart the layout forever. }
  ControlStyle := ControlStyle + [csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop];
  FDelimiter := ',';
  for I := 0 to High(FStateColors) do FStateColors[I] := clDefault;
  FRemovedChips := TFPList.Create;
  Color     := clWindow;
  ParentColor := False;
  FItems    := TModernChipStrings.Create;
  TModernChipStrings(FItems).FControl := Self;
  FChips    := TFPList.Create;
  if not (Self is TModernChipsEdit) then
  begin
    FPanelScroll := TChipsPanelScrollBox.Create(Self);
    FPanelScroll.BorderStyle := bsNone;
    FPanelScroll.ShowBorder := False;
    FPanelScroll.RoundedCorners := False;
    FPanelScroll.AutoScroll := False;
    FViewport := FPanelScroll;
  end
  else
  begin
    EditorViewport := TScrollBox.Create(Self);
    EditorViewport.BorderStyle := bsNone;
    EditorViewport.AutoScroll := False;
    EditorViewport.HorzScrollBar.Visible := False;
    EditorViewport.VertScrollBar.Visible := False;
    FViewport := EditorViewport;
  end;
  ConnectChildEvents(FViewport);
  TChipsEventControl(FViewport).ParentBackground := False;
  FViewport.Parent := Self;
  FViewport.TabStop := False;
  SetInitialBounds(0, 0, 320, 104);
  Arrange;
end;

destructor TCustomModernChips.Destroy;
begin
  Application.RemoveAsyncCalls(Self);
  FreeAndNil(FItems);
  FreeAndNil(FRemovedChips);
  FreeAndNil(FChips);
  inherited Destroy;
end;

function TCustomModernChips.GetItems: TStrings;
begin
  Result := FItems;
end;

function TCustomModernChips.AcceptValueChange: Boolean;
begin
  Result := True;
end;

procedure TCustomModernChips.SetItems(Value: TStrings);
begin
  if Value <> FItems then
    FItems.Assign(Value);
end;

procedure TCustomModernChips.SetMaxChips(Value: Integer);
begin
  FMaxChips := Max(0, Value);
  if (FMaxChips = 0) or (FItems.Count <= FMaxChips) or (csLoading in ComponentState) then
    Exit;
  FItems.BeginUpdate;
  try
    while FItems.Count > FMaxChips do
      FItems.Delete(FItems.Count - 1);
  finally
    FItems.EndUpdate;
  end;
end;

procedure TCustomModernChips.SetDelimiter(Value: Char);
begin
  if Value in [#0, #10, #13, '"'] then
    raise EArgumentException.Create('Invalid chip delimiter');
  FDelimiter := Value;
end;

function TCustomModernChips.GetDelimitedText: string;
begin
  FItems.StrictDelimiter := True;
  FItems.Delimiter := FDelimiter;
  FItems.QuoteChar := '"';
  Result := FItems.DelimitedText;
end;

procedure TCustomModernChips.SetDelimitedText(const Value: string);
begin
  FItems.StrictDelimiter := True;
  FItems.Delimiter     := FDelimiter;
  FItems.QuoteChar     := '"';
  FItems.DelimitedText := Value;
end;

function TCustomModernChips.AddChip(const Value: string): Boolean;
begin
  Result := FItems.Add(Value) >= 0;
end;

function TCustomModernChips.AddChip(const Value, ID: string): Boolean;
var Index: Integer;
begin
  if TModernChipStrings(FItems).IsFull or not AcceptToken(Value) then Exit(False);
  FItems.BeginUpdate;
  try
    Index := FItems.Add(Value);
    Result := Index >= 0;
    if Result then
    begin
      SyncChips;
      Chips[Index].ID := ID;
    end;
  finally
    FItems.EndUpdate;
  end;
end;

procedure TCustomModernChips.DeleteChip(Index: Integer);
begin
  FItems.Delete(Index);
end;

procedure TCustomModernChips.Clear;
begin
  FItems.Clear;
end;

function TCustomModernChips.ToJSONArray: string;
var
  Data: TJSONArray;
  I: Integer;
begin
  Data := TJSONArray.Create;
  try
    for I := 0 to FItems.Count - 1 do
      Data.Add(FItems[I]);
    Result := Data.AsJSON;
  finally
    Data.Free;
  end;
end;

procedure TCustomModernChips.FromJSONArray(const Value: string);
var
  Data: TJSONData;
  Values: TStringList;
  I: Integer;
begin
  Data := GetJSON(Value, True);
  try
    if (Data = nil) or (Data.JSONType <> jtArray) then
      raise EConvertError.Create('Expected a JSON array of strings');
    Values := TStringList.Create;
    try
      for I := 0 to Data.Count - 1 do
      begin
        if Data.Items[I].JSONType <> jtString then
          raise EConvertError.Create('Expected a JSON array of strings');
        Values.Add(Data.Items[I].AsString);
      end;
      Items := Values;
    finally
      Values.Free;
    end;
  finally
    Data.Free;
  end;
end;

function TCustomModernChips.ToCSV: string;
var
  CSV: TCSVDocument;
  I: Integer;
begin
  if FItems.Count = 0 then
    Exit('');
  if (FItems.Count = 1) and (FItems[0] = '') then
    Exit('""');
  CSV := TCSVDocument.Create;
  try
    CSV.Delimiter := FDelimiter;
    CSV.AddRow(FItems[0]);
    for I := 1 to FItems.Count - 1 do
      CSV.AddCell(0, FItems[I]);
    Result := CSV.CSVText;
  finally
    CSV.Free;
  end;
end;

procedure TCustomModernChips.FromCSV(const Value: string);
var
  CSV: TCSVDocument;
  Values: TStringList;
  I: Integer;
begin
  CSV    := TCSVDocument.Create;
  Values := TStringList.Create;
  try
    CSV.Delimiter := FDelimiter;
    if Value <> '' then
      CSV.CSVText := Value;
    if CSV.RowCount > 1 then
      raise EConvertError.Create('Expected one CSV record');
    if CSV.RowCount = 1 then
      for I := 0 to CSV.ColCount[0] - 1 do
        Values.Add(CSV.Cells[I, 0]);
    Items := Values;
  finally
    Values.Free;
    CSV.Free;
  end;
end;

function TCustomModernChips.GetStateColor(Index: Integer): TColor;
begin
  Result := FStateColors[Index];
end;

procedure TCustomModernChips.SetStateColor(Index: Integer; Value: TColor);
var I: Integer;
begin
  if FStateColors[Index] = Value then Exit;
  FStateColors[Index] := Value;
  for I := 0 to FChips.Count - 1 do
    if FChips[I] <> nil then Chips[I].Invalidate;
end;

procedure TCustomModernChips.ApplyChipStyle(Chip: TModernChip);
begin
end;

procedure TCustomModernChips.ChipMetricsChanged;
begin
  if FArranging or (FItems = nil) or TModernChipStrings(FItems).Updating or
    (csLoading in ComponentState) or (csDestroying in ComponentState) then Exit;
  InvalidatePreferredSize;
  if AutoSize then AdjustSize;
  Arrange;
end;

function TCustomModernChips.AcceptToken(const Value: string): Boolean;
begin
  Result := True;
end;

function TCustomModernChips.CanSelectChip: Boolean;
begin
  Result := True;
end;

procedure TCustomModernChips.SelectionChanging(Chip: TModernChip; Value: Boolean);
begin
end;

constructor TModernChipsPanel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FKind := mckFilter;
  FSelectable := True;
  FChipCornerRadius := 8;
  FChipPadding := 12;
  FChipSpacing := 4;
  FColorPalette := TModernChipColors.Create(Self);
end;

destructor TModernChipsPanel.Destroy;
begin
  FreeAndNil(FColorPalette);
  inherited Destroy;
end;

procedure TModernChipsPanel.ApplyChipStyle(Chip: TModernChip);
begin
  Chip.FCornerRadius := FChipCornerRadius;
  Chip.FPadding := FChipPadding;
  Chip.InvalidatePreferredSize;
  Chip.Invalidate;
end;

procedure TModernChipsPanel.StylesChanged;
var I: Integer;
begin
  if (FChips = nil) or (csDestroying in ComponentState) then Exit;
  for I := 0 to FChips.Count - 1 do
    if FChips[I] <> nil then ApplyChipStyle(Chips[I]);
  ChipMetricsChanged;
end;

procedure TModernChipsPanel.SetChipMetric(Index, Value: Integer);
begin
  Value := Max(0, Value);
  case Index of
    0: FChipCornerRadius := Value;
    1: FChipPadding := Value;
    2: FChipSpacing := Value;
  end;
  StylesChanged;
end;

procedure TModernChipsPanel.SetColorMode(Value: TModernChipColorMode);
begin
  if FColorMode = Value then Exit;
  FColorMode := Value;
  StylesChanged;
end;

procedure TModernChipsPanel.SetColorPalette(Value: TModernChipColors);
begin
  FColorPalette.Assign(Value);
end;

function TModernChipsPanel.CanSelectChip: Boolean;
begin
  Result := FSelectable;
end;

procedure TModernChipsPanel.SelectionChanging(Chip: TModernChip; Value: Boolean);
var I: Integer;
    Others: array of TChipClickGuard;
begin
  if not Value or FMultiSelect then Exit;
  SetLength(Others, FChips.Count);
  try
    for I := 0 to FChips.Count - 1 do
      if (Chips[I] <> Chip) and Chips[I].FSelected then
      begin
        Others[I] := TChipClickGuard.Create(nil);
        Others[I].Chip := Chips[I];
        Chips[I].FreeNotification(Others[I]);
        Chips[I].FSelected := False;
        Chips[I].InvalidatePreferredSize;
        Chips[I].Invalidate;
      end;
    for I := 0 to High(Others) do
      if (Others[I] <> nil) and (Others[I].Chip <> nil) then
        with Others[I].Chip do
          if Assigned(FOnChipSelected) then FOnChipSelected(Others[I].Chip);
  finally
    for I := 0 to High(Others) do Others[I].Free;
  end;
end;

procedure TModernChipsPanel.SetMultiSelect(Value: Boolean);
var Values: TModernChipArray;
    Guards: array of TChipClickGuard;
    I: Integer;
begin
  if FMultiSelect = Value then Exit;
  FMultiSelect := Value;
  if Value then Exit;
  Values := SelectedChips;
  SetLength(Guards, Length(Values));
  try
    for I := 1 to High(Values) do
    begin
      Guards[I] := TChipClickGuard.Create(nil);
      Guards[I].Chip := Values[I];
      Values[I].FreeNotification(Guards[I]);
    end;
    for I := 1 to High(Guards) do
      if Guards[I].Chip <> nil then Guards[I].Chip.Selected := False;
  finally
    for I := 1 to High(Guards) do Guards[I].Free;
  end;
end;

procedure TModernChipsPanel.SetSelectable(Value: Boolean);
begin
  if FSelectable = Value then Exit;
  FSelectable := Value;
  if not Value then ClearSelection;
end;

function TModernChipsPanel.SelectedChips: TModernChipArray;
var I, Count: Integer;
begin
  Result := nil;
  SetLength(Result, FChips.Count);
  Count := 0;
  for I := 0 to FChips.Count - 1 do
    if (FChips[I] <> nil) and Chips[I].Selected then
    begin
      Result[Count] := Chips[I];
      Inc(Count);
    end;
  SetLength(Result, Count);
end;

function TModernChipsPanel.SelectedIDs: TModernChipIDs;
var Values: TModernChipArray; I: Integer;
begin
  Values := SelectedChips;
  Result := nil;
  SetLength(Result, Length(Values));
  for I := 0 to High(Values) do Result[I] := Values[I].ID;
end;

procedure TModernChipsPanel.SelectedIDs(Destination: TStrings);
var Values: TModernChipIDs; I: Integer;
begin
  if Destination = nil then Exit;
  Values := SelectedIDs;
  Destination.BeginUpdate;
  try
    Destination.Clear;
    for I := 0 to High(Values) do Destination.Add(Values[I]);
  finally
    Destination.EndUpdate;
  end;
end;

procedure TModernChipsPanel.ClearSelection;
var Values: TModernChipArray; Guards: array of TChipClickGuard; I: Integer;
begin
  Values := SelectedChips;
  SetLength(Guards, Length(Values));
  try
    for I := 0 to High(Values) do
    begin
      Guards[I] := TChipClickGuard.Create(nil);
      Guards[I].Chip := Values[I];
      Values[I].FreeNotification(Guards[I]);
    end;
    for I := 0 to High(Guards) do
      if Guards[I].Chip <> nil then Guards[I].Chip.Selected := False;
  finally
    for I := 0 to High(Guards) do Guards[I].Free;
  end;
end;

procedure TModernChipsPanel.SelectMatching(const Value: string; ByID, Selected: Boolean);
var I: Integer; Match: Boolean; Guards: array of TChipClickGuard;
begin
  SetLength(Guards, FChips.Count);
  try
    for I := 0 to FChips.Count - 1 do
      if FChips[I] <> nil then
      begin
        if ByID then Match := UTF8CompareText(Chips[I].ID, Value) = 0
        else Match := UTF8CompareText(Chips[I].Caption, Value) = 0;
        if Match then
        begin
          Guards[I] := TChipClickGuard.Create(nil);
          Guards[I].Chip := Chips[I];
          Chips[I].FreeNotification(Guards[I]);
          if Selected and not FMultiSelect then Break;
        end;
      end;
    for I := 0 to High(Guards) do
      if (Guards[I] <> nil) and (Guards[I].Chip <> nil) then
        Guards[I].Chip.Selected := Selected;
  finally
    for I := 0 to High(Guards) do Guards[I].Free;
  end;
end;

procedure TModernChipsPanel.SelectByCaption(const Value: string; Selected: Boolean);
begin
  SelectMatching(Value, False, Selected);
end;

procedure TModernChipsPanel.SelectByID(const ID: string; Selected: Boolean);
begin
  SelectMatching(ID, True, Selected);
end;

procedure TModernChipsPanel.SelectByCaptions(Captions: TStrings);
var I: Integer; Guard: TChipClickGuard; Values: TStringList;
begin
  if Captions = nil then Exit;
  Values := TStringList.Create;
  Guard := TChipClickGuard.Create(nil);
  try
    Values.Assign(Captions);
    Guard.Host := Self;
    FreeNotification(Guard);
    for I := 0 to Values.Count - 1 do
    begin
      if Guard.Host = nil then Exit;
      SelectByCaption(Values[I]);
    end;
  finally
    Guard.Free;
    Values.Free;
  end;
end;

procedure TModernChipsPanel.SelectByIDs(IDs: TStrings);
var I: Integer; Guard: TChipClickGuard; Values: TStringList;
begin
  if IDs = nil then Exit;
  Values := TStringList.Create;
  Guard := TChipClickGuard.Create(nil);
  try
    Values.Assign(IDs);
    Guard.Host := Self;
    FreeNotification(Guard);
    for I := 0 to Values.Count - 1 do
    begin
      if Guard.Host = nil then Exit;
      SelectByID(Values[I]);
    end;
  finally
    Guard.Free;
    Values.Free;
  end;
end;

function TModernChipsPanel.CanAutoSize(var NewWidth, NewHeight: Integer): Boolean;
begin
  Result := inherited CanAutoSize(NewWidth, NewHeight);
  NewWidth := Width;
end;

procedure TModernChipsPanel.DoAutoSize;
var PreferredWidth, PreferredHeight, NewTop: Integer;
begin
  if HeightIsAnchored then Exit;
  GetPreferredSize(PreferredWidth, PreferredHeight);
  if (PreferredHeight <= 0) or (PreferredHeight = Height) then Exit;
  NewTop := Top;
  if akBottom in Anchors then Inc(NewTop, Height - PreferredHeight);
  SetBoundsKeepBase(Left, NewTop, Width, PreferredHeight);
end;

procedure TModernChipsPanel.CalculatePreferredSize(var PreferredWidth,
  PreferredHeight: Integer; WithThemeSpace: Boolean);
var I, Limit, X, H, W, RowHeight, Gap: Integer;
begin
  PreferredWidth := 0;
  PreferredHeight := 0;
  if FChips = nil then Exit;
  Gap := Scale96ToFont(FChipSpacing);
  Limit := Max(1, ClientWidth - Scale96ToFont(8));
  X := 0;
  RowHeight := 0;
  for I := 0 to FChips.Count - 1 do
    if FChips[I] <> nil then
    begin
      Chips[I].GetPreferredSize(W, H, False, False);
      W := Min(W, Limit);
      if (FLayout = mclWrap) and (X > 0) and (X + W > Limit) then
      begin
        Inc(PreferredHeight, RowHeight + Gap);
        X := 0;
        RowHeight := 0;
      end;
      Inc(X, W + Gap);
      RowHeight := Max(RowHeight, H);
    end;
  Inc(PreferredHeight, RowHeight);
  if (FLayout = mclHorizontal) and (X - Gap > Limit) then
    Inc(PreferredHeight, Gap + FPanelScroll.HorzScrollBar.Size)
  else Inc(PreferredHeight, Scale96ToFont(8));
end;

procedure TCustomModernChips.SetLayout(Value: TModernChipsLayout);
begin
  if FLayout = Value then
    Exit;
  FLayout := Value;
  if FPanelScroll <> nil then
  begin
    FPanelScroll.HorzScrollBar.Position := 0;
    FPanelScroll.VertScrollBar.Position := 0;
  end;
  ChipMetricsChanged;
end;

procedure TCustomModernChips.SetKind(Value: TModernChipKind);
begin
  if FKind = Value then
    Exit;
  FKind := Value;
  SyncChips;
end;

function TCustomModernChips.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TCustomModernChips.SetThemeManager(Value: TModernThemeManager);
var
  I: Integer;
begin
  if FEditor <> nil then
    FEditor.ThemeManager := Value;
  if FPanelScroll <> nil then
    FPanelScroll.ThemeManager := Value;
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
  for I := 0 to FChips.Count - 1 do
    if FChips[I] <> nil then Chips[I].ThemeManager := Value;
end;

function TCustomModernChips.GetChip(Index: Integer): TModernChip;
begin
  Result := TModernChip(FChips[Index]);
end;

procedure TCustomModernChips.ItemsChanged;
var Added, Removed: TFPList;
    I: Integer;
begin
  if (csLoading in ComponentState) or (csDestroying in ComponentState) then Exit;
  Application.RemoveAsyncCalls(Self);
  if not AcceptValueChange then Exit;
  SyncChips;
  Added := TFPList.Create;
  Removed := TFPList.Create;
  try
    for I := 0 to FChips.Count - 1 do
      if not Chips[I].FAddedNotified then
      begin
        Chips[I].FAddedNotified := True;
        Added.Add(Chips[I]);
      end;
    Removed.Assign(FRemovedChips);
    FRemovedChips.Clear;
    DispatchChanges(Added, Removed);
  finally
    Removed.Free;
    Added.Free;
  end;
end;

procedure TCustomModernChips.DispatchChanges(Added, Removed: TFPList);
var Guards: array of TChipClickGuard;
    HostGuard: TChipClickGuard;
    I, Index: Integer;
    Chip: TModernChip;
begin
  HostGuard := TChipClickGuard.Create(nil);
  SetLength(Guards, Added.Count + Removed.Count);
  try
    HostGuard.Host := Self;
    FreeNotification(HostGuard);
    for I := 0 to High(Guards) do
    begin
      Guards[I] := TChipClickGuard.Create(nil);
      if I < Added.Count then Chip := TModernChip(Added[I])
      else Chip := TModernChip(Removed[I - Added.Count]);
      Guards[I].Chip := Chip;
      Chip.FreeNotification(Guards[I]);
    end;
    for I := 0 to High(Guards) do
    begin
      if HostGuard.Host = nil then Exit;
      Chip := Guards[I].Chip;
      if Chip = nil then Continue;
      if I < Added.Count then
      begin
        Index := FChips.IndexOf(Chip);
        if (Index >= 0) and Assigned(FOnChipAdded) then FOnChipAdded(Self, Index, Chip);
      end
      else
      begin
        if Assigned(Chip.FOnChipRemoved) then Chip.FOnChipRemoved(Chip);
        if (HostGuard.Host <> nil) and (Guards[I].Chip <> nil) and Assigned(FOnChipRemoved) then
          FOnChipRemoved(Self, Chip.Index, Chip);
        Guards[I].Chip.Free;
      end;
    end;
    if (HostGuard.Host <> nil) and Assigned(FOnChange) then FOnChange(Self);
  finally
    for I := 0 to High(Guards) do Guards[I].Free;
    HostGuard.Free;
  end;
end;

procedure TCustomModernChips.GetChildren(Proc: TGetChildProc; Root: TComponent);
begin
  // The viewport and editor are rebuilt by the constructor.
  if Root <> Self then
    inherited GetChildren(Proc, Root);
end;

procedure TCustomModernChips.Loaded;
var I: Integer;
begin
  inherited Loaded;
  if (FMaxChips > 0) and (FItems.Count > FMaxChips) then
  begin
    FItems.BeginUpdate;
    try
      while FItems.Count > FMaxChips do
        FItems.Delete(FItems.Count - 1);
    finally
      FItems.EndUpdate;
    end;
  end;
  SyncChips;
  for I := 0 to FChips.Count - 1 do Chips[I].FAddedNotified := True;
end;

procedure TCustomModernChips.SyncChips;
var
  I: Integer;
  Chip: TModernChip;
begin
  if csLoading in ComponentState then
    Exit;
  FViewport.DisableAlign;
  try
    for I := 0 to FItems.Count - 1 do
      if FChips[I] = nil then
      begin
        Chip := TModernChip.Create(FViewport);
        FChips[I] := Chip;
        Chip.AutoSize := False;
        Chip.Parent := FViewport;
        Chip.FHost := Self;
        Inc(FNextRemovalSerial);
        Chip.FRemovalSerial := FNextRemovalSerial;
        Chip.FID := FItems[I];
        Chip.OnEnter := @ChipFocused;
        Chip.OnExit := @FocusChanged;
        ConnectChildEvents(Chip);
        Chip.OnKeyDown := @ChipKeyDown;
        if FEditor <> nil then
        begin
          Chip.Removable := not FEditor.ReadOnly;
          Chip.TabStop := FEditor.TabStop;
        end;
        Chip.OnRemove := @RemoveChip;
        Chip.ThemeManager := ThemeManager;
      end;
    for I := 0 to FItems.Count - 1 do
    begin
      Chip := Chips[I];
      Chip.FIndex := I;
      Chip.Caption := FItems[I];
      Chip.Kind := FKind;
      ApplyChipStyle(Chip);
    end;
    if FEditor <> nil then FEditor.TabOrder := FViewport.ControlCount - 1;
    InvalidatePreferredSize;
    if AutoSize then AdjustSize;
    Arrange;
  finally
    FViewport.EnableAlign;
  end;
end;

procedure TCustomModernChips.ChipFocused(Sender: TObject);
begin
  if FEditor <> nil then
    Arrange
  else
  if FPanelScroll <> nil then
    FPanelScroll.ScrollInView(TControl(Sender));
  FocusChanged(Sender);
end;

procedure TCustomModernChips.FocusChanged(Sender: TObject);
begin
  TControl(Sender).Invalidate;
  Invalidate;
end;

procedure TCustomModernChips.RemoveChip(Sender: TObject);
var
  Index: Integer;
begin
  Index := FChips.IndexOf(Sender);
  if Index < 0 then
    Exit;
  // Run after the chip's mouse or keyboard handler returns.
  Application.QueueAsyncCall(@DeleteQueuedChip, Chips[Index].FRemovalSerial);
end;

procedure TCustomModernChips.DeleteQueuedChip(Serial: PtrInt);
var
  Index, CurrentIndex: Integer;
  Guard: TChipClickGuard;
begin
  if not IsEnabled or ((FEditor <> nil) and FEditor.ReadOnly) then Exit;
  for Index := 0 to FChips.Count - 1 do
    if (Chips[Index] <> nil) and (Chips[Index].FRemovalSerial = Serial) then
    begin
      Guard := TChipClickGuard.Create(nil);
      try
        Guard.Host := Self;
        FreeNotification(Guard);
        if (FEditor <> nil) and Chips[Index].Focused and FEditor.CanFocus then FEditor.SetFocus;
        if (Guard.Host <> nil) and IsEnabled and ((FEditor = nil) or not FEditor.ReadOnly) then
          for CurrentIndex := 0 to FChips.Count - 1 do
            if (Chips[CurrentIndex] <> nil) and (Chips[CurrentIndex].FRemovalSerial = Serial) then
            begin
              DeleteChip(CurrentIndex);
              Break;
            end;
      finally
        Guard.Free;
      end;
      Exit;
    end;
end;

procedure TCustomModernChips.ChipKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Index: Integer;
  Target: TWinControl;
  Guard: TChipClickGuard;
begin
  if Assigned(OnKeyDown) then
  begin
    Guard := TChipClickGuard.Create(nil);
    try
      Guard.Host := Self;
      Guard.Chip := TModernChip(Sender);
      FreeNotification(Guard);
      Guard.Chip.FreeNotification(Guard);
      OnKeyDown(Self, Key, Shift);
      if (Guard.Host = nil) or (Guard.Chip = nil) then
      begin
        Key := 0;
        Exit;
      end;
    finally
      Guard.Free;
    end;
  end;
  if (FEditor = nil) or (Shift <> []) or not (Key in [VK_LEFT, VK_RIGHT]) then
    Exit;
  Index := FChips.IndexOf(Sender);
  if Index < 0 then Exit;
  if Key = VK_LEFT then
    Dec(Index)
  else
    Inc(Index);
  if Index < 0 then
    Exit;
  if Index < FChips.Count then
    Target := Chips[Index]
  else
    Target := FEditor;
  if Target.CanFocus then
  begin
    Key := 0;
    Target.SetFocus;
  end;
end;

procedure TCustomModernChips.ArrangeEditor(Gap: Integer);
var
  I, X, ChipWidth, ChipHeight, EditWidth, FocusLeft, FocusRight, Inset: Integer;
  ChipSizes: array of TSize;
  ViewWidth, ViewHeight: Integer;
  ViewBounds: TRect;
begin
  Inset := 0;
  if FEditor.Border.Style <> psClear then
    Inset    := Max(1, FEditor.Border.Width);
  ViewWidth  := Max(0, ClientWidth - FEditor.Padding.Left - FEditor.Padding.Right - 2 * Inset);
  ViewHeight := Max(0, ClientHeight - FEditor.Padding.Top - FEditor.Padding.Bottom - 2 * Inset);
  ViewBounds := Bounds(Inset + FEditor.Padding.Left, Inset + FEditor.Padding.Top,
    ViewWidth, ViewHeight);
  if not EqualRect(FViewport.BoundsRect, ViewBounds) then
    FViewport.BoundsRect := ViewBounds;
  SetLength(ChipSizes, FChips.Count);
  X := 0;
  FocusLeft := -1;
  FocusRight := 0;
  for I := 0 to FChips.Count - 1 do
  begin
    Chips[I].GetPreferredSize(ChipWidth, ChipHeight, False, False);
    ChipWidth    := Min(ChipWidth, Max(1, ViewWidth));
    ChipSizes[I] := Size(ChipWidth, ChipHeight);
    if Chips[I].Focused then
    begin
      FocusLeft  := X;
      FocusRight := X + ChipWidth;
    end;
    Inc(X, ChipWidth + Gap);
  end;
  EditWidth := Min(ViewWidth, Max(Scale96ToFont(FMinEditWidth), ViewWidth - X));
  if FocusLeft < 0 then
  begin
    FocusLeft  := X;
    FocusRight := X + EditWidth;
  end;
  FEditOffset := Min(FEditOffset, Max(0, X + EditWidth - ViewWidth));
  if FocusLeft >= 0 then
    FEditOffset := Min(FocusLeft, Max(FEditOffset, FocusRight - ViewWidth));

  X := 0;
  for I := 0 to FChips.Count - 1 do
  begin
    Chips[I].SetBounds(X - FEditOffset, Max(0, (ViewHeight - ChipSizes[I].CY) div 2),
      ChipSizes[I].CX, ChipSizes[I].CY);
    Inc(X, ChipSizes[I].CX + Gap);
  end;
  FEditor.SetBounds(X - FEditOffset, 0, EditWidth, ViewHeight);
end;

procedure TCustomModernChips.Arrange;
var
  I, X, Y, Gap, RowHeight, Limit, ChipWidth, ChipHeight, Spacing: Integer;
  OffsetX, OffsetY, ViewHeight, ViewWidth, ContentHeight: Integer;
  ContentWidth, RowCenter, ViewTop, ScrollHeight: Integer;
  Wrap, NeedsHorizontalScroll: Boolean;
  ChipSizes: array of TSize;
  Chip: TModernChip;

  procedure LayoutChips(PlaceChips: Boolean);
  var
    ChipIndex: Integer;
  begin
    X := 0;
    Y := 0;
    RowHeight := 0;
    for ChipIndex := 0 to High(ChipSizes) do
    begin
      ChipWidth := Min(ChipSizes[ChipIndex].CX, Max(1, Limit));
      ChipHeight := ChipSizes[ChipIndex].CY;
      if Wrap and (X > 0) and (X + ChipWidth > Limit) then
      begin
        X := 0;
        Inc(Y, RowHeight + Spacing);
        RowHeight := 0;
      end;
      if PlaceChips then
      begin
        Chip := Chips[ChipIndex];
        if Wrap then
          Chip.SetBounds(X - OffsetX, Y - OffsetY, ChipWidth, ChipHeight)
        else
          Chip.SetBounds(X - OffsetX, Max(0, RowCenter - ViewTop - ChipHeight div 2),
            ChipWidth, ChipHeight);
      end;
      Inc(X, ChipWidth + Spacing);
      RowHeight := Max(RowHeight, ChipHeight);
    end;
  end;
begin
  if (FViewport = nil) or (FChips = nil) or FArranging or (csLoading in ComponentState) or
    (csDestroying in ComponentState) then
    Exit;
  if FChips.IndexOf(nil) >= 0 then Exit;
  FArranging := True;
  FViewport.DisableAlign;
  if FPanelScroll <> nil then
    FPanelScroll.Content.DisableAlign;
  try
    Gap := Scale96ToFont(4);
    Spacing := Gap;
    if Self is TModernChipsPanel then
      Spacing := Scale96ToFont(TModernChipsPanel(Self).FChipSpacing);
    ViewHeight := Max(0, ClientHeight - 2 * Gap);
    ViewWidth := Max(0, ClientWidth - 2 * Gap);
    if FEditor <> nil then
    begin
      ArrangeEditor(Gap);
      Exit;
    end;
    if FPanelScroll = nil then
      Exit;
    Wrap      := FLayout = mclWrap;
    ViewTop   := Gap;
    RowCenter := ClientHeight div 2;
    Limit := ViewWidth;
    SetLength(ChipSizes, FChips.Count);
    for I := 0 to High(ChipSizes) do
    begin
      Chips[I].GetPreferredSize(ChipWidth, ChipHeight, False, False);
      ChipSizes[I] := Size(ChipWidth, ChipHeight);
    end;
    LayoutChips(False);
    if not Wrap then
    begin
      ContentWidth := Max(0, X - Spacing);
      NeedsHorizontalScroll := (ViewWidth > 0) and (ContentWidth > ViewWidth);
      if NeedsHorizontalScroll then
      begin
        ScrollHeight := FPanelScroll.HorzScrollBar.Size;
        ViewHeight   := Min(ClientHeight, RowHeight + Spacing + ScrollHeight);
        ViewTop      := ClientHeight - ViewHeight;
        RowCenter    := ViewTop + Max(0, ViewHeight - ScrollHeight - Spacing) div 2;
      end
      else
      begin
        ViewHeight := Min(ViewHeight, RowHeight);
        ViewTop    := Max(Gap, (ClientHeight - ViewHeight) div 2);
        RowCenter  := ViewTop + ViewHeight div 2;
      end;
    end;
    if Wrap and (Y + RowHeight > ViewHeight) then
      Limit := Max(1, Limit - FPanelScroll.VertScrollBar.Size);

    FViewport.SetBounds(Gap, ViewTop, ViewWidth, ViewHeight);
    FPanelScroll.HorzScrollBar.Visible := not Wrap;
    FPanelScroll.VertScrollBar.Visible := Wrap;
    OffsetX := FPanelScroll.HorzScrollBar.Position;
    OffsetY := FPanelScroll.VertScrollBar.Position;
    LayoutChips(True);

    if Wrap then
    begin
      ContentHeight := Y + RowHeight;
      FPanelScroll.HorzScrollBar.Range := 0;
      FPanelScroll.VertScrollBar.Range := ContentHeight;
    end
    else
    begin
      FPanelScroll.VertScrollBar.Range := 0;
      FPanelScroll.HorzScrollBar.Range := Max(0, X - Spacing);
    end;
    FPanelScroll.UpdateScrollBars;
  finally
    try
      if FPanelScroll <> nil then
        FPanelScroll.Content.EnableAlign;
      FViewport.EnableAlign;
    finally
      FArranging := False;
    end;
  end;
end;

procedure TCustomModernChips.Resize;
begin
  inherited Resize;
  if Self is TModernChipsPanel then InvalidatePreferredSize;
  Arrange;
end;

procedure TCustomModernChips.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  if FEditor <> nil then
    FEditor.ParentFont := True;
  UpdateColors;
  Arrange;
end;

procedure TCustomModernChips.ConnectChildEvents(Child: TWinControl);
begin
  with TChipsEventControl(Child) do
  begin
    OnMouseDown  := @ChildMouseDown;
    OnMouseUp    := @ChildMouseUp;
    OnMouseMove  := @ChildMouseMove;
    OnMouseEnter := @ChildMouseEnter;
    OnMouseLeave := @ChildMouseLeave;
    OnMouseWheel := @ChildMouseWheel;
    OnClick      := @ChildClick;
    OnDblClick   := @ChildDblClick;
    OnContextPopup := @ChildContextPopup;
    OnKeyUp      := @ChildKeyUp;
    OnKeyPress   := @ChildKeyPress;
    OnUTF8KeyPress := @ChildUTF8KeyPress;
  end;
end;

procedure TCustomModernChips.ChildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  if not Assigned(OnMouseDown) then
    Exit;
  P := TControl(Sender).ClientToParent(Point(X, Y), Self);
  OnMouseDown(Self, Button, Shift, P.X, P.Y);
end;

procedure TCustomModernChips.ChildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  if not Assigned(OnMouseUp) then
    Exit;
  P := TControl(Sender).ClientToParent(Point(X, Y), Self);
  OnMouseUp(Self, Button, Shift, P.X, P.Y);
end;

procedure TCustomModernChips.ChildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  if not Assigned(OnMouseMove) then
    Exit;
  P := TControl(Sender).ClientToParent(Point(X, Y), Self);
  OnMouseMove(Self, Shift, P.X, P.Y);
end;

procedure TCustomModernChips.ChildMouseEnter(Sender: TObject);
begin
  MouseEnter;
end;

procedure TCustomModernChips.ChildMouseLeave(Sender: TObject);
begin
  if HandleAllocated and PtInRect(ClientRect, ScreenToClient(Mouse.CursorPos)) then
    Exit;
  MouseLeave;
end;

procedure TCustomModernChips.MouseEnter;
begin
  if FFieldHovered then
    Exit;
  FFieldHovered := True;
  if FEditor <> nil then
    FEditor.Invalidate
  else
    Invalidate;
  inherited MouseEnter;
end;

procedure TCustomModernChips.MouseLeave;
begin
  if not FFieldHovered then
    Exit;
  if HandleAllocated and PtInRect(ClientRect, ScreenToClient(Mouse.CursorPos)) then
    Exit;
  FFieldHovered := False;
  if FEditor <> nil then
    FEditor.Invalidate
  else
    Invalidate;
  inherited MouseLeave;
end;

procedure TCustomModernChips.ChildMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint; var Handled: Boolean);
var
  P: TPoint;
begin
  P := TControl(Sender).ClientToParent(MousePos, Self);
  Handled := DoMouseWheel(Shift, WheelDelta, P);
  if (FPanelScroll <> nil) and (Sender is TModernChip) then
    Handled := RouteModernChildMouseWheel(TControl(Sender), Shift, WheelDelta, MousePos, Handled);
end;

procedure TCustomModernChips.ChildClick(Sender: TObject);
var
  Guard: TChipClickGuard;
  Index: Integer;
begin
  if not (Sender is TModernChip) or not Assigned(FOnChipClick) then
  begin
    Click;
    Exit;
  end;
  Guard := TChipClickGuard.Create(nil);
  try
    Guard.Host := Self;
    Guard.Chip := TModernChip(Sender);
    FreeNotification(Guard);
    Guard.Chip.FreeNotification(Guard);
    Click;
    if (Guard.Host = nil) or (Guard.Chip = nil) then
      Exit;
    Index := FChips.IndexOf(Guard.Chip);
    if (Index >= 0) and Assigned(FOnChipClick) then
      FOnChipClick(Self, Index, Guard.Chip);
  finally
    Guard.Free;
  end;
end;

procedure TCustomModernChips.ChildDblClick(Sender: TObject);
begin
  DblClick;
end;

procedure TCustomModernChips.ChildContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
  if MousePos <> Point(-1, -1) then
    MousePos := TControl(Sender).ClientToParent(MousePos, Self);
  DoContextPopup(MousePos, Handled);
end;

procedure TCustomModernChips.ChildKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Assigned(OnKeyUp) then
    OnKeyUp(Self, Key, Shift);
end;

procedure TCustomModernChips.ChildKeyPress(Sender: TObject; var Key: Char);
begin
  if Assigned(OnKeyPress) then
    OnKeyPress(Self, Key);
end;

procedure TCustomModernChips.ChildUTF8KeyPress(Sender: TObject; var UTF8Key: TUTF8Char);
begin
  if Assigned(OnUTF8KeyPress) then
    OnUTF8KeyPress(Self, UTF8Key);
end;

procedure TCustomModernChips.EnabledChanged;
begin
  inherited EnabledChanged;
  Invalidate;
end;

procedure TCustomModernChips.UpdateColors;
var
  Background: TColor;
begin
  if FViewport = nil then
    Exit;
  if FEditor <> nil then
  begin
    FEditor.Color   := GetRGBColorResolvingParent;
    FEditor.Enabled := IsEnabled;
    TChipsEventControl(FViewport).Color := FEditor.EffectiveBackgroundColor;
    Exit;
  end;
  Background := GetRGBColorResolvingParent;
  if TChipsEventControl(FViewport).Color <> Background then
    TChipsEventControl(FViewport).Color := Background;
end;

procedure TCustomModernChips.Invalidate;
begin
  if not (csDestroying in ComponentState) then
    UpdateColors;
  inherited Invalidate;
end;

procedure TCustomModernChips.Paint;
begin
  UpdateColors;
  if FEditor <> nil then
    TChipsInput(FEditor).PaintHostFrame
  else if FPanelScroll <> nil then
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := FPanelScroll.EffectiveBackgroundColor;
    Canvas.FillRect(ClientRect);
  end;
end;

constructor TModernChipsEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FAutoCompleteMinChars := 1;
  FInvalidTokens := TStringList.Create;
  FAutoCompleteTokens := TStringList.Create;
  FInvalidTokens.OnChange := @TokensChanged;
  FAutoCompleteTokens.OnChange := @TokensChanged;
  FMinEditWidth := 96;
  FKind   := mckInput;
  FLayout := mclHorizontal;
  FEditor := TChipsInput.Create(Self);
  { ArrangeEditor owns the input height, including when the host is auto-sized. }
  FEditor.AutoSize := False;
  Cursor  := crIBeam;
  ConnectChildEvents(FEditor);
  FEditor.Parent     := FViewport;
  FEditor.ParentFont := True;
  FEditor.TabStop    := True;
  FEditor.OnChange   := @PendingTextChanged;
  FEditor.OnEditingDone := @PendingEditingDone;
  FEditor.OnValidate := @ValidatePending;
  FEditor.OnEnter    := @ChipFocused;
  FEditor.OnExit     := @FocusChanged;
  FEditor.OnKeyDown  := @EditorKeyDown;
  FEditor.OnUTF8KeyPress := @EditorUTF8KeyPress;
  Constraints.MinWidth := Scale96ToFont(FMinEditWidth + 8);
  SetInitialBounds(0, 0, 320, 68);
  Arrange;
end;

function TModernChipsEdit.GetInputCursor: TCursor;
begin
  Result := FEditor.Cursor;
end;

procedure TModernChipsEdit.SetInputCursor(Value: TCursor);
begin
  FEditor.Cursor := Value;
  TControl(Self).Cursor := Value;
end;

function TModernChipsEdit.GetInputAccessibleName: TCaption;
begin
  Result := FEditor.AccessibleName;
end;

procedure TModernChipsEdit.SetInputAccessibleName(Value: TCaption);
begin
  FEditor.AccessibleName := Value;
end;

function TModernChipsEdit.GetInputAccessibleDescription: TCaption;
begin
  Result := FEditor.AccessibleDescription;
end;

procedure TModernChipsEdit.SetInputAccessibleDescription(Value: TCaption);
begin
  FEditor.AccessibleDescription := Value;
end;

function TModernChipsEdit.GetInputAccessibleRole: TLazAccessibilityRole;
begin
  Result := FEditor.AccessibleRole;
end;

procedure TModernChipsEdit.SetInputAccessibleRole(Value: TLazAccessibilityRole);
begin
  FEditor.AccessibleRole := Value;
end;

function TModernChipsEdit.GetInputTabStop: Boolean;
begin
  Result := FEditor.TabStop;
end;

procedure TModernChipsEdit.SetInputTabStop(Value: Boolean);
var
  I: Integer;
begin
  FEditor.TabStop := Value;
  for I := 0 to FChips.Count - 1 do
    if FChips[I] <> nil then Chips[I].TabStop := Value;
end;

procedure TModernChipsEdit.SetFocus;
begin
  if (FEditor <> nil) and FEditor.CanFocus then
    FEditor.SetFocus
  else
    inherited SetFocus;
end;

procedure TModernChipsEdit.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (FEditor <> nil) and FEditor.CanFocus then
    FEditor.SetFocus;
  inherited MouseDown(Button, Shift, X, Y);
end;

function TModernChipsEdit.CanAutoSize(var NewWidth, NewHeight: Integer): Boolean;
begin
  Result := inherited CanAutoSize(NewWidth, NewHeight);
  NewWidth := Width;
end;

procedure TModernChipsEdit.DoAutoSize;
var
  PreferredWidth, PreferredHeight, NewTop: Integer;
begin
  if (FEditor = nil) or HeightIsAnchored then
    Exit;
  GetPreferredSize(PreferredWidth, PreferredHeight);
  if (PreferredHeight <= 0) or (PreferredHeight = Height) then
    Exit;
  NewTop := Top;
  if akBottom in Anchors then
    Inc(NewTop, Height - PreferredHeight);
  SetBoundsKeepBase(Left, NewTop, Width, PreferredHeight);
end;

procedure TModernChipsEdit.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  I, Inset, ChildWidth, ChildHeight: Integer;
begin
  { The viewport is laid out by ArrangeEditor; its current bounds must not
    contribute to the host's preferred size. }
  PreferredWidth := 0;
  PreferredHeight := 0;
  if FEditor = nil then
    Exit;
  FEditor.GetPreferredSize(ChildWidth, PreferredHeight, True, WithThemeSpace);
  Inset := FEditor.Padding.Top + FEditor.Padding.Bottom;
  if FEditor.Border.Style <> psClear then
    Inc(Inset, 2 * Max(1, FEditor.Border.Width));
  PreferredHeight := Max(PreferredHeight, Scale96ToFont(32) + Inset);
  for I := 0 to FChips.Count - 1 do
  begin
    if FChips[I] = nil then Continue;
    Chips[I].GetPreferredSize(ChildWidth, ChildHeight, True, WithThemeSpace);
    PreferredHeight := Max(PreferredHeight, ChildHeight + Inset);
  end;
  PreferredWidth := 0;
end;

function TModernChipsEdit.GetTokens(Index: Integer): TStrings;
begin
  if Index = 0 then Result := FInvalidTokens else Result := FAutoCompleteTokens;
end;

procedure TModernChipsEdit.SetTokens(Index: Integer; Value: TStrings);
begin
  GetTokens(Index).Assign(Value);
end;

procedure TModernChipsEdit.SetAutoCompleteMinChars(Value: Integer);
begin
  FAutoCompleteMinChars := Max(0, Value);
end;

procedure TModernChipsEdit.TokensChanged(Sender: TObject);
begin
  if FEditor <> nil then FEditor.ClearValidation;
end;

function TModernChipsEdit.AcceptToken(const Value: string): Boolean;
var I: Integer;
begin
  Result := True;
  if FInvalidTokens = nil then Exit;
  for I := 0 to FInvalidTokens.Count - 1 do
    if UTF8CompareText(Trim(Value), Trim(FInvalidTokens[I])) = 0 then Exit(False);
end;

destructor TModernChipsEdit.Destroy;
begin
  FreeAndNil(FInvalidTokens);
  FreeAndNil(FAutoCompleteTokens);
  inherited Destroy;
end;

function TModernChipsEdit.GetAppearance: TModernEditAppearance;
begin
  Result := FEditor.Appearance;
end;

procedure TModernChipsEdit.SetAppearance(Value: TModernEditAppearance);
begin
  FEditor.Appearance := Value;
end;

function TModernChipsEdit.GetBorder: TPen;
begin
  Result := FEditor.Border;
end;

procedure TModernChipsEdit.SetBorder(Value: TPen);
begin
  FEditor.Border := Value;
end;

function TModernChipsEdit.GetPadding: TModernEditPadding;
begin
  Result := FEditor.Padding;
end;

procedure TModernChipsEdit.SetPadding(Value: TModernEditPadding);
begin
  FEditor.Padding := Value;
end;

function TModernChipsEdit.GetAlignment: TAlignment;
begin
  Result := FEditor.Alignment;
end;

procedure TModernChipsEdit.SetAlignment(Value: TAlignment);
begin
  FEditor.Alignment := Value;
end;

function TModernChipsEdit.GetLayout: TTextLayout;
begin
  Result := FEditor.Layout;
end;

procedure TModernChipsEdit.SetLayout(Value: TTextLayout);
begin
  FEditor.Layout := Value;
end;

function TModernChipsEdit.GetRoundedCorners: Boolean;
begin
  Result := FEditor.RoundedCorners;
end;

procedure TModernChipsEdit.SetRoundedCorners(Value: Boolean);
begin
  FEditor.RoundedCorners := Value;
end;

function TModernChipsEdit.GetFocusColor: TColor;
begin
  Result := FEditor.FocusColor;
end;

procedure TModernChipsEdit.SetFocusColor(Value: TColor);
begin
  FEditor.FocusColor := Value;
end;

function TModernChipsEdit.GetTextHintColor: TColor;
begin
  Result := FEditor.TextHintColor;
end;

procedure TModernChipsEdit.SetTextHintColor(Value: TColor);
begin
  FEditor.TextHintColor := Value;
end;

function TModernChipsEdit.GetSelectionColor: TColor;
begin
  Result := FEditor.SelectionColor;
end;

procedure TModernChipsEdit.SetSelectionColor(Value: TColor);
begin
  FEditor.SelectionColor := Value;
end;

function TModernChipsEdit.GetSelectionTextColor: TColor;
begin
  Result := FEditor.SelectionTextColor;
end;

procedure TModernChipsEdit.SetSelectionTextColor(Value: TColor);
begin
  FEditor.SelectionTextColor := Value;
end;

function TModernChipsEdit.GetInactiveSelectionColor: TColor;
begin
  Result := FEditor.InactiveSelectionColor;
end;

procedure TModernChipsEdit.SetInactiveSelectionColor(Value: TColor);
begin
  FEditor.InactiveSelectionColor := Value;
end;

function TModernChipsEdit.GetInvalidColor: TColor;
begin
  Result := FEditor.InvalidColor;
end;

procedure TModernChipsEdit.SetInvalidColor(Value: TColor);
begin
  FEditor.InvalidColor := Value;
end;

function TModernChipsEdit.GetReadOnly: Boolean;
begin
  Result := FEditor.ReadOnly;
end;

procedure TModernChipsEdit.SetReadOnly(Value: Boolean);
var
  I: Integer;
begin
  FEditor.ReadOnly := Value;
  for I := 0 to FChips.Count - 1 do
    if FChips[I] <> nil then Chips[I].Removable := not Value;
  Arrange;
end;

function TModernChipsEdit.GetMaxLength: Integer;
begin
  Result := FEditor.MaxLength;
end;

procedure TModernChipsEdit.SetMaxLength(Value: Integer);
begin
  FEditor.MaxLength := Value;
end;

function TModernChipsEdit.GetHideSelection: Boolean;
begin
  Result := FEditor.HideSelection;
end;

procedure TModernChipsEdit.SetHideSelection(Value: Boolean);
begin
  FEditor.HideSelection := Value;
end;

function TModernChipsEdit.GetAutoSelect: Boolean;
begin
  Result := FEditor.AutoSelect;
end;

procedure TModernChipsEdit.SetAutoSelect(Value: Boolean);
begin
  FEditor.AutoSelect := Value;
end;

function TModernChipsEdit.GetCharCase: TEditCharCase;
begin
  Result := FEditor.CharCase;
end;

procedure TModernChipsEdit.SetCharCase(Value: TEditCharCase);
begin
  FEditor.CharCase := Value;
end;

function TModernChipsEdit.GetPasswordChar: Char;
begin
  Result := FEditor.PasswordChar;
end;

procedure TModernChipsEdit.SetPasswordChar(Value: Char);
begin
  FEditor.PasswordChar := Value;
end;

function TModernChipsEdit.GetDefaultContextMenu: Boolean;
begin
  Result := FEditor.DefaultContextMenu;
end;

procedure TModernChipsEdit.SetDefaultContextMenu(Value: Boolean);
begin
  FEditor.DefaultContextMenu := Value;
end;

function TModernChipsEdit.GetCaretColor: TColor;
begin
  Result := FEditor.CaretColor;
end;

procedure TModernChipsEdit.SetCaretColor(Value: TColor);
begin
  FEditor.CaretColor := Value;
end;

function TModernChipsEdit.GetCaretWidth: Integer;
begin
  Result := FEditor.CaretWidth;
end;

procedure TModernChipsEdit.SetCaretWidth(Value: Integer);
begin
  FEditor.CaretWidth := Value;
end;

function TModernChipsEdit.GetCaretBlinkInterval: Integer;
begin
  Result := FEditor.CaretBlinkInterval;
end;

procedure TModernChipsEdit.SetCaretBlinkInterval(Value: Integer);
begin
  FEditor.CaretBlinkInterval := Value;
end;

function TModernChipsEdit.GetUseSystemCaretBlink: Boolean;
begin
  Result := FEditor.UseSystemCaretBlink;
end;

procedure TModernChipsEdit.SetUseSystemCaretBlink(Value: Boolean);
begin
  FEditor.UseSystemCaretBlink := Value;
end;

procedure TModernChipsEdit.PendingTextChanged(Sender: TObject);
begin
  if not (csLoading in ComponentState) and Assigned(FOnTextChange) then
    FOnTextChange(Self);
end;

procedure TModernChipsEdit.PendingEditingDone(Sender: TObject);
begin
  if Assigned(FOnEditingDone) then
    FOnEditingDone(Self);
end;

procedure TModernChipsEdit.ValidatePending(Sender: TObject; var Value: string;
  var Accept: Boolean; var ErrorMessage: string);
var Guard: TChipClickGuard;
begin
  Accept := AcceptToken(Value);
  if not Accept then
  begin
    ErrorMessage := rsModernChipInvalidToken;
    Exit;
  end;
  Guard := TChipClickGuard.Create(nil);
  try
    Guard.Host := Self;
    FreeNotification(Guard);
    if Assigned(FOnValidate) then FOnValidate(Self, Value, Accept, ErrorMessage);
    if (Guard.Host <> nil) and Accept and not AcceptToken(Value) then
    begin
      Accept := False;
      ErrorMessage := rsModernChipInvalidToken;
    end;
  finally
    Guard.Free;
  end;
end;

procedure TModernChipsEdit.ClearValidation;
begin
  FEditor.ClearValidation;
end;

function TModernChipsEdit.HasInvalidText: Boolean;
begin
  Result := FEditor.Invalid;
end;

function TModernChipsEdit.GetValidationMessage: string;
begin
  Result := FEditor.ValidationMessage;
end;

function TModernChipsEdit.GetText: TCaption;
begin
  Result := FEditor.Text;
end;

procedure TModernChipsEdit.SetText(const Value: TCaption);
begin
  FEditor.Text := Value;
end;

function TModernChipsEdit.GetTextHint: TTranslateString;
begin
  Result := FEditor.TextHint;
end;

procedure TModernChipsEdit.SetTextHint(const Value: TTranslateString);
begin
  FEditor.TextHint := Value;
end;

procedure TModernChipsEdit.SetMinEditWidth(Value: Integer);
begin
  FMinEditWidth := Max(1, Value);
  Constraints.MinWidth := Scale96ToFont(FMinEditWidth + 8);
  Arrange;
end;

function TModernChipsEdit.CommitText: Boolean;
var Value: string;
    Guard: TChipClickGuard;
begin
  Result := False;
  Value := Trim(FEditor.Text);
  if not IsEnabled or FEditor.ReadOnly or (Value = '') or
    TModernChipStrings(FItems).IsFull then Exit;
  Guard := TChipClickGuard.Create(nil);
  try
    Guard.Host := Self;
    FreeNotification(Guard);
    if not FEditor.TryValidate(Value) or (Guard.Host = nil) then Exit;
    Value := Trim(Value);
    if not IsEnabled or FEditor.ReadOnly or (Value = '') or
      not AcceptToken(Value) or TModernChipStrings(FItems).IsFull then Exit;
    FItems.BeginUpdate;
    try
      Result := AddChip(Value);
      if Result then FEditor.Text := '';
    finally
      if Guard.Host <> nil then FItems.EndUpdate;
    end;
  finally
    Guard.Free;
  end;
end;

procedure TModernChipsEdit.EditorKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Assigned(OnKeyDown) then
    OnKeyDown(Self, Key, Shift);
  if Shift <> [] then
    Exit;
  case Key of
    VK_LEFT:
      if (FEditor.SelStart = 0) and (FEditor.SelLength = 0) and (FChips.Count > 0) and
        Chips[FChips.Count - 1].CanFocus then
      begin
        Key := 0;
        Chips[FChips.Count - 1].SetFocus;
      end;
    VK_RETURN:
      if Text <> '' then
      begin
        Key := 0;
        CommitText;
      end;
    VK_BACK:
      if not FEditor.ReadOnly and (Text = '') and (Items.Count > 0) then
      begin
        Key := 0;
        DeleteChip(Items.Count - 1);
      end;
  end;
end;

procedure TModernChipsEdit.EditorUTF8KeyPress(Sender: TObject; var UTF8Key: TUTF8Char);
begin
  ChildUTF8KeyPress(Sender, UTF8Key);
  if UTF8Key = Delimiter then
  begin
    UTF8Key := '';
    CommitText;
  end;
end;

initialization
  RegisterClasses([TModernChip, TModernChipsEdit, TModernChipsPanel]);

end.
