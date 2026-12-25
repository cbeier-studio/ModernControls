# TModernExpandPanel

A collapsible accordion-style container inheriting from `TModernGroupBox` with an interactive header bar, animated-style chevron indicator, keyboard toggle support, and an internal `Content` panel that hides when collapsed.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernExpandPanel` ([`ModernExpandPanel.pas`](../ModernExpandPanel.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | [`TModernGroupBox`](TModernGroupBox.md) → [`TModernPanel`](TModernPanel.md) → `TCustomPanel` → `TCustomControl` → `TWinControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales minimum header height (`36`), chevron box (`28`), caption trailing reserve (`18`), chevron geometry, focus rectangle inset (`3`), and `Content.BorderSpacing.Around` (`4`) via `Scale96ToFont`; stores `ExpandedHeight` in 96-PPI logical pixels and converts on expand/collapse; draws the chevron with `GetCanvasScaleFactor`. |

## Overview

- Shares `HeaderColor`, `HeaderFont`, and the header frame with [`TModernGroupBox`](TModernGroupBox.md). Draws a themed divider under the header while expanded and hides the divider when collapsed.
- Renders a clickable header bar (at least `36` logical pixels tall) displaying `Caption` on the leading edge and a chevron (`mcdUp` when expanded, `mcdDown` when collapsed) drawn in `HeaderTextColor` on the trailing edge (mirrored automatically for RTL layouts).
- The Designer uses the expand panel as the parent, so clicking its body positions a child at the clicked coordinates and the Anchor Editor can target the expand panel. Alignment and parent anchors use the area below the header.
- At runtime the borderless `Content` panel hosts the children and hides on collapse. Streamed parent anchors resolve to `Content`; use `Content` when explicitly setting a parent anchor in code. Forms saved with the original content-relative coordinates still load.
- Automatically remembers its logical `ExpandedHeight` (normalized to 96 PPI) when collapsing, shrinks its height to the header + margins (`CollapsedHeight`), and restores `Scale96ToFont(ExpandedHeight)` when expanded again.
- Supports keyboard interaction (`TabStop = True` by default): draws a focus rectangle around the header when focused and toggles `Collapsed` on `Space` or `Enter`.
- Moves keyboard focus to the expand panel itself if an active descendant control was focused when collapsing.
- Guards mouse and state-change callbacks with `TModernComponentGuard` so handlers that destroy the panel cannot cause use-after-free issues.

## Published Properties

Inherits `Caption`, `HeaderColor`, and `HeaderFont` from [`TModernGroupBox`](TModernGroupBox.md), and surface, border, rounded corner, decoration, shadow, tone, and theme properties from [`TModernPanel`](TModernPanel.md). Newly introduced or default-overridden properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Collapsed` | `Boolean` | `False` | Collapses or expands the panel. Collapsing records `ExpandedHeight`, hides `Content`, shrinks `Height`, and fires `OnChange` at runtime. |
| `ExpandedHeight` | `Integer` | `0` | Stored expanded height in 96-PPI logical pixels. Automatically captured when collapsing; restored (scaled to current DPI) when expanding if `> 0`. |
| `TabStop` | `Boolean` | `True` | Overrides inherited default to include the header toggle in the form's tab order. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Content` | `property Content: TModernPanel read FContent;` | Internal borderless, square-cornered `TModernPanel` (`Align = alClient`, `BorderSpacing.Around = 4` scaled) that hosts user child controls and matches the parent panel's `EffectiveSurfaceColor`. |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Creates `Content`, sets `TabStop := True`, and configures internal child hosting. |
| `InsertControl` | `procedure InsertControl(AControl: TControl; Index: Integer); override;` | Keeps children on the expand panel at design time and redirects them to `Content` at runtime. |
| `SetBounds` | `procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;` | Locks `AHeight` to the collapsed header height while `Collapsed` is `True` (except during internal height updates or `.lfm` loading). |

## Events

Inherits mouse, click, resize, and bounds events from [`TModernPanel`](TModernPanel.md). Newly introduced events:

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired at runtime after `Collapsed` changes (suppressed during loading, designing, and destroying). |

## Usage Example

```pascal
var
  Section: TModernExpandPanel;
  Edit: TModernEdit;
begin
  Section := TModernExpandPanel.Create(Self);
  Section.Parent := Self;
  Section.Align := alTop;
  Section.Height := 160;
  Section.ThemeManager := ModernThemeManager1;
  Section.Caption := 'Advanced Options';
  Section.OnChange := @HandleSectionToggled;

  Edit := TModernEdit.Create(Self);
  Edit.Parent := Section; // Automatically redirected into Section.Content
  Edit.Align := alTop;
  Edit.BorderSpacing.Around := 8;
end;
```

## Design-Time and Notes

- **Child streaming and legacy form compatibility**: Children are stored under the expand panel in the `.lfm`. In the Designer they are direct children of the expand panel, and `Content` is kept unparented so it stays out of the Anchor Editor. At runtime the internal `Content` hosts the streamed children and `Loaded` remaps streamed parent anchors between `Self` and `Content`. A hidden `PanelRelativeChildren` property (via `DefineProperties`) lets forms saved with older content-relative child coordinates migrate seamlessly on load.
- **Initially collapsed forms**: If `Collapsed := True` is saved in `.lfm` with `ExpandedHeight = 0`, `Loaded` records the designed `Height` (scaled back to 96 PPI) as `ExpandedHeight` before applying the collapsed height.
- **Stacking multiple sections**: Combine several `alTop`-aligned `TModernExpandPanel` controls inside a [`TModernScrollBox`](TModernScrollBox.md) to build scrollable accordion panels.

## See Also

- [TModernGroupBox](TModernGroupBox.md)
- [TModernPanel](TModernPanel.md)
- [TModernScrollBox](TModernScrollBox.md)
- [ModernControls Component Index](README.md)
