# TModernDBRating

Data-aware interactive rating control bound to a numeric dataset field via `DataSource` and `DataField`. Displays and edits whole- or half-step star, heart, or circle ratings with live hover preview, drag scrubbing, keyboard input, and immediate record buffer updates.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBRating` ([`ModernDBRating.pas`](../ModernDBRating.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernRating`](TModernRating.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernRating` DPI scaling (`Scale96ToForm` for `SymbolSize`, `SymbolSpacing`, `BorderWidth`, and focus padding; SDF-antialiased symbol rasterization at `Round(SymbolSize * EffectiveCanvasScale)` device pixels) |

## Overview

- **Dataset binding**: Connects to `DataSource` and `DataField` through `TModernFieldBinding` (`FBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - Synchronizes `inherited ReadOnly := not FBinding.CanWrite` on every load so hover preview and pointer/keyboard edits are disabled automatically when the bound field cannot be modified.
  - When `Field = nil` or `Field.IsNull`, displays `Value := 0` (all symbols unfilled).
  - Otherwise loads `Field.AsFloat`, normalized to `0.0..Max` in `0.5` increments when `AllowHalf = True` or `1.0` increments when `AllowHalf = False`.
- **`DataSource.AutoEdit` and `ReadOnly`**: Clicking, dragging, pressing keyboard rating shortcuts, or assigning `Value` invokes `AcceptValueChange`, automatically placing the dataset into edit mode when `DataSource.AutoEdit` is `True`. Edits are rejected—and the displayed value reverts via `FBinding.Reset`—whenever `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, the dataset/field cannot be modified, or `DataSource.AutoEdit = False` while browsing.
- **Immediate commit and cancel lifecycle**:
  - Every accepted rating change marks the binding modified and flushes immediately (`FBinding.Changed; FBinding.Flush;`).
  - `StoreField` verifies target binding stability (`FBinding.CheckTarget`) and writes `Field.AsFloat := Value` (clearing via `AllowClear` writes `0`, not `NULL`).
  - If writing raises an exception, `FBinding.Reset` restores the previous value from the field and re-raises.
  - Use `DataSet.Post` to save the record or `DataSet.Cancel` to revert and reload from `Field`.
- **Inherited visual features**: Supports `Symbol` (`mrsStar`, `mrsHeart`, `mrsCircle`), `Max` (`3..5`), `AllowHalf`, `AllowClear`, `SymbolSize`, `SymbolSpacing`, `ActiveColor`, `InactiveColor`, `HoverColor`, `BorderColor`, `BorderWidth`, `DisabledColor`, `ShowFocus`, `FocusColor`, `ThemeManager`, `AutoSize`, and RTL layout.

## Published Properties

Inherits all published properties from [`TModernRating`](TModernRating.md) (`Symbol`, `Max`, `AllowHalf`, `AllowClear`, `SymbolSize`, `SymbolSpacing`, `ActiveColor`, `InactiveColor`, `HoverColor`, `BorderColor`, `BorderWidth`, `DisabledColor`, `ShowFocus`, `FocusColor`, `ThemeManager`, `AutoSize`, `Color`, `ParentColor`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the rating control. |
| `DataField` | `string` | `''` | Name of the numeric field in `DataSource.DataSet` to display and edit. |
| `ReadOnly` | `Boolean` | `False` | Prevents editing through this control when `True` (maps to `FBinding.ReadOnly` and disables hover preview). |
| `Value` | `Double` | `0.0` | Current normalized rating (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

In addition to public members inherited from [`TModernRating`](TModernRating.md) (`BeginUpdate`, `EndUpdate`, `RatingAt`, `SymbolRect`, `HoverValue`, `ShowFocusBorder`):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `FBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `FBinding`. |

## Events

Inherits all events from [`TModernRating`](TModernRating.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires after an accepted rating change or record load modifies `Value`. Suppressed when a rejected edit rolls back. |
| `OnClick` | `TNotifyEvent` | Standard click event. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  DB, ModernRating, ModernDBRating;

procedure TForm1.SetupScoreRating(ADataSource: TDataSource);
begin
  DBRatingScore.DataSource := ADataSource;
  DBRatingScore.DataField := 'Rating';
  DBRatingScore.Symbol := mrsStar;
  DBRatingScore.Max := 5;
  DBRatingScore.AllowHalf := True;
  DBRatingScore.AllowClear := True;
end;

procedure TForm1.SetFourStarsInCode;
begin
  if not (DBRatingScore.DataSource.DataSet.State in dsEditModes) then
    DBRatingScore.DataSource.DataSet.Edit;
  DBRatingScore.Value := 4.0;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Standard LCL `DataField` dropdown selection works via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Value` is marked `stored False` so live record ratings are never saved into `.lfm` files.
- **Numeric field types**: `StoreField` writes via `Field.AsFloat`. Bind to a floating-point or BCD field when `AllowHalf = True`; integer fields are suitable when `AllowHalf = False`.
- **Programmatic edits**: Assigning `Value` invokes `AcceptValueChange` and flushes immediately. If `DataSource.AutoEdit` is `False`, call `DataSource.DataSet.Edit` before updating `Value` in code.
- **Demo and tests**: Demonstrated in [ModernControlsDemo (`Data-aware fields`)](../Demo/README.md#data-aware-fields) and covered by [`moderndbchoices_test.lpr`](../tests/moderndbchoices_test.lpr).

## See Also

- [`TModernRating`](TModernRating.md) — non-data-aware rating control
- [`TModernDBSliderEdit`](TModernDBSliderEdit.md) — data-aware numeric slider editor
- [`TModernDBNumberBox`](TModernDBNumberBox.md) — data-aware numeric text editor
- [`TModernDBSwitch`](TModernDBSwitch.md) — data-aware toggle switch
- [ModernControls Component Index](README.md)
