# TModernDBMemo

Data-aware multi-line text editor bound to a text or memo dataset field via `DataSource` and `DataField`. Use it instead of `TDBMemo` when you want ModernControls theming, rounded corners, themed `TModernScrollBar` scrollbars, word wrapping, optional auto-height sizing, and full HiDPI custom painting.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBMemo` ([`ModernDBMemo.pas`](../ModernDBMemo.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernMemo`](TModernMemo.md) → `TCustomControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernMemo` DPI scaling (`Scale96ToFont` for corner radius, borders, and metrics, `GetCanvasScaleFactor` for rounded frame rasterization, and HiDPI-aware embedded `TModernScrollBar` instances) |

## Overview

- **Dataset binding**: Connects to `DataSource` and `DataField` through `TModernFieldBinding` (`FBinding`), responding to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Field loading and NULL handling**:
  - Clears undo history whenever a record loads.
  - When `Field = nil` or `Field.IsNull`, sets `Text := ''`.
  - Otherwise loads `Field.Text` if `Field.OnGetText` is assigned, or `Field.AsString` directly (ensuring full memo/BLOB text loads instead of a placeholder like `(MEMO)`).
- **`DataSource.AutoEdit` and `ReadOnly`**: Interactive edits (typing, pasting, cutting) invoke `CanChangeText(True)`, which calls `FBinding.BeginChange` and automatically puts the dataset into edit mode when `DataSource.AutoEdit` is `True`. The underlying memo becomes read-only whenever `ReadOnly = True`, the dataset is inactive, `Field = nil`, `Field.FieldKind <> fkData`, `Field.DataType = ftAutoInc`, or the dataset/field cannot be modified.
- **Commit and cancel lifecycle**:
  - Commits pending edits on focus exit (`DoExit`), explicit `EditingDone`, or `DataSet.Post` (`StoreField`). Note that pressing `Enter` inserts a newline while `WantReturns` is `True` (default) rather than committing.
  - `StoreField` verifies target binding stability via `FBinding.CheckTarget`, then writes `Field.Text := Text` if `Field.OnSetText` is assigned, otherwise `Field.AsString := Text`.
  - Pressing `Esc` while changes are pending (`FBinding.Pending`) calls `Reset` and consumes the key. `DataSet.Cancel` discards edits and reloads the field.
- **Inherited visual features**: Supports `ThemeManager`, `WordWrap`, `ScrollBars` (`ssAutoVertical` by default), `AutoHeight`, `MinLines`, `MaxLines`, `WantReturns`, `WantTabs`, `MaxLength`, `Padding`, `RoundedCorners`, `CornerRadius`, `BorderColor`, `FocusColor`, `SelectionColor`, and `SelectionTextColor`.

## Published Properties

Inherits all published properties from [`TModernMemo`](TModernMemo.md) (`ThemeManager`, `WordWrap`, `ScrollBars`, `AutoHeight`, `MinLines`, `MaxLines`, `WantReturns`, `WantTabs`, `MaxLength`, `Padding`, `RoundedCorners`, `CornerRadius`, `BorderColor`, `FocusColor`, `SelectionColor`, `SelectionTextColor`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the memo. |
| `DataField` | `string` | `''` | Name of the memo or string field in `DataSource.DataSet`. |
| `ReadOnly` | `Boolean` | `False` | Prevents editing through this control when `True` (maps to `FBinding.ReadOnly`). |
| `Lines` | `TStrings` | empty | Multi-line text lines (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

In addition to public members inherited from [`TModernMemo`](TModernMemo.md) (`Text`, `SelStart`, `SelLength`, `SelText`, `SelectAll`, `CopyToClipboard`, `CutToClipboard`, `PasteFromClipboard`, `Undo`, `Redo`, `ClearUndo`):

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `Reset` | `procedure Reset;` | Calls `FBinding.Reset` to discard uncommitted edits and reload from `Field`. |
| `EditingDone` | `procedure EditingDone; override;` | Flushes pending edits to the dataset (`FBinding.Flush`) and triggers `OnEditingDone`. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `FBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `FBinding`. |

## Events

Inherits all events from [`TModernMemo`](TModernMemo.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fires whenever the memo text changes. |
| `OnEditingDone` | `TNotifyEvent` | Fires after `EditingDone` flushes pending edits to the field. |
| `OnEnter` / `OnExit` | `TNotifyEvent` | Fires on focus entry and exit (after flushing on exit). |
| `OnKeyDown` / `OnKeyUp` / `OnKeyPress` / `OnUTF8KeyPress` | Standard LCL key events | Keyboard interaction events. |

## Usage Example

```pascal
uses
  DB, StdCtrls, ModernDBMemo;

procedure TForm1.SetupNotesMemo(ADataSource: TDataSource);
begin
  DBMemoNotes.DataSource := ADataSource;
  DBMemoNotes.DataField := 'NOTES';
  DBMemoNotes.WordWrap := True;
  DBMemoNotes.ScrollBars := ssAutoVertical;
  DBMemoNotes.MaxLength := 4000;
end;

procedure TForm1.AppendTimestampNote;
begin
  if not (DBMemoNotes.DataSource.DataSet.State in dsEditModes) then
    DBMemoNotes.DataSource.DataSet.Edit;
  DBMemoNotes.Lines.Add('Reviewed on ' + DateToStr(Date));
  DBMemoNotes.EditingDone;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Standard LCL `DataField` dropdown selection works via `CM_GETDATALINK`.
- **`.lfm` streaming**: `Lines` is marked `stored False` so live dataset text is never persisted to `.lfm` files.
- **Programmatic edits**: Non-interactive edits (`Text := ...`, `Lines.Text := ...`, `Lines.Add(...)`) check `CanChangeText(False)`, which requires `FBinding.Editing` to already be `True`. Put the dataset into edit mode (`DataSource.DataSet.Edit`) before modifying `Text` or `Lines` in code.

## See Also

- [`TModernMemo`](TModernMemo.md) — non-data-aware multi-line text editor
- [`TModernDBEdit`](TModernDBEdit.md) — data-aware single-line text editor
- [`TModernDBText`](TModernDBText.md) — read-only data-aware label
- [ModernControls Component Index](README.md)
