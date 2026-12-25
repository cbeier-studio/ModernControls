# TModernDBEdit

Data-aware single-line text editor with optional edit-mask support, bound to a dataset field via `DataSource` and `DataField`. Use it instead of `TDBEdit` when you want ModernControls theming, HiDPI custom painting, leading icons, inline labels, affixes, and `OnValidate` validation hooks.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBEdit` ([`ModernDBEdit.pas`](../ModernDBEdit.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | `TCustomModernMaskEdit` ([`TModernMaskEdit`](TModernMaskEdit.md)) → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernEdit` DPI scaling (`Scale96ToForm`, scaled image resolution via `GetCanvasScaleFactor`, and canvas-scale-aware rounded frame rendering) |

## Overview

- **Dataset binding**: Connects to a `TDataSource` and `TField` through an internal `TFieldDataLink` (`TModernEditDataLink`) and responds to `CM_GETDATALINK` for LCL data-aware tooling and dataset actions (`ExecuteAction` / `UpdateAction`).
- **Display vs. edit mode**: Displays `Field.DisplayText` while unfocused or non-editable. On focus (`DoEnter`) or when starting an edit (`BeginTextChange`), switches to `Field.Text` and applies `EditMask` (or falls back to `Field.EditMask` when `EditMask` is empty).
- **`DataSource.AutoEdit` and `ReadOnly`**: Interactive edits call `FDataLink.Edit`, automatically placing the dataset into edit mode when `DataSource.AutoEdit` is `True`. The control is editable only when the dataset is active, `Field <> nil`, `Field.FieldKind = fkData`, `Field.DataType <> ftAutoInc`, `ReadOnly` is `False`, and the dataset/field can be modified; otherwise the underlying editor becomes read-only.
- **Field length and NULL handling**: When `MaxLength = 0`, string fields (`ftString`, `ftFixedChar`, `ftWideString`, `ftFixedWideChar`) automatically enforce `Field.Size` as the maximum input length. `NULL` fields load as empty text (`Field.DisplayText` / `Field.Text`).
- **Validation and commit lifecycle**:
  - Commits on `Enter` (`EditingDone`), focus exit (`DoExit`), or `DataSet.Post` (via `UpdateData`).
  - Runs `TryValidate` (mask completeness and `OnValidate`) and `TryFormatValue` before writing `Field.Text := Value`. Raises `EDatabaseError` with `ValidationMessage` (or `'Invalid field value.'`) on validation failure, or if the bound field/record revision changed during validation. If writing fails, the data link stays marked modified so subsequent exits or posts retry validation.
  - Pressing `Esc` while editing reverts uncommitted changes (`Reset`) and selects all text. `DataSet.Cancel` discards edits and reloads from the field.
- **Inherited visual features**: Supports `ThemeManager`, `Appearance` states (`Hover`, `ReadOnly`, `Disabled`), `EditLabel`/`MessageLabel`, `TextHint`, `PrefixCaption`/`SuffixCaption`, `Images`/`ImageIndex`/`Glyph`, `RoundedCorners`, `PasswordChar`/`EchoMode`, and `InvalidColor`.

## Published Properties

Inherits published properties from [`TModernEdit`](TModernEdit.md) (such as `ThemeManager`, `Appearance`, `EditLabel`, `MessageLabel`, `TextHint`, `PrefixCaption`, `SuffixCaption`, `Images`, `ImageIndex`, `Glyph`, `MaxLength`, `CharCase`, `Alignment`, `RoundedCorners`, `InvalidColor`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the editor. |
| `DataField` | `string` | `''` | Name of the field in `DataSource.DataSet` to display and edit. |
| `EditMask` | `string` | `''` | Optional input mask applied while editing. When empty, falls back to `Field.EditMask`. |
| `ReadOnly` | `Boolean` | `False` | Prevents editing through this control when `True` (maps to the data link's `ReadOnly`). |
| `Text` | `TCaption` | `''` | Current editor text (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

In addition to public members inherited from `TCustomModernMaskEdit` ([`TModernMaskEdit`](TModernMaskEdit.md): `UnmaskedText`, `EditValue`, `SaveLiterals`, `BlankChar`, `TryFormatValue`) and [`TModernEdit`](TModernEdit.md) (`TryValidate`, `ClearValidation`, `Invalid`, `ValidationMessage`, `Modified`, `SelStart`, `SelLength`, `SelText`, `Undo`, `Redo`, `SelectAll`, `Clear`, etc.):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `Reset` | `procedure Reset;` | Discards pending edits in the control and reloads the current value from `Field`. |
| `EditingDone` | `procedure EditingDone; override;` | Flushes pending edits to the dataset (`FDataLink.UpdateRecord`) when editing, then triggers `OnEditingDone`. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to the internal data link. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via the internal data link. |

## Events

Inherits all events from [`TModernEdit`](TModernEdit.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires whenever the editor text changes (including when navigating records or typing). |
| `OnValidate` | `TModernEditValidateEvent` | Custom validation callback run during `TryValidate` and before committing to `Field`; can normalize `AValue`, reject via `Accept := False`, and supply `ErrorMessage`. |
| `OnEditingDone` | `TNotifyEvent` | Fires after `EditingDone` flushes pending edits (e.g., on `Enter` or focus exit). |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires when the control receives or loses focus (after switching display/edit representation or flushing). |
| `OnKeyDown` / `OnKeyUp` / `OnKeyPress` / `OnUTF8KeyPress` | Standard LCL key events | Keyboard interaction events. |

## Usage Example

```pascal
uses
  DB, ModernDBEdit;

procedure TForm1.SetupCustomerNameEdit(ADataSource: TDataSource);
begin
  DBEditName.DataSource := ADataSource;
  DBEditName.DataField := 'FULL_NAME';
  DBEditName.ShowLabel := True;
  DBEditName.EditLabel.Caption := 'Customer Name';
  DBEditName.TextHint := 'Enter full name';
  DBEditName.EditMask := ''; // Uses Field.EditMask if defined on the TField
end;

procedure TForm1.SetNameInCode;
begin
  if not (DBEditName.DataSource.DataSet.State in dsEditModes) then
    DBEditName.DataSource.DataSet.Edit;
  DBEditName.Text := 'Ada Lovelace';
  DBEditName.EditingDone;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on the `ModernControls Data-aware` palette page in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Inherits `TModernImageIndexEditor` for `ImageIndex` (linked to `Images`) and standard LCL data-field selection for `DataField` via `CM_GETDATALINK`.
- **Mask properties**: Because `TModernDBEdit` inherits from `TCustomModernMaskEdit` (not `TModernMaskEdit`), `EditMask` is published while `SaveLiterals` (default `True`) and `BlankChar` (default `'_'`) are public runtime properties (or configurable via mask suffixes in `EditMask`).
- **`.lfm` streaming**: `Text` is marked `stored False` so live record text is never saved into the form resource.
- **Programmatic edits**: Assigning `Text` from code is ignored unless the dataset is already in an edit state (`dsEdit` / `dsInsert`); call `DataSet.Edit` before setting `Text` programmatically, or update `Field.AsString` directly.

## See Also

- [`TModernMaskEdit`](TModernMaskEdit.md) — non-data-aware masked text editor
- [`TModernEdit`](TModernEdit.md) — non-data-aware base text editor
- [`TModernDBEditButton`](TModernDBEditButton.md) — data-aware masked editor with an embedded action button
- [`TModernDBMemo`](TModernDBMemo.md) — data-aware multi-line text editor
- [`TModernDBText`](TModernDBText.md) — read-only data-aware label
- [ModernControls Component Index](README.md)
