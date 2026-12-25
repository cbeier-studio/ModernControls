program ModernCalendarTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, DateUtils, Math, Controls, Graphics,
  Types, Calendar, LCLType, ModernThemeManager, ModernCalendar;

type
  TCalendarAccess = class(TModernCalendar)
  public
    procedure Render(Bitmap: TBitmap);
    procedure ClickDay(ADate: TDateTime);
    procedure HoverDay(ADate: TDateTime);
    procedure ClickHeader(APart: Integer);
    procedure SimulateLeave;
    procedure SimulateKey(Key: Word; Shift: TShiftState = []);
    function FindCellCenter(ADate: TDateTime; out Pt: TPoint): Boolean;
  end;

  TEventTracker = class
  public
    ChangeCount: Integer;
    SelectCount: Integer;
    DayChangedCount: Integer;
    MonthChangedCount: Integer;
    YearChangedCount: Integer;
    procedure Reset;
    procedure HandleChange(Sender: TObject);
    procedure HandleSelect(Sender: TObject);
    procedure HandleDayChanged(Sender: TObject);
    procedure HandleMonthChanged(Sender: TObject);
    procedure HandleYearChanged(Sender: TObject);
  end;

procedure AssertTrue(Condition: Boolean; const Msg: string);
begin
  if not Condition then
  begin
    WriteLn('FAIL: ', Msg);
    Halt(1);
  end;
end;

procedure AssertEquals(Expected, Actual: Integer; const Msg: string);
begin
  if Expected <> Actual then
  begin
    WriteLn(Format('FAIL: %s (expected=%d, actual=%d)', [Msg, Expected, Actual]));
    Halt(1);
  end;
end;

procedure AssertDateEquals(Expected, Actual: TDateTime; const Msg: string);
begin
  if Trunc(Expected) <> Trunc(Actual) then
  begin
    WriteLn(Format('FAIL: %s (expected=%s, actual=%s)',
      [Msg, FormatDateTime('yyyy-mm-dd', Expected), FormatDateTime('yyyy-mm-dd', Actual)]));
    Halt(1);
  end;
end;

procedure TCalendarAccess.Render(Bitmap: TBitmap);
begin
  Bitmap.SetSize(Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

function TCalendarAccess.FindCellCenter(ADate: TDateTime; out Pt: TPoint): Boolean;
var
  Row, Col: Integer;
  R: TRect;
  Probe: TDateTime;
  TargetDay: Integer;
begin
  TargetDay := Trunc(ADate);
  for Row := 0 to 5 do
    for Col := 0 to 6 do
    begin
      R := GridRect(Col, Row);
      Pt := Point((R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2);
      // Compute displayed day directly via grid coordinates even if disabled.
      if DateAt(Pt.X, Pt.Y, Probe) and (Trunc(Probe) = TargetDay) then
        Exit(True);
    end;
  // Fallback: locate cell by computing from first cell date when target is disabled.
  for Row := 0 to 5 do
    for Col := 0 to 6 do
    begin
      R := GridRect(Col, Row);
      Pt := Point((R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2);
      if DateAt(Pt.X, Pt.Y, Probe) then
      begin
        // Offset from this known cell to TargetDay.
        TargetDay := TargetDay - Trunc(Probe) + Row * 7 + Col;
        if (TargetDay >= 0) and (TargetDay < 42) then
        begin
          R := GridRect(TargetDay mod 7, TargetDay div 7);
          Pt := Point((R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2);
          Exit(True);
        end;
        Exit(False);
      end;
    end;
  Result := False;
end;

procedure TCalendarAccess.ClickDay(ADate: TDateTime);
var
  Pt: TPoint;
begin
  AssertTrue(FindCellCenter(ADate, Pt),
    'Cell not visible for ClickDay ' + FormatDateTime('yyyy-mm-dd', ADate));
  MouseDown(mbLeft, [ssLeft], Pt.X, Pt.Y);
end;

procedure TCalendarAccess.HoverDay(ADate: TDateTime);
var
  Pt: TPoint;
begin
  AssertTrue(FindCellCenter(ADate, Pt),
    'Cell not visible for HoverDay ' + FormatDateTime('yyyy-mm-dd', ADate));
  MouseMove([], Pt.X, Pt.Y);
end;

procedure TCalendarAccess.ClickHeader(APart: Integer);
var
  R: TRect;
begin
  R := HeaderRect(APart);
  MouseDown(mbLeft, [ssLeft], (R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2);
end;

procedure TCalendarAccess.SimulateLeave;
begin
  MouseLeave;
end;

procedure TCalendarAccess.SimulateKey(Key: Word; Shift: TShiftState);
var
  K: Word;
begin
  K := Key;
  KeyDown(K, Shift);
end;

procedure TEventTracker.Reset;
begin
  ChangeCount := 0;
  SelectCount := 0;
  DayChangedCount := 0;
  MonthChangedCount := 0;
  YearChangedCount := 0;
end;

procedure TEventTracker.HandleChange(Sender: TObject);
begin
  Inc(ChangeCount);
end;

procedure TEventTracker.HandleSelect(Sender: TObject);
begin
  Inc(SelectCount);
end;

procedure TEventTracker.HandleDayChanged(Sender: TObject);
begin
  Inc(DayChangedCount);
end;

procedure TEventTracker.HandleMonthChanged(Sender: TObject);
begin
  Inc(MonthChangedCount);
end;

procedure TEventTracker.HandleYearChanged(Sender: TObject);
begin
  Inc(YearChangedCount);
end;

function ComponentToLFMText(AComp: TComponent): string;
var
  BinStream: TMemoryStream;
  TextStream: TStringStream;
begin
  BinStream := TMemoryStream.Create;
  TextStream := TStringStream.Create('');
  try
    BinStream.WriteComponent(AComp);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    Result := TextStream.DataString;
  finally
    TextStream.Free;
    BinStream.Free;
  end;
end;

procedure LoadLFMTextInto(const AText: string; AComp: TComponent);
var
  BinStream: TMemoryStream;
  TextStream: TStringStream;
begin
  TextStream := TStringStream.Create(AText);
  BinStream := TMemoryStream.Create;
  try
    ObjectTextToBinary(TextStream, BinStream);
    BinStream.Position := 0;
    BinStream.ReadComponent(AComp);
  finally
    BinStream.Free;
    TextStream.Free;
  end;
end;

procedure TestDefaultsAndBackwardsCompat;
var
  Cal: TCalendarAccess;
  LFM: string;
begin
  Cal := TCalendarAccess.Create(nil);
  try
    AssertTrue(Cal.SelectionMode = mcsmSingle, 'Default SelectionMode should be mcsmSingle');
    AssertEquals(0, Cal.MaxRangeDays, 'Default MaxRangeDays should be 0');
    AssertTrue(Cal.DisabledWeekDays = [], 'Default DisabledWeekDays should be empty');
    AssertEquals(0, Cal.DisabledDates.Count, 'Default DisabledDates should be empty');
    AssertTrue(not Cal.HasRange, 'Default HasRange should be False');
    AssertTrue(not Cal.SelectingRange, 'Default SelectingRange should be False');
    AssertEquals(0, Cal.RangeDays, 'Default RangeDays should be 0');
    AssertTrue(Cal.RangeColor = clDefault, 'Default RangeColor should be clDefault');
    AssertTrue(Cal.DisabledDateTextColor = clDefault, 'Default DisabledDateTextColor should be clDefault');

    LFM := ComponentToLFMText(Cal);
    AssertTrue(Pos('SelectionMode', LFM) = 0, 'Default LFM should omit SelectionMode');
    AssertTrue(Pos('MaxRangeDays', LFM) = 0, 'Default LFM should omit MaxRangeDays');
    AssertTrue(Pos('DisabledWeekDays', LFM) = 0, 'Default LFM should omit DisabledWeekDays');
    AssertTrue(Pos('DisabledDates', LFM) = 0, 'Default LFM should omit DisabledDates');
    AssertTrue(Pos('RangeStart', LFM) = 0, 'Default LFM should omit RangeStart');
    AssertTrue(Pos('RangeEnd', LFM) = 0, 'Default LFM should omit RangeEnd');
  finally
    Cal.Free;
  end;
end;

procedure TestDisabledDates;
var
  Cal: TCalendarAccess;
  Tracker: TEventTracker;
  Nov10, Nov12, Nov13, Nov14, Nov15: TDateTime;
begin
  Nov10 := EncodeDate(2026, 11, 10);
  Nov12 := EncodeDate(2026, 11, 12);
  Nov13 := EncodeDate(2026, 11, 13);
  Nov14 := EncodeDate(2026, 11, 14);
  Nov15 := EncodeDate(2026, 11, 15);

  Cal := TCalendarAccess.Create(nil);
  Tracker := TEventTracker.Create;
  try
    Cal.DateTime := Nov10;
    Cal.OnChange := @Tracker.HandleChange;
    Cal.OnSelect := @Tracker.HandleSelect;

    Cal.AddDisabledDate(Nov12);
    Cal.AddDisabledDate(Nov12); // duplicate ignored
    AssertEquals(1, Cal.DisabledDates.Count, 'Duplicate disabled date should not be added');
    Cal.DisabledDates.Add('   ');
    Cal.DisabledDates.Add('not-a-date');
    Cal.DisabledDates.Add('2026-11-13');
    Cal.DisabledDates.Add('2026-11-14');

    AssertTrue(Cal.IsDateDisabled(Nov12), 'Nov 12 should be disabled');
    AssertTrue(Cal.IsDateDisabled(Nov13), 'Nov 13 should be disabled');
    AssertTrue(Cal.IsDateDisabled(Nov14), 'Nov 14 should be disabled');
    AssertTrue(not Cal.IsDateDisabled(Nov10), 'Nov 10 should be enabled');
    AssertTrue(Cal.IsDateSelectable(Nov15), 'Nov 15 should be selectable');

    // Clicking disabled date is ignored.
    Tracker.Reset;
    Cal.ClickDay(Nov12);
    AssertDateEquals(Nov10, Cal.DateTime, 'Clicking disabled date must keep DateTime unchanged');
    AssertEquals(0, Tracker.ChangeCount, 'Clicking disabled date must not fire OnChange');
    AssertEquals(0, Tracker.SelectCount, 'Clicking disabled date must not fire OnSelect');

    // Assigning disabled date via DateTime when current date is valid does not overwrite DateTime.
    Cal.DateTime := Nov13;
    AssertDateEquals(Nov10, Cal.DateTime, 'Programmatic DateTime := disabled date must be rejected');

    // Keyboard right from Nov 11 skips Nov 12, 13, 14 and lands on Nov 15!
    Cal.DateTime := EncodeDate(2026, 11, 11);
    Tracker.Reset;
    Cal.SimulateKey(VK_RIGHT);
    AssertDateEquals(Nov15, Cal.DateTime, 'VK_RIGHT should skip consecutive disabled dates');
    AssertEquals(1, Tracker.ChangeCount, 'VK_RIGHT should fire OnChange once');

    // Keyboard left from Nov 15 skips Nov 14, 13, 12 and lands on Nov 11!
    Cal.SimulateKey(VK_LEFT);
    AssertDateEquals(EncodeDate(2026, 11, 11), Cal.DateTime, 'VK_LEFT should skip consecutive disabled dates');

    // Disabling current DateTime snaps to nearest selectable day.
    Cal.DateTime := Nov15;
    Tracker.Reset;
    Cal.AddDisabledDate(Nov15);
    AssertTrue(Cal.IsDateSelectable(Cal.DateTime), 'DateTime should snap to selectable day when disabled');
    AssertDateEquals(EncodeDate(2026, 11, 16), Cal.DateTime, 'Disabling Nov 15 should snap forward to Nov 16');
    AssertEquals(1, Tracker.ChangeCount, 'Snapping DateTime should fire OnChange');

    // Remove and Clear helpers.
    Cal.RemoveDisabledDate(Nov12);
    AssertTrue(Cal.IsDateSelectable(Nov12), 'Removed disabled date should become selectable');
    Cal.ClearDisabledDates;
    AssertEquals(0, Cal.DisabledDates.Count, 'ClearDisabledDates should empty list');
    AssertTrue(Cal.IsDateSelectable(Nov15), 'Nov 15 should be selectable after ClearDisabledDates');
  finally
    Tracker.Free;
    Cal.Free;
  end;
end;

procedure TestDisabledWeekDays;
var
  Cal: TCalendarAccess;
  Tracker: TEventTracker;
  FriNov13, SatNov14, SunNov15, MonNov16: TDateTime;
begin
  // 2026-11-13 = Friday, 14 = Saturday, 15 = Sunday, 16 = Monday
  FriNov13 := EncodeDate(2026, 11, 13);
  SatNov14 := EncodeDate(2026, 11, 14);
  SunNov15 := EncodeDate(2026, 11, 15);
  MonNov16 := EncodeDate(2026, 11, 16);

  Cal := TCalendarAccess.Create(nil);
  Tracker := TEventTracker.Create;
  try
    Cal.DateTime := FriNov13;
    Cal.DisabledWeekDays := [mcwdSaturday, mcwdSunday];
    Cal.OnChange := @Tracker.HandleChange;
    Cal.OnSelect := @Tracker.HandleSelect;

    AssertTrue(Cal.IsDateSelectable(FriNov13), 'Friday should be selectable');
    AssertTrue(Cal.IsDateDisabled(SatNov14), 'Saturday should be disabled');
    AssertTrue(Cal.IsDateDisabled(SunNov15), 'Sunday should be disabled');
    AssertTrue(Cal.IsDateSelectable(MonNov16), 'Monday should be selectable');

    // Click Saturday -> ignored.
    Tracker.Reset;
    Cal.ClickDay(SatNov14);
    AssertDateEquals(FriNov13, Cal.DateTime, 'Click on disabled Saturday must be ignored');
    AssertEquals(0, Tracker.SelectCount, 'No OnSelect on disabled weekday');

    // VK_RIGHT from Friday skips Sat+Sun -> Monday!
    Cal.SimulateKey(VK_RIGHT);
    AssertDateEquals(MonNov16, Cal.DateTime, 'VK_RIGHT on Friday should jump to Monday');

    // VK_LEFT from Monday skips Sun+Sat -> Friday!
    Cal.SimulateKey(VK_LEFT);
    AssertDateEquals(FriNov13, Cal.DateTime, 'VK_LEFT on Monday should jump to Friday');

    // Setting MinDate to Saturday snaps forward to Monday!
    Cal.DateTime := EncodeDate(2026, 11, 10);
    Cal.MinDate := SatNov14;
    AssertDateEquals(MonNov16, Cal.DateTime, 'MinDate on disabled Saturday should snap to Monday');

    // All 7 weekdays disabled must not hang and must ignore clicks/Enter.
    Cal.MinDate := 0;
    Cal.DisabledWeekDays := [mcwdSunday..mcwdSaturday];
    Tracker.Reset;
    Cal.SimulateKey(VK_RIGHT);
    Cal.SimulateKey(VK_RETURN);
    AssertEquals(0, Tracker.SelectCount, 'Enter when all weekdays disabled must not fire OnSelect');
  finally
    Tracker.Free;
    Cal.Free;
  end;
end;

procedure TestRangeSelectionAndMaxRangeDays;
var
  Cal: TCalendarAccess;
  Tracker: TEventTracker;
  Nov10, Nov12, Nov14, Nov15, Nov16, Nov27, Dec02: TDateTime;
  Raised: Boolean;
begin
  Nov10 := EncodeDate(2026, 11, 10);
  Nov12 := EncodeDate(2026, 11, 12);
  Nov14 := EncodeDate(2026, 11, 14);
  Nov15 := EncodeDate(2026, 11, 15);
  Nov16 := EncodeDate(2026, 11, 16);
  Nov27 := EncodeDate(2026, 11, 27);
  Dec02 := EncodeDate(2026, 12, 2);

  Cal := TCalendarAccess.Create(nil);
  Tracker := TEventTracker.Create;
  try
    Cal.DateTime := Nov10;
    Cal.SelectionMode := mcsmRange;
    Cal.MaxRangeDays := 5;
    Cal.OnChange := @Tracker.HandleChange;
    Cal.OnSelect := @Tracker.HandleSelect;

    // Negative MaxRangeDays clamps to 0.
    Cal.MaxRangeDays := -10;
    AssertEquals(0, Cal.MaxRangeDays, 'Negative MaxRangeDays should clamp to 0');
    Cal.MaxRangeDays := 5;

    // Click 1: start range at Nov 10.
    Tracker.Reset;
    Cal.ClickDay(Nov10);
    AssertTrue(Cal.HasRange, 'Click 1 should set HasRange');
    AssertTrue(Cal.SelectingRange, 'Click 1 should enter SelectingRange');
    AssertDateEquals(Nov10, Cal.RangeStart, 'Click 1 RangeStart');
    AssertDateEquals(Nov10, Cal.RangeEnd, 'Click 1 RangeEnd');
    AssertEquals(1, Tracker.ChangeCount, 'Click 1 should fire OnChange');
    AssertEquals(0, Tracker.SelectCount, 'Click 1 should NOT fire OnSelect yet');

    // Hover within MaxRangeDays and outside MaxRangeDays.
    Cal.HoverDay(Nov14);
    Cal.HoverDay(Nov15);
    Cal.SimulateLeave;

    // Click Nov 15 (6 days > MaxRangeDays=5) must be ignored!
    Tracker.Reset;
    Cal.ClickDay(Nov15);
    AssertTrue(Cal.SelectingRange, 'Clicking beyond MaxRangeDays must remain SelectingRange');
    AssertEquals(0, Tracker.SelectCount, 'Clicking beyond MaxRangeDays must not fire OnSelect');

    // Click Nov 14 (5 days <= MaxRangeDays=5) completes range!
    Cal.ClickDay(Nov14);
    AssertTrue(Cal.HasRange, 'Completed range HasRange');
    AssertTrue(not Cal.SelectingRange, 'Completed range SelectingRange=False');
    AssertDateEquals(Nov10, Cal.RangeStart, 'Completed RangeStart');
    AssertDateEquals(Nov14, Cal.RangeEnd, 'Completed RangeEnd');
    AssertEquals(5, Cal.RangeDays, 'Completed RangeDays should be 5');
    AssertEquals(1, Tracker.SelectCount, 'Completing range should fire OnSelect');

    // Reverse click: start at Nov 14, end at Nov 10 -> normalized [Nov 10..Nov 14].
    Tracker.Reset;
    Cal.ClickDay(Nov14);
    AssertTrue(Cal.SelectingRange, 'New range start enters SelectingRange');
    Cal.ClickDay(Nov10);
    AssertTrue(not Cal.SelectingRange, 'Reverse range completes');
    AssertDateEquals(Nov10, Cal.RangeStart, 'Reverse normalized RangeStart');
    AssertDateEquals(Nov14, Cal.RangeEnd, 'Reverse normalized RangeEnd');
    AssertEquals(1, Tracker.SelectCount, 'Reverse range fires OnSelect');

    // Escape during pending range selection cancels and restores previous completed range!
    Tracker.Reset;
    Cal.ClickDay(Nov16);
    AssertTrue(Cal.SelectingRange, 'Pending range started at Nov 16');
    Cal.SimulateKey(VK_ESCAPE);
    AssertTrue(not Cal.SelectingRange, 'Escape cancels SelectingRange');
    AssertTrue(Cal.HasRange, 'Escape restores previous HasRange');
    AssertDateEquals(Nov10, Cal.RangeStart, 'Escape restores previous RangeStart');
    AssertDateEquals(Nov14, Cal.RangeEnd, 'Escape restores previous RangeEnd');

    // Single-day range by clicking same date twice.
    Tracker.Reset;
    Cal.ClickDay(Nov12);
    Cal.ClickDay(Nov12);
    AssertTrue(not Cal.SelectingRange, 'Same-day second click completes');
    AssertDateEquals(Nov12, Cal.RangeStart, 'Single-day RangeStart');
    AssertDateEquals(Nov12, Cal.RangeEnd, 'Single-day RangeEnd');
    AssertEquals(1, Cal.RangeDays, 'Single-day RangeDays');
    AssertEquals(1, Tracker.SelectCount, 'Single-day range fires OnSelect');

    // MaxRangeDays = 1 completes on first click immediately.
    Cal.MaxRangeDays := 1;
    Tracker.Reset;
    Cal.ClickDay(Nov10);
    AssertTrue(not Cal.SelectingRange, 'MaxRangeDays=1 completes immediately');
    AssertDateEquals(Nov10, Cal.RangeStart, 'MaxRangeDays=1 RangeStart');
    AssertDateEquals(Nov10, Cal.RangeEnd, 'MaxRangeDays=1 RangeEnd');
    AssertEquals(1, Tracker.SelectCount, 'MaxRangeDays=1 fires OnSelect immediately');

    // Cross-month range selection via header chevron!
    Cal.MaxRangeDays := 7;
    Cal.DateTime := Nov27;
    Tracker.Reset;
    Cal.ClickDay(Nov27);
    AssertTrue(Cal.SelectingRange, 'Cross-month start Nov 27');
    Cal.ClickHeader(1); // Next month -> December 2026
    AssertTrue(Cal.SelectingRange, 'Header next-month must preserve SelectingRange');
    Cal.ClickDay(Dec02);
    AssertTrue(not Cal.SelectingRange, 'Cross-month range completes in December');
    AssertDateEquals(Nov27, Cal.RangeStart, 'Cross-month RangeStart');
    AssertDateEquals(Dec02, Cal.RangeEnd, 'Cross-month RangeEnd');
    AssertEquals(6, Cal.RangeDays, 'Cross-month RangeDays = 6');
    AssertEquals(1, Tracker.SelectCount, 'Cross-month OnSelect fired');

    // Reducing MaxRangeDays shrinks active range (respecting disabled dates).
    Cal.AddDisabledDate(EncodeDate(2026, 11, 30));
    Cal.MaxRangeDays := 4; // Nov 27 + 3 = Nov 30 (disabled!) -> should shrink to Nov 29!
    AssertDateEquals(Nov27, Cal.RangeStart, 'Shrunk RangeStart');
    AssertDateEquals(EncodeDate(2026, 11, 29), Cal.RangeEnd, 'Shrunk RangeEnd skips disabled Nov 30');
    AssertEquals(3, Cal.RangeDays, 'Shrunk RangeDays = 3');

    // Disabling an endpoint clears the invalidated range.
    Cal.AddDisabledDate(Nov27);
    AssertTrue(not Cal.HasRange, 'Disabling range endpoint must clear range');
    Cal.ClearDisabledDates;

    // Programmatic SetRange / TrySetRange / sequential RangeStart & RangeEnd.
    Cal.MaxRangeDays := 5;
    AssertTrue(not Cal.TrySetRange(Nov10, Nov15), 'TrySetRange exceeding MaxRangeDays returns False');
    AssertTrue(Cal.TrySetRange(Nov14, Nov10), 'TrySetRange inverted normalizes and returns True');
    AssertDateEquals(Nov10, Cal.RangeStart, 'TrySetRange normalized start');
    AssertDateEquals(Nov14, Cal.RangeEnd, 'TrySetRange normalized end');

    Raised := False;
    try
      Cal.SetRange(Nov10, Nov16);
    except
      on Calendar.EInvalidDate do
        Raised := True;
    end;
    AssertTrue(Raised, 'SetRange exceeding MaxRangeDays should raise EInvalidDate');

    // Sequential assignment: RangeStart then RangeEnd.
    Cal.RangeStart := Nov12;
    Cal.RangeEnd := Nov16;
    AssertDateEquals(Nov12, Cal.RangeStart, 'Sequential RangeStart');
    AssertDateEquals(Nov16, Cal.RangeEnd, 'Sequential RangeEnd');
    AssertEquals(5, Cal.RangeDays, 'Sequential RangeDays = 5');

    // Keyboard range selection (Enter + Right + Right + Enter) and Shift+Right.
    Cal.ClearRange;
    AssertTrue(not Cal.HasRange, 'ClearRange clears HasRange');
    Cal.DateTime := Nov10;
    Tracker.Reset;
    Cal.SimulateKey(VK_RETURN);
    AssertTrue(Cal.SelectingRange, 'VK_RETURN starts range');
    Cal.SimulateKey(VK_RIGHT);
    Cal.SimulateKey(VK_RIGHT);
    Cal.SimulateKey(VK_RETURN);
    AssertTrue(not Cal.SelectingRange, 'Second VK_RETURN completes range');
    AssertDateEquals(Nov10, Cal.RangeStart, 'Keyboard RangeStart');
    AssertDateEquals(Nov12, Cal.RangeEnd, 'Keyboard RangeEnd');
    AssertEquals(1, Tracker.SelectCount, 'Keyboard completion fires OnSelect');

    // Shift+Right extends range by 1 day.
    Cal.SimulateKey(VK_RIGHT, [ssShift]);
    AssertDateEquals(Nov10, Cal.RangeStart, 'Shift+Right preserves RangeStart');
    AssertDateEquals(EncodeDate(2026, 11, 13), Cal.RangeEnd, 'Shift+Right extends RangeEnd');

    // Switching back to mcsmSingle clears range.
    Cal.SelectionMode := mcsmSingle;
    AssertTrue(not Cal.HasRange, 'Switching to mcsmSingle clears HasRange');
  finally
    Tracker.Free;
    Cal.Free;
  end;
end;

procedure TestStreamingRoundTrip;
var
  Src, Dst: TCalendarAccess;
  LFM: string;
begin
  Src := TCalendarAccess.Create(nil);
  Dst := TCalendarAccess.Create(nil);
  try
    Src.SelectionMode := mcsmRange;
    Src.MaxRangeDays := 7;
    Src.DisabledWeekDays := [mcwdSunday, mcwdSaturday];
    Src.AddDisabledDate(EncodeDate(2026, 11, 11));
    Src.AddDisabledDate(EncodeDate(2026, 11, 20));
    Src.SetRange(EncodeDate(2026, 11, 12), EncodeDate(2026, 11, 18));
    Src.RangeColor := RGBToColor(220, 235, 255);
    Src.DisabledDateTextColor := RGBToColor(160, 160, 160);

    LFM := ComponentToLFMText(Src);
    AssertTrue(Pos('SelectionMode = mcsmRange', LFM) > 0, 'LFM should serialize SelectionMode');
    AssertTrue(Pos('MaxRangeDays = 7', LFM) > 0, 'LFM should serialize MaxRangeDays');
    AssertTrue(Pos('DisabledWeekDays', LFM) > 0, 'LFM should serialize DisabledWeekDays');
    AssertTrue(Pos('2026-11-11', LFM) > 0, 'LFM should serialize DisabledDates');

    LoadLFMTextInto(LFM, Dst);
    AssertTrue(Dst.SelectionMode = mcsmRange, 'Restored SelectionMode');
    AssertEquals(7, Dst.MaxRangeDays, 'Restored MaxRangeDays');
    AssertTrue(Dst.DisabledWeekDays = [mcwdSunday, mcwdSaturday], 'Restored DisabledWeekDays');
    AssertTrue(Dst.IsDateDisabled(EncodeDate(2026, 11, 11)), 'Restored disabled date 11');
    AssertTrue(Dst.IsDateDisabled(EncodeDate(2026, 11, 20)), 'Restored disabled date 20');
    AssertTrue(Dst.HasRange, 'Restored HasRange');
    AssertDateEquals(EncodeDate(2026, 11, 12), Dst.RangeStart, 'Restored RangeStart');
    AssertDateEquals(EncodeDate(2026, 11, 18), Dst.RangeEnd, 'Restored RangeEnd');
    AssertEquals(7, Dst.RangeDays, 'Restored RangeDays');
    AssertTrue(Dst.RangeColor = RGBToColor(220, 235, 255), 'Restored RangeColor');
    AssertTrue(Dst.DisabledDateTextColor = RGBToColor(160, 160, 160), 'Restored DisabledDateTextColor');
  finally
    Dst.Free;
    Src.Free;
  end;
end;

procedure TestPaintingThemesAndHiDPI;
var
  Cal: TCalendarAccess;
  ThemeMgr: TModernThemeManager;
  Bmp: TBitmap;
  DPIs: array[0..2] of Integer = (96, 144, 192);
  I: Integer;
  StartPt, MidPt, OutPt: TPoint;
  StartCol, MidCol, OutCol: TColor;
begin
  Cal := TCalendarAccess.Create(nil);
  ThemeMgr := TModernThemeManager.Create(nil);
  Bmp := TBitmap.Create;
  try
    Cal.SetBounds(0, 0, 280, 256);
    Cal.BorderVisible := True;
    Cal.SelectionMode := mcsmRange;
    Cal.DisabledWeekDays := [mcwdSunday, mcwdSaturday];
    Cal.AddDisabledDate(EncodeDate(2026, 11, 18));
    Cal.MaxRangeDays := 10;
    Cal.SetRange(EncodeDate(2026, 11, 16), EncodeDate(2026, 11, 20));

    // Render unthemed, Light theme, and Dark theme at 96/144/192 DPI.
    for I := Low(DPIs) to High(DPIs) do
    begin
      Cal.Font.PixelsPerInch := DPIs[I];
      Cal.ThemeManager := nil;
      Cal.Render(Bmp);

      Cal.ThemeManager := ThemeMgr;
      ThemeMgr.ActiveTheme := 'Light';
      Cal.Render(Bmp);

      if DPIs[I] = 96 then
      begin
        // Verify visual distinction between endpoint, interior band, and unselected cell.
        AssertTrue(Cal.FindCellCenter(EncodeDate(2026, 11, 16), StartPt), 'Find start cell');
        AssertTrue(Cal.FindCellCenter(EncodeDate(2026, 11, 17), MidPt), 'Find mid cell');
        AssertTrue(Cal.FindCellCenter(EncodeDate(2026, 11, 25), OutPt), 'Find outside cell');
        // Sample near top of cell (avoiding digit ink in exact center).
        StartCol := Bmp.Canvas.Pixels[StartPt.X, StartPt.Y - 8];
        MidCol := Bmp.Canvas.Pixels[MidPt.X, MidPt.Y - 8];
        OutCol := Bmp.Canvas.Pixels[OutPt.X, OutPt.Y - 8];
        AssertTrue(StartCol <> OutCol, 'Range endpoint fill should differ from normal surface');
        AssertTrue(MidCol <> OutCol, 'Range interior band should differ from normal surface');
        AssertTrue(StartCol <> MidCol, 'Range endpoint fill should differ from interior band');
      end;

      ThemeMgr.ActiveTheme := 'Dark';
      Cal.Render(Bmp);

      // Also render live hover preview during SelectingRange.
      Cal.ClickDay(EncodeDate(2026, 11, 16));
      Cal.HoverDay(EncodeDate(2026, 11, 19));
      Cal.Render(Bmp);
      Cal.SimulateKey(VK_ESCAPE);
    end;
  finally
    Bmp.Free;
    ThemeMgr.Free;
    Cal.Free;
  end;
end;

begin
  Application.Initialize;
  TestDefaultsAndBackwardsCompat;
  TestDisabledDates;
  TestDisabledWeekDays;
  TestRangeSelectionAndMaxRangeDays;
  TestStreamingRoundTrip;
  TestPaintingThemesAndHiDPI;
  WriteLn('ModernCalendarTest: ALL PASSED');
end.
