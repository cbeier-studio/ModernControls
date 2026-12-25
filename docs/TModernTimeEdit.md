# TModernTimeEdit

A single-line time editor extending `TModernEditButton` with a drop-down scrollable wheel picker for hours, minutes, and optional seconds, customizable 12/24-hour formatting, and validation. Use `TModernTimeEdit` for time-of-day inputs in schedules, forms, and settings dialogs.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernTimeEdit` ([`ModernTimeEdit.pas`](../ModernTimeEdit.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | Yes (inherited `ThemeManager`; popup wheel, borders, selection highlight, and Apply/Cancel buttons adapt to `CurrentTheme`) |
| **HiDPI** | Inherited from [`TModernEditButton`](TModernEditButton.md); scales the embedded clock icon, popup wheel row insets, rounded selection boxes, and canvas scale factor via `Scale96ToFont` and `GetCanvasScaleFactor` |

## Overview

- **Wheel picker popup**: Clicking the embedded clock button, pressing `ButtonShortCut` (`F4`), or pressing `Alt+Down` opens a `TModernPopupForm` containing a multi-column time wheel (`Hours`, `Minutes`, and `Seconds` when seconds are enabled) plus `Apply` and `Cancel` buttons.
- **Wheel keyboard & mouse interaction**: Click any visible row or scroll the mouse wheel over a column to adjust values; use `Left`/`Right`/`Tab` to switch columns, `Up`/`Down` to step by 1, `PageUp`/`PageDown` to step by 5, `Home`/`End` to jump to start/end of the column, `Enter` to apply, and `Escape`/`F4` to cancel.
- **Flexible time formatting**: When `TimeFormat = ''`, formats as `'hh:nn'` (or `'hh:nn:ss'` when `ShowSeconds = True`). Custom `TimeFormat` strings (including 12-hour `ampm`, `am/pm`, or `a/p` patterns) are supported alongside `TimeSeparator`, `TimeAMString`, and `TimePMString`.
- **Strict round-trip validation**: `ParseTime` validates that input parses as a valid time and round-trips cleanly against `EffectiveTimeFormat`. `SetTime` restricts values to `0 <= Value < 1` (midnight through `23:59:59.999`).
- **Default to now**: Setting `DefaultNow = True` initializes empty editors to `SysUtils.Time` at runtime.

## Types and Enumerations

- `TModernTimeStatus = (mtsEmpty, mtsInvalid, mtsValid)` — Parse status returned by `TryGetTime`.

## Published Properties

Inherits all published properties from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md), and adds:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `TimeFormat` | `string` | `''` | Custom `FormatDateTime` time pattern; when empty, uses `'hh:nn'` or `'hh:nn:ss'` based on `ShowSeconds`. |
| `TimeSeparator` | `Char` | `#0` | Custom time separator character (`#0` uses `DefaultFormatSettings.TimeSeparator`). Rejects digits and control/space characters. |
| `TimeAMString` | `string` | `''` | Custom AM designator (falls back to `DefaultFormatSettings.TimeAMString` or `'AM'`). |
| `TimePMString` | `string` | `''` | Custom PM designator (falls back to `DefaultFormatSettings.TimePMString` or `'PM'`). |
| `ShowSeconds` | `Boolean` | `False` | Includes seconds in default formatting and displays a 3rd seconds column in the wheel popup (also shown if `TimeFormat` includes `:s`). |
| `AllowEmpty` | `Boolean` | `True` | Allows an empty field to pass validation. |
| `DefaultNow` | `Boolean` | `False` | Populates `SysUtils.Time` at runtime when the editor is empty. |
| `DirectInput` | `Boolean` | `True` | Allows direct keyboard typing into the text field when `True`. |
| `PopupColor` | `TColor` | `clWindow` | Popup background color when unthemed. |
| `PopupTextColor` | `TColor` | `clDefault` | Popup wheel text color when unthemed. |
| `PopupBorderColor` | `TColor` | `clBtnShadow` | Popup frame border color when unthemed. |
| `PopupHoverColor` | `TColor` | `clBtnFace` | Hover row background color in the wheel when unthemed. |
| `PopupSelectionColor` | `TColor` | `clHighlight` | Center selected row and Apply button fill color when unthemed. |
| `PopupSelectionTextColor` | `TColor` | `clHighlightText` | Center selected row and Apply button text color when unthemed. |
| `PopupFocusColor` | `TColor` | `clWindowText` | Focus outline color for the active wheel column when unthemed. |

## Public Properties and Methods

Inherits all public properties and methods from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md), plus:

- `function TryGetTime(out ATime: TDateTime): TModernTimeStatus` — Parses `Text` without raising exceptions, returning `mtsEmpty`, `mtsInvalid`, or `mtsValid`.
- `property Time: TDateTime` — Gets the parsed time-of-day (`0` when empty/invalid); setting validates `0 <= Value < 1` (clamping sub-millisecond values above `23:59:59.999`), raising `EConvertError` otherwise.
- `property IsEmpty: Boolean` *(read-only)* — Returns `True` when `Trim(Text) = ''`.
- `property DroppedDown: Boolean` *(read-only)* — Returns `True` while the wheel popup is visible.

## Events

Inherits all events from [`TModernEditButton`](TModernEditButton.md) (including `OnChange`, `OnValidate`, `OnButtonClick`, and `OnEditingDone`).

## Usage Example

```pascal
var
  StartTimeEdit: TModernTimeEdit;
  T: TDateTime;
begin
  StartTimeEdit := TModernTimeEdit.Create(Self);
  StartTimeEdit.Parent := Self;
  StartTimeEdit.ShowSeconds := True;
  StartTimeEdit.AllowEmpty := False;
  StartTimeEdit.Time := EncodeTime(9, 30, 0, 0);

  if StartTimeEdit.TryGetTime(T) = mtsValid then
    ShowMessage(TimeToStr(T));
end;
```

## Design-Time and Notes

- **Popup extensibility**: `TModernTimeEdit` provides protected virtual hooks (`CreatePickerAccessory`, `ResetPickerAccessory`, `FormatPickedTime`, `FormatEditorTime`, `ParseEditorTime`) used by [`TModernDateTimeEdit`](TModernDateTimeEdit.md) to embed a calendar next to the time wheel.
- **Lifecycle safety**: Disabling or hiding the control closes any active popup and cancels queued async callbacks cleanly.

## See Also

- [TModernDateTimeEdit](TModernDateTimeEdit.md)
- [TModernDateEdit](TModernDateEdit.md)
- [TModernEditButton](TModernEditButton.md)
- [ModernControls Component Index](README.md)
