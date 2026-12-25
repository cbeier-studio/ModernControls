# TModernSearchBox

A search input box extending `TModernEditButton` with a built-in leading magnifier icon, an embedded clear button, debounced search triggering, and a bounded query history list. Use `TModernSearchBox` for filter bars, live search fields, and command or document search inputs.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernSearchBox` ([`ModernSearchBox.pas`](../ModernSearchBox.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | Yes (inherited `ThemeManager`; magnifier, cross icon, and embedded buttons follow active theme colors) |
| **HiDPI** | Scales default leading magnifier (`16`), cross stroke/span, minimum text clearance, and button layout with `Scale96ToFont`; resolves `Images` at target PPI and canvas scale factor |

`ShowIcon` defaults to `True`. Set it to `False` to hide the default magnifier and reclaim its space. Explicit `Images` and `Glyph` are still shown.

Assign `ButtonDropDownMenu` to open a menu from the action button and use `ClearHint` to customize the clear button hint.

## Overview

- **Default leading search icon**: Paints a scalable vector magnifier (`DrawModernMagnifier`) on the left unless overridden via `Images`/`ImageIndex` or `Glyph`.
- **Dual trailing buttons**: Combines the inherited action `Button` (default caption `'⋯'`, `Flat = True`, `Transparent = True`) with an internal clear button (default vector cross or `ClearImageIndex` from `Images`).
- **Debounced and explicit search**: When `SearchDelay > 0`, text edits restart an internal timer that fires `OnSearch` after the delay elapses. Pressing `Enter` cancels any pending timer, records non-empty text at the front of `History`, and immediately fires `OnSearch`.
- **Keyboard clear**: Pressing `Escape` while enabled, writable, non-empty, and `ShowClearButton = True` triggers `OnClearClick` (or calls `Clear` if `OnClearClick` is unassigned).
- **Search history**: Maintains a `TStrings` list capped at `HistoryMax` entries (most recent first, moving existing duplicates to index `0`).

## Published Properties

Inherits all published properties from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md), and adds or overrides:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `RoundedCorners` | `Boolean` | `True` | Re-published with default `True`. |
| `ShowButton` | `Boolean` | *(delegates to `Button.Visible`, `stored False`)* | Convenience alias showing or hiding the inherited action `Button`. |
| `ShowClearButton` | `Boolean` | `True` | Shows or hides the embedded clear (`×`) button. |
| `ClearOnlyWhenNotEmpty` | `Boolean` | `False` | Displays the clear button only when `Text` is non-empty. |
| `ButtonImageIndex` | `TImageIndex` | `-1` | Index in `Images` drawn on the embedded action `Button` (replaces inherited alias with independent storage). |
| `ClearImageIndex` | `TImageIndex` | `-1` | Index in `Images` drawn on the clear button; `-1` paints the default vector cross. |
| `SearchDelay` | `Integer` | `0` | Debounce delay in milliseconds before firing `OnSearch` after typing (`0` disables automatic timer-based search). |
| `History` | `TStrings` | *(empty)* | List of recent search queries recorded when executing search via `Enter`. |
| `HistoryMax` | `Integer` | `10` | Maximum number of items retained in `History` (`0` disables recording). |

A leading image from a scaled list uses the resolution selected by the LCL, including when vertical text padding leaves less room than the field frame. The action and clear buttons draw their list images at the selected size when they fit, and scale them proportionally if their button is smaller.

## Public Properties and Methods

Inherits all public properties and methods from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md).

## Events

When `OnChange` returns, a previously focused SearchBox restores focus
if the same form is still active and the control remains focusable.

Inherits all events from [`TModernEditButton`](TModernEditButton.md) (including `OnButtonClick`, `OnChange`, `OnValidate`) and adds:

| Event | Type | Description |
| --- | --- | --- |
| `OnSearch` | `TNotifyEvent` | Fired when the user presses `Enter` or when the `SearchDelay` timer expires. |
| `OnClearClick` | `TNotifyEvent` | Fired when the clear button is clicked or `Escape` is pressed; if unassigned, `Clear` is called automatically. |

## Usage Example

```pascal
var
  SearchBox: TModernSearchBox;
begin
  SearchBox := TModernSearchBox.Create(Self);
  SearchBox.Parent := Self;
  SearchBox.TextHint := 'Search records...';
  SearchBox.SearchDelay := 300;
  SearchBox.ClearOnlyWhenNotEmpty := True;
  SearchBox.HistoryMax := 20;
  SearchBox.OnSearch := @HandleSearch;
end;
```

## Design-Time and Notes

- **Design-time property editors**: [`moderncontrolsreg.pp`](../moderncontrolsreg.pp) registers `TModernImageIndexEditor` for both `TModernSearchBox.ButtonImageIndex` and `TModernSearchBox.ClearImageIndex`, resolving thumbnails from `Images`.
- **Legacy `.lfm` compatibility**: `DefineProperties` reads the legacy `OnAction` event property directly into `OnButtonClick` for backward compatibility with older forms.
- **Dialog keys**: Requests `DLGC_WANTALLKEYS` for `VK_RETURN` and `VK_ESCAPE` so pressing `Enter` or `Escape` inside a dialog triggers search/clear instead of closing the dialog prematurely.

## See Also

- [TModernEditButton](TModernEditButton.md)
- [TModernEdit](TModernEdit.md)
- [ModernControls Component Index](README.md)
