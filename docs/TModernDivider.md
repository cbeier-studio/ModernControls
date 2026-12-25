# TModernDivider

A lightweight, theme-aware horizontal or vertical separator line with optional inset margins and an embedded caption aligned at the start, center, or end.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDivider` ([`ModernDivider.pas`](../ModernDivider.pas)) |
| **Palette** | `ModernControls Bars` |
| **Inherits from** | `TGraphicControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `Thickness`, `Inset`, and `CaptionGap` via `Scale96ToForm` when hosted on a design control. |

## Overview

- Draws a crisp horizontal (`mdoHorizontal`) or vertical (`mdoVertical`) hairline or custom-thickness divider line without filling an opaque background (`csOpaque` removed).
- Supports an optional `Caption` placed at the start (`mdcpStart`), center (`mdcpCenter`), or end (`mdcpEnd`) of the divider, automatically breaking the line on either side with a configurable `CaptionGap`.
- Supports leading/trailing line `Inset` margins on both ends of the main axis.
- When `AutoSize = True`, sizes the cross-axis (`Height` for horizontal, `Width` for vertical) to fit `Thickness` and any `Caption`.
- When bound to a `ThemeManager`, automatically uses `Palette.EffectiveDividerColor` for the line and `Palette.MutedTextColor` for the caption.
- Default control size is `160 x 24` logical pixels.

## Types and Enumerations

```pascal
type
  TModernDividerOrientation = (mdoHorizontal, mdoVertical);

  TModernDividerCaptionPosition = (mdcpStart, mdcpCenter, mdcpEnd);
```

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AutoSize` | `Boolean` | `False` | Adjusts the cross-axis dimension to match line thickness and caption text height/width. |
| `Caption` | `TCaption` | `''` | Optional label embedded in the divider line (`csSetCaption` is disabled so default caption stays empty at design time). |
| `CaptionGap` | `Integer` | `8` | Logical pixel gap between the caption and adjacent line segments (clamped to `>= 0`). |
| `CaptionPosition` | `TModernDividerCaptionPosition` | `mdcpCenter` | Horizontal or vertical placement of `Caption` along the divider (`mdcpStart`, `mdcpCenter`, `mdcpEnd`). |
| `Inset` | `Integer` | `0` | Logical margin inset from both ends of the divider axis (clamped to `>= 0`). |
| `LineColor` | `TColor` | `clBtnShadow` | Line color when `ThemeManager` is `nil` (`clNone` hides the line). |
| `Orientation` | `TModernDividerOrientation` | `mdoHorizontal` | Draws a horizontal or vertical divider. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying `EffectiveDividerColor` and `MutedTextColor`. |
| `Thickness` | `Integer` | `1` | Logical line stroke thickness in pixels (clamped to `>= 1`). |

Standard LCL properties also published: `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `DragCursor`, `DragMode`, `Font`, `ParentFont`, `PopupMenu`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes defaults (`Thickness = 1`, `CaptionGap = 8`, `CaptionPosition = mdcpCenter`, `LineColor = clBtnShadow`). |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnPaint` | `TNotifyEvent` | Fired after the divider paints, allowing custom overlay drawing. |
| `OnClick` / `OnDblClick` / `OnContextPopup` | Standard LCL | Standard mouse click and context popup events. |
| `OnDragDrop` / `OnDragOver` / `OnEndDrag` / `OnStartDrag` | Standard LCL | Standard LCL drag-and-drop events. |
| `OnMouseDown` / `OnMouseEnter` / `OnMouseLeave` / `OnMouseMove` / `OnMouseUp` / `OnMouseWheel*` | Standard LCL | Standard pointer events (including horizontal wheel events). |
| `OnResize` / `OnChangeBounds` | Standard LCL | Standard bounds change events. |

## Usage Example

```pascal
uses
  ModernDivider;

procedure TForm1.SetupSectionDivider;
begin
  ModernDivider1.ThemeManager := ModernThemeManager1;
  ModernDivider1.Orientation := mdoHorizontal;
  ModernDivider1.Caption := 'Advanced Settings';
  ModernDivider1.CaptionPosition := mdcpStart;
  ModernDivider1.CaptionGap := 10;
  ModernDivider1.Inset := 4;
end;
```

## Design-Time and Notes

- Because `csSetCaption` is excluded from `ControlStyle`, dropping `TModernDivider` onto a form in the Lazarus Designer leaves `Caption` empty instead of showing `'ModernDivider1'`.
- Setting `LineColor := clNone` without a `ThemeManager` hides the line while still rendering any `Caption`.

## See Also

- [TModernPanel](TModernPanel.md)
- [TModernGroupBox](TModernGroupBox.md)
- [ModernControls Component Index](README.md)
