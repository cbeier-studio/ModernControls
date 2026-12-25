# TModernDBCalendar

Data-aware inline calendar control bound to a date or timestamp field via `DataSource` and `DataField`. Displays and edits a single civil calendar day with immediate record buffer updates and automatic preservation of the time portion on `ftDateTime`/`ftTimeStamp` fields.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBCalendar` ([`ModernDBCalendar.pas`](../ModernDBCalendar.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernCalendar`](TModernCalendar.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernCalendar` DPI scaling (`Scale96ToFont` for border width, corner radii, selection insets, range band spacing, and navigation chevron strokes; `GetCanvasScaleFactor` for vector drawing helpers) |

## Overview

- **Dataset binding**: Connects to `DataSource` and `DataField` through `TModernFieldBinding` (`FBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - Operates in single-selection mode (`SelectionMode = mcsmSingle`, the default) to bind one civil calendar day to the field.
  - When `Field = nil` or `Field.IsNull`, displays today's date (`SysUtils.Date`) without modifying the record until the user picks a day.
  - Otherwise loads `DateOf(Field.AsDateTime)`. Ensure `MinDate`, `MaxDate`, `DisabledDates`, and `DisabledWeekDays` allow all dates stored in the dataset.
- **`DataSource.AutoEdit` and `ReadOnly`**: Selecting a date (by click, keyboard navigation, or assigning `DateTime`) invokes `AcceptValueChange`, automatically placing the dataset into edit mode when `DataSource.AutoEdit` is `True`. Edits are rejected—and the calendar immediately reverts via `FBinding.Reset`—whenever `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, the dataset/field cannot be modified, or `DataSource.AutoEdit = False` while browsing.
- **Immediate commit, timestamp preservation, and cancel lifecycle**:
  - Every accepted date change marks the binding modified and flushes immediately (`FBinding.Changed; FBinding.Flush;`).
  - `StoreField` verifies target binding stability (`FBinding.CheckTarget`). When `Field` is non-null and its `DataType` is `ftDateTime` or `ftTimeStamp`, the existing time-of-day component is preserved via `ComposeDateTime(DateTime, Field.AsDateTime)`; otherwise writes `Field.AsDateTime := DateTime`.
  - If writing raises an exception, `FBinding.Reset` restores the previous date from the field and re-raises.
  - Use `DataSet.Post` to save the record or `DataSet.Cancel` to revert and reload from `Field`.
- **Inherited visual features**: Month/year/decade drill-down navigation, `DisplaySettings`, `FirstDayOfWeek`, `MinDate`/`MaxDate`, `DisabledDates`, `DisabledWeekDays`, `Border`, `BorderVisible`, `RoundedCorners`, `SelectionRoundedCorners`, full per-part color customization, and `ThemeManager`.

## Published Properties

Inherits all published properties from [`TModernCalendar`](TModernCalendar.md) (`ThemeManager`, `MinDate`, `MaxDate`, `DisabledDates`, `DisabledWeekDays`, `SelectionMode`, `MaxRangeDays`, `DisplaySettings`, `FirstDayOfWeek`, `Border`, `BorderVisible`, `RoundedCorners`, `SelectionRoundedCorners`, `HeaderColor`, `HeaderTextColor`, `DayNamesTextColor`, `WeekNumbersTextColor`, `SelectionColor`, `SelectionTextColor`, `TodayColor`, `AdjacentMonthTextColor`, `DisabledDateTextColor`, `Color`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the calendar. |
| `DataField` | `string` | `''` | Name of the date or datetime/timestamp field in `DataSource.DataSet`. |
| `ReadOnly` | `Boolean` | `False` | Prevents changing the bound field through this control when `True` (maps to `FBinding.ReadOnly`). |
| `DateTime` | `TDateTime` | *(today when unbound/NULL)* | Active civil date (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

In addition to public members inherited from [`TModernCalendar`](TModernCalendar.md) (`Date`, `SelectMonthYear`, `ShowMonth`, `AddDisabledDate`, `RemoveDisabledDate`, `ClearDisabledDates`, `IsDateDisabled`, `IsDateSelectable`):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `FBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `FBinding`. |

## Events

Inherits all events from [`TModernCalendar`](TModernCalendar.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires after an accepted date change or record load updates `DateTime`. Suppressed when a rejected edit rolls back. |
| `OnSelect` | `TNotifyEvent` | Fires when the user confirms a date via click or `Enter`/`Space`. |
| `OnDayChanged` / `OnMonthChanged` / `OnYearChanged` | `TNotifyEvent` | Fires when the corresponding component of `DateTime` changes after an accepted change or record load. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  SysUtils, DB, ModernDBCalendar;

procedure TForm1.SetupObservedCalendar(ADataSource: TDataSource);
begin
  DBCalendarObserved.DataSource := ADataSource;
  DBCalendarObserved.DataField := 'ObservedOn';
  DBCalendarObserved.BorderVisible := True;
end;

procedure TForm1.SelectTodayInCode;
begin
  if not (DBCalendarObserved.DataSource.DataSet.State in dsEditModes) then
    DBCalendarObserved.DataSource.DataSet.Edit;
  DBCalendarObserved.DateTime := Date;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Standard LCL `DataField` dropdown selection works via `CM_GETDATALINK`.
- **`.lfm` streaming**: `DateTime` is marked `stored False` so live record dates are never saved into `.lfm` files.
- **Single-date binding**: Keep `SelectionMode = mcsmSingle` (the default); range selection (`mcsmRange`) is not persisted by `TModernDBCalendar`.
- **Pairing with time/timestamp editors**: Because `TModernDBCalendar` preserves the time-of-day component of non-null `ftDateTime`/`ftTimeStamp` fields, it can safely bind to the same field alongside [`TModernDBTimeEdit`](TModernDBTimeEdit.md) or [`TModernDBDateTimeEdit`](TModernDBDateTimeEdit.md).
- **Programmatic edits**: Assigning `DateTime` invokes `AcceptValueChange` and flushes immediately. If `DataSource.AutoEdit` is `False`, call `DataSource.DataSet.Edit` before updating `DateTime` in code.
- **Demo and tests**: Demonstrated in [ModernControlsDemo (`Data-aware fields`)](../Demo/README.md#data-aware-fields) and covered by [`moderndbchoices_test.lpr`](../tests/moderndbchoices_test.lpr).

## See Also

- [`TModernCalendar`](TModernCalendar.md) — non-data-aware calendar control
- [`TModernDBDateEdit`](TModernDBDateEdit.md) — data-aware date editor with popup calendar
- [`TModernDBDateTimeEdit`](TModernDBDateTimeEdit.md) — data-aware date-and-time editor
- [`TModernDBTimeEdit`](TModernDBTimeEdit.md) — data-aware time editor
- [ModernControls Component Index](README.md)
