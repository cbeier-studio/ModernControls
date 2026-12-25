unit ModernDateEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Types, Controls, Graphics, Calendar, ModernButton,
  ModernEditButton, ModernCalendar, ModernPopupForm;

type
  TModernDateStatus = (mdsEmpty, mdsInvalid, mdsValid);

  TModernDateEdit = class(TModernEditButton)
  private
    FDefaultToday: Boolean;
    FCalendar: TModernCalendar;
    FPopup: TModernPopupForm;
    FDisplayFormat, FDatePattern, FDateMask: string;
    FAllowEmpty, FUseMask, FOpening, FClosing: Boolean;
    FClosedOnButtonPress: Boolean;
    FDateSeparator: Char;
    function IsFormatStored: Boolean;
    function GetDate: TDateTime;
    procedure SetDate(Value: TDateTime);
    function GetIsEmpty: Boolean;
    procedure SetDisplayFormat(const Value: string);
    procedure SetUseMask(Value: Boolean);
    procedure SetAllowEmpty(Value: Boolean);
    procedure UpdateDateMask(const Candidate: string);
    procedure ApplyCalendarDate(Data: PtrInt);
    function DateInRange(Value: TDateTime): Boolean;
    function GetDroppedDown: Boolean;
    procedure SetDroppedDown(Value: Boolean);
    procedure OpenDropDown;
    procedure ShowPopup(const PopupBounds: Types.TRect);
    procedure CloseDropDown(RestoreFocus: Boolean);
    procedure ToggleDropDown(Sender: TObject);
    procedure ToggleAfterClick(Data: PtrInt);
    procedure PopupDeactivate(Sender: TObject);
    procedure PopupKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure CalendarSelect(Sender: TObject);
    function GetCalendarColor(Index: Integer): TColor;
    procedure SetCalendarColor(Index: Integer; Value: TColor);
    procedure SetDefaultToday(Value: Boolean);
    function GetDisabledDates: TStrings;
    procedure SetDisabledDates(Value: TStrings);
    function GetDisabledWeekDays: TModernCalendarWeekDays;
    procedure SetDisabledWeekDays(Value: TModernCalendarWeekDays);
    function GetMinDate: TDateTime;
    procedure SetMinDate(Value: TDateTime);
    function GetMaxDate: TDateTime;
    procedure SetMaxDate(Value: TDateTime);
    function GetDisplaySettings: TDisplaySettings;
    procedure SetDisplaySettings(Value: TDisplaySettings);
    function GetFirstDayOfWeek: TCalDayOfWeek;
    procedure SetFirstDayOfWeek(Value: TCalDayOfWeek);
    function GetSelectionRoundedCorners: Boolean;
    procedure SetSelectionRoundedCorners(Value: Boolean);
  protected
    function ParseDate(const Value: string; out ADate: TDateTime): TModernDateStatus; virtual;
    function FormatDate(Value: TDateTime): string; virtual;
    function CreateButton: TModernButton; override;
    procedure ThemeChanged; override;
    procedure Loaded; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure EnabledChanged; override;
    procedure DoSendShowHideToInterface; override;
    function ValidateCandidate(const Value: string; var ErrorText: string): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function TryGetDate(out ADate: TDateTime): TModernDateStatus;
    property Date: TDateTime read GetDate write SetDate;
    property IsEmpty: Boolean read GetIsEmpty;
    property DroppedDown: Boolean read GetDroppedDown write SetDroppedDown;
  published
    property BorderSpacing;
    property DefaultToday: Boolean read FDefaultToday write SetDefaultToday default False;
    property DirectInput: Boolean read GetDirectInput write SetDirectInput default True;
    property DisabledDates: TStrings read GetDisabledDates write SetDisabledDates;
    property DisabledWeekDays: TModernCalendarWeekDays read GetDisabledWeekDays
      write SetDisabledWeekDays default [];
    property DisplayFormat: string read FDisplayFormat write SetDisplayFormat stored IsFormatStored;
    property UseMask: Boolean read FUseMask write SetUseMask default False;
    property AllowEmpty: Boolean read FAllowEmpty write SetAllowEmpty default True;
    property MinDate: TDateTime read GetMinDate write SetMinDate;
    property MaxDate: TDateTime read GetMaxDate write SetMaxDate;
    property CalendarDisplaySettings: TDisplaySettings read GetDisplaySettings
      write SetDisplaySettings default DefaultDisplaySettings;
    property CalendarFirstDayOfWeek: TCalDayOfWeek read GetFirstDayOfWeek write SetFirstDayOfWeek default dowDefault;
    property CalendarSelectionRoundedCorners: Boolean read GetSelectionRoundedCorners
      write SetSelectionRoundedCorners default True;
    property CalendarColor: TColor index 0 read GetCalendarColor write SetCalendarColor default clWindow;
    property CalendarHeaderColor: TColor index 1 read GetCalendarColor write SetCalendarColor default clBtnFace;
    property CalendarHeaderTextColor: TColor index 2 read GetCalendarColor write SetCalendarColor default clDefault;
    property CalendarDayNamesTextColor: TColor index 3 read GetCalendarColor write SetCalendarColor default clDefault;
    property CalendarWeekNumbersTextColor: TColor index 4 read GetCalendarColor
      write SetCalendarColor default clDefault;
    property CalendarSelectionColor: TColor index 5 read GetCalendarColor write SetCalendarColor default clHighlight;
    property CalendarSelectionTextColor: TColor index 6 read GetCalendarColor
      write SetCalendarColor default clHighlightText;
    property CalendarTodayColor: TColor index 7 read GetCalendarColor write SetCalendarColor default clHighlight;
    property CalendarAdjacentMonthTextColor: TColor index 8 read GetCalendarColor
      write SetCalendarColor default clGrayText;
  end;

implementation

uses
  ModernThemeManager,
  Math, LCLType, LCLIntf, LMessages
  {$IFDEF LCLWin32}, Windows{$ENDIF};

resourcestring
  rsDateFormat     = 'Use dd, mm and yyyy once each with date separators.';
  rsDateRequired   = 'Enter a date.';
  rsDateInvalid    = 'Enter a valid date in the format %s.';
  rsDateOutOfRange = 'The date is outside the allowed range.';

const
  DefaultDateFormat = 'yyyy-mm-dd';
  FirstCivilDate    = -693593;
  LastCivilDate     = 2958465;

type
  TDatePopupCalendar = class(TModernCalendar)
  protected
    function CurrentTheme: TModernTheme; override;
  private
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  end;

  TDateEditButton = class(TModernEditEmbeddedButton)
  protected
    procedure Paint; override;
  end;

  TDateEditGuard = class(TComponent)
    Editor: TModernDateEdit;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  end;

function TDatePopupCalendar.CurrentTheme: TModernTheme;
begin
  Result := TModernDateEdit(Owner).CurrentTheme;
end;

procedure TModernDateEdit.ThemeChanged;
begin
  inherited ThemeChanged;
  if FCalendar <> nil then
    FCalendar.Invalidate;
end;

procedure TDatePopupCalendar.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited WMGetDlgCode(Message);
  if Message.CharCode = LCLType.VK_ESCAPE then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

procedure TDateEditGuard.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent = Editor) then
    Editor := nil;
  inherited Notification(AComponent, Operation);
end;

procedure TDateEditButton.Paint;
var
  X, Y, HalfWidth, HalfHeight: Integer;
begin
  inherited Paint;
  if (Caption <> '') or not Glyph.Empty or (Images <> nil) then
    Exit;
  HalfWidth  := Min(ClientWidth div 2 - Scale96ToFont(2), Max(Scale96ToFont(4), ClientHeight div 4));
  if TModernDateEdit(Owner).ImageWidth > 0 then
    HalfWidth := Min(ClientWidth div 2 - Scale96ToFont(2),
      (Scale96ToFont(TModernDateEdit(Owner).ImageWidth) - 1) div 2);
  HalfHeight := Min(ClientHeight div 2 - Scale96ToFont(2), HalfWidth);
  if HalfHeight < Scale96ToFont(3) then
    Exit;
  X := ClientWidth div 2;
  Y := ClientHeight div 2;
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Width := Max(1, Scale96ToFont(1));
  Canvas.Pen.Color := EffectiveSymbolColor(Font.Color);
  Canvas.Rectangle(X - HalfWidth, Y - HalfHeight + Scale96ToFont(1),
    X + HalfWidth + 1, Y + HalfHeight + 1);
  Canvas.Line(X - HalfWidth, Y - HalfHeight + Scale96ToFont(4),
    X + HalfWidth, Y - HalfHeight + Scale96ToFont(4));
  Canvas.Line(X - HalfWidth + Scale96ToFont(2), Y - HalfHeight, X - HalfWidth + Scale96ToFont(2),
    Y - HalfHeight + Scale96ToFont(3));
  Canvas.Line(X + HalfWidth - Scale96ToFont(2), Y - HalfHeight, X + HalfWidth - Scale96ToFont(2),
    Y - HalfHeight + Scale96ToFont(3));
  Canvas.Brush.Style := bsSolid;
end;

function TModernDateEdit.CreateButton: TModernButton;
begin
  Result := TDateEditButton.Create(Self);
end;

function TModernDateEdit.IsFormatStored: Boolean;
begin
  Result := FDisplayFormat <> DefaultDateFormat;
end;

procedure BuildDatePattern(const Format: string; Separator: Char; out Pattern, Mask: string);
var
  I, Count: Integer;
  Token: Char;
  Seen: set of Char;
  NeedField: Boolean;
begin
  Pattern := '';
  Mask := '';
  Seen := [];
  NeedField := True;
  I := 1;
  while I <= Length(Format) do
  begin
    Token := UpCase(Format[I]);
    case Token of
      'D', 'M', 'Y':
      begin
        Count := 2;
        if Token = 'Y' then
          Count := 4;
        if not NeedField or (Token in Seen) or (UpperCase(Copy(Format, I, Count)) <>
          StringOfChar(Token, Count)) then
          raise EConvertError.Create(rsDateFormat);
        Include(Seen, Token);
        NeedField := False;
        Pattern   := Pattern + StringOfChar(Token, Count);
        Mask      := Mask + StringOfChar('0', Count);
        Inc(I, Count);
        Continue;
      end;
      '/', '-', '.', ' ':
      begin
        if NeedField then
          raise EConvertError.Create(rsDateFormat);
        NeedField := True;
        if Token = '/' then
          Token := Separator;
        if Token in [#0..#31, #127, '0'..'9', 'A'..'Z', 'a'..'z'] then
          raise EConvertError.Create(rsDateFormat);
        Pattern := Pattern + Token;
        Mask    := Mask + '\' + Token;
      end;
      else
        raise EConvertError.Create(rsDateFormat);
    end;
    Inc(I);
  end;
  if NeedField or (Seen <> ['D', 'M', 'Y']) then
    raise EConvertError.Create(rsDateFormat);
  Mask := Mask + ';1;_';
end;

constructor TModernDateEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FAllowEmpty    := True;
  FCalendar      := TDatePopupCalendar.Create(Self);
  FCalendar.BorderVisible := True;
  {$IFDEF LCLCocoa}
  FCalendar.RoundedCorners := False;
  {$ENDIF}
  FDisplayFormat := DefaultDateFormat;
  FDateSeparator := DefaultFormatSettings.DateSeparator;
  BuildDatePattern(FDisplayFormat, FDateSeparator, FDatePattern, FDateMask);
  Button.Caption := '';
  Button.OnClick := @ToggleDropDown;
end;

destructor TModernDateEdit.Destroy;
begin
  Application.RemoveAsyncCalls(Self);
  FClosing := True;
  if FPopup <> nil then
    FPopup.OnDeactivate := nil;
  FreeAndNil(FCalendar);
  FreeAndNil(FPopup);
  inherited Destroy;
end;

procedure TModernDateEdit.Loaded;
begin
  inherited Loaded;
  UpdateDateMask(Text);
  if FDefaultToday and IsEmpty and DateInRange(SysUtils.Date) and
    not (csDesigning in ComponentState) then
    Date := SysUtils.Date;
end;

procedure TModernDateEdit.SetDisplayFormat(const Value: string);
var
  Pattern, Mask, NewFormat, Candidate: string;
  PreviousDate: TDateTime;
  HasDate: Boolean;
  Separator: Char;
begin
  NewFormat := Value;
  if NewFormat = '' then
    NewFormat := DefaultDateFormat;
  Separator   := DefaultFormatSettings.DateSeparator;
  if (NewFormat = FDisplayFormat) and (Separator = FDateSeparator) then
    Exit;
  BuildDatePattern(NewFormat, Separator, Pattern, Mask);
  Candidate    := Text;
  HasDate      := ParseDate(Candidate, PreviousDate) = mdsValid;
  FDisplayFormat := NewFormat;
  FDateSeparator := Separator;
  FDatePattern := Pattern;
  FDateMask    := Mask;
  ValidationChanged;
  if csLoading in ComponentState then
    Exit;
  if HasDate then
    Candidate := FormatDate(PreviousDate);
  UpdateDateMask(Candidate);
end;

procedure TModernDateEdit.SetUseMask(Value: Boolean);
begin
  if FUseMask = Value then
    Exit;
  FUseMask := Value;
  if not (csLoading in ComponentState) then
    UpdateDateMask(Text);
end;

procedure TModernDateEdit.UpdateDateMask(const Candidate: string);
begin
  if FUseMask then
    ApplyEditMask(FDateMask, Candidate)
  else
    ApplyEditMask('', Candidate);
  if (DataBinding <> nil) and not DataBinding.Pending then
    DataBinding.Refresh(Self);
end;

procedure TModernDateEdit.SetAllowEmpty(Value: Boolean);
begin
  if FAllowEmpty = Value then
    Exit;
  FAllowEmpty := Value;
  ValidationChanged;
end;

function TModernDateEdit.ParseDate(const Value: string; out ADate: TDateTime): TModernDateStatus;
var
  I, Digit: Integer;
  Year, Month, Day: Word;
begin
  ADate := 0;
  if Trim(Value) = '' then
    Exit(mdsEmpty);
  Result := mdsInvalid;
  if Length(Value) <> Length(FDatePattern) then
    Exit;
  Year  := 0;
  Month := 0;
  Day   := 0;
  for I := 1 to Length(FDatePattern) do
    if FDatePattern[I] in ['Y', 'M', 'D'] then
    begin
      if not (Value[I] in ['0'..'9']) then
        Exit;
      Digit := Ord(Value[I]) - Ord('0');
      case FDatePattern[I] of
        'Y':
          Year  := Year * 10 + Digit;
        'M':
          Month := Month * 10 + Digit;
        'D':
          Day   := Day * 10 + Digit;
      end;
    end
    else
    if Value[I] <> FDatePattern[I] then
      Exit;
  if TryEncodeDate(Year, Month, Day, ADate) then
    Result := mdsValid;
end;

function TModernDateEdit.FormatDate(Value: TDateTime): string;
var
  Settings: TFormatSettings;
begin
  Settings := DefaultFormatSettings;
  Settings.DateSeparator := FDateSeparator;
  Result   := FormatDateTime(FDisplayFormat, Value, Settings);
end;

procedure TModernDateEdit.SetDefaultToday(Value: Boolean);
begin
  if FDefaultToday = Value then
    Exit;
  FDefaultToday := Value;
  if Value and IsEmpty and not (csLoading in ComponentState) and
    not (csDesigning in ComponentState) and DateInRange(SysUtils.Date) then
    Date := SysUtils.Date;
end;

function TModernDateEdit.GetDisabledDates: TStrings;
begin
  Result := FCalendar.DisabledDates;
end;

procedure TModernDateEdit.SetDisabledDates(Value: TStrings);
begin
  FCalendar.DisabledDates := Value;
  ValidationChanged;
end;

function TModernDateEdit.GetDisabledWeekDays: TModernCalendarWeekDays;
begin
  Result := FCalendar.DisabledWeekDays;
end;

procedure TModernDateEdit.SetDisabledWeekDays(Value: TModernCalendarWeekDays);
begin
  FCalendar.DisabledWeekDays := Value;
  ValidationChanged;
end;

function TModernDateEdit.DateInRange(Value: TDateTime): Boolean;
begin
  Result := FCalendar.IsDateSelectable(Value);
end;

function TModernDateEdit.TryGetDate(out ADate: TDateTime): TModernDateStatus;
begin
  Result := ParseDate(Text, ADate);
  if (Result = mdsValid) and not DateInRange(ADate) then
  begin
    ADate  := 0;
    Result := mdsInvalid;
  end;
end;

function TModernDateEdit.GetDate: TDateTime;
begin
  TryGetDate(Result);
end;

procedure TModernDateEdit.SetDate(Value: TDateTime);
begin
  if IsNan(Value) or IsInfinite(Value) or (Value <= FirstCivilDate - 1) or (Value >= LastCivilDate + 1) then
    raise EConvertError.Create(rsDateOutOfRange);
  Value := Trunc(Value);
  if not DateInRange(Value) then
    raise EConvertError.Create(rsDateOutOfRange);
  Text := FormatDate(Value);
end;

function TModernDateEdit.GetIsEmpty: Boolean;
begin
  Result := Trim(Text) = '';
end;

function TModernDateEdit.ValidateCandidate(const Value: string; var ErrorText: string): Boolean;
var
  Candidate: TDateTime;
begin
  case ParseDate(Value, Candidate) of
    mdsEmpty:
    begin
      Result := AllowEmpty;
      if not Result then
        ErrorText := rsDateRequired;
    end;
    mdsValid:
    begin
      Result := DateInRange(Candidate);
      if not Result then
        ErrorText := rsDateOutOfRange;
    end;
    else
      Result    := False;
      ErrorText := Format(rsDateInvalid, [DisplayFormat]);
  end;
end;

function TModernDateEdit.GetMinDate: TDateTime;
begin
  Result := FCalendar.MinDate;
end;

procedure TModernDateEdit.SetMinDate(Value: TDateTime);
begin
  FCalendar.MinDate := Value;
  ValidationChanged;
end;

function TModernDateEdit.GetMaxDate: TDateTime;
begin
  Result := FCalendar.MaxDate;
end;

procedure TModernDateEdit.SetMaxDate(Value: TDateTime);
begin
  FCalendar.MaxDate := Value;
  ValidationChanged;
end;

function TModernDateEdit.GetDisplaySettings: TDisplaySettings;
begin
  Result := FCalendar.DisplaySettings;
end;

procedure TModernDateEdit.SetDisplaySettings(Value: TDisplaySettings);
begin
  FCalendar.DisplaySettings := Value;
end;

function TModernDateEdit.GetFirstDayOfWeek: TCalDayOfWeek;
begin
  Result := FCalendar.FirstDayOfWeek;
end;

procedure TModernDateEdit.SetFirstDayOfWeek(Value: TCalDayOfWeek);
begin
  FCalendar.FirstDayOfWeek := Value;
end;

function TModernDateEdit.GetSelectionRoundedCorners: Boolean;
begin
  Result := FCalendar.SelectionRoundedCorners;
end;

procedure TModernDateEdit.SetSelectionRoundedCorners(Value: Boolean);
begin
  FCalendar.SelectionRoundedCorners := Value;
end;

function TModernDateEdit.GetCalendarColor(Index: Integer): TColor;
begin
  case Index of
    0:
      Result := FCalendar.Color;
    1:
      Result := FCalendar.HeaderColor;
    2:
      Result := FCalendar.HeaderTextColor;
    3:
      Result := FCalendar.DayNamesTextColor;
    4:
      Result := FCalendar.WeekNumbersTextColor;
    5:
      Result := FCalendar.SelectionColor;
    6:
      Result := FCalendar.SelectionTextColor;
    7:
      Result := FCalendar.TodayColor;
    8:
      Result := FCalendar.AdjacentMonthTextColor;
    else
      Result := clDefault;
  end;
end;

procedure TModernDateEdit.SetCalendarColor(Index: Integer; Value: TColor);
begin
  case Index of
    0:
      FCalendar.Color      := Value;
    1:
      FCalendar.HeaderColor := Value;
    2:
      FCalendar.HeaderTextColor := Value;
    3:
      FCalendar.DayNamesTextColor := Value;
    4:
      FCalendar.WeekNumbersTextColor := Value;
    5:
      FCalendar.SelectionColor := Value;
    6:
      FCalendar.SelectionTextColor := Value;
    7:
      FCalendar.TodayColor := Value;
    8:
      FCalendar.AdjacentMonthTextColor := Value;
  end;
end;

function TModernDateEdit.GetDroppedDown: Boolean;
begin
  Result := (FPopup <> nil) and FPopup.Visible;
end;

procedure TModernDateEdit.SetDroppedDown(Value: Boolean);
begin
  if Value then
    OpenDropDown
  else
    CloseDropDown(True);
end;

procedure TModernDateEdit.OpenDropDown;
var
  ParentForm: TCustomForm;
  Work: Types.TRect;
  TopEdge, BottomEdge: Types.TPoint;
  X, Y, W, H: Integer;
  SelectedDate: TDateTime;
begin
  if FOpening or FClosing or DroppedDown or ReadOnly or not Showing or not IsEnabled or
    (Button = nil) or not Button.Visible or not Button.IsEnabled or (ComponentState *
    [csDesigning, csLoading, csDestroying] <> []) then
    Exit;
  ParentForm := GetParentForm(Self);
  if (ParentForm = nil) or (Screen.MonitorCount = 0) then
    Exit;

  if FPopup = nil then
  begin
    FPopup := TModernPopupForm.CreateNew(Self);
    FPopup.BorderStyle := bsNone;
    FPopup.PopupMode := pmExplicit;
    FPopup.ShowInTaskBar := stNever;
    FPopup.AutoScroll := False;
    FPopup.Scaled := False;
    FPopup.KeyPreview := True;
    FPopup.OnKeyDown := @PopupKeyDown;
    FPopup.OnDeactivate := @PopupDeactivate;
    FPopup.OnOutsideWheel := @PopupDeactivate;
    FCalendar.Parent := FPopup;
    FCalendar.Align := alClient;
    FCalendar.OnSelect := @CalendarSelect;
  end;
  FPopup.PopupParent := ParentForm;
  FCalendar.Font.Assign(Font);
  FCalendar.ShowMonth;
  if TryGetDate(SelectedDate) <> mdsValid then
    SelectedDate     := SysUtils.Date;
  FCalendar.DateTime := SelectedDate;

  TopEdge := ClientToScreen(FieldBounds.TopLeft);
  BottomEdge := ClientToScreen(Types.Point(FieldBounds.Left, FieldBounds.Bottom));
  Work := Screen.MonitorFromPoint(BottomEdge).WorkareaRect;
  W    := Min(MulDiv(280, ParentForm.PixelsPerInch, 96), Work.Right - Work.Left);
  H    := Min(MulDiv(256, ParentForm.PixelsPerInch, 96), Work.Bottom - Work.Top);
  if (W <= 0) or (H <= 0) then
    Exit;
  X := EnsureRange(BottomEdge.X, Work.Left, Work.Right - W);
  Y := BottomEdge.Y;
  if (Y + H > Work.Bottom) and (TopEdge.Y - Work.Top > Work.Bottom - Y) then
    Y := TopEdge.Y - H;
  Y   := EnsureRange(Y, Work.Top, Work.Bottom - H);
  FPopup.SetBounds(X, Y, W, H);
  FPopup.ActiveControl := FCalendar;
  ShowPopup(Types.Bounds(X, Y, W, H));
end;

procedure TModernDateEdit.ShowPopup(const PopupBounds: Types.TRect);
var
  Guard: TDateEditGuard;
begin
  Guard := TDateEditGuard.Create(nil);
  Guard.Editor := Self;
  FreeNotification(Guard);
  FOpening := True;
  try
    FPopup.Show;
    if (Guard.Editor = nil) or not DroppedDown then
      Exit;
    FPopup.ApplyNativeFrame(PopupBounds);
    if FCalendar.CanFocus then
      FCalendar.SetFocus;
  finally
    if Guard.Editor <> nil then
      FOpening := False;
    Guard.Free;
  end;
end;

procedure TModernDateEdit.CloseDropDown(RestoreFocus: Boolean);
var
  Guard: TDateEditGuard;
begin
  if FClosing or not DroppedDown then
    Exit;
  Guard := TDateEditGuard.Create(nil);
  Guard.Editor := Self;
  FreeNotification(Guard);
  FClosing := True;
  try
    FPopup.Hide;
    if (Guard.Editor <> nil) and RestoreFocus and CanFocus then
      SetFocus;
  finally
    if Guard.Editor <> nil then
      FClosing := False;
    Guard.Free;
  end;
end;

procedure TModernDateEdit.ToggleDropDown(Sender: TObject);
begin
  if FClosedOnButtonPress then
  begin
    FClosedOnButtonPress := False;
    Exit;
  end;
  Application.QueueAsyncCall(@ToggleAfterClick, Ord(not DroppedDown));
end;

procedure TModernDateEdit.ToggleAfterClick(Data: PtrInt);
begin
  DroppedDown := Data <> 0;
end;

procedure TModernDateEdit.PopupDeactivate(Sender: TObject);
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
  CloseDropDown(False);
end;

procedure TModernDateEdit.PopupKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ((Key = LCLType.VK_ESCAPE) and (Shift = [])) or ((Key = LCLType.VK_UP) and (Shift = [ssAlt])) then
  begin
    Key := 0;
    CloseDropDown(True);
  end;
end;

procedure TModernDateEdit.CalendarSelect(Sender: TObject);
var
  PickedDate: PtrInt;
begin
  if not DroppedDown then
    Exit;
  PickedDate := Trunc(FCalendar.DateTime);
  { OnChange may free the editor and its calendar. Finish calendar dispatch first. }
  Application.QueueAsyncCall(@ApplyCalendarDate, PickedDate);
  CloseDropDown(False);
end;

procedure TModernDateEdit.ApplyCalendarDate(Data: PtrInt);
var
  Guard: TDateEditGuard;
  Accepted: Boolean;
begin
  Guard := TDateEditGuard.Create(nil);
  Guard.Editor := Self;
  FreeNotification(Guard);
  try
    Accepted := IsEnabled and not ReadOnly and Showing and DateInRange(Data);
    if Accepted then
      SetInteractiveText(FormatDate(Data));
    if (Guard.Editor <> nil) and not DroppedDown and CanFocus then
      SetFocus;
    if Accepted and (Guard.Editor <> nil) then
      EditingDone;
  finally
    if Guard.Editor <> nil then
      Guard.Editor.RemoveFreeNotification(Guard);
    Guard.Free;
  end;
end;

procedure TModernDateEdit.KeyDown(var Key: Word; Shift: TShiftState);
begin
  FClosedOnButtonPress := False;
  inherited KeyDown(Key, Shift);
  if (Key = LCLType.VK_DOWN) and (Shift = [ssAlt]) then
  begin
    Key := 0;
    DroppedDown := True;
  end;
end;

procedure TModernDateEdit.EnabledChanged;
begin
  inherited EnabledChanged;
  if not IsEnabled then
    CloseDropDown(False);
end;

procedure TModernDateEdit.DoSendShowHideToInterface;
begin
  inherited DoSendShowHideToInterface;
  if not Showing then
  begin
    Application.RemoveAsyncCalls(Self);
    CloseDropDown(False);
  end;
end;

end.
