# TModernButtonGroup

A horizontal segmented button bar (`TCustomControl`) that presents mutually exclusive options inside a shared rounded frame. Use it for view switchers, alignment selectors, filter toggles, and compact single-choice toolbars.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernButtonGroup` ([`ModernButtonGroup.pas`](../ModernButtonGroup.pas)) |
| **Palette** | `ModernControls Buttons` |
| **Inherits from** | `TCustomControl -> TWinControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (`ThemeManager`) |
| **HiDPI** | Scales segment padding (`8`) via `PixelsPerInch`, `CornerRadius`, checkmark (`12`), and gap (`4`) via `Scale96ToFont`; resolves DPI-aware `Images.ResolutionForPPI` and renders anti-aliased rounded borders using `GetCanvasScaleFactor` |

## Overview

- Divides its width evenly across all `Items` (`TModernButtonGroupItems`), painting each segment within one shared rounded outline and separating segments with subtle dividers.
- Tracks the active selection by `TCollectionItem.ID`, so inserting or reordering items keeps the same item selected; deleting the selected item clears `ItemIndex` to `-1`.
- Supports icons from `Images` per item (`ImageIndex`), optional captions (`ShowCaption` can be set to `False` for icon-only groups), and an optional selection checkmark (`ShowCheckmark`).
- Supports per-item `Enabled` state: disabled segments render in muted text and are skipped during mouse hit-testing and keyboard navigation.
- Full keyboard support (`TabStop = True`, default size `240x32`): `Left` / `Right` cycle across enabled segments (wrapping around), `Home` / `End` jump to the first / last enabled segment, and `Enter` / `Space` activate the selected segment (`OnClick`).

## Types and Enumerations

### `TModernButtonGroupItem` (`TCollectionItem`)

Represents a single segment inside `TModernButtonGroup.Items`:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Caption` | `string` | `''` | Text label painted in the segment when `ShowCaption = True`. |
| `ImageIndex` | `TImageIndex` | `-1` | Icon index from the owning group's `Images`. |
| `Enabled` | `Boolean` | `True` | Allows or prevents selecting and activating this segment. |

### `TModernButtonGroupItems` (`TOwnedCollection`)

Owned collection of `TModernButtonGroupItem`:
- `function Add: TModernButtonGroupItem;`
- `property Items[Index: Integer]: TModernButtonGroupItem read GetItem; default;`

## Published Properties

In addition to standard LCL layout and appearance properties (`Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentColor`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `TabOrder`, `Visible`):

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Items` | `TModernButtonGroupItems` | *(empty)* | Collection of segments displayed horizontally. |
| `ItemIndex` | `Integer` | `-1` | Zero-based index of the selected segment (`-1` for none). Changing at runtime fires `OnChange`. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying surface, border, divider, hover, selection, text, muted, and focus colors. |
| `Color` | `TColor` | `clBtnFace` | Base fill color when unthemed. |
| `RoundedCorners` | `Boolean` | `True` | Enables anti-aliased rounded corners on the outer group frame. |
| `CornerRadius` | `Integer` | `4` | Logical 96-DPI corner radius when `RoundedCorners = True`. |
| `Images` | `TCustomImageList` | `nil` | Image list supplying segment icons. |
| `ImagesWidth` | `Integer` | `0` | Desired 96-DPI image width (`0` uses the image list's default width). |
| `ShowCaption` | `Boolean` | `True` | Controls whether segment captions are drawn (set `False` for icon-only segmented buttons). |
| `ShowCheckmark` | `Boolean` | `False` | Draws an anti-aliased checkmark before the icon/caption of the currently selected segment. |
| `TabStop` | `Boolean` | `True` | Enables keyboard focus and arrow-key navigation. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes `Items`, image change link, default metrics (`240x32`, `CornerRadius = 4`), and `TabStop = True`. |
| `Destroy` | `destructor Destroy; override;` | Detaches theme observer and image link, and frees `Items`. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired when `ItemIndex` changes at runtime (not during `csDesigning` or `csLoading`). |
| `OnClick` | `TNotifyEvent` | Fired when an enabled segment is clicked with the mouse or activated via `Enter`/`Space` (after `ItemIndex` updates). |
| `OnDblClick` | `TNotifyEvent` | Fired when an enabled segment is double-clicked. |
| `OnEnter`, `OnExit` | `TNotifyEvent` | Focus enter/exit events (focused state highlights the outer frame with `FocusColor` / `clHighlight`). |
| `OnKeyDown`, `OnKeyPress`, `OnKeyUp` | LCL keyboard events | Standard keyboard events. |
| `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave` | LCL mouse events | Standard pointer events. |
| `OnResize` | `TNotifyEvent` | Fired when the control resizes. |

## Usage Example

```pascal
var
  Group: TModernButtonGroup;
  Item: TModernButtonGroupItem;
begin
  Group := TModernButtonGroup.Create(Self);
  Group.Parent := Self;
  Group.ThemeManager := ThemeManager1;
  Group.ShowCheckmark := True;

  Item := Group.Items.Add;
  Item.Caption := 'Day';
  Item := Group.Items.Add;
  Item.Caption := 'Week';
  Item := Group.Items.Add;
  Item.Caption := 'Month';

  Group.ItemIndex := 1;
  Group.OnChange := @HandleViewModeChanged;
end;
```

## Design-Time and Notes

- **Property editor**: `ModernControlsReg` registers `TModernImageIndexEditor` for `TModernButtonGroupItem.ImageIndex`, pulling previews from the owning `TModernButtonGroup.Images`.
- **Safe re-entrancy**: `ActivateItem` guards against the control being destroyed or its selection changed inside an `OnChange` handler before firing `OnClick`.
- **Cocoa alpha transparency**: On macOS (`LCLCocoa`), `CreateWnd` calls `PrepareModernAlphaWindow(Self)` and `Paint` clears the alpha buffer when `Radius > 0`.

## See Also

- [TModernToggleButton](TModernToggleButton.md)
- [TModernButton](TModernButton.md)
- [TModernBitButton](TModernBitButton.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
