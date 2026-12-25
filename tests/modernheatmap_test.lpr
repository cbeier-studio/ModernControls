program ModernHeatmapTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, DateUtils, Math, Controls, Graphics,
  Types, Calendar, LCLType, LMessages, ModernThemeManager, ModernPanel,
  ModernCalendarHeatmap, ModernHeatmapBar;

{$R ../icons/moderncalendarheatmap_palette.res}
{$R ../icons/modernheatmapbar_palette.res}

type
  TCalHeatmapAccess = class(TModernCalendarHeatmap)
  public
    SimulatedCanvasScale: Double;
    SimulatedFocused: Boolean;
    function EffectiveCanvasScale: Double; override;
    function IsFocusedForPaint: Boolean; override;
    procedure Render(Bitmap: TBitmap);
    procedure SimulateMove(X, Y: Integer);
    procedure SimulateDown(X, Y: Integer);
    procedure SimulateUp(X, Y: Integer);
    procedure SimulateLeave;
    procedure SimulateKey(Key: Word);
    function QueryHint(X, Y: Integer; out CursorRect: TRect): string;
  end;

  TBarHeatmapAccess = class(TModernHeatmapBar)
  public
    SimulatedCanvasScale: Double;
    SimulatedFocused: Boolean;
    function EffectiveCanvasScale: Double; override;
    function IsFocusedForPaint: Boolean; override;
    procedure Render(Bitmap: TBitmap);
    procedure SimulateMove(X, Y: Integer);
    procedure SimulateDown(X, Y: Integer);
    procedure SimulateUp(X, Y: Integer);
    procedure SimulateLeave;
    procedure SimulateKey(Key: Word);
    function QueryHint(X, Y: Integer; out CursorRect: TRect): string;
  end;

  TTestEvents = class
  public
    CalClickCount: Integer;
    CalClickedDate: TDateTime;
    CalClickedValue: Double;
    CalSelectionChanges: Integer;
    CalHintOverride: string;
    CalColorOverrideDate: TDateTime;
    CalColorOverride: TColor;

    BarClickCount: Integer;
    BarClickedIndex: Integer;
    BarClickedCaption: string;
    BarSelectionChanges: Integer;
    BarHintOverride: string;
    BarColorOverrideIdx: Integer;
    BarColorOverride: TColor;

    procedure OnCalDayClick(Sender: TObject; ADate: TDateTime; AValue: Double);
    procedure OnCalDayHint(Sender: TObject; ADate: TDateTime; AValue: Double;
      var HintText: string);
    procedure OnCalGetColor(Sender: TObject; ADate: TDateTime; AValue: Double;
      ALevel: Integer; var CellColor: TColor);
    procedure OnCalSelChange(Sender: TObject);

    procedure OnBarBlockClick(Sender: TObject; Index: Integer; Item: TModernHeatmapBarItem);
    procedure OnBarBlockHint(Sender: TObject; Index: Integer; Item: TModernHeatmapBarItem;
      var HintText: string);
    procedure OnBarGetColor(Sender: TObject; Index: Integer; AValue: Double;
      ALevel: Integer; var BlockColor: TColor);
    procedure OnBarSelChange(Sender: TObject);
  end;

function TCalHeatmapAccess.EffectiveCanvasScale: Double;
begin
  if SimulatedCanvasScale > 0 then
    Result := SimulatedCanvasScale
  else
    Result := inherited EffectiveCanvasScale;
end;

function TCalHeatmapAccess.IsFocusedForPaint: Boolean;
begin
  Result := SimulatedFocused or inherited IsFocusedForPaint;
end;

procedure TCalHeatmapAccess.Render(Bitmap: TBitmap);
begin
  Bitmap.SetSize(Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TCalHeatmapAccess.SimulateMove(X, Y: Integer);
begin
  MouseMove([], X, Y);
end;

procedure TCalHeatmapAccess.SimulateDown(X, Y: Integer);
begin
  MouseDown(mbLeft, [ssLeft], X, Y);
end;

procedure TCalHeatmapAccess.SimulateUp(X, Y: Integer);
begin
  MouseUp(mbLeft, [], X, Y);
end;

procedure TCalHeatmapAccess.SimulateLeave;
begin
  MouseLeave;
end;

procedure TCalHeatmapAccess.SimulateKey(Key: Word);
var
  K: Word;
begin
  K := Key;
  KeyDown(K, []);
end;

function TCalHeatmapAccess.QueryHint(X, Y: Integer; out CursorRect: TRect): string;
var
  Info: THintInfo;
  Msg: TCMHintShow;
begin
  FillChar(Info, SizeOf(Info), 0);
  Info.HintControl := Self;
  Info.CursorPos := Point(X, Y);
  Info.HintStr := Hint;
  FillChar(Msg, SizeOf(Msg), 0);
  Msg.Msg := CM_HINTSHOW;
  Msg.HintInfo := @Info;
  Dispatch(Msg);
  CursorRect := Info.CursorRect;
  Result := Info.HintStr;
end;

function TBarHeatmapAccess.EffectiveCanvasScale: Double;
begin
  if SimulatedCanvasScale > 0 then
    Result := SimulatedCanvasScale
  else
    Result := inherited EffectiveCanvasScale;
end;

function TBarHeatmapAccess.IsFocusedForPaint: Boolean;
begin
  Result := SimulatedFocused or inherited IsFocusedForPaint;
end;

procedure TBarHeatmapAccess.Render(Bitmap: TBitmap);
begin
  Bitmap.SetSize(Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TBarHeatmapAccess.SimulateMove(X, Y: Integer);
begin
  MouseMove([], X, Y);
end;

procedure TBarHeatmapAccess.SimulateDown(X, Y: Integer);
begin
  MouseDown(mbLeft, [ssLeft], X, Y);
end;

procedure TBarHeatmapAccess.SimulateUp(X, Y: Integer);
begin
  MouseUp(mbLeft, [], X, Y);
end;

procedure TBarHeatmapAccess.SimulateLeave;
begin
  MouseLeave;
end;

procedure TBarHeatmapAccess.SimulateKey(Key: Word);
var
  K: Word;
begin
  K := Key;
  KeyDown(K, []);
end;

function TBarHeatmapAccess.QueryHint(X, Y: Integer; out CursorRect: TRect): string;
var
  Info: THintInfo;
  Msg: TCMHintShow;
begin
  FillChar(Info, SizeOf(Info), 0);
  Info.HintControl := Self;
  Info.CursorPos := Point(X, Y);
  Info.HintStr := Hint;
  FillChar(Msg, SizeOf(Msg), 0);
  Msg.Msg := CM_HINTSHOW;
  Msg.HintInfo := @Info;
  Dispatch(Msg);
  CursorRect := Info.CursorRect;
  Result := Info.HintStr;
end;

procedure TTestEvents.OnCalDayClick(Sender: TObject; ADate: TDateTime; AValue: Double);
begin
  Inc(CalClickCount);
  CalClickedDate := ADate;
  CalClickedValue := AValue;
end;

procedure TTestEvents.OnCalDayHint(Sender: TObject; ADate: TDateTime;
  AValue: Double; var HintText: string);
begin
  if CalHintOverride <> '' then
    HintText := CalHintOverride + FormatDateTime('yyyy-mm-dd', ADate);
end;

procedure TTestEvents.OnCalGetColor(Sender: TObject; ADate: TDateTime;
  AValue: Double; ALevel: Integer; var CellColor: TColor);
begin
  if (CalColorOverrideDate <> 0) and (Trunc(ADate) = Trunc(CalColorOverrideDate)) then
    CellColor := CalColorOverride;
end;

procedure TTestEvents.OnCalSelChange(Sender: TObject);
begin
  Inc(CalSelectionChanges);
end;

procedure TTestEvents.OnBarBlockClick(Sender: TObject; Index: Integer;
  Item: TModernHeatmapBarItem);
begin
  Inc(BarClickCount);
  BarClickedIndex := Index;
  if Item <> nil then
    BarClickedCaption := Item.Caption
  else
    BarClickedCaption := '';
end;

procedure TTestEvents.OnBarBlockHint(Sender: TObject; Index: Integer;
  Item: TModernHeatmapBarItem; var HintText: string);
begin
  if BarHintOverride <> '' then
    HintText := BarHintOverride + IntToStr(Index);
end;

procedure TTestEvents.OnBarGetColor(Sender: TObject; Index: Integer;
  AValue: Double; ALevel: Integer; var BlockColor: TColor);
begin
  if (BarColorOverrideIdx >= 0) and (Index = BarColorOverrideIdx) then
    BlockColor := BarColorOverride;
end;

procedure TTestEvents.OnBarSelChange(Sender: TObject);
begin
  Inc(BarSelectionChanges);
end;

procedure Check(Condition: Boolean; const Msg: string);
begin
  if not Condition then
    raise Exception.Create(Msg);
end;

procedure TestPaletteResources;
const
  Names: array[0..5] of string = (
    'TMODERNCALENDARHEATMAP',
    'TMODERNCALENDARHEATMAP_150',
    'TMODERNCALENDARHEATMAP_200',
    'TMODERNHEATMAPBAR',
    'TMODERNHEATMAPBAR_150',
    'TMODERNHEATMAPBAR_200'
  );
  ExpectedSizes: array[0..5] of Integer = (24, 36, 48, 24, 36, 48);
var
  I: Integer;
  Stream: TResourceStream;
  Img: TPortableNetworkGraphic;
begin
  for I := Low(Names) to High(Names) do
  begin
    Stream := TResourceStream.Create(HInstance, Names[I], RT_RCDATA);
    Img := TPortableNetworkGraphic.Create;
    try
      Img.LoadFromStream(Stream);
      Check((Img.Width = ExpectedSizes[I]) and (Img.Height = ExpectedSizes[I]),
        Format('Palette icon %s size mismatch: got %dx%d expected %dx%d',
          [Names[I], Img.Width, Img.Height, ExpectedSizes[I], ExpectedSizes[I]]));
    finally
      Img.Free;
      Stream.Free;
    end;
  end;
end;

procedure TestCalendarDatesAndLeapYears;
var
  HM: TCalHeatmapAccess;
  D, HitD: TDateTime;
  R28, R29, RMar1: TRect;
begin
  HM := TCalHeatmapAccess.Create(nil);
  try
    // Default MaxDate = 0 resolves to today; rolling 1-year window
    Check(HM.MinDate = 0, 'Default MinDate must be 0');
    Check(HM.MaxDate = 0, 'Default MaxDate must be 0');
    Check(Trunc(HM.EffectiveMaxDate) = Trunc(Date), 'Default EffectiveMaxDate must be today');
    Check((HM.DayCount = 365) or (HM.DayCount = 366),
      'Default rolling year must be 365 or 366 days, got ' + IntToStr(HM.DayCount));

    // Leap year 2024: 366 days, includes Feb 29
    HM.SetYear(2024);
    Check(HM.DayCount = 366, 'Leap year 2024 must have 366 days, got ' + IntToStr(HM.DayCount));
    Check(HM.WeekCount = 53, '2024 with Sunday start must span 53 weeks, got ' + IntToStr(HM.WeekCount));
    HM.SetBounds(0, 0, 900, 200);
    R28 := HM.DateRect(EncodeDate(2024, 2, 28));
    R29 := HM.DateRect(EncodeDate(2024, 2, 29));
    RMar1 := HM.DateRect(EncodeDate(2024, 3, 1));
    Check((R29.Right > R29.Left) and (R29.Bottom > R29.Top), '2024-02-29 must have non-empty rect');
    Check(R29.Top > R28.Top, '2024-02-29 (Thu) must be below 2024-02-28 (Wed) in horizontal mode');
    Check(RMar1.Top > R29.Top, '2024-03-01 (Fri) must be below 2024-02-29 (Thu)');
    Check(HM.DateAt((R29.Left + R29.Right) div 2, (R29.Top + R29.Bottom) div 2, HitD),
      'DateAt must hit 2024-02-29');
    Check(Trunc(HitD) = Trunc(EncodeDate(2024, 2, 29)), 'DateAt hit mismatch for leap day');

    // Non-leap year 2025: 365 days
    HM.SetYear(2025);
    Check(HM.DayCount = 365, 'Non-leap year 2025 must have 365 days');

    // Rolling year ending on leap day 2024-02-29 -> 2023-03-01..2024-02-29 (366 days)
    HM.ResetDateRange;
    HM.MaxDate := EncodeDate(2024, 2, 29);
    Check(Trunc(HM.EffectiveMinDate) = Trunc(EncodeDate(2023, 3, 1)),
      'Rolling year ending 2024-02-29 must start 2023-03-01');
    Check(HM.DayCount = 366, 'Rolling year ending 2024-02-29 must have 366 days');

    // Rolling year ending 2025-02-28 -> 2024-02-29..2025-02-28 (366 days)
    HM.MaxDate := EncodeDate(2025, 2, 28);
    Check(Trunc(HM.EffectiveMinDate) = Trunc(EncodeDate(2024, 2, 29)),
      'Rolling year ending 2025-02-28 must start 2024-02-29');
    Check(HM.DayCount = 366, 'Rolling year crossing Feb 29 must have 366 days');

    // Reversed SetDateRange normalizes Min <= Max
    HM.SetDateRange(EncodeDate(2024, 6, 15), EncodeDate(2024, 1, 1));
    Check(Trunc(HM.EffectiveMinDate) = Trunc(EncodeDate(2024, 1, 1)), 'Normalized MinDate');
    Check(Trunc(HM.EffectiveMaxDate) = Trunc(EncodeDate(2024, 6, 15)), 'Normalized MaxDate');

    // Values API
    HM.ClearValues;
    D := EncodeDate(2024, 2, 29);
    HM.SetValue(D, 5, 'Leap day peak');
    Check(HM.HasValue(D), 'HasValue after SetValue');
    Check(Abs(HM.GetValue(D) - 5.0) < 1e-6, 'GetValue after SetValue');
    HM.AddValue(D, 3);
    Check(Abs(HM.Values[D] - 8.0) < 1e-6, 'AddValue must accumulate');
    Check(HM.Hints[D] = 'Leap day peak', 'AddValue must preserve existing hint');
    Check(HM.ValueLevel(0) = 0, 'Level for 0');
    Check(HM.ValueLevel(2) = 1, 'Level for 2/8');
    Check(HM.ValueLevel(4) = 2, 'Level for 4/8');
    Check(HM.ValueLevel(6) = 3, 'Level for 6/8');
    Check(HM.ValueLevel(8) = 4, 'Level for 8/8');
    HM.RemoveValue(D);
    Check(not HM.HasValue(D), 'RemoveValue must remove entry');
  finally
    HM.Free;
  end;
end;

procedure TestCalendarOrientationAxesInteractionAndStreaming;
var
  HM, Loaded: TCalHeatmapAccess;
  Events: TTestEvents;
  TM: TModernThemeManager;
  D1, D2, D3, HitD: TDateTime;
  R1, R2, R3, HintR: TRect;
  LightL0, DarkL0, LightL4, DarkL4, CustomCol, ContCol: TColor;
  BinStream, TextStream, ReloadStream: TMemoryStream;
  LfmText, Tip: string;
  Bmp: TBitmap;
  HostForm: TForm;
  W96, H96, W144, H144, W192, H192: Integer;
begin
  RegisterClass(TModernCalendarHeatmap);
  HostForm := TForm.CreateNew(nil);
  HM := TCalHeatmapAccess.Create(nil);
  Loaded := TCalHeatmapAccess.Create(nil);
  Events := TTestEvents.Create;
  TM := TModernThemeManager.Create(nil);
  BinStream := TMemoryStream.Create;
  TextStream := TMemoryStream.Create;
  ReloadStream := TMemoryStream.Create;
  Bmp := TBitmap.Create;
  try
    HM.SetYear(2024);
    HM.SetBounds(0, 0, 900, 900);
    D1 := EncodeDate(2024, 1, 7);  // Sunday
    D2 := EncodeDate(2024, 1, 13); // Saturday (same week)
    D3 := EncodeDate(2024, 12, 29); // Last week Sunday

    // Horizontal normal
    R1 := HM.DateRect(D1);
    R2 := HM.DateRect(D2);
    R3 := HM.DateRect(D3);
    Check(R1.Left = R2.Left, 'Same week same column in horizontal');
    Check(R1.Top < R2.Top, 'Sunday above Saturday in horizontal');
    Check(R1.Left < R3.Left, 'Jan left of Dec in horizontal');

    // ReverseWeeks in horizontal
    HM.ReverseWeeks := True;
    R1 := HM.DateRect(D1);
    R3 := HM.DateRect(D3);
    Check(R1.Left > R3.Left, 'ReverseWeeks puts Dec left of Jan');
    Check(HM.DateAt((R3.Left + R3.Right) div 2, (R3.Top + R3.Bottom) div 2, HitD) and
      (Trunc(HitD) = Trunc(D3)), 'Hit-test matches ReverseWeeks');
    HM.ReverseWeeks := False;

    // ReverseDays in horizontal
    HM.ReverseDays := True;
    R1 := HM.DateRect(D1);
    R2 := HM.DateRect(D2);
    Check(R1.Top > R2.Top, 'ReverseDays puts Saturday above Sunday');
    Check(HM.DateAt((R2.Left + R2.Right) div 2, (R2.Top + R2.Bottom) div 2, HitD) and
      (Trunc(HitD) = Trunc(D2)), 'Hit-test matches ReverseDays');
    HM.ReverseDays := False;

    // Vertical orientation (transposed axes!)
    HM.Orientation := mchoVertical;
    R1 := HM.DateRect(D1);
    R2 := HM.DateRect(D2);
    R3 := HM.DateRect(D3);
    Check(R1.Top = R2.Top, 'Same week same row in vertical');
    Check(R1.Left < R2.Left, 'Sunday left of Saturday in vertical');
    Check(R1.Top < R3.Top, 'Jan above Dec in vertical');
    Check(HM.DateAt((R2.Left + R2.Right) div 2, (R2.Top + R2.Bottom) div 2, HitD) and
      (Trunc(HitD) = Trunc(D2)), 'Hit-test matches vertical orientation');

    // Vertical + ReverseWeeks + ReverseDays
    HM.ReverseWeeks := True;
    HM.ReverseDays := True;
    R1 := HM.DateRect(D1);
    R2 := HM.DateRect(D2);
    R3 := HM.DateRect(D3);
    Check(R1.Top > R3.Top, 'Vertical ReverseWeeks puts Dec above Jan');
    Check(R1.Left > R2.Left, 'Vertical ReverseDays puts Saturday left of Sunday');
    Check(HM.DateAt((R3.Left + R3.Right) div 2, (R3.Top + R3.Bottom) div 2, HitD) and
      (Trunc(HitD) = Trunc(D3)), 'Hit-test matches vertical reversed');
    HM.ReverseWeeks := False;
    HM.ReverseDays := False;
    HM.Orientation := mchoHorizontal;

    // ThemeManager Light vs Dark + Custom colors + Continuous scale
    HM.ThemeManager := TM;
    TM.ActiveTheme := 'Light';
    HM.ShowBorder := True;
    LightL0 := HM.EffectiveLevelColor(0);
    LightL4 := HM.EffectiveLevelColor(4);
    TM.ActiveTheme := 'Dark';
    DarkL0 := HM.EffectiveLevelColor(0);
    DarkL4 := HM.EffectiveLevelColor(4);
    Check(LightL0 <> DarkL0, 'Empty cell color must adapt to Dark theme');
    Check(LightL4 <> DarkL4, 'Intensity ramp must adapt to Dark theme');

    // Custom override
    HM.Level4Color := clFuchsia;
    Check(HM.EffectiveLevelColor(4) = ColorToRGB(clFuchsia), 'Custom Level4Color override');
    HM.ResetColors;
    Check(HM.EffectiveLevelColor(4) = DarkL4, 'ResetColors restores theme ramp');

    // Continuous mode + OnGetCellColor
    HM.SetValue(D1, 5);
    HM.SetValue(D2, 10);
    HM.ScaleMode := mchsContinuous;
    ContCol := HM.EffectiveDayColor(D1);
    Check(ContCol <> HM.EffectiveLevelColor(0), 'Continuous mode computes non-empty color');
    Events.CalColorOverrideDate := D1;
    Events.CalColorOverride := clYellow;
    HM.OnGetCellColor := @Events.OnCalGetColor;
    CustomCol := HM.EffectiveDayColor(D1);
    Check(CustomCol = clYellow, 'OnGetCellColor overrides cell color');
    HM.OnGetCellColor := nil;
    HM.ScaleMode := mchsDiscrete;

    // Mouse hover, click, hints, keyboard navigation
    HM.OnDayClick := @Events.OnCalDayClick;
    HM.OnDayHint := @Events.OnCalDayHint;
    HM.OnSelectionChange := @Events.OnCalSelChange;
    R1 := HM.DateRect(D1);
    HM.SimulateMove((R1.Left + R1.Right) div 2, (R1.Top + R1.Bottom) div 2);
    Check(Trunc(HM.HotDate) = Trunc(D1), 'MouseMove updates HotDate');
    Tip := HM.QueryHint((R1.Left + R1.Right) div 2, (R1.Top + R1.Bottom) div 2, HintR);
    Check(Pos('5', Tip) > 0, 'Default hint includes value: ' + Tip);
    Events.CalHintOverride := 'Custom:';
    Tip := HM.QueryHint((R1.Left + R1.Right) div 2, (R1.Top + R1.Bottom) div 2, HintR);
    Check(Tip = 'Custom:2024-01-07', 'OnDayHint overrides hint text');

    HM.SimulateDown((R1.Left + R1.Right) div 2, (R1.Top + R1.Bottom) div 2);
    HM.SimulateUp((R1.Left + R1.Right) div 2, (R1.Top + R1.Bottom) div 2);
    Check((Events.CalClickCount = 1) and (Trunc(Events.CalClickedDate) = Trunc(D1)),
      'Mouse click fires OnDayClick');
    Check(Trunc(HM.SelectedDate) = Trunc(D1), 'Click selects day');

    HM.SimulateKey(VK_DOWN);
    Check(Trunc(HM.SelectedDate) = Trunc(D1) + 1, 'VK_DOWN moves +1 day');
    HM.SimulateKey(VK_RIGHT);
    Check(Trunc(HM.SelectedDate) = Trunc(D1) + 8, 'VK_RIGHT moves +7 days');
    HM.SimulateKey(VK_RETURN);
    Check(Events.CalClickCount = 2, 'VK_RETURN activates selected day');
    HM.SimulateLeave;
    Check(HM.HotDate = 0, 'MouseLeave clears HotDate');

    // HiDPI preferred size scaling (96, 144, 192 DPI) + 2x canvas scale paint
    HM.Parent := HostForm;
    HostForm.PixelsPerInch := 96;
    HostForm.Font.PixelsPerInch := 96;
    HM.InvalidatePreferredSize;
    HM.GetPreferredSize(W96, H96);
    HostForm.PixelsPerInch := 144;
    HostForm.Font.PixelsPerInch := 144;
    HM.InvalidatePreferredSize;
    HM.GetPreferredSize(W144, H144);
    HostForm.PixelsPerInch := 192;
    HostForm.Font.PixelsPerInch := 192;
    HM.InvalidatePreferredSize;
    HM.GetPreferredSize(W192, H192);
    Check((W144 > W96) and (H144 > H96),
      Format('144 DPI preferred size scales up (%dx%d vs %dx%d)', [W144, H144, W96, H96]));
    Check((W192 > W144) and (H192 > H144),
      Format('192 DPI preferred size scales up (%dx%d vs %dx%d)', [W192, H192, W144, H144]));
    HostForm.PixelsPerInch := 96;
    HostForm.Font.PixelsPerInch := 96;
    HM.InvalidatePreferredSize;
    HM.Parent := nil;

    HM.SimulatedCanvasScale := 2.0;
    HM.SimulatedFocused := True;
    HM.SetBounds(0, 0, W96, H96);
    HM.Render(Bmp);
    Check((Bmp.Width = W96) and (Bmp.Height = H96), '2x paint succeeded');

    // Streaming round-trip
    HM.Name := 'CalHM';
    HM.Orientation := mchoVertical;
    HM.ReverseWeeks := True;
    HM.ReverseDays := True;
    HM.FirstDayOfWeek := dowMonday;
    HM.ColorScheme := mchcPurple;
    HM.Level2Color := clTeal;
    HM.ShowBorder := True;
    HM.DisplayFormat := '%.0f obs';
    HM.BorderSpacing.Around := 6;
    HM.Constraints.MinWidth := 120;
    HM.ThemeManager := nil;
    BinStream.WriteComponent(HM);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
    Check(Pos('Orientation = mchoVertical', LfmText) > 0, 'LFM stores Orientation');
    Check(Pos('ReverseWeeks = True', LfmText) > 0, 'LFM stores ReverseWeeks');
    Check(Pos('ColorScheme = mchcPurple', LfmText) > 0, 'LFM stores ColorScheme');

    TextStream.Position := 0;
    ObjectTextToBinary(TextStream, ReloadStream);
    ReloadStream.Position := 0;
    ReloadStream.ReadComponent(Loaded);
    Check(Loaded.Orientation = mchoVertical, 'Reloaded Orientation');
    Check(Loaded.ReverseWeeks and Loaded.ReverseDays, 'Reloaded Reverse flags');
    Check(Loaded.FirstDayOfWeek = dowMonday, 'Reloaded FirstDayOfWeek');
    Check(Loaded.ColorScheme = mchcPurple, 'Reloaded ColorScheme');
    Check(Loaded.Level2Color = clTeal, 'Reloaded Level2Color');
    Check(Trunc(Loaded.MinDate) = Trunc(EncodeDate(2024, 1, 1)), 'Reloaded MinDate');
    Check(Trunc(Loaded.MaxDate) = Trunc(EncodeDate(2024, 12, 31)), 'Reloaded MaxDate');
    Check(Loaded.BorderSpacing.Around = 6, 'Reloaded BorderSpacing');
    Check(Loaded.Constraints.MinWidth = 120, 'Reloaded Constraints');
  finally
    Bmp.Free;
    ReloadStream.Free;
    TextStream.Free;
    BinStream.Free;
    TM.Free;
    Events.Free;
    Loaded.Free;
    HM.Free;
    HostForm.Free;
  end;
end;

procedure TestHeatmapBar;
var
  Bar, Loaded: TBarHeatmapAccess;
  Events: TTestEvents;
  TM: TModernThemeManager;
  R0, RLast, HintR: TRect;
  BinStream, TextStream, ReloadStream: TMemoryStream;
  LfmText, Tip: string;
  LightL0, DarkL0: TColor;
  Bmp: TBitmap;
  HostForm: TForm;
  W96, H96, W144, H144, W192, H192: Integer;
begin
  RegisterClass(TModernHeatmapBar);
  HostForm := TForm.CreateNew(nil);
  Bar := TBarHeatmapAccess.Create(nil);
  Loaded := TBarHeatmapAccess.Create(nil);
  Events := TTestEvents.Create;
  TM := TModernThemeManager.Create(nil);
  BinStream := TMemoryStream.Create;
  TextStream := TMemoryStream.Create;
  ReloadStream := TMemoryStream.Create;
  Bmp := TBitmap.Create;
  try
    // Defaults & BlockCount-only mode
    Check(Bar.BlockCount = 12, 'Default BlockCount must be 12');
    Bar.BlockCount := 6;
    Check(Bar.BlockCount = 6, 'Set BlockCount to 6');
    Bar.Values[0] := 10;
    Bar.Values[5] := 40;
    Bar.Labels[0] := 'Site A';
    Bar.Labels[5] := 'Site F';
    Check(Bar.Items.Count = 6, 'Lazy materialization preserves BlockCount');
    Check(Bar.ValueLevel(10) = 1, '10/40 = Level 1');
    Check(Bar.ValueLevel(40) = 4, '40/40 = Level 4');

    // SetValues & SetLabels helpers
    Bar.SetValues([0, 5, 10, 15, 20]);
    Bar.SetLabels(['A', 'B', 'C', 'D', 'E']);
    Check(Bar.BlockCount = 5, 'SetValues updates BlockCount');
    Check(Abs(Bar.TotalDataValue - 50.0) < 1e-6, 'TotalDataValue');
    Check(Abs(Bar.MaxDataValue - 20.0) < 1e-6, 'MaxDataValue');

    // Horizontal normal vs Reverse
    Bar.SetBounds(0, 0, 300, 120);
    R0 := Bar.BlockRect(0);
    RLast := Bar.BlockRect(4);
    Check(R0.Left < RLast.Left, 'Horizontal normal: block 0 left of block 4');
    Check(Bar.BlockAt((R0.Left + R0.Right) div 2, (R0.Top + R0.Bottom) div 2) = 0,
      'BlockAt horizontal block 0');

    Bar.Reverse := True;
    R0 := Bar.BlockRect(0);
    RLast := Bar.BlockRect(4);
    Check(R0.Left > RLast.Left, 'Horizontal Reverse: block 0 right of block 4');
    Check(Bar.BlockAt((RLast.Left + RLast.Right) div 2, (RLast.Top + RLast.Bottom) div 2) = 4,
      'BlockAt horizontal reversed block 4');
    Bar.Reverse := False;

    // Vertical orientation + Reverse
    Bar.Orientation := mhboVertical;
    Bar.SetBounds(0, 0, 160, 240);
    R0 := Bar.BlockRect(0);
    RLast := Bar.BlockRect(4);
    Check(R0.Top < RLast.Top, 'Vertical normal: block 0 above block 4');
    Check(Bar.BlockAt((RLast.Left + RLast.Right) div 2, (RLast.Top + RLast.Bottom) div 2) = 4,
      'BlockAt vertical block 4');

    Bar.Reverse := True;
    R0 := Bar.BlockRect(0);
    RLast := Bar.BlockRect(4);
    Check(R0.Top > RLast.Top, 'Vertical Reverse: block 0 below block 4');
    Check(Bar.BlockAt((R0.Left + R0.Right) div 2, (R0.Top + R0.Bottom) div 2) = 0,
      'BlockAt vertical reversed block 0');
    Bar.Reverse := False;

    // StretchBlocks in horizontal mode fills width evenly
    Bar.Orientation := mhboHorizontal;
    Bar.StretchBlocks := True;
    Bar.Padding := 0;
    Bar.BlockSpacing := 2;
    Bar.SetBounds(0, 0, 208, 60);
    R0 := Bar.BlockRect(0);
    RLast := Bar.BlockRect(4);
    Check(R0.Left = 0, 'Stretched first block starts at left');
    Check(RLast.Right = 208, 'Stretched last block reaches right edge, got ' + IntToStr(RLast.Right));
    Bar.StretchBlocks := False;

    // ThemeManager Light/Dark & per-block color override
    Bar.ThemeManager := TM;
    TM.ActiveTheme := 'Light';
    Bar.ShowBorder := True;
    LightL0 := Bar.EffectiveLevelColor(0);
    TM.ActiveTheme := 'Dark';
    DarkL0 := Bar.EffectiveLevelColor(0);
    Check(LightL0 <> DarkL0, 'Bar EmptyColor adapts to Dark theme');
    Bar.Items[2].Color := clAqua;
    Check(Bar.EffectiveBlockColor(2) = ColorToRGB(clAqua), 'Per-item Color override');
    Bar.Items[2].Color := clDefault;

    Events.BarColorOverrideIdx := 1;
    Events.BarColorOverride := clLime;
    Bar.OnGetBlockColor := @Events.OnBarGetColor;
    Check(Bar.EffectiveBlockColor(1) = clLime, 'OnGetBlockColor override');
    Bar.OnGetBlockColor := nil;

    // Interaction: hover, click, hint, keyboard
    Bar.OnBlockClick := @Events.OnBarBlockClick;
    Bar.OnBlockHint := @Events.OnBarBlockHint;
    Bar.OnSelectionChange := @Events.OnBarSelChange;
    R0 := Bar.BlockRect(2);
    Bar.SimulateMove((R0.Left + R0.Right) div 2, (R0.Top + R0.Bottom) div 2);
    Check(Bar.HotIndex = 2, 'MouseMove updates HotIndex');
    Tip := Bar.QueryHint((R0.Left + R0.Right) div 2, (R0.Top + R0.Bottom) div 2, HintR);
    Check(Tip = 'C: 10', 'Default block hint text, got: ' + Tip);
    Events.BarHintOverride := 'Tip#';
    Tip := Bar.QueryHint((R0.Left + R0.Right) div 2, (R0.Top + R0.Bottom) div 2, HintR);
    Check(Tip = 'Tip#2', 'OnBlockHint override');

    Bar.SimulateDown((R0.Left + R0.Right) div 2, (R0.Top + R0.Bottom) div 2);
    Bar.SimulateUp((R0.Left + R0.Right) div 2, (R0.Top + R0.Bottom) div 2);
    Check((Events.BarClickCount = 1) and (Events.BarClickedIndex = 2) and
      (Events.BarClickedCaption = 'C'), 'Click fires OnBlockClick');
    Check(Bar.SelectedIndex = 2, 'Click updates SelectedIndex');

    Bar.SimulateKey(VK_RIGHT);
    Check(Bar.SelectedIndex = 3, 'VK_RIGHT moves selection');
    Bar.SimulateKey(VK_RETURN);
    Check((Events.BarClickCount = 2) and (Events.BarClickedIndex = 3), 'VK_RETURN triggers click');
    Bar.SimulateLeave;
    Check(Bar.HotIndex = -1, 'MouseLeave clears HotIndex');

    // HiDPI preferred size scaling & 2x render
    Bar.ShowLegend := True;
    Bar.ShowValues := True;
    Bar.Parent := HostForm;
    HostForm.PixelsPerInch := 96;
    HostForm.Font.PixelsPerInch := 96;
    Bar.InvalidatePreferredSize;
    Bar.GetPreferredSize(W96, H96);
    HostForm.PixelsPerInch := 144;
    HostForm.Font.PixelsPerInch := 144;
    Bar.InvalidatePreferredSize;
    Bar.GetPreferredSize(W144, H144);
    HostForm.PixelsPerInch := 192;
    HostForm.Font.PixelsPerInch := 192;
    Bar.InvalidatePreferredSize;
    Bar.GetPreferredSize(W192, H192);
    Check((W144 > W96) and (H144 > H96), 'Bar 144 DPI preferred size scales up');
    Check((W192 > W144) and (H192 > H144), 'Bar 192 DPI preferred size scales up');
    HostForm.PixelsPerInch := 96;
    HostForm.Font.PixelsPerInch := 96;
    Bar.InvalidatePreferredSize;
    Bar.Parent := nil;

    Bar.SimulatedCanvasScale := 2.0;
    Bar.SimulatedFocused := True;
    Bar.SetBounds(0, 0, W96, H96);
    Bar.Render(Bmp);
    Check((Bmp.Width = W96) and (Bmp.Height = H96), 'Bar 2x render succeeded');

    // Streaming round-trip with Items
    Bar.Name := 'BarHM';
    Bar.Orientation := mhboVertical;
    Bar.Reverse := True;
    Bar.LabelPosition := mhlpBefore;
    Bar.ColorScheme := mhbcOrange;
    Bar.ShowLegend := True;
    Bar.ThemeManager := nil;
    BinStream.WriteComponent(Bar);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
    Check(Pos('Orientation = mhboVertical', LfmText) > 0, 'Bar LFM stores Orientation');
    Check(Pos('Reverse = True', LfmText) > 0, 'Bar LFM stores Reverse');
    Check(Pos('BlockCount =', LfmText) = 0, 'Bar LFM omits redundant BlockCount when Items present');

    TextStream.Position := 0;
    ObjectTextToBinary(TextStream, ReloadStream);
    ReloadStream.Position := 0;
    ReloadStream.ReadComponent(Loaded);
    Check(Loaded.BlockCount = 5, 'Reloaded BlockCount from Items');
    Check(Loaded.Labels[4] = 'E', 'Reloaded item caption');
    Check(Abs(Loaded.Values[4] - 20.0) < 1e-6, 'Reloaded item value');
    Check(Loaded.Orientation = mhboVertical, 'Reloaded Orientation');
    Check(Loaded.Reverse, 'Reloaded Reverse');
    Check(Loaded.LabelPosition = mhlpBefore, 'Reloaded LabelPosition');
    Check(Loaded.ColorScheme = mhbcOrange, 'Reloaded ColorScheme');

    // Streaming round-trip in BlockCount-only mode (no Items)
    Bar.Items.Clear;
    Bar.BlockCount := 24;
    BinStream.Clear;
    TextStream.Clear;
    ReloadStream.Clear;
    Loaded.Free;
    Loaded := TBarHeatmapAccess.Create(nil);
    BinStream.WriteComponent(Bar);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
    Check(Pos('BlockCount = 24', LfmText) > 0, 'BlockCount-only mode serializes BlockCount');
    TextStream.Position := 0;
    ObjectTextToBinary(TextStream, ReloadStream);
    ReloadStream.Position := 0;
    ReloadStream.ReadComponent(Loaded);
    Check(Loaded.BlockCount = 24, 'Reloaded BlockCount-only mode');
  finally
    Bmp.Free;
    ReloadStream.Free;
    TextStream.Free;
    BinStream.Free;
    TM.Free;
    Events.Free;
    Loaded.Free;
    Bar.Free;
    HostForm.Free;
  end;
end;

procedure RenderVisualPreviews(const OutDir: string);
var
  TM: TModernThemeManager;
  Cal: TCalHeatmapAccess;
  BarH, BarV: TBarHeatmapAccess;
  Sheet, Bmp: TBitmap;
  Png: TPortableNetworkGraphic;
  D, MinD, MaxD, Offset, Seed, Val, W, H, YPos: Integer;
  ThemeName: string;
  Pass: Integer;
begin
  if (OutDir = '') or (not DirectoryExists(OutDir)) then
    Exit;

  TM := TModernThemeManager.Create(nil);
  Cal := TCalHeatmapAccess.Create(nil);
  BarH := TBarHeatmapAccess.Create(nil);
  BarV := TBarHeatmapAccess.Create(nil);
  Sheet := TBitmap.Create;
  Bmp := TBitmap.Create;
  Png := TPortableNetworkGraphic.Create;
  try
    Cal.SetYear(2024);
    Cal.ShowBorder := True;
    Cal.ThemeManager := TM;
    MinD := Trunc(Cal.EffectiveMinDate);
    MaxD := Trunc(Cal.EffectiveMaxDate);
    for D := MinD to MaxD do
    begin
      Offset := D - MinD;
      Seed := (Offset * 37 + (D mod 19) * 13) mod 23;
      if Seed < 8 then Val := 0
      else if Seed < 14 then Val := 2
      else if Seed < 19 then Val := 5
      else if Seed < 22 then Val := 9
      else Val := 14;
      if Val > 0 then
        Cal.SetValue(D, Val);
    end;
    Cal.SelectedDate := EncodeDate(2024, 2, 29);

    BarH.ThemeManager := TM;
    BarH.ShowBorder := True;
    BarH.ShowValues := True;
    BarH.ShowLegend := True;
    BarH.BlockWidth := 38;
    BarH.BlockHeight := 28;
    BarH.Padding := 10;
    BarH.SetValues([8, 14, 29, 42, 36, 19, 6, 0, 12, 25, 38, 17]);
    BarH.SetLabels(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']);

    BarV.ThemeManager := TM;
    BarV.ShowBorder := True;
    BarV.Orientation := mhboVertical;
    BarV.ColorScheme := mhbcBlue;
    BarV.ShowValues := True;
    BarV.BlockWidth := 36;
    BarV.BlockHeight := 22;
    BarV.Padding := 10;
    BarV.SetValues([54, 88, 120, 18, 34, 76]);
    BarV.SetLabels(['Cerrado', 'Pantanal', 'Amazonia', 'Caatinga', 'Pampa', 'Atlantic']);

    for Pass := 0 to 1 do
    begin
      if Pass = 0 then
        ThemeName := 'Light'
      else
        ThemeName := 'Dark';
      TM.ActiveTheme := ThemeName;

      Sheet.SetSize(920, 520);
      Sheet.Canvas.Brush.Color := TM.CurrentTheme.CanvasColor;
      Sheet.Canvas.FillRect(0, 0, Sheet.Width, Sheet.Height);

      YPos := 16;
      Cal.Orientation := mchoHorizontal;
      Cal.GetPreferredSize(W, H);
      Cal.SetBounds(0, 0, W, H);
      Cal.Render(Bmp);
      Sheet.Canvas.Draw(16, YPos, Bmp);
      Inc(YPos, H + 20);

      BarH.GetPreferredSize(W, H);
      BarH.SetBounds(0, 0, W, H);
      BarH.Render(Bmp);
      Sheet.Canvas.Draw(16, YPos, Bmp);
      Inc(YPos, H + 20);

      BarV.GetPreferredSize(W, H);
      BarV.SetBounds(0, 0, W, H);
      BarV.Render(Bmp);
      Sheet.Canvas.Draw(16, YPos, Bmp);

      Png.Assign(Sheet);
      Png.SaveToFile(IncludeTrailingPathDelimiter(OutDir) + 'heatmap_preview_' +
        LowerCase(ThemeName) + '.png');
    end;
  finally
    Png.Free;
    Bmp.Free;
    Sheet.Free;
    BarV.Free;
    BarH.Free;
    Cal.Free;
    TM.Free;
  end;
end;

procedure TestTransparentDefaults;
var
  Form: TForm;
  Panel: TModernPanel;
  Cal: TCalHeatmapAccess;
  Bar: TBarHeatmapAccess;
  Bmp: TBitmap;
begin
  Form := TForm.CreateNew(nil);
  Bmp := TBitmap.Create;
  try
    Form.SetBounds(0, 0, 500, 300);
    Form.HandleNeeded;

    Cal := TCalHeatmapAccess.Create(Form);
    Cal.Parent := Form;
    Cal.SetBounds(0, 0, 320, 120);
    Cal.HandleNeeded;
    Check(Cal.ParentColor and Cal.ParentBackground and not (csOpaque in Cal.ControlStyle),
      'TModernCalendarHeatmap defaults to transparent parent background');
    Bmp.SetSize(Cal.Width, Cal.Height);
    Bmp.Canvas.Brush.Style := bsSolid;
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, Cal.Width, Cal.Height);
    Cal.Render(Bmp);
    Check(ColorToRGB(Bmp.Canvas.Pixels[0, 0]) = ColorToRGB(clFuchsia),
      'TModernCalendarHeatmap preserves transparent parent backdrop on default TForm');

    Bar := TBarHeatmapAccess.Create(Form);
    Bar.Parent := Form;
    Bar.SetBounds(0, 130, 260, 44);
    Bar.HandleNeeded;
    Check(Bar.ParentColor and Bar.ParentBackground and not (csOpaque in Bar.ControlStyle),
      'TModernHeatmapBar defaults to transparent parent background');
    Bmp.SetSize(Bar.Width, Bar.Height);
    Bmp.Canvas.Brush.Style := bsSolid;
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, Bar.Width, Bar.Height);
    Bar.Render(Bmp);
    Check(ColorToRGB(Bmp.Canvas.Pixels[0, 0]) = ColorToRGB(clFuchsia),
      'TModernHeatmapBar preserves transparent parent backdrop on default TForm');

    Panel := TModernPanel.Create(Form);
    Panel.Parent := Form;
    Panel.ParentColor := False;
    Panel.Color := clSkyBlue;
    Panel.SetBounds(0, 0, 400, 220);

    Cal.Parent := Panel;
    Bmp.SetSize(Cal.Width, Cal.Height);
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, Cal.Width, Cal.Height);
    Cal.Render(Bmp);
    Check(ColorToRGB(Bmp.Canvas.Pixels[0, 0]) = ColorToRGB(Panel.EffectiveSurfaceColor),
      'TModernCalendarHeatmap matches TModernPanel surface color');

    Bar.Parent := Panel;
    Bmp.SetSize(Bar.Width, Bar.Height);
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, Bar.Width, Bar.Height);
    Bar.Render(Bmp);
    Check(ColorToRGB(Bmp.Canvas.Pixels[0, 0]) = ColorToRGB(Panel.EffectiveSurfaceColor),
      'TModernHeatmapBar matches TModernPanel surface color');
  finally
    Bmp.Free;
    Form.Free;
  end;
end;

var
  PreviewDir: string;
begin
  try
    Application.Initialize;
    TestPaletteResources;
    TestCalendarDatesAndLeapYears;
    TestCalendarOrientationAxesInteractionAndStreaming;
    TestHeatmapBar;
    TestTransparentDefaults;
    PreviewDir := GetEnvironmentVariable('HEATMAP_PREVIEW_DIR');
    if PreviewDir <> '' then
      RenderVisualPreviews(PreviewDir);
    WriteLn('ModernHeatmap test passed (TModernCalendarHeatmap + TModernHeatmapBar).');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, 'FAIL ', E.ClassName, ': ', E.Message);
      DumpExceptionBackTrace(StdErr);
      Halt(1);
    end;
  end;
end.
