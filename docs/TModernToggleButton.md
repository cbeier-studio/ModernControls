# TModernToggleButton

A focusable two-state or three-state toggle button inheriting from `TModernBitButton`, supporting checked, unchecked, and optional grayed (indeterminate) states with dedicated per-state icons. Use it for toolbar formatting toggles (Bold/Italic), filter switches, and tri-state options that need full keyboard accessibility.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernToggleButton` ([`ModernToggleButton.pas`](../ModernToggleButton.pas)) |
| **Palette** | `ModernControls Buttons` |
| **Inherits from** | [TModernBitButton](TModernBitButton.md) `-> TCustomControl -> TWinControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (inherited `ThemeManager` from `TModernBitButton`) |
| **HiDPI** | Inherited from `TModernBitButton` (DPI-scaled metrics, focus ring, anti-aliased rounded corners, and `Images.ResolutionForPPI` for state icons) |

## Overview

- Cycles `State` (`TCheckBoxState`) on each click or keyboard activation (`Space` / `Enter`):
  - When `AllowGrayed = False` *(default)*: `cbUnchecked -> cbChecked -> cbUnchecked`.
  - When `AllowGrayed = True`: `cbUnchecked -> cbChecked -> cbGrayed -> cbUnchecked`.
- Maps both `cbChecked` and `cbGrayed` to the latched (`bsExclusive`) visual button state, and blends the `cbGrayed` fill 30% back toward the resting fill (`AdjustStateFill`) to visually distinguish the indeterminate state from `cbChecked`.
- Supports dedicated image list indices for `CheckedImageIndex` and `GrayedImageIndex`, falling back to inherited `ImageIndex` when unset (`-1`).
- Updates `State` and fires `OnChange` before calling `inherited Click` (`OnClick`), guarded against self-destruction in event handlers.

## Types and Enumerations

Uses `TCheckBoxState = (cbUnchecked, cbChecked, cbGrayed)` from LCL `StdCtrls`.

## Published Properties

Inherits all published properties from [TModernBitButton](TModernBitButton.md) (including `ThemeManager`, `Tone`, `Primary`, `Flat`, `Transparent`, `Images`, `ImageIndex`, `ImageWidth`, `Glyph`, `Layout`, `Alignment`, `ShowImage`, `ShowCaption`, `Badge*`, `CornerRadius`, `RoundedCorners`, `FocusColor`, `ShowFocus`, `TabStop`, `TabOrder`, `AutoSize`, `Align`, `Anchors`, `BorderSpacing`, `Constraints`, etc.) and introduces:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AllowGrayed` | `Boolean` | `False` | Enables cycling through the third (`cbGrayed`) indeterminate state on click. |
| `State` | `TCheckBoxState` | `cbUnchecked` | Current toggle state (`cbUnchecked`, `cbChecked`, or `cbGrayed`). Streamed in `.lfm`. |
| `Checked` | `Boolean` | `False` *(not stored)* | Convenience boolean property (`stored False`): `True` iff `State = cbChecked`; setting assigns `cbChecked` or `cbUnchecked`. |
| `CheckedImageIndex` | `TImageIndex` | `-1` | Image list index used when `State = cbChecked` (falls back to `ImageIndex` when `-1`). |
| `GrayedImageIndex` | `TImageIndex` | `-1` | Image list index used when `State = cbGrayed` (falls back to `ImageIndex` when `-1`). |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes `CheckedImageIndex := -1` and `GrayedImageIndex := -1` with inherited `TModernBitButton` defaults. |
| `Click` | `procedure Click; override;` | Advances `State` (firing `OnChange`), then invokes `inherited Click` (`OnClick`) if the control is still alive. |

## Events

In addition to events inherited from [TModernBitButton](TModernBitButton.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired whenever `State` (or `Checked`) changes at runtime (outside `csLoading`, `csDesigning`, and `csDestroying`). |

## Usage Example

```pascal
var
  PinBtn: TModernToggleButton;
begin
  PinBtn := TModernToggleButton.Create(Self);
  PinBtn.Parent := Self;
  PinBtn.ThemeManager := ThemeManager1;
  PinBtn.Caption := 'Pin Panel';
  PinBtn.Images := IconList;
  PinBtn.ImageIndex := 0;
  PinBtn.CheckedImageIndex := 1;
  PinBtn.Checked := True;
  PinBtn.OnChange := @HandlePinChanged;
end;
```

## Design-Time and Notes

- **Property editors**: `ModernControlsReg` registers `TModernImageIndexEditor` for `CheckedImageIndex` and `GrayedImageIndex`, in addition to the inherited image index editors on `TModernBitButton`.
- **`.lfm` streaming**: `Checked` is declared `stored False` so only `State` is serialized, preventing conflicts between `Checked` and `cbGrayed` on form load.

## See Also

- [TModernBitButton](TModernBitButton.md)
- [TModernButtonGroup](TModernButtonGroup.md)
- [TModernButton](TModernButton.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
