# TModernBadge

A compact, anti-aliased status pill, counter, or indicator dot (`TGraphicControl`) with semantic tones, four visual variants, five size tiers, and twenty built-in vector glyphs. Use it standalone next to labels or cards, or embedded inside controls like `TModernButton` and `TModernBitButton`.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernBadge` ([`ModernBadge.pas`](../ModernBadge.pas)) |
| **Palette** | `ModernControls Labels` |
| **Inherits from** | `TGraphicControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (`ThemeManager`; `DrawBadge` also accepts a `HostPalette` when embedded in another control) |
| **HiDPI** | Scales pill height, horizontal padding, dot/glyph side, gap (`4`), and border stroke via `Scale96ToFont`; rasterizes anti-aliased pill shapes and 4x4 supersampled vector glyphs at `CanvasScale` / `GetCanvasScaleFactor` |

## Overview

- Renders in two automatic modes:
  - **Status dot mode** (`Caption = ''` and `GlyphKind = mbgNone`): draws a centered circle scaled to `BadgeSize` (`6` to `14` px at 96 DPI).
  - **Pill mode** (`Caption <> ''` or `GlyphKind <> mbgNone`): draws a full capsule (`Radius = Height div 2`) containing the vector glyph, caption text, or both.
- Supports nine semantic tones (`TModernBadgeTone`), automatically pulling colors from `TModernTheme` when themed or switching between built-in light and dark fallback palettes based on parent surface brightness when unthemed.
- Supports four visual variants (`mbvSoft` tinted fill + outline, `mbvSolid` filled with contrast foreground, `mbvOutline` border only, `mbvGhost` text/glyph only — or filled dot in dot-only mode).
- Includes 20 resolution-independent vector glyphs (`TModernBadgeGlyphKind`) rendered via supersampled geometry without external image lists.
- Exposes `MeasureBadge` and `DrawBadge` so host controls can embed and paint badges directly onto their own canvas.

## Types and Enumerations

### `TModernBadgeTone`

```pascal
TModernBadgeTone = (
  mbtNeutral, mbtPrimary, mbtSecondary, mbtAccent,
  mbtInfo, mbtSuccess, mbtWarning, mbtError, mbtCustom
);
```

- `mbtNeutral`..`mbtError`: map to `TModernTheme` semantic tokens (`TextColor`, `EffectiveAccentColor`, `SecondaryColor`, `PrimaryColor`, `InfoColor`, `SuccessColor`, `WarningColor`, `ErrorColor`) with automatic light/dark fallback colors when unthemed or unset.
- `mbtCustom`: uses the badge's `Color` property (falls back to `mbtNeutral` when `Color` is `clDefault` or `clNone`).

### `TModernBadgeVariant`

```pascal
TModernBadgeVariant = (mbvSoft, mbvSolid, mbvOutline, mbvGhost);
```

- `mbvSoft` *(default)*: 12% tinted fill blended over `SurfaceColor`, with matching `Ink` stroke and text.
- `mbvSolid`: solid `Ink` fill with theme `*TextColor` or `ModernContrastColor(Ink)` foreground.
- `mbvOutline`: transparent fill with `Ink` stroke and text.
- `mbvGhost`: transparent fill and no stroke (text/glyph only; in dot-only mode fills the dot with `Ink`).

### `TModernBadgeSize`

```pascal
TModernBadgeSize = (mbsExtraSmall, mbsSmall, mbsMedium, mbsLarge, mbsExtraLarge);
```

| Size | Pill Height (96 DPI) | Horizontal Padding (96 DPI) | Dot / Glyph Side (96 DPI) | Font Adjustment |
| --- | --- | --- | --- | --- |
| `mbsExtraSmall` | `14` | `4` | `6` | `Font.Size - 2` |
| `mbsSmall` | `17` | `6` | `8` | `Font.Size - 1` |
| `mbsMedium` *(default)* | `20` | `8` | `10` | `Font.Size` |
| `mbsLarge` | `24` | `10` | `12` | `Font.Size` |
| `mbsExtraLarge` | `28` | `12` | `14` | `Font.Size` |

### `TModernBadgeGlyphKind`

```pascal
TModernBadgeGlyphKind = (
  mbgNone, mbgCircle, mbgSquare, mbgTriangleUp, mbgTriangleDown,
  mbgStar, mbgCheckmark, mbgChevronUp, mbgChevronDown,
  mbgError, mbgInfo, mbgWarning, mbgSuccess, mbgAlert,
  mbgCross, mbgPlus, mbgMinus,
  mbgArrowUp, mbgArrowDown, mbgArrowTrendUp, mbgArrowTrendDown
);
```

### Unit Helper Routines

- `function ModernToneColor(Tone: TModernBadgeTone; Palette: TModernTheme; SurfaceColor: TColor): TColor;`
- `procedure ResolveModernBadgeVariant(Variant: TModernBadgeVariant; SurfaceColor, Ink, SolidTextColor: TColor; out Fill, Stroke, TextColor: TColor);`

## Published Properties

In addition to standard LCL layout and appearance properties (`Align`, `Anchors`, `BorderSpacing`, `Caption`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentFont`, `ParentShowHint`, `ShowHint`, `Visible`):

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager providing semantic tone and contrast foreground colors. |
| `Tone` | `TModernBadgeTone` | `mbtNeutral` | Semantic color tone (or `mbtCustom` to use `Color`). |
| `Variant` | `TModernBadgeVariant` | `mbvSoft` | Visual style (`mbvSoft`, `mbvSolid`, `mbvOutline`, `mbvGhost`). |
| `BadgeSize` | `TModernBadgeSize` | `mbsMedium` | Size tier controlling pill height, padding, dot/glyph dimensions, and small font scaling. |
| `GlyphKind` | `TModernBadgeGlyphKind` | `mbgNone` | Optional built-in vector glyph rendered ahead of `Caption` (or centered alone when `Caption = ''`). |
| `Color` | `TColor` | `clDefault` | Custom badge ink color used only when `Tone = mbtCustom`. |
| `AutoSize` | `Boolean` | `True` | Automatically resizes the control to fit its measured dot, glyph, and caption. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes defaults (`72x20`, `AutoSize := True`, `BadgeSize := mbsMedium`, `Color := clDefault`). |
| `MeasureBadge` | `function MeasureBadge(ACanvas: TCanvas): TSize;` | Computes the preferred pixel dimensions of the badge using `ACanvas` (may be `nil` for dot-only or glyph-only sizing). |
| `DrawBadge` | `procedure DrawBadge(ACanvas: TCanvas; const Bounds: TRect; SurfaceColor: TColor; CanvasScale: Double = 1); overload;` | Paints the badge into `Bounds` over `SurfaceColor`. |
| `DrawBadge` | `procedure DrawBadge(ACanvas: TCanvas; const Bounds: TRect; SurfaceColor: TColor; CanvasScale: Double; HostEnabled: Boolean); overload;` | Paints the badge combining its own `IsEnabled` with `HostEnabled`. |
| `DrawBadge` | `procedure DrawBadge(ACanvas: TCanvas; const Bounds: TRect; SurfaceColor: TColor; CanvasScale: Double; HostEnabled: Boolean; HostPalette: TModernTheme); overload;` | Paints the badge using `HostPalette` when `ThemeManager = nil` (used by embedded host controls). |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnClick`, `OnDblClick`, `OnContextPopup` | LCL events | Standard click and context popup events. |
| `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp` | LCL mouse events | Standard pointer events. |
| `OnResize`, `OnChangeBounds` | `TNotifyEvent` | Layout change notifications. |

## Usage Example

```pascal
var
  StatusBadge: TModernBadge;
begin
  StatusBadge := TModernBadge.Create(Self);
  StatusBadge.Parent := Self;
  StatusBadge.ThemeManager := ThemeManager1;
  StatusBadge.Caption := 'Online';
  StatusBadge.Tone := mbtSuccess;
  StatusBadge.Variant := mbvSoft;
  StatusBadge.GlyphKind := mbgSuccess;
  StatusBadge.BadgeSize := mbsMedium;
end;
```

## Design-Time and Notes

- **Property naming**: Note that the size property is named `BadgeSize` (type `TModernBadgeSize`), while `Color` is specifically the custom ink color active when `Tone = mbtCustom`.
- **Disabled appearance**: When disabled (`IsEnabled = False` or `HostEnabled = False`), the badge renders using `Palette.MutedTextColor` (or `clGrayText` unthemed).

## See Also

- [TModernButton](TModernButton.md)
- [TModernBitButton](TModernBitButton.md)
- [TModernChip](TModernChip.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
