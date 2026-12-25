unit ModernCalendarHeatmap;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Types, Calendar, LCLType, LMessages,
  Forms, ModernThemeManager;

type
  TModernCalendarHeatmapOrientation = (mchoHorizontal, mchoVertical);
  TModernCalendarHeatmapColorScheme = (mchcGreen, mchcBlue, mchcOrange,
    mchcPurple, mchcRed, mchcAccent);
  TModernCalendarHeatmapScaleMode = (mchsDiscrete, mchsContinuous);
  TModernCalendarHeatmapWeekdayLabels = (mchwNone, mchwAlternate, mchwAll);

  TModernCalendarHeatmapDayEvent = procedure(Sender: TObject;
    ADate: TDateTime; AValue: Double) of object;
  TModernCalendarHeatmapDayHintEvent = procedure(Sender: TObject;
    ADate: TDateTime; AValue: Double; var HintText: string) of object;
  TModernCalendarHeatmapDayColorEvent = procedure(Sender: TObject;
    ADate: TDateTime; AValue: Double; ALevel: Integer;
    var CellColor: TColor) of object;

  TModernCalendarHeatmapEntry = record
    DayKey: Integer;
    Value: Double;
    Hint: string;
  end;

  TModernCalendarHeatmap = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FEntries: array of TModernCalendarHeatmapEntry;
    FEntryCount: Integer;
    FMinDate: TDateTime;
    FMaxDate: TDateTime;
    FFirstDayOfWeek: TCalDayOfWeek;
    FOrientation: TModernCalendarHeatmapOrientation;
    FReverseWeeks: Boolean;
    FReverseDays: Boolean;
    FCellSize: Integer;
    FCellSpacing: Integer;
    FCornerRadius: Integer;
    FPadding: Integer;
    FShowMonthLabels: Boolean;
    FWeekdayLabels: TModernCalendarHeatmapWeekdayLabels;
    FShowLegend: Boolean;
    FLessCaption: string;
    FMoreCaption: string;
    FShowCellHints: Boolean;
    FFitToBounds: Boolean;
    FShowBorder: Boolean;
    FRoundedCorners: Boolean;
    FBorderCornerRadius: Integer;
    FShowFocusBorder: Boolean;
    FMaxValue: Double;
    FScaleMode: TModernCalendarHeatmapScaleMode;
    FColorScheme: TModernCalendarHeatmapColorScheme;
    FEmptyColor: TColor;
    FLevel1Color: TColor;
    FLevel2Color: TColor;
    FLevel3Color: TColor;
    FLevel4Color: TColor;
    FBorderColor: TColor;
    FCellBorderColor: TColor;
    FHoverBorderColor: TColor;
    FSelectionBorderColor: TColor;
    FDisplayFormat: string;
    FDateFormat: string;
    FHotDay: Integer;
    FHasHotDay: Boolean;
    FPressedDay: Integer;
    FHasPressedDay: Boolean;
    FSelectedDay: Integer;
    FHasSelectedDay: Boolean;
    FUpdateCount: Integer;
    FMetricsPending: Boolean;
    FPaintPending: Boolean;
    FOnDayClick: TModernCalendarHeatmapDayEvent;
    FOnDayHint: TModernCalendarHeatmapDayHintEvent;
    FOnGetCellColor: TModernCalendarHeatmapDayColorEvent;
    FOnSelectionChange: TNotifyEvent;

    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    function StoreMinDate: Boolean;
    function StoreMaxDate: Boolean;
    function StoreMaxValue: Boolean;
    function StoreLessCaption: Boolean;
    function StoreMoreCaption: Boolean;
    procedure SetMinDate(AValue: TDateTime);
    procedure SetMaxDate(AValue: TDateTime);
    procedure SetFirstDayOfWeek(AValue: TCalDayOfWeek);
    procedure SetOrientation(AValue: TModernCalendarHeatmapOrientation);
    procedure SetReverseWeeks(AValue: Boolean);
    procedure SetReverseDays(AValue: Boolean);
    procedure SetCellSize(AValue: Integer);
    procedure SetCellSpacing(AValue: Integer);
    procedure SetCornerRadius(AValue: Integer);
    procedure SetPadding(AValue: Integer);
    procedure SetShowMonthLabels(AValue: Boolean);
    procedure SetWeekdayLabels(AValue: TModernCalendarHeatmapWeekdayLabels);
    procedure SetShowLegend(AValue: Boolean);
    procedure SetLessCaption(const AValue: string);
    procedure SetMoreCaption(const AValue: string);
    procedure SetShowCellHints(AValue: Boolean);
    procedure SetFitToBounds(AValue: Boolean);
    procedure SetShowBorder(AValue: Boolean);
    procedure SetRoundedCorners(AValue: Boolean);
    procedure SetBorderCornerRadius(AValue: Integer);
    procedure SetShowFocusBorder(AValue: Boolean);
    procedure SetMaxValue(AValue: Double);
    procedure SetScaleMode(AValue: TModernCalendarHeatmapScaleMode);
    procedure SetColorScheme(AValue: TModernCalendarHeatmapColorScheme);
    procedure SetEmptyColor(AValue: TColor);
    procedure SetLevel1Color(AValue: TColor);
    procedure SetLevel2Color(AValue: TColor);
    procedure SetLevel3Color(AValue: TColor);
    procedure SetLevel4Color(AValue: TColor);
    procedure SetBorderColor(AValue: TColor);
    procedure SetCellBorderColor(AValue: TColor);
    procedure SetHoverBorderColor(AValue: TColor);
    procedure SetSelectionBorderColor(AValue: TColor);
    procedure SetDisplayFormat(const AValue: string);
    procedure SetDateFormat(const AValue: string);

    function GetEffectiveMinDate: TDateTime;
    function GetEffectiveMaxDate: TDateTime;
    function GetDayCount: Integer;
    function GetWeekCount: Integer;
    function GetHotDate: TDateTime;
    function GetSelectedDate: TDateTime;
    procedure SetSelectedDate(AValue: TDateTime);
    function GetValueProp(ADate: TDateTime): Double;
    procedure SetValueProp(ADate: TDateTime; AValue: Double);
    function GetHintProp(ADate: TDateTime): string;
    procedure SetHintProp(ADate: TDateTime; const AValue: string);
    function GetMaxDataValue: Double;
    function GetTotalDataValue: Double;

    function FindEntry(ADayKey: Integer; out AInsertPos: Integer): Integer;
    procedure GetEffectiveRange(out AMinDay, AMaxDay: Integer);
    function FirstDowNumber: Integer;
    function DayOfWeekIndex(ADayKey: Integer): Integer;
    function EffectiveMaxScale: Double;
    function EffectiveSurfaceColor: TColor;
    function EffectiveBorderColor(APalette: TModernTheme): TColor;
    function EffectiveHoverBorderColor(APalette: TModernTheme): TColor;
    function EffectiveSelectionBorderColor(APalette: TModernTheme): TColor;
    function EffectiveTextColor(APalette: TModernTheme): TColor;
    function ScaleLogical(AValue: Integer): Integer;
    function FormatValue(AValue: Double): string;
    function FormatDateLabel(ADate: TDateTime): string;
    procedure MetricsChanged;
    procedure AppearanceChanged;
    procedure SetHotDay(AHasDay: Boolean; ADayKey: Integer);
    procedure SelectDayInternal(AHasDay: Boolean; ADayKey: Integer; Notify: Boolean);
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
    procedure CMParentColorChanged(var Message: TLMessage); message CM_PARENTCOLORCHANGED;
    procedure CMHintShow(var Message: TCMHintShow); message CM_HINTSHOW;
  protected
    class function GetControlClassDefaultSize: TSize; override;
    function EffectiveCanvasScale: Double; virtual;
    function IsFocusedForPaint: Boolean; virtual;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure SetColor(Value: TColor); override;
    procedure Loaded; override;
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure EnabledChanged; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure BeginUpdate;
    procedure EndUpdate;
    procedure SetYear(AYear: Integer);
    procedure SetDateRange(AMinDate, AMaxDate: TDateTime);
    procedure ResetDateRange;
    procedure SetValue(ADate: TDateTime; AValue: Double; const AHint: string = '');
    procedure AddValue(ADate: TDateTime; ADelta: Double = 1.0);
    function GetValue(ADate: TDateTime): Double;
    function HasValue(ADate: TDateTime): Boolean;
    procedure RemoveValue(ADate: TDateTime);
    procedure ClearValues;
    procedure SetLevelColors(AEmpty, ALevel1, ALevel2, ALevel3, ALevel4: TColor);
    procedure ResetColors;
    function DateAt(X, Y: Integer; out ADate: TDateTime): Boolean;
    function DateRect(ADate: TDateTime): TRect;
    function ValueLevel(AValue: Double): Integer;
    function EffectiveLevelColor(ALevel: Integer): TColor;
    function EffectiveDayColor(ADate: TDateTime): TColor;
    function DayHintText(ADate: TDateTime): string;

    property EffectiveMinDate: TDateTime read GetEffectiveMinDate;
    property EffectiveMaxDate: TDateTime read GetEffectiveMaxDate;
    property DayCount: Integer read GetDayCount;
    property WeekCount: Integer read GetWeekCount;
    property DataCount: Integer read FEntryCount;
    property MaxDataValue: Double read GetMaxDataValue;
    property TotalDataValue: Double read GetTotalDataValue;
    property HotDate: TDateTime read GetHotDate;
    property SelectedDate: TDateTime read GetSelectedDate write SetSelectedDate;
    property Values[ADate: TDateTime]: Double read GetValueProp write SetValueProp; default;
    property Hints[ADate: TDateTime]: string read GetHintProp write SetHintProp;
  published
    property Align;
    property Anchors;
    property AutoSize default False;
    property BiDiMode;
    property BorderSpacing;
    property Color default clDefault;
    property Constraints;
    property Enabled;
    property Font;
    property Hint;
    property ParentBiDiMode;
    property ParentColor default True;
    property ParentFont;
    property ParentShowHint default False;
    property PopupMenu;
    property ShowHint default True;
    property TabOrder;
    property TabStop default True;
    property Visible;

    property MinDate: TDateTime read FMinDate write SetMinDate stored StoreMinDate;
    property MaxDate: TDateTime read FMaxDate write SetMaxDate stored StoreMaxDate;
    property FirstDayOfWeek: TCalDayOfWeek read FFirstDayOfWeek write SetFirstDayOfWeek default dowSunday;
    property Orientation: TModernCalendarHeatmapOrientation read FOrientation
      write SetOrientation default mchoHorizontal;
    property ReverseWeeks: Boolean read FReverseWeeks write SetReverseWeeks default False;
    property ReverseDays: Boolean read FReverseDays write SetReverseDays default False;
    property CellSize: Integer read FCellSize write SetCellSize default 12;
    property CellSpacing: Integer read FCellSpacing write SetCellSpacing default 3;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 2;
    property Padding: Integer read FPadding write SetPadding default 8;
    property ShowMonthLabels: Boolean read FShowMonthLabels write SetShowMonthLabels default True;
    property WeekdayLabels: TModernCalendarHeatmapWeekdayLabels read FWeekdayLabels
      write SetWeekdayLabels default mchwAlternate;
    property ShowLegend: Boolean read FShowLegend write SetShowLegend default True;
    property LessCaption: string read FLessCaption write SetLessCaption stored StoreLessCaption;
    property MoreCaption: string read FMoreCaption write SetMoreCaption stored StoreMoreCaption;
    property ShowCellHints: Boolean read FShowCellHints write SetShowCellHints default True;
    property FitToBounds: Boolean read FFitToBounds write SetFitToBounds default False;
    property ShowBorder: Boolean read FShowBorder write SetShowBorder default False;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property BorderCornerRadius: Integer read FBorderCornerRadius
      write SetBorderCornerRadius default 6;
    property ShowFocusBorder: Boolean read FShowFocusBorder write SetShowFocusBorder default True;
    property MaxValue: Double read FMaxValue write SetMaxValue stored StoreMaxValue;
    property ScaleMode: TModernCalendarHeatmapScaleMode read FScaleMode
      write SetScaleMode default mchsDiscrete;
    property ColorScheme: TModernCalendarHeatmapColorScheme read FColorScheme
      write SetColorScheme default mchcGreen;
    property EmptyColor: TColor read FEmptyColor write SetEmptyColor default clDefault;
    property Level1Color: TColor read FLevel1Color write SetLevel1Color default clDefault;
    property Level2Color: TColor read FLevel2Color write SetLevel2Color default clDefault;
    property Level3Color: TColor read FLevel3Color write SetLevel3Color default clDefault;
    property Level4Color: TColor read FLevel4Color write SetLevel4Color default clDefault;
    property BorderColor: TColor read FBorderColor write SetBorderColor default clDefault;
    property CellBorderColor: TColor read FCellBorderColor write SetCellBorderColor default clNone;
    property HoverBorderColor: TColor read FHoverBorderColor write SetHoverBorderColor default clDefault;
    property SelectionBorderColor: TColor read FSelectionBorderColor
      write SetSelectionBorderColor default clDefault;
    property DisplayFormat: string read FDisplayFormat write SetDisplayFormat;
    property DateFormat: string read FDateFormat write SetDateFormat;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;

    property OnDayClick: TModernCalendarHeatmapDayEvent read FOnDayClick write FOnDayClick;
    property OnDayHint: TModernCalendarHeatmapDayHintEvent read FOnDayHint write FOnDayHint;
    property OnGetCellColor: TModernCalendarHeatmapDayColorEvent read FOnGetCellColor
      write FOnGetCellColor;
    property OnSelectionChange: TNotifyEvent read FOnSelectionChange write FOnSelectionChange;
    property OnClick;
    property OnDblClick;
    property OnContextPopup;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyUp;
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
  end;

implementation

uses
  DateUtils, Math, LCLIntf, LazUTF8, FPImage, GraphType, IntfGraphics, ModernButton;

const
  FirstCivilDay = -693593; // 0001-01-01
  LastCivilDay  = 2958465; // 9999-12-31
  DefaultCellSize = 12;
  DefaultCellSpacing = 3;
  DefaultCornerRadius = 2;
  DefaultPadding = 8;
  DefaultBorderCornerRadius = 6;
  DefaultLessCaption = 'Less';
  DefaultMoreCaption = 'More';
  SamplesPerAxis = 4;
  SampleCount = SamplesPerAxis * SamplesPerAxis;

  // Palette ramps in TColor ($BBGGRR) byte order: [Scheme, Level 1..4]
  LightSchemeColors: array[TModernCalendarHeatmapColorScheme, 1..4] of TColor = (
    ($A8E99B, $63C440, $4EA130, $396E21), // Green (GitHub Light)
    ($FFE3B6, $FFAE54, $DA6909, $69300A), // Blue
    ($B3E1FF, $66B5FF, $1F7CE8, $0E479E), // Orange
    ($FCD4E8, $F79CC8, $DF5082, $93274F), // Purple
    ($D5D1FF, $8E81FF, $3B34DC, $24188B), // Red
    ($A8E99B, $63C440, $4EA130, $396E21)  // Accent (computed dynamically)
  );

  DarkSchemeColors: array[TModernCalendarHeatmapColorScheme, 1..4] of TColor = (
    ($29440E, $326D00, $41A626, $53D339), // Green (GitHub Dark)
    ($5A3012, $9A571A, $ED8A2F, $FFBA66), // Blue
    ($123059, $195499, $2A82E0, $5EB4FF), // Orange
    ($5A243C, $9C3F67, $ED6EA1, $FFA3C9), // Purple
    ($241E5C, $3B329E, $584FE8, $8880FF), // Red
    ($29440E, $326D00, $41A626, $53D339)  // Accent (computed dynamically)
  );

type
  TCalendarMonthLabel = record
    WeekIdx: Integer;
    VisualWeekIdx: Integer;
    Month: Word;
    IsPartialEdge: Boolean;
    Text: string;
    Rect: TRect;
  end;

  TCalendarWeekdayLabel = record
    DayIdx: Integer;
    VisualDayIdx: Integer;
    Dow: Integer;
    Text: string;
    Rect: TRect;
  end;

  TCalendarHeatmapLayout = record
    MinDay: Integer;
    MaxDay: Integer;
    GridOriginDay: Integer;
    WeekCount: Integer;
    BorderW: Integer;
    Pad: Integer;
    CellSize: Integer;
    CellSpacing: Integer;
    CornerRadius: Integer;
    GridLeft: Integer;
    GridTop: Integer;
    GridWidth: Integer;
    GridHeight: Integer;
    ContentWidth: Integer;
    ContentHeight: Integer;
    LegendLeft: Integer;
    LegendTop: Integer;
    LegendWidth: Integer;
    LegendHeight: Integer;
    SwatchSize: Integer;
    LessRect: TRect;
    MoreRect: TRect;
    SwatchRects: array[0..4] of TRect;
    MonthLabels: array of TCalendarMonthLabel;
    WeekdayLabels: array of TCalendarWeekdayLabel;
  end;

  TRoundedTileEntry = record
    W, H, Radius, StrokeW: Integer;
    FillColor, StrokeColor: TColor;
    Bitmap: TBitmap;
  end;

  TRoundedTileCache = record
    Entries: array of TRoundedTileEntry;
    Count: Integer;
  end;

function SanitizeNonNegative(AValue: Double): Double;
begin
  if IsNan(AValue) or IsInfinite(AValue) or (AValue < 0.0) then
    Result := 0.0
  else
    Result := AValue;
end;

function SanitizeCivilDate(AValue: TDateTime): TDateTime;
begin
  if IsNan(AValue) or IsInfinite(AValue) then
    Exit(0);
  if AValue = 0 then
    Exit(0);
  if (AValue <= FirstCivilDay - 1) or (AValue >= LastCivilDay + 1) then
    raise Calendar.EInvalidDate.Create('Date outside the supported calendar range');
  Result := Trunc(AValue);
end;

function BlendColors(AColorA, AColorB: TColor; APctB: Integer): TColor;
var
  A, B: TColor;
  PctA: Integer;
begin
  APctB := EnsureRange(APctB, 0, 100);
  PctA := 100 - APctB;
  A := ColorToRGB(AColorA);
  B := ColorToRGB(AColorB);
  Result := RGBToColor(
    (Red(A) * PctA + Red(B) * APctB + 50) div 100,
    (Green(A) * PctA + Green(B) * APctB + 50) div 100,
    (Blue(A) * PctA + Blue(B) * APctB + 50) div 100
  );
end;

function LerpColors(AColorA, AColorB: TColor; AT: Double): TColor;
var
  A, B: TColor;
begin
  AT := EnsureRange(AT, 0.0, 1.0);
  A := ColorToRGB(AColorA);
  B := ColorToRGB(AColorB);
  Result := RGBToColor(
    EnsureRange(Round(Red(A) + (Red(B) - Red(A)) * AT), 0, 255),
    EnsureRange(Round(Green(A) + (Green(B) - Green(A)) * AT), 0, 255),
    EnsureRange(Round(Blue(A) + (Blue(B) - Blue(A)) * AT), 0, 255)
  );
end;

function CreateHeatmapTileImage(AWidth, AHeight: Integer): TLazIntfImage;
var
  Description: TRawImageDescription;
begin
  {$IFDEF LCLCocoa}
  Description.Init_BPP32_R8G8B8A8_BIO_TTB(AWidth, AHeight);
  {$ELSE}
  Description.Init_BPP32_B8G8R8A8_BIO_TTB(AWidth, AHeight);
  {$ENDIF}
  Result := TLazIntfImage.Create(0, 0);
  try
    Result.DataDescription := Description;
  except
    Result.Free;
    raise;
  end;
end;

function RenderRoundedTileBitmap(W, H, Radius, StrokeW: Integer;
  FillColor, StrokeColor, BackdropColor: TColor; CanvasScale: Double): TBitmap;
var
  PixW, PixH, X, Y, SX, SY, Coverage: Integer;
  StepX, StepY, FX, FY, Rad, InRad, StrokeF, DX, DY, R2, InR2: Double;
  OutInside, InInside, TransparentBackdrop: Boolean;
  FillFP, StrokeFP, BackFP, SampleFP, Pixel: TFPColor;
  SumR, SumG, SumB: Int64;
  Image: TLazIntfImage;
begin
  PixW := Math.Max(W, Round(W * CanvasScale));
  PixH := Math.Max(H, Round(H * CanvasScale));
  StepX := W / PixW;
  StepY := H / PixH;

  Rad := Math.Min(Double(Math.Max(0, Radius)), Math.Min(W, H) * 0.5);
  if StrokeColor = clNone then
    StrokeW := 0;
  StrokeF := Math.Min(Double(Math.Max(0, StrokeW)), Math.Min(W, H) * 0.5);
  InRad := Math.Max(0.0, Rad - StrokeF);
  R2 := Rad * Rad;
  InR2 := InRad * InRad;

  FillFP := TColorToFPColor(ColorToRGB(FillColor));
  if StrokeW > 0 then
    StrokeFP := TColorToFPColor(ColorToRGB(StrokeColor))
  else
    StrokeFP := FillFP;
  TransparentBackdrop := BackdropColor = clNone;
  if not TransparentBackdrop then
    BackFP := TColorToFPColor(ColorToRGB(BackdropColor))
  else
    BackFP := colTransparent;

  Image := CreateHeatmapTileImage(PixW, PixH);
  try
    for Y := 0 to PixH - 1 do
      for X := 0 to PixW - 1 do
      begin
        SumR := 0;
        SumG := 0;
        SumB := 0;
        Coverage := 0;
        for SY := 0 to SamplesPerAxis - 1 do
        begin
          FY := (Y + (SY + 0.5) / SamplesPerAxis) * StepY;
          for SX := 0 to SamplesPerAxis - 1 do
          begin
            FX := (X + (SX + 0.5) / SamplesPerAxis) * StepX;
            DX := 0.0;
            DY := 0.0;
            if FX < Rad then
              DX := Rad - FX
            else if FX > W - Rad then
              DX := FX - (W - Rad);
            if FY < Rad then
              DY := Rad - FY
            else if FY > H - Rad then
              DY := FY - (H - Rad);
            OutInside := (DX * DX + DY * DY) <= R2;

            if not OutInside then
            begin
              if TransparentBackdrop then
                Continue;
              SampleFP := BackFP;
            end
            else if StrokeF <= 0.0 then
              SampleFP := FillFP
            else
            begin
              if (FX < StrokeF) or (FX > W - StrokeF) or
                 (FY < StrokeF) or (FY > H - StrokeF) then
                InInside := False
              else
              begin
                DX := 0.0;
                DY := 0.0;
                if FX < StrokeF + InRad then
                  DX := (StrokeF + InRad) - FX
                else if FX > W - StrokeF - InRad then
                  DX := FX - (W - StrokeF - InRad);
                if FY < StrokeF + InRad then
                  DY := (StrokeF + InRad) - FY
                else if FY > H - StrokeF - InRad then
                  DY := FY - (H - StrokeF - InRad);
                InInside := (DX * DX + DY * DY) <= InR2;
              end;
              if InInside then
                SampleFP := FillFP
              else
                SampleFP := StrokeFP;
            end;
            Inc(SumR, SampleFP.Red);
            Inc(SumG, SampleFP.Green);
            Inc(SumB, SampleFP.Blue);
            Inc(Coverage);
          end;
        end;
        if TransparentBackdrop then
        begin
          if Coverage = 0 then
            Pixel := colTransparent
          else
          begin
            Pixel.Red := (SumR + Coverage div 2) div Coverage;
            Pixel.Green := (SumG + Coverage div 2) div Coverage;
            Pixel.Blue := (SumB + Coverage div 2) div Coverage;
            Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
          end;
        end
        else
        begin
          Pixel.Red := (SumR + SampleCount div 2) div SampleCount;
          Pixel.Green := (SumG + SampleCount div 2) div SampleCount;
          Pixel.Blue := (SumB + SampleCount div 2) div SampleCount;
          Pixel.Alpha := High(Word);
        end;
        Image.Colors[X, Y] := Pixel;
      end;

    Result := TBitmap.Create;
    try
      Result.LoadFromIntfImage(Image);
    except
      Result.Free;
      raise;
    end;
  finally
    Image.Free;
  end;
end;

procedure TileCacheInit(out ACache: TRoundedTileCache);
begin
  ACache.Entries := nil;
  ACache.Count := 0;
end;

procedure TileCacheFree(var ACache: TRoundedTileCache);
var
  I: Integer;
begin
  for I := 0 to ACache.Count - 1 do
    ACache.Entries[I].Bitmap.Free;
  ACache.Entries := nil;
  ACache.Count := 0;
end;

procedure TileCacheDraw(var ACache: TRoundedTileCache; ACanvas: TCanvas;
  const ARect: TRect; Radius, StrokeW: Integer;
  FillColor, StrokeColor, BackdropColor: TColor; CanvasScale: Double);
var
  W, H, I: Integer;
  Bmp: TBitmap;
begin
  W := ARect.Right - ARect.Left;
  H := ARect.Bottom - ARect.Top;
  if (W <= 0) or (H <= 0) then
    Exit;

  if StrokeColor = clNone then
    StrokeW := 0;

  if (Radius <= 0) and (StrokeW <= 0) then
  begin
    ACanvas.Brush.Style := bsSolid;
    ACanvas.Brush.Color := FillColor;
    ACanvas.FillRect(ARect);
    Exit;
  end;

  FillColor := ColorToRGB(FillColor);
  if StrokeColor <> clNone then
    StrokeColor := ColorToRGB(StrokeColor);

  Bmp := nil;
  for I := 0 to ACache.Count - 1 do
    if (ACache.Entries[I].W = W) and (ACache.Entries[I].H = H) and
       (ACache.Entries[I].Radius = Radius) and (ACache.Entries[I].StrokeW = StrokeW) and
       (ACache.Entries[I].FillColor = FillColor) and
       (ACache.Entries[I].StrokeColor = StrokeColor) then
    begin
      Bmp := ACache.Entries[I].Bitmap;
      Break;
    end;

  if Bmp = nil then
  begin
    Bmp := RenderRoundedTileBitmap(W, H, Radius, StrokeW, FillColor, StrokeColor,
      BackdropColor, CanvasScale);
    if ACache.Count = Length(ACache.Entries) then
      SetLength(ACache.Entries, Math.Max(8, Length(ACache.Entries) * 2));
    ACache.Entries[ACache.Count].W := W;
    ACache.Entries[ACache.Count].H := H;
    ACache.Entries[ACache.Count].Radius := Radius;
    ACache.Entries[ACache.Count].StrokeW := StrokeW;
    ACache.Entries[ACache.Count].FillColor := FillColor;
    ACache.Entries[ACache.Count].StrokeColor := StrokeColor;
    ACache.Entries[ACache.Count].Bitmap := Bmp;
    Inc(ACache.Count);
  end;

  if (Bmp.Width = W) and (Bmp.Height = H) then
    ACanvas.Draw(ARect.Left, ARect.Top, Bmp)
  else
    ACanvas.StretchDraw(ARect, Bmp);
end;

procedure ComputeCalendarLayout(Control: TModernCalendarHeatmap; ACanvas: TCanvas;
  AWidth, AHeight: Integer; ForPreferred: Boolean; out Layout: TCalendarHeatmapLayout);
var
  RTL, Horizontal: Boolean;
  TextH, LabelGap, LegendGap, SwatchGap, MinLabelGap: Integer;
  WeekdayAxisSize, MonthAxisSize, LegendRowH: Integer;
  InnerW, InnerH, AvailW, AvailH, Cols, Rows: Integer;
  Pitch, I, W, DayIdx, Dow, VisDay, VisWeek: Integer;
  WStart, WEnd, LeadOffset, TotalSlots: Integer;
  Y1, M1, D1, Y2, M2, D2: Word;
  NameText, LessText, MoreText: string;
  TextSz: TSize;
  MaxWeekdayW, MaxMonthW, LessW, MoreW, LegendTotalW, SwatchesW: Integer;
  CandCount, OutCount, K, BestPos, LastEnd, PosCoord, LabelLen: Integer;
  UseSingleCharWeekday: Boolean;
  Candidates: array of TCalendarMonthLabel;
  TmpMonth: TCalendarMonthLabel;
  CurX, SwatchTop, TextTop: Integer;

  function MeasureText(const S: string): TSize;
  begin
    if ACanvas <> nil then
      Result := ACanvas.TextExtent(S)
    else
      Result := Size(UTF8Length(S) * Math.Max(5, Control.ScaleLogical(6)),
        Math.Max(10, Control.ScaleLogical(13)));
  end;

  function ShowWeekdayRow(ADayIdx: Integer): Boolean;
  begin
    case Control.WeekdayLabels of
      mchwNone: Result := False;
      mchwAll: Result := True;
      mchwAlternate: Result := (ADayIdx mod 2) = 1;
    end;
  end;

  function VisualWeekOf(AWeekIdx: Integer): Integer;
  begin
    if Control.ReverseWeeks then
      Result := Layout.WeekCount - 1 - AWeekIdx
    else
      Result := AWeekIdx;
    if Horizontal and RTL then
      Result := Layout.WeekCount - 1 - Result;
  end;

  function VisualDayOf(ADayIdx: Integer): Integer;
  begin
    if Control.ReverseDays then
      Result := 6 - ADayIdx
    else
      Result := ADayIdx;
    if (not Horizontal) and RTL then
      Result := 6 - Result;
  end;

begin
  Layout := Default(TCalendarHeatmapLayout);

  Control.GetEffectiveRange(Layout.MinDay, Layout.MaxDay);
  LeadOffset := Control.DayOfWeekIndex(Layout.MinDay);
  Layout.GridOriginDay := Layout.MinDay - LeadOffset;
  TotalSlots := (Layout.MaxDay - Layout.GridOriginDay) + 1;
  Layout.WeekCount := Math.Max(1, (TotalSlots + 6) div 7);

  Horizontal := Control.Orientation = mchoHorizontal;
  RTL := Control.UseRightToLeftAlignment;

  if Control.ShowBorder then
    Layout.BorderW := Math.Max(1, Control.ScaleLogical(1))
  else
    Layout.BorderW := 0;
  Layout.Pad := Math.Max(0, Control.ScaleLogical(Control.Padding));
  LabelGap := Math.Max(2, Control.ScaleLogical(6));
  LegendGap := Math.Max(4, Control.ScaleLogical(8));
  SwatchGap := Math.Max(2, Control.ScaleLogical(4));
  MinLabelGap := Math.Max(2, Control.ScaleLogical(4));

  TextSz := MeasureText('Ag');
  TextH := Math.Max(Control.ScaleLogical(12), TextSz.cy);

  MaxWeekdayW := 0;
  if Control.WeekdayLabels <> mchwNone then
    for DayIdx := 0 to 6 do
      if ShowWeekdayRow(DayIdx) then
      begin
        Dow := ((Control.FirstDowNumber - 1 + DayIdx) mod 7) + 1;
        MaxWeekdayW := Math.Max(MaxWeekdayW,
          MeasureText(DefaultFormatSettings.ShortDayNames[Dow]).cx);
      end;

  MaxMonthW := 0;
  if Control.ShowMonthLabels then
    for I := 1 to 12 do
      MaxMonthW := Math.Max(MaxMonthW,
        MeasureText(DefaultFormatSettings.ShortMonthNames[I]).cx);

  Layout.CellSize := Math.Max(2, Control.ScaleLogical(Control.CellSize));
  if Control.CellSpacing > 0 then
    Layout.CellSpacing := Math.Max(1, Control.ScaleLogical(Control.CellSpacing))
  else
    Layout.CellSpacing := 0;

  if Horizontal then
  begin
    if Control.WeekdayLabels <> mchwNone then
      WeekdayAxisSize := MaxWeekdayW + LabelGap
    else
      WeekdayAxisSize := 0;
    if Control.ShowMonthLabels then
      MonthAxisSize := TextH + LabelGap
    else
      MonthAxisSize := 0;
    Cols := Layout.WeekCount;
    Rows := 7;
  end
  else
  begin
    if Control.WeekdayLabels <> mchwNone then
      WeekdayAxisSize := TextH + LabelGap
    else
      WeekdayAxisSize := 0;
    if Control.ShowMonthLabels then
      MonthAxisSize := MaxMonthW + LabelGap
    else
      MonthAxisSize := 0;
    Cols := 7;
    Rows := Layout.WeekCount;
  end;

  Layout.SwatchSize := EnsureRange(Layout.CellSize,
    Math.Max(6, Control.ScaleLogical(8)), Math.Max(10, Control.ScaleLogical(14)));
  LegendRowH := Math.Max(TextH, Layout.SwatchSize);
  if Control.ShowLegend then
  begin
    LessText := Control.LessCaption;
    MoreText := Control.MoreCaption;
    LessW := MeasureText(LessText).cx;
    MoreW := MeasureText(MoreText).cx;
    SwatchesW := 5 * Layout.SwatchSize + 4 * Layout.CellSpacing;
    LegendTotalW := SwatchesW;
    if LessW > 0 then
      Inc(LegendTotalW, LessW + SwatchGap);
    if MoreW > 0 then
      Inc(LegendTotalW, MoreW + SwatchGap);
    Layout.LegendWidth := LegendTotalW;
    Layout.LegendHeight := LegendGap + LegendRowH;
  end
  else
  begin
    LessText := '';
    MoreText := '';
    LessW := 0;
    MoreW := 0;
    Layout.LegendWidth := 0;
    Layout.LegendHeight := 0;
  end;

  if (not ForPreferred) and Control.FitToBounds and (AWidth > 0) and (AHeight > 0) then
  begin
    InnerW := AWidth - 2 * (Layout.BorderW + Layout.Pad);
    InnerH := AHeight - 2 * (Layout.BorderW + Layout.Pad);
    if Horizontal then
    begin
      AvailW := InnerW - WeekdayAxisSize;
      AvailH := InnerH - MonthAxisSize - Layout.LegendHeight;
    end
    else
    begin
      AvailW := InnerW - MonthAxisSize;
      AvailH := InnerH - WeekdayAxisSize - Layout.LegendHeight;
    end;
    if (AvailW > 0) and (AvailH > 0) then
    begin
      if ((AvailW - (Cols - 1) * Layout.CellSpacing) div Cols < 2) or
         ((AvailH - (Rows - 1) * Layout.CellSpacing) div Rows < 2) then
        Layout.CellSpacing := 0;
      Layout.CellSize := Math.Max(2, Math.Min(
        (AvailW - (Cols - 1) * Layout.CellSpacing) div Cols,
        (AvailH - (Rows - 1) * Layout.CellSpacing) div Rows));
    end;
  end;

  Layout.CornerRadius := Math.Min(
    Math.Max(0, Control.ScaleLogical(Control.CornerRadius)),
    Layout.CellSize div 2);

  Pitch := Layout.CellSize + Layout.CellSpacing;
  Layout.GridWidth := Cols * Layout.CellSize + (Cols - 1) * Layout.CellSpacing;
  Layout.GridHeight := Rows * Layout.CellSize + (Rows - 1) * Layout.CellSpacing;

  if Horizontal then
  begin
    if RTL then
      Layout.GridLeft := Layout.BorderW + Layout.Pad
    else
      Layout.GridLeft := Layout.BorderW + Layout.Pad + WeekdayAxisSize;
    Layout.GridTop := Layout.BorderW + Layout.Pad + MonthAxisSize;
    Layout.ContentWidth := Math.Max(WeekdayAxisSize + Layout.GridWidth, Layout.LegendWidth) +
      2 * (Layout.BorderW + Layout.Pad);
    Layout.ContentHeight := MonthAxisSize + Layout.GridHeight + Layout.LegendHeight +
      2 * (Layout.BorderW + Layout.Pad);
  end
  else
  begin
    if RTL then
      Layout.GridLeft := Layout.BorderW + Layout.Pad
    else
      Layout.GridLeft := Layout.BorderW + Layout.Pad + MonthAxisSize;
    Layout.GridTop := Layout.BorderW + Layout.Pad + WeekdayAxisSize;
    Layout.ContentWidth := Math.Max(MonthAxisSize + Layout.GridWidth, Layout.LegendWidth) +
      2 * (Layout.BorderW + Layout.Pad);
    Layout.ContentHeight := WeekdayAxisSize + Layout.GridHeight + Layout.LegendHeight +
      2 * (Layout.BorderW + Layout.Pad);
  end;

  // Build weekday labels.
  if Control.WeekdayLabels <> mchwNone then
  begin
    UseSingleCharWeekday := (not Horizontal) and
      (Control.WeekdayLabels = mchwAll) and (MaxWeekdayW > Pitch);
    SetLength(Layout.WeekdayLabels, 7);
    OutCount := 0;
    for DayIdx := 0 to 6 do
    begin
      if not ShowWeekdayRow(DayIdx) then
        Continue;
      Dow := ((Control.FirstDowNumber - 1 + DayIdx) mod 7) + 1;
      NameText := DefaultFormatSettings.ShortDayNames[Dow];
      if UseSingleCharWeekday and (UTF8Length(NameText) > 1) then
        NameText := UTF8Copy(NameText, 1, 1);
      VisDay := VisualDayOf(DayIdx);
      Layout.WeekdayLabels[OutCount].DayIdx := DayIdx;
      Layout.WeekdayLabels[OutCount].VisualDayIdx := VisDay;
      Layout.WeekdayLabels[OutCount].Dow := Dow;
      Layout.WeekdayLabels[OutCount].Text := NameText;
      if Horizontal then
      begin
        if RTL then
          Layout.WeekdayLabels[OutCount].Rect := Rect(
            Layout.GridLeft + Layout.GridWidth + LabelGap,
            Layout.GridTop + VisDay * Pitch,
            Layout.GridLeft + Layout.GridWidth + LabelGap + MaxWeekdayW,
            Layout.GridTop + VisDay * Pitch + Layout.CellSize)
        else
          Layout.WeekdayLabels[OutCount].Rect := Rect(
            Layout.BorderW + Layout.Pad,
            Layout.GridTop + VisDay * Pitch,
            Layout.GridLeft - LabelGap,
            Layout.GridTop + VisDay * Pitch + Layout.CellSize);
      end
      else
      begin
        TextSz := MeasureText(NameText);
        PosCoord := Layout.GridLeft + VisDay * Pitch + (Layout.CellSize - TextSz.cx) div 2;
        Layout.WeekdayLabels[OutCount].Rect := Rect(
          PosCoord,
          Layout.BorderW + Layout.Pad,
          PosCoord + TextSz.cx,
          Layout.BorderW + Layout.Pad + TextH);
      end;
      Inc(OutCount);
    end;
    SetLength(Layout.WeekdayLabels, OutCount);
  end;

  // Build month labels with overlap prevention.
  if Control.ShowMonthLabels then
  begin
    Candidates := nil;
    SetLength(Candidates, Layout.WeekCount);
    CandCount := 0;
    for W := 0 to Layout.WeekCount - 1 do
    begin
      WStart := Math.Max(Layout.MinDay, Layout.GridOriginDay + W * 7);
      WEnd := Math.Min(Layout.MaxDay, Layout.GridOriginDay + W * 7 + 6);
      DecodeDate(WStart, Y1, M1, D1);
      DecodeDate(WEnd, Y2, M2, D2);
      if W = 0 then
      begin
        Candidates[CandCount].WeekIdx := W;
        Candidates[CandCount].VisualWeekIdx := VisualWeekOf(W);
        if M1 = M2 then
        begin
          Candidates[CandCount].Month := M1;
          Candidates[CandCount].IsPartialEdge := D1 > 1;
        end
        else
        begin
          Candidates[CandCount].Month := M2;
          Candidates[CandCount].IsPartialEdge := False;
        end;
        Inc(CandCount);
      end
      else if D1 = 1 then
      begin
        Candidates[CandCount].WeekIdx := W;
        Candidates[CandCount].VisualWeekIdx := VisualWeekOf(W);
        Candidates[CandCount].Month := M1;
        Candidates[CandCount].IsPartialEdge := False;
        Inc(CandCount);
      end
      else if M1 <> M2 then
      begin
        Candidates[CandCount].WeekIdx := W;
        Candidates[CandCount].VisualWeekIdx := VisualWeekOf(W);
        Candidates[CandCount].Month := M2;
        Candidates[CandCount].IsPartialEdge := False;
        Inc(CandCount);
      end;
    end;
    SetLength(Candidates, CandCount);

    // Sort candidates by VisualWeekIdx ascending so collision checks work regardless of reversal/RTL.
    for I := 0 to CandCount - 2 do
    begin
      BestPos := I;
      for K := I + 1 to CandCount - 1 do
        if Candidates[K].VisualWeekIdx < Candidates[BestPos].VisualWeekIdx then
          BestPos := K;
      if BestPos <> I then
      begin
        TmpMonth := Candidates[I];
        Candidates[I] := Candidates[BestPos];
        Candidates[BestPos] := TmpMonth;
      end;
    end;

    SetLength(Layout.MonthLabels, CandCount);
    OutCount := 0;
    LastEnd := Low(Integer) div 2;
    for I := 0 to CandCount - 1 do
    begin
      VisWeek := Candidates[I].VisualWeekIdx;
      NameText := DefaultFormatSettings.ShortMonthNames[Candidates[I].Month];
      TextSz := MeasureText(NameText);
      if Horizontal then
      begin
        PosCoord := Layout.GridLeft + VisWeek * Pitch;
        LabelLen := TextSz.cx;
      end
      else
      begin
        PosCoord := Layout.GridTop + VisWeek * Pitch;
        LabelLen := Math.Max(TextH, Layout.CellSize);
      end;

      if PosCoord < LastEnd + MinLabelGap then
      begin
        if (OutCount > 0) and Layout.MonthLabels[OutCount - 1].IsPartialEdge and
           (not Candidates[I].IsPartialEdge) then
          Dec(OutCount)
        else
          Continue;
      end;

      Layout.MonthLabels[OutCount] := Candidates[I];
      Layout.MonthLabels[OutCount].Text := NameText;
      if Horizontal then
        Layout.MonthLabels[OutCount].Rect := Rect(
          PosCoord,
          Layout.BorderW + Layout.Pad,
          PosCoord + TextSz.cx,
          Layout.BorderW + Layout.Pad + TextH)
      else
      begin
        if RTL then
          Layout.MonthLabels[OutCount].Rect := Rect(
            Layout.GridLeft + Layout.GridWidth + LabelGap,
            PosCoord,
            Layout.GridLeft + Layout.GridWidth + LabelGap + MaxMonthW,
            PosCoord + LabelLen)
        else
          Layout.MonthLabels[OutCount].Rect := Rect(
            Layout.BorderW + Layout.Pad,
            PosCoord,
            Layout.GridLeft - LabelGap,
            PosCoord + LabelLen);
      end;
      LastEnd := PosCoord + LabelLen;
      Inc(OutCount);
    end;
    SetLength(Layout.MonthLabels, OutCount);
  end;

  // Compute legend rectangles (Less [0][1][2][3][4] More).
  if Control.ShowLegend then
  begin
    Layout.LegendTop := Layout.GridTop + Layout.GridHeight + LegendGap;
    if RTL then
      Layout.LegendLeft := Layout.GridLeft
    else
      Layout.LegendLeft := Math.Max(Layout.BorderW + Layout.Pad,
        Layout.GridLeft + Layout.GridWidth - Layout.LegendWidth);

    CurX := Layout.LegendLeft;
    SwatchTop := Layout.LegendTop + (LegendRowH - Layout.SwatchSize) div 2;
    TextTop := Layout.LegendTop + (LegendRowH - TextH) div 2;

    if LessW > 0 then
    begin
      Layout.LessRect := Bounds(CurX, TextTop, LessW, TextH);
      Inc(CurX, LessW + SwatchGap);
    end
    else
      Layout.LessRect := Rect(0, 0, 0, 0);

    for I := 0 to 4 do
    begin
      Layout.SwatchRects[I] := Bounds(CurX, SwatchTop, Layout.SwatchSize, Layout.SwatchSize);
      Inc(CurX, Layout.SwatchSize);
      if I < 4 then
        Inc(CurX, Layout.CellSpacing);
    end;

    if MoreW > 0 then
    begin
      Inc(CurX, SwatchGap);
      Layout.MoreRect := Bounds(CurX, TextTop, MoreW, TextH);
    end
    else
      Layout.MoreRect := Rect(0, 0, 0, 0);
  end;
end;

{ TModernCalendarHeatmap }

class function TModernCalendarHeatmap.GetControlClassDefaultSize: TSize;
begin
  Result := Size(840, 160);
end;

constructor TModernCalendarHeatmap.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csAcceptsControls, csOpaque];
  FFirstDayOfWeek := dowSunday;
  FOrientation := mchoHorizontal;
  FCellSize := DefaultCellSize;
  FCellSpacing := DefaultCellSpacing;
  FCornerRadius := DefaultCornerRadius;
  FPadding := DefaultPadding;
  FShowMonthLabels := True;
  FWeekdayLabels := mchwAlternate;
  FShowLegend := True;
  FLessCaption := DefaultLessCaption;
  FMoreCaption := DefaultMoreCaption;
  FShowCellHints := True;
  FFitToBounds := False;
  FShowBorder := False;
  FRoundedCorners := True;
  FBorderCornerRadius := DefaultBorderCornerRadius;
  FShowFocusBorder := True;
  FScaleMode := mchsDiscrete;
  FColorScheme := mchcGreen;
  FEmptyColor := clDefault;
  FLevel1Color := clDefault;
  FLevel2Color := clDefault;
  FLevel3Color := clDefault;
  FLevel4Color := clDefault;
  FBorderColor := clDefault;
  FCellBorderColor := clNone;
  FHoverBorderColor := clDefault;
  FSelectionBorderColor := clDefault;
  Color := clDefault;
  ParentColor := True;
  ParentBackground := True;
  ParentShowHint := False;
  ShowHint := True;
  TabStop := True;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

procedure TModernCalendarHeatmap.BeginUpdate;
begin
  Inc(FUpdateCount);
end;

procedure TModernCalendarHeatmap.EndUpdate;
var
  NeedMetrics, NeedPaint: Boolean;
begin
  if FUpdateCount = 0 then
    Exit;
  Dec(FUpdateCount);
  if FUpdateCount = 0 then
  begin
    NeedMetrics := FMetricsPending;
    NeedPaint := FPaintPending;
    FMetricsPending := False;
    FPaintPending := False;
    if NeedMetrics then
    begin
      InvalidatePreferredSize;
      AdjustSize;
      Invalidate;
    end
    else if NeedPaint then
      Invalidate;
  end;
end;

function TModernCalendarHeatmap.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernCalendarHeatmap.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

function TModernCalendarHeatmap.StoreMinDate: Boolean;
begin
  Result := FMinDate <> 0;
end;

function TModernCalendarHeatmap.StoreMaxDate: Boolean;
begin
  Result := FMaxDate <> 0;
end;

function TModernCalendarHeatmap.StoreMaxValue: Boolean;
begin
  Result := FMaxValue <> 0.0;
end;

function TModernCalendarHeatmap.StoreLessCaption: Boolean;
begin
  Result := FLessCaption <> DefaultLessCaption;
end;

function TModernCalendarHeatmap.StoreMoreCaption: Boolean;
begin
  Result := FMoreCaption <> DefaultMoreCaption;
end;

procedure TModernCalendarHeatmap.SetMinDate(AValue: TDateTime);
begin
  AValue := SanitizeCivilDate(AValue);
  if FMinDate = AValue then
    Exit;
  FMinDate := AValue;
  if not (csLoading in ComponentState) and (FMinDate <> 0) and
     (FMaxDate <> 0) and (FMinDate > FMaxDate) then
    FMaxDate := FMinDate;
  FHasHotDay := False;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetMaxDate(AValue: TDateTime);
begin
  AValue := SanitizeCivilDate(AValue);
  if FMaxDate = AValue then
    Exit;
  FMaxDate := AValue;
  if not (csLoading in ComponentState) and (FMinDate <> 0) and
     (FMaxDate <> 0) and (FMaxDate < FMinDate) then
    FMinDate := FMaxDate;
  FHasHotDay := False;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetYear(AYear: Integer);
begin
  SetDateRange(EncodeDate(AYear, 1, 1), EncodeDate(AYear, 12, 31));
end;

procedure TModernCalendarHeatmap.SetDateRange(AMinDate, AMaxDate: TDateTime);
var
  Tmp: TDateTime;
begin
  AMinDate := SanitizeCivilDate(AMinDate);
  AMaxDate := SanitizeCivilDate(AMaxDate);
  if (AMinDate <> 0) and (AMaxDate <> 0) and (AMinDate > AMaxDate) then
  begin
    Tmp := AMinDate;
    AMinDate := AMaxDate;
    AMaxDate := Tmp;
  end;
  BeginUpdate;
  try
    FMinDate := AMinDate;
    FMaxDate := AMaxDate;
    FHasHotDay := False;
    MetricsChanged;
  finally
    EndUpdate;
  end;
end;

procedure TModernCalendarHeatmap.ResetDateRange;
begin
  SetDateRange(0, 0);
end;

procedure TModernCalendarHeatmap.SetFirstDayOfWeek(AValue: TCalDayOfWeek);
begin
  if FFirstDayOfWeek = AValue then
    Exit;
  FFirstDayOfWeek := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetOrientation(AValue: TModernCalendarHeatmapOrientation);
begin
  if FOrientation = AValue then
    Exit;
  FOrientation := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetReverseWeeks(AValue: Boolean);
begin
  if FReverseWeeks = AValue then
    Exit;
  FReverseWeeks := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetReverseDays(AValue: Boolean);
begin
  if FReverseDays = AValue then
    Exit;
  FReverseDays := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetCellSize(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 4, 64);
  if FCellSize = AValue then
    Exit;
  FCellSize := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetCellSpacing(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 32);
  if FCellSpacing = AValue then
    Exit;
  FCellSpacing := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetCornerRadius(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 32);
  if FCornerRadius = AValue then
    Exit;
  FCornerRadius := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetPadding(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 64);
  if FPadding = AValue then
    Exit;
  FPadding := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetShowMonthLabels(AValue: Boolean);
begin
  if FShowMonthLabels = AValue then
    Exit;
  FShowMonthLabels := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetWeekdayLabels(AValue: TModernCalendarHeatmapWeekdayLabels);
begin
  if FWeekdayLabels = AValue then
    Exit;
  FWeekdayLabels := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetShowLegend(AValue: Boolean);
begin
  if FShowLegend = AValue then
    Exit;
  FShowLegend := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetLessCaption(const AValue: string);
begin
  if FLessCaption = AValue then
    Exit;
  FLessCaption := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetMoreCaption(const AValue: string);
begin
  if FMoreCaption = AValue then
    Exit;
  FMoreCaption := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetShowCellHints(AValue: Boolean);
begin
  if FShowCellHints = AValue then
    Exit;
  FShowCellHints := AValue;
end;

procedure TModernCalendarHeatmap.SetFitToBounds(AValue: Boolean);
begin
  if FFitToBounds = AValue then
    Exit;
  FFitToBounds := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetShowBorder(AValue: Boolean);
begin
  if FShowBorder = AValue then
    Exit;
  FShowBorder := AValue;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.SetRoundedCorners(AValue: Boolean);
begin
  if FRoundedCorners = AValue then
    Exit;
  FRoundedCorners := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetBorderCornerRadius(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 32);
  if FBorderCornerRadius = AValue then
    Exit;
  FBorderCornerRadius := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetShowFocusBorder(AValue: Boolean);
begin
  if FShowFocusBorder = AValue then
    Exit;
  FShowFocusBorder := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetMaxValue(AValue: Double);
begin
  AValue := SanitizeNonNegative(AValue);
  if FMaxValue = AValue then
    Exit;
  FMaxValue := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetScaleMode(AValue: TModernCalendarHeatmapScaleMode);
begin
  if FScaleMode = AValue then
    Exit;
  FScaleMode := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetColorScheme(AValue: TModernCalendarHeatmapColorScheme);
begin
  if FColorScheme = AValue then
    Exit;
  FColorScheme := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetEmptyColor(AValue: TColor);
begin
  if FEmptyColor = AValue then
    Exit;
  FEmptyColor := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetLevel1Color(AValue: TColor);
begin
  if FLevel1Color = AValue then
    Exit;
  FLevel1Color := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetLevel2Color(AValue: TColor);
begin
  if FLevel2Color = AValue then
    Exit;
  FLevel2Color := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetLevel3Color(AValue: TColor);
begin
  if FLevel3Color = AValue then
    Exit;
  FLevel3Color := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetLevel4Color(AValue: TColor);
begin
  if FLevel4Color = AValue then
    Exit;
  FLevel4Color := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetLevelColors(AEmpty, ALevel1, ALevel2,
  ALevel3, ALevel4: TColor);
begin
  BeginUpdate;
  try
    FEmptyColor := AEmpty;
    FLevel1Color := ALevel1;
    FLevel2Color := ALevel2;
    FLevel3Color := ALevel3;
    FLevel4Color := ALevel4;
    AppearanceChanged;
  finally
    EndUpdate;
  end;
end;

procedure TModernCalendarHeatmap.ResetColors;
begin
  SetLevelColors(clDefault, clDefault, clDefault, clDefault, clDefault);
end;

procedure TModernCalendarHeatmap.SetBorderColor(AValue: TColor);
begin
  if FBorderColor = AValue then
    Exit;
  FBorderColor := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetCellBorderColor(AValue: TColor);
begin
  if FCellBorderColor = AValue then
    Exit;
  FCellBorderColor := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetHoverBorderColor(AValue: TColor);
begin
  if FHoverBorderColor = AValue then
    Exit;
  FHoverBorderColor := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetSelectionBorderColor(AValue: TColor);
begin
  if FSelectionBorderColor = AValue then
    Exit;
  FSelectionBorderColor := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetDisplayFormat(const AValue: string);
begin
  if FDisplayFormat = AValue then
    Exit;
  if AValue <> '' then
    Format(AValue, [0.0]);
  FDisplayFormat := AValue;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.SetDateFormat(const AValue: string);
begin
  if FDateFormat = AValue then
    Exit;
  FDateFormat := AValue;
  AppearanceChanged;
end;

function TModernCalendarHeatmap.FindEntry(ADayKey: Integer; out AInsertPos: Integer): Integer;
var
  Lo, Hi, Mid: Integer;
begin
  Lo := 0;
  Hi := FEntryCount - 1;
  while Lo <= Hi do
  begin
    Mid := Lo + (Hi - Lo) div 2;
    if FEntries[Mid].DayKey = ADayKey then
    begin
      AInsertPos := Mid;
      Exit(Mid);
    end
    else if FEntries[Mid].DayKey < ADayKey then
      Lo := Mid + 1
    else
      Hi := Mid - 1;
  end;
  AInsertPos := Lo;
  Result := -1;
end;

procedure TModernCalendarHeatmap.SetValue(ADate: TDateTime; AValue: Double;
  const AHint: string);
var
  DayKey, Idx, InsPos, I: Integer;
begin
  DayKey := Trunc(SanitizeCivilDate(ADate));
  AValue := SanitizeNonNegative(AValue);
  Idx := FindEntry(DayKey, InsPos);

  if (AValue = 0.0) and (AHint = '') then
  begin
    if Idx >= 0 then
    begin
      for I := Idx to FEntryCount - 2 do
        FEntries[I] := FEntries[I + 1];
      Dec(FEntryCount);
      FEntries[FEntryCount].Hint := '';
      AppearanceChanged;
    end;
    Exit;
  end;

  if Idx >= 0 then
  begin
    if (FEntries[Idx].Value = AValue) and (FEntries[Idx].Hint = AHint) then
      Exit;
    FEntries[Idx].Value := AValue;
    FEntries[Idx].Hint := AHint;
  end
  else
  begin
    if FEntryCount = Length(FEntries) then
      SetLength(FEntries, Math.Max(32, Length(FEntries) * 2));
    for I := FEntryCount downto InsPos + 1 do
      FEntries[I] := FEntries[I - 1];
    FEntries[InsPos].DayKey := DayKey;
    FEntries[InsPos].Value := AValue;
    FEntries[InsPos].Hint := AHint;
    Inc(FEntryCount);
  end;
  AppearanceChanged;
end;

procedure TModernCalendarHeatmap.AddValue(ADate: TDateTime; ADelta: Double);
var
  DayKey, Idx, InsPos: Integer;
  CurVal: Double;
  CurHint: string;
begin
  if IsNan(ADelta) or IsInfinite(ADelta) then
    Exit;
  DayKey := Trunc(SanitizeCivilDate(ADate));
  Idx := FindEntry(DayKey, InsPos);
  if Idx >= 0 then
  begin
    CurVal := FEntries[Idx].Value;
    CurHint := FEntries[Idx].Hint;
  end
  else
  begin
    CurVal := 0.0;
    CurHint := '';
  end;
  SetValue(DayKey, SanitizeNonNegative(CurVal + ADelta), CurHint);
end;

function TModernCalendarHeatmap.GetValue(ADate: TDateTime): Double;
var
  Idx, InsPos: Integer;
begin
  Idx := FindEntry(Trunc(ADate), InsPos);
  if Idx >= 0 then
    Result := FEntries[Idx].Value
  else
    Result := 0.0;
end;

function TModernCalendarHeatmap.HasValue(ADate: TDateTime): Boolean;
var
  InsPos: Integer;
begin
  Result := FindEntry(Trunc(ADate), InsPos) >= 0;
end;

procedure TModernCalendarHeatmap.RemoveValue(ADate: TDateTime);
begin
  SetValue(ADate, 0.0, '');
end;

procedure TModernCalendarHeatmap.ClearValues;
begin
  if FEntryCount = 0 then
    Exit;
  FEntries := nil;
  FEntryCount := 0;
  AppearanceChanged;
end;

function TModernCalendarHeatmap.GetValueProp(ADate: TDateTime): Double;
begin
  Result := GetValue(ADate);
end;

procedure TModernCalendarHeatmap.SetValueProp(ADate: TDateTime; AValue: Double);
var
  Idx, InsPos: Integer;
  CurHint: string;
begin
  Idx := FindEntry(Trunc(ADate), InsPos);
  if Idx >= 0 then
    CurHint := FEntries[Idx].Hint
  else
    CurHint := '';
  SetValue(ADate, AValue, CurHint);
end;

function TModernCalendarHeatmap.GetHintProp(ADate: TDateTime): string;
var
  Idx, InsPos: Integer;
begin
  Idx := FindEntry(Trunc(ADate), InsPos);
  if Idx >= 0 then
    Result := FEntries[Idx].Hint
  else
    Result := '';
end;

procedure TModernCalendarHeatmap.SetHintProp(ADate: TDateTime; const AValue: string);
begin
  SetValue(ADate, GetValue(ADate), AValue);
end;

procedure TModernCalendarHeatmap.GetEffectiveRange(out AMinDay, AMaxDay: Integer);
begin
  if FMaxDate <> 0 then
    AMaxDay := Trunc(FMaxDate)
  else
    AMaxDay := Trunc(SysUtils.Date);

  if FMinDate <> 0 then
    AMinDay := Trunc(FMinDate)
  else
    AMinDay := Trunc(IncYear(AMaxDay, -1)) + 1;

  if AMinDay > AMaxDay then
    AMaxDay := AMinDay;
end;

function TModernCalendarHeatmap.GetEffectiveMinDate: TDateTime;
var
  MinD, MaxD: Integer;
begin
  GetEffectiveRange(MinD, MaxD);
  Result := MinD;
end;

function TModernCalendarHeatmap.GetEffectiveMaxDate: TDateTime;
var
  MinD, MaxD: Integer;
begin
  GetEffectiveRange(MinD, MaxD);
  Result := MaxD;
end;

function TModernCalendarHeatmap.GetDayCount: Integer;
var
  MinD, MaxD: Integer;
begin
  GetEffectiveRange(MinD, MaxD);
  Result := (MaxD - MinD) + 1;
end;

function TModernCalendarHeatmap.FirstDowNumber: Integer;
begin
  case FFirstDayOfWeek of
    dowMonday: Result := 2;
    dowTuesday: Result := 3;
    dowWednesday: Result := 4;
    dowThursday: Result := 5;
    dowFriday: Result := 6;
    dowSaturday: Result := 7;
  else
    Result := 1; // dowDefault, dowSunday
  end;
end;

function TModernCalendarHeatmap.DayOfWeekIndex(ADayKey: Integer): Integer;
begin
  Result := (SysUtils.DayOfWeek(ADayKey) - FirstDowNumber + 7) mod 7;
end;

function TModernCalendarHeatmap.GetWeekCount: Integer;
var
  MinD, MaxD, LeadOffset, TotalSlots: Integer;
begin
  GetEffectiveRange(MinD, MaxD);
  LeadOffset := DayOfWeekIndex(MinD);
  TotalSlots := (MaxD - (MinD - LeadOffset)) + 1;
  Result := Math.Max(1, (TotalSlots + 6) div 7);
end;

function TModernCalendarHeatmap.GetMaxDataValue: Double;
var
  MinD, MaxD, I: Integer;
begin
  Result := 0.0;
  GetEffectiveRange(MinD, MaxD);
  for I := 0 to FEntryCount - 1 do
    if (FEntries[I].DayKey >= MinD) and (FEntries[I].DayKey <= MaxD) and
       (FEntries[I].Value > Result) then
      Result := FEntries[I].Value;
end;

function TModernCalendarHeatmap.GetTotalDataValue: Double;
var
  MinD, MaxD, I: Integer;
begin
  Result := 0.0;
  GetEffectiveRange(MinD, MaxD);
  for I := 0 to FEntryCount - 1 do
    if (FEntries[I].DayKey >= MinD) and (FEntries[I].DayKey <= MaxD) then
      Result := Result + FEntries[I].Value;
end;

function TModernCalendarHeatmap.EffectiveMaxScale: Double;
begin
  if FMaxValue > 0.0 then
    Result := FMaxValue
  else
    Result := GetMaxDataValue;
end;

function TModernCalendarHeatmap.ValueLevel(AValue: Double): Integer;
var
  EffMax, Ratio: Double;
begin
  AValue := SanitizeNonNegative(AValue);
  if AValue <= 0.0 then
    Exit(0);
  EffMax := EffectiveMaxScale;
  if EffMax <= 0.0 then
    Exit(4);
  Ratio := EnsureRange(AValue / EffMax, 0.0, 1.0);
  Result := EnsureRange(Ceil(Ratio * 4.0), 1, 4);
end;

function TModernCalendarHeatmap.EffectiveSurfaceColor: TColor;
var
  Palette: TModernTheme;
begin
  if (not ParentColor) and (Color <> clDefault) then
    Exit(ColorToRGB(Color));
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if FShowBorder and (Palette <> nil) then
    Exit(ColorToRGB(Palette.SurfaceColor));
  Result := ColorToRGB(ModernParentSurfaceColor(Self));
end;

function TModernCalendarHeatmap.EffectiveBorderColor(APalette: TModernTheme): TColor;
begin
  if FBorderColor <> clDefault then
    Result := FBorderColor
  else if APalette <> nil then
    Result := APalette.EffectiveDividerColor
  else
    Result := clBtnShadow;
end;

function TModernCalendarHeatmap.EffectiveHoverBorderColor(APalette: TModernTheme): TColor;
begin
  if FHoverBorderColor <> clDefault then
    Result := FHoverBorderColor
  else if APalette <> nil then
    Result := APalette.TextColor
  else
    Result := ModernContrastColor(EffectiveSurfaceColor);
end;

function TModernCalendarHeatmap.EffectiveSelectionBorderColor(APalette: TModernTheme): TColor;
begin
  if FSelectionBorderColor <> clDefault then
    Result := FSelectionBorderColor
  else if APalette <> nil then
    Result := APalette.EffectiveAccentColor
  else
    Result := clHighlight;
end;

function TModernCalendarHeatmap.EffectiveTextColor(APalette: TModernTheme): TColor;
begin
  if APalette <> nil then
    Result := APalette.MutedTextColor
  else if (Font.Color <> clDefault) and (Font.Color <> clNone) then
    Result := Font.Color
  else
    Result := ModernContrastColor(EffectiveSurfaceColor);
end;

function TModernCalendarHeatmap.ScaleLogical(AValue: Integer): Integer;
begin
  if GetParentForm(Self, False) <> nil then
    Result := Scale96ToForm(AValue)
  else
    Result := Scale96ToFont(AValue);
end;

function TModernCalendarHeatmap.EffectiveLevelColor(ALevel: Integer): TColor;
var
  Palette: TModernTheme;
  Surface, AccentInk, CustomColor: TColor;
  IsDark: Boolean;
begin
  ALevel := EnsureRange(ALevel, 0, 4);
  case ALevel of
    0: CustomColor := FEmptyColor;
    1: CustomColor := FLevel1Color;
    2: CustomColor := FLevel2Color;
    3: CustomColor := FLevel3Color;
    4: CustomColor := FLevel4Color;
  else
    CustomColor := clDefault;
  end;

  if CustomColor <> clDefault then
    Exit(ColorToRGB(CustomColor));

  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  Surface := EffectiveSurfaceColor;
  IsDark := ModernContrastColor(Surface) = clWhite;

  if ALevel = 0 then
  begin
    if Palette <> nil then
    begin
      if IsDark then
        Exit(BlendColors(Surface, Palette.TextColor, 11))
      else
        Exit(BlendColors(Surface, Palette.TextColor, 8));
    end;
    if IsDark then
      Exit(TColor($312B26))
    else
      Exit(TColor($F0EDEB));
  end;

  if FColorScheme = mchcAccent then
  begin
    if Palette <> nil then
      AccentInk := Palette.EffectiveAccentColor
    else
      AccentInk := clHighlight;
    case ALevel of
      1: Result := BlendColors(Surface, AccentInk, 28);
      2: Result := BlendColors(Surface, AccentInk, 52);
      3: Result := BlendColors(Surface, AccentInk, 76);
    else
      Result := ColorToRGB(AccentInk);
    end;
    Exit;
  end;

  if IsDark then
    Result := DarkSchemeColors[FColorScheme, ALevel]
  else
    Result := LightSchemeColors[FColorScheme, ALevel];
end;

function TModernCalendarHeatmap.EffectiveDayColor(ADate: TDateTime): TColor;
var
  Val, EffMax, T, Seg: Double;
  Level, StopIdx: Integer;
  C1, C2: TColor;
begin
  Val := GetValue(ADate);
  Level := ValueLevel(Val);
  if (FScaleMode = mchsDiscrete) or (Val <= 0.0) then
    Result := EffectiveLevelColor(Level)
  else
  begin
    EffMax := EffectiveMaxScale;
    if EffMax <= 0.0 then
      T := 1.0
    else
      T := EnsureRange(Val / EffMax, 0.0, 1.0);
    Seg := T * 3.0;
    StopIdx := EnsureRange(Floor(Seg), 0, 2);
    C1 := EffectiveLevelColor(StopIdx + 1);
    C2 := EffectiveLevelColor(StopIdx + 2);
    Result := LerpColors(C1, C2, Seg - StopIdx);
  end;

  if Assigned(FOnGetCellColor) then
    FOnGetCellColor(Self, Trunc(ADate), Val, Level, Result);
end;

function TModernCalendarHeatmap.FormatValue(AValue: Double): string;
begin
  if FDisplayFormat = '' then
    Result := FormatFloat('0.##', AValue)
  else
    Result := Format(FDisplayFormat, [AValue]);
end;

function TModernCalendarHeatmap.FormatDateLabel(ADate: TDateTime): string;
begin
  if FDateFormat = '' then
    Result := FormatDateTime('mmm d, yyyy', ADate)
  else
    Result := FormatDateTime(FDateFormat, ADate);
end;

function TModernCalendarHeatmap.DayHintText(ADate: TDateTime): string;
var
  DayKey, Idx, InsPos: Integer;
  Val: Double;
  DateStr: string;
begin
  DayKey := Trunc(ADate);
  Idx := FindEntry(DayKey, InsPos);
  if (Idx >= 0) and (FEntries[Idx].Hint <> '') then
    Exit(FEntries[Idx].Hint);

  if Idx >= 0 then
    Val := FEntries[Idx].Value
  else
    Val := 0.0;

  DateStr := FormatDateLabel(DayKey);
  if (Val <= 0.0) and (FDisplayFormat = '') then
    Result := 'No data on ' + DateStr
  else
    Result := FormatValue(Val) + ' on ' + DateStr;
end;

function TModernCalendarHeatmap.GetHotDate: TDateTime;
begin
  if FHasHotDay then
    Result := FHotDay
  else
    Result := 0;
end;

function TModernCalendarHeatmap.GetSelectedDate: TDateTime;
begin
  if FHasSelectedDay then
    Result := FSelectedDay
  else
    Result := 0;
end;

procedure TModernCalendarHeatmap.SetSelectedDate(AValue: TDateTime);
var
  MinD, MaxD, DayKey: Integer;
begin
  if AValue = 0 then
  begin
    SelectDayInternal(False, 0, True);
    Exit;
  end;
  DayKey := Trunc(SanitizeCivilDate(AValue));
  GetEffectiveRange(MinD, MaxD);
  if (DayKey < MinD) or (DayKey > MaxD) then
    DayKey := EnsureRange(DayKey, MinD, MaxD);
  SelectDayInternal(True, DayKey, True);
end;

procedure TModernCalendarHeatmap.SelectDayInternal(AHasDay: Boolean;
  ADayKey: Integer; Notify: Boolean);
begin
  if (FHasSelectedDay = AHasDay) and ((not AHasDay) or (FSelectedDay = ADayKey)) then
    Exit;
  FHasSelectedDay := AHasDay;
  FSelectedDay := ADayKey;
  Invalidate;
  if Notify and Assigned(FOnSelectionChange) then
    FOnSelectionChange(Self);
end;

procedure TModernCalendarHeatmap.SetHotDay(AHasDay: Boolean; ADayKey: Integer);
begin
  if (FHasHotDay = AHasDay) and ((not AHasDay) or (FHotDay = ADayKey)) then
    Exit;
  FHasHotDay := AHasDay;
  FHotDay := ADayKey;
  Invalidate;
end;

procedure TModernCalendarHeatmap.MetricsChanged;
begin
  if FUpdateCount > 0 then
  begin
    FMetricsPending := True;
    Exit;
  end;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernCalendarHeatmap.AppearanceChanged;
begin
  if FUpdateCount > 0 then
  begin
    FPaintPending := True;
    Exit;
  end;
  Invalidate;
end;

function TModernCalendarHeatmap.EffectiveCanvasScale: Double;
begin
  Result := Math.Max(1.0, GetCanvasScaleFactor);
end;

function TModernCalendarHeatmap.IsFocusedForPaint: Boolean;
begin
  Result := HandleAllocated and Focused;
end;

procedure TModernCalendarHeatmap.Loaded;
begin
  inherited Loaded;
  if (FMinDate <> 0) and (FMaxDate <> 0) and (FMinDate > FMaxDate) then
    FMaxDate := FMinDate;
  MetricsChanged;
end;

procedure TModernCalendarHeatmap.CalculatePreferredSize(
  var PreferredWidth, PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  Layout: TCalendarHeatmapLayout;
  MeasuringCanvas: TCanvas;
  DC: HDC;
begin
  DC := GetDC(0);
  if DC <> 0 then
  try
    MeasuringCanvas := TCanvas.Create;
    try
      MeasuringCanvas.Handle := DC;
      MeasuringCanvas.Font.Assign(Font);
      ComputeCalendarLayout(Self, MeasuringCanvas, 0, 0, True, Layout);
    finally
      MeasuringCanvas.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end
  else
    ComputeCalendarLayout(Self, nil, 0, 0, True, Layout);

  PreferredWidth := Layout.ContentWidth;
  PreferredHeight := Layout.ContentHeight;
end;

function TModernCalendarHeatmap.DateRect(ADate: TDateTime): TRect;
var
  Layout: TCalendarHeatmapLayout;
  MeasuringCanvas: TCanvas;
  DC: HDC;
  DayKey, Slot, WeekIdx, DayIdx, VisWeek, VisDay, Col, Row, Pitch: Integer;
  Horizontal, RTL: Boolean;
begin
  Result := Rect(0, 0, 0, 0);
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;

  DC := GetDC(0);
  if DC <> 0 then
  try
    MeasuringCanvas := TCanvas.Create;
    try
      MeasuringCanvas.Handle := DC;
      MeasuringCanvas.Font.Assign(Font);
      ComputeCalendarLayout(Self, MeasuringCanvas, ClientWidth, ClientHeight, False, Layout);
    finally
      MeasuringCanvas.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end
  else
    ComputeCalendarLayout(Self, nil, ClientWidth, ClientHeight, False, Layout);

  DayKey := Trunc(ADate);
  if (DayKey < Layout.MinDay) or (DayKey > Layout.MaxDay) then
    Exit;

  Slot := DayKey - Layout.GridOriginDay;
  WeekIdx := Slot div 7;
  DayIdx := Slot mod 7;
  Horizontal := FOrientation = mchoHorizontal;
  RTL := UseRightToLeftAlignment;

  if FReverseWeeks then
    VisWeek := Layout.WeekCount - 1 - WeekIdx
  else
    VisWeek := WeekIdx;
  if Horizontal and RTL then
    VisWeek := Layout.WeekCount - 1 - VisWeek;

  if FReverseDays then
    VisDay := 6 - DayIdx
  else
    VisDay := DayIdx;
  if (not Horizontal) and RTL then
    VisDay := 6 - VisDay;

  if Horizontal then
  begin
    Col := VisWeek;
    Row := VisDay;
  end
  else
  begin
    Col := VisDay;
    Row := VisWeek;
  end;

  Pitch := Layout.CellSize + Layout.CellSpacing;
  Result := Bounds(
    Layout.GridLeft + Col * Pitch,
    Layout.GridTop + Row * Pitch,
    Layout.CellSize,
    Layout.CellSize
  );
end;

function TModernCalendarHeatmap.DateAt(X, Y: Integer; out ADate: TDateTime): Boolean;
var
  Layout: TCalendarHeatmapLayout;
  MeasuringCanvas: TCanvas;
  DC: HDC;
  RelX, RelY, Pitch, Col, Row, VisWeek, VisDay, WeekIdx, DayIdx, DayKey: Integer;
  Horizontal, RTL: Boolean;
begin
  Result := False;
  ADate := 0;
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;

  DC := GetDC(0);
  if DC <> 0 then
  try
    MeasuringCanvas := TCanvas.Create;
    try
      MeasuringCanvas.Handle := DC;
      MeasuringCanvas.Font.Assign(Font);
      ComputeCalendarLayout(Self, MeasuringCanvas, ClientWidth, ClientHeight, False, Layout);
    finally
      MeasuringCanvas.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end
  else
    ComputeCalendarLayout(Self, nil, ClientWidth, ClientHeight, False, Layout);

  RelX := X - Layout.GridLeft;
  RelY := Y - Layout.GridTop;
  if (RelX < 0) or (RelY < 0) or (RelX >= Layout.GridWidth) or (RelY >= Layout.GridHeight) then
    Exit;

  Pitch := Layout.CellSize + Layout.CellSpacing;
  if Pitch <= 0 then
    Exit;
  Col := RelX div Pitch;
  Row := RelY div Pitch;
  if ((RelX mod Pitch) >= Layout.CellSize) or ((RelY mod Pitch) >= Layout.CellSize) then
    Exit;

  Horizontal := FOrientation = mchoHorizontal;
  RTL := UseRightToLeftAlignment;
  if Horizontal then
  begin
    if (Col < 0) or (Col >= Layout.WeekCount) or (Row < 0) or (Row >= 7) then
      Exit;
    VisWeek := Col;
    VisDay := Row;
  end
  else
  begin
    if (Col < 0) or (Col >= 7) or (Row < 0) or (Row >= Layout.WeekCount) then
      Exit;
    VisDay := Col;
    VisWeek := Row;
  end;

  if Horizontal and RTL then
    VisWeek := Layout.WeekCount - 1 - VisWeek;
  if FReverseWeeks then
    WeekIdx := Layout.WeekCount - 1 - VisWeek
  else
    WeekIdx := VisWeek;

  if (not Horizontal) and RTL then
    VisDay := 6 - VisDay;
  if FReverseDays then
    DayIdx := 6 - VisDay
  else
    DayIdx := VisDay;

  DayKey := Layout.GridOriginDay + WeekIdx * 7 + DayIdx;
  if (DayKey < Layout.MinDay) or (DayKey > Layout.MaxDay) then
    Exit;

  ADate := DayKey;
  Result := True;
end;

procedure TModernCalendarHeatmap.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  PrevHas: Boolean;
  PrevDay, NewDay: Integer;
  HitDate: TDateTime;
  HasHit: Boolean;
begin
  inherited MouseMove(Shift, X, Y);
  PrevHas := FHasHotDay;
  PrevDay := FHotDay;

  if IsEnabled and DateAt(X, Y, HitDate) then
  begin
    HasHit := True;
    NewDay := Trunc(HitDate);
  end
  else
  begin
    HasHit := False;
    NewDay := 0;
  end;

  SetHotDay(HasHit, NewDay);

  if (Parent = nil) or not Parent.HandleAllocated or not ShowHint or
     (Application = nil) or not Application.ShowHint or
     (Shift * [ssLeft, ssRight, ssMiddle] <> []) or
     (ComponentState * [csDesigning, csDestroying, csLoading] <> []) then
    Exit;

  // Trigger Application.ActivateHint explicitly for Cocoa widgetset compatibility.
  if FShowCellHints then
  begin
    if HasHit then
      Application.ActivateHint(ClientToScreen(Point(X, Y)),
        PrevHas and (PrevDay = NewDay))
    else if PrevHas then
    begin
      if Hint <> '' then
        Application.ActivateHint(ClientToScreen(Point(X, Y)), False)
      else
        Application.CancelHint;
    end
    else if Hint <> '' then
      Application.ActivateHint(ClientToScreen(Point(X, Y)), True);
  end
  else if Hint <> '' then
    Application.ActivateHint(ClientToScreen(Point(X, Y)), True);
end;

procedure TModernCalendarHeatmap.MouseDown(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  HitDate: TDateTime;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) and IsEnabled then
  begin
    if (not (csDesigning in ComponentState)) and TabStop and CanSetFocus then
      SetFocus;
    if DateAt(X, Y, HitDate) then
    begin
      FHasPressedDay := True;
      FPressedDay := Trunc(HitDate);
    end
    else
      FHasPressedDay := False;
  end
  else
    FHasPressedDay := False;
end;

procedure TModernCalendarHeatmap.MouseUp(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  HitDate: TDateTime;
  DayKey: Integer;
begin
  inherited MouseUp(Button, Shift, X, Y);
  if (Button = mbLeft) and IsEnabled and FHasPressedDay then
  begin
    if DateAt(X, Y, HitDate) then
    begin
      DayKey := Trunc(HitDate);
      if DayKey = FPressedDay then
      begin
        SelectDayInternal(True, DayKey, True);
        if Assigned(FOnDayClick) then
          FOnDayClick(Self, DayKey, GetValue(DayKey));
      end;
    end;
  end;
  FHasPressedDay := False;
end;

procedure TModernCalendarHeatmap.MouseLeave;
begin
  inherited MouseLeave;
  FHasPressedDay := False;
  SetHotDay(False, 0);
end;

procedure TModernCalendarHeatmap.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS;
end;

procedure TModernCalendarHeatmap.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := ParentColor or (Color = clNone);
end;

procedure TModernCalendarHeatmap.CMParentColorChanged(var Message: TLMessage);
begin
  inherited;
  ParentBackground := ParentColor or (Color = clNone);
  Invalidate;
end;

procedure TModernCalendarHeatmap.CMHintShow(var Message: TCMHintShow);
var
  HitDate: TDateTime;
  Tip: string;
begin
  if FShowCellHints then
  begin
    if DateAt(Message.HintInfo^.CursorPos.X, Message.HintInfo^.CursorPos.Y, HitDate) then
    begin
      Tip := DayHintText(HitDate);
      if Assigned(FOnDayHint) then
        FOnDayHint(Self, HitDate, GetValue(HitDate), Tip);
      Message.HintInfo^.HintStr := Tip;
      Message.HintInfo^.CursorRect := DateRect(HitDate);
      if Tip <> '' then
        Message.Result := 0;
    end
    else
      Message.HintInfo^.CursorRect := Types.Bounds(Message.HintInfo^.CursorPos.X,
        Message.HintInfo^.CursorPos.Y, 1, 1);
  end;
  inherited CMHintShow(TLMessage(Message));
end;

procedure TModernCalendarHeatmap.KeyDown(var Key: Word; Shift: TShiftState);
var
  MinD, MaxD, TargetDay, WeekStep, DayStep: Integer;
  Horizontal, RTL: Boolean;
begin
  inherited KeyDown(Key, Shift);
  if not IsEnabled then
    Exit;

  GetEffectiveRange(MinD, MaxD);
  Horizontal := FOrientation = mchoHorizontal;
  RTL := UseRightToLeftAlignment;

  WeekStep := 7;
  if FReverseWeeks then
    WeekStep := -WeekStep;
  if Horizontal and RTL then
    WeekStep := -WeekStep;

  DayStep := 1;
  if FReverseDays then
    DayStep := -DayStep;
  if (not Horizontal) and RTL then
    DayStep := -DayStep;

  case Key of
    VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN:
      begin
        if not FHasSelectedDay then
          TargetDay := MaxD
        else
        begin
          TargetDay := FSelectedDay;
          if Horizontal then
          begin
            case Key of
              VK_LEFT: Dec(TargetDay, WeekStep);
              VK_RIGHT: Inc(TargetDay, WeekStep);
              VK_UP: Dec(TargetDay, DayStep);
              VK_DOWN: Inc(TargetDay, DayStep);
            end;
          end
          else
          begin
            case Key of
              VK_LEFT: Dec(TargetDay, DayStep);
              VK_RIGHT: Inc(TargetDay, DayStep);
              VK_UP: Dec(TargetDay, WeekStep);
              VK_DOWN: Inc(TargetDay, WeekStep);
            end;
          end;
        end;
        TargetDay := EnsureRange(TargetDay, MinD, MaxD);
        SelectDayInternal(True, TargetDay, True);
        Key := 0;
      end;
    VK_HOME:
      begin
        SelectDayInternal(True, MinD, True);
        Key := 0;
      end;
    VK_END:
      begin
        SelectDayInternal(True, MaxD, True);
        Key := 0;
      end;
    VK_RETURN, VK_SPACE:
      begin
        if not FHasSelectedDay then
          SelectDayInternal(True, MaxD, True);
        if FHasSelectedDay and Assigned(FOnDayClick) then
          FOnDayClick(Self, FSelectedDay, GetValue(FSelectedDay));
        Key := 0;
      end;
  end;
end;

procedure TModernCalendarHeatmap.DoEnter;
begin
  inherited DoEnter;
  Invalidate;
end;

procedure TModernCalendarHeatmap.DoExit;
begin
  inherited DoExit;
  Invalidate;
end;

procedure TModernCalendarHeatmap.EnabledChanged;
begin
  inherited EnabledChanged;
  if not IsEnabled then
  begin
    FHasHotDay := False;
    FHasPressedDay := False;
  end;
  Invalidate;
end;

procedure TModernCalendarHeatmap.Paint;
var
  Layout: TCalendarHeatmapLayout;
  Palette: TModernTheme;
  ParentBg, SurfaceInk, FrameFillInk, FrameBackdropInk, FrameBorderInk, LabelInk, CellFill, CellStroke: TColor;
  HoverStroke, SelectStroke, FocusStroke: TColor;
  CanvasScale: Double;
  FrameRadius, Pitch, StrokeW, FocusStrokeW, I: Integer;
  DayKey, Slot, WeekIdx, DayIdx, VisWeek, VisDay, Col, Row: Integer;
  Horizontal, RTL, IsSelected, IsHot, DrawFocus, HasParentSurface, HasExplicitColor: Boolean;
  CellR: TRect;
  Style: TTextStyle;
  TileCache: TRoundedTileCache;
begin
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;

  Canvas.Font.Assign(Font);
  ComputeCalendarLayout(Self, Canvas, ClientWidth, ClientHeight, False, Layout);

  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  ParentBg := ColorToRGB(ModernParentSurfaceColor(Self));
  SurfaceInk := EffectiveSurfaceColor;
  CanvasScale := EffectiveCanvasScale;
  HasParentSurface := ModernHasCustomParentSurface(Self) or
    (ParentColor and (Color <> clDefault) and (Color <> clBtnFace) and (Color <> clNone));
  HasExplicitColor := (not ParentColor) and (Color <> clNone);

  if FShowBorder then
  begin
    FrameBorderInk := EffectiveBorderColor(Palette);
    if FRoundedCorners then
      FrameRadius := Math.Min(Math.Max(0, ScaleLogical(FBorderCornerRadius)),
        Math.Min(ClientWidth, ClientHeight) div 2)
    else
      FrameRadius := 0;
    if HasParentSurface then
    begin
      PaintModernSurface(Canvas, ClientRect, ParentBg);
      FrameBackdropInk := ParentBg;
    end
    else
      FrameBackdropInk := clNone;
    if HasExplicitColor or (Palette <> nil) or HasParentSurface then
      FrameFillInk := SurfaceInk
    else
      FrameFillInk := clNone;
    DrawModernRoundedRect(Canvas, ClientRect, FrameRadius, Layout.BorderW,
      FrameFillInk, FrameBorderInk, FrameBackdropInk, CanvasScale);
  end
  else if HasExplicitColor or HasParentSurface then
    PaintModernSurface(Canvas, ClientRect, SurfaceInk);

  LabelInk := EffectiveTextColor(Palette);
  HoverStroke := EffectiveHoverBorderColor(Palette);
  SelectStroke := EffectiveSelectionBorderColor(Palette);
  if Palette <> nil then
    FocusStroke := Palette.FocusColor
  else
    FocusStroke := clHighlight;

  Horizontal := FOrientation = mchoHorizontal;
  RTL := UseRightToLeftAlignment;
  Pitch := Layout.CellSize + Layout.CellSpacing;
  StrokeW := Math.Max(1, ScaleLogical(1));
  FocusStrokeW := Math.Max(1, ScaleLogical(2));
  DrawFocus := IsEnabled and FShowFocusBorder and IsFocusedForPaint;

  // Draw month labels.
  if FShowMonthLabels and (Length(Layout.MonthLabels) > 0) then
  begin
    Canvas.Font.Assign(Font);
    Canvas.Font.Color := LabelInk;
    Canvas.Brush.Style := bsClear;
    Style := Canvas.TextStyle;
    Style.Layout := tlCenter;
    Style.SingleLine := True;
    Style.Clipping := True;
    Style.ShowPrefix := False;
    Style.Opaque := False;
    if Horizontal then
      Style.Alignment := taLeftJustify
    else if RTL then
      Style.Alignment := taLeftJustify
    else
      Style.Alignment := taRightJustify;

    for I := 0 to High(Layout.MonthLabels) do
      Canvas.TextRect(Layout.MonthLabels[I].Rect, Layout.MonthLabels[I].Rect.Left,
        Layout.MonthLabels[I].Rect.Top, Layout.MonthLabels[I].Text, Style);
  end;

  // Draw weekday labels.
  if (FWeekdayLabels <> mchwNone) and (Length(Layout.WeekdayLabels) > 0) then
  begin
    Canvas.Font.Assign(Font);
    Canvas.Font.Color := LabelInk;
    Canvas.Brush.Style := bsClear;
    Style := Canvas.TextStyle;
    Style.Layout := tlCenter;
    Style.SingleLine := True;
    Style.Clipping := True;
    Style.ShowPrefix := False;
    Style.Opaque := False;
    if not Horizontal then
      Style.Alignment := taCenter
    else if RTL then
      Style.Alignment := taLeftJustify
    else
      Style.Alignment := taRightJustify;

    for I := 0 to High(Layout.WeekdayLabels) do
      Canvas.TextRect(Layout.WeekdayLabels[I].Rect, Layout.WeekdayLabels[I].Rect.Left,
        Layout.WeekdayLabels[I].Rect.Top, Layout.WeekdayLabels[I].Text, Style);
  end;

  // Draw day cells with cached anti-aliased rounded tiles.
  TileCacheInit(TileCache);
  try
    for DayKey := Layout.MinDay to Layout.MaxDay do
    begin
      Slot := DayKey - Layout.GridOriginDay;
      WeekIdx := Slot div 7;
      DayIdx := Slot mod 7;

      if FReverseWeeks then
        VisWeek := Layout.WeekCount - 1 - WeekIdx
      else
        VisWeek := WeekIdx;
      if Horizontal and RTL then
        VisWeek := Layout.WeekCount - 1 - VisWeek;

      if FReverseDays then
        VisDay := 6 - DayIdx
      else
        VisDay := DayIdx;
      if (not Horizontal) and RTL then
        VisDay := 6 - VisDay;

      if Horizontal then
      begin
        Col := VisWeek;
        Row := VisDay;
      end
      else
      begin
        Col := VisDay;
        Row := VisWeek;
      end;

      CellR := Bounds(
        Layout.GridLeft + Col * Pitch,
        Layout.GridTop + Row * Pitch,
        Layout.CellSize,
        Layout.CellSize
      );

      CellFill := EffectiveDayColor(DayKey);
      if not IsEnabled then
        CellFill := BlendColors(CellFill, SurfaceInk, 45);

      IsSelected := FHasSelectedDay and (FSelectedDay = DayKey);
      IsHot := IsEnabled and FHasHotDay and (FHotDay = DayKey);

      if IsSelected and DrawFocus then
      begin
        CellStroke := FocusStroke;
        TileCacheDraw(TileCache, Canvas, CellR, Layout.CornerRadius, FocusStrokeW,
          CellFill, CellStroke, clNone, CanvasScale);
      end
      else if IsSelected then
      begin
        CellStroke := SelectStroke;
        TileCacheDraw(TileCache, Canvas, CellR, Layout.CornerRadius, StrokeW,
          CellFill, CellStroke, clNone, CanvasScale);
      end
      else if IsHot then
      begin
        CellStroke := HoverStroke;
        TileCacheDraw(TileCache, Canvas, CellR, Layout.CornerRadius, StrokeW,
          CellFill, CellStroke, clNone, CanvasScale);
      end
      else if FCellBorderColor <> clNone then
      begin
        CellStroke := FCellBorderColor;
        TileCacheDraw(TileCache, Canvas, CellR, Layout.CornerRadius, StrokeW,
          CellFill, CellStroke, clNone, CanvasScale);
      end
      else
        TileCacheDraw(TileCache, Canvas, CellR, Layout.CornerRadius, 0,
          CellFill, clNone, clNone, CanvasScale);
    end;

    // Draw legend (Less [0][1][2][3][4] More).
    if FShowLegend then
    begin
      Canvas.Font.Assign(Font);
      Canvas.Font.Color := LabelInk;
      Canvas.Brush.Style := bsClear;
      Style := Canvas.TextStyle;
      Style.Alignment := taLeftJustify;
      Style.Layout := tlCenter;
      Style.SingleLine := True;
      Style.Clipping := True;
      Style.ShowPrefix := False;
      Style.Opaque := False;

      if (FLessCaption <> '') and (Layout.LessRect.Right > Layout.LessRect.Left) then
        Canvas.TextRect(Layout.LessRect, Layout.LessRect.Left, Layout.LessRect.Top,
          FLessCaption, Style);

      for I := 0 to 4 do
      begin
        CellFill := EffectiveLevelColor(I);
        if not IsEnabled then
          CellFill := BlendColors(CellFill, SurfaceInk, 45);
        if FCellBorderColor <> clNone then
          TileCacheDraw(TileCache, Canvas, Layout.SwatchRects[I],
            Math.Min(Layout.CornerRadius, Layout.SwatchSize div 2), StrokeW,
            CellFill, FCellBorderColor, clNone, CanvasScale)
        else
          TileCacheDraw(TileCache, Canvas, Layout.SwatchRects[I],
            Math.Min(Layout.CornerRadius, Layout.SwatchSize div 2), 0,
            CellFill, clNone, clNone, CanvasScale);
      end;

      if (FMoreCaption <> '') and (Layout.MoreRect.Right > Layout.MoreRect.Left) then
        Canvas.TextRect(Layout.MoreRect, Layout.MoreRect.Left, Layout.MoreRect.Top,
          FMoreCaption, Style);
    end;
  finally
    TileCacheFree(TileCache);
  end;

  // Draw subtle outer focus border if focused without a selected cell.
  if DrawFocus and (not FHasSelectedDay) then
  begin
    FrameRadius := 0;
    if FShowBorder and FRoundedCorners then
      FrameRadius := Math.Min(Math.Max(0, ScaleLogical(FBorderCornerRadius)),
        Math.Min(ClientWidth, ClientHeight) div 2)
    else
      FrameRadius := Math.Min(ScaleLogical(4), Math.Min(ClientWidth, ClientHeight) div 2);
    DrawModernRoundedRect(Canvas, ClientRect, FrameRadius, FocusStrokeW,
      clNone, FocusStroke, clNone, CanvasScale);
  end;
end;

end.
