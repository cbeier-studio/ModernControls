# TModernEdit

A fully custom-painted, single-line text editor with theme integration, leading icon/glyph support, prefix/suffix captions, embedded field and validation labels, undo/redo history, and Unicode extended grapheme navigation. Use `TModernEdit` as a modern, cross-widgetset replacement for `TEdit` and as the base class for specialized `ModernControls` editors.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernEdit` ([`ModernEdit.pas`](../ModernEdit.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | `TCustomControl` (implements `IFPObserver`) |
| **Theme support** | Yes (`ThemeManager`); propagates theme changes to `EditLabel`, `MessageLabel`, and embedded `TModernButton` children |
| **HiDPI** | Scales logical metrics via `Scale96ToForm`, scales `Padding` and `Border.Width` in `ChangeScale`, draws leading `Images` at scaled resolution, and accounts for canvas scale when painting the field frame |

The configured width follows DPI scaling when a label is positioned to the left, including with AutoSize enabled.

## Overview

- **Custom-painted field frame**: Renders crisp rounded or square borders with distinct state styling (`Appearance.Hover`, `Appearance.ReadOnly`, `Appearance.Disabled`), focus highlight (`FocusColor`), and invalid state highlight (`InvalidColor`).
- **Unicode-aware editing**: Selection offsets (`SelStart`, `SelLength`) count UTF-8 code points, while caret movement and deletion honor extended grapheme cluster boundaries (Unicode 17 UAX #29 rev. 47) implemented in [`ModernEditUnicode.pas`](../ModernEditUnicode.pas).
- **Rich adornments**: Supports a leading image from `Images`/`ImageIndex` or a standalone `Glyph`, inline `PrefixCaption` and `SuffixCaption` text with optional custom `CaptionFont`, placeholder text (`TextHint` / `TextHintColor`), and built-in `EditLabel` and `MessageLabel` subcomponents.
- **Masking, casing, and filtering**: Supports `EchoMode` (`emNormal`, `emNone`, `emPassword`), `PasswordChar`, `CharCase`, `NumbersOnly`, and `MaxLength`.
- **Editing and clipboard**: Provides multi-step `Undo`/`Redo` with typing coalescing, clipboard operations (`CutToClipboard`, `CopyToClipboard`, `PasteFromClipboard`), drag-to-select with auto-scrolling, LCL standard edit actions (`ExecuteAction`/`UpdateAction`), and a built-in localized context menu (`DefaultContextMenu`).
- **Validation**: Supports synchronous validation through `TryValidate` and `OnValidate`, tracking `Invalid` and `ValidationMessage` state and guarding against callbacks that free or modify the control.

## Types and Enumerations

- `TModernEditLabelPosition = (lpAbove, lpBelow, lpLeft, lpRight)` — Placement of `EditLabel` and `MessageLabel` relative to the input field.
- `TModernEditValidateEvent = procedure(Sender: TObject; var AValue: string; var Accept: Boolean; var ErrorMessage: string) of object` — Callback signature for `OnValidate`.
- `TModernEditPadding` (`TPersistent`) — Inner text padding with published properties `Left` (default `6`), `Top` (default `4`), `Right` (default `6`), and `Bottom` (default `4`).
- `TModernEditStateAppearance` (`TPersistent`) — Per-state visual overrides with published properties `Color` (`clDefault`), `BorderColor` (`clDefault`), `ParentFont` (`True`), and `Font` (stored when `ParentFont = False`).
- `TModernEditAppearance` (`TPersistent`) — Groups `Hover`, `ReadOnly`, and `Disabled` (`TModernEditStateAppearance` sub-objects).

## Published Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Text` | `TCaption` | `''` | Current single-line text value. |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying palette colors for background, border, text, and error states. |
| `Appearance` | `TModernEditAppearance` | *(sub-object)* | Visual overrides for `Hover`, `ReadOnly`, and `Disabled` states. |
| `AccessibleRole` | `TLazAccessibleRole` | `larTextEditorSingleline` | Accessibility role exposed to assistive technologies. |
| `Alignment` | `TAlignment` | `taLeftJustify` | Horizontal text alignment within the field. |
| `Layout` | `TTextLayout` | `tlCenter` | Vertical text alignment within the field. |
| `AutoSelect` | `Boolean` | `False` | Selects all text automatically when the editor receives focus. |
| `AutoSize` | `Boolean` | `True` for new controls | Adjusts height to the preferred size. Older forms with no stored value retain `False`. |
| `Border` | `TPen` | `clBtnShadow`, width `1` | Pen used to draw the field outline when not overridden by focus, theme, or state colors. |
| `RoundedCorners` | `Boolean` | `True` | Draws the field frame with rounded corners when `True`. |
| `Padding` | `TModernEditPadding` | `6, 4, 6, 4` | Inner spacing around text inside the field frame. |
| `CharCase` | `TEditCharCase` | `ecNormal` | Controls automatic text case conversion (`ecNormal`, `ecUppercase`, `ecLowercase`). |
| `EchoMode` | `TEchoMode` | `emNormal` | Controls how characters are displayed (`emNormal`, `emNone`, `emPassword`). |
| `PasswordChar` | `Char` | `#0` | Mask character used when `EchoMode = emPassword` (or when non-`#0`). |
| `NumbersOnly` | `Boolean` | `False` | Restricts typed input to numeric digits. |
| `MaxLength` | `Integer` | `0` | Maximum text length in UTF-8 code points (`0` means unlimited). |
| `ReadOnly` | `Boolean` | `False` | Prevents user modifications while keeping text selectable and copyable. |
| `HideSelection` | `Boolean` | `True` | Hides the selection highlight when the editor does not have focus. |
| `FocusColor` | `TColor` | `clHighlight` | Border highlight color when focused (when unthemed). |
| `SelectionColor` | `TColor` | `clHighlight` | Background color of selected text when focused. |
| `SelectionTextColor` | `TColor` | `clHighlightText` | Foreground color of selected text. |
| `InactiveSelectionColor` | `TColor` | `clBtnFace` | Selection background color when unfocused and `HideSelection = False`. |
| `InvalidColor` | `TColor` | `clRed` | Border and message color used when validation fails. |
| `CaretBlinkInterval` | `Integer` | `500` | Caret blink interval in milliseconds when `UseSystemCaretBlink = False`. |
| `UseSystemCaretBlink` | `Boolean` | `False` | Uses the OS caret blink interval when `True`. |
| `CaretWidth` | `Integer` | `1` | Caret line width in logical pixels. |
| `CaretColor` | `TColor` | `clDefault` | Caret color (`clDefault` resolves to the effective text color). |
| `DefaultContextMenu` | `Boolean` | `True` | Shows the built-in Undo/Redo/Cut/Copy/Paste/Delete/Select All menu when `PopupMenu` is `nil`. |
| `Images` | `TCustomImageList` | `nil` | Image list supplying the leading icon. |
| `ImageIndex` | `TImageIndex` | `-1` | Index in `Images` for the leading icon (`-1` disables it). |
| `ImageWidth` | `Integer` | `0` | Requested logical width for `Images` resolution (`0` uses the image list default). |
| `Glyph` | `Graphics.TBitmap` | *(empty)* | Standalone bitmap drawn as a leading icon when no `Images`/`ImageIndex` icon is active. |
| `TextHint` | `TTranslateString` | `''` | Placeholder text displayed when `Text` is empty. |
| `TextHintColor` | `TColor` | `clGrayText` | Color of the placeholder text. |
| `PrefixCaption` | `TTranslateString` | `''` | Non-editable label text painted inside the left edge of the field. |
| `SuffixCaption` | `TTranslateString` | `''` | Non-editable label text painted inside the right edge of the field. |
| `CaptionFont` | `TFont` | *(matches `Font`)* | Font used for `PrefixCaption` and `SuffixCaption`; stored only when customized. |
| `EditLabel` | `TModernLabel` | *(subcomponent)* | Embedded field caption label. |
| `LabelPosition` | `TModernEditLabelPosition` | `lpAbove` | Position of `EditLabel` relative to the input box. |
| `LabelSpacing` | `Integer` | `4` | Pixel gap between `EditLabel` and the input box. |
| `ShowLabel` | `Boolean` | `False` | Shows or hides `EditLabel` and reserves space for it. |
| `MessageLabel` | `TModernLabel` | *(subcomponent)* | Embedded helper or validation message label. |
| `MessagePosition` | `TModernEditLabelPosition` | `lpBelow` | Position of `MessageLabel` relative to the input box. |
| `MessageSpacing` | `Integer` | `4` | Pixel gap between `MessageLabel` and the input box. |
| `ShowMessageLabel` | `Boolean` | `False` | Shows or hides `MessageLabel` and reserves space for it. |
| `Color` | `TColor` | `clWindow` | Field background color when unthemed. |
| `ParentColor` | `Boolean` | `False` | Inherits parent background color when `True`. |
| `Cursor` | `TCursor` | `crIBeam` | Mouse cursor over the text area. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via Tab navigation. |

Standard LCL properties are also published: `AccessibleName`, `AccessibleDescription`, `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `TabOrder`, and `Visible`.

List images use the dimensions returned by `ResolutionForPPI` for painting and text layout. Enable `Scaled` on the image list and register a 20 px variant of a 16 px image for an exact match at 125% (120 DPI). The leading icon uses its native dimensions inside the field frame and is omitted if the frame or available width is too small.

## Public Properties and Methods

- `property UseLocalThemeTextColor: Boolean` — When `True`, keeps the control's local `Font.Color` instead of `CurrentTheme.TextColor`.
- `property AccessibleValue: TCaption` *(read-only)* — Returns `Text` unless masked by `EchoMode`/`PasswordChar`.
- `property Invalid: Boolean` *(read-only)* — Indicates whether the most recent `TryValidate` call rejected the value.
- `property ValidationMessage: string` *(read-only)* — Error message populated when `Invalid` is `True`.
- `property SelStart: Integer` — Zero-based selection start in UTF-8 code points.
- `property SelLength: Integer` — Selection length in UTF-8 code points.
- `property SelText: string` — Gets or replaces the selected text.
- `property Modified: Boolean` — Tracks whether the text has been modified since last cleared or reset.
- `property CanUndo: Boolean` *(read-only)* — `True` when undo history is available.
- `property CanRedo: Boolean` *(read-only)* — `True` when redo history is available.
- `function CurrentTheme: TModernTheme` — Returns the active theme from `ThemeManager`, or `nil`.
- `function EffectiveBackgroundColor: TColor` — Resolves the actual background color taking theme and control state into account.
- `procedure BeginUpdate` / `procedure EndUpdate` — Batches property changes to defer layout recalculation and repainting.
- `procedure SelectAll` — Selects all text in the editor.
- `procedure Clear` — Clears `Text`.
- `procedure CopyToClipboard` / `procedure CutToClipboard` / `procedure PasteFromClipboard` — Clipboard editing operations (copy/cut are blocked when echo-masked).
- `procedure Undo` / `procedure Redo` / `procedure ClearUndo` — Undo/redo stack navigation and reset.
- `function TryValidate(out AValue: string): Boolean` — Runs built-in validation (`ValidateCandidate`) and `OnValidate`, updates `Invalid`/`ValidationMessage`, and outputs the accepted value.
- `procedure ClearValidation` — Clears `Invalid` and `ValidationMessage`.
- `procedure EditingDone` — Runs LCL editing-done handling.
- `function ExecuteAction(AAction: TBasicAction): Boolean` / `function UpdateAction(AAction: TBasicAction): Boolean` — Standard `TEditAction` support.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired after the editor's text changes. |
| `OnValidate` | `TModernEditValidateEvent` | Fired during `TryValidate` to inspect, normalize, accept, or reject the candidate value and provide an `ErrorMessage`. |

Standard LCL events are also published: `OnChangeBounds`, `OnClick`, `OnContextPopup`, `OnDblClick`, `OnEditingDone`, `OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyPress`, `OnKeyUp`, `OnMouseDown`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseMove`, `OnMouseUp`, `OnMouseWheel`, `OnMouseWheelDown`, `OnMouseWheelUp`, `OnResize`, and `OnUTF8KeyPress`.

## Usage Example

```pascal
var
  Edit: TModernEdit;
  Validated: string;
begin
  Edit := TModernEdit.Create(Self);
  Edit.Parent := Self;
  Edit.ThemeManager := ModernThemeManager1;
  Edit.ShowLabel := True;
  Edit.EditLabel.Caption := 'Username';
  Edit.PrefixCaption := '@';
  Edit.TextHint := 'Enter handle';
  Edit.MaxLength := 32;

  if Edit.TryValidate(Validated) then
    ShowMessage('Accepted: ' + Validated);
end;
```

## Design-Time and Notes

- **Design-time property editor**: [`moderncontrolsreg.pp`](../moderncontrolsreg.pp) registers `TModernImageIndexEditor` for `TModernEdit.ImageIndex`, resolving thumbnails from `Images`.
- **Unicode and IME notes**: Caret stepping and deletion respect Unicode 17 UAX #29 extended grapheme boundaries via `ModernEditUnicode`. On Win32 (`MSWINDOWS` + `LCLWin32`), an HWND subclass bridges UTF-16 surrogate pairs and `WM_UNICHAR` and positions the OS IME composition/candidate window near the caret, though inline IME preedit text and complex script shaping are not implemented yet.
- **Subcomponents**: `EditLabel` and `MessageLabel` are subcomponents owned by `TModernEdit` and stream inline in `.lfm` files.

## See Also

- [TModernMaskEdit](TModernMaskEdit.md)
- [TModernEditButton](TModernEditButton.md)
- [TModernNumberBox](TModernNumberBox.md)
- [TModernSliderEdit](TModernSliderEdit.md)
- [ModernControls Component Index](README.md)
