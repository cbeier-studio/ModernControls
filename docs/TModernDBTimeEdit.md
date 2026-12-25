# TModernDBTimeEdit

Data-aware time-of-day editor with an embedded popup time-wheel picker, bound to a dataset field via `DataSource` and `DataField`. Supports configurable 12/24-hour formats, optional seconds, custom `TextForNull` display, and automatic preservation of the date portion on `ftDateTime`/`ftTimeStamp` fields.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBTimeEdit` ([`ModernDBTimeEdit.pas`](../ModernDBTimeEdit.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernTimeEdit`](TModernTimeEdit.md) → [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` ([`TModernMaskEdit`](TModernMaskEdit.md)) → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernTimeEdit` and `TModernEdit` DPI scaling (`Scale96ToForm` / `Scale96ToFont`, vector clock button icon, and scaled popup time wheel) |

## Overview

- **Dataset binding**: Uses `TModernEdit`'s shared `TModernFieldBinding` (`CreateDataBinding`), supporting `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - When `Field = nil` or `Field.IsNull`, loads empty text (`''`). If `TextForNull` is non-empty and `Field <> nil` with `Field.IsNull`, paints `TextForNull` as the empty placeholder instead of `TextHint`.
  - For `ftTime`, `ftDateTime`, and `ftTimeStamp` fields, extracts `TimeOf(Field.AsDateTime)` and formats it with `TimeFormat`/`ShowSeconds`/`TimeSeparator`. Other field types load `Field.Text`.
  - Changing time formatting properties (`TimeFormat`, `TimeSeparator`, `TimeAMString`, `TimePMString`, `ShowSeconds`) refreshes the displayed value when no edits are pending.
- **`DataSource.AutoEdit` and `ReadOnly`**: Typing or confirming a value in the popup wheel triggers `BeginTextChange` / `SetInteractiveText`, placing the dataset in edit mode automatically when `DataSource.AutoEdit` is `True`. The control becomes read-only when `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, or the dataset/field cannot be modified.
- **Validation, commit, and date preservation**:
  - Confirming a selection in the popup wheel picker applies the picked time and commits immediately via `EditingDone`. Typed edits commit on `Enter` (`EditingDone`), focus exit (`DoExit`), or `DataSet.Post`.
  - Validates time syntax, `AllowEmpty`, valid day range (00:00:00–23:59:59), and `OnValidate` before storing; raises `EDatabaseError` with `ValidationMessage` on failure.
  - Empty input (`mtsEmpty`, when `AllowEmpty = True`) calls `AField.Clear` (storing `NULL`).
  - Valid times (`mtsValid`) write `AField.AsDateTime`. When `AField` is non-null and its `DataType` is `ftDateTime` or `ftTimeStamp`, the existing date component is preserved via `ComposeDateTime(AField.AsDateTime, ValuePart)`.
  - Pressing `Esc` closes the popup wheel if open, or reverts pending edits (`DataBinding.Reset`) and selects all text. `DataSet.Cancel` discards edits and reloads from the field.
- **Inherited visual features**: Popup scrollable time-wheel picker (`Popup*` colors), `ShowSeconds`, `TimeFormat`, `TimeSeparator`, `TimeAMString`/`TimePMString`, `DefaultNow`, `DirectInput`, `ButtonShortCut` (`F4` by default), plus all [`TModernEdit`](TModernEdit.md) theming, labels, and affixes.

## Published Properties

Inherits all published properties from [`TModernTimeEdit`](TModernTimeEdit.md) (`TimeFormat`, `TimeSeparator`, `TimeAMString`, `TimePMString`, `AllowEmpty`, `ShowSeconds`, `DefaultNow`, `DirectInput`, `PopupColor`, `PopupTextColor`, `PopupBorderColor`, `PopupHoverColor`, `PopupSelectionColor`, `PopupSelectionTextColor`, `PopupFocusColor`, etc.), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the control. |
| `DataField` | `string` | `''` | Name of the time or datetime field in `DataSource.DataSet`. |
| `ReadOnly` | `Boolean` | `False` | Prevents editing through this control when `True` (maps to `DataBinding.ReadOnly`). |
| `Text` | `TCaption` | `''` | Current formatted time text (`stored False`; not persisted to `.lfm`). |
| `TextForNull` | `string` | `''` | Placeholder text painted when the editor is empty and the bound `Field.IsNull` is `True`. Falls back to `TextHint` when empty. |

## Public Properties and Methods

In addition to public members inherited from [`TModernTimeEdit`](TModernTimeEdit.md) (`Time`, `IsEmpty`, `DroppedDown`, `TryGetTime`) and [`TModernEdit`](TModernEdit.md):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `Reset` | `procedure Reset;` | Calls `DataBinding.Reset` to discard uncommitted edits and reload from `Field`. |
| `Time` | `property Time: TDateTime` | Inherited public property to read or assign the time value (not published/streamed). |
| `IsEmpty` | `property IsEmpty: Boolean` (read-only) | Returns `True` when the editor text represents an empty time. |
| `DroppedDown` | `property DroppedDown: Boolean` (read-only) | Reports whether the popup time-wheel picker is currently open. |
| `TryGetTime` | `function TryGetTime(out ATime: TDateTime): TModernTimeStatus;` | Parses the current editor text and returns `mtsEmpty`, `mtsInvalid`, or `mtsValid`. |
| `EditingDone` | `procedure EditingDone; override;` | Flushes pending edits to the bound field when `CanFinishEditing` is `True`, then triggers `OnEditingDone`. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `DataBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `DataBinding`. |

## Events

Inherits all events from [`TModernTimeEdit`](TModernTimeEdit.md), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires whenever the time text changes. |
| `OnValidate` | `TModernEditValidateEvent` | Custom validation hook executed after built-in time checks before committing to `Field`. |
| `OnEditingDone` | `TNotifyEvent` | Fires after edits are flushed (on picker confirmation, `Enter`, or focus exit). |
| `OnButtonClick` | `TNotifyEvent` | Fires when the embedded clock button is activated. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  SysUtils, DB, ModernDBTimeEdit;

procedure TForm1.SetupStartTimeEditor(ADataSource: TDataSource);
begin
  DBTimeStart.DataSource := ADataSource;
  DBTimeStart.DataField := 'START_TIME';
  DBTimeStart.ShowSeconds := False;
  DBTimeStart.AllowEmpty := True;
  DBTimeStart.TextForNull := '--:--';
end;

procedure TForm1.SetNoonInCode;
begin
  if not (DBTimeStart.DataSource.DataSet.State in dsEditModes) then
    DBTimeStart.DataSource.DataSet.Edit;
  DBTimeStart.Time := EncodeTime(12, 0, 0, 0);
  DBTimeStart.EditingDone;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Inherits `TModernImageIndexEditor` for `ButtonImageIndex` and `ImageIndex`, and standard `DataField` selection via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Text` is marked `stored False` and `Time` is public (not published), so live field times are never saved into `.lfm` files.
- **Programmatic edits**: Assigning `Time` or `Text` in code routes through `RealSetText`, which ignores assignments unless the dataset is already in edit mode (`DataBinding.Editing`). Call `DataSource.DataSet.Edit` before assigning `Time` or `Text` programmatically.
- **Pairing with `TModernDBDateEdit`**: Because `TModernDBTimeEdit` preserves the existing date portion of `ftDateTime`/`ftTimeStamp` fields and [`TModernDBDateEdit`](TModernDBDateEdit.md) preserves the time portion, both controls can share the same timestamp field safely.

## See Also

- [`TModernTimeEdit`](TModernTimeEdit.md) — non-data-aware time editor
- [`TModernDBDateEdit`](TModernDBDateEdit.md) — data-aware date editor
- [`TModernDBEditButton`](TModernDBEditButton.md) — data-aware edit with embedded button
- [`TModernDBEdit`](TModernDBEdit.md) — data-aware masked text editor
- [ModernControls Component Index](README.md)
