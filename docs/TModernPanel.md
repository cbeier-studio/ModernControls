# TModernPanel

## Straight border edges

`EdgeBorders` is a set of `mpeBottom`, `mpeTop`, `mpeLeft` and
`mpeRight`. All edges are enabled by default. With straight corners,
only the listed edges are painted. With `RoundedCorners = True`, the
full frame is drawn. `ShowBorder` still controls visibility.

A themed container panel with selectable rounded corners, optional soft drop shadow, semantic surface tones, and an optional accent decoration strip along any edge. Use `TModernPanel` as a modern replacement for `TPanel` when building cards, grouped sections, or layered surfaces.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernPanel` ([`ModernPanel.pas`](../ModernPanel.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | `TCustomPanel` → `TCustomControl` → `TWinControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `CornerRadius`, border stroke, shadow blur/offset (`Scale96ToFont`), and `DecorationSize` (`Scale96ToForm` on design controls); rasterizes rounded surfaces and shadows using `GetCanvasScaleFactor`. |

In the Cocoa Designer, a panel placed on a `TModernTabSheet` uses the sheet's effective surface color behind its rounded corners.

## Overview

- Renders a flat, anti-aliased surface with configurable corner rounding (`RoundedCorners`, `Corners`, `CornerRadius`) and border (`ShowBorder`, `BorderColor`).
- Maps its background fill to semantic surface tokens (`Tone`) when bound to a `TModernThemeManager`, or falls back to `Color` / parent surface color when un-themed or when `Tone = mstCustom`.
- Supports an optional accent strip (`ShowDecoration`, `DecorationPosition`, `DecorationColor`, `DecorationSize`) clipped to the panel's rounded shape; client space (`AdjustClientRect`) automatically reserves room for the strip and shadow insets.
- Supports an optional soft drop shadow (`Shadow`) with automatic client-area inset so child controls stay inside the elevated card surface.
- Invalidates child controls that use `ParentColor` or `csParentBackground` whenever the surface tone or panel invalidates.
- Default size is `240 × 120` logical pixels (`BevelOuter` defaults to `bvNone`).

## Types and Enumerations

Defined in `ModernPanel.pas`:

- `TModernPanelDecorationPosition = (mpdpTop, mpdpBottom, mpdpLeft, mpdpRight)` — Edge where the decoration strip is drawn when `ShowDecoration` is `True`.
- Helper classes also exported by `ModernPanel.pas` for composite panel subclasses: `TModernPanelLabel` (themed label with `Muted` toggle and `MeasureContent`), `TModernPanelTextFonts` (manages derived child fonts), and `TModernPanelAction` (keyboard-focusable wrapper hosting a `TModernButton`).

Referenced from other ModernControls units:

- `TModernCorner = (mcTopLeft, mcTopRight, mcBottomLeft, mcBottomRight)` and `TModernCorners = set of TModernCorner` (default constant `ModernAllCorners`, defined in `ModernButton.pas`).
- `TModernSurfaceTone = (mstMiddleSurface, mstTopSurface, mstBottomSurface, mstPrimarySurface, mstSecondarySurface, mstCustom)` (defined in `ModernThemeManager.pas`).

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `BorderColor` | `TColor` | `clDefault` | Border stroke color. `clDefault` resolves to `Theme.EffectiveDividerColor` when themed, or `clBtnShadow`. |
| `Color` | `TColor` | `clWindow` | Surface color used when no `ThemeManager` is active or `Tone = mstCustom` (with `ParentColor = False`). |
| `CornerRadius` | `Integer` | `12` | Corner radius in logical pixels (at 96 PPI), clamped to `>= 0` and half the smallest surface dimension. |
| `Corners` | `TModernCorners` | `ModernAllCorners` | Set of corners to round when `RoundedCorners` is `True`. |
| `DecorationColor` | `TColor` | `clDefault` | Color of the decoration strip. `clDefault` resolves to `Theme.EffectiveAccentColor` (or `clHighlight`); `clNone` suppresses the strip. |
| `DecorationPosition` | `TModernPanelDecorationPosition` | `mpdpLeft` | Edge along which the decoration strip is rendered. |
| `DecorationSize` | `Integer` | `4` | Thickness of the decoration strip in logical pixels (`0..High(SmallInt)`). |
| `ParentColor` | `Boolean` | `False` | When `True` (and un-themed or `Tone = mstCustom`), resolves the surface color from the parent surface. |
| `RoundedCorners` | `Boolean` | `True` | Enables or disables corner rounding for the panel surface, border, shadow, and decoration strip. |
| `Shadow` | `Boolean` | `False` | Draws a soft rounded drop shadow around the surface and insets the client area accordingly. |
| `ShowBorder` | `Boolean` | `True` | Draws a 1 px (DPI-scaled) outline around the surface. |
| `ShowDecoration` | `Boolean` | `False` | Displays the edge decoration strip and adjusts `ClientRect` to exclude it. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying surface, border, and decoration colors; also propagated to internal `TModernPanelLabel` and `TModernPanelAction` children. |
| `Tone` | `TModernSurfaceTone` | `mstMiddleSurface` | Selects the semantic theme surface color (`TopSurfaceColor`, `SurfaceColor`, `BottomSurfaceColor`, `PrimarySurfaceColor`, `SecondarySurfaceColor`, or `mstCustom`). |

Standard LCL layout and appearance properties are also published: `Align`, `Anchors`, `AutoSize`, `BorderSpacing`, `BorderWidth`, `ChildSizing`, `Constraints`, `Enabled`, `Font`, `ParentFont`, `Hint`, `ParentShowHint`, `ShowHint`, `PopupMenu`, `TabOrder`, `Visible`.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Initializes default surface metrics (`BevelOuter := bvNone`, `ParentColor := False`, `Color := clWindow`, `CornerRadius := 12`, `Corners := ModernAllCorners`, `ShowBorder := True`, `RoundedCorners := True`).
- `procedure Invalidate; override;` — Invalidates the panel and any child controls that depend on parent background/color.
- `function EffectiveSurfaceColor: TColor; virtual;` — Returns the resolved background fill color taking `ThemeManager`, `Tone`, `ParentColor`, and `Color` into account.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChangeBounds` | `TNotifyEvent` | Fired when the control's position or size changes. |
| `OnClick` | `TNotifyEvent` | Fired when the panel is clicked. |
| `OnContextPopup` | `TContextPopupEvent` | Fired before a context menu is shown. |
| `OnDblClick` | `TNotifyEvent` | Fired on double-click. |
| `OnMouseDown`, `OnMouseUp`, `OnMouseMove`, `OnMouseEnter`, `OnMouseLeave` | Standard LCL mouse events | Mouse pointer interaction events. |
| `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp` | Standard LCL wheel events | Mouse wheel events. |
| `OnResize` | `TNotifyEvent` | Fired when the panel is resized. |

## Usage Example

```pascal
var
  Panel: TModernPanel;
begin
  Panel := TModernPanel.Create(Self);
  Panel.Parent := Self;
  Panel.SetBounds(16, 16, 280, 140);
  Panel.ThemeManager := ModernThemeManager1;
  Panel.Tone := mstTopSurface;
  Panel.CornerRadius := 10;
  Panel.Corners := [mcTopLeft, mcTopRight];
  Panel.ShowDecoration := True;
  Panel.DecorationPosition := mpdpLeft;
  Panel.DecorationSize := 4;
  Panel.Shadow := True;
end;
```

## Design-Time and Notes

- **Cocoa (macOS)**: `CreateWnd` calls `PrepareModernAlphaWindow` and `Paint` clears the backing layer with `ClearModernAlphaWindow` so rounded corners and drop shadows composite over the parent background. This also applies when `Corners` combines square and rounded corners.
- **Custom surface colors with themes**: When a `ThemeManager` is assigned, set `Tone := mstCustom` if you want `Color` to override the theme's surface token.
- **Shadow and decoration insets**: Both `Shadow` and `ShowDecoration` shrink the panel's client rect via `AdjustClientRect`, so aligned child controls automatically avoid overlapping the shadow margin or decoration strip.

For older forms that relied on top decoration, explicitly set
`DecorationPosition = mpdpTop` in the form. Explicit positions already stored
in a form are preserved.

## See Also

- [TModernCard](TModernCard.md)
- [TModernStatBox](TModernStatBox.md)
- [TModernAlert](TModernAlert.md)
- [TModernGroupBox](TModernGroupBox.md)
- [TModernExpandPanel](TModernExpandPanel.md)
- [ModernControls Component Index](README.md)
