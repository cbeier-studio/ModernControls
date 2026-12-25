# TModernTabs

A customizable, themed tab strip supporting horizontal and vertical orientations, three visual styles (`mtsBorder`, `mtsLift`, `mtsBox`), optional multiline wrapping, drag-to-reorder, per-tab icons and badges, closable tabs, an add button, and an overflow popup menu.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernTabs` ([`ModernTabs.pas`](../ModernTabs.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales all tab sizing, padding, gap, radius, indicator, close-button, border-width, and drag-threshold metrics via `Scale96ToFont`; scales tab badge fonts in `ScaleFontsPPI`; renders images via `Images.ResolutionForPPI` and rounded geometry using `GetCanvasScaleFactor`. |

## Overview

- Supports three visual styles (`Style`): bottom/edge accent underline (`mtsBorder`), raised active tab connected to the content edge (`mtsLift`), and segmented pill/box tabs inside a track (`mtsBox`).
- Can be docked on any edge via `TabPosition` (`mtpTop`, `mtpBottom`, `mtpLeft`, `mtpRight`) with either equal-width tabs (`mtsEqual`) or content-measured tabs (`mtsContent`), constrained by `TabWidth`, `MinTabWidth`, and `MaxTabWidth`.
- Handles excess tabs either by scrolling + showing an ellipsis (`…`) overflow button backed by a themed [`TModernPopupMenu`](TModernPopupMenu.md) (single-line mode), or by wrapping into multiple rows/columns and auto-fitting the cross-axis dimension when `Multiline = True`.
- Each tab (`TModernTab`) supports an optional `Caption`, `ImageIndex`, per-tab `Closable` close button (`×`), and an inline `Badge` (`TModernTabBadge` descending from `TModernBadge`).
- Supports interactive drag-to-reorder when `mtoDragReorder` is enabled in `Options`, optional add (`+`) button (`ShowAddButton`, `ButtonPosition`, `OnAddButtonClick`), and optional dividers between adjacent tabs (`TabDividers`).
- Full keyboard navigation when `mtoKeyboardTabSwitch` is in `Options`: arrow keys along tabs (and across lanes when `Multiline = True`), `Home`/`End`, `Ctrl+Tab` / `Ctrl+Shift+Tab`, `Insert` (triggers add button), `Delete` (closes active closable tab), and `F4` (opens overflow menu). Mouse wheel scrolls overflowing single-line tabs.
- Default size is `264 × 32` logical pixels.

## Types and Enumerations

Defined in `ModernTabs.pas`:

- `TModernTabStyle = (mtsBorder, mtsLift, mtsBox)` — Tab visual appearance.
- `TModernTabPosition = (mtpTop, mtpBottom, mtpLeft, mtpRight)` — Edge orientation of the tab strip (`mtpLeft` and `mtpRight` lay tabs out vertically).
- `TModernTabSizing = (mtsEqual, mtsContent)` — Equal-width distribution vs. per-tab content measurement.
- `TModernTabsButtonPosition = (mtbpLeft, mtbpRight)` — Placement of the add (`+`) button at the leading or trailing end.
- `TModernTabsOption = (mtoShowCloseButtons, mtoKeyboardTabSwitch, mtoDoChangeOnSetIndex, mtoDragReorder)` and `TModernTabsOptions = set of TModernTabsOption` (`DefaultModernTabsOptions = [mtoShowCloseButtons, mtoKeyboardTabSwitch, mtoDoChangeOnSetIndex]`).
- `TModernTabBadge = class(TModernBadge)` — Inline subcomponent badge attached to each tab (`Visible` defaults to `False`).
- `TModernTab = class(TCollectionItem)` — Collection item representing a single tab:
  - `Caption: string`
  - `ImageIndex: TImageIndex` (default `-1`)
  - `Badge: TModernTabBadge` (read-only subcomponent)
  - `Closable: Boolean` (default `False`)
- `TModernTabCollection = class(TOwnedCollection)` — Collection backing `Tabs` with `function Add: TModernTab` and default indexed `Items[Index: Integer]: TModernTab`.
- `TModernTabClickEvent = procedure(Sender: TObject; Index: Integer) of object;`
- `TModernTabChangingEvent = procedure(Sender: TObject; OldIndex, NewIndex: Integer; var AllowChange: Boolean) of object;`
- `TModernTabMoveEvent = procedure(Sender: TObject; OldIndex, NewIndex: Integer) of object;`
- `TModernTabClosingEvent = procedure(Sender: TObject; Index: Integer; var AllowClose: Boolean) of object;`
- `TModernTabClosedEvent = procedure(Sender: TObject; Index: Integer) of object;`

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AccentColor` | `TColor` | `clHighlight` | Accent color used for the `mtsBorder` indicator and default hover highlights when un-themed. |
| `Border` | `TPen` | `Color = clDefault`, `Style = psClear` | Optional border pen drawn around the track (`mtsBox`) or tabs (`mtsBorder`/`mtsLift`). |
| `ButtonPosition` | `TModernTabsButtonPosition` | `mtbpRight` | Places the add (`+`) button at the start (`mtbpLeft`) or end (`mtbpRight`) of the strip. |
| `CloseActiveOnly` | `Boolean` | `False` | When `True`, displays and hit-tests the close button only on the active tab. |
| `CloseButtonSize` | `Integer` | `22` | Logical size of each tab's close button box (hidden if effective size drops below 12 logical px). |
| `CloseHoverColor` | `TColor` | `clDefault` | Hover fill behind the close button (`clDefault` resolves to `AccentColor`, or `Palette.SelectionColor` when themed). |
| `CloseHoverTextColor` | `TColor` | `clHighlightText` | Close glyph (`×`) color while hovered when un-themed. |
| `Color` | `TColor` | `clDefault` | Background color when un-themed. |
| `ContentGap` | `Integer` | `4` | Logical spacing between a tab's icon, caption, and badge. |
| `CornerRadius` | `Integer` | `4` | Corner rounding radius in logical pixels when `RoundedCorners = True`. |
| `HoverColor` | `TColor` | `clNone` | Un-themed background fill for hovered inactive tabs (`clNone` disables hover fill). |
| `HoverTextColor` | `TColor` | `clDefault` | Un-themed text color for hovered tabs (`clDefault` falls back to `AccentColor`). |
| `Images` | `TCustomImageList` | `nil` | Image list providing tab icons. |
| `ImagesWidth` | `Integer` | `0` | Desired logical icon width (`0` uses `Images.Width`). |
| `IndicatorWidth` | `Integer` | `2` | Thickness (logical px) of the active selection bar in `mtsBorder` style. |
| `LineColor` | `TColor` | `clBtnShadow` | Color for baseline (`mtsLift`), dividers (`TabDividers`), and default `Border` color when un-themed. |
| `MaxTabWidth` | `Integer` | `0` | Maximum logical tab extent (`0` means no upper cap). |
| `MinTabWidth` | `Integer` | `88` | Minimum logical tab extent used for equal sizing and overflow detection. |
| `Multiline` | `Boolean` | `False` | Wraps tabs across multiple rows/columns instead of showing an overflow menu, auto-sizing the cross dimension when not stretched. |
| `Options` | `TModernTabsOptions` | `DefaultModernTabsOptions` | Feature flags controlling close buttons, keyboard switching, `OnChange` on programmatic `TabIndex` assignment, and drag reordering. |
| `ParentColor` | `Boolean` | `True` | Inherits background color from parent when un-themed. |
| `PopupMenu` | `TPopupMenu` | `nil` | Context popup menu for the tab strip. |
| `RoundedCorners` | `Boolean` | `True` | Enables corner rounding for tabs, track, close hover boxes, and action buttons. |
| `SelectedColor` | `TColor` | `clWindow` | Fill color of the active tab in `mtsLift` and `mtsBox` styles when un-themed. |
| `SelectedTextColor` | `TColor` | `clDefault` | Un-themed text color for the active tab (`clDefault` uses `AccentColor` in `mtsBorder`, otherwise `Font.Color`). |
| `ShowAddButton` | `Boolean` | `False` | Displays a `+` button for adding new tabs (`OnAddButtonClick`). |
| `Style` | `TModernTabStyle` | `mtsBorder` | Visual style of the tab strip. |
| `TabDividers` | `Boolean` | `False` | Draws subtle divider lines between adjacent tabs in the same lane. |
| `TabIndex` | `Integer` | `-1` | Zero-based index of the currently selected tab (`-1` when none selected). |
| `TabPadding` | `Integer` | `8` | Horizontal inner padding inside each tab (logical px). |
| `TabPosition` | `TModernTabPosition` | `mtpTop` | Edge where the tab strip is positioned. |
| `Tabs` | `TModernTabCollection` | Empty | Collection of `TModernTab` items (streamed to `.lfm`). |
| `TabSizing` | `TModernTabSizing` | `mtsEqual` | Equal-width tabs (`mtsEqual`) vs. content-fitted tabs (`mtsContent`). |
| `TabSpacing` | `Integer` | `0` | Logical gap between adjacent tabs (and between lanes when `Multiline = True`). |
| `TabStop` | `Boolean` | `True` | Includes the tab strip in keyboard focus navigation. |
| `TabWidth` | `Integer` | `0` | Preferred logical width per tab in `mtsEqual` mode when not overflowing (`0` expands to fill available space). |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying surface, track, selection, hover, accent, divider, and text colors (also passed to the overflow `TModernPopupMenu`). |
| `TrackColor` | `TColor` | `clBtnFace` | Un-themed background track color in `mtsBox` style. |

Standard LCL properties are also published: `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Hint`, `ShowHint`, `ParentShowHint`, `Enabled`, `Font`, `ParentFont`, `TabOrder`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes `Tabs`, `Border`, colors, default metrics, and `DefaultModernTabsOptions`. |
| `Destroy` | `destructor Destroy; override;` | Unregisters from `Images` and frees internal collections and resources. |
| `CloseTab` | `function CloseTab(Index: Integer): Boolean;` | Closes a closable tab at `Index`: fires `OnTabClosing` (vetoable via `AllowClose`), deletes the tab, adjusts `TabIndex`, fires `OnTabClosed`, and fires `OnChange` if selection changed. |
| `MoveTab` | `procedure MoveTab(OldIndex, NewIndex: Integer);` | Moves a tab from `OldIndex` to `NewIndex`, preserving the active selection on the same tab as its index shifts (without running `OnChanging`), and fires `OnTabMove` at runtime. |
| `FirstTab` | `procedure FirstTab;` | Requests selection of the first tab (`Index = 0`) through the normal selection and `OnChanging`/`OnChange` flow when `Tabs.Count > 0`. |
| `LastTab` | `procedure LastTab;` | Requests selection of the last tab (`Index = Tabs.Count - 1`) through the normal selection and `OnChanging`/`OnChange` flow when `Tabs.Count > 0`. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnAddButtonClick` | `TNotifyEvent` | Fired when the `+` button is clicked or `Insert` is pressed while `ShowAddButton = True`. |
| `OnChange` | `TNotifyEvent` | Fired when the selected tab changes (via user interaction, closing a tab, moving a tab, or programmatic `TabIndex` change when `mtoDoChangeOnSetIndex` is in `Options`). |
| `OnChanging` | `TModernTabChangingEvent` | Vetoable event fired before an explicit tab selection change (including assigning `TabIndex`, `FirstTab`, or `LastTab`); set `AllowChange := False` to cancel. Forced index adjustments caused by closing or moving tabs do not run the veto. |
| `OnTabClick` | `TModernTabClickEvent` | Fired on a completed left click on a tab body, including an already selected tab or a tab whose selection was vetoed by `OnChanging`. |
| `OnTabDblClick` | `TModernTabClickEvent` | Fired on a left double-click on a tab body. |
| `OnTabMove` | `TModernTabMoveEvent` | Fired after a tab is reordered via drag-and-drop (`mtoDragReorder`) or `MoveTab(OldIndex, NewIndex)`. |
| `OnTabClosing` | `TModernTabClosingEvent` | Fired before closing a tab; set `AllowClose := False` to cancel closing. |
| `OnTabClosed` | `TModernTabClosedEvent` | Fired after a tab has been removed by `CloseTab`. |

Standard LCL events are also published: `OnClick`, `OnDblClick`, `OnContextPopup`, `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnResize`, `OnChangeBounds`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyUp`, `OnKeyPress`, `OnUTF8KeyPress`.

## Usage Example

```pascal
var
  Tab: TModernTab;
begin
  ModernTabs1.ThemeManager := ModernThemeManager1;
  ModernTabs1.Style := mtsLift;
  ModernTabs1.TabSizing := mtsContent;
  ModernTabs1.Options := ModernTabs1.Options + [mtoDragReorder];
  ModernTabs1.ShowAddButton := True;

  Tab := ModernTabs1.Tabs.Add;
  Tab.Caption := 'Inbox';
  Tab.Closable := True;
  Tab.Badge.Caption := '3';
  Tab.Badge.Tone := mbtInfo;
  Tab.Badge.Visible := True;

  ModernTabs1.TabIndex := 0;
end;
```

## Design-Time and Notes

- **Tab storage (`Tabs`)**: Tabs are managed exclusively through the `Tabs` (`TModernTabCollection`) collection, where each `TModernTab` configures `Caption`, `ImageIndex`, `Closable`, and `Badge`.
- **Inline badge streaming**: Each `TModernTab.Badge` is an ownerless subcomponent (`TModernTabBadge`) so its properties stream inline with the collection item in `.lfm` files and expand directly in the Lazarus Object Inspector.
- **PageControl & TDI pairing**: `TModernTabs` powers [`TModernPageControl`](TModernPageControl.md) and pairs with [`TModernTDINotebook`](TModernTDINotebook.md) for multi-page and document-interface layouts.

## See Also

- [TModernPageControl](TModernPageControl.md)
- [TModernTDINotebook](TModernTDINotebook.md)
- [TModernPopupMenu](TModernPopupMenu.md)
- [TModernBadge](TModernBadge.md)
- [ModernControls Component Index](README.md)
