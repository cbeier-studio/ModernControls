# TModernCheckBox

Custom-painted, theme-aware checkbox control with optional tri-state support, vetoable state changes, rounded corners, and HiDPI scaling. Use it in place of `TCheckBox` when consistent ModernControls theming and styling are required across widgetsets.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernCheckBox` ([`ModernCheckBox.pas`](../ModernCheckBox.pas)) |
| **Palette** | `ModernControls Choices` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales box size, corner radius, stroke widths, padding, and preferred size via `Scale96ToFont`. |

## Overview

- Supports two-state (`cbUnchecked`, `cbChecked`) and optional tri-state (`cbGrayed` when `AllowGrayed` is `True`) cycling: `cbUnchecked` → `cbChecked` → (`cbGrayed` →) `cbUnchecked`.
- Provides `OnChanging` to inspect and optionally veto user-initiated state transitions before `State` changes, and `OnChange` after an accepted change.
- Supports `ReadOnly` mode, keeping the control enabled and focusable while preventing user toggles.
- Handles `Space` (committed on `KeyUp` while focused), caption accelerator characters (`&`), and left-click activation.
- Supports right-to-left alignment (`UseRightToLeftAlignment`), end-ellipsis caption clipping, `AutoSize`, and optional focus border painting (`ShowFocusBorder`).
- When bound to a `TModernThemeManager`, palette surface, border, selection, accent, focus, and text colors automatically override individual appearance color properties.
- Sets `AccessibleRole := larCheckBox`.

## Types and Enumerations

```pascal
TModernCheckBoxChangingEvent = procedure(Sender: TObject;
  NewState: TCheckBoxState; var Allow: Boolean) of object;
```

- `NewState`: The next `TCheckBoxState` (`cbUnchecked`, `cbChecked`, or `cbGrayed`) about to be applied.
- `Allow`: Set to `False` inside the handler to cancel the state change.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager binding. When assigned, theme palette colors override box, border, checked, mark, focus, and caption colors. |
| `State` | `TCheckBoxState` | `cbUnchecked` | Current checkbox state (`cbUnchecked`, `cbChecked`, or `cbGrayed`). |
| `Checked` | `Boolean` | `False` (`stored False`) | Convenience Boolean mapped to `State = cbChecked`. Setting `True` selects `cbChecked`; setting `False` selects `cbUnchecked`. |
| `AllowGrayed` | `Boolean` | `False` | When `True`, user clicks cycle through `cbGrayed` between `cbChecked` and `cbUnchecked`. |
| `ReadOnly` | `Boolean` | `False` | Prevents user interaction from changing `State` while keeping the control enabled and focusable. |
| `BoxColor` | `TColor` | `clWindow` | Fill color of the unchecked box when no theme is active. |
| `BorderColor` | `TColor` | `clBtnShadow` | Outline color of the unchecked box when no theme is active. |
| `CheckedColor` | `TColor` | `clHighlight` | Fill and outline color of the box in `cbChecked` or `cbGrayed` states when no theme is active. |
| `MarkColor` | `TColor` | `clHighlightText` | Color of the checkmark or indeterminate bar when no theme is active. |
| `ShowFocusBorder` | `Boolean` | `False` | Draws a focus rectangle around the control client area when focused and enabled. |
| `FocusColor` | `TColor` | `clHighlight` | Color of the focus border when `ShowFocusBorder` is `True` and no theme is active. |
| `CornerRadius` | `Integer` | `4` | Logical corner radius of the checkbox square, clamped to `0..8`. |
| `Color` | `TColor` | `clDefault` | Background color when `ParentColor` is `False` or explicitly set. |
| `ParentColor` | `Boolean` | `True` | Inherits background color from parent; automatically uses `EffectiveSurfaceColor` when placed on a `TModernPanel`. |
| `TabStop` | `Boolean` | `True` | Allows the control to receive keyboard focus via `Tab`. |

Also publishes standard LCL layout and presentation properties: `Caption`, `Align`, `Anchors`, `AutoSize`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `ParentFont`, `PopupMenu`, `ShowHint`, `TabOrder`, `Visible`.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Creates the control with default bounds `144×32` and `TabStop := True`.
- `procedure Click; override;` — Advances `State` (respecting `IsEnabled`, `ReadOnly`, `AllowGrayed`, and `OnChanging`), then invokes inherited `Click` if the new state was applied.

The `ModernCheckBox` unit also exports a reusable painting helper used by other controls such as `TModernCheckList`:

```pascal
procedure DrawModernCheckBox(Canvas: TCanvas; const Box: TRect;
  AState: TCheckBoxState; AEnabled: Boolean; Palette: TModernTheme;
  Diameter, Stroke, MarkStroke: Integer; BoxColor: TColor = clWindow;
  BorderColor: TColor = clBtnShadow; CheckedColor: TColor = clHighlight;
  MarkColor: TColor = clHighlightText);
```

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChanging` | `TModernCheckBoxChangingEvent` | Fired before a user-initiated toggle (`Click`) changes `State`. Set `Allow := False` to veto the change. |
| `OnChange` | `TNotifyEvent` | Fired after `State` changes at runtime (not fired while loading, designing, or destroying). |
| `OnClick` | `TNotifyEvent` | Fired after an accepted user click changes `State`. |

Also publishes standard LCL events: `OnDblClick`, `OnContextPopup`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnUTF8KeyPress`, `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnResize`, `OnChangeBounds`.

## Usage Example

```pascal
uses
  StdCtrls, ModernCheckBox;

procedure TForm1.CreateCheckBox;
var
  Chk: TModernCheckBox;
begin
  Chk := TModernCheckBox.Create(Self);
  Chk.Parent := Self;
  Chk.Left := 16;
  Chk.Top := 16;
  Chk.Caption := '&Enable automatic backups';
  Chk.AllowGrayed := True;
  Chk.CornerRadius := 4;
  Chk.ThemeManager := ModernThemeManager1;
  Chk.OnChanging := @CheckBoxChanging;
  Chk.OnChange := @CheckBoxChange;
end;

procedure TForm1.CheckBoxChanging(Sender: TObject; NewState: TCheckBoxState;
  var Allow: Boolean);
begin
  if (NewState = cbGrayed) and not CanUsePartialMode then
    Allow := False;
end;
```

## Design-Time and Notes

- `Checked` is declared `stored False`; `.lfm` files persist `State` instead so tri-state values (`cbGrayed`) stream accurately.
- On Windows (`MSWINDOWS`), the box and checkmark are rasterized via antialiased helpers (`DrawModernRoundedRect`, `DrawModernCheckMark`); other widgetsets use `Canvas.RoundRect`/`Canvas.Polyline`.

## See Also

- [TModernRadioButton](TModernRadioButton.md)
- [TModernSwitch](TModernSwitch.md)
- [TModernCheckList](TModernCheckList.md)
- [ModernControls Component Index](README.md)
