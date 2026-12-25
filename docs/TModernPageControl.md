# TModernPageControl

A themed multi-page container that pairs an integrated `TModernTabs` tab strip with multiple `TModernTabSheet` page containers sharing the same client area, supporting full Lazarus Form Designer page management, optional page borders, and per-page surface customization.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernPageControl` ([`ModernPageControl.pas`](../ModernPageControl.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TComponent` → `TPersistent` → `TObject` (both `TModernPageControl` and `TModernTabSheet`) |
| **Theme support** | Yes (`ThemeManager`: [`TModernThemeManager`](TModernThemeManager.md), applied to both the internal tab strip and the page surfaces/borders) |
| **HiDPI** | Scales `StripSize` (`Max(Scale96ToFont(StripSize), Abs(Font.Height) + Scale96ToFont(8))`) on font and DPI layout changes (`FontChanged`, `DoAutoAdjustLayout`), scales `ShowPageBorder` thickness (`Max(1, Scale96ToFont(1))`) in `TModernTabSheet`, and delegates tab geometry and icon scaling (`ImagesWidth`) to the internal [`TModernTabs`](TModernTabs.md). |

## Overview

- **Multi-sheet page host:** Hosts any number of `TModernTabSheet` containers aligned to `alClient` alongside a single-row/single-column tab strip docked to any of the four edges (`mtpTop`, `mtpBottom`, `mtpLeft`, `mtpRight`). Only `ActivePage` is visible; switching pages preserves all child controls and their values.
- **Strict child containment:** Direct children of `TModernPageControl` are restricted to `TModernTabSheet` (and its internal tab strip) via `ChildClassAllowed` and `InsertControl`; attempting to insert another control class raises `EInvalidOperation`.
- **Page surface and optional border:**
  - `PageColor` defaults to `clDefault`, resolving to `Theme.WindowColor` when a `ThemeManager` theme is active, or `clWindow` otherwise.
  - Each `TModernTabSheet.Color` defaults to `clDefault`, following `PageControl.Color` automatically as the control or theme changes, or overriding the surface for that individual sheet. Changing the resolved surface invalidates direct children on the sheet.
  - `ShowPageBorder` defaults to `False`. When `True`, each `TModernTabSheet` paints a DPI-scaled border using `Theme.EffectiveDividerColor` (when themed) or `LineColor`, and insets its `ClientRect` via `AdjustClientRect` so aligned child controls do not overlap the border.
- **Flexible strip styling and visibility:** Forwards `Style` (`mtsBorder`, `mtsLift`, `mtsBox`), `TabPosition`, `TabSizing`, `TabWidth`, `MinTabWidth`, `MaxTabWidth`, `TabSpacing`, `TabPadding`, `RoundedCorners`, `CornerRadius`, `TabDividers`, `Images`, `ImagesWidth`, and strip color properties directly to its internal `TModernTabs` strip. Set `ShowTabs := False` to hide the strip while switching pages programmatically.
- **Keyboard navigation & overflow:** Enables `mtoKeyboardTabSwitch` on the strip so arrow keys and `Ctrl+Tab` / `Ctrl+Shift+Tab` switch tabs when the strip has focus, and automatically provides an overflow popup menu when tabs exceed available strip space.
- **Safe selection lifecycle:** Explicit page selection fires vetoable `OnChanging` (with page indices in `Pages`) before updating `ActivePage` and fires `OnChange` after an accepted change, guarded against re-entrancy and destroyed components (`TModernComponentGuard`). Loading, design-time switching, and automatic fallback changes (when adding the first sheet or hiding/removing the active sheet) remain silent. Default initial size is `320 × 200` logical pixels.

## Types and Enumerations

### `TModernTabSheet`

Defined in `ModernPageControl.pas` as `TModernTabSheet = class(TCustomControl)`. Represents one page hosted inside a `TModernPageControl`. Created with `Align := alClient`, `Visible := False`, `Color := clDefault`, `ImageIndex := -1`, `TabVisible := True`, and `ControlStyle` including `[csAcceptsControls, csDesignFixedBounds, csNoDesignVisible, csNoFocus]`.

**`TModernTabSheet` Published Properties:**

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Caption` | `TCaption` | `''` | Tab label displayed in the strip; updates the strip automatically when changed. |
| `ChildSizing` | `TControlChildSizing` | Inherited | Standard LCL layout settings for child controls placed inside the sheet. |
| `Color` | `TColor` | `clDefault` | Per-sheet surface color. `clDefault` follows `PageControl.Color` (or `clWindow` when unparented). |
| `ImageIndex` | `TImageIndex` | `-1` | Zero-based icon index into `PageControl.Images` displayed on this sheet's tab. |
| `TabVisible` | `Boolean` | `True` | Controls whether this sheet appears in the tab strip and can be selected. Hiding the active sheet falls back to the first visible sheet, if any. |

**`TModernTabSheet` Public Properties and Methods:**

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes the sheet aligned to `alClient`, hidden, with `Color := clDefault`, `ImageIndex := -1`, and `TabVisible := True`. |
| `PageControl` | `property PageControl: TModernPageControl read GetPageControl write SetPageControl;` | Returns the parent `TModernPageControl` (or `nil`); assigning sets `Parent`. |
| `PageIndex` | `property PageIndex: Integer read GetPageIndex write SetPageIndex;` | Zero-based order among sibling sheets (including hidden sheets), or `-1` when detached. Assigning reorders the sheet while keeping its children and preserving `ActivePage`. |

**`TModernTabSheet` Events:** Publishes `OnEnter` and `OnExit` (`TNotifyEvent`).

### Referenced `ModernTabs` Types

Imported from [`ModernTabs`](TModernTabs.md):

- `TModernTabStyle = (mtsBorder, mtsLift, mtsBox)`
- `TModernTabPosition = (mtpTop, mtpBottom, mtpLeft, mtpRight)`
- `TModernTabSizing = (mtsEqual, mtsContent)`
- `TModernTabChangingEvent = procedure(Sender: TObject; OldIndex, NewIndex: Integer; var AllowChange: Boolean) of object;`

## Published Properties

`TModernPageControl` publishes standard LCL layout properties (`Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `ParentFont`, `TabOrder`, `Visible`) alongside the following page-control and forwarded tab-strip properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `AccentColor` | `TColor` | `clHighlight` | Active tab accent color when unthemed (forwarded to the tab strip). |
| `ActivePageIndex` | `Integer` | `-1` | Zero-based index of the active `TModernTabSheet` in `Pages`, or `-1` when no sheet is active. Restored in `Loaded`; invalid or hidden indices are ignored. |
| `CornerRadius` | `Integer` | `4` | Logical corner radius (at 96 DPI) for tabs when `RoundedCorners = True`. |
| `HoverColor` | `TColor` | `clNone` | Hovered tab fill color when unthemed. |
| `HoverTextColor` | `TColor` | `clDefault` | Hovered tab caption color when unthemed. |
| `Images` | `TCustomImageList` | `nil` | Image list supplying tab icons indexed by each sheet's `ImageIndex`. |
| `ImagesWidth` | `Integer` | `0` | Desired logical icon width at 96 DPI (`0` uses the image list's base width). |
| `LineColor` | `TColor` | `clBtnShadow` | Strip divider/border color when unthemed, and page border stroke color when `ShowPageBorder = True` without an active theme. |
| `MaxTabWidth` | `Integer` | `0` | Maximum logical tab width (`0` = no upper limit). |
| `MinTabWidth` | `Integer` | `88` | Minimum logical tab width at 96 DPI. |
| `PageColor` | `TColor` | `clDefault` | Shared page surface color. `clDefault` resolves to `Theme.WindowColor` when themed, or `clWindow` when unthemed. |
| `RoundedCorners` | `Boolean` | `True` | Enables rounded tab corners in the tab strip. |
| `SelectedColor` | `TColor` | `clWindow` | Active tab fill color when unthemed. |
| `SelectedTextColor` | `TColor` | `clDefault` | Active tab caption color when unthemed. |
| `ShowPageBorder` | `Boolean` | `False` | Draws a 1 logical-px border around each `TModernTabSheet` (using `Theme.EffectiveDividerColor` or `LineColor`) and reserves that inset in `AdjustClientRect`. |
| `ShowTabs` | `Boolean` | `True` | Shows or hides the tab strip. The strip is also hidden automatically when no sheets have `TabVisible = True`. |
| `StripSize` | `Integer` | `32` | Logical height (`mtpTop`/`mtpBottom`) or width (`mtpLeft`/`mtpRight`) of the tab strip at 96 DPI, clamped to `1..4096` with a font-height minimum (`Abs(Font.Height) + Scale96ToFont(8)`). |
| `Style` | `TModernTabStyle` | `mtsBorder` | Visual tab style (`mtsBorder`, `mtsLift`, `mtsBox`). |
| `TabDividers` | `Boolean` | `False` | Draws divider lines between adjacent inactive tabs. |
| `TabPadding` | `Integer` | `8` | Inner logical padding inside each tab. |
| `TabPosition` | `TModernTabPosition` | `mtpTop` | Edge where the tab strip docks (`mtpTop`, `mtpBottom`, `mtpLeft`, `mtpRight`). |
| `TabSizing` | `TModernTabSizing` | `mtsEqual` | Tab sizing strategy (`mtsEqual` or `mtsContent`). |
| `TabSpacing` | `Integer` | `0` | Logical gap between adjacent tabs. |
| `TabWidth` | `Integer` | `0` | Explicit logical tab width (`0` = automatic per `TabSizing`). |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying tab strip colors, default page surface (`WindowColor`), and page border divider color (`EffectiveDividerColor`). |
| `TrackColor` | `TColor` | `clBtnFace` | Background fill color of the tab strip track (`FStrip.TrackColor`) when unthemed. |

## Public Properties and Methods

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes the page control (`320 × 200`), internal tab strip, `StripSize := 32`, `ShowTabs := True`, and `PageColor := clDefault`. |
| `AddTabSheet` | `function AddTabSheet: TModernTabSheet;` | Creates and attaches a new `TModernTabSheet` owned by `Self.Owner` (or `Self` when `Owner = nil`). Call `Free` on a sheet to remove and destroy it. |
| `IndexOfPage` | `function IndexOfPage(Page: TModernTabSheet): Integer;` | Returns the zero-based index of `Page` in `Pages`, or `-1` if not found. |
| `InsertControl` | `procedure InsertControl(AControl: TControl; Index: Integer); override;` | Accepts only `TModernTabSheet` (and the internal strip), raising `EInvalidOperation` for other control classes, and synchronizes tabs. |
| `RemoveControl` | `procedure RemoveControl(AControl: TControl); override;` | Clears `ActivePage` if removed and synchronizes tabs (falling back to the first visible sheet if any). |
| `ShowControl` | `procedure ShowControl(AControl: TControl); override;` | Activates `AControl` when it is a `TModernTabSheet` (outside loading/syncing) and calls `inherited ShowControl`. |
| `PageCount` | `property PageCount: Integer read GetPageCount;` | Total number of attached `TModernTabSheet` pages (including pages with `TabVisible = False`). |
| `Pages` | `property Pages[Index: Integer]: TModernTabSheet read GetPage;` | Zero-based indexed access to attached sheets; returns `nil` when `Index` is out of range. |
| `ActivePage` | `property ActivePage: TModernTabSheet read FActivePage write SetActivePage;` | Gets or sets the currently active `TModernTabSheet`. Ignores `nil`, detached sheets, already-active sheets, or sheets with `TabVisible = False`. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChanging` | `TModernTabChangingEvent` | Fired at runtime before an explicit page selection change, receiving `OldIndex` and `NewIndex` (indices in `Pages`). Set `AllowChange := False` to veto the switch; the tab strip highlight is restored automatically. |
| `OnChange` | `TNotifyEvent` | Fired at runtime after an explicit page switch is accepted and `ActivePage` has updated. Not fired during loading, designing, or automatic fallback changes (adding, hiding, or removing pages). |

## Usage Example

```pascal
uses
  StdCtrls, ModernPageControl, ModernTabs, ModernThemeManager;

procedure TMainForm.BuildPages;
var
  GeneralSheet, DetailsSheet: TModernTabSheet;
  TitleEdit: TEdit;
begin
  PageControl1.ThemeManager := ModernThemeManager1;
  PageControl1.Style := mtsBorder;
  PageControl1.ShowPageBorder := True;
  PageControl1.OnChanging := @HandlePageChanging;
  PageControl1.OnChange := @HandlePageChanged;

  GeneralSheet := PageControl1.AddTabSheet;
  GeneralSheet.Caption := 'General';

  DetailsSheet := PageControl1.AddTabSheet;
  DetailsSheet.Caption := 'Details';
  TitleEdit := TEdit.Create(Self);
  TitleEdit.Parent := DetailsSheet;
  TitleEdit.SetBounds(12, 12, 220, 28);

  if PageControl1.IndexOfPage(DetailsSheet) >= 0 then
    PageControl1.ActivePage := DetailsSheet;
end;
```

## Design-Time and Notes

- **Palette icon & class registration:** Registered on the **ModernControls Containers** palette tab (`icons/modernpagecontrol_palette.res`). Unit initialization calls `RegisterClasses([TModernPageControl, TModernTabSheet])`.
- **Designer component editor (`TModernPageControlEditor`):** Registered for both `TModernPageControl` and `TModernTabSheet` in `ModernControlsReg`. Right-clicking the tab strip or any sheet opens the page management menu with:
  - **Add Page** — Creates, names, selects, and activates a new `TModernTabSheet`.
  - **Insert Page** — Inserts a new `TModernTabSheet` at the current `ActivePageIndex`.
  - **Delete Page** — Deletes the active `TModernTabSheet` via the IDE property editor hook.
  - **Move Page Left** / **Move Page Right** — Reorders `ActivePage.PageIndex`.
  - **Show Page** — Submenu listing each sheet as `Name "Caption"` (with `TabVisible = False` sheets disabled) to activate and select it in the Designer.
- **Clicking tabs in the Designer:** `CMDesignHitTest` and `MouseDown` let you click visible tabs directly on the form designer to switch the active `TModernTabSheet` for component placement.
- **LFM streaming:** `GetChildren` streams only `TModernTabSheet` instances owned by `Root` (never the internal strip), preserving page order and restoring `ActivePageIndex` in `Loaded`.
- **Feature boundary with `TModernTabs`:** The embedded strip is single-row/single-column. Drag reordering, tab close buttons, multiline rows, and per-tab badges belong to standalone [`TModernTabs`](TModernTabs.md) or [`TModernTDINotebook`](TModernTDINotebook.md).
- **Demo reference:** See the **Containers** tab of `ModernControls/Demo/umain.lfm`.

## See Also

- [TModernTabs](TModernTabs.md)
- [TModernTDINotebook](TModernTDINotebook.md)
- [TModernPanel](TModernPanel.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
