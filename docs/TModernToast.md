# TModernToast

A non-visual notification component that displays a transient, optionally animated `TModernAlert` toast overlay anchored to any of six positions inside its host form, with semantic severity styling, auto-close timing, and optional primary/secondary action buttons.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernToast` ([`ModernToast.pas`](../ModernToast.pas)) |
| **Palette** | `ModernControls Misc` |
| **Inherits from** | `TComponent` → `TPersistent` → `TObject` |
| **Theme support** | Yes (`ThemeManager`: [`TModernThemeManager`](TModernThemeManager.md), propagated to the internal [`TModernAlert`](TModernAlert.md) panel and its action buttons) |
| **HiDPI** | Scales maximum toast width (`400` logical px), edge margin (`16` logical px), footer button height (`32` logical px), minimum button width (`80` logical px), padding (`12` logical px), and gap (`8` logical px) via `Scale96ToFont`; inherits `TModernAlert` icon scaling (`ImageWidth`, supersampled semantic glyphs) and `TModernButton` DPI scaling. |

## Overview

- **Form-hosted overlay:** Place `TModernToast` on a form (or data module/component) and call `Show` at runtime. On first `Show`, locates the host `TCustomForm` by walking `Owner` upward and falling back to `Application.MainForm` (raising `EInvalidOperation('Toast requires a form')` if no form is available), then creates an internal closable `TModernAlert` panel parented to that form and tracks form resize events.
- **Six anchor positions:** Supports `mtpTopLeft`, `mtpTopCenter`, `mtpTopRight`, `mtpBottomLeft`, `mtpBottomCenter` (default), and `mtpBottomRight`, clamped within the host form with `16` logical-px margins and a maximum width of `400` logical px.
- **Semantic styling & icons:** Uses `TModernAlertKind` (`makNeutral`, `makInfo`, `makSuccess`, `makWarning`, `makError`) and the same icon priority as `TModernAlert`: non-empty `Glyph` → valid `Images`/`ImageIndex` → built-in semantic vector icon.
- **Optional action buttons:** Setting `PrimaryButton` and/or `SecondaryButton` to non-empty captions displays trailing action buttons in the toast footer (`PrimaryButton` as a standard `TModernButton`, `SecondaryButton` as a `Flat` `TModernButton`). Buttons respect `UseRightToLeftAlignment` and automatically stack vertically when both do not fit on one row.
- **Animation and auto-close lifecycle:**
  - When `Animated = True` (default), plays a `160 ms` eased vertical slide on entry and exit (ticked at `16 ms`); when `Animated = False`, entry and exit are immediate.
  - When `AutoClose = True` (default), schedules automatic dismissal after `Max(Cardinal(1), AutoCloseInterval)` milliseconds (default `4000` ms) once entry finishes. Set `AutoClose := False` to require manual dismissal.
  - Calling `Show` again while the toast is already visible replaces the message/configuration in place and restarts its lifetime without firing `OnClose`.
  - Clicking an action button invokes `OnPrimaryButtonClick` or `OnSecondaryButtonClick` (with the `TModernToast` as `Sender`) and then closes the toast automatically unless the handler calls `Show` again or destroys the component.
  - `Visible` remains `True` during the closing transition and becomes `False` just before `OnClose` fires.

## Types and Enumerations

Defined in `ModernToast.pas`:

- `TModernToastPosition = (mtpTopLeft, mtpTopCenter, mtpTopRight, mtpBottomLeft, mtpBottomCenter, mtpBottomRight)` — Placement of the toast banner inside the host form's client area.

Referenced from [`ModernAlert`](TModernAlert.md):

- `TModernAlertKind = (makNeutral, makInfo, makSuccess, makWarning, makError)` — Semantic category controlling surface tint, border, accent, and default icon.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Animated` | `Boolean` | `True` | Plays a `160 ms` vertical slide animation when opening and closing. Set `False` for immediate display and dismissal. |
| `AutoClose` | `Boolean` | `True` | Automatically closes the toast after `AutoCloseInterval` ms once entry completes. Set `False` to require user dismissal or a call to `Close`. |
| `AutoCloseInterval` | `Cardinal` | `4000` | Visible duration in milliseconds before auto-closing (minimum effective timer interval is `1` ms). |
| `Caption` | `TCaption` | `''` | Notification message text displayed in the toast body. |
| `Glyph` | `TBitmap` | *(empty)* | Custom bitmap icon; takes precedence over `Images`/`ImageIndex` and the built-in semantic icon when non-empty. |
| `ImageIndex` | `TImageIndex` | `-1` | Icon index into `Images` used when `Glyph` is empty. |
| `Images` | `TCustomImageList` | `nil` | Image list supplying custom toast icons. |
| `ImageWidth` | `Integer` | `0` | Desired logical icon width at 96 DPI (`0` uses the natural icon size or `20` px built-in semantic icon). |
| `Kind` | `TModernAlertKind` | `makNeutral` | Semantic notification severity (`makNeutral`, `makInfo`, `makSuccess`, `makWarning`, `makError`). |
| `Position` | `TModernToastPosition` | `mtpBottomCenter` | Anchor position inside the host form (`mtpTopLeft`, `mtpTopCenter`, `mtpTopRight`, `mtpBottomLeft`, `mtpBottomCenter`, `mtpBottomRight`). |
| `PrimaryButton` | `TCaption` | `''` | Caption for the primary action button (non-flat `TModernButton`). An empty string hides the button. |
| `SecondaryButton` | `TCaption` | `''` | Caption for the secondary action button (`Flat` `TModernButton`). An empty string hides the button. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager propagated to the internal `TModernAlert` surface and action buttons. |

## Public Properties and Methods

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes defaults (`Kind := makNeutral`, `Position := mtpBottomCenter`, `ImageIndex := -1`, `AutoClose := True`, `AutoCloseInterval := 4000`, `Animated := True`), internal `Glyph`, and timer. |
| `Destroy` | `destructor Destroy; override;` | Removes the host form resize handler and frees the internal timer, toast panel, and `Glyph`. |
| `Show` | `procedure Show; overload;` | Displays (or updates in place) the toast using the current property values. No-op while designing, loading, or destroying; raises `EInvalidOperation` if no host form exists. |
| `Show` | `procedure Show(const ACaption: TCaption); overload;` | Sets `Caption := ACaption` and calls `Show`. |
| `Close` | `procedure Close;` | Dismisses the toast (with exit animation when `Animated = True`) and triggers `OnClose` once hidden. No-op if already hidden or closing. |
| `Visible` | `property Visible: Boolean read GetVisible;` *(read-only)* | `True` while opening, visible, or closing; `False` when fully hidden. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnPrimaryButtonClick` | `TNotifyEvent` | Fired when the user clicks `PrimaryButton` (`Sender` is the `TModernToast`). Automatically closes the toast afterward unless the handler calls `Show` again. |
| `OnSecondaryButtonClick` | `TNotifyEvent` | Fired when the user clicks `SecondaryButton` (`Sender` is the `TModernToast`). Automatically closes the toast afterward unless the handler calls `Show` again. |
| `OnClose` | `TNotifyEvent` | Fired once after the toast finishes hiding (from timeout, close `×` button, action button dismissal, or `Close`). Not fired when `Show` replaces an active message. |

## Usage Example

```pascal
uses
  ModernAlert, ModernToast, ModernThemeManager;

procedure TMainForm.NotifySaved;
begin
  ModernToast1.ThemeManager := ModernThemeManager1;
  ModernToast1.Kind := makSuccess;
  ModernToast1.Position := mtpBottomRight;
  ModernToast1.PrimaryButton := 'Undo';
  ModernToast1.SecondaryButton := 'Details';
  ModernToast1.AutoClose := True;
  ModernToast1.AutoCloseInterval := 4000;
  ModernToast1.Animated := True;
  ModernToast1.OnPrimaryButtonClick := @HandleUndoSave;
  ModernToast1.Show('Changes saved.');
end;
```

## Design-Time and Notes

- **Palette icon:** Registered on the **ModernControls Misc** palette tab (`icons/moderntoast_palette.res`).
- **Property editor:** `ModernControlsReg` registers `TModernImageIndexEditor` for `TModernToast.ImageIndex`, providing an icon preview dropdown from `Images` in the Object Inspector.
- **When to configure:** Set properties (`Kind`, `Position`, `PrimaryButton`, `SecondaryButton`, `ThemeManager`, etc.) before calling `Show`; values are applied to the internal `TModernAlert` panel when `Show` executes.
- **Single-panel design (no queue):** Each `TModernToast` displays one alert panel at a time; separate `TModernToast` instances shown simultaneously at the same `Position` can overlap. Keep messages and button captions concise so very small host windows do not clip content.

## See Also

- [TModernAlert](TModernAlert.md)
- [TModernButton](TModernButton.md)
- [TModernPanel](TModernPanel.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
