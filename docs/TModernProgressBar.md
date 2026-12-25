# TModernProgressBar

A lightweight, theme-aware linear progress indicator supporting horizontal, vertical, reversed, and indeterminate marquee modes with optional formatted value captions.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernProgressBar` ([`ModernProgressBar.pas`](../ModernProgressBar.pas)) |
| **Palette** | `ModernControls Gauges` |
| **Inherits from** | `TGraphicControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales logical track thickness (`8px`), caption gap (`4px`), and `CornerRadius` via `Scale96ToForm`, and passes `GetCanvasScaleFactor` to `DrawModernProgressTrack` / `DrawModernRoundedRect` for anti-aliased high-DPI rendering. |

## Overview

- Renders a rounded track (`TrackColor`) and progress fill (`BarColor`) with smooth sub-pixel anti-aliasing via `DrawModernProgressTrack`.
- Supports four orientations: left-to-right (`mpoHorizontal`, mirroring automatically under RTL alignment), bottom-to-top (`mpoVertical`), top-to-bottom (`mpoTopToBottom`), and right-to-left (`mpoRightToLeft`).
- Supports `Indeterminate` mode using an internal 16 ms `TTimer` that sweeps a pill-shaped bar back and forth over a 1600 ms cycle (automatically paused at design time or when hidden).
- Supports semantic status tones via `Tone` (`TModernBadgeTone` from `ModernBadge`), overriding the fill color when set to anything other than `mbtNeutral`.
- Optionally displays a formatted caption (`ShowCaption`, `Layout`, `DisplayFormat`) either centered over the bar or placed beside the track (left/right for horizontal, top/bottom for vertical).
- Sets `AccessibleRole := larProgressIndicator`.
- Default size is `160 x 8` logical pixels; when `AutoSize` is `True`, sizes the cross-axis to fit the track thickness and caption text.

## Types and Enumerations

```pascal
type
  TModernProgressOrientation = (
    mpoHorizontal,  // Left-to-right (or right-to-left when BiDi RTL is active)
    mpoVertical,    // Bottom-to-top
    mpoTopToBottom, // Top-to-bottom
    mpoRightToLeft  // Explicit right-to-left
  );

  TModernProgressLayout = (
    mplLeft,   // Caption placed before the track (left horizontally, top vertically)
    mplCenter, // Caption overlaid centered on the track (hidden while Indeterminate)
    mplRight   // Caption placed after the track (right horizontally, bottom vertically)
  );
```

`Tone` uses `TModernBadgeTone` declared in `ModernBadge` (`mbtNeutral`, `mbtInfo`, `mbtSuccess`, `mbtWarning`, `mbtDanger`, `mbtAccent`).

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AutoSize` | `Boolean` | `False` | Adjusts the cross-axis dimension (`Height` for horizontal, `Width` for vertical) to fit the track and optional caption. |
| `BarColor` | `TColor` | `clHighlight` | Fill color of the progress bar when `ThemeManager` is `nil` and `Tone = mbtNeutral`. |
| `CornerRadius` | `Integer` | `4` | Logical corner radius of the track and fill in pixels (clamped to `>= 0` and half the smaller track dimension). |
| `DisplayFormat` | `string` | `''` | Optional `SysUtils.Format` string applied to `Position` (for example, `'%d%%'`). Empty displays `IntToStr(Position)`. Validated when assigned. |
| `Indeterminate` | `Boolean` | `False` | Enables animated marquee sweep mode for tasks with unknown duration. |
| `Layout` | `TModernProgressLayout` | `mplRight` | Placement of the caption relative to the track (`mplLeft`, `mplCenter`, or `mplRight`). |
| `Max` | `Integer` | `100` | Upper bound of the progress range. Keeps `Min <= Max` and clamps `Position` outside `.lfm` loading. |
| `Min` | `Integer` | `0` | Lower bound of the progress range. Keeps `Min <= Max` and clamps `Position` outside `.lfm` loading. |
| `Orientation` | `TModernProgressOrientation` | `mpoHorizontal` | Fill axis and direction of the bar. |
| `Position` | `Integer` | `0` | Current progress value, clamped to `[Min, Max]` outside `.lfm` loading. |
| `ShowCaption` | `Boolean` | `False` | Shows the formatted `Position` text according to `Layout`. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying `SelectionColor` (track), `EffectiveAccentColor` (bar), and `TextColor` (caption). |
| `Tone` | `TModernBadgeTone` | `mbtNeutral` | Semantic status tone; non-neutral values override `BarColor` / theme accent color using `ModernToneColor`. |
| `TrackColor` | `TColor` | `clBtnShadow` | Background color of the unfilled track when `ThemeManager` is `nil`. |

Standard LCL properties also published: `Align`, `Anchors`, `BiDiMode`, `BorderSpacing`, `Constraints`, `Font`, `Hint`, `ParentBiDiMode`, `ParentFont`, `ParentShowHint`, `ShowHint`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes defaults (`Min = 0`, `Max = 100`, `CornerRadius = 4`, `Layout = mplRight`) and internal animation timer. |
| `DrawModernProgressTrack` (unit routine) | `procedure DrawModernProgressTrack(Canvas: TCanvas; const Track: TRect; Radius, FillStart, FillLength: Integer; TrackInk, BarInk: TColor; CanvasScale: Double; Vertical, ReverseDirection: Boolean);` | Reusable low-level helper that paints a rounded progress track and filled segment (also used by other ModernControls such as `TModernStatusBar`). |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnClick` | `TNotifyEvent` | Standard LCL click event. |
| `OnDblClick` | `TNotifyEvent` | Standard LCL double-click event. |
| `OnContextPopup` | `TContextPopupEvent` | Fired when a context menu is requested. |
| `OnMouseDown` / `OnMouseMove` / `OnMouseUp` | `TMouseEvent` / `TMouseMoveEvent` | Standard LCL mouse input events. |
| `OnMouseEnter` / `OnMouseLeave` | `TNotifyEvent` | Fired when the pointer enters or leaves the control. |
| `OnMouseWheel` / `OnMouseWheelDown` / `OnMouseWheelUp` | `TMouseWheelEvent` / `TMouseWheelUpDownEvent` | Standard LCL mouse wheel events. |
| `OnResize` / `OnChangeBounds` | `TNotifyEvent` | Fired when the control dimensions change. |

## Usage Example

```pascal
uses
  ModernProgressBar, ModernBadge;

procedure TForm1.SetupProgressBar;
begin
  ModernProgressBar1.ThemeManager := ModernThemeManager1;
  ModernProgressBar1.Min := 0;
  ModernProgressBar1.Max := 100;
  ModernProgressBar1.Position := 65;
  ModernProgressBar1.Tone := mbtSuccess;
  ModernProgressBar1.ShowCaption := True;
  ModernProgressBar1.Layout := mplRight;
  ModernProgressBar1.DisplayFormat := '%d%%';
end;
```

## Design-Time and Notes

- `Min`, `Max`, and `Position` defer range clamping while `csLoading in ComponentState` and reconcile in `Loaded`, ensuring property order in `.lfm` files does not corrupt streamed values.
- Assigning an invalid format specifier to `DisplayFormat` raises an `EConvertError` immediately because the setter validates the format string against `Position`.
- When `Indeterminate = True` and `Layout = mplCenter`, the caption text is suppressed; when `Layout` is `mplLeft` or `mplRight`, space for the caption is still reserved.

## See Also

- [TModernProgressRing](TModernProgressRing.md)
- [TModernSegmentedGauge](TModernSegmentedGauge.md)
- [TModernStatusBar](TModernStatusBar.md)
- [ModernControls Component Index](README.md)
