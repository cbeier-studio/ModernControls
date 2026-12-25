# TModernMemo

A custom-painted, multi-line plain-text editor with word wrapping, themed embedded `TModernScrollBar` scrollbars, Unicode grapheme-aware navigation, undo/redo history, and optional auto-height sizing. Use `TModernMemo` as a modern, cross-widgetset replacement for `TMemo`.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernMemo` ([`ModernMemo.pas`](../ModernMemo.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | `TCustomControl` |
| **Theme support** | Yes (`ThemeManager` via `TModernControlTheme`; propagates `ThemeManager` to internal vertical and horizontal `TModernScrollBar` instances) |
| **HiDPI** | Scales `CornerRadius` and border stroke with `Scale96ToFont`, passes `GetCanvasScaleFactor` to rounded-rect painting, and relies on scaled font metrics for line height and scroll layout |

## Overview

- **Multi-line Unicode editing**: Uses `ModernEditUnicode` extended grapheme cluster boundaries (`ModernGraphemeBoundaries`) for caret movement and deletion, normalizing incoming CRLF/CR line endings to LF (`#10`) while keeping `Lines` and `Text` synchronized.
- **Word wrapping and themed scrollbars**: Supports `WordWrap` (default `True`) and configurable `ScrollBars` (`TScrollStyle`, default `ssAutoVertical`) backed by internal `TModernScrollBar` controls that automatically inherit `ThemeManager`.
- **Auto-height support**: Setting `AutoHeight = True` dynamically resizes the memo's height to fit its wrapped content, clamped between `MinLines` and `MaxLines` when non-zero.
- **Keyboard, mouse, and clipboard**: Supports multi-line selection (mouse drag and `Shift+Arrow`/`Home`/`End`/`PageUp`/`PageDown`), mouse wheel scrolling, `WantReturns`, `WantTabs`, `ReadOnly`, `MaxLength`, `Undo`/`Redo`, and clipboard cut/copy/paste.
- **Rounded themed frame**: Renders a customizable border (`BorderColor`, `FocusColor`, `RoundedCorners`, `CornerRadius`) and inner `Padding` (`TModernEditPadding`).

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying palette colors for the memo and its embedded scrollbars. |
| `Lines` | `TStrings` | *(empty)* | Line-by-line text collection synchronized with `Text` (uses `#10` line breaks). |
| `WordWrap` | `Boolean` | `True` | Wraps long lines to the available viewport width when `True`. |
| `ScrollBars` | `TScrollStyle` | `ssAutoVertical` | Controls vertical and horizontal `TModernScrollBar` visibility (`ssNone`, `ssHorizontal`, `ssVertical`, `ssBoth`, `ssAutoHorizontal`, `ssAutoVertical`, `ssAutoBoth`). |
| `AutoHeight` | `Boolean` | `False` | Automatically adjusts control height to fit visible wrapped lines. |
| `MinLines` | `Integer` | `0` | Minimum line count used by `AutoHeight` (`0` = no explicit minimum). |
| `MaxLines` | `Integer` | `0` | Maximum line count used by `AutoHeight` (`0` = no explicit maximum). |
| `ReadOnly` | `Boolean` | `False` | Prevents text modifications while still allowing selection and copying. |
| `WantReturns` | `Boolean` | `True` | Captures `Enter` to insert a newline instead of triggering a dialog default button. |
| `WantTabs` | `Boolean` | `False` | Captures `Tab` to insert a tab character instead of moving focus. |
| `MaxLength` | `Integer` | `0` | Maximum text length (`0` = unlimited). |
| `Padding` | `TModernEditPadding` | `6, 4, 6, 4` | Inner spacing between the frame border and text area. |
| `RoundedCorners` | `Boolean` | `True` | Draws the control border with rounded corners. |
| `CornerRadius` | `Integer` | `4` | Logical corner radius (in 96 DPI pixels) when `RoundedCorners = True`. |
| `BorderColor` | `TColor` | `clBtnShadow` | Border color when unfocused and unthemed. |
| `FocusColor` | `TColor` | `clHighlight` | Border color when focused and unthemed. |
| `SelectionColor` | `TColor` | `clHighlight` | Background color of selected text when unthemed. |
| `SelectionTextColor` | `TColor` | `clHighlightText` | Foreground color of selected text when unthemed. |
| `Color` | `TColor` | `clWindow` | Background color when unthemed. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via Tab navigation. |

Standard LCL properties are also published: `AccessibleName`, `AccessibleDescription`, `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `ParentFont`, `PopupMenu`, `TabOrder`, and `Visible`. Initial bounds default to `240 × 64`, `Cursor` to `crIBeam`, and `AccessibleRole` to `larTextEditorMultiline`.

## Public Properties and Methods

- `property Text: TCaption` — Full multi-line text content (normalized to LF `#10`).
- `property CaretPos: TPoint` — Zero-based Unicode code point column (`X`) and logical line (`Y`) at the active end of the selection. Assigning clears the selection and reveals the new position. Negative coordinates are treated as zero, columns stop at the end of their line, and lines beyond the text move to the document end. Positions inside a grapheme snap to its start. Visual wrapping does not affect these coordinates.
- `procedure ScrollToEnd` — Moves the caret to the end of the text and scrolls it into view, including in read-only memos. Call it after appending log lines.
- `property SelStart: Integer` — Selection start offset in UTF-8 code points.
- `property SelLength: Integer` — Selection length in UTF-8 code points.
- `property SelText: string` — Gets or replaces the selected text range.
- `procedure SelectAll` — Selects all text in the memo.
- `procedure CopyToClipboard` / `procedure CutToClipboard` / `procedure PasteFromClipboard` — Clipboard operations.
- `procedure Undo` / `procedure Redo` / `procedure ClearUndo` — Undo/redo stack navigation and clearing.
- `procedure EditingDone` — Runs LCL editing-done handling.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired whenever the memo text changes (outside of component loading). |

Standard LCL events are also published: `OnChangeBounds`, `OnClick`, `OnContextPopup`, `OnDblClick`, `OnEditingDone`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnMouseDown`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseMove`, `OnMouseUp`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnResize`, and `OnUTF8KeyPress`.

## Usage Example

```pascal
var
  NotesMemo: TModernMemo;
begin
  NotesMemo := TModernMemo.Create(Self);
  NotesMemo.Parent := Self;
  NotesMemo.ThemeManager := ModernThemeManager1;
  NotesMemo.WordWrap := True;
  NotesMemo.AutoHeight := True;
  NotesMemo.MinLines := 3;
  NotesMemo.MaxLines := 10;
  NotesMemo.Lines.Add('First line');
  NotesMemo.Lines.Add('Second line');
  NotesMemo.ScrollToEnd;
end;
```

## Design-Time and Notes

- **Internal scrollbars**: Both `TModernScrollBar` children are marked `csNoDesignVisible` and omitted from `GetChildren`, so they never clutter `.lfm` files.
- **Cocoa note**: On `LCLCocoa`, hiding an embedded scrollbar schedules an async repaint (`RepaintAfterScrollBarHide`) to avoid stale scrollbar pixels; pending async calls are cleaned up in `Destroy`.

## See Also

- [TModernEdit](TModernEdit.md)
- [TModernParchmentEdit](TModernParchmentEdit.md)
- [ModernControls Component Index](README.md)
