# TModernTDINotebook

A lightweight Tabbed Document Interface (TDI) page host that embeds multiple runtime `TCustomForm` instances as borderless, client-aligned pages and manages their activation, vetoable lifecycle transitions, and safe deferred disposal. Pair `TModernTDINotebook` with `TModernTabs` (or a `TModernNavDrawer`) to build multi-document workspaces without mixing tab-bar rendering into page management.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernTDINotebook` ([`ModernTDINotebook.pas`](../ModernTDINotebook.pas)) |
| **Palette** | `ModernControls Containers` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Uses no custom logical metrics of its own; embedded `TCustomForm` pages are aligned `alClient` and follow standard LCL DPI scaling. |

`FirstPage` and `LastPage` request activation of the endpoint pages. `ClosePage(AIndex)` returns whether the indexed page closed. `CloseAllForms` attempts each open page and leaves vetoed pages open.

## Overview

- Hosts regular `TCustomForm` instances (`FormStyle = fsNormal`, not `Application.MainForm`, not modal, not already parented, and initially hidden) as embedded borderless (`bsNone`, `wsNormal`, `alClient`) pages.
- Keeps only `ActiveForm` visible at a time; switching pages hides the previous form before showing the newly activated one.
- Provides vetoable `OnBeforeActivate` and `OnBeforeClose` events plus post-change `OnPagesChanged` and `OnActiveFormChanged` notifications.
- Respects each hosted form's `CloseQuery` during `CloseForm` and keeps closing forms hidden and parented until `Release` completes so they never flash as top-level windows.
- Automatically tracks external destruction of hosted forms via `FreeNotification`, removing them from `Pages[]` and activating a neighboring page if needed.
- Fills its empty background with `Palette.CanvasColor` when bound to a `TModernThemeManager`, or `Color` otherwise.
- Default size is `320 × 200` logical pixels (`csOpaque` set, `csAcceptsControls` removed).

## Types and Enumerations

Defined in `ModernTDINotebook.pas`:

- `TModernTDIBeforeActivateEvent = procedure(Sender: TObject; CurrentForm, NewForm: TCustomForm; var Allow: Boolean) of object;` — Vetoable callback fired before `ActiveForm` changes from `CurrentForm` to `NewForm` (either may be `nil`). Set `Allow := False` to cancel activation.
- `TModernTDIBeforeCloseEvent = procedure(Sender: TObject; PageForm: TCustomForm; var Allow: Boolean) of object;` — Vetoable callback fired before `PageForm` is queried and closed. Set `Allow := False` to cancel closing.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Color` | `TColor` | `clWindow` | Background color painted when no page is visible and no `ThemeManager` is active. |
| `ParentColor` | `Boolean` | `False` | Inherits parent color when `True` and un-themed. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying `Palette.CanvasColor` for the empty notebook surface. |

Standard LCL properties are also published: `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `PopupMenu`, `TabOrder`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Initializes internal page lists, sets `Color := clWindow`, `ParentColor := False`, `csOpaque`, and clears `csAcceptsControls`. |
| `Destroy` | `destructor Destroy; override;` | Safely frees all remaining hosted pages and any pending-release closing forms. |
| `AddForm` | `function AddForm(AForm: TCustomForm): Boolean;` | Embeds `AForm` as a new page (`BorderStyle := bsNone`, `WindowState := wsNormal`, `Align := alClient`, `Parent := Self`). Returns `False` if `AForm` is `nil`, visible, already parented, modal, non-`fsNormal`, `Application.MainForm`, destroying, an ancestor of `Self`, or if an update is already in progress. Automatically activates the form if it is the first page. |
| `ActivateForm` | `function ActivateForm(AForm: TCustomForm): Boolean;` | Activates a hosted `AForm` (or deactivates all pages if `AForm = nil`) after firing `OnBeforeActivate`. Returns `True` if `AForm` is active after the call. |
| `CloseForm` | `function CloseForm(AForm: TCustomForm): Boolean;` | Fires `OnBeforeClose`, calls `AForm.CloseQuery`, hides `AForm`, removes it from `Pages[]`, schedules `AForm.Release`, activates an adjacent remaining page if needed, and fires `OnPagesChanged`/`OnActiveFormChanged`. Returns `True` if closed. |
| `CloseActiveForm` | `function CloseActiveForm: Boolean;` | Convenience wrapper calling `CloseForm(ActiveForm)`. |
| `IndexOf` | `function IndexOf(AForm: TCustomForm): Integer;` | Returns the zero-based page index of `AForm`, or `-1` if not hosted. |
| `Pages` | `property Pages[Index: Integer]: TCustomForm read GetPage;` | Indexed read access to hosted forms (`0..PageCount - 1`). |
| `PageCount` | `property PageCount: Integer read GetPageCount;` | Number of currently hosted pages. |
| `ActiveForm` | `property ActiveForm: TCustomForm read FActiveForm;` | Currently active hosted form, or `nil` when none is active. |
| `ActiveIndex` | `property ActiveIndex: Integer read GetActiveIndex write SetActiveIndex;` | Zero-based index of `ActiveForm` (`-1` when none). Assigning `-1` calls `ActivateForm(nil)`; assigning a valid index calls `ActivateForm(Pages[AValue])`. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnActiveFormChanged` | `TNotifyEvent` | Fired after `ActiveForm` changes and visibility has been updated. |
| `OnBeforeActivate` | `TModernTDIBeforeActivateEvent` | Fired before switching active page; set `Allow := False` to veto. |
| `OnBeforeClose` | `TModernTDIBeforeCloseEvent` | Fired before closing a page (prior to `AForm.CloseQuery`); set `Allow := False` to veto. |
| `OnPagesChanged` | `TNotifyEvent` | Fired after a page is added, closed, or externally freed. |
| `OnResize` | `TNotifyEvent` | Standard LCL resize event. |

## Usage Example

```pascal
procedure TMainForm.OpenDocumentPage;
var
  DocForm: TDocumentForm;
begin
  DocForm := TDocumentForm.Create(Self); // Must be hidden (Visible = False) and fsNormal
  if ModernTDINotebook1.AddForm(DocForm) then
  begin
    ModernTabs1.Tabs.Add.Caption := DocForm.Caption;
    ModernTDINotebook1.ActivateForm(DocForm);
    ModernTabs1.TabIndex := ModernTDINotebook1.ActiveIndex;
  end
  else
    DocForm.Free;
end;
```

## Design-Time and Notes

- **Hidden form requirement**: `AddForm` rejects forms where `AForm.Visible = True` or `AForm.Parent <> nil`. Create child forms with `Visible := False` in their `.lfm` (or before calling `AddForm`).
- **No design-time child streaming**: `GetChildren` intentionally emits nothing and `csAcceptsControls` is removed so runtime hosted forms preserve their own `.lfm` resources and are never serialized into the host form.
- **Re-entrancy guard**: `AddForm`, `ActivateForm`, and `CloseForm` return `False` if called re-entrantly while an update cycle (`FUpdating`) is already in progress. State changes triggered from `OnPagesChanged`/`OnActiveFormChanged` should either guard or defer if mutating the notebook further.

## See Also

- [TModernTabs](TModernTabs.md)
- [TModernNavDrawer](TModernNavDrawer.md)
- [TModernPanel](TModernPanel.md)
- [ModernControls Component Index](README.md)
