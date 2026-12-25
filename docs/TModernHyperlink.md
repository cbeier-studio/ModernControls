# TModernHyperlink

A focusable, keyboard-accessible hyperlink control (`TCustomControl`) supporting optional leading icons, custom hover typography, theme accent colors, focus rings, and automatic URL launching. Use it for external web links, documentation links, and inline navigation actions.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernHyperlink` ([`ModernHyperlink.pas`](../ModernHyperlink.pas)) |
| **Palette** | `ModernControls Labels` |
| **Inherits from** | `TCustomControl -> TWinControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (`ThemeManager`) |
| **HiDPI** | Scales padding (`4`), icon gap (`4`), fallback `Glyph` dimensions, and themed focus border width (`1`) via `Scale96ToFont`; resolves `Images.ResolutionForPPI` with `GetCanvasScaleFactor` and scales `HoverFont.Height` in `ChangeScale` |

## Overview

- Displays clickable link text with a hand cursor (`Cursor = crHandPoint`), focusable tab stop (`TabStop = True`), and `AccessibleRole = larButton` (default size `160x32`).
- Invokes `OnClick` when assigned; otherwise launches `URL` via LCL `OpenURL(URL)` when `URL <> ''`.
- Supports keyboard activation via `Enter` or `Space` (triggered on `KeyUp` while focused to prevent unintended repeat launches) and renders a focus indicator (`ShowFocusBorder`) using `Palette.FocusColor` when themed or `Canvas.DrawFocusRect` when unthemed.
- Supports an optional leading icon from `Images` (`ImageIndex`, `ImageWidth`) or a fallback `Glyph` bitmap (`Images` takes priority when valid), mirroring to the right side under `UseRightToLeftAlignment`.
- Supports a dedicated `HoverFont` (for example, adding `[fsUnderline]`); `CalculatePreferredSize` measures both `Font` and `HoverFont` so `AutoSize` avoids layout shifts on hover.
- With `ParentColor = True` (the default), the link shows the painted parent surface, including custom-painted panels and native tab backgrounds. Set `ParentColor = False` and choose `Color` for a solid fill.

## Published Properties

In addition to standard LCL layout and appearance properties (`Align`, `Anchors`, `BiDiMode`, `BorderSpacing`, `Caption`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentBiDiMode`, `ParentFont`, `ParentShowHint`, `ShowHint`, `TabOrder`, `Visible`):

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying link accent color (`EffectiveAccentColor`), disabled color (`MutedTextColor`), and focus ring (`FocusColor`). |
| `URL` | `string` | `''` | Target URI opened via `OpenURL` on click when `OnClick` is not assigned. |
| `AutoSize` | `Boolean` | `False` | Sizes the control to fit its caption (accounting for `HoverFont`), and icon. Height is the greater of the text and icon heights. |
| `HoverFont` | `TFont` | *(default font)* | Font used while enabled and hovered (only applied when `not HoverFont.IsDefault`). |
| `DisabledColor` | `TColor` | `clDefault` | Text color when disabled and unthemed (`clDefault` resolves to `clGrayText`). |
| `Images` | `TCustomImageList` | `nil` | Image list supplying a leading icon (takes precedence over `Glyph` when `ImageIndex` is valid). |
| `ImageIndex` | `Integer` | `-1` | Index of the icon in `Images`. |
| `ImageWidth` | `Integer` | `0` | Desired 96-DPI icon width (`0` uses the image list's default width). |
| `Glyph` | `TBitmap` | *(empty)* | Fallback bitmap icon drawn when no valid `Images`/`ImageIndex` is configured. |
| `ShowFocusBorder` | `Boolean` | `True` | Draws a focus border around the control when focused and enabled. |
| `Color` | `TColor` | `clDefault` | Background fill color painted only when `ParentColor = False`. |
| `ParentColor` | `Boolean` | `True` | Inherits parent background when `True`. |
| `Cursor` | `TCursor` | `crHandPoint` | Pointer cursor shown over the hyperlink. |
| `TabStop` | `Boolean` | `True` | Enables keyboard tab navigation. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes `HoverFont`, `Glyph`, image link, `Cursor := crHandPoint`, `TabStop := True`, `ShowFocusBorder := True`, and bounds (`160x32`). |
| `Destroy` | `destructor Destroy; override;` | Unregisters image list notifications and frees `Glyph` and `HoverFont`. |
| `Click` | `procedure Click; override;` | Executes `OnClick` if assigned; otherwise calls `OpenURL(URL)` if `URL <> ''` (when enabled and outside `csDesigning`/`csLoading`/`csDestroying`). |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnClick` | `TNotifyEvent` | Fired on click or `Enter`/`Space` activation. Assigning `OnClick` overrides the default `OpenURL(URL)` action. |
| `OnDblClick`, `OnContextPopup` | LCL events | Standard double-click and context popup events. |
| `OnEnter`, `OnExit` | `TNotifyEvent` | Focus enter/exit notifications. |
| `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnUTF8KeyPress` | LCL keyboard events | Standard keyboard events. |
| `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp` | LCL mouse events | Standard pointer events. |
| `OnResize`, `OnChangeBounds` | `TNotifyEvent` | Layout change notifications. |

## Usage Example

```pascal
var
  Link: TModernHyperlink;
begin
  Link := TModernHyperlink.Create(Self);
  Link.Parent := Self;
  Link.ThemeManager := ThemeManager1;
  Link.Caption := 'View documentation';
  Link.URL := 'https://www.lazarus-ide.org/';
  Link.HoverFont.Assign(Link.Font);
  Link.HoverFont.Style := [fsUnderline];
  Link.AutoSize := True;
end;
```

## Design-Time and Notes

- **Property editor**: `ModernControlsReg` registers `TModernImageIndexEditor` for `TModernHyperlink.ImageIndex`, showing icon previews from `Images`.
- **Custom click handling**: Because `Click` only calls `OpenURL(URL)` when `OnClick` is unassigned, if you assign an `OnClick` handler for logging or confirmation and still want to open the URL, call `OpenURL(TModernHyperlink(Sender).URL)` explicitly inside your handler.

## See Also

- [TModernLabel](TModernLabel.md)
- [TModernButton](TModernButton.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
