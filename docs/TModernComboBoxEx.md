# TModernComboBoxEx

Extended combo box descending from `TModernComboBox` that adds per-item icons, selected icons, overlay icons, hierarchical indentation, and `TComboBoxEx`-compatible extended styles and auto-complete suggestion options. Use it when drop-down items need icons or tree-like indentation.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernComboBoxEx` ([`ModernComboBoxEx.pas`](../ModernComboBoxEx.pas)) |
| **Palette** | `ModernControls Lists` |
| **Inherits from** | [TModernComboBox](TModernComboBox.md) → `TCustomModernComboBox` → [TModernEditButton](TModernEditButton.md) → `TCustomModernMaskEdit` → [TModernEdit](TModernEdit.md) → `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Resolves scaled icons via `Images.ResolutionForPPI[ImageWidth, Scale96ToFont(96), GetCanvasScaleFactor]`; scales item indentation (`12` logical px per indent level), icon gaps, row height, and minimum control height. |

## Overview

- Manages rich items through the `ItemsEx` collection (`TModernComboExItems`), where each `TModernComboExItem` carries `Caption`, `ImageIndex`, `SelectedImageIndex`, `OverlayImageIndex`, `Indent`, and `Data`.
- Automatically synchronizes `Items` from `ItemsEx` using stable collection item IDs, preserving item metadata and selection even when `Sorted` is `True` or items are reordered.
- Paints the selected item's icon (falling back from `SelectedImageIndex` to `ImageIndex`) and optional `OverlayImageIndex` in both the edit area and the drop-down rows, with RTL alignment support. In the edit area, the overlay uses the same native list resolution as the selected icon.
- Supports `AutoCompleteOptions` from LCL's `ComboEx` unit, including live filtered suggestion popups (`acoAutoSuggest`), URL prefix filtering (`acoFilterPrefixes`), Tab acceptance (`acoUseTab`), arrow-key suggestion opening (`acoUpDownKeyDropsList`), RTL suggestion list (`acoRtlReading`), and an optional web-search row (`acoSearch`).
- Supports `StyleEx` flags (`csExCaseSensitive`, `csExNoEditImage`, `csExNoEditImageIndent`, `csExPathWordBreak`, `csExNoSizeLimit`).

## Types and Enumerations

### `TModernComboExItem`

Inherits from `TListControlItem` (which provides `Caption`, `ImageIndex`, and `Data`).

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Indent` | `Integer` | `0` | Indentation level in the drop-down list, clamped to `0..255` (`12` logical px per level). |
| `SelectedImageIndex` | `TImageIndex` | `-1` | Icon index from `Images` used when the item is selected (falls back to `ImageIndex` when invalid or `-1`). |
| `OverlayImageIndex` | `TImageIndex` | `-1` | Optional overlay icon drawn on top of the main item icon in both the edit box and drop-down list. |

### `TModernComboExItems`

Inherits from `TOwnedCollection` and owns `TModernComboExItem` instances.

- `constructor Create(AOwner: TPersistent);`
- `function Add: TModernComboExItem;`
- `function AddItem(const ACaption: string; AImageIndex: TImageIndex = -1; AOverlayImageIndex: TImageIndex = -1; ASelectedImageIndex: TImageIndex = -1; AIndent: Integer = 0; AData: Pointer = nil): TModernComboExItem;`
- `property Items[Index: Integer]: TModernComboExItem read GetItem; default;`

`AutoCompleteOptions` (`TAutoCompleteOptions`) and `StyleEx` (`TComboBoxExStyles`) are standard types from LCL's `ComboEx` unit.

## Published Properties

Inherits all published properties from [TModernComboBox](TModernComboBox.md) (including `Images`, `ImageWidth`, `Style`, `ItemIndex`, `Sorted`, `AutoComplete`, `DropDownCount`, and `ThemeManager`). Properties added or adjusted on `TModernComboBoxEx`:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ItemsEx` | `TModernComboExItems` | empty | Owned collection of extended combo items with captions, icon indices, indentation, and user data pointers. |
| `Items` | `TStrings` | — (`stored False`) | Synchronized mirror of `ItemsEx` captions; not streamed to `.lfm` and hidden in the Object Inspector at design time. |
| `AutoCompleteOptions` | `TAutoCompleteOptions` | `[acoAutoAppend]` | Controls extended completion behavior (`acoAutoAppend`, `acoAutoSuggest`, `acoUpDownKeyDropsList`, `acoFilterPrefixes`, `acoUseTab`, `acoRtlReading`, `acoSearch`). |
| `StyleEx` | `TComboBoxExStyles` | `[]` | Extended style flags (`csExCaseSensitive`, `csExNoEditImage`, `csExNoEditImageIndent`, `csExPathWordBreak`, `csExNoSizeLimit`). |

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Creates the control with `AutoCompleteOptions := [acoAutoAppend]` and an empty `ItemsEx` collection.
- `destructor Destroy; override;` — Frees `ItemsEx` and inherited resources.
- `function ItemExAt(Index: Integer): TModernComboExItem;` — Returns the `TModernComboExItem` corresponding to the visible/sorted `Items[Index]` position, or `nil` if out of range.

## Events

Inherits all events from [TModernComboBox](TModernComboBox.md) (`OnSelect`, `OnDropDown`, `OnCloseUp`, `OnGetItems`, `OnMeasureItem`, `OnDrawItem`, `OnChange`, `OnEditingDone`, `OnButtonClick`, and standard LCL events).

## Usage Example

```pascal
uses
  ComboEx, ModernComboBoxEx;

procedure TForm1.SetupComboEx;
var
  Combo: TModernComboBoxEx;
begin
  Combo := TModernComboBoxEx.Create(Self);
  Combo.Parent := Self;
  Combo.SetBounds(16, 16, 260, 32);
  Combo.Images := ImageList1;
  Combo.ThemeManager := ModernThemeManager1;
  Combo.ItemsEx.BeginUpdate;
  try
    Combo.ItemsEx.AddItem('Workspace', 0, -1, 1, 0);
    Combo.ItemsEx.AddItem('Source', 2, -1, 3, 1);
    Combo.ItemsEx.AddItem('Tests', 2, 4, 3, 1);
  finally
    Combo.ItemsEx.EndUpdate;
  end;
  Combo.ItemIndex := 0;
end;
```

## Design-Time and Notes

- In `ModernControlsReg.pas`, `Items` is hidden from the Lazarus Object Inspector via `THiddenPropertyEditor` so items are authored exclusively through `ItemsEx`.
- `TModernComboExItem.ImageIndex`, `SelectedImageIndex`, and `OverlayImageIndex` are registered with `TModernComboExImageIndexEditor`, displaying icon previews directly from the owning `TModernComboBoxEx.Images`.
- Unless `csExNoSizeLimit` is included in `StyleEx`, `ConstrainedResize` enforces a minimum height of `Scale96ToFont(16)`.
- When `acoSearch` and `acoAutoSuggest` are enabled, selecting the trailing search suggestion row opens a web search URL via `OpenURL`.

## See Also

- [TModernComboBox](TModernComboBox.md)
- [TModernColorBox](TModernColorBox.md)
- [TModernListBox](TModernListBox.md)
- [ModernControls Component Index](README.md)
