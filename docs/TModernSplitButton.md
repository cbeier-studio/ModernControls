# TModernSplitButton

A focusable two-part action button combining a primary clickable surface with an adjacent dropdown menu segment separated by a vertical divider. Use it when a control has one primary default action plus related secondary actions in a popup menu.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernSplitButton` ([`ModernSplitButton.pas`](../ModernSplitButton.pas)) |
| **Palette** | `ModernControls Buttons` |
| **Inherits from** | `TCustomControl -> TWinControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (`ThemeManager`) |
| **HiDPI** | Scales `DropDownWidth`, `DropDownSpacing`, `CornerRadius`, padding, divider width, and chevron dimensions via `Scale96ToForm`; resolves DPI-aware `Images.ResolutionForPPI` / `TButtonGlyph` and renders anti-aliased shapes using `GetCanvasScaleFactor` |

## Overview

- Divides its client area into a primary button region (`msbpPrimary`) and a right-hand (or left-hand in RTL) dropdown region (`msbpDropDown`) displaying a downward chevron.
- Clicking the primary segment invokes `Click` (`OnClick`); clicking the dropdown segment calls `DropDown` to open `DropDownMenu` (hit-testing only activates `msbpDropDown` when `DropDownMenu <> nil`).
- Supports full keyboard navigation (`TabStop = True`, default size `144x32`): `Enter` and `Space` trigger `Click`, while `F4`, `Down`, and `Alt+Down` open `DropDownMenu`.
- Supports semantic emphasis (`Tone`, `Primary`), latched visual state (`Down`), `Glyph` bitmaps, and per-state image list indices (`ImageIndex`, `HotImageIndex`, `PressedImageIndex`, `DisabledImageIndex`, `SelectedImageIndex`).
- Automatically mirrors primary/dropdown regions and icon/text placement when `UseRightToLeftAlignment` is `True`.

## Types and Enumerations

### `TModernSplitButtonPart`

```pascal
TModernSplitButtonPart = (msbpNone, msbpPrimary, msbpDropDown);
```

Identifies the hit-tested region of the control (`msbpNone` outside or disabled dropdown, `msbpPrimary` main action area, `msbpDropDown` menu trigger area).

Uses `TModernBadgeTone` from [TModernBadge](TModernBadge.md).

## Published Properties

In addition to standard LCL layout and appearance properties (`Align`, `Anchors`, `BiDiMode`, `BorderSpacing`, `Caption`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentBiDiMode`, `ParentColor`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `TabOrder`, `Visible`):

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager providing button fill, hover, pressed, disabled, border, divider, and emphasis colors. |
| `Tone` | `TModernBadgeTone` | `mbtNeutral` | Semantic emphasis tone (`mbtPrimary`, `mbtSuccess`, `mbtWarning`, `mbtError`, etc.). |
| `Primary` | `Boolean` | `False` | Uses theme accent fill (`EffectiveAccentColor`) and contrast foreground when `Tone = mbtNeutral`. |
| `Down` | `Boolean` | `False` | Keeps the button visually in a pressed/selected (`bsExclusive`) state. |
| `DropDownMenu` | `TPopupMenu` | `nil` | Popup menu opened by the dropdown segment, `DropDown`, `F4`, `Down`, or `Alt+Down`. |
| `DropDownWidth` | `Integer` | `28` | Logical 96-DPI width of the dropdown segment (clamped to `1..High(SmallInt)` and visually capped at half of `ClientWidth`). |
| `DropDownSpacing` | `Integer` | `2` | Vertical 96-DPI gap between the bottom of the button and the opened `DropDownMenu`. |
| `AutoSize` | `Boolean` | `False` | Automatically sizes to fit caption, largest state image, padding, and `DropDownWidth`. |
| `TabStop` | `Boolean` | `True` | Enables keyboard tab focus. |
| `Color` | `TColor` | `clBtnFace` | Resting fill color when unthemed. |
| `HoverColor` | `TColor` | `clBtnHighlight` | Hover fill color when unthemed. |
| `PressedColor` | `TColor` | `clBtnShadow` | Pressed/`Down` fill color when unthemed. |
| `DisabledColor` | `TColor` | `clBtnFace` | Disabled fill color when unthemed. |
| `BorderColor` | `TColor` | `clBtnShadow` | Border and divider color when unthemed (`clNone` hides both border and divider even when themed). |
| `RoundedCorners` | `Boolean` | `True` | Enables anti-aliased rounded corners. |
| `CornerRadius` | `Integer` | `4` | Logical 96-DPI corner radius when `RoundedCorners = True`. |
| `Glyph` | `TBitmap` | *(empty)* | Standalone bitmap fallback when no `Images` index is resolved. |
| `Images` | `TCustomImageList` | `nil` | Image list supplying primary-part icons. |
| `ImageWidth` | `Integer` | `0` | Desired 96-DPI image width (`0` uses image list default). |
| `ImageIndex` | `TImageIndex` | `-1` | Default (`bsUp`) image index and fallback for unspecified states. |
| `HotImageIndex` | `TImageIndex` | `-1` | Image index when hovered (`bsHot`). |
| `PressedImageIndex` | `TImageIndex` | `-1` | Image index when pressed (`bsDown`). |
| `DisabledImageIndex` | `TImageIndex` | `-1` | Image index when disabled (`bsDisabled`). |
| `SelectedImageIndex` | `TImageIndex` | `-1` | Image index when `Down = True` (`bsExclusive`). |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Click` | `procedure Click; override;` | Fires `OnClick` when the control is enabled. |
| `DropDown` | `procedure DropDown;` | Opens `DropDownMenu` at `(0, ClientHeight + ScaleMetric(DropDownSpacing))` with `PopupComponent := Self`. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnClick` | `TNotifyEvent` | Fired when the primary segment is clicked or activated via `Enter`/`Space`. |
| `OnDblClick` | `TNotifyEvent` | Fired on double-click of an active part. |
| `OnPaint` | `TNotifyEvent` | Fired after internal button painting completes. |
| `OnContextPopup` | `TContextPopupEvent` | Context menu trigger event. |
| `OnEnter`, `OnExit` | `TNotifyEvent` | Focus enter/exit events. |
| `OnKeyDown`, `OnKeyPress`, `OnKeyUp` | LCL keyboard events | Standard keyboard events. |
| `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave` | LCL mouse events | Standard pointer events. |
| `OnResize`, `OnChangeBounds` | `TNotifyEvent` | Layout change events. |

## Usage Example

```pascal
var
  SplitBtn: TModernSplitButton;
begin
  SplitBtn := TModernSplitButton.Create(Self);
  SplitBtn.Parent := Self;
  SplitBtn.ThemeManager := ThemeManager1;
  SplitBtn.Caption := 'Export';
  SplitBtn.Primary := True;
  SplitBtn.DropDownMenu := ExportPopupMenu;
  SplitBtn.OnClick := @HandleDefaultExport;
end;
```

## Design-Time and Notes

- **Property editors**: `ModernControlsReg` registers `TModernImageIndexEditor` for `ImageIndex`, `DisabledImageIndex`, `HotImageIndex`, `PressedImageIndex`, and `SelectedImageIndex`.
- **Divider visibility**: When themed, the vertical divider uses `Palette.EffectiveDividerColor` (or `EmphasisInk` when emphasized); setting `BorderColor := clNone` hides both the outer border and the internal divider.
- **Cocoa alpha transparency**: On macOS (`LCLCocoa`), `CreateWnd` calls `PrepareModernAlphaWindow(Self)` and `PaintButton` clears the alpha buffer when `Radius > 0`.

## See Also

- [TModernButton](TModernButton.md)
- [TModernBitButton](TModernBitButton.md)
- [TModernButtonGroup](TModernButtonGroup.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
