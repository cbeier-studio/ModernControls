unit ModernTimeEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ModernButton, ModernEditButton, ModernPopupForm;

type
  TModernTimeStatus = (mtsEmpty, mtsInvalid, mtsValid);

  TModernTimeEdit = class(TModernEditButton)
  private
    FPopup: TModernPopupForm;
    FWheel: TCustomControl;
    FPickerAccessory: TWinControl;
    FPickedText: string;
    FConfirm, FCancel: TModernButton;
    FPopupGuard: PBoolean;
    FClosing, FClosedOnButtonPress: Boolean;
    FPopupColors: array[0..6] of TColor;
    FAllowEmpty, FShowSeconds, FOpening: Boolean;
    FTimeSeparator, FDefaultTimeSeparator: Char;
    FDefaultNow: Boolean;
    FTimeFormat, FTimeAMString, FTimePMString: string;
  private
    procedure SetDefaultNow(Value: Boolean);
    procedure SetTimeSeparator(Value: Char);
    procedure SetTimeOption(Index: Integer; const Value: string);
    procedure UpdateTimeFormat(WasValid: Boolean; PreviousTime: TDateTime);
    function TimeSettings: TFormatSettings;
    function EffectiveTimeFormat: string;
    function PickerShowsSeconds: Boolean;
    function GetTime: TDateTime;
    function GetIsEmpty: Boolean;
    function GetDroppedDown: Boolean;
    procedure SetTime(Value: TDateTime);
    procedure SetAllowEmpty(Value: Boolean);
    procedure SetShowSeconds(Value: Boolean);
    procedure OpenPicker(Sender: TObject);
    procedure ShowPicker(Data: PtrInt);
    procedure PopupDeactivate(Sender: TObject);
    procedure ApplyPopupColors;
    function EffectivePopupColor(Index: Integer): TColor;
    procedure SetPopupColor(Index: Integer; Value: TColor);
    function GetPopupColor(Index: Integer): TColor;
    procedure ConfirmClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
    procedure ApplyPickedTime(Data: PtrInt);
  protected
    function CreatePickerAccessory(AOwner: TComponent): TWinControl; virtual;
    procedure ResetPickerAccessory; virtual;
    procedure FocusTimePicker(Reverse: Boolean);
    function FormatPickedTime(Value: TDateTime): string; virtual;
    function FormatEditorTime(Value: TDateTime): string; virtual;
    function ParseEditorTime(const Value: string; out ATime: TDateTime): TModernTimeStatus; virtual;
    function FormatTime(Value: TDateTime): string;
    procedure Loaded; override;
    function ParseTime(const Value: string; out ATime: TDateTime): TModernTimeStatus;
    function CreateButton: TModernButton; override;
    procedure ThemeChanged; override;
    function ValidateCandidate(const Value: string; var ErrorText: string): Boolean; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure FinishPicker(Accept, RestoreFocus: Boolean);
    procedure EnabledChanged; override;
    procedure DoSendShowHideToInterface; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function TryGetTime(out ATime: TDateTime): TModernTimeStatus;
    property Time: TDateTime read GetTime write SetTime;
    property IsEmpty: Boolean read GetIsEmpty;
    property DroppedDown: Boolean read GetDroppedDown;
  published
    property BorderSpacing;
    property DefaultNow: Boolean read FDefaultNow write SetDefaultNow default False;
    property DirectInput: Boolean read GetDirectInput write SetDirectInput default True;
    property TimeFormat: string index 0 read FTimeFormat write SetTimeOption;
    property TimeSeparator: Char read FTimeSeparator write SetTimeSeparator default #0;
    property TimeAMString: string index 1 read FTimeAMString write SetTimeOption;
    property TimePMString: string index 2 read FTimePMString write SetTimeOption;
    property AllowEmpty: Boolean read FAllowEmpty write SetAllowEmpty default True;
    property ShowSeconds: Boolean read FShowSeconds write SetShowSeconds default False;
    property PopupColor: TColor index 0 read GetPopupColor write SetPopupColor default clWindow;
    property PopupTextColor: TColor index 1 read GetPopupColor write SetPopupColor default clDefault;
    property PopupBorderColor: TColor index 2 read GetPopupColor write SetPopupColor default clBtnShadow;
    property PopupHoverColor: TColor index 3 read GetPopupColor write SetPopupColor default clBtnFace;
    property PopupSelectionColor: TColor index 4 read GetPopupColor write SetPopupColor default clHighlight;
    property PopupSelectionTextColor: TColor index 5 read GetPopupColor write SetPopupColor default clHighlightText;
    property PopupFocusColor: TColor index 6 read GetPopupColor write SetPopupColor default clWindowText;
  end;

implementation

uses
  ModernThemeManager,
  Math, Types, LCLType, LCLIntf, LMessages
  {$IFDEF LCLWin32}, Windows{$ENDIF};

resourcestring
  rsHours      = 'Hours';
  rsMinutes    = 'Minutes';
  rsSeconds    = 'Seconds';
  rsApplyTime  = 'Apply';
  rsCancelTime = 'Cancel';
  rsTimeRequired = 'Enter a time.';
  rsTimeInvalid = 'Enter a valid time in the format %s.';
  rsTimeOutOfRange = 'Use a time from midnight up to the end of the day.';

type
  TTimeEditButton = class(TModernEditEmbeddedButton)
  protected
    procedure Paint; override;
  end;

  TTimeWheel = class(TCustomControl)
  private
    FEditor: TModernTimeEdit;
    FValues: array[0..2] of Integer;
    FColumnCount, FActiveColumn, FHoverColumn, FHoverRow: Integer;
    FRowsBottom: Integer;
    function ColumnAt(X: Integer): Integer;
    function RowAt(Y: Integer): Integer;
    function RowBounds(Column, Row: Integer): Types.TRect;
    procedure MoveValue(Delta: Integer);
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    procedure Paint; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: Types.TPoint): Boolean; override;
  public
    constructor CreateFor(AOwner: TComponent; Editor: TModernTimeEdit);
    procedure Reset(Value: TDateTime);
    function Seconds: Integer;
  end;

const
  WheelRows = 5;
  CenterRow = 3;
  WheelPeriods: array[0..2] of Integer = (24, 60, 60);

constructor TTimeWheel.CreateFor(AOwner: TComponent; Editor: TModernTimeEdit);
begin
  inherited Create(AOwner);
  FEditor      := Editor;
  TabStop      := True;
  ControlStyle := ControlStyle + [csOpaque];
end;

procedure TTimeWheel.Reset(Value: TDateTime);
var
  Millisecond, Hour, Minute, Second: Word;
begin
  DecodeTime(Value, Hour, Minute, Second, Millisecond);
  FValues[0]    := Hour;
  FValues[1]    := Minute;
  FValues[2]    := Second;
  FColumnCount  := 2 + Ord(FEditor.PickerShowsSeconds);
  FActiveColumn := 0;
  FHoverColumn  := -1;
  FHoverRow     := -1;
  Invalidate;
end;

function TTimeWheel.Seconds: Integer;
begin
  Result := FValues[0] * 3600 + FValues[1] * 60;
  if FColumnCount = 3 then
    Inc(Result, FValues[2]);
end;

function TTimeWheel.RowBounds(Column, Row: Integer): Types.TRect;
begin
  Result := Types.Rect(1 + Column * (ClientWidth - 2) div FColumnCount, 1 + Row * (FRowsBottom - 1) div
    (WheelRows + 1), 1 + (Column + 1) * (ClientWidth - 2) div FColumnCount, 1 + (Row + 1) *
    (FRowsBottom - 1) div (WheelRows + 1));
end;

function TTimeWheel.ColumnAt(X: Integer): Integer;
begin
  if (FColumnCount = 0) or (X < 1) or (X >= ClientWidth - 1) then
    Exit(-1);
  Result := 0;
  while X >= RowBounds(Result, 0).Right do
    Inc(Result);
end;

function TTimeWheel.RowAt(Y: Integer): Integer;
begin
  if (FColumnCount = 0) or (Y < 1) or (Y >= FRowsBottom) then
    Exit(-1);
  Result := 0;
  while Y >= RowBounds(0, Result).Bottom do
    Inc(Result);
end;

procedure TTimeWheel.Paint;
var
  R: Types.TRect;
  Column, Row, Value, Inset: Integer;
  TextValue: string;
  Surface, Ink, Fill, Stroke: TColor;
begin
  if FColumnCount = 0 then
    Exit;
  Surface := FEditor.EffectivePopupColor(0);
  Ink     := FEditor.EffectivePopupColor(1);
  if Ink = clDefault then
    Ink := clWindowText;
  Canvas.Brush.Color := Surface;
  Canvas.FillRect(ClientRect);
  if FEditor.EffectivePopupColor(2) <> clNone then
  begin
    Canvas.Brush.Color := FEditor.EffectivePopupColor(2);
    Canvas.FrameRect(ClientRect);
  end;
  Canvas.Font.Assign(Font);
  Inset := Max(1, Scale96ToFont(3));
  for Column := 0 to FColumnCount - 1 do
    for Row := 0 to WheelRows do
    begin
      R      := RowBounds(Column, Row);
      Canvas.Font.Color := Ink;
      Canvas.Font.Style := Font.Style;
      Fill   := Surface;
      Stroke := clNone;
      if Row = 0 then
      begin
        case Column of
          0:
            TextValue := rsHours;
          1:
            TextValue := rsMinutes;
          else
            TextValue := rsSeconds;
        end;
      end
      else
      begin
        Value     := (FValues[Column] + Row - CenterRow + WheelPeriods[Column]) mod WheelPeriods[Column];
        TextValue := Format('%.2d', [Value]);
        if Row = CenterRow then
        begin
          Fill := FEditor.EffectivePopupColor(4);
          Canvas.Font.Color := FEditor.EffectivePopupColor(5);
          if Column = FActiveColumn then
            Stroke := FEditor.EffectivePopupColor(6);
          Canvas.Font.Style := Font.Style + [fsBold];
        end
        else
        if (Column = FHoverColumn) and (Row = FHoverRow) then
          Fill := FEditor.EffectivePopupColor(3);
      end;
      InflateRect(R, -Inset, -1);
      if (Fill <> Surface) or (Stroke <> clNone) then
        DrawModernRoundedRect(Canvas, R, Inset, Ord(Stroke <> clNone),
          Fill, Stroke, clNone, GetCanvasScaleFactor);
      Canvas.Brush.Style := bsClear;
      Canvas.TextRect(R, R.Left + (R.Right - R.Left - Canvas.TextWidth(TextValue)) div 2,
        R.Top + (R.Bottom - R.Top - Canvas.TextHeight(TextValue)) div 2, TextValue);
      Canvas.Brush.Style := bsSolid;
    end;
end;

procedure TTimeWheel.MoveValue(Delta: Integer);
var
  Period: Integer;
begin
  Period := WheelPeriods[FActiveColumn];
  FValues[FActiveColumn] := (FValues[FActiveColumn] + (Delta mod Period) + Period) mod Period;
  Invalidate;
end;

procedure TTimeWheel.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTALLKEYS or DLGC_WANTTAB or DLGC_WANTARROWS;
end;

procedure TTimeWheel.KeyDown(var Key: Word; Shift: TShiftState);
var
  Accept: Boolean;
begin
  inherited KeyDown(Key, Shift);
  if (Shift <> []) and not ((Key = LCLType.VK_TAB) and (Shift = [ssShift])) then
    Exit;
  case Key of
    LCLType.VK_LEFT:
      FActiveColumn := (FActiveColumn + FColumnCount - 1) mod FColumnCount;
    LCLType.VK_RIGHT:
      FActiveColumn := (FActiveColumn + 1) mod FColumnCount;
    LCLType.VK_TAB:
    begin
      if (FEditor.FPickerAccessory <> nil) and
        (((ssShift in Shift) and (FActiveColumn = 0)) or
         ((Shift = []) and (FActiveColumn = FColumnCount - 1))) then
      begin
        Key := 0;
        if FEditor.FPickerAccessory.CanFocus then
          FEditor.FPickerAccessory.SetFocus;
        Exit;
      end;
      FActiveColumn := (FActiveColumn + FColumnCount + 1 - 2 * Ord(ssShift in Shift)) mod FColumnCount;
    end;
    LCLType.VK_UP:
      MoveValue(-1);
    LCLType.VK_DOWN:
      MoveValue(1);
    LCLType.VK_PRIOR:
      MoveValue(-WheelRows);
    LCLType.VK_NEXT:
      MoveValue(WheelRows);
    LCLType.VK_HOME:
      FValues[FActiveColumn] := 0;
    LCLType.VK_END:
      FValues[FActiveColumn] := WheelPeriods[FActiveColumn] - 1;
    LCLType.VK_RETURN, LCLType.VK_ESCAPE, LCLType.VK_F4:
    begin
      Accept := Key = LCLType.VK_RETURN;
      Key    := 0;
      FEditor.FinishPicker(Accept, True);
      Exit;
    end;
    else
      Exit;
  end;
  Key := 0;
  Invalidate;
end;

procedure TTimeWheel.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Column, Row: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button <> mbLeft then
    Exit;
  Column := ColumnAt(X);
  Row    := RowAt(Y);
  if (Column < 0) or (Row <= 0) then
    Exit;
  FActiveColumn := Column;
  MoveValue(Row - CenterRow);
  if (FEditor.FPickerAccessory <> nil) and CanFocus then
    SetFocus;
end;

procedure TTimeWheel.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Column, Row: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  Column := ColumnAt(X);
  Row    := RowAt(Y);
  if (Column = FHoverColumn) and (Row = FHoverRow) then
    Exit;
  FHoverColumn := Column;
  FHoverRow    := Row;
  Invalidate;
end;

procedure TTimeWheel.MouseLeave;
begin
  inherited MouseLeave;
  FHoverColumn := -1;
  FHoverRow    := -1;
  Invalidate;
end;

function TTimeWheel.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: Types.TPoint): Boolean;
var
  Column: Integer;
  Step: Integer;
begin
  Column := ColumnAt(MousePos.X);
  if (Column < 0) or (RowAt(MousePos.Y) < 0) or (WheelDelta = 0) then
    Exit(inherited DoMouseWheel(Shift, WheelDelta, MousePos));
  FActiveColumn := Column;
  Step := Sign(WheelDelta) * Max(1, Abs(WheelDelta) div 120);
  MoveValue(-Step);
  Result := True;
end;

procedure TTimeEditButton.Paint;
var
  Radius, Side: Integer;
  Area: TRect;
begin
  inherited Paint;
  if (Caption <> '') or not Glyph.Empty or (Images <> nil) then
    Exit;
  Radius := Min(Min(ClientWidth, ClientHeight) div 2 - Scale96ToFont(2), ClientHeight div 4);
  if TModernTimeEdit(Owner).ImageWidth > 0 then
    Radius := Min(Min(ClientWidth, ClientHeight) div 2 - Scale96ToFont(2),
      (Scale96ToFont(TModernTimeEdit(Owner).ImageWidth) - 1) div 2);
  if Radius < Scale96ToFont(3) then
    Exit;
  Side := 2 * Radius + 1;
  Area := Types.Bounds((ClientWidth - Side) div 2, (ClientHeight - Side) div 2, Side, Side);
  DrawModernClock(Canvas, Area, EffectiveSymbolColor(Font.Color), GetCanvasScaleFactor);
end;

function TModernTimeEdit.CreateButton: TModernButton;
begin
  Result := TTimeEditButton.Create(Self);
end;

constructor TModernTimeEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FAllowEmpty     := True;
  FPopupColors[0] := clWindow;
  FPopupColors[1] := clDefault;
  FPopupColors[2] := clBtnShadow;
  FPopupColors[3] := clBtnFace;
  FPopupColors[4] := clHighlight;
  FPopupColors[5] := clHighlightText;
  FPopupColors[6] := clWindowText;
  FDefaultTimeSeparator := DefaultFormatSettings.TimeSeparator;
  Button.Caption   := '';
  Button.OnClick   := @OpenPicker;
end;

destructor TModernTimeEdit.Destroy;
begin
  if FPopupGuard <> nil then
    FPopupGuard^ := False;
  Application.RemoveAsyncCalls(Self);
  if FPopup <> nil then
    FPopup.OnDeactivate := nil;
  FreeAndNil(FPopup);
  inherited Destroy;
end;

procedure TModernTimeEdit.KeyDown(var Key: Word; Shift: TShiftState);
begin
  FClosedOnButtonPress := False;
  inherited KeyDown(Key, Shift);
  if (Key = LCLType.VK_DOWN) and (Shift = [ssAlt]) then
  begin
    Key := 0;
    Application.QueueAsyncCall(@ShowPicker, 1);
  end;
end;

function TModernTimeEdit.GetPopupColor(Index: Integer): TColor;
begin
  Result := FPopupColors[Index];
end;

procedure TModernTimeEdit.SetPopupColor(Index: Integer; Value: TColor);
begin
  if FPopupColors[Index] = Value then
    Exit;
  FPopupColors[Index] := Value;
  if FPopup <> nil then
    ApplyPopupColors;
end;

function TModernTimeEdit.EffectivePopupColor(Index: Integer): TColor;
var
  Palette: TModernTheme;
begin
  Result  := FPopupColors[Index];
  Palette := CurrentTheme;
  if Palette = nil then
    Exit;
  case Index of
    0:
      Result := Palette.SurfaceColor;
    1, 5:
      Result := Palette.TextColor;
    2:
      Result := Palette.BorderColor;
    3:
      Result := Palette.HoverColor;
    4:
      Result := Palette.SelectionColor;
    6:
      Result := Palette.FocusColor;
  end;
end;

procedure TModernTimeEdit.ThemeChanged;
begin
  inherited ThemeChanged;
  if FWheel <> nil then
    ApplyPopupColors;
end;

procedure TModernTimeEdit.ApplyPopupColors;
begin
  FPopup.Color   := EffectivePopupColor(0);
  FConfirm.Color := EffectivePopupColor(4);
  FConfirm.HoverColor := clDefault;
  FConfirm.PressedColor := clDefault;
  FConfirm.BorderColor := EffectivePopupColor(6);
  FConfirm.Font.Color := EffectivePopupColor(5);
  FCancel.Color  := EffectivePopupColor(0);
  FCancel.HoverColor := EffectivePopupColor(3);
  FCancel.PressedColor := EffectivePopupColor(3);
  FCancel.BorderColor := EffectivePopupColor(2);
  FCancel.Font.Color := EffectivePopupColor(1);
  if FCancel.Font.Color = clDefault then
    FCancel.Font.Color := clWindowText;
  FWheel.Invalidate;
  FPopup.Invalidate;
end;

procedure TModernTimeEdit.Loaded;
begin
  inherited Loaded;
  if FDefaultNow and IsEmpty and not (csDesigning in ComponentState) then
    Time := SysUtils.Time;
end;

procedure TModernTimeEdit.SetDefaultNow(Value: Boolean);
begin
  if Value = FDefaultNow then
    Exit;
  FDefaultNow := Value;
  if Value and IsEmpty and (ComponentState * [csLoading, csDesigning] = []) then
    Time := SysUtils.Time;
end;

function TModernTimeEdit.TimeSettings: TFormatSettings;
begin
  Result := DefaultFormatSettings;
  Result.TimeSeparator := FTimeSeparator;
  if Result.TimeSeparator = #0 then
    Result.TimeSeparator := FDefaultTimeSeparator;
  if Result.TimeSeparator in [#0..#32, '0'..'9'] then
    Result.TimeSeparator := ':';
  if FTimeAMString <> '' then
    Result.TimeAMString := FTimeAMString;
  if FTimePMString <> '' then
    Result.TimePMString := FTimePMString;
  if Result.TimeAMString = '' then
    Result.TimeAMString := 'AM';
  if Result.TimePMString = '' then
    Result.TimePMString := 'PM';
end;

function TModernTimeEdit.EffectiveTimeFormat: string;
begin
  if FTimeFormat <> '' then
    Exit(FTimeFormat);
  Result := 'hh:nn';
  if ShowSeconds then
    Result := Result + ':ss';
end;

function TModernTimeEdit.PickerShowsSeconds: Boolean;
begin
  Result := Pos(':s', LowerCase(EffectiveTimeFormat)) > 0;
end;

function TModernTimeEdit.CreatePickerAccessory(AOwner: TComponent): TWinControl;
begin
  Result := nil;
end;

procedure TModernTimeEdit.ResetPickerAccessory;
begin
end;

procedure TModernTimeEdit.FocusTimePicker(Reverse: Boolean);
var
  Wheel: TTimeWheel;
begin
  Wheel := TTimeWheel(FWheel);
  if (Wheel = nil) or not Wheel.CanFocus then
    Exit;
  Wheel.FActiveColumn := (Wheel.FColumnCount - 1) * Ord(Reverse);
  Wheel.Invalidate;
  Wheel.SetFocus;
end;

function TModernTimeEdit.FormatPickedTime(Value: TDateTime): string;
begin
  Result := FormatEditorTime(Value);
end;

function TModernTimeEdit.FormatEditorTime(Value: TDateTime): string;
begin
  Result := FormatTime(Value);
end;

function TModernTimeEdit.ParseEditorTime(const Value: string; out ATime: TDateTime): TModernTimeStatus;
begin
  Result := ParseTime(Value, ATime);
end;

function TModernTimeEdit.FormatTime(Value: TDateTime): string;
begin
  Result := FormatDateTime(EffectiveTimeFormat, Value, TimeSettings);
end;

function TModernTimeEdit.ParseTime(const Value: string; out ATime: TDateTime): TModernTimeStatus;
var
  Input, Pattern, AMMarker, PMMarker: string;
  Settings: TFormatSettings;
  Candidate: TDateTime;

  function NormalizePeriod(const Text, AMText, PMText: string): string;
  var
    AMStart, PMStart: Integer;
    MatchesAM, MatchesPM: Boolean;
  begin
    AMStart := Length(Text) - Length(AMText) + 1;
    PMStart := Length(Text) - Length(PMText) + 1;
    MatchesAM := (AMStart > 1) and SameText(Copy(Text, AMStart, MaxInt), AMText);
    MatchesPM := (PMStart > 1) and SameText(Copy(Text, PMStart, MaxInt), PMText);
    if MatchesPM and (not MatchesAM or (PMStart < AMStart)) then
      Exit(Copy(Text, 1, PMStart - 1) + ' PM');
    if MatchesAM then
      Exit(Copy(Text, 1, AMStart - 1) + ' AM');
    Result := Text;
  end;

begin
  ATime := 0;
  Input := Trim(Value);
  if Input = '' then
    Exit(mtsEmpty);
  Settings := TimeSettings;
  Pattern := LowerCase(EffectiveTimeFormat);
  AMMarker := Settings.TimeAMString;
  PMMarker := Settings.TimePMString;
  if Pos('am/pm', Pattern) > 0 then
  begin
    AMMarker := 'AM';
    PMMarker := 'PM';
  end
  else if Pos('a/p', Pattern) > 0 then
  begin
    AMMarker := 'A';
    PMMarker := 'P';
  end;
  if (Pos('ampm', Pattern) > 0) or (Pos('am/pm', Pattern) > 0) or
    (Pos('a/p', Pattern) > 0) then
    Pattern := NormalizePeriod(Input, AMMarker, PMMarker)
  else
    Pattern := Input;
  Settings.TimeAMString := 'AM';
  Settings.TimePMString := 'PM';
  if TryStrToTime(Pattern, Candidate, Settings) and SameText(Input, Trim(FormatTime(Candidate))) then
  begin
    ATime := Candidate;
    Exit(mtsValid);
  end;
  Result := mtsInvalid;
end;

procedure TModernTimeEdit.UpdateTimeFormat(WasValid: Boolean; PreviousTime: TDateTime);
begin
  ValidationChanged;
  if (DataBinding <> nil) and not DataBinding.Pending then
    DataBinding.Refresh(Self)
  else if WasValid and not (csLoading in ComponentState) then
    Time := PreviousTime;
end;

procedure TModernTimeEdit.SetTimeSeparator(Value: Char);
var
  PreviousTime: TDateTime;
  WasValid: Boolean;
begin
  if Value = FTimeSeparator then
    Exit;
  if (Value <> #0) and (Value in [#1..#32, '0'..'9']) then
    raise EConvertError.Create('TimeSeparator must be a non-digit printable character or #0');
  WasValid := TryGetTime(PreviousTime) = mtsValid;
  FTimeSeparator := Value;
  UpdateTimeFormat(WasValid, PreviousTime);
end;

procedure TModernTimeEdit.SetTimeOption(Index: Integer; const Value: string);
var
  PreviousTime: TDateTime;
  WasValid: Boolean;
begin
  WasValid := TryGetTime(PreviousTime) = mtsValid;
  case Index of
    0: FTimeFormat := Value;
    1: FTimeAMString := Value;
    2: FTimePMString := Value;
  end;
  if Index = 0 then
    FinishPicker(False, False);
  UpdateTimeFormat(WasValid, PreviousTime);
end;

function TModernTimeEdit.TryGetTime(out ATime: TDateTime): TModernTimeStatus;
begin
  Result := ParseEditorTime(Text, ATime);
end;

function TModernTimeEdit.GetTime: TDateTime;
begin
  TryGetTime(Result);
end;

procedure TModernTimeEdit.SetTime(Value: TDateTime);
var
  LastMillisecond: TDateTime;
begin
  if IsNan(Value) or IsInfinite(Value) or (Value < 0) or (Value >= 1) then
    raise EConvertError.Create(rsTimeOutOfRange);
  LastMillisecond := EncodeTime(23, 59, 59, 999);
  if Value > LastMillisecond then
    Value := LastMillisecond;
  Text := FormatEditorTime(Value);
end;

function TModernTimeEdit.GetIsEmpty: Boolean;
begin
  Result := Trim(Text) = '';
end;

procedure TModernTimeEdit.SetAllowEmpty(Value: Boolean);
begin
  if Value = FAllowEmpty then
    Exit;
  FAllowEmpty := Value;
  ValidationChanged;
end;

procedure TModernTimeEdit.SetShowSeconds(Value: Boolean);
var
  PreviousTime: TDateTime;
  WasValid: Boolean;
begin
  if Value = FShowSeconds then
    Exit;
  FinishPicker(False, False);
  WasValid     := TryGetTime(PreviousTime) = mtsValid;
  FShowSeconds := Value;
  UpdateTimeFormat(WasValid, PreviousTime);
end;

function TModernTimeEdit.ValidateCandidate(const Value: string; var ErrorText: string): Boolean;
var
  Candidate: TDateTime;
  Pattern: string;
begin
  case ParseEditorTime(Value, Candidate) of
    mtsValid:
      Result := True;
    mtsEmpty:
    begin
      Result := AllowEmpty;
      if not Result then
        ErrorText := rsTimeRequired;
    end;
    else
      Pattern := StringReplace(EffectiveTimeFormat, ':', TimeSettings.TimeSeparator, [rfReplaceAll]);
      ErrorText := Format(rsTimeInvalid, [Pattern]);
      Result    := False;
  end;
end;

function TModernTimeEdit.GetDroppedDown: Boolean;
begin
  Result := (FPopup <> nil) and FPopup.Visible;
end;

procedure TModernTimeEdit.OpenPicker(Sender: TObject);
begin
  if FClosedOnButtonPress then
  begin
    FClosedOnButtonPress := False;
    Exit;
  end;
  Application.QueueAsyncCall(@ShowPicker, Ord(not DroppedDown));
end;

procedure TModernTimeEdit.ShowPicker(Data: PtrInt);
var
  InitialTime: TDateTime;
  ParentForm: TCustomForm;
  InitialFocus: TWinControl;
  Work, Bounds: Types.TRect;
  TopEdge, BottomEdge: Types.TPoint;
  W, H, X, Y, PPI, Margin, FooterHeight, ButtonSize, TextHeight, AccessoryWidth, WheelWidth: Integer;
  Alive: Boolean;
  PreviousGuard: PBoolean;

  procedure LayoutPicker(ClientW, ClientH: Integer);
  var
    ButtonW, ButtonH, HorizontalMargin, VerticalMargin, FooterTop, PickerLeft: Integer;
  begin
    PickerLeft := 0;
    if FPickerAccessory <> nil then
    begin
      PickerLeft := ClientW * AccessoryWidth div (AccessoryWidth + WheelWidth);
      FPickerAccessory.SetBounds(0, 0, PickerLeft, ClientH);
      Dec(ClientW, PickerLeft);
    end;
    HorizontalMargin := Min(Margin, Max(0, (ClientW - 2) div 3));
    VerticalMargin := Min(Margin, Max(0, (ClientH - WheelRows - 3) div 3));
    ButtonW   := Min(ButtonSize, Max(0, (ClientW - 3 * HorizontalMargin) div 2));
    ButtonH   := Min(FooterHeight, Max(0, ClientH - 3 * VerticalMargin - WheelRows - 2));
    FooterTop := ClientH - VerticalMargin - ButtonH;
    { Use one windowed paint surface for the rows and graphic footer buttons. }
    TTimeWheel(FWheel).FRowsBottom := Max(1, FooterTop - VerticalMargin);
    FWheel.SetBounds(PickerLeft, 0, ClientW, ClientH);
    FWheel.Invalidate;
    FCancel.SetBounds(ClientW - 2 * ButtonW - 2 * HorizontalMargin,
      FooterTop, ButtonW, ButtonH);
    FConfirm.SetBounds(ClientW - ButtonW - HorizontalMargin, FooterTop, ButtonW, ButtonH);
  end;

begin
  if FOpening or FClosing then
    Exit;
  if Data = 0 then
  begin
    FinishPicker(False, True);
    Exit;
  end;
  if DroppedDown or ReadOnly or not IsEnabled or not Showing or (Button = nil) or not
    Button.Visible or not Button.IsEnabled or (ComponentState * [csDesigning, csLoading, csDestroying] <> []) then
    Exit;
  ParentForm := GetParentForm(Self);
  if (ParentForm = nil) or (Screen.MonitorCount = 0) then
    Exit;
  if FPopup = nil then
  begin
    FPopup   := TModernPopupForm.CreateNew(Self);
    FPopup.BorderStyle := bsNone;
    FPopup.PopupMode := pmExplicit;
    FPopup.AutoScroll := False;
    FPopup.HorzScrollBar.Visible := False;
    FPopup.VertScrollBar.Visible := False;
    FPopup.Scaled := False;
    FPopup.ShowInTaskBar := stNever;
    FPopup.OnDeactivate := @PopupDeactivate;
    FPopup.OnOutsideWheel := @PopupDeactivate;
    FPickerAccessory := CreatePickerAccessory(FPopup);
    if FPickerAccessory <> nil then
      FPickerAccessory.Parent := FPopup;
    FWheel   := TTimeWheel.CreateFor(FPopup, Self);
    FWheel.Parent := FPopup;
    FConfirm := TModernButton.Create(FPopup);
    FConfirm.Parent := FWheel;
    FConfirm.Caption := rsApplyTime;
    FConfirm.OnClick := @ConfirmClick;
    FConfirm.Cursor := crHandPoint;
    FCancel  := TModernButton.Create(FPopup);
    FCancel.Parent := FWheel;
    FCancel.Caption := rsCancelTime;
    FCancel.OnClick := @CancelClick;
    FCancel.Cursor := crHandPoint;
  end;
  FPopup.PopupParent := ParentForm;
  FWheel.Font.Assign(Font);
  FConfirm.Font.Assign(Font);
  FCancel.Font.Assign(Font);
  ApplyPopupColors;

  TopEdge := ClientToScreen(FieldBounds.TopLeft);
  BottomEdge := ClientToScreen(Types.Point(FieldBounds.Left, FieldBounds.Bottom));
  Work   := Screen.MonitorFromPoint(BottomEdge).WorkareaRect;
  PPI    := ParentForm.PixelsPerInch;
  Margin := Max(1, MulDiv(6, PPI, 96));
  TTimeWheel(FWheel).Canvas.Font.Assign(FWheel.Font);
  TextHeight := TTimeWheel(FWheel).Canvas.TextHeight('00');
  ButtonSize := Max(MulDiv(80, PPI, 96), Max(TTimeWheel(FWheel).Canvas.TextWidth(rsApplyTime),
    TTimeWheel(FWheel).Canvas.TextWidth(rsCancelTime)) + 2 * Margin);
  FooterHeight := Max(MulDiv(30, PPI, 96), TextHeight + 2 * Margin);
  WheelWidth := Max(MulDiv(180 + 54 * Ord(PickerShowsSeconds), PPI, 96),
    2 * ButtonSize + 3 * Margin);
  AccessoryWidth := 0;
  if FPickerAccessory <> nil then
    AccessoryWidth := MulDiv(280, PPI, 96);
  W := Min(Max(Width, WheelWidth + AccessoryWidth), Work.Right - Work.Left);
  H := (WheelRows + 1) * Max(MulDiv(28, PPI, 96), TextHeight + Margin) + FooterHeight +
    3 * Margin;
  if FPickerAccessory <> nil then
    H := Max(H, MulDiv(256, PPI, 96));
  H := Min(H, Work.Bottom - Work.Top);
  if (W <= 3 * Margin + 2) or (H <= FooterHeight + 3 * Margin + WheelRows) then
    Exit;
  X := EnsureRange(BottomEdge.X, Work.Left, Work.Right - W);
  Y := BottomEdge.Y;
  if (Y + H > Work.Bottom) and (TopEdge.Y - Work.Top > Work.Bottom - Y) then
    Y    := TopEdge.Y - H;
  Y      := EnsureRange(Y, Work.Top, Work.Bottom - H);
  Bounds := Types.Bounds(X, Y, W, H);
  FPopup.SetBounds(X, Y, W, H);
  LayoutPicker(W, H);

  if TryGetTime(InitialTime) <> mtsValid then
    InitialTime := SysUtils.Time;
  TTimeWheel(FWheel).Reset(InitialTime);
  ResetPickerAccessory;
  if FPickerAccessory <> nil then
    InitialFocus := FPickerAccessory
  else
    InitialFocus := FWheel;
  FPopup.ActiveControl := InitialFocus;
  Alive    := True;
  PreviousGuard := FPopupGuard;
  FPopupGuard := @Alive;
  FOpening := True;
  try
    FPopup.Show;
    if not Alive or not DroppedDown then
      Exit;
    FPopup.ApplyNativeFrame(Bounds);
    if not Alive or not DroppedDown then
      Exit;
    { The native shadow frame can change the available client area. }
    LayoutPicker(FPopup.ClientWidth, FPopup.ClientHeight);
    if InitialFocus.CanFocus then
      InitialFocus.SetFocus;
  finally
    if Alive then
    begin
      FOpening    := False;
      FPopupGuard := PreviousGuard;
    end
    else
    if PreviousGuard <> nil then
      PreviousGuard^ := False;
  end;
end;

procedure TModernTimeEdit.PopupDeactivate(Sender: TObject);
var
  CursorPosition: Types.TPoint;
begin
  if FOpening or FClosing or not DroppedDown then
    Exit;
  FClosedOnButtonPress := (Button <> nil) and Button.Visible and Button.IsEnabled and
    {$IFDEF LCLWin32}
    (Windows.GetAsyncKeyState(LCLType.VK_LBUTTON) < 0) and
{$ELSE}
    (LCLIntf.GetKeyState(VK_LBUTTON) < 0) and
    {$ENDIF}
    LCLIntf.GetCursorPos(CursorPosition) and Types.PtInRect(Button.BoundsRect, ScreenToClient(CursorPosition));
  FinishPicker(False, False);
end;

procedure TModernTimeEdit.FinishPicker(Accept, RestoreFocus: Boolean);
var
  Alive: Boolean;
  PreviousGuard: PBoolean;
  Seconds: Integer;
begin
  if FClosing or not DroppedDown then
    Exit;
  if Accept then
  begin
    Seconds := TTimeWheel(FWheel).Seconds;
    FPickedText := FormatPickedTime(EncodeTime(Seconds div 3600, Seconds div 60 mod 60, Seconds mod 60, 0));
    Application.QueueAsyncCall(@ApplyPickedTime, 0);
  end;
  Alive    := True;
  PreviousGuard := FPopupGuard;
  FPopupGuard := @Alive;
  FClosing := True;
  try
    FPopup.Hide;
    if Alive and RestoreFocus and CanFocus then
      SetFocus;
  finally
    if Alive then
    begin
      FClosing    := False;
      FPopupGuard := PreviousGuard;
    end
    else
    if PreviousGuard <> nil then
      PreviousGuard^ := False;
  end;
end;

procedure TModernTimeEdit.ConfirmClick(Sender: TObject);
begin
  FinishPicker(True, True);
end;

procedure TModernTimeEdit.CancelClick(Sender: TObject);
begin
  FinishPicker(False, True);
end;

procedure TModernTimeEdit.ApplyPickedTime(Data: PtrInt);
var
  Alive: Boolean;
  PreviousGuard: PBoolean;
begin
  if ReadOnly or not IsEnabled or not Showing then
    Exit;
  Alive := True;
  PreviousGuard := FPopupGuard;
  FPopupGuard := @Alive;
  try
    SetInteractiveText(FPickedText);
    if Alive then
      EditingDone;
  finally
    if Alive then
      FPopupGuard := PreviousGuard
    else
    if PreviousGuard <> nil then
      PreviousGuard^ := False;
  end;
end;

procedure TModernTimeEdit.EnabledChanged;
begin
  inherited EnabledChanged;
  if not IsEnabled then
    FinishPicker(False, False);
end;

procedure TModernTimeEdit.DoSendShowHideToInterface;
begin
  inherited DoSendShowHideToInterface;
  if not Showing then
    FinishPicker(False, False);
end;

end.
