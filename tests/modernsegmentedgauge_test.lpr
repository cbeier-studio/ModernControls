program ModernSegmentedGaugeTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Math, Controls, Graphics, Types,
  LMessages, ModernThemeManager, ModernSegmentedGauge;

{$R ../icons/modernsegmentedgauge_palette.res}

type
  TGaugeAccess = class(TModernSegmentedGauge)
  public
    procedure Render(Bitmap: TBitmap);
    procedure SimulateMove(X, Y: Integer);
    procedure SimulateDown(X, Y: Integer);
    procedure SimulateUp(X, Y: Integer);
    procedure SimulateLeave;
    function QueryHint(X, Y: Integer; out CursorRect: TRect): string;
  end;

  TEventRecorder = class
  public
    ClickedCaption: string;
    ClickCount: Integer;
    HintOverridePrefix: string;
    AppShowHintCount: Integer;
    AppLastHint: string;
    procedure HandleSegmentClick(Sender: TObject; Segment: TModernGaugeSegment);
    procedure HandleSegmentHint(Sender: TObject; Segment: TModernGaugeSegment;
      var HintText: string);
    procedure HandleAppShowHint(var HintStr: string; var CanShow: Boolean;
      var HintInfo: THintInfo);
  end;

procedure TGaugeAccess.Render(Bitmap: TBitmap);
begin
  Bitmap.SetSize(Width, Height);
  Bitmap.Canvas.Brush.Style := bsSolid;
  Bitmap.Canvas.Brush.Color := clFuchsia;
  Bitmap.Canvas.FillRect(0, 0, Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TGaugeAccess.SimulateMove(X, Y: Integer);
begin
  MouseMove([], X, Y);
end;

procedure TGaugeAccess.SimulateDown(X, Y: Integer);
begin
  MouseDown(mbLeft, [ssLeft], X, Y);
end;

procedure TGaugeAccess.SimulateUp(X, Y: Integer);
begin
  MouseUp(mbLeft, [], X, Y);
end;

procedure TGaugeAccess.SimulateLeave;
begin
  MouseLeave;
end;

function TGaugeAccess.QueryHint(X, Y: Integer; out CursorRect: TRect): string;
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
  Msg.Result := 0;
  Dispatch(Msg);
  CursorRect := Info.CursorRect;
  Result := Info.HintStr;
end;

procedure TEventRecorder.HandleSegmentClick(Sender: TObject;
  Segment: TModernGaugeSegment);
begin
  Inc(ClickCount);
  if Segment <> nil then
    ClickedCaption := Segment.Caption
  else
    ClickedCaption := '';
end;

procedure TEventRecorder.HandleSegmentHint(Sender: TObject;
  Segment: TModernGaugeSegment; var HintText: string);
begin
  if (HintOverridePrefix <> '') and (Segment <> nil) then
    HintText := HintOverridePrefix + Segment.Caption;
end;

procedure TEventRecorder.HandleAppShowHint(var HintStr: string;
  var CanShow: Boolean; var HintInfo: THintInfo);
begin
  Inc(AppShowHintCount);
  AppLastHint := HintStr;
end;

procedure Check(Condition: Boolean; const MessageText: string);
begin
  if not Condition then
    raise Exception.Create(MessageText);
end;

procedure TestPaletteResources;
const
  ResNames: array[0..2] of string = (
    'TMODERNSEGMENTEDGAUGE',
    'TMODERNSEGMENTEDGAUGE_150',
    'TMODERNSEGMENTEDGAUGE_200'
  );
  ExpectedSizes: array[0..2] of Integer = (24, 36, 48);
var
  I: Integer;
  Stream: TResourceStream;
  Png: TPortableNetworkGraphic;
begin
  for I := Low(ResNames) to High(ResNames) do
  begin
    Stream := TResourceStream.Create(HINSTANCE, ResNames[I], RT_RCDATA);
    Png := TPortableNetworkGraphic.Create;
    try
      Png.LoadFromStream(Stream);
      Check((Png.Width = ExpectedSizes[I]) and (Png.Height = ExpectedSizes[I]),
        Format('Palette icon %s size %dx%d (expected %dx%d)',
          [ResNames[I], Png.Width, Png.Height, ExpectedSizes[I], ExpectedSizes[I]]));
    finally
      Png.Free;
      Stream.Free;
    end;
  end;
end;

procedure TestStreaming;
var
  Source: TStringStream;
  Stream: TMemoryStream;
  Gauge: TModernSegmentedGauge;
begin
  Source := TStringStream.Create(
    'object Gauge: TModernSegmentedGauge' + LineEnding +
    '  Max = 512' + LineEnding +
    '  BarHeight = 24' + LineEnding +
    '  CornerRadius = 6' + LineEnding +
    '  SegmentSpacing = 2' + LineEnding +
    '  ShowLegend = False' + LineEnding +
    '  ShowSegmentHints = False' + LineEnding +
    '  ShowRemainingCaption = True' + LineEnding +
    '  RemainingCaption = ''Free''' + LineEnding +
    '  DisplayFormat = ''%.1f GB''' + LineEnding +
    '  Segments = <' + LineEnding +
    '    item' + LineEnding +
    '      Caption = ''Apps''' + LineEnding +
    '      Value = 120.5' + LineEnding +
    '      Color = clRed' + LineEnding +
    '      Hint = ''Installed apps''' + LineEnding +
    '    end' + LineEnding +
    '    item' + LineEnding +
    '      Caption = ''System''' + LineEnding +
    '      Value = 80' + LineEnding +
    '      ShowInLegend = False' + LineEnding +
    '    end>' + LineEnding +
    'end');
  Stream := TMemoryStream.Create;
  Gauge := nil;
  try
    ObjectTextToBinary(Source, Stream);
    Stream.Position := 0;
    Gauge := TModernSegmentedGauge(Stream.ReadComponent(nil));
    Check((Gauge.Max = 512) and (Gauge.BarHeight = 24) and (Gauge.CornerRadius = 6) and
      (Gauge.SegmentSpacing = 2) and not Gauge.ShowLegend and not Gauge.ShowSegmentHints and
      Gauge.ShowRemainingCaption and (Gauge.RemainingCaption = 'Free') and
      (Gauge.DisplayFormat = '%.1f GB') and (Gauge.Segments.Count = 2),
      'Read streamed gauge properties');
    Check((Gauge.Segments[0].Caption = 'Apps') and
      (Abs(Gauge.Segments[0].Value - 120.5) < 1e-6) and
      (Gauge.Segments[0].Color = clRed) and
      (Gauge.Segments[0].Hint = 'Installed apps') and
      Gauge.Segments[0].ShowInLegend and
      (Gauge.Segments[1].Caption = 'System') and
      (Abs(Gauge.Segments[1].Value - 80.0) < 1e-6) and
      (Gauge.Segments[1].Color = clDefault) and
      not Gauge.Segments[1].ShowInLegend,
      'Read streamed segments');

    Stream.Clear;
    Stream.WriteComponent(Gauge);
    FreeAndNil(Gauge);
    Stream.Position := 0;
    Gauge := TModernSegmentedGauge(Stream.ReadComponent(nil));
    Check((Gauge.Max = 512) and (Gauge.BarHeight = 24) and (Gauge.CornerRadius = 6) and
      (Gauge.SegmentSpacing = 2) and not Gauge.ShowLegend and not Gauge.ShowSegmentHints and
      Gauge.ShowRemainingCaption and (Gauge.RemainingCaption = 'Free') and
      (Gauge.DisplayFormat = '%.1f GB') and (Gauge.Segments.Count = 2) and
      (Gauge.Segments[0].Color = clRed) and not Gauge.Segments[1].ShowInLegend,
      'Round-trip streamed gauge properties');
  finally
    Gauge.Free;
    Stream.Free;
    Source.Free;
  end;
end;

procedure TestPaintingAndInteraction(Form: TForm; Gauge: TGaugeAccess; Bitmap: TBitmap);
var
  ThemeMgr: TModernThemeManager;
  Recorder: TEventRecorder;
  CursorRect: TRect;
  Tip: string;
  X, Y, InkPixels, NarrowHeight, WideHeight, NoLegendHeight, SavedHintPause: Integer;
  SavedOnShowHint: TShowHintEvent;
  Rejected: Boolean;
begin
  ThemeMgr := TModernThemeManager.Create(Form);
  Recorder := TEventRecorder.Create;
  try
    Gauge.AutoSize := False;
    Gauge.ShowLegend := False;
    Gauge.CornerRadius := 0;
    Gauge.SegmentSpacing := 0;
    Gauge.TrackColor := clSilver;
    Gauge.Max := 100;
    Gauge.SetBounds(0, 0, 200, 20);

    Gauge.BeginUpdate;
    try
      Gauge.Segments.Clear;
      Gauge.Segments.AddSegment('Apps', 40, clRed);
      Gauge.Segments.AddSegment('Docs', 30, clLime);
    finally
      Gauge.EndUpdate;
    end;

    Check(Abs(Gauge.TotalValue - 70.0) < 1e-6, 'TotalValue sums segments');
    Check(Abs(Gauge.RemainingValue - 30.0) < 1e-6, 'RemainingValue computes free quota');

    // LTR painting and hit-test
    Gauge.BiDiMode := bdLeftToRight;
    Gauge.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[40, 10]) = ColorToRGB(clRed),
      'First segment fills left portion');
    Check(ColorToRGB(Bitmap.Canvas.Pixels[110, 10]) = ColorToRGB(clLime),
      'Second segment fills middle portion');
    Check(ColorToRGB(Bitmap.Canvas.Pixels[170, 10]) = ColorToRGB(clSilver),
      'Remaining track fills right portion');
    Check(Gauge.SegmentAt(40, 10) = 0, 'SegmentAt hits first segment');
    Check(Gauge.SegmentAt(110, 10) = 1, 'SegmentAt hits second segment');
    Check(Gauge.SegmentAt(170, 10) = -1, 'SegmentAt returns -1 on remaining track');

    // RTL painting and hit-test
    Gauge.BiDiMode := bdRightToLeft;
    Gauge.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[160, 10]) = ColorToRGB(clRed),
      'RTL first segment fills right portion');
    Check(ColorToRGB(Bitmap.Canvas.Pixels[90, 10]) = ColorToRGB(clLime),
      'RTL second segment fills middle portion');
    Check(ColorToRGB(Bitmap.Canvas.Pixels[20, 10]) = ColorToRGB(clSilver),
      'RTL remaining track fills left portion');
    Check(Gauge.SegmentAt(160, 10) = 0, 'RTL SegmentAt hits first segment');
    Check(Gauge.SegmentAt(90, 10) = 1, 'RTL SegmentAt hits second segment');
    Check(Gauge.SegmentAt(20, 10) = -1, 'RTL SegmentAt returns -1 on track');
    Gauge.BiDiMode := bdLeftToRight;

    // Rounded corners leave transparent parent backdrop at exact outer corner pixel
    Gauge.CornerRadius := 6;
    Gauge.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[0, 0]) = ColorToRGB(clFuchsia),
      'Rounded top-left corner preserves transparent parent background');
    Check(ColorToRGB(Bitmap.Canvas.Pixels[199, 0]) = ColorToRGB(clFuchsia),
      'Rounded top-right corner preserves transparent parent background');

    // Segment spacing separator leaves transparent parent backdrop between segments
    Gauge.CornerRadius := 0;
    Gauge.SegmentSpacing := 2;
    Gauge.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[79, 10]) = ColorToRGB(clFuchsia),
      'Segment spacing preserves transparent parent background between segments');

    // Distinct default colors when Color = clDefault
    Gauge.Segments[0].Color := clDefault;
    Gauge.Segments[1].Color := clDefault;
    Check(Gauge.EffectiveSegmentColor(0) <> Gauge.EffectiveSegmentColor(1),
      'Default segment palette assigns distinct colors');

    // Max = 0 proportional mode
    Gauge.Max := 0;
    Check(Abs(Gauge.RemainingValue) < 1e-6, 'Max=0 leaves zero remaining');
    Gauge.Max := 50;
    Check(Abs(Gauge.RemainingValue) < 1e-6, 'Overflow total leaves zero remaining');
    Gauge.Max := 100;

    // Invalid value sanitization
    Gauge.Segments[0].Value := -25;
    Check(Gauge.Segments[0].Value = 0, 'Negative segment value clamps to zero');
    Gauge.Segments[0].Value := NaN;
    Check(Gauge.Segments[0].Value = 0, 'NaN segment value clamps to zero');
    Gauge.Segments[0].Value := 40;

    // Invalid DisplayFormat rejection
    Gauge.DisplayFormat := '%.1f GB';
    Rejected := False;
    try
      Gauge.DisplayFormat := '%d';
    except
      on E: EConvertError do Rejected := True;
    end;
    Check(Rejected and (Gauge.DisplayFormat = '%.1f GB'),
      'Invalid DisplayFormat is rejected without modifying property');

    // Hints
    Gauge.ShowSegmentHints := True;
    Gauge.Hint := 'Control hint';
    Tip := Gauge.QueryHint(40, 10, CursorRect);
    Check((Pos('Apps', Tip) > 0) and (Pos('GB', Tip) > 0) and (Pos('%', Tip) > 0),
      'Default segment hint includes caption, formatted value, and percent: ' + Tip);
    Check(PtInRect(CursorRect, Point(40, 10)), 'Hint CursorRect covers hovered segment');

    Gauge.Segments[0].Hint := 'Custom apps tip';
    Tip := Gauge.QueryHint(40, 10, CursorRect);
    Check(Tip = 'Custom apps tip', 'Segment.Hint overrides default hint');

    Gauge.OnSegmentHint := @Recorder.HandleSegmentHint;
    Recorder.HintOverridePrefix := 'Custom: ';
    Tip := Gauge.QueryHint(110, 10, CursorRect);
    Check(Tip = 'Custom: Docs', 'OnSegmentHint can override hint text');
    Gauge.OnSegmentHint := nil;

    Gauge.ShowSegmentHints := False;
    Tip := Gauge.QueryHint(40, 10, CursorRect);
    Check(Tip = 'Control hint', 'ShowSegmentHints=False falls back to control Hint');
    Gauge.ShowSegmentHints := True;

    // MouseMove explicitly activates hint after CancelHint (Cocoa regression)
    if FindControlAtPosition(Gauge.ClientToScreen(Point(40, 10)), True) = Gauge then
    begin
      SavedHintPause := Application.HintPause;
      SavedOnShowHint := Application.OnShowHint;
      try
        Application.HintPause := 0;
        Application.OnShowHint := @Recorder.HandleAppShowHint;
        Recorder.AppShowHintCount := 0;
        Recorder.AppLastHint := '';
        Application.CancelHint;
        Gauge.SimulateMove(40, 10);
        Check((Recorder.AppShowHintCount > 0) and (Recorder.AppLastHint = 'Custom apps tip'),
          'MouseMove activates segment hint after CancelHint: ' + Recorder.AppLastHint);
        Application.CancelHint;
        Gauge.SimulateMove(110, 10);
        Check(Pos('Docs', Recorder.AppLastHint) > 0,
          'MouseMove updates hint when moving to adjacent segment: ' + Recorder.AppLastHint);
        Application.CancelHint;
        WriteLn('PASS: Cocoa MouseMove hint activation verified');
      finally
        Application.OnShowHint := SavedOnShowHint;
        Application.HintPause := SavedHintPause;
      end;
    end;

    // Hover and click
    Gauge.OnSegmentClick := @Recorder.HandleSegmentClick;
    Gauge.SimulateMove(40, 10);
    Check(Gauge.HotSegmentIndex = 0, 'MouseMove updates HotSegmentIndex');
    Gauge.SimulateDown(40, 10);
    Gauge.SimulateUp(40, 10);
    Check((Recorder.ClickCount = 1) and (Recorder.ClickedCaption = 'Apps'),
      'Clicking segment fires OnSegmentClick');
    // Drag away cancels click
    Gauge.SimulateDown(40, 10);
    Gauge.SimulateUp(110, 10);
    Check(Recorder.ClickCount = 1, 'Releasing on different segment cancels click');
    Gauge.SimulateLeave;
    Check(Gauge.HotSegmentIndex = -1, 'MouseLeave clears HotSegmentIndex');

    // Remaining caption rendering
    Gauge.ShowRemainingCaption := True;
    Gauge.RemainingCaption := '30 GB';
    Gauge.TrackColor := clBlack;
    Gauge.SetBounds(0, 0, 300, 24);
    Gauge.Render(Bitmap);
    InkPixels := 0;
    for Y := 0 to 23 do
      for X := 215 to 295 do
        if ColorToRGB(Bitmap.Canvas.Pixels[X, Y]) = ColorToRGB(clWhite) then
          Inc(InkPixels);
    Check(InkPixels > 0, 'Remaining caption renders contrasting text in remaining track');

    // Legend & AutoSize wrapping
    Gauge.ShowLegend := True;
    Gauge.Segments.AddSegment('Developer Tools', 10);
    Gauge.Segments.AddSegment('System Data', 10);
    Gauge.AutoSize := True;
    Gauge.Width := 420;
    WideHeight := Gauge.Height;
    Check(WideHeight > Gauge.Scale96ToForm(Gauge.BarHeight),
      'AutoSize with ShowLegend expands height beyond BarHeight');
    Gauge.Width := 110;
    NarrowHeight := Gauge.Height;
    Check(NarrowHeight > WideHeight,
      Format('Narrow width wraps legend to more rows (%d -> %d)', [WideHeight, NarrowHeight]));
    Gauge.ShowLegend := False;
    NoLegendHeight := Gauge.Height;
    Check(NoLegendHeight = Gauge.Scale96ToForm(Gauge.BarHeight),
      'Hiding legend shrinks AutoSize height back to BarHeight');

    // Theme binding
    Gauge.ShowLegend := True;
    Gauge.AutoSize := False;
    Gauge.SetBounds(0, 0, 300, 60);
    Gauge.ThemeManager := ThemeMgr;
    ThemeMgr.ActiveTheme := 'Light';
    Gauge.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[290, 10]) =
      ColorToRGB(ThemeMgr.CurrentTheme.EffectiveButtonColor),
      'Light theme applies track color');
    ThemeMgr.ActiveTheme := 'Dark';
    Gauge.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[290, 10]) =
      ColorToRGB(ThemeMgr.CurrentTheme.EffectiveButtonColor),
      'Dark theme applies track color');
    Gauge.ThemeManager := nil;
  finally
    Recorder.Free;
    ThemeMgr.Free;
  end;
end;

procedure TestHiDPI(Form: TForm; Gauge: TGaugeAccess; Bitmap: TBitmap);
const
  TestDPIs: array[0..2] of Integer = (96, 144, 192);
var
  I, ExpectedBarH: Integer;
begin
  Gauge.AutoSize := True;
  Gauge.ShowLegend := False;
  Gauge.BarHeight := 20;
  Gauge.CornerRadius := 4;
  Gauge.SegmentSpacing := 1;
  Gauge.Max := 100;
  Gauge.Segments.Clear;
  Gauge.Segments.AddSegment('A', 50, clRed);
  Gauge.Segments.AddSegment('B', 25, clBlue);
  for I := Low(TestDPIs) to High(TestDPIs) do
  begin
    Form.Font.PixelsPerInch := TestDPIs[I];
    Form.PixelsPerInch := TestDPIs[I];
    Gauge.Width := Gauge.Scale96ToForm(200);
    Gauge.InvalidatePreferredSize;
    Gauge.AdjustSize;
    ExpectedBarH := Gauge.Scale96ToForm(20);
    Check(Gauge.Height = ExpectedBarH,
      Format('DPI %d: BarHeight expected %d, got %d',
        [TestDPIs[I], ExpectedBarH, Gauge.Height]));
    Gauge.Render(Bitmap);
    Check(Gauge.SegmentAt(Gauge.Width div 4, Gauge.Height div 2) = 0,
      Format('DPI %d: hit-test matches first segment', [TestDPIs[I]]));
    Check(Gauge.SegmentAt((Gauge.Width * 5) div 8, Gauge.Height div 2) = 1,
      Format('DPI %d: hit-test matches second segment', [TestDPIs[I]]));
    Check(Gauge.SegmentAt((Gauge.Width * 7) div 8, Gauge.Height div 2) = -1,
      Format('DPI %d: hit-test returns -1 on track', [TestDPIs[I]]));
  end;
end;

var
  Form: TForm;
  Gauge: TGaugeAccess;
  Bitmap: TBitmap;
begin
  try
    Application.Initialize;
    RegisterClass(TModernSegmentedGauge);
    TestPaletteResources;
    TestStreaming;

    Form := TForm.Create(nil);
    Form.SetBounds(200, 200, 480, 240);
    Gauge := TGaugeAccess.Create(Form);
    Bitmap := TBitmap.Create;
    try
      Gauge.Parent := Form;
      Form.Show;
      Application.ProcessMessages;

      Check((Gauge.Max = 100) and (Gauge.BarHeight = 20) and (Gauge.CornerRadius = 4) and
        (Gauge.SegmentSpacing = 1) and Gauge.ShowLegend and Gauge.ShowSegmentHints and
        not Gauge.ShowRemainingCaption and not Gauge.AutoSize and
        Gauge.ShowHint and not Gauge.ParentShowHint,
        'Default property values');

      TestPaintingAndInteraction(Form, Gauge, Bitmap);
      TestHiDPI(Form, Gauge, Bitmap);

      WriteLn('PASS: ModernSegmentedGauge');
    finally
      Bitmap.Free;
      Form.Free;
    end;
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
