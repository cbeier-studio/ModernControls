# TModernDBCheckBox

Data-aware checkbox bound to a boolean or string-encoded dataset field via `DataSource` and `DataField`. Supports native `ftBoolean` fields, custom `ValueChecked`/`ValueUnchecked` text mappings, tri-state `NULL` representation (`cbGrayed`), and immediate dataset updates on toggle.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBCheckBox` ([`ModernDBCheckBox.pas`](../ModernDBCheckBox.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernCheckBox`](TModernCheckBox.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernCheckBox` DPI scaling (`Scale96ToFont` for box size, corner radius, border stroke, checkmark stroke, caption spacing, and preferred size) |

## Overview

- **Dataset binding**: Connects to `DataSource` and `DataField` through `TModernFieldBinding` (`FBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - When `Field = nil`: displays `cbUnchecked`.
  - When `Field.IsNull`: displays `cbGrayed`.
  - When `Field.DataType = ftBoolean`: maps `Field.AsBoolean` directly to `cbChecked` or `cbUnchecked`.
  - For all other field types (such as character or integer fields storing `'Y'`/`'N'` or `'1'`/`'0'`): compares `Trim(Field.AsString)` case-insensitively (`SameText`) against `Trim(ValueChecked)` (`cbChecked`) and `Trim(ValueUnchecked)` (`cbUnchecked`); any unrecognized value displays as `cbGrayed`.
  - Changing `ValueChecked` or `ValueUnchecked` immediately refreshes the displayed state from the bound field.
- **`DataSource.AutoEdit` and `ReadOnly`**: Toggling the checkbox calls `FBinding.BeginChange`, automatically placing the dataset into edit mode when `DataSource.AutoEdit` is `True`. The underlying checkbox becomes read-only whenever `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, or the dataset/field cannot be modified.
- **Immediate commit and error handling**:
  - Every accepted state change (`Click`, `Space`, accelerator key, or assigning `State`/`Checked`) marks the binding modified and immediately flushes via `FBinding.Flush`.
  - `StoreField` verifies target binding stability (`FBinding.CheckTarget`), then calls `Field.Clear` for `cbGrayed`, sets `Field.AsBoolean` for `ftBoolean` fields, or writes `Field.AsString := Trim(ValueChecked)` / `Trim(ValueUnchecked)` for other field types.
  - If writing raises an exception, `FBinding.Reset` restores the previous state from the field and re-raises the exception.
  - `DataSet.Cancel` reverts the record and refreshes the checkbox state.
- **Inherited visual features**: Supports `ThemeManager`, `AllowGrayed`, `Caption`, `CornerRadius`, `BoxColor`, `BorderColor`, `CheckedColor`, `MarkColor`, `ShowFocusBorder`, `FocusColor`, and keyboard/accelerator activation.

## Published Properties

Inherits all published properties from [`TModernCheckBox`](TModernCheckBox.md) (`ThemeManager`, `Caption`, `AllowGrayed`, `Checked`, `BoxColor`, `BorderColor`, `CheckedColor`, `MarkColor`, `ShowFocusBorder`, `FocusColor`, `CornerRadius`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the checkbox. |
| `DataField` | `string` | `''` | Name of the boolean or string-encoded field in `DataSource.DataSet`. |
| `ReadOnly` | `Boolean` | `False` | Prevents toggling through this control when `True` (maps to `FBinding.ReadOnly`). |
| `State` | `TCheckBoxState` | `cbUnchecked` | Current checkbox state (`stored False`; `Checked` is also `stored False` in `TModernCheckBox`). |
| `ValueChecked` | `string` | `'True'` | Trimmed, case-insensitive string value matched and written for non-`ftBoolean` fields when checked. |
| `ValueUnchecked` | `string` | `'False'` | Trimmed, case-insensitive string value matched and written for non-`ftBoolean` fields when unchecked. |

## Public Properties and Methods

In addition to public members inherited from [`TModernCheckBox`](TModernCheckBox.md) (`Click`):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `FBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `FBinding`. |

## Events

Inherits all events from [`TModernCheckBox`](TModernCheckBox.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChanging` | `TModernCheckBoxChangingEvent` | Vetoable callback (`Sender`, `NewState`, `var Allow`) invoked on user `Click` before the dataset edit/flush occurs. |
| `OnChange` | `TNotifyEvent` | Fires after `State` changes (both after a successful toggle write and when loading a new record with a different state). |
| `OnClick` | `TNotifyEvent` | Fires after a user toggle completes and changes `State`. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  DB, ModernDBCheckBox;

procedure TForm1.SetupActiveCheckBox(ADataSource: TDataSource);
begin
  // Binding to a CHAR(1) field storing 'Y' / 'N'
  DBCheckActive.DataSource := ADataSource;
  DBCheckActive.DataField := 'IS_ACTIVE';
  DBCheckActive.Caption := 'Active Account';
  DBCheckActive.ValueChecked := 'Y';
  DBCheckActive.ValueUnchecked := 'N';
  DBCheckActive.AllowGrayed := False;
end;

procedure TForm1.SetActiveInCode(IsActive: Boolean);
begin
  if not (DBCheckActive.DataSource.DataSet.State in dsEditModes) then
    DBCheckActive.DataSource.DataSet.Edit;
  DBCheckActive.Checked := IsActive;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Standard LCL `DataField` dropdown selection works via `CM_GETDATALINK`.
- **`.lfm` streaming**: `State` and `Checked` are both `stored False`, so record values are never streamed into `.lfm` files.
- **Tri-state `NULL` editing**: Even with `AllowGrayed = False`, a `NULL` field displays as `cbGrayed`. Set `AllowGrayed := True` if users should be able to cycle back to `cbGrayed` (which clears the field to `NULL`).
- **Programmatic edits**: Assigning `Checked` or `State` calls `SetState`, which invokes `FBinding.BeginChange` and flushes immediately. If `DataSource.AutoEdit` is `False`, put the dataset into edit mode (`DataSource.DataSet.Edit`) before changing `Checked` or `State` in code.

## See Also

- [`TModernCheckBox`](TModernCheckBox.md) — non-data-aware checkbox
- [`TModernDBComboBox`](TModernDBComboBox.md) — data-aware combo box for static choices
- [`TModernDBText`](TModernDBText.md) — read-only data-aware label
- [ModernControls Component Index](README.md)
