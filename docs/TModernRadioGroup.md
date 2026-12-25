# TModernRadioGroup

A single-selection option group combining the rounded surface, header band, divider, and theming of `TModernGroupBox` with internally managed `TModernRadioButton` controls arranged in one or more columns.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernRadioGroup` ([`ModernRadioGroup.pas`](../ModernRadioGroup.pas)), base class in `ModernChoiceGroup` ([`ModernChoiceGroup.pas`](../ModernChoiceGroup.pas)) |
| **Palette** | `ModernControls Choices` |
| **Inherits from** | `TCustomModernChoiceGroup` → [`TModernGroupBox`](TModernGroupBox.md) → [`TModernPanel`](TModernPanel.md) → `TCustomPanel` → `TCustomControl` → `TWinControl` → `TControl` → `TComponent` → `TPersistent` → `TObject` |
| **Theme support** | Yes (`ThemeManager` inherited from `TModernGroupBox` / `TModernPanel`, propagated automatically to all generated child [`TModernRadioButton`](TModernRadioButton.md) options) |
| **HiDPI** | Scales `Padding`, `ColumnSpacing`, `RowSpacing`, minimum row height (`Max(Scale96ToFont(16), Abs(Font.Height))`), and preferred-size metrics via `Scale96ToFont`; inherits `TModernGroupBox` header scaling and `TModernRadioButton` DPI/canvas-scale indicator rasterization. |

## Overview

- **Multi-column option layout:** Generates one `TModernRadioButton` per entry in `Items` and arranges them across `Columns` vertical columns (filling top-to-bottom within each column, with extra rows assigned to the leading columns). Column placement mirrors automatically in right-to-left alignment (`UseRightToLeftAlignment`).
- **Adaptive spacing under tight height:** When available height is limited, `AlignControls` compresses vertical padding and `RowSpacing` before reducing row heights so radio indicators and captions remain legible.
- **Single-selection tracking:** Exposes the active choice through `ItemIndex` (`-1` means no selection). Out-of-range runtime assignments reset `ItemIndex` to `-1`. Editing `Items` preserves the numeric `ItemIndex` while it stays in bounds, or clears it to `-1` (and fires `OnSelectionChanged` if it changed).
- **Roving keyboard focus:** `UpdateSelection` keeps `TabStop := True` only on the selected radio button (or index `0` when `ItemIndex = -1`), allowing `Tab` to enter the group on a single stop while arrow keys cycle through options in list order and `Space` selects the focused option.
- **Shared radio styling:** Exposes `CircleColor`, `CircleBorderColor`, `CheckedColor`, `DotColor`, `FocusColor`, and `ShowFocusBorder`, propagating changes to all generated options (and deferring to the active theme when `ThemeManager` is linked).
- **Extensible for data-aware binding:** Provides a protected virtual `AcceptValueChange: Boolean` hook used by [`TModernDBRadioGroup`](TModernDBRadioGroup.md) to validate or coordinate dataset edits before committing selection notifications. Default control size is `240 × 144` logical pixels.

## Types and Enumerations

- `TCustomModernChoiceGroup = class(TModernGroupBox)` (defined in `ModernChoiceGroup.pas`) — Abstract base class shared with [`TModernCheckGroup`](TModernCheckGroup.md) providing `Items`, `Columns`, `Padding`, `ColumnSpacing`, `RowSpacing`, `BiDiMode`, `ParentBiDiMode`, multi-column layout, and `CalculatePreferredSize`.

## Published Properties

Inherits all surface, header, border, rounded corner, decoration strip, shadow, tone, theme, and layout properties from [`TModernGroupBox`](TModernGroupBox.md) and [`TModernPanel`](TModernPanel.md) (including `Caption`, `HeaderColor`, `HeaderFont`, `ThemeManager`, `Tone`, `Color`, `BorderColor`, `CornerRadius`, `RoundedCorners`, `ShowBorder`, `ShowDecoration`, `Decoration*`, `Shadow`, `AutoSize`, `Font`, `Enabled`, `Align`, `Anchors`, `BorderSpacing`, `Constraints`, and `Visible`). Properties introduced by `TCustomModernChoiceGroup` and `TModernRadioGroup`:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `BiDiMode` | `TBiDiMode` | Inherited | Controls left-to-right vs. right-to-left layout; mirrors option column order in RTL. |
| `CheckedColor` | `TColor` | `clHighlight` | Selected radio ring color applied to all child options when unthemed. |
| `CircleBorderColor` | `TColor` | `clBtnShadow` | Unselected radio ring border color applied to all child options when unthemed. |
| `CircleColor` | `TColor` | `clWindow` | Radio circle background fill color applied to all child options when unthemed. |
| `Columns` | `Integer` | `1` | Number of option columns (clamped to `>= 1`; effective column count is capped at `Items.Count`). |
| `ColumnSpacing` | `Integer` | `8` | Horizontal spacing between columns in logical pixels (`0..High(SmallInt)`). |
| `DotColor` | `TColor` | `clHighlight` | Inner selected dot color applied to all child options when unthemed. |
| `FocusColor` | `TColor` | `clHighlight` | Focus indicator color applied to all child options when unthemed. |
| `ItemIndex` | `Integer` | `-1` | Zero-based index of the selected option, or `-1` when nothing is selected. Out-of-range runtime values normalize to `-1`. |
| `Items` | `TStrings` | *(empty)* | Option captions in display order. Wrap bulk modifications in `Items.BeginUpdate` / `Items.EndUpdate`. |
| `Padding` | `Integer` | `8` | Inner padding around the option grid in logical pixels (`0..High(SmallInt)`). |
| `ParentBiDiMode` | `Boolean` | Inherited | Inherits `BiDiMode` from the parent control when `True`. |
| `RowSpacing` | `Integer` | `4` | Vertical spacing between option rows in logical pixels (`0..High(SmallInt)`). |
| `ShowFocusBorder` | `Boolean` | `False` | Draws a focus border around the currently focused radio button. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes `ItemIndex := -1`, default radio colors, and choice-group defaults (`Columns := 1`, `Padding := 8`, `ColumnSpacing := 8`, `RowSpacing := 4`). |
| `Destroy` | `destructor Destroy; override;` | Inherited from `TCustomModernChoiceGroup`; frees `Items` and destroys generated option radio buttons. |

## Events

Inherits all mouse, click, resize, and bounds events from [`TModernGroupBox`](TModernGroupBox.md) / [`TModernPanel`](TModernPanel.md). Newly introduced event:

| Event | Type | Description |
| --- | --- | --- |
| `OnSelectionChanged` | `TNotifyEvent` | Fired at runtime after `ItemIndex` changes through user interaction, code assignment (when `AcceptValueChange` returns `True`), or an `Items` edit that invalidates the previous index. Assigning the same `ItemIndex` leaves the event silent. |

## Usage Example

```pascal
uses
  ModernRadioGroup;

procedure TMainForm.ConfigureDelivery(Group: TModernRadioGroup);
begin
  Group.ThemeManager := ModernThemeManager1;
  Group.Caption := 'Delivery options';
  Group.Items.BeginUpdate;
  try
    Group.Items.Clear;
    Group.Items.Add('Standard');
    Group.Items.Add('Express');
    Group.Items.Add('Scheduled');
    Group.Items.Add('Pickup');
  finally
    Group.Items.EndUpdate;
  end;
  Group.Columns := 2;
  Group.ItemIndex := 0;
  Group.ShowFocusBorder := True;
  Group.OnSelectionChanged := @HandleDeliveryChanged;
end;
```

## Design-Time and Notes

- **Palette icon:** Registered on the **ModernControls Choices** palette tab (`icons/modernradiogroup_palette.res`), with `RegisterClass(TModernRadioGroup)` in unit initialization.
- **LFM streaming:** The Designer persists `Items` and `ItemIndex` in the form resource while excluding generated child `TModernRadioButton` controls via `GetChildren`; options are recreated and synchronized in `Loaded`.
- **Keyboard interaction:** Click any option caption or indicator to select it. `Tab` focuses the currently selected option (or the first option when `ItemIndex = -1`), arrow keys cycle through options in list order, and `Space` selects the focused option.
- **Data-aware counterpart:** Use [`TModernDBRadioGroup`](TModernDBRadioGroup.md) when binding the selected item caption directly to a dataset field.

## See Also

- [TModernDBRadioGroup](TModernDBRadioGroup.md)
- [TModernCheckGroup](TModernCheckGroup.md)
- [TModernRadioButton](TModernRadioButton.md)
- [TModernGroupBox](TModernGroupBox.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
