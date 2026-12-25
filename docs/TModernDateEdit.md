# TModernDateEdit

A single-line date editor extending `TModernEditButton` with a drop-down `TModernCalendar` popup, configurable date display format, optional input mask, date range and disabled-day validation, and keyboard shortcuts. Use `TModernDateEdit` for civil date inputs in forms and dialogs.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDateEdit` ([`ModernDateEdit.pas`](../ModernDateEdit.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | Yes (inherited `ThemeManager`; the popup `TModernCalendar` inherits the editor's active theme) |
| **HiDPI** | Inherited from [`TModernEditButton`](TModernEditButton.md); scales the default vector calendar glyph on the embedded button with `Scale96ToFont` (honoring `ImageWidth` if set) and sizes/positions the popup within monitor work-area bounds |

## Overview

- **Drop-down calendar popup**: Clicking the embedded calendar button, pressing `ButtonShortCut` (`F4`), or pressing `Alt+Down` opens a `TModernPopupForm` hosting an internal `TModernCalendar`. Selecting a date applies it asynchronously (safely guarding against handlers that free the editor), restores focus, and calls `EditingDone`. Pressing `Escape` or deactivating the popup closes it without changing `Text`.
- **Configurable date format and mask**: `DisplayFormat` defaults to `'yyyy-mm-dd'` and accepts any permutation containing `dd`, `mm`, and `yyyy` once each separated by `/`, `-`, `.`, or space (`/` expands to `DefaultFormatSettings.DateSeparator`). Setting `UseMask = True` applies a matching input mask (`0000\-00\-00;1;_`).
- **Validation and constraints**: Supports `AllowEmpty`, `MinDate`, `MaxDate`, `DisabledDates`, and `DisabledWeekDays`. `TryGetDate` parses and checks selectability without raising exceptions; `TryValidate` surfaces localized error messages for empty, malformed, or out-of-range/disabled dates.
- **Default to today**: Setting `DefaultToday = True` populates today's date at runtime when the editor is empty and today is selectable.
- **Built-in button icon**: Paints a minimalist vector calendar icon on the embedded button when `Button.Caption` is empty and no custom `Glyph` or `Images` icon is assigned.

## Types and Enumerations

- `TModernDateStatus = (mdsEmpty, mdsInvalid, mdsValid)` — Parse/availability result returned by `TryGetDate`.

## Published Properties

Inherits all published properties from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md), and adds:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `DisplayFormat` | `string` | `'yyyy-mm-dd'` *(stored when non-default)* | Date format containing `dd`, `mm`, and `yyyy` once each with `/`, `-`, `.`, or space separators. Raises `EConvertError` if invalid. |
| `UseMask` | `Boolean` | `False` | Enables fixed-slot mask editing derived from `DisplayFormat`. |
| `AllowEmpty` | `Boolean` | `True` | Allows an empty field to pass validation. |
| `DefaultToday` | `Boolean` | `False` | Automatically sets `Date := SysUtils.Date` at runtime when empty and selectable. |
| `DirectInput` | `Boolean` | `True` | Allows direct keyboard typing into the text field when `True`. |
| `MinDate` | `TDateTime` | `0` | Inclusive minimum selectable date delegated to the popup calendar. |
| `MaxDate` | `TDateTime` | `0` | Inclusive maximum selectable date delegated to the popup calendar. |
| `DisabledDates` | `TStrings` | *(empty)* | List of non-selectable dates (ISO `yyyy-mm-dd` or locale short date). |
| `DisabledWeekDays` | `TModernCalendarWeekDays` | `[]` | Recurring weekdays blocked in both popup selection and text validation. |
| `CalendarDisplaySettings` | `TDisplaySettings` | `DefaultDisplaySettings` | Display flags forwarded to the popup `TModernCalendar`. |
| `CalendarFirstDayOfWeek` | `TCalDayOfWeek` | `dowDefault` | First weekday column in the popup calendar. |
| `CalendarSelectionRoundedCorners` | `Boolean` | `True` | Enables rounded selection highlights in the popup calendar. |
| `CalendarColor` | `TColor` | `clWindow` | Background color of the popup calendar when unthemed. |
| `CalendarHeaderColor` | `TColor` | `clBtnFace` | Header fill color of the popup calendar. |
| `CalendarHeaderTextColor` | `TColor` | `clDefault` | Header text color of the popup calendar. |
| `CalendarDayNamesTextColor` | `TColor` | `clDefault` | Weekday header text color of the popup calendar. |
| `CalendarWeekNumbersTextColor` | `TColor` | `clDefault` | Week number column text color of the popup calendar. |
| `CalendarSelectionColor` | `TColor` | `clHighlight` | Selected day fill color in the popup calendar. |
| `CalendarSelectionTextColor` | `TColor` | `clHighlightText` | Selected day text color in the popup calendar. |
| `CalendarTodayColor` | `TColor` | `clHighlight` | Today indicator color in the popup calendar. |
| `CalendarAdjacentMonthTextColor` | `TColor` | `clGrayText` | Neighboring-month day text color in the popup calendar. |

## Public Properties and Methods

Inherits all public properties and methods from [`TModernEditButton`](TModernEditButton.md) and [`TModernEdit`](TModernEdit.md), plus:

- `function TryGetDate(out ADate: TDateTime): TModernDateStatus` — Parses `Text` against `DisplayFormat` and checks `MinDate`/`MaxDate`/`DisabledDates`/`DisabledWeekDays`, returning `mdsEmpty`, `mdsInvalid`, or `mdsValid`.
- `property Date: TDateTime` — Gets the parsed civil date (`0` when empty/invalid); setting validates civil range (`0001-01-01..9999-12-31`) and selectability, raising `EConvertError` if out of range or disabled.
- `property IsEmpty: Boolean` *(read-only)* — Returns `True` when `Trim(Text) = ''`.
- `property DroppedDown: Boolean` — Gets or sets whether the calendar popup is currently open.

## Events

Inherits all events from [`TModernEditButton`](TModernEditButton.md) (including `OnChange`, `OnValidate`, `OnButtonClick`, and `OnEditingDone`).

## Usage Example

```pascal
var
  BirthDateEdit: TModernDateEdit;
  D: TDateTime;
begin
  BirthDateEdit := TModernDateEdit.Create(Self);
  BirthDateEdit.Parent := Self;
  BirthDateEdit.DisplayFormat := 'dd/mm/yyyy';
  BirthDateEdit.UseMask := True;
  BirthDateEdit.AllowEmpty := False;
  BirthDateEdit.MaxDate := Date;

  if BirthDateEdit.TryGetDate(D) = mdsValid then
    ShowMessage(DateToStr(D));
end;
```

## Design-Time and Notes

- **Cocoa platform note**: On `LCLCocoa`, the popup calendar sets `RoundedCorners := False` inside the popup window for crisp frame edges.
- **Lifecycle safety**: Pending async calendar callbacks are cancelled in `Destroy` and when the control hides (`DoSendShowHideToInterface`), and the popup automatically closes when the editor is disabled or hidden.

## See Also

- [TModernCalendar](TModernCalendar.md)
- [TModernTimeEdit](TModernTimeEdit.md)
- [TModernDateTimeEdit](TModernDateTimeEdit.md)
- [TModernEditButton](TModernEditButton.md)
- [ModernControls Component Index](README.md)
