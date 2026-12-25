# TModernDBDateEdit

Data-aware date editor with an embedded popup calendar, bound to a dataset field via `DataSource` and `DataField`. Supports configurable date formats, optional input masking, date range and weekday constraints, custom `TextForNull` display, and automatic preservation of the time portion on `ftDateTime`/`ftTimeStamp` fields.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBDateEdit` ([`ModernDBDateEdit.pas`](../ModernDBDateEdit.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernDateEdit`](TModernDateEdit.md) → [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` ([`TModernMaskEdit`](TModernMaskEdit.md)) → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernDateEdit`, `TModernCalendar`, and `TModernEdit` DPI scaling (`Scale96ToForm` / `Scale96ToFont`, vector calendar icon button, and scaled popup sizing) |

## Overview

- **Dataset binding**: Uses `TModernEdit`'s shared `TModernFieldBinding` (`CreateDataBinding`), supporting `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - When `Field = nil` or `Field.IsNull`, loads empty text (`''`). If `TextForNull` is non-empty and `Field <> nil` with `Field.IsNull`, paints `TextForNull` as the empty placeholder instead of `TextHint`.
  - For `ftDate`, `ftDateTime`, and `ftTimeStamp` fields, extracts `DateOf(Field.AsDateTime)` and formats it with `DisplayFormat` (default `'yyyy-mm-dd'`). Other field types load `Field.Text`.
  - Updating `DisplayFormat` or `UseMask` refreshes the displayed value when no edits are pending.
- **`DataSource.AutoEdit` and `ReadOnly`**: Typing or selecting a date in the popup calendar triggers `BeginTextChange` / `SetInteractiveText`, entering edit mode automatically when `DataSource.AutoEdit` is `True`. The control becomes read-only when `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, or the dataset/field cannot be modified.
- **Validation, commit, and timestamp preservation**:
  - Picking a date from the popup calendar applies the formatted date and commits immediately via `EditingDone`. Typed edits commit on `Enter` (`EditingDone`), focus exit (`DoExit`), or `DataSet.Post`.
  - Validates format, `AllowEmpty`, `MinDate`/`MaxDate`, `DisabledDates`, `DisabledWeekDays`, and `OnValidate` before storing; raises `EDatabaseError` with `ValidationMessage` on failure.
  - Empty input (`mdsEmpty`, when `AllowEmpty = True`) calls `AField.Clear` (storing `NULL`).
  - Valid dates (`mdsValid`) write `AField.AsDateTime`. When `AField` is non-null and its `DataType` is `ftDateTime` or `ftTimeStamp`, the existing time-of-day component is preserved via `ComposeDateTime(ValuePart, AField.AsDateTime)`.
  - Pressing `Esc` closes the popup calendar if open, or reverts pending edits (`DataBinding.Reset`) and selects all text. `DataSet.Cancel` discards changes and reloads the field.
- **Inherited visual features**: Popup `TModernCalendar` with full color customization (`Calendar*` properties), `UseMask`, `DefaultToday`, `DirectInput`, `ButtonShortCut` (`F4` by default), plus all [`TModernEdit`](TModernEdit.md) theming, labels, and affixes.

## Published Properties

Inherits all published properties from [`TModernDateEdit`](TModernDateEdit.md) (`DisplayFormat`, `UseMask`, `AllowEmpty`, `DefaultToday`, `DirectInput`, `MinDate`, `MaxDate`, `DisabledDates`, `DisabledWeekDays`, `CalendarDisplaySettings`, `CalendarFirstDayOfWeek`, `CalendarSelectionRoundedCorners`, `CalendarColor`, etc.), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the control. |
| `DataField` | `string` | `''` | Name of the date or datetime field in `DataSource.DataSet`. |
| `ReadOnly` | `Boolean` | `False` | Prevents editing through this control when `True` (maps to `DataBinding.ReadOnly`). |
| `Text` | `TCaption` | `''` | Current formatted date text (`stored False`; not persisted to `.lfm`). |
| `TextForNull` | `string` | `''` | Placeholder text painted when the editor is empty and the bound `Field.IsNull` is `True`. Falls back to `TextHint` when empty. |

## Public Properties and Methods

In addition to public members inherited from [`TModernDateEdit`](TModernDateEdit.md) (`Date`, `IsEmpty`, `DroppedDown`, `TryGetDate`) and [`TModernEdit`](TModernEdit.md):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `Reset` | `procedure Reset;` | Calls `DataBinding.Reset` to discard uncommitted edits and reload from `Field`. |
| `Date` | `property Date: TDateTime` | Inherited public property to read or assign the date value (not published/streamed). |
| `IsEmpty` | `property IsEmpty: Boolean` (read-only) | Returns `True` when the editor text represents an empty date. |
| `DroppedDown` | `property DroppedDown: Boolean` | Opens or closes the popup calendar. |
| `TryGetDate` | `function TryGetDate(out ADate: TDateTime): TModernDateStatus;` | Parses the current editor text and returns `mdsEmpty`, `mdsInvalid`, or `mdsValid`. |
| `EditingDone` | `procedure EditingDone; override;` | Flushes pending edits to the bound field when `CanFinishEditing` is `True`, then triggers `OnEditingDone`. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `DataBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `DataBinding`. |

## Events

Inherits all events from [`TModernDateEdit`](TModernDateEdit.md), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires whenever the date text changes. |
| `OnValidate` | `TModernEditValidateEvent` | Custom validation hook executed after built-in date/range checks before committing to `Field`. |
| `OnEditingDone` | `TNotifyEvent` | Fires after edits are flushed (on calendar selection, `Enter`, or focus exit). |
| `OnButtonClick` | `TNotifyEvent` | Fires when the embedded calendar button is activated. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  SysUtils, DB, ModernDBDateEdit;

procedure TForm1.SetupBirthDateEditor(ADataSource: TDataSource);
begin
  DBDateBirth.DataSource := ADataSource;
  DBDateBirth.DataField := 'BIRTH_DATE';
  DBDateBirth.DisplayFormat := 'dd/mm/yyyy';
  DBDateBirth.UseMask := True;
  DBDateBirth.AllowEmpty := True;
  DBDateBirth.TextForNull := 'Not specified';
end;

procedure TForm1.SetTodayInCode;
begin
  if not (DBDateBirth.DataSource.DataSet.State in dsEditModes) then
    DBDateBirth.DataSource.DataSet.Edit;
  DBDateBirth.Date := Date;
  DBDateBirth.EditingDone;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Inherits `TModernImageIndexEditor` for `ButtonImageIndex` and `ImageIndex`, and standard `DataField` selection via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Text` is marked `stored False` and `Date` is public (not published), so live field dates are never saved into `.lfm` files.
- **Programmatic edits**: Assigning `Date` or `Text` in code routes through `RealSetText`, which ignores assignments unless the dataset is already in edit mode (`DataBinding.Editing`). Call `DataSource.DataSet.Edit` before updating `Date` or `Text` from code.
- **Pairing with `TModernDBTimeEdit`**: Because `TModernDBDateEdit` preserves the existing time portion of `ftDateTime`/`ftTimeStamp` fields and [`TModernDBTimeEdit`](TModernDBTimeEdit.md) preserves the date portion, both controls can bind to the same timestamp field simultaneously.

## See Also

- [`TModernDateEdit`](TModernDateEdit.md) — non-data-aware date editor
- [`TModernDBTimeEdit`](TModernDBTimeEdit.md) — data-aware time editor
- [`TModernDBEditButton`](TModernDBEditButton.md) — data-aware edit with embedded button
- [`TModernDBEdit`](TModernDBEdit.md) — data-aware masked text editor
- [ModernControls Component Index](README.md)
