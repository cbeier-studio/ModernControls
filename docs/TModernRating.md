# TModernRating

Interactive rating control that renders antialiased star, heart, or circle symbols with whole- or half-step precision, live hover preview, drag scrubbing, keyboard input, and full HiDPI support. Use it for user ratings, feedback scores, or read-only score displays.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernRating` ([`ModernRating.pas`](../ModernRating.pas)) |
| **Palette** | `ModernControls Choices` |
| **Inherits from** | `TCustomControl` → `TWinControl` → `TControl` → `TLCLComponent` → `TComponent` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales symbol size, spacing, border width, and focus padding via `Scale96ToForm`; rasterizes symbols using signed-distance-field (SDF) antialiasing at `Round(SymbolSize * EffectiveCanvasScale)` device pixels. |

## Overview

- Renders `3` to `5` symbols (`Max`) in three geometric shapes: five-pointed star (`mrsStar`), symmetric heart (`mrsHeart`), or circle (`mrsCircle`).
- Supports whole-unit (`1.0`) or half-unit (`0.5`, via `AllowHalf`) ratings, including smooth split rendering of half-filled symbols that respects right-to-left layout (`UseRightToLeftAlignment`).
- Supports live hover preview (`HoverValue`), click selection, click-and-drag scrubbing across symbols, and click-again clearing to `0.0` when `AllowClear` is `True`.
- Full keyboard support: `Right`/`Up` increment by step, `Left`/`Down` decrement (mirrored in RTL), `Home` jumps to minimum (`0` if `AllowClear`, else step), `End` jumps to `Max`, `0`/`Numpad 0`/`Backspace`/`Delete` clear to `0.0` (when `AllowClear` is `True`), and digits `1`–`5` (main or numpad) jump directly to that score (if `<= Max`).
- Automatically scales symbols down proportionally if the control bounds are smaller than the ideal strip width or height.
- Supports `ReadOnly` mode for displaying scores without hover previews or user edits, and `BeginUpdate`/`EndUpdate` for batching metric updates.
- Sets `AccessibleRole := larTrackBar`.

## Types and Enumerations

```pascal
const
  ModernRatingMinCount = 3;
  ModernRatingMaxCount = 5;
  ModernRatingDefaultActiveColor = TColor($0095FF); // Warm amber RGB(255, 149, 0)

type
  TModernRatingSymbol = (mrsStar, mrsHeart, mrsCircle);
```

- `mrsStar`: Five-pointed symmetric star (default).
- `mrsHeart`: Symmetric cubic-Bezier heart shape.
- `mrsCircle`: Filled circle dot.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Symbol` | `TModernRatingSymbol` | `mrsStar` | Shape rendered for each rating slot. |
| `Max` | `Integer` | `5` (`ModernRatingMaxCount`) | Number of rating symbols, clamped to `3..5`. |
| `Value` | `Double` | `0.0` | Current rating (`0.0..Max`), snapped to `0.5` steps if `AllowHalf` is `True` or `1.0` steps otherwise. Stored only when non-zero. |
| `AllowHalf` | `Boolean` | `False` | Enables half-symbol (`0.5`) precision for rendering, pointer hit-testing, dragging, and keyboard stepping. |
| `AllowClear` | `Boolean` | `True` | Allows resetting `Value` to `0.0` by clicking the current rating again (without dragging) or pressing `0`/`Backspace`/`Delete`. |
| `ReadOnly` | `Boolean` | `False` | Prevents user edits and disables hover preview while keeping the control enabled and visually active. |
| `SymbolSize` | `Integer` | `24` | Logical pixel width and height of each symbol at 96 DPI, clamped to `8..128`. |
| `SymbolSpacing` | `Integer` | `4` | Logical pixel gap between adjacent symbols at 96 DPI, clamped to `0..64`. |
| `ActiveColor` | `TColor` | `ModernRatingDefaultActiveColor` (`$0095FF`) | Fill color for active symbols. Set to `clDefault` to follow `ThemeManager`'s `EffectiveAccentColor` (or fall back to amber). |
| `InactiveColor` | `TColor` | `clDefault` | Fill color for unfilled symbols. When `clDefault`, blends the active color subtly into the parent surface color. |
| `HoverColor` | `TColor` | `clDefault` | Fill color while previewing a hover/drag value. When `clDefault`, uses the effective active color. |
| `BorderColor` | `TColor` | `clNone` | Optional outline color drawn around each symbol (`clNone` disables the border). |
| `BorderWidth` | `Integer` | `1` | Logical outline width when `BorderColor <> clNone`, clamped to `1..8`. |
| `DisabledColor` | `TColor` | `clDefault` | Symbol color when disabled. When `clDefault`, uses theme `MutedTextColor` or `clGrayText`. |
| `ShowFocus` | `Boolean` | `True` | Draws a rounded focus rectangle around the symbol strip when focused and enabled. |
| `FocusColor` | `TColor` | `clDefault` | Focus outline color. When `clDefault`, uses theme `FocusColor` or `clHighlight`. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Optional theme manager binding for accent, disabled, and focus colors. |
| `AutoSize` | `Boolean` | `False` | Sizes the control to fit all symbols, spacing, and focus padding. |
| `Color` | `TColor` | `clDefault` | Background fill color when `ParentColor` is `False` (use `clNone` to skip background fill). |
| `ParentColor` | `Boolean` | `True` | Inherits the parent background or custom `TModernPanel` surface color. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via `Tab`. |

Also publishes standard LCL properties: `Align`, `Anchors`, `BiDiMode`, `ParentBiDiMode`, `BorderSpacing`, `Constraints`, `Enabled`, `Hint`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `TabOrder`, `Visible`.

## Public Properties and Methods

- `constructor Create(AOwner: TComponent); override;` — Initializes the rating with 5 stars (`ModernRatingMaxCount`), `Value := 0.0`, `SymbolSize := 24`, `SymbolSpacing := 4`, and default warm-amber active color.
- `procedure BeginUpdate;` / `procedure EndUpdate;` — Defers preferred-size recalculation, auto-sizing, and invalidation while changing multiple layout metrics (`Max`, `SymbolSize`, `SymbolSpacing`).
- `procedure DrawRating(ACanvas: TCanvas; const ABounds: TRect; AValue: Double; ASurface: TColor; APPI: Integer; ACanvasScale: Double; AEnabled: Boolean; AInteractive: Boolean = False);` — Renders the rating strip onto an arbitrary `ACanvas` inside `ABounds` using the control's symbol, count, half-step, color, and theme configuration. Passing `APPI = 0` uses `Scale96ToForm`, while `APPI > 0` scales metrics for that target PPI; set `AInteractive := True` to include live hover preview and focus ring rendering.
- `function RatingAt(X, Y: Integer): Double;` — Hit-tests client coordinates `(X, Y)` and returns the corresponding rating value (`0.5..Max` or `1.0..Max`), or `-1.0` if outside all symbol bounds.
- `function SymbolRect(Index: Integer): TRect;` — Returns the client-coordinate bounding rectangle for the 0-based symbol `Index`, or an empty rect if out of range.
- `property HoverValue: Double read FHoverValue;` — Current live hover or drag preview rating (`-1.0` when not hovering).
- `property ShowFocusBorder: Boolean read FShowFocus write SetShowFocus;` — Public alias for `ShowFocus`.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired whenever `Value` changes at runtime (by user interaction or code). |

Also publishes standard LCL events: `OnClick`, `OnDblClick`, `OnContextPopup`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnUTF8KeyPress`, `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnResize`, `OnChangeBounds`.

## Usage Example

```pascal
uses
  ModernRating;

procedure TForm1.CreateRating;
var
  Rating: TModernRating;
begin
  Rating := TModernRating.Create(Self);
  Rating.Parent := Self;
  Rating.BeginUpdate;
  try
    Rating.Left := 16;
    Rating.Top := 16;
    Rating.Symbol := mrsStar;
    Rating.Max := 5;
    Rating.AllowHalf := True;
    Rating.AllowClear := True;
    Rating.SymbolSize := 28;
    Rating.Value := 3.5;
    Rating.AutoSize := True;
    Rating.ThemeManager := ModernThemeManager1;
  finally
    Rating.EndUpdate;
  end;
  Rating.OnChange := @RatingChanged;
end;
```

## Design-Time and Notes

- For backward compatibility with older `.lfm` files, `DefineProperties` reads the legacy `ShowFocusBorder` boolean property into `ShowFocus`.
- By default, `ActiveColor` is warm amber (`$0095FF`) even when a `ThemeManager` is attached. Set `ActiveColor := clDefault` if you want the active symbols to follow the theme's `EffectiveAccentColor`.
- Changing `Max` or `AllowHalf` automatically re-normalizes `Value` (clamping to `Max` or rounding to whole steps when `AllowHalf` is turned off).
- Exposes a protected virtual `AcceptValueChange: Boolean` hook (used by data-aware descendants such as `TModernDBRating`) and reusable `DrawRating` rendering for custom-drawn hosts.

## See Also

- [TModernSlider](TModernSlider.md)
- [TModernSwitch](TModernSwitch.md)
- [ModernControls Component Index](README.md)
