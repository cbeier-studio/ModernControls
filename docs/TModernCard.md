# TModernCard

A structured content card built on `TModernPanel` with title, subtitle, text or image preview area, footer text, and up to two action buttons. Use `TModernCard` to display summary items, media previews, or actionable blocks without manually arranging child controls.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernCard` ([`ModernCard.pas`](../ModernCard.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | [`TModernPanel`](TModernPanel.md) → `TCustomPanel` → `TCustomControl` → `TWinControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `ContentPadding`, `PreviewSpacing` (for text previews), vertical/horizontal gaps (`8`), minimum label heights (`20`), action button metrics (`80 × 32`), and `PreviewPicture` dimensions via `Scale96ToFont`; clips preview images cleanly to the card's scaled rounded corners; inherits `TModernPanel` surface scaling. |

## Overview

- Arranges content automatically inside the card's padded client area: `Title` and `Subtitle` at the top, a flexible preview region (`PreviewText` or `PreviewPicture`) in the middle, `FooterText` below the preview, and right-aligned Cancel and OK actions at the bottom. The preview can move above the title. The image area spans the surface width, and text uses configurable spacing.
- Supports two preview modes via `PreviewMode`: wrapped text (`mcpText`) or an image with configurable fit (`mcpImage`).
- Provides per-slot fonts (`TitleFont`, `SubtitleFont`, `PreviewFont`, `FooterFont`, `OKButtonFont`, `CancelButtonFont`) that track the control's `Font` until customized. `TitleFont` uses bold and the active theme's title size (24 pt without a theme).
- Hosts its action buttons inside keyboard-focusable `TModernPanelAction` wrappers (`TabStop = True`, activating on `Space` or `Enter`) with independently configurable button tones.
- Supports `AutoSize` via `CalculatePreferredSize`, measuring visible labels, preview image, buttons, and margins.
- Default size is `320 × 240` logical pixels.

## Types and Enumerations

Defined in `ModernCard.pas`:

- `TModernCardPreview = (mcpText, mcpImage)` — Selects whether the preview slot displays `PreviewText` (`mcpText`) or `PreviewPicture` (`mcpImage`).
- `TModernCardImageFit = (mcifCover, mcifContain, mcifCenter, mcifFitHeight, mcifFitWidth, mcifStretch)` — Controls image sizing inside the preview area (`PreviewImageFit` works in both preview positions).
- `TModernCardPreviewPosition = (mcppCenter, mcppTop)` — Places the preview below the subtitle (`mcppCenter`) or above the title at the top of the card surface (`mcppTop`).
- `TModernCardButton = (mcbOK, mcbCancel)` and `TModernCardButtons = set of TModernCardButton` (with `const ModernCardAllButtons = [mcbOK, mcbCancel]`).

| Mode | Image sizing |
| --- | --- |
| `mcifCover` | Preserve aspect ratio and fill the area, cropping the excess. |
| `mcifContain` | Preserve aspect ratio and display the entire image within the area. |
| `mcifCenter` | Center at the image's natural size, treating source dimensions as logical pixels at 96 DPI. |
| `mcifFitHeight` | Match the area's height and preserve aspect ratio. |
| `mcifFitWidth` | Match the area's width and preserve aspect ratio. |
| `mcifStretch` | Match both dimensions independently. |

## Published Properties

Inherits surface, border, rounded corner, decoration strip, shadow, tone, and theme properties from [`TModernPanel`](TModernPanel.md). Newly introduced published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ContentPadding` | `Integer` | `16` | Inner margin (in logical pixels at 96 PPI) applied to headings, footer and actions. Clamped to `>= 0`. |
| `FooterFont` | `TFont` | Derived from `Font` | Font for `FooterText`. Stored only when customized; assign `nil` at runtime to restore inheritance from `Font`. |
| `FooterText` | `TCaption` | `''` | Optional footer line positioned above the action buttons. Hidden when empty. |
| `PreviewFont` | `TFont` | Derived from `Font` | Font for `PreviewText`. Stored only when customized. |
| `PreviewMode` | `TModernCardPreview` | `mcpText` | Chooses between text preview (`mcpText`) and picture preview (`mcpImage`). |
| `PreviewImageFit` | `TModernCardImageFit` | `mcifCover` | Controls how the image is centered, scaled and clipped inside the preview area. |
| `PreviewPicture` | `TPicture` | Empty | Image displayed when `PreviewMode = mcpImage`. An empty picture stays hidden in the Designer and at runtime. |
| `PreviewPosition` | `TModernCardPreviewPosition` | `mcppCenter` | Places the preview below the subtitle or at the top of the surface. |
| `PreviewSpacing` | `Integer` | `16` | Margin on each side of the text preview in logical pixels at 96 DPI, in both positions. Zero places text at the preview edges. Images fill the preview area. |
| `PreviewText` | `TCaption` | `''` | Word-wrapped body text displayed when `PreviewMode = mcpText`. |
| `Primary` | `Boolean` | `False` | Maps to `OKButton.Primary`. A non-neutral `OKButtonTone` supplies the emphasis. |
| `ShowButtons` | `TModernCardButtons` | `ModernCardAllButtons` (`[mcbOK, mcbCancel]`) | Enables the selected actions when their captions are non-empty. |
| `OKButtonTone` | `TModernBadgeTone` | `mbtPrimary` | Tone of the OK action button. |
| `CancelButtonTone` | `TModernBadgeTone` | `mbtNeutral` | Tone of the Cancel action button. |
| `OKButtonCaption` | `TCaption` | `''` | Caption for the rightmost OK action button. Hidden when empty or when `mcbOK` is omitted from `ShowButtons`. |
| `OKButtonFont` | `TFont` | Derived from `Font` | Font for the OK action button. Stored only when customized. |
| `CancelButtonCaption` | `TCaption` | `''` | Caption for the Cancel action button placed to the left of the OK button. Hidden when empty or when `mcbCancel` is omitted from `ShowButtons`. |
| `CancelButtonFont` | `TFont` | Derived from `Font` | Font for the Cancel action button. Stored only when customized. |
| `Subtitle` | `TCaption` | `''` | Secondary heading displayed below `Title`. Hidden when empty. |
| `SubtitleFont` | `TFont` | Derived from `Font` | Font for `Subtitle`. Stored only when customized. |
| `Title` | `TCaption` | `''` | Card heading displayed at the top. Hidden when empty. |
| `TitleFont` | `TFont` | Bold, theme title size | Uses the size of the active theme's `TitleFont` until customized. |

## Public Properties and Methods

Inherits `EffectiveSurfaceColor` and `Invalidate` from [`TModernPanel`](TModernPanel.md).

- `constructor Create(AOwner: TComponent); override;` — Creates the internal labels, preview image, action buttons, and derived font manager, and removes `csAcceptsControls`.
- `destructor Destroy; override;` — Releases the internal font manager and inherited resources.
- `property OKButton: TModernButton read GetOKButton;` — Exposes the internal OK `TModernButton` for runtime access. Prefer setting caption, font, tone, visibility, and click handler through the card's published properties.
- `property CancelButton: TModernButton read GetCancelButton;` — Exposes the internal Cancel `TModernButton` for runtime access.

## Events

Inherits mouse, click, resize, and bounds events from [`TModernPanel`](TModernPanel.md). Newly introduced events:

| Event | Type | Description |
| --- | --- | --- |
| `OnOKButtonClick` | `TNotifyEvent` | Fired when the primary action button is clicked or activated via keyboard (`Space`/`Enter`). |
| `OnCancelButtonClick` | `TNotifyEvent` | Fired when the secondary action button is clicked or activated via keyboard (`Space`/`Enter`). |

## Usage Example

```pascal
var
  Card: TModernCard;
begin
  Card := TModernCard.Create(Self);
  Card.Parent := Self;
  Card.SetBounds(16, 16, 320, 220);
  Card.ThemeManager := ModernThemeManager1;
  Card.Shadow := True;
  Card.Title := 'Quarterly Report';
  Card.Subtitle := 'Updated 5 minutes ago';
  Card.PreviewMode := mcpText;
  Card.PreviewText := 'Revenue grew 14% year-over-year across all regions.';
  Card.FooterText := 'Finance Team';
  Card.CancelButtonCaption := 'Dismiss';
  Card.OKButtonCaption := 'Open';
  Card.OnOKButtonClick := @HandleOpenReport;
  Card.OnCancelButtonClick := @HandleDismissReport;
end;
```

## Design-Time and Notes

- **Legacy property compatibility**: Older forms can still load `PrimaryCaption`, `SecondaryCaption`, `PrimaryFont`, `SecondaryFont`, `OnPrimaryClick`, and `OnSecondaryClick` (all declared `stored False`). Saving streams the corresponding `OKButton*` and `CancelButton*` property names.
- **Self-contained layout**: `TModernCard` clears `csAcceptsControls` so arbitrary child controls are not dropped onto it at design time. Internal labels, image, and action buttons are marked `csNoDesignSelectable` and excluded from `.lfm` child streaming via `GetChildren`; they are reconstructed from the published properties.
- **Resetting slot fonts**: Assigning `nil` to any `*Font` property at runtime clears its customized flag and restores the slot's default font.

## See Also

- [TModernPanel](TModernPanel.md)
- [TModernStatBox](TModernStatBox.md)
- [TModernAlert](TModernAlert.md)
- [ModernControls Component Index](README.md)
