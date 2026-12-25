# TModernButton

A lightweight, flat/rounded modern graphic button built on `TSpeedButton` with theme awareness, semantic emphasis tones, optional dropdown menus, and an integrated badge. Use it for toolbar actions, embedded editor buttons, and compact triggers that do not need keyboard tab focus.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernButton` ([`ModernButton.pas`](../ModernButton.pas)) |
| **Palette** | `ModernControls Buttons` |
| **Inherits from** | `TSpeedButton -> TCustomSpeedButton -> TGraphicControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (`ThemeManager`; also inherits `TModernEdit.CurrentTheme` when `ThemeManager = nil` and `Parent is TModernEdit`) |
| **HiDPI** | Scales `CornerRadius` via `Scale96ToForm`, dropdown arrow/chevron/badge gaps via `Scale96ToFont`, badge font via `ScaleFontsPPI`, and anti-aliased rounded geometry using `GetCanvasScaleFactor` |

## Overview

- Renders anti-aliased rounded corners (`RoundedCorners`, `CornerRadius`) with per-state fills (`Color`, `HoverColor`, `PressedColor`, `DisabledColor`) or active `ThemeManager` tokens.
- Supports semantic emphasis through `Tone` (`TModernBadgeTone`) and `Primary`: `Tone <> mbtNeutral` applies the resolved tone fill with automatic contrast foreground and shaded hover/pressed fills (`ModernButtonToneShade`), while `Primary = True` (with `Tone = mbtNeutral` and an active theme) fills with `EffectiveAccentColor` / `EffectiveOnAccentColor` and highlights the border on hover/press.
- Supports an attached `DropDownMenu` (`TPopupMenu`) with an optional downward chevron (`ShowDropDownArrow`); clicking invokes `OnClick` first and then opens the menu via `DropDown`.
- Includes direct `Badge*` properties backed by an internal `TModernBadge` instance, supporting both inline (`mbbpLeft`, `mbbpRight`, `mbbpTop`, `mbbpBottom`) and corner-overlay (`mbbpTopRight`, `mbbpTopLeft`, `mbbpBottomRight`, `mbbpBottomLeft`) placement with RTL mirroring.
- Supports `ShowImage` to toggle glyph/image-list rendering without clearing `Glyph` or `ImageIndex`.
- Because it descends from `TSpeedButton` (`TGraphicControl`), it has no window handle and cannot receive keyboard focus; for a focusable button with `TabStop`, `Default`, `Cancel`, and `ModalResult`, use [TModernBitButton](TModernBitButton.md).

## Types and Enumerations

### `TModernButtonBadgePosition`

```pascal
TModernButtonBadgePosition = (
  mbbpRight,
  mbbpLeft,
  mbbpTop,
  mbbpBottom,
  mbbpTopRight,
  mbbpTopLeft,
  mbbpBottomRight,
  mbbpBottomLeft
);
```

- Inline positions (`mbbpRight`, `mbbpLeft`, `mbbpTop`, `mbbpBottom`) participate in preferred size and sit alongside the button content.
- Corner positions (`mbbpTopRight`, `mbbpTopLeft`, `mbbpBottomRight`, `mbbpBottomLeft`) paint as overlays inset from the corresponding button corner.
- Left/right positions automatically mirror when `UseRightToLeftAlignment` is `True`.

### Shared Drawing Types and Constants in `ModernButton`

- `TModernChevronDirection = (mcdDown, mcdUp, mcdLeft, mcdRight)`
- `TModernCorner = (mcTopLeft, mcTopRight, mcBottomLeft, mcBottomRight)` and `TModernCorners = set of TModernCorner` (`const ModernAllCorners`)
- `TModernGlyphCoverage = function(X, Y: Double): Boolean is nested` — Coverage callback used by `DrawModernGlyphMask` for supersampled monochrome glyph rasterization.
- `const ModernDropDownArrowWidth = 16` — Default logical width (at 96 DPI) reserved for the dropdown chevron strip.

See [TModernBadge](TModernBadge.md) for `TModernBadgeTone`, `TModernBadgeVariant`, and `TModernBadgeSize`.

## Published Properties

Inherits standard `TSpeedButton` properties including `Action`, `Align`, `AllowAllUp`, `Anchors`, `AutoSize`, `BiDiMode`, `BorderSpacing`, `Caption`, `Color`, `Constraints`, `Down`, `Enabled`, `Flat`, `Font`, `Glyph`, `GroupIndex`, `Hint`, `ImageIndex`, `Images`, `ImageWidth`, `Layout`, `Margin`, `NumGlyphs`, `PopupMenu`, `ShowCaption`, `ShowHint`, `Spacing`, `Transparent`, and `Visible`.

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager providing colors for normal, hover, pressed, disabled, border, and emphasis states. |
| `Tone` | `TModernBadgeTone` | `mbtNeutral` | Semantic emphasis tone (`mbtPrimary`, `mbtSuccess`, `mbtWarning`, `mbtError`, etc.). Overrides `Primary` when not `mbtNeutral`. |
| `Primary` | `Boolean` | `False` | When `True` (and `Tone = mbtNeutral`, `ThemeManager` active), paints the button with `EffectiveAccentColor` and `EffectiveOnAccentColor`. |
| `DropDownMenu` | `TPopupMenu` | `nil` | Popup menu opened below the button on click or when calling `DropDown`. |
| `ShowDropDownArrow` | `Boolean` | `True` | Displays a downward chevron when `DropDownMenu` is assigned. |
| `ShowImage` | `Boolean` | `True` | Controls whether the button's `Glyph` or `Images` icon is measured and painted. |
| `ShowBadge` | `Boolean` | `False` | Shows or hides the integrated badge. |
| `BadgePosition` | `TModernButtonBadgePosition` | `mbbpRight` | Inline or corner placement of the badge. |
| `BadgeSize` | `TModernBadgeSize` | `mbsMedium` | Size tier of the badge (`mbsExtraSmall` through `mbsExtraLarge`). |
| `BadgeCaption` | `TCaption` | `''` | Text inside the badge; when empty, renders as a status dot. |
| `BadgeColor` | `TColor` | `clDefault` | Custom badge color used when `BadgeTone = mbtCustom`. |
| `BadgeFont` | `TFont` | *(tracks `Font`)* | Custom font for the badge; stored in `.lfm` only when modified. Assigning `nil` restores tracking of `Font`. |
| `BadgeTone` | `TModernBadgeTone` | `mbtNeutral` | Semantic color tone of the badge. |
| `BadgeVariant` | `TModernBadgeVariant` | `mbvSoft` | Visual style of the badge (`mbvSoft`, `mbvSolid`, `mbvOutline`, `mbvGhost`). |
| `HoverColor` | `TColor` | `clBtnHighlight` | Fill color when hovered (used when unthemed and not emphasized). |
| `PressedColor` | `TColor` | `clBtnShadow` | Fill color when pressed or `Down` (used when unthemed and not emphasized). |
| `DisabledColor` | `TColor` | `clBtnFace` | Fill color when disabled (used when unthemed). |
| `BorderColor` | `TColor` | `clBtnShadow` | Border outline color. Set to `clNone` to hide the border even when themed. |
| `CornerRadius` | `Integer` | `4` | Logical corner radius in 96-DPI pixels when `RoundedCorners` is `True`. |
| `RoundedCorners` | `Boolean` | `True` | Enables anti-aliased rounded corners. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Click` | `procedure Click; override;` | Invokes inherited `Click` (`OnClick` / `Action`), then opens `DropDownMenu` via `DropDown` if enabled and still alive. |
| `DropDown` | `procedure DropDown; virtual;` | Opens `DropDownMenu` aligned to the bottom-left of the button (`ClientHeight + 2` scaled) with `PopupComponent := Self`. |
| `SetEmbeddedCornerRadius` | `procedure SetEmbeddedCornerRadius(Value: Integer);` | Overrides the effective corner radius (when `CornerRadius = 4`) for buttons embedded inside composite controls such as edit buttons. |
| `ScaleFontsPPI` | `procedure ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double); override;` | Scales custom `BadgeFont` (or resyncs it with `Font`) on DPI changes. |

## Events

Inherits standard `TSpeedButton` events:

| Event | Type | Description |
| --- | --- | --- |
| `OnClick` | `TNotifyEvent` | Fired when the button is clicked (before `DropDownMenu` opens). |
| `OnDblClick` | `TNotifyEvent` | Fired on double-click. |
| `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave` | LCL mouse events | Standard pointer interaction events. |
| `OnResize`, `OnChangeBounds` | `TNotifyEvent` | Fired when the button size or bounds change. |

## Usage Example

```pascal
var
  Btn: TModernButton;
begin
  Btn := TModernButton.Create(Self);
  Btn.Parent := Self;
  Btn.ThemeManager := ThemeManager1;
  Btn.Caption := 'Notifications';
  Btn.Primary := True;
  Btn.ShowBadge := True;
  Btn.BadgeCaption := '3';
  Btn.BadgeTone := mbtError;
  Btn.BadgeVariant := mbvSolid;
  Btn.BadgePosition := mbbpRight;
  Btn.DropDownMenu := PopupMenu1;
  Btn.AutoSize := True;
end;
```

## Design-Time and Notes

- **No keyboard focus**: Since `TModernButton` inherits from `TSpeedButton` (`TGraphicControl`), it does not support `TabStop`, `Default`, `Cancel`, or `ModalResult`. Use [TModernBitButton](TModernBitButton.md) for dialog buttons and keyboard-accessible actions.
- **Flat contrast**: When `Flat = True` and themed, `EffectiveSymbolColor` automatically adjusts text/icon contrast against `ModernParentSurfaceColor` in resting and disabled states.
- **Helper utilities**: `ModernButton.pas` also exports anti-aliased drawing primitives (`CreateModernAlphaImage`, `DrawModernGlyphMask`, `DrawModernRoundedRect`, `DrawModernRoundedShadow`, `DrawModernChevron`, `DrawModernTriangle`, `DrawModernCheckMark`, `DrawModernCircle`, `DrawModernCross`, `DrawModernMagnifier`, `DrawModernClock`), surface/Cocoa alpha helpers (`ModernParentSurfaceColor`, `ModernHasCustomParentSurface`, `PaintModernParentBackground`, `PaintModernSurface`, and on `LCLCocoa` `PrepareModernAlphaWindow` / `ClearModernAlphaWindow`), and color helpers (`ModernBlendColor`, `ModernButtonEmphasis`, `ModernButtonToneShade`) used across the package.

## See Also

- [TModernBitButton](TModernBitButton.md)
- [TModernColorButton](TModernColorButton.md)
- [TModernSplitButton](TModernSplitButton.md)
- [TModernBadge](TModernBadge.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
