# TModernStatBox

A KPI and metric summary box inheriting from `TModernPanel`, designed to display a title, muted subtitle, prominent numeric or text value, wrapped description, optional top-right icon, and an optional bottom-right action button.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernStatBox` ([`ModernStatBox.pas`](../ModernStatBox.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | [`TModernPanel`](TModernPanel.md) → `TCustomPanel` → `TCustomControl` → `TWinControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `ContentPadding`, spacing, label minimum heights, action button bounds, and `Icon`/`ImageWidth` via `Scale96ToFont`; draws `Images` via `SizeForPPI` and `ResolutionForPPI` using `Font.PixelsPerInch` and `GetCanvasScaleFactor`. |

## Overview

- Displays up to four vertically stacked text fields on the left: `Title` (bold), `Subtitle` (muted), `Value` (bold, `+14` pt larger than `Font` by default), and `Description` (muted, word-wrapped).
- Supports an optional top-right icon sourced either from an `Images` (`TCustomImageList`) + `ImageIndex` pair or from a standalone `Icon` (`TPicture`), with optional proportional width scaling via `ImageWidth`.
- When both `Images`/`ImageIndex` (valid index) and `Icon` are set, the image list icon takes precedence; text rows beside the icon automatically narrow to avoid overlap, while rows below the icon span the full width.
- Displays an optional keyboard-focusable action button (`ActionCaption`, `OnActionClick`) aligned to the bottom-right when sufficient vertical space is available.
- Supports `AutoSize` through `CalculatePreferredSize`.
- Default size is `288 × 208` logical pixels.

## Published Properties

Inherits surface, border, rounded corner, decoration strip, shadow, tone, and theme properties from [`TModernPanel`](TModernPanel.md). Newly introduced published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ActionCaption` | `TCaption` | `''` | Caption for the bottom-right action button. Hidden when empty or when vertical space is too tight. |
| `ActionFont` | `TFont` | Derived from `Font` | Font for the action button. Stored only when customized; assign `nil` at runtime to restore inheritance. |
| `ContentPadding` | `Integer` | `16` | Inner margin in logical pixels (at 96 PPI) around all sides of the content. Clamped to `>= 0`. |
| `Description` | `TCaption` | `''` | Word-wrapped, muted explanatory text displayed below `Value`. |
| `DescriptionFont` | `TFont` | `Font.Size - 2` (minimum 1 pt) | Font for `Description`. Stored only when customized. |
| `Icon` | `TPicture` | Empty | Fallback graphic shown in the top-right corner when no valid `Images`/`ImageIndex` is active. |
| `ImageIndex` | `TImageIndex` | `-1` | Index into `Images` for the top-right icon (`>= -1`). |
| `Images` | `TCustomImageList` | `nil` | Image list supplying HiDPI-aware icons for the stat box. |
| `ImageWidth` | `Integer` | `0` | Desired logical icon width (at 96 PPI). `0` uses the natural image width; values `> 0` scale proportionally. |
| `Subtitle` | `TCaption` | `''` | Muted secondary label shown under `Title`. |
| `SubtitleFont` | `TFont` | Derived from `Font` | Font for `Subtitle`. Stored only when customized. |
| `Title` | `TCaption` | `''` | Primary metric label at the top of the box. |
| `TitleFont` | `TFont` | Derived (`Bold`) | Font for `Title`. Tracks `Font` with bold style until customized. |
| `Value` | `TCaption` | `''` | Prominent KPI value text. |
| `ValueFont` | `TFont` | Bold, theme KPI size | Uses the size of the active theme's `KpiValueFont` (24 pt without a theme) until customized. |

## Public Properties and Methods

Inherits `EffectiveSurfaceColor` and `Invalidate` from [`TModernPanel`](TModernPanel.md).

- `constructor Create(AOwner: TComponent); override;` — Initializes internal labels, icon image, action button, image change link, and derived font manager, and removes `csAcceptsControls`.
- `destructor Destroy; override;` — Unregisters from `Images` and frees internal resources.

## Events

Inherits mouse, click, resize, and bounds events from [`TModernPanel`](TModernPanel.md). Newly introduced events:

| Event | Type | Description |
| --- | --- | --- |
| `OnActionClick` | `TNotifyEvent` | Fired when the action button is clicked or activated via keyboard (`Space`/`Enter`). |

## Usage Example

```pascal
var
  Stat: TModernStatBox;
begin
  Stat := TModernStatBox.Create(Self);
  Stat.Parent := Self;
  Stat.SetBounds(16, 16, 260, 180);
  Stat.ThemeManager := ModernThemeManager1;
  Stat.ShowDecoration := True;
  Stat.DecorationPosition := mpdpTop;
  Stat.Title := 'Active Users';
  Stat.Subtitle := 'Last 30 days';
  Stat.Value := '12,480';
  Stat.Description := '+8.4% compared to the previous period.';
  Stat.Images := IconImageList;
  Stat.ImageIndex := 2;
  Stat.ImageWidth := 32;
  Stat.ActionCaption := 'View details';
  Stat.OnActionClick := @HandleViewUserStats;
end;
```

## Design-Time and Notes

- **Property editor**: `ModernControlsReg` registers `TModernImageIndexEditor` for `TModernStatBox.ImageIndex`, showing an image picker preview from `Images` in the Lazarus Object Inspector.
- **Self-contained layout**: `csAcceptsControls` is removed, and internal controls are excluded from `.lfm` child streaming via `GetChildren`.
- **Muted text styling**: `Subtitle` and `Description` use `TModernPanelLabel.Muted := True`, automatically adopting `Theme.MutedTextColor` when a `ThemeManager` is active.

## See Also

- [TModernPanel](TModernPanel.md)
- [TModernCard](TModernCard.md)
- [TModernAlert](TModernAlert.md)
- [ModernControls Component Index](README.md)
