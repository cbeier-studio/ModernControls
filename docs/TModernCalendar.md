# TModernCalendar

A custom-painted calendar control supporting single-date and date-range selection, month/year/decade drill-down views, disabled dates and weekdays, `MinDate`/`MaxDate` constraints, and full theme integration. Use `TModernCalendar` as a standalone inline date picker or range selector.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernCalendar` ([`ModernCalendar.pas`](../ModernCalendar.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | `TCustomControl` |
| **Theme support** | Yes (`ThemeManager` via `TModernControlTheme`) |
| **HiDPI** | Scales border width, corner radii, selection insets, range band spacing, and navigation chevron strokes with `Scale96ToFont`, and passes `GetCanvasScaleFactor` to vector drawing helpers |

## Overview

- **Month, year, and decade views**: Displays a standard monthly calendar grid with optional heading, day names, week numbers, and today highlight (`DisplaySettings`). Clicking the header title (or pressing `F4` / calling `SelectMonthYear`) drills out to month and year selection grids; `ShowMonth` returns to the month grid.
- **Single and range selection modes**: In `mcsmSingle`, selects a single civil date. In `mcsmRange`, supports two-click range selection with live hover preview, `Shift+Arrow` range extension, `Escape` to cancel an in-progress selection, and optional `MaxRangeDays` cap.
- **Availability constraints**: Enforces inclusive `MinDate`/`MaxDate` bounds, individual `DisabledDates` (parsed as ISO `yyyy-mm-dd` or regional short date), and recurring `DisabledWeekDays`. Keyboard navigation automatically skips disabled days.
- **Keyboard navigation**: `Left`/`Right` move by day, `Up`/`Down` move by week, `PageUp`/`PageDown` move by month, `F4` opens the month/year picker, and `Enter`/`Space` confirms selection (firing `OnSelect`).
- **Customizable visuals**: Supports rounded frame and selection shapes (`RoundedCorners`, `SelectionRoundedCorners`), optional border (`BorderVisible`, `Border`), and per-part color properties that gracefully blend with `ThemeManager`.

## Types and Enumerations

- `TModernCalendarSelectionMode = (mcsmSingle, mcsmRange)` — Selects single-date vs. start/end date-range selection.
- `TModernCalendarWeekDay = (mcwdSunday, mcwdMonday, mcwdTuesday, mcwdWednesday, mcwdThursday, mcwdFriday, mcwdSaturday)` — Day-of-week enum.
- `TModernCalendarWeekDays = set of TModernCalendarWeekDay` — Set of weekdays to disable.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager providing palette colors. |
| `DateTime` | `TDateTime` | *(today, stored only if explicitly set)* | Active civil date (time portion is truncated). Supported range: `0001-01-01` to `9999-12-31`. |
| `MinDate` | `TDateTime` | `0` | Optional inclusive minimum selectable date (`0` disables lower bound). |
| `MaxDate` | `TDateTime` | `0` | Optional inclusive maximum selectable date (`0` disables upper bound). |
| `DisabledDates` | `TStrings` | *(empty)* | List of non-selectable dates; prefers ISO `yyyy-mm-dd` and falls back to locale short date format. |
| `DisabledWeekDays` | `TModernCalendarWeekDays` | `[]` | Recurring weekdays blocked from selection. |
| `SelectionMode` | `TModernCalendarSelectionMode` | `mcsmSingle` | Switches between single-date (`mcsmSingle`) and date-range (`mcsmRange`) selection. |
| `MaxRangeDays` | `Integer` | `0` | Maximum inclusive number of days allowed in a range (`0` = unlimited). |
| `RangeStart` | `TDateTime` | `0` *(stored when `HasRange`)* | Inclusive start date of the selected range in `mcsmRange` mode. |
| `RangeEnd` | `TDateTime` | `0` *(stored when `HasRange`)* | Inclusive end date of the selected range in `mcsmRange` mode. |
| `DisplaySettings` | `TDisplaySettings` | `DefaultDisplaySettings` | LCL `Calendar` flags controlling heading, day names, week numbers, today highlight, etc. |
| `FirstDayOfWeek` | `TCalDayOfWeek` | `dowDefault` | First column weekday (`dowDefault` starts weeks on Sunday). |
| `Border` | `TPen` | `clBtnShadow`, width `1` | Pen used to paint the outer border when `BorderVisible = True`. |
| `BorderVisible` | `Boolean` | `False` | Shows or hides the outer frame border. |
| `RoundedCorners` | `Boolean` | `True` | Draws the calendar frame with rounded corners. |
| `SelectionRoundedCorners` | `Boolean` | `True` | Draws selected day cells and range caps with rounded corners. |
| `Color` | `TColor` | `clWindow` | Calendar background color when unthemed. |
| `ParentColor` | `Boolean` | `False` | Inherits parent background color when `True`. |
| `HeaderColor` | `TColor` | `clBtnFace` | Header bar fill color when unthemed. |
| `HeaderTextColor` | `TColor` | `clDefault` | Header title and chevron color. |
| `DayNamesTextColor` | `TColor` | `clDefault` | Weekday header row text color. |
| `WeekNumbersTextColor` | `TColor` | `clDefault` | Week number column text color. |
| `SelectionColor` | `TColor` | `clHighlight` | Fill color of the selected date (and range endpoints). |
| `SelectionTextColor` | `TColor` | `clHighlightText` | Text color of the selected date. |
| `TodayColor` | `TColor` | `clHighlight` | Indicator color for today's date. |
| `AdjacentMonthTextColor` | `TColor` | `clGrayText` | Text color for leading/trailing days from neighboring months. |
| `RangeColor` | `TColor` | `clDefault` | Fill color for intermediate days inside a selected range (`clDefault` derives a soft blend of `SelectionColor`). |
| `DisabledDateTextColor` | `TColor` | `clDefault` | Text color for disabled dates. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via Tab navigation. |

Standard LCL properties are also published: `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `ParentFont`, `TabOrder`, and `Visible`. Default initial size is `280 × 256`.

## Public Properties and Methods

- `property Date: string` — Gets or sets `DateTime` formatted/parsed as text.
- `property HasRange: Boolean` *(read-only)* — `True` when a valid date range is currently selected.
- `property SelectingRange: Boolean` *(read-only)* — `True` after the user picks a range anchor and before completing or canceling the end date.
- `property RangeDays: Integer` *(read-only)* — Inclusive day count of the current range (`0` if `not HasRange`).
- `procedure SelectMonthYear` — Switches from month grid to the year/month drill-down picker.
- `procedure ShowMonth` — Returns from the month/year picker to the month grid.
- `procedure AddDisabledDate(AValue: TDateTime)` — Adds a date (formatted as ISO `yyyy-mm-dd`) to `DisabledDates`.
- `procedure RemoveDisabledDate(AValue: TDateTime)` — Removes a matching date from `DisabledDates`.
- `procedure ClearDisabledDates` — Clears all entries from `DisabledDates`.
- `function IsDateDisabled(AValue: TDateTime): Boolean` — Returns `True` if `AValue` is `NaN`/infinite, outside `0001-01-01..9999-12-31`, outside `MinDate..MaxDate`, or excluded by `DisabledDates` or `DisabledWeekDays`.
- `function IsDateSelectable(AValue: TDateTime): Boolean` — Returns `not IsDateDisabled(AValue)`.
- `procedure SetRange(AStartDate, AEndDate: TDateTime)` — Sets a date range (swapping inverted bounds automatically; raises `Calendar.EInvalidDate` if outside civil range, disabled, or exceeding `MaxRangeDays`).
- `function TrySetRange(AStartDate, AEndDate: TDateTime): Boolean` — Attempts to apply a date range without raising (swapping inverted bounds automatically), returning `True` on success.
- `procedure ClearRange` — Clears any active range selection.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired whenever the selected date or range changes. |
| `OnSelect` | `TNotifyEvent` | Fired when the user explicitly confirms a date (click or `Enter`/`Space`) or completes a range. |
| `OnDayChanged` | `TNotifyEvent` | Fired when the day component of `DateTime` changes. |
| `OnMonthChanged` | `TNotifyEvent` | Fired when the month component of `DateTime` changes. |
| `OnYearChanged` | `TNotifyEvent` | Fired when the year component of `DateTime` changes. |

Standard LCL events are also published: `OnChangeBounds`, `OnClick`, `OnContextPopup`, `OnDblClick`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnMouseDown`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseMove`, `OnMouseUp`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnResize`, and `OnUTF8KeyPress`.

## Usage Example

```pascal
var
  Cal: TModernCalendar;
begin
  Cal := TModernCalendar.Create(Self);
  Cal.Parent := Self;
  Cal.ThemeManager := ModernThemeManager1;
  Cal.BorderVisible := True;
  Cal.SelectionMode := mcsmRange;
  Cal.MaxRangeDays := 14;
  Cal.DisabledWeekDays := [mcwdSaturday, mcwdSunday];
  Cal.AddDisabledDate(EncodeDate(2026, 12, 25));
  Cal.OnSelect := @CalendarRangeSelected;
end;
```

## Design-Time and Notes

- **Civil date range**: Assigning `NaN`, infinity, or dates outside `0001-01-01..9999-12-31` raises `Calendar.EInvalidDate`.
- **Re-entrancy safety**: Date change notifications use an internal free-notification guard (`TCalendarNotificationGuard`) to stay safe if an event handler frees the calendar.

## See Also

- [TModernDateEdit](TModernDateEdit.md)
- [TModernDateTimeEdit](TModernDateTimeEdit.md)
- [ModernControls Component Index](README.md)
