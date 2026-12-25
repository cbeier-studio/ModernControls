program ModernControlsCompositeTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Classes, SysUtils, DateUtils, Forms, Controls, Graphics, StdCtrls, LCLType,
  ModernButton, ModernColorButton, ModernSlider, ModernSliderEdit, ModernToggleButton,
  ModernFileNameEdit, ModernDirectoryEdit, ModernGroupBox, ModernDateTimeEdit,
  ModernExpandPanel;

procedure Check(Condition: Boolean; const Failure: string);
begin
  if not Condition then raise Exception.Create(Failure);
end;

type
  TToggleButtonAccess = class(TModernToggleButton)
    function CenterPixel: TColor;
  end;

  TSliderAccess = class(TModernSlider)
    function Background: TColor;
    function PaintContains(Ink: TColor): Boolean;
    procedure Hover(Entered: Boolean);
  end;

  TSliderEditAccess = class(TModernSliderEdit)
    procedure TypeKey(Key: TUTF8Char);
  end;

  TEventCounter = class
    Count: Integer;
    procedure RecordChange(Sender: TObject);
  end;

function TToggleButtonAccess.CenterPixel: TColor;
var
  Bitmap: TBitmap;
begin
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(Width, Height);
    Canvas.Handle := Bitmap.Canvas.Handle;
    try
      Paint;
    finally
      Canvas.Handle := 0;
    end;
    Result := ColorToRGB(Bitmap.Canvas.Pixels[Width div 2, Height div 2]);
  finally
    Bitmap.Free;
  end;
end;

function TSliderAccess.Background: TColor;
begin
  Result := SliderBackground;
end;

function TSliderAccess.PaintContains(Ink: TColor): Boolean;
var
  Bitmap: TBitmap;
  X, Y: Integer;
begin
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(Width, Height);
    Canvas.Handle := Bitmap.Canvas.Handle;
    try
      Paint;
    finally
      Canvas.Handle := 0;
    end;
    for Y := 0 to Bitmap.Height - 1 do
      for X := 0 to Bitmap.Width - 1 do
        if ColorToRGB(Bitmap.Canvas.Pixels[X, Y]) = ColorToRGB(Ink) then Exit(True);
    Result := False;
  finally
    Bitmap.Free;
  end;
end;

procedure TSliderAccess.Hover(Entered: Boolean);
begin
  if Entered then MouseEnter else MouseLeave;
end;

procedure TSliderEditAccess.TypeKey(Key: TUTF8Char);
begin
  UTF8KeyPress(Key);
end;

procedure TEventCounter.RecordChange(Sender: TObject);
begin
  Inc(Count);
end;

procedure CheckModel;
var
  Host: TForm;
  Counter: TEventCounter;
  Slider: TSliderEditAccess;
  Toggle: TToggleButtonAccess;
  CheckedPixel: TColor;
  DateTimeEdit: TModernDateTimeEdit;
  FileEdit: TModernFileNameEdit;
  DirectoryEdit: TModernDirectoryEdit;
  Panel: TModernExpandPanel;
  Child: TEdit;
  Stamp, ExpectedStamp: TDateTime;
  ExpandedHeight: Integer;
begin
  Host := TForm.CreateNew(nil);
  Counter := TEventCounter.Create;
  try
    Toggle := TToggleButtonAccess.Create(Host);
    Toggle.OnChange := @Counter.RecordChange;
    Toggle.Color := clWhite;
    Toggle.PressedColor := clNavy;
    Toggle.AllowGrayed := True;
    Toggle.Click;
    Check(Toggle.Checked, 'First click must check the toggle');
    CheckedPixel := Toggle.CenterPixel;
    Toggle.Click;
    Check(Toggle.State = cbGrayed, 'Second click must enter the mixed state');
    Check(Toggle.CenterPixel = ModernBlendColor(CheckedPixel, clWhite, 30),
      'The mixed state must paint a softer fill without images');
    Toggle.Click;
    Check((Toggle.State = cbUnchecked) and (Counter.Count = 3), 'Toggle cycle or change count');
    Toggle.Enabled := False;
    Toggle.Click;
    Check(Toggle.State = cbUnchecked, 'Disabled toggle changed state');

    Slider := TSliderEditAccess.Create(Host);
    Slider.SetBounds(0, 0, 240, 32);
    Slider.Slider.Value := 50;
    Slider.Slider.BarColor := clRed;
    Check(TSliderAccess(Slider.Slider).PaintContains(clRed), 'Enabled slider must paint its bar color');
    Slider.Color := clYellow;
    Slider.Appearance.Hover.Color := clLime;
    Slider.Appearance.Disabled.Color := clGray;
    Check(TSliderAccess(Slider.Slider).Background = Slider.EffectiveBackgroundColor,
      'Embedded slider must match the field background');
    TSliderAccess(Slider.Slider).Hover(True);
    Check(TSliderAccess(Slider.Slider).Background = ColorToRGB(clLime),
      'Hovering over the slider must use the editor hover color');
    TSliderAccess(Slider.Slider).Hover(False);
    Slider.Enabled := False;
    Check(TSliderAccess(Slider.Slider).Background = ColorToRGB(clGray),
      'The disabled slider must use the editor disabled color');
    Check(Slider.Slider.Enabled and not Slider.Slider.IsEnabled,
      'The slider must inherit the disabled state without changing its own setting');
    Check(TSliderAccess(Slider.Slider).PaintContains(clGrayText) and
      not TSliderAccess(Slider.Slider).PaintContains(clRed),
      'Disabling the editor must replace the bar color with disabled ink');
    Slider.Enabled := True;
    Check(TSliderAccess(Slider.Slider).PaintContains(clRed),
      'Enabling the editor must restore the slider bar color');
    Slider.Slider.OnChange := @Counter.RecordChange;
    Slider.Slider.SetLimits(-20, 100);
    Slider.Slider.Value := 42;
    Check(Slider.Text = '42', 'Slider changes must update text');
    Slider.SelectAll;
    Slider.TypeKey('3');
    Check(Slider.Slider.Value = 3, 'Valid direct input must update slider');
    Slider.Text := '-3';
    Check(Slider.Slider.Value = -3, 'Valid assigned text must update slider');
    Slider.Text := '120';
    Check(Slider.Slider.Value = -3, 'Out-of-range text moved the slider');
    Slider.Slider.RangeMode := True;
    Check(Slider.Text = '-3 .. 100', 'Range mode must update text');
    Slider.Text := '-12 .. 43';
    Check((Slider.Slider.Value = -12) and (Slider.Slider.EndValue = 43), 'Typed range was lost');
    Slider.DirectInput := False;
    Slider.SelectAll;
    Slider.TypeKey('8');
    Check(Slider.Text = '-12 .. 43', 'DirectInput must block typing');
    Slider.Slider.SetRange(20, 55);
    Check(Slider.Text = '20 .. 55', 'Slider must work with direct input blocked');

    DateTimeEdit := TModernDateTimeEdit.Create(Host);
    Counter.Count := 0;
    DateTimeEdit.OnChange := @Counter.RecordChange;
    DateTimeEdit.ShowSeconds := True;
    ExpectedStamp := ComposeDateTime(EncodeDate(1899, 12, 29), EncodeTime(15, 40, 12, 0));
    DateTimeEdit.DateTime := ExpectedStamp;
    Check(DateTimeEdit.TryGetDateTime(Stamp) and (Abs(Stamp - ExpectedStamp) < 1e-9),
      'Date and time did not round-trip before the epoch');
    Check(Counter.Count = 1, 'Assigning a date/time must emit one change');
    DateTimeEdit.ShowSeconds := False;
    Check(DateTimeEdit.TryGetDateTime(Stamp) and (DateOf(Stamp) = DateOf(ExpectedStamp)) and
      (MinuteOf(Stamp) = 40), 'Changing time precision must preserve the civil date');
    DateTimeEdit.DirectInput := False;
    Check(not DateTimeEdit.DirectInput and (DateTimeEdit.Button <> nil),
      'Date/time must keep its dropdown button when direct input is disabled');
    DateTimeEdit.Text := '2026-02-30 15:40';
    Check(not DateTimeEdit.TryGetDateTime(Stamp), 'Date/time accepted an invalid civil date');
    DateTimeEdit.Clear;
    Check(DateTimeEdit.IsEmpty and not DateTimeEdit.TryGetDateTime(Stamp), 'Clear must empty the date/time field');

    FileEdit := TModernFileNameEdit.Create(Host);
    FileEdit.FileName := 'report.txt';
    Check(FileEdit.Text = 'report.txt', 'FileName must use Text');
    DirectoryEdit := TModernDirectoryEdit.Create(Host);
    DirectoryEdit.Text := 'reports';
    Check(DirectoryEdit.Directory = 'reports', 'Directory must reflect Text');

    Panel := TModernExpandPanel.Create(Host);
    Panel.Parent := Host;
    Panel.Caption := 'Options';
    Panel.Height := 144;
    ExpandedHeight := Panel.Height;
    Child := TEdit.Create(Host);
    Child.Parent := Panel;
    Check(Child.Parent = Panel.Content, 'The child must be parented to the panel content');
    Panel.Collapsed := True;
    Check((Panel.Height < ExpandedHeight) and Child.Visible and not Child.IsVisible and
      not Child.CanFocus, 'Collapsed content must be hidden without changing child Visible');
    Panel.Collapsed := False;
    Check((Panel.Height = ExpandedHeight) and Child.CanFocus, Format('Expanding did not restore the content (height %d, expected %d, focusable %s)',
      [Panel.Height, ExpandedHeight, BoolToStr(Child.CanFocus, True)]));
  finally
    Host.Free;
    Counter.Free;
  end;
end;

procedure CheckScaledMetrics;
const
  Scales: array[0..2] of Integer = (96, 144, 192);
var
  Host: TForm;
  Panel: TModernExpandPanel;
  Slider: TModernSliderEdit;
  PPI, Expanded: Integer;
begin
  Host := TForm.CreateNew(nil);
  try
    Panel := TModernExpandPanel.Create(Host);
    Panel.Parent := Host;
    Slider := TModernSliderEdit.Create(Host);
    Slider.Parent := Host;
    for PPI in Scales do
    begin
      Panel.ScaleFontsPPI(PPI, PPI / Panel.Font.PixelsPerInch);
      Expanded := 2 * PPI;
      Panel.Height := Expanded;
      Panel.Collapsed := True;
      Check(Panel.Height >= 36 * PPI div 96, 'Collapsed header DPI metric');
      Panel.Collapsed := False;
      Check(Panel.Height = Expanded, 'Expanded height at scaled DPI');

      Slider.ScaleFontsPPI(PPI, PPI / Slider.Font.PixelsPerInch);
      Slider.SetBounds(0, 0, 400, PPI div 2);
      Check(Slider.Slider.Width = PPI, 'Embedded slider width DPI metric');
    end;
  finally
    Host.Free;
  end;
end;

procedure CheckStreaming;
var
  Data: TMemoryStream;
  Host, CopyHost: TForm;
  Panel: TModernExpandPanel;
  ColorButton: TModernColorButton;
  Slider: TModernSliderEdit;
  DateTimeEdit: TModernDateTimeEdit;
  Child: TEdit;
  Stamp: TDateTime;
begin
  RegisterClasses([TForm, TEdit, TModernExpandPanel, TModernColorButton, TModernSliderEdit,
    TModernDateTimeEdit, TModernToggleButton, TModernFileNameEdit, TModernDirectoryEdit,
    TModernGroupBox]);
  Data := TMemoryStream.Create;
  Host := TForm.CreateNew(nil);
  CopyHost := TForm.CreateNew(nil);
  try
    Host.Name := 'StreamingHost';
    Panel := TModernExpandPanel.Create(Host);
    Panel.Name := 'Details';
    Panel.Parent := Host;
    Panel.Height := 150;
    Child := TEdit.Create(Host);
    Child.Name := 'Detail';
    Child.Parent := Panel;
    Child.Text := 'Retained';
    Panel.Collapsed := True;

    ColorButton := TModernColorButton.Create(Host);
    Check((ColorButton.Columns = 5) and (ColorButton.Items.Count = 15), 'Default palette must have fifteen colors in five columns');
    ColorButton.Name := 'EmptyPalette';
    ColorButton.Parent := Host;
    ColorButton.Items.Clear;
    ColorButton.SwatchAutoSize := True;
    ColorButton.ShowCaption := True;
    Check(not ColorButton.ShowCaption, 'An automatic token must hide the caption');
    ColorButton.SelectedColor := clPurple;

    Slider := TModernSliderEdit.Create(Host);
    Slider.Name := 'RangeEdit';
    Slider.Parent := Host;
    Slider.Slider.RangeMode := True;
    Slider.Slider.SetRange(23, 70);

    DateTimeEdit := TModernDateTimeEdit.Create(Host);
    DateTimeEdit.Name := 'Appointment';
    DateTimeEdit.Parent := Host;
    DateTimeEdit.ShowSeconds := True;
    DateTimeEdit.DateTime := ComposeDateTime(EncodeDate(2026, 11, 30), EncodeTime(9, 20, 30, 0));

    Data.WriteComponent(Host);
    Data.Position := 0;
    Data.ReadComponent(CopyHost);
    Panel := TModernExpandPanel(CopyHost.FindComponent('Details'));
    Child := TEdit(CopyHost.FindComponent('Detail'));
    Check((Panel <> nil) and (Child <> nil) and (Child.Parent = Panel.Content) and
      Panel.Collapsed and not Child.IsVisible and (Child.Text = 'Retained'), 'Collapsed children did not stream');
    Panel.Collapsed := False;
    Check(Child.CanFocus and (Panel.Height = 150), 'Streamed expanded height was not restored');

    ColorButton := TModernColorButton(CopyHost.FindComponent('EmptyPalette'));
    Check((ColorButton <> nil) and (ColorButton.Items.Count = 0) and ColorButton.SwatchAutoSize and
      not ColorButton.ShowCaption and (ColorButton.SelectedColor = clPurple), 'Color button settings did not stream');
    Slider := TModernSliderEdit(CopyHost.FindComponent('RangeEdit'));
    Check((Slider <> nil) and Slider.Slider.RangeMode and (Slider.Text = '23 .. 70'),
      'Streamed slider settings did not regenerate text');
    DateTimeEdit := TModernDateTimeEdit(CopyHost.FindComponent('Appointment'));
    Check((DateTimeEdit <> nil) and DateTimeEdit.ShowSeconds and
      DateTimeEdit.TryGetDateTime(Stamp) and (SecondOf(Stamp) = 30), 'Date/time settings did not stream');
  finally
    CopyHost.Free;
    Host.Free;
    Data.Free;
  end;
end;

begin
  try
    Application.Initialize;
    CheckModel;
    CheckScaledMetrics;
    CheckStreaming;
    WriteLn('Composite controls passed.');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      DumpExceptionBackTrace(StdErr);
      Halt(1);
    end;
  end;
end.
