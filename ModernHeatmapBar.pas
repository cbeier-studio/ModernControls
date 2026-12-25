unit ModernHeatmapBar;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Types, LCLType, LMessages,
  Forms, ModernThemeManager;

type
  TModernHeatmapBar = class;
  TModernHeatmapBarItem = class;

  TModernHeatmapBarOrientation = (mhboHorizontal, mhboVertical);
  TModernHeatmapBarLabelPosition = (mhlpAfter, mhlpBefore, mhlpInside);
  TModernHeatmapBarColorScheme = (mhbcGreen, mhbcBlue, mhbcOrange,
    mhbcPurple, mhbcRed, mhbcAccent);
  TModernHeatmapBarScaleMode = (mhbsDiscrete, mhbsContinuous);

  TModernHeatmapBarBlockEvent = procedure(Sender: TObject;
    Index: Integer; Item: TModernHeatmapBarItem) of object;
  TModernHeatmapBarBlockHintEvent = procedure(Sender: TObject;
    Index: Integer; Item: TModernHeatmapBarItem; var HintText: string) of object;
  TModernHeatmapBarBlockColorEvent = procedure(Sender: TObject;
    Index: Integer; AValue: Double; ALevel: Integer;
    var BlockColor: TColor) of object;

  TModernHeatmapBarItem = class(TCollectionItem)
  private
    FCaption: string;
    FValue: Double;
    FHint: string;
    FColor: TColor;
    FTag: PtrInt;
    function StoreValue: Boolean;
    procedure SetCaption(const AValue: string);
    procedure SetValue(AValue: Double);
    procedure SetHint(const AValue: string);
    procedure SetColor(AValue: TColor);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(ACollection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property Value: Double read FValue write SetValue stored StoreValue;
    property Hint: string read FHint write SetHint;
    property Color: TColor read FColor write SetColor default clDefault;
    property Tag: PtrInt read FTag write FTag default 0;
  end;

  TModernHeatmapBarItems = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TModernHeatmapBarItem;
    procedure SetItem(Index: Integer; Value: TModernHeatmapBarItem);
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TModernHeatmapBar);
    function Add: TModernHeatmapBarItem;
    function AddBlock(const ACaption: string; AValue: Double;
      const AHint: string = ''; AColor: TColor = clDefault): TModernHeatmapBarItem;
    property Items[Index: Integer]: TModernHeatmapBarItem read GetItem write SetItem; default;
  end;

  TModernHeatmapBar = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FItems: TModernHeatmapBarItems;
    FBlockCount: Integer;
    FOrientation: TModernHeatmapBarOrientation;
    FReverse: Boolean;
    FLabelPosition: TModernHeatmapBarLabelPosition;
    FBlockWidth: Integer;
    FBlockHeight: Integer;
    FBlockSpacing: Integer;
    FCornerRadius: Integer;
    FPadding: Integer;
    FStretchBlocks: Boolean;
    FShowLabels: Boolean;
    FShowValues: Boolean;
    FShowLegend: Boolean;
    FLessCaption: string;
    FMoreCaption: string;
    FShowBlockHints: Boolean;
    FShowBorder: Boolean;
    FRoundedCorners: Boolean;
    FBorderCornerRadius: Integer;
    FShowFocusBorder: Boolean;
    FMaxValue: Double;
    FScaleMode: TModernHeatmapBarScaleMode;
    FColorScheme: TModernHeatmapBarColorScheme;
    FEmptyColor: TColor;
    FLevel1Color: TColor;
    FLevel2Color: TColor;
    FLevel3Color: TColor;
    FLevel4Color: TColor;
    FBorderColor: TColor;
    FBlockBorderColor: TColor;
    FHoverBorderColor: TColor;
    FSelectionBorderColor: TColor;
    FDisplayFormat: string;
    FHotIndex: Integer;
    FPressedIndex: Integer;
    FSelectedIndex: Integer;
    FUpdateCount: Integer;
    FMetricsPending: Boolean;
    FPaintPending: Boolean;
    FOnBlockClick: TModernHeatmapBarBlockEvent;
    FOnBlockHint: TModernHeatmapBarBlockHintEvent;
    FOnGetBlockColor: TModernHeatmapBarBlockColorEvent;
    FOnSelectionChange: TNotifyEvent;

    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    function GetBlockCount: Integer;
    procedure SetBlockCount(AValue: Integer);
    function StoreBlockCount: Boolean;
    function StoreMaxValue: Boolean;
    function StoreLessCaption: Boolean;
    function StoreMoreCaption: Boolean;
    procedure SetItems(AValue: TModernHeatmapBarItems);
    procedure SetOrientation(AValue: TModernHeatmapBarOrientation);
    procedure SetReverse(AValue: Boolean);
    procedure SetLabelPosition(AValue: TModernHeatmapBarLabelPosition);
    procedure SetBlockWidth(AValue: Integer);
    procedure SetBlockHeight(AValue: Integer);
    procedure SetBlockSpacing(AValue: Integer);
    procedure SetCornerRadius(AValue: Integer);
    procedure SetPadding(AValue: Integer);
    procedure SetStretchBlocks(AValue: Boolean);
    procedure SetShowLabels(AValue: Boolean);
    procedure SetShowValues(AValue: Boolean);
    procedure SetShowLegend(AValue: Boolean);
    procedure SetLessCaption(const AValue: string);
    procedure SetMoreCaption(const AValue: string);
    procedure SetShowBlockHints(AValue: Boolean);
    procedure SetShowBorder(AValue: Boolean);
    procedure SetRoundedCorners(AValue: Boolean);
    procedure SetBorderCornerRadius(AValue: Integer);
    procedure SetShowFocusBorder(AValue: Boolean);
    procedure SetMaxValue(AValue: Double);
    procedure SetScaleMode(AValue: TModernHeatmapBarScaleMode);
    procedure SetColorScheme(AValue: TModernHeatmapBarColorScheme);
    procedure SetEmptyColor(AValue: TColor);
    procedure SetLevel1Color(AValue: TColor);
    procedure SetLevel2Color(AValue: TColor);
    procedure SetLevel3Color(AValue: TColor);
    procedure SetLevel4Color(AValue: TColor);
    procedure SetBorderColor(AValue: TColor);
    procedure SetBlockBorderColor(AValue: TColor);
    procedure SetHoverBorderColor(AValue: TColor);
    procedure SetSelectionBorderColor(AValue: TColor);
    procedure SetDisplayFormat(const AValue: string);
    procedure SetSelectedIndex(AValue: Integer);

    function GetValueProp(Index: Integer): Double;
    procedure SetValueProp(Index: Integer; AValue: Double);
    function GetLabelProp(Index: Integer): string;
    procedure SetLabelProp(Index: Integer; const AValue: string);
    function GetMaxDataValue: Double;
    function GetTotalDataValue: Double;

    procedure EnsureItems(ACount: Integer);
    function ItemAtOrNil(Index: Integer): TModernHeatmapBarItem;
    function EffectiveMaxScale: Double;
    function EffectiveSurfaceColor: TColor;
    function EffectiveBorderColor(APalette: TModernTheme): TColor;
    function EffectiveHoverBorderColor(APalette: TModernTheme): TColor;
    function EffectiveSelectionBorderColor(APalette: TModernTheme): TColor;
    function EffectiveTextColor(APalette: TModernTheme): TColor;
    function ScaleLogical(AValue: Integer): Integer;
    function FormatValue(AValue: Double): string;
    procedure ItemsChanged;
    procedure MetricsChanged;
    procedure AppearanceChanged;
    procedure SetHotIndex(AValue: Integer);
    procedure SelectIndexInternal(AIndex: Integer; Notify: Boolean);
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
    destructor Destroy; override;
    procedure BeginUpdate;
    procedure EndUpdate;
    procedure SetValues(const AValues: array of Double);
    procedure SetLabels(const ALabels: array of string);
    procedure ClearValues;
    procedure SetLevelColors(AEmpty, ALevel1, ALevel2, ALevel3, ALevel4: TColor);
    procedure ResetColors;
    function BlockAt(X, Y: Integer): Integer;
    function BlockRect(Index: Integer): TRect;
    function ValueLevel(AValue: Double): Integer;
    function EffectiveLevelColor(ALevel: Integer): TColor;
    function EffectiveBlockColor(Index: Integer): TColor;
    function BlockHintText(Index: Integer): string;

    property MaxDataValue: Double read GetMaxDataValue;
    property TotalDataValue: Double read GetTotalDataValue;
    property HotIndex: Integer read FHotIndex;
    property Values[Index: Integer]: Double read GetValueProp write SetValueProp; default;
    property Labels[Index: Integer]: string read GetLabelProp write SetLabelProp;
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

    property Items: TModernHeatmapBarItems read FItems write SetItems;
    property BlockCount: Integer read GetBlockCount write SetBlockCount stored StoreBlockCount;
    property Orientation: TModernHeatmapBarOrientation read FOrientation
      write SetOrientation default mhboHorizontal;
    property Reverse: Boolean read FReverse write SetReverse default False;
    property LabelPosition: TModernHeatmapBarLabelPosition read FLabelPosition
      write SetLabelPosition default mhlpAfter;
    property BlockWidth: Integer read FBlockWidth write SetBlockWidth default 18;
    property BlockHeight: Integer read FBlockHeight write SetBlockHeight default 18;
    property BlockSpacing: Integer read FBlockSpacing write SetBlockSpacing default 3;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 3;
    property Padding: Integer read FPadding write SetPadding default 4;
    property StretchBlocks: Boolean read FStretchBlocks write SetStretchBlocks default False;
    property ShowLabels: Boolean read FShowLabels write SetShowLabels default True;
    property ShowValues: Boolean read FShowValues write SetShowValues default False;
    property ShowLegend: Boolean read FShowLegend write SetShowLegend default False;
    property LessCaption: string read FLessCaption write SetLessCaption stored StoreLessCaption;
    property MoreCaption: string read FMoreCaption write SetMoreCaption stored StoreMoreCaption;
    property ShowBlockHints: Boolean read FShowBlockHints write SetShowBlockHints default True;
    property ShowBorder: Boolean read FShowBorder write SetShowBorder default False;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property BorderCornerRadius: Integer read FBorderCornerRadius
      write SetBorderCornerRadius default 6;
    property ShowFocusBorder: Boolean read FShowFocusBorder write SetShowFocusBorder default True;
    property MaxValue: Double read FMaxValue write SetMaxValue stored StoreMaxValue;
    property ScaleMode: TModernHeatmapBarScaleMode read FScaleMode
      write SetScaleMode default mhbsDiscrete;
    property ColorScheme: TModernHeatmapBarColorScheme read FColorScheme
      write SetColorScheme default mhbcGreen;
    property EmptyColor: TColor read FEmptyColor write SetEmptyColor default clDefault;
    property Level1Color: TColor read FLevel1Color write SetLevel1Color default clDefault;
    property Level2Color: TColor read FLevel2Color write SetLevel2Color default clDefault;
    property Level3Color: TColor read FLevel3Color write SetLevel3Color default clDefault;
    property Level4Color: TColor read FLevel4Color write SetLevel4Color default clDefault;
    property BorderColor: TColor read FBorderColor write SetBorderColor default clDefault;
    property BlockBorderColor: TColor read FBlockBorderColor write SetBlockBorderColor default clNone;
    property HoverBorderColor: TColor read FHoverBorderColor write SetHoverBorderColor default clDefault;
    property SelectionBorderColor: TColor read FSelectionBorderColor
      write SetSelectionBorderColor default clDefault;
    property DisplayFormat: string read FDisplayFormat write SetDisplayFormat;
    property SelectedIndex: Integer read FSelectedIndex write SetSelectedIndex default -1;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;

    property OnBlockClick: TModernHeatmapBarBlockEvent read FOnBlockClick write FOnBlockClick;
    property OnBlockHint: TModernHeatmapBarBlockHintEvent read FOnBlockHint write FOnBlockHint;
    property OnGetBlockColor: TModernHeatmapBarBlockColorEvent read FOnGetBlockColor
      write FOnGetBlockColor;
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
  Math, LCLIntf, LazUTF8, FPImage, GraphType, IntfGraphics, ModernButton;

const
  DefaultBlockCount = 12;
  DefaultBlockWidth = 18;
  DefaultBlockHeight = 18;
  DefaultBlockSpacing = 3;
  DefaultCornerRadius = 3;
  DefaultPadding = 4;
  DefaultBorderCornerRadius = 6;
  DefaultLessCaption = 'Less';
  DefaultMoreCaption = 'More';
  SamplesPerAxis = 4;
  SampleCount = SamplesPerAxis * SamplesPerAxis;

  LightSchemeColors: array[TModernHeatmapBarColorScheme, 1..4] of TColor = (
    ($A8E99B, $63C440, $4EA130, $396E21), // Green
    ($FFE3B6, $FFAE54, $DA6909, $69300A), // Blue
    ($B3E1FF, $66B5FF, $1F7CE8, $0E479E), // Orange
    ($FCD4E8, $F79CC8, $DF5082, $93274F), // Purple
    ($D5D1FF, $8E81FF, $3B34DC, $24188B), // Red
    ($A8E99B, $63C440, $4EA130, $396E21)  // Accent (dynamic)
  );

  DarkSchemeColors: array[TModernHeatmapBarColorScheme, 1..4] of TColor = (
    ($29440E, $326D00, $41A626, $53D339), // Green
    ($5A3012, $9A571A, $ED8A2F, $FFBA66), // Blue
    ($123059, $195499, $2A82E0, $5EB4FF), // Orange
    ($5A243C, $9C3F67, $ED6EA1, $FFA3C9), // Purple
    ($241E5C, $3B329E, $584FE8, $8880FF), // Red
    ($29440E, $326D00, $41A626, $53D339)  // Accent (dynamic)
  );

type
  THeatmapBarLayout = record
    Count: Integer;
    BorderW: Integer;
    Pad: Integer;
    BlockSpacing: Integer;
    CornerRadius: Integer;
    HasLabels: Boolean;
    BlocksBounds: TRect;
    BlockRects: array of TRect;
    LabelRects: array of TRect;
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
  end;

  TBarTileEntry = record
    W, H, Radius, StrokeW: Integer;
    FillColor, StrokeColor: TColor;
    Bitmap: TBitmap;
  end;

  TBarTileCache = record
    Entries: array of TBarTileEntry;
    Count: Integer;
  end;

function SanitizeNonNegative(AValue: Double): Double;
begin
  if IsNan(AValue) or IsInfinite(AValue) or (AValue < 0.0) then
    Result := 0.0
  else
    Result := AValue;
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

function CreateBarTileImage(AWidth, AHeight: Integer): TLazIntfImage;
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

function RenderBarTileBitmap(W, H, Radius, StrokeW: Integer;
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

  Image := CreateBarTileImage(PixW, PixH);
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

procedure BarTileCacheInit(out ACache: TBarTileCache);
begin
  ACache.Entries := nil;
  ACache.Count := 0;
end;

procedure BarTileCacheFree(var ACache: TBarTileCache);
var
  I: Integer;
begin
  for I := 0 to ACache.Count - 1 do
    ACache.Entries[I].Bitmap.Free;
  ACache.Entries := nil;
  ACache.Count := 0;
end;

procedure BarTileCacheDraw(var ACache: TBarTileCache; ACanvas: TCanvas;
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
    Bmp := RenderBarTileBitmap(W, H, Radius, StrokeW, FillColor, StrokeColor,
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

procedure ComputeBarLayout(Control: TModernHeatmapBar; ACanvas: TCanvas;
  AWidth, AHeight: Integer; ForPreferred: Boolean; out Layout: THeatmapBarLayout);
var
  Horizontal, RTL, EffReverse, OutsideLabels, LabelsOnLeft: Boolean;
  N, I, VisIdx, TextH, LabelGap, LegendGap, SwatchGap, LegendRowH: Integer;
  BlkW, BlkH, MaxLabelW, LabelBand, InnerW, InnerH, AvailLen, TotalLen: Integer;
  BaseSize, Rem, CurPos, SizeI, StartX, StartY, BlocksW, BlocksH: Integer;
  LessW, MoreW, SwatchesW, CurX, SwatchTop, TextTop: Integer;
  Cap: string;
  TextSz: TSize;
  Sizes: array of Integer;

  function MeasureText(const S: string): TSize;
  begin
    if ACanvas <> nil then
      Result := ACanvas.TextExtent(S)
    else
      Result := Size(UTF8Length(S) * Math.Max(5, Control.ScaleLogical(6)),
        Math.Max(10, Control.ScaleLogical(13)));
  end;

begin
  Layout := Default(THeatmapBarLayout);

  N := Control.BlockCount;
  Layout.Count := N;
  Horizontal := Control.Orientation = mhboHorizontal;
  RTL := Control.UseRightToLeftAlignment;
  if Horizontal then
    EffReverse := Control.Reverse xor RTL
  else
    EffReverse := Control.Reverse;

  if Control.ShowBorder then
    Layout.BorderW := Math.Max(1, Control.ScaleLogical(1))
  else
    Layout.BorderW := 0;
  Layout.Pad := Math.Max(0, Control.ScaleLogical(Control.Padding));
  LabelGap := Math.Max(2, Control.ScaleLogical(4));
  LegendGap := Math.Max(4, Control.ScaleLogical(8));
  SwatchGap := Math.Max(2, Control.ScaleLogical(4));

  BlkW := Math.Max(4, Control.ScaleLogical(Control.BlockWidth));
  BlkH := Math.Max(4, Control.ScaleLogical(Control.BlockHeight));
  if Control.BlockSpacing > 0 then
    Layout.BlockSpacing := Math.Max(1, Control.ScaleLogical(Control.BlockSpacing))
  else
    Layout.BlockSpacing := 0;

  TextSz := MeasureText('Ag');
  TextH := Math.Max(Control.ScaleLogical(12), TextSz.cy);

  MaxLabelW := 0;
  Layout.HasLabels := False;
  if Control.ShowLabels then
    for I := 0 to N - 1 do
    begin
      Cap := Control.Labels[I];
      if Cap <> '' then
      begin
        Layout.HasLabels := True;
        MaxLabelW := Math.Max(MaxLabelW, MeasureText(Cap).cx);
      end;
    end;

  OutsideLabels := Layout.HasLabels and (Control.LabelPosition <> mhlpInside);
  if OutsideLabels then
  begin
    if Horizontal then
      LabelBand := TextH + LabelGap
    else
      LabelBand := MaxLabelW + LabelGap;
  end
  else
    LabelBand := 0;

  Layout.SwatchSize := EnsureRange(Math.Min(BlkW, BlkH),
    Math.Max(6, Control.ScaleLogical(8)), Math.Max(10, Control.ScaleLogical(14)));
  LegendRowH := Math.Max(TextH, Layout.SwatchSize);
  if Control.ShowLegend then
  begin
    LessW := MeasureText(Control.LessCaption).cx;
    MoreW := MeasureText(Control.MoreCaption).cx;
    SwatchesW := 5 * Layout.SwatchSize + 4 * Layout.BlockSpacing;
    Layout.LegendWidth := SwatchesW;
    if LessW > 0 then
      Inc(Layout.LegendWidth, LessW + SwatchGap);
    if MoreW > 0 then
      Inc(Layout.LegendWidth, MoreW + SwatchGap);
    Layout.LegendHeight := LegendGap + LegendRowH;
  end
  else
  begin
    LessW := 0;
    MoreW := 0;
    Layout.LegendWidth := 0;
    Layout.LegendHeight := 0;
  end;

  Sizes := nil;
  SetLength(Layout.BlockRects, N);
  SetLength(Layout.LabelRects, N);
  SetLength(Sizes, N);

  if N > 0 then
  begin
    if (not ForPreferred) and Control.StretchBlocks and (AWidth > 0) and (AHeight > 0) then
    begin
      InnerW := AWidth - 2 * (Layout.BorderW + Layout.Pad);
      InnerH := AHeight - 2 * (Layout.BorderW + Layout.Pad);
      if Horizontal then
      begin
        AvailLen := Math.Max(N, InnerW);
        if (N > 1) and (Int64(Layout.BlockSpacing) * (N - 1) >= AvailLen) then
          Layout.BlockSpacing := 0;
        TotalLen := AvailLen - Layout.BlockSpacing * (N - 1);
      end
      else
      begin
        AvailLen := Math.Max(N, InnerH - Layout.LegendHeight);
        if (N > 1) and (Int64(Layout.BlockSpacing) * (N - 1) >= AvailLen) then
          Layout.BlockSpacing := 0;
        TotalLen := AvailLen - Layout.BlockSpacing * (N - 1);
      end;
      BaseSize := Math.Max(1, TotalLen div N);
      Rem := Math.Max(0, TotalLen - BaseSize * N);
      for VisIdx := 0 to N - 1 do
      begin
        Sizes[VisIdx] := BaseSize;
        if VisIdx < Rem then
          Inc(Sizes[VisIdx]);
      end;
    end
    else
    begin
      for VisIdx := 0 to N - 1 do
        if Horizontal then
          Sizes[VisIdx] := BlkW
        else
          Sizes[VisIdx] := BlkH;
    end;

    TotalLen := 0;
    for VisIdx := 0 to N - 1 do
      Inc(TotalLen, Sizes[VisIdx]);
    if N > 1 then
      Inc(TotalLen, (N - 1) * Layout.BlockSpacing);

    if Horizontal then
    begin
      BlocksW := TotalLen;
      BlocksH := BlkH;
      StartX := Layout.BorderW + Layout.Pad;
      if OutsideLabels and (Control.LabelPosition = mhlpBefore) then
        StartY := Layout.BorderW + Layout.Pad + LabelBand
      else
        StartY := Layout.BorderW + Layout.Pad;

      Layout.BlocksBounds := Bounds(StartX, StartY, BlocksW, BlocksH);
      CurPos := StartX;
      for VisIdx := 0 to N - 1 do
      begin
        if EffReverse then
          I := N - 1 - VisIdx
        else
          I := VisIdx;
        SizeI := Sizes[VisIdx];
        Layout.BlockRects[I] := Bounds(CurPos, StartY, SizeI, BlkH);
        if OutsideLabels then
        begin
          if Control.LabelPosition = mhlpBefore then
            Layout.LabelRects[I] := Rect(CurPos - Layout.BlockSpacing div 2,
              Layout.BorderW + Layout.Pad,
              CurPos + SizeI + (Layout.BlockSpacing - Layout.BlockSpacing div 2),
              Layout.BorderW + Layout.Pad + TextH)
          else
            Layout.LabelRects[I] := Rect(CurPos - Layout.BlockSpacing div 2,
              StartY + BlkH + LabelGap,
              CurPos + SizeI + (Layout.BlockSpacing - Layout.BlockSpacing div 2),
              StartY + BlkH + LabelGap + TextH);
        end
        else
          Layout.LabelRects[I] := Layout.BlockRects[I];
        Inc(CurPos, SizeI + Layout.BlockSpacing);
      end;

      Layout.ContentWidth := Math.Max(BlocksW, Layout.LegendWidth) +
        2 * (Layout.BorderW + Layout.Pad);
      Layout.ContentHeight := BlocksH + LabelBand + Layout.LegendHeight +
        2 * (Layout.BorderW + Layout.Pad);
    end
    else
    begin
      BlocksW := BlkW;
      BlocksH := TotalLen;
      LabelsOnLeft := (Control.LabelPosition = mhlpBefore) xor RTL;
      if OutsideLabels and LabelsOnLeft then
        StartX := Layout.BorderW + Layout.Pad + LabelBand
      else
        StartX := Layout.BorderW + Layout.Pad;
      StartY := Layout.BorderW + Layout.Pad;

      Layout.BlocksBounds := Bounds(StartX, StartY, BlocksW, BlocksH);
      CurPos := StartY;
      for VisIdx := 0 to N - 1 do
      begin
        if EffReverse then
          I := N - 1 - VisIdx
        else
          I := VisIdx;
        SizeI := Sizes[VisIdx];
        Layout.BlockRects[I] := Bounds(StartX, CurPos, BlkW, SizeI);
        if OutsideLabels then
        begin
          if LabelsOnLeft then
            Layout.LabelRects[I] := Rect(Layout.BorderW + Layout.Pad, CurPos,
              StartX - LabelGap, CurPos + SizeI)
          else
            Layout.LabelRects[I] := Rect(StartX + BlkW + LabelGap, CurPos,
              StartX + BlkW + LabelGap + MaxLabelW, CurPos + SizeI);
        end
        else
          Layout.LabelRects[I] := Layout.BlockRects[I];
        Inc(CurPos, SizeI + Layout.BlockSpacing);
      end;

      Layout.ContentWidth := Math.Max(BlocksW + LabelBand, Layout.LegendWidth) +
        2 * (Layout.BorderW + Layout.Pad);
      Layout.ContentHeight := BlocksH + Layout.LegendHeight +
        2 * (Layout.BorderW + Layout.Pad);
    end;

    SizeI := Sizes[0];
    if Horizontal then
      Layout.CornerRadius := Math.Min(Math.Max(0, Control.ScaleLogical(Control.CornerRadius)),
        Math.Min(SizeI, BlkH) div 2)
    else
      Layout.CornerRadius := Math.Min(Math.Max(0, Control.ScaleLogical(Control.CornerRadius)),
        Math.Min(BlkW, SizeI) div 2);
  end
  else
  begin
    Layout.BlocksBounds := Bounds(Layout.BorderW + Layout.Pad,
      Layout.BorderW + Layout.Pad, 0, 0);
    Layout.ContentWidth := Math.Max(BlkW, Layout.LegendWidth) +
      2 * (Layout.BorderW + Layout.Pad);
    Layout.ContentHeight := BlkH + Layout.LegendHeight +
      2 * (Layout.BorderW + Layout.Pad);
  end;

  if Control.ShowLegend then
  begin
    if Horizontal and OutsideLabels and (Control.LabelPosition = mhlpAfter) then
      Layout.LegendTop := Layout.BlocksBounds.Bottom + LabelBand + LegendGap
    else
      Layout.LegendTop := Layout.BlocksBounds.Bottom + LegendGap;

    if RTL then
      Layout.LegendLeft := Layout.BorderW + Layout.Pad
    else
      Layout.LegendLeft := Math.Max(Layout.BorderW + Layout.Pad,
        Layout.BlocksBounds.Right - Layout.LegendWidth);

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
        Inc(CurX, Layout.BlockSpacing);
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

{ TModernHeatmapBarItem }

constructor TModernHeatmapBarItem.Create(ACollection: TCollection);
begin
  FColor := clDefault;
  inherited Create(ACollection);
end;

procedure TModernHeatmapBarItem.Assign(Source: TPersistent);
var
  Src: TModernHeatmapBarItem;
begin
  if Source is TModernHeatmapBarItem then
  begin
    Src := TModernHeatmapBarItem(Source);
    FCaption := Src.Caption;
    FValue := Src.Value;
    FHint := Src.Hint;
    FColor := Src.Color;
    FTag := Src.Tag;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;

function TModernHeatmapBarItem.GetDisplayName: string;
begin
  if FCaption <> '' then
    Result := FCaption
  else
    Result := inherited GetDisplayName;
end;

function TModernHeatmapBarItem.StoreValue: Boolean;
begin
  Result := FValue <> 0.0;
end;

procedure TModernHeatmapBarItem.SetCaption(const AValue: string);
begin
  if FCaption = AValue then
    Exit;
  FCaption := AValue;
  Changed(False);
end;

procedure TModernHeatmapBarItem.SetValue(AValue: Double);
begin
  AValue := SanitizeNonNegative(AValue);
  if FValue = AValue then
    Exit;
  FValue := AValue;
  Changed(False);
end;

procedure TModernHeatmapBarItem.SetHint(const AValue: string);
begin
  if FHint = AValue then
    Exit;
  FHint := AValue;
  Changed(False);
end;

procedure TModernHeatmapBarItem.SetColor(AValue: TColor);
begin
  if FColor = AValue then
    Exit;
  FColor := AValue;
  Changed(False);
end;

{ TModernHeatmapBarItems }

constructor TModernHeatmapBarItems.Create(AOwner: TModernHeatmapBar);
begin
  inherited Create(AOwner, TModernHeatmapBarItem);
end;

function TModernHeatmapBarItems.GetItem(Index: Integer): TModernHeatmapBarItem;
begin
  Result := TModernHeatmapBarItem(inherited Items[Index]);
end;

procedure TModernHeatmapBarItems.SetItem(Index: Integer; Value: TModernHeatmapBarItem);
begin
  inherited Items[Index] := Value;
end;

function TModernHeatmapBarItems.Add: TModernHeatmapBarItem;
begin
  Result := TModernHeatmapBarItem(inherited Add);
end;

function TModernHeatmapBarItems.AddBlock(const ACaption: string; AValue: Double;
  const AHint: string; AColor: TColor): TModernHeatmapBarItem;
begin
  BeginUpdate;
  try
    Result := Add;
    Result.Caption := ACaption;
    Result.Value := AValue;
    Result.Hint := AHint;
    Result.Color := AColor;
  finally
    EndUpdate;
  end;
end;

procedure TModernHeatmapBarItems.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if GetOwner is TModernHeatmapBar then
    TModernHeatmapBar(GetOwner).ItemsChanged;
end;

{ TModernHeatmapBar }

class function TModernHeatmapBar.GetControlClassDefaultSize: TSize;
begin
  Result := Size(260, 44);
end;

constructor TModernHeatmapBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csAcceptsControls, csOpaque];
  FItems := TModernHeatmapBarItems.Create(Self);
  FBlockCount := DefaultBlockCount;
  FOrientation := mhboHorizontal;
  FLabelPosition := mhlpAfter;
  FBlockWidth := DefaultBlockWidth;
  FBlockHeight := DefaultBlockHeight;
  FBlockSpacing := DefaultBlockSpacing;
  FCornerRadius := DefaultCornerRadius;
  FPadding := DefaultPadding;
  FStretchBlocks := False;
  FShowLabels := True;
  FShowValues := False;
  FShowLegend := False;
  FLessCaption := DefaultLessCaption;
  FMoreCaption := DefaultMoreCaption;
  FShowBlockHints := True;
  FShowBorder := False;
  FRoundedCorners := True;
  FBorderCornerRadius := DefaultBorderCornerRadius;
  FShowFocusBorder := True;
  FScaleMode := mhbsDiscrete;
  FColorScheme := mhbcGreen;
  FEmptyColor := clDefault;
  FLevel1Color := clDefault;
  FLevel2Color := clDefault;
  FLevel3Color := clDefault;
  FLevel4Color := clDefault;
  FBorderColor := clDefault;
  FBlockBorderColor := clNone;
  FHoverBorderColor := clDefault;
  FSelectionBorderColor := clDefault;
  FHotIndex := -1;
  FPressedIndex := -1;
  FSelectedIndex := -1;
  Color := clDefault;
  ParentColor := True;
  ParentBackground := True;
  ParentShowHint := False;
  ShowHint := True;
  TabStop := True;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

destructor TModernHeatmapBar.Destroy;
begin
  FreeAndNil(FItems);
  inherited Destroy;
end;

procedure TModernHeatmapBar.BeginUpdate;
begin
  Inc(FUpdateCount);
  FItems.BeginUpdate;
end;

procedure TModernHeatmapBar.EndUpdate;
var
  NeedMetrics, NeedPaint: Boolean;
begin
  if FUpdateCount = 0 then
    Exit;
  Dec(FUpdateCount);
  try
    FItems.EndUpdate;
  finally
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
end;

function TModernHeatmapBar.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernHeatmapBar.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

function TModernHeatmapBar.GetBlockCount: Integer;
begin
  if FItems.Count > 0 then
    Result := FItems.Count
  else
    Result := FBlockCount;
end;

function TModernHeatmapBar.StoreBlockCount: Boolean;
begin
  Result := (FItems.Count = 0) and (FBlockCount <> DefaultBlockCount);
end;

function TModernHeatmapBar.StoreMaxValue: Boolean;
begin
  Result := FMaxValue <> 0.0;
end;

function TModernHeatmapBar.StoreLessCaption: Boolean;
begin
  Result := FLessCaption <> DefaultLessCaption;
end;

function TModernHeatmapBar.StoreMoreCaption: Boolean;
begin
  Result := FMoreCaption <> DefaultMoreCaption;
end;

procedure TModernHeatmapBar.SetBlockCount(AValue: Integer);
begin
  AValue := Math.Max(0, AValue);
  if (FBlockCount = AValue) and ((FItems.Count = 0) or (FItems.Count = AValue)) then
    Exit;
  FBlockCount := AValue;
  if FItems.Count > 0 then
  begin
    FItems.BeginUpdate;
    try
      while FItems.Count < AValue do
        FItems.Add;
      while FItems.Count > AValue do
        FItems.Delete(FItems.Count - 1);
    finally
      FItems.EndUpdate;
    end;
  end
  else
  begin
    FHotIndex := -1;
    FPressedIndex := -1;
    if FSelectedIndex >= AValue then
      FSelectedIndex := AValue - 1;
    MetricsChanged;
  end;
end;

procedure TModernHeatmapBar.EnsureItems(ACount: Integer);
begin
  ACount := Math.Max(0, ACount);
  if FItems.Count >= ACount then
    Exit;
  FItems.BeginUpdate;
  try
    while FItems.Count < ACount do
      FItems.Add;
  finally
    FItems.EndUpdate;
  end;
  FBlockCount := FItems.Count;
end;

function TModernHeatmapBar.ItemAtOrNil(Index: Integer): TModernHeatmapBarItem;
begin
  if (Index >= 0) and (Index < FItems.Count) then
    Result := FItems[Index]
  else
    Result := nil;
end;

procedure TModernHeatmapBar.SetItems(AValue: TModernHeatmapBarItems);
begin
  if (AValue <> nil) and (AValue <> FItems) then
    FItems.Assign(AValue);
end;

procedure TModernHeatmapBar.SetValues(const AValues: array of Double);
var
  I, N: Integer;
begin
  N := Length(AValues);
  BeginUpdate;
  try
    FBlockCount := N;
    while FItems.Count < N do
      FItems.Add;
    while FItems.Count > N do
      FItems.Delete(FItems.Count - 1);
    for I := 0 to N - 1 do
      FItems[I].Value := AValues[I];
    MetricsChanged;
  finally
    EndUpdate;
  end;
end;

procedure TModernHeatmapBar.SetLabels(const ALabels: array of string);
var
  I, N: Integer;
begin
  N := Length(ALabels);
  BeginUpdate;
  try
    if N > BlockCount then
      EnsureItems(N)
    else
      EnsureItems(BlockCount);
    for I := 0 to N - 1 do
      FItems[I].Caption := ALabels[I];
    MetricsChanged;
  finally
    EndUpdate;
  end;
end;

procedure TModernHeatmapBar.ClearValues;
var
  I: Integer;
begin
  if FItems.Count = 0 then
    Exit;
  BeginUpdate;
  try
    for I := 0 to FItems.Count - 1 do
      FItems[I].Value := 0.0;
    AppearanceChanged;
  finally
    EndUpdate;
  end;
end;

function TModernHeatmapBar.GetValueProp(Index: Integer): Double;
begin
  if (Index < 0) or (Index >= BlockCount) then
    raise ERangeError.CreateFmt('Block index %d out of bounds (0..%d)', [Index, BlockCount - 1]);
  if Index < FItems.Count then
    Result := FItems[Index].Value
  else
    Result := 0.0;
end;

procedure TModernHeatmapBar.SetValueProp(Index: Integer; AValue: Double);
begin
  if (Index < 0) or (Index >= BlockCount) then
    raise ERangeError.CreateFmt('Block index %d out of bounds (0..%d)', [Index, BlockCount - 1]);
  EnsureItems(BlockCount);
  FItems[Index].Value := AValue;
end;

function TModernHeatmapBar.GetLabelProp(Index: Integer): string;
begin
  if (Index < 0) or (Index >= BlockCount) then
    raise ERangeError.CreateFmt('Block index %d out of bounds (0..%d)', [Index, BlockCount - 1]);
  if Index < FItems.Count then
    Result := FItems[Index].Caption
  else
    Result := '';
end;

procedure TModernHeatmapBar.SetLabelProp(Index: Integer; const AValue: string);
begin
  if (Index < 0) or (Index >= BlockCount) then
    raise ERangeError.CreateFmt('Block index %d out of bounds (0..%d)', [Index, BlockCount - 1]);
  EnsureItems(BlockCount);
  FItems[Index].Caption := AValue;
end;

procedure TModernHeatmapBar.SetOrientation(AValue: TModernHeatmapBarOrientation);
begin
  if FOrientation = AValue then
    Exit;
  FOrientation := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetReverse(AValue: Boolean);
begin
  if FReverse = AValue then
    Exit;
  FReverse := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetLabelPosition(AValue: TModernHeatmapBarLabelPosition);
begin
  if FLabelPosition = AValue then
    Exit;
  FLabelPosition := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetBlockWidth(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 4, 256);
  if FBlockWidth = AValue then
    Exit;
  FBlockWidth := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetBlockHeight(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 4, 256);
  if FBlockHeight = AValue then
    Exit;
  FBlockHeight := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetBlockSpacing(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 32);
  if FBlockSpacing = AValue then
    Exit;
  FBlockSpacing := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetCornerRadius(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 32);
  if FCornerRadius = AValue then
    Exit;
  FCornerRadius := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetPadding(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 64);
  if FPadding = AValue then
    Exit;
  FPadding := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetStretchBlocks(AValue: Boolean);
begin
  if FStretchBlocks = AValue then
    Exit;
  FStretchBlocks := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetShowLabels(AValue: Boolean);
begin
  if FShowLabels = AValue then
    Exit;
  FShowLabels := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetShowValues(AValue: Boolean);
begin
  if FShowValues = AValue then
    Exit;
  FShowValues := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetShowLegend(AValue: Boolean);
begin
  if FShowLegend = AValue then
    Exit;
  FShowLegend := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetLessCaption(const AValue: string);
begin
  if FLessCaption = AValue then
    Exit;
  FLessCaption := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetMoreCaption(const AValue: string);
begin
  if FMoreCaption = AValue then
    Exit;
  FMoreCaption := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetShowBlockHints(AValue: Boolean);
begin
  if FShowBlockHints = AValue then
    Exit;
  FShowBlockHints := AValue;
end;

procedure TModernHeatmapBar.SetShowBorder(AValue: Boolean);
begin
  if FShowBorder = AValue then
    Exit;
  FShowBorder := AValue;
  MetricsChanged;
end;

procedure TModernHeatmapBar.SetRoundedCorners(AValue: Boolean);
begin
  if FRoundedCorners = AValue then
    Exit;
  FRoundedCorners := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetBorderCornerRadius(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 32);
  if FBorderCornerRadius = AValue then
    Exit;
  FBorderCornerRadius := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetShowFocusBorder(AValue: Boolean);
begin
  if FShowFocusBorder = AValue then
    Exit;
  FShowFocusBorder := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetMaxValue(AValue: Double);
begin
  AValue := SanitizeNonNegative(AValue);
  if FMaxValue = AValue then
    Exit;
  FMaxValue := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetScaleMode(AValue: TModernHeatmapBarScaleMode);
begin
  if FScaleMode = AValue then
    Exit;
  FScaleMode := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetColorScheme(AValue: TModernHeatmapBarColorScheme);
begin
  if FColorScheme = AValue then
    Exit;
  FColorScheme := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetEmptyColor(AValue: TColor);
begin
  if FEmptyColor = AValue then
    Exit;
  FEmptyColor := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetLevel1Color(AValue: TColor);
begin
  if FLevel1Color = AValue then
    Exit;
  FLevel1Color := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetLevel2Color(AValue: TColor);
begin
  if FLevel2Color = AValue then
    Exit;
  FLevel2Color := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetLevel3Color(AValue: TColor);
begin
  if FLevel3Color = AValue then
    Exit;
  FLevel3Color := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetLevel4Color(AValue: TColor);
begin
  if FLevel4Color = AValue then
    Exit;
  FLevel4Color := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetLevelColors(AEmpty, ALevel1, ALevel2,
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

procedure TModernHeatmapBar.ResetColors;
begin
  SetLevelColors(clDefault, clDefault, clDefault, clDefault, clDefault);
end;

procedure TModernHeatmapBar.SetBorderColor(AValue: TColor);
begin
  if FBorderColor = AValue then
    Exit;
  FBorderColor := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetBlockBorderColor(AValue: TColor);
begin
  if FBlockBorderColor = AValue then
    Exit;
  FBlockBorderColor := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetHoverBorderColor(AValue: TColor);
begin
  if FHoverBorderColor = AValue then
    Exit;
  FHoverBorderColor := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetSelectionBorderColor(AValue: TColor);
begin
  if FSelectionBorderColor = AValue then
    Exit;
  FSelectionBorderColor := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetDisplayFormat(const AValue: string);
begin
  if FDisplayFormat = AValue then
    Exit;
  if AValue <> '' then
    Format(AValue, [0.0]);
  FDisplayFormat := AValue;
  AppearanceChanged;
end;

procedure TModernHeatmapBar.SetSelectedIndex(AValue: Integer);
begin
  if (AValue < -1) or (AValue >= BlockCount) then
    AValue := EnsureRange(AValue, -1, BlockCount - 1);
  SelectIndexInternal(AValue, True);
end;

procedure TModernHeatmapBar.SelectIndexInternal(AIndex: Integer; Notify: Boolean);
begin
  if FSelectedIndex = AIndex then
    Exit;
  FSelectedIndex := AIndex;
  Invalidate;
  if Notify and Assigned(FOnSelectionChange) then
    FOnSelectionChange(Self);
end;

procedure TModernHeatmapBar.SetHotIndex(AValue: Integer);
begin
  if FHotIndex = AValue then
    Exit;
  FHotIndex := AValue;
  Invalidate;
end;

function TModernHeatmapBar.GetMaxDataValue: Double;
var
  I: Integer;
begin
  Result := 0.0;
  for I := 0 to FItems.Count - 1 do
    if FItems[I].Value > Result then
      Result := FItems[I].Value;
end;

function TModernHeatmapBar.GetTotalDataValue: Double;
var
  I: Integer;
begin
  Result := 0.0;
  for I := 0 to FItems.Count - 1 do
    Result := Result + FItems[I].Value;
end;

function TModernHeatmapBar.EffectiveMaxScale: Double;
begin
  if FMaxValue > 0.0 then
    Result := FMaxValue
  else
    Result := GetMaxDataValue;
end;

function TModernHeatmapBar.ValueLevel(AValue: Double): Integer;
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

function TModernHeatmapBar.EffectiveSurfaceColor: TColor;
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

function TModernHeatmapBar.EffectiveBorderColor(APalette: TModernTheme): TColor;
begin
  if FBorderColor <> clDefault then
    Result := FBorderColor
  else if APalette <> nil then
    Result := APalette.EffectiveDividerColor
  else
    Result := clBtnShadow;
end;

function TModernHeatmapBar.EffectiveHoverBorderColor(APalette: TModernTheme): TColor;
begin
  if FHoverBorderColor <> clDefault then
    Result := FHoverBorderColor
  else if APalette <> nil then
    Result := APalette.TextColor
  else
    Result := ModernContrastColor(EffectiveSurfaceColor);
end;

function TModernHeatmapBar.EffectiveSelectionBorderColor(APalette: TModernTheme): TColor;
begin
  if FSelectionBorderColor <> clDefault then
    Result := FSelectionBorderColor
  else if APalette <> nil then
    Result := APalette.EffectiveAccentColor
  else
    Result := clHighlight;
end;

function TModernHeatmapBar.EffectiveTextColor(APalette: TModernTheme): TColor;
begin
  if APalette <> nil then
    Result := APalette.MutedTextColor
  else if (Font.Color <> clDefault) and (Font.Color <> clNone) then
    Result := Font.Color
  else
    Result := ModernContrastColor(EffectiveSurfaceColor);
end;

function TModernHeatmapBar.ScaleLogical(AValue: Integer): Integer;
begin
  if GetParentForm(Self, False) <> nil then
    Result := Scale96ToForm(AValue)
  else
    Result := Scale96ToFont(AValue);
end;

function TModernHeatmapBar.EffectiveLevelColor(ALevel: Integer): TColor;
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

  if FColorScheme = mhbcAccent then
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

function TModernHeatmapBar.EffectiveBlockColor(Index: Integer): TColor;
var
  Item: TModernHeatmapBarItem;
  Val, EffMax, T, Seg: Double;
  Level, StopIdx: Integer;
  C1, C2: TColor;
begin
  if (Index < 0) or (Index >= BlockCount) then
    Exit(clNone);

  Item := ItemAtOrNil(Index);
  if Item <> nil then
    Val := Item.Value
  else
    Val := 0.0;

  Level := ValueLevel(Val);
  if (Item <> nil) and (Item.Color <> clDefault) then
    Result := ColorToRGB(Item.Color)
  else if (FScaleMode = mhbsDiscrete) or (Val <= 0.0) then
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

  if Assigned(FOnGetBlockColor) then
    FOnGetBlockColor(Self, Index, Val, Level, Result);
end;

function TModernHeatmapBar.FormatValue(AValue: Double): string;
begin
  if FDisplayFormat = '' then
    Result := FormatFloat('0.##', AValue)
  else
    Result := Format(FDisplayFormat, [AValue]);
end;

function TModernHeatmapBar.BlockHintText(Index: Integer): string;
var
  Item: TModernHeatmapBarItem;
  Val: Double;
  Cap, ValStr: string;
begin
  if (Index < 0) or (Index >= BlockCount) then
    Exit('');
  Item := ItemAtOrNil(Index);
  if (Item <> nil) and (Item.Hint <> '') then
    Exit(Item.Hint);
  if Item <> nil then
  begin
    Cap := Item.Caption;
    Val := Item.Value;
  end
  else
  begin
    Cap := '';
    Val := 0.0;
  end;
  ValStr := FormatValue(Val);
  if Cap <> '' then
    Result := Format('%s: %s', [Cap, ValStr])
  else
    Result := Format('#%d: %s', [Index + 1, ValStr]);
end;

procedure TModernHeatmapBar.ItemsChanged;
begin
  if FItems.Count > 0 then
    FBlockCount := FItems.Count;
  FHotIndex := -1;
  FPressedIndex := -1;
  if FSelectedIndex >= BlockCount then
    FSelectedIndex := BlockCount - 1;
  MetricsChanged;
end;

procedure TModernHeatmapBar.MetricsChanged;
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

procedure TModernHeatmapBar.AppearanceChanged;
begin
  if FUpdateCount > 0 then
  begin
    FPaintPending := True;
    Exit;
  end;
  Invalidate;
end;

function TModernHeatmapBar.EffectiveCanvasScale: Double;
begin
  Result := Math.Max(1.0, GetCanvasScaleFactor);
end;

function TModernHeatmapBar.IsFocusedForPaint: Boolean;
begin
  Result := HandleAllocated and Focused;
end;

procedure TModernHeatmapBar.Loaded;
begin
  inherited Loaded;
  if FSelectedIndex >= BlockCount then
    FSelectedIndex := BlockCount - 1;
  MetricsChanged;
end;

procedure TModernHeatmapBar.CalculatePreferredSize(
  var PreferredWidth, PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  Layout: THeatmapBarLayout;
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
      ComputeBarLayout(Self, MeasuringCanvas, 0, 0, True, Layout);
    finally
      MeasuringCanvas.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end
  else
    ComputeBarLayout(Self, nil, 0, 0, True, Layout);

  PreferredWidth := Layout.ContentWidth;
  PreferredHeight := Layout.ContentHeight;
end;

function TModernHeatmapBar.BlockRect(Index: Integer): TRect;
var
  Layout: THeatmapBarLayout;
  MeasuringCanvas: TCanvas;
  DC: HDC;
begin
  Result := Rect(0, 0, 0, 0);
  if (Index < 0) or (Index >= BlockCount) or (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  DC := GetDC(0);
  if DC <> 0 then
  try
    MeasuringCanvas := TCanvas.Create;
    try
      MeasuringCanvas.Handle := DC;
      MeasuringCanvas.Font.Assign(Font);
      ComputeBarLayout(Self, MeasuringCanvas, ClientWidth, ClientHeight, False, Layout);
    finally
      MeasuringCanvas.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end
  else
    ComputeBarLayout(Self, nil, ClientWidth, ClientHeight, False, Layout);

  if Index < Length(Layout.BlockRects) then
    Result := Layout.BlockRects[Index];
end;

function TModernHeatmapBar.BlockAt(X, Y: Integer): Integer;
var
  Layout: THeatmapBarLayout;
  MeasuringCanvas: TCanvas;
  DC: HDC;
  I: Integer;
  Pt: TPoint;
begin
  Result := -1;
  if (BlockCount <= 0) or (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  DC := GetDC(0);
  if DC <> 0 then
  try
    MeasuringCanvas := TCanvas.Create;
    try
      MeasuringCanvas.Handle := DC;
      MeasuringCanvas.Font.Assign(Font);
      ComputeBarLayout(Self, MeasuringCanvas, ClientWidth, ClientHeight, False, Layout);
    finally
      MeasuringCanvas.Free;
    end;
  finally
    ReleaseDC(0, DC);
  end
  else
    ComputeBarLayout(Self, nil, ClientWidth, ClientHeight, False, Layout);

  Pt := Point(X, Y);
  for I := 0 to High(Layout.BlockRects) do
    if PtInRect(Layout.BlockRects[I], Pt) then
      Exit(I);

  if Layout.HasLabels and (FLabelPosition <> mhlpInside) then
    for I := 0 to High(Layout.LabelRects) do
      if PtInRect(Layout.LabelRects[I], Pt) then
        Exit(I);
end;

procedure TModernHeatmapBar.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  PrevIndex, NewIndex: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  PrevIndex := FHotIndex;
  if IsEnabled then
    NewIndex := BlockAt(X, Y)
  else
    NewIndex := -1;
  SetHotIndex(NewIndex);

  if (Parent = nil) or not Parent.HandleAllocated or not ShowHint or
     (Application = nil) or not Application.ShowHint or
     (Shift * [ssLeft, ssRight, ssMiddle] <> []) or
     (ComponentState * [csDesigning, csDestroying, csLoading] <> []) then
    Exit;

  // Trigger Application.ActivateHint explicitly for Cocoa widgetset compatibility.
  if FShowBlockHints then
  begin
    if NewIndex >= 0 then
      Application.ActivateHint(ClientToScreen(Point(X, Y)), PrevIndex = NewIndex)
    else if PrevIndex >= 0 then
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

procedure TModernHeatmapBar.MouseDown(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) and IsEnabled then
  begin
    if (not (csDesigning in ComponentState)) and TabStop and CanSetFocus then
      SetFocus;
    FPressedIndex := BlockAt(X, Y);
  end
  else
    FPressedIndex := -1;
end;

procedure TModernHeatmapBar.MouseUp(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  ReleasedIdx: Integer;
begin
  inherited MouseUp(Button, Shift, X, Y);
  if (Button = mbLeft) and IsEnabled and (FPressedIndex >= 0) then
  begin
    ReleasedIdx := BlockAt(X, Y);
    if (ReleasedIdx = FPressedIndex) and (ReleasedIdx < BlockCount) then
    begin
      SelectIndexInternal(ReleasedIdx, True);
      if Assigned(FOnBlockClick) then
        FOnBlockClick(Self, ReleasedIdx, ItemAtOrNil(ReleasedIdx));
    end;
  end;
  FPressedIndex := -1;
end;

procedure TModernHeatmapBar.MouseLeave;
begin
  inherited MouseLeave;
  FPressedIndex := -1;
  SetHotIndex(-1);
end;

procedure TModernHeatmapBar.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS;
end;

procedure TModernHeatmapBar.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := ParentColor or (Color = clNone);
end;

procedure TModernHeatmapBar.CMParentColorChanged(var Message: TLMessage);
begin
  inherited;
  ParentBackground := ParentColor or (Color = clNone);
  Invalidate;
end;

procedure TModernHeatmapBar.CMHintShow(var Message: TCMHintShow);
var
  Idx: Integer;
  Tip: string;
begin
  if FShowBlockHints then
  begin
    Idx := BlockAt(Message.HintInfo^.CursorPos.X, Message.HintInfo^.CursorPos.Y);
    if (Idx >= 0) and (Idx < BlockCount) then
    begin
      Tip := BlockHintText(Idx);
      if Assigned(FOnBlockHint) then
        FOnBlockHint(Self, Idx, ItemAtOrNil(Idx), Tip);
      Message.HintInfo^.HintStr := Tip;
      Message.HintInfo^.CursorRect := BlockRect(Idx);
      if Tip <> '' then
        Message.Result := 0;
    end
    else
      Message.HintInfo^.CursorRect := Types.Bounds(Message.HintInfo^.CursorPos.X,
        Message.HintInfo^.CursorPos.Y, 1, 1);
  end;
  inherited CMHintShow(TLMessage(Message));
end;

procedure TModernHeatmapBar.KeyDown(var Key: Word; Shift: TShiftState);
var
  N, Step, Target: Integer;
  Horizontal, EffReverse: Boolean;
begin
  inherited KeyDown(Key, Shift);
  N := BlockCount;
  if (not IsEnabled) or (N <= 0) then
    Exit;

  Horizontal := FOrientation = mhboHorizontal;
  if Horizontal then
    EffReverse := FReverse xor UseRightToLeftAlignment
  else
    EffReverse := FReverse;
  if EffReverse then
    Step := -1
  else
    Step := 1;

  case Key of
    VK_LEFT, VK_RIGHT:
      if Horizontal then
      begin
        if FSelectedIndex < 0 then
          Target := 0
        else if Key = VK_LEFT then
          Target := FSelectedIndex - Step
        else
          Target := FSelectedIndex + Step;
        SelectIndexInternal(EnsureRange(Target, 0, N - 1), True);
        Key := 0;
      end;
    VK_UP, VK_DOWN:
      if not Horizontal then
      begin
        if FSelectedIndex < 0 then
          Target := 0
        else if Key = VK_UP then
          Target := FSelectedIndex - Step
        else
          Target := FSelectedIndex + Step;
        SelectIndexInternal(EnsureRange(Target, 0, N - 1), True);
        Key := 0;
      end;
    VK_HOME:
      begin
        SelectIndexInternal(0, True);
        Key := 0;
      end;
    VK_END:
      begin
        SelectIndexInternal(N - 1, True);
        Key := 0;
      end;
    VK_RETURN, VK_SPACE:
      begin
        if FSelectedIndex < 0 then
          SelectIndexInternal(0, True);
        if (FSelectedIndex >= 0) and (FSelectedIndex < N) and Assigned(FOnBlockClick) then
          FOnBlockClick(Self, FSelectedIndex, ItemAtOrNil(FSelectedIndex));
        Key := 0;
      end;
  end;
end;

procedure TModernHeatmapBar.DoEnter;
begin
  inherited DoEnter;
  Invalidate;
end;

procedure TModernHeatmapBar.DoExit;
begin
  inherited DoExit;
  Invalidate;
end;

procedure TModernHeatmapBar.EnabledChanged;
begin
  inherited EnabledChanged;
  if not IsEnabled then
  begin
    FHotIndex := -1;
    FPressedIndex := -1;
  end;
  Invalidate;
end;

procedure TModernHeatmapBar.Paint;
var
  Layout: THeatmapBarLayout;
  Palette: TModernTheme;
  ParentBg, SurfaceInk, FrameFillInk, FrameBackdropInk, FrameBorderInk, LabelInk, BlockFill, BlockStroke: TColor;
  HoverStroke, SelectStroke, FocusStroke: TColor;
  CanvasScale: Double;
  FrameRadius, StrokeW, FocusStrokeW, I: Integer;
  Horizontal, RTL, LabelsOnLeft, IsSelected, IsHot, DrawFocus, HasParentSurface, HasExplicitColor: Boolean;
  InsideText, Cap: string;
  Style: TTextStyle;
  TileCache: TBarTileCache;
begin
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;

  Canvas.Font.Assign(Font);
  ComputeBarLayout(Self, Canvas, ClientWidth, ClientHeight, False, Layout);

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

  Horizontal := FOrientation = mhboHorizontal;
  RTL := UseRightToLeftAlignment;
  LabelsOnLeft := (FLabelPosition = mhlpBefore) xor RTL;
  StrokeW := Math.Max(1, ScaleLogical(1));
  FocusStrokeW := Math.Max(1, ScaleLogical(2));
  DrawFocus := IsEnabled and FShowFocusBorder and IsFocusedForPaint;

  BarTileCacheInit(TileCache);
  try
    for I := 0 to Layout.Count - 1 do
    begin
      BlockFill := EffectiveBlockColor(I);
      if not IsEnabled then
        BlockFill := BlendColors(BlockFill, SurfaceInk, 45);

      IsSelected := FSelectedIndex = I;
      IsHot := IsEnabled and (FHotIndex = I);

      if IsSelected and DrawFocus then
      begin
        BlockStroke := FocusStroke;
        BarTileCacheDraw(TileCache, Canvas, Layout.BlockRects[I], Layout.CornerRadius,
          FocusStrokeW, BlockFill, BlockStroke, clNone, CanvasScale);
      end
      else if IsSelected then
      begin
        BlockStroke := SelectStroke;
        BarTileCacheDraw(TileCache, Canvas, Layout.BlockRects[I], Layout.CornerRadius,
          StrokeW, BlockFill, BlockStroke, clNone, CanvasScale);
      end
      else if IsHot then
      begin
        BlockStroke := HoverStroke;
        BarTileCacheDraw(TileCache, Canvas, Layout.BlockRects[I], Layout.CornerRadius,
          StrokeW, BlockFill, BlockStroke, clNone, CanvasScale);
      end
      else if FBlockBorderColor <> clNone then
      begin
        BlockStroke := FBlockBorderColor;
        BarTileCacheDraw(TileCache, Canvas, Layout.BlockRects[I], Layout.CornerRadius,
          StrokeW, BlockFill, BlockStroke, clNone, CanvasScale);
      end
      else
        BarTileCacheDraw(TileCache, Canvas, Layout.BlockRects[I], Layout.CornerRadius,
          0, BlockFill, clNone, clNone, CanvasScale);

      // Inside block text (Caption when LabelPosition = mhlpInside, or formatted Value when ShowValues = True).
      InsideText := '';
      if Layout.HasLabels and (FLabelPosition = mhlpInside) then
        InsideText := Labels[I];
      if (InsideText = '') and FShowValues then
        InsideText := FormatValue(Values[I]);

      if InsideText <> '' then
      begin
        Canvas.Font.Assign(Font);
        Canvas.Font.Color := ModernContrastColor(BlockFill);
        Canvas.Brush.Style := bsClear;
        Style := Canvas.TextStyle;
        Style.Alignment := taCenter;
        Style.Layout := tlCenter;
        Style.SingleLine := True;
        Style.Clipping := True;
        Style.ShowPrefix := False;
        Style.Opaque := False;
        Canvas.TextRect(Layout.BlockRects[I], Layout.BlockRects[I].Left,
          Layout.BlockRects[I].Top, InsideText, Style);
      end;
    end;

    // Outside labels.
    if Layout.HasLabels and (FLabelPosition <> mhlpInside) then
    begin
      Canvas.Font.Assign(Font);
      Canvas.Font.Color := LabelInk;
      Canvas.Brush.Style := bsClear;
      Style := Canvas.TextStyle;
      Style.Layout := tlCenter;
      Style.SingleLine := True;
      Style.Clipping := True;
      Style.EndEllipsis := True;
      Style.ShowPrefix := False;
      Style.Opaque := False;
      if Horizontal then
        Style.Alignment := taCenter
      else if LabelsOnLeft then
        Style.Alignment := taRightJustify
      else
        Style.Alignment := taLeftJustify;

      for I := 0 to Layout.Count - 1 do
      begin
        Cap := Labels[I];
        if Cap <> '' then
          Canvas.TextRect(Layout.LabelRects[I], Layout.LabelRects[I].Left,
            Layout.LabelRects[I].Top, Cap, Style);
      end;
    end;

    // Legend.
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
        BlockFill := EffectiveLevelColor(I);
        if not IsEnabled then
          BlockFill := BlendColors(BlockFill, SurfaceInk, 45);
        if FBlockBorderColor <> clNone then
          BarTileCacheDraw(TileCache, Canvas, Layout.SwatchRects[I],
            Math.Min(Layout.CornerRadius, Layout.SwatchSize div 2), StrokeW,
            BlockFill, FBlockBorderColor, clNone, CanvasScale)
        else
          BarTileCacheDraw(TileCache, Canvas, Layout.SwatchRects[I],
            Math.Min(Layout.CornerRadius, Layout.SwatchSize div 2), 0,
            BlockFill, clNone, clNone, CanvasScale);
      end;

      if (FMoreCaption <> '') and (Layout.MoreRect.Right > Layout.MoreRect.Left) then
        Canvas.TextRect(Layout.MoreRect, Layout.MoreRect.Left, Layout.MoreRect.Top,
          FMoreCaption, Style);
    end;
  finally
    BarTileCacheFree(TileCache);
  end;

  if DrawFocus and (FSelectedIndex < 0) then
  begin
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
