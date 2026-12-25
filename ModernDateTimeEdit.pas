unit ModernDateTimeEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, ModernCalendar, ModernTimeEdit;

type
  TModernDateTimeEdit = class(TModernTimeEdit)
  private
    FCalendar: TModernCalendar;
    function TryParseDate(const Value: string; out ADate: TDateTime): Boolean;
    procedure CalendarKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    function GetDateTime: TDateTime;
    procedure SetDateTime(Value: TDateTime);
  protected
    function TryParseDateTime(const Candidate: string; out AValue: TDateTime): Boolean;
    function CreatePickerAccessory(AOwner: TComponent): TWinControl; override;
    procedure ResetPickerAccessory; override;
    function FormatPickedTime(Value: TDateTime): string; override;
    function FormatEditorTime(Value: TDateTime): string; override;
    function ParseEditorTime(const Value: string; out ATime: TDateTime): TModernTimeStatus; override;
    function ValidateCandidate(const Value: string; var ErrorText: string): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Clear;
    function TryGetDateTime(out Value: TDateTime): Boolean;
    property DateTime: TDateTime read GetDateTime write SetDateTime;
  end;

implementation

uses
  SysUtils, DateUtils, LCLType, LMessages;

resourcestring
  rsDateTimeRequired = 'Enter a date and time.';
  rsInvalidDateTime = 'Enter a valid date (yyyy-mm-dd) followed by a time.';

type
  TDateTimePickerCalendar = class(TModernCalendar)
  private
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  end;

procedure TDateTimePickerCalendar.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited WMGetDlgCode(Message);
  if Message.CharCode = VK_TAB then
    Message.Result := Message.Result or DLGC_WANTTAB;
  if Message.CharCode in [VK_ESCAPE, VK_F4] then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

constructor TModernDateTimeEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  SetInitialBounds(0, 0, 260, 32);
end;

function TModernDateTimeEdit.TryParseDate(const Value: string; out ADate: TDateTime): Boolean;
var
  Year, Month, Day, I: Integer;
begin
  ADate := 0;
  Result := False;
  if (Length(Value) < 11) or (Value[5] <> '-') or (Value[8] <> '-') or
    (Value[11] <> ' ') then
    Exit;
  for I := 1 to 10 do
    if (I <> 5) and (I <> 8) and not (Value[I] in ['0'..'9']) then
      Exit;
  Year := StrToInt(Copy(Value, 1, 4));
  Month := StrToInt(Copy(Value, 6, 2));
  Day := StrToInt(Copy(Value, 9, 2));
  Result := TryEncodeDate(Year, Month, Day, ADate);
end;

function TModernDateTimeEdit.ParseEditorTime(const Value: string; out ATime: TDateTime): TModernTimeStatus;
var
  Input: string;
  ADate: TDateTime;
begin
  ATime := 0;
  Input := Trim(Value);
  if Input = '' then
    Exit(mtsEmpty);
  if TryParseDate(Input, ADate) and
    (ParseTime(Copy(Input, 12, MaxInt), ATime) = mtsValid) then
    Exit(mtsValid);
  Result := mtsInvalid;
end;

function TModernDateTimeEdit.ValidateCandidate(const Value: string; var ErrorText: string): Boolean;
begin
  Result := inherited ValidateCandidate(Value, ErrorText);
  if not Result then
  begin
    if Trim(Value) = '' then
      ErrorText := rsDateTimeRequired
    else
      ErrorText := rsInvalidDateTime;
  end;
end;

function TModernDateTimeEdit.FormatEditorTime(Value: TDateTime): string;
var
  ADate: TDateTime;
begin
  if not TryParseDate(Trim(Text), ADate) then
    ADate := SysUtils.Date;
  Result := FormatDateTime('yyyy-mm-dd', ADate) + ' ' + FormatTime(Value);
end;

function TModernDateTimeEdit.TryParseDateTime(const Candidate: string; out AValue: TDateTime): Boolean;
var
  ADate, ATime: TDateTime;
begin
  AValue := 0;
  Result := TryParseDate(Trim(Candidate), ADate) and (ParseEditorTime(Candidate, ATime) = mtsValid);
  if Result then
    AValue := ComposeDateTime(ADate, ATime);
end;

function TModernDateTimeEdit.TryGetDateTime(out Value: TDateTime): Boolean;
begin
  Result := TryParseDateTime(Text, Value);
end;

function TModernDateTimeEdit.GetDateTime: TDateTime;
begin
  TryGetDateTime(Result);
end;

procedure TModernDateTimeEdit.SetDateTime(Value: TDateTime);
begin
  Text := FormatDateTime('yyyy-mm-dd', DateOf(Value)) + ' ' + FormatTime(Abs(TimeOf(Value)));
end;

procedure TModernDateTimeEdit.Clear;
begin
  Text := '';
end;

function TModernDateTimeEdit.CreatePickerAccessory(AOwner: TComponent): TWinControl;
begin
  FCalendar := TDateTimePickerCalendar.Create(AOwner);
  FCalendar.TabStop := True;
  FCalendar.OnKeyDown := @CalendarKeyDown;
  Result := FCalendar;
end;

procedure TModernDateTimeEdit.ResetPickerAccessory;
var
  ADate: TDateTime;
begin
  FCalendar.Font.Assign(Font);
  FCalendar.ThemeManager := ThemeManager;
  if not TryParseDate(Trim(Text), ADate) then
    ADate := SysUtils.Date;
  FCalendar.DateTime := ADate;
  FCalendar.ShowMonth;
end;

function TModernDateTimeEdit.FormatPickedTime(Value: TDateTime): string;
begin
  Result := FormatDateTime('yyyy-mm-dd', FCalendar.DateTime) + ' ' + FormatTime(Value);
end;

procedure TModernDateTimeEdit.CalendarKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) and (Key in [VK_ESCAPE, VK_F4]) then
  begin
    Key := 0;
    FinishPicker(False, True);
  end
  else if (Key = VK_TAB) and ((Shift = []) or (Shift = [ssShift])) then
  begin
    Key := 0;
    FocusTimePicker(ssShift in Shift);
  end;
end;

end.
