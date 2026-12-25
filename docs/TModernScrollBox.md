# TModernScrollBox

A scrollable container with rounded corners, themed borders, and custom-rendered `TModernScrollBar` controls in place of native scrollbars. Use `TModernScrollBox` whenever you need a themed scrolling viewport that clips child controls cleanly inside rounded corners.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernScrollBox` ([`ModernScrollBox.pas`](../ModernScrollBox.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `CornerRadius`, `Border.Width`, corner viewport inset, and scrollbar thickness (`Scale96ToFont(17)`); draws rounded border/surface using `GetCanvasScaleFactor`. |

## Overview

- Replaces native OS scrollbars with themed horizontal and vertical `TModernScrollBar` instances positioned along the inner edges of the control (leaving corner radii clear) while hiding native scrollbars.
- At runtime, hosts child controls inside an internal `Content` (`TModernScrollBoxViewport`) subcomponent inset from the rounded border (`Ceil(Radius * (1 - 1 / Sqrt(2))) + BorderInset`), ensuring scrolled children never bleed across rounded corners or behind the custom scrollbars.
- Supports automatic scroll range calculation (`AutoScroll = True`) that distinguishes fixed-width children from stretchable/right-anchored children (`alTop`, `alBottom`, `alClient`, or `akLeft` + `akRight` anchored to the host) so shrinking the window does not lock in a stale horizontal range.
- Handles vertical and horizontal mouse wheel scrolling (`DoMouseWheel`, `DoMouseWheelHorz`) as well as `LM_HSCROLL` / `LM_VSCROLL` messages and `ScrollInView`.
- Uses `Palette.CanvasColor` as the background fill and `Palette.EffectiveDividerColor` as the default border color when bound to a `TModernThemeManager`, propagating `ThemeManager` to both internal `TModernScrollBar` controls.
- Default size is `150 × 150` logical pixels.

## Types and Enumerations

Defined in `ModernScrollBox.pas`:

- `TModernScrollBoxBorder = class(TPen)` — Border pen subclass backing `Border` with `Color` defaulting to `clDefault`.
- `TModernScrollBoxViewport = class(TCustomControl)` — The internal viewport class exposed through the `Content` property; overrides `AlignControls`, `GetLogicalClientRect`, and mouse wheel routing.
- `TModernScrollBoxScrollBar = class(TControlScrollBar)` — Custom `TControlScrollBar` adapter backing `HorzScrollBar` and `VertScrollBar` without allocating native scrollbar handles.
- Standalone helper functions exported for child controls nested inside a `TModernScrollBox`:
  - `function RouteModernChildMouseWheel(Control: TControl; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; Handled: Boolean): Boolean;` — Bubbles unhandled mouse wheel events up to enclosing `TModernScrollBox` ancestors.
  - `function ModernMouseWheelAlreadyHandled: Boolean;` (`{$IFDEF LCLCocoa}` only) — Prevents Cocoa from double-scrolling when an event was already handled by a child control.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AutoScroll` | `Boolean` | `True` | Automatically computes horizontal and vertical scrollbar ranges from visible child bounds. Setting `HorzScrollBar.Range` or `VertScrollBar.Range` manually at runtime sets `AutoScroll` to `False`. |
| `Border` | `TPen` (`TModernScrollBoxBorder`) | `Color = clDefault`, `Style = psSolid`, `Width = 1` | Outer frame border pen. `clDefault` resolves to `Theme.EffectiveDividerColor` when themed, or `clBtnShadow`. Solid pens use antialiased rounded drawing; non-solid styles (`psDash`, `psDot`, etc.) draw via `Canvas.RoundRect`/`Canvas.Rectangle`. |
| `BorderColor` | `TColor` | `clDefault` (`stored False`) | Convenience alias for `Border.Color`. Not streamed separately because `Border` persists the pen settings. |
| `ChildSizing` | `TControlChildSizing` | Inherited | Delegates to `Content.ChildSizing` at runtime and to the scroll box itself at design time. |
| `Color` | `TColor` | `nodefault` | Background color used when no `ThemeManager` is active. |
| `CornerRadius` | `Integer` | `12` | Corner radius in logical pixels (at 96 PPI), clamped to `>= 0`. |
| `HorzScrollBar` | `TControlScrollBar` | Auto-created | Horizontal scrollbar metrics (`Position`, `Range`, `Page`, `Increment`, `Visible`). |
| `ParentBackground` | `Boolean` | `True` | Enables parent background compositing around rounded corners. |
| `RoundedCorners` | `Boolean` | `True` | Rounds the outer border/fill and insets the rectangular `Content` viewport inside the corner arcs. |
| `ShowBorder` | `Boolean` | `True` | Shows or hides the outer `Border` stroke (effective border width is `0` when `False`, `Border.Style = psClear`, or `Border.Color = clNone`). |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying background, border, and scrollbar colors. |
| `VertScrollBar` | `TControlScrollBar` | Auto-created | Vertical scrollbar metrics (`Position`, `Range`, `Page`, `Increment`, `Visible`). |

Standard LCL properties are also published: `Align`, `Anchors`, `AutoSize`, `BiDiMode`, `BorderSpacing`, `ClientHeight`, `ClientWidth`, `Constraints`, `DockSite`, `DragCursor`, `DragKind`, `DragMode`, `Enabled`, `Font`, `ParentBiDiMode`, `ParentColor`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `TabOrder`, `TabStop`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Content` | `property Content: TModernScrollBoxViewport read FViewport;` | Internal viewport subcomponent (`Name = 'Content'`) that hosts and clips child controls at runtime. |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes scrollbars, `Content` viewport, `Border` pen, and default appearance (`AutoScroll := True`, `ShowBorder := True`, `RoundedCorners := True`, `CornerRadius := 12`). |
| `Destroy` | `destructor Destroy; override;` | Frees internal scrollbars, viewport, scrollbar adapters, and `Border` pen. |
| `EffectiveBackgroundColor` | `function EffectiveBackgroundColor: TColor; virtual;` | Returns `Palette.CanvasColor` when themed, or the resolved control/parent RGB color otherwise. |
| `EraseBackground` | `procedure EraseBackground(DC: HDC); override;` | Fills background using the effective themed color (or defers to Cocoa alpha clearing when `RoundedCorners` is active). |
| `InsertControl` | `procedure InsertControl(AControl: TControl; Index: Integer); override;` | Redirects added child controls into `Content` at runtime (and into `Self` at design time). |
| `Invalidate` | `procedure Invalidate; override;` | Synchronizes `Content.Color` and `Brush.Color` with `EffectiveBackgroundColor` and invalidates descendant controls when background changes. |
| `ScrollBy` | `procedure ScrollBy(DeltaX, DeltaY: Integer); override;` | Scrolls the viewport (or `Self` at design time) by `(DeltaX, DeltaY)` pixels and refreshes scrollbars. |
| `ScrollInView` | `procedure ScrollInView(AControl: TControl);` | Adjusts `HorzScrollBar.Position` and `VertScrollBar.Position` to bring a descendant `AControl` into the visible viewport. |
| `SetBounds` | `procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;` | Updates control bounds and recalculates scrollbar visibility and layout. |
| `UpdateScrollBars` | `procedure UpdateScrollBars;` | Recomputes content extent, viewport bounds, scrollbar visibility, range/page/change parameters, and positions the `TModernScrollBar` controls. |

## Events

Standard LCL events are published: `OnChangeBounds`, `OnClick`, `OnConstrainedResize`, `OnContextPopup`, `OnDblClick`, `OnDockDrop`, `OnDockOver`, `OnDragDrop`, `OnDragOver`, `OnEndDock`, `OnEndDrag`, `OnEnter`, `OnExit`, `OnGetSiteInfo`, `OnMouseDown`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseMove`, `OnMouseUp`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnMouseWheelHorz`, `OnMouseWheelLeft`, `OnMouseWheelRight`, `OnPaint`, `OnResize`, `OnStartDock`, `OnStartDrag`, `OnUnDock`.

## Usage Example

```pascal
var
  ScrollBox: TModernScrollBox;
  Panel: TModernPanel;
  I: Integer;
begin
  ScrollBox := TModernScrollBox.Create(Self);
  ScrollBox.Parent := Self;
  ScrollBox.Align := alClient;
  ScrollBox.ThemeManager := ModernThemeManager1;
  ScrollBox.CornerRadius := 10;

  for I := 0 to 9 do
  begin
    Panel := TModernPanel.Create(Self);
    Panel.Parent := ScrollBox; // Redirected into ScrollBox.Content at runtime
    Panel.Align := alTop;
    Panel.Height := 80;
    Panel.BorderSpacing.Around := 8;
    Panel.ThemeManager := ModernThemeManager1;
  end;
  ScrollBox.UpdateScrollBars;
end;
```

## Design-Time and Notes

- **Designer vs. runtime child hosting and anchor remapping**: At design time (`csDesigning in ComponentState`), child controls are parented directly to `TModernScrollBox` so the Lazarus Form Designer can select, move, and anchor them naturally. At runtime, `ChildHost` switches to `Content` (`TModernScrollBoxViewport`). Inside `Loaded`, any child `AnchorSide[*].Control` referencing `Self` (at runtime) or `Content` (at design time) is automatically remapped to the active `ChildHost`, preserving form-designer anchors seamlessly.
- **Scrollbar parenting and Designer visibility**: The two internal `TModernScrollBar` controls are marked as subcomponents (`SetSubComponent(True)`), parented to `Self.Parent` (siblings of the scroll box), and positioned inside the scroll box's border rect so they float cleanly without interfering with `Content`'s scrolling child coordinates. They appear automatically whenever `Visible` is `True`, the corresponding `HorzScrollBar`/`VertScrollBar.Visible` is `True`, and content overflows the viewport — both at runtime and in the Form Designer.
- **Legacy `BorderStyle` compatibility**: `Border` replaces the inherited `BorderStyle` property. `DefineProperties` registers a read-only `BorderStyle` reader so existing `.lfm` files that serialized `BorderStyle` continue to load without errors.
- **Cocoa (macOS)**: Uses `PrepareModernAlphaWindow` and `ClearModernAlphaWindow` when `RoundedCorners` is `True` for crisp rounded corners, and tracks `NSEvent` timestamps via `ModernMouseWheelAlreadyHandled` to prevent duplicate wheel propagation through nested views.

## See Also

- [TModernPanel](TModernPanel.md)
- [TModernExpandPanel](TModernExpandPanel.md)
- [TModernScrollBar](TModernScrollBar.md)
- [ModernControls Component Index](README.md)
