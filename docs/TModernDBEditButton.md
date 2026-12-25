# TModernDBEditButton

Data-aware single-line masked text editor with an embedded action button, bound to a dataset field via `DataSource` and `DataField`. Use it for database fields that pair direct text entry with a lookup dialog, picker, or custom action triggered from the right-side button or shortcut (`F4` by default).

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBEditButton` ([`ModernDBEditButton.pas`](../ModernDBEditButton.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` ([`TModernMaskEdit`](TModernMaskEdit.md)) → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernEdit` and `TModernEditButton` DPI scaling (`Scale96ToForm`, scaled button bounds/images via `GetCanvasScaleFactor`, and canvas-scale-aware frame rendering) |

## Overview

- **Dataset binding**: Uses `TModernEdit`'s shared `TModernFieldBinding` (`TFieldDataLink` subclass) created in the constructor, supporting `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Display vs. edit mode and masks**: Loads `Field.Text` when an `EditMask` (or `Field.EditMask`) is active, or when the control is focused and writable; otherwise displays `Field.DisplayText`. Setting `EditMask` overrides `Field.EditMask` and refreshes the bound display.
- **`DataSource.AutoEdit` and `ReadOnly`**: Interactive editing starts dataset edit mode via `DataBinding.BeginChange` (`DataSource.AutoEdit`). The editor becomes read-only automatically when the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, `ReadOnly = True`, or the field/dataset cannot be modified.
- **NULL handling**: When `Field = nil` or `Field.IsNull`, loads an empty string (or blank mask template when a mask is active).
- **Validation and commit lifecycle**:
  - Commits on `Enter` (`EditingDone`), focus exit (`DoExit`), or `DataSet.Post`.
  - `BoundUpdateData` verifies the binding target revision, runs `TryValidate`, and `StoreBoundField` formats the value via `TryFormatValue` before assigning `AField.Text := StoredValue` (raising `EDatabaseError` with `ValidationMessage` on failure).
  - Pressing `Esc` while changes are pending (`DataBinding.Pending`) calls `DataBinding.Reset` and selects all text. `DataSet.Cancel` reverts and reloads the field.
- **Inherited visual features**: Includes the embedded `Button` (`TModernButton`), `ButtonWidth`, `ButtonCaption`, `ButtonImageIndex`, `ButtonEnabled`, `ButtonOnlyWhenFocused`, `ButtonShortCut` (default `VK_F4`), `Flat`, plus all [`TModernEdit`](TModernEdit.md) theming, labels, hints, and affixes.

## Published Properties

Inherits all published properties from [`TModernEditButton`](TModernEditButton.md) (`Button`, `ButtonWidth`, `ButtonCaption`, `ButtonImageIndex`, `ButtonEnabled`, `ButtonOnlyWhenFocused`, `ButtonShortCut`, `Flat`, etc.) and [`TModernEdit`](TModernEdit.md). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the editor. |
| `DataField` | `string` | `''` | Name of the field in `DataSource.DataSet` to display and edit. |
| `ReadOnly` | `Boolean` | `False` | Prevents editing through this control when `True` (maps to `DataBinding.ReadOnly`). |
| `Text` | `TCaption` | `''` | Current editor text (`stored False`; not persisted to `.lfm`). |
| `EditMask` | `string` | `''` | Optional edit mask overriding `Field.EditMask`. Changing it refreshes the bound value. |

## Public Properties and Methods

In addition to public members inherited from [`TModernEditButton`](TModernEditButton.md), `TCustomModernMaskEdit` (`UnmaskedText`, `EditValue`, `SaveLiterals`, `BlankChar`, `TryFormatValue`), and [`TModernEdit`](TModernEdit.md):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `Reset` | `procedure Reset;` | Calls `DataBinding.Reset` to discard uncommitted edits and reload from `Field`. |
| `EditingDone` | `procedure EditingDone; override;` | Flushes pending edits to the bound field when `CanFinishEditing` is `True`, then triggers `OnEditingDone`. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `DataBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `DataBinding`. |

## Events

Inherits all events from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnButtonClick` | `TNotifyEvent` | Fires when the user clicks the embedded button or presses `ButtonShortCut` (default `F4`). |
| `OnChange` | `TNotifyEvent` | Fires when the editor text changes. |
| `OnValidate` | `TModernEditValidateEvent` | Custom validation hook executed before committing changes to `Field`. |
| `OnEditingDone` | `TNotifyEvent` | Fires after pending edits are flushed on `Enter` or focus exit. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  DB, ModernDBEditButton;

procedure TForm1.DBEditBtnCodeButtonClick(Sender: TObject);
var
  SelectedCode: string;
begin
  if SelectProductCodeDialog(SelectedCode) then
  begin
    if not (DBEditBtnCode.DataSource.DataSet.State in dsEditModes) then
      DBEditBtnCode.DataSource.DataSet.Edit;
    DBEditBtnCode.Text := SelectedCode;
    DBEditBtnCode.EditingDone;
  end;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Inherits `TModernImageIndexEditor` for both `ButtonImageIndex` (reading `Button.Images`, falling back to `Images`) and `ImageIndex` (reading `Images`), plus standard `DataField` selection via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Text` is marked `stored False`. Sub-component button properties (`Button.Caption`, `Button.Images`, etc.) stream through `Button` just as in [`TModernEditButton`](TModernEditButton.md).
- **Programmatic edits (including inside `OnButtonClick`)**: Because `TModernEdit.RealSetText` ignores programmatic `Text` assignments when the dataset is not in edit mode (`not DataBinding.Editing`), always ensure `DataSource.DataSet.Edit` (or `Insert`) is called before assigning `Text` in code.

## See Also

- [`TModernEditButton`](TModernEditButton.md) — non-data-aware edit with embedded button
- [`TModernDBEdit`](TModernDBEdit.md) — data-aware masked edit without an embedded button
- [`TModernDBDateEdit`](TModernDBDateEdit.md) — data-aware date editor with popup calendar
- [`TModernDBTimeEdit`](TModernDBTimeEdit.md) — data-aware time editor with popup wheel picker
- [ModernControls Component Index](README.md)
