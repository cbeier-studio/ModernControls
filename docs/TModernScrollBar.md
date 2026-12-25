# TModernScrollBar

A custom-drawn, theme-aware horizontal or vertical scrollbar featuring slim resting thumbs that expand on hover, optional live or deferred thumb tracking, auto-repeating track and arrow clicks, mouse wheel scrolling, and keyboard navigation.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernScrollBar` ([`ModernScrollBar.pas`](../ModernScrollBar.pas)) |
| **Palette** | `ModernControls Bars` |
| **Inherits from** | `TCustomControl` -> `TWinControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales arrow button length (`17px`), minimum/default thumb lengths (`8px`/`32px`), `CornerRadius`, `ThumbThickness`, `HoverThumbThickness`, and arrow geometry via `Scale96ToForm`, and passes `GetCanvasScaleFactor` to `DrawModernRoundedRect`. |

## Overview

- Draws a slim rounded pill thumb (`ThumbThickness`, default `5`) that expands smoothly to `HoverThumbThickness` (default `9`) whenever the mouse hovers over the bar, the thumb is being dragged, or the control is focused.
- Reveals directional arrow buttons at the ends (and optional outer `BorderColor` frame) on mouse hover when enabled.
- Supports live dragging (`ThumbTracking = True`, firing `scTrack` during movement) as well as deferred dragging (`ThumbTracking = False`, visually previewing thumb movement and committing via `scPosition` and `scEndScroll` on release).
- Supports hold-to-repeat scrolling when pressing the decrease/increase arrows (`SmallChange`) or clicking the track before/after the thumb (`LargeChange`), starting after a 350 ms delay and repeating every 60 ms while the cursor remains over the pressed part.
- Supports proportional thumb sizing via `PageSize` (computing `EffectiveScrollMax = Max(Min, Max - PageSize + 1)` when `PageSize > 0`).
- Handles mouse wheel scrolling (`SmallChange` per wheel detent), keyboard navigation (`Left`/`Right` for horizontal, `Up`/`Down` for vertical, `PageUp`/`PageDown`, `Home`/`End`), and RTL horizontal mirroring.
- Sets `AccessibleRole := larScrollBar` and defaults to `121 x 17` logical pixels.

## Types and Enumerations

```pascal
type
  TModernScrollBarPart = (
    msbpNone,
    msbpDecrease,
    msbpTrackBefore,
    msbpThumb,
    msbpTrackAfter,
    msbpIncrease
  );
```

Uses standard LCL `StdCtrls` types: `TScrollBarKind` (`sbHorizontal`, `sbVertical`), `TScrollBarInc`, `TScrollEvent`, and `TScrollCode`.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ArrowColor` | `TColor` | `clBtnText` | Color of the hover arrow indicators when `ThemeManager` is `nil`. |
| `BorderColor` | `TColor` | `clNone` | Optional 1px hover border color (`clNone` disables the border even when themed). |
| `ButtonColor` | `TColor` | `clBtnFace` | Reserved arrow button surface color. |
| `CornerRadius` | `Integer` | `8` | Logical corner radius of the rounded thumb (clamped to `>= 0` and half the thumb's cross-axis thickness). |
| `HoverColor` | `TColor` | `clBtnHighlight` | Thumb color when hovered or focused (without a `ThemeManager`). |
| `HoverThumbThickness` | `Integer` | `9` | Logical thumb thickness when hovered, dragged, or focused (clamped to `>= 1`). |
| `Kind` | `TScrollBarKind` | `sbHorizontal` | Scrollbar orientation (`sbHorizontal` or `sbVertical`). Swaps `Width` and `Height` when toggled outside loading. |
| `LargeChange` | `TScrollBarInc` | `1` | Step amount for track clicks (`scPageUp`/`scPageDown`) and `PageUp`/`PageDown` keys. |
| `Max` | `Integer` | `100` | Maximum scroll range bound (raises `EInvalidOperation` if set below `Min`). |
| `Min` | `Integer` | `0` | Minimum scroll range bound (raises `EInvalidOperation` if set above `Max`). |
| `PageSize` | `Integer` | `0` | Visible page size (`0` uses a fixed 32px thumb; `> 0` sizes thumb proportionally and limits scroll max to `Max - PageSize + 1`). |
| `Position` | `Integer` | `0` | Current scroll position (clamped to `[Min, Max]`). |
| `PressedColor` | `TColor` | `clHighlight` | Thumb color while pressed/dragged (without a `ThemeManager`). |
| `SmallChange` | `TScrollBarInc` | `1` | Step amount for arrow buttons, arrow keys, and mouse wheel (`scLineUp`/`scLineDown`). |
| `TabStop` | `Boolean` | `False` | Whether the scrollbar participates in `Tab` focus cycling. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying track, thumb, hover, pressed, arrow, and divider colors. |
| `ThumbColor` | `TColor` | `clBtnShadow` | Resting thumb color when `ThemeManager` is `nil`. |
| `ThumbThickness` | `Integer` | `5` | Logical resting thumb thickness (clamped to `>= 1`). |
| `ThumbTracking` | `Boolean` | `True` | When `True`, updates `Position` continuously during thumb drag (`scTrack`); when `False`, commits on release. |
| `TrackColor` | `TColor` | `clBtnFace` | Background track fill color when `ThemeManager` is `nil`. |

Standard LCL properties also published: `Align`, `Anchors`, `BiDiMode`, `BorderSpacing`, `Constraints`, `Enabled`, `Hint`, `ParentBiDiMode`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `TabOrder`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `SetParams` | `procedure SetParams(APosition, AMin, AMax, APageSize: Integer);` | Updates `Position`, `Min`, `Max`, and `PageSize` atomically, firing `OnChange` if `Position` changed (raises `EInvalidOperation` if `AMax < AMin`). |
| `SetParams` (overload) | `procedure SetParams(APosition, AMin, AMax: Integer);` | Updates `Position`, `Min`, and `Max` while keeping the current `PageSize`. |
| `DraggingThumb` | `property DraggingThumb: Boolean read FDragging;` | Returns `True` while the user is actively dragging the scrollbar thumb. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired after `Position` changes at runtime. |
| `OnScroll` | `TScrollEvent` | Fired before applying an interactive scroll action (`ScrollCode`, `var ScrollPos`), allowing handlers to inspect or adjust `ScrollPos`. |
| `OnClick` / `OnDblClick` / `OnContextPopup` | Standard LCL | Standard mouse click and context popup events. |
| `OnEnter` / `OnExit` | Standard LCL | Standard focus events. |
| `OnKeyDown` / `OnKeyPress` / `OnKeyUp` / `OnUTF8KeyPress` | Standard LCL | Standard keyboard events. |
| `OnMouseDown` / `OnMouseEnter` / `OnMouseLeave` / `OnMouseMove` / `OnMouseUp` / `OnMouseWheel*` | Standard LCL | Standard pointer events. |
| `OnResize` / `OnChangeBounds` | Standard LCL | Standard bounds change events. |

## Usage Example

```pascal
uses
  StdCtrls, ModernScrollBar;

procedure TForm1.SetupScrollBar;
begin
  ModernScrollBar1.ThemeManager := ModernThemeManager1;
  ModernScrollBar1.Kind := sbVertical;
  ModernScrollBar1.SetParams(0, 0, 500, 50);
  ModernScrollBar1.SmallChange := 10;
  ModernScrollBar1.LargeChange := 50;
  ModernScrollBar1.ThumbTracking := True;
end;
```

## Design-Time and Notes

- Uses `SetParams` when changing `Min` and `Max` simultaneously to avoid raising `EInvalidOperation` if the new `Min` exceeds the old `Max` (or vice versa).
- If `PageSize > 0`, interactive scrolling caps `Position` at `Max(Min, Max - PageSize + 1)`, matching standard LCL scrollbar semantics.

## See Also

- [TModernSlider](TModernSlider.md)
- [TModernScrollBox](TModernScrollBox.md)
- [ModernControls Component Index](README.md)
