# TModernDateTimeEdit

A combined date-and-time editor extending `TModernTimeEdit` with a unified drop-down popup pairing a `TModernCalendar` and a time wheel. Use `TModernDateTimeEdit` for timestamp inputs where users pick or type both a calendar date and a time of day in a single control.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernDateTimeEdit` ([`ModernDateTimeEdit.pas`](../ModernDateTimeEdit.pas)) |
| **Palette** | `ModernControls Edits` |
| **Inherits from** | [`TModernTimeEdit`](TModernTimeEdit.md) → [`TModernEditButton`](TModernEditButton.md) → `TCustomModernMaskEdit` → [`TModernEdit`](TModernEdit.md) → `TCustomControl` |
| **Theme support** | Yes (inherited `ThemeManager`; automatically propagates `ThemeManager` and `Font` to the popup `TModernCalendar` as well as the time wheel) |
| **HiDPI** | Inherited from [`TModernTimeEdit`](TModernTimeEdit.md) and [`TModernCalendar`](TModernCalendar.md) |

## Overview

- **Unified date + time popup**: Opens a single `TModernPopupForm` hosting a `TModernCalendar` alongside the `TModernTimeEdit` wheel picker (`Hours`, `Minutes`, and optional `Seconds`) and `Apply`/`Cancel` buttons.
- **Seamless popup keyboard navigation**: Press `Tab` / `Shift+Tab` inside the popup to cycle focus between the calendar and the time wheel columns; press `Enter` on the wheel (or click `Apply`) to commit both the selected date and time; press `Escape` or `F4` to cancel.
- **Canonical ISO date + formatted time text**: Formats and parses values as `yyyy-mm-dd <time>`, where `<time>` follows the inherited `TimeFormat`, `ShowSeconds`, `TimeSeparator`, `TimeAMString`, and `TimePMString` settings.
- **Validation**: Overrides `ValidateCandidate` to require both a valid `yyyy-mm-dd` date prefix and a valid time suffix (unless `AllowEmpty = True` and the field is blank).
- **Wider default bounds**: Initializes at `260 × 32` to comfortably display both date and time components.

## Published Properties

Inherits all published properties from [`TModernTimeEdit`](TModernTimeEdit.md), [`TModernEditButton`](TModernEditButton.md), and [`TModernEdit`](TModernEdit.md) (including `DirectInput`, `AllowEmpty`, `DefaultNow`, `ShowSeconds`, `TimeFormat`, `TimeSeparator`, `TimeAMString`, `TimePMString`, and `Popup*` color properties). `TModernDateTimeEdit` does not introduce additional published properties.

## Public Properties and Methods

Inherits all public properties and methods from [`TModernTimeEdit`](TModernTimeEdit.md) (including `IsEmpty`, `DroppedDown`, `Time`, and `TryGetTime`), and adds:

- `property DateTime: TDateTime` — Gets the composed `TDateTime` (`0` when empty or invalid); setting formats `DateOf(Value)` as `yyyy-mm-dd` followed by a space and `FormatTime(Abs(TimeOf(Value)))`.
- `function TryGetDateTime(out Value: TDateTime): Boolean` — Parses the `yyyy-mm-dd` date prefix and the time suffix, composing them with `ComposeDateTime` into `Value`. Returns `False` (with `Value = 0`) if empty or invalid.
- `procedure Clear` — Clears the editor by setting `Text := ''`.

## Events

Inherits all events from [`TModernTimeEdit`](TModernTimeEdit.md) and [`TModernEditButton`](TModernEditButton.md) (including `OnChange`, `OnValidate`, `OnButtonClick`, and `OnEditingDone`).

## Usage Example

```pascal
var
  EventAtEdit: TModernDateTimeEdit;
  DT: TDateTime;
begin
  EventAtEdit := TModernDateTimeEdit.Create(Self);
  EventAtEdit.Parent := Self;
  EventAtEdit.ThemeManager := ModernThemeManager1;
  EventAtEdit.ShowSeconds := False;
  EventAtEdit.AllowEmpty := False;
  EventAtEdit.DateTime := Now;

  if EventAtEdit.TryGetDateTime(DT) then
    ShowMessage(FormatDateTime('yyyy-mm-dd hh:nn', DT));
end;
```

## Design-Time and Notes

- **Date format contract**: Unlike [`TModernDateEdit`](TModernDateEdit.md), the date portion of `TModernDateTimeEdit` always uses ISO `yyyy-mm-dd` followed by a single space and the formatted time.
- **`Time` property behavior**: Writing the inherited `Time` property preserves the current valid date prefix in `Text` (or defaults to `SysUtils.Date` if no valid date is currently present).

## See Also

- [TModernTimeEdit](TModernTimeEdit.md)
- [TModernDateEdit](TModernDateEdit.md)
- [TModernCalendar](TModernCalendar.md)
- [TModernEditButton](TModernEditButton.md)
- [ModernControls Component Index](README.md)
