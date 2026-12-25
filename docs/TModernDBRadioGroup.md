# TModernDBRadioGroup

Data-aware single-selection radio button group that binds the selected option caption from `Items` to a dataset field via `DataSource` and `DataField`. Renders themed `TModernRadioButton` options inside a `TModernGroupBox` frame with multi-column layout and immediate record buffer updates.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBRadioGroup` ([`ModernDBRadioGroup.pas`](../ModernDBRadioGroup.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernRadioGroup`](TModernRadioGroup.md) → `TCustomModernChoiceGroup` → [`TModernGroupBox`](TModernGroupBox.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernRadioGroup`, `TCustomModernChoiceGroup`, and `TModernGroupBox` DPI scaling (`Scale96ToFont` for `Padding`, `ColumnSpacing`, `RowSpacing`, row height, header spacing, and embedded `TModernRadioButton` indicators) |

## Overview

- **Dataset binding**: Connects to `DataSource` and `DataField` through `TModernFieldBinding` (`FBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - When `Field = nil` or `Field.IsNull`, sets `ItemIndex := -1` (no radio button selected).
  - Otherwise sets `ItemIndex := Items.IndexOf(Field.AsString)`. Field text that does not match any entry in `Items` leaves the group unselected (`ItemIndex = -1`).
  - Overrides `ItemsChanged` to refresh the binding (`FBinding.Refresh`) whenever `Items` changes, keeping the active radio button synchronized with the current record.
- **`DataSource.AutoEdit` and `ReadOnly`**: Selecting an option (by clicking a radio indicator or caption, pressing arrow keys/`Space`, or assigning `ItemIndex`) invokes `AcceptValueChange`, automatically placing the dataset into edit mode when `DataSource.AutoEdit` is `True`. Selection changes are rejected—and `ItemIndex` immediately reverts via `FBinding.Reset`—whenever `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, the dataset/field cannot be modified, or `DataSource.AutoEdit = False` while browsing.
- **Immediate commit and cancel lifecycle**:
  - Every accepted selection change marks the binding modified and flushes immediately (`FBinding.Changed; FBinding.Flush;`).
  - `StoreField` verifies target binding stability (`FBinding.CheckTarget`), then calls `Field.Clear` (writing `NULL`) when `ItemIndex < 0`, or writes `Field.AsString := Items[ItemIndex]`.
  - If writing raises an exception, `FBinding.Reset` restores the previous selection from the field and re-raises.
  - Use `DataSet.Post` to save the record or `DataSet.Cancel` to revert and reload from `Field`.
- **Inherited visual features**: Supports `Items`, `Columns`, `Padding`, `ColumnSpacing`, `RowSpacing`, `AutoSize`, `CircleColor`, `CircleBorderColor`, `CheckedColor`, `DotColor`, `FocusColor`, `ShowFocusBorder`, RTL column mirroring, and all [`TModernGroupBox`](TModernGroupBox.md) header, surface, border, and `ThemeManager` features.

## Published Properties

Inherits all published properties from [`TModernRadioGroup`](TModernRadioGroup.md) (`Items`, `Columns`, `Padding`, `ColumnSpacing`, `RowSpacing`, `CircleColor`, `CircleBorderColor`, `CheckedColor`, `DotColor`, `FocusColor`, `ShowFocusBorder`) and [`TModernGroupBox`](TModernGroupBox.md) (`Caption`, `ThemeManager`, `AutoSize`, header/surface/border properties, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the radio group. |
| `DataField` | `string` | `''` | Name of the string field in `DataSource.DataSet` to display and edit. |
| `ReadOnly` | `Boolean` | `False` | Prevents changing the bound field through this control when `True` (maps to `FBinding.ReadOnly`). |
| `ItemIndex` | `Integer` | `-1` | Zero-based index of the selected option (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `FBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `FBinding`. |

## Events

Inherits all events from [`TModernRadioGroup`](TModernRadioGroup.md) and [`TModernGroupBox`](TModernGroupBox.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnSelectionChanged` | `TNotifyEvent` | Fires at runtime after an accepted selection change or record load changes `ItemIndex`. Suppressed when a rejected edit rolls back. |
| `OnClick` / `OnEnter` / `OnExit` | `TNotifyEvent` | Standard group box and focus events. |

## Usage Example

```pascal
uses
  DB, ModernDBRadioGroup;

procedure TForm1.SetupStateRadioGroup(ADataSource: TDataSource);
begin
  DBRadioState.Caption := 'State';
  DBRadioState.Items.AddStrings(['Draft', 'Reviewed', 'Published']);
  DBRadioState.Columns := 1;
  DBRadioState.DataSource := ADataSource;
  DBRadioState.DataField := 'State';
end;

procedure TForm1.ClearStateInCode;
begin
  if not (DBRadioState.DataSource.DataSet.State in dsEditModes) then
    DBRadioState.DataSource.DataSet.Edit;
  DBRadioState.ItemIndex := -1; // Clears the bound field to NULL
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Standard LCL `DataField` dropdown selection works via `CM_GETDATALINK`.
- **`.lfm` streaming**: `ItemIndex` is marked `stored False` so live record selection is never saved into `.lfm` files; `Items` remains streamed as design-time options and child `TModernRadioButton` controls are regenerated dynamically on load.
- **Programmatic edits**: Assigning `ItemIndex` (including `-1` to clear the field to `NULL`) routes through `AcceptValueChange` and flushes immediately. If `DataSource.AutoEdit` is `False`, call `DataSource.DataSet.Edit` before changing `ItemIndex` in code.
- **Demo and tests**: Demonstrated in [ModernControlsDemo (`Data-aware fields`)](../Demo/README.md#data-aware-fields) and covered by [`moderndbchoices_test.lpr`](../tests/moderndbchoices_test.lpr).

## See Also

- [`TModernRadioGroup`](TModernRadioGroup.md) — non-data-aware radio button group
- [`TModernDBListBox`](TModernDBListBox.md) — data-aware single-selection list box
- [`TModernDBComboBox`](TModernDBComboBox.md) — data-aware drop-down combo box for static choices
- [`TModernDBSwitch`](TModernDBSwitch.md) — data-aware boolean toggle switch
- [ModernControls Component Index](README.md)
