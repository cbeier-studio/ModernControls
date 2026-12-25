# TModernAlert

A semantic notification banner inheriting from `TModernPanel` that displays a status icon, optional bold title, word-wrapped message caption, and an optional dismiss (`Close`) button. Use `TModernAlert` for inline informational, success, warning, error, or neutral callouts.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernAlert` ([`ModernAlert.pas`](../ModernAlert.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | [`TModernPanel`](TModernPanel.md) → `TCustomPanel` → `TCustomControl` → `TWinControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `ContentPadding`, gaps, close button (`24`), built-in semantic icon (`20`), and `ImageWidth` via `Scale96ToFont`; rasterizes 4×4 supersampled semantic icons and selects `Images.ResolutionForPPI` using `GetCanvasScaleFactor`. |

## Overview

- Adapts surface tint, border color, decoration color, icon color, and title color automatically to the chosen semantic `Kind` (`makNeutral`, `makInfo`, `makSuccess`, `makWarning`, `makError`) and current light/dark theme surface brightness.
- Icon resolution order when `ShowIcon = True`:
  1. `Glyph` (if non-empty)
  2. `Images` + `ImageIndex` (if valid)
  3. Built-in anti-aliased semantic vector icon (bell for `makNeutral`, info circle for `makInfo`, check circle for `makSuccess`, warning triangle for `makWarning`, cross circle for `makError`).
- Supports an optional dismiss button (`Closable = True`) rendered with a hover/pressed tint matched to the alert surface and accent; clicking it (or calling `Close`) sets `Visible := False` and triggers `OnClose`.
- Full right-to-left (`BiDiMode`) layout support mirroring icon placement, text alignment, and close button position.
- Supports `AutoSize` with width-aware word wrapping when width is anchored or constrained by `Constraints.MaxWidth`.
- Default size is `320 × 64` logical pixels.

## Types and Enumerations

Defined in `ModernAlert.pas`:

- `TModernAlertKind = (makNeutral, makInfo, makSuccess, makWarning, makError)` — Semantic category controlling default surface tint, border, accent, title color, and built-in icon shape.

## Published Properties

Inherits border, rounded corner, decoration strip, shadow, tone, and theme properties from [`TModernPanel`](TModernPanel.md). Newly introduced, re-published, or default-overridden properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `BiDiMode` | `TBiDiMode` | Inherited | Controls left-to-right vs. right-to-left layout and text reading direction. |
| `Caption` | `TCaption` | `''` | Body message text, rendered with word wrapping below `Title` (or vertically centered if `Title` is empty). |
| `Closable` | `Boolean` | `False` | Displays a close (`×`) button in the top trailing corner that dismisses the alert. |
| `Color` | `TColor` | `clDefault` | Overrides `TModernPanel` default (`clWindow`). `clDefault` computes an automatic semantic tint blended over the base surface; any explicit color overrides the fill. |
| `ContentPadding` | `Integer` | `12` | Inner margin around alert contents in logical pixels (at 96 PPI). Clamped to `>= 0`. |
| `CornerRadius` | `Integer` | `8` | Overrides `TModernPanel` default (`12`). |
| `Glyph` | `TBitmap` | Empty | Custom bitmap icon. Takes precedence over `Images`/`ImageIndex` and the built-in semantic icon when non-empty. |
| `ImageIndex` | `TImageIndex` | `-1` | Index into `Images` used when `ShowIcon` is `True` and `Glyph` is empty (`>= -1`). |
| `Images` | `TCustomImageList` | `nil` | Image list supplying custom icons. |
| `ImageWidth` | `Integer` | `0` | Desired logical icon width (at 96 PPI). `0` uses the natural size of `Glyph`/`Images` or `20` px for the built-in semantic icon. |
| `Kind` | `TModernAlertKind` | `makNeutral` | Semantic alert severity/category. |
| `ParentBiDiMode` | `Boolean` | Inherited | Inherits `BiDiMode` from the parent control when `True`. |
| `ShowIcon` | `Boolean` | `True` | Shows or hides the leading icon area. |
| `Title` | `TCaption` | `''` | Optional bold heading rendered above `Caption`. |
| `TitleFont` | `TFont` | Derived (`Bold`) | Font for `Title`. Tracks `Font` with bold style until customized; stored only when customized. Assign `nil` at runtime to reset. |

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Initializes defaults (`Color := clDefault`, `CornerRadius := 8`, `Kind := makNeutral`, `ShowIcon := True`, `ContentPadding := 12`), internal close button, glyph bitmap, and removes `csAcceptsControls`.
- `destructor Destroy; override;` — Frees `Glyph`, `TitleFont`, close button, and image links.
- `procedure Invalidate; override;` — Synchronizes close-button hover/pressed tint colors and invalidates the alert and close button.
- `procedure Close;` — Hides the alert (`Visible := False`) and invokes `OnClose` (no-op if already hidden or in loading/designing/destroying state).
- `function EffectiveSurfaceColor: TColor; override;` — Returns `Color` if not `clDefault`, otherwise a light/dark-aware semantic tint blended with the base surface (or disabled tint when disabled).

## Events

Inherits mouse, click, resize, and bounds events from [`TModernPanel`](TModernPanel.md). Newly introduced events:

| Event | Type | Description |
| --- | --- | --- |
| `OnClose` | `TNotifyEvent` | Fired after the alert is dismissed via the close button or a runtime call to `Close`. |

## Usage Example

```pascal
var
  Alert: TModernAlert;
begin
  Alert := TModernAlert.Create(Self);
  Alert.Parent := Self;
  Alert.Align := alTop;
  Alert.BorderSpacing.Around := 12;
  Alert.ThemeManager := ModernThemeManager1;
  Alert.Kind := makWarning;
  Alert.ShowDecoration := True;
  Alert.DecorationPosition := mpdpLeft;
  Alert.Title := 'Unsaved changes';
  Alert.Caption := 'Your configuration has been modified. Save before closing to avoid losing changes.';
  Alert.Closable := True;
  Alert.AutoSize := True;
  Alert.OnClose := @HandleAlertClosed;
end;
```

## Design-Time and Notes

- **Property editor**: `ModernControlsReg` registers `TModernImageIndexEditor` for `TModernAlert.ImageIndex`, providing an icon preview dropdown from `Images` in the Object Inspector.
- **Self-contained control**: `csAcceptsControls` is removed, and the internal close button is marked `csNoDesignSelectable` and excluded from `.lfm` streaming via `GetChildren`.
- **Decoration strip integration**: Setting `ShowDecoration := True` (for example with `DecorationPosition := mpdpLeft`) automatically uses the semantic accent color when `DecorationColor = clDefault`.

## See Also

- [TModernPanel](TModernPanel.md)
- [TModernCard](TModernCard.md)
- [TModernStatBox](TModernStatBox.md)
- [ModernControls Component Index](README.md)
