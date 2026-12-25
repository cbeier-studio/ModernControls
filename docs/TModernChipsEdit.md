# TModernChipsEdit

A tag/token input editor combining a horizontal strip of removable `TModernChip` items with an inline `TModernEdit` field, inline autocomplete, token validation, and JSON/CSV serialization. Use `TModernChipsEdit` for tag pickers, email recipient fields, keyword filters, or multi-value token inputs.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernChips` ([`ModernChips.pas`](../ModernChips.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | `TCustomModernChips` → `TCustomControl` |
| **Theme support** | Yes (`ThemeManager` via `TModernControlTheme`; propagates theme changes to chips and the embedded editor) |
| **HiDPI** | Scales `Constraints.MinWidth` (`Scale96ToFont(MinEditWidth + 8)`), chip dimensions, and delegates text/frame HiDPI scaling to its internal `TModernEdit` |

## Overview

- **Token entry and removal**: Displays existing items as removable `mckInput` chips alongside an inline `TModernEdit`. Pressing `Enter` or typing `Delimiter` (default `','`) validates and commits `Text` as a new chip (`CommitText`). Pressing `Backspace` on empty `Text` deletes the last chip; pressing `Left` at caret position `0` focuses the last chip, and `Left`/`Right` navigate between focused chips and back to the inline editor.
- **Validation and disallowed tokens**: Rejects tokens listed in `InvalidTokens` (trimmed, case-insensitive UTF-8 match, also blocking direct `AddChip`/`Items` insertions and excluding them from autocomplete suggestions) and fires `OnValidate`, marking the editor invalid (`Invalid`, `ValidationMessage`) until corrected or cleared with `ClearValidation`.
- **Inline autocomplete**: Automatically suggests prefix matches from `AutoCompleteTokens` once the user types at least `AutoCompleteMinChars` characters.
- **Data interchange**: Provides `Items`, `DelimitedText`, `ToJSONArray`/`FromJSONArray`, and `ToCSV`/`FromCSV` helpers, plus optional `MaxChips` capacity limits.
- **Full `TModernEdit` customization**: Surfaces the embedded editor's styling, caret, border, padding, hint, casing, read-only, and accessibility properties directly on `TModernChipsEdit`.

## Types and Enumerations

- `TModernChipKind = (mckAssist, mckFilter, mckInput, mckSuggestion)` — Chip behavior/appearance kind (`TModernChipsEdit` uses `mckInput`).
- `TModernChipsLayout = (mclWrap, mclHorizontal)` — Chip arrangement mode (`TModernChipsEdit` initializes to `mclHorizontal`).
- `TModernChipClickEvent = procedure(Sender: TObject; Index: Integer; Chip: TModernChip) of object` — Callback signature for `OnChipClick`, `OnChipAdded`, and `OnChipRemoved`.
- `TModernChip` — Individual chip control hosted inside the strip; exposes `Caption`, `ID`, `Index`, `Data`, `Selected`, `Removable`, `Images`, `ImageIndex`, `Glyph`, and state colors.

## Published Properties

### Chip Collection and Token Properties (from `TCustomModernChips` and `TModernChipsEdit`)

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `ThemeManager` | `TModernThemeManager` | `nil` | Theme manager supplying colors to the field frame, chips, and inline editor. |
| `Items` | `TStrings` | *(empty)* | List of chip captions synchronized with the rendered `TModernChip` controls. |
| `DelimitedText` | `string` | `''` *(stored `False`)* | Convenience string representation of `Items` joined/split by `Delimiter`. |
| `Delimiter` | `Char` | `','` | Character that splits `DelimitedText` and commits pending text when typed. |
| `MaxChips` | `Integer` | `0` | Maximum allowed number of chips (`0` = unlimited). |
| `InvalidTokens` | `TStrings` | *(empty)* | List of disallowed token values rejected during `CommitText`. |
| `AutoCompleteTokens` | `TStrings` | *(empty)* | Candidate tokens used for inline typing completion. |
| `AutoCompleteMinChars` | `Integer` | `1` | Minimum typed characters required before inline autocomplete activates. |
| `MinEditWidth` | `Integer` | `96` | Minimum logical width (in 96 DPI pixels) reserved for the inline text input. |
| `SelectedBorderColor` | `TColor` | `clDefault` | Border color for selected chips. |
| `SelectedFillColor` | `TColor` | `clDefault` | Fill color for selected chips. |
| `SelectedTextColor` | `TColor` | `clDefault` | Text color for selected chips. |
| `UnselectedBorderColor` | `TColor` | `clDefault` | Border color for unselected chips. |
| `UnselectedFillColor` | `TColor` | `clDefault` | Fill color for unselected chips. |
| `UnselectedTextColor` | `TColor` | `clDefault` | Text color for unselected chips. |
| `AutoSize` | `Boolean` | `False` | Automatically adjusts control height (preserving `Width`) to fit the inline editor, tallest chip, padding, and border. |
| `Color` | `TColor` | `clWindow` | Field background color when unthemed. |

### Inline Editor Properties (delegated to internal `TModernEdit`)

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Text` | `TCaption` | `''` | Pending (uncommitted) text in the inline editor. |
| `TextHint` | `TTranslateString` | `''` | Placeholder text shown when pending text is empty. |
| `TextHintColor` | `TColor` | `clGrayText` | Color of `TextHint`. |
| `Appearance` | `TModernEditAppearance` | *(sub-object)* | Hover, read-only, and disabled state styling. |
| `Border` | `TPen` | `clBtnShadow`, width `1` | Outer field border pen. |
| `Padding` | `TModernEditPadding` | `6, 4, 6, 4` | Inner field padding. |
| `Alignment` | `TAlignment` | `taLeftJustify` | Horizontal text alignment in the inline editor. |
| `Layout` | `TTextLayout` | `tlCenter` | Vertical text alignment in the inline editor. |
| `RoundedCorners` | `Boolean` | `True` | Draws the outer field frame with rounded corners. |
| `FocusColor` | `TColor` | `clHighlight` | Border highlight color when focused. |
| `SelectionColor` | `TColor` | `clHighlight` | Selected text background color. |
| `SelectionTextColor` | `TColor` | `clHighlightText` | Selected text foreground color. |
| `InactiveSelectionColor` | `TColor` | `clBtnFace` | Selection color when unfocused and `HideSelection = False`. |
| `InvalidColor` | `TColor` | `clRed` | Validation error border highlight color. |
| `ReadOnly` | `Boolean` | `False` | Prevents adding, removing, or editing tokens. |
| `MaxLength` | `Integer` | `0` | Maximum length of pending text (`0` = unlimited). |
| `HideSelection` | `Boolean` | `True` | Hides selection when unfocused. |
| `AutoSelect` | `Boolean` | `False` | Selects pending text on focus. |
| `CharCase` | `TEditCharCase` | `ecNormal` | Case conversion applied to pending text. |
| `PasswordChar` | `Char` | `#0` | Optional mask character for pending text. |
| `DefaultContextMenu` | `Boolean` | `True` | Enables the built-in edit context menu when `PopupMenu` is `nil`. |
| `CaretColor` | `TColor` | `clDefault` | Caret color. |
| `CaretWidth` | `Integer` | `1` | Caret width in logical pixels. |
| `CaretBlinkInterval` | `Integer` | `500` | Caret blink interval in milliseconds. |
| `UseSystemCaretBlink` | `Boolean` | `False` | Uses OS caret blink interval when `True`. |
| `Cursor` | `TCursor` | `crIBeam` | Mouse cursor over the input area. |
| `TabStop` | `Boolean` | `True` | Allows keyboard focus via Tab navigation. |
| `AccessibleRole` | `TLazAccessibilityRole` | `larTextEditorSingleline` | Accessibility role delegated to the inline editor. |

Standard LCL properties are also published: `AccessibleName`, `AccessibleDescription`, `Align`, `Anchors`, `BorderSpacing`, `Constraints`, `Enabled`, `Font`, `Hint`, `ParentColor`, `ParentFont`, `ParentShowHint`, `PopupMenu`, `ShowHint`, `TabOrder`, and `Visible`. Default initial size is `320 × 68`.

## Public Properties and Methods

- `function CommitText: Boolean` — Validates trimmed `Text` (via `OnValidate` and `InvalidTokens`), adds it as a chip if accepted and below `MaxChips`, clears `Text`, and returns `True` on success.
- `procedure ClearValidation` — Clears validation error state on the inline editor.
- `function HasInvalidText: Boolean` / `property Invalid: Boolean` *(read-only)* — Returns whether the inline editor currently holds an invalid value.
- `function GetValidationMessage: string` / `property ValidationMessage: string` *(read-only)* — Returns the current validation error message.
- `procedure SetFocus` — Moves keyboard focus into the inline text editor.
- `function AddChip(const Value: string): Boolean; overload` / `function AddChip(const Value, ID: string): Boolean; overload` — Adds a chip programmatically (with optional `ID`).
- `procedure DeleteChip(Index: Integer)` — Removes the chip at `Index`.
- `procedure Clear` — Removes all chips.
- `function ToJSONArray: string` / `procedure FromJSONArray(const Value: string)` — Serializes or loads chips as a JSON array.
- `function ToCSV: string` / `procedure FromCSV(const Value: string)` — Serializes or loads chips as CSV.
- `property Chips[Index: Integer]: TModernChip` *(read-only)* — Indexed access to the rendered `TModernChip` controls.

## Events

| Event | Type | Description |
| --- | --- | --- |
| `OnChange` | `TNotifyEvent` | Fired when the chip list changes (add, remove, or reorder). |
| `OnChipClick` | `TModernChipClickEvent` | Fired when a chip is clicked. |
| `OnChipAdded` | `TModernChipClickEvent` | Fired after a chip is added. |
| `OnChipRemoved` | `TModernChipClickEvent` | Fired after a chip is removed. |
| `OnTextChange` | `TNotifyEvent` | Fired when pending (uncommitted) text changes in the inline editor. |
| `OnEditingDone` | `TNotifyEvent` | Fired when the inline editor completes editing. |
| `OnValidate` | `TModernEditValidateEvent` | Fired during `CommitText` to validate, normalize, or reject a candidate token. |

Standard LCL mouse, keyboard, focus, and resize events are also published and forwarded from the embedded controls.

## Usage Example

```pascal
var
  TagsEdit: TModernChipsEdit;
begin
  TagsEdit := TModernChipsEdit.Create(Self);
  TagsEdit.Parent := Self;
  TagsEdit.ThemeManager := ModernThemeManager1;
  TagsEdit.TextHint := 'Add tag...';
  TagsEdit.MaxChips := 8;
  TagsEdit.AutoCompleteTokens.AddStrings(['pascal', 'lazarus', 'fpc', 'hidpi']);
  TagsEdit.InvalidTokens.Add('deprecated');
  TagsEdit.AddChip('lazarus');
end;
```

## Design-Time and Notes

- **Sibling controls in `ModernChips.pas`**: The same unit also defines `TModernChip` (palette `ModernControls Labels`) and `TModernChipsPanel` (palette `ModernControls Lists`), sharing `TCustomModernChips` as the common base.
- **Streaming**: `DelimitedText` is `stored False`; chip contents serialize through `Items`.

## See Also

- [TModernChip](TModernChip.md)
- [TModernChipsPanel](TModernChipsPanel.md)
- [TModernEdit](TModernEdit.md)
- [ModernControls Component Index](README.md)
