unit ModernNumberBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Controls, Graphics, ModernEdit, ModernButton;

type
  TModernNumberType = (mntInteger, mntFloat);
  TModernNumberState = (mnsInvalid, mnsEmpty, mnsValid);

  TModernNumberButtonLayout = (mnblNone, mnblStacked, mnblRight, mnblLeftAndRight);

  TModernNumberButtonSymbol = (mnbsArrowsAndSigns, mnbsChevron);

  TModernNumberBox = class(TModernEdit)
  private
    FValueType: TModernNumberType;
    FAllowEmpty, FPreserveEmptyText: Boolean;
    FDecimalSeparator: Char;
    FDecimalPlaces: Integer;
    FIncreaseButton, FDecreaseButton: TModernButton;
    FButtonLayout: TModernNumberButtonLayout;
    FButtonWidth: Integer;
    FReadButtonWidthDefault: Boolean;
    FButtonSymbol: TModernNumberButtonSymbol;
    FButtonSymbolColor: TColor;
    FIncrement: Double;
    FMinValue, FMaxValue, FLoadedValue: Double;
    FHasLoadedValue, FHasLoadedMinValue, FHasLoadedMaxValue: Boolean;
    FUseMouseWheel: Boolean;
    function GetValue: Double;
    function GetValueAsInteger: Integer;
    function UsesFloat: Boolean;
    procedure SetValue(AValue: Double);
    procedure SetMinValue(AValue: Double);
    procedure SetMaxValue(AValue: Double);
    function HasLimits: Boolean;
    function StoreValue: Boolean;
    function StoreText: Boolean;
    function IntegerBounds(out Lower, Upper: Int64): Boolean;
    function InRange(IntegerValue: Int64; FloatValue: Double): Boolean;
    function ValueText(AValue: Double): string;
    function EmptyValueText: string;
    function FloatValueText(AValue: Double): string;
    procedure SetButtonSymbol(AValue: TModernNumberButtonSymbol);
    procedure SetButtonSymbolColor(AValue: TColor);
    procedure InvalidateButtons;
    function GetButtonColor(Index: Integer): TColor;
    procedure SetButtonColor(Index: Integer; AValue: TColor);
    function GetButtonFlat: Boolean;
    procedure SetButtonFlat(AValue: Boolean);
    function GetButtonRoundedCorners: Boolean;
    procedure SetButtonRoundedCorners(AValue: Boolean);
    procedure SetButtonLayout(AValue: TModernNumberButtonLayout);
    procedure SetButtonWidth(AValue: Integer);
    procedure SetIncrement(AValue: Double);
    function StoreIncrement: Boolean;
    procedure ButtonBounds(out IncreaseBounds, DecreaseBounds: TRect);
    procedure SpinClick(Sender: TObject);
    procedure Spin(Increase: Boolean);
    procedure SetValueType(AValue: TModernNumberType);
    procedure SetAllowEmpty(AValue: Boolean);
    procedure SetDecimalSeparator(AValue: Char);
    procedure SetDecimalPlaces(AValue: Integer);
  protected
    property PreserveEmptyText: Boolean read FPreserveEmptyText write FPreserveEmptyText;
    function NumberFormat: TFormatSettings;
    function FormatNumber(AValue: Double): string;
    function Parse(const Candidate: string; out IntegerValue: Int64; out FloatValue: Double): TModernNumberState;
    function ContentArea: TRect; override;
    procedure UpdateEmbeddedLayout; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure ReadState(Reader: TReader); override;
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure RealSetText(const AValue: TCaption); override;
    function PrepareReplacement(const Input: string; var Source, Value: string;
      var Caret: Integer): Boolean; override;
    function ValidateCandidate(const Value: string; var ErrorText: string): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function TryGetValue(out IntegerValue: Int64; out FloatValue: Double): TModernNumberState;
    property ValueAsInteger: Integer read GetValueAsInteger;
  published
    property DirectInput: Boolean read GetDirectInput write SetDirectInput default True;
    property ButtonLayout: TModernNumberButtonLayout read FButtonLayout write SetButtonLayout default mnblNone;
    property ButtonWidth: Integer read FButtonWidth write SetButtonWidth nodefault;
    property ButtonSymbol: TModernNumberButtonSymbol read FButtonSymbol write SetButtonSymbol default mnbsChevron;
    property ButtonSymbolColor: TColor read FButtonSymbolColor write SetButtonSymbolColor default clDefault;
    property Increment: Double read FIncrement write SetIncrement stored StoreIncrement;
    property UseMouseWheel: Boolean read FUseMouseWheel write FUseMouseWheel default True;
    property ButtonColor: TColor index 0 read GetButtonColor write SetButtonColor default clBtnFace;
    property ButtonHoverColor: TColor index 1 read GetButtonColor write SetButtonColor default clBtnHighlight;
    property ButtonPressedColor: TColor index 2 read GetButtonColor write SetButtonColor default clBtnShadow;
    property ButtonDisabledColor: TColor index 3 read GetButtonColor write SetButtonColor default clBtnFace;
    property ButtonBorderColor: TColor index 4 read GetButtonColor write SetButtonColor default clBtnShadow;
    property ButtonFlat: Boolean read GetButtonFlat write SetButtonFlat default False;
    property ButtonRoundedCorners: Boolean read GetButtonRoundedCorners write SetButtonRoundedCorners default True;
    property Alignment default taRightJustify;
    property Text stored StoreText;
    property MinValue: Double read FMinValue write SetMinValue stored HasLimits;
    property MaxValue: Double read FMaxValue write SetMaxValue stored HasLimits;
    property Value: Double read GetValue write SetValue stored StoreValue;
    property ValueType: TModernNumberType read FValueType write SetValueType default mntInteger;
    property AllowEmpty: Boolean read FAllowEmpty write SetAllowEmpty default True;
    property DecimalPlaces: Integer read FDecimalPlaces write SetDecimalPlaces default -1;
    property DecimalSeparator: Char read FDecimalSeparator write SetDecimalSeparator default #0;
  end;

implementation

uses
  Math, Forms, LCLIntf, LCLType;

const
  Int64Limit = 9223372036854775808.0;

resourcestring
  rsInvalidLimits = 'The numeric limits must be finite and in ascending order.';
  rsOutOfRange    = 'Enter a number within the configured limits.';
  rsNoIntegerInRange = 'The configured limits contain no signed 64-bit integer.';
  rsInvalidIncrement = 'Increment must be finite and greater than zero.';
  rsIncrease      = 'Increase value';
  rsDecrease      = 'Decrease value';
  rsNumberRequired = 'Enter a number.';
  rsInvalidInteger = 'Enter a signed 64-bit integer.';
  rsInvalidFloat  = 'Enter a finite decimal number.';
  rsInvalidSeparator = 'The decimal separator cannot be a digit, sign or space.';

type
  TModernNumberSpinButton = class(TModernButton)
  protected
    procedure Paint; override;
  end;

procedure TModernNumberSpinButton.Paint;
var
  Box: TModernNumberBox;
  CenterX, CenterY, HalfWidth, HalfHeight, Arm, Stroke, Direction: Integer;
  SymbolColor: TColor;
begin
  inherited Paint;
  Box    := TModernNumberBox(Owner);
  Stroke := Max(1, Scale96ToFont(1));
  HalfWidth := Min(Scale96ToFont(4), (ClientWidth - Stroke - 2) div 2);
  HalfHeight := Min(Scale96ToFont(2), (ClientHeight - Stroke - 2) div 2);
  if (HalfWidth < 1) or (HalfHeight < 1) then
    Exit;
  CenterX   := (ClientWidth - 1) div 2;
  CenterY   := (ClientHeight - 1) div 2;
  Direction := 1;
  if Self = Box.FIncreaseButton then
    Direction := -1;
  SymbolColor := Box.ButtonSymbolColor;
  if SymbolColor = clNone then
    Exit;
  if (CurrentTheme <> nil) or (SymbolColor = clDefault) then
    SymbolColor := EffectiveSymbolColor(SymbolColor);

  if Box.ButtonSymbol = mnbsChevron then
  begin
    PaintChevron(ClientRect, HalfWidth, HalfHeight, Stroke, SymbolColor,
      Self = Box.FIncreaseButton);
    Exit;
  end;

  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := SymbolColor;
  Canvas.Pen.Color   := SymbolColor;
  Canvas.Pen.Width   := Stroke;
  Canvas.Pen.Style   := psSolid;

  if Box.ButtonLayout = mnblStacked then
  begin
    DrawModernTriangle(Canvas,
      Types.Point(CenterX - HalfWidth, CenterY - Direction * HalfHeight),
      Types.Point(CenterX, CenterY + Direction * HalfHeight),
      Types.Point(CenterX + HalfWidth, CenterY - Direction * HalfHeight),
      SymbolColor, clNone, GetCanvasScaleFactor);
  end
  else
  begin
    Arm := Min(HalfWidth, (ClientHeight - Stroke - 2) div 2);
    Canvas.FillRect(CenterX - Arm, (ClientHeight - Stroke) div 2,
      CenterX + Arm + 1, (ClientHeight - Stroke) div 2 + Stroke);
    if Self = Box.FIncreaseButton then
      Canvas.FillRect((ClientWidth - Stroke) div 2, CenterY - Arm,
        (ClientWidth - Stroke) div 2 + Stroke, CenterY + Arm + 1);
  end;
end;

constructor TModernNumberBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FAllowEmpty    := True;
  Alignment      := taRightJustify;
  ControlStyle   := ControlStyle + [csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop];
  FButtonWidth   := 23;
  FButtonSymbol  := mnbsChevron;
  FButtonSymbolColor := clDefault;
  FIncrement     := 1;
  FDecimalPlaces := -1;
  FUseMouseWheel := True;
  FIncreaseButton := TModernNumberSpinButton.Create(Self);
  FIncreaseButton.Visible := False;
  FIncreaseButton.Color := clBtnFace;
  FIncreaseButton.Hint := rsIncrease;
  FIncreaseButton.ShowHint := True;
  FIncreaseButton.OnClick := @SpinClick;
  FIncreaseButton.Parent := Self;
  FDecreaseButton := TModernNumberSpinButton.Create(Self);
  FDecreaseButton.Visible := False;
  FDecreaseButton.Color := clBtnFace;
  FDecreaseButton.Hint := rsDecrease;
  FDecreaseButton.ShowHint := True;
  FDecreaseButton.OnClick := @SpinClick;
  FDecreaseButton.Parent := Self;
  Text := '0';
end;

destructor TModernNumberBox.Destroy;
begin
  Destroying;
  FreeAndNil(FIncreaseButton);
  FreeAndNil(FDecreaseButton);
  inherited Destroy;
end;

procedure TModernNumberBox.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  for I := 0 to ControlCount - 1 do
    if (Controls[I] <> FIncreaseButton) and (Controls[I] <> FDecreaseButton) and
      (Controls[I] <> EditLabel) and (Controls[I] <> MessageLabel) and (Controls[I].Owner = Root) then
      Proc(Controls[I]);
end;

procedure TModernNumberBox.ReadState(Reader: TReader);
begin
  if not FReadButtonWidthDefault then
  begin
    FReadButtonWidthDefault := True;
    ButtonWidth := 28;
  end;
  inherited ReadState(Reader);
end;

procedure TModernNumberBox.Loaded;
begin
  inherited Loaded;
  VisualChanged(Self);
  { Old streams can omit the upper bound or specify only a negative maximum. }
  if FHasLoadedMinValue and not FHasLoadedMaxValue then
    FMaxValue := MaxDouble
  else
  if FHasLoadedMaxValue and not FHasLoadedMinValue and (FMaxValue < 0) then
    FMinValue := -MaxDouble;
  FHasLoadedMinValue := False;
  FHasLoadedMaxValue := False;
  if FMinValue > FMaxValue then
    raise EConvertError.Create(rsInvalidLimits);
  if FHasLoadedValue then
  begin
    FHasLoadedValue := False;
    SetValue(FLoadedValue);
  end
  else if (DataBinding = nil) and ((Text = '0') or (Trim(Text) = '')) then
    Text := EmptyValueText;
end;

function TModernNumberBox.GetButtonColor(Index: Integer): TColor;
begin
  Result := clDefault;
  case Index of
    0:
      Result := FIncreaseButton.Color;
    1:
      Result := FIncreaseButton.HoverColor;
    2:
      Result := FIncreaseButton.PressedColor;
    3:
      Result := FIncreaseButton.DisabledColor;
    4:
      Result := FIncreaseButton.BorderColor;
  end;
end;

procedure TModernNumberBox.SetButtonColor(Index: Integer; AValue: TColor);

  procedure ApplyColor(Button: TModernButton);
  begin
    case Index of
      0:
        Button.Color      := AValue;
      1:
        Button.HoverColor := AValue;
      2:
        Button.PressedColor := AValue;
      3:
        Button.DisabledColor := AValue;
      4:
        Button.BorderColor := AValue;
    end;
  end;

begin
  ApplyColor(FIncreaseButton);
  ApplyColor(FDecreaseButton);
end;

function TModernNumberBox.GetButtonFlat: Boolean;
begin
  Result := FIncreaseButton.Flat;
end;

procedure TModernNumberBox.SetButtonFlat(AValue: Boolean);
begin
  FIncreaseButton.Flat := AValue;
  FDecreaseButton.Flat := AValue;
end;

function TModernNumberBox.GetButtonRoundedCorners: Boolean;
begin
  Result := FIncreaseButton.RoundedCorners;
end;

procedure TModernNumberBox.SetButtonRoundedCorners(AValue: Boolean);
begin
  FIncreaseButton.RoundedCorners := AValue;
  FDecreaseButton.RoundedCorners := AValue;
end;

procedure TModernNumberBox.InvalidateButtons;
begin
  FIncreaseButton.Invalidate;
  FDecreaseButton.Invalidate;
end;

procedure TModernNumberBox.SetButtonSymbol(AValue: TModernNumberButtonSymbol);
begin
  if FButtonSymbol = AValue then
    Exit;
  FButtonSymbol := AValue;
  InvalidateButtons;
end;

procedure TModernNumberBox.SetButtonSymbolColor(AValue: TColor);
begin
  if FButtonSymbolColor = AValue then
    Exit;
  FButtonSymbolColor := AValue;
  InvalidateButtons;
end;

procedure TModernNumberBox.SetButtonLayout(AValue: TModernNumberButtonLayout);
begin
  if FButtonLayout = AValue then
    Exit;
  FButtonLayout := AValue;
  VisualChanged(Self);
  InvalidateButtons;
end;

procedure TModernNumberBox.SetButtonWidth(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 1, High(SmallInt));
  if FButtonWidth = AValue then
    Exit;
  FButtonWidth := AValue;
  VisualChanged(Self);
end;

procedure TModernNumberBox.SetIncrement(AValue: Double);
begin
  if IsNan(AValue) or IsInfinite(AValue) or (AValue <= 0) then
    raise EConvertError.Create(rsInvalidIncrement);
  FIncrement := AValue;
end;

function TModernNumberBox.StoreIncrement: Boolean;
begin
  Result := FIncrement <> 1;
end;

procedure TModernNumberBox.ButtonBounds(out IncreaseBounds, DecreaseBounds: TRect);
var
  Inset, L, R, T, B, W, Mid, PPI: Integer;
  Field: TRect;
  DesignControl: TCustomDesignControl;
begin
  IncreaseBounds := Types.Rect(0, 0, 0, 0);
  DecreaseBounds := IncreaseBounds;
  if FButtonLayout = mnblNone then
    Exit;
  PPI := 96;
  DesignControl := GetParentDesignControl(Self);
  if (DesignControl <> nil) and (DesignControl.PixelsPerInch > 0) then
    PPI := DesignControl.PixelsPerInch;
  Inset := EmbeddedButtonInset;
  Field := FieldBounds;
  L := Field.Left + Inset;
  T := Field.Top + Inset;
  R := Field.Right - Inset;
  B := Field.Bottom - Inset;
  if (R <= L) or (B <= T) then
    Exit;
  W := Max(1, MulDiv(FButtonWidth, PPI, 96));
  if FButtonLayout = mnblStacked then
  begin
    if B - T < 2 then
      Exit;
    W   := Min(W, R - L);
    Mid := T + (B - T + 1) div 2;
    IncreaseBounds := Types.Rect(R - W, T, R, Mid);
    DecreaseBounds := Types.Rect(R - W, Mid, R, B);
  end
  else
  begin
    W := Min(W, (R - L) div 2);
    if W = 0 then
      Exit;
    IncreaseBounds := Types.Rect(R - W, T, R, B);
    if FButtonLayout = mnblRight then
      L := R - 2 * W;
    DecreaseBounds := Types.Rect(L, T, L + W, B);
  end;
end;

function TModernNumberBox.ContentArea: TRect;
var
  UpRect, DownRect: TRect;
begin
  Result := inherited ContentArea;
  ButtonBounds(UpRect, DownRect);
  if UpRect.Right = UpRect.Left then
    Exit;
  Result.Right := Min(Result.Right, UpRect.Left - Padding.Right);
  if FButtonLayout = mnblLeftAndRight then
    Result.Left  := Max(Result.Left, DownRect.Right + Padding.Left)
  else
    Result.Right := Min(Result.Right, DownRect.Left - Padding.Right);
  Result.Right := Max(Result.Left, Result.Right);
end;

procedure TModernNumberBox.UpdateEmbeddedLayout;
var
  UpRect, DownRect: TRect;
  Shown: Boolean;
  Radius: Integer;
begin
  inherited UpdateEmbeddedLayout;
  if (FDecreaseButton = nil) or (FIncreaseButton = nil) or (csDestroying in ComponentState) then
    Exit;
  ButtonBounds(UpRect, DownRect);
  Radius := Max(0, FieldCornerRadius - EmbeddedButtonInset);
  FIncreaseButton.SetEmbeddedCornerRadius(Radius);
  FDecreaseButton.SetEmbeddedCornerRadius(Radius);
  Shown := UpRect.Right > UpRect.Left;
  if not EqualRect(FIncreaseButton.BoundsRect, UpRect) then
    FIncreaseButton.BoundsRect := UpRect;
  if not EqualRect(FDecreaseButton.BoundsRect, DownRect) then
    FDecreaseButton.BoundsRect := DownRect;
  FIncreaseButton.Visible      := Shown;
  FDecreaseButton.Visible      := Shown;
  FIncreaseButton.Enabled      := Enabled and not ReadOnly;
  FDecreaseButton.Enabled      := Enabled and not ReadOnly;
end;

procedure TModernNumberBox.SpinClick(Sender: TObject);
begin
  if TModernButton(Sender).Visible then
    Spin(Sender = FIncreaseButton);
end;

procedure TModernNumberBox.KeyDown(var Key: Word; Shift: TShiftState);
var
  Increase: Boolean;
begin
  inherited KeyDown(Key, Shift);
  if (Shift <> []) or not (Key in [VK_UP, VK_DOWN]) or (FButtonLayout = mnblNone) or not Enabled or ReadOnly then
    Exit;
  Increase := Key = VK_UP;
  Key      := 0;
  Spin(Increase);
end;

function TModernNumberBox.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if Result or (WheelDelta = 0) or (Shift * [ssShift, ssCtrl, ssAlt, ssMeta] <> []) or not
    UseMouseWheel or not Focused or not Enabled or ReadOnly then
    Exit;
  Result := True;
  Spin(WheelDelta > 0);
end;

function DecimalText(Value: Double; const Settings: TFormatSettings): string;
var
  ExponentAt, DecimalAt, Exponent, Precision: Integer;
  Parsed: Double;
  Invariant: TFormatSettings;
  Negative: Boolean;
begin
  Invariant := Settings;
  Invariant.DecimalSeparator := '.';
  for Precision := 15 to 17 do
  begin
    Result := FloatToStrF(Value, ffGeneral, Precision, 0, Invariant);
    if TryStrToFloat(Result, Parsed, Invariant) and (Parsed = Value) then
      Break;
  end;
  ExponentAt := Pos('E', Result);
  if ExponentAt = 0 then
  begin
    DecimalAt := Pos('.', Result);
    if DecimalAt > 0 then
      Result[DecimalAt] := Settings.DecimalSeparator;
    Exit;
  end;
  Exponent := StrToInt(Copy(Result, ExponentAt + 1, MaxInt));
  SetLength(Result, ExponentAt - 1);
  Negative := Result[1] = '-';
  if Negative then
    Delete(Result, 1, 1);
  DecimalAt := Pos('.', Result);
  if DecimalAt = 0 then
    DecimalAt := Length(Result) + 1;
  Delete(Result, DecimalAt, 1);
  Inc(DecimalAt, Exponent - 1);
  if DecimalAt <= 0 then
    Result := '0' + Settings.DecimalSeparator + StringOfChar('0', -DecimalAt) + Result
  else
  if DecimalAt >= Length(Result) then
    Result := Result + StringOfChar('0', DecimalAt - Length(Result))
  else
    Insert(Settings.DecimalSeparator, Result, DecimalAt + 1);
  if Negative then
    Result := '-' + Result;
end;

function TModernNumberBox.FormatNumber(AValue: Double): string;
begin
  Result := DecimalText(AValue, NumberFormat);
end;

function TModernNumberBox.IntegerBounds(out Lower, Upper: Int64): Boolean;
begin
  Lower := Low(Int64);
  Upper := High(Int64);
  if not HasLimits then
    Exit(True);
  if (FMinValue >= Int64Limit) or (FMaxValue < -Int64Limit) then
    Exit(False);
  if FMinValue > -Int64Limit then
    Lower := Ceil64(FMinValue);
  if FMaxValue < Int64Limit then
    Upper := Floor64(FMaxValue);
  Result  := Lower <= Upper;
end;

function TModernNumberBox.InRange(IntegerValue: Int64; FloatValue: Double): Boolean;
var
  Lower, Upper: Int64;
begin
  if not UsesFloat then
    Result := IntegerBounds(Lower, Upper) and (IntegerValue >= Lower) and (IntegerValue <= Upper)
  else
    Result := not HasLimits or ((FloatValue >= FMinValue) and (FloatValue <= FMaxValue));
end;

function TModernNumberBox.UsesFloat: Boolean;
begin
  Result := ValueType = mntFloat;
end;

function TModernNumberBox.GetValueAsInteger: Integer;
var
  Number: Double;
begin
  Number := Value;
  if Number <= Low(Integer) then Exit(Low(Integer));
  if Number >= High(Integer) then Exit(High(Integer));
  Result := Trunc(Number);
end;

function TModernNumberBox.GetValue: Double;
var
  IntegerValue: Int64;
begin
  if TryGetValue(IntegerValue, Result) <> mnsValid then
    Exit(0);
  if not UsesFloat then
    Result := IntegerValue;
end;

function TModernNumberBox.FloatValueText(AValue: Double): string;
var
  Settings: TFormatSettings;
  RoundedValue: Double;
  IntegerValue: Int64;
begin
  Settings := NumberFormat;
  if HasLimits then
    AValue := EnsureRange(AValue, FMinValue, FMaxValue);
  if FDecimalPlaces >= 0 then
  begin
    Result := FloatToStrF(AValue, ffFixed, 0, FDecimalPlaces, Settings);
    if (Parse(Result, IntegerValue, RoundedValue) = mnsValid) and
      InRange(IntegerValue, RoundedValue) then
      Exit;
  end;
  Result := DecimalText(AValue, Settings);
end;

function TModernNumberBox.ValueText(AValue: Double): string;
var
  Lower, Upper, IntegerValue: Int64;
begin
  if UsesFloat then
    Exit(FloatValueText(AValue));

  if not IntegerBounds(Lower, Upper) then
    raise EConvertError.Create(rsNoIntegerInRange);
  if AValue <= -Int64Limit then
    IntegerValue := Lower
  else
  if AValue >= Int64Limit then
    IntegerValue := Upper
  else
    IntegerValue := EnsureRange(Round(AValue), Lower, Upper);
  Result := IntToStr(IntegerValue);
end;

function TModernNumberBox.EmptyValueText: string;
var
  Lower, Upper: Int64;
begin
  if UsesFloat or IntegerBounds(Lower, Upper) then
    Result := ValueText(0)
  else
    Result := '0';
end;

procedure TModernNumberBox.SetValue(AValue: Double);
begin
  if IsNan(AValue) or IsInfinite(AValue) then
    raise EConvertError.Create(rsInvalidFloat);
  if csLoading in ComponentState then
  begin
    FLoadedValue    := AValue;
    FHasLoadedValue := True;
  end
  else
    Text := ValueText(AValue);
end;

procedure TModernNumberBox.SetMinValue(AValue: Double);
begin
  if IsNan(AValue) or IsInfinite(AValue) or (not (csLoading in ComponentState) and (AValue > FMaxValue)) then
    raise EConvertError.Create(rsInvalidLimits);
  if csLoading in ComponentState then
    FHasLoadedMinValue := True;
  if FMinValue = AValue then
    Exit;
  FMinValue := AValue;
  ClearValidation;
end;

procedure TModernNumberBox.SetMaxValue(AValue: Double);
begin
  if IsNan(AValue) or IsInfinite(AValue) or (not (csLoading in ComponentState) and (AValue < FMinValue)) then
    raise EConvertError.Create(rsInvalidLimits);
  if csLoading in ComponentState then
    FHasLoadedMaxValue := True;
  if FMaxValue = AValue then
    Exit;
  FMaxValue := AValue;
  ClearValidation;
end;

function TModernNumberBox.HasLimits: Boolean;
begin
  Result := (FMinValue <> 0) or (FMaxValue <> 0);
end;

function TModernNumberBox.StoreValue: Boolean;
var
  IntegerValue: Int64;
  FloatValue: Double;
begin
  Result := (TryGetValue(IntegerValue, FloatValue) = mnsValid) and InRange(IntegerValue, FloatValue) and
    (Text = ValueText(Value));
end;

function TModernNumberBox.StoreText: Boolean;
begin
  Result := (Text <> '') and not StoreValue;
end;

procedure TModernNumberBox.Spin(Increase: Boolean);
var
  IntegerValue, PreviousInteger, IntegerStep, Lower, Upper: Int64;
  State: TModernNumberState;
  FloatValue, NextFloat: Double;
  Candidate: string;
begin
  if not Enabled or ReadOnly then
    Exit;
  State := TryGetValue(IntegerValue, FloatValue);
  if State = mnsInvalid then
    Exit;
  if not UsesFloat then
  begin
    if (FIncrement >= Int64Limit) or (Frac(FIncrement) <> 0) or not IntegerBounds(Lower, Upper) then
      Exit;
    PreviousInteger := IntegerValue;
    IntegerStep     := Trunc(FIncrement);
    if Increase then
    begin
      if IntegerValue > High(Int64) - IntegerStep then
        IntegerValue := High(Int64)
      else
        Inc(IntegerValue, IntegerStep);
    end
    else
    begin
      if IntegerValue < Low(Int64) + IntegerStep then
        IntegerValue := Low(Int64)
      else
        IntegerValue := IntegerValue - IntegerStep;
    end;
    IntegerValue := EnsureRange(IntegerValue, Lower, Upper);
    if (State = mnsValid) and (IntegerValue = PreviousInteger) then
      Exit;
    Candidate := IntToStr(IntegerValue);
  end
  else
  begin
    try
      if Increase then
      begin
        if FloatValue > MaxDouble - FIncrement then
          NextFloat := MaxDouble
        else
          NextFloat := FloatValue + FIncrement;
      end
      else
      begin
        if FloatValue < FIncrement - MaxDouble then
          NextFloat := -MaxDouble
        else
          NextFloat := FloatValue - FIncrement;
      end;
      if HasLimits then
        NextFloat := EnsureRange(NextFloat, FMinValue, FMaxValue);
      if (State = mnsValid) and (NextFloat = FloatValue) then
        Exit;
      Candidate := FloatValueText(NextFloat);
    except
      on E: EMathError do
        Exit;
    end;
  end;
  if (Candidate = Text) or ((MaxLength > 0) and (Length(Candidate) > MaxLength)) then
    Exit;
  SelectAll;
  SelText := Candidate;
end;

function TModernNumberBox.NumberFormat: TFormatSettings;
begin
  Result := DefaultFormatSettings;
  if FDecimalSeparator <> #0 then
    Result.DecimalSeparator := FDecimalSeparator;
  Result.ThousandSeparator  := #0;
end;

function TryParseLongDecimal(const Input: string; Separator: Char; out Value: Double): Boolean;
var
  Digits, Mantissa, SignText: string;
  DecimalPosition, FirstDigit, LastDigit, ErrorPosition: Integer;
begin
  Digits   := Input;
  SignText := '';
  if Digits[1] in ['+', '-'] then
  begin
    SignText := Digits[1];
    Delete(Digits, 1, 1);
  end;
  DecimalPosition := Pos(Separator, Digits);
  if DecimalPosition = 0 then
    DecimalPosition := Length(Digits) + 1
  else
    Delete(Digits, DecimalPosition, 1);

  FirstDigit := 1;
  while (FirstDigit <= Length(Digits)) and (Digits[FirstDigit] = '0') do
    Inc(FirstDigit);
  if FirstDigit > Length(Digits) then
  begin
    Value := 0;
    Exit(True);
  end;
  LastDigit := Length(Digits);
  while Digits[LastDigit] = '0' do
    Dec(LastDigit);

  { A finite Double formatted without an exponent can exceed the RTL parser's
    input length. Remove padding zeros and convert the same digits internally. }
  Mantissa := Copy(Digits, FirstDigit, LastDigit - FirstDigit + 1);
  if Length(Mantissa) > 1 then
    Insert('.', Mantissa, 2);
  Val(SignText + Mantissa + 'E' + IntToStr(DecimalPosition - FirstDigit - 1),
    Value, ErrorPosition);
  Result := ErrorPosition = 0;
end;

function TModernNumberBox.Parse(const Candidate: string; out IntegerValue: Int64;
  out FloatValue: Double): TModernNumberState;
var
  FormatSettings: TFormatSettings;
  Input: string;
  Position: Integer;
  HasSeparator, HasDigit: Boolean;
  ParsedFloat: Double;
begin
  IntegerValue := 0;
  FloatValue := 0;
  Input := Trim(Candidate);
  if Input = '' then
    Exit(mnsEmpty);

  Result   := mnsInvalid;
  FormatSettings := NumberFormat;
  Position := 1;
  if Input[Position] in ['+', '-'] then
    Inc(Position);
  HasSeparator := False;
  HasDigit     := False;
  while Position <= Length(Input) do
  begin
    if Input[Position] in ['0'..'9'] then
      HasDigit := True
    else
    if UsesFloat and not HasSeparator and (Input[Position] = FormatSettings.DecimalSeparator) then
      HasSeparator := True
    else
      Exit;
    Inc(Position);
  end;
  if not HasDigit then
    Exit;

  if not UsesFloat then
  begin
    if not TryStrToInt64(Input, IntegerValue) then
    begin
      IntegerValue := 0;
      Exit;
    end;
  end
  else
  begin
    try
      if not TryStrToFloat(Input, ParsedFloat, FormatSettings) and not
        TryParseLongDecimal(Input, FormatSettings.DecimalSeparator, ParsedFloat) then
        Exit;
      if IsNan(ParsedFloat) or IsInfinite(ParsedFloat) then
        Exit;
    except
      on E: EMathError do
        Exit;
    end;
    FloatValue := ParsedFloat;
  end;
  Result := mnsValid;
end;

function TModernNumberBox.TryGetValue(out IntegerValue: Int64; out FloatValue: Double): TModernNumberState;
begin
  Result := Parse(Text, IntegerValue, FloatValue);
end;

procedure TModernNumberBox.RealSetText(const AValue: TCaption);
begin
  if not FPreserveEmptyText and (DataBinding = nil) and (Trim(AValue) = '') then
  begin
    if not (csLoading in ComponentState) then
      inherited RealSetText(EmptyValueText);
  end
  else
    inherited RealSetText(AValue);
end;

function TModernNumberBox.PrepareReplacement(const Input: string; var Source, Value: string;
  var Caret: Integer): Boolean;
begin
  Result := inherited PrepareReplacement(Input, Source, Value, Caret);
  if Result and not FPreserveEmptyText and (DataBinding = nil) and (Trim(Value) = '') then
  begin
    Value := EmptyValueText;
    Source := Value;
    Caret := Length(Value);
  end;
end;

function TModernNumberBox.ValidateCandidate(const Value: string; var ErrorText: string): Boolean;
var
  IntegerValue: Int64;
  FloatValue: Double;
begin
  case Parse(Value, IntegerValue, FloatValue) of
    mnsValid:
    begin
      if InRange(IntegerValue, FloatValue) then
        Exit(True);
      ErrorText := rsOutOfRange;
    end;
    mnsEmpty:
    begin
      if (FPreserveEmptyText or (DataBinding <> nil)) and AllowEmpty then
        Exit(True);
      ErrorText := rsNumberRequired;
    end;
    mnsInvalid:
      if not UsesFloat then
        ErrorText := rsInvalidInteger
      else
        ErrorText := rsInvalidFloat;
  end;
  Result := False;
end;

procedure TModernNumberBox.SetValueType(AValue: TModernNumberType);
var
  PreviousValue: Double;
  IntegerValue: Int64;
  Reformat: Boolean;
begin
  if FValueType = AValue then
    Exit;
  Reformat := (DataBinding = nil) and not (csLoading in ComponentState) and
    (TryGetValue(IntegerValue, PreviousValue) = mnsValid);
  if Reformat and not UsesFloat then PreviousValue := IntegerValue;
  FValueType := AValue;
  ClearValidation;
  if Reformat then SetValue(PreviousValue);
end;

procedure TModernNumberBox.SetAllowEmpty(AValue: Boolean);
begin
  if FAllowEmpty = AValue then
    Exit;
  FAllowEmpty := AValue;
  ClearValidation;
end;

procedure TModernNumberBox.SetDecimalPlaces(AValue: Integer);
var
  PreviousValue: Double;
  IntegerValue: Int64;
  Reformat: Boolean;
begin
  AValue := EnsureRange(AValue, -1, 18);
  if AValue = FDecimalPlaces then Exit;
  Reformat := (DataBinding = nil) and not (csLoading in ComponentState) and
    UsesFloat and (TryGetValue(IntegerValue, PreviousValue) = mnsValid);
  FDecimalPlaces := AValue;
  if Reformat then
    SetValue(PreviousValue);
end;

procedure TModernNumberBox.SetDecimalSeparator(AValue: Char);
var
  PreviousValue: Double;
  IntegerValue: Int64;
  Reformat: Boolean;
begin
  if FDecimalSeparator = AValue then
    Exit;
  if (AValue <> #0) and (AValue in [#1..#32, '0'..'9', '+', '-']) then
    raise EConvertError.Create(rsInvalidSeparator);
  Reformat := (DataBinding = nil) and not (csLoading in ComponentState) and UsesFloat and
    (TryGetValue(IntegerValue, PreviousValue) = mnsValid);
  FDecimalSeparator := AValue;
  ClearValidation;
  if Reformat then
  begin
    SetValue(PreviousValue);
    Exit;
  end;
  if (DataBinding <> nil) and not DataBinding.Pending then
    DataBinding.Refresh(Self);
end;

end.
