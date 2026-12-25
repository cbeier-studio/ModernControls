# TModernSplitter

A theme-aware splitter control derived from the LCL `TSplitter` for dividing adjacent aligned or anchored panes with interactive dragging, hover feedback, a HiDPI-scaled central grip indicator, and optional `TModernThemeManager` integration.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernSplitter` ([`ModernSplitter.pas`](../ModernSplitter.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | `TSplitter` -> `TCustomSplitter` -> `TCustomControl` -> `TWinControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | Yes (`ThemeManager`: [`TModernThemeManager`](TModernThemeManager.md)) |
| **HiDPI** | Scales the central grip bar (`2 × GripLength` logical px at 96 DPI) and optional `Beveled` frame width (`1` logical px) using `Scale96ToForm` (or `Scale96ToScreen` when unparented), clamping to `ClientRect` |

## Overview

- **Full LCL `TSplitter` behavior:** Inherits pane resizing, alignment (`alLeft`, `alRight`, `alTop`, `alBottom`), anchor-based splitting (`ResizeAnchor`), snapping (`AutoSnap`, `MinSize`), drag preview modes (`ResizeStyle`), and cursor handling directly from `ExtCtrls.TSplitter`.
- **Orientation-aware grip bar:** Draws a centered solid grip bar oriented along the splitter axis — vertical (`2 × GripLength` logical px) when `ResizeAnchor in [akLeft, akRight]`, and horizontal (`GripLength × 2` logical px) when `ResizeAnchor in [akTop, akBottom]`. Set `GripLength := 0` or `GripColor := clNone` (without an active theme) to hide the grip.
- **Theme integration & local fallback:**
  - When linked to a `TModernThemeManager` with an active theme, paints the resting background with `SurfaceColor` and the grip with `EffectiveDividerColor`. On mouse hover (when `Enabled = True` at runtime), switches the background to `HoverColor` (unless `clNone`) and highlights the grip with `EffectiveAccentColor`.
  - When `ThemeManager` is `nil`, suspended (`ActiveTheme = ''`), or destroyed, automatically reverts to local properties: `Color` (falling back to `clBtnFace` when `clDefault`), `HoverColor` (`clNone` keeps the resting background), and `GripColor`.
- **Hover and disabled states:** Hover highlighting is suppressed when `Enabled = False` or at design time (`csDesigning in ComponentState`).
- **Custom painting escape hatch:** Assigning an `OnPaint` handler delegates directly to `inherited Paint`, replacing the default themed rendering.
- **Bevel support:** When `Beveled = True` and the control is at least 2×2 px, draws a DPI-scaled raised `Frame3d` border around the splitter before painting the grip.

## Published Properties

Inherits all published properties from `ExtCtrls.TSplitter` / `TCustomSplitter` (including `Align`, `Anchors`, `AutoSnap`, `Beveled`, `BorderSpacing`, `Color`, `Constraints`, `Cursor`, `Height`, `MinSize`, `ParentColor`, `ResizeAnchor`, `ResizeStyle`, `Visible`, and `Width`). Newly introduced or re-published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Enabled` | `Boolean` | `True` | Re-published from `TControl`. Disabling the splitter suppresses hover highlighting and user interaction. |
| `GripColor` | `TColor` | `clBtnShadow` | Color of the central grip bar when no `ThemeManager` theme is active. Set to `clNone` to hide the grip locally. |
| `GripLength` | `Integer` | `24` | Logical length (at 96 DPI) of the central grip bar along the splitter axis, clamped to `0..High(SmallInt)`. `0` hides the grip even when themed. |
| `HoverColor` | `TColor` | `clBtnHighlight` | Background fill color on mouse hover when no `ThemeManager` theme is active. Set to `clNone` to keep the resting background on hover. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional shared theme manager supplying `SurfaceColor`, `HoverColor`, `EffectiveDividerColor`, and `EffectiveAccentColor`. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes the splitter with `GripColor := clBtnShadow`, `GripLength := 24`, and `HoverColor := clBtnHighlight`. |

Inherits runtime properties and methods from `TSplitter` / `TCustomSplitter`, including `MoveSplitter(Offset: Integer)`, `GetSplitterPosition`, `SetSplitterPosition(NewPosition: Integer)`, `GetOtherResizeControl`, and `CheckNewSize`.

## Events

Inherits all `TSplitter` and LCL `TCustomControl` events:

| Event | Type | Description |
| --- | --- | --- |
| `OnCanResize` | `TCanResizeEvent` | Fired before resizing the adjacent control to constrain or reject the new size. |
| `OnMoved` | `TNotifyEvent` | Fired after the splitter finishes moving and resizing its target control. |
| `OnPaint` | `TNotifyEvent` | When assigned, overrides the default themed background and grip rendering via `inherited Paint`. |
| `OnMouseEnter` / `OnMouseLeave` | `TNotifyEvent` | Standard mouse enter/leave events (called before updating internal hover state). |
| `OnChangeBounds` / `OnResize` | `TNotifyEvent` | Standard LCL layout/bounds change notifications. |

## Usage Example

```pascal
uses
  Classes, Controls, ExtCtrls, ModernPanel, ModernSplitter, ModernThemeManager;

procedure TMainForm.BuildSplitLayout;
var
  LeftPane, RightPane: TModernPanel;
  Splitter: TModernSplitter;
begin
  LeftPane := TModernPanel.Create(Self);
  LeftPane.Parent := Self;
  LeftPane.Align := alLeft;
  LeftPane.Width := 220;
  LeftPane.ThemeManager := ModernThemeManager1;

  Splitter := TModernSplitter.Create(Self);
  Splitter.Parent := Self;
  Splitter.Align := alLeft;
  Splitter.Left := LeftPane.Width;
  Splitter.Width := 6;
  Splitter.MinSize := 120;
  Splitter.GripLength := 28;
  Splitter.ThemeManager := ModernThemeManager1;

  RightPane := TModernPanel.Create(Self);
  RightPane.Parent := Self;
  RightPane.Align := alClient;
  RightPane.ThemeManager := ModernThemeManager1;
end;
```

## Design-Time and Notes

- **Palette icon:** Registered on the **ModernControls Containers** palette tab with 24, 36, and 48 px HiDPI icons (`icons/modernsplitter_palette.res`).
- **Layout setup:** Place the splitter in the same container as the two panes it divides. For side-by-side panes, align the first pane and the splitter to `alLeft` (setting `Width` for the drag strip thickness) and the second pane to `alClient`. For top-and-bottom panes, align the first pane and the splitter to `alTop` (setting `Height` for the drag strip thickness) and the second pane to `alClient`.
- **Grip thickness:** The grip thickness perpendicular to the drag axis is fixed at `2` logical pixels (scaled by DPI and clamped to the available `ClientRect`).
- **Demo reference:** See the **Resizable pane** section on the **Containers** tab of `ModernControls/Demo/`.

## See Also

- [TModernPanel](TModernPanel.md)
- [TModernDivider](TModernDivider.md)
- [TModernScrollBox](TModernScrollBox.md)
- [TModernExpandPanel](TModernExpandPanel.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
