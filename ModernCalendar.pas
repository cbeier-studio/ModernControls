unit ModernCalendar;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Controls, Graphics, Calendar, LMessages, ModernThemeManager;

type
  TModernCalendarSelectionMode = (mcsmSingle, mcsmRange);

  TModernCalendarWeekDay = (mcwdSunday, mcwdMonday, mcwdTuesday,
    mcwdWednesday, mcwdThursday, mcwdFriday, mcwdSaturday);
  TModernCalendarWeekDays = set of TModernCalendarWeekDay;

  TModernCalendar = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FBorder: TPen;
    FBorderVisible, FRoundedCorners, FSelectionRoundedCorners: Boolean;
    FDate, FMinDate, FMaxDate: TDateTime;
    FDisplayYear, FDisplayMonth: Word;
    FView: TCalendarView;
    FPickerYear, FPickerMonth: Integer;
    FDateStored: Boolean;
    FDateRevision: QWord;
    FDisplaySettings: TDisplaySettings;
    FFirstDayOfWeek: TCalDayOfWeek;
    FDisabledDates: TStringList;
    FDisabledDayKeys: array of Integer;
    FDisabledWeekDays: TModernCalendarWeekDays;
    FSelectionMode: TModernCalendarSelectionMode;
    FMaxRangeDays: Integer;
    FRangeStart, FRangeEnd: TDateTime;
    FHasRange: Boolean;
    FRangeSelecting: Boolean;
    FRangeAnchor: TDateTime;
    FPrevHasRange: Boolean;
    FPrevRangeStart, FPrevRangeEnd: TDateTime;
    FHoverDate: TDateTime;
    FHasHoverDate: Boolean;
    FRangeStartLoaded, FRangeEndLoaded: Boolean;
    FHeaderColor, FSelectionColor, FSelectionTextColor: TColor;
    FHeaderTextColor, FDayNamesTextColor, FWeekNumbersTextColor: TColor;
    FTodayColor, FAdjacentMonthTextColor: TColor;
    FRangeColor, FDisabledDateTextColor: TColor;
    FOnChange, FOnSelect: TNotifyEvent;
    FOnDayChanged, FOnMonthChanged, FOnYearChanged: TNotifyEvent;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure SetBorder(AValue: TPen);
    procedure BorderChanged(Sender: TObject);
    procedure SetBorderVisible(AValue: Boolean);
    procedure SetRoundedCorners(AValue: Boolean);
    procedure SetSelectionRoundedCorners(AValue: Boolean);
    function GetDisabledDates: TStrings;
    procedure SetDisabledDates(AValue: TStrings);
    procedure DisabledDatesChanged(Sender: TObject);
    procedure RebuildDisabledDayKeys;
    procedure SetDisabledWeekDays(AValue: TModernCalendarWeekDays);
    procedure SetSelectionMode(AValue: TModernCalendarSelectionMode);
    procedure SetMaxRangeDays(AValue: Integer);
    procedure SetRangeStart(AValue: TDateTime);
    procedure SetRangeEnd(AValue: TDateTime);
    function IsRangeStored: Boolean;
    function GetRangeDays: Integer;
    function ContentRect: TRect;
    function BorderWidth: Integer;
    procedure DrawShape(const R: TRect; ADiameter: Integer);
    procedure DrawSelection(var R: TRect; AInset: Integer);
    procedure DrawSelectionBox(var R: TRect; AInset: Integer; AFill, AInk: TColor);
    procedure PaintContent;
    procedure PickerHeader(APart: Integer);
    procedure MovePicker(ADelta: Integer);
    procedure AcceptPicker;
    function PickerRect(AIndex: Integer): TRect;
    procedure PaintPicker;
    procedure DrawNavigationChevron(APart: Integer);
    procedure PickerKey(var Key: Word);
    function GetDate: string;
    procedure SetDate(const AValue: string);
    procedure SetMinDate(AValue: TDateTime);
    procedure SetMaxDate(AValue: TDateTime);
    procedure ConstraintsChanged;
    function ReconcileRange: Boolean;
    function ClampDate(AValue: TDateTime): TDateTime;
    function IsWeekDayDisabled(ADay: Integer): Boolean;
    function IsInDisabledDates(ADay: Integer): Boolean;
    function IsDayDisabled(ADay: Integer): Boolean;
    function IsDayValidForRangeEnd(ADay: Integer): Boolean;
    function FindNearestSelectableDay(AFromDay, APreferDirection: Integer; out AResultDay: Integer): Boolean;
    function FindSelectableDayInMonth(AYear, AMonth, APreferredDay: Integer; out AResultDay: Integer): Boolean;
    function FindNavigationDay(AFromDay, AStep: Integer; AWeekly: Boolean; out AResultDay: Integer): Boolean;
    function DisplayedMonthStart: TDateTime;
    procedure SyncDisplayMonth(AValue: TDateTime);
    function StepDisplayMonth(ADelta: Integer; out ANewYear, ANewMonth: Word): Boolean;
    function CanStepMonth(ADelta: Integer): Boolean;
    function MonthAvailable(AYear, AMonth: Integer): Boolean;
    function YearAvailable(AYear: Integer): Boolean;
    procedure SetDateTime(AValue: TDateTime);
    procedure NotifyDateChange(AOldDate: TDateTime);
    function IsDateStored: Boolean;
    procedure SetDisplaySettings(AValue: TDisplaySettings);
    procedure SetFirstDayOfWeek(AValue: TCalDayOfWeek);
    procedure SetAppearance(Index: Integer; AValue: TColor);
    function WeekStart: Integer;
    function GridStart: Integer;
    function CanNavigate(AValue: Integer): Boolean;
    function MonthTarget(ADelta: Integer): Integer;
    procedure NavigateMonth(ADelta: Integer);
    procedure ChooseDate(AValue: TDateTime; AConfirm: Boolean);
    procedure SelectRangeDate(AValue: TDateTime);
    procedure ApplyRangeInternal(AStartDate, AEndDate: TDateTime; ANotify: Boolean);
    procedure CancelRangeSelection;
    procedure ExtendRangeByKey(AStep: Integer; AWeekly: Boolean);
    procedure DrawCentered(const ARect: TRect; const AText: string);
  protected
    function AcceptValueChange: Boolean; virtual;
    function CurrentTheme: TModernTheme; virtual;
    function GridRect(AColumn, ARow: Integer): TRect;
    function HeaderRect(APart: Integer): TRect;
    function DateAt(X, Y: Integer; out ADate: TDateTime): Boolean;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
    class function GetControlClassDefaultSize: TSize; override;
    procedure Paint; override;
    procedure Loaded; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SelectMonthYear;
    procedure ShowMonth;
    procedure AddDisabledDate(AValue: TDateTime);
    procedure RemoveDisabledDate(AValue: TDateTime);
    procedure ClearDisabledDates;
    function IsDateDisabled(AValue: TDateTime): Boolean;
    function IsDateSelectable(AValue: TDateTime): Boolean;
    procedure SetRange(AStartDate, AEndDate: TDateTime);
    function TrySetRange(AStartDate, AEndDate: TDateTime): Boolean;
    procedure ClearRange;
    property Date: string read GetDate write SetDate;
    property HasRange: Boolean read FHasRange;
    property SelectingRange: Boolean read FRangeSelecting;
    property RangeDays: Integer read GetRangeDays;
  published
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Align;
    property Anchors;
    property BorderSpacing;
    property Color default clWindow;
    property Constraints;
    property Enabled;
    property Font;
    property ParentFont;
    property ParentColor default False;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property Border: TPen read FBorder write SetBorder;
    property BorderVisible: Boolean read FBorderVisible write SetBorderVisible default False;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property SelectionRoundedCorners: Boolean read FSelectionRoundedCorners
      write SetSelectionRoundedCorners default True;
    property MinDate: TDateTime read FMinDate write SetMinDate;
    property MaxDate: TDateTime read FMaxDate write SetMaxDate;
    property DateTime: TDateTime read FDate write SetDateTime stored IsDateStored;
    property DisabledDates: TStrings read GetDisabledDates write SetDisabledDates;
    property DisabledWeekDays: TModernCalendarWeekDays read FDisabledWeekDays
      write SetDisabledWeekDays default [];
    property SelectionMode: TModernCalendarSelectionMode read FSelectionMode
      write SetSelectionMode default mcsmSingle;
    property MaxRangeDays: Integer read FMaxRangeDays write SetMaxRangeDays default 0;
    property RangeStart: TDateTime read FRangeStart write SetRangeStart stored IsRangeStored;
    property RangeEnd: TDateTime read FRangeEnd write SetRangeEnd stored IsRangeStored;
    property DisplaySettings: TDisplaySettings read FDisplaySettings write SetDisplaySettings default
      DefaultDisplaySettings;
    property FirstDayOfWeek: TCalDayOfWeek read FFirstDayOfWeek write SetFirstDayOfWeek default dowDefault;
    property HeaderColor: TColor index 0 read FHeaderColor write SetAppearance default clBtnFace;
    property SelectionColor: TColor index 1 read FSelectionColor write SetAppearance default clHighlight;
    property SelectionTextColor: TColor index 2 read FSelectionTextColor write SetAppearance default clHighlightText;
    property TodayColor: TColor index 3 read FTodayColor write SetAppearance default clHighlight;
    property AdjacentMonthTextColor: TColor index 4 read FAdjacentMonthTextColor
      write SetAppearance default clGrayText;
    property HeaderTextColor: TColor index 5 read FHeaderTextColor write SetAppearance default clDefault;
    property DayNamesTextColor: TColor index 6 read FDayNamesTextColor write SetAppearance default clDefault;
    property WeekNumbersTextColor: TColor index 7 read FWeekNumbersTextColor write SetAppearance default clDefault;
    property RangeColor: TColor index 8 read FRangeColor write SetAppearance default clDefault;
    property DisabledDateTextColor: TColor index 9 read FDisabledDateTextColor write SetAppearance default clDefault;
    property OnDayChanged: TNotifyEvent read FOnDayChanged write FOnDayChanged;
    property OnMonthChanged: TNotifyEvent read FOnMonthChanged write FOnMonthChanged;
    property OnYearChanged: TNotifyEvent read FOnYearChanged write FOnYearChanged;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnSelect: TNotifyEvent read FOnSelect write FOnSelect;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnClick;
    property OnDblClick;
    property OnContextPopup;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnResize;
    property OnChangeBounds;
    property OnKeyUp;
    property OnKeyPress;
    property OnUTF8KeyPress;
  end;

implementation

uses
  DateUtils, Math, LCLType, LCLIntf, ModernButton;

type
  TCalendarNotificationGuard = class(TComponent)
    Calendar: TModernCalendar;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  end;

const
  FirstCivilDay = -693593; // 0001-01-01
  LastCivilDay  = 2958465; // 9999-12-31
  AllWeekDays: TModernCalendarWeekDays = [mcwdSunday..mcwdSaturday];
  MinDateSearchSpan = 400;

function CivilDate(AValue: TDateTime): TDateTime;
begin
  if IsNan(AValue) or IsInfinite(AValue) or (AValue <= FirstCivilDay - 1) or (AValue >= LastCivilDay + 1) then
    raise Calendar.EInvalidDate.Create('Date outside the supported calendar range');
  Result := Trunc(AValue);
end;

procedure SwapDates(var A, B: TDateTime);
var
  Tmp: TDateTime;
begin
  Tmp := A;
  A := B;
  B := Tmp;
end;

function BlendCalendarColor(ABase, AOverlay: TColor; AOverlayPercent: Integer): TColor;
var
  C1, C2: TColor;
  W1, W2: Integer;
begin
  C1 := ColorToRGB(ABase);
  C2 := ColorToRGB(AOverlay);
  W2 := EnsureRange(AOverlayPercent, 0, 100);
  W1 := 100 - W2;
  Result := RGBToColor(
    (W1 * Red(C1) + W2 * Red(C2) + 50) div 100,
    (W1 * Green(C1) + W2 * Green(C2) + 50) div 100,
    (W1 * Blue(C1) + W2 * Blue(C2) + 50) div 100);
end;

function FormatISODate(AValue: TDateTime): string;
var
  Y, M, D: Word;
begin
  DecodeDate(AValue, Y, M, D);
  Result := Format('%.4d-%.2d-%.2d', [Y, M, D]);
end;

function TryParseDisabledDate(const AText: string; out ADay: Integer): Boolean;
var
  S: string;
  Y, M, D: Word;
  Dt: TDateTime;
begin
  ADay := 0;
  S := Trim(AText);
  if S = '' then
    Exit(False);
  // Canonical ISO yyyy-mm-dd first (locale-independent).
  if (Length(S) = 10) and (S[5] = '-') and (S[8] = '-') and
    (S[1] in ['0'..'9']) and (S[2] in ['0'..'9']) and
    (S[3] in ['0'..'9']) and (S[4] in ['0'..'9']) and
    (S[6] in ['0'..'9']) and (S[7] in ['0'..'9']) and
    (S[9] in ['0'..'9']) and (S[10] in ['0'..'9']) then
  begin
    Y := (Ord(S[1]) - Ord('0')) * 1000 + (Ord(S[2]) - Ord('0')) * 100 +
      (Ord(S[3]) - Ord('0')) * 10 + (Ord(S[4]) - Ord('0'));
    M := (Ord(S[6]) - Ord('0')) * 10 + (Ord(S[7]) - Ord('0'));
    D := (Ord(S[9]) - Ord('0')) * 10 + (Ord(S[10]) - Ord('0'));
    if TryEncodeDate(Y, M, D, Dt) then
    begin
      ADay := Trunc(Dt);
      Exit((ADay >= FirstCivilDay) and (ADay <= LastCivilDay));
    end;
    Exit(False);
  end;
  // Fallback to regional short date format.
  if TryStrToDate(S, Dt) then
  begin
    if (Dt >= FirstCivilDay) and (Dt <= LastCivilDay) then
    begin
      ADay := Trunc(Dt);
      Exit(True);
    end;
  end;
  Result := False;
end;

procedure SortIntArray(var Arr: array of Integer; ALeft, ARight: Integer);
var
  I, J, Pivot, Tmp: Integer;
begin
  if ALeft >= ARight then
    Exit;
  I := ALeft;
  J := ARight;
  Pivot := Arr[ALeft + (ARight - ALeft) div 2];
  repeat
    while Arr[I] < Pivot do
      Inc(I);
    while Arr[J] > Pivot do
      Dec(J);
    if I <= J then
    begin
      Tmp := Arr[I];
      Arr[I] := Arr[J];
      Arr[J] := Tmp;
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if ALeft < J then
    SortIntArray(Arr, ALeft, J);
  if I < ARight then
    SortIntArray(Arr, I, ARight);
end;

function TModernCalendar.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

function TModernCalendar.AcceptValueChange: Boolean;
begin
  Result := True;
end;

procedure TModernCalendar.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

procedure TCalendarNotificationGuard.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent = Calendar) then
    Calendar := nil;
  inherited Notification(AComponent, Operation);
end;

class function TModernCalendar.GetControlClassDefaultSize: TSize;
begin
  Result := Size(280, 256);
end;

constructor TModernCalendar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := (ControlStyle + [csOpaque]) - [csAcceptsControls];
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
  FBorder := TPen.Create;
  FBorder.Color := clBtnShadow;
  FBorder.OnChange := @BorderChanged;
  FDisabledDates := TStringList.Create;
  FDisabledDates.OnChange := @DisabledDatesChanged;
  FRoundedCorners := True;
  FSelectionRoundedCorners := True;
  ParentColor := False;
  Color   := clWindow;
  TabStop := True;
  FDate   := SysUtils.Date;
  SyncDisplayMonth(FDate);
  FDisplaySettings := DefaultDisplaySettings;
  FFirstDayOfWeek := dowDefault;
  FDisabledWeekDays := [];
  FSelectionMode := mcsmSingle;
  FMaxRangeDays := 0;
  FHeaderColor := clBtnFace;
  FHeaderTextColor := clDefault;
  FDayNamesTextColor := clDefault;
  FWeekNumbersTextColor := clDefault;
  FSelectionColor := clHighlight;
  FSelectionTextColor := clHighlightText;
  FTodayColor := clHighlight;
  FAdjacentMonthTextColor := clGrayText;
  FRangeColor := clDefault;
  FDisabledDateTextColor := clDefault;
end;

destructor TModernCalendar.Destroy;
begin
  FreeAndNil(FDisabledDates);
  FreeAndNil(FBorder);
  inherited Destroy;
end;

procedure TModernCalendar.SetBorder(AValue: TPen);
begin
  FBorder.Assign(AValue);
end;

procedure TModernCalendar.BorderChanged(Sender: TObject);
begin
  Invalidate;
end;

procedure TModernCalendar.SetBorderVisible(AValue: Boolean);
begin
  if FBorderVisible = AValue then
    Exit;
  FBorderVisible := AValue;
  Invalidate;
end;

procedure TModernCalendar.SetRoundedCorners(AValue: Boolean);
begin
  if FRoundedCorners = AValue then
    Exit;
  FRoundedCorners := AValue;
  Invalidate;
end;

procedure TModernCalendar.SetSelectionRoundedCorners(AValue: Boolean);
begin
  if FSelectionRoundedCorners = AValue then
    Exit;
  FSelectionRoundedCorners := AValue;
  Invalidate;
end;

function TModernCalendar.GetDisabledDates: TStrings;
begin
  Result := FDisabledDates;
end;

procedure TModernCalendar.SetDisabledDates(AValue: TStrings);
begin
  if AValue = nil then
    FDisabledDates.Clear
  else
    FDisabledDates.Assign(AValue);
end;

procedure TModernCalendar.DisabledDatesChanged(Sender: TObject);
begin
  RebuildDisabledDayKeys;
  if csDestroying in ComponentState then
    Exit;
  ConstraintsChanged;
end;

procedure TModernCalendar.RebuildDisabledDayKeys;
var
  I, Count, UniqueCount, DayKey: Integer;
begin
  SetLength(FDisabledDayKeys, FDisabledDates.Count);
  Count := 0;
  for I := 0 to FDisabledDates.Count - 1 do
    if TryParseDisabledDate(FDisabledDates[I], DayKey) then
    begin
      FDisabledDayKeys[Count] := DayKey;
      Inc(Count);
    end;
  SetLength(FDisabledDayKeys, Count);
  if Count <= 1 then
    Exit;
  SortIntArray(FDisabledDayKeys, 0, Count - 1);
  UniqueCount := 1;
  for I := 1 to Count - 1 do
    if FDisabledDayKeys[I] <> FDisabledDayKeys[UniqueCount - 1] then
    begin
      FDisabledDayKeys[UniqueCount] := FDisabledDayKeys[I];
      Inc(UniqueCount);
    end;
  SetLength(FDisabledDayKeys, UniqueCount);
end;

procedure TModernCalendar.AddDisabledDate(AValue: TDateTime);
var
  DayKey: Integer;
begin
  AValue := CivilDate(AValue);
  DayKey := Trunc(AValue);
  if IsInDisabledDates(DayKey) then
    Exit;
  FDisabledDates.Add(FormatISODate(AValue));
end;

procedure TModernCalendar.RemoveDisabledDate(AValue: TDateTime);
var
  I, TargetKey, ParsedKey: Integer;
begin
  AValue := CivilDate(AValue);
  TargetKey := Trunc(AValue);
  if not IsInDisabledDates(TargetKey) then
    Exit;
  FDisabledDates.BeginUpdate;
  try
    for I := FDisabledDates.Count - 1 downto 0 do
      if TryParseDisabledDate(FDisabledDates[I], ParsedKey) and (ParsedKey = TargetKey) then
        FDisabledDates.Delete(I);
  finally
    FDisabledDates.EndUpdate;
  end;
end;

procedure TModernCalendar.ClearDisabledDates;
begin
  FDisabledDates.Clear;
end;

procedure TModernCalendar.SetDisabledWeekDays(AValue: TModernCalendarWeekDays);
begin
  if FDisabledWeekDays = AValue then
    Exit;
  FDisabledWeekDays := AValue;
  ConstraintsChanged;
end;

procedure TModernCalendar.SetSelectionMode(AValue: TModernCalendarSelectionMode);
var
  ChangedState: Boolean;
begin
  if FSelectionMode = AValue then
    Exit;
  FSelectionMode := AValue;
  if csLoading in ComponentState then
    Exit;
  ChangedState := False;
  if FRangeSelecting then
  begin
    FRangeSelecting := False;
    ChangedState := True;
  end;
  FHasHoverDate := False;
  if (FSelectionMode = mcsmSingle) and FHasRange then
  begin
    FHasRange := False;
    FRangeStart := 0;
    FRangeEnd := 0;
    ChangedState := True;
  end;
  if FSelectionMode = mcsmSingle then
    SyncDisplayMonth(FDate);
  if ChangedState then
    Inc(FDateRevision);
  Invalidate;
end;

procedure TModernCalendar.SetMaxRangeDays(AValue: Integer);
var
  RangeChanged: Boolean;
begin
  if AValue < 0 then
    AValue := 0;
  if FMaxRangeDays = AValue then
    Exit;
  FMaxRangeDays := AValue;
  if csLoading in ComponentState then
    Exit;
  if FHasHoverDate and FRangeSelecting and not IsDayValidForRangeEnd(Trunc(FHoverDate)) then
    FHasHoverDate := False;
  RangeChanged := ReconcileRange;
  if RangeChanged then
    Inc(FDateRevision);
  Invalidate;
  if RangeChanged and ([csLoading, csDesigning] * ComponentState = []) then
    NotifyDateChange(FDate);
end;

function TModernCalendar.IsRangeStored: Boolean;
begin
  Result := FHasRange;
end;

function TModernCalendar.GetRangeDays: Integer;
begin
  if not FHasRange then
    Exit(0);
  Result := Trunc(FRangeEnd) - Trunc(FRangeStart) + 1;
end;

procedure TModernCalendar.SetRangeStart(AValue: TDateTime);
begin
  AValue := CivilDate(AValue);
  if csLoading in ComponentState then
  begin
    FRangeStart := AValue;
    FRangeStartLoaded := True;
    Exit;
  end;
  if (not FHasRange) or (AValue > FRangeEnd) or
    ((FMaxRangeDays > 0) and (Trunc(FRangeEnd) - Trunc(AValue) + 1 > FMaxRangeDays)) then
    SetRange(AValue, AValue)
  else
    SetRange(AValue, FRangeEnd);
end;

procedure TModernCalendar.SetRangeEnd(AValue: TDateTime);
begin
  AValue := CivilDate(AValue);
  if csLoading in ComponentState then
  begin
    FRangeEnd := AValue;
    FRangeEndLoaded := True;
    Exit;
  end;
  if (not FHasRange) or (AValue < FRangeStart) then
    SetRange(AValue, AValue)
  else
    SetRange(FRangeStart, AValue);
end;

procedure TModernCalendar.ApplyRangeInternal(AStartDate, AEndDate: TDateTime; ANotify: Boolean);
var
  OldDate: TDateTime;
  StateChanged: Boolean;
begin
  OldDate := FDate;
  StateChanged := (not FHasRange) or (FRangeStart <> AStartDate) or (FRangeEnd <> AEndDate) or
    FRangeSelecting or (FDate <> AStartDate);
  FRangeStart := AStartDate;
  FRangeEnd := AEndDate;
  FHasRange := True;
  FRangeSelecting := False;
  FHasHoverDate := False;
  FDate := AStartDate;
  FDateStored := True;
  SyncDisplayMonth(AStartDate);
  if not StateChanged then
    Exit;
  Inc(FDateRevision);
  Invalidate;
  if ANotify and ([csLoading, csDesigning] * ComponentState = []) then
    NotifyDateChange(OldDate);
end;

procedure TModernCalendar.SetRange(AStartDate, AEndDate: TDateTime);
begin
  AStartDate := CivilDate(AStartDate);
  AEndDate := CivilDate(AEndDate);
  if AStartDate > AEndDate then
    SwapDates(AStartDate, AEndDate);
  if IsDateDisabled(AStartDate) or IsDateDisabled(AEndDate) then
    raise Calendar.EInvalidDate.Create('Range endpoint date is disabled');
  if (FMaxRangeDays > 0) and (Trunc(AEndDate) - Trunc(AStartDate) + 1 > FMaxRangeDays) then
    raise Calendar.EInvalidDate.Create('Date range exceeds MaxRangeDays');
  ApplyRangeInternal(AStartDate, AEndDate, True);
end;

function TModernCalendar.TrySetRange(AStartDate, AEndDate: TDateTime): Boolean;
begin
  if IsNan(AStartDate) or IsInfinite(AStartDate) or
    (AStartDate <= FirstCivilDay - 1) or (AStartDate >= LastCivilDay + 1) then
    Exit(False);
  if IsNan(AEndDate) or IsInfinite(AEndDate) or
    (AEndDate <= FirstCivilDay - 1) or (AEndDate >= LastCivilDay + 1) then
    Exit(False);
  AStartDate := Trunc(AStartDate);
  AEndDate := Trunc(AEndDate);
  if AStartDate > AEndDate then
    SwapDates(AStartDate, AEndDate);
  if IsDateDisabled(AStartDate) or IsDateDisabled(AEndDate) then
    Exit(False);
  if (FMaxRangeDays > 0) and (Trunc(AEndDate) - Trunc(AStartDate) + 1 > FMaxRangeDays) then
    Exit(False);
  ApplyRangeInternal(AStartDate, AEndDate, True);
  Result := True;
end;

procedure TModernCalendar.ClearRange;
var
  WasActive: Boolean;
begin
  WasActive := FHasRange or FRangeSelecting;
  FHasRange := False;
  FRangeSelecting := False;
  FHasHoverDate := False;
  FRangeStart := 0;
  FRangeEnd := 0;
  if not WasActive then
    Exit;
  Inc(FDateRevision);
  Invalidate;
  if [csLoading, csDesigning] * ComponentState = [] then
    NotifyDateChange(FDate);
end;

function TModernCalendar.BorderWidth: Integer;
begin
  Result := 0;
  if FBorderVisible and (FBorder.Style <> psClear) then
    Result := Max(1, Scale96ToFont(FBorder.Width));
end;

function TModernCalendar.ContentRect: TRect;
var
  Inset: Integer;
begin
  Inset  := BorderWidth;
  Inset  := Min(Inset, Min(ClientWidth, ClientHeight) div 2);
  Result := ClientRect;
  InflateRect(Result, -Inset, -Inset);
end;

procedure TModernCalendar.DrawShape(const R: TRect; ADiameter: Integer);
begin
  if IsRectEmpty(R) then
    Exit;
  ADiameter := Min(ADiameter, Min(R.Right - R.Left, R.Bottom - R.Top));
  if ADiameter > 0 then
    Canvas.RoundRect(R.Left, R.Top, R.Right, R.Bottom, ADiameter, ADiameter)
  else
    Canvas.Rectangle(R.Left, R.Top, R.Right, R.Bottom);
end;

function TModernCalendar.CurrentTheme: TModernTheme;
begin
  Result := TModernControlTheme.PaletteOf(FThemeBinding);
end;

procedure TModernCalendar.DrawSelectionBox(var R: TRect; AInset: Integer; AFill, AInk: TColor);
var
  Radius: Integer;
begin
  AInset := Scale96ToFont(AInset);
  InflateRect(R, -Min(AInset, (R.Right - R.Left) div 4), -Min(AInset, (R.Bottom - R.Top) div 4));
  if IsRectEmpty(R) then
    Exit;
  Radius := Min(Scale96ToFont(3), Min(R.Right - R.Left, R.Bottom - R.Top) div 2);
  if FSelectionRoundedCorners and (Radius > 0) then
    DrawModernRoundedRect(Canvas, R, Radius, 0, AFill, clNone,
      clNone, GetCanvasScaleFactor)
  else
  begin
    Canvas.Brush.Color := AFill;
    Canvas.FillRect(R);
  end;
  Canvas.Font.Color := AInk;
end;

procedure TModernCalendar.DrawSelection(var R: TRect; AInset: Integer);
var
  Palette: TModernTheme;
  Fill, Ink: TColor;
begin
  Palette := CurrentTheme;
  Fill    := FSelectionColor;
  Ink     := FSelectionTextColor;
  if Palette <> nil then
  begin
    Fill := Palette.SelectionColor;
    Ink  := Palette.TextColor;
  end;
  DrawSelectionBox(R, AInset, Fill, Ink);
end;

function TModernCalendar.GetDate: string;
begin
  Result := DateToStr(FDate);
end;

procedure TModernCalendar.SetDate(const AValue: string);
begin
  DateTime := StrToDate(AValue);
end;

function TModernCalendar.IsDateStored: Boolean;
begin
  Result := FDateStored;
end;

function TModernCalendar.ClampDate(AValue: TDateTime): TDateTime;
begin
  Result := AValue;
  if (FMinDate <> 0) and (Result < FMinDate) then
    Result := FMinDate;
  if (FMaxDate <> 0) and (Result > FMaxDate) then
    Result := FMaxDate;
end;

function TModernCalendar.IsWeekDayDisabled(ADay: Integer): Boolean;
begin
  if FDisabledWeekDays = [] then
    Exit(False);
  Result := TModernCalendarWeekDay(DayOfWeek(ADay) - 1) in FDisabledWeekDays;
end;

function TModernCalendar.IsInDisabledDates(ADay: Integer): Boolean;
var
  LowIdx, HighIdx, MidIdx, Val: Integer;
begin
  LowIdx := 0;
  HighIdx := High(FDisabledDayKeys);
  while LowIdx <= HighIdx do
  begin
    MidIdx := LowIdx + (HighIdx - LowIdx) div 2;
    Val := FDisabledDayKeys[MidIdx];
    if Val = ADay then
      Exit(True)
    else if Val < ADay then
      LowIdx := MidIdx + 1
    else
      HighIdx := MidIdx - 1;
  end;
  Result := False;
end;

function TModernCalendar.IsDayDisabled(ADay: Integer): Boolean;
begin
  if (ADay < FirstCivilDay) or (ADay > LastCivilDay) then
    Exit(True);
  if ClampDate(ADay) <> ADay then
    Exit(True);
  if IsWeekDayDisabled(ADay) then
    Exit(True);
  Result := IsInDisabledDates(ADay);
end;

function TModernCalendar.IsDateDisabled(AValue: TDateTime): Boolean;
begin
  if IsNan(AValue) or IsInfinite(AValue) or
    (AValue <= FirstCivilDay - 1) or (AValue >= LastCivilDay + 1) then
    Exit(True);
  Result := IsDayDisabled(Trunc(AValue));
end;

function TModernCalendar.IsDateSelectable(AValue: TDateTime): Boolean;
begin
  Result := not IsDateDisabled(AValue);
end;

function TModernCalendar.IsDayValidForRangeEnd(ADay: Integer): Boolean;
begin
  if IsDayDisabled(ADay) then
    Exit(False);
  if (FMaxRangeDays > 0) and (Abs(ADay - Trunc(FRangeAnchor)) + 1 > FMaxRangeDays) then
    Exit(False);
  Result := True;
end;

function TModernCalendar.FindNearestSelectableDay(AFromDay, APreferDirection: Integer;
  out AResultDay: Integer): Boolean;
var
  MinDay, MaxDay, Delta, Limit, Candidate: Integer;
  FirstSign, SecondSign: Integer;
begin
  AResultDay := AFromDay;
  if FDisabledWeekDays = AllWeekDays then
    Exit(False);
  MinDay := FirstCivilDay;
  if FMinDate <> 0 then
    MinDay := Max(MinDay, Trunc(FMinDate));
  MaxDay := LastCivilDay;
  if FMaxDate <> 0 then
    MaxDay := Min(MaxDay, Trunc(FMaxDate));
  if MinDay > MaxDay then
    Exit(False);
  AFromDay := EnsureRange(AFromDay, MinDay, MaxDay);
  if not IsDayDisabled(AFromDay) then
  begin
    AResultDay := AFromDay;
    Exit(True);
  end;
  if APreferDirection < 0 then
  begin
    FirstSign := -1;
    SecondSign := 1;
  end
  else
  begin
    FirstSign := 1;
    SecondSign := -1;
  end;
  Limit := Min(Max(MinDateSearchSpan, Length(FDisabledDayKeys) + 14), MaxDay - MinDay);
  for Delta := 1 to Limit do
  begin
    Candidate := AFromDay + FirstSign * Delta;
    if (Candidate >= MinDay) and (Candidate <= MaxDay) and not IsDayDisabled(Candidate) then
    begin
      AResultDay := Candidate;
      Exit(True);
    end;
    Candidate := AFromDay + SecondSign * Delta;
    if (Candidate >= MinDay) and (Candidate <= MaxDay) and not IsDayDisabled(Candidate) then
    begin
      AResultDay := Candidate;
      Exit(True);
    end;
  end;
  Result := False;
end;

function TModernCalendar.FindSelectableDayInMonth(AYear, AMonth, APreferredDay: Integer;
  out AResultDay: Integer): Boolean;
var
  MonthFirst, MonthLast, BaseDay, Delta, Candidate: Integer;
begin
  AResultDay := 0;
  if (FDisabledWeekDays = AllWeekDays) or not MonthAvailable(AYear, AMonth) then
    Exit(False);
  MonthFirst := Trunc(EncodeDate(AYear, AMonth, 1));
  MonthLast := MonthFirst + DaysInAMonth(AYear, AMonth) - 1;
  BaseDay := Trunc(ClampDate(EncodeDate(AYear, AMonth, Min(APreferredDay, DaysInAMonth(AYear, AMonth)))));
  BaseDay := EnsureRange(BaseDay, MonthFirst, MonthLast);
  if not IsDayDisabled(BaseDay) then
  begin
    AResultDay := BaseDay;
    Exit(True);
  end;
  for Delta := 1 to MonthLast - MonthFirst do
  begin
    Candidate := BaseDay + Delta;
    if (Candidate <= MonthLast) and not IsDayDisabled(Candidate) then
    begin
      AResultDay := Candidate;
      Exit(True);
    end;
    Candidate := BaseDay - Delta;
    if (Candidate >= MonthFirst) and not IsDayDisabled(Candidate) then
    begin
      AResultDay := Candidate;
      Exit(True);
    end;
  end;
  Result := False;
end;

function TModernCalendar.FindNavigationDay(AFromDay, AStep: Integer; AWeekly: Boolean;
  out AResultDay: Integer): Boolean;
var
  Direction, Candidate, Limit, I: Integer;
begin
  AResultDay := AFromDay;
  if (AStep = 0) or (FDisabledWeekDays = AllWeekDays) then
    Exit(False);
  if AStep > 0 then
    Direction := 1
  else
    Direction := -1;

  if AWeekly then
  begin
    // Try keeping the same weekday column across up to 6 weeks first.
    Candidate := AFromDay;
    for I := 1 to 6 do
    begin
      Inc(Candidate, AStep);
      if (Candidate < FirstCivilDay) or (Candidate > LastCivilDay) then
        Break;
      if CanNavigate(Candidate) then
      begin
        AResultDay := Candidate;
        Exit(True);
      end;
    end;
    // Fallback: step day-by-day starting from AFromDay + AStep in the same direction.
    Candidate := AFromDay + AStep;
  end
  else
    Candidate := AFromDay + Direction;

  Limit := Max(MinDateSearchSpan, Length(FDisabledDayKeys) + 14);
  for I := 0 to Limit do
  begin
    if (Candidate < FirstCivilDay) or (Candidate > LastCivilDay) then
      Exit(False);
    if (Direction > 0) and (FMaxDate <> 0) and (Candidate > Trunc(FMaxDate)) then
      Exit(False);
    if (Direction < 0) and (FMinDate <> 0) and (Candidate < Trunc(FMinDate)) then
      Exit(False);
    if (FSelectionMode = mcsmRange) and FRangeSelecting and (FMaxRangeDays > 0) then
    begin
      if (Direction > 0) and (Candidate > Trunc(FRangeAnchor) + FMaxRangeDays - 1) then
        Exit(False);
      if (Direction < 0) and (Candidate < Trunc(FRangeAnchor) - FMaxRangeDays + 1) then
        Exit(False);
    end;
    if (dsNoMonthChange in FDisplaySettings) and
      not SameDate(StartOfTheMonth(Candidate), DisplayedMonthStart) then
      Exit(False);
    if CanNavigate(Candidate) then
    begin
      AResultDay := Candidate;
      Exit(True);
    end;
    Inc(Candidate, Direction);
  end;
  Result := False;
end;

function TModernCalendar.DisplayedMonthStart: TDateTime;
begin
  Result := EncodeDate(FDisplayYear, FDisplayMonth, 1);
end;

procedure TModernCalendar.SyncDisplayMonth(AValue: TDateTime);
var
  DummyDay: Word;
begin
  DecodeDate(AValue, FDisplayYear, FDisplayMonth, DummyDay);
end;

function TModernCalendar.StepDisplayMonth(ADelta: Integer; out ANewYear, ANewMonth: Word): Boolean;
var
  MonthIndex: Integer;
begin
  ANewYear := FDisplayYear;
  ANewMonth := FDisplayMonth;
  MonthIndex := (Integer(FDisplayYear) - 1) * 12 + FDisplayMonth - 1 + ADelta;
  if (MonthIndex < 0) or (MonthIndex >= 9999 * 12) then
    Exit(False);
  ANewYear := MonthIndex div 12 + 1;
  ANewMonth := MonthIndex mod 12 + 1;
  Result := MonthAvailable(ANewYear, ANewMonth);
end;

function TModernCalendar.CanStepMonth(ADelta: Integer): Boolean;
var
  Y, M: Word;
begin
  Result := StepDisplayMonth(ADelta, Y, M);
end;

procedure TModernCalendar.SetMinDate(AValue: TDateTime);
begin
  AValue := CivilDate(AValue);
  if FMinDate = AValue then
    Exit;
  if (AValue <> 0) and (FMaxDate <> 0) and (AValue > FMaxDate) then
    raise Calendar.EInvalidDate.Create('MinDate is later than MaxDate');
  FMinDate := AValue;
  ConstraintsChanged;
end;

procedure TModernCalendar.SetMaxDate(AValue: TDateTime);
begin
  AValue := CivilDate(AValue);
  if FMaxDate = AValue then
    Exit;
  if (AValue <> 0) and (FMinDate <> 0) and (AValue < FMinDate) then
    raise Calendar.EInvalidDate.Create('MaxDate is earlier than MinDate');
  FMaxDate := AValue;
  ConstraintsChanged;
end;

function TModernCalendar.ReconcileRange: Boolean;
var
  LimitEnd, Candidate: Integer;
begin
  Result := False;
  if FRangeSelecting and IsDayDisabled(Trunc(FRangeAnchor)) then
  begin
    FRangeSelecting := False;
    FHasHoverDate := False;
    Result := True;
  end;
  if FRangeSelecting and (FMaxRangeDays = 1) then
  begin
    FRangeSelecting := False;
    FHasHoverDate := False;
    FRangeStart := FRangeAnchor;
    FRangeEnd := FRangeAnchor;
    FHasRange := True;
    Result := True;
  end;
  if not FHasRange then
    Exit;
  if IsDayDisabled(Trunc(FRangeStart)) or IsDayDisabled(Trunc(FRangeEnd)) then
  begin
    FHasRange := False;
    FRangeSelecting := False;
    FHasHoverDate := False;
    FRangeStart := 0;
    FRangeEnd := 0;
    Exit(True);
  end;
  if (FMaxRangeDays > 0) and (Trunc(FRangeEnd) - Trunc(FRangeStart) + 1 > FMaxRangeDays) then
  begin
    LimitEnd := Trunc(FRangeStart) + FMaxRangeDays - 1;
    Candidate := LimitEnd;
    while (Candidate > Trunc(FRangeStart)) and IsDayDisabled(Candidate) do
      Dec(Candidate);
    FRangeEnd := Candidate;
    Result := True;
  end;
end;

procedure TModernCalendar.ConstraintsChanged;
var
  OldDate: TDateTime;
  TargetDay: Integer;
  DateChanged, RangeChanged: Boolean;
begin
  FView := cvMonth;
  if csLoading in ComponentState then
    Exit;
  OldDate := FDate;
  DateChanged := False;
  TargetDay := Trunc(ClampDate(FDate));
  if IsDayDisabled(TargetDay) then
  begin
    if FindNearestSelectableDay(TargetDay, 1, TargetDay) then
      FDate := TargetDay
    else
      FDate := ClampDate(FDate);
  end
  else
    FDate := TargetDay;
  if FDate <> OldDate then
  begin
    DateChanged := True;
    SyncDisplayMonth(FDate);
  end;
  RangeChanged := ReconcileRange;
  if DateChanged or RangeChanged then
    Inc(FDateRevision);
  Invalidate;
  if ([csLoading, csDesigning] * ComponentState = []) and (DateChanged or RangeChanged) then
    NotifyDateChange(OldDate);
end;

procedure TModernCalendar.Loaded;
var
  NearestDay: Integer;
begin
  inherited Loaded;
  RebuildDisabledDayKeys;
  FDate := ClampDate(FDate);
  if IsDayDisabled(Trunc(FDate)) and
    FindNearestSelectableDay(Trunc(FDate), 1, NearestDay) then
    FDate := NearestDay;
  SyncDisplayMonth(FDate);
  if FRangeStartLoaded or FRangeEndLoaded then
  begin
    if not FRangeStartLoaded then
      FRangeStart := FRangeEnd
    else if not FRangeEndLoaded then
      FRangeEnd := FRangeStart;
    FRangeStart := ClampDate(FRangeStart);
    FRangeEnd := ClampDate(FRangeEnd);
    if FRangeStart > FRangeEnd then
      SwapDates(FRangeStart, FRangeEnd);
    FHasRange := True;
    ReconcileRange;
    if FHasRange and (FSelectionMode = mcsmRange) then
      SyncDisplayMonth(FRangeStart);
  end
  else
  begin
    FHasRange := False;
    FRangeStart := 0;
    FRangeEnd := 0;
  end;
  FRangeStartLoaded := False;
  FRangeEndLoaded := False;
end;

function TModernCalendar.MonthAvailable(AYear, AMonth: Integer): Boolean;
var
  FirstDay, LastDay: TDateTime;
begin
  FirstDay := EncodeDate(AYear, AMonth, 1);
  LastDay  := FirstDay + DaysInAMonth(AYear, AMonth) - 1;
  Result   := ((FMinDate = 0) or (LastDay >= FMinDate)) and ((FMaxDate = 0) or (FirstDay <= FMaxDate));
end;

function TModernCalendar.YearAvailable(AYear: Integer): Boolean;
begin
  Result := (AYear >= 1) and (AYear <= 9999) and ((FMinDate = 0) or (AYear >= YearOf(FMinDate))) and
    ((FMaxDate = 0) or (AYear <= YearOf(FMaxDate)));
end;

procedure TModernCalendar.SetDateTime(AValue: TDateTime);
var
  OldDate: TDateTime;
  NearestDay: Integer;
begin
  AValue := CivilDate(AValue);
  if not (csLoading in ComponentState) then
  begin
    AValue := ClampDate(AValue);
    if IsDayDisabled(Trunc(AValue)) then
    begin
      if not IsDayDisabled(Trunc(FDate)) then
        Exit;
      if FindNearestSelectableDay(Trunc(AValue), 1, NearestDay) then
        AValue := NearestDay;
    end;
  end;
  FDateStored := True;
  if FDate = AValue then
  begin
    if not (csLoading in ComponentState) then
    begin
      SyncDisplayMonth(FDate);
      Invalidate;
    end;
    Exit;
  end;
  OldDate := FDate;
  FDate   := AValue;
  SyncDisplayMonth(FDate);
  Inc(FDateRevision);
  Invalidate;
  if [csLoading, csDesigning] * ComponentState = [] then
    NotifyDateChange(OldDate);
end;

procedure TModernCalendar.NotifyDateChange(AOldDate: TDateTime);
var
  OldYear, OldMonth, OldDay, NewYear, NewMonth, NewDay: Word;
  Guard: TCalendarNotificationGuard;
  Revision: QWord;

  function StillCurrent: Boolean;
  begin
    Result := (Guard.Calendar <> nil) and (Guard.Calendar.FDateRevision = Revision);
  end;

begin
  if not AcceptValueChange then Exit;
  if not (Assigned(FOnYearChanged) or Assigned(FOnMonthChanged) or Assigned(FOnDayChanged) or
    Assigned(FOnChange)) then
    Exit;
  DecodeDate(AOldDate, OldYear, OldMonth, OldDay);
  DecodeDate(FDate, NewYear, NewMonth, NewDay);
  Revision := FDateRevision;
  Guard    := TCalendarNotificationGuard.Create(nil);
  Guard.Calendar := Self;
  FreeNotification(Guard);
  try
    if (OldYear <> NewYear) and Assigned(FOnYearChanged) then
      FOnYearChanged(Self);
    if not StillCurrent then
      Exit;
    if (OldMonth <> NewMonth) and Assigned(FOnMonthChanged) then
      FOnMonthChanged(Self);
    if not StillCurrent then
      Exit;
    if (OldDay <> NewDay) and Assigned(FOnDayChanged) then
      FOnDayChanged(Self);
    if StillCurrent and Assigned(FOnChange) then
      FOnChange(Self);
  finally
    if Guard.Calendar <> nil then
      Guard.Calendar.RemoveFreeNotification(Guard);
    Guard.Free;
  end;
end;

procedure TModernCalendar.SetDisplaySettings(AValue: TDisplaySettings);
begin
  if FDisplaySettings = AValue then
    Exit;
  FDisplaySettings := AValue;
  if dsNoMonthChange in AValue then
    FView := cvMonth;
  Invalidate;
end;

procedure TModernCalendar.SetFirstDayOfWeek(AValue: TCalDayOfWeek);
begin
  if FFirstDayOfWeek = AValue then
    Exit;
  FFirstDayOfWeek := AValue;
  Invalidate;
end;

procedure TModernCalendar.SetAppearance(Index: Integer; AValue: TColor);
begin
  case Index of
    0:
      FHeaderColor := AValue;
    1:
      FSelectionColor := AValue;
    2:
      FSelectionTextColor := AValue;
    3:
      FTodayColor := AValue;
    4:
      FAdjacentMonthTextColor := AValue;
    5:
      FHeaderTextColor := AValue;
    6:
      FDayNamesTextColor := AValue;
    7:
      FWeekNumbersTextColor := AValue;
    8:
      FRangeColor := AValue;
    9:
      FDisabledDateTextColor := AValue;
  end;
  Invalidate;
end;

function TModernCalendar.WeekStart: Integer;
begin
  if FFirstDayOfWeek = dowDefault then
    Result := 1
  else
    Result := ((Ord(FFirstDayOfWeek) + 1) mod 7) + 1;
end;

function TModernCalendar.GridStart: Integer;
var
  MonthStart: TDateTime;
begin
  MonthStart := DisplayedMonthStart;
  Result     := Trunc(MonthStart) - ((DayOfWeek(MonthStart) - WeekStart + 7) mod 7);
end;

function TModernCalendar.GridRect(AColumn, ARow: Integer): TRect;
var
  Columns, Rows, Offset, HeadingHeight, W, H: Integer;
  Area: TRect;
begin
  Area   := ContentRect;
  W      := Area.Right - Area.Left;
  H      := Area.Bottom - Area.Top;
  Columns := 7 + Ord(dsShowWeekNumbers in FDisplaySettings);
  Offset := Ord(dsShowWeekNumbers in FDisplaySettings);
  Rows   := 6 + Ord(dsShowDayNames in FDisplaySettings);
  HeadingHeight := 0;
  if dsShowHeadings in FDisplaySettings then
    HeadingHeight := H div (Rows + 2) * 2;
  Inc(AColumn, Offset);
  Inc(ARow, Ord(dsShowDayNames in FDisplaySettings));
  Result := Rect(Area.Left + AColumn * W div Columns, Area.Top + HeadingHeight + ARow *
    (H - HeadingHeight) div Rows, Area.Left + (AColumn + 1) * W div Columns, Area.Top +
    HeadingHeight + (ARow + 1) * (H - HeadingHeight) div Rows);
end;

function TModernCalendar.HeaderRect(APart: Integer): TRect;
var
  ButtonWidth, HeadingHeight, W: Integer;
  Area: TRect;
begin
  Area := ContentRect;
  W    := Area.Right - Area.Left;
  HeadingHeight := GridRect(0, -Ord(dsShowDayNames in FDisplaySettings)).Top - Area.Top;
  if FView <> cvMonth then
    HeadingHeight := (Area.Bottom - Area.Top) div 5;
  ButtonWidth     := Min(HeadingHeight, W div 4);
  case APart of
    -1:
      Result := Rect(Area.Left, Area.Top, Area.Left + ButtonWidth, Area.Top + HeadingHeight);
    1:
      Result := Rect(Area.Right - ButtonWidth, Area.Top, Area.Right, Area.Top + HeadingHeight);
    else
      Result := Rect(Area.Left + ButtonWidth, Area.Top, Area.Right - ButtonWidth, Area.Top + HeadingHeight);
  end;
end;

function TModernCalendar.DateAt(X, Y: Integer; out ADate: TDateTime): Boolean;
var
  Column, Row, Start: Integer;
begin
  Start := GridStart;
  for Row := 0 to 5 do
    for Column := 0 to 6 do
      if PtInRect(GridRect(Column, Row), Point(X, Y)) then
      begin
        ADate := Start + Row * 7 + Column;
        Exit(CanNavigate(Trunc(ADate)));
      end;
  Result := False;
end;

function TModernCalendar.CanNavigate(AValue: Integer): Boolean;
begin
  if IsDayDisabled(AValue) then
    Exit(False);
  if (FSelectionMode = mcsmRange) and FRangeSelecting and
    not IsDayValidForRangeEnd(AValue) then
    Exit(False);
  Result := not (dsNoMonthChange in FDisplaySettings) or
    SameDate(StartOfTheMonth(AValue), DisplayedMonthStart);
end;

function TModernCalendar.MonthTarget(ADelta: Integer): Integer;
var
  Y, M: Word;
  PreferredDay, SelectableDay: Integer;
begin
  if not StepDisplayMonth(ADelta, Y, M) then
    Exit(Trunc(FDate));
  PreferredDay := DayOfTheMonth(FDate);
  if FindSelectableDayInMonth(Y, M, PreferredDay, SelectableDay) then
    Result := SelectableDay
  else
    Result := Trunc(ClampDate(EncodeDate(Y, M, Min(PreferredDay, DaysInAMonth(Y, M)))));
end;

procedure TModernCalendar.NavigateMonth(ADelta: Integer);
var
  NewY, NewM: Word;
  TargetDay: Integer;
begin
  if (dsNoMonthChange in FDisplaySettings) or not StepDisplayMonth(ADelta, NewY, NewM) then
    Exit;
  if FSelectionMode = mcsmRange then
  begin
    FDisplayYear := NewY;
    FDisplayMonth := NewM;
    FHasHoverDate := False;
    Invalidate;
    Exit;
  end;
  if FindSelectableDayInMonth(NewY, NewM, DayOfTheMonth(FDate), TargetDay) then
    ChooseDate(TargetDay, False)
  else
  begin
    // All days in target month are disabled: still allow viewing that month.
    FDisplayYear := NewY;
    FDisplayMonth := NewM;
    Invalidate;
  end;
end;

procedure TModernCalendar.ShowMonth;
begin
  if FView = cvMonth then
    Exit;
  FView := cvMonth;
  Invalidate;
end;

procedure TModernCalendar.SelectMonthYear;
begin
  if not Enabled or (dsNoMonthChange in FDisplaySettings) then
    Exit;
  FPickerYear := FDisplayYear;
  FPickerMonth := FDisplayMonth;
  FView := cvYear;
  Invalidate;
end;

function TModernCalendar.PickerRect(AIndex: Integer): TRect;
var
  C, R, H, W: Integer;
  Area: TRect;
begin
  Area   := ContentRect;
  W      := Area.Right - Area.Left;
  C      := AIndex mod 4;
  R      := AIndex div 4;
  H      := HeaderRect(0).Bottom;
  Result := Rect(Area.Left + C * W div 4, H + R * (Area.Bottom - H) div 3, Area.Left +
    (C + 1) * W div 4, H + (R + 1) * (Area.Bottom - H) div 3);
end;

procedure TModernCalendar.MovePicker(ADelta: Integer);
begin
  if FView = cvYear then
    FPickerMonth := EnsureRange(FPickerMonth + ADelta, 1, 12)
  else
    FPickerYear  := EnsureRange(FPickerYear + ADelta, 1, 9999);
  Invalidate;
end;

procedure TModernCalendar.PickerHeader(APart: Integer);
begin
  if APart = 0 then
  begin
    if FView = cvYear then
      FView := cvDecade;
  end
  else
  if FView = cvYear then
    FPickerYear := EnsureRange(FPickerYear + APart, 1, 9999)
  else
    FPickerYear := EnsureRange(FPickerYear + APart * 10, 1, 9999);
  Invalidate;
end;

procedure TModernCalendar.AcceptPicker;
var
  TargetDay: Integer;
begin
  if not YearAvailable(FPickerYear) then
    Exit;
  if FView = cvDecade then
  begin
    FView := cvYear;
    Invalidate;
    Exit;
  end;
  if not MonthAvailable(FPickerYear, FPickerMonth) then
    Exit;
  FView := cvMonth;
  FDisplayYear := FPickerYear;
  FDisplayMonth := FPickerMonth;
  FHasHoverDate := False;
  Invalidate;
  if FSelectionMode = mcsmRange then
    Exit;
  if FindSelectableDayInMonth(FPickerYear, FPickerMonth, DayOfTheMonth(FDate), TargetDay) and
    (TargetDay <> Trunc(FDate)) then
    ChooseDate(TargetDay, False);
end;

procedure TModernCalendar.DrawNavigationChevron(APart: Integer);
var
  Bounds: TRect;
  HalfSpan, HalfDepth, Stroke: Integer;
  Direction: TModernChevronDirection;
begin
  Bounds    := HeaderRect(APart);
  Stroke    := Max(1, Scale96ToFont(2));
  HalfSpan  := Min(Scale96ToFont(5), (Bounds.Bottom - Bounds.Top - Stroke - 2) div 2);
  HalfDepth := Min(Scale96ToFont(3), (Bounds.Right - Bounds.Left - Stroke - 2) div 2);
  Direction := mcdRight;
  if APart < 0 then
    Direction := mcdLeft;
  DrawModernChevron(Canvas, Bounds, HalfSpan, HalfDepth, Stroke,
    Canvas.Font.Color, Direction, GetCanvasScaleFactor);
end;

procedure TModernCalendar.PaintPicker;
var
  I, Value, Decade, Selected: Integer;
  R: TRect;
  Title, ItemText: string;
  TextColor, MutedColor, DisabledColor: TColor;
  Palette: TModernTheme;
begin
  TextColor  := Canvas.Font.Color;
  Palette    := CurrentTheme;
  MutedColor := FAdjacentMonthTextColor;
  DisabledColor := clGrayText;
  if Palette <> nil then
  begin
    MutedColor    := Palette.MutedTextColor;
    DisabledColor := MutedColor;
  end;
  Decade := FPickerYear div 10 * 10;
  if FView = cvYear then
  begin
    Title    := IntToStr(FPickerYear) + ' ▾';
    Selected := FPickerMonth;
  end
  else
  begin
    Title    := Format('%d–%d', [Max(1, Decade), Decade + 9]);
    Selected := FPickerYear;
  end;
  if (Palette = nil) and (FHeaderTextColor <> clDefault) then
    Canvas.Font.Color := FHeaderTextColor;
  DrawCentered(HeaderRect(0), Title);
  DrawNavigationChevron(-1);
  DrawNavigationChevron(1);
  for I := 0 to 11 do
  begin
    Canvas.Font.Color := TextColor;
    if FView = cvYear then
    begin
      Value    := I + 1;
      ItemText := DefaultFormatSettings.ShortMonthNames[Value];
      if not MonthAvailable(FPickerYear, Value) then
        Canvas.Font.Color := DisabledColor;
    end
    else
    begin
      Value := Decade - 1 + I;
      if (Value < 1) or (Value > 9999) then
        Continue;
      ItemText := IntToStr(Value);
      if (I = 0) or (I = 11) then
        Canvas.Font.Color := MutedColor;
      if not YearAvailable(Value) then
        Canvas.Font.Color := DisabledColor;
    end;
    R := PickerRect(I);
    if (Value = Selected) and YearAvailable(FPickerYear) and ((FView = cvDecade) or
      MonthAvailable(FPickerYear, FPickerMonth)) then
    begin
      DrawSelection(R, 3);
    end;
    DrawCentered(R, ItemText);
  end;
end;

procedure TModernCalendar.PickerKey(var Key: Word);
begin
  case Key of
    VK_LEFT:
      MovePicker(-1);
    VK_RIGHT:
      MovePicker(1);
    VK_UP:
      MovePicker(-4);
    VK_DOWN:
      MovePicker(4);
    VK_PRIOR:
      PickerHeader(-1);
    VK_NEXT:
      PickerHeader(1);
    VK_RETURN, VK_SPACE:
      AcceptPicker;
    VK_F4:
      PickerHeader(0);
    VK_ESCAPE:
    begin
      FView := cvMonth;
      Invalidate;
    end;
    else
      Exit;
  end;
  Key := 0;
end;

procedure TModernCalendar.ChooseDate(AValue: TDateTime; AConfirm: Boolean);
var
  Guard: TCalendarNotificationGuard;
  ExpectedRevision: QWord;
begin
  if IsDateDisabled(AValue) then
    Exit;
  if not AConfirm or not Assigned(FOnSelect) then
  begin
    DateTime := AValue;
    Exit;
  end;

  if FDate = AValue then
  begin
    SyncDisplayMonth(FDate);
    Invalidate;
    FOnSelect(Self);
    Exit;
  end;

  { OnChange can replace the clicked date or destroy the control. }
  Guard := TCalendarNotificationGuard.Create(nil);
  Guard.Calendar := Self;
  FreeNotification(Guard);
  ExpectedRevision := FDateRevision + 1;
  try
    DateTime := AValue;
    if (Guard.Calendar <> nil) and (FDateRevision = ExpectedRevision) and Enabled and Assigned(FOnSelect) then
      FOnSelect(Self);
  finally
    if Guard.Calendar <> nil then
      RemoveFreeNotification(Guard);
    Guard.Free;
  end;
end;

procedure TModernCalendar.SelectRangeDate(AValue: TDateTime);
var
  Guard: TCalendarNotificationGuard;
  OldDate, NewStart, NewEnd: TDateTime;
  ExpectedRevision: QWord;
  Completed: Boolean;
begin
  AValue := CivilDate(AValue);
  if IsDateDisabled(AValue) then
    Exit;
  if FRangeSelecting and not IsDayValidForRangeEnd(Trunc(AValue)) then
    Exit;

  OldDate := FDate;
  if not FRangeSelecting then
  begin
    FPrevHasRange := FHasRange;
    FPrevRangeStart := FRangeStart;
    FPrevRangeEnd := FRangeEnd;
    FRangeAnchor := AValue;
    FRangeStart := AValue;
    FRangeEnd := AValue;
    FHasRange := True;
    FHasHoverDate := False;
    Completed := (FMaxRangeDays = 1);
    FRangeSelecting := not Completed;
  end
  else
  begin
    if AValue < FRangeAnchor then
    begin
      NewStart := AValue;
      NewEnd := FRangeAnchor;
    end
    else
    begin
      NewStart := FRangeAnchor;
      NewEnd := AValue;
    end;
    FRangeStart := NewStart;
    FRangeEnd := NewEnd;
    FHasRange := True;
    FRangeSelecting := False;
    FHasHoverDate := False;
    Completed := True;
  end;

  FDate := AValue;
  FDateStored := True;
  SyncDisplayMonth(FDate);
  Inc(FDateRevision);
  ExpectedRevision := FDateRevision;
  Invalidate;

  if [csLoading, csDesigning] * ComponentState <> [] then
    Exit;

  if not Completed or not Assigned(FOnSelect) then
  begin
    NotifyDateChange(OldDate);
    Exit;
  end;

  Guard := TCalendarNotificationGuard.Create(nil);
  Guard.Calendar := Self;
  FreeNotification(Guard);
  try
    NotifyDateChange(OldDate);
    if (Guard.Calendar <> nil) and (FDateRevision = ExpectedRevision) and Enabled and Assigned(FOnSelect) then
      FOnSelect(Self);
  finally
    if Guard.Calendar <> nil then
      RemoveFreeNotification(Guard);
    Guard.Free;
  end;
end;

procedure TModernCalendar.CancelRangeSelection;
begin
  if not FRangeSelecting then
    Exit;
  FRangeSelecting := False;
  FHasHoverDate := False;
  FHasRange := FPrevHasRange;
  FRangeStart := FPrevRangeStart;
  FRangeEnd := FPrevRangeEnd;
  Inc(FDateRevision);
  Invalidate;
  if [csLoading, csDesigning] * ComponentState = [] then
    NotifyDateChange(FDate);
end;

procedure TModernCalendar.ExtendRangeByKey(AStep: Integer; AWeekly: Boolean);
var
  AnchorDay, TargetDay: Integer;
  OldDate: TDateTime;
  SavedSelecting: Boolean;
  Found: Boolean;
begin
  if FSelectionMode <> mcsmRange then
    Exit;
  if FRangeSelecting then
    AnchorDay := Trunc(FRangeAnchor)
  else if FHasRange then
  begin
    if Trunc(FDate) = Trunc(FRangeEnd) then
      AnchorDay := Trunc(FRangeStart)
    else if Trunc(FDate) = Trunc(FRangeStart) then
      AnchorDay := Trunc(FRangeEnd)
    else
      AnchorDay := Trunc(FDate);
  end
  else
  begin
    if IsDateDisabled(FDate) then
      Exit;
    AnchorDay := Trunc(FDate);
  end;

  if IsDayDisabled(AnchorDay) then
    Exit;

  SavedSelecting := FRangeSelecting;
  FRangeAnchor := AnchorDay;
  FRangeSelecting := True;
  try
    Found := FindNavigationDay(Trunc(FDate), AStep, AWeekly, TargetDay);
  finally
    FRangeSelecting := SavedSelecting;
  end;
  if not Found or not IsDayValidForRangeEnd(TargetDay) then
    Exit;

  OldDate := FDate;
  FRangeStart := Min(AnchorDay, TargetDay);
  FRangeEnd := Max(AnchorDay, TargetDay);
  FHasRange := True;
  FRangeSelecting := False;
  FHasHoverDate := False;
  FDate := TargetDay;
  FDateStored := True;
  SyncDisplayMonth(FDate);
  Inc(FDateRevision);
  Invalidate;
  if [csLoading, csDesigning] * ComponentState = [] then
    NotifyDateChange(OldDate);
end;

procedure TModernCalendar.DrawCentered(const ARect: TRect; const AText: string);
var
  Style: TTextStyle;
begin
  if IsRectEmpty(ARect) then
    Exit;
  Style := Canvas.TextStyle;
  Style.Alignment := taCenter;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.Clipping := True;
  Style.Opaque := False;
  Canvas.TextRect(ARect, ARect.Left, ARect.Top, AText, Style);
end;

procedure TModernCalendar.Paint;
var
  R: TRect;
  PenWidth, Radius, HeadingBottom, SolidWidth, SavedDC: Integer;
  Background, StrokeColor, HeaderFill, BorderInk: TColor;
  Palette: TModernTheme;

  procedure DrawSurface(FillColor: TColor);
  begin
    DrawModernRoundedRect(Canvas, ClientRect, Radius, SolidWidth,
      FillColor, StrokeColor, clNone, GetCanvasScaleFactor);
  end;

begin
  if IsRectEmpty(ClientRect) then
    Exit;
  Palette    := CurrentTheme;
  Background := GetRGBColorResolvingParent;
  HeaderFill := FHeaderColor;
  BorderInk  := FBorder.Color;
  if Palette <> nil then
  begin
    Background := Palette.SurfaceColor;
    HeaderFill := Palette.HoverColor;
    BorderInk  := Palette.BorderColor;
  end;

  PenWidth := BorderWidth;
  Radius   := 0;
  if FRoundedCorners then
    Radius    := Min(Scale96ToFont(4), Min(ClientWidth, ClientHeight) div 2);
  SolidWidth  := 0;
  StrokeColor := clNone;
  if (PenWidth > 0) and (FBorder.Style = psSolid) then
  begin
    SolidWidth  := PenWidth;
    StrokeColor := BorderInk;
  end;
  if Radius > 0 then
    PaintModernSurface(Canvas, ClientRect, ModernParentSurfaceColor(Self));
  if (FView <> cvMonth) or (dsShowHeadings in FDisplaySettings) then
  begin
    HeadingBottom := HeaderRect(0).Bottom;
    SavedDC := SaveDC(Canvas.Handle);
    if SavedDC <> 0 then
    try
      ExcludeClipRect(Canvas.Handle, 0, 0, ClientWidth, HeadingBottom);
      DrawSurface(Background);
    finally
      RestoreDC(Canvas.Handle, SavedDC);
    end;
    SavedDC := SaveDC(Canvas.Handle);
    if SavedDC <> 0 then
    try
      IntersectClipRect(Canvas.Handle, 0, 0, ClientWidth, HeadingBottom);
      DrawSurface(HeaderFill);
    finally
      RestoreDC(Canvas.Handle, SavedDC);
    end
    else
      DrawSurface(Background);
  end
  else
    DrawSurface(Background);

  PaintContent;
  if (PenWidth > 0) and (FBorder.Style <> psSolid) then
  begin
    R := ClientRect;
    InflateRect(R, -(PenWidth div 2), -(PenWidth div 2));
    Canvas.Pen.Assign(FBorder);
    Canvas.Pen.Color   := BorderInk;
    Canvas.Pen.Width   := PenWidth;
    Canvas.Brush.Style := bsClear;
    DrawShape(R, 2 * Max(0, Radius - PenWidth div 2));
  end;
end;

procedure TModernCalendar.PaintContent;
var
  R, BandRect, CellRect: TRect;
  Row, Column, Start, Day, Today, MonthStart, MonthEnd: Integer;
  BandInsetV, PreviewEnd, VisStart, VisEnd: Integer;
  SurfaceFill, TextColor, MutedColor, TodayFill, DisabledTextColor, FocusInk: TColor;
  EndpointFill, EndpointInk, RangeFill, RangeInk: TColor;
  Palette: TModernTheme;
  ColWeekDay: TModernCalendarWeekDay;
  HasVisualRange, InRange, IsEndpoint, OutOfBounds, ExplicitDisabled, ExceedsMaxRange, DayDisabled, Adjacent: Boolean;
  DisplayedDate: TDateTime;

  function EffectiveTextColor(AColor: TColor): TColor;
  begin
    if (Palette = nil) and Enabled and (AColor <> clDefault) then
      Result := AColor
    else
      Result := TextColor;
  end;

begin
  Canvas.Font.Assign(Font);
  Palette     := CurrentTheme;
  SurfaceFill := GetRGBColorResolvingParent;
  TextColor   := Font.Color;
  MutedColor  := FAdjacentMonthTextColor;
  TodayFill   := FTodayColor;
  FocusInk    := FTodayColor;
  if Palette <> nil then
  begin
    SurfaceFill := Palette.SurfaceColor;
    TextColor   := Palette.TextColor;
    MutedColor  := Palette.MutedTextColor;
    TodayFill   := Palette.EffectiveAccentColor;
    FocusInk    := Palette.FocusColor;
  end;
  if (Palette = nil) and (FDisabledDateTextColor <> clDefault) then
    DisabledTextColor := FDisabledDateTextColor
  else
    DisabledTextColor := BlendCalendarColor(SurfaceFill, MutedColor, 48);

  if not Enabled then
  begin
    TextColor := clGrayText;
    if Palette <> nil then
      TextColor := MutedColor;
  end;

  if Palette <> nil then
  begin
    EndpointFill := Palette.EffectiveAccentColor;
    EndpointInk  := Palette.EffectiveOnAccentColor;
    RangeFill    := Palette.SelectionColor;
    RangeInk     := Palette.TextColor;
  end
  else
  begin
    EndpointFill := FSelectionColor;
    EndpointInk  := FSelectionTextColor;
    if FRangeColor <> clDefault then
    begin
      RangeFill := FRangeColor;
      RangeInk  := ModernContrastColor(RangeFill);
    end
    else
    begin
      RangeFill := BlendCalendarColor(SurfaceFill, FSelectionColor, 22);
      RangeInk  := TextColor;
    end;
  end;
  if FRangeSelecting then
    RangeFill := BlendCalendarColor(SurfaceFill, RangeFill, 72);

  Canvas.Font.Color := TextColor;
  if FView <> cvMonth then
  begin
    PaintPicker;
    Exit;
  end;

  DisplayedDate := DisplayedMonthStart;
  if dsShowHeadings in FDisplaySettings then
  begin
    Canvas.Font.Style := Font.Style + [fsBold];
    Canvas.Font.Color := EffectiveTextColor(FHeaderTextColor);
    if Enabled and not (dsNoMonthChange in FDisplaySettings) then
      DrawCentered(HeaderRect(0), FormatDateTime('mmmm yyyy', DisplayedDate) + ' ▾')
    else
      DrawCentered(HeaderRect(0), FormatDateTime('mmmm yyyy', DisplayedDate));
    Canvas.Font.Color := TextColor;
    if Enabled and not (dsNoMonthChange in FDisplaySettings) then
    begin
      if CanStepMonth(-1) then
        DrawNavigationChevron(-1);
      if CanStepMonth(1) then
        DrawNavigationChevron(1);
    end;
    Canvas.Font.Style := Font.Style;
  end;

  if dsShowDayNames in FDisplaySettings then
  begin
    for Column := 0 to 6 do
    begin
      ColWeekDay := TModernCalendarWeekDay((WeekStart - 1 + Column) mod 7);
      if ColWeekDay in FDisabledWeekDays then
        Canvas.Font.Color := DisabledTextColor
      else
        Canvas.Font.Color := EffectiveTextColor(FDayNamesTextColor);
      DrawCentered(GridRect(Column, -1),
        DefaultFormatSettings.ShortDayNames[Ord(ColWeekDay) + 1]);
    end;
  end;

  HasVisualRange := False;
  VisStart := 0;
  VisEnd := 0;
  if FSelectionMode = mcsmRange then
  begin
    if FRangeSelecting then
    begin
      if FHasHoverDate and IsDayValidForRangeEnd(Trunc(FHoverDate)) then
        PreviewEnd := Trunc(FHoverDate)
      else if IsDayValidForRangeEnd(Trunc(FDate)) and (Trunc(FDate) <> Trunc(FRangeAnchor)) then
        PreviewEnd := Trunc(FDate)
      else
        PreviewEnd := Trunc(FRangeAnchor);
      VisStart := Min(Trunc(FRangeAnchor), PreviewEnd);
      VisEnd := Max(Trunc(FRangeAnchor), PreviewEnd);
      HasVisualRange := True;
    end
    else if FHasRange then
    begin
      VisStart := Trunc(FRangeStart);
      VisEnd := Trunc(FRangeEnd);
      HasVisualRange := True;
    end;
  end;

  Start      := GridStart;
  Today      := Trunc(SysUtils.Date);
  MonthStart := Trunc(DisplayedDate);
  MonthEnd   := MonthStart + DaysInAMonth(FDisplayYear, FDisplayMonth) - 1;
  for Row := 0 to 5 do
  begin
    Day := Start + Row * 7;
    if (dsShowWeekNumbers in FDisplaySettings) and (Day <= LastCivilDay) then
    begin
      Canvas.Font.Color := EffectiveTextColor(FWeekNumbersTextColor);
      DrawCentered(GridRect(-1, Row), IntToStr(WeekOfTheYear(
        Min(LastCivilDay, Max(FirstCivilDay, Day + (5 - WeekStart + 7) mod 7)))));
    end;
    for Column := 0 to 6 do
    begin
      Day := Start + Row * 7 + Column;
      if (Day < FirstCivilDay) or (Day > LastCivilDay) then
        Continue;
      CellRect := GridRect(Column, Row);
      R := CellRect;
      OutOfBounds := ClampDate(Day) <> Day;
      ExplicitDisabled := IsWeekDayDisabled(Day) or IsInDisabledDates(Day);
      ExceedsMaxRange := (FSelectionMode = mcsmRange) and FRangeSelecting and
        (FMaxRangeDays > 0) and (Abs(Day - Trunc(FRangeAnchor)) + 1 > FMaxRangeDays);
      DayDisabled := OutOfBounds or ExplicitDisabled or ExceedsMaxRange;
      Adjacent := (Day < MonthStart) or (Day > MonthEnd);

      Canvas.Font.Style := Font.Style;
      Canvas.Font.Color := TextColor;
      if Adjacent then
        Canvas.Font.Color := MutedColor;

      if FSelectionMode = mcsmRange then
      begin
        InRange := HasVisualRange and (Day >= VisStart) and (Day <= VisEnd);
        IsEndpoint := InRange and ((Day = VisStart) or (Day = VisEnd));
        BandInsetV := Min(Scale96ToFont(2), (CellRect.Bottom - CellRect.Top) div 4);

        if InRange then
        begin
          if IsEndpoint then
          begin
            if VisStart < VisEnd then
            begin
              Canvas.Brush.Style := bsSolid;
              Canvas.Brush.Color := RangeFill;
              if (Day = VisStart) and (Column < 6) then
              begin
                BandRect := Rect((CellRect.Left + CellRect.Right) div 2,
                  CellRect.Top + BandInsetV, CellRect.Right, CellRect.Bottom - BandInsetV);
                Canvas.FillRect(BandRect);
              end
              else if (Day = VisEnd) and (Column > 0) then
              begin
                BandRect := Rect(CellRect.Left, CellRect.Top + BandInsetV,
                  (CellRect.Left + CellRect.Right) div 2, CellRect.Bottom - BandInsetV);
                Canvas.FillRect(BandRect);
              end;
            end;
            DrawSelectionBox(R, 2, EndpointFill, EndpointInk);
          end
          else
          begin
            BandRect := Rect(CellRect.Left, CellRect.Top + BandInsetV,
              CellRect.Right, CellRect.Bottom - BandInsetV);
            Canvas.Brush.Style := bsSolid;
            Canvas.Brush.Color := RangeFill;
            Canvas.FillRect(BandRect);
            if not Adjacent then
              Canvas.Font.Color := RangeInk;
            if (Day = Today) and (TodayFill <> clNone) then
            begin
              Canvas.Brush.Color := TodayFill;
              Canvas.FrameRect(BandRect);
            end;
          end;
        end
        else
        begin
          if (Day = Today) and (TodayFill <> clNone) then
          begin
            Canvas.Brush.Color := TodayFill;
            Canvas.FrameRect(R);
          end;
          if Focused and (Day = Trunc(FDate)) and (not DayDisabled) and (FocusInk <> clNone) then
          begin
            BandRect := CellRect;
            InflateRect(BandRect, -Scale96ToFont(1), -Scale96ToFont(1));
            Canvas.Brush.Color := FocusInk;
            Canvas.FrameRect(BandRect);
          end;
        end;
      end
      else
      begin
        if (Day = Trunc(FDate)) and (not DayDisabled) then
          DrawSelection(R, 2)
        else if (Day = Today) and (TodayFill <> clNone) then
        begin
          Canvas.Brush.Color := TodayFill;
          Canvas.FrameRect(R);
        end;
      end;

      if DayDisabled then
      begin
        if OutOfBounds and not ExplicitDisabled and not ExceedsMaxRange then
        begin
          Canvas.Font.Color := clGrayText;
          if Palette <> nil then
            Canvas.Font.Color := MutedColor;
        end
        else
          Canvas.Font.Color := DisabledTextColor;
        if ExplicitDisabled then
          Canvas.Font.Style := Font.Style + [fsStrikeOut];
      end;
      DrawCentered(R, IntToStr(DayOfTheMonth(Day)));
      Canvas.Font.Style := Font.Style;
    end;
  end;
end;

procedure TModernCalendar.DoEnter;
begin
  inherited DoEnter;
  if FSelectionMode = mcsmRange then
    Invalidate;
end;

procedure TModernCalendar.DoExit;
begin
  inherited DoExit;
  if FSelectionMode = mcsmRange then
    Invalidate;
end;

procedure TModernCalendar.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS or DLGC_WANTCHARS;
  if (Message.CharCode = VK_RETURN) or
    (((FView <> cvMonth) or FRangeSelecting) and (Message.CharCode = VK_ESCAPE)) then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

procedure TModernCalendar.KeyDown(var Key: Word; Shift: TShiftState);
var
  Target: Integer;
  Found: Boolean;
begin
  inherited KeyDown(Key, Shift);
  if not Enabled then
    Exit;
  if FView <> cvMonth then
  begin
    if Shift = [] then
      PickerKey(Key);
    Exit;
  end;
  if (Shift = [ssShift]) and (FSelectionMode = mcsmRange) then
  begin
    case Key of
      VK_LEFT:
        ExtendRangeByKey(-1, False);
      VK_RIGHT:
        ExtendRangeByKey(1, False);
      VK_UP:
        ExtendRangeByKey(-7, True);
      VK_DOWN:
        ExtendRangeByKey(7, True);
      else
        Exit;
    end;
    Key := 0;
    Exit;
  end;
  if Shift <> [] then
    Exit;

  Found := False;
  Target := Trunc(FDate);
  case Key of
    VK_LEFT:
      Found := FindNavigationDay(Trunc(FDate), -1, False, Target);
    VK_RIGHT:
      Found := FindNavigationDay(Trunc(FDate), 1, False, Target);
    VK_UP:
      Found := FindNavigationDay(Trunc(FDate), -7, True, Target);
    VK_DOWN:
      Found := FindNavigationDay(Trunc(FDate), 7, True, Target);
    VK_PRIOR:
    begin
      Key := 0;
      NavigateMonth(-1);
      Exit;
    end;
    VK_NEXT:
    begin
      Key := 0;
      NavigateMonth(1);
      Exit;
    end;
    VK_F4:
    begin
      Key := 0;
      SelectMonthYear;
      Exit;
    end;
    VK_ESCAPE:
    begin
      if (FSelectionMode = mcsmRange) and FRangeSelecting then
      begin
        Key := 0;
        CancelRangeSelection;
      end;
      Exit;
    end;
    VK_RETURN, VK_SPACE:
    begin
      Key := 0;
      if FSelectionMode = mcsmRange then
        SelectRangeDate(FDate)
      else
        ChooseDate(FDate, True);
      Exit;
    end;
    else
      Exit;
  end;
  Key := 0;
  if Found and (Target <> Trunc(FDate)) then
  begin
    FHasHoverDate := False;
    ChooseDate(Target, False);
  end;
end;

procedure TModernCalendar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  HitDate: TDateTime;
  Target, I: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button <> mbLeft) or not Enabled or (csDesigning in ComponentState) then
    Exit;
  if CanFocus then
    SetFocus;
  if FView <> cvMonth then
  begin
    for I := -1 to 1 do
      if PtInRect(HeaderRect(I), Point(X, Y)) then
      begin
        PickerHeader(I);
        Exit;
      end;
    for I := 0 to 11 do
      if PtInRect(PickerRect(I), Point(X, Y)) then
      begin
        if FView = cvYear then
        begin
          if not MonthAvailable(FPickerYear, I + 1) then
            Exit;
          FPickerMonth := I + 1;
        end
        else
        begin
          Target := FPickerYear div 10 * 10 - 1 + I;
          if not YearAvailable(Target) then
            Exit;
          FPickerYear := Target;
        end;
        AcceptPicker;
        Exit;
      end;
    Exit;
  end;
  if DateAt(X, Y, HitDate) then
  begin
    if FSelectionMode = mcsmRange then
      SelectRangeDate(HitDate)
    else
      ChooseDate(HitDate, True);
    Exit;
  end;
  if dsNoMonthChange in FDisplaySettings then
    Exit;
  if PtInRect(HeaderRect(-1), Point(X, Y)) then
    NavigateMonth(-1)
  else if PtInRect(HeaderRect(1), Point(X, Y)) then
    NavigateMonth(1)
  else if PtInRect(HeaderRect(0), Point(X, Y)) then
    SelectMonthYear;
end;

procedure TModernCalendar.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  HitDate: TDateTime;
begin
  inherited MouseMove(Shift, X, Y);
  if (FSelectionMode <> mcsmRange) or not FRangeSelecting or (FView <> cvMonth) or
    not Enabled or (csDesigning in ComponentState) then
    Exit;
  if DateAt(X, Y, HitDate) then
  begin
    if (not FHasHoverDate) or (FHoverDate <> HitDate) then
    begin
      FHasHoverDate := True;
      FHoverDate := HitDate;
      Invalidate;
    end;
  end
  else if FHasHoverDate then
  begin
    FHasHoverDate := False;
    Invalidate;
  end;
end;

procedure TModernCalendar.MouseLeave;
begin
  inherited MouseLeave;
  if FHasHoverDate then
  begin
    FHasHoverDate := False;
    Invalidate;
  end;
end;

end.
