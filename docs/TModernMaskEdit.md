# TModernMaskEdit

A masked single-line text editor that extends `TModernEdit` with pattern-based input slots, literal separators, character-set matching, case directives, and completeness validation. Use `TModernMaskEdit` for structured inputs such as phone numbers, postal codes, license keys, or fixed-format identifiers.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernMaskEdit` ([`ModernMaskEdit.pas`](../ModernMaskEdit.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | `TCustomModernMaskEdit` → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | Yes (inherited `ThemeManager` from [`TModernEdit`](TModernEdit.md)) |
| **HiDPI** | Inherited from [`TModernEdit`](TModernEdit.md) |

## Overview

- **Structured mask parsing**: Supports standard Delphi/LCL-style mask tokens (`0`, `9`, `#`, `L`, `l`, `A`, `a`, `C`, `c`), plus hexadecimal (`H`/`h`), binary (`B`/`b`), and bracketed character sets (`[a-z]`, `[!0-9]`, `[|a-z]`).
- **Case and literal controls**: Supports `>` (uppercase), `<` (lowercase), `><` (reset case), `!` (trim leading blanks instead of trailing when `SaveLiterals = False`), `\` (escape next literal), `/` (`DefaultFormatSettings.DateSeparator`), and `:` (`DefaultFormatSettings.TimeSeparator`).
- **Trailing mask settings section**: Supports optional `;0;_` or `;1;_` suffixes in `EditMask` to configure `SaveLiterals`, blank-slot display, and `BlankChar`. Setting `SaveLiterals` or `BlankChar` keeps the suffix synchronized when present.
- **Smart navigation and editing**: Skipping over literal characters on insertion and deletion (`DeleteTarget`), preserving mask alignment, and validating that all required positions are filled via `TryValidate` or `TryFormatValue`.
- **Separate display and value views**: Exposes formatted `Text`, literal-free `UnmaskedText`, and storage-oriented `EditValue` (honoring `SaveLiterals` and trim settings).

## Mask Syntax Reference

| Token / Directive | Meaning |
| --- | --- |
| `0` / `9` | Required / optional ASCII digit (`0`–`9`). |
| `#` | Optional digit, `+`, or `-`. |
| `L` / `l` | Required / optional Unicode letter (`TCharacter.IsLetter`). |
| `A` / `a` | Required / optional Unicode letter or ASCII digit. |
| `C` / `c` | Required / optional any non-control character. |
| `H` / `h` | Required / optional hexadecimal digit (`0`–`9`, `A`–`F`, `a`–`f`). |
| `B` / `b` | Required / optional binary digit (`0` or `1`). |
| `[...]` | Character set (ASCII `#32..#126`, ranges like `a-z`, escape with `\`). Prefix `!` negates the set; prefix `\|` makes the slot optional. |
| `>` / `<` | Forces following slots to uppercase / lowercase; `<` while uppercase resets to neutral case. |
| `!` | Trims leading `BlankChar` characters instead of trailing blanks in `EditValue` when `SaveLiterals = False`. |
| `\x` | Treats the next UTF-8 character as a literal. |
| `/` / `:` | Inserts `DefaultFormatSettings.DateSeparator` / `DefaultFormatSettings.TimeSeparator` as a literal. |
| `;s;b` | Optional settings suffix: `s` is `0` (`SaveLiterals = False`) or `1` (`SaveLiterals = True`), enables showing blanks, and optional `b` sets the single-character `BlankChar`. |

## Published Properties

Inherits all published properties from [`TModernEdit`](TModernEdit.md) and publishes the following properties from `TCustomModernMaskEdit`:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `EditMask` | `string` | `''` | Mask specification controlling allowed slots, literals, and optional `;SaveLiterals;BlankChar` settings. Raises `EConvertError` if malformed. |
| `BlankChar` | `string` | `'_'` | Single non-control UTF-8 character displayed for empty mask slots. Raises `EConvertError` if not a single valid character. |
| `SaveLiterals` | `Boolean` | `True` | When `True`, `EditValue` and `TryFormatValue` retain mask literals; when `False`, literals are stripped. |

Note: When `EditMask` is non-empty, `CharCase` from `TModernEdit` is bypassed in favor of the mask's `>`/`<` directives.

## Public Properties and Methods

Inherits all public properties and methods from [`TModernEdit`](TModernEdit.md), plus:

- `property UnmaskedText: string` *(read-only)* — Returns the current slot characters without literals or trailing blanks (returns `Text` when `EditMask = ''`, or `''` if `Text` cannot be decoded).
- `property EditValue: string` *(read-only)* — Returns the current value formatted according to `SaveLiterals` and `!` trimming (returns `Text` when `EditMask = ''`, or `''` if decoding fails).
- `function TryFormatValue(const Input: string; out Value: string): Boolean` — Decodes `Input` against `EditMask`, verifies all required slots are filled, and outputs the formatted `EditValue` into `Value`.

## Events

Inherits all events from [`TModernEdit`](TModernEdit.md) (including `OnChange` and `OnValidate`). When `TryValidate` runs with a non-empty `EditMask`, incomplete or unparseable values fail validation with `'Complete the required positions in the mask.'`.

## Usage Example

```pascal
var
  MaskEdit: TModernMaskEdit;
  Formatted: string;
begin
  MaskEdit := TModernMaskEdit.Create(Self);
  MaskEdit.Parent := Self;
  MaskEdit.EditMask := '>LL-0000;1;_';
  MaskEdit.Text := 'ab1234'; // Displays 'AB-1234'

  if MaskEdit.TryFormatValue(MaskEdit.Text, Formatted) then
    ShowMessage('Value: ' + Formatted + ' / Raw: ' + MaskEdit.UnmaskedText);
end;
```

## Design-Time and Notes

- `TCustomModernMaskEdit` also serves as the base class for [`TModernEditButton`](TModernEditButton.md) and its descendants, allowing subclasses to apply input masks internally (for example, [`TModernDateEdit`](TModernDateEdit.md) and [`TModernTimeEdit`](TModernTimeEdit.md)) without necessarily publishing `EditMask`.
- Changing `EditMask` clears the undo history, resets validation state, and attempts to decode and re-render the current `Text` (clearing it if it does not match the new mask).

## See Also

- [TModernEdit](TModernEdit.md)
- [TModernEditButton](TModernEditButton.md)
- [TModernDateEdit](TModernDateEdit.md)
- [TModernTimeEdit](TModernTimeEdit.md)
- [ModernControls Component Index](README.md)
