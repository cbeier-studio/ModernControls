# TModernNavDrawer

A collapsible navigation sidebar supporting grouped destination items, icons, inline badges, an embedded primary `ActionButton`, optional `Header` and `Footer` cards with embedded `TModernAvatar` and dropdown menus, and configurable overflow handling via a `TModernPopupMenu` or mouse-wheel scrolling.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernNavDrawer` ([`ModernNavDrawer.pas`](../ModernNavDrawer.pas)) |
| **Palette** | `ModernControls Menus` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales `ExpandedWidth`, `CollapsedWidth`, `Padding`, `HeaderSpacing`, `FooterSpacing`, row heights (`40` min), section headers (`24`/`8`), avatars (`32` max), badges, and border stroke via form PPI (`ScaleMetric`); scales `TitleFont` and `SelectedFont` in `ScaleFontsPPI`; draws icons via `Images.ResolutionForPPI` and rounded pills using `GetCanvasScaleFactor`. |

## Overview

- Provides a vertical navigation rail/drawer that toggles between `ExpandedWidth` (default `240`) and `CollapsedWidth` (default `64`) via its built-in hamburger toggle row (when `AllowCollapse = True`), programmatic `Collapsed`, or `Left`/`Right` arrow keys.
- Organizes `Items` (`TModernNavItems`) into optional labeled sections (`Item.Section`), rendered as bold section headers when expanded or horizontal divider lines when collapsed.
- Supports a `Header` and `Footer` (`TModernNavMenuPart`), each offering `Visible`, `Title`, `Subtitle`, an inline `Avatar` (`TModernNavAvatar` descending from [`TModernAvatar`](TModernAvatar.md)), `ImageIndex`, `Badge`, and optional `DropDownMenu` (opening alongside the part when clicked, otherwise triggering `OnHeaderClick` / `OnFooterClick`).
- Includes an embedded `ActionButton` (`TModernNavActionButton` descending from `TModernButton`, hidden by default with `Tone = mbtPrimary`) placed below the header; when the drawer collapses, it automatically condenses to its icon or the first UTF-8 character of its caption.
- Handles vertical overflow in two modes (`OverflowMode`):
  - `nomMenu` (default): keeps visible destinations intact and displays a `More destinations…` (`⋯` when collapsed) row that opens a themed [`TModernPopupMenu`](TModernPopupMenu.md) listing all hidden destinations.
  - `nomScroll`: scrolls the destination list via the mouse wheel or keyboard focus movement. Up and down chevrons at the trailing edge of the list indicate hidden destinations in the corresponding direction.
- Provides full keyboard navigation (`Up`/`Down`/`Home`/`End`, `Enter`/`Space`, `Left`/`Right` to collapse/expand) and dynamic contextual tooltips (`CM_HINTSHOW`) showing full captions when hovering items, parts, or the collapse toggle.
- Default size is `240 × 320` logical pixels.

## Types and Enumerations

Defined in `ModernNavDrawer.pas`:

- `TModernNavOverflowMode = (nomMenu, nomScroll)` — Selects overflow popup menu (`nomMenu`) vs. scrollable destination list (`nomScroll`).
- `TModernNavBadge = class(TPersistent)` — Compact badge on items and header/footer parts:
  - `Visible: Boolean` (default `False`)
  - `Caption: string`
  - `Tone: TModernBadgeTone` (default `mbtNeutral`)
- `TModernNavAvatar = class(TModernAvatar)` — Ownerless subcomponent embedded inside `Header` and `Footer`; forwards pointer hit-tests to the drawer and omits positional properties from streaming.
- `TModernNavActionButton = class(TModernButton)` — Embedded primary action button (`Visible` defaults to `False`, `Tone` defaults to `mbtPrimary`); routes clicks to `OnActionClick` when its own `OnClick` and `Action` are unassigned.
- `TModernNavPart = class(TPersistent)` — Base class for drawer sections with `Visible: Boolean` (`False`), `Title: string`, `Subtitle: string`, `Avatar: TModernNavAvatar`, `ImageIndex: TImageIndex` (`-1`), `Badge: TModernNavBadge`, and public `Drawer: TModernNavDrawer`.
- `TModernNavMenuPart = class(TModernNavPart)` — Extends `TModernNavPart` with `DropDownMenu: TPopupMenu` (`nil`); used for `Header` and `Footer`.
- `TModernNavItem = class(TCollectionItem)` — Navigation destination item:
  - `Caption: string`
  - `ShortCaption: string` (optional compact label used in collapsed mode when no icon is set)
  - `Section: string` (consecutive items sharing a non-empty section name are grouped under one section header)
  - `Badge: TModernNavBadge`
  - `Enabled: Boolean` (default `True`)
  - `ImageIndex: TImageIndex` (default `-1`)
- `TModernNavItems = class(TOwnedCollection)` — Collection backing `Items` (`Add: TModernNavItem`, default indexed `Items[Index]`).
- `TModernNavNavigateEvent = procedure(Sender: TObject; Index: Integer) of object;`

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ActionButton` | `TModernNavActionButton` | Subcomponent (`Visible = False`) | Embedded call-to-action button positioned below `Header`. |
| `AllowCollapse` | `Boolean` | `True` | Shows the collapse/expand hamburger toggle row and enables `Left`/`Right` keyboard collapsing. |
| `Collapsed` | `Boolean` | `False` | Switches the drawer between `ExpandedWidth` and `CollapsedWidth` and condenses labels/avatars/badges. |
| `CollapsedWidth` | `Integer` | `64` | Logical width (at 96 PPI) when collapsed (`>= 32`). |
| `ExpandedWidth` | `Integer` | `240` | Logical width (at 96 PPI) when expanded (`>= 32`). |
| `Footer` | `TModernNavMenuPart` | `Visible = False` | Bottom card (e.g., user profile or settings trigger) with avatar, title, subtitle, badge, and optional `DropDownMenu`. |
| `FooterSpacing` | `Integer` | `4` | Logical vertical gap (at 96 PPI) separating the destination list from `Footer` (`>= 0`). |
| `Header` | `TModernNavMenuPart` | `Visible = False` | Top card (e.g., workspace switcher or branding) below the toggle row with avatar, title, subtitle, badge, and optional `DropDownMenu`. |
| `HeaderSpacing` | `Integer` | `4` | Logical vertical gap (at 96 PPI) below `Header` (`>= 0`). |
| `Images` | `TCustomImageList` | `nil` | Shared image list for navigation items, `Header`, `Footer`, overflow menu, and (by default) `ActionButton`. |
| `Items` | `TModernNavItems` | Empty | Collection of navigation destinations. |
| `OverflowMode` | `TModernNavOverflowMode` | `nomMenu` | Determines whether overflowing items move into a `More destinations…` popup menu (`nomMenu`) or scroll (`nomScroll`). |
| `Padding` | `TModernEditPadding` | `Left=6, Top=4, Right=6, Bottom=4` | Logical inner padding around the drawer contents. |
| `ParentSelectedFont` | `Boolean` | `True` | When `True`, selected items use `Font` with `fsBold`; when `False`, uses `SelectedFont`. |
| `ParentTitleFont` | `Boolean` | `True` | When `True`, the drawer `Title` uses `Font`; when `False`, uses `TitleFont`. |
| `SelectedFont` | `TFont` | Derived from `Font` | Custom font for the active navigation item (stored only when `ParentSelectedFont = False`). |
| `SelectedIndex` | `Integer` | `-1` | Zero-based index of the currently selected `Items` entry (`-1` for none). Tracked stably by collection item ID across edits. |
| `SelectionColor` | `TColor` | `clHighlight` | Active row fill color when un-themed. |
| `SelectionTextColor` | `TColor` | `clHighlightText` | Active row text color when un-themed. |
| `ShowBorder` | `Boolean` | `True` | Draws a vertical divider line along the right edge of the drawer. |
| `ShowHint` | `Boolean` | `True` | Enables built-in per-row tooltips (`CM_HINTSHOW`). |
| `TabStop` | `Boolean` | `True` | Includes the drawer in keyboard focus navigation. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying surface, text, muted, hover, selection, accent, and border colors; propagated to `Header.Avatar`, `Footer.Avatar`, `ActionButton`, and the overflow menu. |
| `Title` | `string` | `'Navigation'` (`nodefault`) | Heading shown next to the hamburger button in expanded mode. |
| `TitleFont` | `TFont` | Derived from `Font` | Custom font for `Title` (stored only when `ParentTitleFont = False`). |

Standard LCL properties are also published: `Align`, `Anchors`, `BorderSpacing`, `Color` (initialized to `clWindow`), `Constraints`, `Enabled`, `Font`, `Hint`, `ParentColor`, `ParentFont`, `TabOrder`, `Visible`.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Initializes `Items`, `Header`, `Footer`, `ActionButton`, `Padding`, state fonts, and default widths (`240 × 320`).
- `destructor Destroy; override;` — Releases owned parts, `ActionButton`, overflow menu, image links, and fonts.
- `procedure ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double); override;` — Scales `TitleFont` and `SelectedFont` along with the control's `Font` during DPI changes.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnActionClick` | `TNotifyEvent` | Fired when `ActionButton` is activated and `ActionButton.OnClick` / `ActionButton.Action` are unassigned. |
| `OnFooterClick` | `TNotifyEvent` | Fired when `Footer` is clicked/activated and `Footer.DropDownMenu` is `nil`. |
| `OnHeaderClick` | `TNotifyEvent` | Fired when `Header` is clicked/activated and `Header.DropDownMenu` is `nil`. |
| `OnNavigate` | `TModernNavNavigateEvent` | Fired after an enabled destination item is activated (`Sender`, `Index`). |

Standard LCL events are also published: `OnChangeBounds`, `OnClick`, `OnContextPopup`, `OnDblClick`, `OnMouseDown`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseMove`, `OnMouseUp`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnUTF8KeyPress`, `OnResize`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`.

## Usage Example

```pascal
var
  Item: TModernNavItem;
begin
  ModernNavDrawer1.ThemeManager := ModernThemeManager1;
  ModernNavDrawer1.Images := NavImageList;
  ModernNavDrawer1.Title := 'Workspace';

  ModernNavDrawer1.Header.Visible := True;
  ModernNavDrawer1.Header.Title := 'Acme Corp';
  ModernNavDrawer1.Header.Subtitle := 'Enterprise';
  ModernNavDrawer1.Header.Avatar.Initials := 'AC';
  ModernNavDrawer1.Header.Avatar.Presence := mapOnline;

  ModernNavDrawer1.ActionButton.Visible := True;
  ModernNavDrawer1.ActionButton.Caption := 'New Document';
  ModernNavDrawer1.OnActionClick := @HandleNewDocument;

  Item := ModernNavDrawer1.Items.Add;
  Item.Section := 'Main';
  Item.Caption := 'Dashboard';
  Item.ImageIndex := 0;

  Item := ModernNavDrawer1.Items.Add;
  Item.Section := 'Main';
  Item.Caption := 'Messages';
  Item.ImageIndex := 1;
  Item.Badge.Caption := '12';
  Item.Badge.Tone := mbtInfo;
  Item.Badge.Visible := True;

  ModernNavDrawer1.SelectedIndex := 0;
  ModernNavDrawer1.OnNavigate := @HandleNavigate;
end;
```

## Design-Time and Notes

- **Design-time property editors (`ModernControlsReg`)**:
  - `TModernNavPartImageIndexEditor` is registered for `TModernNavMenuPart.ImageIndex`, resolving icons directly from `Drawer.Images`.
  - `TClassPropertyEditor` is registered for `TModernNavPart.Avatar` (`TModernNavAvatar`) so avatar properties (`Initials`, `Picture`, `Shape`, `Presence`, etc.) expand inline in the Object Inspector and stream cleanly inside `Header`/`Footer`.
  - `THiddenPropertyEditor` hides the deprecated legacy `TModernNavActionButton.Avatar` (`TPicture`) property while keeping `.lfm` backward compatibility (legacy `Title`, `Subtitle`, and `Avatar` values are migrated automatically on load).
- **DropDownMenu vs. click events**: When `Header.DropDownMenu` or `Footer.DropDownMenu` is assigned, clicking or activating that part pops up the menu beside the drawer instead of firing `OnHeaderClick` / `OnFooterClick`.

## See Also

- [TModernAvatar](TModernAvatar.md)
- [TModernPopupMenu](TModernPopupMenu.md)
- [TModernTDINotebook](TModernTDINotebook.md)
- [TModernButton](TModernButton.md)
- [ModernControls Component Index](README.md)
