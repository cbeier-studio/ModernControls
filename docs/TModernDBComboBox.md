# TModernDBComboBox

Data-aware combo box that binds a static list of string choices (`Items`) to a dataset field via `DataSource` and `DataField`. Use it when the field stores a string value chosen from a predefined list (or typed freely in editable styles); for foreign-key lookups backed by another dataset, use [`TModernDBLookupComboBox`](TModernDBLookupComboBox.md).

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBComboBox` ([`ModernDBComboBox.pas`](../ModernDBComboBox.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernComboBox`](TModernComboBox.md) → `TCustomModernComboBox` → [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` ([`TModernMaskEdit`](TModernMaskEdit.md)) → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernComboBox` and `TModernEdit` DPI scaling (`Scale96ToForm` / `Scale96ToFont` for dropdown chevron, item height/width, popup list metrics, and `GetCanvasScaleFactor` frame rendering) |

## Overview

- **Dataset binding**: Uses `TModernEdit`'s shared `TModernFieldBinding` (`CreateDataBinding`), supporting `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - Reads `Field.Text` (or `''` when `Field = nil` / `Field.IsNull`) and looks it up with `Items.IndexOf(Value)`.
  - If a matching item exists, sets `ItemIndex` to that index; otherwise sets `Text := Value` (leaving `ItemIndex = -1` while still displaying the field's text).
- **Editable vs. list-only styles**: `BoundTextReadOnly` returns `True` unless `Style` is an editable style (`csDropDown`, `csSimple`, `csOwnerDrawEditableFixed`, or `csOwnerDrawEditableVariable`). In list-only styles (including the default `csOwnerDrawFixed`), freehand typing into the text box is blocked while dropdown selection remains enabled whenever the field is writable.
- **`DataSource.AutoEdit` and `ReadOnly`**: Selecting an item from the dropdown or typing in an editable style invokes `BeginTextChange`, automatically entering edit mode when `DataSource.AutoEdit` is `True`. Selection and editing are disabled when `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, or the dataset/field cannot be modified.
- **Validation and commit lifecycle**:
  - Choosing an item from the popup sets `ItemIndex`, fires `OnSelect`, and commits immediately via `EditingDone` (`AField.Text := Value`).
  - Freehand edits in editable styles commit on `Enter` (`EditingDone`), focus exit (`DoExit`), or `DataSet.Post`, running `TryValidate` (including `OnValidate`) and raising `EDatabaseError` if validation fails.
  - Pressing `Esc` closes the dropdown if open, or reverts pending edits (`DataBinding.Reset`) and selects all text. `DataSet.Cancel` discards edits and reloads from the field.
- **Inherited visual features**: Supports `Items`, `Style`, `Sorted`, `DropDownCount`, `AutoComplete` (default `True`), `AutoDropDown`, `AutoCompleteText`, `ArrowKeysTraverseList`, `ItemHeight`, `ItemWidth`, owner-draw hooks (`OnDrawItem`, `OnMeasureItem`), popup list colors (`ItemColor`, `ItemTextColor`, `SelectionColor`, `SelectionTextColor`), and all [`TModernEdit`](TModernEdit.md) features.

## Published Properties

Inherits all published properties from [`TModernComboBox`](TModernComboBox.md) (`Items`, `Style`, `Sorted`, `DropDownCount`, `AutoComplete`, `AutoDropDown`, `AutoCompleteText`, `ArrowKeysTraverseList`, `ItemHeight`, `ItemWidth`, `ImageWidth`, `ItemColor`, `ItemTextColor`, `SelectionColor`, `SelectionTextColor`, etc.), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the combo box. |
| `DataField` | `string` | `''` | Name of the field in `DataSource.DataSet` to display and edit. |
| `ReadOnly` | `Boolean` | `False` | Prevents editing/selection changes through this control when `True` (maps to `DataBinding.ReadOnly`). |
| `Text` | `TCaption` | `''` | Current combo box text (`stored False`; not persisted to `.lfm`). |
| `ItemIndex` | `Integer` | `-1` | Selected item index (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

In addition to public members inherited from [`TModernComboBox`](TModernComboBox.md) (`Canvas`, `DroppedDown`) and [`TModernEdit`](TModernEdit.md):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `Reset` | `procedure Reset;` | Calls `DataBinding.Reset` to discard uncommitted edits and reload from `Field`. |
| `DroppedDown` | `property DroppedDown: Boolean` | Opens or closes the dropdown list. |
| `EditingDone` | `procedure EditingDone; override;` | Flushes pending edits to the bound field when `CanFinishEditing` is `True`, then triggers `OnEditingDone`. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `DataBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `DataBinding`. |

## Events

Inherits all events from [`TModernComboBox`](TModernComboBox.md), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnSelect` | `TNotifyEvent` | Fires when the user chooses an item from the dropdown list (just before `EditingDone`). |
| `OnDropDown` / `OnCloseUp` | `TNotifyEvent` | Fires when the dropdown popup opens or closes. |
| `OnChange` | `TNotifyEvent` | Fires whenever the combo box text changes. |
| `OnValidate` | `TModernEditValidateEvent` | Custom validation hook executed before committing changes to `Field`. |
| `OnEditingDone` | `TNotifyEvent` | Fires after pending edits are flushed to the field. |
| `OnDrawItem` / `OnMeasureItem` / `OnGetItems` | `TDrawItemEvent` / `TMeasureItemEvent` / `TNotifyEvent` | Owner-draw and lazy item loading hooks inherited from `TModernComboBox`. |

## Usage Example

```pascal
uses
  DB, StdCtrls, ModernDBComboBox;

procedure TForm1.SetupStatusCombo(ADataSource: TDataSource);
begin
  DBComboStatus.DataSource := ADataSource;
  DBComboStatus.DataField := 'STATUS';
  DBComboStatus.Style := csDropDownList;
  DBComboStatus.Items.AddStrings(['Draft', 'Active', 'Archived']);
end;

procedure TForm1.MarkActiveInCode;
begin
  if not (DBComboStatus.DataSource.DataSet.State in dsEditModes) then
    DBComboStatus.DataSource.DataSet.Edit;
  DBComboStatus.ItemIndex := DBComboStatus.Items.IndexOf('Active');
  DBComboStatus.EditingDone;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Inherits `TModernImageIndexEditor` for `ButtonImageIndex` and `ImageIndex`, and standard `DataField` selection via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Text` and `ItemIndex` are marked `stored False` so runtime selection from live records is not stored in `.lfm` files; `Items` remains streamed as design-time choices.
- **Programmatic edits**: Direct `Text := ...` assignment requires the dataset to already be in edit mode (`DataBinding.Editing`). Assigning `ItemIndex` calls `BeginTextChange` (which can auto-edit when `DataSource.AutoEdit` is `True`), but calling `DataSource.DataSet.Edit` explicitly before modifying `ItemIndex` or `Text` in code ensures predictable behavior regardless of `AutoEdit`.

## See Also

- [`TModernComboBox`](TModernComboBox.md) — non-data-aware combo box
- [`TModernDBLookupComboBox`](TModernDBLookupComboBox.md) — dataset-backed lookup combo box
- [`TModernDBEdit`](TModernDBEdit.md) — data-aware single-line text editor
- [ModernControls Component Index](README.md)
