# TModernFileNameEdit

A file-path editor extending `TModernEditButton` whose embedded button launches an LCL open, save, or picture dialog and populates the selected file path(s). Use `TModernFileNameEdit` for file selection inputs in forms, import/export dialogs, and configuration screens.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernFileNameEdit` ([`ModernFileNameEdit.pas`](../ModernFileNameEdit.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | Yes (inherited `ThemeManager` from [`TModernEditButton`](TModernEditButton.md)) |
| **HiDPI** | Inherited from [`TModernEditButton`](TModernEditButton.md) |

## Overview

- **Multiple LCL dialog modes**: Supports `dkOpen` (`TOpenDialog`), `dkSave` (`TSaveDialog`), `dkPictureOpen` (`TOpenPictureDialog`), and `dkPictureSave` (`TSavePictureDialog`) via `DialogKind`.
- **Multi-select support**: Copies `Dialog.Files` into `DialogFiles` after a confirmed dialog execution (useful when `ofAllowMultiSelect` is included in `DialogOptions`).
- **Pre-commit hook**: Fires `OnAcceptFileName(Self, Candidate)` before committing the chosen file name, allowing handlers to normalize, adjust, or reject (`Candidate := ''`) the selection.
- **Filter index persistence**: Updates `FilterIndex` to the filter chosen by the user in the dialog.
- **Re-entrancy and lifetime guards**: Prevents re-entering `RunDialog` while a dialog is already active and guards against handlers that destroy the control during `Execute` or `OnAcceptFileName`.

## Published Properties

Inherits all published properties from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md), and adds:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `FileName` | `string` | `''` *(aliases `Text`, `stored False`)* | Current file path displayed in the editor. |
| `DirectInput` | `Boolean` | `True` | Allows typing a file path directly into the edit field when `True`. |
| `DialogKind` | `TDialogKind` | `dkOpen` | Selects the LCL dialog class (`dkOpen`, `dkSave`, `dkPictureOpen`, `dkPictureSave`). |
| `DialogOptions` | `TOpenOptions` | `DefaultOpenDialogOptions` | Standard LCL dialog option flags passed to the file dialog. |
| `DialogOptionsEx` | `TOpenOptionsEx` | `[]` | Extended LCL dialog option flags passed to the file dialog. |
| `DialogTitle` | `string` | `''` | Custom dialog window title (uses OS/LCL default when empty). |
| `InitialDir` | `string` | `''` | Starting directory for the file dialog. |
| `Filter` | `string` | `''` | File filter specification (for example `'CSV files (*.csv)\|*.csv\|All files\|*.*'`). |
| `FilterIndex` | `Integer` | `1` | 1-based active filter index; updated from the dialog on acceptance. |
| `DefaultExt` | `string` | `''` | Default file extension appended when omitted by the user. |

## Public Properties and Methods

Inherits all public properties and methods from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md), plus:

- `procedure RunDialog; virtual` — Opens the configured file dialog (when enabled, writable, and not loading/designing/destroying), fires `OnAcceptFileName`, updates `DialogFiles` and `FilterIndex`, and sets `FileName`.
- `property DialogFiles: TStrings` *(read-only)* — List of file paths returned by the most recent accepted dialog execution.

## Events

Inherits all events from [`TModernEditButton`](TModernEditButton.md) (including `OnButtonClick`, `OnChange`, `OnValidate`), and adds:

| Event | Type | Description |
| --- | --- | --- |
| `OnAcceptFileName` | `TAcceptFileNameEvent` | Fired after the user confirms the file dialog (`procedure(Sender: TObject; var Value: string) of object`); clearing `Value` cancels the update. |

## Usage Example

```pascal
var
  FileEdit: TModernFileNameEdit;
begin
  FileEdit := TModernFileNameEdit.Create(Self);
  FileEdit.Parent := Self;
  FileEdit.DialogKind := dkOpen;
  FileEdit.DialogTitle := 'Choose CSV File';
  FileEdit.Filter := 'CSV Files (*.csv)|*.csv|All Files (*.*)|*.*';
  FileEdit.DefaultExt := 'csv';
  FileEdit.OnAcceptFileName := @AcceptCsvFile;
end;
```

## Design-Time and Notes

- **Streaming**: `FileName` is marked `stored False` because it directly reads and writes `Text`, avoiding duplicate `.lfm` entries.
- **Button activation order**: Clicking the embedded button (or pressing `ButtonShortCut`, default `F4`) triggers `RunDialog` and then `OnButtonClick` if assigned.

## See Also

- [TModernDirectoryEdit](TModernDirectoryEdit.md)
- [TModernEditButton](TModernEditButton.md)
- [TModernEdit](TModernEdit.md)
- [ModernControls Component Index](README.md)
