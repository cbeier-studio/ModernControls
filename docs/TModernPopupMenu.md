# TModernPopupMenu

A custom-rendered, themed replacement for `TPopupMenu` supporting cascading submenus, an optional top horizontal icon command bar (`CommandBarCount`), check and radio indicators, keyboard shortcuts, smooth wheel scrolling for tall menus, and optional macOS translucent menu material.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernPopupMenu` ([`ModernPopupMenu.pas`](../ModernPopupMenu.pas)) |
| **Palette** | `ModernControls Menus` |
| **Inherits from** | `TPopupMenu` → `TMenu` → `TLCLComponent` → `TComponent` (implements `IFPObserver`) |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Detects the target monitor's `PixelsPerInch` (`>= 96`), scales font height, padding, row heights (`32`), icons (`List.ResolutionForPPI` / `List.DrawForPPI`), checkmarks, radio dots, submenu chevrons, and rounded borders using `FPPI` and `GetCanvasScaleFactor`. |

Each menu level uses a shared leading column. A checked item shows its checkmark or radio indicator in place of its image.

## Overview

- Renders standard Lazarus `TMenuItem` hierarchies inside a borderless, non-activating `TModernMenuPopupForm` styled by `ThemeManager` or explicit color properties.
- Supports a top horizontal command strip (`CommandBarCount > 0`) turning up to the first `N` leading visible non-separator items into vertical icon-above-label tiles separated by a horizontal divider (automatically falls back to standard vertical rows if the command bar exceeds monitor width).
- Supports unlimited cascading submenus (`Item.Count > 0`) with right-pointing chevrons, hover/keyboard opening (`Right`, `Enter`, `Space`), automatic left/right screen-edge flipping, and `Left`/`Escape` dismissal.
- Renders checkmarks (`Checked = True`, `RadioItem = False`), radio dots (`Checked = True`, `RadioItem = True`), separator rules (`Caption = '-'`), `Images`/`ImageIndex` or `Item.Bitmap` icons, right-aligned shortcut labels (`ShortCut`), and disabled muted items.
- Automatically clamps menu height to the monitor's `WorkareaRect` and enables mouse-wheel and keyboard auto-scrolling when items exceed available vertical space.
- Full keyboard navigation (`Up`, `Down`, `Left`, `Right`, `Home`, `End`, `Enter`, `Space`, `Escape`) routed via application-level hooks without stealing focus from the underlying window.
- Dispatches clicked `TMenuItem.Click` asynchronously via `Application.QueueAsyncCall` after closing all open popup levels.

## Published Properties

Inherits standard `TPopupMenu` properties (`Items`, `Images`, `Alignment`, `AutoPopup`, `OwnerDraw`, `TrackButton`, `BiDiMode`, `ParentBiDiMode`, etc.). Newly introduced published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `BorderColor` | `TColor` | `clBtnShadow` | Outer border and separator line color when un-themed. |
| `Color` | `TColor` | `clMenu` | Menu surface fill color when un-themed (also used as tint color with `UseTranslucentMaterial`). |
| `CommandBarCount` | `Integer` | `0` | Number of leading visible non-separator items arranged as a horizontal command bar across the top of the menu (`>= 0`). |
| `DisabledTextColor` | `TColor` | `clGrayText` | Text color for disabled menu items when un-themed. |
| `Font` | `TFont` | `Font.Color = clMenuText` | Base font scaled to the target monitor's DPI when the menu opens. |
| `HighlightColor` | `TColor` | `clHighlight` | Hover/selection pill background color when un-themed. |
| `HighlightTextColor` | `TColor` | `clHighlightText` | Text and symbol color for the hovered item when un-themed. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying surface, border, divider, text, muted text, and hover colors. Observed via `IFPObserver` so live theme switches repaint open menus immediately. |
| `UseTranslucentMaterial` | `Boolean` | `False` | Enables behind-window translucent menu material (`NSVisualEffectView`) on macOS Cocoa, tinted with the menu's surface color. Propagated to cascading submenus. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes default menu colors and `Font`. |
| `Destroy` | `destructor Destroy; override;` | Detaches theme observer, removes input hooks and queued async calls, and frees popup forms and child menus. |
| `PopUp` | `procedure PopUp(X, Y: Integer); override; overload;` | Displays the custom popup menu at screen coordinates `(X, Y)`, aligned according to `Alignment` and clamped to the monitor work area. |
| `PopUp` | `procedure PopUp; overload;` | Displays the popup menu at the current mouse cursor position (inherited `TPopupMenu.PopUp` entry point). |
| `PopUpBeside` | `procedure PopUpBeside(const Anchor: TRect);` | Displays the popup menu aligned beside screen rectangle `Anchor` (preferring the right edge and flipping to the left if space is tighter). |

## Events

Inherits standard `TPopupMenu` events:

| Event | Type | Description |
| --- | --- | --- |
| `OnClose` | `TNotifyEvent` | Fired when the popup menu closes. |
| `OnPopup` | `TNotifyEvent` | Fired before the popup menu builds its layout and opens (allowing dynamic item updates or `InitiateAction`). |

Individual menu item clicks are handled via each `TMenuItem.OnClick` or linked `TAction`.

## Usage Example

```pascal
var
  Item: TMenuItem;
begin
  ModernPopupMenu1.ThemeManager := ModernThemeManager1;
  ModernPopupMenu1.CommandBarCount := 3; // Cut, Copy, Paste as top command strip
  ModernPopupMenu1.UseTranslucentMaterial := True;
  ModernPopupMenu1.Images := ActionImageList;

  ModernPopupMenu1.Items.Clear;
  Item := TMenuItem.Create(ModernPopupMenu1);
  Item.Caption := 'Cut';
  Item.ImageIndex := 0;
  Item.OnClick := @HandleCut;
  ModernPopupMenu1.Items.Add(Item);

  // Assign directly to any control's PopupMenu property or call PopUp/PopUpBeside
  ModernPanel1.PopupMenu := ModernPopupMenu1;
end;
```

## Design-Time and Notes

- **Native fallback**: When `OwnerDraw = True` or `IsRightToLeft = True`, `TModernPopupMenu` delegates to `inherited PopUp(X, Y)` so native OS rendering handles owner-drawn or RTL menus cleanly.
- **Cocoa (macOS)**: Uses `TModernMenuPopupForm` (`ModernPopupForm.pas`) backed by a non-activating `TCocoaWindow` (`canBecomeKeyWindow = False`, `canBecomeMainWindow = False`), CoreAnimation rounded drop shadow (`ShadowMargin = 10`), optional `NSVisualEffectMaterialMenu` (`UseTranslucentMaterial = True`), and a local `NSEvent` monitor to dismiss reliably even when clicking native window title bars/chrome.
- **Win32 (Windows)**: `TModernPopupForm` subclasses the popup window to apply Windows DWM `RoundSmall` corners (`DwmSetWindowAttribute` attribute `33`) and native drop shadows (`WS_THICKFRAME` with suppressed non-client resizing), while `PaintMenu` draws the border. When presenting a `TModernMainMenu` branch, the window requests the larger rounded corners before showing. Standalone popups retain `RoundSmall`.

## See Also

- [TModernNavDrawer](TModernNavDrawer.md)
- [TModernTabs](TModernTabs.md)
- [TModernSplitButton](TModernSplitButton.md)
- [ModernControls Component Index](README.md)
