# TModernComboBox

Custom-painted, theme-aware combo box built on `TModernEditButton` with a `TModernListBox` drop-down popup, inline auto-completion, owner-draw and variable-height row support, and HiDPI scaling. Use it when you need a modern drop-down list or editable combo box that integrates seamlessly with `TModernThemeManager`.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernComboBox` ([`ModernComboBox.pas`](../ModernComboBox.pas)) |
| **Palette** | `ModernControls Lists` |
| **Inherits from** | `TCustomModernComboBox` → [TModernEditButton](TModernEditButton.md) → `TCustomModernMaskEdit` → [TModernEdit](TModernEdit.md) → `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales the drop-down chevron glyph, `ItemHeight`, `ItemWidth`, default row height, and list border chrome via `Scale96ToFont`. |

New controls use `ButtonWidth = 23` logical pixels. Older forms that omitted the width retain 28.

## Overview

- Supports both non-editable drop-down styles (default `csOwnerDrawFixed`, `csDropDownList`, `csOwnerDrawVariable`) and editable text styles (`csDropDown`, `csSimple`, `csOwnerDrawEditableFixed`, `csOwnerDrawEditableVariable`).
- Hosts a `TModernListBox` inside a frameless `TModernPopupForm` that automatically flips above the control when monitor workarea below is insufficient.
- Propagates `ThemeManager`, `Font`, and list selection/item colors to the popup list. Non-editable styles use `Theme.HoverColor` for the field surface when themed.
- Supports inline grapheme-safe auto-completion (`AutoComplete`, `AutoCompleteText`), automatic drop-down opening while typing (`AutoDropDown`), lazy item loading (`OnGetItems`), owner-draw painting (`OnDrawItem`), and per-item measurement (`OnMeasureItem`).
- Supports incremental prefix search in read-only styles (1-second typing timeout) and full keyboard navigation (`Alt+Down`, `F4`, `Space` when read-only, `Up`/`Down`, `Enter`, `Esc`).
- Renders a clean downward chevron in its embedded drop button automatically whenever `Button.Caption`, `Button.Glyph`, and `Button.Images` are not set.

## Types and Enumerations

```pascal
const
  DefaultModernComboAutoCompleteText = [
    cbactEndOfLineComplete,
    cbactRetainPrefixCase,
    cbactSearchAscending
  ];
```

`TCustomModernComboBox` and `TModernComboBox` reuse standard LCL `StdCtrls` types: `TComboBoxStyle`, `TComboBoxAutoCompleteText`, `TDrawItemEvent`, and `TMeasureItemEvent`.

## Published Properties

Inherits text-editing, appearance, border, padding, and embedded button properties from [TModernEditButton](TModernEditButton.md) and [TModernEdit](TModernEdit.md). Properties introduced, re-published, or default-overridden by `TCustomModernComboBox` and `TModernComboBox`:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Style` | `TComboBoxStyle` | `csOwnerDrawFixed` | Controls whether the field is editable (`csDropDown`, `csSimple`, `csOwnerDrawEditableFixed`, `csOwnerDrawEditableVariable`) or selection-only. |
| `Items` | `TStrings` | empty | List of string entries (and optional associated `Objects`) displayed in the drop-down. |
| `ItemIndex` | `Integer` | `-1` | Zero-based index of the currently selected item, or `-1` when no item matches `Text`. |
| `DropDownCount` | `Integer` | `8` | Maximum number of visible rows in the popup list, clamped to `1..100`. |
| `ItemHeight` | `Integer` | `0` | Explicit logical row height in pixels (`0` computes height from font metrics and a minimum of 24 logical px). |
| `ItemWidth` | `Integer` | `0` | Minimum logical width of the drop-down popup (`0` sizes to the widest item or control width). |
| `Sorted` | `Boolean` | `False` | Keeps `Items` alphabetically sorted while preserving the selected item reference when toggled. |
| `AutoComplete` | `Boolean` | `True` (`False` on `TCustomModernComboBox`) | Enables inline prefix completion while typing (or prefix selection in read-only styles). |
| `AutoCompleteText` | `TComboBoxAutoCompleteText` | `DefaultModernComboAutoCompleteText` | Fine-tunes completion options (`cbactEnabled`, `cbactEndOfLineComplete`, `cbactRetainPrefixCase`, `cbactSearchCaseSensitive`, `cbactSearchAscending`). |
| `AutoDropDown` | `Boolean` | `False` | Automatically opens the drop-down popup when the user starts typing. |
| `ArrowKeysTraverseList` | `Boolean` | `False` | When `True` (and `AutoDropDown` is `False`), pressing `Up`/`Down` while closed steps directly through `Items` without opening the popup. |
| `ImageWidth` | `Integer` | `0` | Logical width for leading icons or the drop-down chevron when non-zero (inherited from `TModernEdit`). |
| `ItemColor` | `TColor` | `clDefault` | Background color of popup list items when no theme is active. |
| `ItemTextColor` | `TColor` | `clDefault` | Text color of popup list items when no theme is active. |
| `SelectionColor` | `TColor` | `clHighlight` | Background color of the highlighted popup item (and edit text selection) when no theme is active. |
| `SelectionTextColor` | `TColor` | `clHighlightText` | Text color of the highlighted popup item (and edit text selection) when no theme is active. |
| `RoundedCorners` | `Boolean` | `True` | Enables rounded field corners (re-published default `True`). |
| `DefaultContextMenu` | `Boolean` | `False` | Disables the default edit context menu by default (re-published default `False`). |
| `BorderSpacing` | `TControlBorderSpacing` | — | Standard LCL border spacing. |

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Creates the combo box with `AutoComplete := True` (on `TModernComboBox`), `Style := csOwnerDrawFixed`, `DropDownCount := 8`, and `RoundedCorners := True`.
- `destructor Destroy; override;` — Cancels queued async calls and frees the popup form and internal item list.
- `property Canvas: TCanvas read GetComboCanvas;` — Returns the popup list's `TCanvas` while executing `OnDrawItem`, or the control's own `Canvas` otherwise.
- `property DroppedDown: Boolean read GetDroppedDown write SetDroppedDown;` — Opens (`True`) or closes (`False`, without accepting) the drop-down popup.

## Events

In addition to events inherited from [TModernEditButton](TModernEditButton.md) and [TModernEdit](TModernEdit.md) (such as `OnChange`, `OnEditingDone`, `OnButtonClick`):

| Event | Type | Description |
| --- | --- | --- |
| `OnSelect` | `TNotifyEvent` | Fired after the user selects an item from the drop-down or traverses with arrow keys (`ArrowKeysTraverseList`). |
| `OnDropDown` | `TNotifyEvent` | Fired immediately after the drop-down popup becomes visible. |
| `OnCloseUp` | `TNotifyEvent` | Fired after the drop-down popup closes (whether accepted or cancelled). |
| `OnGetItems` | `TNotifyEvent` | Fired right before the popup opens, allowing items to be populated on demand. |
| `OnMeasureItem` | `TMeasureItemEvent` | Fired for each item to supply a custom row height in pixels. |
| `OnDrawItem` | `TDrawItemEvent` | Fired to custom-paint each row inside the popup list. Use `ComboBox.Canvas` inside the handler. |

## Usage Example

```pascal
uses
  StdCtrls, ModernComboBox;

procedure TForm1.CreateComboBox;
var
  Combo: TModernComboBox;
begin
  Combo := TModernComboBox.Create(Self);
  Combo.Parent := Self;
  Combo.SetBounds(16, 16, 220, 32);
  Combo.Style := csDropDown;
  Combo.Items.Add('Lazarus');
  Combo.Items.Add('Free Pascal');
  Combo.Items.Add('ModernControls');
  Combo.ItemIndex := 0;
  Combo.AutoComplete := True;
  Combo.DropDownCount := 6;
  Combo.ThemeManager := ModernThemeManager1;
  Combo.OnSelect := @ComboSelect;
end;
```

## Design-Time and Notes

- `TCustomModernComboBox` serves as the base class for `TModernComboBox`, [TModernColorBox](TModernColorBox.md), and data-aware combo boxes (`TModernDBComboBox`, `TModernDBLookupComboBox`).
- Setting `Text` directly to a string that does not match `Items[ItemIndex]` resets `ItemIndex` to `-1`.
- On Win32 (`LCLWin32`), the popup list clears its inner border (`FList.Border.Style := psClear`) because `TModernPopupForm` applies a native popup frame.

## See Also

- [TModernComboBoxEx](TModernComboBoxEx.md)
- [TModernColorBox](TModernColorBox.md)
- [TModernListBox](TModernListBox.md)
- [ModernControls Component Index](README.md)
