unit ModernEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Controls, Graphics, ExtCtrls, StdCtrls, LCLType,
  LCLIntf, LMessages, LazUTF8, Clipbrd, Menus, Character, ModernEditUnicode,
  ModernThemeManager, ImgList, ModernLabel, DB, ModernFieldBinding;

type
  TModernEditLabelPosition = (lpAbove, lpBelow, lpLeft, lpRight);

  TModernEditValidateEvent = procedure(Sender: TObject; var AValue: string; var Accept: Boolean;
    var ErrorMessage: string) of object;

  TModernEditPadding = class(TPersistent)
  private
    FLeft, FTop, FRight, FBottom: Integer;
    FOnChange: TNotifyEvent;
    procedure SetSide(Index: Integer; AValue: Integer);
  public
    constructor Create(AOnChange: TNotifyEvent; AHorizontal: Integer = 6; AVertical: Integer = 4);
    procedure Assign(Source: TPersistent); override;
  published
    property Left: Integer index 0 read FLeft write SetSide default 6;
    property Top: Integer index 1 read FTop write SetSide default 4;
    property Right: Integer index 2 read FRight write SetSide default 6;
    property Bottom: Integer index 3 read FBottom write SetSide default 4;
  end;

  TModernEditStateAppearance = class(TPersistent)
  private
    FColor, FBorderColor: TColor;
    FFont: TFont;
    FParentFont: Boolean;
    FOnChange: TNotifyEvent;
    procedure SetColor(Index: Integer; AValue: TColor);
    procedure SetFont(AValue: TFont);
    procedure SetParentFont(AValue: Boolean);
    procedure FontChanged(Sender: TObject);
    function StoreFont: Boolean;
  public
    constructor Create(AOnChange: TNotifyEvent);
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
  published
    property Color: TColor index 0 read FColor write SetColor default clDefault;
    property BorderColor: TColor index 1 read FBorderColor write SetColor default clDefault;
    property ParentFont: Boolean read FParentFont write SetParentFont default True;
    property Font: TFont read FFont write SetFont stored StoreFont;
  end;

  TModernEditAppearance = class(TPersistent)
  private
    FHover, FReadOnly, FDisabled: TModernEditStateAppearance;
    procedure SetState(Index: Integer; AValue: TModernEditStateAppearance);
  public
    constructor Create(AOnChange: TNotifyEvent);
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
  published
    property Hover: TModernEditStateAppearance index 0 read FHover write SetState;
    property ReadOnly: TModernEditStateAppearance index 1 read FReadOnly write SetState;
    property Disabled: TModernEditStateAppearance index 2 read FDisabled write SetState;
  end;

  { Experimental, fully painted single-line editor. Selection offsets count
    UTF-8 code points; user navigation respects extended grapheme boundaries.
    No IME/preedit or complex text layout backend yet. }
  TModernEdit = class(TCustomControl, IFPObserver)
  private
  type
    TEditState = record
      Value, CaseSource: string;
      Anchor, Caret: Integer;
      Modified: Boolean;
    end;
    TEditHistory = array of TEditState;
  private
    FThemeManager: TModernThemeManager;
    FUseLocalThemeTextColor: Boolean;
    FUseLocalThemeBackgroundColor: Boolean;
    FValue, FCaseSource: string;
    FDisplayText: string;
    FDisplayLength: Integer;
    FDisplayCacheValid: Boolean;
    FPrefixWidths: array of Integer;
    FAppearance: TModernEditAppearance;
    FHover: Boolean;
    FDefaultContextMenu: Boolean;
    FInNotification: Boolean;
    FEditMenu: TPopupMenu;
    FImages: TCustomImageList;
    FImageChangeLink: TChangeLink;
    FReadAutoSizeDefault: Boolean;
    FImageIndex: TImageIndex;
    FGlyph: Graphics.TBitmap;
    FTextHint: TTranslateString;
    FTextHintColor: TColor;
    FPrefixCaption, FSuffixCaption: TTranslateString;
    FCaptionFont: TFont;
    FCaptionFontCustom: Boolean;
    FRoundedCorners: Boolean;
    FAnchor, FCaret, FScrollX: Integer;
    FDataBinding: TModernFieldBinding;
    FBoundFocus: Boolean;
    FReadOnly, FModified, FHideSelection, FAutoSelect: Boolean;
    FDragging, FCaretVisible, FAutoSelectClick: Boolean;
    FDragX, FMouseDownX: Integer;
    FMaxLength, FUpdateCount: Integer;
    FPreferredSizeDirty: Boolean;
    FPendingHighSurrogate: Word;
    FIMEComposing: Boolean;
    FIMEKeys: set of VK_RETURN..VK_ESCAPE;
    {$IF defined(MSWINDOWS) and defined(LCLWin32)}
    FNativeInputWindow: PtrUInt;
{$ENDIF}
    FAlignment: TAlignment;
    FCharCase: TEditCharCase;
    FPasswordChar: Char;
    FEchoMode: TEchoMode;
    FNumbersOnly: Boolean;
    FImageWidth: Integer;
    FDirectTextInputBlocked: Boolean;
    FEditLabel, FMessageLabel: TModernLabel;
    FLabelPosition, FMessagePosition: TModernEditLabelPosition;
    FLabelSpacing, FMessageSpacing: Integer;
    FShowLabel, FShowMessageLabel, FUpdatingLabels: Boolean;
    FLayout: TTextLayout;
    FPadding: TModernEditPadding;
    FBorder: TPen;
    FFocusColor, FSelectionColor, FSelectionTextColor: TColor;
    FInactiveSelectionColor: TColor;
    FBlink, FDragTimer: TTimer;
    FCaretBlinkInterval, FCaretWidth: Integer;
    FUseSystemCaretBlink: Boolean;
    FCaretColor: TColor;
    FUndo, FRedo: TEditHistory;
    FTypingGroup: Boolean;
    FTypingTick: QWord;
    FTypingCaret: Integer;
    FOnChange: TNotifyEvent;
    FOnValidate: TModernEditValidateEvent;
    FInvalid, FValidating: Boolean;
    FValidationMessage: string;
    FInvalidColor: TColor;
    FValueRevision: QWord;
    FGraphemeRevision: QWord;
    FGraphemes: TModernGraphemeBoundaries;
    function EchoChar: Char;
    function CanModifyText: Boolean;
    procedure SetUseLocalThemeBackgroundColor(AValue: Boolean);
    procedure SetEchoMode(AValue: TEchoMode);
    procedure SetLabelPosition(Index: Integer; AValue: TModernEditLabelPosition);
    procedure SetLabelSpacing(Index: Integer; AValue: Integer);
    procedure SetShowLabel(Index: Integer; AValue: Boolean);
    procedure LabelResized(Sender: TObject);
    procedure LayoutLabels(var R: TRect; ApplyBounds: Boolean);
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure FPOObservedChanged(ASender: TObject; Operation: TFPObservedOperation; Data: Pointer);
    procedure EnsureGraphemes;
    function GraphemePosition(APosition: Integer; ARoundUp: Boolean): Integer;
    function StepGrapheme(APosition, ADirection: Integer): Integer;
    procedure ExpandUserSelection(ADeleting: Boolean);
    procedure SetAppearance(AValue: TModernEditAppearance);
    procedure PrepareEditMenu(Sender: TObject);
    procedure EditMenuClick(Sender: TObject);
    procedure CMWantSpecialKey(var Message: TCMWantSpecialKey); message CM_WANTSPECIALKEY;
    procedure WMChar(var Message: TLMChar); message LM_CHAR;
    procedure UnhookNativeInput;
    procedure InvalidateDisplayCache;
    function DisplayTextWidth: Integer;
    procedure Blink(Sender: TObject);
    procedure ResetCaret;
    procedure SetCaretBlinkInterval(AValue: Integer);
    procedure SetUseSystemCaretBlink(AValue: Boolean);
    procedure SetCaretWidth(AValue: Integer);
    function GetEditAccessibleValue: TCaption;
    procedure CMEnabledChanged(var Message: TLMessage); message CM_ENABLEDCHANGED;
    procedure DragScroll(Sender: TObject);
    procedure SetPadding(AValue: TModernEditPadding);
    procedure SetBorder(AValue: TPen);
    procedure SetLayout(AValue: TTextLayout);
    procedure SetAlignment(AValue: TAlignment);
    procedure SetHideSelection(AValue: Boolean);
    procedure SetColorOption(Index: Integer; AValue: TColor);
    procedure SetMaxLength(AValue: Integer);
    procedure SetCharCase(AValue: TEditCharCase);
    procedure SetPasswordChar(AValue: Char);

    function CaseSourcePosition(APosition: Integer; RoundUp: Boolean): Integer;
    procedure SetImageIndex(AValue: TImageIndex);
    procedure SetGlyph(AValue: Graphics.TBitmap);
    function LeadingImageBounds(const Area: TRect): TRect;
    procedure SetTextHint(const AValue: TTranslateString);
    procedure SetTextHintColor(AValue: TColor);
    procedure SetPrefixCaption(const AValue: TTranslateString);
    procedure SetSuffixCaption(const AValue: TTranslateString);
    procedure SetCaptionFont(AValue: TFont);
    procedure CaptionFontChanged(Sender: TObject);
    function StoreCaptionFont: Boolean;
    procedure SyncCaptionFont;
    function CaptionTextWidth(const ACaption: string): Integer;
    function CaptionTextHeight: Integer;
    function PrefixCaptionWidth: Integer;
    function SuffixCaptionWidth: Integer;
    procedure PaintAffixCaptions;
    procedure SetRoundedCorners(AValue: Boolean);
    function GetSelStart: Integer;
    function GetSelLength: Integer;
    function GetSelText: string;
    procedure SetSelStart(AValue: Integer);
    procedure SetSelLength(AValue: Integer);
    procedure SetSelText(const AValue: string);
    function GetCanUndo: Boolean;
    function GetCanRedo: Boolean;
    function Snapshot: TEditState;
    procedure Restore(const AState: TEditState);
    procedure PushHistory(var AHistory: TEditHistory);
    procedure MoveCaret(APosition: Integer; AExtend: Boolean);
    procedure ReplaceSelection(const AValue: string; GroupTyping: Boolean = False);
    procedure TextOrigin(out X, Y: Integer);
    procedure DisplayTextOrigin(const AText: string; AScrollX: Integer; out X, Y: Integer);
    function PositionAt(X: Integer): Integer;
    function WordPosition(APosition, ADirection: Integer): Integer;
    procedure EnsureCaretVisible;
    procedure BoundDataChange(Sender: TObject);
    procedure BoundUpdateData(Sender: TObject);
    procedure CMGetDataLink(var Message: TLMessage); message CM_GETDATALINK;
    function GetBoundDataSource: TDataSource;
    function GetBoundDataField: string;
    procedure SetBoundDataSource(Value: TDataSource);
    procedure SetBoundDataField(const Value: string);
  protected
    procedure CreateDataBinding;
    procedure DestroyDataBinding;
    function GetBoundField: TField;
    function GetBoundReadOnly: Boolean;
    procedure SetBoundReadOnly(Value: Boolean);
    procedure UpdateBoundReadOnly;
    function BoundTextReadOnly: Boolean; virtual;
    function CanWriteBoundField: Boolean; virtual;
    procedure LoadBoundField; virtual;
    procedure StoreBoundField(AField: TField; const Value: string); virtual;
    procedure SetInteractiveText(const Value: string);
    property DataBinding: TModernFieldBinding read FDataBinding;
    property BoundFocus: Boolean read FBoundFocus;
    property DataSource: TDataSource read GetBoundDataSource write SetBoundDataSource;
    property DataField: string read GetBoundDataField write SetBoundDataField;
    procedure Changed; virtual;
    function BeginTextChange: Boolean; virtual;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
    procedure VisualChanged(Sender: TObject);
    procedure ThemeChanged; virtual;
    procedure UpdateEmbeddedLayout; virtual;
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    function FieldBounds: TRect;
    function ScaleFieldMetric(Value: Integer): Integer;
    procedure SetImageWidth(AValue: Integer); virtual;
    procedure SetDirectInput(AValue: Boolean);
    function GetDirectInput: Boolean;
    function FieldCornerRadius: Integer;
    function EmbeddedButtonInset: Integer;
    procedure SetReadOnly(AValue: Boolean); virtual;
    function UsesTextCaret: Boolean; virtual;
    function EmptyDisplayText: string; virtual;
    procedure ReadOnlyTyping(const Value: string); virtual;
    procedure CompleteTyping(var Source, Value: string; Caret: Integer); virtual;
    function CompletionSourcePrefix(const Source: string; Caret: Integer): string;
    function ApplyCharCase(const AValue: string): string; virtual;
    function DeleteTarget(Position, Target: Integer): Integer; virtual;
    function LimitReplacementLength: Boolean; virtual;
    function ReplacementMaxLength: Integer; virtual;
    procedure ValidationChanged;
    function PrepareReplacement(const Input: string; var Source, Value: string; var Caret: Integer): Boolean;
      virtual;
    function ValidateCandidate(const Value: string; var ErrorText: string): Boolean; virtual;
    function ContentArea: TRect; virtual;
    function TextArea: TRect; virtual;
    procedure PaintLeadingImage(const Bounds: TRect); virtual;
    function EffectiveLeadingImageIndex: TImageIndex; virtual;
    function LeadingImageResolution: TScaledImageListResolution;
    function LeadingImageSize: TSize; virtual;
    function DefaultLeadingImageSize: Integer; virtual;
    procedure PaintDefaultLeadingImage(const Bounds: TRect); virtual;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure MetricsChanged(Sender: TObject); virtual;
    procedure SetImages(AValue: TCustomImageList); virtual;
    procedure LeadingImageChanged(Sender: TObject); virtual;
    procedure PaintFieldFrame; virtual;
    function FieldHovered: Boolean; virtual;
    function ThemeFieldBackground(Theme: TModernTheme): TColor; virtual;
    procedure DrawFieldFrame(ACanvas: TCanvas; const Bounds: TRect; Backdrop: TColor;
      FocusedField: Boolean; CanvasScale: Double);
    function TextPositionAt(ATextX: Integer): Integer;
    function MeasureTextPrefix(const AText: string; ACount: Integer): Integer; virtual;
    function MeasureTextHeight: Integer; virtual;
    procedure CreateWnd; override;
    procedure EraseBackground(DC: HDC); override;
    procedure SetColor(Value: TColor); override;
    procedure DestroyWnd; override;
    function PrefixWidth(ACount: Integer): Integer;
    function StateAppearance: TModernEditStateAppearance;
    function EffectiveFont: TFont;
    function EffectiveTextColor: TColor;
    function WordClass(APosition: Integer): Integer; virtual;
    function EditTick: QWord; virtual;
    function GetPopupMenu: TPopupMenu; override;
    function GetEffectiveCaretColor: TColor;
    function GetDisplayText: string;
    function RealGetText: TCaption; override;
    procedure ReadState(Reader: TReader); override;
    procedure RealSetText(const AValue: TCaption); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure Paint; override;
    procedure Resize; override;
    procedure FontChanged(Sender: TObject); override;
    procedure ShouldAutoAdjust(var AWidth, AHeight: Boolean); override;
    procedure ChangeScale(Multiplier, Divider: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
    procedure KeyUpAfterInterface(var Key: Word; Shift: TShiftState); override;
    function CanFinishEditing: Boolean; virtual;
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure CaptureChanged; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure DblClick; override;
    procedure DoEnter; override;
    procedure DoExit; override;
  public
    function CreateAccessibleObject: TLazAccessibleObject; override;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure EditingDone; override;
    function ExecuteAction(AAction: TBasicAction): Boolean; override;
    function UpdateAction(AAction: TBasicAction): Boolean; override;
    function CurrentTheme: TModernTheme;
    function EffectiveBackgroundColor: TColor;
    property UseLocalThemeBackgroundColor: Boolean read FUseLocalThemeBackgroundColor
      write SetUseLocalThemeBackgroundColor;
    property UseLocalThemeTextColor: Boolean read FUseLocalThemeTextColor write FUseLocalThemeTextColor;
    procedure BeginUpdate;
    procedure EndUpdate;
    procedure SelectAll;
    procedure Clear;
    procedure CopyToClipboard;
    procedure CutToClipboard;
    procedure PasteFromClipboard;
    procedure Undo;
    procedure Redo;
    procedure ClearUndo;
    function TryValidate(out AValue: string): Boolean;
    procedure ClearValidation;
    property AccessibleValue: TCaption read GetEditAccessibleValue;
    property Invalid: Boolean read FInvalid;
    property ValidationMessage: string read FValidationMessage;
    property SelStart: Integer read GetSelStart write SetSelStart;
    property SelLength: Integer read GetSelLength write SetSelLength;
    property SelText: string read GetSelText write SetSelText;
    property Modified: Boolean read FModified write FModified;
    property CanUndo: Boolean read GetCanUndo;
    property CanRedo: Boolean read GetCanRedo;
  published
    property Text;
    property ThemeManager: TModernThemeManager read FThemeManager write SetThemeManager;
    property Appearance: TModernEditAppearance read FAppearance write SetAppearance;
    property AccessibleName;
    property AccessibleDescription;
    property AccessibleRole default larTextEditorSingleline;
    property UseSystemCaretBlink: Boolean read FUseSystemCaretBlink write SetUseSystemCaretBlink default False;
    property CaretBlinkInterval: Integer read FCaretBlinkInterval write SetCaretBlinkInterval default 500;
    property CaretWidth: Integer read FCaretWidth write SetCaretWidth default 1;
    property CaretColor: TColor index 5 read FCaretColor write SetColorOption default clDefault;
    property DefaultContextMenu: Boolean read FDefaultContextMenu write FDefaultContextMenu default True;
    property OnValidate: TModernEditValidateEvent read FOnValidate write FOnValidate;
    property InvalidColor: TColor index 4 read FInvalidColor write SetColorOption default clRed;
    property EchoMode: TEchoMode read FEchoMode write SetEchoMode default emNormal;
    property NumbersOnly: Boolean read FNumbersOnly write FNumbersOnly default False;
    property ImageWidth: Integer read FImageWidth write SetImageWidth default 0;
    property EditLabel: TModernLabel read FEditLabel;
    property LabelPosition: TModernEditLabelPosition index 0 read FLabelPosition write SetLabelPosition default lpAbove;
    property LabelSpacing: Integer index 0 read FLabelSpacing write SetLabelSpacing default 4;
    property ShowLabel: Boolean index 0 read FShowLabel write SetShowLabel default False;
    property MessageLabel: TModernLabel read FMessageLabel;
    property MessagePosition: TModernEditLabelPosition index 1 read FMessagePosition write SetLabelPosition default lpBelow;
    property MessageSpacing: Integer index 1 read FMessageSpacing write SetLabelSpacing default 4;
    property ShowMessageLabel: Boolean index 1 read FShowMessageLabel write SetShowLabel default False;
    property PasswordChar: Char read FPasswordChar write SetPasswordChar default #0;
    property CharCase: TEditCharCase read FCharCase write SetCharCase default ecNormal;
    property Images: TCustomImageList read FImages write SetImages;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property Glyph: Graphics.TBitmap read FGlyph write SetGlyph;
    property TextHint: TTranslateString read FTextHint write SetTextHint;
    property TextHintColor: TColor read FTextHintColor write SetTextHintColor default clGrayText;
    property PrefixCaption: TTranslateString read FPrefixCaption write SetPrefixCaption;
    property SuffixCaption: TTranslateString read FSuffixCaption write SetSuffixCaption;
    property CaptionFont: TFont read FCaptionFont write SetCaptionFont stored StoreCaptionFont;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property Align;
    property Anchors;
    property BorderSpacing;
    property AutoSize nodefault;
    property Alignment: TAlignment read FAlignment write SetAlignment default taLeftJustify;
    property Layout: TTextLayout read FLayout write SetLayout default tlCenter;
    property Padding: TModernEditPadding read FPadding write SetPadding;
    property Border: TPen read FBorder write SetBorder;
    property FocusColor: TColor index 0 read FFocusColor write SetColorOption default clHighlight;
    property SelectionColor: TColor index 1 read FSelectionColor write SetColorOption default clHighlight;
    property SelectionTextColor: TColor index 2 read FSelectionTextColor write SetColorOption default clHighlightText;
    property InactiveSelectionColor: TColor index 3 read FInactiveSelectionColor
      write SetColorOption default clBtnFace;
    property ReadOnly: Boolean read FReadOnly write SetReadOnly default False;
    property MaxLength: Integer read FMaxLength write SetMaxLength default 0;
    property HideSelection: Boolean read FHideSelection write SetHideSelection default True;
    property AutoSelect: Boolean read FAutoSelect write FAutoSelect default False;
    property Color default clWindow;
    property Font;
    property ParentColor default False;
    property ParentFont;
    property Enabled;
    property Visible;
    property Constraints;
    property Cursor default crIBeam;
    property Hint;
    property ShowHint;
    property ParentShowHint;
    property PopupMenu;
    property OnContextPopup;
    property TabOrder;
    property TabStop default True;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyUp;
    property OnKeyPress;
    property OnUTF8KeyPress;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnClick;
    property OnDblClick;
    property OnResize;
    property OnChangeBounds;
    property OnEditingDone;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
  end;

implementation

uses ModernButton, Forms, ModernComponentGuard
  {$IF defined(MSWINDOWS) and defined(LCLWin32)}
  , Windows, CommCtrl
{$ENDIF}
  ;

resourcestring
  rsModernEditUndo   = 'Undo';
  rsModernEditRedo   = 'Redo';
  rsModernEditCut    = 'Cut';
  rsModernEditCopy   = 'Copy';
  rsModernEditPaste  = 'Paste';
  rsModernEditDelete = 'Delete selection';
  rsModernEditSelectAll = 'Select all';
  rsModernEditInvalidValue = 'Invalid value';

  {$IF defined(MSWINDOWS) and defined(LCLWin32)}

const
  IMECompositionPoint = $0002; { CFS_POINT }
  IMECandidatePosition = $0040; { CFS_CANDIDATEPOS }
  IMEOpenCandidate = $0005; { IMN_OPENCANDIDATE }

{ The FPC Imm unit declares HIMC as DWORD. The native handle is pointer-sized. }
function GetIMEContext(Window: Windows.HWND): Windows.HANDLE; stdcall;
  external 'imm32.dll' name 'ImmGetContext';
function ReleaseIMEContext(Window: Windows.HWND; Context: Windows.HANDLE): Windows.BOOL; stdcall;
  external 'imm32.dll' name 'ImmReleaseContext';
function SetIMECompositionWindow(Context: Windows.HANDLE; Form: Windows.LPCOMPOSITIONFORM): Windows.BOOL; stdcall;
  external 'imm32.dll' name 'ImmSetCompositionWindow';
function SetIMECandidateWindow(Context: Windows.HANDLE; Form: Windows.LPCANDIDATEFORM): Windows.BOOL; stdcall;
  external 'imm32.dll' name 'ImmSetCandidateWindow';

function ModernEditInputCallback: CommCtrl.SUBCLASSPROC; forward;

procedure PositionModernEditIME(E: TModernEdit; Window: Windows.HWND;
  CandidateMask: Windows.DWORD);
var
  Context: Windows.HANDLE;
  Composition: Windows.COMPOSITIONFORM;
  Candidate: Windows.CANDIDATEFORM;
  Area: Types.TRect;
  X, Y, Index: Integer;
begin
  if not E.CanModifyText or (E.EchoChar <> #0) then Exit;
  Area := E.TextArea;
  if (Area.Right <= Area.Left) or (Area.Bottom <= Area.Top) then Exit;
  Context := GetIMEContext(Window);
  if Context = 0 then Exit;
  try
    E.TextOrigin(X, Y);
    X := EnsureRange(X + E.PrefixWidth(E.SelStart), Area.Left, Area.Right - 1);
    Y := EnsureRange(Y, Area.Top, Area.Bottom - 1);
    if CandidateMask = 0 then
    begin
      Composition := Default(Windows.COMPOSITIONFORM);
      Composition.dwStyle := IMECompositionPoint;
      Composition.ptCurrentPos.X := X;
      Composition.ptCurrentPos.Y := Y;
      SetIMECompositionWindow(Context, @Composition);
    end
    else
    begin
      Candidate := Default(Windows.CANDIDATEFORM);
      Candidate.dwStyle := IMECandidatePosition;
      Candidate.ptCurrentPos.X := X;
      Candidate.ptCurrentPos.Y := Min(Area.Bottom, Y + E.MeasureTextHeight);
      for Index := 0 to 31 do
        if (CandidateMask and (Windows.DWORD(1) shl Index)) <> 0 then
        begin
          Candidate.dwIndex := Index;
          SetIMECandidateWindow(Context, @Candidate);
        end;
    end;
  finally
    ReleaseIMEContext(Window, Context);
  end;
end;

function ModernEditInputSubclass(Window: Windows.HWND; Msg: Windows.UINT;
  WParam: Windows.WPARAM; LParam: Windows.LPARAM;
  SubclassID: Windows.UINT_PTR; RefData: Windows.DWORD_PTR): Windows.LRESULT; stdcall;
var E: TModernEdit; S: TUTF8Char;
begin
  E := TModernEdit(Pointer(RefData));
  try
    if (Msg = Windows.WM_CHAR) and (WParam >= $D800) and (WParam <= $DFFF) then
    begin
      { Consume before the Win32 widgetset can suppress LM_CHAR. Other WM_CHAR
        input still takes the standard LCL route, so BMP is never inserted twice. }
      E.Perform(LM_CHAR, WParam, LParam);
      Exit(0); { callbacks may have destroyed E; do not access it again }
    end;
    if Msg = $0109 then { WM_UNICHAR, UTF-32; includes the support probe }
    begin
      if WParam = $FFFF then Exit(1); { UNICODE_NOCHAR }
      E.FPendingHighSurrogate := 0;
      if E.CanModifyText and (WParam <= $10FFFF) and
        not ((WParam >= $D800) and (WParam <= $DFFF)) then
      begin
        S := UnicodeToUTF8(WParam);
        E.IntfUTF8KeyPress(S, 1, False);
      end;
      Exit(0);
    end;
    if Msg = Windows.WM_IME_STARTCOMPOSITION then
    begin
      E.FIMEComposing := True;
      E.FTypingGroup := False;
      PositionModernEditIME(E, Window, 0);
    end
    else if Msg = Windows.WM_IME_ENDCOMPOSITION then
    begin
      E.FIMEComposing := False;
      E.FTypingGroup := False;
    end
    else if (Msg = Windows.WM_IME_NOTIFY) and
      (WParam = IMEOpenCandidate) and (LParam <> 0) then
      PositionModernEditIME(E, Window, Windows.DWORD(LParam));
    if Msg = Windows.WM_NCDESTROY then
    begin
      E.FIMEComposing := False;
      E.FIMEKeys := [];
      E.FNativeInputWindow := 0;
      E.FPendingHighSurrogate := 0;
      CommCtrl.RemoveWindowSubclass(Window, ModernEditInputCallback(), SubclassID);
    end;
    Result := CommCtrl.DefSubclassProc(Window, Msg, WParam, LParam);
  except
    Application.HandleException(nil);
    Result := 0;
  end;
end;

function ModernEditInputCallback: CommCtrl.SUBCLASSPROC;
begin
  { Resolve outside the callback body: inside it, FPC treats @FunctionName
    as the address of the function result rather than a procedural value. }
  Result := @ModernEditInputSubclass;
end;
{$ENDIF}

type
  TModernEditLabel = class(TModernLabel)
  protected
    function EffectiveTheme: TModernTheme; override;
  end;

  TModernEditMessageLabel = class(TModernEditLabel)
  protected
    function ThemeTextColor(APalette: TModernTheme): TColor; override;
  end;

  TModernEditAccessibleObject = class(TLazAccessibleObject)
  protected
    function GetAccessibleValue: TCaption; override;
  public
    constructor Create(AOwner: TControl); override;
    procedure InitializeHandle; override;
    procedure RefreshValue;
  end;

  TModernEditValidationGuard = class(TComponent)
  public
    Editor: TModernEdit;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  end;

constructor TModernEditAccessibleObject.Create(AOwner: TControl);
begin
  inherited Create(AOwner);
  FAccessibleRole := larTextEditorSingleline;
end;

function TModernEditLabel.EffectiveTheme: TModernTheme;
begin
  Result := inherited EffectiveTheme;
  if Result = nil then
    Result := TModernEdit(Owner).CurrentTheme;
end;

function TModernEditMessageLabel.ThemeTextColor(APalette: TModernTheme): TColor;
begin
  Result := TModernEdit(Owner).InvalidColor;
  if (APalette <> nil) and (Result = clRed) then
    Result := APalette.ErrorColor;
end;

function TModernEditAccessibleObject.GetAccessibleValue: TCaption;
begin
  Result := '';
  if (OwnerControl is TModernEdit) and (TModernEdit(OwnerControl).EchoChar = #0) then
    Result := TModernEdit(OwnerControl).Text;
end;

procedure TModernEditAccessibleObject.InitializeHandle;
begin
  FAccessibleValue := GetAccessibleValue;
  inherited InitializeHandle;
end;

procedure TModernEditAccessibleObject.RefreshValue;
begin
  SetAccessibleValue(GetAccessibleValue);
end;

function TModernEdit.CreateAccessibleObject: TLazAccessibleObject;
begin
  Result := TModernEditAccessibleObject.Create(Self);
end;

function TModernEdit.GetEditAccessibleValue: TCaption;
begin
  Result := GetAccessibleObject.AccessibleValue;
end;

procedure TModernEditValidationGuard.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent = Editor) then
    Editor := nil;
  inherited Notification(AComponent, Operation);
end;

constructor TModernEditStateAppearance.Create(AOnChange: TNotifyEvent);
begin
  inherited Create;
  FColor    := clDefault;
  FBorderColor := clDefault;
  FParentFont := True;
  FFont     := TFont.Create;
  FOnChange := AOnChange;
  FFont.OnChange := @FontChanged;
end;

destructor TModernEditStateAppearance.Destroy;
begin
  FFont.Free;
  inherited Destroy;
end;

function TModernEditStateAppearance.StoreFont: Boolean;
begin
  Result := not FParentFont;
end;

procedure TModernEditStateAppearance.FontChanged(Sender: TObject);
begin
  FParentFont := False;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernEditStateAppearance.SetFont(AValue: TFont);
begin
  if AValue <> nil then
    FFont.Assign(AValue);
end;

procedure TModernEditStateAppearance.SetParentFont(AValue: Boolean);
begin
  if FParentFont = AValue then
    Exit;
  FParentFont := AValue;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernEditStateAppearance.SetColor(Index: Integer; AValue: TColor);
begin
  if Index = 0 then
  begin
    if FColor = AValue then
      Exit;
    FColor := AValue;
  end
  else
  begin
    if FBorderColor = AValue then
      Exit;
    FBorderColor := AValue;
  end;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernEditStateAppearance.Assign(Source: TPersistent);
var
  S: TModernEditStateAppearance;
  Callback: TNotifyEvent;
begin
  if not (Source is TModernEditStateAppearance) then
  begin
    inherited Assign(Source);
    Exit;
  end;
  S := TModernEditStateAppearance(Source);
  Callback := FOnChange;
  FOnChange := nil;
  try
    FColor := S.Color;
    FBorderColor := S.BorderColor;
    FFont.Assign(S.Font);
    FParentFont := S.ParentFont;
  finally
    FOnChange := Callback;
  end;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

constructor TModernEditAppearance.Create(AOnChange: TNotifyEvent);
begin
  inherited Create;
  FHover    := TModernEditStateAppearance.Create(AOnChange);
  FReadOnly := TModernEditStateAppearance.Create(AOnChange);
  FDisabled := TModernEditStateAppearance.Create(AOnChange);
end;

destructor TModernEditAppearance.Destroy;
begin
  FHover.Free;
  FReadOnly.Free;
  FDisabled.Free;
  inherited Destroy;
end;

procedure TModernEditAppearance.SetState(Index: Integer; AValue: TModernEditStateAppearance);
begin
  if AValue = nil then
    Exit;
  case Index of
    0:
      FHover.Assign(AValue);
    1:
      FReadOnly.Assign(AValue);
    2:
      FDisabled.Assign(AValue);
  end;
end;

procedure TModernEditAppearance.Assign(Source: TPersistent);
var
  S: TModernEditAppearance;
begin
  if not (Source is TModernEditAppearance) then
  begin
    inherited Assign(Source);
    Exit;
  end;
  S := TModernEditAppearance(Source);
  FHover.Assign(S.Hover);
  FReadOnly.Assign(S.ReadOnly);
  FDisabled.Assign(S.Disabled);
end;

procedure TModernEdit.SetAppearance(AValue: TModernEditAppearance);
begin
  if AValue = nil then
    Exit;

  BeginUpdate;
  try
    FAppearance.Assign(AValue);
  finally
    EndUpdate;
  end;
end;

function TModernEdit.FieldHovered: Boolean;
begin
  Result := FHover;
end;

function TModernEdit.StateAppearance: TModernEditStateAppearance;
begin
  Result := nil;
  if FAppearance = nil then
    Exit;

  if not Enabled then
    Result := FAppearance.Disabled
  else
  if FReadOnly then
    Result := FAppearance.ReadOnly
  else
  if FieldHovered then
    Result := FAppearance.Hover;
end;

function TModernEdit.EffectiveFont: TFont;
var
  S: TModernEditStateAppearance;
begin
  Result := Font;
  S      := StateAppearance;
  if (S <> nil) and not S.ParentFont then
    Result := S.Font;
end;

function TModernEdit.EffectiveTextColor: TColor;
var
  S: TModernEditStateAppearance;
  Theme: TModernTheme;
begin
  Theme := CurrentTheme;
  if Theme <> nil then
  begin
    if not Enabled then
      Exit(ColorToRGB(Theme.MutedTextColor));
    if not FUseLocalThemeTextColor then
      Exit(ColorToRGB(Theme.TextColor));
  end;
  S      := StateAppearance;
  Result := EffectiveFont.Color;
  if not Enabled and ((S = nil) or S.ParentFont) then
    Result := clGrayText;
  if Result = clDefault then
    Result := GetDefaultColor(dctFont);
  Result   := ColorToRGB(Result);
end;

function TModernEdit.ThemeFieldBackground(Theme: TModernTheme): TColor;
begin
  Result := Theme.WindowColor;
end;

procedure TModernEdit.SetUseLocalThemeBackgroundColor(AValue: Boolean);
begin
  if FUseLocalThemeBackgroundColor = AValue then
    Exit;
  FUseLocalThemeBackgroundColor := AValue;
  Invalidate;
end;

function TModernEdit.EffectiveBackgroundColor: TColor;
var
  S: TModernEditStateAppearance;
  Theme: TModernTheme;
begin
  Theme := CurrentTheme;
  if Theme <> nil then
  begin
    if not Enabled then
      Exit(ColorToRGB(Theme.CanvasColor));
    if FUseLocalThemeBackgroundColor then
      Exit(GetRGBColorResolvingParent);
    Exit(ColorToRGB(ThemeFieldBackground(Theme)));
  end;
  Result := GetRGBColorResolvingParent;
  S      := StateAppearance;
  if (S <> nil) and (S.Color <> clDefault) then
    Result := ColorToRGB(S.Color);
end;

procedure TModernEdit.MouseEnter;
begin
  FHover := True;
  MetricsChanged(Self);
  inherited MouseEnter;
end;

procedure TModernEdit.MouseLeave;
begin
  FHover := False;
  MetricsChanged(Self);
  inherited MouseLeave;
end;

function TModernEdit.EditTick: QWord;
begin
  Result := GetTickCount64;
end;

function TModernEdit.GetPopupMenu: TPopupMenu;

  procedure AddItem(const ACaption: string; Command: Integer);
  var
    Item: TMenuItem;
  begin
    Item     := TMenuItem.Create(FEditMenu);
    Item.Caption := ACaption;
    Item.Tag := Command;
    if Command >= 0 then
      Item.OnClick := @EditMenuClick;
    FEditMenu.Items.Add(Item);
  end;

begin
  Result := inherited GetPopupMenu;
  { TControl.Notification queries this virtual getter while children are freed.
    Never create an owned popup from a component-removal/destruction callback. }
  if FInNotification or (csDestroying in ComponentState) or
    ((Owner <> nil) and (csDestroying in Owner.ComponentState)) then Exit;
  if (Result <> nil) or not FDefaultContextMenu or (csDesigning in ComponentState) then
    Exit;
  if FEditMenu = nil then
  begin
    FEditMenu := TPopupMenu.Create(Self);
    FEditMenu.OnPopup := @PrepareEditMenu;
    AddItem(rsModernEditUndo, 0);
    AddItem(rsModernEditRedo, 1);
    AddItem('-', -1);
    AddItem(rsModernEditCut, 2);
    AddItem(rsModernEditCopy, 3);
    AddItem(rsModernEditPaste, 4);
    AddItem(rsModernEditDelete, 5);
    AddItem('-', -1);
    AddItem(rsModernEditSelectAll, 6);
  end;
  Result := FEditMenu;
end;

procedure TModernEdit.PrepareEditMenu(Sender: TObject);
var
  I: Integer;
  Writable, Selected, CanCopy, CanPaste: Boolean;
begin
  FEditMenu.Items[0].Caption := rsModernEditUndo;
  FEditMenu.Items[1].Caption := rsModernEditRedo;
  FEditMenu.Items[3].Caption := rsModernEditCut;
  FEditMenu.Items[4].Caption := rsModernEditCopy;
  FEditMenu.Items[5].Caption := rsModernEditPaste;
  FEditMenu.Items[6].Caption := rsModernEditDelete;
  FEditMenu.Items[8].Caption := rsModernEditSelectAll;
  Writable := CanModifyText;
  Selected := SelLength > 0;
  CanCopy  := Enabled and Selected and (EchoChar = #0);
  CanPaste := False;
  if Writable then
    CanPaste := Clipboard.HasFormat(Clipbrd.CF_Text);
  for I := 0 to FEditMenu.Items.Count - 1 do
    case FEditMenu.Items[I].Tag of
      0:
        FEditMenu.Items[I].Enabled := Writable and CanUndo;
      1:
        FEditMenu.Items[I].Enabled := Writable and CanRedo;
      2:
        FEditMenu.Items[I].Enabled := Writable and CanCopy;
      3:
        FEditMenu.Items[I].Enabled := CanCopy;
      4:
        FEditMenu.Items[I].Enabled := CanPaste;
      5:
        FEditMenu.Items[I].Enabled := Writable and Selected;
      6:
        FEditMenu.Items[I].Enabled := Enabled and (FValue <> '') and (SelLength < UTF8Length(FValue));
    end;
end;

procedure TModernEdit.EditMenuClick(Sender: TObject);
begin
  if not Enabled then
    Exit;
  case TMenuItem(Sender).Tag of
    0:
      Undo;
    1:
      Redo;
    2:
      CutToClipboard;
    3:
      CopyToClipboard;
    4:
      PasteFromClipboard;
    5:
      if CanModifyText and (SelLength > 0) then
      begin
        ExpandUserSelection(False);
        ReplaceSelection('');
      end;
    6:
      SelectAll;
  end;
end;

function SingleLine(const S: string): string;
var
  I: Integer;
begin
  Result := S;
  for I := 1 to Length(Result) do
    if Result[I] in [#0..#31, #127] then
      Result[I] := ' ';
end;

constructor TModernEditPadding.Create(AOnChange: TNotifyEvent; AHorizontal, AVertical: Integer);
begin
  inherited Create;
  FLeft     := AHorizontal;
  FRight    := AHorizontal;
  FTop      := AVertical;
  FBottom   := AVertical;
  FOnChange := AOnChange;
end;

procedure TModernEditPadding.SetSide(Index: Integer; AValue: Integer);
var
  P: PInteger;
begin
  case Index of
    0:
      P := @FLeft;
    1:
      P := @FTop;
    2:
      P := @FRight;
    else
      P := @FBottom;
  end;
  AValue := Max(0, AValue);
  if P^ = AValue then
    Exit;
  P^ := AValue;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernEditPadding.Assign(Source: TPersistent);
var
  P: TModernEditPadding;
begin
  if Source is TModernEditPadding then
  begin
    P      := TModernEditPadding(Source);
    FLeft  := P.Left;
    FTop   := P.Top;
    FRight := P.Right;
    FBottom := P.Bottom;
    if Assigned(FOnChange) then
      FOnChange(Self);
  end
  else
    inherited Assign(Source);
end;

constructor TModernEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csCaptureMouse, csClickEvents, csDoubleClicks, csParentBackground] - [csSetCaption, csOpaque];
  FAppearance := TModernEditAppearance.Create(@MetricsChanged);
  FPadding := TModernEditPadding.Create(@MetricsChanged);
  FBorder := TPen.Create;
  FBorder.Color := clBtnShadow;
  FBorder.OnChange := @MetricsChanged;
  FImageIndex := -1;
  FImageChangeLink := TChangeLink.Create;
  FImageChangeLink.OnChange := @LeadingImageChanged;
  FGlyph := Graphics.TBitmap.Create;
  FGlyph.OnChange := @LeadingImageChanged;
  FTextHintColor := clGrayText;
  FCaptionFont := TFont.Create;
  FCaptionFont.OnChange := @CaptionFontChanged;
  SyncCaptionFont;
  FRoundedCorners := True;
  FLayout  := tlCenter;
  FHideSelection := True;
  FCaretBlinkInterval := 500;
  FCaretWidth := 1;
  FCaretColor := clDefault;
  FDefaultContextMenu := True;
  FInvalidColor := clRed;
  FFocusColor := clHighlight;
  FSelectionColor := clHighlight;
  FSelectionTextColor := clHighlightText;
  FInactiveSelectionColor := clBtnFace;
  ParentColor := False;
  Color    := clWindow;
  Cursor   := crIBeam;
  TabStop  := True;
  SetInitialBounds(0, 0, 160, 32);
  FBlink     := TTimer.Create(Self);
  FBlink.Enabled := False;
  FBlink.Interval := 500;
  FBlink.OnTimer := @Blink;
  FDragTimer := TTimer.Create(Self);
  FDragTimer.Enabled := False;
  FDragTimer.Interval := 50;
  FDragTimer.OnTimer := @DragScroll;
  ControlStyle := ControlStyle + [csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop];
  FLabelSpacing := 4;
  FMessageSpacing := 4;
  FMessagePosition := lpBelow;
  FEditLabel := TModernEditLabel.Create(Self);
  FMessageLabel := TModernEditMessageLabel.Create(Self);
  FEditLabel.SetSubComponent(True);
  FMessageLabel.SetSubComponent(True);
  FEditLabel.Transparent := True;
  FMessageLabel.Transparent := True;
  FEditLabel.Visible := False;
  FMessageLabel.Visible := False;
  FEditLabel.Caption := '';
  FMessageLabel.Caption := '';
  FMessageLabel.Font.Color := FInvalidColor;
  FEditLabel.Parent := Self;
  FMessageLabel.Parent := Self;
  FEditLabel.AddHandlerOnResize(@LabelResized);
  FMessageLabel.AddHandlerOnResize(@LabelResized);
  AutoSize := True;
end;

procedure TModernEdit.ReadState(Reader: TReader);
begin
  // Older forms omitted the previous default. New forms store either value.
  if not FReadAutoSizeDefault then
  begin
    FReadAutoSizeDefault := True;
    AutoSize := False;
  end;
  inherited ReadState(Reader);
end;

function TModernEdit.CurrentTheme: TModernTheme;
begin
  Result := nil;
  if FThemeManager <> nil then
    Result := FThemeManager.CurrentTheme;
end;

procedure TModernEdit.SetThemeManager(AValue: TModernThemeManager);
begin
  if FThemeManager = AValue then
    Exit;

  if FThemeManager <> nil then
    FThemeManager.FPODetachObserver(Self);
  FThemeManager := AValue;
  if FThemeManager <> nil then
    FThemeManager.FPOAttachObserver(Self);
  FPOObservedChanged(FThemeManager, ooChange, nil);
end;

procedure TModernEdit.FPOObservedChanged(ASender: TObject; Operation: TFPObservedOperation; Data: Pointer);
begin
  if ASender <> FThemeManager then
    Exit;

  if Operation = ooFree then
    FThemeManager := nil;
  if (Operation in [ooChange, ooFree]) and ([csLoading, csDestroying] * ComponentState = []) then
  begin
    ThemeChanged;
  end;
end;

procedure TModernEdit.ThemeChanged;
var
  I: Integer;
begin
  Invalidate;
  for I := 0 to ControlCount - 1 do
    if (Controls[I] is TModernButton) or (Controls[I] = FEditLabel) or
      (Controls[I] = FMessageLabel) then
      Controls[I].Invalidate;
end;

destructor TModernEdit.Destroy;
begin
  DestroyDataBinding;
  SetImages(nil);
  FreeAndNil(FImageChangeLink);
  FreeAndNil(FGlyph);
  FreeAndNil(FCaptionFont);
  if FThemeManager <> nil then
    FThemeManager.FPODetachObserver(Self);
  FThemeManager := nil;
  UnhookNativeInput;
  FBlink.Enabled     := False;
  FDragTimer.Enabled := False;
  FreeAndNil(FAppearance);
  FBorder.Free;
  FPadding.Free;
  inherited Destroy;
end;

procedure TModernEdit.BeginUpdate;
begin
  Inc(FUpdateCount);
end;

procedure TModernEdit.EndUpdate;
begin
  if FUpdateCount = 0 then
    raise EInvalidOperation.Create('TModernEdit.EndUpdate without BeginUpdate');
  Dec(FUpdateCount);
  if FUpdateCount = 0 then
  begin
    if FPreferredSizeDirty then
      MetricsChanged(Self)
    else
      VisualChanged(Self);
  end;
end;

procedure TModernEdit.VisualChanged(Sender: TObject);
var
  R: TRect;
begin
  if FUpdateCount > 0 then
    Exit;

  R := ClientRect;
  FUpdatingLabels := True;
  try
    LayoutLabels(R, True);
  finally
    FUpdatingLabels := False;
  end;
  UpdateEmbeddedLayout;
  if HandleAllocated then
    EnsureCaretVisible;
  Invalidate;
end;

function TModernEdit.ScaleFieldMetric(Value: Integer): Integer;
begin
  if GetParentDesignControl(Self) = nil then
    Exit(Value);

  Result := Scale96ToForm(Value);
end;

function TModernEdit.FieldCornerRadius: Integer;
var
  R: TRect;
begin
  R := FieldBounds;
  Result := 0;
  if RoundedCorners then
    Result := Min(Max(1, ScaleFieldMetric(4)), Min(R.Right - R.Left, R.Bottom - R.Top) div 2);
end;

function TModernEdit.EmbeddedButtonInset: Integer;
begin
  Result := Max(1, ScaleFieldMetric(1));
  if Border.Style <> psClear then
    Inc(Result, Max(1, Border.Width));
end;

procedure TModernEdit.UpdateEmbeddedLayout;
begin
end;

procedure TModernEdit.ReadOnlyTyping(const Value: string);
begin
end;

procedure TModernEdit.CompleteTyping(var Source, Value: string; Caret: Integer);
begin
end;

function TModernEdit.CompletionSourcePrefix(const Source: string; Caret: Integer): string;
var
  Boundary: Integer;
  Candidate: string;
begin
  if CharCase = ecNormal then Exit(UTF8Copy(Source, 1, Caret));
  Result := '';
  for Boundary in ModernGraphemeBoundaries(Source) do
  begin
    Candidate := UTF8Copy(Source, 1, Boundary);
    if UTF8Length(ApplyCharCase(Candidate)) > Caret then Exit;
    Result := Candidate;
  end;
end;

function TModernEdit.LimitReplacementLength: Boolean;
begin
  Result := True;
end;

function TModernEdit.DeleteTarget(Position, Target: Integer): Integer;
begin
  Result := Target;
end;

procedure TModernEdit.ValidationChanged;
begin
  Inc(FValueRevision);
  ClearValidation;
end;

function TModernEdit.PrepareReplacement(const Input: string; var Source, Value: string; var Caret: Integer): Boolean;
begin
  Result := True;
end;

function TModernEdit.ValidateCandidate(const Value: string; var ErrorText: string): Boolean;
begin
  Result := True;
end;

procedure TModernEdit.InvalidateDisplayCache;
begin
  FDisplayCacheValid := False;
  FDisplayText := '';
  SetLength(FPrefixWidths, 0);
end;

procedure TModernEdit.MetricsChanged(Sender: TObject);
begin
  InvalidateDisplayCache;
  FPreferredSizeDirty := True;
  if FUpdateCount > 0 then
    Exit;
  FPreferredSizeDirty := False;
  { Only content/font/padding/border changes invalidate preferred size.
    Resize, caret and selection repaint without restarting the layout pass. }
  InvalidatePreferredSize;
  if AutoSize then
    AdjustSize;
  VisualChanged(Sender);
end;

function TModernEdit.EmptyDisplayText: string;
begin
  Result := FTextHint;
end;

function TModernEdit.UsesTextCaret: Boolean;
begin
  Result := True;
end;

procedure TModernEdit.ResetCaret;
var
  Interval: Integer;
  {$IF defined(MSWINDOWS) and defined(LCLWin32)}
  SystemInterval: Windows.UINT;
{$ENDIF}
begin
  Interval      := FCaretBlinkInterval;
  {$IF defined(MSWINDOWS) and defined(LCLWin32)}
  if FUseSystemCaretBlink and (Interval > 0) and Focused and Enabled then
  begin
    SystemInterval := Windows.GetCaretBlinkTime;
    if SystemInterval = High(Windows.UINT) then
      Interval := 0
    else
    if (SystemInterval > 0) and (SystemInterval <= High(Integer)) then
      Interval := Integer(SystemInterval);
  end;
{$ENDIF}
  FCaretVisible := True;
  if FBlink <> nil then
  begin
    FBlink.Enabled  := False;
    FBlink.Interval := Max(1, Interval);
    FBlink.Enabled  := UsesTextCaret and Focused and Enabled and (Interval > 0) and (SelLength = 0);
  end;
end;

procedure TModernEdit.SetUseSystemCaretBlink(AValue: Boolean);
begin
  if FUseSystemCaretBlink = AValue then
    Exit;

  FUseSystemCaretBlink := AValue;
  ResetCaret;
  Invalidate;
end;

procedure TModernEdit.SetCaretBlinkInterval(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FCaretBlinkInterval = AValue then
    Exit;
  FCaretBlinkInterval := AValue;
  ResetCaret;
  Invalidate;
end;

procedure TModernEdit.SetCaretWidth(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 1, 16);
  if FCaretWidth = AValue then
    Exit;
  FCaretWidth := AValue;
  Invalidate;
end;

procedure TModernEdit.CMEnabledChanged(var Message: TLMessage);
begin
  FPendingHighSurrogate := 0;
  inherited;
  ResetCaret;
  MetricsChanged(Self);
  if not Enabled and (FDragTimer <> nil) then
  begin
    FDragTimer.Enabled := False;
    FDragging    := False;
    FAutoSelectClick := False;
    MouseCapture := False;
  end;
end;

procedure TModernEdit.Blink(Sender: TObject);
begin
  FCaretVisible := not FCaretVisible;
  Invalidate;
end;

procedure TModernEdit.SetPadding(AValue: TModernEditPadding);
begin
  if AValue <> nil then
    FPadding.Assign(AValue);
end;

procedure TModernEdit.SetBorder(AValue: TPen);
begin
  if AValue <> nil then
    FBorder.Assign(AValue);
end;

procedure TModernEdit.SetLayout(AValue: TTextLayout);
begin
  if FLayout = AValue then
    Exit;

  FLayout := AValue;
  VisualChanged(Self);
end;

procedure TModernEdit.SetAlignment(AValue: TAlignment);
begin
  if FAlignment = AValue then
    Exit;

  FAlignment := AValue;
  VisualChanged(Self);
end;

procedure TModernEdit.SetReadOnly(AValue: Boolean);
begin
  FTypingGroup := False;
  if FReadOnly = AValue then
    Exit;
  FPendingHighSurrogate := 0;
  FReadOnly := AValue;
  ResetCaret;
  MetricsChanged(Self);
end;

procedure TModernEdit.SetHideSelection(AValue: Boolean);
begin
  FHideSelection := AValue;
  Invalidate;
end;

procedure TModernEdit.SetColorOption(Index: Integer; AValue: TColor);
begin
  case Index of
    0:
      FFocusColor     := AValue;
    1:
      FSelectionColor := AValue;
    2:
      FSelectionTextColor := AValue;
    3:
      FInactiveSelectionColor := AValue;
    4:
    begin
      FInvalidColor := AValue;
      if FMessageLabel <> nil then
        FMessageLabel.Font.Color := AValue;
    end;
    5:
      FCaretColor     := AValue;
  end;
  Invalidate;
end;

procedure TModernEdit.SetMaxLength(AValue: Integer);
begin
  { Limit future insertions only; changing a constraint never erases existing text. }
  FMaxLength := Max(0, AValue);
end;

procedure TModernEdit.SetImages(AValue: TCustomImageList);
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
  LeadingImageChanged(Self);
end;

procedure TModernEdit.SetImageIndex(AValue: TImageIndex);
begin
  if FImageIndex = AValue then
    Exit;
  FImageIndex := AValue;
  LeadingImageChanged(Self);
end;

procedure TModernEdit.SetGlyph(AValue: Graphics.TBitmap);
begin
  FGlyph.Assign(AValue);
end;

procedure TModernEdit.LeadingImageChanged(Sender: TObject);
begin
  if not (csDestroying in ComponentState) then
    MetricsChanged(Sender);
end;

procedure TModernEdit.Notification(AComponent: TComponent; Operation: TOperation);
var WasNotifying: Boolean;
begin
  WasNotifying := FInNotification;
  FInNotification := True;
  try
    if Operation = opRemove then
    begin
      if (FDataBinding <> nil) and (AComponent = FDataBinding.DataSource) then
        FDataBinding.BindSource(nil);
      if AComponent = FEditLabel then
      begin
        FEditLabel := nil;
        FShowLabel := False;
      end;
      if AComponent = FMessageLabel then
      begin
        FMessageLabel := nil;
        FShowMessageLabel := False;
      end;
    end;
    inherited Notification(AComponent, Operation);
    if (Operation = opRemove) and (AComponent = FImages) then SetImages(nil);
  finally
    FInNotification := WasNotifying;
  end;
end;

procedure TModernEdit.SetTextHint(const AValue: TTranslateString);
begin
  if FTextHint = AValue then
    Exit;

  FTextHint := AValue;
  if FUpdateCount = 0 then
    Invalidate;
end;

procedure TModernEdit.SetTextHintColor(AValue: TColor);
begin
  if FTextHintColor = AValue then
    Exit;

  FTextHintColor := AValue;
  if FUpdateCount = 0 then
    Invalidate;
end;

procedure TModernEdit.SetPrefixCaption(const AValue: TTranslateString);
begin
  if FPrefixCaption = AValue then
    Exit;
  FPrefixCaption := AValue;
  MetricsChanged(Self);
end;

procedure TModernEdit.SetSuffixCaption(const AValue: TTranslateString);
begin
  if FSuffixCaption = AValue then
    Exit;
  FSuffixCaption := AValue;
  MetricsChanged(Self);
end;

procedure TModernEdit.SetCaptionFont(AValue: TFont);
begin
  if AValue <> nil then
    FCaptionFont.Assign(AValue);
end;

procedure TModernEdit.CaptionFontChanged(Sender: TObject);
begin
  FCaptionFontCustom := True;
  MetricsChanged(Self);
end;

function TModernEdit.StoreCaptionFont: Boolean;
begin
  Result := FCaptionFontCustom;
end;

procedure TModernEdit.SyncCaptionFont;
begin
  FCaptionFont.OnChange := nil;
  try
    FCaptionFont.Assign(Font);
    FCaptionFont.Color := clGrayText;
  finally
    FCaptionFont.OnChange := @CaptionFontChanged;
  end;
end;

function TModernEdit.CaptionTextWidth(const ACaption: string): Integer;
var
  Bitmap: Graphics.TBitmap;
begin
  if ACaption = '' then
    Exit(0);
  Bitmap := Graphics.TBitmap.Create;
  try
    Bitmap.Canvas.Font.Assign(FCaptionFont);
    Result := Bitmap.Canvas.TextWidth(SingleLine(ACaption));
  finally
    Bitmap.Free;
  end;
end;

function TModernEdit.CaptionTextHeight: Integer;
var
  Bitmap: Graphics.TBitmap;
begin
  Bitmap := Graphics.TBitmap.Create;
  try
    Bitmap.Canvas.Font.Assign(FCaptionFont);
    Result := Bitmap.Canvas.TextHeight('Mg');
  finally
    Bitmap.Free;
  end;
end;

function TModernEdit.PrefixCaptionWidth: Integer;
begin
  Result := CaptionTextWidth(FPrefixCaption);
  if Result > 0 then
    Inc(Result, ScaleFieldMetric(4));
end;

function TModernEdit.SuffixCaptionWidth: Integer;
begin
  Result := CaptionTextWidth(FSuffixCaption);
  if Result > 0 then
    Inc(Result, ScaleFieldMetric(4));
end;

procedure TModernEdit.PaintAffixCaptions;
var
  Area, Bounds: TRect;
  Icon: TRect;
  X, Y, W, H, CaptionLeft, CaptionRight: Integer;
  PrefixText, SuffixText: string;
  Theme: TModernTheme;
begin
  Area := ContentArea;
  Icon := LeadingImageBounds(Area);
  CaptionLeft := Area.Left;
  CaptionRight := Area.Right;
  if Icon.Right > Icon.Left then
    CaptionLeft := Icon.Right + ScaleFieldMetric(4);
  PrefixText    := SingleLine(FPrefixCaption);
  SuffixText    := SingleLine(FSuffixCaption);
  Canvas.Font.Assign(FCaptionFont);
  Theme := CurrentTheme;
  if Theme <> nil then
    Canvas.Font.Color := Theme.MutedTextColor;
  Canvas.Brush.Style := bsClear;
  H := Canvas.TextHeight('Mg');
  Y := Area.Top;
  case FLayout of
    tlCenter:
      Inc(Y, Max(0, (Area.Bottom - Area.Top - H) div 2));
    tlBottom:
      Y := Max(Area.Top, Area.Bottom - H);
  end;
  if PrefixText <> '' then
  begin
    X      := Min(CaptionLeft, CaptionRight);
    W      := Min(Canvas.TextWidth(PrefixText), Max(0, CaptionRight - X));
    Bounds := Types.Rect(X, Area.Top, X + W, Area.Bottom);
    Canvas.TextRect(Bounds, X, Y, PrefixText);
  end;
  if SuffixText <> '' then
  begin
    W      := Canvas.TextWidth(SuffixText);
    X      := Max(CaptionLeft, CaptionRight - W);
    Bounds := Types.Rect(X, Area.Top, Min(CaptionRight, X + W), Area.Bottom);
    Canvas.TextRect(Bounds, X, Y, SuffixText);
  end;
end;

procedure TModernEdit.SetRoundedCorners(AValue: Boolean);
begin
  if FRoundedCorners = AValue then
    Exit;

  FRoundedCorners := AValue;
  VisualChanged(Self);
end;

function TModernEdit.ApplyCharCase(const AValue: string): string;
begin
  case FCharCase of
    ecUppercase:
      Result := UTF8UpperCase(AValue);
    ecLowerCase:
      Result := UTF8LowerCase(AValue);
    else
      Result := AValue;
  end;
end;

function TModernEdit.CaseSourcePosition(APosition: Integer; RoundUp: Boolean): Integer;
var
  I, ConvertedLength: Integer;
begin
  if FCharCase = ecNormal then
    Exit(EnsureRange(APosition, 0, Integer(UTF8Length(FCaseSource))));
  if APosition <= 0 then
    Exit(0);
  for I := 1 to UTF8Length(FCaseSource) do
  begin
    ConvertedLength := UTF8Length(ApplyCharCase(UTF8Copy(FCaseSource, 1, I)));
    if ConvertedLength = APosition then
      Exit(I);
    if ConvertedLength > APosition then
    begin
      if RoundUp then
        Exit(I)
      else
        Exit(I - 1);
    end;
  end;
  Result := UTF8Length(FCaseSource);
end;

procedure TModernEdit.SetCharCase(AValue: TEditCharCase);
var
  Converted: string;
begin
  if FCharCase = AValue then
    Exit;
  FCharCase := AValue;
  ClearUndo;
  Converted := ApplyCharCase(FCaseSource);
  if FValue = Converted then
    Exit;
  FValue    := Converted;
  FCaret    := Min(FCaret, UTF8Length(FValue));
  FAnchor   := FCaret;
  FModified := False;
  Changed;
end;

function TModernEdit.EchoChar: Char;
begin
  Result := FPasswordChar;
  if (Result = #0) and (FEchoMode <> emNormal) then
    Result := '*';
end;

procedure TModernEdit.SetEchoMode(AValue: TEchoMode);
begin
  if FEchoMode = AValue then
    Exit;
  FEchoMode := AValue;
  InvalidateDisplayCache;
  ClearUndo;
  TModernEditAccessibleObject(GetAccessibleObject).RefreshValue;
  VisualChanged(Self);
end;

function TModernEdit.CanModifyText: Boolean;
begin
  Result := Enabled and not FReadOnly and not FDirectTextInputBlocked;
end;

function TModernEdit.BeginTextChange: Boolean;
begin
  Result := (FDataBinding = nil) or FDataBinding.Reading or
    (CanWriteBoundField and FDataBinding.BeginChange);
end;

procedure TModernEdit.SetDirectInput(AValue: Boolean);
begin
  FDirectTextInputBlocked := not AValue;
end;

function TModernEdit.GetDirectInput: Boolean;
begin
  Result := not FDirectTextInputBlocked;
end;

procedure TModernEdit.SetImageWidth(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, High(SmallInt));
  if AValue = FImageWidth then
    Exit;
  FImageWidth := AValue;
  MetricsChanged(Self);
end;

procedure TModernEdit.Loaded;
begin
  inherited Loaded;
  FEditLabel.Visible := FShowLabel;
  FMessageLabel.Visible := FShowMessageLabel;
  FMessageLabel.Font.Color := FInvalidColor;
  MetricsChanged(Self);
  if FDataBinding <> nil then
    FDataBinding.Refresh(Self);
end;

procedure TModernEdit.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  for I := 0 to ControlCount - 1 do
    if (Controls[I] <> FEditLabel) and (Controls[I] <> FMessageLabel) and
      (Controls[I].Owner = Root) then
      Proc(Controls[I]);
end;

procedure TModernEdit.SetLabelPosition(Index: Integer; AValue: TModernEditLabelPosition);
begin
  if Index = 0 then
    FLabelPosition := AValue
  else
    FMessagePosition := AValue;
  MetricsChanged(Self);
end;

procedure TModernEdit.SetLabelSpacing(Index: Integer; AValue: Integer);
begin
  if Index = 0 then
    FLabelSpacing := EnsureRange(AValue, 0, High(SmallInt))
  else
    FMessageSpacing := EnsureRange(AValue, 0, High(SmallInt));
  MetricsChanged(Self);
end;

procedure TModernEdit.SetShowLabel(Index: Integer; AValue: Boolean);
begin
  if Index = 0 then
  begin
    FShowLabel := AValue;
    FEditLabel.Visible := AValue;
  end
  else
  begin
    FShowMessageLabel := AValue;
    FMessageLabel.Visible := AValue;
  end;
  MetricsChanged(Self);
end;

procedure TModernEdit.LabelResized(Sender: TObject);
begin
  if not FUpdatingLabels and not (csDestroying in ComponentState) then
    MetricsChanged(Sender);
end;

procedure TModernEdit.LayoutLabels(var R: TRect; ApplyBounds: Boolean);

  procedure Place(ALabel: TModernLabel; APosition: TModernEditLabelPosition; ASpacing: Integer);
  var
    X, Y, W, H, Gap: Integer;
  begin
    Gap := ScaleFieldMetric(ASpacing);
    W := ALabel.Width;
    H := ALabel.Height;
    X := R.Left;
    Y := R.Top;
    case APosition of
      lpAbove: R.Top := Min(R.Bottom, R.Top + H + Gap);
      lpBelow:
        begin
          Y := Max(R.Top, R.Bottom - H);
          R.Bottom := Max(R.Top, Y - Gap);
        end;
      lpLeft:
        begin
          Y := R.Top + Max(0, (R.Bottom - R.Top - H) div 2);
          R.Left := Min(R.Right, R.Left + W + Gap);
        end;
      lpRight:
        begin
          Y := R.Top + Max(0, (R.Bottom - R.Top - H) div 2);
          X := Max(R.Left, R.Right - W);
          R.Right := Max(R.Left, X - Gap);
        end;
    end;
    if ApplyBounds then
      ALabel.SetBounds(X, Y, W, H);
  end;

begin
  if FShowLabel and (FEditLabel <> nil) then
    Place(FEditLabel, FLabelPosition, FLabelSpacing);
  if FShowMessageLabel and (FMessageLabel <> nil) then
    Place(FMessageLabel, FMessagePosition, FMessageSpacing);
end;

function TModernEdit.FieldBounds: TRect;
begin
  Result := ClientRect;
  LayoutLabels(Result, False);
end;

procedure TModernEdit.SetPasswordChar(AValue: Char);
begin
  if (AValue <> #0) and not (AValue in [#32..#126]) then
    raise ERangeError.Create('PasswordChar must be #0 or a printable ASCII character');
  if FPasswordChar = AValue then
    Exit;
  FPasswordChar := AValue;
  InvalidateDisplayCache;
  TModernEditAccessibleObject(GetAccessibleObject).RefreshValue;
  ClearUndo;
  MetricsChanged(Self);
end;

function TModernEdit.GetEffectiveCaretColor: TColor;
begin
  Result := FCaretColor;
  if Result = clDefault then
  begin
    Result := EffectiveTextColor;
    { A brush resolves clDefault as a background color, not a font color. }
    if Result = clDefault then
      Result := GetDefaultColor(dctFont);
  end;
  Result := ColorToRGB(Result);
end;

function TModernEdit.GetDisplayText: string;
var
  I: Integer;
begin
  if not FDisplayCacheValid then
  begin
    FDisplayLength := UTF8Length(FValue);
    if EchoChar = #0 then
      FDisplayText := FValue
    else if FEchoMode = emNone then
      FDisplayText := ''
    else
      FDisplayText := StringOfChar(EchoChar, FDisplayLength);
    SetLength(FPrefixWidths, FDisplayLength + 1);
    for I := 0 to High(FPrefixWidths) do
      FPrefixWidths[I] := -1;
    FPrefixWidths[0]   := 0;
    FDisplayCacheValid := True;
  end;
  Result := FDisplayText;
end;

function TModernEdit.DisplayTextWidth: Integer;
begin
  GetDisplayText;
  Result := PrefixWidth(FDisplayLength);
end;

function TModernEdit.RealGetText: TCaption;
begin
  Result := FValue;
end;

procedure TModernEdit.RealSetText(const AValue: TCaption);
var
  S: string;
begin
  if (FDataBinding <> nil) and not FDataBinding.Reading and
    (not FDataBinding.Editing or not BeginTextChange) then
    Exit;
  FPendingHighSurrogate := 0;
  FCaseSource := SingleLine(AValue);
  S := ApplyCharCase(FCaseSource);
  if FValue = S then
    Exit;
  FValue    := S;
  FCaret    := Min(FCaret, UTF8Length(FValue));
  FAnchor   := FCaret;
  FModified := False;
  ClearUndo;
  Changed;
end;

procedure TModernEdit.Changed;
begin
  InvalidateDisplayCache;
  Inc(FValueRevision);
  ClearValidation;
  TModernEditAccessibleObject(GetAccessibleObject).RefreshValue;
  ResetCaret;
  MetricsChanged(Self);
  if FDataBinding <> nil then
    FDataBinding.Changed;
  { Last action: callbacks may replace text or free the control. }
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

function TModernEdit.GetSelStart: Integer;
begin
  Result := Min(FAnchor, FCaret);
end;

function TModernEdit.GetSelLength: Integer;
begin
  Result := Abs(FCaret - FAnchor);
end;

function TModernEdit.GetSelText: string;
begin
  Result := UTF8Copy(FValue, SelStart + 1, SelLength);
end;

procedure TModernEdit.SetSelStart(AValue: Integer);
begin
  MoveCaret(AValue, False);
end;

procedure TModernEdit.SetSelLength(AValue: Integer);
begin
  FAnchor := SelStart;
  MoveCaret(FAnchor + Max(0, AValue), True);
end;

procedure TModernEdit.SetSelText(const AValue: string);
begin
  ReplaceSelection(AValue);
end;

function TModernEdit.GetCanUndo: Boolean;
begin
  Result := Length(FUndo) > 0;
end;

function TModernEdit.GetCanRedo: Boolean;
begin
  Result := Length(FRedo) > 0;
end;

function TModernEdit.Snapshot: TEditState;
begin
  Result.Value      := FValue;
  Result.CaseSource := FCaseSource;
  Result.Anchor     := FAnchor;
  Result.Caret      := FCaret;
  Result.Modified   := FModified;
end;

procedure TModernEdit.PushHistory(var AHistory: TEditHistory);
var
  I, N: Integer;
begin
  N := Length(AHistory);
  if N = 100 then
  begin
    for I := 0 to N - 2 do
      AHistory[I] := AHistory[I + 1];
    Dec(N);
  end;
  SetLength(AHistory, N + 1);
  AHistory[N] := Snapshot;
end;

procedure TModernEdit.Restore(const AState: TEditState);
begin
  FValue      := AState.Value;
  FCaseSource := AState.CaseSource;
  FAnchor     := AState.Anchor;
  FCaret      := AState.Caret;
  FModified   := AState.Modified;
  Changed;
end;

procedure TModernEdit.ClearValidation;
begin
  if not FInvalid and (FValidationMessage = '') then
    Exit;
  FInvalid := False;
  FValidationMessage := '';
  if FUpdateCount = 0 then
    Invalidate;
end;

function TModernEdit.TryValidate(out AValue: string): Boolean;
var
  Guard: TModernEditValidationGuard;
  Candidate, ErrorText: string;
  Accept: Boolean;
  Revision: QWord;
begin
  FTypingGroup := False;
  Result := False;
  AValue := '';
  if FValidating then
    Exit;
  Guard := TModernEditValidationGuard.Create(nil);
  Guard.Editor := Self;
  FreeNotification(Guard);
  FValidating := True;
  Revision    := FValueRevision;
  Candidate   := FValue;
  ErrorText   := '';
  Accept      := True;
  try
    Accept := ValidateCandidate(Candidate, ErrorText);
    if Accept and Assigned(FOnValidate) then
      FOnValidate(Self, Candidate, Accept, ErrorText);
    { Never apply results to a destroyed sender or a value replaced by callback. }
    if Guard.Editor = nil then
      Exit;
    if FValueRevision <> Revision then
      Exit;
    if Accept then
    begin
      Candidate := ApplyCharCase(SingleLine(Candidate));
      Accept    := ValidateCandidate(Candidate, ErrorText);
    end;
    if Accept then
    begin
      AValue := Candidate;
      ClearValidation;
      Result := True;
    end
    else
    begin
      FInvalid := True;
      if ErrorText = '' then
        ErrorText := rsModernEditInvalidValue;
      FValidationMessage := ErrorText;
      if FUpdateCount = 0 then
        Invalidate;
    end;
  finally
    if Guard.Editor <> nil then
    begin
      Guard.Editor.FValidating := False;
      Guard.Editor.RemoveFreeNotification(Guard);
    end;
    Guard.Free;
  end;
end;

procedure TModernEdit.ClearUndo;
begin
  FTypingGroup := False;
  SetLength(FUndo, 0);
  SetLength(FRedo, 0);
end;

procedure TModernEdit.Undo;
var
  S: TEditState;
begin
  FTypingGroup := False;
  if not CanModifyText or not CanUndo then
    Exit;
  if not BeginTextChange or not CanUndo then
    Exit;
  PushHistory(FRedo);
  S := FUndo[High(FUndo)];
  SetLength(FUndo, Length(FUndo) - 1);
  Restore(S);
end;

procedure TModernEdit.Redo;
var
  S: TEditState;
begin
  FTypingGroup := False;
  if not CanModifyText or not CanRedo then
    Exit;
  if not BeginTextChange or not CanRedo then
    Exit;
  PushHistory(FUndo);
  S := FRedo[High(FRedo)];
  SetLength(FRedo, Length(FRedo) - 1);
  Restore(S);
end;

procedure TModernEdit.EnsureGraphemes;
begin
  if (Length(FGraphemes) = 0) or (FGraphemeRevision <> FValueRevision) then
  begin
    FGraphemes := ModernGraphemeBoundaries(FValue);
    FGraphemeRevision := FValueRevision;
  end;
end;

function TModernEdit.GraphemePosition(APosition: Integer; ARoundUp: Boolean): Integer;
begin
  EnsureGraphemes;
  APosition := EnsureRange(APosition, 0, FGraphemes[High(FGraphemes)]);
  { Masked editing retains one stop per mask, without exposing cluster sizes. }
  if EchoChar <> #0 then
    Exit(APosition);
  Result := FGraphemes[ModernBoundaryIndex(FGraphemes, APosition, ARoundUp)];
end;

function TModernEdit.StepGrapheme(APosition, ADirection: Integer): Integer;
var
  I: Integer;
begin
  EnsureGraphemes;
  if EchoChar <> #0 then
    Exit(EnsureRange(APosition + ADirection, 0, FGraphemes[High(FGraphemes)]));
  I      := ModernBoundaryIndex(FGraphemes, APosition, ADirection < 0);
  I      := EnsureRange(I + ADirection, 0, High(FGraphemes));
  Result := FGraphemes[I];
end;

procedure TModernEdit.ExpandUserSelection(ADeleting: Boolean);
var
  A, B: Integer;
begin
  A := GraphemePosition(SelStart, False);
  B := GraphemePosition(SelStart + SelLength, True);
  if (SelLength > 0) or ADeleting then
  begin
    FAnchor := A;
    FCaret  := B;
  end
  else
  begin
    FAnchor := A;
    FCaret  := A;
  end;
end;

procedure TModernEdit.MoveCaret(APosition: Integer; AExtend: Boolean);
begin
  FPendingHighSurrogate := 0;
  FTypingGroup := False;
  FCaret := EnsureRange(APosition, 0, Integer(UTF8Length(FValue)));
  if not AExtend then
    FAnchor := FCaret;
  ResetCaret;
  VisualChanged(Self);
end;

function TModernEdit.ReplacementMaxLength: Integer;
var
  BoundField: TField;
begin
  Result := FMaxLength;
  BoundField := GetBoundField;
  if (Result = 0) and (BoundField <> nil) and
    (BoundField.DataType in [ftString, ftFixedChar, ftWideString, ftFixedWideChar]) then
    Result := BoundField.Size;
end;

procedure TModernEdit.ReplaceSelection(const AValue: string; GroupTyping: Boolean);
var
  RawInput, Candidate, SourceCandidate, OriginalCandidate: string;
  Start, Count, Available, TextLimit, SourceStart, SourceEnd, N, TypedCaret, OriginalCaret: Integer;
  TypedCandidate: string;
  ValueChanged, ContinueGroup, HasCompletion: Boolean;
  NowTick: QWord;
  InputBounds: TModernGraphemeBoundaries;
begin
  if not GroupTyping then
    FTypingGroup := False;
  if FReadOnly or not Enabled then
    Exit;
  if not BeginTextChange then
    Exit;
  RawInput := SingleLine(AValue);
  if FNumbersOnly then
    for N := 1 to Length(RawInput) do
      if not (RawInput[N] in ['0'..'9']) then
        Exit;
  Start    := SelStart;
  Count    := SelLength;
  TextLimit := ReplacementMaxLength;
  if (TextLimit > 0) and LimitReplacementLength then
  begin
    Available := Max(0, TextLimit - (UTF8Length(FValue) - Count));
    N := UTF8Length(RawInput);
    while (N > 0) and (UTF8Length(ApplyCharCase(UTF8Copy(RawInput, 1, N))) > Available) do
      Dec(N);
    InputBounds := ModernGraphemeBoundaries(RawInput);
    N := InputBounds[ModernBoundaryIndex(InputBounds, N, False)];
    RawInput := UTF8Copy(RawInput, 1, N);
    { A rejected insertion must not erase the selected value. }
    if (AValue <> '') and (RawInput = '') then
      Exit;
  end;
  SourceStart   := CaseSourcePosition(Start, False);
  SourceEnd     := CaseSourcePosition(Start + Count, Count > 0);
  SourceCandidate := UTF8Copy(FCaseSource, 1, SourceStart) + RawInput + UTF8Copy(FCaseSource,
    SourceEnd + 1, MaxInt);
  Candidate     := ApplyCharCase(SourceCandidate);
  TypedCaret    := Min(UTF8Length(ApplyCharCase(UTF8Copy(SourceCandidate, 1, SourceStart + UTF8Length(RawInput)))),
    UTF8Length(Candidate));
  OriginalCandidate := Candidate;
  OriginalCaret := TypedCaret;
  if not PrepareReplacement(RawInput, SourceCandidate, Candidate, TypedCaret) then
    Exit;
  HasCompletion := False;
  if GroupTyping and (RawInput <> '') then
  begin
    TypedCandidate := Candidate;
    CompleteTyping(SourceCandidate, Candidate, TypedCaret);
    HasCompletion := Candidate <> TypedCandidate;
  end;
  if (Candidate = FValue) and (SourceCandidate = FCaseSource) and
    (not HasCompletion or (TypedCaret = SelStart)) then
  begin
    if (TypedCaret <> OriginalCaret) or ((RawInput <> '') and (TypedCaret <> Start) and
      (Candidate <> OriginalCandidate)) then
      MoveCaret(TypedCaret, False);
    Exit;
  end;
  NowTick := EditTick;
  ContinueGroup := GroupTyping and FTypingGroup and (Count = 0) and (Start = FTypingCaret) and
    (NowTick >= FTypingTick) and (NowTick - FTypingTick <= 1000);
  if (EchoChar = #0) and not ContinueGroup then
    PushHistory(FUndo);
  SetLength(FRedo, 0);
  ValueChanged := Candidate <> FValue;
  FCaseSource := SourceCandidate;
  FValue := Candidate;
  FCaret := TypedCaret;
  if GroupTyping then
  begin
    FGraphemes := nil;
    FCaret     := GraphemePosition(FCaret, True);
  end;
  FAnchor := FCaret;
  if HasCompletion then
    FCaret     := UTF8Length(Candidate);
  FModified    := True;
  FTypingGroup := GroupTyping and (Count = 0) and (RawInput <> '') and (EchoChar = #0);
  FTypingTick  := NowTick;
  FTypingCaret := FCaret;
  if ValueChanged then
    Changed
  else
  begin
    { Original casing can change even when its converted representation does not. }
    Inc(FValueRevision);
    ClearValidation;
    ResetCaret;
    VisualChanged(Self);
  end;
end;

procedure TModernEdit.SelectAll;
begin
  FAnchor := 0;
  MoveCaret(UTF8Length(FValue), True);
end;

procedure TModernEdit.Clear;
begin
  if FReadOnly or not Enabled then
    Exit;
  SelectAll;
  ReplaceSelection('');
end;

procedure TModernEdit.CopyToClipboard;
begin
  FTypingGroup := False;
  if (EchoChar = #0) and (SelLength > 0) then
    Clipboard.AsText := SelText;
end;

procedure TModernEdit.CutToClipboard;
begin
  if not CanModifyText or (EchoChar <> #0) or (SelLength = 0) then
    Exit;
  ExpandUserSelection(False);
  CopyToClipboard;
  ReplaceSelection('');
end;

procedure TModernEdit.PasteFromClipboard;
begin
  if CanModifyText and Clipboard.HasFormat(Clipbrd.CF_Text) then
  begin
    ExpandUserSelection(False);
    ReplaceSelection(Clipboard.AsText);
  end;
end;

function TModernEdit.ContentArea: TRect;
var
  W: Integer;
  R: TRect;
begin
  W := 0;
  if FBorder.Style <> psClear then
    W    := Max(1, FBorder.Width);
  R := FieldBounds;
  Result := Types.Rect(R.Left + W + FPadding.Left, R.Top + W + FPadding.Top,
    Max(R.Left + W + FPadding.Left, R.Right - W - FPadding.Right),
    Max(R.Top + W + FPadding.Top, R.Bottom - W - FPadding.Bottom));
end;

function TModernEdit.DefaultLeadingImageSize: Integer;
begin
  Result := 0;
end;

procedure TModernEdit.PaintDefaultLeadingImage(const Bounds: TRect);
begin
end;

function TModernEdit.EffectiveLeadingImageIndex: TImageIndex;
begin
  Result := FImageIndex;
end;

function TModernEdit.LeadingImageResolution: TScaledImageListResolution;
begin
  Result := Default(TScaledImageListResolution);
  if (FImages <> nil) and (EffectiveLeadingImageIndex >= 0) and
    (EffectiveLeadingImageIndex < FImages.Count) then
    Result := FImages.ResolutionForPPI[FImageWidth, Font.PixelsPerInch, GetCanvasScaleFactor];
end;

function TModernEdit.LeadingImageSize: TSize;
var
  Resolution: TScaledImageListResolution;
  Size: Integer;
begin
  if (FGlyph <> nil) and not FGlyph.Empty then
  begin
    Size := FImageWidth;
    if Size = 0 then
      Size := FGlyph.Width;
    Exit(Types.Size(ScaleFieldMetric(Size), ScaleFieldMetric(MulDiv(FGlyph.Height, Size, FGlyph.Width))));
  end;
  Resolution := LeadingImageResolution;
  if Resolution.Valid then
    Exit(Resolution.Size);
  Size := DefaultLeadingImageSize;
  if (Size > 0) and (FImageWidth > 0) then
    Size := ScaleFieldMetric(FImageWidth);
  Result := Types.Size(Size, Size);
end;

function TModernEdit.LeadingImageBounds(const Area: TRect): TRect;
var
  Size: TSize;
  IconHeight, IconWidth, IconTop, FrameInset: Integer;
  Field: TRect;
begin
  Result := Types.Rect(0, 0, 0, 0);
  Size := LeadingImageSize;
  if (Size.cy <= 0) or (Area.Bottom <= Area.Top) then
    Exit;
  if ((FGlyph = nil) or FGlyph.Empty) and LeadingImageResolution.Valid then
  begin
    // The list determines image dimensions. Use the space inside the frame
    // when text padding alone would force a smaller icon.
    Field := FieldBounds;
    FrameInset := 0;
    if FBorder.Style <> psClear then
      FrameInset := Max(1, FBorder.Width);
    InflateRect(Field, 0, -FrameInset);
    IconHeight := Size.cy;
    IconWidth := Size.cx;
    if IconHeight > Field.Height then Exit;
    IconTop := EnsureRange(Area.Top + (Area.Height - IconHeight) div 2,
      Field.Top, Field.Bottom - IconHeight);
  end
  else
  begin
    IconHeight := Min(Size.cy, Area.Height);
    IconWidth := MulDiv(Size.cx, IconHeight, Size.cy);
    IconTop := Area.Top + (Area.Height - IconHeight) div 2;
  end;
  if (IconWidth <= 0) or (IconWidth + ScaleFieldMetric(4) >= Area.Right - Area.Left) then
    Exit;
  Result.Left   := Area.Left;
  Result.Top    := IconTop;
  Result.Right  := Result.Left + IconWidth;
  Result.Bottom := Result.Top + IconHeight;
end;

function TModernEdit.TextArea: TRect;
var
  Icon: TRect;
begin
  Result := ContentArea;
  Icon   := LeadingImageBounds(Result);
  if Icon.Right > Icon.Left then
    Result.Left := Icon.Right + ScaleFieldMetric(4);
  Result.Left   := Min(Result.Right, Result.Left + PrefixCaptionWidth);
  Result.Right  := Max(Result.Left, Result.Right - SuffixCaptionWidth);
end;

procedure TModernEdit.PaintLeadingImage(const Bounds: TRect);
var
  Resolution: TScaledImageListResolution;
begin
  if Bounds.Right <= Bounds.Left then
    Exit;
  if (FGlyph <> nil) and not FGlyph.Empty then
    Canvas.StretchDraw(Bounds, FGlyph)
  else
  begin
    Resolution := LeadingImageResolution;
    if Resolution.Valid then
      Resolution.Draw(Canvas, Bounds.Left, Bounds.Top, EffectiveLeadingImageIndex, Enabled)
    else
      PaintDefaultLeadingImage(Bounds);
  end;
end;

function TModernEdit.MeasureTextPrefix(const AText: string; ACount: Integer): Integer;
begin
  Canvas.Font.Assign(EffectiveFont);
  Result := Canvas.TextWidth(UTF8Copy(AText, 1, ACount));
end;

function TModernEdit.MeasureTextHeight: Integer;
begin
  Canvas.Font.Assign(EffectiveFont);
  Result := Canvas.TextHeight('Mg');
end;

function TModernEdit.PrefixWidth(ACount: Integer): Integer;
var
  S: string;
begin
  if FEchoMode = emNone then
    Exit(0);
  S      := GetDisplayText;
  ACount := EnsureRange(ACount, 0, FDisplayLength);
  if FPrefixWidths[ACount] < 0 then
    FPrefixWidths[ACount] := MeasureTextPrefix(S, ACount);
  Result := FPrefixWidths[ACount];
end;

procedure TModernEdit.TextOrigin(out X, Y: Integer);
begin
  DisplayTextOrigin(GetDisplayText, FScrollX, X, Y);
end;

procedure TModernEdit.DisplayTextOrigin(const AText: string; AScrollX: Integer; out X, Y: Integer);
var
  R: TRect;
  W, H: Integer;
begin
  Canvas.Font.Assign(EffectiveFont);
  R := TextArea;
  if FDisplayCacheValid and (AText = FDisplayText) then
    W := DisplayTextWidth
  else
    W := Canvas.TextWidth(AText);
  H := Canvas.TextHeight('Mg');
  X := R.Left;
  if W < R.Right - R.Left then
    case FAlignment of
      taCenter:
        Inc(X, (R.Right - R.Left - W) div 2);
      taRightJustify:
        X := R.Right - W;
    end;
  Dec(X, AScrollX);
  Y := R.Top;
  case FLayout of
    tlCenter:
      Inc(Y, Max(0, (R.Bottom - R.Top - H) div 2));
    tlBottom:
      Y := Max(R.Top, R.Bottom - H);
  end;
end;

procedure TModernEdit.EnsureCaretVisible;
var
  R: TRect;
  W, P: Integer;
begin
  if not HandleAllocated then
    Exit;
  Canvas.Font.Assign(EffectiveFont);
  R := TextArea;
  W := Max(0, R.Right - R.Left - Max(1, ScaleFieldMetric(FCaretWidth)));
  if DisplayTextWidth <= W then
    FScrollX := 0
  else
  begin
    P := PrefixWidth(FCaret);
    if P < FScrollX then
      FScrollX := P;
    if P > FScrollX + W then
      FScrollX := P - W;
    FScrollX   := EnsureRange(FScrollX, 0, Max(0, DisplayTextWidth - W));
  end;
end;

function TModernEdit.PositionAt(X: Integer): Integer;
var
  OX, OY: Integer;
begin
  TextOrigin(OX, OY);
  Result := TextPositionAt(X - OX);
end;

function TModernEdit.TextPositionAt(ATextX: Integer): Integer;
var
  Low, High, Mid, Boundary, A, B: Integer;
begin
  GetDisplayText;
  EnsureGraphemes;
  Low := 0;
  if EchoChar <> #0 then
    High := FDisplayLength
  else
    High := System.High(FGraphemes);
  { Hit-test only complete graphemes, using the same prefix metrics as paint. }
  while Low < High do
  begin
    Mid := Low + (High - Low) div 2;
    if EchoChar <> #0 then
    begin
      A := Mid;
      B := Mid + 1;
    end
    else
    begin
      A := FGraphemes[Mid];
      B := FGraphemes[Mid + 1];
    end;
    Boundary := (PrefixWidth(A) + PrefixWidth(B)) div 2;
    if ATextX < Boundary then
      High := Mid
    else
      Low  := Mid + 1;
  end;
  if EchoChar <> #0 then
    Result := Low
  else
    Result := FGraphemes[Low];
end;

function TModernEdit.WordClass(APosition: Integer): Integer;
var
  C: UnicodeString;
  Category: TUnicodeCategory;
begin
  C := UTF8Decode(UTF8Copy(FValue, APosition + 1, 1));
  if C = '' then
    Exit(0);
  if TCharacter.IsWhiteSpace(C, 1) then
    Exit(0);
  Category := TCharacter.GetUnicodeCategory(C, 1);
  if Category in [TUnicodeCategory.ucUppercaseLetter, TUnicodeCategory.ucLowercaseLetter,
    TUnicodeCategory.ucTitlecaseLetter, TUnicodeCategory.ucModifierLetter, TUnicodeCategory.ucOtherLetter,
    TUnicodeCategory.ucNonSpacingMark, TUnicodeCategory.ucCombiningMark, TUnicodeCategory.ucEnclosingMark,
    TUnicodeCategory.ucDecimalNumber, TUnicodeCategory.ucLetterNumber, TUnicodeCategory.ucOtherNumber,
    TUnicodeCategory.ucConnectPunctuation] then
    Result := 1
  else
    Result := 2;
end;

function TModernEdit.WordPosition(APosition, ADirection: Integer): Integer;
var
  Kind: Integer;
begin
  if EchoChar <> #0 then
  begin
    if ADirection < 0 then
      Result := 0
    else
      Result := UTF8Length(FValue);
    Exit;
  end;
  Result := APosition;
  if ADirection < 0 then
  begin
    while (Result > 0) and (WordClass(Result - 1) = 0) do
      Dec(Result);
    if Result = 0 then
      Exit;
    Kind := WordClass(Result - 1);
    while (Result > 0) and (WordClass(Result - 1) = Kind) do
      Dec(Result);
  end
  else
  begin
    if Result >= UTF8Length(FValue) then
      Exit;
    Kind := WordClass(Result);
    while (Result < UTF8Length(FValue)) and (WordClass(Result) = Kind) do
      Inc(Result);
    while (Result < UTF8Length(FValue)) and (WordClass(Result) = 0) do
      Inc(Result);
  end;
end;

procedure TModernEdit.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  W, H: Integer;
begin
  inherited CalculatePreferredSize(PreferredWidth, PreferredHeight, WithThemeSpace);
  if FPadding = nil then
    Exit;
  W := 0;
  if FBorder.Style <> psClear then
    W := 2 * Max(1, FBorder.Width);
  { Like LCL TCustomEdit, AutoSize changes height only. Zero means no
    preferred width; preserve the width chosen by layout or application. }
  PreferredWidth := 0;
  H   := MeasureTextHeight;
  if (FPrefixCaption <> '') or (FSuffixCaption <> '') then
    H := Max(H, CaptionTextHeight);
  PreferredHeight := Max(H, LeadingImageSize.cy) + FPadding.Top + FPadding.Bottom + W;
  if FShowLabel then
    if FLabelPosition in [lpAbove, lpBelow] then
      Inc(PreferredHeight, FEditLabel.Height + ScaleFieldMetric(FLabelSpacing))
    else
      PreferredHeight := Max(PreferredHeight, FEditLabel.Height);
  if FShowMessageLabel then
    if FMessagePosition in [lpAbove, lpBelow] then
      Inc(PreferredHeight, FMessageLabel.Height + ScaleFieldMetric(FMessageSpacing))
    else
      PreferredHeight := Max(PreferredHeight, FMessageLabel.Height);
end;

procedure TModernEdit.DrawFieldFrame(ACanvas: TCanvas; const Bounds: TRect; Backdrop: TColor;
  FocusedField: Boolean; CanvasScale: Double);
var
  BorderRect: TRect;
  W, Radius, StrokeWidth: Integer;
  Background, StrokeColor: TColor;
  StateStyle: TModernEditStateAppearance;
  Theme: TModernTheme;
begin
  Theme      := CurrentTheme;
  Background := EffectiveBackgroundColor;
  if not FRoundedCorners then
    PaintModernSurface(ACanvas, Bounds, Background)
  else
  if Backdrop <> clNone then
    PaintModernSurface(ACanvas, Bounds, Backdrop);

  W := 0;
  if FBorder.Style <> psClear then
    W := Max(1, FBorder.Width);
  BorderRect := Types.Rect(Bounds.Left + W div 2, Bounds.Top + W div 2, Bounds.Right - W div
    2, Bounds.Bottom - W div 2);
  if FBorder.Style <> psClear then
  begin
    ACanvas.Pen.Assign(FBorder);
    StateStyle := StateAppearance;
    if Theme <> nil then
      ACanvas.Pen.Color := Theme.BorderColor
    else
    if (StateStyle <> nil) and (StateStyle.BorderColor <> clDefault) then
      ACanvas.Pen.Color := StateStyle.BorderColor;
    if Enabled then
    begin
      if Theme <> nil then
      begin
        if FInvalid then
          ACanvas.Pen.Color := Theme.ErrorColor
        else
        if FocusedField then
          ACanvas.Pen.Color := Theme.FocusColor;
      end
      else
      if FInvalid then
        ACanvas.Pen.Color := FInvalidColor
      else
      if FocusedField then
        ACanvas.Pen.Color := FFocusColor;
    end;
  end;
  if FRoundedCorners then
  begin
    StrokeColor := clNone;
    StrokeWidth := 0;
    if FBorder.Style = psSolid then
    begin
      StrokeColor := ACanvas.Pen.Color;
      StrokeWidth := W;
    end;
    Radius := Min(Max(1, ScaleFieldMetric(4)), Min(Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top) div 2);
    DrawModernRoundedRect(ACanvas, Bounds, Radius, StrokeWidth,
      Background, StrokeColor, Backdrop, CanvasScale);
    if (W > 0) and (FBorder.Style <> psSolid) then
    begin
      ACanvas.Brush.Style := bsClear;
      Radius := Min(Radius, Min(BorderRect.Right - BorderRect.Left, BorderRect.Bottom - BorderRect.Top) div 2);
      if Radius > 0 then
        ACanvas.RoundRect(BorderRect.Left, BorderRect.Top, BorderRect.Right,
          BorderRect.Bottom, 2 * Radius, 2 * Radius);
    end;
  end
  else
  if W > 0 then
  begin
    ACanvas.Brush.Style := bsClear;
    ACanvas.Rectangle(BorderRect.Left, BorderRect.Top,
      Bounds.Right - (W - 1) div 2, Bounds.Bottom - (W - 1) div 2);
  end;
end;

procedure TModernEdit.PaintFieldFrame;
var
  Backdrop: TColor;
begin
  Backdrop := ModernParentSurfaceColor(Self);
  if FShowLabel or FShowMessageLabel then
    PaintModernSurface(Canvas, ClientRect, Backdrop);
  DrawFieldFrame(Canvas, FieldBounds, Backdrop, Focused, GetCanvasScaleFactor);
end;

procedure TModernEdit.Paint;
var
  R, S: TRect;
  X, Y, Save, A, B, H: Integer;
  HintText: string;
  Theme: TModernTheme;
begin
  Theme := CurrentTheme;
  PaintFieldFrame;
  PaintLeadingImage(LeadingImageBounds(ContentArea));
  PaintAffixCaptions;
  R := TextArea;
  if (R.Right <= R.Left) or (R.Bottom <= R.Top) then
    Exit;
  TextOrigin(X, Y);
  H    := Canvas.TextHeight('Mg');
  Save := SaveDC(Canvas.Handle);
  try
    IntersectClipRect(Canvas.Handle, R.Left, R.Top, R.Right, R.Bottom);
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Color  := EffectiveTextColor;
    HintText := '';
    if FValue = '' then HintText := SingleLine(EmptyDisplayText);
    if HintText <> '' then
    begin
      DisplayTextOrigin(HintText, 0, A, B);
      Canvas.Font.Color := FTextHintColor;
      if Theme <> nil then
        Canvas.Font.Color := Theme.MutedTextColor;
      if not Enabled then
        Canvas.Font.Color := EffectiveTextColor;
      Canvas.TextOut(A, B, HintText);
    end
    else
      Canvas.TextOut(X, Y, GetDisplayText);
    if (FEchoMode <> emNone) and (SelLength > 0) and (Focused or not FHideSelection) then
    begin
      A := X + PrefixWidth(SelStart);
      B := X + PrefixWidth(SelStart + SelLength);
      S := Types.Rect(A, Y, B, Y + H);
      Canvas.Brush.Style := bsSolid;
      if Theme <> nil then
        Canvas.Brush.Color := Theme.SelectionColor
      else
      if Focused then
        Canvas.Brush.Color := FSelectionColor
      else
        Canvas.Brush.Color := FInactiveSelectionColor;
      Canvas.FillRect(S);
      IntersectClipRect(Canvas.Handle, S.Left, S.Top, S.Right, S.Bottom);
      Canvas.Brush.Style := bsClear;
      if Theme <> nil then
        Canvas.Font.Color := EffectiveTextColor
      else
      if Focused then
        Canvas.Font.Color := FSelectionTextColor;
      { Draw full string under clip, preserving the same glyph positioning. }
      Canvas.TextOut(X, Y, GetDisplayText);
    end;
  finally
    RestoreDC(Canvas.Handle, Save);
    { Invalidate LCL canvas cached GDI state after RestoreDC. }
    Canvas.Refresh;
  end;
  if UsesTextCaret and Focused and Enabled and FCaretVisible and (SelLength = 0) then
  begin
    A := X + PrefixWidth(FCaret);
    if (A >= R.Left) and (A < R.Right) then
    begin
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := GetEffectiveCaretColor;
      Canvas.FillRect(Types.Rect(A, Max(R.Top, Y), Min(R.Right, A + Max(1, ScaleFieldMetric(FCaretWidth))),
        Min(R.Bottom, Y + H)));
    end;
  end;
  if FInvalid and Enabled then
  begin
    { Visible even with Border.Style=psClear; message is exposed separately. }
    Canvas.Pen.Style := psSolid;
    Canvas.Pen.Width := 1;
    Canvas.Pen.Color := FInvalidColor;
    Canvas.Line(R.Left, R.Bottom - 1, R.Right, R.Bottom - 1);
  end;
end;

procedure TModernEdit.Resize;
begin
  inherited Resize;
  VisualChanged(Self);
end;

procedure TModernEdit.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  if (FCaptionFont <> nil) and not FCaptionFontCustom then
    SyncCaptionFont;
  MetricsChanged(Self);
end;

procedure TModernEdit.ShouldAutoAdjust(var AWidth, AHeight: Boolean);
begin
  inherited ShouldAutoAdjust(AWidth, AHeight);
  // AutoSize computes height only, so the explicit width still scales with DPI.
  AWidth := True;
end;

procedure TModernEdit.ChangeScale(Multiplier, Divider: Integer);
begin
  InvalidateDisplayCache;
  BeginUpdate;
  try
    inherited ChangeScale(Multiplier, Divider);
    FPadding.Left   := MulDiv(FPadding.Left, Multiplier, Divider);
    FPadding.Right  := MulDiv(FPadding.Right, Multiplier, Divider);
    FPadding.Top    := MulDiv(FPadding.Top, Multiplier, Divider);
    FPadding.Bottom := MulDiv(FPadding.Bottom, Multiplier, Divider);
    FBorder.Width   := MulDiv(FBorder.Width, Multiplier, Divider);
  finally
    EndUpdate;
  end;
end;

procedure TModernEdit.CMWantSpecialKey(var Message: TCMWantSpecialKey);
begin
  case Message.CharCode of
    VK_LEFT, VK_RIGHT, VK_HOME, VK_END, VK_BACK, VK_DELETE:
      Message.Result := 1;
    else
      inherited;
  end;
end;

procedure TModernEdit.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTCHARS or DLGC_WANTARROWS;
end;

procedure TModernEdit.WMChar(var Message: TLMChar);
var
  Code: Word;
  Scalar: Cardinal;
  S: TUTF8Char;
begin
  { Decode the surrogate units forwarded by the Win32 HWND bridge (or an
    explicit LM_CHAR caller). BMP characters keep their regular LCL path. }
  Code := Message.CharCode;
  if (Code >= $D800) and (Code <= $DBFF) then
  begin
    if CanModifyText then
      FPendingHighSurrogate := Code
    else
      FPendingHighSurrogate := 0;
    Message.Result := 1;
    Exit;
  end;
  if (Code >= $DC00) and (Code <= $DFFF) then
  begin
    Message.Result := 1;
    if FPendingHighSurrogate = 0 then
      Exit;
    Scalar := $10000 + (Cardinal(FPendingHighSurrogate) - $D800) * $400 + (Cardinal(Code) - $DC00);
    FPendingHighSurrogate := 0;
    if not CanModifyText then
      Exit;
    S := UnicodeToUTF8(Scalar);
    { Use the standard LCL event path; clear state before callbacks, which may
      change or destroy the editor. Never insert an isolated surrogate. }
    IntfUTF8KeyPress(S, 1, False);
    Exit;
  end;
  FPendingHighSurrogate := 0;
  inherited;
end;

procedure TModernEdit.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := True;
end;

procedure TModernEdit.EraseBackground(DC: HDC);
var
  BackgroundBrush: HBRUSH;
begin
  if DC = 0 then
    Exit;
  BackgroundBrush := CreateSolidBrush(ColorToRGB(ModernParentSurfaceColor(Self)));
  try
    LCLIntf.FillRect(DC, ClientRect, BackgroundBrush);
  finally
    DeleteObject(BackgroundBrush);
  end;
end;

procedure TModernEdit.CreateWnd;
begin
  inherited CreateWnd;
  {$IFDEF LCLCocoa}
  PrepareModernAlphaWindow(Self);
  {$ENDIF}
  {$IF defined(MSWINDOWS) and defined(LCLWin32)}
  { This bridge uses only Windows system APIs and is installed/removed on the
    UI thread together with the HWND. Other widgetsets retain their LCL path. }
  if not CommCtrl.SetWindowSubclass(Windows.HWND(Handle), ModernEditInputCallback(),
    Windows.UINT_PTR(PtrUInt(Self)), Windows.DWORD_PTR(PtrUInt(Self))) then
    raise EInvalidOperation.Create('Cannot install TModernEdit Unicode input bridge');
  FNativeInputWindow := PtrUInt(Handle);
{$ENDIF}
end;

procedure TModernEdit.UnhookNativeInput;
begin
  FIMEComposing := False;
  FIMEKeys      := [];
  FPendingHighSurrogate := 0;
  {$IF defined(MSWINDOWS) and defined(LCLWin32)}
  if FNativeInputWindow <> 0 then
  begin
    CommCtrl.RemoveWindowSubclass(Windows.HWND(FNativeInputWindow),
      ModernEditInputCallback(), Windows.UINT_PTR(PtrUInt(Self)));
    FNativeInputWindow := 0;
  end;
{$ENDIF}
end;

procedure TModernEdit.DestroyWnd;
begin
  UnhookNativeInput;
  inherited DestroyWnd;
end;

procedure TModernEdit.KeyDown(var Key: Word; Shift: TShiftState);
var
  Target: Integer;
  Extend, Shortcut, WordMove, LineMove: Boolean;
begin
  FPendingHighSurrogate := 0;
  if (Key in [VK_RETURN, VK_ESCAPE]) and (FIMEComposing or (Key in FIMEKeys)) then
  begin
    Include(FIMEKeys, Key);
    Key := 0;
    Exit;
  end;
  inherited KeyDown(Key, Shift);
  if (Key = 0) or not Enabled then
    Exit;
  if (Key = VK_ESCAPE) and (FDataBinding <> nil) and FDataBinding.Pending then
  begin
    Key := 0;
    FDataBinding.Reset;
    SelectAll;
    Exit;
  end;
  Extend   := ssShift in Shift;
  Shortcut := (Shift * [ssCtrl, ssAlt, ssMeta]) = [ssModifier];
  WordMove := Shortcut;
  LineMove := False;
  {$IFDEF DARWIN}
  WordMove := (Shift * [ssCtrl, ssAlt, ssMeta]) = [ssAlt];
  LineMove := Shortcut;
{$ENDIF}
  { Traditional clipboard shortcuts are independent of the platform modifier.
    Require exact modifiers so Ctrl+Shift+Delete is not interpreted as Cut. }
  if (Key = VK_INSERT) and (Shift = [ssCtrl]) then
  begin
    Key := 0;
    CopyToClipboard;
    Exit;
  end;
  if (Key = VK_INSERT) and (Shift = [ssShift]) then
  begin
    Key := 0;
    PasteFromClipboard;
    Exit;
  end;
  if (Key = VK_DELETE) and (Shift = [ssShift]) then
  begin
    Key := 0;
    CutToClipboard;
    Exit;
  end;
  if Shortcut then
    case Key of
      VK_A:
      begin
        Key := 0;
        SelectAll;
        Exit;
      end;
      VK_C:
      begin
        Key := 0;
        CopyToClipboard;
        Exit;
      end;
      VK_X:
      begin
        Key := 0;
        CutToClipboard;
        Exit;
      end;
      VK_V:
      begin
        Key := 0;
        PasteFromClipboard;
        Exit;
      end;
      VK_Z:
      begin
        Key := 0;
        if Extend then
          Redo
        else
          Undo;
        Exit;
      end;
      VK_Y:
      begin
        Key := 0;
        Redo;
        Exit;
      end;
    end;
  Target := FCaret;
  case Key of
    VK_LEFT:
      if LineMove then
        Target := 0
      else
      if (SelLength > 0) and not Extend and not WordMove then
        Target := SelStart
      else
      if WordMove then
        Target := WordPosition(FCaret, -1)
      else
        Target := StepGrapheme(FCaret, -1);
    VK_RIGHT:
      if LineMove then
        Target := UTF8Length(FValue)
      else
      if (SelLength > 0) and not Extend and not WordMove then
        Target := SelStart + SelLength
      else
      if WordMove then
        Target := WordPosition(FCaret, 1)
      else
        Target := StepGrapheme(FCaret, 1);
    VK_HOME:
      Target := 0;
    VK_END:
      Target := UTF8Length(FValue);
    VK_BACK, VK_DELETE:
    begin
      if CanModifyText then
      begin
        ExpandUserSelection(True);
        if SelLength = 0 then
        begin
          if Key = VK_BACK then
          begin
            if WordMove then
              Target := WordPosition(FCaret, -1)
            else
              Target := StepGrapheme(FCaret, -1);
          end
          else
          if WordMove then
            Target := WordPosition(FCaret, 1)
          else
            Target := StepGrapheme(FCaret, 1);
          Target := DeleteTarget(FCaret, Target);
          MoveCaret(GraphemePosition(Target, Key = VK_DELETE), True);
        end;
        Key := 0;
        ReplaceSelection('');
      end
      else
        Key := 0;
      Exit;
    end;
    else
      Exit; { Enter/Escape/Tab remain available to host/form. }
  end;
  if Key = VK_LEFT then
    Target := GraphemePosition(Target, False)
  else
  if Key = VK_RIGHT then
    Target := GraphemePosition(Target, True);
  Key      := 0;
  MoveCaret(Target, Extend);
end;

procedure TModernEdit.KeyUp(var Key: Word; Shift: TShiftState);
begin
  { Composition may have ended before the corresponding key is released. }
  if (Key in [VK_RETURN, VK_ESCAPE]) and (FIMEComposing or (Key in FIMEKeys)) then
  begin
    Exclude(FIMEKeys, Key);
    Key := 0;
    Exit;
  end;
  inherited KeyUp(Key, Shift);
end;

procedure TModernEdit.KeyUpAfterInterface(var Key: Word; Shift: TShiftState);
begin
  inherited KeyUpAfterInterface(Key, Shift);
  if Key = VK_RETURN then
    EditingDone;
end;

function TModernEdit.CanFinishEditing: Boolean;
begin
  Result := not ReadOnly;
end;

procedure TModernEdit.EditingDone;
begin
  if CanFinishEditing then
  begin
    if FDataBinding <> nil then
      FDataBinding.Flush;
    inherited EditingDone;
  end;
end;

procedure TModernEdit.UTF8KeyPress(var UTF8Key: TUTF8Char);
var
  S: string;
  KeyMessage: TLMKey;
  Guard: TModernComponentGuard;
begin
  FPendingHighSurrogate := 0;
  Guard := TModernComponentGuard.Create(Self);
  try
    inherited UTF8KeyPress(UTF8Key);
    if Guard.Target = nil then
    begin
      UTF8Key := '';
      Exit;
    end;
    if (UTF8Key = '') or (Ord(UTF8Key[1]) < 32) or (UTF8Key = #127) then
      Exit;
    S := UTF8Key;
    // Consuming the input suppresses CN_CHAR. Run its LCL KeyPreview and
    // KeyPress path once for printable ASCII, never for individual UTF-8 bytes.
    UTF8Key := '';
    if (Length(S) = 1) and (Ord(S[1]) < 127) then
    begin
      KeyMessage := Default(TLMKey);
      KeyMessage.CharCode := Ord(S[1]);
      if DoKeyPress(KeyMessage) or (Guard.Target = nil) then
        Exit;
      if (KeyMessage.CharCode < 32) or (KeyMessage.CharCode = 127) then
        Exit;
      S := UnicodeToUTF8(KeyMessage.CharCode);
    end;
  finally
    Guard.Free;
  end;
  if not Enabled then
    Exit;
  if FReadOnly then
  begin
    ReadOnlyTyping(S);
    Exit;
  end;
  if FDirectTextInputBlocked then
    Exit;
  ExpandUserSelection(False);
  ReplaceSelection(S, True);
end;

procedure TModernEdit.DragScroll(Sender: TObject);
var
  R: TRect;
  Direction, Distance, Step, I, Target: Integer;
begin
  if not FDragging or not MouseCapture or not Enabled then
  begin
    FDragTimer.Enabled := False;
    Exit;
  end;
  R := TextArea;
  Direction := 0;
  Distance := 0;
  if FDragX < R.Left then
  begin
    Direction := -1;
    Distance  := R.Left - FDragX;
  end
  else
  if FDragX >= R.Right then
  begin
    Direction := 1;
    Distance  := FDragX - R.Right + 1;
  end;
  if Direction = 0 then
  begin
    FDragTimer.Enabled := False;
    Exit;
  end;
  Step   := EnsureRange(1 + Distance div Max(1, ScaleFieldMetric(12)), 1, 12);
  Target := FCaret;
  for I := 1 to Step do
    Target := StepGrapheme(Target, Direction);
  MoveCaret(Target, True);
end;

procedure TModernEdit.CaptureChanged;
begin
  if not MouseCapture then
  begin
    FDragging := False;
    FAutoSelectClick := False;
    if FDragTimer <> nil then
      FDragTimer.Enabled := False;
  end;
  inherited CaptureChanged;
end;

procedure TModernEdit.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  WasFocused: Boolean;
begin
  if (Button = mbLeft) and PtInRect(FieldBounds, Types.Point(X, Y)) then
  begin
    WasFocused := Focused;
    if CanFocus then
      SetFocus;
    if not UsesTextCaret then
    begin
      inherited MouseDown(Button, Shift, X, Y);
      Exit;
    end;
    FMouseDownX := X;
    FDragX      := X;
    FDragging   := True;
    MouseCapture := True;
    FAutoSelectClick := FAutoSelect and not WasFocused and Focused and not (ssShift in Shift);
    if FAutoSelectClick then
      SelectAll
    else
      MoveCaret(PositionAt(X), ssShift in Shift);
  end;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TModernEdit.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  R: TRect;
begin
  if FDragging and MouseCapture then
  begin
    FDragX := X;
    if FAutoSelectClick and (Abs(X - FMouseDownX) > ScaleFieldMetric(3)) then
    begin
      FAutoSelectClick := False;
      FAnchor := PositionAt(FMouseDownX);
    end;
    if not FAutoSelectClick then
    begin
      R := TextArea;
      FDragTimer.Enabled := (X < R.Left) or (X >= R.Right);
      if FDragTimer.Enabled then
        DragScroll(Self)
      else
        MoveCaret(PositionAt(X), True);
    end;
  end;
  inherited MouseMove(Shift, X, Y);
end;

procedure TModernEdit.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FDragging    := False;
    FAutoSelectClick := False;
    FDragTimer.Enabled := False;
    MouseCapture := False;
  end;
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TModernEdit.DblClick;
var
  P, Kind: Integer;
begin
  FTypingGroup := False;
  if EchoChar <> #0 then
  begin
    SelectAll;
    inherited DblClick;
    Exit;
  end;
  if FValue = '' then
  begin
    inherited DblClick;
    Exit;
  end;
  P    := Min(FCaret, UTF8Length(FValue) - 1);
  Kind := WordClass(P);
  FAnchor := P;
  while (FAnchor > 0) and (WordClass(FAnchor - 1) = Kind) do
    Dec(FAnchor);
  FCaret := P;
  while (FCaret < UTF8Length(FValue)) and (WordClass(FCaret) = Kind) do
    Inc(FCaret);
  FAnchor := GraphemePosition(FAnchor, False);
  FCaret  := GraphemePosition(FCaret, True);
  VisualChanged(Self);
  inherited DblClick;
end;

procedure TModernEdit.DoEnter;
begin
  FBoundFocus := True;
  if (FDataBinding <> nil) and not FDataBinding.Pending then
    FDataBinding.Refresh(Self);
  ResetCaret;
  if FAutoSelect then
    SelectAll;
  Invalidate;
  inherited DoEnter;
end;

procedure TModernEdit.DoExit;
begin
  if (FDataBinding <> nil) and not (csDestroying in ComponentState) and CanFinishEditing then
    FDataBinding.Flush;
  FBoundFocus := False;
  if (FDataBinding <> nil) and not FDataBinding.Pending then
    FDataBinding.Refresh(Self);
  FIMEComposing := False;
  FIMEKeys      := [];
  FPendingHighSurrogate := 0;
  FTypingGroup  := False;
  FBlink.Enabled := False;
  FCaretVisible := False;
  FDragging     := False;
  FAutoSelectClick := False;
  FDragTimer.Enabled := False;
  MouseCapture  := False;
  Invalidate;
  inherited DoExit;
end;


procedure TModernEdit.CreateDataBinding;
begin
  FDataBinding := TModernFieldBinding.Create(Self, @BoundDataChange, @BoundUpdateData);
  UpdateBoundReadOnly;
end;

procedure TModernEdit.DestroyDataBinding;
begin
  FreeAndNil(FDataBinding);
end;

function TModernEdit.GetBoundField: TField;
begin
  if FDataBinding = nil then
    Exit(nil);
  Result := FDataBinding.Field;
end;

function TModernEdit.GetBoundDataSource: TDataSource;
begin
  Result := FDataBinding.DataSource;
end;

function TModernEdit.GetBoundDataField: string;
begin
  Result := FDataBinding.FieldName;
end;

procedure TModernEdit.SetBoundDataSource(Value: TDataSource);
begin
  FDataBinding.BindSource(Value);
end;

procedure TModernEdit.SetBoundDataField(const Value: string);
begin
  FDataBinding.FieldName := Value;
end;

function TModernEdit.GetBoundReadOnly: Boolean;
begin
  Result := (FDataBinding <> nil) and FDataBinding.ReadOnly;
end;

procedure TModernEdit.SetBoundReadOnly(Value: Boolean);
begin
  if FDataBinding.ReadOnly <> Value then
  begin
    FDataBinding.ReadOnly := Value;
    FDataBinding.Reset;
  end;
end;

procedure TModernEdit.UpdateBoundReadOnly;
begin
  if FDataBinding <> nil then
    SetReadOnly(BoundTextReadOnly or not CanWriteBoundField);
end;

function TModernEdit.BoundTextReadOnly: Boolean;
begin
  Result := False;
end;

function TModernEdit.CanWriteBoundField: Boolean;
begin
  Result := FDataBinding.CanWrite and (FDataBinding.Field.FieldKind = fkData);
end;

procedure TModernEdit.LoadBoundField;
var
  BoundField: TField;
begin
  BoundField := GetBoundField;
  if BoundField = nil then
    Text := ''
  else if BoundFocus and CanWriteBoundField then
    Text := BoundField.Text
  else
    Text := BoundField.DisplayText;
end;

procedure TModernEdit.StoreBoundField(AField: TField; const Value: string);
begin
  AField.Text := Value;
end;

procedure TModernEdit.SetInteractiveText(const Value: string);
begin
  if FDataBinding = nil then
    Text := Value
  else if CanWriteBoundField and FDataBinding.BeginChange then
    Text := Value;
end;

procedure TModernEdit.BoundDataChange(Sender: TObject);
begin
  UpdateBoundReadOnly;
  ClearUndo;
  ClearValidation;
  Modified := False;
  LoadBoundField;
end;

procedure TModernEdit.BoundUpdateData(Sender: TObject);
var
  Link: TModernFieldBinding;
  BoundField: TField;
  Revision: QWord;
  Value: string;
begin
  Link := FDataBinding;
  BoundField := Link.Field;
  Revision := Link.Revision;
  Link.CheckTarget(BoundField, Revision);
  if not TryValidate(Value) then
    DatabaseError(ValidationMessage);
  Link.CheckTarget(BoundField, Revision);
  StoreBoundField(BoundField, Value);
  Modified := False;
end;

procedure TModernEdit.CMGetDataLink(var Message: TLMessage);
begin
  Message.Result := PtrInt(FDataBinding);
end;

function TModernEdit.ExecuteAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited ExecuteAction(AAction) or
    ((FDataBinding <> nil) and FDataBinding.ExecuteAction(AAction));
end;

function TModernEdit.UpdateAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited UpdateAction(AAction) or
    ((FDataBinding <> nil) and FDataBinding.UpdateAction(AAction));
end;

end.
