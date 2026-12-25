# TModernCheckList

Theme-aware check list box descending from `TModernListBox` with per-item tri-state checkboxes, vetoable check transitions, per-item enabled flags, non-checkable section headers, bulk check helpers, and HiDPI scaling. Use it as a themed replacement for `TCheckListBox`.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernCheckList` ([`ModernCheckList.pas`](../ModernCheckList.pas)) |
| **Palette** | `ModernControls Lists` |
| **Inherits from** | [TModernListBox](TModernListBox.md) → `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `CheckBoxSize`, `CheckBoxSpacing`, `CheckBoxCornerRadius`, checkbox hit-test margin (`2`), stroke widths, and automatic row height (`Max(inherited RowHeight, Scale96ToFont(CheckBoxSize) + Scale96ToFont(8))`) via `Scale96ToFont`. |

`Padding.Left`, `Top`, `Right` and `Bottom` default to zero. They inset the item viewport in logical pixels for painting, hit testing and scrolling.

The Designer shows the vertical scrollbar only when the items overflow.

## Overview

- Extends `TModernListBox` with a custom `TStrings` implementation that keeps per-item check state (`State`), enabled state (`ItemEnabled`), and section-header flag (`Header`) synchronized across `Insert`, `Delete`, `Move`, `Exchange`, `Clear`, `Assign`, and `Sorted`.
- Supports binary and tri-state (`AllowGrayed`) checkboxes rendered with `DrawModernCheckBox`, matching `TModernCheckBox` visuals and theme integration.
- Supports `Header[Index] := True` rows rendered bold with `HeaderBackgroundColor`/`HeaderColor` (or theme `GridHeaderColor`/`TextColor`), without checkboxes and excluded from check toggling and checked-item queries.
- Supports toggling via clicking the checkbox area (or anywhere on the row when `CheckOnClick = True`) and pressing `Space` on the active item.
- Provides vetoable `OnCheckChanging` before user toggles, followed by `TCheckListBox`-compatible `OnClickCheck` and indexed `OnItemCheck`.
- Provides convenience queries and batch helpers: `CheckedCount`, `CheckedItems`, `CheckedIndices`, `GetCheckedItems`, `CheckAll`, `UncheckAll`, `Toggle`, and `Exchange`.
- Integrates with owner-draw (`OnDrawItem`): automatically paints the checkbox prefix strip, adds `odChecked`/`odGrayed` to `AState`, and passes the remaining item text rect to the handler.

## Types and Enumerations

```pascal
TModernCheckListClickEvent = procedure(Sender: TObject; Index: Integer) of object;

TModernCheckListChangingEvent = procedure(Sender: TObject; Index: Integer;
  NewState: TCheckBoxState; var Allow: Boolean) of object;

TModernCheckListIndexArray = array of Integer;
```

## Published Properties

Inherits all published properties from [TModernListBox](TModernListBox.md) (including `ThemeManager`, `Items`, `ItemIndex`, `TopIndex`, `Columns`, `ItemHeight`, `MultiSelect`, `ExtendedSelect`, `Sorted`, `Options`, `ShowFocus`, `Border`, `RoundedCorners`, `CornerRadius`, `SelectionColor`, `SelectionTextColor`, and `Color`). Properties introduced on `TModernCheckList`:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AllowGrayed` | `Boolean` | `False` | Enables tri-state cycling (`cbUnchecked` → `cbChecked` → `cbGrayed` → `cbUnchecked`) for user toggles and `Toggle`. |
| `CheckOnClick` | `Boolean` | `False` | When `True`, left-clicking anywhere on an item row toggles its checkbox; when `False`, only clicking the checkbox area toggles it. |
| `ReadOnly` | `Boolean` | `False` | Prevents user mouse and `Space` key check toggles while still allowing list selection and scrolling. |
| `CheckBoxSize` | `Integer` | `16` | Logical width and height of each row's checkbox at 96 DPI, clamped to `10..32`. |
| `CheckBoxSpacing` | `Integer` | `8` | Logical horizontal gap between the checkbox and item text, clamped to `0..32`. |
| `CheckBoxCornerRadius` | `Integer` | `4` | Logical corner radius of each checkbox, clamped to `0..8`. |
| `CheckBoxColor` | `TColor` | `clWindow` | Unchecked checkbox fill color when no theme is active. |
| `CheckBoxBorderColor` | `TColor` | `clBtnShadow` | Unchecked checkbox border color when no theme is active. |
| `CheckBoxCheckedColor` | `TColor` | `clHighlight` | Checked/grayed checkbox fill and border color when no theme is active. |
| `CheckBoxMarkColor` | `TColor` | `clHighlightText` | Checkmark / grayed dash ink color when no theme is active. |
| `HeaderBackgroundColor` | `TColor` | `clInfoBk` | Background fill color for rows marked `Header[i] = True` when no theme is active (themed lists use `Palette.GridHeaderColor`). |
| `HeaderColor` | `TColor` | `clInfoText` | Text color for header rows when no theme is active. |

## Public Properties and Methods

In addition to all public members inherited from [TModernListBox](TModernListBox.md) (`Clear`, `ClearSelection`, `SelectAll`, `ItemRect`, `ItemAtPos`, `Count`, `SelCount`, `Selected[]`):

- `constructor Create(AOwner: TComponent); override;`
- `destructor Destroy; override;`
- `procedure Toggle(AIndex: Integer);` — Advances `State[AIndex]` programmatically (skips header rows; does not fire user click events).
- `procedure CheckAll(AState: TCheckBoxState; aAllowGrayed: Boolean = True; aAllowDisabled: Boolean = True);` — Applies `AState` to all non-header items, optionally skipping currently grayed or disabled items.
- `procedure UncheckAll;` — Convenience wrapper calling `CheckAll(cbUnchecked)`.
- `procedure Exchange(AIndex1, AIndex2: Integer);` — Swaps two items along with their check state, enabled flag, and header flag.
- `function CheckBoxRect(AIndex: Integer): TRect;` — Returns the client rectangle of the checkbox for `AIndex`, or an empty rect for headers or out-of-range indices.
- `function CheckWidth: Integer;` — Returns the scaled pixel width of the checkbox plus `CheckBoxSpacing`.
- `function CheckedIndices(IncludeGrayed: Boolean = False): TModernCheckListIndexArray;` — Returns an array of item indices with `State = cbChecked` (and optionally `cbGrayed`), excluding headers.
- `procedure GetCheckedItems(Destination: TStrings; IncludeGrayed: Boolean = False);` — Populates `Destination` with checked (and optionally grayed) item captions and their associated `Objects`.
- `property Checked[AIndex: Integer]: Boolean read GetChecked write SetChecked;` — Gets or sets whether `AIndex` is `cbChecked` (always `False` for headers).
- `property State[AIndex: Integer]: TCheckBoxState read GetState write SetState;` — Gets or sets the tri-state check value of `AIndex` (always `cbUnchecked` for headers).
- `property ItemEnabled[AIndex: Integer]: Boolean read GetItemEnabled write SetItemEnabled;` — Enables or disables checking and paints disabled styling for an individual row.
- `property Header[AIndex: Integer]: Boolean read GetHeader write SetHeader;` — Marks or unmarks a row as a bold, non-checkable section header.
- `property CheckedCount: Integer read GetCheckedCount;` — Count of non-header items currently in `cbChecked`.
- `property CheckedItems: TStrings read GetCheckedItemsList;` — Cached, lazily rebuilt `TStrings` containing all non-header items with `State = cbChecked` and their `Objects`.

## Events

In addition to events inherited from [TModernListBox](TModernListBox.md) (`OnSelectionChange`, `OnMeasureItem`, `OnDrawItem`, and standard LCL events):

| Event | Type | Description |
| --- | --- | --- |
| `OnCheckChanging` | `TModernCheckListChangingEvent` | Fired before a user mouse or `Space` toggle changes `State[Index]`. Set `Allow := False` to cancel the toggle. |
| `OnClickCheck` | `TNotifyEvent` | Fired after an accepted user toggle updates `State[Index]` (`TCheckListBox`-compatible). |
| `OnItemCheck` | `TModernCheckListClickEvent` | Fired immediately after `OnClickCheck`, passing the toggled item's `Index`. |

## Usage Example

```pascal
uses
  StdCtrls, ModernCheckList;

procedure TForm1.CreateCheckList;
var
  CL: TModernCheckList;
begin
  CL := TModernCheckList.Create(Self);
  CL.Parent := Self;
  CL.SetBounds(16, 16, 260, 200);
  CL.ThemeManager := ModernThemeManager1;
  CL.AllowGrayed := True;
  CL.Items.AddStrings(['Notifications', 'Email alerts', 'Push alerts', 'Digest']);
  CL.Header[0] := True;
  CL.Checked[1] := True;
  CL.ItemEnabled[3] := False;
  CL.OnCheckChanging := @CheckListChanging;
  CL.OnItemCheck := @CheckListItemCheck;
end;
```

## Design-Time and Notes

- `DefineProperties` streams two binary properties into `.lfm` files only when non-default values exist: `'Data'` (item `TCheckBoxState` bytes, compatible with `TCheckListBox`) and `'ItemFlags'` (per-item disabled and header bitflags).
- Pressing `Space` (with no modifier keys) toggles the focused item's checkbox (selecting index `0` first if `ItemIndex < 0`), and `' '` is ignored by `UTF8KeyPress` so it does not trigger incremental prefix search.
- When `ThemeManager` is `nil` and a selected row has `CheckBoxCheckedColor = SelectionColor`, `TModernCheckList` draws an extra outline in `SelectionTextColor` so the checked box remains clearly visible against the row highlight.

## See Also

- [TModernListBox](TModernListBox.md)
- [TModernCheckBox](TModernCheckBox.md)
- [ModernControls Component Index](README.md)
