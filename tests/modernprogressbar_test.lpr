program ModernProgressBarTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Controls, Graphics, ModernProgressBar;

type
  TProgressAccess = class(TModernProgressBar)
    procedure Render(Bitmap: TBitmap);
  end;

procedure TProgressAccess.Render(Bitmap: TBitmap);
begin
  Bitmap.SetSize(Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure Check(Condition: Boolean; const MessageText: string);
begin
  if not Condition then raise Exception.Create(MessageText);
end;

procedure TestPainting(Bar: TProgressAccess; Bitmap: TBitmap);
var
  X, Y, InkPixels: Integer;
  procedure CheckPixels(X1, Y1, X2, Y2: Integer; const MessageText: string);
  begin
    Bar.Render(Bitmap);
    Check((ColorToRGB(Bitmap.Canvas.Pixels[X1, Y1]) = ColorToRGB(clRed)) and
      (ColorToRGB(Bitmap.Canvas.Pixels[X2, Y2]) = ColorToRGB(clBlue)), MessageText);
  end;
begin
  Bar.AutoSize := False;
  Bar.TrackColor := clBlue;
  Bar.BarColor := clRed;
  Bar.CornerRadius := 0;
  Bar.Min := -50;
  Bar.Max := 150;
  Bar.Position := 0;
  Bar.SetBounds(0, 0, 100, 20);
  Bar.Orientation := mpoHorizontal;
  CheckPixels(10, 10, 30, 10, 'Horizontal fill');
  Bar.Orientation := mpoRightToLeft;
  CheckPixels(90, 10, 70, 10, 'Right-to-left fill');
  Bar.BiDiMode := bdRightToLeft;
  CheckPixels(90, 10, 70, 10, 'Explicit right-to-left ignores BiDiMode');
  Bar.Orientation := mpoHorizontal;
  CheckPixels(90, 10, 70, 10, 'Default horizontal follows BiDiMode');
  Bar.BiDiMode := bdLeftToRight;
  Bar.SetBounds(0, 0, 20, 100);
  Bar.Orientation := mpoVertical;
  CheckPixels(10, 90, 10, 70, 'Bottom-to-top fill');
  Bar.Orientation := mpoTopToBottom;
  CheckPixels(10, 10, 10, 30, 'Top-to-bottom fill');
  Bar.Position := Bar.Max;
  Bar.Render(Bitmap);
  Check(ColorToRGB(Bitmap.Canvas.Pixels[10, 50]) = ColorToRGB(clRed),
    'Maximum fills the track');
  Bar.Min := Bar.Max;
  Bar.Render(Bitmap);
  Check(ColorToRGB(Bitmap.Canvas.Pixels[10, 50]) = ColorToRGB(clBlue),
    'Equal bounds produce an empty track');
  Bar.Min := 0;
  Bar.Max := 100;
  Bar.Position := 50;
  Bar.SetBounds(0, 0, 160, 30);
  Bar.Orientation := mpoHorizontal;
  Bar.ShowCaption := True;
  Bar.Font.Color := clBlack;
  Bar.Layout := mplLeft;
  Bar.Render(Bitmap);
  InkPixels := 0;
  for Y := 0 to Bitmap.Height - 1 do
    for X := 0 to 30 do
      if ColorToRGB(Bitmap.Canvas.Pixels[X, Y]) = ColorToRGB(clBlack) then Inc(InkPixels);
  Check(InkPixels > 0, 'Caption appears left of the track');
  Check(ColorToRGB(Bitmap.Canvas.Pixels[40, 15]) = ColorToRGB(clRed),
    'Left caption reserves space for the track');
  Bar.Layout := mplRight;
  Bar.Render(Bitmap);
  Check(ColorToRGB(Bitmap.Canvas.Pixels[10, 15]) = ColorToRGB(clRed),
    'Right caption leaves track at the left');
  Bar.Layout := mplCenter;
  Bar.Render(Bitmap);
  InkPixels := 0;
  for Y := 0 to Bitmap.Height - 1 do
    for X := 65 to 95 do
      if ColorToRGB(Bitmap.Canvas.Pixels[X, Y]) = ColorToRGB(clBlack) then Inc(InkPixels);
  Check(InkPixels > 0, 'Centered caption is painted over the track');
  Bar.SetBounds(0, 0, 40, 160);
  Bar.Orientation := mpoTopToBottom;
  Bar.Layout := mplLeft;
  Bar.Render(Bitmap);
  Check(ColorToRGB(Bitmap.Canvas.Pixels[20, 35]) = ColorToRGB(clRed),
    'Vertical left layout reserves space above the track');
  Bar.Indeterminate := True;
  Bar.Render(Bitmap);
  InkPixels := 0;
  for Y := 0 to 20 do
    for X := 0 to Bitmap.Width - 1 do
      if ColorToRGB(Bitmap.Canvas.Pixels[X, Y]) = ColorToRGB(clBlack) then Inc(InkPixels);
  Check(InkPixels = 0, 'Indeterminate hides the caption');
  Bar.Indeterminate := False;
end;

procedure TestStreaming;
var
  Source: TStringStream;
  Stream: TMemoryStream;
  Bar: TModernProgressBar;
begin
  Source := TStringStream.Create('object Bar: TModernProgressBar' + LineEnding +
    '  Min = 200' + LineEnding + '  Max = 500' + LineEnding +
    '  Position = 350' + LineEnding + '  Orientation = mpoTopToBottom' + LineEnding +
    '  ShowCaption = True' + LineEnding + '  Layout = mplLeft' + LineEnding +
    '  DisplayFormat = ''%d units''' + LineEnding + 'end');
  Stream := TMemoryStream.Create;
  Bar := nil;
  try
    ObjectTextToBinary(Source, Stream);
    Stream.Position := 0;
    Bar := TModernProgressBar(Stream.ReadComponent(nil));
    Check((Bar.Min = 200) and (Bar.Max = 500) and (Bar.Position = 350),
      'Load range independently of property order');
    Stream.Clear;
    Stream.WriteComponent(Bar);
    FreeAndNil(Bar);
    Stream.Position := 0;
    Bar := TModernProgressBar(Stream.ReadComponent(nil));
    Check((Bar.Min = 200) and (Bar.Max = 500) and (Bar.Position = 350) and
      (Bar.Orientation = mpoTopToBottom) and Bar.ShowCaption and
      (Bar.Layout = mplLeft) and (Bar.DisplayFormat = '%d units'),
      'Round-trip progress properties');
  finally
    Bar.Free;
    Stream.Free;
    Source.Free;
  end;
end;

var
  Form: TForm;
  Bar: TProgressAccess;
  Bitmap: TBitmap;
  OldWidth, OldHeight: Integer;
  Rejected: Boolean;
begin
  try
  Application.Initialize;
  RegisterClass(TModernProgressBar);
  Form := TForm.Create(nil);
  Bar := TProgressAccess.Create(Form);
  Bitmap := TBitmap.Create;
  try
    Bar.Parent := Form;
    Form.Show;
    Application.ProcessMessages;
    Check((Bar.Min = 0) and (Bar.Max = 100) and (Bar.Position = 0) and
      (Bar.Orientation = mpoHorizontal) and not Bar.ShowCaption and
      (Bar.Layout = mplRight) and not Bar.AutoSize, 'Defaults');
    TestPainting(Bar, Bitmap);
    Bar.ShowCaption := False;
    Bar.SetBounds(0, 0, 20, 100);
    Bar.Min := Low(Integer);
    Bar.Max := High(Integer);
    Bar.Position := 0;
    Bar.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[10, 25]) = ColorToRGB(clRed),
      'Extreme bounds calculate without overflow');
    Bar.SetBounds(0, 0, 160, 30);
    Bar.Orientation := mpoHorizontal;
    Bar.ShowCaption := True;
    Bar.DisplayFormat := '%d units';
    Bar.Position := 12;
    Bar.AutoSize := True;
    OldWidth := Bar.Width;
    OldHeight := Bar.Height;
    Bar.Font.Size := Bar.Font.Size + 10;
    Check((Bar.Width = OldWidth) and (Bar.Height > OldHeight),
      Format('Horizontal AutoSize: width %d -> %d, height %d -> %d',
        [OldWidth, Bar.Width, OldHeight, Bar.Height]));
    Bar.Orientation := mpoVertical;
    OldHeight := Bar.Height;
    OldWidth := Bar.Width;
    Bar.Position := High(Integer);
    Check((Bar.Height = OldHeight) and (Bar.Width > OldWidth),
      'Vertical AutoSize follows caption without changing height');
    Bar.Constraints.MinWidth := Bar.Width + 10;
    Check(Bar.Width >= Bar.Constraints.MinWidth, 'AutoSize respects constraints');
    Rejected := False;
    try
      Bar.DisplayFormat := '%f';
    except
      on E: EConvertError do Rejected := True;
    end;
    Check(Rejected and (Bar.DisplayFormat = '%d units'),
      'Invalid format is rejected without changing the property');
    TestStreaming;
    WriteLn('PASS: ModernProgressBar');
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
