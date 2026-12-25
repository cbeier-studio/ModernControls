# TModernParchmentEdit

A custom-painted WYSIWYG rich-text editor backed by the Parchment (Quill Delta) document model, inspired by Flutter's Fleather. Use `TModernParchmentEdit` when you need structured rich text (headings, lists, checklists, quotes, code blocks, inline formatting, links, horizontal rules, and images) with portable JSON Delta interchange and HTML export.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernParchmentEdit` ([`ModernParchmentEdit.pas`](../ModernParchmentEdit.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | `TCustomControl` |
| **Theme support** | Yes (`ThemeManager` via `TModernControlTheme`; propagates `ThemeManager` to its embedded vertical `TModernScrollBar`) |
| **HiDPI** | Scales margins, indentation, line spacing, checkbox markers, embed placeholders, corner radius, and scrollbar metrics with `Scale96ToFont`; overrides `ChangeScale` to invalidate cached glyph widths and rebuild layout |

## Overview

- **Parchment / Quill Delta document model**: Backed by `TParchDocument` ([`ModernParchmentDocument.pas`](../ModernParchmentDocument.pas)) and `TDelta` ([`ModernParchmentDelta.pas`](../ModernParchmentDelta.pas)). Documents serialize directly to and from Fleather/Parchment-compatible Delta JSON (`AsJSON`, `LoadFromFile`, `SaveToFile`) and export to HTML (`ExportHTML`) or plain text (`PlainText`) via [`ModernParchmentCodec.pas`](../ModernParchmentCodec.pas).
- **Rich inline formatting**: Supports bold (`'b'`), italic (`'i'`), underline (`'u'`), strikeout (`'s'`), inline code (`'c'`), hyperlinks (`'a'`), foreground color (`'fg'`), and background highlight color (`'bg'`), plus `ClearFormatting`.
- **Rich block formatting and embeds**: Supports headings levels `1..6`, unordered lists (`'ul'`), ordered lists (`'ol'`), interactive checklists (`'cl'` — clicking the checkbox toggles checked state), block quotes (`'quote'`), fenced code blocks (`'code'`), paragraph alignment (`'left'`, `'center'`, `'right'`, `'justify'`), multi-level indentation (`ChangeIndent`), horizontal rules (`InsertHorizontalRule`), and embedded images (`InsertImage`, resolved via `ImageBasePath`).
- **Rich clipboard and undo/redo**: Registers clipboard format `'application/x-parchment-delta'` to preserve rich formatting on cut/copy/paste while interoperating cleanly with plain-text applications; tracks up to 300 undo/redo steps inside `TParchDocument`.
- **Keyboard shortcuts**: Supports `Ctrl`/`Cmd` + `B` (bold), `I` (italic), `U` (underline), `K` (insert/edit link prompt), `A` (select all), `C`/`X`/`V` (copy/cut/paste), `Z`/`Shift+Z`/`Y` (undo/redo), plus `Tab`/`Shift+Tab` (indent/outdent inside blocks or insert 4 spaces when `WantTabs = True`).
- **Toolbar integration**: Exposes live selection formatting queries (`CurrentHeading`, `CurrentBlock`, `CurrentAlignment`, `CurrentIndent`, `CurrentLink`, `IsInlineActive`) and a multi-listener mechanism (`AttachListener`/`DetachListener`) designed for `TModernParchmentToolbar`.

## Types and Enumerations

- `TParchLinkEvent = procedure(Sender: TObject; const URL: string; var Handled: Boolean) of object` — Callback signature for `OnLinkClick`.
- `TRunStyle` — Record describing resolved inline run formatting (`Bold`, `Italic`, `Underline`, `Strike`, `Code`, `Link`, `Fg`, `Bg`).
- `TParchDocument` (from `ModernParchmentDocument`) — Underlying Delta-based document model with undo/redo history and `Text`/`Delta` accessors.

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying palette colors to the editor and its vertical `TModernScrollBar`. |
| `AccessibleRole` | `TLazAccessibilityRole` | `larTextEditorMultiline` | Accessibility role exposed to assistive technologies. |
| `Color` | `TColor` | `clWindow` | Document surface background color when unthemed. |
| `ReadOnly` | `Boolean` | `False` | Prevents editing while allowing navigation, selection, copying, and link clicks. |
| `WantTabs` | `Boolean` | `True` | Captures `Tab`/`Shift+Tab` to indent/outdent blocks or insert 4 spaces. |
| `PageMargin` | `Integer` | `12` | Logical inner margin (in 96 DPI pixels) around document content. |
| `CodeFontName` | `string` | `'Consolas'` (Windows), `'Menlo'` (macOS), `'Monospace'` (other) | Monospace font family used for inline code and code blocks. |
| `ImageBasePath` | `string` | `''` | Base directory used to resolve relative image embed paths. |
| `RoundedCorners` | `Boolean` | `True` | Draws the control border with rounded corners. |
| `CornerRadius` | `Integer` | `4` | Logical corner radius (in 96 DPI pixels) when `RoundedCorners = True`. |
| `BorderColor` | `TColor` | `clBtnShadow` | Border color when unfocused and unthemed. |
| `FocusColor` | `TColor` | `clHighlight` | Border color when focused and unthemed. |
| `LinkColor` | `TColor` | `clBlue` | Hyperlink text color when unthemed. |
| `CodeBackground` | `TColor` | `$00EEEEEE` | Background fill color for inline code and code blocks when unthemed. |
| `SelectionColor` | `TColor` | `$00F5D9B8` | Selection highlight color when unthemed. |
| `QuoteColor` | `TColor` | `clSilver` | Accent bar color for block quotes when unthemed. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via Tab navigation. |

Standard LCL properties are also published: `AccessibleName`, `AccessibleDescription`, `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `Font` (initial `Font.Size = 11`), `PopupMenu`, `TabOrder`, and `Visible`. Default initial size is `480 × 320` and `Cursor` defaults to `crIBeam`.

## Public Properties and Methods

### Content and Serialization
- `procedure Clear` — Resets the document to an empty paragraph.
- `procedure LoadFromFile(const FileName: string)` / `procedure SaveToFile(const FileName: string)` — Reads or writes Parchment Delta JSON files.
- `function ExportHTML: string` — Exports the document to HTML via `DocumentToHTML`.
- `property AsJSON: string` — Gets or sets the document as a Parchment/Quill Delta JSON array string (e.g., `[{"insert":"Hello\n"}]`).
- `property PlainText: string` *(read-only)* — Returns the plain UTF-8 text of the document.
- `property Document: TParchDocument` *(read-only)* — Direct access to the underlying document model.

### Selection and Navigation
- `procedure SetSel(AAnchor, ACaret: Integer)` — Sets selection anchor and caret in UTF-16 code-unit offsets (matching Quill/Dart).
- `function HasSelection: Boolean` — Returns `True` when `SelLength > 0`.
- `procedure SelectAll` — Selects the entire document.
- `procedure ScrollToCaret` — Scrolls vertically to keep the caret visible.
- `property SelStart: Integer` / `property SelLength: Integer` — Selection start and length in UTF-16 code units.

### Editing and Clipboard
- `procedure InsertText(const S: UnicodeString)` — Replaces the current selection with `S` using active typing attributes.
- `procedure DeleteSelection` — Deletes the selected range.
- `procedure Undo` / `procedure Redo` / `function CanUndo: Boolean` / `function CanRedo: Boolean` — History operations.
- `procedure CutToClipboard` / `procedure CopyToClipboard` / `procedure PasteFromClipboard` — Rich Delta + plain-text clipboard operations.

### Inline and Block Formatting
- `procedure ToggleInline(const Key: string)` — Toggles `'b'`, `'i'`, `'u'`, `'s'`, or `'c'` on the selection or typing state.
- `function IsInlineActive(const Key: string): Boolean` — Queries whether an inline format key is active at the caret/selection.
- `procedure SetLink(const URL: string)` — Applies a link URL to the selection (`''` removes the link).
- `procedure SetForeColor(C: TColor)` / `procedure SetBackColor(C: TColor)` — Sets inline foreground/background color (`clNone` clears it).
- `procedure ClearFormatting` — Clears inline formatting on the selection.
- `procedure SetHeading(Level: Integer); overload` / `procedure SetHeading(Level: Integer; ToggleIfActive: Boolean); overload` — Sets heading level `1..6` (`0` clears heading).
- `procedure SetBlock(const Block: string)` — Toggles or sets line block type (`'ul'`, `'ol'`, `'cl'`, `'quote'`, `'code'`, or `''`).
- `procedure SetAlignment(const AAlign: string)` — Sets line alignment (`'left'`, `'center'`, `'right'`, `'justify'`).
- `procedure ChangeIndent(Delta: Integer)` — Increases or decreases block indentation level.
- `procedure InsertHorizontalRule` — Inserts a horizontal rule embed block (`{"_type":"hr","_inline":false}`).
- `procedure InsertImage(const Source: string)` — Inserts an image embed block referencing `Source`.

### Current State and Toolbar Listeners
- `property CurrentHeading: Integer` *(read-only)* — Heading level (`0..6`) at the caret.
- `property CurrentBlock: string` *(read-only)* — Active block key (`'ul'`, `'ol'`, `'cl'`, `'quote'`, `'code'`, or `''`).
- `property CurrentAlignment: string` *(read-only)* — Active paragraph alignment.
- `property CurrentIndent: Integer` *(read-only)* — Current indentation level.
- `property CurrentLink: string` *(read-only)* — Link URL at the caret, or `''`.
- `procedure AttachListener(AListener: TNotifyEvent)` / `procedure DetachListener(AListener: TNotifyEvent)` — Registers or unregisters state-change observers (such as `TModernParchmentToolbar`).

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired when the document content or formatting changes. |
| `OnSelectionChange` | `TNotifyEvent` | Fired when the caret position, selection range, or active typing attributes change. |
| `OnLinkClick` | `TParchLinkEvent` | Fired when the user clicks a hyperlink; set `Handled := True` to suppress default handling. |

Standard LCL events are also published: `OnChangeBounds`, `OnClick`, `OnContextPopup`, `OnDblClick`, `OnEditingDone`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnMouseDown`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseMove`, `OnMouseUp`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnResize`, and `OnUTF8KeyPress`.

## Usage Example

```pascal
var
  RichEdit: TModernParchmentEdit;
begin
  RichEdit := TModernParchmentEdit.Create(Self);
  RichEdit.Parent := Self;
  RichEdit.Align := alClient;
  RichEdit.ThemeManager := ModernThemeManager1;
  RichEdit.AsJSON :=
    '[{"insert":"Release Notes"},{"insert":"\n","attributes":{"heading":1}},' +
    '{"insert":"Supports "},{"insert":"Parchment Delta","attributes":{"b":true}},' +
    '{"insert":" JSON.\n"}]';

  MemoHtml.Text := RichEdit.ExportHTML;
end;
```

## Design-Time and Notes

- **Delta indexing**: Unlike `TModernEdit` (UTF-8 code points), `TModernParchmentEdit` measures `SelStart`, `SelLength`, and `Document` offsets in UTF-16 code units (`UnicodeString`), matching Quill/Dart/Fleather Delta specifications, with each block embed occupying 1 unit (`#$FFFC`).
- **Companion toolbar**: Pair `TModernParchmentEdit` with `TModernParchmentToolbar` (from the `ModernControls Bars` palette) for ready-made formatting controls wired via `AttachListener`.
- **Internal scrollbar**: The vertical `TModernScrollBar` is marked `csNoDesignVisible` and excluded from `GetChildren`.

## See Also

- [TModernMemo](TModernMemo.md)
- [TModernEdit](TModernEdit.md)
- [ModernControls Component Index](README.md)
