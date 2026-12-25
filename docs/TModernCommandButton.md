# TModernCommandButton

A focusable command-link action button derived from `TModernBitButton` that displays a bold title (`Caption`), optional single-line or word-wrapped `Description`, optional icon, persistent selection state, and a trailing right-pointing chevron.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernCommandButton` ([`ModernCommandButton.pas`](../ModernCommandButton.pas)) |
| **Palette** | `ModernControls Buttons` |
| **Inherits from** | [`TModernBitButton`](TModernBitButton.md) → `TCustomControl` → `TWinControl` → `TControl` → `TComponent` → `TPersistent` → `TObject` |
| **Theme support** | Yes (`ThemeManager` inherited from `TModernBitButton`: [`TModernThemeManager`](TModernThemeManager.md)) |
| **HiDPI** | Scales the title-to-description gap (`2` logical px), chevron strip width (`26` logical px), chevron stroke/geometry, and minimum preferred height (`40` logical px) via `ScaleMetric`; scales customized `DescriptionFont` in `ScaleFontsPPI`; rasterizes the chevron at `EffectiveCanvasScale` and inherits `TModernBitButton` DPI-aware icon, border, and corner scaling. |

## Overview

- **Two-tier command layout:** Renders `Caption` in bold (`Font.Style + [fsBold]`) on a single line (with `&` mnemonic support via `ShowAccelChar`) and an optional `Description` below it with a `2` logical-px vertical gap. `Description` is drawn literally (`ShowPrefix := False`) and automatically synchronized to `AccessibleDescription`.
- **Single-line or wrapped description:** By default (`DescriptionWordWrap = False`), `Description` renders on one line with end-ellipsis. Setting `DescriptionWordWrap := True` wraps text across multiple lines within the horizontal space remaining after the icon and chevron strip.
- **Independent description typography:** `DescriptionFont` automatically tracks `Font` (with `Color = clDefault`) until customized. Once customized, it is streamed to `.lfm` and scaled automatically on DPI changes. When `DescriptionFont.Color = clDefault` or the button is disabled, the button's effective ink color is used.
- **Right-pointing chevron:** When `ShowChevron = True` (default), reserves a `26` logical-px strip along the right edge and renders an antialiased right-pointing chevron that shares the button's click target.
- **Persistent selection state:** When `Selectable = True`, activating the button sets `Selected := True` before invoking `inherited Click` / `OnClick`. While `Selected = True`, resting (`bsUp`) and hovered (`bsHot`) states map to `bsExclusive` so the button renders with its selected highlight (and `SelectedImageIndex` when configured).
- **Full `TModernBitButton` inheritance:** Inherits keyboard focus (`TabStop`), `Space`/`Enter` activation, `Default`, `Cancel`, `ModalResult`, `Kind`, `Images`/`ImageIndex` state icons, `Glyph` fallback, `Badge*`, `DropDownMenu`, semantic `Tone`/`Primary`, focus ring, and `ThemeManager`. Default control size is `280 × 60` logical pixels.

## Types and Enumerations

No new types are defined in `ModernCommandButton.pas`. Uses `TAlignment` (`Classes`), `TButtonState` / `TBitBtnKind` (`Buttons`), and the badge/tone types documented in [`TModernBitButton`](TModernBitButton.md).

## Published Properties

Inherits all published properties from [`TModernBitButton`](TModernBitButton.md) (including `Caption`, `ThemeManager`, `Tone`, `Primary`, `ShowImage`, `Images`, `ImageIndex`, `HotImageIndex`, `PressedImageIndex`, `DisabledImageIndex`, `SelectedImageIndex`, `ImageWidth`, `Glyph`, `NumGlyphs`, `GlyphShowMode`, `Kind`, `ShowCaption`, `ShowAccelChar`, `ShowFocus`, `Default`, `Cancel`, `ModalResult`, `DropDownMenu`, `Badge*`, `AutoSize`, `Font`, `Enabled`, `TabOrder`, `TabStop`, `Align`, `Anchors`, `BorderSpacing`, `Constraints`, and `Visible`). Newly introduced or default-overridden properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Alignment` | `TAlignment` | `taLeftJustify` | Overrides `TModernBitButton` default (`taCenter`). Horizontally aligns the icon and title/description block. |
| `Description` | `TCaption` | `''` | Secondary descriptive text displayed below the bold title; also assigned to `AccessibleDescription`. Rendered literally without `&` accelerator processing. |
| `DescriptionFont` | `TFont` | *(follows `Font`)* | Font used for `Description`. Mirrors `Font` with `Color = clDefault` until customized, and is only streamed when customized. Uses the button's effective ink color when `Color = clDefault` or disabled. |
| `DescriptionWordWrap` | `Boolean` | `False` | Wraps `Description` across multiple lines within the space available after the icon and chevron. When `False`, draws a single line with end-ellipsis. |
| `Flat` | `Boolean` | `True` | Overrides `TModernBitButton` default (`False`). Uses a flat resting appearance until hovered, pressed, selected, or emphasized. |
| `Selectable` | `Boolean` | `False` | When `True`, clicking or keyboard-activating the button sets `Selected := True` before firing `OnClick`. |
| `Selected` | `Boolean` | `False` | Highlights the button in its latched (`bsExclusive`) state while resting or hovered. Clear in code or in the Designer; for mutually exclusive choices, clear peer buttons in `OnClick`. |
| `ShowChevron` | `Boolean` | `True` | Displays a right-pointing chevron along the right edge (`26` logical-px strip). The chevron is part of the button's clickable area. |
| `Spacing` | `Integer` | `8` | Overrides `TModernBitButton` default (`4`). Logical gap (at 96 DPI) between the image and the title/description text block. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Creates `DescriptionFont` (synced to `Font`) and initializes `ShowChevron := True`, `Flat := True`, `Alignment := taLeftJustify`, and `Spacing := 8`. |
| `Destroy` | `destructor Destroy; override;` | Frees `DescriptionFont` and calls `inherited Destroy`. |
| `Click` | `procedure Click; override;` | Exits if disabled, designing, or destroying; when `Selectable = True`, sets `Selected := True` before invoking `inherited Click`. |

Inherits public members from [`TModernBitButton`](TModernBitButton.md), including `Active`, `DropDown`, `ExecuteDefaultAction`, `ExecuteCancelAction`, `ActiveDefaultControlChanged`, and `UpdateRolesForForm`.

## Events

Inherits all events from [`TModernBitButton`](TModernBitButton.md):

| Event | Type | Description |
| --- | --- | --- |
| `OnClick` | `TNotifyEvent` | Fired on click, `Space`/`Enter` activation, mnemonic shortcut, or form default/cancel trigger. When `Selectable = True`, `Selected` is already `True` when `OnClick` runs. |
| `OnDblClick`, `OnContextPopup` | Standard LCL events | Double-click and context menu events. |
| `OnEnter`, `OnExit` | `TNotifyEvent` | Focus enter and exit notifications. |
| `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnUTF8KeyPress` | Standard LCL keyboard events | Keyboard input notifications. |
| `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp` | Standard LCL mouse events | Pointer and wheel events. |
| `OnDragDrop`, `OnDragOver`, `OnStartDrag`, `OnEndDrag` | Standard LCL drag events | Drag-and-drop notifications. |
| `OnResize`, `OnChangeBounds` | `TNotifyEvent` | Layout and bounds change notifications. |

## Usage Example

```pascal
uses
  Classes, Controls, ModernCommandButton, ModernThemeManager;

procedure TMainForm.BuildCommandChoices;
var
  OpenCmd: TModernCommandButton;
begin
  OpenCmd := TModernCommandButton.Create(Self);
  OpenCmd.Parent := Self;
  OpenCmd.SetBounds(16, 16, 320, 68);
  OpenCmd.ThemeManager := ModernThemeManager1;
  OpenCmd.Caption := 'Open an &existing project';
  OpenCmd.Description := 'Browse local files and resume work on a saved project.';
  OpenCmd.DescriptionWordWrap := True;
  OpenCmd.Images := ProjectImages;
  OpenCmd.ImageIndex := 0;
  OpenCmd.ImageWidth := 24;
  OpenCmd.Selectable := True;
  OpenCmd.ShowChevron := True;
  OpenCmd.OnClick := @HandleCommandClick;
end;
```

## Design-Time and Notes

- **Palette icon:** Registered on the **ModernControls Buttons** palette tab (`icons/moderncommandbutton_palette.res`).
- **Property editors:** Inherits `TModernImageIndexEditor` image-picker registrations from `TModernBitButton` for `ImageIndex`, `DisabledImageIndex`, `HotImageIndex`, `PressedImageIndex`, and `SelectedImageIndex`.
- **AutoSize vs. word wrap:** `AutoSize` measures the title, description, image, and chevron at their natural unwrapped width (`PreferredHeight` has a minimum of `40` logical px). When using `DescriptionWordWrap = True` inside a fixed width, give the button sufficient `Height` for all wrapped lines; overflow lines are clipped at the bottom.
- **Mutually exclusive selection:** `Selected` persists across repeated clicks. To behave like an exclusive list of command options, reset `Selected := False` on sibling `TModernCommandButton` controls inside `OnClick`.
- **Demo reference:** See the **Buttons** tab of `ModernControls/Demo/`.

## See Also

- [TModernBitButton](TModernBitButton.md)
- [TModernButton](TModernButton.md)
- [TModernSplitButton](TModernSplitButton.md)
- [TModernToggleButton](TModernToggleButton.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
