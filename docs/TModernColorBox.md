# TModernColorBox

Drop-down color picker combo box built on `TCustomModernComboBox` that displays color swatches alongside named colors, supports LCL `TColorBoxStyle` palettes, custom color lists, and an optional color dialog entry. Use it as a themed replacement for `TColorBox`.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernColorBox` ([`ModernColorBox.pas`](../ModernColorBox.pas)) |
| **Palette** | `ModernControls Lists` |
| **Inherits from** | `TCustomModernComboBox` → [TModernEditButton](TModernEditButton.md) → `TCustomModernMaskEdit` → [TModernEdit](TModernEdit.md) → `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales swatch width (`ColorRectWidth`), swatch height (`ColorRectHeight`), swatch gap (`ColorRectOffset`), preferred control height, and drop-down row height via `Scale96ToFont`. |

## Overview

- Generates standard, extended, system, `clNone`, `clDefault`, pretty-named, and user-defined color entries according to `ColorStyle` (`TColorBoxStyle`).
- Paints a bordered rectangular color swatch in both the selection field and each drop-down row, with RTL layout support. `clNone` renders as a hollow box with a diagonal slash when `NoneColorColor = clNone`.
- Supports a `"Custom..."` action item (`cbCustomColor in ColorStyle`) that executes the assigned `ColorDialog` (or creates a temporary `TColorDialog` if unassigned), appends the picked color to the list, and selects it.
- Supports custom named colors via `CustomColors` (`Name=Value` entries accepting color identifiers like `clNavy` or integer/hex color values like `$FF8800`) when `cbCustomColors in ColorStyle`.
- Assigning `Selected` to a color not currently in the list automatically appends and selects it.

## Types and Enumerations

```pascal
const
  ModernColorBoxDefaultStyle = [cbStandardColors, cbExtendedColors, cbPrettyNames];
```

`ColorStyle` uses `TColorBoxStyle` from LCL's `ColorBox` unit (`cbStandardColors`, `cbExtendedColors`, `cbSystemColors`, `cbIncludeNone`, `cbIncludeDefault`, `cbCustomColor`, `cbPrettyNames`, `cbCustomColors`).

## Published Properties

Inherits common combo-box and edit-button properties from `TCustomModernComboBox` (see [TModernComboBox](TModernComboBox.md)) and [TModernEditButton](TModernEditButton.md), including `ThemeManager`, `DropDownCount` (default `8`), `AutoComplete` (default `False`), `ItemColor`, `ItemTextColor`, `SelectionColor`, `SelectionTextColor`, `RoundedCorners` (default `True`), and `DefaultContextMenu` (default `False`). Properties added or adjusted on `TModernColorBox`:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Selected` | `TColor` | `clBlack` | Currently selected color. Setting a color absent from the palette adds it automatically. Returns `clNone` when nothing (or the custom-color action row) is selected. |
| `ColorStyle` | `TColorBoxStyle` | `ModernColorBoxDefaultStyle` | Set of flags determining which color groups and options appear in the drop-down list. |
| `ColorDialog` | `TColorDialog` | `nil` | Optional `TColorDialog` used when the user chooses the `cbCustomColor` entry. If `nil`, a temporary dialog is created automatically. |
| `CustomColors` | `TStrings` | empty | List of `Name=Value` pairs added to the palette when `cbCustomColors` is included in `ColorStyle`. |
| `ColorRectWidth` | `Integer` | `16` | Logical width of each color swatch in pixels, clamped to `0..256` (`0` hides swatches). |
| `ColorRectHeight` | `Integer` | `12` | Logical height of each color swatch in pixels, clamped to `0..256` (`0` hides swatches). |
| `ColorRectOffset` | `Integer` | `6` | Logical horizontal gap between the color swatch and the color name, clamped to `0..256`. |
| `DefaultColorColor` | `TColor` | `clWindow` | Swatch fill color painted for the `clDefault` entry. |
| `NoneColorColor` | `TColor` | `clNone` | Swatch fill color painted for the `clNone` entry (`clNone` draws a crossed empty box). |
| `Text` | `TCaption` | — (`stored False`) | Display name of the selected color; not streamed because `Selected` persists the value. |

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Initializes default style, swatch metrics (`16×12`, offset `6`), and builds the initial color palette selecting `clBlack`.
- `destructor Destroy; override;` — Frees `CustomColors` and inherited resources.
- `property ColorCount: Integer read GetColorCount;` — Number of entries currently in the drop-down list (including the custom-color action row if enabled).
- `property Colors[Index: Integer]: TColor read GetColor;` — Color value at `Index` (`clNone` for the custom-color action row).
- `property ColorNames[Index: Integer]: string read GetColorName;` — Display caption at `Index`.
- `property Canvas: TCanvas;` *(inherited from `TCustomModernComboBox`)* — Exposes the control canvas (or the active drop-down list canvas during owner-draw callbacks).
- `property DroppedDown: Boolean;` *(inherited from `TCustomModernComboBox`)* — Reports whether the drop-down color list is currently open, and opens or closes it programmatically when assigned.

## Events

Inherits `OnSelect`, `OnDropDown`, `OnCloseUp`, `OnChange`, `OnEditingDone`, `OnButtonClick`, and standard LCL events from `TCustomModernComboBox` / [TModernEditButton](TModernEditButton.md).

## Usage Example

```pascal
uses
  ColorBox, Graphics, ModernColorBox;

procedure TForm1.CreateColorBox;
var
  CBox: TModernColorBox;
begin
  CBox := TModernColorBox.Create(Self);
  CBox.Parent := Self;
  CBox.SetBounds(16, 16, 220, 32);
  CBox.ColorStyle := [cbStandardColors, cbExtendedColors, cbPrettyNames,
    cbCustomColor, cbCustomColors];
  CBox.CustomColors.Add('Brand Accent=$D47800');
  CBox.Selected := clNavy;
  CBox.ThemeManager := ModernThemeManager1;
  CBox.OnSelect := @ColorSelected;
end;
```

## Design-Time and Notes

- `Text` is `stored False` and `Items` is protected on `TCustomModernComboBox`; `.lfm` streaming persists `Selected`, `ColorStyle`, and `CustomColors`, rebuilding the palette cleanly in `Loaded`.
- Prefix typing automatically skips the `"Custom..."` action row (`CanSearchItem`) so typing `"c"` selects a color name rather than triggering the dialog row.
- Colors picked through the custom color dialog are remembered across palette rebuilds for the lifetime of the control.

## See Also

- [TModernColorGrid](TModernColorGrid.md)
- [TModernComboBox](TModernComboBox.md)
- [TModernColorButton](TModernColorButton.md)
- [ModernControls Component Index](README.md)
