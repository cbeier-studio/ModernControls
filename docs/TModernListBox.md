# TModernListBox

Custom-painted, theme-aware list box with an embedded `TModernScrollBar`, rounded-corner clipping, multi-column layout, multi-selection, type-ahead UTF-8 search, variable item heights, and HiDPI support. Use it as a themed replacement for `TListBox` or as the base class for custom lists like `TModernCheckList`.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernListBox` ([`ModernListBox.pas`](../ModernListBox.pas)) |
| **Palette** | `ModernControls Lists` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales border width, `CornerRadius`, embedded scrollbar width (`16`), text padding (`6`), and automatic row height via `Scale96ToFont`; scales explicit `ItemHeight` in `ChangeScale`; passes `GetCanvasScaleFactor` to `DrawModernRoundedRect`. |

## Overview

- Renders rows inside an antialiased rounded frame using region clipping (`ExtSelectClipRgn`) so selection highlights do not bleed over rounded corners.
- Hosts an internal vertical `TModernScrollBar` that automatically appears when content overflows the viewport and inherits `ThemeManager`.
- Uses `Palette.WindowColor`, `Palette.BorderColor`, `Palette.SelectionColor`, `Palette.TextColor`, and `Palette.MutedTextColor` when bound to a `TModernThemeManager`.
- Supports single-select, multi-select (`MultiSelect`), extended Shift/Ctrl(Cmd) selection (`ExtendedSelect`), multi-column flow (`Columns`), alphabetical sorting (`Sorted`), and `IntegralHeight` clipping.
- Supports custom row measurement (`OnMeasureItem`) with cached variable-height row offsets, and custom item rendering (`OnDrawItem`).
- Supports keyboard navigation (`Up`, `Down`, `Left`/`Right` when `Columns > 1`, `Home`, `End`, `PageUp`, `PageDown`, `Space`), incremental UTF-8 type-ahead prefix search (1-second timeout), mouse-wheel scrolling (3 rows per notch), and RTL layout (`BidiMode`).

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager binding, automatically propagated to the internal `TModernScrollBar`. |
| `Items` | `TStrings` | empty | List of display strings (and optional `Objects`). |
| `ItemIndex` | `Integer` | `-1` | Zero-based index of the active/focused item, or `-1` when none is selected. |
| `TopIndex` | `Integer` | `0` | Index of the first item on the topmost visible row. |
| `Columns` | `Integer` | `1` | Number of equal-width columns laid out left-to-right (or RTL), clamped to `1..High(SmallInt)`. |
| `ItemHeight` | `Integer` | `0` | Explicit row height in pixels (`0` computes row height automatically from `Font` metrics plus scaled padding). |
| `MultiSelect` | `Boolean` | `False` | Enables selecting multiple items simultaneously. |
| `ExtendedSelect` | `Boolean` | `True` | When `MultiSelect` is `True`, uses Shift for range selection and Ctrl/Cmd for toggling. When `False`, plain clicks toggle individual items. |
| `ClickOnSelChange` | `Boolean` | `True` | Invokes `Click` automatically when keyboard navigation changes selection. |
| `IntegralHeight` | `Boolean` | `False` | Omits partially clipped bottom rows from painting and hit-testing. |
| `Sorted` | `Boolean` | `False` | Keeps `Items` sorted alphabetically. |
| `Options` | `TListBoxOptions` | `[lboDrawFocusRect]` | Standard LCL list box options; `lboDrawFocusRect` controls focus rectangle drawing on the active item. |
| `ShowFocus` | `Boolean` | `True` (`stored False`) | Convenience Boolean synced with `lboDrawFocusRect in Options`. |
| `Border` | `TPen` | `Color = clBtnShadow` | Outer frame border pen (overridden by `Palette.BorderColor` when themed). |
| `RoundedCorners` | `Boolean` | `True` | Enables antialiased rounded outer frame and row clipping. |
| `CornerRadius` | `Integer` | `4` | Logical corner radius in pixels, clamped to `0..32`. |
| `SelectionColor` | `TColor` | `clHighlight` | Background fill color for selected rows when no theme is active. |
| `SelectionTextColor` | `TColor` | `clHighlightText` | Text color for selected rows when no theme is active. |
| `Color` | `TColor` | `clWindow` | List surface color when no theme is active. |
| `ParentColor` | `Boolean` | `False` | Uses explicit `Color` by default rather than inheriting parent background. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via `Tab`. |

Also publishes standard LCL properties: `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Font`, `ParentFont`, `BidiMode`, `ParentBidiMode`, `Enabled`, `Visible`, `TabOrder`, `PopupMenu`, `Hint`, `ShowHint`, `ParentShowHint`.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Creates the list box with initial bounds `160×112` and its internal `TModernScrollBar`.
- `destructor Destroy; override;` — Frees the scrollbar, border pen, selection bitset, and item lists.
- `procedure Clear;` — Removes all items from `Items`.
- `procedure ClearSelection;` — Clears selection and sets `ItemIndex := -1`.
- `function GetSelectedText: string;` — Returns `Items[ItemIndex]`, or an empty string when `ItemIndex` is out of range.
- `procedure SelectAll;` — Selects all items when `MultiSelect` is `True` and fires `OnSelectionChange(Self, False)` if any changed.
- `function PreferredListWidth(ShowScrollBar: Boolean): Integer;` — Computes the pixel width required to show the widest item across `Columns` (plus optional scrollbar width).
- `function RowsHeight(FirstRow, NumberOfRows: Integer): Int64;` — Returns the total pixel height of `NumberOfRows` starting at `FirstRow`, accounting for variable heights from `OnMeasureItem`.
- `function ItemRect(Index: Integer): TRect;` — Returns the client bounding rectangle of `Index`, or an empty rect if out of range.
- `function ItemAtPos(const Position: TPoint; Existing: Boolean): Integer;` — Hit-tests client coordinates and returns the item index, or `-1` if outside the viewport (or beyond `Count - 1` when `Existing = True`).
- `property Canvas;` — Control canvas exposed for `OnDrawItem` handlers.
- `property Count: Integer read GetCount;` — Number of items in `Items`.
- `property SelCount: Integer read GetSelCount;` — Number of currently selected items.
- `property Selected[Index: Integer]: Boolean read GetSelected write SetSelected;` — Gets or sets the selection state of a specific item.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnSelectionChange` | `TSelectionChangeEvent` | Fired whenever the selection or `ItemIndex` changes (`User` indicates user-driven vs. programmatic changes). |
| `OnMeasureItem` | `TMeasureItemEvent` | Fired per item to supply custom variable row heights in pixels. |
| `OnDrawItem` | `TDrawItemEvent` | Fired to custom-paint each visible row (`State` includes `odSelected`, `odFocused`, `odDisabled`). |

Also publishes standard LCL events: `OnClick`, `OnDblClick`, `OnKeyDown`, `OnKeyUp`, `OnKeyPress`, `OnUTF8KeyPress`, `OnEnter`, `OnExit`, `OnShowHint`, `OnMouseDown`, `OnMouseUp`, `OnMouseMove`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnContextPopup`, `OnMouseEnter`, `OnMouseLeave`, `OnResize`, `OnChangeBounds`.

## Usage Example

```pascal
uses
  ModernListBox;

procedure TForm1.CreateListBox;
var
  ListBox: TModernListBox;
begin
  ListBox := TModernListBox.Create(Self);
  ListBox.Parent := Self;
  ListBox.SetBounds(16, 16, 220, 160);
  ListBox.ThemeManager := ModernThemeManager1;
  ListBox.MultiSelect := True;
  ListBox.Items.AddStrings(['Alpha', 'Beta', 'Gamma', 'Delta']);
  ListBox.ItemIndex := 0;
  ListBox.OnSelectionChange := @ListSelectionChange;
end;
```

## Design-Time and Notes

- `ShowFocus` is `stored False`; `.lfm` files persist `Options` (`lboDrawFocusRect`).
- The embedded `TModernScrollBar` is created at runtime and excluded from `.lfm` streaming via `GetChildren`. It remains non-selectable in the Form Designer (`csNoDesignSelectable`), becoming visible when items overflow the viewport.
- On macOS (`LCLCocoa`), `CreateWnd` prepares the view for alpha compositing (`PrepareModernAlphaWindow`), and `DoMouseWheel` checks `ModernMouseWheelAlreadyHandled` to prevent duplicate wheel events when scrolling over the embedded scrollbar.
- `TModernListBox` serves as the base class for [TModernCheckList](TModernCheckList.md), `TModernDBListBox` (via the protected virtual `AcceptValueChange` hook), and the drop-down popup list inside [TModernComboBox](TModernComboBox.md).

## See Also

- [TModernCheckList](TModernCheckList.md)
- [TModernComboBox](TModernComboBox.md)
- [TModernScrollBar](TModernScrollBar.md)
- [ModernControls Component Index](README.md)
