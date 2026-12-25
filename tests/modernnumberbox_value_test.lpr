program ModernNumberBoxValueTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, TypInfo, LCLType, ModernNumberBox;

type
  TInputNumberBox = class(TModernNumberBox)
  public
    procedure Increase;
  end;

procedure TInputNumberBox.Increase;
var
  Key: Word;
begin
  Key := VK_UP;
  KeyDown(Key, []);
end;

procedure Check(Passed: Boolean; const Description: string);
begin
  if not Passed then raise Exception.Create(Description);
end;

function LoadNumberBox(const Properties: string): TModernNumberBox;
var
  Source: TStringStream;
  Stream: TMemoryStream;
begin
  Source := TStringStream.Create('object Number: TModernNumberBox' + LineEnding +
    Properties + LineEnding + 'end');
  Stream := TMemoryStream.Create;
  try
    ObjectTextToBinary(Source, Stream);
    Stream.Position := 0;
    Result := TModernNumberBox(Stream.ReadComponent(nil));
  finally
    Stream.Free;
    Source.Free;
  end;
end;

procedure TestStreaming;
var
  Box: TModernNumberBox;
  IntegerValue: Int64;
  FloatValue: Double;
begin
  Box := LoadNumberBox('  Value = 18.5' + LineEnding + '  ValueType = mntFloat' +
    LineEnding + '  DecimalSeparator = '',''' + LineEnding + '  MaxValue = 100');
  try
    Check((Box.Value = 18.5) and (Box.Text = '18,5') and (Box.MaxValue = 100),
      'Value loads independently of property order');
    Check(Box.MinValue = 0, 'An omitted minimum defaults to zero');
    Check(IsStoredProp(Box, 'Value') and not IsStoredProp(Box, 'Text'),
      'Canonical text is stored as Value');
  finally
    Box.Free;
  end;

  Box := LoadNumberBox('  Value = 18.5' + LineEnding + '  DecimalPlaces = 2' +
    LineEnding + '  DecimalSeparator = '',''');
  try
    Check((Box.Value = 18) and (Box.Text = '18'),
      'Integer streaming ignores DecimalPlaces');
  finally
    Box.Free;
  end;

  Box := LoadNumberBox('  Text = ''9223372036854775805''');
  try
    Check((Box.TryGetValue(IntegerValue, FloatValue) = mnsValid) and
      (IntegerValue = High(Int64) - 2), 'Legacy Text retains full Int64 precision');
    Check(IsStoredProp(Box, 'Text') and not IsStoredProp(Box, 'Value'),
      'Text is stored when Value would lose precision');
  finally
    Box.Free;
  end;
end;

procedure TestDecimalPlacesAndDefaultBounds;
var
  Box: TInputNumberBox;
  StreamedBox: TModernNumberBox;
  ErrorText: string;
begin
  Box := TInputNumberBox.Create(nil);
  try
    Check((Box.MinValue = 0) and (Box.MaxValue = 0),
      'Both limits default to zero');
    Check(not IsStoredProp(Box, 'MinValue') and not IsStoredProp(Box, 'MaxValue'),
      'Default bounds are omitted from streaming');
    Box.Value := -15;
    Check((Box.Value = -15) and Box.TryValidate(ErrorText),
      'Default integer range includes negative values');
    Box.ValueType := mntFloat;
    Box.DecimalSeparator := ',';
    Box.DecimalPlaces := 2;
    Box.Value := -1.236;
    Check(Box.Text = '-1,24', 'Assigned values round to the configured places');
    Box.Increment := 0.04;
    Box.ButtonLayout := mnblStacked;
    Box.Increase;
    Check(Box.Text = '-1,20', 'Spin pads trailing zeros');
    Box.Text := '-1,2345';
    Check(Box.TryValidate(ErrorText) and (Box.Text = '-1,2345'),
      'Validation preserves typed precision');
    Box.MaxValue := 3.456;
    Check(IsStoredProp(Box, 'MinValue') and IsStoredProp(Box, 'MaxValue'),
      'A configured range stores its zero endpoint explicitly');
    Box.Value := -1;
    Check(Box.Text = '0,00', 'Zero remains an inclusive endpoint');
    Box.Value := 4;
    Check(Box.TryValidate(ErrorText) and (Box.Value = Box.MaxValue),
      'Rounding at a fractional bound must keep the value in range');
    Box.MaxValue := 0;
    Box.Value := 1e308;
    Check(Box.TryValidate(ErrorText) and (Box.Value = 1e308),
      'Fixed formatting preserves large finite values');
  finally
    Box.Free;
  end;

  StreamedBox := LoadNumberBox('  MaxValue = 100' + LineEnding + '  MinValue = 0' +
    LineEnding + '  Value = -1.5' + LineEnding + '  ValueType = mntFloat' +
    LineEnding + '  DecimalPlaces = 2' + LineEnding + '  DecimalSeparator = '',''');
  try
    Check(StreamedBox.Text = '0,00', 'Streaming applies precision and explicit zero bounds to Value');
  finally
    StreamedBox.Free;
  end;
end;

procedure TestNonEmptyAndIntegerView;
var
  Box: TInputNumberBox;
begin
  Box := TInputNumberBox.Create(nil);
  try
    Check((Box.Text = '0') and (Box.ValueAsInteger = 0), 'A new box displays zero');
    Box.DecimalSeparator := ',';
    Box.DecimalPlaces := 2;
    Check((Box.Text = '0') and (Box.ButtonWidth = 23), 'Integer mode ignores precision');
    Box.ValueType := mntFloat;
    Check(Box.Text = '0,00', 'Floating-point mode displays the configured precision');
    Box.Value := -1.236;
    Check((Box.Text = '-1,24') and (Box.ValueAsInteger = -1),
      'The integer view truncates negative fractions toward zero');
    Box.DecimalPlaces := 3;
    Check(Box.Text = '-1,240', 'Changing precision updates the current display');
    Box.DecimalSeparator := '.';
    Check(Box.Text = '-1.240', 'Changing separator preserves the current numeric value');
    Box.Clear;
    Check((Box.Text = '0.000') and (Box.Value = 0), 'Clearing the selection restores formatted zero');
    Box.Value := 5;
    Box.Text := ' ';
    Check(Box.Text = '0.000', 'Blank text assignments restore formatted zero');
    Box.Value := 1e12;
    Check(Box.ValueAsInteger = High(Integer), 'The integer view saturates above its range');
    Box.Value := -1e12;
    Check(Box.ValueAsInteger = Low(Integer), 'The integer view saturates below its range');
    Box.MaxValue := 20;
    Box.MinValue := 5;
    Box.Clear;
    Check(Box.Text = '5.000', 'Clearing respects a minimum above zero');
  finally
    Box.Free;
  end;
end;

procedure TestFloatingLimits;
var
  Box: TInputNumberBox;
  Candidate: string;
  SmallValue: Double;
begin
  Box := TInputNumberBox.Create(nil);
  try
    Box.ValueType := mntFloat;
    Box.DecimalSeparator := ',';
    Box.MinValue := 0;
    Box.MaxValue := 1.2e308;
    Box.Value := 1e308;
    Box.Increment := 1e308;
    Box.ButtonLayout := mnblStacked;
    Box.Increase;
    Check(Box.Value = Box.MaxValue, 'An overflowing increment stops at MaxValue');
    Check(Box.TryValidate(Candidate), 'The plain decimal remains valid at the upper limit');
    SmallValue := 1e-320;
    Box.Value := SmallValue;
    Check(Box.Value = SmallValue, 'A small Double survives plain decimal conversion');

    Box.MaxValue := 10;
    Box.Text := '11';
    Check(not Box.TryValidate(Candidate) and (Box.Text = '11'),
      'Range validation preserves the entered text');
    Box.Text := '10,00';
    Box.Increase;
    Check(Box.Text = '10,00', 'An increment at the limit preserves the entered text');
  finally
    Box.Free;
  end;
end;

begin
  try
    Application.Initialize;
    RegisterClass(TModernNumberBox);
    TestStreaming;
    TestFloatingLimits;
    TestDecimalPlacesAndDefaultBounds;
    TestNonEmptyAndIntegerView;
    WriteLn('ModernNumberBox value tests passed.');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
