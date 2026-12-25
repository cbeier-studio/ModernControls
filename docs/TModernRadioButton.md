# TModernRadioButton

Custom-painted, theme-aware radio button supporting mutually exclusive groups via `GroupIndex`, arrow-key group navigation, and HiDPI scaling. Use it when selecting a single option from a set of related choices with consistent ModernControls styling.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernRadioButton` ([`ModernRadioButton.pas`](../ModernRadioButton.pas)) |
| **Palette** | `ModernControls Choices` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales outer ring (`16` logical px), inner dot inset, stroke width, spacing, and preferred size via `Scale96ToFont`. |

## Overview

- Enforces mutual exclusion automatically among sibling `TModernRadioButton` controls sharing the same `Parent` and `GroupIndex`, allowing multiple independent radio groups inside a single container without nested panels.
- Supports keyboard group navigation: `Left`/`Up` move focus and selection to the previous focusable radio button in the same group; `Right`/`Down` move to the next (wrapping around).
- Supports `Space` activation (on `KeyUp` while focused), caption accelerator keys (`&`), and left-click selection.
- Supports `BiDiMode` and right-to-left alignment (`UseRightToLeftAlignment`), end-ellipsis text clipping, `AutoSize`, and optional focus border painting (`ShowFocusBorder`).
- Automatically inherits `EffectiveSurfaceColor` when placed on a `TModernPanel` with `ParentColor = True`.
- Sets `AccessibleRole := larRadioButton`.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager binding. When assigned, theme palette colors override circle, border, checked, dot, focus, and caption colors. |
| `Checked` | `Boolean` | `False` | Indicates whether this radio button is selected. Setting `True` automatically unchecks siblings with the same `Parent` and `GroupIndex`. |
| `GroupIndex` | `Integer` | `0` | Group identifier used to partition sibling `TModernRadioButton` controls inside the same parent container. |
| `CircleColor` | `TColor` | `clWindow` | Fill color of the outer circle when no theme is active. |
| `BorderColor` | `TColor` | `clBtnShadow` | Outline color of the unchecked circle when no theme is active. |
| `CheckedColor` | `TColor` | `clHighlight` | Outline color of the circle when `Checked` is `True` and no theme is active. |
| `DotColor` | `TColor` | `clHighlight` | Fill color of the inner selection dot when `Checked` is `True` and no theme is active. |
| `ShowFocusBorder` | `Boolean` | `False` | Draws a focus rectangle around the control client area when focused and enabled. |
| `FocusColor` | `TColor` | `clHighlight` | Focus border color when `ShowFocusBorder` is `True` and no theme is active. |
| `Color` | `TColor` | `clDefault` | Background color when `ParentColor` is `False` or explicitly set. |
| `ParentColor` | `Boolean` | `True` | Inherits background color from parent; uses `EffectiveSurfaceColor` on a `TModernPanel`. |
| `TabStop` | `Boolean` | `True` | Allows the control to receive keyboard focus via `Tab`. |

Also publishes standard LCL properties: `Caption`, `Align`, `Anchors`, `AutoSize`, `BorderSpacing`, `BiDiMode`, `ParentBiDiMode`, `Constraints`, `Enabled`, `Font`, `ParentFont`, `PopupMenu`, `ShowHint`, `TabOrder`, `Visible`.

With `AutoSize = True`, the height fits the caption or the full radio indicator with a 1 logical pixel inset above and below it, whichever is taller.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Creates the control with default bounds `144×32` and `TabStop := True`.
- `procedure Click; override;` — Sets `Checked := True` (when enabled at runtime) and invokes inherited `Click`.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired when `Checked` changes on this control at runtime. |
| `OnClick` | `TNotifyEvent` | Fired when the radio button is clicked or activated via keyboard. |

Also publishes standard LCL events: `OnDblClick`, `OnContextPopup`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnUTF8KeyPress`, `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnResize`, `OnChangeBounds`.

## Usage Example

```pascal
uses
  ModernRadioButton;

procedure TForm1.CreateOptions;
var
  RbLight, RbDark: TModernRadioButton;
begin
  RbLight := TModernRadioButton.Create(Self);
  RbLight.Parent := Self;
  RbLight.SetBounds(16, 16, 160, 32);
  RbLight.Caption := '&Light mode';
  RbLight.GroupIndex := 1;
  RbLight.Checked := True;
  RbLight.ThemeManager := ModernThemeManager1;

  RbDark := TModernRadioButton.Create(Self);
  RbDark.Parent := Self;
  RbDark.SetBounds(16, 52, 160, 32);
  RbDark.Caption := '&Dark mode';
  RbDark.GroupIndex := 1;
  RbDark.ThemeManager := ModernThemeManager1;
  RbDark.OnChange := @ModeChanged;
end;
```

## Design-Time and Notes

- When one radio button in a group becomes `Checked := True`, previously checked siblings in the same group are unchecked silently (`OnChange` fires on the newly checked button, not on the siblings cleared by mutual exclusion).
- Changing `GroupIndex`, reparenting (`SetParent`), or completing `.lfm` streaming (`Loaded`) re-enforces group exclusivity automatically.
- On Windows (`MSWINDOWS`), the circular ring and inner dot use antialiased rounded-rectangle rendering (`DrawModernRoundedRect`); other widgetsets use `Canvas.Ellipse`.

## See Also

- [TModernCheckBox](TModernCheckBox.md)
- [TModernSwitch](TModernSwitch.md)
- [ModernControls Component Index](README.md)
