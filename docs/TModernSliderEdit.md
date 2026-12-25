# TModernSliderEdit

A compound editor extending `TModernEdit` with an embedded `TModernSlider` subcomponent synchronized bidirectionally with the text field. Use `TModernSliderEdit` when users benefit from both visual dragging on a slider and exact numeric typing for a single integer value or an integer range.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernSliderEdit` ([`ModernSliderEdit.pas`](../ModernSliderEdit.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | Yes (inherited `ThemeManager`; `ThemeChanged` propagates `ThemeManager` to the embedded `Slider`) |
| **HiDPI** | Scales `SliderWidth` and inner insets with `Scale96ToFont`, capping slider width to two-thirds of the available field width |

## Overview

- **Bidirectional synchronization**: Dragging or adjusting `Slider` updates `Text` immediately; typing a valid number (or `min .. max` pair in range mode) updates `Slider.Value` (or `Slider.SetRange`) live.
- **Single-value and range modes**: When `Slider.RangeMode = False`, formats and parses a single integer within `[Slider.Min, Slider.Max]`. When `Slider.RangeMode = True`, formats as `<Value> .. <EndValue>` and parses two integers separated by `..` with `Min <= First <= Last <= Max`.
- **Automatic normalization on exit**: Leaving the control (`DoExit`) resets `Text` to the canonical representation of the slider's current value(s) if the user typed an incomplete or out-of-range string.
- **Unified hover and read-only behavior**: Hovering over the embedded slider triggers the editor's hover visual state, and setting `ReadOnly = True` prevents slider adjustments as well as text edits.
- **RTL awareness**: Places the embedded slider on the right in left-to-right layouts and on the left when `UseRightToLeftAlignment` is `True`.

## Published Properties

Inherits all published properties from [`TModernEdit`](TModernEdit.md) and adds or overrides:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Slider` | `TModernSlider` | *(subcomponent)* | Embedded slider subcomponent; configure `Min`, `Max`, `Value`, `EndValue`, `RangeMode`, ticks, and appearance through `Slider.*`. |
| `SliderWidth` | `Integer` | `96` | Logical width (in 96 DPI pixels, `1..High(SmallInt)`) allocated to the embedded slider, clamped to at most 2/3 of the inner field width. |
| `DirectInput` | `Boolean` | `True` | Allows typing directly into the text portion of the field when `True`. |
| `Text` | `TCaption` | *(derived from `Slider`, `stored False`)* | Displays the synchronized value text (`'0'` or `'0 .. 100'`); not stored separately because `Slider` persists the state. |

## Public Properties and Methods

Inherits all public properties and methods from [`TModernEdit`](TModernEdit.md). Value and range access is performed through the `Slider` subcomponent (for example `Slider.Value`, `Slider.EndValue`, `Slider.SetRange`).

## Events

Inherits all events from [`TModernEdit`](TModernEdit.md) (including `OnChange` and `OnValidate`), and exposes slider-specific events on `Slider` (such as `Slider.OnChange`). Validation via `TryValidate` checks that `Text` parses within `Slider.Min..Slider.Max` (and `First <= Last` in range mode).

## Usage Example

```pascal
var
  RangeEdit: TModernSliderEdit;
begin
  RangeEdit := TModernSliderEdit.Create(Self);
  RangeEdit.Parent := Self;
  RangeEdit.SliderWidth := 120;
  RangeEdit.Slider.Min := 0;
  RangeEdit.Slider.Max := 100;
  RangeEdit.Slider.RangeMode := True;
  RangeEdit.Slider.SetRange(20, 80); // Text displays '20 .. 80'
end;
```

## Design-Time and Notes

- **Subcomponent streaming**: `Slider` is created as a non-design-selectable subcomponent (`csNoDesignSelectable`) excluded from `GetChildren`; its properties stream directly under `Slider.*` in `.lfm` files (`Slider.Value` and `Slider.EndValue` stream only when `DataBinding = nil` to support `TModernDBSliderEdit`), while `Text` is `stored False` and refreshed in `Loaded` when unbound.
- **Re-entrancy protection**: Uses `TModernComponentGuard` around slider and exit synchronization so handlers that modify or destroy the control remain safe.

## See Also

- [TModernEdit](TModernEdit.md)
- [TModernNumberBox](TModernNumberBox.md)
- [ModernControls Component Index](README.md)
