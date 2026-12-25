# TModernThemeManager

A non-visual component that manages named color and typography themes (`TModernTheme`) and broadcasts updates to bound ModernControls components. Use it to centralize light/dark mode switching, semantic palettes, surface tiers, and text styles across forms or an entire application.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernThemeManager` ([`ModernThemeManager.pas`](../ModernThemeManager.pas)) |
| **Palette** | `ModernControls` |
| **Inherits from** | `TComponent -> TPersistent -> TObject` |
| **Theme support** | Provides themes (`CurrentTheme`, `FPONotifyObservers`) |
| **HiDPI** | Non-visual; `TModernTheme` typography fonts use point sizes (`TFont.Size`) that scale automatically with DPI when applied by controls |

## Overview

- Pre-populates six built-in themes in its constructor: **`Light`** (active by default), **`Dark`**, **`Xolmis Light`**, **`Xolmis Dark`**, **`Wheat Light`**, and **`Wheat Dark`**.
- Stores themes in the `Themes` (`TModernThemes`) collection, where each `TModernTheme` item defines surface colors, semantic palette tokens, foreground/on-color tokens, grid tokens, and eight named typography `TFont` styles.
- Uses FPC's observer pattern (`IFPObserver` via `TModernControlTheme`) so every bound control automatically repaints or recalculates layout when `ActiveTheme` changes or any token/font in a theme is modified.
- Provides automatic fallback resolution for unset (`clDefault`) tokens, including surface mixing (`ResolveSurfaceColor`), `EffectiveAccentColor`, `EffectiveOnAccentColor`, `EffectiveDividerColor`, and `EffectiveButtonColor`.
- Setting `ActiveTheme := ''` disables active theming (`CurrentTheme` returns `nil`) so controls fall back to their local/system colors.

## Built-In Themes

`TModernThemeManager.Create` initializes the following six presets (all hex values are in `TColor` BGR byte order as defined in `ModernThemeManager.pas`):

| Theme Name | Style | `CanvasColor` | `SurfaceColor` | `WindowColor` | `TextColor` | `FocusColor` | `AccentColor` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `Light` | Standard OS neutral light (default) | `$F3F3F3` | `$F7F7F7` | `clWhite` | `$1A1A1A` | `$C06700` | `$C06700` |
| `Dark` | Standard OS neutral dark | `$1E1E1E` | `$2B2B2B` | `$3C3C3C` | `$F0F0F0` | `$FFCD60` | `$FFCD60` |
| `Xolmis Light` | Xolmis catalog light | `$FEF9F8` | `$FAF6F5` | `clWhite` | `$201C19` | `$9B4248` | `$C5666B` |
| `Xolmis Dark` | Xolmis catalog dark | `$231B1A` | `$2E2423` | `$3F3635` | `$EEE5E4` | `$E09BA7` | `$E09BA7` |
| `Wheat Light` | Warm light palette (Campo-based) | `$DFEEF4` | `$F4FCFF` | `clWhite` | `$10181B` | `$89353B` | `$B3545A` |
| `Wheat Dark` | Dark counterpart to Wheat Light | `$141A1D` | `$1B2327` | `$2D3538` | `$E0ECF2` | `$E89EA7` | `$E89EA7` |

Each built-in preset also populates `MutedTextColor`, `BorderColor`, `DividerColor`, `AccentTextColor`, `SelectionColor`, `HoverColor`, `GridHeaderColor`, `GridAlternateRowColor`, `ErrorColor`, `SuccessColor`, `WarningColor`, `InfoColor`, `PrimaryColor`, `SecondaryColor`, `TertiaryColor`, computes `TopSurfaceColor` (94% white + 6% `SurfaceColor`), and initializes editable `*TextColor` foreground tokens using `ModernContrastColor`.

## Types and Enumerations

### `TModernTextStyle`

```pascal
TModernTextStyle = (
  mtsDefault,
  mtsDisplay,
  mtsTitle,
  mtsSubtitle,
  mtsSection,
  mtsBody,
  mtsLegend,
  mtsNumber,
  mtsKpiValue
);
```

Selects a typography role from `TModernTheme.StyleFonts`:

| Value | Theme Property | Default Size | Default Style |
| --- | --- | --- | --- |
| `mtsDefault` | *(none; `StyleFonts[mtsDefault]` returns `nil`)* | — | — |
| `mtsDisplay` | `DisplayFont` | `32` | `[fsBold]` |
| `mtsTitle` | `TitleFont` | `24` | `[fsBold]` |
| `mtsSubtitle` | `SubtitleFont` | `18` | `[]` |
| `mtsSection` | `SectionFont` | `14` | `[fsBold]` |
| `mtsBody` | `BodyFont` | `11` | `[]` |
| `mtsLegend` | `LegendFont` | `9` | `[]` |
| `mtsNumber` | `NumberFont` | `11` | `[]` |
| `mtsKpiValue` | `KpiValueFont` | `24` | `[fsBold]` |

### `TModernSurfaceTone`

```pascal
TModernSurfaceTone = (
  mstMiddleSurface,
  mstTopSurface,
  mstBottomSurface,
  mstPrimarySurface,
  mstSecondarySurface,
  mstCustom
);
```

Used by `TModernTheme.ResolveSurfaceColor` and surface-aware containers (such as `TModernPanel`):
- `mstMiddleSurface`: resolves to `SurfaceColor`.
- `mstTopSurface`: uses `TopSurfaceColor`, or falls back to mixing `SurfaceColor` with 8% `clWhite`.
- `mstBottomSurface`: uses `BottomSurfaceColor`, or falls back to mixing `SurfaceColor` with 6% `clBlack`.
- `mstPrimarySurface`: uses `PrimarySurfaceColor`, or falls back to mixing `SurfaceColor` with 12% `PrimaryColor` (or `EffectiveAccentColor` if `PrimaryColor = clDefault`).
- `mstSecondarySurface`: uses `SecondarySurfaceColor`, or falls back to mixing `SurfaceColor` with 12% `SecondaryColor`.
- `mstCustom`: returns `SurfaceColor` from `ResolveSurfaceColor` (containers override with their local `Color`).

### `TModernTheme` (`TCollectionItem`)

Represents one theme inside `TModernThemes`. Setting `Name` trims whitespace, rejects empty or duplicate names (case-insensitively) with `EComponentError`, and automatically updates `ActiveTheme` if the active theme is renamed outside `csLoading`.

#### Published Properties of `TModernTheme`

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Name` | `string` | `''` (auto-named `'ThemeN'` in collection) | Unique case-insensitive identifier for the theme. |
| `CanvasColor` | `TColor` | `$F3F3F3` | Base window/page canvas color and disabled fill fallback. |
| `SurfaceColor` | `TColor` | `$F7F7F7` | Primary surface color for panels, cards, and inputs. |
| `WindowColor` | `TColor` | `clDefault` | Editable window/input surface; returns `TopSurfaceColor` when `clDefault`. |
| `TopSurfaceColor` | `TColor` | `clDefault` | Elevated surface tone; computed from `SurfaceColor` + 8% white when `clDefault`. |
| `BottomSurfaceColor` | `TColor` | `clDefault` | Recessed surface tone; computed from `SurfaceColor` + 6% black when `clDefault`. |
| `PrimarySurfaceColor` | `TColor` | `clDefault` | Primary-tinted surface; computed from `SurfaceColor` + 12% `PrimaryColor`/accent when `clDefault`. |
| `SecondarySurfaceColor` | `TColor` | `clDefault` | Secondary-tinted surface; computed from `SurfaceColor` + 12% `SecondaryColor` when `clDefault`. |
| `TextColor` | `TColor` | `$1A1A1A` | Primary foreground text color. |
| `MutedTextColor` | `TColor` | `$5C5C5C` | Secondary, placeholder, and disabled text color. |
| `BorderColor` | `TColor` | `$8A8A8A` | Default control outline and border color. |
| `DividerColor` | `TColor` | `clDefault` | Separator/rule color; `EffectiveDividerColor` falls back to `BorderColor`. |
| `FocusColor` | `TColor` | `$C06700` | Focus ring and active indicator color. |
| `HoverColor` | `TColor` | `$EAEAEA` | Hover fill color for interactive surfaces. |
| `SelectionColor` | `TColor` | `$FAEBDC` | Selected item or pressed control background color. |
| `ButtonColor` | `TColor` | `clDefault` | Neutral button fill; `EffectiveButtonColor` blends 88% `SurfaceColor` + 12% `TextColor` when `clDefault`. |
| `AccentColor` | `TColor` | `clDefault` | Accent emphasis color; `EffectiveAccentColor` falls back to `FocusColor`. |
| `AccentTextColor` | `TColor` | `clDefault` | Text color on accent surfaces; `EffectiveOnAccentColor` falls back to `ModernContrastColor(EffectiveAccentColor)`. |
| `PrimaryColor` | `TColor` | `clDefault` | Primary semantic token. |
| `SecondaryColor` | `TColor` | `clDefault` | Secondary semantic token. |
| `TertiaryColor` | `TColor` | `clDefault` | Tertiary semantic token. |
| `InfoColor` | `TColor` | `clDefault` | Informational status color. |
| `SuccessColor` | `TColor` | `clDefault` | Success status color. |
| `WarningColor` | `TColor` | `clDefault` | Warning status color. |
| `ErrorColor` | `TColor` | `$1C2BC4` | Error/danger status color. |
| `PrimaryTextColor` | `TColor` | `clDefault` | Text color over `PrimaryColor`. |
| `SecondaryTextColor` | `TColor` | `clDefault` | Text color over `SecondaryColor`. |
| `TertiaryTextColor` | `TColor` | `clDefault` | Text color over `TertiaryColor`. |
| `FocusTextColor` | `TColor` | `clDefault` | Text color over `FocusColor`. |
| `SelectionTextColor` | `TColor` | `clDefault` | Text color over `SelectionColor`. |
| `InfoTextColor` | `TColor` | `clDefault` | Text color over `InfoColor`. |
| `SuccessTextColor` | `TColor` | `clDefault` | Text color over `SuccessColor`. |
| `WarningTextColor` | `TColor` | `clDefault` | Text color over `WarningColor`. |
| `ErrorTextColor` | `TColor` | `clDefault` | Text color over `ErrorColor`. |
| `GridHeaderColor` | `TColor` | `$ECECEC` | Header background color for grids. |
| `GridAlternateRowColor` | `TColor` | `$F7F7F7` | Alternate row shading color for grids. |
| `GridRowHoverColor` | `TColor` | `clDefault` | Hovered row background color for grids. |
| `GridFilterBackgroundColor` | `TColor` | `clDefault` | Grid filter row background color. |
| `GridFilterTextColor` | `TColor` | `clDefault` | Grid filter row text color. |
| `GridFooterBackgroundColor` | `TColor` | `clDefault` | Grid footer background color. |
| `GridFooterTextColor` | `TColor` | `clDefault` | Grid footer text color. |
| `DisplayFont`, `TitleFont`, `SubtitleFont`, `SectionFont`, `BodyFont`, `LegendFont`, `NumberFont`, `KpiValueFont` | `TFont` | *(see `TModernTextStyle` table)* | Typography definitions for each `TModernTextStyle`. |

#### Public Properties and Methods of `TModernTheme`

- `property StyleFonts[AStyle: TModernTextStyle]: TFont read GetStyleFont;` — Returns the `TFont` for `AStyle`, or `nil` for `mtsDefault`.
- `procedure Assign(Source: TPersistent); override;` — Copies name, all color tokens, and all style fonts inside a collection `BeginUpdate`/`EndUpdate` block.
- `function ResolveSurfaceColor(Tone: TModernSurfaceTone): TColor;` — Resolves explicit or derived surface colors for a given `TModernSurfaceTone`.
- `function EffectiveAccentColor: TColor;` — Returns `AccentColor`, falling back to `FocusColor` when `clDefault`.
- `function EffectiveOnAccentColor: TColor;` — Returns `AccentTextColor`, falling back to `ModernContrastColor(EffectiveAccentColor)` when `clDefault`.
- `function EffectiveDividerColor: TColor;` — Returns `DividerColor`, falling back to `BorderColor` when `clDefault`.
- `function EffectiveButtonColor: TColor;` — Returns `ButtonColor`, or an 88%/12% blend of `SurfaceColor` and `TextColor` when `clDefault`.

### `TModernThemes` (`TOwnedCollection`)

Owned collection of `TModernTheme` items.
- `function Add: TModernTheme;` — Appends a new theme with an auto-generated unique name (`'ThemeN'`).
- `function Find(const AName: string): TModernTheme;` — Case-insensitive lookup by `Name` (`nil` if not found or empty).
- `property Items[AIndex: Integer]: TModernTheme read GetItem; default;`

### `TModernControlTheme` (`TComponent`, `IFPObserver`)

Helper component used internally by themed controls to attach/detach observer bindings to a `TModernThemeManager`:
- `class function ManagerOf(Binding: TModernControlTheme): TModernThemeManager; static;`
- `class function PaletteOf(Binding: TModernControlTheme): TModernTheme; static;`
- `class procedure Bind(Control: TControl; var Binding: TModernControlTheme; Manager: TModernThemeManager; OnChange: TNotifyEvent = nil); static;`

### Helper Function

- `function ModernContrastColor(Background: TColor): TColor;` — Computes WCAG relative luminance of `Background` and returns `clBlack` or `clWhite` for optimal contrast.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Themes` | `TModernThemes` | 6 built-in themes | Collection of available `TModernTheme` palettes. |
| `ActiveTheme` | `string` | `'Light'` | Name of the active theme (case-insensitive lookup). Setting a non-empty name that does not exist raises `EComponentError` (outside `csLoading`). Setting `''` deactivates theming (`CurrentTheme = nil`). |

## Public Properties and Methods

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Creates the `Themes` collection, populates the 6 built-in presets, and sets `ActiveTheme := 'Light'`. |
| `CurrentTheme` | `property CurrentTheme: TModernTheme` *(read-only)* | Returns `Themes.Find(ActiveTheme)`, or `nil` when `ActiveTheme = ''` or no matching theme exists. |
| `WindowColor` | `property WindowColor: TColor` *(read-only)* | Shorthand for `CurrentTheme.WindowColor` (returns `clDefault` when `CurrentTheme = nil`). |
| `SurfaceColor` | `property SurfaceColor: TColor` *(read-only)* | Shorthand for `CurrentTheme.ResolveSurfaceColor(mstMiddleSurface)` (`clDefault` if `nil`). |
| `TopSurfaceColor` | `property TopSurfaceColor: TColor` *(read-only)* | Shorthand for `CurrentTheme.ResolveSurfaceColor(mstTopSurface)` (`clDefault` if `nil`). |
| `BottomSurfaceColor` | `property BottomSurfaceColor: TColor` *(read-only)* | Shorthand for `CurrentTheme.ResolveSurfaceColor(mstBottomSurface)` (`clDefault` if `nil`). |
| `PrimarySurfaceColor` | `property PrimarySurfaceColor: TColor` *(read-only)* | Shorthand for `CurrentTheme.ResolveSurfaceColor(mstPrimarySurface)` (`clDefault` if `nil`). |
| `SecondarySurfaceColor` | `property SecondarySurfaceColor: TColor` *(read-only)* | Shorthand for `CurrentTheme.ResolveSurfaceColor(mstSecondarySurface)` (`clDefault` if `nil`). |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired whenever `ActiveTheme` changes, a theme is added/removed, or any token/font inside `Themes` is modified (after observers are notified and outside `csLoading`/`csDestroying`). |

## Usage Example

```pascal
var
  ThemeMgr: TModernThemeManager;
  Custom: TModernTheme;
begin
  ThemeMgr := TModernThemeManager.Create(Self);

  // Switch to a built-in dark theme
  ThemeMgr.ActiveTheme := 'Xolmis Dark';

  // Or register a custom theme based on Light
  Custom := ThemeMgr.Themes.Add;
  Custom.Assign(ThemeMgr.Themes.Find('Light'));
  Custom.Name := 'Brand Light';
  Custom.AccentColor := $B86800; // BGR
  Custom.FocusColor := $B86800;
  ThemeMgr.ActiveTheme := 'Brand Light';

  // Bind controls
  MyButton.ThemeManager := ThemeMgr;
  MyLabel.ThemeManager := ThemeMgr;
end;
```

## Design-Time and Notes

- **Fallback behavior**: If the active theme is deleted from `Themes` at runtime or design-time, `ThemesChanged` automatically falls back to `Themes[0]` (or `''` if the collection becomes empty).
- **`.lfm` streaming**: `DefineProperties` persists custom boolean markers `EmptyThemes` and `InactiveTheme` so that clearing all constructor presets or setting `ActiveTheme := ''` is preserved across `.lfm` save/reload cycles. `TModernTheme` also reads legacy `MiddleSurfaceColor` entries into `SurfaceColor` for backwards compatibility.
- **Form background**: Since `TForm` is not a ModernControls component, subscribe to `OnChange` if you want to synchronize `Form.Color := ThemeManager.CurrentTheme.CanvasColor` (or `WindowColor`).

## See Also

- [TModernLabel](TModernLabel.md)
- [TModernButton](TModernButton.md)
- [TModernBitButton](TModernBitButton.md)
- [TModernBadge](TModernBadge.md)
- [ModernControls Component Index](README.md)
