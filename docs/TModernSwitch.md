# TModernSwitch

Modern pill-shaped toggle switch control with antialiased HiDPI rendering, optional state captions via an embedded `TModernLabel`, four caption layout positions, and optional transparent background support. Use it for immediate on/off binary settings where a toggle switch communicates state more clearly than a checkbox.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernSwitch` ([`ModernSwitch.pas`](../ModernSwitch.pas)) |
| **Palette** | `ModernControls Choices` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales track (`48×22`), default bounds (`56×32`), thumb inset, focus border width, and caption gap via `Scale96ToFont`; passes `GetCanvasScaleFactor` to `DrawModernRoundedRect` for antialiased rasterization. |

## Overview

- Renders a rounded pill track and circular thumb that slides to the active side (`Checked xor UseRightToLeftAlignment` for RTL support).
- Optionally displays state text (`CaptionChecked` / `CaptionUnchecked`) using an internal `TModernLabel` subcomponent positioned on any of four sides (`mslLeft`, `mslRight`, `mslTop`, `mslBottom`).
- Clicking either the switch track or the caption label focuses the control and toggles `Checked`; pressing `Space` toggles on `KeyUp` when focused.
- Supports `AutoSize`, calculating preferred bounds from the larger of `CaptionChecked` and `CaptionUnchecked` so the control does not shift size when toggled.
- Supports `Transparent` background painting over custom-painted parent surfaces (alpha-cleared window on Cocoa; clipped parent `PaintWindow` compositing on other widgetsets).
- Draws an outer focus ring around the pill track when focused, enabled, and `ShowFocusBorder` is `True`.
- Sets `AccessibleRole := larCheckBox`.

## Types and Enumerations

```pascal
TModernSwitchLayout = (mslLeft, mslRight, mslTop, mslBottom);
```

- `mslLeft`: Places the caption label to the left of the switch track.
- `mslRight`: Places the caption label to the right of the switch track (default).
- `mslTop`: Places the caption label above the switch track.
- `mslBottom`: Places the caption label below the switch track.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager binding, automatically propagated to the internal `TModernLabel` caption. |
| `Checked` | `Boolean` | `False` | Current on/off state of the switch. |
| `CheckedColor` | `TColor` | `clHighlight` | Track fill color when `Checked` is `True` and no theme is active. |
| `UncheckedColor` | `TColor` | `clBtnShadow` | Track fill color when `Checked` is `False` and no theme is active. |
| `ThumbColor` | `TColor` | `clWhite` | Thumb circle fill color when no theme is active. |
| `DisabledColor` | `TColor` | `clGrayText` | Track fill color when disabled and no theme is active. |
| `ShowFocusBorder` | `Boolean` | `True` | Draws a focus ring around the switch track when focused and enabled. |
| `FocusColor` | `TColor` | `clHighlight` | Focus ring color when no theme is active. |
| `AutoSize` | `Boolean` | `False` | Automatically sizes the control to fit the switch track and (when `ShowCaption` is `True`) the widest state caption. |
| `ShowCaption` | `Boolean` | `False` | Displays the internal `TModernLabel` showing `CaptionChecked` or `CaptionUnchecked`. |
| `CaptionChecked` | `string` | `'On'` | Caption text displayed when `ShowCaption` and `Checked` are `True`. |
| `CaptionUnchecked` | `string` | `'Off'` | Caption text displayed when `ShowCaption` is `True` and `Checked` is `False`. |
| `Layout` | `TModernSwitchLayout` | `mslRight` | Position of the caption label relative to the switch track. |
| `Color` | `TColor` | `clDefault` | Background color when `ParentColor` and `Transparent` are `False`. |
| `ParentColor` | `Boolean` | `True` | Inherits background color from the parent control. |
| `Transparent` | `Boolean` | `False` | Makes the control background transparent so parent graphics or custom-painted panels show through. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via `Tab`. |

Also publishes standard LCL properties: `Align`, `Anchors`, `BiDiMode`, `ParentBiDiMode`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `ParentFont`, `Hint`, `ShowHint`, `TabOrder`, `Visible`.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Initializes default size `56×32`, `CaptionChecked := 'On'`, `CaptionUnchecked := 'Off'`, `Layout := mslRight`, `ShowFocusBorder := True`, and the internal `TModernLabel` subcomponent.
- `procedure Click; override;` — Toggles `Checked` (with re-entrancy guard when enabled at runtime) and invokes inherited `Click`.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired whenever `Checked` changes at runtime. |
| `OnClick` | `TNotifyEvent` | Fired when the switch (or its caption label) is clicked or toggled via `Space`. |

Also publishes standard LCL events: `OnDblClick`, `OnContextPopup`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnUTF8KeyPress`, `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnResize`, `OnChangeBounds`.

## Usage Example

```pascal
uses
  ModernSwitch;

procedure TForm1.CreateSwitch;
var
  Sw: TModernSwitch;
begin
  Sw := TModernSwitch.Create(Self);
  Sw.Parent := Self;
  Sw.Left := 16;
  Sw.Top := 16;
  Sw.ShowCaption := True;
  Sw.CaptionChecked := 'Enabled';
  Sw.CaptionUnchecked := 'Disabled';
  Sw.Layout := mslRight;
  Sw.AutoSize := True;
  Sw.Transparent := True;
  Sw.ThemeManager := ModernThemeManager1;
  Sw.OnChange := @SwitchChanged;
end;
```

## Design-Time and Notes

- The embedded `TModernLabel` is configured as a subcomponent with `csNoDesignVisible` and `csNoDesignSelectable`, so it cannot be accidentally moved or selected independently in the Lazarus Form Designer.
- On macOS (`LCLCocoa`), `Transparent := True` uses `PrepareModernAlphaWindow` / `ClearModernAlphaWindow`. On non-Cocoa widgetsets, `PaintModernParentBackground` composites the parent `TCustomControl` surface into the switch's device context.
- Exposes a protected virtual `AcceptValueChange: Boolean` hook so data-aware descendants such as `TModernDBSwitch` can coordinate value changes before `OnChange` fires.

## See Also

- [TModernCheckBox](TModernCheckBox.md)
- [TModernRadioButton](TModernRadioButton.md)
- [TModernLabel](TModernLabel.md)
- [ModernControls Component Index](README.md)
