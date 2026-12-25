# TModernDBChipsPanel

Data-aware scrollable chip panel that binds its chip captions (`Items`) to a string or memo dataset field via `DataSource` and `DataField` using `DelimitedText` encoding. Displays record tags in wrapping rows or a horizontal strip while keeping chip selection and visual styling local to the UI.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBChipsPanel` ([`ModernDBChipsPanel.pas`](../ModernDBChipsPanel.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernChipsPanel`](TModernChipsPanel.md) → `TCustomModernChips` → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernChipsPanel` DPI scaling (`Scale96ToFont` for `ChipSpacing`, `ChipPadding`, `ChipCornerRadius`, viewport inset, and child chip metrics; `GetCanvasScaleFactor` for antialiased pill rendering) |

## Overview

- **Dataset binding**: Connects to `DataSource` and `DataField` through `TModernFieldBinding` (`FBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading, `DelimitedText` encoding, and NULL handling**:
  - When `Field = nil` or `Field.IsNull`, calls `Items.Clear` (displaying no chips).
  - Otherwise assigns `DelimitedText := Field.AsString`, parsing chips using `Delimiter` (default `','`) and standard `"` quoting so values containing the delimiter round-trip accurately.
  - Chip selection (`Selectable`, `MultiSelect`, `SelectedChips`) and chip appearance (`ColorMode`, `ColorPalette`, `Chip.ColorIndex`) are local UI state and are not stored in the dataset field.
- **`DataSource.AutoEdit` and `ReadOnly`**: Modifying `Items` (such as removing a `Removable` chip, calling `AddChip`, `DeleteChip`, `Clear`, mutating `Items`, or assigning `DelimitedText`) invokes `AcceptValueChange`, automatically placing the dataset into edit mode when `DataSource.AutoEdit` is `True`. Mutations are rejected—and `Items` immediately rolls back via `FBinding.Reset`—whenever `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, the dataset/field cannot be modified, or `DataSource.AutoEdit = False` while browsing.
- **Immediate commit, field-size validation, and cancel lifecycle**:
  - Every accepted modification to `Items` marks the binding modified and flushes immediately (`FBinding.Changed; FBinding.Flush;`).
  - `StoreField` verifies target binding stability (`FBinding.CheckTarget`). When `Items.Count = 0`, calls `Field.Clear` (writing `NULL`). Otherwise encodes `DelimitedText`; for `ftString` and `ftFixedChar` fields with `Field.Size > 0`, raises `EDatabaseError('The chips exceed the field size.')` if `Length(Encoded) > Field.Size`, and writes `Field.AsString := Encoded`.
  - If writing or length validation raises an exception, `FBinding.Reset` restores `Items` from the field and re-raises.
  - Use `DataSet.Post` to save the record or `DataSet.Cancel` to revert and reload from `Field`.
- **Inherited visual features**: Supports `Layout` (`mclWrap` / `mclHorizontal`), `ChipKind`, `ChipCornerRadius`, `ChipPadding`, `ChipSpacing`, `Selectable`, `MultiSelect`, `ColorMode`, `ColorPalette`, `Delimiter`, `MaxChips`, `AutoSize`, embedded `TModernScrollBox`, and `ThemeManager`.

## Published Properties

Inherits all published properties from [`TModernChipsPanel`](TModernChipsPanel.md) (`Layout`, `ChipKind`, `ChipCornerRadius`, `ChipPadding`, `ChipSpacing`, `Selectable`, `MultiSelect`, `ColorMode`, `ColorPalette`, `AutoSize`, `Delimiter`, `DelimitedText` (`stored False`), `MaxChips`, `SelectedBorderColor`, `SelectedFillColor`, `SelectedTextColor`, `UnselectedBorderColor`, `UnselectedFillColor`, `UnselectedTextColor`, `ThemeManager`, `Color`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the chips panel. |
| `DataField` | `string` | `''` | Name of the string/memo field in `DataSource.DataSet` storing the delimited chip list. |
| `ReadOnly` | `Boolean` | `False` | Prevents mutating the bound field through this control when `True` (maps to `FBinding.ReadOnly`). |
| `Items` | `TStrings` | *(empty)* | Chip captions synchronized with the bound field (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

In addition to public members inherited from [`TModernChipsPanel`](TModernChipsPanel.md) (`AddChip`, `DeleteChip`, `Clear`, `SelectedChips`, `SelectedIDs`, `ClearSelection`, `SelectByCaption`, `SelectByCaptions`, `SelectByID`, `SelectByIDs`, `ToJSONArray`, `FromJSONArray`, `ToCSV`, `FromCSV`, `Chips[Index]`):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `FBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `FBinding`. |

## Events

Inherits all events from [`TModernChipsPanel`](TModernChipsPanel.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires after an accepted `Items` change or record load updates the chip list. |
| `OnChipClick` | `TModernChipClickEvent` | Fires when a chip is clicked, passing its `Index` and `TModernChip` reference. |
| `OnChipAdded` / `OnChipRemoved` | `TModernChipClickEvent` | Fires when child chips are added or removed. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit. |

## Usage Example

```pascal
uses
  DB, ModernChips, ModernDBChipsPanel;

procedure TForm1.SetupTagsPanel(ADataSource: TDataSource);
begin
  DBChipsPanelTags.DataSource := ADataSource;
  DBChipsPanelTags.DataField := 'Tags';
  DBChipsPanelTags.Delimiter := ',';
  DBChipsPanelTags.Layout := mclWrap;
  DBChipsPanelTags.ChipKind := mckAssist;
  DBChipsPanelTags.Selectable := False;
end;

procedure TForm1.ClearTagsInCode;
begin
  if not (DBChipsPanelTags.DataSource.DataSet.State in dsEditModes) then
    DBChipsPanelTags.DataSource.DataSet.Edit;
  DBChipsPanelTags.Items.Clear; // Clears the bound field to NULL
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Standard LCL `DataField` dropdown selection works via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Items` and `DelimitedText` are marked `stored False` so live record chips are never persisted into `.lfm` files.
- **Pairing with `TModernDBChipsEdit`**: When binding both `TModernDBChipsPanel` and [`TModernDBChipsEdit`](TModernDBChipsEdit.md) to the same field, keep the same `Delimiter` (default `','`) on both controls.
- **Programmatic edits**: Modifying `Items`, calling `AddChip`/`DeleteChip`/`Clear`, or assigning `DelimitedText` invokes `AcceptValueChange` and flushes immediately. If `DataSource.AutoEdit` is `False`, call `DataSource.DataSet.Edit` before changing chips in code.
- **Demo and tests**: Demonstrated in [ModernControlsDemo (`Data-aware fields`)](../Demo/README.md#data-aware-fields) and covered by [`moderndbchoices_test.lpr`](../tests/moderndbchoices_test.lpr).

## See Also

- [`TModernChipsPanel`](TModernChipsPanel.md) — non-data-aware scrollable chips panel
- [`TModernDBChipsEdit`](TModernDBChipsEdit.md) — data-aware chips input editor
- [`TModernDBListBox`](TModernDBListBox.md) — data-aware single-selection list box
- [ModernControls Component Index](README.md)
