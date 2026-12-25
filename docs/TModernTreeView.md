# TModernTreeView

Theme-aware, customizable hierarchical tree view component with rounded frame and border styling, `TModernScrollBar` horizontal/vertical scrollbars, four antialiased expand sign styles, built-in tri-state checkboxes, node/state image lists, tree connector lines, row separators, multi-selection, sorting, drag insert marks, custom drawing, RTL, and HiDPI support. Use it as a themed, more customizable replacement for LCL's `TTreeView`.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernTreeView` ([`ModernTreeView.pas`](../ModernTreeView.pas)) |
| **Palette** | `ModernControls Lists` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `DefaultItemHeight`, `Indent`, `ExpandSignSize`, `CornerRadius`, `ItemCornerRadius`, `Border.Width`, `CheckBoxSize`, `CheckBoxCornerRadius`, per-node `Height`, paddings, scrollbar metrics, and `Images`/`StateImages` via `Scale96ToFont` and `ResolutionForPPI`; rasterizes rounded frames, chevrons, triangles, and checkboxes at the effective canvas scale factor. |

## Overview

- Provides `TModernTreeNodes` and `TModernTreeNode` with LCL-familiar hierarchy operations (`Add`, `AddFirst`, `AddChild`, `AddChildFirst`, `Insert`, `InsertBehind`, `Delete`, `DeleteChildren`, `MoveTo`, `Clear`, `Expand`, `Collapse`, `FullExpand`, `FullCollapse`, `MakeVisible`, `GetTextPath`, `FindNodeWithText`, `FindNodeWithTextPath`, `FindNodeWithData`, `SaveToStream`/`LoadFromStream`) plus batching via `BeginUpdate`/`EndUpdate`.
- Renders a themed, antialiased frame with `ThemeManager`, `Border: TPen`, `RoundedCorners`, and `CornerRadius`, clipping rows inside the rounded inner region and binding both internal `TModernScrollBar` instances to `ThemeManager`.
- Supports four expand sign styles (`mtesAngleBracket`, `mtesArrow`, `mtesArrowFill`, `mtesPlusMinus`) with configurable `ExpandSignSize` and `ExpandSignColor`, plus tree connector lines (`mtvoShowLines`, `TreeLineColor`, `TreeLinePenStyle`) and optional row separators (`mtvoShowSeparators`, `SeparatorColor`).
- Supports built-in per-node checkboxes (`mtvoShowCheckBoxes` in `Options`) rendered with `DrawModernCheckBox`, optional tri-state (`AllowGrayed`), per-node `ShowCheckBox`, `Checked`, `CheckState`, vetoable `OnCheckChanging`, and `OnNodeCheck`.
- Supports per-node customization (`Bold`, `TextColor`, `BackgroundColor`, `Enabled`, `Visible`, `Height`, `Hint`, `ImageIndex`, `SelectedIndex`, `ExpandedIndex`, `StateIndex`, `OverlayIndex`, lazy `HasChildren`), hover highlighting (`HotTrack`, `HotTrackColor`), `HideSelection`, `SelectionFontColorUsed`, `AutoExpand`, `RowSelect`, and `ItemCornerRadius`.
- Supports multi-selection (`MultiSelect` and `MultiSelectStyle`: `mtmsControlSelect`, `mtmsShiftSelect`, `mtmsSiblingOnly`, `mtmsVisibleOnly`), drag insert marks (`mtvoAutoInsertMark`, `SetInsertMark`, `SetInsertMarkAt`), sorting (`SortType`, `AlphaSort`, `CustomSort`, `OnCompare`), tooltips (`mtvoToolTips`, `OnHint`), and owner drawing (`OnCustomDrawItem`, `OnAdvancedCustomDrawItem`).
- Exposes virtual extension points (`CreateNode`, `CanExpand`, `Expand`, `CanCollapse`, `Collapse`, `CanChange`, `Change`, `CompareNodes`, etc.) for subclasses such as a future `TModernShellTreeView`.

## Types and Enumerations

```pascal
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
TModernTreeSortType = (mtstNone, mtstData, mtstText, mtstBoth);
TModernTreeAddMode = (mtaAddFirst, mtaAdd, mtaInsert);
TModernTreeAttachMode = (
  mtaAttachAdd, mtaAttachAddFirst, mtaAttachAddChild,
  mtaAttachAddChildFirst, mtaAttachInsert
);
TModernTreeInsertMarkType = (mtimNone, mtimAbove, mtimBelow, mtimOn);
TModernTreeHitTest = (
  mthtAbove, mthtBelow, mthtNowhere, mthtOnItem, mthtOnButton,
  mthtOnIcon, mthtOnStateIcon, mthtOnCheckBox, mthtOnIndent,
  mthtOnLabel, mthtOnRight, mthtToLeft, mthtToRight
);
TModernTreeHitTests = set of TModernTreeHitTest;
TModernTreeDrawState = (
  mtdsSelected, mtdsFocused, mtdsHot, mtdsDisabled,
  mtdsChecked, mtdsGrayed, mtdsExpanded
);
TModernTreeDrawStates = set of TModernTreeDrawState;
TModernTreeDrawStage = (mtdsPrePaint, mtdsPostPaint, mtdsPreErase, mtdsPostErase);

TModernTreeFormatNodeTextEvent = procedure(Sender: TModernTreeView;
  Node: TModernTreeNode; State: TModernTreeDrawStates; var Text: string) of object;
```

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying surface, border, text, selection, hover, divider, and scrollbar colors. |
| `Border` | `TPen` | `clBtnShadow`, width `1`, `psSolid` | Outer frame stroke color, width (scaled from 96 DPI), and pen style. |
| `RoundedCorners` | `Boolean` | `True` | Enables antialiased rounded outer frame and rounded inner clipping for rows. |
| `CornerRadius` | `Integer` | `4` | Outer frame corner radius in logical pixels at 96 DPI (`0..32`). |
| `ItemCornerRadius` | `Integer` | `4` | Corner radius for selected and hovered item highlights (`0..16`). |
| `RowSelect` | `Boolean` | `True` | Highlights the full row width (`True`) or only the node text label (`False`). |
| `ShowFocusRect` | `Boolean` | `True` | Draws a focus ring around the active focused node. |
| `Images` | `TCustomImageList` | `nil` | Image list for node icons (`ImageIndex`, `SelectedIndex`, `ExpandedIndex`, `OverlayIndex`). |
| `ImagesWidth` | `Integer` | `0` | Logical width at 96 DPI passed to `Images.ResolutionForPPI` (`0` uses the image list default). |
| `StateImages` | `TCustomImageList` | `nil` | Secondary image list rendered before the node icon using `Node.StateIndex`. |
| `StateImagesWidth` | `Integer` | `0` | Logical width at 96 DPI passed to `StateImages.ResolutionForPPI`. |
| `AutoExpand` | `Boolean` | `False` | Automatically expands the newly selected node and collapses its expanded siblings. |
| `ItemDensity` | `TModernTreeItemDensity` | `mtidNormal` | `mtidCompact` fits each row to the node text, icons, checkbox and expansion sign with 4 logical pixels of vertical padding. Explicit node heights still apply. |
| `DefaultItemHeight` | `Integer` | `28` | Base logical row height at 96 DPI in Normal density (minimum height when `mtvoAutoItemHeight` is active). |
| `DisabledFontColor` | `TColor` | `clGrayText` | Text color for disabled nodes (or disabled tree) when no theme is active. |
| `ExpandSignColor` | `TColor` | `clBtnShadow` | Expand/collapse glyph color when no theme is active. |
| `ExpandSignSize` | `Integer` | `12` | Logical size of the expand/collapse glyph at 96 DPI (`6..28`). |
| `ExpandSignType` | `TModernTreeExpandSignType` | `mtesAngleBracket` | Expand glyph style: `mtesAngleBracket`, `mtesArrow`, `mtesArrowFill`, or `mtesPlusMinus`. |
| `HideSelection` | `Boolean` | `True` | Hides selection highlight when the control does not have input focus. |
| `HotTrack` | `Boolean` | `True` | Highlights the row under the mouse pointer. |
| `HotTrackColor` | `TColor` | `clDefault` | Hover row fill color when no theme is active (`clDefault` derives a subtle blend). |
| `Indent` | `Integer` | `20` | Logical horizontal indentation per tree level at 96 DPI (`4..128`). |
| `ReadOnly` | `Boolean` | `False` | Blocks user checkbox changes while allowing selection, navigation and programmatic changes. |
| `Items` | `TModernTreeNodes` | empty | Root and descendant node collection (streamed via `NodeData` in `.lfm`). |
| `MultiSelect` | `Boolean` | `False` | Enables selecting multiple nodes. |
| `MultiSelectStyle` | `TModernTreeMultiSelectStyle` | `[mtmsControlSelect, mtmsShiftSelect]` | Controls Ctrl/Cmd toggle, Shift range, sibling-only, and visible-only multi-selection rules. |
| `Options` | `TModernTreeViewOptions` | `DefaultModernTreeViewOptions` | Feature flags: `mtvoAutoItemHeight`, `mtvoAutoInsertMark`, `mtvoEmptySpaceUnselect`, `mtvoKeepCollapsedNodes`, `mtvoNoDoubleClickExpand`, `mtvoRightClickSelect`, `mtvoShowButtons`, `mtvoShowCheckBoxes`, `mtvoShowLines`, `mtvoShowRoot`, `mtvoShowSeparators`, `mtvoToolTips`. |
| `ScrollBars` | `TScrollStyle` | `ssAutoBoth` | Visibility mode for internal vertical and horizontal `TModernScrollBar`s. |
| `SeparatorColor` | `TColor` | `clBtnFace` | Row separator line color when `mtvoShowSeparators` is active and no theme is bound. |
| `SelectionColor` | `TColor` | `clHighlight` | Selected row fill color when no theme is active. |
| `SelectionFontColor` | `TColor` | `clHighlightText` | Selected row text color when `SelectionFontColorUsed = True` and no theme is active. |
| `SelectionFontColorUsed` | `Boolean` | `True` | Applies `SelectionFontColor` (or theme selection text color) to selected nodes when `True`. |
| `SortType` | `TModernTreeSortType` | `mtstNone` | Automatic sorting mode (`mtstNone`, `mtstData`, `mtstText`, `mtstBoth`). |
| `TreeLineColor` | `TColor` | `clBtnShadow` | Connector line color when `mtvoShowLines` is active and no theme is bound. |
| `TreeLinePenStyle` | `TPenStyle` | `psDot` | Pen style for tree connector lines (`psDot`, `psSolid`, `psDash`, etc.). |
| `AllowGrayed` | `Boolean` | `False` | Enables tri-state checkbox cycling (`cbUnchecked` → `cbChecked` → `cbGrayed`) when `mtvoShowCheckBoxes` is enabled. |
| `CheckBoxSize` | `Integer` | `16` | Logical checkbox size at 96 DPI (`10..32`). |
| `CheckBoxCornerRadius` | `Integer` | `4` | Logical checkbox corner radius at 96 DPI (`0..8`). |
| `CheckBoxColor` | `TColor` | `clWindow` | Unchecked checkbox fill color when no theme is active. |
| `CheckBoxBorderColor` | `TColor` | `clBtnShadow` | Checkbox border color when no theme is active. |
| `CheckBoxCheckedColor` | `TColor` | `clHighlight` | Checked/grayed checkbox fill color when no theme is active. |
| `CheckBoxMarkColor` | `TColor` | `clHighlightText` | Checkmark/indeterminate glyph color when no theme is active. |
| `Color` | `TColor` | `clWindow` | Tree viewport background color when no theme is active. |
| `ParentColor` | `Boolean` | `False` | Uses explicit `Color` by default rather than inheriting parent background. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via `Tab`. |

Also publishes standard LCL properties: `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Font`, `ParentFont`, `BidiMode`, `ParentBidiMode`, `Enabled`, `Visible`, `TabOrder`, `PopupMenu`, `Hint`, `ShowHint`, `ParentShowHint`, `DragKind`, `DragCursor`, `DragMode`.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Initializes `Items`, `Border`, internal vertical and horizontal `TModernScrollBar`s, default options/metrics, and initial bounds `220×200`.
- `destructor Destroy; override;` — Unregisters image links and frees nodes, selection list, scrollbars, and border pen.
- `procedure DragDrop(Source: TObject; X, Y: Integer); override;` — Invokes inherited `DragDrop` and clears the automatic drag insert mark (`SetInsertMark(nil, mtimNone)`) when `mtvoAutoInsertMark in Options`.
- `property Canvas;` — Control canvas exposed for custom-draw and `OnFormatNodeText` callbacks.
- `Selected: TModernTreeNode` — Primary active selected node.
- `SelectionCount: Integer`, `Selections[AIndex: Integer]: TModernTreeNode` — Multi-selection accessors.
- `TopItem: TModernTreeNode`, `ScrolledTop: Integer`, `ScrolledLeft: Integer`, `VisibleRowCount: Integer` — Viewport and scrolling state.
- `HotNode: TModernTreeNode`, `InsertMarkNode: TModernTreeNode`, `InsertMarkType: TModernTreeInsertMarkType`.
- `BeginUpdate` / `EndUpdate` — Batches structural and property updates.
- `GetNodeAt(X, Y): TModernTreeNode`, `GetHitTestInfoAt(X, Y): TModernTreeHitTests`.
- `FullExpand`, `FullCollapse`, `AlphaSort`, `CustomSort(SortProc)`.
- `Select(Node, ShiftState)` / `Select(const Nodes: array of TModernTreeNode)`, `SelectNodeByText(const AText: string): Boolean`, `ClearSelection(KeepPrimary: Boolean = False)`, `EnsureNodeVisible(Node)`.
  - `SelectNodeByText` selects the first exact, case-sensitive caption match found by `Items.FindNodeWithText`; returns `False` if the node is missing or rejected by normal selection rules (`OnChanging`, disabled node, etc.).
- `SetInsertMark(Node, MarkType = mtimBelow)`, `SetInsertMarkAt(X, Y)`, `GetNodeDisplayRect(Node, TextOnly)`.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChanging` | `TModernTreeChangingEvent` | Vetoable event fired before `Selected` changes. |
| `OnChange` | `TModernTreeNodeEvent` | Fired after `Selected` changes. |
| `OnSelectionChanged` | `TNotifyEvent` | Fired whenever the selection set changes (including multi-select updates). |
| `OnExpanding` / `OnExpanded` | `TModernTreeExpandingEvent` / `TModernTreeNodeEvent` | Vetoable pre-expand (supports lazy child population) and post-expand notifications. |
| `OnCollapsing` / `OnCollapsed` | `TModernTreeCollapsingEvent` / `TModernTreeNodeEvent` | Vetoable pre-collapse and post-collapse notifications. |
| `OnCheckChanging` / `OnNodeCheck` | `TModernTreeCheckChangingEvent` / `TModernTreeNodeEvent` | Vetoable pre-check and post-check notifications for user checkbox toggles. |
| `OnAddition` / `OnDeletion` | `TModernTreeNodeEvent` | Fired when nodes are added or before they are freed. |
| `OnCreateNodeClass` | `TModernTreeCreateNodeClassEvent` | Allows substituting a `TModernTreeNode` subclass. |
| `OnCompare` | `TModernTreeCompareEvent` | Custom node comparison for `AlphaSort` and `SortType`. |
| `OnGetImageIndex` / `OnGetSelectedIndex` | `TModernTreeNodeEvent` | Dynamic image index resolution during paint. |
| `OnFormatNodeText` | `TModernTreeFormatNodeTextEvent` | Runtime hook invoked before the default node text draw. Allows modifying the display string and `Sender.Canvas.Font`; drawing uses the final text width within the visible viewport. |
| `OnCustomDrawItem` / `OnAdvancedCustomDrawItem` | `TModernTreeCustomDrawItemEvent` / `TModernTreeAdvancedCustomDrawItemEvent` | Custom item drawing hooks (`mtdsPrePaint` / `mtdsPostPaint`). |
| `OnHint` | `TModernTreeHintEvent` | Customizes per-node tooltip text when `mtvoToolTips` is enabled. |

Also publishes standard LCL events: `OnClick`, `OnDblClick`, `OnKeyDown`, `OnKeyUp`, `OnKeyPress`, `OnUTF8KeyPress`, `OnEnter`, `OnExit`, `OnShowHint`, `OnMouseDown`, `OnMouseUp`, `OnMouseMove`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnMouseEnter`, `OnMouseLeave`, `OnContextPopup`, `OnResize`, `OnChangeBounds`, `OnDragDrop`, `OnDragOver`, `OnStartDrag`, `OnEndDrag`.

## Usage Example

```pascal
uses
  ModernTreeView;

procedure TForm1.BuildTree;
var
  Root, Src, Node: TModernTreeNode;
begin
  TreeView.ThemeManager := ThemeManager1;
  TreeView.RoundedCorners := True;
  TreeView.ExpandSignType := mtesAngleBracket;
  TreeView.Options := TreeView.Options + [mtvoShowCheckBoxes, mtvoShowSeparators];
  TreeView.BeginUpdate;
  try
    TreeView.Items.Clear;
    Root := TreeView.Items.Add(nil, 'Workspace');
    Root.Bold := True;
    Src := TreeView.Items.AddChild(Root, 'Components');
    Node := TreeView.Items.AddChild(Src, 'ModernTreeView.pas');
    Node.Checked := True;
    Root.Expand(True);
  finally
    TreeView.EndUpdate;
  end;
end;
```

## Design-Time and Notes

- The Form Designer hides the internal `TModernScrollBar` controls (`csNoDesignVisible`, `csNoDesignSelectable`); runtime scrollbar visibility follows `ScrollBars`.
- During drawing, callbacks (`OnFormatNodeText`, `OnCustomDrawItem`, `OnAdvancedCustomDrawItem`) should leave the node collection intact.
- Node insertion, movement, and deletion belong to the owning `TModernTreeNodes` collection: cross-tree insertion raises `EArgumentException`, while cross-tree moves and deletions leave both trees intact.

## See Also

- [TModernListBox](TModernListBox.md)
- [TModernCheckList](TModernCheckList.md)
- [TModernScrollBar](TModernScrollBar.md)
- [ModernControls Component Index](README.md)
