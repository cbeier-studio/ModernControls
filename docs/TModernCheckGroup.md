# TModernCheckGroup

A multiple-selection option group combining the rounded surface, header band, divider, and theming of `TModernGroupBox` with internally managed `TModernCheckBox` controls arranged in one or more columns.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernCheckGroup` ([`ModernCheckGroup.pas`](../ModernCheckGroup.pas)), base class in `ModernChoiceGroup` ([`ModernChoiceGroup.pas`](../ModernChoiceGroup.pas)) |
| **Palette** | `ModernControls Choices` |
| **Inherits from** | `TCustomModernChoiceGroup` → [`TModernGroupBox`](TModernGroupBox.md) → [`TModernPanel`](TModernPanel.md) → `TCustomPanel` → `TCustomControl` → `TWinControl` → `TControl` → `TComponent` → `TPersistent` → `TObject` |
| **Theme support** | Yes (`ThemeManager` inherited from `TModernGroupBox` / `TModernPanel`, propagated automatically to all generated child [`TModernCheckBox`](TModernCheckBox.md) options) |
| **HiDPI** | Scales `Padding`, `ColumnSpacing`, `RowSpacing`, minimum row height (`Max(Scale96ToFont(16), Abs(Font.Height))`), and preferred-size metrics via `Scale96ToFont`; inherits `TModernGroupBox` header scaling and `TModernCheckBox` DPI/canvas-scale indicator rasterization. |

## Overview

- **Multi-column option layout:** Generates one `TModernCheckBox` per entry in `Items` and arranges them across `Columns` vertical columns (filling top-to-bottom per column, with any remainder items assigned to the first columns). Column placement automatically mirrors when `UseRightToLeftAlignment` is active.
- **Adaptive spacing under tight height:** When available height is constrained, `AlignControls` reduces vertical padding and `RowSpacing` before shrinking rows, keeping option indicators and captions legible.
- **Individual option state & streaming:** Read or toggle individual items at runtime with `Checked[Index]` and enable/disable specific options with `CheckEnabled[Index]` (disabling preserves the check mark). Use the published `CheckedIndices` string (comma-separated zero-based indices) for Object Inspector editing and `.lfm` persistence.
- **Stable list updates:** Updating `Items` reuses existing option checkboxes for indices that remain in range (preserving their `Checked` and `Enabled` states at those numeric positions), frees excess trailing options, and initializes newly added positions as unchecked and enabled.
- **Shared checkbox styling:** Exposes `BoxColor`, `BoxBorderColor`, `CheckedColor`, `MarkColor`, `FocusColor`, `BoxCornerRadius` (`0..8`), and `ShowFocusBorder`, propagating changes to all generated options (and deferring to the active theme when `ThemeManager` is linked).
- **Self-contained group:** Removes `csAcceptsControls` and marks generated option controls `csNoDesignSelectable` while excluding them from `.lfm` streaming via `GetChildren`. Default control size is `240 × 144` logical pixels.

## Types and Enumerations

- `TCustomModernChoiceGroup = class(TModernGroupBox)` (defined in `ModernChoiceGroup.pas`) — Abstract base class shared with [`TModernRadioGroup`](TModernRadioGroup.md) providing `Items`, `Columns`, `Padding`, `ColumnSpacing`, `RowSpacing`, `BiDiMode`, `ParentBiDiMode`, multi-column layout, and `CalculatePreferredSize`.
- `TCheckGroupClicked = procedure(Sender: TObject; Index: Integer) of object;` (defined in LCL `ExtCtrls`).

## Published Properties

Inherits all surface, header, border, rounded corner, decoration strip, shadow, tone, theme, and layout properties from [`TModernGroupBox`](TModernGroupBox.md) and [`TModernPanel`](TModernPanel.md) (including `Caption`, `HeaderColor`, `HeaderFont`, `ThemeManager`, `Tone`, `Color`, `BorderColor`, `CornerRadius`, `RoundedCorners`, `ShowBorder`, `ShowDecoration`, `Decoration*`, `Shadow`, `AutoSize`, `Font`, `Enabled`, `Align`, `Anchors`, `BorderSpacing`, `Constraints`, and `Visible`). Properties introduced by `TCustomModernChoiceGroup` and `TModernCheckGroup`:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `BiDiMode` | `TBiDiMode` | Inherited | Controls left-to-right vs. right-to-left layout; mirrors option column order in RTL. |
| `BoxBorderColor` | `TColor` | `clBtnShadow` | Checkbox border color applied to all child options when unthemed. |
| `BoxColor` | `TColor` | `clWindow` | Unchecked checkbox background color applied to all child options when unthemed. |
| `BoxCornerRadius` | `Integer` | `4` | Checkbox corner radius in logical pixels, clamped to `0..8`. |
| `CheckedColor` | `TColor` | `clHighlight` | Checked checkbox fill color applied to all child options when unthemed. |
| `CheckedIndices` | `String` | `''` | Comma-separated zero-based indices of checked items (for example, `'0,2'`). Writing replaces all marks; an empty string clears all marks; repeated, blank, or invalid tokens are ignored. Deferred during `csLoading` until `Loaded`. |
| `Columns` | `Integer` | `1` | Number of option columns (clamped to `>= 1`; effective column count is capped at `Items.Count`). |
| `ColumnSpacing` | `Integer` | `8` | Horizontal spacing between columns in logical pixels (`0..High(SmallInt)`). |
| `FocusColor` | `TColor` | `clHighlight` | Focus indicator color applied to all child options when unthemed. |
| `Items` | `TStrings` | *(empty)* | Option captions in display order. Wrap bulk modifications in `Items.BeginUpdate` / `Items.EndUpdate`. |
| `MarkColor` | `TColor` | `clHighlightText` | Checkmark glyph color applied to all child options when unthemed. |
| `Padding` | `Integer` | `8` | Inner padding around the option grid in logical pixels (`0..High(SmallInt)`). |
| `ParentBiDiMode` | `Boolean` | Inherited | Inherits `BiDiMode` from the parent control when `True`. |
| `RowSpacing` | `Integer` | `4` | Vertical spacing between option rows in logical pixels (`0..High(SmallInt)`). |
| `ShowFocusBorder` | `Boolean` | `False` | Draws a focus border around the currently focused option checkbox. |

## Public Properties and Methods

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes default checkbox colors, `BoxCornerRadius := 4`, and choice-group defaults (`Columns := 1`, `Padding := 8`, `ColumnSpacing := 8`, `RowSpacing := 4`). |
| `Destroy` | `destructor Destroy; override;` | Inherited from `TCustomModernChoiceGroup`; frees `Items` and destroys generated option checkboxes. |
| `Checked` | `property Checked[Index: Integer]: Boolean read GetChecked write SetChecked;` | Reads or sets the checked state of the zero-based option. Raises `EListError` if `Index` is out of bounds. |
| `CheckEnabled` | `property CheckEnabled[Index: Integer]: Boolean read GetCheckEnabled write SetCheckEnabled;` | Enables or disables user input and focus for a single option without clearing its checked state. Raises `EListError` if `Index` is out of bounds. |

## Events

Inherits all mouse, click, resize, and bounds events from [`TModernGroupBox`](TModernGroupBox.md) / [`TModernPanel`](TModernPanel.md). Newly introduced event:

| Event | Type | Description |
| --- | --- | --- |
| `OnItemClick` | `TCheckGroupClicked` | Fired at runtime after a mouse click or keyboard toggle changes an option's checked state, passing the group as `Sender` and the zero-based option `Index`. Programmatic assignments to `Checked` or `CheckedIndices` do not fire this event. |

## Usage Example

```pascal
uses
  ModernCheckGroup;

procedure TMainForm.ConfigureNotifications(Group: TModernCheckGroup);
begin
  Group.ThemeManager := ModernThemeManager1;
  Group.Caption := 'Notifications';
  Group.Items.BeginUpdate;
  try
    Group.Items.Clear;
    Group.Items.Add('Shipping updates');
    Group.Items.Add('Promotions');
    Group.Items.Add('Delivery reminders');
    Group.Items.Add('Security alerts');
  finally
    Group.Items.EndUpdate;
  end;
  Group.Columns := 2;
  Group.CheckedIndices := '0,2';
  Group.CheckEnabled[3] := False;
  Group.ShowFocusBorder := True;
  Group.OnItemClick := @HandleNotificationToggle;
end;
```

## Design-Time and Notes

- **Palette icon:** Registered on the **ModernControls Choices** palette tab (`icons/moderncheckgroup_palette.res`), with `RegisterClass(TModernCheckGroup)` in unit initialization.
- **LFM streaming:** `CheckedIndices` buffers its assigned string while `csLoading in ComponentState` and applies it in `Loaded` after `Items` have created the child checkboxes, so property order in `.lfm` files is safe.
- **Keyboard interaction:** Click any checkbox or its caption to toggle it; press `Tab` / `Shift+Tab` to move between enabled options and `Space` to toggle the focused option.
- **AutoSize:** `CalculatePreferredSize` measures the header caption, widest item label, row heights, and logical spacing so `AutoSize := True` fits the group cleanly when parent constraints allow resizing.

## See Also

- [TModernRadioGroup](TModernRadioGroup.md)
- [TModernCheckBox](TModernCheckBox.md)
- [TModernCheckList](TModernCheckList.md)
- [TModernGroupBox](TModernGroupBox.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
