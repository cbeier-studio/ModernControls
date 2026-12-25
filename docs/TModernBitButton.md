# TModernBitButton

A focusable, windowed modern button (`TCustomControl`) with visual and feature parity with `TModernButton`, adding full keyboard navigation, built-in `Kind` dialog glyphs/captions/modal results, form `Default`/`Cancel` roles, `ModalResult`, mnemonic accelerators, and focus rings. Use it for dialog buttons, forms, and any action that must participate in tab order.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernBitButton` ([`ModernBitButton.pas`](../ModernBitButton.pas)) |
| **Palette** | `ModernControls Buttons` |
| **Inherits from** | `TCustomControl -> TWinControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (`ThemeManager`) |
| **HiDPI** | Scales layout metrics via `Scale96ToForm`, scales built-in `Kind` glyphs (`Scale96ToFont(Max(16, ImageWidth))`) and rasterizes them with 4x4 supersampling via `DrawModernGlyphMask` at `EffectiveCanvasScale`, resolves DPI-aware `Images.ResolutionForPPI` and `TButtonGlyph` bitmaps with `EffectiveCanvasScale`, scales `BadgeFont` in `ScaleFontsPPI`, and rasterizes anti-aliased rounded shapes/chevrons |

## Overview

- Focusable windowed control (`TabStop = True`, `AccessibleRole = larButton`, default size `75x30`) supporting keyboard activation via `Space` (on key release), `Enter`, accelerator mnemonics (`&` when `ShowAccelChar = True`), and `F4` or `Alt+Down` to open `DropDownMenu`.
- Supports standard LCL `TBitBtnKind` dialog kinds via `Kind`, automatically applying localized captions, default `ModalResult` values, and crisp monochrome supersampled vector glyphs.
- Integrates with `TCustomForm` default/cancel button roles (`Default`, `Cancel`, `Active`, `ModalResult`, `ExecuteDefaultAction`, `ExecuteCancelAction`).
- Renders a 2 px scaled focus ring (`ShowFocus`, `FocusColor`) when focused, including an inner contrast ring when the button fill matches `FocusColor` (such as on emphasized `Primary`/`Tone` buttons), and a default-button ring when `Active` is `True`.
- Supports per-state image list indices (`ImageIndex`, `HotImageIndex`, `PressedImageIndex`, `DisabledImageIndex`, `SelectedImageIndex`) as well as multi-state `Glyph`/`NumGlyphs` bitmaps, `Layout`, `Alignment`, `Margin`, and `Spacing`.
- Supports exclusive toggle groups (`GroupIndex`, `Down`, `AllowAllUp`), `Action` linking (`TModernBitButtonActionLink`), `DropDownMenu`, and direct `Badge*` properties with inline and corner positions.

## Button Kinds

`Kind` uses the LCL `TBitBtnKind` enumeration (`bkCustom`, `bkOK`, `bkCancel`, `bkHelp`, `bkYes`, `bkNo`, `bkClose`, `bkAbort`, `bkRetry`, `bkIgnore`, `bkAll`, `bkNoToAll`, `bkYesToAll`).

- The default `bkCustom` uses the button's explicit `Caption`, `ModalResult`, and custom `Images`/`Glyph` sources.
- Setting any other `Kind` outside `csLoading` assigns the localized LCL button caption (`GetButtonCaption`) and default LCL modal result (`BitBtnModalResults[Kind]`), and renders a dedicated monochrome antialiased vector symbol in the same effective ink as the caption.
- Built-in kind glyphs have a minimum size of 16 logical pixels (`Scale96ToFont(Max(16, ImageWidth))`) and are 4x4 supersampled at the current DPI and canvas scale (`EffectiveCanvasScale`). Setting `ImageWidth > 16` enlarges the glyph.
- `ShowImage` and `GlyphShowMode` control visibility of the built-in kind glyph. While `Kind <> bkCustom`, the built-in glyph takes precedence over `Images` and `Glyph`.
- Explicit `Caption` and `ModalResult` overrides stream to `.lfm` (`StoreKindCaption` / `StoreModalResult`) and are preserved when loading.

## Types and Enumerations

- `TModernBitButtonActionLink = class(TWinControlActionLink)` — Synchronizes `Checked` (via `Down` when `GroupIndex <> 0` and `AllowAllUp = True`), `GroupIndex`, and `ImageIndex` with an attached `TCustomAction`.

Uses `TModernButtonBadgePosition` from [TModernButton](TModernButton.md) and `TModernBadgeTone`, `TModernBadgeVariant`, `TModernBadgeSize` from [TModernBadge](TModernBadge.md).

## Published Properties

In addition to standard LCL layout, input, and drag properties (`Action`, `Align`, `Anchors`, `BiDiMode`, `BorderSpacing`, `Constraints`, `DragCursor`, `DragKind`, `DragMode`, `Enabled`, `Font`, `Hint`, `ParentBiDiMode`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `TabOrder`, `Visible`):

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying state fills, border, focus, and emphasis colors. |
| `Kind` | `TBitBtnKind` | `bkCustom` | Built-in dialog button kind. Non-custom kinds set a localized caption and `ModalResult` and draw a monochrome supersampled vector glyph in the caption ink, taking precedence over `Images`/`Glyph`. |
| `Caption` | `TCaption` | *(from `Kind` or `''`)* | Button text. When `Kind <> bkCustom`, defaults to the localized LCL kind caption and streams only when overridden. |
| `Tone` | `TModernBadgeTone` | `mbtNeutral` | Semantic emphasis tone (`mbtPrimary`, `mbtSuccess`, `mbtWarning`, `mbtError`, etc.). |
| `Primary` | `Boolean` | `False` | Uses theme accent fill (`EffectiveAccentColor`) and contrast text when `Tone = mbtNeutral`. |
| `Default` | `Boolean` | `False` | Registers the button as the parent form's `DefaultControl` (triggered on `Enter`). |
| `Cancel` | `Boolean` | `False` | Registers the button as the parent form's `CancelControl` (triggered on `Escape`). |
| `ModalResult` | `TModalResult` | `mrNone` *(or `Kind` default)* | Value assigned to the parent form's `ModalResult` when clicked; stored in `.lfm` only when different from `BitBtnModalResults[Kind]`. |
| `TabStop` | `Boolean` | `True` | Enables keyboard tab navigation. |
| `AutoSize` | `Boolean` | `False` | Automatically sizes to fit glyph, caption, badge, and dropdown arrow (minimum `24x26` scaled). |
| `Color` | `TColor` | `clBtnFace` | Resting fill color when unthemed. |
| `ParentColor` | `Boolean` | `False` | Inherits parent color when `True`. |
| `HoverColor` | `TColor` | `clBtnHighlight` | Hovered fill color when unthemed. |
| `PressedColor` | `TColor` | `clBtnShadow` | Pressed or `Down` fill color when unthemed. |
| `DisabledColor` | `TColor` | `clBtnFace` | Disabled fill color when unthemed. |
| `BorderColor` | `TColor` | `clBtnShadow` | Outline border color (`clNone` hides border even when themed). |
| `FocusColor` | `TColor` | `clDefault` | Focus ring color (`clDefault` resolves to `Palette.FocusColor` or `clHighlight`; `clNone` suppresses ring). |
| `ShowFocus` | `Boolean` | `True` | Draws the focus ring when focused and enabled. |
| `CornerRadius` | `Integer` | `4` | Corner radius in 96-DPI pixels when `RoundedCorners = True`. |
| `RoundedCorners` | `Boolean` | `True` | Enables rounded corner rendering. |
| `Flat` | `Boolean` | `False` | Hides the resting/disabled button face unless hovered, pressed, `Down`, or emphasized. |
| `Transparent` | `Boolean` | `False` | Allows the parent surface to show behind the button face. |
| `Alignment` | `TAlignment` | `taCenter` | Horizontal alignment of the glyph+caption content block (`taLeftJustify`, `taRightJustify`, `taCenter`). |
| `Layout` | `TButtonLayout` | `blGlyphLeft` | Position of the glyph relative to the caption (`blGlyphLeft`, `blGlyphRight`, `blGlyphTop`, `blGlyphBottom`). |
| `Margin` | `Integer` | `-1` | Inner content padding in 96-DPI pixels (`-1` uses automatic defaults). |
| `Spacing` | `Integer` | `4` | Gap between glyph and caption in 96-DPI pixels (`-1` uses 4 px). |
| `ShowCaption` | `Boolean` | `True` | Displays or hides `Caption`. |
| `ShowAccelChar` | `Boolean` | `True` | Interprets `&` in `Caption` as a keyboard mnemonic accelerator. |
| `ShowImage` | `Boolean` | `True` | Enables or suppresses glyph, image-list, and built-in `Kind` glyph rendering. |
| `Images` | `TCustomImageList` | `nil` | Image list supplying button icons (used when `Kind = bkCustom`). |
| `ImageWidth` | `Integer` | `0` | Desired 96-DPI image width (`0` uses the image list's default width; for built-in `Kind` glyphs, sets the glyph side when greater than `16`). |
| `ImageIndex` | `TImageIndex` | `-1` | Image index for the normal (`bsUp`) state and fallback for other states. |
| `HotImageIndex` | `TImageIndex` | `-1` | Image index when hovered (`bsHot`). |
| `PressedImageIndex` | `TImageIndex` | `-1` | Image index when pressed (`bsDown`). |
| `DisabledImageIndex` | `TImageIndex` | `-1` | Image index when disabled (`bsDisabled`). |
| `SelectedImageIndex` | `TImageIndex` | `-1` | Image index when latched (`bsExclusive` / `Down`). |
| `Glyph` | `TBitmap` | *(empty)* | Standalone bitmap fallback when `Kind = bkCustom` and no `Images` index is resolved. |
| `NumGlyphs` | `TNumGlyphs` | `1` | Number of state sub-images packed horizontally in `Glyph`. |
| `GlyphShowMode` | `TGlyphShowMode` | `gsmAlways` | Controls when `Glyph` and built-in `Kind` glyphs are shown (e.g. respecting application button-glyph settings). |
| `GroupIndex` | `Integer` | `0` | Non-zero value groups sibling `TModernBitButton` controls into an exclusive toggle group. |
| `Down` | `Boolean` | `False` | Latched/pressed state when `GroupIndex <> 0`. |
| `AllowAllUp` | `Boolean` | `False` | Allows all buttons in a `GroupIndex` group to be up simultaneously. |
| `DropDownMenu` | `TPopupMenu` | `nil` | Popup menu opened on click, `F4`, `Alt+Down`, or `DropDown`. |
| `ShowDropDownArrow` | `Boolean` | `True` | Shows a downward chevron when `DropDownMenu` is assigned. |
| `ShowBadge` | `Boolean` | `False` | Displays the integrated badge. |
| `BadgePosition` | `TModernButtonBadgePosition` | `mbbpRight` | Inline or corner badge placement. |
| `BadgeSize` | `TModernBadgeSize` | `mbsMedium` | Badge size tier. |
| `BadgeCaption` | `TCaption` | `''` | Badge text (empty renders a dot). |
| `BadgeColor` | `TColor` | `clDefault` | Custom badge color when `BadgeTone = mbtCustom`. |
| `BadgeFont` | `TFont` | *(tracks `Font`)* | Custom badge font (stored only if modified; `nil` resets to `Font`). |
| `BadgeTone` | `TModernBadgeTone` | `mbtNeutral` | Badge semantic tone. |
| `BadgeVariant` | `TModernBadgeVariant` | `mbvSoft` | Badge visual variant. |

## Public Properties and Methods

| Member | Signature / Type | Description |
| --- | --- | --- |
| `Active` | `property Active: Boolean` *(read-only)* | `True` when this button is currently the form's active default button. |
| `Click` | `procedure Click; override;` | Updates `Down` (if `GroupIndex <> 0`), applies `ModalResult` to the parent form, invokes `OnClick`, and opens `DropDownMenu` if assigned. |
| `DropDown` | `procedure DropDown; virtual;` | Opens `DropDownMenu` below the button with `PopupComponent := Self`. |
| `ExecuteDefaultAction` | `procedure ExecuteDefaultAction; override;` | Calls `Click` when `(Active or Default)` and enabled/visible. |
| `ExecuteCancelAction` | `procedure ExecuteCancelAction; override;` | Calls `Click` when `Cancel` and enabled/visible. |
| `ActiveDefaultControlChanged` | `procedure ActiveDefaultControlChanged(NewControl: TControl); override;` | Updates `Active` state in response to form focus/default changes. |
| `UpdateRolesForForm` | `procedure UpdateRolesForForm; override;` | Synchronizes `Default` and `Cancel` with the parent form's roles. |
| `ScaleFontsPPI` | `procedure ScaleFontsPPI(const AToPPI: Integer; const AProportion: Double); override;` | Scales custom `BadgeFont` on DPI changes. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnClick` | `TNotifyEvent` | Fired on click, `Space`/`Enter` activation, mnemonic shortcut, or form default/cancel trigger. |
| `OnDblClick`, `OnContextPopup` | LCL events | Standard click and context menu events. |
| `OnEnter`, `OnExit` | `TNotifyEvent` | Focus enter/exit events. |
| `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnUTF8KeyPress` | LCL keyboard events | Standard keyboard events. |
| `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp` | LCL mouse events | Standard pointer events. |
| `OnDragDrop`, `OnDragOver`, `OnStartDrag`, `OnEndDrag` | LCL drag events | Drag-and-drop support. |
| `OnResize`, `OnChangeBounds` | `TNotifyEvent` | Layout change notifications. |

## Usage Example

```pascal
var
  OkBtn, CancelBtn: TModernBitButton;
begin
  OkBtn := TModernBitButton.Create(Self);
  OkBtn.Parent := Self;
  OkBtn.ThemeManager := ThemeManager1;
  OkBtn.Kind := bkOK;       // Sets localized caption, mrOK, and monochrome check glyph
  OkBtn.Caption := '&Save'; // Optional caption override
  OkBtn.Primary := True;
  OkBtn.Default := True;
  OkBtn.AutoSize := True;

  CancelBtn := TModernBitButton.Create(Self);
  CancelBtn.Parent := Self;
  CancelBtn.ThemeManager := ThemeManager1;
  CancelBtn.Kind := bkCancel;
  CancelBtn.Cancel := True;
  CancelBtn.AutoSize := True;
end;
```

## Design-Time and Notes

- **Property editors**: `ModernControlsReg` registers `TModernImageIndexEditor` (image picker linked to `Images`) for `ImageIndex`, `DisabledImageIndex`, `HotImageIndex`, `PressedImageIndex`, and `SelectedImageIndex`.
- **Cocoa alpha transparency**: On macOS (`LCLCocoa`), `CreateWnd` calls `PrepareModernAlphaWindow(Self)` and `PaintButtonFace` clears the alpha buffer for rounded, flat, or transparent faces so anti-aliased corners composite cleanly over any parent surface.
- **Extensible base**: [TModernToggleButton](TModernToggleButton.md) inherits directly from `TModernBitButton` and overrides `CurrentState`, `AdjustStateFill`, `EffectiveImageIndex`, and `Click`.

## See Also

- [TModernButton](TModernButton.md)
- [TModernToggleButton](TModernToggleButton.md)
- [TModernButtonPanel](TModernButtonPanel.md)
- [TModernSplitButton](TModernSplitButton.md)
- [TModernBadge](TModernBadge.md)
- [ModernControls Component Index](README.md)
