# TModernParchmentToolbar

A ready-made rich-text formatting toolbar designed to pair with `TModernParchmentEdit`, featuring built-in anti-aliased vector glyphs, optional custom image lists, paragraph style selector, foreground/background color pickers, configurable command groups, and horizontal scrolling or multi-row wrapping overflow modes.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernParchmentToolbar` ([`ModernParchmentToolbar.pas`](../ModernParchmentToolbar.pas)) |
| **Palette** | `ModernControls Bars` |
| **Inherits from** | [`TModernPanel`](TModernPanel.md) -> `TCustomPanel` -> `TCustomControl` -> `TWinControl` -> `TControl` -> `TComponent` -> `TPersistent` -> `TObject` |
| **Theme support** | `Yes (ThemeManager)` |
| **HiDPI** | Scales button dimensions (`28px`), divider dimensions (`8 x 22px`), combo/color widths (`110px` / `55px`), margins, and horizontal wheel scroll step via `Scale96ToFont` and `ChangeScale`; rasterizes built-in 16x16 vector command glyphs with 4x4 super-sampling at `GetCanvasScaleFactor`. |

## Overview

- Binds directly to a `TModernParchmentEdit` via `Editor`, subscribing as a state listener so toggle buttons (`Bold`, `Italic`, `Underline`, `Strikeout`, `InlineCode`, lists, blocks, alignment, `Link`), the paragraph heading selector (`Normal`, `Header 1`..`Header 6`), and `Undo`/`Redo` enabled states stay synchronized with the editor's caret/selection and `ReadOnly` state.
- Built-in controls include flat toggle/action buttons (`TModernButton`), vertical separators (`TModernDivider`), foreground and background `TModernColorButton` pickers (sharing `TokenShape`, `ColorDialog`, and `ShowAddColorButton`, with `ShowSwatchBorder = True` on both), and a `TModernComboBox` for paragraph heading levels.
- Supports toggling command groups on or off via the `ShowButtons` set (`TParchmentToolbarButtons`); unnecessary separators adjacent to hidden groups are automatically collapsed.
- Supports two overflow behaviors via `OverflowMode`:
  - `ptomHorizontalScroll` (default): keeps commands on a single row and scrolls horizontally via vertical or horizontal mouse wheel (`DoMouseWheel` / `DoMouseWheelHorz`).
  - `ptomWrap`: wraps commands onto multiple rows and automatically adjusts the toolbar's `Height`.
- Supports custom icons through `Images` and `ImagesWidth` using a fixed `0..24` command index mapping (falling back to `'B'`/`'I'`/`'U'`/`'S'` text captions and crisp built-in vector glyphs whenever `Images` is `nil` or lacks an index).
- Automatically propagates `ThemeManager` to every internal button, color picker, combo box, and divider.

## Types and Enumerations

```pascal
type
  TParchCmd = (
    pcBold, pcItalic, pcUnderline, pcStrike, pcCode, pcSep1,
    pcH1, pcH2, pcH3, pcSep2,
    pcUL, pcOL, pcCL, pcQuote, pcCodeBlock, pcSep3,
    pcLeft, pcCenter, pcRight, pcJustify, pcOutdent, pcIndent, pcSep4,
    pcLink, pcForeColor, pcHR, pcImage, pcClear, pcSep5, pcUndo, pcRedo,
    pcBackColor, pcStyle, pcSep6, pcSep7, pcSep8
  );

  TModernParchmentToolbarOverflowMode = (ptomHorizontalScroll, ptomWrap);

  TParchmentToolbarButton = (
    Bold, Italic, Underline, Strikeout, InlineCode,
    ForegroundColor, BackgroundColor, Alignment, Indentation, Style,
    NumberedList, BulletList, CheckList, CodeBlock, QuoteBlock,
    AddLink, AddDivider, AddImage, ClearFormatting, UndoRedo
  );

  TParchmentToolbarButtons = set of TParchmentToolbarButton;

const
  AllParchmentToolbarButtons = [Low(TParchmentToolbarButton)..High(TParchmentToolbarButton)];
```

`TokenShape` uses `TModernColorTokenShape` from `ModernColorGrid` (`mctsSquare`, `mctsRoundedSquare`, `mctsCircle`).

## Published Properties

Inherits surface, border, shadow, decoration, corner, and `ThemeManager` properties from [`TModernPanel`](TModernPanel.md). Newly introduced, re-published, or default-overridden properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Align` | `TAlign` | `alTop` | Overrides default alignment to dock at the top of the editor container. |
| `BevelOuter` | `TBevelCut` | `bvNone` | Overrides default outer bevel to flat (`bvNone`). |
| `ColorDialog` | `TColorDialog` | `nil` | Optional custom color dialog forwarded to both the foreground and background `TModernColorButton` pickers. |
| `CornerRadius` | `Integer` | `6` | Overrides `TModernPanel.CornerRadius` default to `6`. |
| `Editor` | `TModernParchmentEdit` | `nil` | Target rich-text editor controlled and observed by this toolbar. All commands are disabled when `nil` or `Editor.ReadOnly = True`. |
| `Images` | `TCustomImageList` | `nil` | Optional custom image list supplying icons for command buttons by fixed index (`0..24`, see table below). |
| `ImagesWidth` | `Integer` | `0` | Logical icon width passed to buttons (`0` uses the image list's native width; clamped to `>= 0`). |
| `OverflowMode` | `TModernParchmentToolbarOverflowMode` | `ptomHorizontalScroll` | Chooses single-row wheel-scrollable layout (`ptomHorizontalScroll`) or automatic multi-row wrapping (`ptomWrap`). |
| `ShowAddColorButton` | `Boolean` | `True` | Shows or hides the custom color `"+"` button in both the foreground and background color picker popups. |
| `ShowButtons` | `TParchmentToolbarButtons` | `AllParchmentToolbarButtons` | Set of command groups visible on the toolbar. |
| `TokenShape` | `TModernColorTokenShape` | `mctsRoundedSquare` | Swatch shape (`mctsSquare`, `mctsRoundedSquare`, or `mctsCircle`) applied to both foreground and background color pickers (`SwatchShape`). |

Also re-published from `TModernPanel` / `TCustomPanel`: `Anchors`, `Color`, `Enabled`, `Visible` (in addition to inherited `ThemeManager`, `ShowBorder`, `BorderColor`, `RoundedCorners`, `Corners`, `Shadow`, `Tone`, etc.).

### `Images` Index Table (`0..24`)

When `Images` is assigned, indices follow the toolbar's visual command order (`CommandOrder`), skipping separators. Indices `5`, `6`, and `13` are reserved slots occupied by the color pickers and paragraph style combo box (which do not draw from `Images`), so subsequent buttons still expect their exact indices:

| Index | Command (`TParchCmd`) | `ShowButtons` Flag | Control / Fallback |
| --- | --- | --- | --- |
| `0` | `pcBold` | `Bold` | Button (`'B'` caption fallback) |
| `1` | `pcItalic` | `Italic` | Button (`'I'` caption fallback) |
| `2` | `pcUnderline` | `Underline` | Button (`'U'` caption fallback) |
| `3` | `pcStrike` | `Strikeout` | Button (`'S'` caption fallback) |
| `4` | `pcCode` | `InlineCode` | Button (built-in vector glyph) |
| `5` | `pcForeColor` | `ForegroundColor` | `TModernColorButton` *(reserved index)* |
| `6` | `pcBackColor` | `BackgroundColor` | `TModernColorButton` *(reserved index)* |
| `7` | `pcLeft` | `Alignment` | Button (built-in vector glyph) |
| `8` | `pcCenter` | `Alignment` | Button (built-in vector glyph) |
| `9` | `pcRight` | `Alignment` | Button (built-in vector glyph) |
| `10` | `pcJustify` | `Alignment` | Button (built-in vector glyph) |
| `11` | `pcOutdent` | `Indentation` | Button (built-in vector glyph) |
| `12` | `pcIndent` | `Indentation` | Button (built-in vector glyph) |
| `13` | `pcStyle` | `Style` | `TModernComboBox` *(reserved index)* |
| `14` | `pcOL` | `NumberedList` | Button (built-in vector glyph) |
| `15` | `pcUL` | `BulletList` | Button (built-in vector glyph) |
| `16` | `pcCL` | `CheckList` | Button (built-in vector glyph) |
| `17` | `pcCodeBlock` | `CodeBlock` | Button (built-in vector glyph) |
| `18` | `pcQuote` | `QuoteBlock` | Button (built-in vector glyph) |
| `19` | `pcLink` | `AddLink` | Button (built-in vector glyph) |
| `20` | `pcHR` | `AddDivider` | Button (built-in vector glyph) |
| `21` | `pcImage` | `AddImage` | Button (built-in vector glyph) |
| `22` | `pcClear` | `ClearFormatting` | Button (built-in vector glyph) |
| `23` | `pcUndo` | `UndoRedo` | Button (built-in vector glyph) |
| `24` | `pcRedo` | `UndoRedo` | Button (built-in vector glyph) |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` / `Destroy` | `constructor Create(AOwner: TComponent); override; destructor Destroy; override;` | Builds all internal command buttons, dividers, color pickers, heading combo box, and image `TOpenDialog`; detaches editor listener on destruction. |

## Events

Inherits standard LCL and `TModernPanel` events (such as `OnClick`, `OnResize`, `OnChangeBounds`, `OnMouseDown`, `OnMouseMove`, `OnMouseUp`, `OnMouseWheel`). Toolbar command actions are routed directly to `Editor` without requiring manual click handlers.

## Usage Example

```pascal
uses
  ModernParchmentToolbar, ModernColorGrid;

procedure TForm1.SetupEditorToolbar;
begin
  ModernParchmentToolbar1.ThemeManager := ModernThemeManager1;
  ModernParchmentToolbar1.Editor := ModernParchmentEdit1;
  ModernParchmentToolbar1.OverflowMode := ptomWrap;
  ModernParchmentToolbar1.TokenShape := mctsCircle;
  ModernParchmentToolbar1.ColorDialog := ColorDialog1;
  ModernParchmentToolbar1.ShowButtons :=
    AllParchmentToolbarButtons - [AddImage, CodeBlock];
end;
```

## Design-Time and Notes

- Internal buttons, dividers, color pickers, and the heading combo box are marked `csNoDesignSelectable` and excluded from `.lfm` streaming via `GetChildren` so only the toolbar itself is serialized.
- `Insert image` (`pcImage`) uses an internal `TOpenDialog` filtered to `*.png;*.jpg;*.jpeg;*.bmp;*.gif`, and `Insert/remove link` (`pcLink`) prompts with LCL's `InputQuery` (clearing the link when an empty URL is confirmed).
- Calls `RegisterClass(TModernParchmentToolbar)` during unit initialization.

## See Also

- [TModernParchmentEdit](TModernParchmentEdit.md)
- [TModernPanel](TModernPanel.md)
- [TModernColorButton](TModernColorButton.md)
- [TModernComboBox](TModernComboBox.md)
- [TModernDivider](TModernDivider.md)
- [ModernControls Component Index](README.md)
