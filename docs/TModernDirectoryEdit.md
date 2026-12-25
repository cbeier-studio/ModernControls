# TModernDirectoryEdit

A directory-path editor extending `TModernEditButton` whose embedded button opens an LCL `TSelectDirectoryDialog` and updates the chosen folder path. Use `TModernDirectoryEdit` for folder selection inputs in settings panels, project wizards, and export forms.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDirectoryEdit` ([`ModernDirectoryEdit.pas`](../ModernDirectoryEdit.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | Yes (inherited `ThemeManager` from [`TModernEditButton`](TModernEditButton.md)) |
| **HiDPI** | Inherited from [`TModernEditButton`](TModernEditButton.md) |

## Overview

- **Native folder selection dialog**: Clicking the embedded button (or pressing `ButtonShortCut`, default `F4`) calls `RunDialog`, creating and executing an LCL `TSelectDirectoryDialog`.
- **Smart initial directory**: Starts at `Directory` when it exists on disk, or falls back to `RootDir` (passing any non-existing `Directory` text as `Dialog.FileName`).
- **Hidden folders option**: When `ShowHidden = True`, automatically includes `ofForceShowHidden` in the dialog's `Options`.
- **Pre-commit hook**: Fires `OnAcceptDirectory(Self, Candidate)` before committing the chosen path, letting handlers adjust or reject (`Candidate := ''`) the selection.
- **Re-entrancy and lifetime guards**: Ignores nested `RunDialog` calls and protects against handlers that free the editor during dialog execution.

## Published Properties

Inherits all published properties from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md), and adds:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Directory` | `string` | `''` *(aliases `Text`, `stored False`)* | Current directory path displayed in the editor. |
| `DirectInput` | `Boolean` | `True` | Allows typing a folder path directly into the edit field when `True`. |
| `RootDir` | `string` | `''` | Default starting directory passed as `InitialDir` when `Directory` does not already exist. |
| `DialogTitle` | `string` | `''` | Custom title for the directory selection dialog. |
| `DialogOptions` | `TOpenOptions` | `DefaultOpenDialogOptions` | Standard LCL dialog option flags passed to `TSelectDirectoryDialog`. |
| `DialogOptionsEx` | `TOpenOptionsEx` | `[]` | Extended LCL dialog option flags passed to `TSelectDirectoryDialog`. |
| `ShowHidden` | `Boolean` | `False` | Adds `ofForceShowHidden` to the dialog options so hidden directories are shown. |

## Public Properties and Methods

Inherits all public properties and methods from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md), plus:

- `procedure RunDialog; virtual` — Opens `TSelectDirectoryDialog` (when enabled, writable, and not loading/designing/destroying), fires `OnAcceptDirectory`, and assigns the accepted folder to `Directory`.

## Events

Inherits all events from [`TModernEditButton`](TModernEditButton.md) (including `OnButtonClick`, `OnChange`, `OnValidate`), and adds:

| Event | Type | Description |
| --- | --- | --- |
| `OnAcceptDirectory` | `TAcceptFileNameEvent` | Fired after the user confirms the directory dialog (`procedure(Sender: TObject; var Value: string) of object`); clearing `Value` cancels the update. |

## Usage Example

```pascal
var
  DirEdit: TModernDirectoryEdit;
begin
  DirEdit := TModernDirectoryEdit.Create(Self);
  DirEdit.Parent := Self;
  DirEdit.DialogTitle := 'Select Output Folder';
  DirEdit.RootDir := GetUserDir;
  DirEdit.ShowHidden := False;
  DirEdit.OnAcceptDirectory := @AcceptOutputFolder;
end;
```

## Design-Time and Notes

- **Streaming**: `Directory` is marked `stored False` because it aliases `Text`, keeping `.lfm` serialization clean.
- **Button activation order**: Clicking the embedded button (or pressing `ButtonShortCut`) invokes `RunDialog` and then `OnButtonClick` if assigned.

## See Also

- [TModernFileNameEdit](TModernFileNameEdit.md)
- [TModernEditButton](TModernEditButton.md)
- [TModernEdit](TModernEdit.md)
- [ModernControls Component Index](README.md)
