unit ModernTreeView;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Controls, Graphics, ImgList, StdCtrls, Forms,
  LCLType, LMessages, ModernThemeManager, ModernScrollBar;

type
  TModernTreeView = class;
  TModernTreeNodes = class;
  TModernTreeNode = class;
  TModernTreeNodeClass = class of TModernTreeNode;

  TModernTreeItemDensity = (mtidNormal, mtidCompact);

  TModernTreeExpandSignType = (
    mtesAngleBracket,
    mtesArrow,
    mtesArrowFill,
    mtesPlusMinus
  );

  TModernTreeMultiSelectFlag = (
    mtmsControlSelect,
    mtmsShiftSelect,
    mtmsSiblingOnly,
    mtmsVisibleOnly
  );
  TModernTreeMultiSelectStyle = set of TModernTreeMultiSelectFlag;

  TModernTreeViewOption = (
    mtvoAutoItemHeight,
    mtvoAutoInsertMark,
    mtvoEmptySpaceUnselect,
    mtvoKeepCollapsedNodes,
    mtvoNoDoubleClickExpand,
    mtvoRightClickSelect,
    mtvoShowButtons,
    mtvoShowCheckBoxes,
    mtvoShowLines,
    mtvoShowRoot,
    mtvoShowSeparators,
    mtvoToolTips
  );
  TModernTreeViewOptions = set of TModernTreeViewOption;

  TModernTreeSortType = (mtstNone, mtstData, mtstText, mtstBoth);

  TModernTreeAddMode = (mtaAddFirst, mtaAdd, mtaInsert);

  TModernTreeAttachMode = (
    mtaAttachAdd,
    mtaAttachAddFirst,
    mtaAttachAddChild,
    mtaAttachAddChildFirst,
    mtaAttachInsert
  );

  TModernTreeInsertMarkType = (mtimNone, mtimAbove, mtimBelow, mtimOn);

  TModernTreeHitTest = (
    mthtAbove,
    mthtBelow,
    mthtNowhere,
    mthtOnItem,
    mthtOnButton,
    mthtOnIcon,
    mthtOnStateIcon,
    mthtOnCheckBox,
    mthtOnIndent,
    mthtOnLabel,
    mthtOnRight,
    mthtToLeft,
    mthtToRight
  );
  TModernTreeHitTests = set of TModernTreeHitTest;

  TModernTreeDrawState = (
    mtdsSelected,
    mtdsFocused,
    mtdsHot,
    mtdsDisabled,
    mtdsChecked,
    mtdsGrayed,
    mtdsExpanded
  );
  TModernTreeDrawStates = set of TModernTreeDrawState;

  TModernTreeDrawStage = (mtdsPrePaint, mtdsPostPaint, mtdsPreErase, mtdsPostErase);

  TModernTreeNodeCompare = function(Node1, Node2: TModernTreeNode): Integer of object;

  TModernTreeNodeEvent = procedure(Sender: TObject; Node: TModernTreeNode) of object;
  TModernTreeChangingEvent = procedure(Sender: TObject; Node: TModernTreeNode;
    var AllowChange: Boolean) of object;
  TModernTreeExpandingEvent = procedure(Sender: TObject; Node: TModernTreeNode;
    var AllowExpansion: Boolean) of object;
  TModernTreeCollapsingEvent = procedure(Sender: TObject; Node: TModernTreeNode;
    var AllowCollapse: Boolean) of object;
  TModernTreeCheckChangingEvent = procedure(Sender: TObject; Node: TModernTreeNode;
    NewState: TCheckBoxState; var Allow: Boolean) of object;
  TModernTreeCreateNodeClassEvent = procedure(Sender: TModernTreeView;
    var NodeClass: TModernTreeNodeClass) of object;
  TModernTreeCompareEvent = procedure(Sender: TObject; Node1, Node2: TModernTreeNode;
    var Compare: Integer) of object;
  TModernTreeCustomDrawItemEvent = procedure(Sender: TModernTreeView;
    Node: TModernTreeNode; State: TModernTreeDrawStates;
    var DefaultDraw: Boolean) of object;
  TModernTreeAdvancedCustomDrawItemEvent = procedure(Sender: TModernTreeView;
    Node: TModernTreeNode; State: TModernTreeDrawStates; Stage: TModernTreeDrawStage;
    var PaintImages, DefaultDraw: Boolean) of object;
  TModernTreeFormatNodeTextEvent = procedure(Sender: TModernTreeView;
    Node: TModernTreeNode; State: TModernTreeDrawStates; var Text: string) of object;
  TModernTreeHintEvent = procedure(Sender: TObject; Node: TModernTreeNode;
    var HintText: string) of object;

const
  DefaultModernTreeViewOptions = [
    mtvoAutoItemHeight,
    mtvoKeepCollapsedNodes,
    mtvoShowButtons,
    mtvoShowLines,
    mtvoShowRoot,
    mtvoToolTips
  ];
  DefaultModernTreeMultiSelectStyle = [
    mtmsControlSelect,
    mtmsShiftSelect
  ];

type
  TModernTreeNode = class(TPersistent)
  private
    FOwner: TModernTreeNodes;
    FParent: TModernTreeNode;
    FChildren: TFPList;
    FText: string;
    FHint: string;
    FData: Pointer;
    FImageIndex: TImageIndex;
    FSelectedIndex: TImageIndex;
    FExpandedIndex: TImageIndex;
    FStateIndex: TImageIndex;
    FOverlayIndex: TImageIndex;
    FCheckState: TCheckBoxState;
    FShowCheckBox: Boolean;
    FEnabled: Boolean;
    FVisible: Boolean;
    FExpanded: Boolean;
    FHasChildren: Boolean;
    FDeleting: Boolean;
    FBold: Boolean;
    FTextColor: TColor;
    FBackgroundColor: TColor;
    FHeight: Integer;
    FSelected: Boolean;
    FVisibleIndex: Integer;
    FAbsoluteIndex: Integer;
    function GetCount: Integer;
    function GetItem(AIndex: Integer): TModernTreeNode;
    function GetIndex: Integer;
    function GetLevel: Integer;
    function GetAbsoluteIndex: Integer;
    function GetTreeView: TModernTreeView;
    function GetHasChildren: Boolean;
    function GetChecked: Boolean;
    function GetSelected: Boolean;
    function GetMultiSelected: Boolean;
    function GetIsVisible: Boolean;
    function GetIsFullHeightVisible: Boolean;
    procedure SetText(const AValue: string);
    procedure SetHint(const AValue: string);
    procedure SetImageIndex(AValue: TImageIndex);
    procedure SetSelectedIndex(AValue: TImageIndex);
    procedure SetExpandedIndex(AValue: TImageIndex);
    procedure SetStateIndex(AValue: TImageIndex);
    procedure SetOverlayIndex(AValue: TImageIndex);
    procedure SetHasChildren(AValue: Boolean);
    procedure SetExpanded(AValue: Boolean);
    procedure SetChecked(AValue: Boolean);
    procedure SetCheckState(AValue: TCheckBoxState);
    procedure SetShowCheckBox(AValue: Boolean);
    procedure SetEnabled(AValue: Boolean);
    procedure SetVisible(AValue: Boolean);
    procedure SetBold(AValue: Boolean);
    procedure SetTextColor(AValue: TColor);
    procedure SetBackgroundColor(AValue: TColor);
    procedure SetHeight(AValue: Integer);
    procedure SetSelected(AValue: Boolean);
    procedure SetMultiSelected(AValue: Boolean);
    procedure InternalInsertChild(AIndex: Integer; ANode: TModernTreeNode);
    procedure InternalRemoveChild(ANode: TModernTreeNode);
    function IsEffectivelyEnabled: Boolean;
  protected
    procedure Changed(LayoutAffected: Boolean);
    function GetOwner: TPersistent; override;
  public
    constructor Create(AnOwner: TModernTreeNodes); virtual;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    function GetFirstChild: TModernTreeNode;
    function GetLastChild: TModernTreeNode;
    function GetLastSubChild: TModernTreeNode;
    function GetNextChild(AValue: TModernTreeNode): TModernTreeNode;
    function GetPrevChild(AValue: TModernTreeNode): TModernTreeNode;
    function GetNextSibling: TModernTreeNode;
    function GetPrevSibling: TModernTreeNode;
    function GetNextVisibleSibling: TModernTreeNode;
    function GetPrevVisibleSibling: TModernTreeNode;
    function GetNext: TModernTreeNode;
    function GetPrev: TModernTreeNode;
    function GetNextVisible: TModernTreeNode;
    function GetPrevVisible: TModernTreeNode;
    function GetNextExpanded: TModernTreeNode;
    function GetPrevExpanded: TModernTreeNode;
    function HasAsParent(AValue: TModernTreeNode): Boolean;
    function IndexOf(AValue: TModernTreeNode): Integer;
    procedure Expand(Recurse: Boolean = False);
    procedure Collapse(Recurse: Boolean = False);
    procedure ExpandParents;
    procedure MakeVisible;
    procedure Delete;
    procedure DeleteChildren;
    procedure MoveTo(Destination: TModernTreeNode; Mode: TModernTreeAttachMode); virtual;
    function AlphaSort: Boolean;
    function CustomSort(SortProc: TModernTreeNodeCompare): Boolean;
    function GetTextPath(const Separator: string = '/'): string;
    function DisplayRect(TextOnly: Boolean): TRect;
    function DisplayExpandSignRect: TRect;
    function DisplayCheckBoxRect: TRect;
    function DisplayIconRect: TRect;
    function DisplayStateIconRect: TRect;
    function DisplayTextRect: TRect;
    property Owner: TModernTreeNodes read FOwner;
    property TreeView: TModernTreeView read GetTreeView;
    property Parent: TModernTreeNode read FParent;
    property Count: Integer read GetCount;
    property Items[AIndex: Integer]: TModernTreeNode read GetItem; default;
    property Index: Integer read GetIndex;
    property Level: Integer read GetLevel;
    property AbsoluteIndex: Integer read GetAbsoluteIndex;
    property Deleting: Boolean read FDeleting;
    property Text: string read FText write SetText;
    property Hint: string read FHint write SetHint;
    property Data: Pointer read FData write FData;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property SelectedIndex: TImageIndex read FSelectedIndex write SetSelectedIndex default -1;
    property ExpandedIndex: TImageIndex read FExpandedIndex write SetExpandedIndex default -1;
    property StateIndex: TImageIndex read FStateIndex write SetStateIndex default -1;
    property OverlayIndex: TImageIndex read FOverlayIndex write SetOverlayIndex default -1;
    property HasChildren: Boolean read GetHasChildren write SetHasChildren;
    property Expanded: Boolean read FExpanded write SetExpanded;
    property Checked: Boolean read GetChecked write SetChecked;
    property CheckState: TCheckBoxState read FCheckState write SetCheckState;
    property ShowCheckBox: Boolean read FShowCheckBox write SetShowCheckBox default True;
    property Enabled: Boolean read FEnabled write SetEnabled default True;
    property Visible: Boolean read FVisible write SetVisible default True;
    property Bold: Boolean read FBold write SetBold default False;
    property TextColor: TColor read FTextColor write SetTextColor default clDefault;
    property BackgroundColor: TColor read FBackgroundColor write SetBackgroundColor default clDefault;
    property Height: Integer read FHeight write SetHeight default 0;
    property Selected: Boolean read GetSelected write SetSelected;
    property MultiSelected: Boolean read GetMultiSelected write SetMultiSelected;
    property IsVisible: Boolean read GetIsVisible;
    property IsFullHeightVisible: Boolean read GetIsFullHeightVisible;
  end;

  TModernTreeNodes = class(TPersistent)
  private
    FOwner: TModernTreeView;
    FRootNodes: TFPList;
    FAllNodes: array of TModernTreeNode;
    FAllNodesDirty: Boolean;
    FUpdateCount: Integer;
    FStructureChanged: Boolean;
    FLayoutChanged: Boolean;
    FAppearanceChanged: Boolean;
    function GetCount: Integer;
    function GetItem(AIndex: Integer): TModernTreeNode;
    function GetTopLvlCount: Integer;
    function GetTopLvlItem(AIndex: Integer): TModernTreeNode;
    procedure EnsureAllNodesCache;
    procedure MarkStructureDirty;
    procedure NotifyNodeChanged(LayoutAffected: Boolean);
    function CreateNodeInstance: TModernTreeNode;
    function InternalAddNode(Relative: TModernTreeNode; const S: string;
      Ptr: Pointer; Method: TModernTreeAttachMode): TModernTreeNode;
    procedure InternalDeleteNode(Node: TModernTreeNode; FireEvents: Boolean);
    procedure InternalDetachNode(Node: TModernTreeNode);
    procedure InternalAttachNode(Node, Destination: TModernTreeNode;
      Mode: TModernTreeAttachMode);
    procedure ReadNodeData(Stream: TStream);
    procedure WriteNodeData(Stream: TStream);
  protected
    function GetOwner: TPersistent; override;
    procedure DefineProperties(Filer: TFiler); override;
  public
    constructor Create(AnOwner: TModernTreeView);
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    procedure BeginUpdate;
    procedure EndUpdate;
    function Add(Sibling: TModernTreeNode; const S: string): TModernTreeNode;
    function AddObject(Sibling: TModernTreeNode; const S: string;
      Ptr: Pointer): TModernTreeNode;
    function AddFirst(Sibling: TModernTreeNode; const S: string): TModernTreeNode;
    function AddObjectFirst(Sibling: TModernTreeNode; const S: string;
      Ptr: Pointer): TModernTreeNode;
    function AddChild(Parent: TModernTreeNode; const S: string): TModernTreeNode;
    function AddChildObject(Parent: TModernTreeNode; const S: string;
      Ptr: Pointer): TModernTreeNode;
    function AddChildFirst(Parent: TModernTreeNode; const S: string): TModernTreeNode;
    function AddChildObjectFirst(Parent: TModernTreeNode; const S: string;
      Ptr: Pointer): TModernTreeNode;
    function Insert(Sibling: TModernTreeNode; const S: string): TModernTreeNode;
    function InsertObject(Sibling: TModernTreeNode; const S: string;
      Ptr: Pointer): TModernTreeNode;
    function InsertBehind(Sibling: TModernTreeNode; const S: string): TModernTreeNode;
    function InsertObjectBehind(Sibling: TModernTreeNode; const S: string;
      Ptr: Pointer): TModernTreeNode;
    procedure Delete(Node: TModernTreeNode);
    procedure Clear;
    function GetFirstNode: TModernTreeNode;
    function GetLastNode: TModernTreeNode;
    function GetLastSubNode: TModernTreeNode;
    function FindTopLvlNode(const NodeText: string): TModernTreeNode;
    function FindNodeWithText(const NodeText: string): TModernTreeNode;
    function FindNodeWithTextPath(const TextPath: string;
      const Separator: string = '/'): TModernTreeNode;
    function FindNodeWithData(NodeData: Pointer): TModernTreeNode;
    procedure SelectOnlyThis(Node: TModernTreeNode);
    procedure ClearMultiSelection(ClearSelected: Boolean = False);
    procedure GetSelections(AList: TFPList);
    procedure LoadFromFile(const FileName: string);
    procedure LoadFromStream(Stream: TStream);
    procedure SaveToFile(const FileName: string);
    procedure SaveToStream(Stream: TStream);
    property Owner: TModernTreeView read FOwner;
    property Count: Integer read GetCount;
    property TopLvlCount: Integer read GetTopLvlCount;
    property TopLvlItems[AIndex: Integer]: TModernTreeNode read GetTopLvlItem;
    property Item[AIndex: Integer]: TModernTreeNode read GetItem; default;
  end;

  TModernTreeRowMetrics = record
    RowRect: TRect;
    HighlightRect: TRect;
    ExpandSignRect: TRect;
    CheckBoxRect: TRect;
    StateIconRect: TRect;
    IconRect: TRect;
    TextRect: TRect;
    ContentWidth: Integer;
    HasButton: Boolean;
    HasCheckBox: Boolean;
    HasStateIcon: Boolean;
    HasIcon: Boolean;
  end;

  TModernTreeView = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FItems: TModernTreeNodes;
    FBorder: TPen;
    FRoundedCorners: Boolean;
    FCornerRadius: Integer;
    FItemCornerRadius: Integer;
    FRowSelect: Boolean;
    FShowFocusRect: Boolean;
    FImages: TCustomImageList;
    FImagesWidth: Integer;
    FImagesLink: TChangeLink;
    FStateImages: TCustomImageList;
    FStateImagesWidth: Integer;
    FStateImagesLink: TChangeLink;
    FAutoExpand: Boolean;
    FItemDensity: TModernTreeItemDensity;
    FDefaultItemHeight: Integer;
    FDisabledFontColor: TColor;
    FExpandSignColor: TColor;
    FExpandSignSize: Integer;
    FExpandSignType: TModernTreeExpandSignType;
    FHideSelection: Boolean;
    FHotTrack: Boolean;
    FHotTrackColor: TColor;
    FIndent: Integer;
    FMultiSelect: Boolean;
    FMultiSelectStyle: TModernTreeMultiSelectStyle;
    FOptions: TModernTreeViewOptions;
    FScrollBars: TScrollStyle;
    FSeparatorColor: TColor;
    FSelectionColor: TColor;
    FSelectionFontColor: TColor;
    FSelectionFontColorUsed: Boolean;
    FSortType: TModernTreeSortType;
    FTreeLineColor: TColor;
    FTreeLinePenStyle: TPenStyle;
    FAllowGrayed: Boolean;
    FCheckBoxSize: Integer;
    FCheckBoxCornerRadius: Integer;
    FCheckBoxColor: TColor;
    FCheckBoxBorderColor: TColor;
    FCheckBoxCheckedColor: TColor;
    FCheckBoxMarkColor: TColor;

    FVScroll: TModernScrollBar;
    FHScroll: TModernScrollBar;
    FVScrollNeeded: Boolean;
    FHScrollNeeded: Boolean;
    FUpdatingScroll: Boolean;
    FScrolledTop: Integer;
    FScrolledLeft: Integer;

    FVisibleNodes: array of TModernTreeNode;
    FRowTops: array of Int64;
    FContentWidth: Integer;
    FBaseRowHeight: Integer;
    FLayoutDirty: Boolean;

    FSelected: TModernTreeNode;
    FAnchorNode: TModernTreeNode;
    FSelections: TFPList;
    FHotNode: TModernTreeNode;
    FHotOnButton: Boolean;
    FInsertMarkNode: TModernTreeNode;
    FInsertMarkType: TModernTreeInsertMarkType;
    FLastMouseDownHits: TModernTreeHitTests;
    FChangingSelection: Boolean;
    FChangingCheck, FReadOnly: Boolean;
    FSearch: string;
    FSearchTick: QWord;

    FOnChanging: TModernTreeChangingEvent;
    FOnChange: TModernTreeNodeEvent;
    FOnSelectionChanged: TNotifyEvent;
    FOnExpanding: TModernTreeExpandingEvent;
    FOnExpanded: TModernTreeNodeEvent;
    FOnCollapsing: TModernTreeCollapsingEvent;
    FOnCollapsed: TModernTreeNodeEvent;
    FOnCheckChanging: TModernTreeCheckChangingEvent;
    FOnNodeCheck: TModernTreeNodeEvent;
    FOnDeletion: TModernTreeNodeEvent;
    FOnAddition: TModernTreeNodeEvent;
    FOnCreateNodeClass: TModernTreeCreateNodeClassEvent;
    FOnCompare: TModernTreeCompareEvent;
    FOnGetImageIndex: TModernTreeNodeEvent;
    FOnGetSelectedIndex: TModernTreeNodeEvent;
    FOnFormatNodeText: TModernTreeFormatNodeTextEvent;
    FOnCustomDrawItem: TModernTreeCustomDrawItemEvent;
    FOnAdvancedCustomDrawItem: TModernTreeAdvancedCustomDrawItemEvent;
    FOnHint: TModernTreeHintEvent;

    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure ThemeChanged(Sender: TObject);
    procedure BorderChanged(Sender: TObject);
    procedure ImagesChanged(Sender: TObject);
    procedure VScrollChanged(Sender: TObject);
    procedure HScrollChanged(Sender: TObject);
    {$IFDEF LCLCocoa}
    procedure RepaintAfterScrollBarHide(Data: PtrInt);
    {$ENDIF}
    procedure SetScrollBarVisible(Bar: TModernScrollBar; AVisible: Boolean);

    procedure SetBorder(AValue: TPen);
    procedure SetRoundedCorners(AValue: Boolean);
    procedure SetCornerRadius(AValue: Integer);
    procedure SetItemCornerRadius(AValue: Integer);
    procedure SetRowSelect(AValue: Boolean);
    procedure SetShowFocusRect(AValue: Boolean);
    procedure SetImages(AValue: TCustomImageList);
    procedure SetImagesWidth(AValue: Integer);
    procedure SetStateImages(AValue: TCustomImageList);
    procedure SetStateImagesWidth(AValue: Integer);
    procedure SetAutoExpand(AValue: Boolean);
    procedure SetItemDensity(AValue: TModernTreeItemDensity);
    procedure SetDefaultItemHeight(AValue: Integer);
    procedure SetDisabledFontColor(AValue: TColor);
    procedure SetExpandSignColor(AValue: TColor);
    procedure SetExpandSignSize(AValue: Integer);
    procedure SetExpandSignType(AValue: TModernTreeExpandSignType);
    procedure SetHideSelection(AValue: Boolean);
    procedure SetHotTrack(AValue: Boolean);
    procedure SetHotTrackColor(AValue: TColor);
    procedure SetIndent(AValue: Integer);
    procedure SetItems(AValue: TModernTreeNodes);
    procedure SetMultiSelect(AValue: Boolean);
    procedure SetMultiSelectStyle(AValue: TModernTreeMultiSelectStyle);
    procedure SetOptions(AValue: TModernTreeViewOptions);
    procedure SetScrollBars(AValue: TScrollStyle);
    procedure SetSeparatorColor(AValue: TColor);
    procedure SetSelectionColor(AValue: TColor);
    procedure SetSelectionFontColor(AValue: TColor);
    procedure SetSelectionFontColorUsed(AValue: Boolean);
    procedure SetSortType(AValue: TModernTreeSortType);
    procedure SetTreeLineColor(AValue: TColor);
    procedure SetTreeLinePenStyle(AValue: TPenStyle);
    procedure SetCheckBoxSize(AValue: Integer);
    procedure SetCheckBoxCornerRadius(AValue: Integer);
    function GetCheckBoxAppearanceColor(AIndex: Integer): TColor;
    procedure SetCheckBoxAppearanceColor(AIndex: Integer; AValue: TColor);

    function GetSelected: TModernTreeNode;
    procedure SetSelected(AValue: TModernTreeNode);
    function GetSelectionCount: Integer;
    function GetSelection(AIndex: Integer): TModernTreeNode;
    function GetTopItem: TModernTreeNode;
    procedure SetTopItem(AValue: TModernTreeNode);
    procedure SetScrolledTop(AValue: Integer);
    procedure SetScrolledLeft(AValue: Integer);
    function GetVisibleRowCount: Integer;

    function OuterViewport: TRect;
    function ContentViewport: TRect;
    function EffectiveCornerRadius: Integer;
    function EffectiveBaseRowHeight: Integer;
    function EffectiveNodeHeight(Node: TModernTreeNode): Integer;
    function EffectiveIndent: Integer;
    function EffectiveExpandSignBoxSize: Integer;
    function EffectiveCheckBoxSize: Integer;
    function ResolveImageSize(List: TCustomImageList; LogicalWidth: Integer): TSize;
    function MeasureNodeTextWidth(Node: TModernTreeNode): Integer;
    function MeasureNodeContentWidth(Node: TModernTreeNode): Integer;
    procedure RebuildLayout;
    procedure EnsureLayout;
    procedure UpdateScrollBars;
    function RowIndexAtY(Y: Integer): Integer;
    function ComputeNodeMetrics(Node: TModernTreeNode; RowIndex: Integer;
      out Metrics: TModernTreeRowMetrics): Boolean;
    function ComputeNodeDrawStates(Node: TModernTreeNode): TModernTreeDrawStates;

    procedure ClearNodeReferences(Node: TModernTreeNode);
    procedure InternalSelectNode(Node: TModernTreeNode; Shift: TShiftState;
      FromUser: Boolean);
    procedure InternalSetNodeSelectedFlag(Node: TModernTreeNode; AValue: Boolean);
    procedure InternalApplyAutoExpand(Node: TModernTreeNode);
    function NextCheckState(ACurrent: TCheckBoxState): TCheckBoxState;
    procedure ToggleNodeCheckByUser(Node: TModernTreeNode);
    function ToggleNodeExpandByUser(Node: TModernTreeNode; Recurse: Boolean = False): Boolean;
    procedure SortChildList(List: TFPList; SortProc: TModernTreeNodeCompare;
      Recurse: Boolean);
    function DefaultCompareNodes(Node1, Node2: TModernTreeNode): Integer;

    procedure PaintNodes;
    procedure PaintTreeLines(Node: TModernTreeNode; const Metrics: TModernTreeRowMetrics;
      LineColor: TColor; RightToLeft: Boolean);
    procedure PaintExpandSign(Node: TModernTreeNode; const SignRect: TRect;
      SignColor, Backdrop: TColor; RightToLeft: Boolean);
    procedure PaintNodeCheckBox(Node: TModernTreeNode; const BoxRect: TRect;
      RowSelected: Boolean; Palette: TModernTheme);
    procedure PaintInsertMark;
    procedure UpdateHotState(X, Y: Integer);
    procedure SetHotNode(ANode: TModernTreeNode; OnButton: Boolean);
  protected
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
    procedure CMHintShow(var Message: TCMHintShow); message CM_HINTSHOW;
    procedure CMBiDiModeChanged(var Message: TLMessage); message CM_BIDIMODECHANGED;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure SetColor(AValue: TColor); override;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure Resize; override;
    procedure FontChanged(Sender: TObject); override;
    procedure EnabledChanged; override;
    procedure ChangeScale(Multiplier, Divider: Integer); override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Paint; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure DblClick; override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint): Boolean; override;
    function DoMouseWheelHorz(Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint): Boolean; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;

    function ActivePalette: TModernTheme;
    procedure InvalidateLayout;
    function CreateNode: TModernTreeNode; virtual;
    function CanChange(Node: TModernTreeNode): Boolean; virtual;
    procedure Change(Node: TModernTreeNode); virtual;
    procedure DoSelectionChanged; virtual;
    function CanExpand(Node: TModernTreeNode): Boolean; virtual;
    procedure Expand(Node: TModernTreeNode); virtual;
    function CanCollapse(Node: TModernTreeNode): Boolean; virtual;
    procedure Collapse(Node: TModernTreeNode); virtual;
    function CanCheck(Node: TModernTreeNode; NewState: TCheckBoxState): Boolean; virtual;
    procedure DoNodeCheck(Node: TModernTreeNode); virtual;
    procedure Delete(Node: TModernTreeNode); virtual;
    procedure Added(Node: TModernTreeNode); virtual;
    function CompareNodes(Node1, Node2: TModernTreeNode): Integer; virtual;
    procedure GetNodeImageIndex(Node: TModernTreeNode); virtual;
    procedure GetNodeSelectedIndex(Node: TModernTreeNode); virtual;
    function DoCustomDrawItem(Node: TModernTreeNode; State: TModernTreeDrawStates): Boolean; virtual;
    function DoAdvancedCustomDrawItem(Node: TModernTreeNode; State: TModernTreeDrawStates;
      Stage: TModernTreeDrawStage; var PaintImages: Boolean): Boolean; virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure DragDrop(Source: TObject; X, Y: Integer); override;
    procedure BeginUpdate;
    procedure EndUpdate;
    function GetNodeAt(X, Y: Integer): TModernTreeNode;
    function GetHitTestInfoAt(X, Y: Integer): TModernTreeHitTests;
    procedure FullExpand;
    procedure FullCollapse;
    function AlphaSort: Boolean;
    function CustomSort(SortProc: TModernTreeNodeCompare): Boolean;
    procedure ClearSelection(KeepPrimary: Boolean = False);
    procedure Select(Node: TModernTreeNode; ShiftState: TShiftState = []); overload;
    procedure Select(const Nodes: array of TModernTreeNode); overload;
    function SelectNodeByText(const AText: string): Boolean;
    procedure EnsureNodeVisible(Node: TModernTreeNode);
    procedure SetInsertMark(Node: TModernTreeNode;
      MarkType: TModernTreeInsertMarkType = mtimBelow);
    procedure SetInsertMarkAt(X, Y: Integer);
    function GetNodeDisplayRect(Node: TModernTreeNode; TextOnly: Boolean): TRect;
    property Canvas;
    property Selected: TModernTreeNode read GetSelected write SetSelected;
    property SelectionCount: Integer read GetSelectionCount;
    property Selections[AIndex: Integer]: TModernTreeNode read GetSelection;
    property TopItem: TModernTreeNode read GetTopItem write SetTopItem;
    property ScrolledTop: Integer read FScrolledTop write SetScrolledTop;
    property ScrolledLeft: Integer read FScrolledLeft write SetScrolledLeft;
    property VisibleRowCount: Integer read GetVisibleRowCount;
    property HotNode: TModernTreeNode read FHotNode;
    property InsertMarkNode: TModernTreeNode read FInsertMarkNode;
    property InsertMarkType: TModernTreeInsertMarkType read FInsertMarkType;
  published
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Align;
    property Anchors;
    property BorderSpacing;
    property Constraints;
    property Color default clWindow;
    property Font;
    property ParentColor default False;
    property ParentFont;
    property BidiMode;
    property ParentBidiMode;
    property Enabled;
    property ReadOnly: Boolean read FReadOnly write FReadOnly default False;
    property Visible;
    property TabOrder;
    property TabStop default True;
    property PopupMenu;
    property Hint;
    property ShowHint;
    property ParentShowHint;
    property DragKind;
    property DragCursor;
    property DragMode;

    property Border: TPen read FBorder write SetBorder;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property ItemCornerRadius: Integer read FItemCornerRadius write SetItemCornerRadius default 4;
    property RowSelect: Boolean read FRowSelect write SetRowSelect default True;
    property ShowFocusRect: Boolean read FShowFocusRect write SetShowFocusRect default True;

    property Images: TCustomImageList read FImages write SetImages;
    property ImagesWidth: Integer read FImagesWidth write SetImagesWidth default 0;
    property StateImages: TCustomImageList read FStateImages write SetStateImages;
    property StateImagesWidth: Integer read FStateImagesWidth write SetStateImagesWidth default 0;

    property AutoExpand: Boolean read FAutoExpand write SetAutoExpand default False;
    property ItemDensity: TModernTreeItemDensity read FItemDensity write SetItemDensity default mtidNormal;
    property DefaultItemHeight: Integer read FDefaultItemHeight write SetDefaultItemHeight default 28;
    property DisabledFontColor: TColor read FDisabledFontColor write SetDisabledFontColor default clGrayText;
    property ExpandSignColor: TColor read FExpandSignColor write SetExpandSignColor default clBtnShadow;
    property ExpandSignSize: Integer read FExpandSignSize write SetExpandSignSize default 12;
    property ExpandSignType: TModernTreeExpandSignType read FExpandSignType
      write SetExpandSignType default mtesAngleBracket;
    property HideSelection: Boolean read FHideSelection write SetHideSelection default True;
    property HotTrack: Boolean read FHotTrack write SetHotTrack default True;
    property HotTrackColor: TColor read FHotTrackColor write SetHotTrackColor default clDefault;
    property Indent: Integer read FIndent write SetIndent default 20;
    property Items: TModernTreeNodes read FItems write SetItems;
    property MultiSelect: Boolean read FMultiSelect write SetMultiSelect default False;
    property MultiSelectStyle: TModernTreeMultiSelectStyle read FMultiSelectStyle
      write SetMultiSelectStyle default DefaultModernTreeMultiSelectStyle;
    property Options: TModernTreeViewOptions read FOptions write SetOptions
      default DefaultModernTreeViewOptions;
    property ScrollBars: TScrollStyle read FScrollBars write SetScrollBars default ssAutoBoth;
    property SeparatorColor: TColor read FSeparatorColor write SetSeparatorColor default clBtnFace;
    property SelectionColor: TColor read FSelectionColor write SetSelectionColor default clHighlight;
    property SelectionFontColor: TColor read FSelectionFontColor write SetSelectionFontColor default clHighlightText;
    property SelectionFontColorUsed: Boolean read FSelectionFontColorUsed
      write SetSelectionFontColorUsed default True;
    property SortType: TModernTreeSortType read FSortType write SetSortType default mtstNone;
    property TreeLineColor: TColor read FTreeLineColor write SetTreeLineColor default clBtnShadow;
    property TreeLinePenStyle: TPenStyle read FTreeLinePenStyle write SetTreeLinePenStyle default psDot;

    property AllowGrayed: Boolean read FAllowGrayed write FAllowGrayed default False;
    property CheckBoxSize: Integer read FCheckBoxSize write SetCheckBoxSize default 16;
    property CheckBoxCornerRadius: Integer read FCheckBoxCornerRadius write SetCheckBoxCornerRadius default 4;
    property CheckBoxColor: TColor index 0 read GetCheckBoxAppearanceColor
      write SetCheckBoxAppearanceColor default clWindow;
    property CheckBoxBorderColor: TColor index 1 read GetCheckBoxAppearanceColor
      write SetCheckBoxAppearanceColor default clBtnShadow;
    property CheckBoxCheckedColor: TColor index 2 read GetCheckBoxAppearanceColor
      write SetCheckBoxAppearanceColor default clHighlight;
    property CheckBoxMarkColor: TColor index 3 read GetCheckBoxAppearanceColor
      write SetCheckBoxAppearanceColor default clHighlightText;

    property OnChanging: TModernTreeChangingEvent read FOnChanging write FOnChanging;
    property OnChange: TModernTreeNodeEvent read FOnChange write FOnChange;
    property OnSelectionChanged: TNotifyEvent read FOnSelectionChanged write FOnSelectionChanged;
    property OnExpanding: TModernTreeExpandingEvent read FOnExpanding write FOnExpanding;
    property OnExpanded: TModernTreeNodeEvent read FOnExpanded write FOnExpanded;
    property OnCollapsing: TModernTreeCollapsingEvent read FOnCollapsing write FOnCollapsing;
    property OnCollapsed: TModernTreeNodeEvent read FOnCollapsed write FOnCollapsed;
    property OnCheckChanging: TModernTreeCheckChangingEvent read FOnCheckChanging write FOnCheckChanging;
    property OnNodeCheck: TModernTreeNodeEvent read FOnNodeCheck write FOnNodeCheck;
    property OnDeletion: TModernTreeNodeEvent read FOnDeletion write FOnDeletion;
    property OnAddition: TModernTreeNodeEvent read FOnAddition write FOnAddition;
    property OnCreateNodeClass: TModernTreeCreateNodeClassEvent read FOnCreateNodeClass
      write FOnCreateNodeClass;
    property OnCompare: TModernTreeCompareEvent read FOnCompare write FOnCompare;
    property OnGetImageIndex: TModernTreeNodeEvent read FOnGetImageIndex write FOnGetImageIndex;
    property OnGetSelectedIndex: TModernTreeNodeEvent read FOnGetSelectedIndex write FOnGetSelectedIndex;
    property OnFormatNodeText: TModernTreeFormatNodeTextEvent read FOnFormatNodeText
      write FOnFormatNodeText;
    property OnCustomDrawItem: TModernTreeCustomDrawItemEvent read FOnCustomDrawItem
      write FOnCustomDrawItem;
    property OnAdvancedCustomDrawItem: TModernTreeAdvancedCustomDrawItemEvent
      read FOnAdvancedCustomDrawItem write FOnAdvancedCustomDrawItem;
    property OnHint: TModernTreeHintEvent read FOnHint write FOnHint;

    property OnClick;
    property OnDblClick;
    property OnKeyDown;
    property OnKeyUp;
    property OnKeyPress;
    property OnUTF8KeyPress;
    property OnEnter;
    property OnExit;
    property OnShowHint;
    property OnMouseDown;
    property OnMouseUp;
    property OnMouseMove;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnContextPopup;
    property OnResize;
    property OnChangeBounds;
    property OnDragDrop;
    property OnDragOver;
    property OnStartDrag;
    property OnEndDrag;
  end;

implementation

uses
  Math, RTLConsts, LazUTF8, LCLIntf, ModernButton, ModernCheckBox, ModernScrollBox;

const
  NodeStreamVersion = 1;
  NodeFlagExpanded     = 1 shl 0;
  NodeFlagHasChildren  = 1 shl 1;
  NodeFlagEnabled      = 1 shl 2;
  NodeFlagVisible      = 1 shl 3;
  NodeFlagShowCheckBox = 1 shl 4;
  NodeFlagBold         = 1 shl 5;

type
  TModernTreeScrollBar = class(TModernScrollBar)
  protected
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint): Boolean; override;
    function DoMouseWheelHorz(Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint): Boolean; override;
  end;

function TModernTreeScrollBar.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
var
  Tree: TModernTreeView;
begin
  Tree := TModernTreeView(Owner);
  Result := Tree.DoMouseWheel(Shift, WheelDelta, ClientToParent(MousePos, Tree));
end;

function TModernTreeScrollBar.DoMouseWheelHorz(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
var
  Tree: TModernTreeView;
begin
  Tree := TModernTreeView(Owner);
  Result := Tree.DoMouseWheelHorz(Shift, WheelDelta, ClientToParent(MousePos, Tree));
end;

{ Stream helper routines }

procedure WriteStreamInt32(Stream: TStream; AValue: LongInt);
var
  V: LongInt;
begin
  V := NtoLE(AValue);
  Stream.WriteBuffer(V, SizeOf(V));
end;

function ReadStreamInt32(Stream: TStream): LongInt;
var
  V: LongInt;
begin
  Stream.ReadBuffer(V, SizeOf(V));
  Result := LEtoN(V);
end;

procedure WriteStreamString(Stream: TStream; const S: string);
var
  Len: LongInt;
begin
  Len := Length(S);
  WriteStreamInt32(Stream, Len);
  if Len > 0 then
    Stream.WriteBuffer(S[1], Len);
end;

function ReadStreamString(Stream: TStream): string;
var
  Len: LongInt;
begin
  Len := ReadStreamInt32(Stream);
  if Len < 0 then
    raise EReadError.Create('Invalid tree node string length');
  SetLength(Result, Len);
  if Len > 0 then
    Stream.ReadBuffer(Result[1], Len);
end;

{ TModernTreeNode }

constructor TModernTreeNode.Create(AnOwner: TModernTreeNodes);
begin
  inherited Create;
  FOwner := AnOwner;
  FChildren := TFPList.Create;
  FImageIndex := -1;
  FSelectedIndex := -1;
  FExpandedIndex := -1;
  FStateIndex := -1;
  FOverlayIndex := -1;
  FCheckState := cbUnchecked;
  FShowCheckBox := True;
  FEnabled := True;
  FVisible := True;
  FTextColor := clDefault;
  FBackgroundColor := clDefault;
  FVisibleIndex := -1;
  FAbsoluteIndex := -1;
end;

destructor TModernTreeNode.Destroy;
var
  I: Integer;
  Child: TModernTreeNode;
begin
  FDeleting := True;
  if FChildren <> nil then
  begin
    for I := FChildren.Count - 1 downto 0 do
    begin
      Child := TModernTreeNode(FChildren[I]);
      FChildren.Delete(I);
      Child.FParent := nil;
      Child.Free;
    end;
    FreeAndNil(FChildren);
  end;
  inherited Destroy;
end;

function TModernTreeNode.GetOwner: TPersistent;
begin
  Result := FOwner;
end;

function TModernTreeNode.GetTreeView: TModernTreeView;
begin
  if FOwner <> nil then
    Result := FOwner.Owner
  else
    Result := nil;
end;

function TModernTreeNode.GetCount: Integer;
begin
  if FChildren <> nil then
    Result := FChildren.Count
  else
    Result := 0;
end;

function TModernTreeNode.GetItem(AIndex: Integer): TModernTreeNode;
begin
  if (AIndex < 0) or (AIndex >= Count) then
    raise EListError.CreateFmt(SListIndexError, [AIndex]);
  Result := TModernTreeNode(FChildren[AIndex]);
end;

function TModernTreeNode.GetIndex: Integer;
begin
  if FParent <> nil then
    Result := FParent.FChildren.IndexOf(Self)
  else if FOwner <> nil then
    Result := FOwner.FRootNodes.IndexOf(Self)
  else
    Result := -1;
end;

function TModernTreeNode.GetLevel: Integer;
var
  P: TModernTreeNode;
begin
  Result := 0;
  P := FParent;
  while P <> nil do
  begin
    Inc(Result);
    P := P.FParent;
  end;
end;

function TModernTreeNode.GetAbsoluteIndex: Integer;
begin
  if FOwner = nil then
    Exit(-1);
  FOwner.EnsureAllNodesCache;
  Result := FAbsoluteIndex;
end;

function TModernTreeNode.GetHasChildren: Boolean;
begin
  Result := FHasChildren or (Count > 0);
end;

function TModernTreeNode.GetChecked: Boolean;
begin
  Result := FCheckState = cbChecked;
end;

function TModernTreeNode.GetSelected: Boolean;
begin
  Result := FSelected;
end;

function TModernTreeNode.GetMultiSelected: Boolean;
begin
  Result := FSelected;
end;

function TModernTreeNode.GetIsVisible: Boolean;
var
  P: TModernTreeNode;
begin
  if not FVisible then
    Exit(False);
  P := FParent;
  while P <> nil do
  begin
    if (not P.FVisible) or (not P.FExpanded) then
      Exit(False);
    P := P.FParent;
  end;
  Result := True;
end;

function TModernTreeNode.GetIsFullHeightVisible: Boolean;
var
  TV: TModernTreeView;
  R, View: TRect;
begin
  TV := TreeView;
  if (TV = nil) or not IsVisible then
    Exit(False);
  R := DisplayRect(False);
  if IsRectEmpty(R) then
    Exit(False);
  View := TV.ContentViewport;
  Result := (R.Top >= View.Top) and (R.Bottom <= View.Bottom);
end;

function TModernTreeNode.IsEffectivelyEnabled: Boolean;
var
  TV: TModernTreeView;
begin
  TV := TreeView;
  Result := FEnabled and ((TV = nil) or TV.IsEnabled);
end;

procedure TModernTreeNode.Changed(LayoutAffected: Boolean);
begin
  if FOwner <> nil then
    FOwner.NotifyNodeChanged(LayoutAffected);
end;

procedure TModernTreeNode.SetText(const AValue: string);
var
  TV: TModernTreeView;
begin
  if FText = AValue then
    Exit;
  FText := AValue;
  TV := TreeView;
  if (TV <> nil) and (TV.SortType in [mtstText, mtstBoth]) and (FOwner <> nil) and
     (FOwner.FUpdateCount = 0) then
  begin
    if FParent <> nil then
      FParent.AlphaSort
    else
      TV.AlphaSort;
    Exit;
  end;
  Changed(True);
end;

procedure TModernTreeNode.SetHint(const AValue: string);
begin
  FHint := AValue;
end;

procedure TModernTreeNode.SetImageIndex(AValue: TImageIndex);
begin
  if FImageIndex = AValue then
    Exit;
  FImageIndex := AValue;
  Changed((GetTreeView <> nil) and (GetTreeView.ItemDensity = mtidCompact));
end;

procedure TModernTreeNode.SetSelectedIndex(AValue: TImageIndex);
begin
  if FSelectedIndex = AValue then
    Exit;
  FSelectedIndex := AValue;
  Changed((GetTreeView <> nil) and (GetTreeView.ItemDensity = mtidCompact));
end;

procedure TModernTreeNode.SetExpandedIndex(AValue: TImageIndex);
begin
  if FExpandedIndex = AValue then
    Exit;
  FExpandedIndex := AValue;
  Changed((GetTreeView <> nil) and (GetTreeView.ItemDensity = mtidCompact));
end;

procedure TModernTreeNode.SetStateIndex(AValue: TImageIndex);
begin
  if FStateIndex = AValue then
    Exit;
  FStateIndex := AValue;
  Changed(True);
end;

procedure TModernTreeNode.SetOverlayIndex(AValue: TImageIndex);
begin
  if FOverlayIndex = AValue then
    Exit;
  FOverlayIndex := AValue;
  Changed(False);
end;

procedure TModernTreeNode.SetHasChildren(AValue: Boolean);
begin
  if FHasChildren = AValue then
    Exit;
  FHasChildren := AValue;
  if not AValue and (Count = 0) then
    FExpanded := False;
  Changed(True);
end;

procedure TModernTreeNode.SetExpanded(AValue: Boolean);
begin
  if AValue then
    Expand(False)
  else
    Collapse(False);
end;

procedure TModernTreeNode.SetChecked(AValue: Boolean);
begin
  if AValue then
    SetCheckState(cbChecked)
  else
    SetCheckState(cbUnchecked);
end;

procedure TModernTreeNode.SetCheckState(AValue: TCheckBoxState);
begin
  if FCheckState = AValue then
    Exit;
  FCheckState := AValue;
  Changed(False);
end;

procedure TModernTreeNode.SetShowCheckBox(AValue: Boolean);
begin
  if FShowCheckBox = AValue then
    Exit;
  FShowCheckBox := AValue;
  Changed(True);
end;

procedure TModernTreeNode.SetEnabled(AValue: Boolean);
begin
  if FEnabled = AValue then
    Exit;
  FEnabled := AValue;
  Changed(False);
end;

procedure TModernTreeNode.SetVisible(AValue: Boolean);
begin
  if FVisible = AValue then
    Exit;
  FVisible := AValue;
  Changed(True);
end;

procedure TModernTreeNode.SetBold(AValue: Boolean);
begin
  if FBold = AValue then
    Exit;
  FBold := AValue;
  Changed(True);
end;

procedure TModernTreeNode.SetTextColor(AValue: TColor);
begin
  if FTextColor = AValue then
    Exit;
  FTextColor := AValue;
  Changed(False);
end;

procedure TModernTreeNode.SetBackgroundColor(AValue: TColor);
begin
  if FBackgroundColor = AValue then
    Exit;
  FBackgroundColor := AValue;
  Changed(False);
end;

procedure TModernTreeNode.SetHeight(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FHeight = AValue then
    Exit;
  FHeight := AValue;
  Changed(True);
end;

procedure TModernTreeNode.SetSelected(AValue: Boolean);
var
  TV: TModernTreeView;
begin
  TV := TreeView;
  if TV = nil then
  begin
    FSelected := AValue;
    Exit;
  end;
  if AValue then
    TV.Selected := Self
  else if FSelected then
  begin
    if TV.FMultiSelect then
    begin
      TV.InternalSetNodeSelectedFlag(Self, False);
      if TV.FSelected = Self then
      begin
        if TV.FSelections.Count > 0 then
          TV.FSelected := TModernTreeNode(TV.FSelections[0])
        else
          TV.FSelected := nil;
      end;
      TV.Invalidate;
      TV.Change(TV.FSelected);
      TV.DoSelectionChanged;
    end
    else
      TV.Selected := nil;
  end;
end;

procedure TModernTreeNode.SetMultiSelected(AValue: Boolean);
var
  TV: TModernTreeView;
begin
  TV := TreeView;
  if TV = nil then
  begin
    FSelected := AValue;
    Exit;
  end;
  if not TV.FMultiSelect then
  begin
    SetSelected(AValue);
    Exit;
  end;
  if FSelected = AValue then
    Exit;
  if AValue and (mtmsVisibleOnly in TV.FMultiSelectStyle) and not IsVisible then
    Exit;
  if AValue and (mtmsSiblingOnly in TV.FMultiSelectStyle) and
     (TV.FSelections.Count > 0) and
     (TModernTreeNode(TV.FSelections[0]).FParent <> FParent) then
    Exit;
  TV.InternalSetNodeSelectedFlag(Self, AValue);
  if AValue and (TV.FSelected = nil) then
    TV.FSelected := Self
  else if (not AValue) and (TV.FSelected = Self) then
  begin
    if TV.FSelections.Count > 0 then
      TV.FSelected := TModernTreeNode(TV.FSelections[0])
    else
      TV.FSelected := nil;
  end;
  TV.Invalidate;
  TV.DoSelectionChanged;
end;

procedure TModernTreeNode.InternalInsertChild(AIndex: Integer; ANode: TModernTreeNode);
begin
  ANode.FParent := Self;
  FChildren.Insert(AIndex, ANode);
end;

procedure TModernTreeNode.InternalRemoveChild(ANode: TModernTreeNode);
begin
  FChildren.Remove(ANode);
  ANode.FParent := nil;
end;

procedure TModernTreeNode.Assign(Source: TPersistent);
var
  Src: TModernTreeNode;
begin
  if Source is TModernTreeNode then
  begin
    Src := TModernTreeNode(Source);
    FText := Src.FText;
    FHint := Src.FHint;
    FData := Src.FData;
    FImageIndex := Src.FImageIndex;
    FSelectedIndex := Src.FSelectedIndex;
    FExpandedIndex := Src.FExpandedIndex;
    FStateIndex := Src.FStateIndex;
    FOverlayIndex := Src.FOverlayIndex;
    FCheckState := Src.FCheckState;
    FShowCheckBox := Src.FShowCheckBox;
    FEnabled := Src.FEnabled;
    FVisible := Src.FVisible;
    FHasChildren := Src.FHasChildren;
    FBold := Src.FBold;
    FTextColor := Src.FTextColor;
    FBackgroundColor := Src.FBackgroundColor;
    FHeight := Src.FHeight;
    Changed(True);
  end
  else
    inherited Assign(Source);
end;

function TModernTreeNode.GetFirstChild: TModernTreeNode;
begin
  if Count > 0 then
    Result := TModernTreeNode(FChildren[0])
  else
    Result := nil;
end;

function TModernTreeNode.GetLastChild: TModernTreeNode;
begin
  if Count > 0 then
    Result := TModernTreeNode(FChildren[Count - 1])
  else
    Result := nil;
end;

function TModernTreeNode.GetLastSubChild: TModernTreeNode;
var
  Node: TModernTreeNode;
begin
  Node := GetLastChild;
  if Node = nil then
    Exit(nil);
  while Node.Count > 0 do
    Node := Node.GetLastChild;
  Result := Node;
end;

function TModernTreeNode.GetNextChild(AValue: TModernTreeNode): TModernTreeNode;
var
  Idx: Integer;
begin
  if AValue = nil then
    Exit(nil);
  Idx := FChildren.IndexOf(AValue);
  if (Idx >= 0) and (Idx < Count - 1) then
    Result := TModernTreeNode(FChildren[Idx + 1])
  else
    Result := nil;
end;

function TModernTreeNode.GetPrevChild(AValue: TModernTreeNode): TModernTreeNode;
var
  Idx: Integer;
begin
  if AValue = nil then
    Exit(nil);
  Idx := FChildren.IndexOf(AValue);
  if Idx > 0 then
    Result := TModernTreeNode(FChildren[Idx - 1])
  else
    Result := nil;
end;

function TModernTreeNode.GetNextSibling: TModernTreeNode;
var
  List: TFPList;
  Idx: Integer;
begin
  if FParent <> nil then
    List := FParent.FChildren
  else if FOwner <> nil then
    List := FOwner.FRootNodes
  else
    Exit(nil);
  Idx := List.IndexOf(Self);
  if (Idx >= 0) and (Idx < List.Count - 1) then
    Result := TModernTreeNode(List[Idx + 1])
  else
    Result := nil;
end;

function TModernTreeNode.GetPrevSibling: TModernTreeNode;
var
  List: TFPList;
  Idx: Integer;
begin
  if FParent <> nil then
    List := FParent.FChildren
  else if FOwner <> nil then
    List := FOwner.FRootNodes
  else
    Exit(nil);
  Idx := List.IndexOf(Self);
  if Idx > 0 then
    Result := TModernTreeNode(List[Idx - 1])
  else
    Result := nil;
end;

function TModernTreeNode.GetNextVisibleSibling: TModernTreeNode;
begin
  Result := GetNextSibling;
  while (Result <> nil) and not Result.FVisible do
    Result := Result.GetNextSibling;
end;

function TModernTreeNode.GetPrevVisibleSibling: TModernTreeNode;
begin
  Result := GetPrevSibling;
  while (Result <> nil) and not Result.FVisible do
    Result := Result.GetPrevSibling;
end;

function TModernTreeNode.GetNext: TModernTreeNode;
var
  P: TModernTreeNode;
begin
  if Count > 0 then
    Exit(GetFirstChild);
  Result := GetNextSibling;
  if Result <> nil then
    Exit;
  P := FParent;
  while P <> nil do
  begin
    Result := P.GetNextSibling;
    if Result <> nil then
      Exit;
    P := P.FParent;
  end;
  Result := nil;
end;

function TModernTreeNode.GetPrev: TModernTreeNode;
var
  PrevSib: TModernTreeNode;
begin
  PrevSib := GetPrevSibling;
  if PrevSib = nil then
    Exit(FParent);
  while PrevSib.Count > 0 do
    PrevSib := PrevSib.GetLastChild;
  Result := PrevSib;
end;

function TModernTreeNode.GetNextVisible: TModernTreeNode;
var
  TV: TModernTreeView;
begin
  TV := TreeView;
  if TV <> nil then
  begin
    TV.EnsureLayout;
    if (FVisibleIndex >= 0) and (FVisibleIndex < High(TV.FVisibleNodes)) then
      Exit(TV.FVisibleNodes[FVisibleIndex + 1]);
    Exit(nil);
  end;
  Result := GetNext;
  while (Result <> nil) and not Result.IsVisible do
    Result := Result.GetNext;
end;

function TModernTreeNode.GetPrevVisible: TModernTreeNode;
var
  TV: TModernTreeView;
begin
  TV := TreeView;
  if TV <> nil then
  begin
    TV.EnsureLayout;
    if FVisibleIndex > 0 then
      Exit(TV.FVisibleNodes[FVisibleIndex - 1]);
    Exit(nil);
  end;
  Result := GetPrev;
  while (Result <> nil) and not Result.IsVisible do
    Result := Result.GetPrev;
end;

function TModernTreeNode.GetNextExpanded: TModernTreeNode;
begin
  Result := GetNext;
  while (Result <> nil) and not (Result.FExpanded and Result.IsVisible) do
    Result := Result.GetNext;
end;

function TModernTreeNode.GetPrevExpanded: TModernTreeNode;
begin
  Result := GetPrev;
  while (Result <> nil) and not (Result.FExpanded and Result.IsVisible) do
    Result := Result.GetPrev;
end;

function TModernTreeNode.HasAsParent(AValue: TModernTreeNode): Boolean;
var
  P: TModernTreeNode;
begin
  P := FParent;
  while P <> nil do
  begin
    if P = AValue then
      Exit(True);
    P := P.FParent;
  end;
  Result := False;
end;

function TModernTreeNode.IndexOf(AValue: TModernTreeNode): Integer;
begin
  Result := FChildren.IndexOf(AValue);
end;

procedure TModernTreeNode.Expand(Recurse: Boolean);
var
  TV: TModernTreeView;
  I: Integer;
  Child: TModernTreeNode;
begin
  TV := TreeView;
  if FOwner <> nil then
    FOwner.BeginUpdate;
  try
    if HasChildren and not FExpanded then
    begin
      if (TV <> nil) and not TV.CanExpand(Self) then
        Exit;
      if FDeleting or ((TV <> nil) and (csDestroying in TV.ComponentState)) then
        Exit;
      if HasChildren then
      begin
        FExpanded := True;
        Changed(True);
        if TV <> nil then
          TV.Expand(Self);
      end;
    end;
    if Recurse and not FDeleting then
    begin
      I := 0;
      while I < Count do
      begin
        Child := Items[I];
        Child.Expand(True);
        Inc(I);
      end;
    end;
  finally
    if FOwner <> nil then
      FOwner.EndUpdate;
  end;
end;

procedure TModernTreeNode.Collapse(Recurse: Boolean);
var
  TV: TModernTreeView;
  I: Integer;
begin
  TV := TreeView;
  if FOwner <> nil then
    FOwner.BeginUpdate;
  try
    if Recurse then
    begin
      I := Count - 1;
      while I >= 0 do
      begin
        if I < Count then
          Items[I].Collapse(True);
        Dec(I);
      end;
    end;
    if FExpanded then
    begin
      if (TV <> nil) and not TV.CanCollapse(Self) then
        Exit;
      if FDeleting or ((TV <> nil) and (csDestroying in TV.ComponentState)) then
        Exit;
      FExpanded := False;
      if (TV <> nil) and not (mtvoKeepCollapsedNodes in TV.Options) then
        DeleteChildren;
      Changed(True);
      if TV <> nil then
        TV.Collapse(Self);
    end;
  finally
    if FOwner <> nil then
      FOwner.EndUpdate;
  end;
end;

procedure TModernTreeNode.ExpandParents;
var
  P: TModernTreeNode;
begin
  P := FParent;
  if P <> nil then
  begin
    P.ExpandParents;
    P.Expand(False);
  end;
end;

procedure TModernTreeNode.MakeVisible;
var
  TV: TModernTreeView;
begin
  ExpandParents;
  TV := TreeView;
  if TV <> nil then
    TV.EnsureNodeVisible(Self);
end;

procedure TModernTreeNode.Delete;
begin
  if FOwner <> nil then
    FOwner.Delete(Self)
  else
    Free;
end;

procedure TModernTreeNode.DeleteChildren;
var
  I: Integer;
begin
  if Count = 0 then
    Exit;
  if FOwner <> nil then
    FOwner.BeginUpdate;
  try
    for I := Count - 1 downto 0 do
      if FOwner <> nil then
        FOwner.InternalDeleteNode(Items[I], True)
      else
      begin
        Items[I].Free;
        FChildren.Delete(I);
      end;
  finally
    if FOwner <> nil then
      FOwner.EndUpdate;
  end;
end;

procedure TModernTreeNode.MoveTo(Destination: TModernTreeNode; Mode: TModernTreeAttachMode);
begin
  if FOwner = nil then
    Exit;
  if (Destination = Self) or ((Destination <> nil) and
    ((Destination.Owner <> FOwner) or Destination.HasAsParent(Self))) then
    Exit;
  FOwner.BeginUpdate;
  try
    FOwner.InternalDetachNode(Self);
    FOwner.InternalAttachNode(Self, Destination, Mode);
    FOwner.MarkStructureDirty;
  finally
    FOwner.EndUpdate;
  end;
end;

function TModernTreeNode.AlphaSort: Boolean;
begin
  Result := CustomSort(nil);
end;

function TModernTreeNode.CustomSort(SortProc: TModernTreeNodeCompare): Boolean;
var
  TV: TModernTreeView;
begin
  TV := TreeView;
  if (TV = nil) or (Count <= 1) then
    Exit(False);
  TV.BeginUpdate;
  try
    TV.SortChildList(FChildren, SortProc, False);
    FOwner.MarkStructureDirty;
    Result := True;
  finally
    TV.EndUpdate;
  end;
end;

function TModernTreeNode.GetTextPath(const Separator: string): string;
var
  P: TModernTreeNode;
begin
  Result := FText;
  P := FParent;
  while P <> nil do
  begin
    Result := P.FText + Separator + Result;
    P := P.FParent;
  end;
end;

function TModernTreeNode.DisplayRect(TextOnly: Boolean): TRect;
var
  TV: TModernTreeView;
begin
  TV := TreeView;
  if TV = nil then
    Exit(Rect(0, 0, 0, 0));
  Result := TV.GetNodeDisplayRect(Self, TextOnly);
end;

function TModernTreeNode.DisplayExpandSignRect: TRect;
var
  TV: TModernTreeView;
  M: TModernTreeRowMetrics;
begin
  TV := TreeView;
  if (TV = nil) or not IsVisible then
    Exit(Rect(0, 0, 0, 0));
  TV.EnsureLayout;
  if (FVisibleIndex >= 0) and TV.ComputeNodeMetrics(Self, FVisibleIndex, M) and M.HasButton then
    Result := M.ExpandSignRect
  else
    Result := Rect(0, 0, 0, 0);
end;

function TModernTreeNode.DisplayCheckBoxRect: TRect;
var
  TV: TModernTreeView;
  M: TModernTreeRowMetrics;
begin
  TV := TreeView;
  if (TV = nil) or not IsVisible then
    Exit(Rect(0, 0, 0, 0));
  TV.EnsureLayout;
  if (FVisibleIndex >= 0) and TV.ComputeNodeMetrics(Self, FVisibleIndex, M) and M.HasCheckBox then
    Result := M.CheckBoxRect
  else
    Result := Rect(0, 0, 0, 0);
end;

function TModernTreeNode.DisplayIconRect: TRect;
var
  TV: TModernTreeView;
  M: TModernTreeRowMetrics;
begin
  TV := TreeView;
  if (TV = nil) or not IsVisible then
    Exit(Rect(0, 0, 0, 0));
  TV.EnsureLayout;
  if (FVisibleIndex >= 0) and TV.ComputeNodeMetrics(Self, FVisibleIndex, M) and M.HasIcon then
    Result := M.IconRect
  else
    Result := Rect(0, 0, 0, 0);
end;

function TModernTreeNode.DisplayStateIconRect: TRect;
var
  TV: TModernTreeView;
  M: TModernTreeRowMetrics;
begin
  TV := TreeView;
  if (TV = nil) or not IsVisible then
    Exit(Rect(0, 0, 0, 0));
  TV.EnsureLayout;
  if (FVisibleIndex >= 0) and TV.ComputeNodeMetrics(Self, FVisibleIndex, M) and M.HasStateIcon then
    Result := M.StateIconRect
  else
    Result := Rect(0, 0, 0, 0);
end;

function TModernTreeNode.DisplayTextRect: TRect;
var
  TV: TModernTreeView;
  M: TModernTreeRowMetrics;
begin
  TV := TreeView;
  if (TV = nil) or not IsVisible then
    Exit(Rect(0, 0, 0, 0));
  TV.EnsureLayout;
  if (FVisibleIndex >= 0) and TV.ComputeNodeMetrics(Self, FVisibleIndex, M) then
    Result := M.TextRect
  else
    Result := Rect(0, 0, 0, 0);
end;

{ TModernTreeNodes }

constructor TModernTreeNodes.Create(AnOwner: TModernTreeView);
begin
  inherited Create;
  FOwner := AnOwner;
  FRootNodes := TFPList.Create;
  FAllNodesDirty := True;
end;

destructor TModernTreeNodes.Destroy;
begin
  Clear;
  FreeAndNil(FRootNodes);
  inherited Destroy;
end;

function TModernTreeNodes.GetOwner: TPersistent;
begin
  Result := FOwner;
end;

procedure TModernTreeNodes.EnsureAllNodesCache;
var
  Total, Pos: Integer;

  procedure CountSubtree(Node: TModernTreeNode);
  var
    I: Integer;
  begin
    Inc(Total);
    for I := 0 to Node.Count - 1 do
      CountSubtree(Node.Items[I]);
  end;

  procedure FillSubtree(Node: TModernTreeNode);
  var
    I: Integer;
  begin
    Node.FAbsoluteIndex := Pos;
    FAllNodes[Pos] := Node;
    Inc(Pos);
    for I := 0 to Node.Count - 1 do
      FillSubtree(Node.Items[I]);
  end;

var
  I: Integer;
begin
  if not FAllNodesDirty then
    Exit;
  Total := 0;
  for I := 0 to FRootNodes.Count - 1 do
    CountSubtree(TModernTreeNode(FRootNodes[I]));
  SetLength(FAllNodes, Total);
  Pos := 0;
  for I := 0 to FRootNodes.Count - 1 do
    FillSubtree(TModernTreeNode(FRootNodes[I]));
  FAllNodesDirty := False;
end;

procedure TModernTreeNodes.MarkStructureDirty;
begin
  FAllNodesDirty := True;
  if FUpdateCount > 0 then
  begin
    FStructureChanged := True;
    FLayoutChanged := True;
    Exit;
  end;
  if FOwner <> nil then
    FOwner.InvalidateLayout;
end;

procedure TModernTreeNodes.NotifyNodeChanged(LayoutAffected: Boolean);
begin
  if FUpdateCount > 0 then
  begin
    if LayoutAffected then
      FLayoutChanged := True
    else
      FAppearanceChanged := True;
    Exit;
  end;
  if FOwner <> nil then
  begin
    if LayoutAffected then
      FOwner.InvalidateLayout
    else
      FOwner.Invalidate;
  end;
end;

function TModernTreeNodes.GetCount: Integer;
begin
  EnsureAllNodesCache;
  Result := Length(FAllNodes);
end;

function TModernTreeNodes.GetItem(AIndex: Integer): TModernTreeNode;
begin
  EnsureAllNodesCache;
  if (AIndex < 0) or (AIndex >= Length(FAllNodes)) then
    raise EListError.CreateFmt(SListIndexError, [AIndex]);
  Result := FAllNodes[AIndex];
end;

function TModernTreeNodes.GetTopLvlCount: Integer;
begin
  Result := FRootNodes.Count;
end;

function TModernTreeNodes.GetTopLvlItem(AIndex: Integer): TModernTreeNode;
begin
  if (AIndex < 0) or (AIndex >= FRootNodes.Count) then
    raise EListError.CreateFmt(SListIndexError, [AIndex]);
  Result := TModernTreeNode(FRootNodes[AIndex]);
end;

procedure TModernTreeNodes.BeginUpdate;
begin
  Inc(FUpdateCount);
end;

procedure TModernTreeNodes.EndUpdate;
var
  NeedLayout, NeedRepaint: Boolean;
begin
  if FUpdateCount <= 0 then
    Exit;
  Dec(FUpdateCount);
  if FUpdateCount = 0 then
  begin
    NeedLayout := FLayoutChanged or FStructureChanged;
    NeedRepaint := FAppearanceChanged;
    FStructureChanged := False;
    FLayoutChanged := False;
    FAppearanceChanged := False;
    if FOwner <> nil then
    begin
      if NeedLayout then
        FOwner.InvalidateLayout
      else if NeedRepaint then
        FOwner.Invalidate;
    end;
  end;
end;

function TModernTreeNodes.CreateNodeInstance: TModernTreeNode;
begin
  if FOwner <> nil then
    Result := FOwner.CreateNode
  else
    Result := TModernTreeNode.Create(Self);
end;

procedure TModernTreeNodes.InternalDetachNode(Node: TModernTreeNode);
begin
  if Node.FParent <> nil then
    Node.FParent.InternalRemoveChild(Node)
  else
    FRootNodes.Remove(Node);
end;

procedure TModernTreeNodes.InternalAttachNode(Node, Destination: TModernTreeNode;
  Mode: TModernTreeAttachMode);
var
  TargetParent: TModernTreeNode;
  List: TFPList;
  Idx: Integer;
begin
  TargetParent := nil;
  case Mode of
    mtaAttachAddChild, mtaAttachAddChildFirst:
      TargetParent := Destination;
    mtaAttachAdd, mtaAttachAddFirst, mtaAttachInsert:
      if Destination <> nil then
        TargetParent := Destination.FParent;
  end;

  if TargetParent <> nil then
    List := TargetParent.FChildren
  else
    List := FRootNodes;

  case Mode of
    mtaAttachAddFirst, mtaAttachAddChildFirst:
      Idx := 0;
    mtaAttachInsert:
      begin
        if Destination <> nil then
          Idx := List.IndexOf(Destination)
        else
          Idx := 0;
        if Idx < 0 then
          Idx := List.Count;
      end;
    else
      Idx := List.Count;
  end;

  if TargetParent <> nil then
    TargetParent.InternalInsertChild(Idx, Node)
  else
  begin
    Node.FParent := nil;
    List.Insert(Idx, Node);
  end;
end;

function TModernTreeNodes.InternalAddNode(Relative: TModernTreeNode; const S: string;
  Ptr: Pointer; Method: TModernTreeAttachMode): TModernTreeNode;
begin
  if (Relative <> nil) and (Relative.Owner <> Self) then
    raise EArgumentException.Create('The reference node belongs to another tree.');
  Result := CreateNodeInstance;
  Result.FText := S;
  Result.FData := Ptr;
  InternalAttachNode(Result, Relative, Method);
  if (FOwner <> nil) and (FOwner.SortType <> mtstNone) and (FUpdateCount = 0) then
  begin
    if Result.FParent <> nil then
      FOwner.SortChildList(Result.FParent.FChildren, nil, False)
    else
      FOwner.SortChildList(FRootNodes, nil, False);
  end;
  MarkStructureDirty;
  if FOwner <> nil then
    FOwner.Added(Result);
end;

function TModernTreeNodes.Add(Sibling: TModernTreeNode; const S: string): TModernTreeNode;
begin
  Result := AddObject(Sibling, S, nil);
end;

function TModernTreeNodes.AddObject(Sibling: TModernTreeNode; const S: string;
  Ptr: Pointer): TModernTreeNode;
begin
  Result := InternalAddNode(Sibling, S, Ptr, mtaAttachAdd);
end;

function TModernTreeNodes.AddFirst(Sibling: TModernTreeNode; const S: string): TModernTreeNode;
begin
  Result := AddObjectFirst(Sibling, S, nil);
end;

function TModernTreeNodes.AddObjectFirst(Sibling: TModernTreeNode; const S: string;
  Ptr: Pointer): TModernTreeNode;
begin
  Result := InternalAddNode(Sibling, S, Ptr, mtaAttachAddFirst);
end;

function TModernTreeNodes.AddChild(Parent: TModernTreeNode; const S: string): TModernTreeNode;
begin
  Result := AddChildObject(Parent, S, nil);
end;

function TModernTreeNodes.AddChildObject(Parent: TModernTreeNode; const S: string;
  Ptr: Pointer): TModernTreeNode;
begin
  Result := InternalAddNode(Parent, S, Ptr, mtaAttachAddChild);
end;

function TModernTreeNodes.AddChildFirst(Parent: TModernTreeNode;
  const S: string): TModernTreeNode;
begin
  Result := AddChildObjectFirst(Parent, S, nil);
end;

function TModernTreeNodes.AddChildObjectFirst(Parent: TModernTreeNode; const S: string;
  Ptr: Pointer): TModernTreeNode;
begin
  Result := InternalAddNode(Parent, S, Ptr, mtaAttachAddChildFirst);
end;

function TModernTreeNodes.Insert(Sibling: TModernTreeNode; const S: string): TModernTreeNode;
begin
  Result := InsertObject(Sibling, S, nil);
end;

function TModernTreeNodes.InsertObject(Sibling: TModernTreeNode; const S: string;
  Ptr: Pointer): TModernTreeNode;
begin
  Result := InternalAddNode(Sibling, S, Ptr, mtaAttachInsert);
end;

function TModernTreeNodes.InsertBehind(Sibling: TModernTreeNode;
  const S: string): TModernTreeNode;
begin
  Result := InsertObjectBehind(Sibling, S, nil);
end;

function TModernTreeNodes.InsertObjectBehind(Sibling: TModernTreeNode; const S: string;
  Ptr: Pointer): TModernTreeNode;
var
  NextSib: TModernTreeNode;
begin
  if Sibling = nil then
    Exit(AddObject(nil, S, Ptr));
  NextSib := Sibling.GetNextSibling;
  if NextSib <> nil then
    Result := InsertObject(NextSib, S, Ptr)
  else
    Result := AddObject(Sibling, S, Ptr);
end;

procedure TModernTreeNodes.InternalDeleteNode(Node: TModernTreeNode; FireEvents: Boolean);
var
  I: Integer;
  ParentNode: TModernTreeNode;
begin
  if (Node = nil) or Node.FDeleting then
    Exit;
  Node.FDeleting := True;
  for I := Node.Count - 1 downto 0 do
    InternalDeleteNode(Node.Items[I], FireEvents);
  if FireEvents and (FOwner <> nil) and not (csDestroying in FOwner.ComponentState) then
    FOwner.Delete(Node);
  if FOwner <> nil then
    FOwner.ClearNodeReferences(Node);
  ParentNode := Node.FParent;
  InternalDetachNode(Node);
  if (ParentNode <> nil) and (ParentNode.Count = 0) and not ParentNode.FHasChildren then
    ParentNode.FExpanded := False;
  Node.Free;
  MarkStructureDirty;
end;

procedure TModernTreeNodes.Delete(Node: TModernTreeNode);
begin
  if (Node = nil) or (Node.Owner <> Self) then
    Exit;
  BeginUpdate;
  try
    InternalDeleteNode(Node, True);
  finally
    EndUpdate;
  end;
end;

procedure TModernTreeNodes.Clear;
var
  I: Integer;
begin
  if (FRootNodes = nil) or (FRootNodes.Count = 0) then
    Exit;
  BeginUpdate;
  try
    for I := FRootNodes.Count - 1 downto 0 do
      InternalDeleteNode(TModernTreeNode(FRootNodes[I]), True);
    SetLength(FAllNodes, 0);
    FAllNodesDirty := False;
  finally
    EndUpdate;
  end;
end;

function TModernTreeNodes.GetFirstNode: TModernTreeNode;
begin
  if FRootNodes.Count > 0 then
    Result := TModernTreeNode(FRootNodes[0])
  else
    Result := nil;
end;

function TModernTreeNodes.GetLastNode: TModernTreeNode;
begin
  if FRootNodes.Count > 0 then
    Result := TModernTreeNode(FRootNodes[FRootNodes.Count - 1])
  else
    Result := nil;
end;

function TModernTreeNodes.GetLastSubNode: TModernTreeNode;
begin
  Result := GetLastNode;
  if Result = nil then
    Exit;
  while Result.Count > 0 do
    Result := Result.GetLastChild;
end;

function TModernTreeNodes.FindTopLvlNode(const NodeText: string): TModernTreeNode;
var
  I: Integer;
  Node: TModernTreeNode;
begin
  for I := 0 to FRootNodes.Count - 1 do
  begin
    Node := TModernTreeNode(FRootNodes[I]);
    if Node.FText = NodeText then
      Exit(Node);
  end;
  Result := nil;
end;

function TModernTreeNodes.FindNodeWithText(const NodeText: string): TModernTreeNode;
var
  I: Integer;
begin
  EnsureAllNodesCache;
  for I := 0 to High(FAllNodes) do
    if FAllNodes[I].FText = NodeText then
      Exit(FAllNodes[I]);
  Result := nil;
end;

function TModernTreeNodes.FindNodeWithTextPath(const TextPath: string;
  const Separator: string): TModernTreeNode;
var
  Parts: TStringArray;
  I, J: Integer;
  List: TFPList;
  Found, Node: TModernTreeNode;
begin
  if TextPath = '' then
    Exit(nil);
  if Separator = '' then
    Exit(FindNodeWithText(TextPath));
  Parts := TextPath.Split([Separator]);
  List := FRootNodes;
  Result := nil;
  for I := 0 to High(Parts) do
  begin
    Found := nil;
    for J := 0 to List.Count - 1 do
    begin
      Node := TModernTreeNode(List[J]);
      if Node.FText = Parts[I] then
      begin
        Found := Node;
        Break;
      end;
    end;
    if Found = nil then
      Exit(nil);
    Result := Found;
    List := Found.FChildren;
  end;
end;

function TModernTreeNodes.FindNodeWithData(NodeData: Pointer): TModernTreeNode;
var
  I: Integer;
begin
  EnsureAllNodesCache;
  for I := 0 to High(FAllNodes) do
    if FAllNodes[I].FData = NodeData then
      Exit(FAllNodes[I]);
  Result := nil;
end;

procedure TModernTreeNodes.SelectOnlyThis(Node: TModernTreeNode);
begin
  if FOwner <> nil then
    FOwner.Select(Node, []);
end;

procedure TModernTreeNodes.ClearMultiSelection(ClearSelected: Boolean);
begin
  if FOwner <> nil then
    FOwner.ClearSelection(not ClearSelected);
end;

procedure TModernTreeNodes.GetSelections(AList: TFPList);
var
  I: Integer;
begin
  if (AList = nil) or (FOwner = nil) then
    Exit;
  AList.Clear;
  for I := 0 to FOwner.FSelections.Count - 1 do
    AList.Add(FOwner.FSelections[I]);
end;

procedure TModernTreeNodes.Assign(Source: TPersistent);

  procedure CloneSubtree(SrcNode, DestParent: TModernTreeNode);
  var
    Dest: TModernTreeNode;
    I: Integer;
  begin
    Dest := AddChild(DestParent, SrcNode.FText);
    Dest.Assign(SrcNode);
    Dest.FExpanded := SrcNode.FExpanded;
    for I := 0 to SrcNode.Count - 1 do
      CloneSubtree(SrcNode.Items[I], Dest);
  end;

var
  Src: TModernTreeNodes;
  I: Integer;
begin
  if Source is TModernTreeNodes then
  begin
    Src := TModernTreeNodes(Source);
    if Src = Self then
      Exit;
    BeginUpdate;
    try
      Clear;
      for I := 0 to Src.TopLvlCount - 1 do
        CloneSubtree(Src.TopLvlItems[I], nil);
    finally
      EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

procedure TModernTreeNodes.LoadFromFile(const FileName: string);
var
  FS: TFileStream;
begin
  FS := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
  try
    LoadFromStream(FS);
  finally
    FS.Free;
  end;
end;

procedure TModernTreeNodes.LoadFromStream(Stream: TStream);
var
  Lines: TStringList;
  I, Tabs, Len: Integer;
  Line, Caption: string;
  Stack: array of TModernTreeNode;
  ParentNode, NewNode: TModernTreeNode;
begin
  Lines := TStringList.Create;
  BeginUpdate;
  try
    Clear;
    Lines.LoadFromStream(Stream);
    SetLength(Stack, 0);
    for I := 0 to Lines.Count - 1 do
    begin
      Line := Lines[I];
      Len := Length(Line);
      Tabs := 0;
      while (Tabs < Len) and (Line[Tabs + 1] = #9) do
        Inc(Tabs);
      Caption := Copy(Line, Tabs + 1, Len - Tabs);
      if Tabs > Length(Stack) then
        Tabs := Length(Stack);
      if Tabs = 0 then
        ParentNode := nil
      else
        ParentNode := Stack[Tabs - 1];
      NewNode := AddChild(ParentNode, Caption);
      if Tabs >= Length(Stack) then
        SetLength(Stack, Tabs + 1);
      Stack[Tabs] := NewNode;
      SetLength(Stack, Tabs + 1);
    end;
  finally
    EndUpdate;
    Lines.Free;
  end;
end;

procedure TModernTreeNodes.SaveToFile(const FileName: string);
var
  FS: TFileStream;
begin
  FS := TFileStream.Create(FileName, fmCreate);
  try
    SaveToStream(FS);
  finally
    FS.Free;
  end;
end;

procedure TModernTreeNodes.SaveToStream(Stream: TStream);
var
  Lines: TStringList;

  procedure EmitSubtree(Node: TModernTreeNode; Depth: Integer);
  var
    I: Integer;
  begin
    Lines.Add(StringOfChar(#9, Depth) + Node.FText);
    for I := 0 to Node.Count - 1 do
      EmitSubtree(Node.Items[I], Depth + 1);
  end;

var
  I: Integer;
begin
  Lines := TStringList.Create;
  try
    for I := 0 to FRootNodes.Count - 1 do
      EmitSubtree(TModernTreeNode(FRootNodes[I]), 0);
    Lines.SaveToStream(Stream);
  finally
    Lines.Free;
  end;
end;

procedure TModernTreeNodes.WriteNodeData(Stream: TStream);

  procedure WriteNode(Node: TModernTreeNode);
  var
    Flags: LongInt;
    I: Integer;
  begin
    WriteStreamString(Stream, Node.FText);
    WriteStreamString(Stream, Node.FHint);
    WriteStreamInt32(Stream, Node.FImageIndex);
    WriteStreamInt32(Stream, Node.FSelectedIndex);
    WriteStreamInt32(Stream, Node.FExpandedIndex);
    WriteStreamInt32(Stream, Node.FStateIndex);
    WriteStreamInt32(Stream, Node.FOverlayIndex);
    WriteStreamInt32(Stream, Ord(Node.FCheckState));
    WriteStreamInt32(Stream, LongInt(Node.FTextColor));
    WriteStreamInt32(Stream, LongInt(Node.FBackgroundColor));
    WriteStreamInt32(Stream, Node.FHeight);
    Flags := 0;
    if Node.FExpanded then Flags := Flags or NodeFlagExpanded;
    if Node.FHasChildren then Flags := Flags or NodeFlagHasChildren;
    if Node.FEnabled then Flags := Flags or NodeFlagEnabled;
    if Node.FVisible then Flags := Flags or NodeFlagVisible;
    if Node.FShowCheckBox then Flags := Flags or NodeFlagShowCheckBox;
    if Node.FBold then Flags := Flags or NodeFlagBold;
    WriteStreamInt32(Stream, Flags);
    WriteStreamInt32(Stream, Node.Count);
    for I := 0 to Node.Count - 1 do
      WriteNode(Node.Items[I]);
  end;

var
  I: Integer;
begin
  WriteStreamInt32(Stream, NodeStreamVersion);
  WriteStreamInt32(Stream, FRootNodes.Count);
  for I := 0 to FRootNodes.Count - 1 do
    WriteNode(TModernTreeNode(FRootNodes[I]));
end;

procedure TModernTreeNodes.ReadNodeData(Stream: TStream);

  procedure ReadNode(ParentNode: TModernTreeNode);
  var
    Node: TModernTreeNode;
    CheckOrd, Flags, ChildCount, I: LongInt;
  begin
    Node := CreateNodeInstance;
    Node.FText := ReadStreamString(Stream);
    Node.FHint := ReadStreamString(Stream);
    Node.FImageIndex := ReadStreamInt32(Stream);
    Node.FSelectedIndex := ReadStreamInt32(Stream);
    Node.FExpandedIndex := ReadStreamInt32(Stream);
    Node.FStateIndex := ReadStreamInt32(Stream);
    Node.FOverlayIndex := ReadStreamInt32(Stream);
    CheckOrd := ReadStreamInt32(Stream);
    if (CheckOrd >= Ord(Low(TCheckBoxState))) and (CheckOrd <= Ord(High(TCheckBoxState))) then
      Node.FCheckState := TCheckBoxState(CheckOrd)
    else
      Node.FCheckState := cbUnchecked;
    Node.FTextColor := TColor(ReadStreamInt32(Stream));
    Node.FBackgroundColor := TColor(ReadStreamInt32(Stream));
    Node.FHeight := Max(0, ReadStreamInt32(Stream));
    Flags := ReadStreamInt32(Stream);
    Node.FExpanded := (Flags and NodeFlagExpanded) <> 0;
    Node.FHasChildren := (Flags and NodeFlagHasChildren) <> 0;
    Node.FEnabled := (Flags and NodeFlagEnabled) <> 0;
    Node.FVisible := (Flags and NodeFlagVisible) <> 0;
    Node.FShowCheckBox := (Flags and NodeFlagShowCheckBox) <> 0;
    Node.FBold := (Flags and NodeFlagBold) <> 0;
    InternalAttachNode(Node, ParentNode, mtaAttachAddChild);
    ChildCount := ReadStreamInt32(Stream);
    if ChildCount < 0 then
      raise EReadError.Create('Invalid child count in tree node stream');
    for I := 0 to ChildCount - 1 do
      ReadNode(Node);
  end;

var
  Version, RootCount, I: LongInt;
begin
  BeginUpdate;
  try
    Clear;
    if Stream.Position >= Stream.Size then
      Exit;
    Version := ReadStreamInt32(Stream);
    if Version <> NodeStreamVersion then
      raise EReadError.CreateFmt('Unsupported TModernTreeView stream version: %d', [Version]);
    RootCount := ReadStreamInt32(Stream);
    if RootCount < 0 then
      raise EReadError.Create('Invalid root node count in tree node stream');
    for I := 0 to RootCount - 1 do
      ReadNode(nil);
    MarkStructureDirty;
  finally
    EndUpdate;
  end;
end;

procedure TModernTreeNodes.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  Filer.DefineBinaryProperty('NodeData', @ReadNodeData, @WriteNodeData, FRootNodes.Count > 0);
end;

{ TModernTreeView }

constructor TModernTreeView.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FItems := TModernTreeNodes.Create(Self);
  FSelections := TFPList.Create;
  FBorder := TPen.Create;
  FBorder.Color := clBtnShadow;
  FBorder.OnChange := @BorderChanged;
  FImagesLink := TChangeLink.Create;
  FImagesLink.OnChange := @ImagesChanged;
  FStateImagesLink := TChangeLink.Create;
  FStateImagesLink.OnChange := @ImagesChanged;

  FRoundedCorners := True;
  FCornerRadius := 4;
  FItemCornerRadius := 4;
  FRowSelect := True;
  FShowFocusRect := True;
  FDefaultItemHeight := 28;
  FDisabledFontColor := clGrayText;
  FExpandSignColor := clBtnShadow;
  FExpandSignSize := 12;
  FExpandSignType := mtesAngleBracket;
  FHideSelection := True;
  FHotTrack := True;
  FHotTrackColor := clDefault;
  FIndent := 20;
  FMultiSelect := False;
  FMultiSelectStyle := DefaultModernTreeMultiSelectStyle;
  FOptions := DefaultModernTreeViewOptions;
  FScrollBars := ssAutoBoth;
  FSeparatorColor := clBtnFace;
  FSelectionColor := clHighlight;
  FSelectionFontColor := clHighlightText;
  FSelectionFontColorUsed := True;
  FSortType := mtstNone;
  FTreeLineColor := clBtnShadow;
  FTreeLinePenStyle := psDot;

  FAllowGrayed := False;
  FCheckBoxSize := 16;
  FCheckBoxCornerRadius := 4;
  FCheckBoxColor := clWindow;
  FCheckBoxBorderColor := clBtnShadow;
  FCheckBoxCheckedColor := clHighlight;
  FCheckBoxMarkColor := clHighlightText;

  FLayoutDirty := True;
  ParentColor := False;
  Color := clWindow;
  TabStop := True;
  SetInitialBounds(0, 0, 220, 200);

  FVScroll := TModernTreeScrollBar.Create(Self);
  FVScroll.ControlStyle := FVScroll.ControlStyle + [csNoDesignVisible, csNoDesignSelectable];
  FVScroll.Kind := sbVertical;
  FVScroll.Visible := False;
  FVScroll.TabStop := False;
  FVScroll.OnChange := @VScrollChanged;
  FVScroll.Parent := Self;

  FHScroll := TModernTreeScrollBar.Create(Self);
  FHScroll.ControlStyle := FHScroll.ControlStyle + [csNoDesignVisible, csNoDesignSelectable];
  FHScroll.Kind := sbHorizontal;
  FHScroll.Visible := False;
  FHScroll.TabStop := False;
  FHScroll.OnChange := @HScrollChanged;
  FHScroll.Parent := Self;
end;

destructor TModernTreeView.Destroy;
begin
  if FImages <> nil then
    FImages.UnRegisterChanges(FImagesLink);
  if FStateImages <> nil then
    FStateImages.UnRegisterChanges(FStateImagesLink);
  FreeAndNil(FItems);
  FreeAndNil(FSelections);
  FreeAndNil(FVScroll);
  FreeAndNil(FHScroll);
  FreeAndNil(FBorder);
  FreeAndNil(FImagesLink);
  FreeAndNil(FStateImagesLink);
  inherited Destroy;
end;

function TModernTreeView.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernTreeView.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue, @ThemeChanged);
  if FVScroll <> nil then
    FVScroll.ThemeManager := AValue;
  if FHScroll <> nil then
    FHScroll.ThemeManager := AValue;
end;

procedure TModernTreeView.ThemeChanged(Sender: TObject);
begin
  Invalidate;
end;

function TModernTreeView.ActivePalette: TModernTheme;
begin
  Result := TModernControlTheme.PaletteOf(FThemeBinding);
end;

procedure TModernTreeView.BorderChanged(Sender: TObject);
begin
  InvalidateLayout;
end;

procedure TModernTreeView.ImagesChanged(Sender: TObject);
begin
  InvalidateLayout;
end;

procedure TModernTreeView.VScrollChanged(Sender: TObject);
begin
  if not FUpdatingScroll then
    SetScrolledTop(FVScroll.Position);
end;

procedure TModernTreeView.HScrollChanged(Sender: TObject);
begin
  if not FUpdatingScroll then
    SetScrolledLeft(FHScroll.Position);
end;

{$IFDEF LCLCocoa}
procedure TModernTreeView.RepaintAfterScrollBarHide(Data: PtrInt);
begin
  if not (csDestroying in ComponentState) and HandleAllocated then
    Invalidate;
end;
{$ENDIF}

procedure TModernTreeView.SetScrollBarVisible(Bar: TModernScrollBar; AVisible: Boolean);
begin
  if (Bar = nil) or (Bar.Visible = AVisible) then
    Exit;
  Bar.Visible := AVisible;
  {$IFDEF LCLCocoa}
  if not AVisible and HandleAllocated then
    Application.QueueAsyncCall(@RepaintAfterScrollBarHide, 0);
  {$ENDIF}
end;

procedure TModernTreeView.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FImages then
      SetImages(nil);
    if AComponent = FStateImages then
      SetStateImages(nil);
  end;
end;

procedure TModernTreeView.GetChildren(Proc: TGetChildProc; Root: TComponent);
begin
  { Internal scrollbars are runtime children and must not be streamed. }
end;

procedure TModernTreeView.SetColor(AValue: TColor);
begin
  inherited SetColor(AValue);
  ParentBackground := True;
  ControlStyle := ControlStyle - [csOpaque];
end;

procedure TModernTreeView.CreateWnd;
begin
  inherited CreateWnd;
  {$IFDEF LCLCocoa}
  PrepareModernAlphaWindow(Self);
  {$ENDIF}
  InvalidateLayout;
end;

procedure TModernTreeView.Loaded;
begin
  inherited Loaded;
  InvalidateLayout;
end;

procedure TModernTreeView.Resize;
begin
  inherited Resize;
  InvalidateLayout;
end;

procedure TModernTreeView.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  InvalidateLayout;
end;

procedure TModernTreeView.EnabledChanged;
begin
  inherited EnabledChanged;
  if not IsEnabled then
    SetHotNode(nil, False);
  Invalidate;
end;

procedure TModernTreeView.ChangeScale(Multiplier, Divider: Integer);
begin
  inherited ChangeScale(Multiplier, Divider);
  InvalidateLayout;
end;

procedure TModernTreeView.CMBiDiModeChanged(var Message: TLMessage);
begin
  inherited;
  InvalidateLayout;
end;

procedure TModernTreeView.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernTreeView.DoExit;
begin
  FSearch := '';
  Invalidate;
  inherited DoExit;
end;

{ Property setters }

procedure TModernTreeView.SetBorder(AValue: TPen);
begin
  if AValue <> nil then
    FBorder.Assign(AValue);
end;

procedure TModernTreeView.SetRoundedCorners(AValue: Boolean);
begin
  if FRoundedCorners = AValue then
    Exit;
  FRoundedCorners := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetCornerRadius(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 32);
  if FCornerRadius = AValue then
    Exit;
  FCornerRadius := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetItemCornerRadius(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 16);
  if FItemCornerRadius = AValue then
    Exit;
  FItemCornerRadius := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetRowSelect(AValue: Boolean);
begin
  if FRowSelect = AValue then
    Exit;
  FRowSelect := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetShowFocusRect(AValue: Boolean);
begin
  if FShowFocusRect = AValue then
    Exit;
  FShowFocusRect := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetImages(AValue: TCustomImageList);
begin
  if FImages = AValue then
    Exit;
  if FImages <> nil then
  begin
    FImages.UnRegisterChanges(FImagesLink);
    FImages.RemoveFreeNotification(Self);
  end;
  FImages := AValue;
  if FImages <> nil then
  begin
    FImages.RegisterChanges(FImagesLink);
    FImages.FreeNotification(Self);
  end;
  InvalidateLayout;
end;

procedure TModernTreeView.SetImagesWidth(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FImagesWidth = AValue then
    Exit;
  FImagesWidth := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetStateImages(AValue: TCustomImageList);
begin
  if FStateImages = AValue then
    Exit;
  if FStateImages <> nil then
  begin
    FStateImages.UnRegisterChanges(FStateImagesLink);
    FStateImages.RemoveFreeNotification(Self);
  end;
  FStateImages := AValue;
  if FStateImages <> nil then
  begin
    FStateImages.RegisterChanges(FStateImagesLink);
    FStateImages.FreeNotification(Self);
  end;
  InvalidateLayout;
end;

procedure TModernTreeView.SetStateImagesWidth(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FStateImagesWidth = AValue then
    Exit;
  FStateImagesWidth := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetAutoExpand(AValue: Boolean);
begin
  FAutoExpand := AValue;
end;

procedure TModernTreeView.SetItemDensity(AValue: TModernTreeItemDensity);
begin
  if FItemDensity = AValue then Exit;
  FItemDensity := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetDefaultItemHeight(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FDefaultItemHeight = AValue then
    Exit;
  FDefaultItemHeight := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetDisabledFontColor(AValue: TColor);
begin
  if FDisabledFontColor = AValue then
    Exit;
  FDisabledFontColor := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetExpandSignColor(AValue: TColor);
begin
  if FExpandSignColor = AValue then
    Exit;
  FExpandSignColor := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetExpandSignSize(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 6, 28);
  if FExpandSignSize = AValue then
    Exit;
  FExpandSignSize := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetExpandSignType(AValue: TModernTreeExpandSignType);
begin
  if FExpandSignType = AValue then
    Exit;
  FExpandSignType := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetHideSelection(AValue: Boolean);
begin
  if FHideSelection = AValue then
    Exit;
  FHideSelection := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetHotTrack(AValue: Boolean);
begin
  if FHotTrack = AValue then
    Exit;
  FHotTrack := AValue;
  if not FHotTrack then
    SetHotNode(nil, False);
  Invalidate;
end;

procedure TModernTreeView.SetHotTrackColor(AValue: TColor);
begin
  if FHotTrackColor = AValue then
    Exit;
  FHotTrackColor := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetIndent(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 4, 128);
  if FIndent = AValue then
    Exit;
  FIndent := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetItems(AValue: TModernTreeNodes);
begin
  if AValue <> nil then
    FItems.Assign(AValue);
end;

procedure TModernTreeView.SetMultiSelect(AValue: Boolean);
var
  Primary: TModernTreeNode;
begin
  if FMultiSelect = AValue then
    Exit;
  FMultiSelect := AValue;
  if not FMultiSelect and (FSelections.Count > 1) then
  begin
    Primary := FSelected;
    ClearSelection(True);
    if (Primary <> nil) and not Primary.FSelected then
      InternalSetNodeSelectedFlag(Primary, True);
  end;
  Invalidate;
end;

procedure TModernTreeView.SetMultiSelectStyle(AValue: TModernTreeMultiSelectStyle);
begin
  if FMultiSelectStyle = AValue then
    Exit;
  FMultiSelectStyle := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetOptions(AValue: TModernTreeViewOptions);
begin
  if FOptions = AValue then
    Exit;
  FOptions := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetScrollBars(AValue: TScrollStyle);
begin
  if FScrollBars = AValue then
    Exit;
  FScrollBars := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetSeparatorColor(AValue: TColor);
begin
  if FSeparatorColor = AValue then
    Exit;
  FSeparatorColor := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetSelectionColor(AValue: TColor);
begin
  if FSelectionColor = AValue then
    Exit;
  FSelectionColor := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetSelectionFontColor(AValue: TColor);
begin
  if FSelectionFontColor = AValue then
    Exit;
  FSelectionFontColor := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetSelectionFontColorUsed(AValue: Boolean);
begin
  if FSelectionFontColorUsed = AValue then
    Exit;
  FSelectionFontColorUsed := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetSortType(AValue: TModernTreeSortType);
begin
  if FSortType = AValue then
    Exit;
  FSortType := AValue;
  if FSortType <> mtstNone then
    AlphaSort;
end;

procedure TModernTreeView.SetTreeLineColor(AValue: TColor);
begin
  if FTreeLineColor = AValue then
    Exit;
  FTreeLineColor := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetTreeLinePenStyle(AValue: TPenStyle);
begin
  if FTreeLinePenStyle = AValue then
    Exit;
  FTreeLinePenStyle := AValue;
  Invalidate;
end;

procedure TModernTreeView.SetCheckBoxSize(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 10, 32);
  if FCheckBoxSize = AValue then
    Exit;
  FCheckBoxSize := AValue;
  InvalidateLayout;
end;

procedure TModernTreeView.SetCheckBoxCornerRadius(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 8);
  if FCheckBoxCornerRadius = AValue then
    Exit;
  FCheckBoxCornerRadius := AValue;
  Invalidate;
end;

function TModernTreeView.GetCheckBoxAppearanceColor(AIndex: Integer): TColor;
begin
  case AIndex of
    0: Result := FCheckBoxColor;
    1: Result := FCheckBoxBorderColor;
    2: Result := FCheckBoxCheckedColor;
    else Result := FCheckBoxMarkColor;
  end;
end;

procedure TModernTreeView.SetCheckBoxAppearanceColor(AIndex: Integer; AValue: TColor);
begin
  if GetCheckBoxAppearanceColor(AIndex) = AValue then
    Exit;
  case AIndex of
    0: FCheckBoxColor := AValue;
    1: FCheckBoxBorderColor := AValue;
    2: FCheckBoxCheckedColor := AValue;
    3: FCheckBoxMarkColor := AValue;
  end;
  Invalidate;
end;

{ Layout, geometry, and scrollbars }

function TModernTreeView.OuterViewport: TRect;
var
  Inset: Integer;
begin
  Inset := 0;
  if (FBorder <> nil) and (FBorder.Style <> psClear) then
    Inset := Max(1, Scale96ToFont(FBorder.Width));
  Result := Rect(Inset, Inset, Max(Inset, ClientWidth - Inset), Max(Inset, ClientHeight - Inset));
end;

function TModernTreeView.ContentViewport: TRect;
begin
  Result := OuterViewport;
  if FVScrollNeeded and (FVScroll <> nil) then
  begin
    if UseRightToLeftAlignment then
      Result.Left := Min(Result.Right, Result.Left + FVScroll.Width)
    else
      Result.Right := Max(Result.Left, Result.Right - FVScroll.Width);
  end;
  if FHScrollNeeded and (FHScroll <> nil) then
    Result.Bottom := Max(Result.Top, Result.Bottom - FHScroll.Height);
end;

function TModernTreeView.EffectiveCornerRadius: Integer;
var
  W, H: Integer;
begin
  if not FRoundedCorners then
    Exit(0);
  W := Max(0, ClientWidth);
  H := Max(0, ClientHeight);
  Result := Min(Scale96ToFont(FCornerRadius), Min(W, H) div 2);
end;

function TModernTreeView.ResolveImageSize(List: TCustomImageList;
  LogicalWidth: Integer): TSize;
var
  Res: TScaledImageListResolution;
begin
  Result.cx := 0;
  Result.cy := 0;
  if List = nil then
    Exit;
  Res := List.ResolutionForPPI[LogicalWidth, Font.PixelsPerInch, GetCanvasScaleFactor];
  Result.cx := Res.Width;
  Result.cy := Res.Height;
end;

function TModernTreeView.EffectiveIndent: Integer;
begin
  Result := Max(Scale96ToFont(4), Scale96ToFont(FIndent));
end;

function TModernTreeView.EffectiveExpandSignBoxSize: Integer;
begin
  Result := Max(Scale96ToFont(6), Scale96ToFont(FExpandSignSize));
end;

function TModernTreeView.EffectiveCheckBoxSize: Integer;
begin
  Result := Max(Scale96ToFont(10), Scale96ToFont(FCheckBoxSize));
end;

function TModernTreeView.EffectiveBaseRowHeight: Integer;
var
  TextH, MinH, ScaledDefault: Integer;
  ImgSize, StateSize: TSize;
begin
  ScaledDefault := Scale96ToFont(FDefaultItemHeight);
  if FItemDensity = mtidCompact then ScaledDefault := 0;
  if (not (mtvoAutoItemHeight in FOptions)) and (ScaledDefault > 0) then
    Exit(Max(1, ScaledDefault));

  if HandleAllocated then
  begin
    Canvas.Font.Assign(Font);
    TextH := Canvas.TextHeight('Mg');
  end
  else
    TextH := Max(12, Abs(Font.Height));

  if FItemDensity = mtidCompact then
    Exit(Max(1, TextH + Scale96ToFont(4)));

  MinH := TextH + Scale96ToFont(8);
  if ScaledDefault > 0 then
    MinH := Max(MinH, ScaledDefault);
  if mtvoShowCheckBoxes in FOptions then
    MinH := Max(MinH, EffectiveCheckBoxSize + Scale96ToFont(6));
  if mtvoShowButtons in FOptions then
    MinH := Max(MinH, EffectiveExpandSignBoxSize + Scale96ToFont(6));
  if FImages <> nil then
  begin
    ImgSize := ResolveImageSize(FImages, FImagesWidth);
    if ImgSize.cy > 0 then
      MinH := Max(MinH, ImgSize.cy + Scale96ToFont(6));
  end;
  if FStateImages <> nil then
  begin
    StateSize := ResolveImageSize(FStateImages, FStateImagesWidth);
    if StateSize.cy > 0 then
      MinH := Max(MinH, StateSize.cy + Scale96ToFont(6));
  end;
  Result := Max(1, MinH);
end;

function TModernTreeView.EffectiveNodeHeight(Node: TModernTreeNode): Integer;
var
  Padding: Integer;
begin
  if (Node <> nil) and (Node.FHeight > 0) then
    Exit(Max(1, Scale96ToFont(Node.FHeight)));

  Result := Max(1, FBaseRowHeight);
  if (FItemDensity <> mtidCompact) or (Node = nil) then Exit;

  Padding := Scale96ToFont(4);
  if Node.FBold and HandleAllocated then
  begin
    Canvas.Font.Assign(Font);
    Canvas.Font.Style := Canvas.Font.Style + [fsBold];
    Result := Max(Result, Canvas.TextHeight('Mg') + Padding);
  end;
  if (mtvoShowButtons in FOptions) and Node.HasChildren and
    ((Node.Level > 0) or (mtvoShowRoot in FOptions)) then
    Result := Max(Result, EffectiveExpandSignBoxSize + Padding);
  if (mtvoShowCheckBoxes in FOptions) and Node.FShowCheckBox then
    Result := Max(Result, EffectiveCheckBoxSize + Padding);
  // Keep row positions stable when selection and expansion change the displayed icon.
  if (FImages <> nil) and
    (((Node.FImageIndex >= 0) and (Node.FImageIndex < FImages.Count)) or
     ((Node.FSelectedIndex >= 0) and (Node.FSelectedIndex < FImages.Count)) or
     ((Node.FExpandedIndex >= 0) and (Node.FExpandedIndex < FImages.Count))) then
    Result := Max(Result, ResolveImageSize(FImages, FImagesWidth).cy + Padding);
  if (FStateImages <> nil) and (Node.FStateIndex >= 0) and (Node.FStateIndex < FStateImages.Count) then
    Result := Max(Result, ResolveImageSize(FStateImages, FStateImagesWidth).cy + Padding);
end;

function TModernTreeView.MeasureNodeTextWidth(Node: TModernTreeNode): Integer;
begin
  if (Node = nil) or (Node.FText = '') then
    Exit(0);
  if HandleAllocated then
  begin
    Canvas.Font.Assign(Font);
    if Node.FBold then
      Canvas.Font.Style := Canvas.Font.Style + [fsBold];
    Result := Canvas.TextWidth(Node.FText);
  end
  else
    Result := UTF8Length(Node.FText) * Max(6, Scale96ToFont(8));
end;

function TModernTreeView.MeasureNodeContentWidth(Node: TModernTreeNode): Integer;
var
  PadH, Gap, IndentPx, SignSlot, LevelCount: Integer;
  ImgSize, StateSize: TSize;
  ShowBtnSlot: Boolean;
  ImgIdx: TImageIndex;
begin
  PadH := Scale96ToFont(6);
  Gap := Scale96ToFont(6);
  IndentPx := EffectiveIndent;
  SignSlot := Max(EffectiveExpandSignBoxSize + Scale96ToFont(4), IndentPx);

  Result := PadH;
  LevelCount := Node.Level;
  if mtvoShowRoot in FOptions then
    Inc(Result, LevelCount * IndentPx)
  else if LevelCount > 0 then
    Inc(Result, (LevelCount - 1) * IndentPx);

  ShowBtnSlot := ((mtvoShowButtons in FOptions) or (mtvoShowLines in FOptions)) and
    ((Node.Level > 0) or (mtvoShowRoot in FOptions));
  if ShowBtnSlot then
    Inc(Result, SignSlot);

  if (mtvoShowCheckBoxes in FOptions) and Node.FShowCheckBox then
    Inc(Result, EffectiveCheckBoxSize + Gap);

  if (FStateImages <> nil) and (Node.FStateIndex >= 0) and (Node.FStateIndex < FStateImages.Count) then
  begin
    StateSize := ResolveImageSize(FStateImages, FStateImagesWidth);
    if StateSize.cx > 0 then
      Inc(Result, StateSize.cx + Gap);
  end;

  if FImages <> nil then
  begin
    ImgIdx := Node.FImageIndex;
    if Node.FSelected and (Node.FSelectedIndex >= 0) then
      ImgIdx := Node.FSelectedIndex
    else if Node.FExpanded and (Node.FExpandedIndex >= 0) then
      ImgIdx := Node.FExpandedIndex;
    if (ImgIdx >= 0) and (ImgIdx < FImages.Count) then
    begin
      ImgSize := ResolveImageSize(FImages, FImagesWidth);
      if ImgSize.cx > 0 then
        Inc(Result, ImgSize.cx + Gap);
    end;
  end;

  Inc(Result, MeasureNodeTextWidth(Node) + PadH + Scale96ToFont(4));
end;

procedure TModernTreeView.InvalidateLayout;
begin
  FLayoutDirty := True;
  if not (csLoading in ComponentState) and not (csDestroying in ComponentState) then
  begin
    RebuildLayout;
    Invalidate;
  end;
end;

procedure TModernTreeView.EnsureLayout;
begin
  if FLayoutDirty then
    RebuildLayout;
end;

procedure TModernTreeView.RebuildLayout;
var
  CountVis: Integer;

  procedure CountVisible(Node: TModernTreeNode);
  var
    I: Integer;
  begin
    if not Node.FVisible then
      Exit;
    Inc(CountVis);
    if Node.FExpanded then
      for I := 0 to Node.Count - 1 do
        CountVisible(Node.Items[I]);
  end;

  procedure CollectVisible(Node: TModernTreeNode);
  var
    I: Integer;
  begin
    if not Node.FVisible then
      Exit;
    Node.FVisibleIndex := CountVis;
    FVisibleNodes[CountVis] := Node;
    Inc(CountVis);
    if Node.FExpanded then
      for I := 0 to Node.Count - 1 do
        CollectVisible(Node.Items[I]);
  end;

var
  I: Integer;
begin
  if (FItems = nil) or (csDestroying in ComponentState) then
    Exit;

  FBaseRowHeight := EffectiveBaseRowHeight;

  { Reset cached visible indices on all nodes before rebuilding }
  FItems.EnsureAllNodesCache;
  for I := 0 to High(FItems.FAllNodes) do
    FItems.FAllNodes[I].FVisibleIndex := -1;

  CountVis := 0;
  for I := 0 to FItems.FRootNodes.Count - 1 do
    CountVisible(TModernTreeNode(FItems.FRootNodes[I]));

  SetLength(FVisibleNodes, CountVis);
  SetLength(FRowTops, CountVis + 1);

  CountVis := 0;
  for I := 0 to FItems.FRootNodes.Count - 1 do
    CollectVisible(TModernTreeNode(FItems.FRootNodes[I]));

  FRowTops[0] := 0;
  FContentWidth := 0;
  for I := 0 to High(FVisibleNodes) do
  begin
    FRowTops[I + 1] := FRowTops[I] + EffectiveNodeHeight(FVisibleNodes[I]);
    FContentWidth := Max(FContentWidth, MeasureNodeContentWidth(FVisibleNodes[I]));
  end;

  FLayoutDirty := False;
  UpdateScrollBars;
end;

procedure TModernTreeView.UpdateScrollBars;
var
  Outer, View: TRect;
  BarW, BarH, CornerInset: Integer;
  TotalH: Int64;
  NeedV, NeedH: Boolean;
  MaxV, MaxH, PageV, PageH: Integer;
begin
  if (FVScroll = nil) or (FHScroll = nil) or FUpdatingScroll then
    Exit;

  FUpdatingScroll := True;
  try
    Outer := OuterViewport;
    BarW := Min(Max(12, Scale96ToFont(16)), Max(1, Outer.Right - Outer.Left));
    BarH := Min(Max(12, Scale96ToFont(16)), Max(1, Outer.Bottom - Outer.Top));
    FVScroll.Width := BarW;
    FHScroll.Height := BarH;

    if Length(FRowTops) > 0 then
      TotalH := FRowTops[High(FRowTops)]
    else
      TotalH := 0;

    NeedV := FScrollBars in [ssVertical, ssBoth];
    NeedH := FScrollBars in [ssHorizontal, ssBoth];

    { Two-pass scrollbar visibility calculation for auto scrollbars }
    if (not NeedV) and (FScrollBars in [ssAutoVertical, ssAutoBoth]) then
      NeedV := TotalH > Max(0, Outer.Bottom - Outer.Top - Ord(NeedH) * BarH);
    if (not NeedH) and (FScrollBars in [ssAutoHorizontal, ssAutoBoth]) then
      NeedH := FContentWidth > Max(0, Outer.Right - Outer.Left - Ord(NeedV) * BarW);
    if (not NeedV) and (FScrollBars in [ssAutoVertical, ssAutoBoth]) then
      NeedV := TotalH > Max(0, Outer.Bottom - Outer.Top - Ord(NeedH) * BarH);

    if (Outer.Right - Outer.Left <= BarW + 2) then
      NeedV := False;
    if (Outer.Bottom - Outer.Top <= BarH + 2) then
      NeedH := False;

    if csDesigning in ComponentState then
    begin
      NeedV := False;
      NeedH := False;
    end;

    FVScrollNeeded := NeedV;
    FHScrollNeeded := NeedH;

    View := ContentViewport;
    PageV := Max(1, View.Bottom - View.Top);
    PageH := Max(1, View.Right - View.Left);
    MaxV := Integer(Min(Int64(MaxInt), Max(Int64(0), TotalH - PageV)));
    MaxH := Max(0, FContentWidth - PageH);

    FScrolledTop := EnsureRange(FScrolledTop, 0, MaxV);
    FScrolledLeft := EnsureRange(FScrolledLeft, 0, MaxH);

    CornerInset := 0;
    if FRoundedCorners then
      CornerInset := Min(EffectiveCornerRadius, Min(Outer.Right - Outer.Left, Outer.Bottom - Outer.Top) div 2);

    if NeedV then
    begin
      if UseRightToLeftAlignment then
        FVScroll.SetBounds(Outer.Left, Outer.Top + CornerInset,
          BarW, Max(0, Outer.Bottom - Outer.Top - 2 * CornerInset - Ord(NeedH) * BarH))
      else
        FVScroll.SetBounds(Outer.Right - BarW, Outer.Top + CornerInset,
          BarW, Max(0, Outer.Bottom - Outer.Top - 2 * CornerInset - Ord(NeedH) * BarH));
      FVScroll.SetParams(FScrolledTop, 0,
        Integer(Min(Int64(MaxInt), Max(Int64(0), TotalH - 1))), PageV);
      FVScroll.SmallChange := Min(Max(1, FBaseRowHeight), High(TScrollBarInc));
      FVScroll.LargeChange := Min(PageV, High(TScrollBarInc));
    end;

    if NeedH then
    begin
      if UseRightToLeftAlignment then
        FHScroll.SetBounds(Outer.Left + CornerInset + Ord(NeedV) * BarW, Outer.Bottom - BarH,
          Max(0, Outer.Right - Outer.Left - 2 * CornerInset - Ord(NeedV) * BarW), BarH)
      else
        FHScroll.SetBounds(Outer.Left + CornerInset, Outer.Bottom - BarH,
          Max(0, Outer.Right - Outer.Left - 2 * CornerInset - Ord(NeedV) * BarW), BarH);
      FHScroll.SetParams(FScrolledLeft, 0, Max(0, FContentWidth - 1), PageH);
      FHScroll.SmallChange := Min(Max(1, EffectiveIndent), High(TScrollBarInc));
      FHScroll.LargeChange := Min(PageH, High(TScrollBarInc));
    end;

    SetScrollBarVisible(FVScroll, NeedV);
    SetScrollBarVisible(FHScroll, NeedH);
  finally
    FUpdatingScroll := False;
  end;
end;

function TModernTreeView.RowIndexAtY(Y: Integer): Integer;
var
  View: TRect;
  Offset: Int64;
  First, Last, Mid: Integer;
begin
  EnsureLayout;
  if Length(FVisibleNodes) = 0 then
    Exit(-1);
  View := ContentViewport;
  if (Y < View.Top) or (Y >= View.Bottom) then
    Exit(-1);
  Offset := Int64(FScrolledTop) + (Y - View.Top);
  if (Offset < 0) or (Offset >= FRowTops[High(FRowTops)]) then
    Exit(-1);

  First := 0;
  Last := High(FVisibleNodes);
  while First < Last do
  begin
    Mid := First + (Last - First + 1) div 2;
    if FRowTops[Mid] <= Offset then
      First := Mid
    else
      Last := Mid - 1;
  end;
  Result := First;
end;

function TModernTreeView.ComputeNodeMetrics(Node: TModernTreeNode; RowIndex: Integer;
  out Metrics: TModernTreeRowMetrics): Boolean;
var
  View: TRect;
  RowTop, RowBottom, RowH, CenterY: Integer;
  PadH, Gap, IndentPx, SignBox, SignSlot, CheckSide, LevelSteps, CursorX: Integer;
  ImgSize, StateSize: TSize;
  TextW, HiliteInset: Integer;
  RTL, ShowBtnSlot: Boolean;
  ImgIdx, SelIdx: TImageIndex;
begin
  FillChar(Metrics, SizeOf(Metrics), 0);
  if (Node = nil) or (RowIndex < 0) or (RowIndex >= Length(FVisibleNodes)) then
    Exit(False);

  View := ContentViewport;
  RowTop := Integer(EnsureRange(View.Top + FRowTops[RowIndex] - FScrolledTop,
    Int64(Low(Integer)), Int64(High(Integer))));
  RowBottom := Integer(EnsureRange(View.Top + FRowTops[RowIndex + 1] - FScrolledTop,
    Int64(Low(Integer)), Int64(High(Integer))));
  RowH := Max(1, RowBottom - RowTop);
  CenterY := RowTop + RowH div 2;

  Metrics.RowRect := Rect(View.Left, RowTop, View.Right, RowBottom);

  PadH := Scale96ToFont(6);
  Gap := Scale96ToFont(6);
  IndentPx := EffectiveIndent;
  SignBox := EffectiveExpandSignBoxSize;
  SignSlot := Max(SignBox + Scale96ToFont(4), IndentPx);
  CheckSide := EffectiveCheckBoxSize;
  RTL := UseRightToLeftAlignment;

  LevelSteps := Node.Level;
  if not (mtvoShowRoot in FOptions) and (LevelSteps > 0) then
    Dec(LevelSteps);

  ShowBtnSlot := ((mtvoShowButtons in FOptions) or (mtvoShowLines in FOptions)) and
    ((Node.Level > 0) or (mtvoShowRoot in FOptions));

  if RTL then
    CursorX := View.Right + FScrolledLeft - PadH - LevelSteps * IndentPx
  else
    CursorX := View.Left - FScrolledLeft + PadH + LevelSteps * IndentPx;

  { Expand sign slot }
  if ShowBtnSlot then
  begin
    if (mtvoShowButtons in FOptions) and Node.HasChildren then
    begin
      Metrics.HasButton := True;
      if RTL then
        Metrics.ExpandSignRect := Rect(
          CursorX - (SignSlot + SignBox) div 2,
          CenterY - SignBox div 2,
          CursorX - (SignSlot - SignBox) div 2,
          CenterY - SignBox div 2 + SignBox)
      else
        Metrics.ExpandSignRect := Rect(
          CursorX + (SignSlot - SignBox) div 2,
          CenterY - SignBox div 2,
          CursorX + (SignSlot + SignBox) div 2,
          CenterY - SignBox div 2 + SignBox);
    end;
    if RTL then
      Dec(CursorX, SignSlot)
    else
      Inc(CursorX, SignSlot);
  end;

  { Checkbox slot }
  if (mtvoShowCheckBoxes in FOptions) and Node.FShowCheckBox then
  begin
    Metrics.HasCheckBox := True;
    if RTL then
    begin
      Metrics.CheckBoxRect := Rect(CursorX - CheckSide, CenterY - CheckSide div 2,
        CursorX, CenterY - CheckSide div 2 + CheckSide);
      Dec(CursorX, CheckSide + Gap);
    end
    else
    begin
      Metrics.CheckBoxRect := Rect(CursorX, CenterY - CheckSide div 2,
        CursorX + CheckSide, CenterY - CheckSide div 2 + CheckSide);
      Inc(CursorX, CheckSide + Gap);
    end;
  end;

  { State icon slot }
  if (FStateImages <> nil) and (Node.FStateIndex >= 0) and (Node.FStateIndex < FStateImages.Count) then
  begin
    StateSize := ResolveImageSize(FStateImages, FStateImagesWidth);
    if (StateSize.cx > 0) and (StateSize.cy > 0) then
    begin
      Metrics.HasStateIcon := True;
      if RTL then
      begin
        Metrics.StateIconRect := Rect(CursorX - StateSize.cx, CenterY - StateSize.cy div 2,
          CursorX, CenterY - StateSize.cy div 2 + StateSize.cy);
        Dec(CursorX, StateSize.cx + Gap);
      end
      else
      begin
        Metrics.StateIconRect := Rect(CursorX, CenterY - StateSize.cy div 2,
          CursorX + StateSize.cx, CenterY - StateSize.cy div 2 + StateSize.cy);
        Inc(CursorX, StateSize.cx + Gap);
      end;
    end;
  end;

  { Node icon slot }
  if FImages <> nil then
  begin
    ImgIdx := Node.FImageIndex;
    SelIdx := Node.FSelectedIndex;
    if Node.FSelected and (SelIdx >= 0) then
      ImgIdx := SelIdx
    else if Node.FExpanded and (Node.FExpandedIndex >= 0) then
      ImgIdx := Node.FExpandedIndex;
    if (ImgIdx >= 0) and (ImgIdx < FImages.Count) then
    begin
      ImgSize := ResolveImageSize(FImages, FImagesWidth);
      if (ImgSize.cx > 0) and (ImgSize.cy > 0) then
      begin
        Metrics.HasIcon := True;
        if RTL then
        begin
          Metrics.IconRect := Rect(CursorX - ImgSize.cx, CenterY - ImgSize.cy div 2,
            CursorX, CenterY - ImgSize.cy div 2 + ImgSize.cy);
          Dec(CursorX, ImgSize.cx + Gap);
        end
        else
        begin
          Metrics.IconRect := Rect(CursorX, CenterY - ImgSize.cy div 2,
            CursorX + ImgSize.cx, CenterY - ImgSize.cy div 2 + ImgSize.cy);
          Inc(CursorX, ImgSize.cx + Gap);
        end;
      end;
    end;
  end;

  { Text rect }
  TextW := MeasureNodeTextWidth(Node) + Scale96ToFont(4);
  if RTL then
  begin
    Metrics.TextRect := Rect(CursorX - TextW, RowTop, CursorX, RowBottom);
    Metrics.ContentWidth := (View.Right + FScrolledLeft) - Metrics.TextRect.Left + PadH;
  end
  else
  begin
    Metrics.TextRect := Rect(CursorX, RowTop, CursorX + TextW, RowBottom);
    Metrics.ContentWidth := Metrics.TextRect.Right - (View.Left - FScrolledLeft) + PadH;
  end;

  { Highlight rect }
  HiliteInset := Scale96ToFont(2);
  if FRowSelect then
  begin
    Metrics.HighlightRect := Rect(View.Left + HiliteInset, RowTop + 1,
      Max(View.Left + HiliteInset, View.Right - HiliteInset),
      Max(RowTop + 1, RowBottom - 1));
  end
  else
  begin
    Metrics.HighlightRect := Rect(
      Metrics.TextRect.Left - Scale96ToFont(3),
      RowTop + 1,
      Metrics.TextRect.Right + Scale96ToFont(3),
      Max(RowTop + 1, RowBottom - 1));
  end;

  Result := True;
end;

function TModernTreeView.GetNodeDisplayRect(Node: TModernTreeNode; TextOnly: Boolean): TRect;
var
  M: TModernTreeRowMetrics;
begin
  if (Node = nil) or not Node.IsVisible then
    Exit(Rect(0, 0, 0, 0));
  EnsureLayout;
  if (Node.FVisibleIndex < 0) or not ComputeNodeMetrics(Node, Node.FVisibleIndex, M) then
    Exit(Rect(0, 0, 0, 0));
  if TextOnly then
    Result := M.TextRect
  else
    Result := M.RowRect;
end;

function TModernTreeView.GetNodeAt(X, Y: Integer): TModernTreeNode;
var
  RowIdx: Integer;
begin
  RowIdx := RowIndexAtY(Y);
  if (RowIdx >= 0) and (RowIdx < Length(FVisibleNodes)) then
    Result := FVisibleNodes[RowIdx]
  else
    Result := nil;
end;

function TModernTreeView.GetHitTestInfoAt(X, Y: Integer): TModernTreeHitTests;
var
  View, HitRect: TRect;
  RowIdx, Margin: Integer;
  Node: TModernTreeNode;
  M: TModernTreeRowMetrics;
  Pt: TPoint;
  RTL: Boolean;
begin
  Result := [];
  EnsureLayout;
  View := ContentViewport;
  if Y < View.Top then
    Include(Result, mthtAbove);
  if Y >= View.Bottom then
    Include(Result, mthtBelow);
  if X < View.Left then
    Include(Result, mthtToLeft);
  if X >= View.Right then
    Include(Result, mthtToRight);
  if Result <> [] then
    Exit;

  RowIdx := RowIndexAtY(Y);
  if (RowIdx < 0) or (RowIdx >= Length(FVisibleNodes)) then
  begin
    Result := [mthtNowhere];
    Exit;
  end;

  Node := FVisibleNodes[RowIdx];
  if not ComputeNodeMetrics(Node, RowIdx, M) then
  begin
    Result := [mthtNowhere];
    Exit;
  end;

  Pt := Point(X, Y);
  RTL := UseRightToLeftAlignment;
  Margin := Scale96ToFont(2);
  Include(Result, mthtOnItem);

  if M.HasButton then
  begin
    HitRect := M.ExpandSignRect;
    InflateRect(HitRect, Margin, Margin);
    if PtInRect(HitRect, Pt) then
    begin
      Include(Result, mthtOnButton);
      Exit;
    end;
  end;

  if M.HasCheckBox then
  begin
    HitRect := M.CheckBoxRect;
    InflateRect(HitRect, Margin, Margin);
    if PtInRect(HitRect, Pt) then
    begin
      Include(Result, mthtOnCheckBox);
      Exit;
    end;
  end;

  if M.HasStateIcon and PtInRect(M.StateIconRect, Pt) then
  begin
    Include(Result, mthtOnStateIcon);
    Exit;
  end;

  if M.HasIcon and PtInRect(M.IconRect, Pt) then
  begin
    Include(Result, mthtOnIcon);
    Exit;
  end;

  if PtInRect(M.TextRect, Pt) then
  begin
    Include(Result, mthtOnLabel);
    Exit;
  end;

  if RTL then
  begin
    if X > M.TextRect.Right then
      Include(Result, mthtOnIndent)
    else
      Include(Result, mthtOnRight);
  end
  else
  begin
    if X < M.TextRect.Left then
      Include(Result, mthtOnIndent)
    else
      Include(Result, mthtOnRight);
  end;
end;

{ Selection, top item, and scroll getters/setters }

function TModernTreeView.GetSelected: TModernTreeNode;
begin
  Result := FSelected;
end;

procedure TModernTreeView.SetSelected(AValue: TModernTreeNode);
begin
  if (AValue <> nil) and (AValue.Owner <> FItems) then
    Exit;
  Select(AValue, []);
end;

function TModernTreeView.GetSelectionCount: Integer;
begin
  Result := FSelections.Count;
end;

function TModernTreeView.GetSelection(AIndex: Integer): TModernTreeNode;
begin
  if (AIndex < 0) or (AIndex >= FSelections.Count) then
    raise EListError.CreateFmt(SListIndexError, [AIndex]);
  Result := TModernTreeNode(FSelections[AIndex]);
end;

function TModernTreeView.GetTopItem: TModernTreeNode;
var
  Idx: Integer;
begin
  EnsureLayout;
  if Length(FVisibleNodes) = 0 then
    Exit(nil);
  Idx := RowIndexAtY(ContentViewport.Top);
  if (Idx >= 0) and (Idx < Length(FVisibleNodes)) then
    Result := FVisibleNodes[Idx]
  else
    Result := FVisibleNodes[0];
end;

procedure TModernTreeView.SetTopItem(AValue: TModernTreeNode);
begin
  if (AValue = nil) or (AValue.Owner <> FItems) then
    Exit;
  if not AValue.IsVisible then
    AValue.ExpandParents;
  EnsureLayout;
  if (AValue.FVisibleIndex >= 0) and (AValue.FVisibleIndex < Length(FVisibleNodes)) then
    SetScrolledTop(Integer(Min(Int64(MaxInt), FRowTops[AValue.FVisibleIndex])));
end;

procedure TModernTreeView.SetScrolledTop(AValue: Integer);
var
  View: TRect;
  TotalH: Int64;
  MaxV: Integer;
begin
  EnsureLayout;
  View := ContentViewport;
  if Length(FRowTops) > 0 then
    TotalH := FRowTops[High(FRowTops)]
  else
    TotalH := 0;
  MaxV := Integer(Min(Int64(MaxInt), Max(Int64(0), TotalH - Max(1, View.Bottom - View.Top))));
  AValue := EnsureRange(AValue, 0, MaxV);
  if FScrolledTop = AValue then
    Exit;
  FScrolledTop := AValue;
  if (FVScroll <> nil) and not FUpdatingScroll then
  begin
    FUpdatingScroll := True;
    try
      FVScroll.Position := FScrolledTop;
    finally
      FUpdatingScroll := False;
    end;
  end;
  Invalidate;
end;

procedure TModernTreeView.SetScrolledLeft(AValue: Integer);
var
  View: TRect;
  MaxH: Integer;
begin
  EnsureLayout;
  View := ContentViewport;
  MaxH := Max(0, FContentWidth - Max(1, View.Right - View.Left));
  AValue := EnsureRange(AValue, 0, MaxH);
  if FScrolledLeft = AValue then
    Exit;
  FScrolledLeft := AValue;
  if (FHScroll <> nil) and not FUpdatingScroll then
  begin
    FUpdatingScroll := True;
    try
      FHScroll.Position := FScrolledLeft;
    finally
      FUpdatingScroll := False;
    end;
  end;
  Invalidate;
end;

function TModernTreeView.GetVisibleRowCount: Integer;
begin
  EnsureLayout;
  Result := Length(FVisibleNodes);
end;

procedure TModernTreeView.EnsureNodeVisible(Node: TModernTreeNode);
var
  View: TRect;
  NodeTop, NodeBottom, ViewH: Int64;
begin
  if (Node = nil) or (Node.Owner <> FItems) then
    Exit;
  if not Node.IsVisible then
    Node.ExpandParents;
  EnsureLayout;
  if (Node.FVisibleIndex < 0) or (Node.FVisibleIndex >= Length(FVisibleNodes)) then
    Exit;
  View := ContentViewport;
  ViewH := Max(1, View.Bottom - View.Top);
  NodeTop := FRowTops[Node.FVisibleIndex];
  NodeBottom := FRowTops[Node.FVisibleIndex + 1];
  if NodeTop < FScrolledTop then
    SetScrolledTop(Integer(Min(Int64(MaxInt), NodeTop)))
  else if NodeBottom > FScrolledTop + ViewH then
    SetScrolledTop(Integer(Min(Int64(MaxInt), NodeBottom - ViewH)));
end;

procedure TModernTreeView.ClearNodeReferences(Node: TModernTreeNode);
begin
  if Node = nil then
    Exit;
  if Node.FSelected then
  begin
    Node.FSelected := False;
    if FSelections <> nil then
      FSelections.Remove(Node);
  end;
  if FSelected = Node then
  begin
    if (FSelections <> nil) and (FSelections.Count > 0) then
      FSelected := TModernTreeNode(FSelections[0])
    else
      FSelected := nil;
  end;
  if FAnchorNode = Node then
    FAnchorNode := nil;
  if FHotNode = Node then
  begin
    FHotNode := nil;
    FHotOnButton := False;
  end;
  if FInsertMarkNode = Node then
  begin
    FInsertMarkNode := nil;
    FInsertMarkType := mtimNone;
  end;
end;

procedure TModernTreeView.InternalSetNodeSelectedFlag(Node: TModernTreeNode; AValue: Boolean);
begin
  if (Node = nil) or (Node.FSelected = AValue) then
    Exit;
  Node.FSelected := AValue;
  if AValue then
  begin
    if FSelections.IndexOf(Node) < 0 then
      FSelections.Add(Node);
  end
  else
    FSelections.Remove(Node);
end;

procedure TModernTreeView.ClearSelection(KeepPrimary: Boolean);
var
  I: Integer;
  Node: TModernTreeNode;
  ChangedAny: Boolean;
begin
  ChangedAny := False;
  for I := FSelections.Count - 1 downto 0 do
  begin
    Node := TModernTreeNode(FSelections[I]);
    if KeepPrimary and (Node = FSelected) then
      Continue;
    Node.FSelected := False;
    FSelections.Delete(I);
    ChangedAny := True;
  end;
  if not KeepPrimary then
  begin
    if FSelected <> nil then
      ChangedAny := True;
    FSelected := nil;
    FAnchorNode := nil;
  end;
  if ChangedAny then
  begin
    Invalidate;
    if not KeepPrimary then
      Change(nil);
    DoSelectionChanged;
  end;
end;

procedure TModernTreeView.InternalApplyAutoExpand(Node: TModernTreeNode);
var
  Sib: TModernTreeNode;
begin
  if not FAutoExpand or (Node = nil) then
    Exit;
  { Collapse expanded siblings before expanding the active node }
  Sib := Node.GetPrevSibling;
  while Sib <> nil do
  begin
    if Sib.FExpanded then
      Sib.Collapse(False);
    Sib := Sib.GetPrevSibling;
  end;
  Sib := Node.GetNextSibling;
  while Sib <> nil do
  begin
    if Sib.FExpanded then
      Sib.Collapse(False);
    Sib := Sib.GetNextSibling;
  end;
  if Node.HasChildren and not Node.FExpanded then
    Node.Expand(False);
end;

procedure TModernTreeView.InternalSelectNode(Node: TModernTreeNode;
  Shift: TShiftState; FromUser: Boolean);
var
  DoCtrl, DoShift, PrimaryChanged, SelSetChanged: Boolean;
  I, FirstIdx, LastIdx: Integer;
  RangeNode, PrevPrimary, AnchorRef: TModernTreeNode;
begin
  if FChangingSelection or (csDestroying in ComponentState) then
    Exit;
  if (Node <> nil) and (Node.Owner <> FItems) then
    Exit;
  if (Node <> nil) and not Node.FVisible then
    Exit;

  FChangingSelection := True;
  try
    if (Node <> FSelected) and not CanChange(Node) then
      Exit;
    if csDestroying in ComponentState then
      Exit;

    PrevPrimary := FSelected;
    SelSetChanged := False;

    DoShift := FromUser and FMultiSelect and (mtmsShiftSelect in FMultiSelectStyle) and
      (ssShift in Shift) and (FAnchorNode <> nil) and (Node <> nil);
    DoCtrl := FromUser and FMultiSelect and (mtmsControlSelect in FMultiSelectStyle) and
      ((ssCtrl in Shift) or (ssMeta in Shift)) and not DoShift and (Node <> nil);

    if DoShift then
    begin
      EnsureLayout;
      AnchorRef := FAnchorNode;
      if (mtmsSiblingOnly in FMultiSelectStyle) and (AnchorRef.FParent <> Node.FParent) then
      begin
        { Restrict shift-range to siblings of anchor }
        DoShift := False;
      end;
    end;

    if DoShift then
    begin
      if (mtmsVisibleOnly in FMultiSelectStyle) then
      begin
        FirstIdx := Min(FAnchorNode.FVisibleIndex, Node.FVisibleIndex);
        LastIdx := Max(FAnchorNode.FVisibleIndex, Node.FVisibleIndex);
        if (FirstIdx >= 0) and (LastIdx >= 0) then
        begin
          for I := FSelections.Count - 1 downto 0 do
          begin
            RangeNode := TModernTreeNode(FSelections[I]);
            if (RangeNode.FVisibleIndex < FirstIdx) or (RangeNode.FVisibleIndex > LastIdx) or
               ((mtmsSiblingOnly in FMultiSelectStyle) and (RangeNode.FParent <> FAnchorNode.FParent)) then
            begin
              RangeNode.FSelected := False;
              FSelections.Delete(I);
              SelSetChanged := True;
            end;
          end;
          for I := FirstIdx to LastIdx do
          begin
            RangeNode := FVisibleNodes[I];
            if (mtmsSiblingOnly in FMultiSelectStyle) and (RangeNode.FParent <> FAnchorNode.FParent) then
              Continue;
            if not RangeNode.FSelected then
            begin
              InternalSetNodeSelectedFlag(RangeNode, True);
              SelSetChanged := True;
            end;
          end;
        end;
      end
      else
      begin
        FirstIdx := Min(FAnchorNode.AbsoluteIndex, Node.AbsoluteIndex);
        LastIdx := Max(FAnchorNode.AbsoluteIndex, Node.AbsoluteIndex);
        FItems.EnsureAllNodesCache;
        for I := FSelections.Count - 1 downto 0 do
        begin
          RangeNode := TModernTreeNode(FSelections[I]);
          if (RangeNode.FAbsoluteIndex < FirstIdx) or (RangeNode.FAbsoluteIndex > LastIdx) or
             ((mtmsSiblingOnly in FMultiSelectStyle) and (RangeNode.FParent <> FAnchorNode.FParent)) then
          begin
            RangeNode.FSelected := False;
            FSelections.Delete(I);
            SelSetChanged := True;
          end;
        end;
        for I := FirstIdx to LastIdx do
        begin
          RangeNode := FItems.FAllNodes[I];
          if not RangeNode.FVisible then
            Continue;
          if (mtmsSiblingOnly in FMultiSelectStyle) and (RangeNode.FParent <> FAnchorNode.FParent) then
            Continue;
          if not RangeNode.FSelected then
          begin
            InternalSetNodeSelectedFlag(RangeNode, True);
            SelSetChanged := True;
          end;
        end;
      end;
      FSelected := Node;
    end
    else if DoCtrl then
    begin
      if (mtmsSiblingOnly in FMultiSelectStyle) and (FSelections.Count > 0) and
         (TModernTreeNode(FSelections[0]).FParent <> Node.FParent) then
      begin
        { Sibling-only constraint: clear other-parent selection before selecting }
        for I := FSelections.Count - 1 downto 0 do
        begin
          RangeNode := TModernTreeNode(FSelections[I]);
          RangeNode.FSelected := False;
          FSelections.Delete(I);
          SelSetChanged := True;
        end;
        InternalSetNodeSelectedFlag(Node, True);
        FSelected := Node;
        FAnchorNode := Node;
        SelSetChanged := True;
      end
      else
      begin
        InternalSetNodeSelectedFlag(Node, not Node.FSelected);
        SelSetChanged := True;
        if Node.FSelected then
          FSelected := Node
        else if FSelected = Node then
        begin
          if FSelections.Count > 0 then
            FSelected := TModernTreeNode(FSelections[FSelections.Count - 1])
          else
            FSelected := nil;
        end;
        FAnchorNode := Node;
      end;
    end
    else
    begin
      for I := FSelections.Count - 1 downto 0 do
      begin
        RangeNode := TModernTreeNode(FSelections[I]);
        if RangeNode <> Node then
        begin
          RangeNode.FSelected := False;
          FSelections.Delete(I);
          SelSetChanged := True;
        end;
      end;
      if Node <> nil then
      begin
        if not Node.FSelected then
        begin
          InternalSetNodeSelectedFlag(Node, True);
          SelSetChanged := True;
        end;
      end;
      FSelected := Node;
      FAnchorNode := Node;
    end;

    PrimaryChanged := FSelected <> PrevPrimary;
    if Node <> nil then
      EnsureNodeVisible(Node);

    if FromUser and (Node <> nil) and (Node = FSelected) then
      InternalApplyAutoExpand(Node);

    if PrimaryChanged or SelSetChanged then
    begin
      Invalidate;
      if PrimaryChanged then
        Change(FSelected);
      DoSelectionChanged;
    end;
  finally
    FChangingSelection := False;
  end;
end;

procedure TModernTreeView.Select(Node: TModernTreeNode; ShiftState: TShiftState);
begin
  InternalSelectNode(Node, ShiftState, ShiftState <> []);
end;

function TModernTreeView.SelectNodeByText(const AText: string): Boolean;
var
  Node: TModernTreeNode;
begin
  Node := Items.FindNodeWithText(AText);
  if Node = nil then Exit(False);
  Selected := Node;
  Result := Selected = Node;
end;

procedure TModernTreeView.Select(const Nodes: array of TModernTreeNode);
var
  I: Integer;
  FirstValid: TModernTreeNode;
  ChangedAny: Boolean;
begin
  ChangedAny := FSelections.Count > 0;
  for I := FSelections.Count - 1 downto 0 do
  begin
    TModernTreeNode(FSelections[I]).FSelected := False;
    FSelections.Delete(I);
  end;
  FirstValid := nil;
  for I := Low(Nodes) to High(Nodes) do
  begin
    if (Nodes[I] = nil) or (Nodes[I].Owner <> FItems) then
      Continue;
    if (not FMultiSelect) and (FirstValid <> nil) then
      Break;
    if (mtmsSiblingOnly in FMultiSelectStyle) and (FirstValid <> nil) and
       (Nodes[I].FParent <> FirstValid.FParent) then
      Continue;
    if (mtmsVisibleOnly in FMultiSelectStyle) and not Nodes[I].IsVisible then
      Continue;
    InternalSetNodeSelectedFlag(Nodes[I], True);
    if FirstValid = nil then
      FirstValid := Nodes[I];
    ChangedAny := True;
  end;
  FSelected := FirstValid;
  FAnchorNode := FirstValid;
  if ChangedAny then
  begin
    Invalidate;
    Change(FSelected);
    DoSelectionChanged;
  end;
end;

{ Expand/collapse/sort/insert-mark helpers }

procedure TModernTreeView.BeginUpdate;
begin
  FItems.BeginUpdate;
end;

procedure TModernTreeView.EndUpdate;
begin
  FItems.EndUpdate;
end;

procedure TModernTreeView.FullExpand;
var
  I: Integer;
begin
  BeginUpdate;
  try
    for I := 0 to FItems.TopLvlCount - 1 do
      FItems.TopLvlItems[I].Expand(True);
  finally
    EndUpdate;
  end;
end;

procedure TModernTreeView.FullCollapse;
var
  I: Integer;
begin
  BeginUpdate;
  try
    for I := 0 to FItems.TopLvlCount - 1 do
      FItems.TopLvlItems[I].Collapse(True);
  finally
    EndUpdate;
  end;
end;

function TModernTreeView.DefaultCompareNodes(Node1, Node2: TModernTreeNode): Integer;
begin
  Result := CompareNodes(Node1, Node2);
end;

function TModernTreeView.CompareNodes(Node1, Node2: TModernTreeNode): Integer;
var
  P1, P2: PtrUInt;
begin
  Result := 0;
  if Assigned(FOnCompare) then
  begin
    FOnCompare(Self, Node1, Node2, Result);
    Exit;
  end;
  case FSortType of
    mtstData:
      begin
        P1 := PtrUInt(Node1.FData);
        P2 := PtrUInt(Node2.FData);
        if P1 < P2 then Result := -1
        else if P1 > P2 then Result := 1
        else Result := 0;
      end;
    mtstBoth:
      begin
        Result := UTF8CompareText(Node1.FText, Node2.FText);
        if Result = 0 then
        begin
          P1 := PtrUInt(Node1.FData);
          P2 := PtrUInt(Node2.FData);
          if P1 < P2 then Result := -1
          else if P1 > P2 then Result := 1;
        end;
      end;
    else
      Result := UTF8CompareText(Node1.FText, Node2.FText);
  end;
end;

procedure TModernTreeView.SortChildList(List: TFPList;
  SortProc: TModernTreeNodeCompare; Recurse: Boolean);

  procedure QuickSort(L, R: Integer);
  var
    I, J: Integer;
    Pivot, Temp: TModernTreeNode;
  begin
    repeat
      I := L;
      J := R;
      Pivot := TModernTreeNode(List[(L + R) shr 1]);
      repeat
        while SortProc(TModernTreeNode(List[I]), Pivot) < 0 do
          Inc(I);
        while SortProc(TModernTreeNode(List[J]), Pivot) > 0 do
          Dec(J);
        if I <= J then
        begin
          Temp := TModernTreeNode(List[I]);
          List[I] := List[J];
          List[J] := Temp;
          Inc(I);
          Dec(J);
        end;
      until I > J;
      if L < J then
        QuickSort(L, J);
      L := I;
    until I >= R;
  end;

var
  K: Integer;
begin
  if not Assigned(SortProc) then
    SortProc := @DefaultCompareNodes;
  if List.Count > 1 then
    QuickSort(0, List.Count - 1);
  if Recurse then
    for K := 0 to List.Count - 1 do
      SortChildList(TModernTreeNode(List[K]).FChildren, SortProc, True);
end;

function TModernTreeView.AlphaSort: Boolean;
begin
  Result := CustomSort(nil);
end;

function TModernTreeView.CustomSort(SortProc: TModernTreeNodeCompare): Boolean;
begin
  if FItems.Count <= 1 then
    Exit(False);
  BeginUpdate;
  try
    SortChildList(FItems.FRootNodes, SortProc, True);
    FItems.MarkStructureDirty;
    Result := True;
  finally
    EndUpdate;
  end;
end;

procedure TModernTreeView.SetInsertMark(Node: TModernTreeNode;
  MarkType: TModernTreeInsertMarkType);
begin
  if Node = nil then
    MarkType := mtimNone;
  if (FInsertMarkNode = Node) and (FInsertMarkType = MarkType) then
    Exit;
  FInsertMarkNode := Node;
  FInsertMarkType := MarkType;
  Invalidate;
end;

procedure TModernTreeView.SetInsertMarkAt(X, Y: Integer);
var
  Node: TModernTreeNode;
  R: TRect;
  RelY, RowH: Integer;
begin
  Node := GetNodeAt(X, Y);
  if Node = nil then
  begin
    SetInsertMark(nil, mtimNone);
    Exit;
  end;
  R := Node.DisplayRect(False);
  RowH := Max(1, R.Bottom - R.Top);
  RelY := Y - R.Top;
  if RelY < RowH div 4 then
    SetInsertMark(Node, mtimAbove)
  else if RelY > (RowH * 3) div 4 then
    SetInsertMark(Node, mtimBelow)
  else
    SetInsertMark(Node, mtimOn);
end;

{ Virtual extension points }

function TModernTreeView.CreateNode: TModernTreeNode;
var
  NodeClass: TModernTreeNodeClass;
begin
  NodeClass := TModernTreeNode;
  if Assigned(FOnCreateNodeClass) then
    FOnCreateNodeClass(Self, NodeClass);
  if NodeClass = nil then
    NodeClass := TModernTreeNode;
  Result := NodeClass.Create(FItems);
end;

function TModernTreeView.CanChange(Node: TModernTreeNode): Boolean;
begin
  Result := True;
  if Assigned(FOnChanging) then
    FOnChanging(Self, Node, Result);
end;

procedure TModernTreeView.Change(Node: TModernTreeNode);
begin
  if Assigned(FOnChange) then
    FOnChange(Self, Node);
end;

procedure TModernTreeView.DoSelectionChanged;
begin
  if Assigned(FOnSelectionChanged) then
    FOnSelectionChanged(Self);
end;

function TModernTreeView.CanExpand(Node: TModernTreeNode): Boolean;
begin
  Result := True;
  if Assigned(FOnExpanding) then
    FOnExpanding(Self, Node, Result);
end;

procedure TModernTreeView.Expand(Node: TModernTreeNode);
begin
  if Assigned(FOnExpanded) then
    FOnExpanded(Self, Node);
end;

function TModernTreeView.CanCollapse(Node: TModernTreeNode): Boolean;
begin
  Result := True;
  if Assigned(FOnCollapsing) then
    FOnCollapsing(Self, Node, Result);
end;

procedure TModernTreeView.Collapse(Node: TModernTreeNode);
begin
  if Assigned(FOnCollapsed) then
    FOnCollapsed(Self, Node);
end;

function TModernTreeView.CanCheck(Node: TModernTreeNode; NewState: TCheckBoxState): Boolean;
begin
  Result := True;
  if Assigned(FOnCheckChanging) then
    FOnCheckChanging(Self, Node, NewState, Result);
end;

procedure TModernTreeView.DoNodeCheck(Node: TModernTreeNode);
begin
  if Assigned(FOnNodeCheck) then
    FOnNodeCheck(Self, Node);
end;

procedure TModernTreeView.Delete(Node: TModernTreeNode);
begin
  if Assigned(FOnDeletion) then
    FOnDeletion(Self, Node);
end;

procedure TModernTreeView.Added(Node: TModernTreeNode);
begin
  if Assigned(FOnAddition) then
    FOnAddition(Self, Node);
end;

procedure TModernTreeView.GetNodeImageIndex(Node: TModernTreeNode);
begin
  if Assigned(FOnGetImageIndex) then
    FOnGetImageIndex(Self, Node);
end;

procedure TModernTreeView.GetNodeSelectedIndex(Node: TModernTreeNode);
begin
  if Assigned(FOnGetSelectedIndex) then
    FOnGetSelectedIndex(Self, Node);
end;

function TModernTreeView.DoCustomDrawItem(Node: TModernTreeNode;
  State: TModernTreeDrawStates): Boolean;
begin
  Result := True;
  if Assigned(FOnCustomDrawItem) then
    FOnCustomDrawItem(Self, Node, State, Result);
end;

function TModernTreeView.DoAdvancedCustomDrawItem(Node: TModernTreeNode;
  State: TModernTreeDrawStates; Stage: TModernTreeDrawStage;
  var PaintImages: Boolean): Boolean;
begin
  Result := True;
  if Assigned(FOnAdvancedCustomDrawItem) then
    FOnAdvancedCustomDrawItem(Self, Node, State, Stage, PaintImages, Result);
end;

{ Checkbox & expand user actions }

function TModernTreeView.NextCheckState(ACurrent: TCheckBoxState): TCheckBoxState;
begin
  case ACurrent of
    cbUnchecked:
      Result := cbChecked;
    cbChecked:
      if FAllowGrayed then
        Result := cbGrayed
      else
        Result := cbUnchecked;
    else
      Result := cbUnchecked;
  end;
end;

procedure TModernTreeView.ToggleNodeCheckByUser(Node: TModernTreeNode);
var
  Previous, NextState: TCheckBoxState;
begin
  if FReadOnly or FChangingCheck or (Node = nil) or not IsEnabled or not Node.FEnabled or
     not Node.FShowCheckBox or not (mtvoShowCheckBoxes in FOptions) then
    Exit;
  Previous := Node.FCheckState;
  NextState := NextCheckState(Previous);
  FChangingCheck := True;
  try
    if not CanCheck(Node, NextState) then
      Exit;
    if FReadOnly or (csDestroying in ComponentState) or Node.FDeleting or not IsEnabled or not Node.FEnabled then
      Exit;
    if Node.FCheckState <> Previous then
      Exit;
    if (NextState = cbGrayed) and not FAllowGrayed then
      NextState := cbUnchecked;
    Node.CheckState := NextState;
    if (csDestroying in ComponentState) or Node.FDeleting then
      Exit;
    DoNodeCheck(Node);
  finally
    FChangingCheck := False;
  end;
end;

function TModernTreeView.ToggleNodeExpandByUser(Node: TModernTreeNode;
  Recurse: Boolean): Boolean;
begin
  Result := False;
  if (Node = nil) or not Node.HasChildren then
    Exit;
  if Node.FExpanded then
    Node.Collapse(Recurse)
  else
    Node.Expand(Recurse);
  Result := True;
end;

{ Painting }

function TModernTreeView.ComputeNodeDrawStates(Node: TModernTreeNode): TModernTreeDrawStates;
begin
  Result := [];
  if Node = nil then
    Exit;
  if Node.FSelected then
    Include(Result, mtdsSelected);
  if Focused and (Node = FSelected) then
    Include(Result, mtdsFocused);
  if FHotTrack and (Node = FHotNode) then
    Include(Result, mtdsHot);
  if not Node.IsEffectivelyEnabled then
    Include(Result, mtdsDisabled);
  if Node.FCheckState = cbChecked then
    Include(Result, mtdsChecked)
  else if Node.FCheckState = cbGrayed then
    Include(Result, mtdsGrayed);
  if Node.FExpanded then
    Include(Result, mtdsExpanded);
end;

procedure TModernTreeView.PaintTreeLines(Node: TModernTreeNode;
  const Metrics: TModernTreeRowMetrics; LineColor: TColor; RightToLeft: Boolean);
var
  View: TRect;
  PadH, IndentPx, SignBox, SignSlot, LevelStart, L, CenterX, CenterY, RowTop, RowBottom: Integer;
  TargetX, HalfGap: Integer;
  Ancestors: array of TModernTreeNode;
  P: TModernTreeNode;
  LevelCount, I: Integer;
begin
  if not (mtvoShowLines in FOptions) then
    Exit;
  if (Node.Level = 0) and not (mtvoShowRoot in FOptions) then
    Exit;

  View := ContentViewport;
  PadH := Scale96ToFont(6);
  IndentPx := EffectiveIndent;
  SignBox := EffectiveExpandSignBoxSize;
  SignSlot := Max(SignBox + Scale96ToFont(4), IndentPx);
  RowTop := Metrics.RowRect.Top;
  RowBottom := Metrics.RowRect.Bottom;
  CenterY := RowTop + (RowBottom - RowTop) div 2;

  LevelCount := Node.Level;
  SetLength(Ancestors, LevelCount + 1);
  P := Node;
  for I := LevelCount downto 0 do
  begin
    Ancestors[I] := P;
    P := P.FParent;
  end;

  Canvas.Pen.Style := FTreeLinePenStyle;
  Canvas.Pen.Color := LineColor;
  Canvas.Pen.Width := Max(1, Scale96ToFont(1));

  if mtvoShowRoot in FOptions then
    LevelStart := 0
  else
    LevelStart := 1;

  { Ancestor continuation lines }
  for L := LevelStart to LevelCount - 1 do
  begin
    if Ancestors[L].GetNextVisibleSibling <> nil then
    begin
      if RightToLeft then
        CenterX := View.Right + FScrolledLeft - PadH - (L - LevelStart) * IndentPx - SignSlot div 2
      else
        CenterX := View.Left - FScrolledLeft + PadH + (L - LevelStart) * IndentPx + SignSlot div 2;
      Canvas.MoveTo(CenterX, RowTop);
      Canvas.LineTo(CenterX, RowBottom);
    end;
  end;

  { Current node vertical & horizontal connector }
  if RightToLeft then
    CenterX := View.Right + FScrolledLeft - PadH - (LevelCount - LevelStart) * IndentPx - SignSlot div 2
  else
    CenterX := View.Left - FScrolledLeft + PadH + (LevelCount - LevelStart) * IndentPx + SignSlot div 2;

  HalfGap := 0;
  if Metrics.HasButton then
    HalfGap := (Metrics.ExpandSignRect.Bottom - Metrics.ExpandSignRect.Top) div 2 + Scale96ToFont(1);

  { Upper vertical segment }
  if (Node.Level > 0) or (Node.GetPrevVisibleSibling <> nil) then
  begin
    if CenterY - HalfGap > RowTop then
    begin
      Canvas.MoveTo(CenterX, RowTop);
      Canvas.LineTo(CenterX, CenterY - HalfGap);
    end;
  end;

  { Lower vertical segment }
  if Node.GetNextVisibleSibling <> nil then
  begin
    if CenterY + HalfGap < RowBottom then
    begin
      Canvas.MoveTo(CenterX, CenterY + HalfGap);
      Canvas.LineTo(CenterX, RowBottom);
    end;
  end;

  { Horizontal connector toward content }
  if RightToLeft then
  begin
    TargetX := CenterX - SignSlot div 2;
    if CenterX - HalfGap > TargetX then
    begin
      Canvas.MoveTo(CenterX - HalfGap, CenterY);
      Canvas.LineTo(TargetX, CenterY);
    end;
  end
  else
  begin
    TargetX := CenterX + SignSlot div 2;
    if CenterX + HalfGap < TargetX then
    begin
      Canvas.MoveTo(CenterX + HalfGap, CenterY);
      Canvas.LineTo(TargetX, CenterY);
    end;
  end;
end;

procedure TModernTreeView.PaintExpandSign(Node: TModernTreeNode; const SignRect: TRect;
  SignColor, Backdrop: TColor; RightToLeft: Boolean);
var
  CX, CY, Side, HalfSpan, HalfDepth, StrokeW, InnerPad: Integer;
  A, B, C: TPoint;
  Dir: TModernChevronDirection;
  ScaleF: Double;
  BoxR: TRect;
begin
  if IsRectEmpty(SignRect) then
    Exit;
  Side := Min(SignRect.Right - SignRect.Left, SignRect.Bottom - SignRect.Top);
  if Side < 4 then
    Exit;
  CX := (SignRect.Left + SignRect.Right) div 2;
  CY := (SignRect.Top + SignRect.Bottom) div 2;
  StrokeW := Max(1, Scale96ToFont(1));
  ScaleF := GetCanvasScaleFactor;

  case FExpandSignType of
    mtesAngleBracket:
      begin
        HalfSpan := Max(2, (Side * 3) div 10);
        HalfDepth := Max(1, (Side * 2) div 10);
        if Node.FExpanded then
          Dir := mcdDown
        else if RightToLeft then
          Dir := mcdLeft
        else
          Dir := mcdRight;
        DrawModernChevron(Canvas, SignRect, HalfSpan, HalfDepth,
          Max(1, Round(StrokeW * 1.4)), SignColor, Dir, ScaleF);
      end;

    mtesArrowFill:
      begin
        HalfSpan := Max(2, (Side * 3) div 10);
        HalfDepth := Max(2, (Side * 3) div 10);
        if Node.FExpanded then
        begin
          A := Point(CX - HalfSpan, CY - HalfDepth div 2);
          B := Point(CX + HalfSpan, CY - HalfDepth div 2);
          C := Point(CX, CY + HalfDepth);
        end
        else if RightToLeft then
        begin
          A := Point(CX + HalfDepth div 2, CY - HalfSpan);
          B := Point(CX + HalfDepth div 2, CY + HalfSpan);
          C := Point(CX - HalfDepth, CY);
        end
        else
        begin
          A := Point(CX - HalfDepth div 2, CY - HalfSpan);
          B := Point(CX - HalfDepth div 2, CY + HalfSpan);
          C := Point(CX + HalfDepth, CY);
        end;
        DrawModernTriangle(Canvas, A, B, C, SignColor, Backdrop, ScaleF);
      end;

    mtesArrow:
      begin
        HalfSpan := Max(2, (Side * 3) div 10);
        HalfDepth := Max(2, (Side * 3) div 10);
        Canvas.Pen.Style := psSolid;
        Canvas.Pen.Color := SignColor;
        Canvas.Pen.Width := StrokeW;
        Canvas.Brush.Style := bsClear;
        if Node.FExpanded then
        begin
          A := Point(CX - HalfSpan, CY - HalfDepth div 2);
          B := Point(CX + HalfSpan, CY - HalfDepth div 2);
          C := Point(CX, CY + HalfDepth);
        end
        else if RightToLeft then
        begin
          A := Point(CX + HalfDepth div 2, CY - HalfSpan);
          B := Point(CX + HalfDepth div 2, CY + HalfSpan);
          C := Point(CX - HalfDepth, CY);
        end
        else
        begin
          A := Point(CX - HalfDepth div 2, CY - HalfSpan);
          B := Point(CX - HalfDepth div 2, CY + HalfSpan);
          C := Point(CX + HalfDepth, CY);
        end;
        Canvas.Polygon([A, B, C]);
      end;

    mtesPlusMinus:
      begin
        BoxR := Rect(CX - Side div 2, CY - Side div 2,
          CX - Side div 2 + Side, CY - Side div 2 + Side);
        DrawModernRoundedRect(Canvas, BoxR, Max(1, Scale96ToFont(2)), StrokeW,
          Backdrop, SignColor, Backdrop, ScaleF);
        InnerPad := Max(2, Side div 4);
        Canvas.Pen.Style := psSolid;
        Canvas.Pen.Color := SignColor;
        Canvas.Pen.Width := StrokeW;
        Canvas.MoveTo(BoxR.Left + InnerPad, CY);
        Canvas.LineTo(BoxR.Right - InnerPad, CY);
        if not Node.FExpanded then
        begin
          Canvas.MoveTo(CX, BoxR.Top + InnerPad);
          Canvas.LineTo(CX, BoxR.Bottom - InnerPad);
        end;
      end;
  end;
end;

procedure TModernTreeView.PaintNodeCheckBox(Node: TModernTreeNode; const BoxRect: TRect;
  RowSelected: Boolean; Palette: TModernTheme);
var
  Diameter, Stroke, MarkStroke: Integer;
  BoxEnabled: Boolean;
begin
  if IsRectEmpty(BoxRect) then
    Exit;
  BoxEnabled := Node.IsEffectivelyEnabled;
  Diameter := Min(Scale96ToFont(FCheckBoxCornerRadius) * 2,
    Min(BoxRect.Right - BoxRect.Left, BoxRect.Bottom - BoxRect.Top));
  Stroke := Max(1, Scale96ToFont(1));
  MarkStroke := Max(2, Scale96ToFont(2));
  DrawModernCheckBox(Canvas, BoxRect, Node.FCheckState, BoxEnabled, Palette,
    Diameter, Stroke, MarkStroke, FCheckBoxColor, FCheckBoxBorderColor,
    FCheckBoxCheckedColor, FCheckBoxMarkColor);

  { Keep checked box distinct when local selection and checked colors coincide }
  if RowSelected and (Palette = nil) and (Node.FCheckState <> cbUnchecked) and
     (ColorToRGB(FCheckBoxCheckedColor) = ColorToRGB(FSelectionColor)) then
  begin
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Style := psSolid;
    Canvas.Pen.Width := Stroke;
    Canvas.Pen.Color := FSelectionFontColor;
    Canvas.RoundRect(BoxRect, Diameter, Diameter);
  end;
end;

procedure TModernTreeView.PaintInsertMark;
var
  M: TModernTreeRowMetrics;
  Palette: TModernTheme;
  MarkColor: TColor;
  Y, Thick, Cap: Integer;
begin
  if (FInsertMarkNode = nil) or (FInsertMarkType = mtimNone) or not FInsertMarkNode.IsVisible then
    Exit;
  if (FInsertMarkNode.FVisibleIndex < 0) or
     not ComputeNodeMetrics(FInsertMarkNode, FInsertMarkNode.FVisibleIndex, M) then
    Exit;

  Palette := ActivePalette;
  if Palette <> nil then
    MarkColor := Palette.FocusColor
  else
    MarkColor := FSelectionColor;

  Thick := Max(2, Scale96ToFont(2));
  Cap := Max(3, Scale96ToFont(3));

  if FInsertMarkType = mtimOn then
  begin
    DrawModernRoundedRect(Canvas, M.HighlightRect,
      Min(Scale96ToFont(FItemCornerRadius),
        Min(M.HighlightRect.Right - M.HighlightRect.Left,
            M.HighlightRect.Bottom - M.HighlightRect.Top) div 2),
      Thick, clNone, MarkColor, clNone, GetCanvasScaleFactor);
    Exit;
  end;

  if FInsertMarkType = mtimAbove then
    Y := M.RowRect.Top
  else
    Y := M.RowRect.Bottom - Thick;

  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := MarkColor;
  Canvas.FillRect(Rect(M.HighlightRect.Left, Y, M.HighlightRect.Right, Y + Thick));
  Canvas.FillRect(Rect(M.HighlightRect.Left, Y - Cap div 2,
    M.HighlightRect.Left + Thick, Y + Thick + Cap div 2));
  Canvas.FillRect(Rect(M.HighlightRect.Right - Thick, Y - Cap div 2,
    M.HighlightRect.Right, Y + Thick + Cap div 2));
end;

procedure TModernTreeView.PaintNodes;
var
  View, RowRect, HiliteR, TextR: TRect;
  I, FirstVis, HiliteRadius, TextWidth: Integer;
  Node: TModernTreeNode;
  M: TModernTreeRowMetrics;
  State: TModernTreeDrawStates;
  Palette: TModernTheme;
  Surface, SelFill, SelText, HotFill, NormalText, DisabledText: TColor;
  SepColor, LineColor, SignColor, RowBg, TextColor: TColor;
  ShowSelection, RowIsSelected, RowIsHot, PaintImages, DefaultDraw, RTL: Boolean;
  TextStyle: TTextStyle;
  DisplayText: string;
  ImgIdx, OverlayIdx: TImageIndex;
  Res: TScaledImageListResolution;
begin
  EnsureLayout;
  View := ContentViewport;
  if IsRectEmpty(View) or (Length(FVisibleNodes) = 0) then
    Exit;

  Palette := ActivePalette;
  RTL := UseRightToLeftAlignment;

  if Palette <> nil then
  begin
    Surface := Palette.WindowColor;
    NormalText := Palette.TextColor;
    DisabledText := Palette.MutedTextColor;
    SelFill := Palette.SelectionColor;
    if Palette.SelectionTextColor <> clDefault then
      SelText := Palette.SelectionTextColor
    else
      SelText := Palette.TextColor;
    HotFill := Palette.HoverColor;
    SepColor := Palette.EffectiveDividerColor;
    LineColor := ModernBlendColor(ColorToRGB(Surface), ColorToRGB(Palette.BorderColor), 50);
    SignColor := Palette.MutedTextColor;
  end
  else
  begin
    Surface := GetColorResolvingParent;
    NormalText := Font.Color;
    DisabledText := FDisabledFontColor;
    SelFill := FSelectionColor;
    SelText := FSelectionFontColor;
    if FHotTrackColor <> clDefault then
      HotFill := FHotTrackColor
    else
      HotFill := ModernBlendColor(ColorToRGB(Surface), ColorToRGB(FSelectionColor), 14);
    SepColor := FSeparatorColor;
    LineColor := FTreeLineColor;
    SignColor := FExpandSignColor;
  end;

  ShowSelection := Focused or not FHideSelection;

  TextStyle := Canvas.TextStyle;
  TextStyle.Layout := tlCenter;
  TextStyle.SingleLine := True;
  TextStyle.Clipping := True;
  TextStyle.EndEllipsis := False;
  TextStyle.Opaque := False;
  TextStyle.ShowPrefix := False;
  TextStyle.RightToLeft := UseRightToLeftReading;
  if RTL then
    TextStyle.Alignment := taRightJustify
  else
    TextStyle.Alignment := taLeftJustify;

  FirstVis := RowIndexAtY(View.Top);
  if FirstVis < 0 then
    FirstVis := 0;

  for I := FirstVis to High(FVisibleNodes) do
  begin
    Node := FVisibleNodes[I];
    if not ComputeNodeMetrics(Node, I, M) then
      Continue;
    RowRect := M.RowRect;
    if RowRect.Top >= View.Bottom then
      Break;
    if RowRect.Bottom <= View.Top then
      Continue;

    State := ComputeNodeDrawStates(Node);
    RowIsSelected := Node.FSelected and ShowSelection;
    RowIsHot := FHotTrack and (Node = FHotNode) and Node.IsEffectivelyEnabled;

    { Prepare Canvas defaults so custom draw handlers can inspect/override }
    Canvas.Font.Assign(Font);
    if Node.FBold then
      Canvas.Font.Style := Canvas.Font.Style + [fsBold];

    RowBg := Surface;
    if Node.FBackgroundColor <> clDefault then
      RowBg := Node.FBackgroundColor;

    if not Node.IsEffectivelyEnabled then
      TextColor := DisabledText
    else if Node.FTextColor <> clDefault then
      TextColor := Node.FTextColor
    else
      TextColor := NormalText;

    if RowIsSelected then
    begin
      if Focused then
        RowBg := SelFill
      else
        RowBg := ModernBlendColor(ColorToRGB(Surface), ColorToRGB(SelFill), 55);
      if FSelectionFontColorUsed and Node.IsEffectivelyEnabled then
      begin
        if Focused then
          TextColor := SelText
        else if Palette <> nil then
          TextColor := Palette.TextColor;
      end;
    end
    else if RowIsHot then
      RowBg := HotFill;

    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := RowBg;
    Canvas.Font.Color := TextColor;

    PaintImages := True;
    DefaultDraw := DoCustomDrawItem(Node, State);
    if DefaultDraw then
      DefaultDraw := DoAdvancedCustomDrawItem(Node, State, mtdsPrePaint, PaintImages);

    if DefaultDraw then
    begin
      { Per-node custom background across full row when not overridden by RowSelect pill }
      if (Node.FBackgroundColor <> clDefault) and not RowIsSelected and not RowIsHot then
      begin
        Canvas.Brush.Style := bsSolid;
        Canvas.Brush.Color := Node.FBackgroundColor;
        Canvas.FillRect(RowRect);
      end;

      { Highlight / HotTrack fill }
      if RowIsSelected or RowIsHot then
      begin
        HiliteR := M.HighlightRect;
        HiliteRadius := Min(Scale96ToFont(FItemCornerRadius),
          Min(HiliteR.Right - HiliteR.Left, HiliteR.Bottom - HiliteR.Top) div 2);
        if HiliteRadius > 0 then
          DrawModernRoundedRect(Canvas, HiliteR, HiliteRadius, 0,
            Canvas.Brush.Color, clNone, Surface, GetCanvasScaleFactor)
        else
        begin
          Canvas.Brush.Style := bsSolid;
          Canvas.FillRect(HiliteR);
        end;
      end;

      { Focus ring on focused node }
      if FShowFocusRect and Focused and (Node = FSelected) then
      begin
        HiliteR := M.HighlightRect;
        HiliteRadius := Min(Scale96ToFont(FItemCornerRadius),
          Min(HiliteR.Right - HiliteR.Left, HiliteR.Bottom - HiliteR.Top) div 2);
        if Palette <> nil then
          DrawModernRoundedRect(Canvas, HiliteR, HiliteRadius, Max(1, Scale96ToFont(1)),
            clNone, Palette.FocusColor, RowBg, GetCanvasScaleFactor)
        else
          Canvas.DrawFocusRect(HiliteR);
      end;

      { Tree lines }
      PaintTreeLines(Node, M, LineColor, RTL);

      { Expand sign }
      if M.HasButton then
      begin
        if FHotOnButton and (Node = FHotNode) and (Palette <> nil) then
          PaintExpandSign(Node, M.ExpandSignRect, Palette.TextColor, RowBg, RTL)
        else if RowIsSelected and FSelectionFontColorUsed and Focused then
          PaintExpandSign(Node, M.ExpandSignRect, TextColor, RowBg, RTL)
        else
          PaintExpandSign(Node, M.ExpandSignRect, SignColor, RowBg, RTL);
      end;

      { Checkbox }
      if M.HasCheckBox then
        PaintNodeCheckBox(Node, M.CheckBoxRect, RowIsSelected, Palette);

      { State image }
      if PaintImages and M.HasStateIcon and (FStateImages <> nil) then
      begin
        Res := FStateImages.ResolutionForPPI[FStateImagesWidth, Font.PixelsPerInch,
          GetCanvasScaleFactor];
        Res.Draw(Canvas, M.StateIconRect.Left, M.StateIconRect.Top,
          Node.FStateIndex, Node.IsEffectivelyEnabled);
      end;

      { Node image & overlay }
      if PaintImages and M.HasIcon and (FImages <> nil) then
      begin
        GetNodeImageIndex(Node);
        if Node.FSelected then
          GetNodeSelectedIndex(Node);
        ImgIdx := Node.FImageIndex;
        if Node.FSelected and (Node.FSelectedIndex >= 0) then
          ImgIdx := Node.FSelectedIndex
        else if Node.FExpanded and (Node.FExpandedIndex >= 0) then
          ImgIdx := Node.FExpandedIndex;
        if (ImgIdx >= 0) and (ImgIdx < FImages.Count) then
        begin
          Res := FImages.ResolutionForPPI[FImagesWidth, Font.PixelsPerInch,
            GetCanvasScaleFactor];
          Res.Draw(Canvas, M.IconRect.Left, M.IconRect.Top,
            ImgIdx, Node.IsEffectivelyEnabled);
          OverlayIdx := Node.FOverlayIndex;
          if (OverlayIdx >= 0) and (OverlayIdx < FImages.Count) then
            Res.Draw(Canvas, M.IconRect.Left, M.IconRect.Top,
              OverlayIdx, Node.IsEffectivelyEnabled);
        end;
      end;

      { Node text }
      TextR := M.TextRect;
      Canvas.Brush.Style := bsClear;
      if not IsRectEmpty(TextR) then
      begin
        DisplayText := Node.FText;
        if Assigned(FOnFormatNodeText) and not (csDesigning in ComponentState) then
          FOnFormatNodeText(Self, Node, State, DisplayText);
        // The paint callbacks can change both the caption and its font.
        TextWidth := Canvas.TextWidth(DisplayText) + Scale96ToFont(4);
        if TextWidth > TextR.Width then
        begin
          if RTL then
            TextR.Left := TextR.Right - TextWidth
          else
            TextR.Right := TextR.Left + TextWidth;
        end;
        Canvas.TextRect(TextR, TextR.Left, TextR.Top, DisplayText, TextStyle);
      end;

      { Row separator }
      if (mtvoShowSeparators in FOptions) and (I < High(FVisibleNodes)) then
      begin
        Canvas.Pen.Style := psSolid;
        Canvas.Pen.Color := SepColor;
        Canvas.Pen.Width := Max(1, Scale96ToFont(1));
        Canvas.MoveTo(View.Left, RowRect.Bottom - 1);
        Canvas.LineTo(View.Right, RowRect.Bottom - 1);
      end;
    end;

    DoAdvancedCustomDrawItem(Node, State, mtdsPostPaint, PaintImages);
  end;

  PaintInsertMark;
end;

procedure TModernTreeView.Paint;
var
  Radius, Inset, SavedDC, SavedViewDC, Y, Cut: Integer;
  Bounds, View: TRect;
  Clip, Strip: HRGN;
  StrokeColor, Surface, BorderInk, Backdrop: TColor;
  Palette: TModernTheme;
begin
  EnsureLayout;
  Palette := ActivePalette;
  Surface := GetColorResolvingParent;
  BorderInk := FBorder.Color;
  if Palette <> nil then
  begin
    Surface := Palette.WindowColor;
    BorderInk := Palette.BorderColor;
  end;

  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Surface;
  Canvas.Pen.Assign(FBorder);
  Canvas.Pen.Color := BorderInk;
  Canvas.Pen.Width := Max(1, Scale96ToFont(FBorder.Width));

  Inset := 0;
  if FBorder.Style <> psClear then
    Inset := Canvas.Pen.Width div 2;
  Bounds := ClientRect;
  InflateRect(Bounds, -Inset, -Inset);
  if IsRectEmpty(Bounds) then
    Exit;

  Radius := EffectiveCornerRadius;
  if FRoundedCorners and (Radius > 0) then
  begin
    Backdrop := ModernParentSurfaceColor(Self);
    PaintModernSurface(Canvas, ClientRect, Backdrop);
    StrokeColor := clNone;
    if FBorder.Style = psSolid then
      StrokeColor := BorderInk;
    DrawModernRoundedRect(Canvas, ClientRect, Radius,
      Max(1, Scale96ToFont(FBorder.Width)), Surface, StrokeColor, Backdrop,
      GetCanvasScaleFactor);
    if not (FBorder.Style in [psClear, psSolid]) then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.RoundRect(Bounds.Left, Bounds.Top, Bounds.Right, Bounds.Bottom,
        Radius * 2, Radius * 2);
    end;
  end
  else
  begin
    Canvas.FillRect(ClientRect);
    if FBorder.Style <> psClear then
      Canvas.Rectangle(Bounds);
  end;

  View := ContentViewport;
  if IsRectEmpty(View) then
    Exit;

  SavedViewDC := SaveDC(Canvas.Handle);
  try
    if SavedViewDC <> 0 then
      IntersectClipRect(Canvas.Handle, View.Left, View.Top, View.Right, View.Bottom);

    if not FRoundedCorners or (Radius = 0) then
    begin
      PaintNodes;
      Exit;
    end;

    Bounds := OuterViewport;
    if IsRectEmpty(Bounds) then
      Exit;
    Radius := EnsureRange(Radius - Bounds.Left, 0,
      Min(Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top) div 2);
    if Radius = 0 then
    begin
      PaintNodes;
      Exit;
    end;

    Clip := CreateRectRgn(Bounds.Left, Bounds.Top + Radius, Bounds.Right, Bounds.Bottom - Radius);
    if Clip = 0 then
    begin
      PaintNodes;
      Exit;
    end;
    try
      for Y := 0 to Radius - 1 do
      begin
        Cut := Radius - Floor(Sqrt(Sqr(Radius) - Sqr(Radius - Y)));
        Strip := CreateRectRgn(Bounds.Left + Cut, Bounds.Top + Y,
          Bounds.Right - Cut, Bounds.Top + Y + 1);
        CombineRgn(Clip, Clip, Strip, RGN_OR);
        DeleteObject(Strip);
        Strip := CreateRectRgn(Bounds.Left + Cut, Bounds.Bottom - Y - 1,
          Bounds.Right - Cut, Bounds.Bottom - Y);
        CombineRgn(Clip, Clip, Strip, RGN_OR);
        DeleteObject(Strip);
      end;
      SavedDC := SaveDC(Canvas.Handle);
      try
        if SavedDC <> 0 then
          ExtSelectClipRgn(Canvas.Handle, Clip, RGN_AND);
        PaintNodes;
      finally
        if SavedDC <> 0 then
          RestoreDC(Canvas.Handle, SavedDC);
      end;
    finally
      DeleteObject(Clip);
    end;
  finally
    if SavedViewDC <> 0 then
      RestoreDC(Canvas.Handle, SavedViewDC);
  end;
end;

{ Mouse, hover, tooltip, drag, and keyboard interaction }

procedure TModernTreeView.SetHotNode(ANode: TModernTreeNode; OnButton: Boolean);
begin
  if (FHotNode = ANode) and (FHotOnButton = OnButton) then
    Exit;
  FHotNode := ANode;
  FHotOnButton := OnButton;
  if FHotTrack then
    Invalidate;
end;

procedure TModernTreeView.UpdateHotState(X, Y: Integer);
var
  Node: TModernTreeNode;
  Hits: TModernTreeHitTests;
begin
  if not IsEnabled then
  begin
    SetHotNode(nil, False);
    Exit;
  end;
  Node := GetNodeAt(X, Y);
  if Node <> nil then
    Hits := GetHitTestInfoAt(X, Y)
  else
    Hits := [];
  SetHotNode(Node, mthtOnButton in Hits);
end;

procedure TModernTreeView.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  UpdateHotState(X, Y);
end;

procedure TModernTreeView.MouseLeave;
begin
  inherited MouseLeave;
  SetHotNode(nil, False);
end;

procedure TModernTreeView.CMHintShow(var Message: TCMHintShow);
var
  HintInfo: PHintInfo;
  Node: TModernTreeNode;
  M: TModernTreeRowMetrics;
  View: TRect;
  TipText: string;
  Clipped: Boolean;
begin
  inherited;
  if not (mtvoToolTips in FOptions) then
    Exit;
  HintInfo := Message.HintInfo;
  if HintInfo = nil then
    Exit;
  Node := GetNodeAt(HintInfo^.CursorPos.X, HintInfo^.CursorPos.Y);
  if Node = nil then
    Exit;
  EnsureLayout;
  if not ComputeNodeMetrics(Node, Node.FVisibleIndex, M) then
    Exit;

  View := ContentViewport;
  Clipped := (M.TextRect.Right > View.Right) or (M.TextRect.Left < View.Left);
  if Node.FHint <> '' then
    TipText := Node.FHint
  else if Clipped then
    TipText := Node.FText
  else
    TipText := '';

  if Assigned(FOnHint) then
    FOnHint(Self, Node, TipText);

  if TipText <> '' then
  begin
    HintInfo^.HintStr := TipText;
    HintInfo^.CursorRect := M.RowRect;
  end;
end;

procedure TModernTreeView.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Node: TModernTreeNode;
  Hits: TModernTreeHitTests;
  CanSelectHit: Boolean;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if not IsEnabled then
    Exit;
  if (Button = mbLeft) or ((Button = mbRight) and (mtvoRightClickSelect in FOptions)) then
    if CanFocus then
      SetFocus;

  Hits := GetHitTestInfoAt(X, Y);
  FLastMouseDownHits := Hits;
  Node := GetNodeAt(X, Y);

  if Button = mbRight then
  begin
    if (mtvoRightClickSelect in FOptions) and (Node <> nil) then
    begin
      if not Node.FSelected then
        InternalSelectNode(Node, [], True);
    end;
    Exit;
  end;

  if Button <> mbLeft then
    Exit;

  if Node = nil then
  begin
    if (mtvoEmptySpaceUnselect in FOptions) and (mthtNowhere in Hits) then
      InternalSelectNode(nil, [], True);
    Exit;
  end;

  if mthtOnButton in Hits then
  begin
    ToggleNodeExpandByUser(Node, False);
    Exit;
  end;

  if mthtOnCheckBox in Hits then
  begin
    ToggleNodeCheckByUser(Node);
    Exit;
  end;

  CanSelectHit := FRowSelect or
    (mthtOnLabel in Hits) or (mthtOnIcon in Hits) or (mthtOnStateIcon in Hits);
  if CanSelectHit then
    InternalSelectNode(Node, Shift, True);
end;

procedure TModernTreeView.DblClick;
var
  Pt: TPoint;
  Node: TModernTreeNode;
begin
  inherited DblClick;
  if not IsEnabled or (mtvoNoDoubleClickExpand in FOptions) then
    Exit;
  if (mthtOnButton in FLastMouseDownHits) or (mthtOnCheckBox in FLastMouseDownHits) then
    Exit;
  Pt := ScreenToClient(Mouse.CursorPos);
  Node := GetNodeAt(Pt.X, Pt.Y);
  if (Node <> nil) and Node.HasChildren then
    ToggleNodeExpandByUser(Node, False);
end;

function TModernTreeView.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
var
  PrevPos, Delta: Integer;
begin
  {$IFDEF LCLCocoa}
  if ModernMouseWheelAlreadyHandled then
    Exit(True);
  {$ENDIF}
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if not Result and IsEnabled and (WheelDelta <> 0) then
  begin
    if (ssShift in Shift) and FHScrollNeeded then
    begin
      PrevPos := FScrolledLeft;
      Delta := Sign(WheelDelta) * Max(1, Abs(WheelDelta) div 120) * EffectiveIndent * 2;
      SetScrolledLeft(FScrolledLeft - Delta);
      Result := FScrolledLeft <> PrevPos;
    end
    else if FVScrollNeeded then
    begin
      PrevPos := FScrolledTop;
      Delta := Sign(WheelDelta) * Max(1, Abs(WheelDelta) div 120) * Max(1, FBaseRowHeight) * 3;
      SetScrolledTop(FScrolledTop - Delta);
      Result := FScrolledTop <> PrevPos;
    end;
  end;
  Result := RouteModernChildMouseWheel(Self, Shift, WheelDelta, MousePos, Result);
end;

function TModernTreeView.DoMouseWheelHorz(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
var
  PrevPos, Delta: Integer;
begin
  Result := inherited DoMouseWheelHorz(Shift, WheelDelta, MousePos);
  if not Result and IsEnabled and (WheelDelta <> 0) and FHScrollNeeded then
  begin
    PrevPos := FScrolledLeft;
    Delta := Sign(WheelDelta) * Max(1, Abs(WheelDelta) div 120) * EffectiveIndent * 2;
    SetScrolledLeft(FScrolledLeft - Delta);
    Result := FScrolledLeft <> PrevPos;
  end;
end;

procedure TModernTreeView.DragOver(Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
begin
  inherited DragOver(Source, X, Y, State, Accept);
  if mtvoAutoInsertMark in FOptions then
  begin
    if (State = dsDragLeave) or not Accept then
      SetInsertMark(nil, mtimNone)
    else
      SetInsertMarkAt(X, Y);
  end;
end;

procedure TModernTreeView.DragDrop(Source: TObject; X, Y: Integer);
begin
  try
    inherited DragDrop(Source, X, Y);
  finally
    if mtvoAutoInsertMark in FOptions then
      SetInsertMark(nil, mtimNone);
  end;
end;

procedure TModernTreeView.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS or DLGC_WANTCHARS;
end;

procedure TModernTreeView.KeyDown(var Key: Word; Shift: TShiftState);
var
  Cur, Target: TModernTreeNode;
  Idx, PageStep: Integer;
  View: TRect;
  RTL: Boolean;
begin
  inherited KeyDown(Key, Shift);
  if not IsEnabled then
    Exit;
  EnsureLayout;
  if Length(FVisibleNodes) = 0 then
    Exit;

  Cur := FSelected;
  RTL := UseRightToLeftAlignment;
  Target := nil;

  case Key of
    VK_UP:
      begin
        if Cur = nil then
          Target := FVisibleNodes[High(FVisibleNodes)]
        else if Cur.FVisibleIndex > 0 then
          Target := FVisibleNodes[Cur.FVisibleIndex - 1]
        else
          Target := Cur;
        Key := 0;
        InternalSelectNode(Target, Shift, True);
      end;

    VK_DOWN:
      begin
        if Cur = nil then
          Target := FVisibleNodes[0]
        else if (Cur.FVisibleIndex >= 0) and (Cur.FVisibleIndex < High(FVisibleNodes)) then
          Target := FVisibleNodes[Cur.FVisibleIndex + 1]
        else
          Target := Cur;
        Key := 0;
        InternalSelectNode(Target, Shift, True);
      end;

    VK_HOME:
      begin
        Key := 0;
        InternalSelectNode(FVisibleNodes[0], Shift, True);
      end;

    VK_END:
      begin
        Key := 0;
        InternalSelectNode(FVisibleNodes[High(FVisibleNodes)], Shift, True);
      end;

    VK_PRIOR:
      begin
        View := ContentViewport;
        PageStep := Max(1, (View.Bottom - View.Top) div Max(1, FBaseRowHeight));
        if Cur = nil then
          Idx := 0
        else
          Idx := Max(0, Cur.FVisibleIndex - PageStep);
        Key := 0;
        InternalSelectNode(FVisibleNodes[Idx], Shift, True);
      end;

    VK_NEXT:
      begin
        View := ContentViewport;
        PageStep := Max(1, (View.Bottom - View.Top) div Max(1, FBaseRowHeight));
        if Cur = nil then
          Idx := High(FVisibleNodes)
        else
          Idx := Min(High(FVisibleNodes), Cur.FVisibleIndex + PageStep);
        Key := 0;
        InternalSelectNode(FVisibleNodes[Idx], Shift, True);
      end;

    VK_RIGHT, VK_LEFT:
      begin
        if Cur = nil then
          Exit;
        if (Key = VK_RIGHT) xor RTL then
        begin
          { Expand or move to first visible child }
          if Cur.HasChildren and not Cur.FExpanded then
            Cur.Expand(False)
          else if Cur.FExpanded then
          begin
            Target := Cur.GetFirstChild;
            while (Target <> nil) and not Target.FVisible do
              Target := Target.GetNextSibling;
            if Target <> nil then
              InternalSelectNode(Target, [], True);
          end;
        end
        else
        begin
          { Collapse or move to parent }
          if Cur.FExpanded and Cur.HasChildren then
            Cur.Collapse(False)
          else if Cur.FParent <> nil then
            InternalSelectNode(Cur.FParent, [], True);
        end;
        Key := 0;
      end;

    VK_ADD:
      if (Cur <> nil) and Cur.HasChildren then
      begin
        Cur.Expand(False);
        Key := 0;
      end;

    VK_SUBTRACT:
      if (Cur <> nil) and Cur.FExpanded then
      begin
        Cur.Collapse(False);
        Key := 0;
      end;

    VK_MULTIPLY:
      if (Cur <> nil) and Cur.HasChildren then
      begin
        Cur.Expand(True);
        Key := 0;
      end;

    VK_SPACE:
      begin
        if (mtvoShowCheckBoxes in FOptions) and (Shift = []) then
        begin
          if Cur = nil then
          begin
            InternalSelectNode(FVisibleNodes[0], [], True);
            Cur := FSelected;
          end;
          if Cur <> nil then
            ToggleNodeCheckByUser(Cur);
          Key := 0;
        end
        else if FMultiSelect and (mtmsControlSelect in FMultiSelectStyle) and (Cur <> nil) then
        begin
          InternalSelectNode(Cur, Shift + [ssCtrl], True);
          Key := 0;
        end;
      end;
  end;
end;

procedure TModernTreeView.UTF8KeyPress(var UTF8Key: TUTF8Char);
var
  Tick: QWord;
  Prefix: string;
  StartIdx, Offset, Idx: Integer;
  Node: TModernTreeNode;
begin
  inherited UTF8KeyPress(UTF8Key);
  if (UTF8Key = '') or (Ord(UTF8Key[1]) < 32) or not IsEnabled then
    Exit;
  if (UTF8Key = ' ') and (mtvoShowCheckBoxes in FOptions) then
    Exit;
  EnsureLayout;
  if Length(FVisibleNodes) = 0 then
    Exit;

  Tick := GetTickCount64;
  if Tick - FSearchTick > 1000 then
    FSearch := '';
  FSearchTick := Tick;
  Prefix := FSearch + UTF8LowerCase(UTF8Key);

  if (FSelected <> nil) and (FSelected.FVisibleIndex >= 0) then
    StartIdx := FSelected.FVisibleIndex
  else
    StartIdx := 0;

  for Offset := 0 to High(FVisibleNodes) do
  begin
    Idx := (StartIdx + Offset) mod Length(FVisibleNodes);
    Node := FVisibleNodes[Idx];
    if Copy(UTF8LowerCase(Node.FText), 1, Length(Prefix)) = Prefix then
    begin
      FSearch := Prefix;
      UTF8Key := '';
      InternalSelectNode(Node, [], True);
      Exit;
    end;
  end;
end;

end.
