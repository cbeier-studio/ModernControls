# TModernDBSliderEdit

Data-aware compound editor combining a single-line text field with an embedded `TModernSlider`, bound to a dataset field via `DataSource` and `DataField`. Stores a single integer when `Slider.RangeMode = False` or a formatted range string (`<First> .. <Last>`) when `Slider.RangeMode = True`, with bidirectional synchronization between slider dragging and direct typing.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBSliderEdit` ([`ModernDBSliderEdit.pas`](../ModernDBSliderEdit.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernSliderEdit`](TModernSliderEdit.md) → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernSliderEdit`, `TModernSlider`, and `TModernEdit` DPI scaling (`Scale96ToFont` for `SliderWidth` and inner insets, plus `Scale96ToForm` / `GetCanvasScaleFactor` for rounded frame and embedded slider rendering) |

## Overview

- **Dataset binding**: Uses `TModernEdit`'s shared `TModernFieldBinding` (`CreateDataBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading, single vs. range mode, and NULL handling**:
  - When `Field = nil` or `Field.IsNull`, resets `Slider` to `Slider.Min` (or `Slider.SetRange(Slider.Min, Slider.Max)` when `Slider.RangeMode = True`) and displays empty `Text := ''`.
  - Otherwise loads `Field.AsString` into `Text` and synchronizes the embedded slider via `SyncSliderFromText`.
  - In single-value mode (`Slider.RangeMode = False`, the default), binds an integer within `Slider.Min..Slider.Max` and writes `AField.AsInteger`.
  - In range mode (`Slider.RangeMode = True`), binds a text range formatted as `<First> .. <Last>` (for example `'10 .. 30'`) with `Slider.Min <= First <= Last <= Slider.Max` and writes `AField.AsString`.
- **`DataSource.AutoEdit` and `ReadOnly`**: Dragging or adjusting `Slider` (or assigning `Slider.Value` / `Slider.SetRange`) calls `SliderChanged` → `BeginTextChange`, placing the dataset into edit mode automatically when `DataSource.AutoEdit` is `True` (or reverting via `DataBinding.Reset` when editing is disallowed). Typing into the text portion likewise calls `BeginTextChange`. Both text input and slider adjustment (`TEmbeddedSlider.CanAdjust`) become read-only when `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, or the dataset/field cannot be modified.
- **Validation, commit, and cancel lifecycle**:
  - Commits pending edits on `Enter` (`EditingDone`), focus exit (`DoExit`), or `DataSet.Post`. Unlike unbound `TModernSliderEdit`, leaving the control does not silently overwrite invalid text with `SliderText`—it validates and flushes through the data binding.
  - `TryValidate` runs `ValidateCandidate` (requiring a valid integer or `First .. Last` pair within `Slider.Min..Slider.Max`) and `OnValidate` before calling `StoreBoundField`; invalid or empty pending input raises `EDatabaseError` with `ValidationMessage`. Enter a valid value within the slider limits before committing.
  - Pressing `Esc` while editing reverts uncommitted edits (`DataBinding.Reset`) and selects all text. `DataSet.Cancel` discards edits and reloads from `Field`.
- **Inherited visual features**: Embedded `Slider` subcomponent (`Min`, `Max`, `RangeMode`, ticks, colors), `SliderWidth`, `DirectInput`, unified hover feedback, RTL layout, plus all [`TModernEdit`](TModernEdit.md) theming, labels, affixes, and `InvalidColor`.

## Published Properties

Inherits all published properties from [`TModernSliderEdit`](TModernSliderEdit.md) (`Slider`, `SliderWidth`, `DirectInput`) and [`TModernEdit`](TModernEdit.md) (`ThemeManager`, `Appearance`, `EditLabel`, `MessageLabel`, `TextHint`, `PrefixCaption`, `SuffixCaption`, `Images`, `ImageIndex`, `Glyph`, `RoundedCorners`, `InvalidColor`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the control. |
| `DataField` | `string` | `''` | Name of the integer field (when `Slider.RangeMode = False`) or string field (when `Slider.RangeMode = True`) in `DataSource.DataSet`. |
| `ReadOnly` | `Boolean` | `False` | Prevents text editing and slider adjustment when `True` (maps to `DataBinding.ReadOnly`). |
| `Text` | `TCaption` | `''` | Current synchronized value or range text (`stored False`; not persisted to `.lfm`). |

*Note*: The embedded `Slider`'s live position properties (`Slider.Value` and `Slider.EndValue`) are automatically excluded from `.lfm` streaming when data-bound (`TEmbeddedSlider.StorePosition` returns `False`), while configuration properties (`Slider.Min`, `Slider.Max`, `Slider.RangeMode`, ticks, and colors) continue to stream normally.

## Public Properties and Methods

In addition to public members inherited from [`TModernSliderEdit`](TModernSliderEdit.md) and [`TModernEdit`](TModernEdit.md) (`TryValidate`, `ClearValidation`, `Invalid`, `ValidationMessage`, `Modified`, `SelectAll`, etc.):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `Reset` | `procedure Reset;` | Calls `DataBinding.Reset` to discard uncommitted edits and reload from `Field`. |
| `EditingDone` | `procedure EditingDone; override;` | Flushes pending edits to the bound field when `CanFinishEditing` is `True`, then triggers `OnEditingDone`. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `DataBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `DataBinding`. |

## Events

Inherits all events from [`TModernSliderEdit`](TModernSliderEdit.md) and [`TModernEdit`](TModernEdit.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires whenever the synchronized text changes (via typing, slider movement, or record load). |
| `OnValidate` | `TModernEditValidateEvent` | Custom validation hook executed before committing to `Field`. |
| `OnEditingDone` | `TNotifyEvent` | Fires after pending edits are flushed to `Field`. |
| `Slider.OnChange` | `TNotifyEvent` | Fires on the embedded `TModernSlider` when its value/range changes. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  DB, ModernDBSliderEdit;

procedure TForm1.SetupQuantitySlider(ADataSource: TDataSource);
begin
  DBSliderQuantity.DataSource := ADataSource;
  DBSliderQuantity.DataField := 'Quantity';
  DBSliderQuantity.Slider.Min := 0;
  DBSliderQuantity.Slider.Max := 100;
  DBSliderQuantity.Slider.RangeMode := False;
  DBSliderQuantity.SliderWidth := 110;
end;

procedure TForm1.SetQuantityInCode(AValue: Integer);
begin
  if not (DBSliderQuantity.DataSource.DataSet.State in dsEditModes) then
    DBSliderQuantity.DataSource.DataSet.Edit;
  DBSliderQuantity.Slider.Value := AValue;
  DBSliderQuantity.EditingDone;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Inherits `TModernImageIndexEditor` for `ImageIndex` and standard LCL `DataField` dropdown selection via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Text`, `Slider.Value`, and `Slider.EndValue` are not persisted to `.lfm` files, preventing live record values from leaking into form resources while preserving `Slider.Min`, `Slider.Max`, `Slider.RangeMode`, and visual settings.
- **Programmatic edits**: Assigning `Text` directly in code routes through `RealSetText` and is ignored unless the dataset is already in edit mode (`DataBinding.Editing`). Assigning `Slider.Value` or calling `Slider.SetRange` triggers `SliderChanged` → `BeginTextChange` (respecting `DataSource.AutoEdit` and reverting if browsing with `AutoEdit = False`). Call `DataSource.DataSet.Edit` explicitly when `AutoEdit = False`, then call `EditingDone` or `DataSet.Post` to commit.
- **Demo and tests**: Demonstrated in [ModernControlsDemo (`Data-aware fields`)](../Demo/README.md#data-aware-fields) and covered by [`moderndbchoices_test.lpr`](../tests/moderndbchoices_test.lpr).

## See Also

- [`TModernSliderEdit`](TModernSliderEdit.md) — non-data-aware slider editor
- [`TModernSlider`](TModernSlider.md) — standalone slider control
- [`TModernDBNumberBox`](TModernDBNumberBox.md) — data-aware formatted numeric editor
- [`TModernDBRating`](TModernDBRating.md) — data-aware rating control
- [ModernControls Component Index](README.md)
