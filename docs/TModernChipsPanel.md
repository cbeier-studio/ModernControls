# TModernChipsPanel

Scrollable container control that displays and manages a collection of `TModernChip` items in either a multi-line wrapping layout or a single-line horizontal strip, with single- or multi-select filtering, palette color modes, and JSON/CSV serialization. Use it for tag lists, filter bars, and selectable category chips.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernChips` ([`ModernChips.pas`](../ModernChips.pas)) |
| **Palette** | `ModernControls Lists` |
| **Inherits from** | `TCustomModernChips` → `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `ChipSpacing`, `ChipPadding`, `ChipCornerRadius`, viewport inset (`4`), and child chip metrics via `Scale96ToFont`; child `TModernChip` items use `GetCanvasScaleFactor` for antialiased rounded pills and shadows. |

## Overview

- Automatically creates, styles, lays out, and synchronizes child `TModernChip` controls from `Items` (or via `AddChip` / `DeleteChip` / `DelimitedText` / `FromJSONArray` / `FromCSV`).
- Supports two layouts inside an embedded `TModernScrollBox`: wrapping multi-row with vertical scrolling (`mclWrap`) or single-row with horizontal scrolling (`mclHorizontal`).
- Defaults to `ChipKind = mckFilter` and `Selectable = True`, allowing users to toggle selection by clicking chips or pressing `Space`/`Enter` when focused.
- Supports single-select (`MultiSelect = False`, mutually exclusive) and multi-select (`MultiSelect = True`) modes, with query and programmatic selection helpers by caption or `ID`.
- Supports per-state color overrides (`Selected*Color` / `Unselected*Color`) or cycling custom fill colors across selected chips via `ColorMode = mccPalette` and `ColorPalette`.
- Supports `AutoSize` height adjustment (preserving `Width`) so wrapped chip panels automatically grow or shrink vertically to fit their rows.

## Types and Enumerations

```pascal
TModernChipKind = (mckAssist, mckFilter, mckInput, mckSuggestion);
TModernChipsLayout = (mclWrap, mclHorizontal);
TModernChipColorMode = (mccSingleColor, mccPalette);

TModernChipClickEvent = procedure(Sender: TObject; Index: Integer;
  Chip: TModernChip) of object;

TModernChipArray = array of TModernChip;
TModernChipIDs = array of string;
```

- `TModernChipColor` (`TCollectionItem`): Single palette color item exposing published `Color: TColor` (default `clDefault`).
- `TModernChipColors` (`TOwnedCollection`): Collection of `TModernChipColor` items with `Add: TModernChipColor` and default `Items[Index: Integer]: TModernChipColor`.

## Published Properties

Includes properties introduced by `TModernChipsPanel` and inherited from `TCustomModernChips`:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Layout` | `TModernChipsLayout` | `mclWrap` | Arranges chips in wrapping rows (`mclWrap`, vertical scroll) or a single horizontal row (`mclHorizontal`, horizontal scroll). |
| `ChipKind` | `TModernChipKind` | `mckFilter` | Kind applied to all managed chips (`mckAssist`, `mckFilter`, `mckInput`, `mckSuggestion`). `mckFilter` toggles `Selected` on click and displays a checkmark when selected. |
| `ChipCornerRadius` | `Integer` | `8` | Logical corner radius applied to every child chip (minimum `0`). |
| `ChipPadding` | `Integer` | `12` | Logical horizontal inner padding applied to every child chip (minimum `0`). |
| `ChipSpacing` | `Integer` | `4` | Logical horizontal and vertical gap between chips (minimum `0`). |
| `Selectable` | `Boolean` | `True` | Enables chip selection. Setting `False` immediately clears all selected chips. |
| `MultiSelect` | `Boolean` | `False` | Allows multiple chips to be selected concurrently. Setting `False` keeps only the first selected chip. |
| `ColorMode` | `TModernChipColorMode` | `mccSingleColor` | `mccSingleColor` uses theme/state colors; `mccPalette` cycles `ColorPalette` fill colors for selected chips (using `Chip.ColorIndex` if `>= 0`, else `Chip.Index mod Count`). |
| `ColorPalette` | `TModernChipColors` | empty | Collection of colors used when `ColorMode = mccPalette`. |
| `AutoSize` | `Boolean` | `False` | Automatically adjusts panel height to fit laid-out chips while keeping `Width` unchanged. |
| `Items` | `TStrings` | empty | Chip captions; adding/removing/reordering items synchronizes child `TModernChip` controls. Each new chip defaults its `ID` to its caption. |
| `DelimitedText` | `string` | `''` (`stored False`) | Convenience getter/setter for `Items` formatted with `Delimiter` and `"` quoting. |
| `Delimiter` | `Char` | `','` | Delimiter used by `DelimitedText`, `ToCSV`, and `FromCSV` (rejects `#0`, `#10`, `#13`, `'"'`). |
| `MaxChips` | `Integer` | `0` | Maximum allowed chip count (`0` means unlimited). Excess items are trimmed when reduced. |
| `SelectedBorderColor` | `TColor` | `clDefault` | Host-level border color override for selected chips (`clDefault` defers to theme/chip defaults). |
| `SelectedFillColor` | `TColor` | `clDefault` | Host-level fill color override for selected chips. |
| `SelectedTextColor` | `TColor` | `clDefault` | Host-level text/icon color override for selected chips. |
| `UnselectedBorderColor` | `TColor` | `clDefault` | Host-level border color override for unselected chips. |
| `UnselectedFillColor` | `TColor` | `clDefault` | Host-level fill color override for unselected chips. |
| `UnselectedTextColor` | `TColor` | `clDefault` | Host-level text/icon color override for unselected chips. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager binding, propagated to the internal `TModernScrollBox` viewport and all child chips. |
| `Color` | `TColor` | `clWindow` | Panel surface color when no theme is active. |

Also publishes standard LCL properties: `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `ParentFont`, `ParentColor`, `TabOrder`, `Visible`, `PopupMenu`, `Hint`, `ShowHint`, `ParentShowHint`.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Creates the panel (`320×104` initial bounds) with `ChipKind := mckFilter`, `Layout := mclWrap`, `Selectable := True`, and an internal `TModernScrollBox`.
- `destructor Destroy; override;`
- `function AddChip(const Value: string): Boolean; overload;` — Appends a chip with caption and `ID` set to `Value`; returns `False` if `MaxChips` is reached.
- `function AddChip(const Value, ID: string): Boolean; overload;` — Appends a chip with caption `Value` and explicit `ID`.
- `procedure DeleteChip(Index: Integer);` — Removes the chip at `Index`.
- `procedure Clear;` — Removes all chips.
- `function SelectedChips: TModernChipArray;` — Returns an array of all currently selected `TModernChip` instances.
- `function SelectedIDs: TModernChipIDs; overload;` — Returns an array of `ID` strings for all selected chips.
- `procedure SelectedIDs(Destination: TStrings); overload;` — Fills `Destination` with the `ID` strings of all selected chips.
- `procedure ClearSelection;` — Deselects all selected chips.
- `procedure SelectByCaption(const Value: string; Selected: Boolean = True);` — Selects or deselects chips matching `Value` (case-insensitive UTF-8 comparison).
- `procedure SelectByCaptions(Captions: TStrings);` — Selects all chips whose captions appear in `Captions`.
- `procedure SelectByID(const ID: string; Selected: Boolean = True);` — Selects or deselects chips matching `ID` (case-insensitive UTF-8 comparison).
- `procedure SelectByIDs(IDs: TStrings);` — Selects all chips whose `ID` values appear in `IDs`.
- `function ToJSONArray: string;` / `procedure FromJSONArray(const Value: string);` — Serializes/deserializes `Items` as a JSON array of strings (raises `EConvertError` on invalid input).
- `function ToCSV: string;` / `procedure FromCSV(const Value: string);` — Serializes/deserializes `Items` as a single CSV record using `Delimiter` (raises `EConvertError` if more than one record is provided).
- `property Chips[Index: Integer]: TModernChip read GetChip;` — Direct access to managed child `TModernChip` controls (for setting `Removable`, `Images`, `ImageIndex`, `ColorIndex`, `Data`, etc.).

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired after `Items` is modified. |
| `OnChipClick` | `TModernChipClickEvent` | Fired when a child chip is clicked, passing its `Index` and `Chip` reference. |
| `OnChipAdded` | `TModernChipClickEvent` | Fired for each newly created chip after `Items` changes at runtime. |
| `OnChipRemoved` | `TModernChipClickEvent` | Fired for each removed chip just before it is freed. |

Also publishes standard LCL mouse, keyboard, focus, resize, and context-menu events forwarded from the viewport and child chips: `OnClick`, `OnDblClick`, `OnContextPopup`, `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnKeyDown`, `OnKeyUp`, `OnKeyPress`, `OnUTF8KeyPress`, `OnEnter`, `OnExit`, `OnResize`, `OnChangeBounds`.

## Usage Example

```pascal
uses
  ModernChips;

procedure TForm1.CreateFilterChips;
var
  Panel: TModernChipsPanel;
begin
  Panel := TModernChipsPanel.Create(Self);
  Panel.Parent := Self;
  Panel.SetBounds(16, 16, 360, 80);
  Panel.ThemeManager := ModernThemeManager1;
  Panel.Layout := mclWrap;
  Panel.ChipKind := mckFilter;
  Panel.MultiSelect := True;
  Panel.AutoSize := True;
  Panel.AddChip('Open', 'open');
  Panel.AddChip('In Progress', 'in_progress');
  Panel.AddChip('Closed', 'closed');
  Panel.SelectByID('open');
  Panel.OnChipClick := @FilterChipClick;
end;
```

## Design-Time and Notes

- When a child chip's `Removable` property is enabled and the user clicks its close button (or presses `Delete`/`Backspace` while focused), removal is queued asynchronously (`Application.QueueAsyncCall`) so the chip's input handler completes safely before deletion.
- Internal viewport controls (`TModernScrollBox`) and dynamically created chips are excluded from `.lfm` child streaming (`GetChildren`); only `Items` and panel properties are streamed.
- When a child chip receives keyboard focus inside `TModernChipsPanel`, the internal `TModernScrollBox` automatically scrolls it into view (`ScrollInView`).

## See Also

- [TModernChip](TModernChip.md)
- [TModernChipsEdit](TModernChipsEdit.md)
- [TModernScrollBox](TModernScrollBox.md)
- [ModernControls Component Index](README.md)
