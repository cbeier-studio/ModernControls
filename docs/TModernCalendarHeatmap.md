# TModernCalendarHeatmap

A GitHub-style calendar activity heatmap displaying daily values across weeks and months with customizable color schemes, discrete or continuous intensity scaling, keyboard navigation, and per-day tooltips.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernCalendarHeatmap` ([`ModernCalendarHeatmap.pas`](../ModernCalendarHeatmap.pas)) |
| **Palette** | `ModernControls Gauges` |
| **Inherits from** | `TCustomControl` -> `TWinControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `CellSize`, `CellSpacing`, `CornerRadius`, `Padding`, `BorderCornerRadius`, and borders via `Scale96ToForm` / `Scale96ToFont`, and caches super-sampled rounded cell tiles rasterized at `GetCanvasScaleFactor`. |

## Overview

- Displays a 7-day calendar grid over any civil date range (`MinDate`..`MaxDate`, defaulting to the rolling 1-year window ending today when both are `0`).
- Supports horizontal (weeks as columns, days as rows) and vertical (days as columns, weeks as rows) orientations, plus `ReverseWeeks`, `ReverseDays`, and RTL `BiDiMode`.
- Maps daily values into 5 intensity levels (`0` empty + `1..4` active) using either discrete levels (`mchsDiscrete`) or smooth color interpolation (`mchsContinuous`), across 6 built-in light/dark color schemes (`mchcGreen`, `mchcBlue`, `mchcOrange`, `mchcPurple`, `mchcRed`, `mchcAccent`) or custom level colors.
- Includes optional month labels (`ShowMonthLabels`), configurable weekday labels (`WeekdayLabels`), a `"Less [0][1][2][3][4] More"` legend (`ShowLegend`), and optional outer rounded frame (`ShowBorder`, `RoundedCorners`).
- Supports `FitToBounds` to automatically scale cell size to fit the available client area.
- Provides full mouse and keyboard interaction: hover highlight, click selection (`SelectedDate`, `OnSelectionChange`, `OnDayClick`), per-day hints (`ShowCellHints`, `OnDayHint`), and `Arrow`/`Home`/`End`/`Enter`/`Space` navigation.
- Stores sparse day entries sorted by civil day key for efficient lookups and supports `BeginUpdate`/`EndUpdate` for bulk loading.

## Types and Enumerations

```pascal
type
  TModernCalendarHeatmapOrientation = (mchoHorizontal, mchoVertical);

  TModernCalendarHeatmapColorScheme = (
    mchcGreen, mchcBlue, mchcOrange, mchcPurple, mchcRed, mchcAccent
  );

  TModernCalendarHeatmapScaleMode = (mchsDiscrete, mchsContinuous);

  TModernCalendarHeatmapWeekdayLabels = (mchwNone, mchwAlternate, mchwAll);

  TModernCalendarHeatmapDayEvent = procedure(Sender: TObject;
    ADate: TDateTime; AValue: Double) of object;

  TModernCalendarHeatmapDayHintEvent = procedure(Sender: TObject;
    ADate: TDateTime; AValue: Double; var HintText: string) of object;

  TModernCalendarHeatmapDayColorEvent = procedure(Sender: TObject;
    ADate: TDateTime; AValue: Double; ALevel: Integer;
    var CellColor: TColor) of object;

  TModernCalendarHeatmapEntry = record
    DayKey: Integer;
    Value: Double;
    Hint: string;
  end;
```

`FirstDayOfWeek` uses `TCalDayOfWeek` from the LCL `Calendar` unit (`dowSunday`..`dowSaturday`, `dowDefault`).

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AutoSize` | `Boolean` | `False` | Sizes the control to the preferred content bounds. |
| `BorderColor` | `TColor` | `clDefault` | Outer frame border color (`clDefault` uses theme divider or `clBtnShadow`). |
| `BorderCornerRadius` | `Integer` | `6` | Logical corner radius of the outer border (`0..32`). |
| `CellBorderColor` | `TColor` | `clNone` | Optional outline color drawn around every cell (`clNone` disables). |
| `CellSize` | `Integer` | `12` | Logical width and height of each day cell (`4..64`). |
| `CellSpacing` | `Integer` | `3` | Logical gap between cells (`0..32`). |
| `Color` | `TColor` | `clDefault` | Background surface color when `ParentColor = False`. |
| `ColorScheme` | `TModernCalendarHeatmapColorScheme` | `mchcGreen` | Built-in color ramp (`mchcAccent` derives levels from the theme accent color). |
| `CornerRadius` | `Integer` | `2` | Logical corner radius of each day cell (`0..32`). |
| `DateFormat` | `string` | `''` | Optional `FormatDateTime` mask for tooltips; empty uses `'mmm d, yyyy'`. |
| `DisplayFormat` | `string` | `''` | Optional `SysUtils.Format` string for `Double` values in tooltips; empty uses `FormatFloat('0.##', Value)`. |
| `EmptyColor` | `TColor` | `clDefault` | Custom color for level 0 (empty/zero) cells. |
| `FirstDayOfWeek` | `TCalDayOfWeek` | `dowSunday` | First day of each week row/column. |
| `FitToBounds` | `Boolean` | `False` | Automatically scales cell dimensions to fit within `ClientRect`. |
| `HoverBorderColor` | `TColor` | `clDefault` | Outline color for the hovered cell. |
| `LessCaption` | `string` | `'Less'` | Leading caption in the intensity legend. |
| `Level1Color` | `TColor` | `clDefault` | Custom override color for intensity level 1 (`clDefault` uses `ColorScheme`). |
| `Level2Color` | `TColor` | `clDefault` | Custom override color for intensity level 2 (`clDefault` uses `ColorScheme`). |
| `Level3Color` | `TColor` | `clDefault` | Custom override color for intensity level 3 (`clDefault` uses `ColorScheme`). |
| `Level4Color` | `TColor` | `clDefault` | Custom override color for intensity level 4 (`clDefault` uses `ColorScheme`). |
| `MaxDate` | `TDateTime` | `0` | End of displayed date range (`0` defaults to `Date`). |
| `MaxValue` | `Double` | `0.0` | Explicit maximum value for intensity scaling (`0.0` auto-scales to `MaxDataValue`). |
| `MinDate` | `TDateTime` | `0` | Start of displayed date range (`0` defaults to one year before `EffectiveMaxDate`). |
| `MoreCaption` | `string` | `'More'` | Trailing caption in the intensity legend. |
| `Orientation` | `TModernCalendarHeatmapOrientation` | `mchoHorizontal` | Grid direction: horizontal weeks or vertical weeks. |
| `Padding` | `Integer` | `8` | Logical inner padding around the heatmap content (`0..64`). |
| `ParentColor` | `Boolean` | `True` | Inherits parent surface color when `True`. |
| `ParentShowHint` | `Boolean` | `False` | Independent hint setting so day tooltips work immediately. |
| `ReverseDays` | `Boolean` | `False` | Reverses the visual order of days within each week. |
| `ReverseWeeks` | `Boolean` | `False` | Reverses the visual order of weeks. |
| `RoundedCorners` | `Boolean` | `True` | Applies `BorderCornerRadius` to the outer frame when `ShowBorder = True`. |
| `ScaleMode` | `TModernCalendarHeatmapScaleMode` | `mchsDiscrete` | Quantized 4-level ramp (`mchsDiscrete`) or smooth linear interpolation (`mchsContinuous`). |
| `SelectionBorderColor` | `TColor` | `clDefault` | Outline color for the selected day cell. |
| `ShowBorder` | `Boolean` | `False` | Draws an outer frame around the heatmap. |
| `ShowCellHints` | `Boolean` | `True` | Enables dynamic per-day tooltips on mouse hover. |
| `ShowFocusBorder` | `Boolean` | `True` | Highlights the focused cell (or control frame if no day is selected) when focused. |
| `ShowHint` | `Boolean` | `True` | Enables tooltips. |
| `ShowLegend` | `Boolean` | `True` | Displays the intensity swatch legend below the grid. |
| `ShowMonthLabels` | `Boolean` | `True` | Displays abbreviated month names along the week axis. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via `Tab`. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying surface, border, text, accent, and focus colors. |
| `WeekdayLabels` | `TModernCalendarHeatmapWeekdayLabels` | `mchwAlternate` | Controls weekday label visibility (`mchwNone`, `mchwAlternate`, or `mchwAll`). |

Standard LCL properties also published: `Align`, `Anchors`, `BiDiMode`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentBiDiMode`, `ParentFont`, `PopupMenu`, `TabOrder`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes default calendar heatmap layout, color scheme (`mchcGreen`), legend captions, hints, and default size (`840 × 160`). |
| `BeginUpdate` / `EndUpdate` | `procedure BeginUpdate; procedure EndUpdate;` | Batches value/property changes into a single layout/paint pass. |
| `SetYear` | `procedure SetYear(AYear: Integer);` | Sets `MinDate`..`MaxDate` to January 1 through December 31 of `AYear`. |
| `SetDateRange` | `procedure SetDateRange(AMinDate, AMaxDate: TDateTime);` | Sets both date bounds atomically (swapping if `AMinDate > AMaxDate`). |
| `ResetDateRange` | `procedure ResetDateRange;` | Resets `MinDate` and `MaxDate` to `0` (rolling 1-year window). |
| `SetValue` | `procedure SetValue(ADate: TDateTime; AValue: Double; const AHint: string = '');` | Sets a day's non-negative value and optional custom tooltip (`0` with empty hint removes the entry). |
| `AddValue` | `procedure AddValue(ADate: TDateTime; ADelta: Double = 1.0);` | Adds `ADelta` to a day's existing value (clamped to `>= 0`), preserving any custom hint. |
| `GetValue` | `function GetValue(ADate: TDateTime): Double;` | Returns the stored value for `ADate`, or `0.0` if absent. |
| `HasValue` | `function HasValue(ADate: TDateTime): Boolean;` | Returns `True` if an entry exists for `ADate`. |
| `RemoveValue` / `ClearValues` | `procedure RemoveValue(ADate: TDateTime); procedure ClearValues;` | Removes a single day entry or clears all stored data. |
| `SetLevelColors` / `ResetColors` | `procedure SetLevelColors(AEmpty, ALevel1, ALevel2, ALevel3, ALevel4: TColor); procedure ResetColors;` | Sets all five level colors in one batch or resets them to `clDefault`. |
| `DateAt` | `function DateAt(X, Y: Integer; out ADate: TDateTime): Boolean;` | Hit-tests client coordinates; returns `True` and sets `ADate` if over a valid day cell. |
| `DateRect` | `function DateRect(ADate: TDateTime): TRect;` | Returns the client bounding rectangle of `ADate` (empty rect if out of range). |
| `ValueLevel` | `function ValueLevel(AValue: Double): Integer;` | Maps a value to discrete intensity level `0..4`. |
| `EffectiveLevelColor` | `function EffectiveLevelColor(ALevel: Integer): TColor;` | Returns the resolved color for intensity level `0..4`. |
| `EffectiveDayColor` | `function EffectiveDayColor(ADate: TDateTime): TColor;` | Returns the final cell color for `ADate` including `ScaleMode` and `OnGetCellColor`. |
| `DayHintText` | `function DayHintText(ADate: TDateTime): string;` | Returns the custom or auto-formatted tooltip text for `ADate`. |
| `EffectiveMinDate` / `EffectiveMaxDate` | `property EffectiveMinDate: TDateTime; property EffectiveMaxDate: TDateTime;` | Resolved active date range boundaries. |
| `DayCount` / `WeekCount` / `DataCount` | `property DayCount, WeekCount, DataCount: Integer;` | Number of days in range, week columns/rows, and stored sparse entries. |
| `MaxDataValue` / `TotalDataValue` | `property MaxDataValue, TotalDataValue: Double;` | Maximum and sum of values within the effective date range. |
| `HotDate` | `property HotDate: TDateTime read GetHotDate;` | Currently hovered date, or `0` when none. |
| `SelectedDate` | `property SelectedDate: TDateTime read GetSelectedDate write SetSelectedDate;` | Currently selected date (`0` clears selection; non-zero is clamped to effective range). |
| `Values` | `property Values[ADate: TDateTime]: Double read GetValueProp write SetValueProp; default;` | Default indexed property for reading/writing daily values. |
| `Hints` | `property Hints[ADate: TDateTime]: string read GetHintProp write SetHintProp;` | Indexed property for reading/writing custom per-day tooltips. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnDayClick` | `TModernCalendarHeatmapDayEvent` | Fired when a day cell is clicked or activated with `Enter`/`Space`. |
| `OnDayHint` | `TModernCalendarHeatmapDayHintEvent` | Fired before showing a day's tooltip, allowing `HintText` customization. |
| `OnGetCellColor` | `TModernCalendarHeatmapDayColorEvent` | Fired when resolving each day cell's fill color, allowing per-day color overrides. |
| `OnSelectionChange` | `TNotifyEvent` | Fired when `SelectedDate` changes. |
| `OnClick` / `OnDblClick` / `OnContextPopup` | Standard LCL | Standard mouse click and context popup events. |
| `OnEnter` / `OnExit` / `OnKeyDown` / `OnKeyUp` | Standard LCL | Standard focus and keyboard events. |
| `OnMouseDown` / `OnMouseMove` / `OnMouseUp` / `OnMouseEnter` / `OnMouseLeave` / `OnMouseWheel*` | Standard LCL | Standard pointer events. |
| `OnResize` / `OnChangeBounds` | Standard LCL | Standard bounds change events. |

## Usage Example

```pascal
uses
  SysUtils, DateUtils, ModernCalendarHeatmap;

procedure TForm1.LoadActivityHeatmap;
var
  D: TDateTime;
begin
  ModernCalendarHeatmap1.BeginUpdate;
  try
    ModernCalendarHeatmap1.ThemeManager := ModernThemeManager1;
    ModernCalendarHeatmap1.SetYear(2026);
    ModernCalendarHeatmap1.ColorScheme := mchcGreen;
    ModernCalendarHeatmap1.DisplayFormat := '%.0f commits';
    ModernCalendarHeatmap1.ClearValues;
    D := EncodeDate(2026, 1, 1);
    while D <= EncodeDate(2026, 3, 31) do
    begin
      ModernCalendarHeatmap1[D] := Random(12);
      D := D + 1;
    end;
  finally
    ModernCalendarHeatmap1.EndUpdate;
  end;
end;
```

## Design-Time and Notes

- Civil dates outside `0001-01-01`..`9999-12-31` raise `Calendar.EInvalidDate`.
- Default control size is `840 x 160` logical pixels.
- Explicitly invokes `Application.ActivateHint` on `MouseMove` for responsive per-cell tooltips on macOS Cocoa.
- Keyboard navigation respects `Orientation`, `ReverseWeeks`, `ReverseDays`, and RTL alignment; `Home`/`End` jump to `EffectiveMinDate`/`EffectiveMaxDate`, and `Enter`/`Space` fires `OnDayClick`.

## See Also

- [TModernHeatmapBar](TModernHeatmapBar.md)
- [TModernSegmentedGauge](TModernSegmentedGauge.md)
- [ModernControls Component Index](README.md)
