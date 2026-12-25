# TModernSlider

A theme-aware single-value or dual-thumb range slider supporting horizontal and vertical orientations, tick marks, optional value captions, and `-`/`+` step buttons.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernSlider` ([`ModernSlider.pas`](../ModernSlider.pas)) |
| **Palette** | `ModernControls Bars` |
| **Inherits from** | `TCustomControl` -> `TWinControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales thumb radius (`8px`), track width (`6px`), `ThumbBorderWidth`, tick dimensions, step buttons, and spacing via `Scale96ToForm`, and passes `GetCanvasScaleFactor` to `DrawModernRoundedRect`. |

## Overview

- Supports single-thumb selection (`RangeMode = False`) and dual-thumb interval selection (`RangeMode = True`, maintaining `Min <= Value <= EndValue <= Max`).
- Supports horizontal (`msloHorizontal`) and vertical (`msloVertical`, bottom-to-top) orientations, automatically reversing horizontal direction under RTL `BiDiMode`.
- Optionally displays `-` and `+` step buttons on the track ends (`ShowButtons = True`, available in single-thumb mode) that adjust `Value` by `Step`.
- Supports configurable tick marks (`ShowTickMarks`, `TickInterval`, `TickSize`, `TickWidth`, `TickColor`) with automatic tick density throttling to prevent overlap.
- Optionally displays the live value (`'Value'` or `'Value - EndValue'` in range mode) via `ShowCaption` and `Layout` (`mslAbove`, `mslBelow`, `mslLeft`, `mslRight`), tracking the active thumb along the parallel axis.
- Full keyboard support: `Left`/`Right` (RTL-aware), `Up`/`Down` (step by `Step`), `Home`/`End` (jump to `Min`/`Max`), and `Space` in range mode to toggle focus between the start and end thumbs.
- Sets `AccessibleRole := larTrackBar` and defaults to `180 x 32` logical pixels.

## Types and Enumerations

```pascal
type
  TModernSliderOrientation = (msloHorizontal, msloVertical);

  TModernSliderLayout = (mslLeft, mslRight, mslAbove, mslBelow);
```

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AutoSize` | `Boolean` | `False` | Adjusts the cross-axis dimension to fit the track, tick band, and caption. |
| `BarColor` | `TColor` | `clHighlight` | Color of the filled progress/selected range segment when `ThemeManager` is `nil`. |
| `Color` | `TColor` | `clBtnFace` | Background fill color (`clNone` enables transparent `ParentBackground`). |
| `EndValue` | `Integer` | `100` | Upper thumb value used when `RangeMode = True` (kept `>= Value` outside loading). |
| `Layout` | `TModernSliderLayout` | `mslAbove` | Caption placement relative to the slider track (`mslLeft`, `mslRight`, `mslAbove`, `mslBelow`). |
| `Max` | `Integer` | `100` | Maximum slider value. |
| `Min` | `Integer` | `0` | Minimum slider value. |
| `Orientation` | `TModernSliderOrientation` | `msloHorizontal` | Horizontal or vertical slider orientation. |
| `ParentColor` | `Boolean` | `True` | Inherits parent surface color when `True`. |
| `RangeMode` | `Boolean` | `False` | Enables dual-thumb range selection (`Value`..`EndValue`). Disables `ShowButtons` layout while active. |
| `ShowButtons` | `Boolean` | `False` | Shows `-` and `+` step buttons at the ends of the track when `RangeMode = False`. |
| `ShowCaption` | `Boolean` | `False` | Displays the current numeric value (or `'Value - EndValue'` range) according to `Layout`. |
| `ShowTickMarks` | `Boolean` | `False` | Draws tick marks along the track. |
| `Step` | `Integer` | `1` | Increment/decrement amount for keyboard arrows and step buttons (clamped to `>= 1`). |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via `Tab`. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying track, accent, thumb surface, focus, tick, and caption colors. |
| `ThumbBorderColor` | `TColor` | `clHighlight` | Border color of the circular thumb (`clNone` disables border even when themed). |
| `ThumbBorderWidth` | `Integer` | `2` | Logical thumb border thickness in pixels (clamped to `>= 0` and thumb radius). |
| `ThumbColor` | `TColor` | `clWindow` | Fill color of the circular thumb when `ThemeManager` is `nil`. |
| `TickColor` | `TColor` | `clDefault` | Tick mark color (`clDefault` resolves to theme `MutedTextColor` or `clGrayText`; `clNone` hides ticks). |
| `TickInterval` | `Integer` | `0` | Value step between ticks; `0` chooses an automatic interval (up to 10 intervals). |
| `TickSize` | `Integer` | `4` | Logical length of tick marks perpendicular to the track (`0..High(SmallInt)`). |
| `TickWidth` | `Integer` | `1` | Logical thickness of tick marks along the track (`0..High(SmallInt)`). |
| `TrackColor` | `TColor` | `clBtnShadow` | Color of the unfilled slider track when `ThemeManager` is `nil`. |
| `Value` | `Integer` | `0` | Current slider value (or lower bound in `RangeMode`). |

Standard LCL properties also published: `Align`, `Anchors`, `BiDiMode`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentBiDiMode`, `ParentFont`, `ParentShowHint`, `ShowHint`, `TabOrder`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `SetLimits` | `procedure SetLimits(AMin, AMax: Integer);` | Sets `Min` and `Max` atomically, clamping `Value` and `EndValue` into the new bounds. |
| `SetRange` | `procedure SetRange(AStart, AEnd: Integer);` | Sets `Value` and `EndValue` atomically (automatically ordering `Min(AStart, AEnd)` and `Max(AStart, AEnd)`). |
| `EraseBackground` | `procedure EraseBackground(DC: HDC); override;` | Suppresses background erase when `Color = clNone` for flicker-free transparent compositing. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired whenever `Value` or `EndValue` changes at runtime. |
| `OnClick` / `OnDblClick` / `OnContextPopup` | Standard LCL | Standard mouse click and context popup events. |
| `OnEnter` / `OnExit` | Standard LCL | Fired when the slider gains or loses keyboard focus. |
| `OnKeyDown` / `OnKeyUp` / `OnKeyPress` / `OnUTF8KeyPress` | Standard LCL | Standard keyboard events. |
| `OnMouseDown` / `OnMouseMove` / `OnMouseUp` / `OnMouseEnter` / `OnMouseLeave` / `OnMouseWheel*` | Standard LCL | Standard pointer events. |
| `OnResize` / `OnChangeBounds` | Standard LCL | Standard bounds change events. |

## Usage Example

```pascal
uses
  ModernSlider;

procedure TForm1.SetupPriceRangeSlider;
begin
  ModernSlider1.ThemeManager := ModernThemeManager1;
  ModernSlider1.RangeMode := True;
  ModernSlider1.SetLimits(0, 500);
  ModernSlider1.SetRange(100, 350);
  ModernSlider1.Step := 10;
  ModernSlider1.ShowTickMarks := True;
  ModernSlider1.TickInterval := 50;
  ModernSlider1.ShowCaption := True;
  ModernSlider1.Layout := mslAbove;
end;
```

## Design-Time and Notes

- When `RangeMode = True` and both thumbs overlap at the same position, dragging decides which thumb moves based on the initial drag direction.
- `Min`, `Max`, `Value`, and `EndValue` reconcile in `Loaded` so `.lfm` streaming order cannot prematurely clamp values.
- When `ThemeManager` is assigned, setting `ThumbBorderColor := clNone` still disables the thumb border.

## See Also

- [TModernScrollBar](TModernScrollBar.md)
- [TModernProgressBar](TModernProgressBar.md)
- [TModernStatusBar](TModernStatusBar.md)
- [ModernControls Component Index](README.md)
