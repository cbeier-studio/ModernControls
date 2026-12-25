# TModernColorButton

A color-picker button extending `TModernButton` that displays a live color swatch and opens either a dropdown `TModernColorGrid` palette popup or a `TColorDialog`. Use it in toolbars, property editors, and formatting ribbons wherever the user picks a color.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernColorButton` ([`ModernColorButton.pas`](../ModernColorButton.pas)) |
| **Palette** | `ModernControls Buttons` |
| **Inherits from** | [TModernButton](TModernButton.md) `-> TSpeedButton -> TCustomSpeedButton -> TGraphicControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (inherited `ThemeManager` from `TModernButton`, propagated to the dropdown `TModernColorGrid` when opened) |
| **HiDPI** | Scales `SwatchSize`, swatch corner radius, swatch border stroke (`Max(1, Scale96ToFont(1))`), and `SwatchAutoSize` inner margin (`3`) via `Scale96ToFont`; renders anti-aliased swatches using `GetCanvasScaleFactor` |

## Overview

- Default initial size is `32 × 16` logical pixels (`ModernColorButtonSwatchSize + ModernDropDownArrowWidth` by `ModernColorButtonSwatchSize`), sized for the default 16 px swatch and dropdown chevron strip.
- Displays the current `SelectedColor` as a square, rounded-square, or circular swatch (`SwatchShape`, `SwatchSize`, optional `ShowSwatchBorder` / `SwatchBorderColor`) in place of the button glyph, or fills the entire button interior when `SwatchAutoSize = True` (which automatically hides `ShowCaption`).
- When `UseDropDownGrid = True` *(default)*, displays a dropdown arrow and toggles a borderless `TModernPopupForm` containing an internal `TModernColorGrid` (5 columns by default, pre-populated with 15 curated default colors). Clicking a swatch closes the popup and selects that color; pressing `Escape`, clicking outside, or scrolling outside dismisses the popup.
- Optionally displays an "Add color..." button at the bottom of the dropdown grid (`ShowAddButton = True`) backed by `ColorDialog` (or a temporary `TColorDialog`).
- When `UseDropDownGrid = False`, hides the dropdown arrow and opens `ColorDialog` (or a temporary `TColorDialog` if unassigned) directly on click.
- Distinguishes between value changes (`OnChange`, fired whenever `SelectedColor` changes at runtime) and explicit user selections (`OnColorSelect`, fired whenever the user chooses a color from the popup or dialog, even if it equals the current `SelectedColor`).

## Types and Enumerations

### Constants

- `const ModernColorButtonSwatchSize = 16` — Default logical side length (at 96 DPI) for `SwatchSize` and the basis of the default control size (`32 × 16`).

### Types from `ModernColorGrid`

Uses types defined in `ModernColorGrid` ([`ModernColorGrid.pas`](../ModernColorGrid.pas)):
- `TModernColorTokenShape = (mctsSquare, mctsRoundedSquare, mctsCircle)` — Shape of both the button's swatch and the dropdown grid's swatches.
- `TModernColorGridItems` / `TModernColorGridItem` — Collection of swatches (`Color`, `DisplayText`, `Selected`).

### Default 15 Swatch Colors

The internal `TModernColorGrid` is pre-populated with 15 default colors (in `TColor` BGR hex order):
`$B5513F`, `$F39621`, `$D4BC00`, `$889600`, `$50AF4C`, `$39DCCD`, `$3BEBFF`, `$0098FF`, `$3643F4`, `$631EE9`, `$B0279C`, `$485579`, `$9E9E9E`, `clWhite`, `clBlack`.

## Published Properties

Inherits published properties from [TModernButton](TModernButton.md) (including `ThemeManager`, `Tone`, `RoundedCorners`, `CornerRadius`, `HoverColor`, `PressedColor`, `DisabledColor`, `BorderColor`, `Badge*`, `Flat`, `Transparent`, `AutoSize`, `Align`, `Anchors`, `BorderSpacing`, `Caption`, `Constraints`, `Font`, `Layout`, `Spacing`, etc.) and introduces or overrides:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `SelectedColor` | `TColor` | `clBlack` | Currently selected color displayed by the swatch. Changing it at runtime fires `OnChange`. |
| `ShowSwatchBorder` | `Boolean` | `False` | Draws a 1 px scaled outline around the button's selected-color swatch. |
| `SwatchBorderColor` | `TColor` | `clDefault` | Swatch border color when `ShowSwatchBorder = True`. `clDefault` resolves to `CurrentTheme.EffectiveDividerColor` (or `clBtnShadow` unthemed); `clNone` suppresses the border. |
| `SwatchSize` | `Integer` | `ModernColorButtonSwatchSize` (`16`) | Logical 96-DPI side length of the swatch when `SwatchAutoSize = False` (clamped `>= 1`). |
| `SwatchAutoSize` | `Boolean` | `False` | When `True`, stretches the swatch to fill the button's paint area (inset by 3 px scaled) and forces `ShowCaption := False`. |
| `SwatchShape` | `TModernColorTokenShape` | `mctsSquare` | Shape of the button swatch and dropdown grid swatches (`mctsSquare`, `mctsRoundedSquare`, `mctsCircle`). |
| `UseDropDownGrid` | `Boolean` | `True` | When `True`, clicking opens the dropdown `TModernColorGrid` popup (and shows the dropdown chevron); when `False`, clicking directly runs `ColorDialog`. |
| `Columns` | `Integer` | `5` | Number of swatch columns in the dropdown `TModernColorGrid`. |
| `Items` | `TModernColorGridItems` | 15 default colors | Swatch items shown in the dropdown `TModernColorGrid`. |
| `ShowAddButton` | `Boolean` | `False` | Shows the "Add color..." button inside the dropdown `TModernColorGrid` to append custom colors via `ColorDialog`. |
| `ColorDialog` | `TColorDialog` | `nil` | Optional external `TColorDialog` used when `UseDropDownGrid = False` or when the dropdown grid's Add button is clicked. A temporary `TColorDialog` is created automatically if `nil`. |
| `ShowCaption` | `Boolean` | `True` | Displays or hides `Caption` (forced to `False` while `SwatchAutoSize = True`). |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Creates the button and internal `TModernColorGrid` populated with 15 default colors. |
| `Click` | `procedure Click; override;` | Invokes `inherited Click`, then toggles the dropdown grid (`UseDropDownGrid = True`) or runs the color dialog (`UseDropDownGrid = False`). |
| `DropDown` | `procedure DropDown; override;` | Positions (with monitor work-area clamping and RTL alignment) and shows the dropdown `TModernColorGrid` popup when `UseDropDownGrid = True`. |

## Events

In addition to events inherited from [TModernButton](TModernButton.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired whenever `SelectedColor` changes at runtime (outside `csLoading`, `csDesigning`, and `csDestroying`). |
| `OnColorSelect` | `TNotifyEvent` | Fired whenever the user selects a color from the dropdown grid or `ColorDialog` (fires even if the chosen color matches the previous `SelectedColor`). |

## Usage Example

```pascal
var
  ColorBtn: TModernColorButton;
begin
  ColorBtn := TModernColorButton.Create(Self);
  ColorBtn.Parent := Self;
  ColorBtn.ThemeManager := ThemeManager1;
  ColorBtn.Caption := 'Fill Color';
  ColorBtn.SelectedColor := $3643F4;
  ColorBtn.SwatchShape := mctsRoundedSquare;
  ColorBtn.ShowAddButton := True;
  ColorBtn.OnColorSelect := @HandleFillColorPicked;
end;
```

## Design-Time and Notes

- **Hidden inherited properties**: To keep the Object Inspector focused on swatch and palette configuration, `ModernColorButton.pas` declares 12 inherited `TModernButton` / `TSpeedButton` properties as `stored False` and [`moderncontrolsreg.pp`](../moderncontrolsreg.pp) hides them with `THiddenPropertyEditor`: `ShowImage`, `SelectedImageIndex`, `Primary`, `PressedImageIndex`, `NumGlyphs`, `ImageWidth`, `Images`, `ImageIndex`, `HotImageIndex`, `GroupIndex`, `DropDownMenu`, and `DisabledImageIndex`. Existing `.lfm` streams containing these properties can still be loaded safely.
- **`.lfm` streaming compatibility**: `DefineProperties` reads legacy `SwatchColor` entries into `SelectedColor` (`ReadLegacySwatchColor`) for backwards compatibility, and writes a custom `EmptyItems` marker when `Items.Count = 0` so clearing the 15 constructor-created default colors persists cleanly when reloading a form.
- **Swatch rounding**: When `SwatchShape = mctsSquare` and `RoundedCorners = True`, `DrawToken` applies `CornerRadius` to the swatch; set `RoundedCorners = False` for sharp square swatches, or `SwatchShape = mctsCircle` for a circular swatch.
- **Dropdown arrow**: `HasDropDownArrow` is overridden to return `UseDropDownGrid` directly rather than checking `DropDownMenu` or `ShowDropDownArrow`.

## See Also

- [TModernButton](TModernButton.md)
- [TModernBitButton](TModernBitButton.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
