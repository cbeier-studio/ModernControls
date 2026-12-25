# TModernHeatmapBar

A compact horizontal or vertical strip of intensity-colored blocks for visualizing sequential metrics (such as hourly traffic, monthly totals, or KPI buckets) with optional labels, inside values, legend, keyboard navigation, and tooltips.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernHeatmapBar` ([`ModernHeatmapBar.pas`](../ModernHeatmapBar.pas)) |
| **Palette** | `ModernControls Gauges` |
| **Inherits from** | `TCustomControl` -> `TWinControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales block dimensions, spacing, radii, padding, and borders via `Scale96ToForm` / `Scale96ToFont`, and caches super-sampled rounded tiles rasterized at `GetCanvasScaleFactor`. |

## Overview

- Renders a linear sequence of rounded blocks (`Items` or `BlockCount`, defaulting to `12` blocks) arranged horizontally (`mhboHorizontal`) or vertically (`mhboVertical`), optionally reversed (`Reverse`) or stretched to fill available space (`StretchBlocks`).
- Supports the same 6 theme-aware light/dark color schemes (`mhbcGreen`, `mhbcBlue`, `mhbcOrange`, `mhbcPurple`, `mhbcRed`, `mhbcAccent`), discrete or continuous scaling (`ScaleMode`), custom level colors, per-item `Color` overrides, and `OnGetBlockColor`.
- Displays item labels outside (`mhlpAfter`, `mhlpBefore`) or inside (`mhlpInside`) each block (`ShowLabels`), and optionally renders formatted numeric values inside blocks (`ShowValues`) with automatic contrasting text color.
- Includes an optional `"Less [0..4] More"` legend (`ShowLegend`) and optional outer rounded border (`ShowBorder`, `RoundedCorners`).
- Supports hover highlighting (`HotIndex`), single-block selection (`SelectedIndex`, `OnSelectionChange`), click/Enter/Space activation (`OnBlockClick`), arrow/`Home`/`End` keyboard navigation, and per-block tooltips (`ShowBlockHints`, `OnBlockHint`).

## Types and Enumerations

```pascal
type
  TModernHeatmapBarOrientation = (mhboHorizontal, mhboVertical);

  TModernHeatmapBarLabelPosition = (mhlpAfter, mhlpBefore, mhlpInside);

  TModernHeatmapBarColorScheme = (
    mhbcGreen, mhbcBlue, mhbcOrange, mhbcPurple, mhbcRed, mhbcAccent
  );

  TModernHeatmapBarScaleMode = (mhbsDiscrete, mhbsContinuous);

  TModernHeatmapBarBlockEvent = procedure(Sender: TObject;
    Index: Integer; Item: TModernHeatmapBarItem) of object;

  TModernHeatmapBarBlockHintEvent = procedure(Sender: TObject;
    Index: Integer; Item: TModernHeatmapBarItem; var HintText: string) of object;

  TModernHeatmapBarBlockColorEvent = procedure(Sender: TObject;
    Index: Integer; AValue: Double; ALevel: Integer;
    var BlockColor: TColor) of object;
```

### `TModernHeatmapBarItem` (`TCollectionItem`)

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Caption` | `string` | `''` | Label for this block (shown according to `LabelPosition` and in default tooltips). |
| `Color` | `TColor` | `clDefault` | Explicit block fill override; `clDefault` uses the intensity color scale. |
| `Hint` | `string` | `''` | Custom tooltip text overriding the auto-generated hint for this block. |
| `Tag` | `PtrInt` | `0` | Application-defined integer/pointer tag. |
| `Value` | `Double` | `0.0` | Non-negative block value (`NaN`, infinity, and negative values are sanitized to `0`). |

### `TModernHeatmapBarItems` (`TOwnedCollection`)

- `function Add: TModernHeatmapBarItem;`
- `function AddBlock(const ACaption: string; AValue: Double; const AHint: string = ''; AColor: TColor = clDefault): TModernHeatmapBarItem;`
- `property Items[Index: Integer]: TModernHeatmapBarItem read GetItem write SetItem; default;`

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AutoSize` | `Boolean` | `False` | Sizes the control to the preferred content bounds. |
| `BlockBorderColor` | `TColor` | `clNone` | Optional outline color drawn around every block (`clNone` disables). |
| `BlockCount` | `Integer` | `12` | Number of blocks displayed. Matches `Items.Count` when `Items` is populated; stored only when `Items.Count = 0` and not `12`. |
| `BlockHeight` | `Integer` | `18` | Logical block height in pixels (`4..256`). |
| `BlockSpacing` | `Integer` | `3` | Logical gap between adjacent blocks (`0..32`). |
| `BlockWidth` | `Integer` | `18` | Logical block width in pixels (`4..256`). |
| `BorderColor` | `TColor` | `clDefault` | Outer frame border color when `ShowBorder = True`. |
| `BorderCornerRadius` | `Integer` | `6` | Logical corner radius of the outer border (`0..32`). |
| `Color` | `TColor` | `clDefault` | Background surface color when `ParentColor = False`. |
| `ColorScheme` | `TModernHeatmapBarColorScheme` | `mhbcGreen` | Built-in color ramp (`mhbcAccent` derives levels from the theme accent color). |
| `CornerRadius` | `Integer` | `3` | Logical corner radius of each block (`0..32`). |
| `DisplayFormat` | `string` | `''` | Optional `SysUtils.Format` string for `Double` values in block text and tooltips; empty uses `FormatFloat('0.##', Value)`. |
| `EmptyColor` | `TColor` | `clDefault` | Custom color for level 0 (empty/zero) blocks. |
| `HoverBorderColor` | `TColor` | `clDefault` | Outline color for the hovered block. |
| `Items` | `TModernHeatmapBarItems` | *(empty)* | Collection of block items holding captions, values, hints, colors, and tags. |
| `LabelPosition` | `TModernHeatmapBarLabelPosition` | `mhlpAfter` | Places labels after blocks (below/right), before blocks (above/left), or centered inside blocks. |
| `LessCaption` | `string` | `'Less'` | Leading caption in the legend. |
| `Level1Color` | `TColor` | `clDefault` | Custom override color for intensity level 1 (`clDefault` uses `ColorScheme`). |
| `Level2Color` | `TColor` | `clDefault` | Custom override color for intensity level 2 (`clDefault` uses `ColorScheme`). |
| `Level3Color` | `TColor` | `clDefault` | Custom override color for intensity level 3 (`clDefault` uses `ColorScheme`). |
| `Level4Color` | `TColor` | `clDefault` | Custom override color for intensity level 4 (`clDefault` uses `ColorScheme`). |
| `MaxValue` | `Double` | `0.0` | Explicit maximum value for intensity scaling (`0.0` auto-scales to `MaxDataValue`). |
| `MoreCaption` | `string` | `'More'` | Trailing caption in the legend. |
| `Orientation` | `TModernHeatmapBarOrientation` | `mhboHorizontal` | Arranges blocks horizontally or vertically. |
| `Padding` | `Integer` | `4` | Logical inner padding around the bar content (`0..64`). |
| `ParentColor` | `Boolean` | `True` | Inherits parent surface color when `True`. |
| `ParentShowHint` | `Boolean` | `False` | Independent hint setting so block tooltips work immediately. |
| `Reverse` | `Boolean` | `False` | Reverses the visual order of blocks. |
| `RoundedCorners` | `Boolean` | `True` | Applies `BorderCornerRadius` to the outer frame when `ShowBorder = True`. |
| `ScaleMode` | `TModernHeatmapBarScaleMode` | `mhbsDiscrete` | Quantized 4-level ramp (`mhbsDiscrete`) or smooth linear interpolation (`mhbsContinuous`). |
| `SelectedIndex` | `Integer` | `-1` | Index of the selected block (`-1` for none). |
| `SelectionBorderColor` | `TColor` | `clDefault` | Outline color for the selected block. |
| `ShowBlockHints` | `Boolean` | `True` | Enables dynamic per-block tooltips on hover. |
| `ShowBorder` | `Boolean` | `False` | Draws an outer frame around the control. |
| `ShowFocusBorder` | `Boolean` | `True` | Highlights the selected block (or control frame when `SelectedIndex = -1`) when focused. |
| `ShowHint` | `Boolean` | `True` | Enables tooltips. |
| `ShowLabels` | `Boolean` | `True` | Displays item captions when any item has a non-empty `Caption`. |
| `ShowLegend` | `Boolean` | `False` | Displays the 5-swatch intensity legend below the blocks. |
| `ShowValues` | `Boolean` | `False` | Draws formatted numeric values inside blocks (when not already showing an `mhlpInside` caption). |
| `StretchBlocks` | `Boolean` | `False` | Expands block sizes along the main axis to fill the available client area. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via `Tab`. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying surface, border, text, accent, and focus colors. |

Standard LCL properties also published: `Align`, `Anchors`, `BiDiMode`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentBiDiMode`, `ParentFont`, `PopupMenu`, `TabOrder`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes `Items`, default block count (`12`), geometry, color scheme (`mhbcGreen`), hints, and default size (`260 × 44`). |
| `Destroy` | `destructor Destroy; override;` | Frees `Items` and inherited resources. |
| `BeginUpdate` / `EndUpdate` | `procedure BeginUpdate; procedure EndUpdate;` | Batches collection and property updates into a single layout/paint pass. |
| `SetValues` | `procedure SetValues(const AValues: array of Double);` | Resizes `Items`/`BlockCount` to match `AValues` and assigns all block values in one batch. |
| `SetLabels` | `procedure SetLabels(const ALabels: array of string);` | Assigns block captions from `ALabels` (growing `Items` if needed). |
| `ClearValues` | `procedure ClearValues;` | Resets every existing item's `Value` to `0.0` while preserving items and captions. |
| `SetLevelColors` / `ResetColors` | `procedure SetLevelColors(AEmpty, ALevel1, ALevel2, ALevel3, ALevel4: TColor); procedure ResetColors;` | Sets all five level colors at once or resets them to `clDefault`. |
| `BlockAt` | `function BlockAt(X, Y: Integer): Integer;` | Hit-tests blocks and outside labels; returns block index or `-1`. |
| `BlockRect` | `function BlockRect(Index: Integer): TRect;` | Returns the client bounding rectangle of block `Index`. |
| `ValueLevel` | `function ValueLevel(AValue: Double): Integer;` | Maps a value to discrete intensity level `0..4`. |
| `EffectiveLevelColor` | `function EffectiveLevelColor(ALevel: Integer): TColor;` | Returns the resolved color for intensity level `0..4`. |
| `EffectiveBlockColor` | `function EffectiveBlockColor(Index: Integer): TColor;` | Returns the final fill color for block `Index` (accounting for item `Color`, `ScaleMode`, and `OnGetBlockColor`). |
| `BlockHintText` | `function BlockHintText(Index: Integer): string;` | Returns the custom or auto-formatted tooltip text for block `Index`. |
| `HotIndex` | `property HotIndex: Integer read FHotIndex;` | Currently hovered block index, or `-1`. |
| `MaxDataValue` / `TotalDataValue` | `property MaxDataValue, TotalDataValue: Double;` | Maximum and sum of all item values. |
| `Values` | `property Values[Index: Integer]: Double read GetValueProp write SetValueProp; default;` | Default indexed property for reading/writing block values (raises `ERangeError` if out of bounds). |
| `Labels` | `property Labels[Index: Integer]: string read GetLabelProp write SetLabelProp;` | Indexed property for reading/writing block captions. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnBlockClick` | `TModernHeatmapBarBlockEvent` | Fired when a block is clicked or activated with `Enter`/`Space`. `Item` may be `nil` if `Items` has not been materialized yet. |
| `OnBlockHint` | `TModernHeatmapBarBlockHintEvent` | Fired before showing a block tooltip, allowing `HintText` customization. |
| `OnGetBlockColor` | `TModernHeatmapBarBlockColorEvent` | Fired when resolving each block's fill color, allowing per-block overrides. |
| `OnSelectionChange` | `TNotifyEvent` | Fired when `SelectedIndex` changes. |
| `OnClick` / `OnDblClick` / `OnContextPopup` | Standard LCL | Standard click and context popup events. |
| `OnEnter` / `OnExit` / `OnKeyDown` / `OnKeyUp` | Standard LCL | Standard focus and keyboard events. |
| `OnMouseDown` / `OnMouseMove` / `OnMouseUp` / `OnMouseEnter` / `OnMouseLeave` / `OnMouseWheel*` | Standard LCL | Standard pointer events. |
| `OnResize` / `OnChangeBounds` | Standard LCL | Standard bounds change events. |

## Usage Example

```pascal
uses
  ModernHeatmapBar;

procedure TForm1.SetupMonthlyHeatmap;
begin
  ModernHeatmapBar1.BeginUpdate;
  try
    ModernHeatmapBar1.ThemeManager := ModernThemeManager1;
    ModernHeatmapBar1.ColorScheme := mhbcBlue;
    ModernHeatmapBar1.StretchBlocks := True;
    ModernHeatmapBar1.ShowValues := True;
    ModernHeatmapBar1.SetLabels(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']);
    ModernHeatmapBar1.SetValues([12, 28, 19, 45, 33, 52]);
  finally
    ModernHeatmapBar1.EndUpdate;
  end;
end;
```

## Design-Time and Notes

- Default control size is `260 x 44` logical pixels.
- When `LabelPosition = mhlpInside` and a block has a non-empty `Caption`, the caption takes precedence over `ShowValues` inside the block.
- Explicitly invokes `Application.ActivateHint` on `MouseMove` for responsive per-block tooltips on macOS Cocoa.
- Keyboard navigation uses `Left`/`Right` in horizontal mode and `Up`/`Down` in vertical mode (respecting `Reverse` and RTL), plus `Home`/`End` and `Enter`/`Space`.

## See Also

- [TModernCalendarHeatmap](TModernCalendarHeatmap.md)
- [TModernSegmentedGauge](TModernSegmentedGauge.md)
- [ModernControls Component Index](README.md)
