# TModernChip

A compact, focusable interactive tag/pill control (`TCustomControl`) supporting assist, filter, input, and suggestion chip styles, optional leading icons, removable close buttons, elevation shadows, and per-state color overrides. Use it standalone for filters and actions, or managed in groups by `TModernChipsPanel` and `TModernChipsEdit`.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernChips` ([`ModernChips.pas`](../ModernChips.pas)) |
| **Palette** | `ModernControls Labels` |
| **Inherits from** | `TCustomControl -> TWinControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (`ThemeManager`) |
| **HiDPI** | Scales `CornerRadius` (`8`), `Padding` (`12`), close button hit region (`28`), icon/checkmark spacing, minimum height (`32`), fallback `Glyph`, and elevation shadow metrics via `Scale96ToFont`; resolves DPI-aware `Images.ResolutionForPPI` and renders anti-aliased borders and drop shadows using `GetCanvasScaleFactor` |

## Overview

- Supports four Material-style chip roles via `Kind` (`TModernChipKind`):
  - `mckAssist` *(default)*: triggers `OnClick` without toggling `Selected`.
  - `mckFilter`: clicking or pressing `Space`/`Enter` toggles `Selected` and displays a leading checkmark while selected (replacing the leading icon).
  - `mckInput` and `mckSuggestion`: interactive chips typically paired with `Removable = True` or click actions.
- Supports a leading icon via `Glyph` (`TBitmap`, takes priority when non-empty) or `Images`/`ImageIndex` (with `ImageWidth`).
- Supports an optional trailing close (`×`) button when `Removable = True`; clicking the trailing close area or pressing `Delete` / `Backspace` while focused invokes `OnRemove` (and `OnChipRemoved` when standalone).
- Supports optional elevation drop shadow (`Elevated = True`), configurable border visibility (`ShowBorder`), `CornerRadius`, horizontal `Padding`, and six per-state color overrides (`Selected*Color` and `Unselected*Color`).
- Keyboard focusable (`TabStop = True`, `AutoSize = True`, default size `96x32`): `Space` and `Enter` call `Click`; `Delete` and `Backspace` trigger removal when `Removable = True`.

## Types and Enumerations

### `TModernChipKind`

```pascal
TModernChipKind = (mckAssist, mckFilter, mckInput, mckSuggestion);
```

- `mckAssist`: action/assist chip (does not toggle `Selected` on click).
- `mckFilter`: toggleable filter chip (clicking toggles `Selected` and paints a checkmark when selected).
- `mckInput`: input token chip (typically removable).
- `mckSuggestion`: suggestion chip triggering an action on click.

## Published Properties

In addition to standard LCL layout and appearance properties (`Align`, `Anchors`, `BorderSpacing`, `Caption`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `TabOrder`, `Visible`):

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Kind` | `TModernChipKind` | `mckAssist` | Behavioral and visual chip category (`mckFilter` auto-toggles `Selected` on click and shows a checkmark when selected). |
| `Selected` | `Boolean` | `False` | Selection state of the chip. Changing it fires `OnChipSelected` (and `OnSelect` when becoming `True`). |
| `Removable` | `Boolean` | `False` | Displays a trailing `×` close button and enables `Delete`/`Backspace` removal requests. |
| `Elevated` | `Boolean` | `False` | Renders a soft anti-aliased drop shadow around the chip body and reserves shadow insets. |
| `ShowBorder` | `Boolean` | `True` | Shows or hides the rounded outline stroke. |
| `CornerRadius` | `Integer` | `8` | Logical 96-DPI corner radius (clamped to half the body height). |
| `Padding` | `Integer` | `12` | Logical 96-DPI horizontal inner padding on the leading and trailing edges. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying surface, hover, selection, border, focus, text, and muted colors. |
| `Images` | `TCustomImageList` | `nil` | Image list supplying the leading icon (used when `Glyph` is empty). |
| `ImageIndex` | `TImageIndex` | `-1` | Icon index in `Images`. |
| `ImageWidth` | `Integer` | `0` | Desired 96-DPI image/glyph width (`0` uses natural image list or bitmap width). |
| `Glyph` | `TBitmap` | *(empty)* | Leading bitmap icon (takes precedence over `Images` when non-empty). |
| `SelectedBorderColor` | `TColor` | `clDefault` | Optional border override when selected (`clDefault` falls back to host or theme). |
| `SelectedFillColor` | `TColor` | `clDefault` | Optional fill override when selected (`clDefault` falls back to host, palette, or theme). |
| `SelectedTextColor` | `TColor` | `clDefault` | Optional text/icon override when selected (`clDefault` falls back to host or theme). |
| `UnselectedBorderColor` | `TColor` | `clDefault` | Optional border override when unselected. |
| `UnselectedFillColor` | `TColor` | `clDefault` | Optional fill override when unselected. |
| `UnselectedTextColor` | `TColor` | `clDefault` | Optional text/icon override when unselected. |
| `ID` | `string` | `''` | Optional application-defined string identifier for the chip. |
| `Index` | `Integer` | `-1` | Optional index metadata (maintained automatically when hosted in `TModernChipsPanel` / `TModernChipsEdit`). |
| `ColorIndex` | `Integer` | `-1` | Optional explicit index into a host `TModernChipsPanel.ColorPalette` (`-1` uses `Index`). |
| `AutoSize` | `Boolean` | `True` | Automatically sizes to fit caption, icon/checkmark, close button, padding, and shadow insets. |
| `TabStop` | `Boolean` | `True` | Enables keyboard focus and keyboard activation/removal. |

## Public Properties and Methods

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Data` | `property Data: Pointer` | Untyped runtime pointer for attaching arbitrary application data to the chip. |
| `Click` | `procedure Click; override;` | Toggles `Selected` if `Kind = mckFilter`, then invokes `inherited Click` (`OnClick`) if enabled and still alive. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnClick` | `TNotifyEvent` | Fired when the chip body is clicked or activated via `Space`/`Enter` (after toggling `Selected` for `mckFilter`). |
| `OnSelect` | `TNotifyEvent` | Fired when `Selected` transitions from `False` to `True`. |
| `OnChipSelected` | `TNotifyEvent` | Fired whenever `Selected` changes (to either `True` or `False`). |
| `OnRemove` | `TNotifyEvent` | Fired when the close (`×`) area is clicked or `Delete`/`Backspace` is pressed on a removable chip. |
| `OnChipRemoved` | `TNotifyEvent` | Fired on standalone removable chips right after `OnRemove` (if not freed inside `OnRemove`), and on hosted chips when removed from `TModernChipsPanel` or `TModernChipsEdit` just before the host's `OnChipRemoved` and freeing. |
| `OnDblClick`, `OnContextPopup` | LCL events | Standard double-click and context menu events. |
| `OnEnter`, `OnExit` | `TNotifyEvent` | Focus enter/exit events. |
| `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnUTF8KeyPress` | LCL keyboard events | Standard keyboard events. |
| `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp` | LCL mouse events | Standard pointer events. |
| `OnResize`, `OnChangeBounds` | `TNotifyEvent` | Layout change events. |

## Usage Example

```pascal
var
  FilterChip: TModernChip;
begin
  FilterChip := TModernChip.Create(Self);
  FilterChip.Parent := Self;
  FilterChip.ThemeManager := ThemeManager1;
  FilterChip.Caption := 'In Stock';
  FilterChip.Kind := mckFilter;
  FilterChip.Removable := True;
  FilterChip.OnChipSelected := @HandleFilterToggled;
  FilterChip.OnRemove := @HandleFilterRemoved;
end;
```

## Design-Time and Notes

- **Property editor**: `ModernControlsReg` registers `TModernImageIndexEditor` for `TModernChip.ImageIndex`.
- **Standalone vs. hosted behavior**: `TModernChip` does not free itself automatically when the close button is clicked; handle `OnRemove` (or `OnChipRemoved`) to hide or free standalone chips. When hosted inside `TModernChipsPanel` or `TModernChipsEdit`, the host handles removal automatically. Inside `TModernChipsEdit`, unselected chips use a button/blended fill to stand out against the editor background, focused enabled chips highlight using selected styling, and `Delete`/`Backspace` removal requires the chip to be focused.
- **Cocoa alpha transparency**: On macOS (`LCLCocoa`), `CreateWnd` calls `PrepareModernAlphaWindow(Self)` and `Paint` clears the alpha buffer when not directly inside a `TCustomPanel`, keeping rounded corners and elevation shadows clean.

## See Also

- [TModernChipsPanel](TModernChipsPanel.md)
- [TModernChipsEdit](TModernChipsEdit.md)
- [TModernBadge](TModernBadge.md)
- [TModernLabel](TModernLabel.md)
- [TModernButtonGroup](TModernButtonGroup.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
