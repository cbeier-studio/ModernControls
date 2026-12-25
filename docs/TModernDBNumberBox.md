# TModernDBNumberBox

Data-aware numeric editor bound to integer or floating-point dataset fields via `DataSource` and `DataField`. Supports range limits, configurable decimal precision and separator, optional spin buttons, mouse-wheel stepping, and `NULL` round-tripping.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBNumberBox` ([`ModernDBNumberBox.pas`](../ModernDBNumberBox.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernNumberBox`](TModernNumberBox.md) → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernNumberBox` and `TModernEdit` DPI scaling (`Scale96ToForm` / `Scale96ToFont` for spin button layout and vector chevrons/arrows, plus `GetCanvasScaleFactor` frame rendering) |

## Overview

- **Dataset binding**: Uses `TModernEdit`'s shared `TModernFieldBinding` (`CreateDataBinding`), supporting `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - When `Field = nil` or `Field.IsNull`, loads empty text (`''`).
  - Integer field types (`ftSmallint`, `ftInteger`, `ftWord`, `ftLargeint`, `ftAutoInc`) load via `IntToStr(Field.AsLargeInt)`.
  - Floating-point / currency / BCD field types (`ftFloat`, `ftCurrency`, `ftBCD`, `ftFMTBcd`) load via `FormatNumber(Field.AsFloat)` using `DecimalPlaces` and `DecimalSeparator`.
  - Other field types fall back to `Field.Text`. Changing `DecimalSeparator` refreshes the displayed text when no edit is pending.
- **`DataSource.AutoEdit` and `ReadOnly`**: Typing or stepping via spin buttons, `Up`/`Down` keys, or mouse wheel triggers `BeginTextChange` / `DataBinding.BeginChange`, entering edit mode automatically when `DataSource.AutoEdit` is `True`. The control and its spin buttons become read-only when `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, or the dataset/field is not modifiable.
- **Validation and commit lifecycle**:
  - Commits on `Enter` (`EditingDone`), focus exit (`DoExit`), or `DataSet.Post`.
  - Validates numeric syntax, `AllowEmpty`, `MinValue`/`MaxValue` bounds, and `OnValidate` before storing; raises `EDatabaseError` with `ValidationMessage` if invalid.
  - On commit, an empty value (`mnsEmpty`, allowed when `AllowEmpty = True`) calls `AField.Clear` (storing `NULL`). A valid number (`mnsValid`) writes `AField.AsLargeInt` when `ValueType = mntInteger` or `AField.AsFloat` when `ValueType = mntFloat`.
  - Pressing `Esc` while changes are pending calls `DataBinding.Reset` and selects all text. `DataSet.Cancel` reverts edits and reloads from the field.
- **Inherited visual features**: Right-aligned by default (`taRightJustify`), optional spin buttons (`ButtonLayout`: `mnblNone`, `mnblStacked`, `mnblRight`, `mnblLeftAndRight`), `ButtonSymbol`, `Increment`, `UseMouseWheel`, `DirectInput`, plus all [`TModernEdit`](TModernEdit.md) theming, labels, hints, and affixes.

## Published Properties

Inherits all published properties from [`TModernNumberBox`](TModernNumberBox.md) (`ValueType`, `AllowEmpty`, `MinValue`, `MaxValue`, `DecimalPlaces`, `DecimalSeparator`, `Increment`, `ButtonLayout`, `ButtonWidth`, `ButtonSymbol`, `ButtonSymbolColor`, `ButtonColor`, `ButtonHoverColor`, `ButtonPressedColor`, `ButtonDisabledColor`, `ButtonBorderColor`, `ButtonFlat`, `ButtonRoundedCorners`, `UseMouseWheel`, `DirectInput`, `Alignment`, etc.) and [`TModernEdit`](TModernEdit.md). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the control. |
| `DataField` | `string` | `''` | Name of the numeric field in `DataSource.DataSet`. |
| `ReadOnly` | `Boolean` | `False` | Prevents editing through this control when `True` (maps to `DataBinding.ReadOnly`). |
| `Text` | `TCaption` | `''` | Formatted text representation (`stored False`; hidden in Object Inspector). |
| `Value` | `Double` | `0` | Current numeric value (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

In addition to public members inherited from [`TModernNumberBox`](TModernNumberBox.md) (`TryGetValue`) and [`TModernEdit`](TModernEdit.md):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `Reset` | `procedure Reset;` | Calls `DataBinding.Reset` to discard uncommitted edits and reload from `Field`. |
| `TryGetValue` | `function TryGetValue(out IntegerValue: Int64; out FloatValue: Double): TModernNumberState;` | Inherited parser returning `mnsEmpty`, `mnsInvalid`, or `mnsValid` for the current text. |
| `EditingDone` | `procedure EditingDone; override;` | Flushes pending edits to the bound field when `CanFinishEditing` is `True`, then triggers `OnEditingDone`. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `DataBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `DataBinding`. |

## Events

Inherits all events from [`TModernNumberBox`](TModernNumberBox.md) and [`TModernEdit`](TModernEdit.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires whenever the numeric text changes. |
| `OnValidate` | `TModernEditValidateEvent` | Custom validation hook invoked after built-in numeric/range checks before committing to `Field`. |
| `OnEditingDone` | `TNotifyEvent` | Fires after pending edits are flushed on `Enter` or focus exit. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  DB, ModernNumberBox, ModernDBNumberBox;

procedure TForm1.SetupPriceEditor(ADataSource: TDataSource);
begin
  DBNumPrice.DataSource := ADataSource;
  DBNumPrice.DataField := 'UNIT_PRICE';
  DBNumPrice.ValueType := mntFloat;
  DBNumPrice.DecimalPlaces := 2;
  DBNumPrice.MinValue := 0;
  DBNumPrice.MaxValue := 999999.99;
  DBNumPrice.AllowEmpty := True;
  DBNumPrice.ButtonLayout := mnblStacked;
  DBNumPrice.Increment := 0.5;
  DBNumPrice.PrefixCaption := '$';
end;

procedure TForm1.ApplyDiscountInCode(NewPrice: Double);
begin
  if not (DBNumPrice.DataSource.DataSet.State in dsEditModes) then
    DBNumPrice.DataSource.DataSet.Edit;
  DBNumPrice.Value := NewPrice;
  DBNumPrice.EditingDone;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Inherits `THiddenPropertyEditor` on `Text` (from `TModernNumberBox`), `TModernImageIndexEditor` on `ImageIndex`, and standard `DataField` selection via `CM_GETDATALINK`.
- **Match `ValueType` to the field**: `ValueType` defaults to `mntInteger` (writing `AField.AsLargeInt`). Set `ValueType := mntFloat` when binding to decimal, float, currency, or BCD fields so values are parsed and stored via `AField.AsFloat`.
- **`.lfm` streaming**: Both `Text` and `Value` are marked `stored False` so dataset values are not streamed into `.lfm` files.
- **Programmatic edits**: Assigning `Value` or `Text` in code delegates to `RealSetText`, which ignores assignments when `DataBinding.Editing` is `False`. Call `DataSource.DataSet.Edit` before assigning `Value` or `Text` programmatically.

## See Also

- [`TModernNumberBox`](TModernNumberBox.md) — non-data-aware numeric editor
- [`TModernDBEdit`](TModernDBEdit.md) — data-aware single-line text/masked editor
- [`TModernDBDateEdit`](TModernDBDateEdit.md) — data-aware date editor
- [`TModernDBTimeEdit`](TModernDBTimeEdit.md) — data-aware time editor
- [ModernControls Component Index](README.md)
