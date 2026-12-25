# TModernProgressRing

A circular, theme-aware progress indicator supporting determinate arc progress with optional centered percentage text and continuous indeterminate spinning animation.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernProgressRing` ([`ModernProgressRing.pas`](../ModernProgressRing.pas)) |
| **Palette** | `ModernControls Gauges` |
| **Inherits from** | `TGraphicControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `Thickness` using the parent design control's `PixelsPerInch / 96` ratio and passes `GetCanvasScaleFactor` to `DrawModernCircle` for crisp anti-aliased rendering. |

## Overview

- Draws a centered circular track and progress arc fitting within `Min(ClientWidth, ClientHeight)`.
- Supports arbitrary integer ranges (`Min`..`Max`) via `Position`, automatically clamping out-of-range values outside `.lfm` loading.
- Supports `Indeterminate` spinning mode: sweeps a 90-degree arc continuously around the ring over a 1000 ms period using an internal 16 ms `TTimer` (automatically paused at design time or when hidden).
- Supports semantic tones through `Tone` (`TModernBadgeTone`), overriding `BarColor` / theme accent when not `mbtNeutral`.
- Optionally renders a centered percentage label (`ShowPercentage`) when determinate and the text fits inside the ring's inner aperture.
- Sets `AccessibleRole := larProgressIndicator` and defaults to `48 x 48` logical pixels.

## Types and Enumerations

`TModernProgressRing` defines no unit-specific enums. Its `Tone` property uses `TModernBadgeTone` from `ModernBadge` (`mbtNeutral`, `mbtInfo`, `mbtSuccess`, `mbtWarning`, `mbtDanger`, `mbtAccent`).

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `BarColor` | `TColor` | `clHighlight` | Arc color when `ThemeManager` is `nil` and `Tone = mbtNeutral`. |
| `Indeterminate` | `Boolean` | `False` | Enables continuous spinning spinner animation (hides percentage text). |
| `Max` | `Integer` | `100` | Upper bound of the progress range. Keeps `Min <= Max` and clamps `Position`. |
| `Min` | `Integer` | `0` | Lower bound of the progress range. Keeps `Min <= Max` and clamps `Position`. |
| `Position` | `Integer` | `0` | Current progress value within `[Min, Max]`. |
| `ShowPercentage` | `Boolean` | `False` | Displays centered integer percentage (`'<n>%'`) inside the ring when `Indeterminate = False` and space permits. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying `SelectionColor` (track), `EffectiveAccentColor` (arc), and `TextColor` (percentage). |
| `Thickness` | `Integer` | `4` | Logical stroke thickness of the ring in pixels at 96 DPI (clamped to `>= 1` and capped at `(Diameter - 1) div 2`). |
| `Tone` | `TModernBadgeTone` | `mbtNeutral` | Semantic status tone; non-neutral tones override the arc color via `ModernToneColor`. |
| `TrackColor` | `TColor` | `clBtnShadow` | Full-circle background track color when `ThemeManager` is `nil`. |

Standard LCL properties also published: `Align`, `Anchors`, `BiDiMode`, `BorderSpacing`, `Constraints`, `Font`, `Hint`, `ParentBiDiMode`, `ParentFont`, `ParentShowHint`, `ShowHint`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes defaults (`Thickness = 4`, `Min = 0`, `Max = 100`, size `48 x 48`) and internal animation timer. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnClick` | `TNotifyEvent` | Standard LCL click event. |
| `OnDblClick` | `TNotifyEvent` | Standard LCL double-click event. |
| `OnContextPopup` | `TContextPopupEvent` | Fired when a context menu is requested. |
| `OnMouseDown` / `OnMouseMove` / `OnMouseUp` | `TMouseEvent` / `TMouseMoveEvent` | Standard LCL mouse input events. |
| `OnMouseEnter` / `OnMouseLeave` | `TNotifyEvent` | Fired when the pointer enters or leaves the control. |
| `OnMouseWheel` / `OnMouseWheelDown` / `OnMouseWheelUp` | `TMouseWheelEvent` / `TMouseWheelUpDownEvent` | Standard LCL mouse wheel events. |
| `OnResize` / `OnChangeBounds` | `TNotifyEvent` | Fired when the control dimensions change. |

## Usage Example

```pascal
uses
  ModernProgressRing, ModernBadge;

procedure TForm1.ShowUploadProgress(Percent: Integer);
begin
  ModernProgressRing1.ThemeManager := ModernThemeManager1;
  ModernProgressRing1.Indeterminate := False;
  ModernProgressRing1.ShowPercentage := True;
  ModernProgressRing1.Thickness := 5;
  ModernProgressRing1.Tone := mbtInfo;
  ModernProgressRing1.Position := Percent;
end;
```

## Design-Time and Notes

- Percentage text is automatically omitted if the measured text diagonal exceeds the ring's inner diameter (`Hypot(TextSize.CX, TextSize.CY) > Diameter - 2 * Stroke - 2`), preventing clipped text in small rings.
- `Min`, `Max`, and `Position` reconcile in `Loaded` so `.lfm` property ordering does not clamp streamed values prematurely.

## See Also

- [TModernProgressBar](TModernProgressBar.md)
- [TModernStatusBar](TModernStatusBar.md)
- [ModernControls Component Index](README.md)
