# TModernDBSwitch

Data-aware pill-shaped toggle switch bound to a boolean dataset field via `DataSource` and `DataField`. Use it instead of [`TModernDBCheckBox`](TModernDBCheckBox.md) for strictly two-state on/off boolean fields where a toggle switch communicates the setting more clearly.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBSwitch` ([`ModernDBSwitch.pas`](../ModernDBSwitch.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernSwitch`](TModernSwitch.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernSwitch` DPI scaling (`Scale96ToFont` for track `48×22`, default bounds `56×32`, thumb inset, focus border width, and caption gap; `GetCanvasScaleFactor` for antialiased pill rendering) |

## Overview

- **Dataset binding**: Connects to `DataSource` and `DataField` through `TModernFieldBinding` (`FBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - Loads `Checked := (Field <> nil) and not Field.IsNull and Field.AsBoolean`.
  - Both unbound (`Field = nil`) and `NULL` (`Field.IsNull`) fields display as off (`Checked = False`).
- **`DataSource.AutoEdit` and `ReadOnly`**: Toggling the switch (clicking the track or caption, pressing `Space`, or assigning `Checked`) invokes `AcceptValueChange`, automatically placing the dataset into edit mode when `DataSource.AutoEdit` is `True`. Toggles are rejected—and `Checked` immediately reverts via `FBinding.Reset`—whenever `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, the dataset/field cannot be modified, or `DataSource.AutoEdit = False` while browsing.
- **Immediate commit and cancel lifecycle**:
  - Every accepted toggle marks the binding modified and flushes immediately (`FBinding.Changed; FBinding.Flush;`).
  - `StoreField` verifies target binding stability (`FBinding.CheckTarget`) and writes `Field.AsBoolean := Checked`.
  - If writing raises an exception, `FBinding.Reset` restores the previous state from the field and re-raises.
  - Use `DataSet.Post` to save the record or `DataSet.Cancel` to revert and reload from `Field`.
- **Inherited visual features**: Supports `ThemeManager`, optional state captions (`ShowCaption`, `CaptionChecked`, `CaptionUnchecked`, `Layout`), `AutoSize`, `Transparent`, `CheckedColor`, `UncheckedColor`, `ThumbColor`, `DisabledColor`, `ShowFocusBorder`, `FocusColor`, and RTL layout.

## Published Properties

Inherits all published properties from [`TModernSwitch`](TModernSwitch.md) (`ThemeManager`, `CheckedColor`, `UncheckedColor`, `ThumbColor`, `DisabledColor`, `ShowFocusBorder`, `FocusColor`, `AutoSize`, `ShowCaption`, `CaptionChecked`, `CaptionUnchecked`, `Layout`, `Color`, `ParentColor`, `Transparent`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the switch. |
| `DataField` | `string` | `''` | Name of the boolean field in `DataSource.DataSet` to display and edit. |
| `ReadOnly` | `Boolean` | `False` | Prevents toggling the bound field through this control when `True` (maps to `FBinding.ReadOnly`). |
| `Checked` | `Boolean` | `False` | Current on/off state of the switch (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

In addition to public members inherited from [`TModernSwitch`](TModernSwitch.md) (`Click`):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `FBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `FBinding`. |

## Events

Inherits all events from [`TModernSwitch`](TModernSwitch.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires after an accepted toggle or record load changes `Checked`. Suppressed when a rejected toggle rolls back. |
| `OnClick` | `TNotifyEvent` | Fires when the switch (or its caption label) is clicked or toggled via `Space`. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  DB, ModernSwitch, ModernDBSwitch;

procedure TForm1.SetupPublishedSwitch(ADataSource: TDataSource);
begin
  DBSwitchPublished.DataSource := ADataSource;
  DBSwitchPublished.DataField := 'Published';
  DBSwitchPublished.ShowCaption := True;
  DBSwitchPublished.CaptionChecked := 'Published';
  DBSwitchPublished.CaptionUnchecked := 'Draft';
  DBSwitchPublished.Layout := mslRight;
end;

procedure TForm1.PublishInCode;
begin
  if not (DBSwitchPublished.DataSource.DataSet.State in dsEditModes) then
    DBSwitchPublished.DataSource.DataSet.Edit;
  DBSwitchPublished.Checked := True;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Standard LCL `DataField` dropdown selection works via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Checked` is marked `stored False` so live record states are never saved into `.lfm` files.
- **Boolean fields vs. custom string flags**: `TModernDBSwitch` reads and writes `Field.AsBoolean` directly and displays `NULL` as off. If you need custom string-encoded flags (such as `'Y'`/`'N'`) or tri-state `NULL` editing (`cbGrayed`), use [`TModernDBCheckBox`](TModernDBCheckBox.md).
- **Programmatic edits**: Assigning `Checked` invokes `AcceptValueChange` and flushes immediately. If `DataSource.AutoEdit` is `False`, call `DataSource.DataSet.Edit` before updating `Checked` in code.
- **Demo and tests**: Demonstrated in [ModernControlsDemo (`Data-aware fields`)](../Demo/README.md#data-aware-fields) and covered by [`moderndbchoices_test.lpr`](../tests/moderndbchoices_test.lpr).

## See Also

- [`TModernSwitch`](TModernSwitch.md) — non-data-aware toggle switch
- [`TModernDBCheckBox`](TModernDBCheckBox.md) — data-aware checkbox with tri-state `NULL` and custom text mapping
- [`TModernDBRadioGroup`](TModernDBRadioGroup.md) — data-aware radio button group
- [ModernControls Component Index](README.md)
