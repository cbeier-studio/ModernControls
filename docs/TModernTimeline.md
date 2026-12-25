# TModernTimeline

## Selection

`ItemIndex = -1` clears selection. It refers to the collection index,
including when `Reverse` is enabled. The selected item remains selected
when another item moves or is deleted. `ShowSelection` defaults to
`True`; `SelectionColor` and `SelectionTextColor` default to
`clDefault` and resolve through the theme or system highlight colors.
A completed left click selects the item and calls
`OnItemClick(Sender, ItemIndex)`. A context click over a row selects it
before `OnContextPopup` and `PopupMenu` run.

A lightweight, theme-aware vertical chronological timeline control displaying timestamped entries with circular markers, connecting rail lines, bold titles, and word-wrapped descriptions.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernTimeline` ([`ModernTimeline.pas`](../ModernTimeline.pas)) |
| **Palette** | `ModernControls Bars` |
| **Inherits from** | `TGraphicControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales insets (`12px`), gaps (`8px`), marker diameter (`10px`), stroke width (`2px`), and row spacing (`14px`) using the parent design control's `PixelsPerInch / 96` ratio, and passes `GetCanvasScaleFactor` to `DrawModernCircle`. |

## Overview

- Renders a vertical list of `TModernTimelineItem` entries connected by a vertical line between markers.
- Supports optional left-aligned timestamps (`TimeText`, capped at one-third of `ClientWidth` and right-justified next to the marker rail), bold single-line titles (`Title`, clipped with end ellipsis), and multi-line word-wrapped descriptions (`Description`).
- Each item can display an outlined or solid circular marker (`Filled`) in the theme's accent color (`clDefault`) or a custom `MarkerColor`.
- Supports chronological or reverse-chronological display via `Reverse`.
- Default control size is `320 x 180` logical pixels.

## Types and Enumerations

### `TModernTimelineItem` (`TCollectionItem`)

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Description` | `string` | `''` | Optional multi-line description rendered beneath `Title` in muted text with word wrapping. |
| `Filled` | `Boolean` | `False` | When `True`, fills the circular marker solidly with `MarkerColor`; when `False`, draws an outlined ring. |
| `MarkerColor` | `TColor` | `clDefault` | Custom marker color; `clDefault` resolves to `Palette.EffectiveAccentColor` (or `clHighlight`). |
| `TimeText` | `string` | `''` | Optional timestamp or date text displayed to the left of the marker column. |
| `Title` | `string` | `''` | Entry heading rendered in bold next to the marker (also used as collection item display name). |

### `TModernTimelineItems` (`TOwnedCollection`)

- `constructor Create(AOwner: TPersistent);`
- `function Add: TModernTimelineItem;`
- `property Items[Index: Integer]: TModernTimelineItem read GetItem; default;`

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Items` | `TModernTimelineItems` | *(empty)* | Collection of timeline entries. |
| `Reverse` | `Boolean` | `False` | When `True`, displays entries in reverse collection order (last item at the top). |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying `SurfaceColor`, `TextColor`, `MutedTextColor`, `EffectiveDividerColor`, and `EffectiveAccentColor`. |

Standard LCL properties also published: `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Font`, `ParentFont`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` / `Destroy` | `constructor Create(AOwner: TComponent); override; destructor Destroy; override;` | Creates and frees the owned `Items` collection. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChangeBounds` | `TNotifyEvent` | Fired when the control's bounds change. |
| `OnResize` | `TNotifyEvent` | Fired when the control is resized. |

## Usage Example

```pascal
uses
  Graphics, ModernTimeline;

procedure TForm1.LoadOrderTimeline;
var
  Item: TModernTimelineItem;
begin
  ModernTimeline1.ThemeManager := ModernThemeManager1;
  ModernTimeline1.Items.BeginUpdate;
  try
    ModernTimeline1.Items.Clear;

    Item := ModernTimeline1.Items.Add;
    Item.TimeText := '09:15';
    Item.Title := 'Order placed';
    Item.Description := 'Payment authorized and receipt sent.';
    Item.Filled := True;

    Item := ModernTimeline1.Items.Add;
    Item.TimeText := '11:40';
    Item.Title := 'Packed';
    Item.Description := 'Parcel labeled and awaiting carrier pickup.';
    Item.MarkerColor := clTeal;
  finally
    ModernTimeline1.Items.EndUpdate;
  end;
end;
```

## Design-Time and Notes

- `ControlStyle` excludes `csOpaque` and `csSetCaption`; when `ThemeManager` is `nil`, the parent surface shows through behind the timeline, whereas a bound `ThemeManager` fills `ClientRect` with `Palette.SurfaceColor`.
- Entries that extend past `ClientHeight` are clipped; place `TModernTimeline` inside a [TModernScrollBox](TModernScrollBox.md) if the entry list can grow beyond the viewport.

## See Also

- [TModernStepper](TModernStepper.md)
- [TModernScrollBox](TModernScrollBox.md)
- [ModernControls Component Index](README.md)
