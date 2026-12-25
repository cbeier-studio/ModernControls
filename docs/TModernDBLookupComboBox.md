# TModernDBLookupComboBox

Data-aware lookup combo box that populates its dropdown list from a lookup dataset (`ListSource` or an `fkLookup` field's `LookupDataSet`) and reads/writes the corresponding key value to the bound dataset field. Use it for foreign-key selection instead of `TDBLookupComboBox` when you want ModernControls theming, custom-painted dropdowns, optional caching, empty-entry support, and HiDPI rendering.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBLookupComboBox` ([`ModernDBLookupComboBox.pas`](../ModernDBLookupComboBox.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernDBComboBox`](TModernDBComboBox.md) → [`TModernComboBox`](TModernComboBox.md) → `TCustomModernComboBox` → [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` ([`TModernMaskEdit`](TModernMaskEdit.md)) → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernComboBox` and `TModernEdit` DPI scaling (`Scale96ToForm` / `Scale96ToFont` for chevron, item height/width, popup list metrics, and `GetCanvasScaleFactor` frame rendering) |

## Overview

- **Two lookup modes**:
  - **Explicit lookup**: Bind `DataSource` and `DataField` to a regular `fkData` foreign-key field, and set `ListSource`, `KeyField`, and `ListField` (optionally a semicolon-separated list of fields indexed by `ListFieldIndex`; falls back to `KeyField` when `ListField` is empty).
  - **`fkLookup` field mode**: Bind `DataSource` and `DataField` to a `TField` with `FieldKind = fkLookup`. The control automatically connects to `Field.LookupDataSet` through an internal `TDataSource`, uses `Field.LookupKeyFields` and `Field.LookupResultField`, and reads/writes the underlying master key field (`Field.DataSet.FindField(Field.KeyFields)`).
- **Safe list population and caching**:
  - Scans the lookup dataset using `DisableControls`/`EnableControls` and restores its original bookmark. Skips rows where the lookup key field is `NULL`, and skips loading if the lookup dataset is inactive, unidirectional, in edit mode (`dsEditModes`), or the same dataset as `DataSource.DataSet`.
  - Set `LookupCache := True` to cache loaded rows and ignore subsequent list dataset data events (except `deLayoutChange`, dataset close/reopen, or property changes).
  - Set `ScrollListDataset := True` to keep the lookup dataset cursor synchronized with the selected key via `Locate` (skipped for synthetic empty entries, unidirectional datasets, or list datasets in edit mode).
- **Selection-only input, `DataSource.AutoEdit`, and `ReadOnly`**:
  - `BoundTextReadOnly` always returns `True`, making the control selection-only (no freehand text editing).
  - Selecting a lookup item enters edit mode via `BeginTextChange` (respecting `DataSource.AutoEdit`) when the master key field is an editable `fkData` non-`ftAutoInc` field and `ReadOnly` is `False`.
- **NULL and empty-value handling**:
  - When no key matches (`ItemIndex = -1`), displays `DisplayEmpty`.
  - When `EmptyValue` is non-empty, prepends a synthetic top item with label `DisplayEmpty` and key `EmptyValue`.
  - When `NullValueKey` is assigned (e.g., `ShortCut(VK_DELETE, [])`), pressing that shortcut closes the dropdown, clears `ItemIndex` to `-1` (storing `NULL` via `Key.Clear`), and commits immediately via `EditingDone`.
- **Commit and cancel lifecycle**:
  - Choosing an item from the dropdown updates `KeyValue`, optionally scrolls `ListSource`, fires `OnSelect`, and flushes immediately via `EditingDone` (`StoreBoundField` writes `Key.Clear` for `Null` or `Key.Value := FPendingKey`).
  - Pressing `Esc` closes the dropdown if open, or reverts pending changes (`DataBinding.Reset`). `DataSet.Cancel` discards edits and re-syncs selection from the bound record.

## Published Properties

Inherits published properties from [`TModernDBComboBox`](TModernDBComboBox.md) (`DataSource`, `DataField`, `ReadOnly`, `Text`, `ItemIndex`), [`TModernComboBox`](TModernComboBox.md) (`DropDownCount`, `AutoComplete`, `AutoDropDown`, `AutoCompleteText`, `ArrowKeysTraverseList`, `ItemHeight`, `ItemWidth`, `ItemColor`, `ItemTextColor`, `SelectionColor`, `SelectionTextColor`, etc.), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md). Lookup-specific and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ListSource` | `TDataSource` | `nil` | Data source supplying the lookup records (ignored when `DataField` is an `fkLookup` field). |
| `KeyField` | `string` | `''` | Key field name in `ListSource` matched against the bound master key field (overridden by `Field.LookupKeyFields` for `fkLookup` fields). |
| `ListField` | `string` | `''` | Display field name (or semicolon-separated field names) in `ListSource`. Falls back to `KeyField` when empty; overridden by `Field.LookupResultField` for `fkLookup` fields. |
| `ListFieldIndex` | `Integer` | `0` | Zero-based index selecting which field in a semicolon-separated `ListField` is displayed (falls back to `0` if out of range). |
| `DisplayEmpty` | `string` | `''` | Text displayed when no lookup item is selected (`ItemIndex = -1`), and caption of the synthetic top row when `EmptyValue` is non-empty. |
| `EmptyValue` | `string` | `''` | When non-empty, inserts a synthetic first dropdown item whose display text is `DisplayEmpty` and whose stored key value is `EmptyValue`. |
| `ScrollListDataset` | `Boolean` | `False` | When `True`, calls `Locate` on the lookup dataset to move its active record to match the selected key. |
| `LookupCache` | `Boolean` | `False` | When `True`, caches loaded lookup items and skips refreshing on routine list dataset data events (still refreshes on `deLayoutChange` or reopen). |
| `NullValueKey` | `TShortCut` | `0` | Optional keyboard shortcut that clears the selection to `NULL` and commits immediately. |
| `Items` | `TStrings` | empty | Dynamically populated from the lookup dataset (`stored False`; hidden in Object Inspector). |
| `Sorted` | `Boolean` | `False` | Not streamed (`stored False`; hidden in Object Inspector). |
| `Style` | `TComboBoxStyle` | `csOwnerDrawFixed` | Not streamed (`stored False`; hidden in Object Inspector). |

## Public Properties and Methods

In addition to public members inherited from [`TModernDBComboBox`](TModernDBComboBox.md) (`Field`, `Reset`, `DroppedDown`, `Canvas`, `EditingDone`, `ExecuteAction`, `UpdateAction`):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `KeyValue` | `property KeyValue: Variant` | Reads the pending key if uncommitted, otherwise the master key field's `Value` (or `Null` if unbound). Assigning `KeyValue` selects the matching lookup row (or `-1` if `Null`), triggering edit start and `SelectionChanging`. |

## Events

Inherits all events from [`TModernDBComboBox`](TModernDBComboBox.md), [`TModernComboBox`](TModernComboBox.md), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnSelect` | `TNotifyEvent` | Fires when the user selects an item from the dropdown list (just before `EditingDone`). |
| `OnDropDown` / `OnCloseUp` | `TNotifyEvent` | Fires when the lookup dropdown opens or closes. |
| `OnChange` | `TNotifyEvent` | Fires when the displayed text changes. |
| `OnEditingDone` | `TNotifyEvent` | Fires after a lookup selection or `NullValueKey` clear is flushed to the bound field. |
| `OnDrawItem` / `OnMeasureItem` | `TDrawItemEvent` / `TMeasureItemEvent` | Owner-draw hooks for custom rendering of lookup rows. |

## Usage Example

```pascal
uses
  DB, LCLType, Menus, Variants, ModernDBLookupComboBox;

procedure TForm1.SetupCategoryLookup(OrdersDS, CategoriesDS: TDataSource);
begin
  DBLookupCategory.DataSource := OrdersDS;
  DBLookupCategory.DataField := 'CATEGORY_ID';
  DBLookupCategory.ListSource := CategoriesDS;
  DBLookupCategory.KeyField := 'ID';
  DBLookupCategory.ListField := 'CODE;NAME';
  DBLookupCategory.ListFieldIndex := 1; // Display NAME
  DBLookupCategory.DisplayEmpty := '(None)';
  DBLookupCategory.LookupCache := True;
  DBLookupCategory.NullValueKey := ShortCut(VK_DELETE, []);
end;

procedure TForm1.SelectCategoryInCode(CategoryId: Integer);
begin
  if not (DBLookupCategory.DataSource.DataSet.State in dsEditModes) then
    DBLookupCategory.DataSource.DataSet.Edit;
  DBLookupCategory.KeyValue := CategoryId;
  DBLookupCategory.EditingDone;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp):
  - `KeyField` and `ListField` use `TLookupFieldProperty` for dropdown field selection from `ListSource` in the Object Inspector.
  - `Items`, `Style`, and `Sorted` are hidden in the Object Inspector via `THiddenPropertyEditor`.
  - Inherits `TModernImageIndexEditor` for `ButtonImageIndex` and `ImageIndex`, and standard `DataField` selection via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Items`, `Sorted`, `Style`, `Text`, and `ItemIndex` are all `stored False`, ensuring only the lookup binding configuration is serialized.
- **Programmatic edits**: Assigning `KeyValue` updates `ItemIndex`, which calls `BeginTextChange` (succeeding if the dataset is already in edit mode or `DataSource.AutoEdit` is `True`). Call `DataSource.DataSet.Edit` explicitly before assigning `KeyValue` in code when `AutoEdit` may be `False`, then call `EditingDone` (or post the dataset) to flush the pending key.
- **Distinct lookup dataset**: `ListSource.DataSet` must not point to the same dataset instance as `DataSource.DataSet` and must not be unidirectional (`IsUniDirectional = False`).

## See Also

- [`TModernDBComboBox`](TModernDBComboBox.md) — data-aware combo box for static string lists
- [`TModernComboBox`](TModernComboBox.md) — non-data-aware combo box
- [`TModernDBEditButton`](TModernDBEditButton.md) — data-aware edit with custom lookup dialog button
- [ModernControls Component Index](README.md)
