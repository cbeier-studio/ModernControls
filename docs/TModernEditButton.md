# TModernEditButton

A single-line editor combining `TCustomModernMaskEdit` with an embedded right-aligned `TModernButton` and a configurable keyboard shortcut. Use `TModernEditButton` for lookup fields, browse actions, or custom picker editors, and as the base class for [`TModernSearchBox`](TModernSearchBox.md), [`TModernDateEdit`](TModernDateEdit.md), [`TModernTimeEdit`](TModernTimeEdit.md), [`TModernFileNameEdit`](TModernFileNameEdit.md), and [`TModernDirectoryEdit`](TModernDirectoryEdit.md).

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernEditButton` ([`ModernEditButton.pas`](../ModernEditButton.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | `TCustomModernMaskEdit` → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | Yes (inherited `ThemeManager`; theme updates invalidate the embedded `Button`) |
| **HiDPI** | Scales `ButtonWidth` and button inset via `ScaleFieldMetric` (`Scale96ToForm`), adjusts embedded button corner radius to match `FieldCornerRadius`, and propagates `ImageWidth` to `Button` |

## Overview

- **Embedded action button**: Hosts an owned `TModernEditEmbeddedButton` (`TModernButton` subclass) inside the right edge of the field frame, automatically reserving space in `ContentArea` so text does not overlap the button.
- **Focus-aware visibility**: When `ButtonOnlyWhenFocused` is `True`, the button is shown only while the editor has focus (and at design time) without losing its `Button.Visible` state.
- **Keyboard shortcut**: Pressing `ButtonShortCut` (default `VK_F4`) while the editor is focused and enabled clicks the embedded button and triggers `OnButtonClick`.
- **Shared image list**: Links the editor's `Images` list to the button. Reassigning `Images` at runtime also replaces `Button.Images`. Assign a separate button list after configuring the editor list. The editor also propagates `ImageWidth`.
- **Re-entrancy safety**: Protects `OnButtonClick` dispatch with a free-notification guard in case the button click handler frees the editor.

## Types and Enumerations

- `TModernEditEmbeddedButton` (`TModernButton`) — Internal subcomponent class used for `Button`. Publishes `Caption nodefault` (so clearing the default `'…'` caption streams cleanly) and `Visible` (default `True`), tracking focus suppression separately from `Visible`.

## Published Properties

Inherits all published properties from [`TModernEdit`](TModernEdit.md) (via `TCustomModernMaskEdit`, which keeps `EditMask` protected) and adds:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Button` | `TModernButton` | *(subcomponent, caption `'…'`)* | Embedded action button subcomponent; its properties stream directly under `Button.*` in `.lfm` files. |
| `Flat` | `Boolean` | *(delegates to `Button.Flat`, `stored False`)* | Convenience alias for `Button.Flat`. |
| `ButtonEnabled` | `Boolean` | *(delegates to `Button.Enabled`, `stored False`)* | Convenience alias for `Button.Enabled`. |
| `ButtonHint` | `TTranslateString` | Empty | Alias for `Button.Hint`. A nonempty hint enables `Button.ShowHint`. Stored through the button. |
| `ButtonCaption` | `TCaption` | *(delegates to `Button.Caption`, `stored False`)* | Convenience alias for `Button.Caption` (constructor sets `'…'`). |
| `ButtonImageIndex` | `TImageIndex` | *(delegates to `Button.ImageIndex`, `stored False`)* | Convenience alias for `Button.ImageIndex` (`-1` by default). |
| `ButtonShortCut` | `TShortCut` | `VK_F4` | Keyboard shortcut that activates the embedded button when focused (`0` disables it). |
| `ButtonOnlyWhenFocused` | `Boolean` | `False` | Displays the embedded button only while the editor has focus at runtime. |
| `ButtonWidth` | `Integer` | `23` for new controls | Embedded button width in logical pixels at 96 DPI, clamped to `1..High(SmallInt)`. Older forms with no stored width retain 28. |

## Public Properties and Methods

Inherits public properties and methods from `TCustomModernMaskEdit` (including `TryFormatValue`, `UnmaskedText`, `EditValue`, `SaveLiterals`, `BlankChar`) and [`TModernEdit`](TModernEdit.md).

## Events

Inherits all events from [`TModernEdit`](TModernEdit.md) and adds:

| Event | Type | Description |
| --- | --- | --- |
| `OnButtonClick` | `TNotifyEvent` | Fired when the embedded `Button` is clicked or triggered via `ButtonShortCut`. |

## Usage Example

```pascal
var
  LookupEdit: TModernEditButton;
begin
  LookupEdit := TModernEditButton.Create(Self);
  LookupEdit.Parent := Self;
  LookupEdit.TextHint := 'Select customer...';
  LookupEdit.ButtonCaption := '...';
  LookupEdit.ButtonShortCut := VK_F4;
  LookupEdit.OnButtonClick := @LookupCustomerClick;
end;
```

## Design-Time and Notes

- **Design-time property editor**: [`moderncontrolsreg.pp`](../moderncontrolsreg.pp) registers `TModernImageIndexEditor` for `TModernEditButton.ButtonImageIndex`, resolving thumbnails from `Button.Images` (or falling back to `Images`).
- **`.lfm` streaming**: `Flat`, `ButtonEnabled`, `ButtonCaption`, and `ButtonImageIndex` are marked `stored False` so settings serialize canonically through the `Button` subcomponent without duplication.

## See Also

- [TModernEdit](TModernEdit.md)
- [TModernMaskEdit](TModernMaskEdit.md)
- [TModernSearchBox](TModernSearchBox.md)
- [TModernDateEdit](TModernDateEdit.md)
- [TModernTimeEdit](TModernTimeEdit.md)
- [TModernFileNameEdit](TModernFileNameEdit.md)
- [TModernDirectoryEdit](TModernDirectoryEdit.md)
- [ModernControls Component Index](README.md)
