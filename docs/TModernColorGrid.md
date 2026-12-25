# TModernColorGrid

## Swatch borders

`ShowSwatchBorder` defaults to `False` and preserves the automatic
outline for a swatch that matches the surface. Set it to `True` to
outline every swatch with `SwatchBorderColor`. The default
`clDefault` uses the theme divider or `clBtnShadow`, and
`clNone` suppresses the explicit outline.

Compact, theme-aware swatch grid control for selecting one or multiple colors from a customizable palette, with configurable swatch shapes, inline captions, tooltips, keyboard navigation, and an optional `"Add color…"` button. Use it for inline palette pickers, tag/category color selectors, or color popups.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernColorGrid` ([`ModernColorGrid.pas`](../ModernColorGrid.pas)) |
| **Palette** | `ModernControls Lists` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `SwatchSize`, inter-swatch gap (`4`), container corner radius (`12`), border widths, captions, and `AddButton` dimensions via `Scale96ToFont`; passes `GetCanvasScaleFactor` to `DrawModernRoundedRect` and `DrawModernCircle`. |

## Overview

- Pre-populated with a curated 15-color palette arranged in 5 columns (3 rows), customizable via the `Items` collection (`TModernColorGridItems`).
- Renders swatches as sharp squares (`mctsSquare`), rounded squares (`mctsRoundedSquare`), or circles (`mctsCircle`) with shape-accurate hit-testing.
- Supports single-select (`SelectedColor`) and multi-select (`MultiSelect = True`, `SelectedColors`) modes with customizable `SelectionBorder` and `ShowSelection`.
- Optionally displays per-swatch captions (`ShowCaption = True`) using `TModernColorGridItem.DisplayText`, automatically choosing a contrasting text color and shrinking/truncating text to fit inside the swatch (including inscribed circle bounds).
- Shows per-swatch hover hints automatically (`ShowHint = True` by default), displaying each item's `DisplayText` or color name via `CM_HINTSHOW`.
- Optionally displays an embedded `TModernButton` (`ShowAddButton = True`, accessible via `AddButton`) that opens `ColorDialog` (or a temporary dialog) after firing `OnAddButtonClick` and appends the chosen color.
- Full keyboard navigation: `Left`, `Right`, `Up`, `Down`, `Home`, `End` move focus; `Enter` and `Space` activate the focused swatch; `Insert` invokes the Add button when visible.

## Types and Enumerations

```pascal
TModernColorTokenShape = (mctsSquare, mctsRoundedSquare, mctsCircle);
TModernColorArray = array of TColor;

TModernColorGridTokenEvent = procedure(Sender: TObject; Index: Integer) of object;
TModernColorGridAddEvent = procedure(Sender: TObject; Dialog: TColorDialog;
  var Allow: Boolean) of object;
```

### `TModernColorGridItem`

Inherits from `TCollectionItem`.

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Color` | `TColor` | `clBlack` | Swatch color (`clDefault` paints as `clBlack`; swatches matching the grid surface receive a subtle outline). |
| `DisplayText` | `string` | `''` | Optional short label shown inside the swatch (when `ShowCaption = True`) and in hover hints (falls back to `ColorToString(Color)`). |
| `Selected` | `Boolean` | `False` | Selection state of the swatch. In single-select mode, setting `True` deselects all other items. |

### `TModernColorGridItems`

Inherits from `TOwnedCollection`.

- `constructor Create(AOwner: TModernColorGrid);`
- `function Add: TModernColorGridItem;`
- `property Items[Index: Integer]: TModernColorGridItem read GetItem; default;`

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Items` | `TModernColorGridItems` | 15 default colors | Collection of `TModernColorGridItem` swatches displayed in row-major order. |
| `Columns` | `Integer` | `5` | Maximum number of swatches per row (minimum `1`). |
| `SwatchSize` | `Integer` | `32` | Logical width and height of each swatch slot at 96 DPI (minimum `1`). |
| `SwatchShape` | `TModernColorTokenShape` | `mctsSquare` | Geometric shape of each swatch (`mctsSquare`, `mctsRoundedSquare`, `mctsCircle`). |
| `MultiSelect` | `Boolean` | `False` | Allows multiple swatches to be selected simultaneously; clicking toggles each swatch. |
| `ShowSelection` | `Boolean` | `True` | Paints `SelectionBorder` around selected swatches. |
| `ShowFocusBorder` | `Boolean` | `True` | Draws a focus rectangle around the keyboard-focused swatch when the control has focus. |
| `ShowCaption` | `Boolean` | `False` | Draws each item's `DisplayText` centered inside its swatch with automatic contrast ink. |
| `RoundedCorners` | `Boolean` | `True` | Rounds the outer container frame corners (`12` logical px radius). |
| `Border` | `TPen` | `Color = clDefault` | Outer frame border pen (`clDefault` resolves to theme divider color or `clBtnShadow`). |
| `SelectionBorder` | `TPen` | `Color = clDefault`, `Width = 2` | Outline pen for selected swatches (`clDefault` resolves to theme accent or `clHighlight`). |
| `ShowAddButton` | `Boolean` | `False` | Displays the `"Add color…"` button below the swatch grid. |
| `ColorDialog` | `TColorDialog` | `nil` | Optional `TColorDialog` used when adding a color; a temporary dialog is created if `nil`. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager binding, also applied to the embedded `AddButton`. |
| `AutoSize` | `Boolean` | `True` | Automatically resizes the control to fit all rows, columns, insets, and the optional add button. |
| `Color` | `TColor` | `clWindow` | Container background color when no theme is active. |
| `ParentColor` | `Boolean` | `False` | Uses explicit `Color` by default rather than parent background. |
| `ShowHint` | `Boolean` | `True` | Enables per-swatch tooltips by default. |
| `ParentShowHint` | `Boolean` | `False` | Decouples `ShowHint` from the parent so swatch hints work out of the box. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via `Tab`. |

Also publishes standard LCL properties: `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentFont`, `PopupMenu`, `TabOrder`, `Visible`.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Creates the grid with 15 default swatches in 5 columns, `AutoSize := True`, and the embedded `AddButton`.
- `destructor Destroy; override;` — Frees the internal button, items collection, and border pens.
- `property SelectedColor: TColor read GetSelectedColor write SetSelectedColor;` — Gets the first selected swatch's color (or `clNone`), or selects the first matching swatch (clearing prior selections).
- `property SelectedColors: TModernColorArray read GetSelectedColors write SetSelectedColors;` — Gets or sets all selected swatch colors (respects `MultiSelect`).
- `property AddButton: TModernButton read FAddButton;` — Direct access to the embedded `"Add color…"` button for customizing its caption or styling at runtime.
- `property AddingColor: Boolean read FAddingColor;` — `True` while the add-color dialog workflow is active.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired when user interaction changes swatch selection state. |
| `OnSelect` | `TNotifyEvent` | Fired when user interaction causes an item to become selected. |
| `OnSwatchClick` | `TModernColorGridTokenEvent` | Fired whenever a swatch is clicked or activated via `Enter`/`Space`, passing its current `Index`. |
| `OnAddButtonClick` | `TModernColorGridAddEvent` | Fired before the add-color `Dialog` executes; lets you configure `Dialog` or cancel by setting `Allow := False`. |

Also publishes standard LCL events: `OnChangeBounds`, `OnClick`, `OnContextPopup`, `OnDblClick`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnMouseDown`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseMove`, `OnMouseUp`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnResize`.

## Usage Example

```pascal
uses
  Graphics, ModernColorGrid;

procedure TForm1.CreateColorGrid;
var
  Grid: TModernColorGrid;
begin
  Grid := TModernColorGrid.Create(Self);
  Grid.Parent := Self;
  Grid.Left := 16;
  Grid.Top := 16;
  Grid.Columns := 5;
  Grid.SwatchShape := mctsCircle;
  Grid.SwatchSize := 32;
  Grid.ShowAddButton := True;
  Grid.ThemeManager := ModernThemeManager1;
  Grid.SelectedColor := clBlack;
  Grid.OnSelect := @GridColorSelected;
end;
```

## Design-Time and Notes

- `DefineProperties` streams a synthetic `EmptyItems` boolean property when `Items.Count = 0` so clearing the 15 constructor-created swatches at design time persists properly across `.lfm` reloads.
- `AddButton` is excluded from design-time selection and `.lfm` child streaming (`GetChildren` skips `FAddButton`).
- On macOS (`LCLCocoa`), `CreateWnd` calls `PrepareModernAlphaWindow` and `Paint` calls `ClearModernAlphaWindow` so rounded outer corners composite cleanly against parent surfaces.

## See Also

- [TModernColorBox](TModernColorBox.md)
- [TModernColorButton](TModernColorButton.md)
- [ModernControls Component Index](README.md)
