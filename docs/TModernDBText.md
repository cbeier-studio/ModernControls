# TModernDBText

Read-only data-aware text label bound to a dataset field via `DataSource` and `DataField`. Use it instead of `TDBText` to display formatted field values (`Field.DisplayText`) with ModernControls typography styles (`Style`) and semantic theme tones (`Tone`).

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDBText` ([`ModernDBText.pas`](../ModernDBText.pas)) |
| **Palette** | `ModernControls Data-aware` |
| **Inherits from** | [`TModernLabel`](TModernLabel.md) → `TLabel` → `TCustomLabel` → `TGraphicControl` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Inherits `TModernLabel` / `TLabel` DPI font scaling; synchronizes `Canvas.Font.PixelsPerInch` with `Font.PixelsPerInch` when rendering themed `Style` typography fonts |

## Overview

- **Read-only dataset binding**: Uses `TModernFieldBinding` (`FBinding`) configured with a `nil` store callback (`AStore = nil`), making it strictly display-only. Responds to `CM_GETDATALINK`, `ExecuteAction`, and `UpdateAction`.
- **Display formatting and NULL handling**:
  - When `Field <> nil`, sets `Caption := Field.DisplayText` (respecting `DisplayFormat`, lookup resolution, and `Field.OnGetText`; `NULL` fields display as empty unless formatted by `OnGetText`).
  - When `Field = nil` (unbound or inactive dataset), displays the component's `Name` at design-time (`csDesigning`) so the label remains visible in the form designer, and `''` at runtime.
- **No edit/commit lifecycle**: Because `TModernDBText` is non-interactive and read-only, it does not expose `ReadOnly`, `Reset`, `AutoEdit`, or validation/commit behavior. It refreshes automatically whenever the active record, field value, or dataset active state changes.
- **Inherited visual features**: Supports `ThemeManager`, typography presets (`Style: TModernTextStyle`, default `mtsDefault`), semantic color tones (`Tone: TModernLabelTone`, default `mltDefault`), and standard `TLabel` layout options (`Alignment`, `AutoSize`, `WordWrap`, `Layout`, `ShowAccelChar`, `OptimalFill`).

## Published Properties

Inherits all published properties from [`TModernLabel`](TModernLabel.md) (`Style`, `Tone`, `ThemeManager`) and `TLabel` (`Alignment`, `AutoSize`, `WordWrap`, `Layout`, `Font`, `Color`, `Transparent`, etc.). Data-aware and overridden published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DataSource` | `TDataSource` | `nil` | Data source providing the dataset bound to the label. |
| `DataField` | `string` | `''` | Name of the field in `DataSource.DataSet` whose `DisplayText` is displayed. |
| `Caption` | `TCaption` | `''` | Rendered field text (`stored False`; not persisted to `.lfm`). |

## Public Properties and Methods

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Field` | `property Field: TField` (read-only) | Returns the currently bound `TField`, or `nil` when unbound/inactive. |
| `ExecuteAction` | `function ExecuteAction(AAction: TBasicAction): Boolean; override;` | Forwards standard dataset actions to `FBinding`. |
| `UpdateAction` | `function UpdateAction(AAction: TBasicAction): Boolean; override;` | Updates standard dataset action state via `FBinding`. |

## Events

Inherits standard `TLabel` / `TGraphicControl` events (`OnClick`, `OnDblClick`, `OnContextPopup`, `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnResize`, `OnChangeBounds`).

| Event | Type | Description |
| --- | --- | --- |
| `OnClick` | `TNotifyEvent` | Fires when the user clicks the label. |
| `OnDblClick` | `TNotifyEvent` | Fires when the user double-clicks the label. |
| `OnContextPopup` | `TContextPopupEvent` | Fires when a context menu is requested on the label. |

## Usage Example

```pascal
uses
  DB, ModernThemeManager, ModernLabel, ModernDBText;

procedure TForm1.SetupTotalDisplay(ADataSource: TDataSource);
begin
  DBTextTotal.DataSource := ADataSource;
  DBTextTotal.DataField := 'ORDER_TOTAL';
  DBTextTotal.ThemeManager := ModernThemeManager1;
  DBTextTotal.Style := mtsTitle;
  DBTextTotal.Tone := mltPrimary;
end;
```

## Design-Time and Notes

- **Property editors**: Registered on `ModernControls Data-aware` in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp). Standard LCL `DataField` dropdown selection works via `CM_GETDATALINK`.
- **Design-time preview**: When no active field is attached at design time, `TModernDBText` displays its component `Name` so you can position and align it easily in the Form Designer.
- **`.lfm` streaming**: `Caption` is marked `stored False` so live record text is never written to `.lfm` files.
- **Formatting**: Formatting is driven by the bound `TField` (for example `TNumericField.DisplayFormat`, `TDateTimeField.DisplayFormat`, or `TField.OnGetText`) rather than by properties on `TModernDBText`.

## See Also

- [`TModernLabel`](TModernLabel.md) — non-data-aware themed label
- [`TModernDBEdit`](TModernDBEdit.md) — editable data-aware single-line text control
- [`TModernDBMemo`](TModernDBMemo.md) — editable data-aware multi-line text control
- [ModernControls Component Index](README.md)
