# TModernSegmentedGauge

A horizontal multi-segment storage or breakdown gauge bar with an automatic wrapping legend, hover highlighting, interactive segment clicks, and customizable per-segment tooltips.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernSegmentedGauge` ([`ModernSegmentedGauge.pas`](../ModernSegmentedGauge.pas)) |
| **Palette** | `ModernControls Gauges` |
| **Inherits from** | `TGraphicControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `BarHeight`, `CornerRadius`, `SegmentSpacing`, and legend metrics via `Scale96ToForm`, and rasterizes anti-aliased rounded corners and legend dots using `GetCanvasScaleFactor`. |

## Overview

- Displays multiple proportional segments (`Segments`) inside a single rounded bar, with any unused capacity rendered in `TrackColor` (or `ThemeManager`'s `EffectiveButtonColor`).
- Automatically assigns distinct colors from a built-in 10-color palette (readable on both Light and Dark themes) whenever a segment leaves `Color = clDefault`.
- Supports an auto-wrapping legend below the bar (`ShowLegend`), with colored dots and segment captions; when `AutoSize = True`, recalculates preferred height automatically as width changes.
- Supports hover highlighting across both bar segments and their matching legend items (`HotSegmentIndex`), firing `OnSegmentClick` on left-click release over the same segment.
- Generates automatic tooltips (`Caption: Value (Pct%)`) on hover (`ShowSegmentHints = True`), customizable per segment via `TModernGaugeSegment.Hint` or `OnSegmentHint`.
- Optionally displays remaining free capacity text inside the unfilled portion of the bar (`ShowRemainingCaption`, `RemainingCaption`).
- Supports `BiDiMode` right-to-left mirroring and batch updates via `BeginUpdate`/`EndUpdate`.

## Types and Enumerations

```pascal
type
  TModernGaugeSegmentEvent = procedure(Sender: TObject;
    Segment: TModernGaugeSegment) of object;

  TModernGaugeSegmentHintEvent = procedure(Sender: TObject;
    Segment: TModernGaugeSegment; var HintText: string) of object;
```

### `TModernGaugeSegment` (`TCollectionItem`)

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Caption` | `string` | `''` | Segment label shown in the legend and default tooltip. |
| `Color` | `TColor` | `clDefault` | Explicit segment fill color; `clDefault` picks from the 10-color built-in palette by index. |
| `Hint` | `string` | `''` | Custom tooltip text overriding the auto-generated hint for this segment. |
| `ShowInLegend` | `Boolean` | `True` | Controls whether this segment appears in the legend (requires non-empty `Caption`). |
| `Value` | `Double` | `0.0` | Non-negative segment magnitude (`NaN`, infinity, and negative values are sanitized to `0`). |

### `TModernGaugeSegments` (`TOwnedCollection`)

- `function Add: TModernGaugeSegment;`
- `function AddSegment(const ACaption: string; AValue: Double; AColor: TColor = clDefault; const AHint: string = ''): TModernGaugeSegment;`
- `property Items[Index: Integer]: TModernGaugeSegment read GetItem write SetItem; default;`

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AutoSize` | `Boolean` | `False` | Adjusts control height to fit the bar and wrapped legend rows. |
| `BarHeight` | `Integer` | `20` | Logical bar height in pixels when `ShowLegend = True` (when `ShowLegend = False`, the bar fills `ClientHeight`). Clamped to `>= 1`. |
| `CornerRadius` | `Integer` | `4` | Logical corner radius of the outer bar ends (clamped to `>= 0`). |
| `DisplayFormat` | `string` | `''` | Optional `SysUtils.Format` string for formatting `Double` values (e.g. `'%.1f GB'`). Empty uses `FormatFloat('0.##', Value)`. |
| `Max` | `Double` | `100.0` | Total bar capacity. If `0`, scales to `TotalValue`; if `TotalValue > Max`, scales dynamically to `TotalValue`. |
| `ParentShowHint` | `Boolean` | `False` | Independent hint setting so segment tooltips work out of the box. |
| `RemainingCaption` | `string` | `''` | Custom text shown inside the unfilled track when `ShowRemainingCaption = True`. Empty formats `RemainingValue`. |
| `Segments` | `TModernGaugeSegments` | *(empty)* | Collection of gauge segments. |
| `SegmentSpacing` | `Integer` | `1` | Logical pixel gap between adjacent segments (clamped to `>= 0`). Automatically collapses to `0` if segments would otherwise overflow. |
| `ShowHint` | `Boolean` | `True` | Enables tooltip display. |
| `ShowLegend` | `Boolean` | `True` | Displays the wrapping legend beneath the bar. |
| `ShowRemainingCaption` | `Boolean` | `False` | Draws `RemainingCaption` (or formatted `RemainingValue`) centered in the remaining unfilled track if space permits. |
| `ShowSegmentHints` | `Boolean` | `True` | Enables dynamic per-segment tooltips on hover over bar segments or legend items. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying track color and legend text colors. |
| `TrackColor` | `TColor` | `clBtnShadow` | Color of the remaining/unfilled bar region when `ThemeManager` is `nil`. |

Standard LCL properties also published: `Align`, `Anchors`, `BiDiMode`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentBiDiMode`, `ParentFont`, `PopupMenu`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `BeginUpdate` / `EndUpdate` | `procedure BeginUpdate; procedure EndUpdate;` | Batches multiple property or `Segments` edits to avoid intermediate layouts and repaints. |
| `EffectiveSegmentColor` | `function EffectiveSegmentColor(Index: Integer): TColor;` | Returns the resolved display color for segment `Index` (or `clNone` if out of range). |
| `HotSegmentIndex` | `property HotSegmentIndex: Integer read FHotIndex;` | Index of the currently hovered segment (bar or legend), or `-1` if none. |
| `LegendSegmentAt` | `function LegendSegmentAt(X, Y: Integer): Integer;` | Hit-tests legend items only; returns segment index or `-1`. |
| `RemainingValue` | `property RemainingValue: Double read GetRemainingValue;` | Unfilled capacity (`Max(0, EffectiveMax - TotalValue)`). |
| `SegmentAt` | `function SegmentAt(X, Y: Integer): Integer;` | Hit-tests bar segments only; returns segment index or `-1`. |
| `SegmentHintText` | `function SegmentHintText(Index: Integer): string;` | Returns the default or custom tooltip text for segment `Index`. |
| `TotalValue` | `property TotalValue: Double read GetTotalValue;` | Sum of all `Segments[i].Value`. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnSegmentClick` | `TModernGaugeSegmentEvent` | Fired when the user clicks a segment in the bar or its matching legend item. |
| `OnSegmentHint` | `TModernGaugeSegmentHintEvent` | Fired before showing a segment tooltip, allowing `HintText` customization. |
| `OnClick` / `OnDblClick` | `TNotifyEvent` | Standard LCL click events. |
| `OnContextPopup` | `TContextPopupEvent` | Standard LCL context menu event. |
| `OnMouseDown` / `OnMouseMove` / `OnMouseUp` | `TMouseEvent` / `TMouseMoveEvent` | Standard LCL mouse input events. |
| `OnMouseEnter` / `OnMouseLeave` | `TNotifyEvent` | Standard LCL hover enter/leave events. |
| `OnMouseWheel` / `OnMouseWheelDown` / `OnMouseWheelUp` | `TMouseWheelEvent` / `TMouseWheelUpDownEvent` | Standard LCL mouse wheel events. |
| `OnResize` / `OnChangeBounds` | `TNotifyEvent` | Standard LCL bounds change events. |

## Usage Example

```pascal
uses
  ModernSegmentedGauge;

procedure TForm1.SetupStorageGauge;
begin
  ModernSegmentedGauge1.BeginUpdate;
  try
    ModernSegmentedGauge1.ThemeManager := ModernThemeManager1;
    ModernSegmentedGauge1.Max := 512;
    ModernSegmentedGauge1.DisplayFormat := '%.1f GB';
    ModernSegmentedGauge1.ShowRemainingCaption := True;
    ModernSegmentedGauge1.Segments.Clear;
    ModernSegmentedGauge1.Segments.AddSegment('Apps', 142.5);
    ModernSegmentedGauge1.Segments.AddSegment('Photos', 98.0);
    ModernSegmentedGauge1.Segments.AddSegment('Documents', 64.2);
  finally
    ModernSegmentedGauge1.EndUpdate;
  end;
end;
```

## Design-Time and Notes

- Explicitly calls `Application.ActivateHint` on `MouseMove` so per-segment hints update smoothly on the macOS Cocoa widgetset as well as Win32/GTK/Qt.
- Corner anti-aliasing composites rounded bar ends with alpha transparency so the gauge blends cleanly over any parent surface color.
- Default control size is `320 x 44` logical pixels.

## See Also

- [TModernProgressBar](TModernProgressBar.md)
- [TModernHeatmapBar](TModernHeatmapBar.md)
- [ModernControls Component Index](README.md)
