# TModernDBListBox

Data-aware single-selection list box that binds the selected item text from `Items` to a dataset field via `DataSource` and `DataField`. Use it when users pick one value from a visible scrollable list of static choices with immediate record buffer updates.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBListBox` ([`ModernDBListBox.pas`](../ModernDBListBox.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernListBox`](TModernListBox.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernListBox` DPI scaling (`Scale96ToFont` for border width, `CornerRadius`, embedded scrollbar width, text padding, and automatic row height; `ChangeScale` for explicit `ItemHeight`; `GetCanvasScaleFactor` rounded frame drawing) |

## Overview

- **Dataset binding**: Connects to `DataSource` and `DataField` through `TModernFieldBinding` (`FBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - When `Field = nil` or `Field.IsNull`, sets `ItemIndex := -1` (no selection).
  - Otherwise sets `ItemIndex := Items.IndexOf(Field.AsString)`. Field values that do not match any entry in `Items` leave the list unselected (`ItemIndex = -1`).
  - Overrides `ItemsDidChange` to refresh the binding (`FBinding.Refresh`) whenever `Items` is modified, keeping the displayed selection synchronized with the active record.
- **`DataSource.AutoEdit` and `ReadOnly`**: Selecting an item (by mouse click, keyboard navigation, type-ahead search, or assigning `ItemIndex`) invokes `AcceptValueChange`, which automatically places the dataset into edit mode when `DataSource.AutoEdit` is `True`. Edits are rejected—and the selection immediately reverts via `FBinding.Reset`—whenever `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, the dataset/field cannot be modified, or `DataSource.AutoEdit = False` while browsing.
- **Immediate commit and cancel lifecycle**:
  - Every accepted selection change marks the binding modified and flushes immediately (`FBinding.Changed; FBinding.Flush;`).
  - `StoreField` verifies target binding stability (`FBinding.CheckTarget`), then calls `Field.Clear` (writing `NULL`) when `ItemIndex < 0`, or writes `Field.AsString := Items[ItemIndex]`.
  - If writing raises an exception, `FBinding.Reset` restores the previous selection from the field and re-raises.
  - Use `DataSet.Post` to persist the record or `DataSet.Cancel` to revert and reload from `Field`.
- **Single-selection contract and inherited visual features**: Keep `MultiSelect = False` (the default), as only the single active `ItemIndex` caption is stored in the bound field. Supports `ThemeManager`, embedded `TModernScrollBar`, `Columns`, `Sorted`, `RoundedCorners`, `CornerRadius`, `ItemHeight`, `OnMeasureItem`, `OnDrawItem`, type-ahead UTF-8 search, and RTL layout.

## Published Properties

Inherits all published properties from [`TModernListBox`](TModernListBox.md) (`ThemeManager`, `Items`, `TopIndex`, `Columns`, `ItemHeight`, `MultiSelect`, `ExtendedSelect`, `ClickOnSelChange`, `IntegralHeight`, `Sorted`, `Options`, `ShowFocus`, `Border`, `RoundedCorners`, `CornerRadius`, `SelectionColor`, `SelectionTextColor`, `Color`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the list box. |
| `DataField` | `string` | `''` | Name of the string field in `DataSource.DataSet` to display and edit. |
| `ReadOnly` | `Boolean` | `False` | Prevents changing the bound field through this control when `True` (maps to `FBinding.ReadOnly`). |
| `ItemIndex` | `Integer` | `-1` | Zero-based index of the selected item (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

In addition to public members inherited from [`TModernListBox`](TModernListBox.md) (`Clear`, `ClearSelection`, `GetSelectedText`, `PreferredListWidth`, `RowsHeight`, `ItemRect`, `ItemAtPos`, `Canvas`, `Count`, `SelCount`, `Selected`):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `FBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `FBinding`. |

## Events

Inherits all events from [`TModernListBox`](TModernListBox.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnSelectionChange` | `TSelectionChangeEvent` | Fires after an accepted selection change or record load updates `ItemIndex`. Suppressed when a rejected edit rolls back. |
| `OnClick` | `TNotifyEvent` | Fires on click (and on keyboard navigation when `ClickOnSelChange = True` and the edit is accepted). |
| `OnMeasureItem` / `OnDrawItem` | `TMeasureItemEvent` / `TDrawItemEvent` | Custom row sizing and rendering hooks. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  DB, ModernDBListBox;

procedure TForm1.SetupStateList(ADataSource: TDataSource);
begin
  DBListState.Items.AddStrings(['Draft', 'Reviewed', 'Published']);
  DBListState.DataSource := ADataSource;
  DBListState.DataField := 'State';
end;

procedure TForm1.SelectReviewedInCode;
begin
  if not (DBListState.DataSource.DataSet.State in dsEditModes) then
    DBListState.DataSource.DataSet.Edit;
  DBListState.ItemIndex := DBListState.Items.IndexOf('Reviewed');
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Standard LCL `DataField` dropdown selection works via `CM_GETDATALINK`.
- **`.lfm` streaming**: `ItemIndex` is marked `stored False` so live record selection is never persisted into `.lfm` files; `Items` remains streamed as design-time choices.
- **Keep `MultiSelect = False`**: `TModernDBListBox` binds only `Items[ItemIndex]` to a single field. Multi-selection is not persisted.
- **Programmatic edits**: Assigning `ItemIndex` (including `-1` to clear the field to `NULL`) or calling `ClearSelection` routes through `AcceptValueChange` and flushes immediately. If `DataSource.AutoEdit` is `False`, call `DataSource.DataSet.Edit` before changing `ItemIndex` in code.
- **Demo and tests**: Demonstrated in [ModernControlsDemo (`Data-aware fields`)](../Demo/README.md#data-aware-fields) and covered by [`moderndbchoices_test.lpr`](../tests/moderndbchoices_test.lpr).

## See Also

- [`TModernListBox`](TModernListBox.md) — non-data-aware list box
- [`TModernDBRadioGroup`](TModernDBRadioGroup.md) — data-aware radio button group for static choices
- [`TModernDBComboBox`](TModernDBComboBox.md) — data-aware drop-down combo box for static choices
- [`TModernDBLookupComboBox`](TModernDBLookupComboBox.md) — dataset-backed lookup combo box
- [ModernControls Component Index](README.md)
