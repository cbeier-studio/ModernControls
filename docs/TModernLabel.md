# TModernLabel

A theme-aware label descending from `TLabel` that applies named typography roles (`TModernTextStyle`) and semantic color tones (`TModernLabelTone`) directly from a `TModernThemeManager`. Use it for headings, section titles, KPI numbers, muted captions, and contrast-safe text over colored surfaces.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernLabel` ([`ModernLabel.pas`](../ModernLabel.pas)) |
| **Palette** | `ModernControls Labels` |
| **Inherits from** | `TLabel -> TCustomLabel -> TGraphicControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (`ThemeManager`) |
| **HiDPI** | Inherits `TLabel` DPI scaling; synchronizes `Canvas.Font.PixelsPerInch` with `Font.PixelsPerInch` before applying `Palette.StyleFonts[Style]` so themed typography scales accurately across DPIs |

## Overview

- Extends LCL `TLabel` with minimal overhead, preserving `AutoSize`, `WordWrap`, `Alignment`, `Layout`, `ShowAccelChar`, `FocusControl`, `Font.Orientation`, and all standard label behavior.
- Applies typography from `TModernTheme.StyleFonts[Style]` when `Style <> mtsDefault` and a theme is active, automatically recalculating preferred size (`AdjustSize`) whenever `Style` or the active theme changes.
- Resolves foreground color from `Tone` (`TModernLabelTone`), supporting standard text (`mltDefault`), muted text (`mltMuted`), semantic accent/status colors (`mltPrimary`..`mltSuccess`), contrast-paired "On" colors (`mltOnPrimary`..`mltOnSuccess`), and explicit `Font.Color` (`mltCustom`).
- Falls back seamlessly to standard `TLabel` `Font` and `Font.Color` when `ThemeManager = nil` or `ThemeManager.CurrentTheme = nil`.

## Types and Enumerations

### `TModernLabelTone`

```pascal
TModernLabelTone = (
  mltDefault,
  mltPrimary, mltSecondary, mltTertiary,
  mltFocus, mltSelection, mltMuted,
  mltInfo, mltError, mltWarning, mltSuccess,
  mltOnPrimary, mltOnSecondary, mltOnTertiary,
  mltOnFocus, mltOnSelection,
  mltOnInfo, mltOnError, mltOnWarning, mltOnSuccess,
  mltCustom
);
```

| Tone Group | Values | Theme Resolution |
| --- | --- | --- |
| Default & Muted | `mltDefault`, `mltMuted` | `Palette.TextColor` (via virtual `ThemeTextColor`) and `Palette.MutedTextColor`. |
| Semantic Foreground | `mltPrimary`, `mltSecondary`, `mltTertiary`, `mltFocus`, `mltSelection`, `mltInfo`, `mltError`, `mltWarning`, `mltSuccess` | Resolves to the matching color token on `TModernTheme` (`PrimaryColor` falls back to `EffectiveAccentColor`; `TertiaryColor` falls back to `MutedTextColor`; others fall back to `TextColor` when `clDefault`/`clNone`). |
| Contrast ("On") Foreground | `mltOnPrimary`, `mltOnSecondary`, `mltOnTertiary`, `mltOnFocus`, `mltOnSelection`, `mltOnInfo`, `mltOnError`, `mltOnWarning`, `mltOnSuccess` | Resolves to the matching `*TextColor` token (`PrimaryTextColor`, `SecondaryTextColor`, `TertiaryTextColor`, `FocusTextColor`, `SelectionTextColor`, `InfoTextColor`, `ErrorTextColor`, `WarningTextColor`, `SuccessTextColor`), falling back to `ModernContrastColor(...)` of the paired surface color when `clDefault`/`clNone`. |
| Custom | `mltCustom` | Uses the control's own `Font.Color` even when themed. |

See [TModernThemeManager](TModernThemeManager.md) for `TModernTextStyle` (`mtsDefault`, `mtsDisplay`, `mtsTitle`, `mtsSubtitle`, `mtsSection`, `mtsBody`, `mtsLegend`, `mtsNumber`, `mtsKpiValue`).

## Published Properties

Inherits all published properties of LCL `TLabel` (`Align`, `Alignment`, `Anchors`, `AutoSize`, `BiDiMode`, `BorderSpacing`, `Caption`, `Color`, `Constraints`, `Enabled`, `FocusControl`, `Font`, `Hint`, `Layout`, `OptimalFill`, `ParentColor`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowAccelChar`, `ShowHint`, `Transparent`, `Visible`, `WordWrap`, etc.) and introduces:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Style` | `TModernTextStyle` | `mtsDefault` | Named typography style loaded from `TModernTheme.StyleFonts`. `mtsDefault` uses the control's own `Font`. |
| `Tone` | `TModernLabelTone` | `mltDefault` | Semantic text color role resolved from the active theme (ignored when disabled or unthemed). |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying typography styles and color tokens. |

## Public Properties and Methods

`TModernLabel` introduces no additional public methods beyond `TLabel`. Subclasses may override its protected virtual hooks:
- `function EffectiveTheme: TModernTheme; virtual;` — Returns the active `TModernTheme` used for rendering.
- `function ThemeTextColor(APalette: TModernTheme): TColor; virtual;` — Returns the default text color for `mltDefault` (`APalette.TextColor` by default).

## Events

Inherits standard `TLabel` events (`OnClick`, `OnDblClick`, `OnContextPopup`, `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnResize`, `OnChangeBounds`, etc.).

## Usage Example

```pascal
var
  Heading, Subtitle: TModernLabel;
begin
  Heading := TModernLabel.Create(Self);
  Heading.Parent := Self;
  Heading.ThemeManager := ThemeManager1;
  Heading.Caption := 'Quarterly Summary';
  Heading.Style := mtsTitle;
  Heading.Tone := mltDefault;

  Subtitle := TModernLabel.Create(Self);
  Subtitle.Parent := Self;
  Subtitle.ThemeManager := ThemeManager1;
  Subtitle.Caption := 'Updated 5 minutes ago';
  Subtitle.Style := mtsLegend;
  Subtitle.Tone := mltMuted;
end;
```

## Design-Time and Notes

- **Class registration**: `ModernLabel.pas` calls `RegisterClass(TModernLabel)` in its `initialization` section for streaming compatibility.
- **Disabled state**: When `Enabled = False`, `TModernLabel` defers foreground coloring to `TLabel`'s standard disabled rendering rather than forcing `ToneColor`.
- **Rotated text**: When `Style <> mtsDefault`, `DoDrawText` copies `Font.Orientation` onto the temporary themed canvas font so rotated labels retain their orientation.

## See Also

- [TModernThemeManager](TModernThemeManager.md)
- [TModernHyperlink](TModernHyperlink.md)
- [TModernBadge](TModernBadge.md)
- [ModernControls Component Index](README.md)
