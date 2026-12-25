# TModernStatusBar

A theme-aware application status bar supporting flexible multi-panel layouts (`Spring`, `AutoSize`, `MinWidth`/`MaxWidth`), icons, per-panel hints, an optional size grip, simple single-text mode, and rich embedded panel kinds including status indicator dots, progress bars, progress rings, and interactive sliders.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernStatusBar` ([`ModernStatusBar.pas`](../ModernStatusBar.pas)) |
| **Palette** | `ModernControls Bars` |
| **Inherits from** | `TCustomControl` -> `TWinControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales borders, separators, `PanelPadding`, `SizeGrip`, panel widths (`Width`/`MinWidth`/`MaxWidth`/`ContentWidth`), and embedded controls via `CurrentPPI / 96` and `ChangeScale`; selects DPI-appropriate icons from `Images.ResolutionForPPI` and renders indicator dots with `GetCanvasScaleFactor`. |

`ImagesWidth` specifies the requested logical image width. Zero uses the image list default.

## Overview

- Defaults to `Align := alBottom` and `200 x 28` logical pixels with a 1px top border (`BorderColor`) and vertical panel dividers (`SeparatorColor`).
- Supports `SimplePanel` mode to display a single `SimpleText` string across the entire bar (hiding any embedded panel visuals while active).
- Supports five `TModernStatusPanelKind` panel types:
  - `mspkText`: text with optional `TCustomImageList` icon (`ImageIndex`, `Layout`), alignment, custom `Color`, and custom `Font`.
  - `mspkIndicator`: semantic-colored status dot (`Tone`) alongside optional `Text`.
  - `mspkProgressBar`: embedded `TModernProgressBar` supporting `Max`, `Value`, `Tone`, `Indeterminate`, and optional `Text`.
  - `mspkProgressRing`: embedded `TModernProgressRing` (2px stroke) supporting `Max`, `Value`, `Tone`, `Indeterminate`, and optional `Text`.
  - `mspkSlider`: embedded interactive `TModernSlider` supporting `Max`, `Value`, `Step`, `ShowSliderButtons` (`-`/`+` buttons), and `OnChange`.
- Computes responsive panel widths using fixed `Width`, content-measured `AutoSize`, and proportional `Spring` panels bounded by `MinWidth` and `MaxWidth`.
- Supports per-panel `OnClick` as well as bar-level `OnPanelClick`, optional diagonal `SizeGrip` on the trailing corner, and per-panel tooltips positioned either at the cursor (`mshpMouse`) or centered cleanly above the panel (`mshpAbovePanel`).

## Types and Enumerations

```pascal
type
  TModernStatusHintPosition = (mshpMouse, mshpAbovePanel);

  TModernStatusPanelKind = (
    mspkText,
    mspkIndicator,
    mspkProgressBar,
    mspkProgressRing,
    mspkSlider
  );

  TModernStatusPanelClickEvent = procedure(Sender: TObject;
    Panel: TModernStatusPanel) of object;

  TModernStatusPanelRects = array of TRect;
```

### `TModernStatusPanel` (`TCollectionItem`)

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Alignment` | `TAlignment` | `taLeftJustify` | Horizontal alignment of panel content (`taLeftJustify`, `taCenter`, `taRightJustify`). |
| `AutoSize` | `Boolean` | `False` | Measures width automatically from text, icon/visual width, and `PanelPadding` (ignored when `Spring = True`). |
| `Color` | `TColor` | `clDefault` | Optional panel background fill override (`clDefault` / `clNone` inherits bar surface). |
| `ContentWidth` | `Integer` | `0` | Logical width of the embedded visual (`0` uses kind defaults: `10px` indicator, `20px` ring, `80px` progress bar or slider). |
| `Font` | `TFont` | *(bar font)* | Custom panel font (stored only when `ParentFont = False`). |
| `Hint` | `string` | `''` | Per-panel tooltip text (also assigned to embedded sliders and used as accessible fallback name). |
| `HintPosition` | `TModernStatusHintPosition` | `mshpMouse` | Places the panel tooltip at the mouse pointer (`mshpMouse`) or centered above the panel (`mshpAbovePanel`). |
| `ImageIndex` | `TImageIndex` | `-1` | Icon index from `TModernStatusBar.Images` (used when `Kind = mspkText`). |
| `Indeterminate` | `Boolean` | `False` | Enables indeterminate animation for `mspkProgressBar` and `mspkProgressRing`. |
| `Kind` | `TModernStatusPanelKind` | `mspkText` | Panel content type (`mspkText`, `mspkIndicator`, `mspkProgressBar`, `mspkProgressRing`, `mspkSlider`). |
| `Layout` | `TButtonLayout` | `blGlyphLeft` | Icon placement relative to `Text` for `mspkText` panels (`blGlyphLeft`, `blGlyphRight`, `blGlyphTop`, `blGlyphBottom`). |
| `Max` | `Integer` | `100` | Upper bound (`>= 1`) for `mspkProgressBar`, `mspkProgressRing`, and `mspkSlider`. |
| `MaxWidth` | `Integer` | `0` | Maximum logical panel width (`0` means unbounded up to available bar width). |
| `MinWidth` | `Integer` | `0` | Minimum logical panel width (applied to fixed, `AutoSize`, and `Spring` panels). |
| `ParentFont` | `Boolean` | `True` | Inherits `TModernStatusBar.Font` when `True`. |
| `ShowSliderButtons` | `Boolean` | `False` | Displays `-` and `+` step buttons on an `mspkSlider` panel. |
| `Spring` | `Boolean` | `False` | Distributes remaining status bar width evenly across all `Spring` panels within each panel's `[MinWidth, MaxWidth]` bounds. |
| `Step` | `Integer` | `1` | Step increment (`>= 1`) for an `mspkSlider` panel. |
| `Text` | `string` | `''` | Panel text caption (not drawn on `mspkSlider` panels, where it serves as `AccessibleName`). |
| `Tone` | `TModernBadgeTone` | `mbtNeutral` | Semantic status tone for `mspkIndicator`, `mspkProgressBar`, and `mspkProgressRing`. |
| `Value` | `Integer` | `0` | Current value (`0..Max`) for `mspkProgressBar`, `mspkProgressRing`, and `mspkSlider`. |
| `Width` | `Integer` | `100` | Logical width when `AutoSize = False` and `Spring = False`. |
| `OnChange` | `TNotifyEvent` | `nil` | Fired when the user changes an `mspkSlider` panel's `Value` (with `Sender = Panel`). |
| `OnClick` | `TNotifyEvent` | `nil` | Fired when the user clicks this panel (with `Sender = Panel`). |

### `TModernStatusPanels` (`TOwnedCollection`)

- `function Add: TModernStatusPanel;`
- `property Items[Index: Integer]: TModernStatusPanel read GetPanel; default;`

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Align` | `TAlign` | `alBottom` | Anchors the status bar along the bottom edge by default. |
| `BorderColor` | `TColor` | `clBtnShadow` | Top divider border color (`clNone` disables top border; themed bars use `EffectiveDividerColor` unless `clNone`). |
| `Color` | `TColor` | `clBtnFace` | Background fill color when `ThemeManager` is `nil`. |
| `Images` | `TCustomImageList` | `nil` | Image list supplying icons for `mspkText` panels. |
| `PanelPadding` | `Integer` | `8` | Logical horizontal padding inside each panel (clamped to `>= 0`). |
| `Panels` | `TModernStatusPanels` | *(empty)* | Collection of status bar panels. |
| `ParentColor` | `Boolean` | `False` | Independent surface color by default. |
| `SeparatorColor` | `TColor` | `clBtnShadow` | Vertical separator color between adjacent panels (`clNone` disables separators; themed bars use `EffectiveDividerColor` unless `clNone`). |
| `SimplePanel` | `Boolean` | `False` | Switches to single-region `SimpleText` display, hiding individual panels. |
| `SimpleText` | `string` | `''` | Text displayed when `SimplePanel = True`. |
| `SizeGrip` | `Boolean` | `False` | Draws a diagonal resize grip indicator in the bottom-right corner and reserves `16px` logical width for it. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager propagated to the bar and all embedded panel controls. |

Standard LCL properties also published: `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `Visible`.

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `PanelSurfaceColor` | `function PanelSurfaceColor(Visual: TControl = nil): TColor;` | Returns the resolved background surface color for the bar or for the panel owning `Visual`. |

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnPanelClick` | `TModernStatusPanelClickEvent` | Fired after `Panel.OnClick` when the user presses and releases the left mouse button on the same panel (not fired in `SimplePanel` mode). |
| `OnClick` / `OnDblClick` / `OnContextPopup` | Standard LCL | Standard click and context popup events. |
| `OnMouseDown` / `OnMouseEnter` / `OnMouseLeave` / `OnMouseMove` / `OnMouseUp` | Standard LCL | Standard pointer events. |
| `OnResize` / `OnChangeBounds` | Standard LCL | Standard bounds change events. |

## Usage Example

```pascal
uses
  ModernStatusBar, ModernBadge;

procedure TForm1.SetupStatusBar;
var
  P: TModernStatusPanel;
begin
  ModernStatusBar1.ThemeManager := ModernThemeManager1;
  ModernStatusBar1.SizeGrip := True;
  ModernStatusBar1.Panels.BeginUpdate;
  try
    ModernStatusBar1.Panels.Clear;

    P := ModernStatusBar1.Panels.Add;
    P.Kind := mspkIndicator;
    P.Tone := mbtSuccess;
    P.Text := 'Connected';
    P.AutoSize := True;

    P := ModernStatusBar1.Panels.Add;
    P.Text := 'Ready';
    P.Spring := True;
    P.MinWidth := 120;

    P := ModernStatusBar1.Panels.Add;
    P.Kind := mspkProgressBar;
    P.Max := 100;
    P.Value := 40;
    P.ContentWidth := 90;
    P.Width := 110;

    P := ModernStatusBar1.Panels.Add;
    P.Kind := mspkSlider;
    P.Max := 200;
    P.Value := 100;
    P.Step := 10;
    P.ShowSliderButtons := True;
    P.Hint := 'Zoom';
    P.Width := 130;
  finally
    ModernStatusBar1.Panels.EndUpdate;
  end;
end;
```

## Design-Time and Notes

- Embedded child controls (`TModernProgressBar`, `TModernProgressRing`, `TModernSlider`) are marked `csNoDesignSelectable` and excluded from `.lfm` child streaming via `GetChildren`; they are recreated dynamically from `Panels`.
- Embedded progress bars and rings intercept `CM_HITTEST` and return `0`, allowing mouse clicks and panel tooltips to pass through to `TModernStatusBar`.
- Changing or deleting an `mspkSlider` panel inside its own `OnChange` handler is safe: old visual controls are freed asynchronously via `Application.QueueAsyncCall`.
- Calls `RegisterClass(TModernStatusBar)` during unit initialization.

## See Also

- [TModernProgressBar](TModernProgressBar.md)
- [TModernProgressRing](TModernProgressRing.md)
- [TModernSlider](TModernSlider.md)
- [TModernBadge](TModernBadge.md)
- [ModernControls Component Index](README.md)
