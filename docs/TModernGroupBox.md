# TModernGroupBox

A themed group container inheriting from `TModernPanel` that renders an integrated header band (`HeaderColor`, `HeaderFont`, `Caption`) and horizontal divider inside the rounded frame, with a border-protected child area below the header. Its content stays expanded and the header has no collapse toggle. Use `TModernGroupBox` to visually organize related form inputs or settings on a rounded modern surface.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernGroupBox` ([`ModernGroupBox.pas`](../ModernGroupBox.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | [`TModernPanel`](TModernPanel.md) → `TCustomPanel` → `TCustomControl` → `TWinControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales header height (`Max(Scale96ToFont(36), Abs(HeaderFont.Height) + Scale96ToFont(8))`), horizontal header padding (`Scale96ToFont(12)`), header divider height, and border-protection stroke (`Max(1, Scale96ToFont(1))`); inherits `TModernPanel` corner, border, decoration, and shadow scaling. |

## Overview

- Draws `Caption` inside the top header band above a 1-px (DPI-scaled) divider (`Palette.EffectiveDividerColor` when themed, or `clBtnShadow`). The caption is vertically centered, single-line, and clipped with an ellipsis if space is narrow.
- Automatically adjusts `ClientRect` (`AdjustClientRect`) below the header band and insets visible border edges (plus rounded corner radii where applicable) so aligned children stay inside the frame without overlapping the header or rounded borders.
- Reserves the header band even when `Caption` is empty.
- Unaligned (`Align = alNone`) direct children are automatically kept inside the border-protected content rectangle below the header whenever inserted, moved, or resized. When a child's minimum-size constraints exceed the available space, enlarge the group box to fit.
- Respects `UseRightToLeftReading` and `UseRightToLeftAlignment` for right-to-left locales.
- Exposes virtual protected hooks (`GetSurfaceHeader`, `HeaderDividerVisible`, `HeaderBounds`, `HeaderCaptionBounds`, `ProtectContentBorder`, `ChildTopLimit`, `HeaderPixels`, `HeaderChanged`) used by subclasses such as [`TModernExpandPanel`](TModernExpandPanel.md).

## Published Properties

Inherits all surface, border, rounded corner, decoration strip, shadow, tone, theme, and layout properties from [`TModernPanel`](TModernPanel.md). Header properties follow.

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Caption` | `TCaption` | `''` | Heading displayed in the top header band. |
| `HeaderColor` | `TColor` | `clDefault` | Header fill. `clDefault` and `clNone` use the panel surface. The body uses the inherited surface color. |
| `HeaderFont` | `TFont` | Bold control font (`stored` only when customized) | Header typography. An explicit non-`clDefault` color overrides the theme text color when enabled. Assign `nil` at runtime to restore default bold inheritance from `Font`. |

## Public Properties and Methods

Inherits `Invalidate` and `EffectiveSurfaceColor` from [`TModernPanel`](TModernPanel.md). Overrides introduced on `TModernGroupBox`:

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes `HeaderColor := clDefault` and creates the default bold `HeaderFont` synced to `Font`. |
| `Destroy` | `destructor Destroy; override;` | Frees `HeaderFont` and inherited resources. |
| `InsertControl` | `procedure InsertControl(AControl: TControl; Index: Integer); override;` | Attaches a bounds-change handler to direct child controls so unaligned children stay inside the content area below the header. |
| `RemoveControl` | `procedure RemoveControl(AControl: TControl); override;` | Removes the bounds-change handler before detaching the child control. |

## Events

Inherits all mouse, click, resize, and bounds events from [`TModernPanel`](TModernPanel.md).

## Usage Example

```pascal
var
  Group: TModernGroupBox;
begin
  Group := TModernGroupBox.Create(Self);
  Group.Parent := Self;
  Group.SetBounds(16, 16, 300, 180);
  Group.ThemeManager := ModernThemeManager1;
  Group.Caption := 'Connection Settings';
  Group.Tone := mstCustom;
  Group.Color := clWhite;
  Group.HeaderColor := clNavy;
  Group.HeaderFont.Color := clWhite;
  Group.CornerRadius := 10;
end;
```

## Design-Time and Notes

- Header fill follows the same rounded frame as the body. Set `Tone = mstCustom` when the body should use local `Color` while a theme is active.
- Changing `Caption`, `Font` or `HeaderFont` triggers `HeaderChanged`, invalidating preferred size and realigning child controls.

## See Also

- [TModernPanel](TModernPanel.md)
- [TModernExpandPanel](TModernExpandPanel.md)
- [TModernCard](TModernCard.md)
- [ModernControls Component Index](README.md)
