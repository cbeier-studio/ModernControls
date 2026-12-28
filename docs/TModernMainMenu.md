# TModernMainMenu

A `TMainMenu` descendant with a themed Windows menu bar and rounded dropdowns. macOS and Linux use the native widgetset menu.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernMainMenu` ([`ModernMainMenu.pas`](../ModernMainMenu.pas)) |
| **Palette** | `ModernControls Menus` |
| **Inherits from** | `TMainMenu` → `TMenu` → `TLCLComponent` → `TComponent` → `TPersistent` → `TObject` (implements `IFPObserver`) |
| **Theme support** | Yes on Win32 (`ThemeManager`: [`TModernThemeManager`](TModernThemeManager.md), observed via `IFPObserver`); macOS Cocoa uses the native system menu bar. |
| **HiDPI** | In owner-draw mode, resolves `PixelsPerInch` and `GetCanvasScaleFactor` from the parent `TCustomForm` (falling back to `Screen.PixelsPerInch` and scale `1`), scaling `Font.PixelsPerInch`, padding (`8` logical px), row height, antialiased checkmarks/radio dots, and `Images` icons (`ResolutionForPPI` / `DrawForPPI`). |

## Overview

- **Drop-in `TMainMenu` semantics:** Assign `TModernMainMenu` to a form's `Menu` property and edit `Items` with the standard Lazarus Menu Editor. Actions, keyboard shortcuts, menu merging, image lists, `Default` bold entries, radio groups, check marks, and separator lines (`Caption = '-'`) follow standard `TMainMenu` behavior.
- **Widgetset behavior:**
  - **Windows (Win32 widgetset).** The built-in handlers measure and draw the menu bar. The menu background brush and unused space follow the same surface color as the items. Dropdowns and cascading submenus display the original items through `TModernPopupMenu`.
  - **macOS and Linux.** No owner-draw handlers are installed. The system menu bar on Cocoa and the GTK or Qt menu on Linux retain native appearance.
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
| `BorderColor` | `TColor` | `clBtnShadow` | Separator and popup border color when no theme is active. |
| `Color` | `TColor` | `clMenu` | Menu item background color in owner-draw mode when no theme is active. |
| `DisabledTextColor` | `TColor` | `clGrayText` | Text and indicator color for disabled items (`not Item.Enabled` or `odDisabled in State`) in owner-draw mode when no theme is active. |
| `Font` | `TFont` | `Font.Color = clMenuText` | Base font for owner-drawn menu items (`Item.Default` adds `fsBold`). Modifying `Font` refreshes the menu. |
| `HighlightColor` | `TColor` | `clHighlight` | Background fill color for selected or hot-lighted (`odSelected`, `odHotLight`) items in owner-draw mode when no theme is active. |
| `HighlightTextColor` | `TColor` | `clHighlightText` | Text and indicator color for selected or hot-lighted items in owner-draw mode when no theme is active. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager observed via `IFPObserver` to supply owner-draw surface, hover, text, muted text, and separator colors. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes `Font` (`Color := clMenuText`), default colors, and (on `LCLWin32`) enables `OwnerDraw := True` with built-in `OnMeasureItem` and `OnDrawItem` handlers. |
| `Destroy` | `destructor Destroy; override;` | Detaches from `ThemeManager` (`FPODetachObserver`), frees `Font`, and calls `inherited Destroy`. |

Inherits standard `TMainMenu` / `TMenu` runtime methods and properties, including `Merge`, `Unmerge`, `FindItem`, `IsShortCut`, and `Items`.

## Events

Inherits standard `TMainMenu` / `TMenu` events:

| Event | Type | Description |
| --- | --- | --- |
| `OnMeasureItem` | `TMenuMeasureItemEvent` | Hooked internally on Win32 to measure owner-drawn items. Assigning a custom handler replaces the built-in measurement; per-item handlers take precedence. |
| `OnDrawItem` | `TMenuDrawItemEvent` | Hooked internally on Win32 to paint owner-drawn items. Assigning a custom handler replaces the built-in painting; per-item handlers take precedence. |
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
- **Windows dropdowns.** The Win32 adapter in `ModernMainMenuWin32.inc` keeps native bar hit testing. The first click opens a popup anchored to the item rectangle. Hover and arrow keys switch branches. The popup requests rounded corners before it becomes visible. DWM provides the shadow. Systems without this corner attribute use a rounded window region and may show a different shadow.
- **Native tracking.** RTL menus, branches with custom item draw or measure handlers or nested merges, and menus with replaced drawing handlers keep LCL tracking. The designer also uses native tracking.

## See Also

- [TModernPopupMenu](TModernPopupMenu.md)
- [TModernNavDrawer](TModernNavDrawer.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
