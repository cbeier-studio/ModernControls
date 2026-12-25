# TModernDBChipsEdit

Data-aware token/tag editor that binds its committed chip captions (`Items`) to a string or memo dataset field via `DataSource` and `DataField` using `DelimitedText` encoding. Supports inline token entry, autocomplete, `InvalidTokens`/`OnValidate` checks, field-size overflow protection, and automatic `NULL` clearing when all chips are removed.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBChipsEdit` ([`ModernDBChipsEdit.pas`](../ModernDBChipsEdit.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernChipsEdit`](TModernChipsEdit.md) → `TCustomModernChips` → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernChipsEdit` DPI scaling (`Scale96ToFont` for `Constraints.MinWidth` and chip metrics, plus embedded `TModernEdit` HiDPI frame and text scaling) |

## Overview

- **Dataset binding**: Connects to `DataSource` and `DataField` through `TModernFieldBinding` (`FBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading, `DelimitedText` encoding, and NULL handling**:
  - Synchronizes `inherited ReadOnly := not FBinding.CanWrite` and clears uncommitted draft `Text := ''` on every record load.
  - When `Field = nil` or `Field.IsNull`, calls `Items.Clear` (showing no chips).
  - Otherwise assigns `DelimitedText := Field.AsString`, parsing chips using `Delimiter` (default `','`) and standard `"` quoting so values containing the delimiter (such as `'São Paulo, SP'`) round-trip accurately.
  - Uncommitted draft `Text` and per-chip `ID` values remain local UI state and are not stored in the field.
- **`DataSource.AutoEdit` and `ReadOnly`**: Adding or removing chips (pressing `Enter` or `Delimiter`, `CommitText`, `Backspace` on empty `Text`, clicking a chip close button, `AddChip`, `DeleteChip`, `Clear`, or mutating `Items`) invokes `AcceptValueChange`, automatically placing the dataset into edit mode when `DataSource.AutoEdit` is `True`. When `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, the dataset/field cannot be modified, or `DataSource.AutoEdit = False` while browsing, inline editing is blocked and programmatic `Items` mutations are rejected and rolled back via `FBinding.Reset`.
- **Immediate commit, field-size validation, and cancel lifecycle**:
  - Every accepted modification to `Items` marks the binding modified and flushes immediately (`FBinding.Changed; FBinding.Flush;`).
  - `StoreField` verifies target binding stability (`FBinding.CheckTarget`). When `Items.Count = 0`, calls `Field.Clear` (writing `NULL`). Otherwise encodes `DelimitedText`; for `ftString` and `ftFixedChar` fields with `Field.Size > 0`, raises `EDatabaseError('The chips exceed the field size.')` if `Length(Encoded) > Field.Size`, and writes `Field.AsString := Encoded`.
  - If writing or length validation raises an exception, `FBinding.Reset` rolls `Items` back to the field's prior value and re-raises.
  - Use `DataSet.Post` to save the record or `DataSet.Cancel` to revert and reload from `Field`.
- **Inherited visual features**: Supports `Delimiter`, `MaxChips`, `InvalidTokens`, `AutoCompleteTokens`, `AutoCompleteMinChars`, `MinEditWidth`, `TextHint`, `Appearance`, `RoundedCorners`, `InvalidColor`, chip state colors, `AutoSize`, and `ThemeManager`.

## Published Properties

Inherits all published properties from [`TModernChipsEdit`](TModernChipsEdit.md) (`ThemeManager`, `Delimiter`, `DelimitedText` (`stored False`), `MaxChips`, `InvalidTokens`, `AutoCompleteTokens`, `AutoCompleteMinChars`, `MinEditWidth`, `SelectedBorderColor`, `SelectedFillColor`, `SelectedTextColor`, `UnselectedBorderColor`, `UnselectedFillColor`, `UnselectedTextColor`, `TextHint`, `Appearance`, `Border`, `Padding`, `RoundedCorners`, `FocusColor`, `InvalidColor`, `AutoSize`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the chips editor. |
| `DataField` | `string` | `''` | Name of the string/memo field in `DataSource.DataSet` storing the delimited chip list. |
| `ReadOnly` | `Boolean` | `False` | Prevents adding, removing, or editing chips through this control when `True` (maps to `FBinding.ReadOnly`). |
| `Items` | `TStrings` | *(empty)* | Committed chip captions synchronized with the bound field (`stored False`; not persisted to `.lfm`). |
| `Text` | `TCaption` | `''` | Local uncommitted draft text in the inline editor (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

In addition to public members inherited from [`TModernChipsEdit`](TModernChipsEdit.md) (`CommitText`, `ClearValidation`, `HasInvalidText`, `Invalid`, `GetValidationMessage`, `ValidationMessage`, `SetFocus`, `AddChip`, `DeleteChip`, `Clear`, `ToJSONArray`, `FromJSONArray`, `ToCSV`, `FromCSV`, `Chips[Index]`):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `FBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `FBinding`. |

## Events

Inherits all events from [`TModernChipsEdit`](TModernChipsEdit.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires after an accepted chip list change or record load updates `Items`. |
| `OnChipClick` / `OnChipAdded` / `OnChipRemoved` | `TModernChipClickEvent` | Fires on chip interaction or after chips are added/removed. |
| `OnValidate` | `TModernEditValidateEvent` | Validates, normalizes, or rejects a pending token during `CommitText` before adding it to `Items`. |
| `OnTextChange` / `OnEditingDone` | `TNotifyEvent` | Fires when pending inline draft text changes or finishes editing. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  DB, ModernDBChipsEdit;

procedure TForm1.SetupTagsEditor(ADataSource: TDataSource);
begin
  DBChipsEditTags.DataSource := ADataSource;
  DBChipsEditTags.DataField := 'Tags';
  DBChipsEditTags.Delimiter := ',';
  DBChipsEditTags.TextHint := 'Add tag and press Enter...';
  DBChipsEditTags.AutoCompleteTokens.AddStrings(['pascal', 'lazarus', 'fpc', 'hidpi']);
end;

procedure TForm1.AddTagInCode(const Tag: string);
begin
  if not (DBChipsEditTags.DataSource.DataSet.State in dsEditModes) then
    DBChipsEditTags.DataSource.DataSet.Edit;
  DBChipsEditTags.AddChip(Tag);
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Standard LCL `DataField` dropdown selection works via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Items`, `Text`, and `DelimitedText` are marked `stored False` so live record tags and draft text are never saved into `.lfm` files.
- **Pairing with `TModernDBChipsPanel`**: When binding both `TModernDBChipsEdit` and [`TModernDBChipsPanel`](TModernDBChipsPanel.md) to the same field, configure the same `Delimiter` (default `','`) on both controls.
- **Programmatic edits**: Mutating `Items`, calling `AddChip`, `DeleteChip`, or `Clear`, or assigning `DelimitedText` invokes `AcceptValueChange` and flushes immediately. If `DataSource.AutoEdit` is `False`, call `DataSource.DataSet.Edit` before changing chips in code.
- **Demo and tests**: Demonstrated in [ModernControlsDemo (`Data-aware fields`)](../Demo/README.md#data-aware-fields) and covered by [`moderndbchoices_test.lpr`](../tests/moderndbchoices_test.lpr).

## See Also

- [`TModernChipsEdit`](TModernChipsEdit.md) — non-data-aware chips input editor
- [`TModernDBChipsPanel`](TModernDBChipsPanel.md) — data-aware scrollable chips panel
- [`TModernDBEdit`](TModernDBEdit.md) — data-aware single-line text editor
- [ModernControls Component Index](README.md)
