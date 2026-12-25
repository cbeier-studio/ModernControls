# TModernAvatar

A lightweight graphic control that displays a user or entity photo, auto-sized initials, or a built-in person silhouette inside a circular, rounded-square, or square frame with an optional presence status badge.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernAvatar` ([`ModernAvatar.pas`](../ModernAvatar.pas)) |
| **Palette** | `ModernControls Misc` |
| **Inherits from** | `TGraphicControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `masRounded` corner radius (`8`) and presence badge ring border (`2`) via `Scale96ToForm` on design controls; rasterizes masked `Picture` bitmaps at `Round(Side * GetCanvasScaleFactor)` physical pixels with smooth edge anti-aliasing and renders shapes using `GetCanvasScaleFactor`. |

## Overview

- Always draws inside the largest centered square fitting within `ClientRect` (`Side := Min(ClientWidth, ClientHeight)`).
- Supports three shapes via `Shape`: circle (`masCircle`), rounded square (`masRounded`), and sharp square (`masSquare`).
- Content fallback order:
  1. `Picture` (when non-empty): center-crops the graphic to a square and applies an anti-aliased alpha mask matching `Shape`.
  2. `Initials` (when non-empty): renders centered bold text starting at `Side div 3` pixel height and automatically shrinks to fit within 75% of the avatar width.
  3. Default silhouette (when both `Picture` and `Initials` are empty and `Side >= 8`): draws a minimalist head-and-shoulders icon.
- Optional bottom-right presence status indicator (`Presence`) with a surface-colored ring cutout (`mapOnline` green, `mapAway` amber, `mapBusy` red, `mapOffline` gray).
- When bound to a `TModernThemeManager`, maps its background to `Palette.SelectionColor`, ink (initials/silhouette) to `Palette.TextColor`, and presence ring border to `Palette.SurfaceColor`.
- Default size is `48 × 48` logical pixels.

## Types and Enumerations

Defined in `ModernAvatar.pas`:

- `TModernAvatarShape = (masCircle, masRounded, masSquare)` — Outer clipping shape for the background fill and `Picture`.
- `TModernAvatarPresence = (mapNone, mapOnline, mapAway, mapBusy, mapOffline)` — Optional presence status dot rendered at the bottom-right corner (`mapNone` hides the dot).

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Color` | `TColor` | `clHighlight` | Background fill color used when no `ThemeManager` is active. |
| `Font` | `TFont` | `ParentFont = False`, `Color = clHighlightText`, `Style = [fsBold]` | Font family, style, and un-themed ink color for `Initials` (size is automatically computed from avatar dimensions). |
| `Initials` | `string` | `''` | Short text (e.g., `'AB'`) rendered when `Picture` is empty. |
| `Picture` | `TPicture` | Empty | Photo or graphic displayed center-cropped and clipped to `Shape`. |
| `Presence` | `TModernAvatarPresence` | `mapNone` | Status indicator dot displayed at the bottom-right corner when not `mapNone` and `Side >= 8`. |
| `Shape` | `TModernAvatarShape` | `masCircle` | Frame geometry (`masCircle`, `masRounded`, or `masSquare`). |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying background (`SelectionColor`), foreground (`TextColor`), and presence border (`SurfaceColor`) colors. |

Standard LCL properties are also published: `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `ParentFont`, `Hint`, `ShowHint`, `ParentShowHint`, `DragCursor`, `DragMode`, `PopupMenu`, `Visible`.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Allocates `Picture`, sets `Color := clHighlight`, `ParentFont := False`, `Font.Color := clHighlightText`, `Font.Style := [fsBold]`, and initial bounds `48 × 48`.
- `destructor Destroy; override;` — Frees `Picture` and inherited resources.

## Events

Standard LCL `TGraphicControl` events are published: `OnClick`, `OnContextPopup`, `OnDblClick`, `OnDragDrop`, `OnDragOver`, `OnEndDrag`, `OnMouseDown`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseMove`, `OnMouseUp`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnMouseWheelHorz`, `OnMouseWheelLeft`, `OnMouseWheelRight`, `OnStartDrag`, `OnPaint`, `OnResize`, `OnChangeBounds`.

## Usage Example

```pascal
var
  Avatar: TModernAvatar;
begin
  Avatar := TModernAvatar.Create(Self);
  Avatar.Parent := Self;
  Avatar.SetBounds(16, 16, 56, 56);
  Avatar.ThemeManager := ModernThemeManager1;
  Avatar.Shape := masCircle;
  Avatar.Initials := 'JD';
  Avatar.Presence := mapOnline;
  Avatar.Hint := 'Jane Doe (Online)';
  Avatar.ShowHint := True;
end;
```

## Design-Time and Notes

- **Embedded usage**: `TModernNavAvatar` in [`TModernNavDrawer`](TModernNavDrawer.md) subclasses `TModernAvatar` to embed profile/workspace avatars directly inside drawer `Header` and `Footer` cards.
- **Image masking pixel order**: `PaintPicture` handles RGBA vs. BGRA raw image byte order automatically for `LCLCocoa` and other widgetsets, preserving source alpha masks while anti-aliasing curved edges.

## See Also

- [TModernNavDrawer](TModernNavDrawer.md)
- [TModernBadge](TModernBadge.md)
- [TModernCard](TModernCard.md)
- [ModernControls Component Index](README.md)
