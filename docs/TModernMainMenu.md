# TModernMainMenu

A theme-aware `TMainMenu` descendant that applies custom HiDPI owner-drawn menu rendering on widgetsets that support LCL menu owner-drawing (such as Win32) while preserving native menu bars on macOS Cocoa and toolkits without owner-drawn menus.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernMainMenu` ([`ModernMainMenu.pas`](../ModernMainMenu.pas)) |
| **Palette** | `ModernControls Menus` |
| **Inherits from** | `TMainMenu` → `TMenu` → `TLCLComponent` → `TComponent` → `TPersistent` → `TObject` (implements `IFPObserver`) |
| **Theme support** | Yes on owner-draw targets such as Win32 (`ThemeManager`: [`TModernThemeManager`](TModernThemeManager.md), observed via `IFPObserver`); macOS Cocoa uses the native system menu bar. |
| **HiDPI** | In owner-draw mode, resolves `PixelsPerInch` and `GetCanvasScaleFactor` from the parent `TCustomForm` (falling back to `Screen.PixelsPerInch` and scale `1`), scaling `Font.PixelsPerInch`, padding (`8` logical px), row height, antialiased checkmarks/radio dots, and `Images` icons (`ResolutionForPPI` / `DrawForPPI`). |

## Overview

- **Drop-in `TMainMenu` semantics:** Assign `TModernMainMenu` to a form's `Menu` property and edit `Items` with the standard Lazarus Menu Editor. Actions, keyboard shortcuts, menu merging, image lists, `Default` bold entries, radio groups, check marks, and separator lines (`Caption = '-'`) follow standard `TMainMenu` behavior.
- **Widgetset behavior:**
  - **Win32 (and other non-Cocoa targets supporting LCL `OwnerDraw`):** At creation (`{$IFNDEF LCLCocoa}`), sets `OwnerDraw := True` and attaches built-in `OnMeasureItem` (`MeasureEntry`) and `OnDrawItem` (`DrawEntry`) handlers. Draws flat menu bar items and dropdown entries with inset rounded highlights, DPI-scaled icons (`Images`/`ImageIndex` or `Item.Bitmap`), antialiased checkmarks and radio dots (shown in place of the icon when `Item.Checked = True`), separator rules, right-aligned shortcut captions, and `odNoAccel` mnemonic hiding. The Windows menu bar keeps its native frame.
  - **macOS (Cocoa / `LCLCocoa`):** Leaves `OwnerDraw := False` and does not attach owner-draw handlers, using the native macOS system menu bar and OS appearance directly.
  - **GTK / Qt:** Rely on native toolkit menu rendering wherever LCL menu owner-drawing is unavailable.
- **Theme integration & local fallback (owner-draw mode):**
  - When `ThemeManager` has an active `CurrentTheme`, uses `SurfaceColor`, `TextColor`, `HoverColor` (with `TextColor` ink), `MutedTextColor` (disabled items), and `EffectiveDividerColor` (separators).
  - When `ThemeManager` is `nil` or has no active theme, falls back to local `Color`, `Font.Color`, `HighlightColor`, `HighlightTextColor`, `DisabledTextColor`, and `BorderColor`.
  - Observes `ThemeManager` via `IFPObserver` and calls `ItemChanged` when the theme, `Font`, or color properties change while `OwnerDraw = True` and `WindowHandle <> 0`.

## Types and Enumerations

No new types or enumerations are defined in `ModernMainMenu.pas`. Uses standard LCL `Menus` types (`TMainMenu`, `TMenuItem`, `TOwnerDrawState`).

## Published Properties

Inherits all standard `TMainMenu` / `TMenu` published properties (`Items`, `Images`, `ImagesWidth`, `OwnerDraw`, `BiDiMode`, `ParentBiDiMode`, `ShortcutHandled`, etc.). Newly introduced published properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `BorderColor` | `TColor` | `clBtnShadow` | Separator color and requested DWM popup border color when no theme is active. |
| `Color` | `TColor` | `clMenu` | Menu item background color in owner-draw mode when no theme is active. |
| `DisabledTextColor` | `TColor` | `clGrayText` | Text and indicator color for disabled items (`not Item.Enabled` or `odDisabled in State`) in owner-draw mode when no theme is active. |
| `Font` | `TFont` | `Font.Color = clMenuText` | Base font for owner-drawn menu items (`Item.Default` adds `fsBold`). Modifying `Font` refreshes the menu. |
| `HighlightColor` | `TColor` | `clHighlight` | Background fill color for selected or hot-lighted (`odSelected`, `odHotLight`) items in owner-draw mode when no theme is active. |
| `HighlightTextColor` | `TColor` | `clHighlightText` | Text and indicator color for selected or hot-lighted items in owner-draw mode when no theme is active. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager observed via `IFPObserver` to supply owner-draw surface, hover, text, muted text, and separator colors. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes `Font` (`Color := clMenuText`), default colors, and (outside `LCLCocoa`) enables `OwnerDraw := True` with built-in `OnMeasureItem` and `OnDrawItem` handlers. |
| `Destroy` | `destructor Destroy; override;` | Detaches from `ThemeManager` (`FPODetachObserver`), frees `Font`, and calls `inherited Destroy`. |

Inherits standard `TMainMenu` / `TMenu` runtime methods and properties, including `Merge`, `Unmerge`, `FindItem`, `IsShortCut`, and `Items`.

## Events

Inherits standard `TMainMenu` / `TMenu` events:

| Event | Type | Description |
| --- | --- | --- |
| `OnMeasureItem` | `TMenuMeasureItemEvent` | Hooked internally on non-Cocoa targets to measure owner-drawn items. Assigning a custom handler replaces the built-in measurement; per-item handlers take precedence. |
| `OnDrawItem` | `TMenuDrawItemEvent` | Hooked internally on non-Cocoa targets to paint owner-drawn items. Assigning a custom handler replaces the built-in painting; per-item handlers take precedence. |
| `OnChange` | `TMenuChangeEvent` | Standard LCL notification fired when menu structure or items change. |

Handle individual menu commands via each `TMenuItem.OnClick` or a linked `TAction`.

## Usage Example

```pascal
uses
  Menus, ModernMainMenu, ModernThemeManager;

procedure TMainForm.AttachMainMenu;
begin
  ModernMainMenu1.ThemeManager := ModernThemeManager1;
  ModernMainMenu1.Images := MenuImages;
  Self.Menu := ModernMainMenu1;
end;
```

## Design-Time and Notes

- **Palette icon:** Registered on the **ModernControls Menus** palette tab (`icons/modernmainmenu_palette.res`).
- **Handler precedence:** On owner-draw platforms, assigning a custom `OnMeasureItem` or `OnDrawItem` handler on `TModernMainMenu` replaces the corresponding built-in handler, and handlers assigned on individual `TMenuItem` instances take precedence over menu-level handlers.
- **Comparison with `TModernPopupMenu`:** `CommandBarCount` and `UseTranslucentMaterial` belong exclusively to [`TModernPopupMenu`](TModernPopupMenu.md) and are not part of `TModernMainMenu`.
- **Windows dropdowns.** The built-in renderer shares the rounded highlight and DWM corner preference with `TModernPopupMenu`. It requests a minimum width of 160 logical pixels and insets the highlight by 4 logical pixels on either side. When Windows exposes a native menu window through the drawing DC, the renderer requests a themed border and small rounded corners. If the corner attribute fails, it clips the window with a rounded region. Memory DCs retain the system frame. Windows controls shadows and submenu arrows.

## See Also

- [TModernPopupMenu](TModernPopupMenu.md)
- [TModernNavDrawer](TModernNavDrawer.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
