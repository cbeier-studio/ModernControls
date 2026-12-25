# TModernDBDateTimeEdit

Data-aware date-and-time editor with a unified popup combining a `TModernCalendar` and time-wheel picker, bound to a dataset field via `DataSource` and `DataField`. Formats and parses timestamps as canonical ISO `yyyy-mm-dd` followed by the configured time format, supports optional seconds, `AllowEmpty` `NULL` clearing, and custom `TextForNull` display.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBDateTimeEdit` ([`ModernDBDateTimeEdit.pas`](../ModernDBDateTimeEdit.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernDateTimeEdit`](TModernDateTimeEdit.md) → [`TModernTimeEdit`](TModernTimeEdit.md) → [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` ([`TModernMaskEdit`](TModernMaskEdit.md)) → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernDateTimeEdit`, `TModernTimeEdit`, `TModernCalendar`, and `TModernEdit` DPI scaling (`Scale96ToForm` / `Scale96ToFont`, vector clock button icon, and scaled popup calendar + time wheel) |

## Overview

- **Dataset binding**: Uses `TModernEdit`'s shared `TModernFieldBinding` (`CreateDataBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - When `Field = nil` or `Field.IsNull`, loads empty text (`''`). If `TextForNull` is non-empty and `Field <> nil` with `Field.IsNull`, `EmptyDisplayText` paints `TextForNull` as the empty placeholder instead of `TextHint`.
  - For `ftDateTime` and `ftTimeStamp` fields, loads `Field.AsDateTime` via `DateTime`, formatting it as `yyyy-mm-dd <time>` where `<time>` follows `TimeFormat`, `ShowSeconds`, `TimeSeparator`, `TimeAMString`, and `TimePMString`. Other field types load `Field.Text`.
  - Changing time formatting properties (`ShowSeconds`, `TimeFormat`, `TimeSeparator`, `TimeAMString`, `TimePMString`) refreshes the displayed value when no edits are pending.
- **`DataSource.AutoEdit` and `ReadOnly`**: Typing or confirming a value in the popup picker calls `BeginTextChange` / `SetInteractiveText`, placing the dataset into edit mode automatically when `DataSource.AutoEdit` is `True`. The underlying editor becomes read-only when `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, or the dataset/field cannot be modified.
- **Validation, commit, and cancel lifecycle**:
  - Confirming a selection in the popup calendar + time wheel applies the formatted timestamp and commits immediately via `EditingDone`. Typed edits commit on `Enter` (`EditingDone`), focus exit (`DoExit`), or `DataSet.Post`.
  - Runs `TryValidate` (validating the `yyyy-mm-dd` date prefix, configured time suffix, `AllowEmpty`, and `OnValidate`) before `StoreBoundField`. Raises `EDatabaseError` with `ValidationMessage` (or `'Invalid date and time.'` if parsing fails) on error.
  - Empty input (`Trim(Value) = ''`, allowed when `AllowEmpty = True`) calls `AField.Clear` (storing `NULL`). Valid input writes `AField.AsDateTime`.
  - Pressing `Esc` closes the popup picker if open, or reverts pending edits (`DataBinding.Reset`) and selects all text. `DataSet.Cancel` discards edits and reloads from `Field`.
- **Inherited visual features**: Unified popup `TModernCalendar` + scrollable time-wheel picker (`Popup*` colors), `ShowSeconds`, `TimeFormat`, `TimeSeparator`, `TimeAMString`/`TimePMString`, `AllowEmpty`, `DefaultNow`, `DirectInput`, `ButtonShortCut` (`F4` by default), plus all [`TModernEdit`](TModernEdit.md) theming, labels, and affixes.

## Published Properties

Inherits all published properties from [`TModernDateTimeEdit`](TModernDateTimeEdit.md), [`TModernTimeEdit`](TModernTimeEdit.md) (`TimeFormat`, `TimeSeparator`, `TimeAMString`, `TimePMString`, `AllowEmpty`, `ShowSeconds`, `DefaultNow`, `DirectInput`, `PopupColor`, `PopupTextColor`, `PopupBorderColor`, `PopupHoverColor`, `PopupSelectionColor`, `PopupSelectionTextColor`, `PopupFocusColor`, etc.), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the control. |
| `DataField` | `string` | `''` | Name of the datetime/timestamp field in `DataSource.DataSet`. |
| `ReadOnly` | `Boolean` | `False` | Prevents editing through this control when `True` (maps to `DataBinding.ReadOnly`). |
| `Text` | `TCaption` | `''` | Current formatted `yyyy-mm-dd <time>` text (`stored False`; not persisted to `.lfm`). |
| `TextForNull` | `string` | `''` | Placeholder text painted when the editor is empty and the bound `Field.IsNull` is `True`. Falls back to `TextHint` when empty. |

## Public Properties and Methods

In addition to public members inherited from [`TModernDateTimeEdit`](TModernDateTimeEdit.md), [`TModernTimeEdit`](TModernTimeEdit.md), and [`TModernEdit`](TModernEdit.md):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `Reset` | `procedure Reset;` | Calls `DataBinding.Reset` to discard uncommitted edits and reload from `Field`. |
| `DateTime` | `property DateTime: TDateTime` | Inherited public property to read or assign the combined date and time value (not published/streamed). |
| `Time` | `property Time: TDateTime` | Inherited public property to read or assign the time portion (preserving the valid date prefix). |
| `IsEmpty` | `property IsEmpty: Boolean` (read-only) | Returns `True` when the editor text represents an empty timestamp. |
| `DroppedDown` | `property DroppedDown: Boolean` (read-only) | Reports whether the unified date/time popup picker is currently open. |
| `TryGetDateTime` | `function TryGetDateTime(out Value: TDateTime): Boolean;` | Parses the current editor text into a composed `TDateTime`, returning `False` if empty or invalid. |
| `Clear` | `procedure Clear;` | Clears the editor text (requires the dataset to be in edit mode when bound). |
| `EditingDone` | `procedure EditingDone; override;` | Flushes pending edits to the bound field when `CanFinishEditing` is `True`, then triggers `OnEditingDone`. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `DataBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `DataBinding`. |

## Events

Inherits all events from [`TModernDateTimeEdit`](TModernDateTimeEdit.md), [`TModernTimeEdit`](TModernTimeEdit.md), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires whenever the timestamp text changes. |
| `OnValidate` | `TModernEditValidateEvent` | Custom validation hook executed after built-in date/time checks before committing to `Field`. |
| `OnEditingDone` | `TNotifyEvent` | Fires after edits are flushed (on popup confirmation, `Enter`, or focus exit). |
| `OnButtonClick` | `TNotifyEvent` | Fires when the embedded picker button is activated. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  SysUtils, DB, ModernDBDateTimeEdit;

procedure TForm1.SetupReviewedAtEditor(ADataSource: TDataSource);
begin
  DBDateTimeReviewed.DataSource := ADataSource;
  DBDateTimeReviewed.DataField := 'ReviewedAt';
  DBDateTimeReviewed.ShowSeconds := False;
  DBDateTimeReviewed.AllowEmpty := True;
  DBDateTimeReviewed.TextForNull := 'Not reviewed';
end;

procedure TForm1.StampNowInCode;
begin
  if not (DBDateTimeReviewed.DataSource.DataSet.State in dsEditModes) then
    DBDateTimeReviewed.DataSource.DataSet.Edit;
  DBDateTimeReviewed.DateTime := Now;
  DBDateTimeReviewed.EditingDone;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Inherits `TModernImageIndexEditor` for `ButtonImageIndex` and `ImageIndex`, and standard LCL `DataField` dropdown selection via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Text` is marked `stored False` and `DateTime`/`Time` are public (not published), so live record timestamps are never saved into `.lfm` files.
- **Programmatic edits**: Assigning `DateTime`, `Time`, or `Text` in code routes through `RealSetText`, which ignores assignments unless the dataset is already in edit mode (`DataBinding.Editing`). Call `DataSource.DataSet.Edit` before updating the value in code, then call `EditingDone` or `DataSet.Post`.
- **Demo and tests**: Demonstrated in [ModernControlsDemo (`Data-aware fields`)](../Demo/README.md#data-aware-fields) and covered by [`moderndbchoices_test.lpr`](../tests/moderndbchoices_test.lpr).

## See Also

- [`TModernDateTimeEdit`](TModernDateTimeEdit.md) — non-data-aware date-and-time editor
- [`TModernDBDateEdit`](TModernDBDateEdit.md) — data-aware date-only editor
- [`TModernDBTimeEdit`](TModernDBTimeEdit.md) — data-aware time-only editor
- [`TModernDBCalendar`](TModernDBCalendar.md) — inline data-aware calendar
- [ModernControls Component Index](README.md)
