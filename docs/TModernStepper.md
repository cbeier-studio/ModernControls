# TModernStepper

A theme-aware multi-step progress indicator for wizards and workflows, displaying numbered or custom-marked circular step nodes connected by progress lines in horizontal or vertical orientation.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernStepper` ([`ModernStepper.pas`](../ModernStepper.pas)) |
| **Palette** | `ModernControls Bars` |
| **Inherits from** | `TCustomControl` -> `TWinControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales padding (`6px`), connector stroke (`2px`), circle border (`1px`), and step diameter (`26px`) using the parent design control's `PixelsPerInch / 96` ratio, and passes `GetCanvasScaleFactor` to `DrawModernCircle`. |

## Overview

- Displays evenly distributed steps from `Items` either horizontally (`msoHorizontal`, captions centered below each circle) or vertically (`msoVertical`, captions left-aligned beside each circle).
- Distinguishes three visual states driven by `CurrentStep`:
  - **Completed (`Index < CurrentStep`)**: solid accent-filled circle with contrasting foreground text (`'✓'` by default) and accent-colored connecting track.
  - **Current (`Index = CurrentStep`)**: double-ring accent-outlined circle with bold caption and accent-colored incoming connector.
  - **Upcoming (`Index > CurrentStep`)**: muted track-colored circle, muted caption, and track-colored connector.
- Automatically numbers steps (`'1'`, `'2'`, ...) and renders `'✓'` for completed steps unless overridden via `TModernStepperItem.Marker`.
- Default control size is `360 x 64` logical pixels.

## Types and Enumerations

```pascal
type
  TModernStepperOrientation = (msoHorizontal, msoVertical);
```

### `TModernStepperItem` (`TCollectionItem`)

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Caption` | `string` | `''` | Step label displayed below (horizontal) or beside (vertical) the marker circle. |
| `Marker` | `string` | `''` | Optional custom short text/glyph rendered inside the step circle; when empty, displays `'✓'` for completed steps (`Index < CurrentStep`) or 1-based step index (`Index + 1`). |

### `TModernStepperItems` (`TOwnedCollection`)

- `function Add: TModernStepperItem;`
- `property Items[Index: Integer]: TModernStepperItem read GetItem; default;`

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `CurrentStep` | `Integer` | `-1` | Zero-based index of the active step (clamped to `>= -1`). Setting `-1` shows all steps as upcoming; setting `>= Items.Count` marks all steps as completed. |
| `Items` | `TModernStepperItems` | *(empty)* | Collection of workflow steps. |
| `Orientation` | `TModernStepperOrientation` | `msoHorizontal` | Horizontal or vertical step layout. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying accent, divider track, surface, text, muted text, and on-accent colors. |

Standard LCL properties also published: `Align`, `Anchors`, `BorderSpacing`, `Color`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentColor`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` / `Destroy` | `constructor Create(AOwner: TComponent); override; destructor Destroy; override;` | Creates and owns `Items`; initializes `CurrentStep := -1`, `Color := clDefault`, `ParentColor := True`, `TabStop := False`. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnClick` / `OnDblClick` / `OnContextPopup` | Standard LCL | Standard mouse click and context popup events. |
| `OnMouseDown` / `OnMouseEnter` / `OnMouseLeave` / `OnMouseMove` / `OnMouseUp` / `OnMouseWheel*` | Standard LCL | Standard pointer events. |
| `OnResize` / `OnChangeBounds` | Standard LCL | Standard bounds change events. |

## Usage Example

```pascal
uses
  ModernStepper;

procedure TForm1.SetupWizardStepper;
begin
  ModernStepper1.ThemeManager := ModernThemeManager1;
  ModernStepper1.Orientation := msoHorizontal;
  ModernStepper1.Items.BeginUpdate;
  try
    ModernStepper1.Items.Clear;
    ModernStepper1.Items.Add.Caption := 'Account';
    ModernStepper1.Items.Add.Caption := 'Shipping';
    ModernStepper1.Items.Add.Caption := 'Payment';
    ModernStepper1.Items.Add.Caption := 'Confirm';
  finally
    ModernStepper1.Items.EndUpdate;
  end;
  ModernStepper1.CurrentStep := 1; // Step 0 completed ('✓'), Step 1 active
end;
```

## Design-Time and Notes

- `TModernStepper` is a display control (`TabStop := False`); advance or change steps programmatically via `CurrentStep`.
- Setting `Color := clNone` skips surface filling so custom parent backgrounds remain visible.
- Calls `RegisterClass(TModernStepper)` during unit initialization.

## See Also

- [TModernTimeline](TModernTimeline.md)
- [TModernBreadcrumb](TModernBreadcrumb.md)
- [TModernProgressBar](TModernProgressBar.md)
- [ModernControls Component Index](README.md)
