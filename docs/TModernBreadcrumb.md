# TModernBreadcrumb

A theme-aware hierarchical path navigation bar with chevron separators, automatic overflow compaction into a `TModernPopupMenu`, and full keyboard navigation.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernBreadcrumb` ([`ModernBreadcrumb.pas`](../ModernBreadcrumb.pas)) |
| **Palette** | `ModernControls Bars` |
| **Inherits from** | `TCustomControl` -> `TWinControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales item padding (`8px`), separator gap (`12px`), current-item reserve (`80px`), and chevron geometry via `Scale96ToForm`, and passes `GetCanvasScaleFactor` to `DrawModernChevron`. |

## Overview

- Displays a sequence of path segments (`Items`) separated by anti-aliased right-pointing chevrons.
- Renders the final item in bold as the current non-clickable location; all preceding enabled items are interactive links styled with the theme's accent color and underlined with hover background feedback on mouse-over.
- Automatically compacts long paths when total width exceeds `ClientWidth`: preserves the root item (when width permits) and the current item, replacing hidden middle items with an `'…'` overflow button.
- Clicking or pressing `Enter`/`Space` on the `'…'` overflow segment opens an internal `TModernPopupMenu` (automatically bound to the control's `ThemeManager`) listing all collapsed segments; choosing an entry fires `OnNavigate` with that item's original index.
- Supports keyboard navigation across all activatable segments (including `'…'`) using `Left`, `Right`, `Home`, `End`, `Enter`, and `Space`, drawing a focus rectangle around the focused segment.
- Default control size is `360 x 32` logical pixels.

## Types and Enumerations

```pascal
type
  TModernBreadcrumbNavigateEvent = procedure(Sender: TObject;
    Index: Integer) of object;
```

### `TModernBreadcrumbItem` (`TCollectionItem`)

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Caption` | `string` | `''` | Visible segment label (also displayed in the overflow menu; ampersands are escaped automatically). |
| `Enabled` | `Boolean` | `True` | Enables or disables navigation for this segment (disabled segments render in muted text and cannot be clicked or focused). |

### `TModernBreadcrumbItems` (`TOwnedCollection`)

- `function Add: TModernBreadcrumbItem;`
- `property Items[Index: Integer]: TModernBreadcrumbItem read GetItem; default;`

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Items` | `TModernBreadcrumbItems` | *(empty)* | Collection of breadcrumb path segments from root (`0`) to current (`Items.Count - 1`). |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via `Tab`. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager supplying surface, text, muted, accent, hover, and focus colors (also propagated to the internal overflow `TModernPopupMenu`). |

Standard LCL properties also published: `Align`, `Anchors`, `BorderSpacing`, `Color`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentColor`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `TabOrder`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` / `Destroy` | `constructor Create(AOwner: TComponent); override; destructor Destroy; override;` | Creates and owns `Items` and the internal overflow `TModernPopupMenu`. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnNavigate` | `TModernBreadcrumbNavigateEvent` | Fired when the user activates an ancestor segment (either directly or from the `'…'` overflow menu), passing its zero-based index in `Items`. |
| `OnClick` / `OnDblClick` / `OnContextPopup` | Standard LCL | Standard mouse click and context popup events. |
| `OnEnter` / `OnExit` | Standard LCL | Standard focus enter/exit events. |
| `OnKeyDown` / `OnKeyPress` / `OnKeyUp` / `OnUTF8KeyPress` | Standard LCL | Standard keyboard events. |
| `OnMouseDown` / `OnMouseEnter` / `OnMouseLeave` / `OnMouseMove` / `OnMouseUp` / `OnMouseWheel*` | Standard LCL | Standard pointer events. |
| `OnResize` / `OnChangeBounds` | Standard LCL | Standard bounds change events. |

## Usage Example

```pascal
uses
  ModernBreadcrumb;

procedure TForm1.SetupBreadcrumb;
begin
  ModernBreadcrumb1.ThemeManager := ModernThemeManager1;
  ModernBreadcrumb1.Items.BeginUpdate;
  try
    ModernBreadcrumb1.Items.Clear;
    ModernBreadcrumb1.Items.Add.Caption := 'Workspace';
    ModernBreadcrumb1.Items.Add.Caption := 'Projects';
    ModernBreadcrumb1.Items.Add.Caption := 'ModernGrids';
    ModernBreadcrumb1.Items.Add.Caption := 'Documentation';
  finally
    ModernBreadcrumb1.Items.EndUpdate;
  end;
end;

procedure TForm1.ModernBreadcrumb1Navigate(Sender: TObject; Index: Integer);
begin
  while ModernBreadcrumb1.Items.Count > Index + 1 do
    ModernBreadcrumb1.Items.Delete(ModernBreadcrumb1.Items.Count - 1);
end;
```

## Design-Time and Notes

- In the overflow menu, empty captions fall back to 1-based position numbers (`'1'`, `'2'`, ...), and a single hyphen `'-'` is displayed as `'−'` (U+2212) so LCL does not treat it as a menu separator.
- The last item (`Items.Count - 1`) is never activatable because it represents the current location.
- Calls `RegisterClass(TModernBreadcrumb)` during unit initialization.

## See Also

- [TModernPopupMenu](TModernPopupMenu.md)
- [TModernStepper](TModernStepper.md)
- [TModernNavDrawer](TModernNavDrawer.md)
- [ModernControls Component Index](README.md)
