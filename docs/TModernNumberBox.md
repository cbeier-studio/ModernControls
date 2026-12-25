# TModernNumberBox

A numeric single-line editor extending `TModernEdit` with signed 64-bit integer or floating-point parsing, range enforcement, configurable decimal separator and precision, mouse wheel stepping, and optional embedded spin buttons. Use `TModernNumberBox` whenever you need validated numeric entry with modern theming and optional increment/decrement controls.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernNumberBox` ([`ModernNumberBox.pas`](../ModernNumberBox.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | Yes (inherited `ThemeManager`; spin buttons and their symbols adapt to active theme colors) |
| **HiDPI** | Scales `ButtonWidth` by parent design control DPI (`MulDiv(FButtonWidth, PPI, 96)`), scales button inset and symbol stroke/dimensions via `Scale96ToFont`, and passes canvas scale factor to vector triangle drawing |

## Overview

- **Integer and floating-point modes**: Supports `mntInteger` (signed 64-bit `Int64`; decimal separators are rejected during input/validation, `Value` assignments round and clamp to `IntegerBounds`, and non-integer `Increment` values do not spin) and `mntFloat` (finite IEEE `Double`, including fallback parsing for long non-exponential decimal strings). Switching `ValueType` at runtime automatically reformats a valid current value into the new mode.
- **Optional range limits**: When both `MinValue` and `MaxValue` are `0`, range limiting is inactive. Setting either bound activates inclusive range validation and clamps `Value` assignments and spin steps (using `Ceil64(MinValue)..Floor64(MaxValue)` in `mntInteger` mode).
- **Flexible spin button layouts**: Supports no buttons (`mnblNone`), vertically stacked buttons on the right (`mnblStacked`), side-by-side buttons on the right (`mnblRight`), or decrease on the left and increase on the right (`mnblLeftAndRight`), with chevron or arrow/plus-minus symbols.
- **Keyboard and mouse wheel stepping**: `Up`/`Down` arrow keys step by `Increment` when spin buttons are visible (`ButtonLayout <> mnblNone`); mouse wheel steps when focused and `UseMouseWheel = True`.
- **Direct input toggle**: Setting `DirectInput = False` blocks manual typing while still allowing spin buttons and wheel stepping (unless `ReadOnly = True`).
- **Validation**: Overrides `ValidateCandidate` to check numeric syntax and range bounds, reporting clear error messages through `TryValidate`.

## Types and Enumerations

- `TModernNumberType = (mntInteger, mntFloat)` — Selects signed 64-bit integer or finite floating-point parsing and formatting.
- `TModernNumberState = (mnsInvalid, mnsEmpty, mnsValid)` — Result status returned by `TryGetValue`.
- `TModernNumberButtonLayout = (mnblNone, mnblStacked, mnblRight, mnblLeftAndRight)` — Placement of embedded increase/decrease buttons.
- `TModernNumberButtonSymbol = (mnbsArrowsAndSigns, mnbsChevron)` — Glyph style painted on the spin buttons (triangles for stacked / `+` and `-` for side-by-side when `mnbsArrowsAndSigns`, or up/down chevrons when `mnbsChevron`).

## Published Properties

Inherits all published properties from [`TModernEdit`](TModernEdit.md) and adds or overrides:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Alignment` | `TAlignment` | `taRightJustify` | Overrides inherited default to right-align numeric text. |
| `ValueType` | `TModernNumberType` | `mntInteger` | Determines whether input is parsed as `Int64` (`mntInteger`) or `Double` (`mntFloat`). |
| `Value` | `Double` | `0` *(stored conditionally)* | Numeric value parsed from `Text` (`0` when empty or invalid). Writing clamps to limits and updates `Text`; raises `EConvertError` for `NaN`/infinity or invalid integer limits. |
| `MinValue` | `Double` | `0` *(stored when limits active)* | Inclusive lower bound when `MinValue <> 0` or `MaxValue <> 0`. Raises `EConvertError` if `NaN`, infinite, or greater than `MaxValue`. |
| `MaxValue` | `Double` | `0` *(stored when limits active)* | Inclusive upper bound when `MinValue <> 0` or `MaxValue <> 0`. Raises `EConvertError` if `NaN`, infinite, or less than `MinValue`. |
| `AllowEmpty` | `Boolean` | `True` | Allows an empty value to validate when empty text is preserved (`TModernDBNumberBox` via `DataBinding`, or subclasses setting protected `PreserveEmptyText := True`). A standalone box replaces empty text with zero clamped to its range. |
| `DecimalPlaces` | `Integer` | `-1` | Fixed decimal places (`0..18`); `-1` formats without forcing trailing zeros. Only applies (and reformats on change) in `mntFloat` mode. Assignment to `Value` and spin operations use fixed precision, with a fallback when rounding would exceed the range. |
| `DecimalSeparator` | `Char` | `#0` | Custom decimal separator character (`#0` uses `DefaultFormatSettings.DecimalSeparator`; `ThousandSeparator` is disabled). Only applies (and reformats on change) in `mntFloat` mode. Rejects digits, signs, and control/space characters. |
| `DirectInput` | `Boolean` | `True` | Allows direct keyboard typing in the text field when `True`. |
| `Increment` | `Double` | `1` *(stored when `<> 1`)* | Positive finite step applied by spin buttons, arrow keys, and mouse wheel (must be an integer `< 2^63` to spin in `mntInteger` mode). |
| `UseMouseWheel` | `Boolean` | `True` | Enables stepping the value with the mouse wheel while focused. |
| `ButtonLayout` | `TModernNumberButtonLayout` | `mnblNone` | Visibility and arrangement of the embedded increment/decrement buttons. |
| `ButtonWidth` | `Integer` | `23` *(new controls, `nodefault`)* | Logical width (in 96 DPI pixels, `1..High(SmallInt)`) of each spin button. Always streams (`nodefault`); `ReadState` defaults omitted legacy `.lfm` entries to `28`. |
| `ButtonSymbol` | `TModernNumberButtonSymbol` | `mnbsChevron` | Symbol style rendered on the spin buttons. |
| `ButtonSymbolColor` | `TColor` | `clDefault` | Symbol color (`clDefault` resolves via button/theme; `clNone` hides symbols). |
| `ButtonColor` | `TColor` | `clBtnFace` | Normal fill color of both spin buttons. |
| `ButtonHoverColor` | `TColor` | `clBtnHighlight` | Hover fill color of both spin buttons. |
| `ButtonPressedColor` | `TColor` | `clBtnShadow` | Pressed fill color of both spin buttons. |
| `ButtonDisabledColor` | `TColor` | `clBtnFace` | Disabled fill color of both spin buttons. |
| `ButtonBorderColor` | `TColor` | `clBtnShadow` | Border color of both spin buttons. |
| `ButtonFlat` | `Boolean` | `False` | Applies flat styling to both spin buttons. |
| `ButtonRoundedCorners` | `Boolean` | `True` | Enables rounded corners on both spin buttons. |
| `Text` | `TCaption` | `'0'` *(stored only when `Value` is not stored)* | Inherited text property; hidden in the Object Inspector at design time. |

## Public Properties and Methods

Inherits all public properties and methods from [`TModernEdit`](TModernEdit.md), plus:

- `property ValueAsInteger: Integer` (read-only) — Truncates `Value` toward zero and clamps to the `Integer` range.
- `function TryGetValue(out IntegerValue: Int64; out FloatValue: Double): TModernNumberState` — Parses the current `Text` without raising exceptions. Returns `mnsEmpty`, `mnsInvalid`, or `mnsValid`; when `mnsValid`, `IntegerValue` is populated in integer mode and `FloatValue` is populated in decimal mode.

## Events

Inherits all events from [`TModernEdit`](TModernEdit.md) (including `OnChange` and `OnValidate`).

## Usage Example

```pascal
var
  PriceBox: TModernNumberBox;
  IntVal: Int64;
  FloatVal: Double;
begin
  PriceBox := TModernNumberBox.Create(Self);
  PriceBox.Parent := Self;
  PriceBox.ValueType := mntFloat;
  PriceBox.DecimalPlaces := 2;
  PriceBox.MinValue := 0;
  PriceBox.MaxValue := 9999.99;
  PriceBox.Increment := 0.5;
  PriceBox.ButtonLayout := mnblStacked;
  PriceBox.Value := 19.95;

  if PriceBox.TryGetValue(IntVal, FloatVal) = mnsValid then
    ShowMessage(Format('Price: %.2f', [FloatVal]));
end;
```

## Design-Time and Notes

- **Hidden `Text` property**: [`moderncontrolsreg.pp`](../moderncontrolsreg.pp) registers `THiddenPropertyEditor` for `TModernNumberBox.Text` so designers configure `Value` instead of raw text in the Object Inspector.
- **Empty-text policy (`PreserveEmptyText`)**: Standalone `TModernNumberBox` instances coerce empty/whitespace text back to `EmptyValueText` (`'0'`, or `0` clamped to `[MinValue, MaxValue]`). Subclasses can opt into preserving blank text via the protected `PreserveEmptyText: Boolean` property (or `DataBinding <> nil`, as used by `TModernDBNumberBox`), at which point `AllowEmpty` governs whether blank text passes validation.
- **Legacy `.lfm` streaming**: `ButtonWidth` is declared `nodefault` (initializing to `23` in `Create`), while `ReadState` sets `ButtonWidth := 28` before reading legacy streams that omitted it. In `Loaded`, streams that set only `MinValue` default `MaxValue := MaxDouble`, and streams that set only a negative `MaxValue` default `MinValue := -MaxDouble`.
- **Range and `Int64` precision**: Use `TryGetValue` rather than `Value` (`Double`) when reading full 64-bit integer precision in `mntInteger` mode, because `Double` loses precision above $2^{53}$.
- **Spin button streaming**: Internal spin buttons are excluded from `GetChildren` and styled through the `Button*` properties on `TModernNumberBox`.

## See Also

- [TModernEdit](TModernEdit.md)
- [TModernSliderEdit](TModernSliderEdit.md)
- [ModernControls Component Index](README.md)
