unit ModernThemeManager;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Controls;

type
  TModernThemeManager = class;

  TModernTextStyle = (mtsDefault, mtsDisplay, mtsTitle, mtsSubtitle, mtsSection,
    mtsBody, mtsLegend, mtsNumber, mtsKpiValue);

  TModernSurfaceTone = (mstMiddleSurface, mstTopSurface, mstBottomSurface,
    mstPrimarySurface, mstSecondarySurface, mstCustom);

  TModernTheme = class(TCollectionItem)
  private
    FName: string;
    FFonts: array[mtsDisplay..mtsKpiValue] of TFont;
    FTertiaryColor: TColor;
    FPrimaryTextColor: TColor;
    FSecondaryTextColor: TColor;
    FTertiaryTextColor: TColor;
    FFocusTextColor: TColor;
    FSelectionTextColor: TColor;
    FInfoTextColor: TColor;
    FErrorTextColor: TColor;
    FWarningTextColor: TColor;
    FSuccessTextColor: TColor;
    FDividerColor: TColor;
    FAccentTextColor: TColor;
    FAccentColor: TColor;
    FCanvasColor: TColor;
    FSurfaceColor, FWindowColor: TColor;
    FSurfaceColors: array[mstTopSurface..mstSecondarySurface] of TColor;
    FTextColor: TColor;
    FBorderColor: TColor;
    FFocusColor: TColor;
    FMutedTextColor: TColor;
    FHoverColor: TColor;
    FButtonColor: TColor;
    FSecondaryColor: TColor;
    FPrimaryColor: TColor;
    FInfoColor: TColor;
    FSuccessColor: TColor;
    FWarningColor: TColor;
    FErrorColor: TColor;
    FGridHeaderColor, FGridRowHoverColor: TColor;
    FGridFilterBackgroundColor, FGridFilterTextColor: TColor;
    FGridFooterBackgroundColor, FGridFooterTextColor: TColor;
    FGridAlternateRowColor: TColor;
    FSelectionColor: TColor;
    procedure SetTertiaryColor(AValue: TColor);
    procedure SetPrimaryTextColor(AValue: TColor);
    procedure SetSecondaryTextColor(AValue: TColor);
    procedure SetTertiaryTextColor(AValue: TColor);
    procedure SetFocusTextColor(AValue: TColor);
    procedure SetSelectionTextColor(AValue: TColor);
    procedure SetInfoTextColor(AValue: TColor);
    procedure SetErrorTextColor(AValue: TColor);
    procedure SetWarningTextColor(AValue: TColor);
    procedure SetSuccessTextColor(AValue: TColor);
    procedure FontChanged(Sender: TObject);
    function GetStyleFont(AStyle: TModernTextStyle): TFont;
    procedure SetStyleFont(AStyle: TModernTextStyle; AValue: TFont);
    function GetDisplayFont: TFont;
    procedure SetDisplayFont(AValue: TFont);
    function GetTitleFont: TFont;
    procedure SetTitleFont(AValue: TFont);
    function GetSubtitleFont: TFont;
    procedure SetSubtitleFont(AValue: TFont);
    function GetSectionFont: TFont;
    procedure SetSectionFont(AValue: TFont);
    function GetBodyFont: TFont;
    procedure SetBodyFont(AValue: TFont);
    function GetLegendFont: TFont;
    procedure SetLegendFont(AValue: TFont);
    function GetNumberFont: TFont;
    procedure SetNumberFont(AValue: TFont);
    function GetKpiValueFont: TFont;
    procedure SetKpiValueFont(AValue: TFont);
    procedure SetAccentColor(AValue: TColor);
    procedure SetAccentTextColor(AValue: TColor);
    procedure SetDividerColor(AValue: TColor);
    procedure SetName(const AValue: string);
    procedure SetCanvasColor(AValue: TColor);
    procedure SetSurfaceColor(AValue: TColor);
    function GetWindowColor: TColor;
    function StoreWindowColor: Boolean;
    procedure SetWindowColor(AValue: TColor);
    function GetSurfaceColor(AIndex: Integer): TColor;
    function StoreSurfaceColor(AIndex: Integer): Boolean;
    procedure ReadLegacyMiddleSurfaceColor(Reader: TReader);
    procedure SetSurfaceToneColor(AIndex: Integer; Value: TColor);
    procedure SetTextColor(AValue: TColor);
    procedure SetBorderColor(AValue: TColor);
    procedure SetFocusColor(AValue: TColor);
    procedure SetMutedTextColor(AValue: TColor);
    procedure SetButtonColor(AValue: TColor);
    procedure SetHoverColor(AValue: TColor);
    procedure SetSecondaryColor(AValue: TColor);
    procedure SetPrimaryColor(AValue: TColor);
    procedure SetInfoColor(AValue: TColor);
    procedure SetSuccessColor(AValue: TColor);
    procedure SetWarningColor(AValue: TColor);
    procedure SetErrorColor(AValue: TColor);
    procedure SetGridHeaderColor(AValue: TColor);
    procedure SetGridRowHoverColor(AValue: TColor);
    procedure SetGridFilterBackgroundColor(AValue: TColor);
    procedure SetGridFilterTextColor(AValue: TColor);
    procedure SetGridFooterBackgroundColor(AValue: TColor);
    procedure SetGridFooterTextColor(AValue: TColor);
    procedure SetGridAlternateRowColor(AValue: TColor);
    procedure SetSelectionColor(AValue: TColor);
  protected
    function GetDisplayName: string; override;
    procedure DefineProperties(Filer: TFiler); override;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    property StyleFonts[AStyle: TModernTextStyle]: TFont read GetStyleFont;
    procedure Assign(Source: TPersistent); override;
    function ResolveSurfaceColor(Tone: TModernSurfaceTone): TColor;
    function EffectiveAccentColor: TColor;
    function EffectiveOnAccentColor: TColor;
    function EffectiveDividerColor: TColor;
    function EffectiveButtonColor: TColor;
  published
    property TertiaryColor: TColor read FTertiaryColor write SetTertiaryColor default clDefault;
    property PrimaryTextColor: TColor read FPrimaryTextColor write SetPrimaryTextColor default clDefault;
    property SecondaryTextColor: TColor read FSecondaryTextColor write SetSecondaryTextColor default clDefault;
    property TertiaryTextColor: TColor read FTertiaryTextColor write SetTertiaryTextColor default clDefault;
    property FocusTextColor: TColor read FFocusTextColor write SetFocusTextColor default clDefault;
    property SelectionTextColor: TColor read FSelectionTextColor write SetSelectionTextColor default clDefault;
    property InfoTextColor: TColor read FInfoTextColor write SetInfoTextColor default clDefault;
    property ErrorTextColor: TColor read FErrorTextColor write SetErrorTextColor default clDefault;
    property WarningTextColor: TColor read FWarningTextColor write SetWarningTextColor default clDefault;
    property SuccessTextColor: TColor read FSuccessTextColor write SetSuccessTextColor default clDefault;
    property DisplayFont: TFont read GetDisplayFont write SetDisplayFont;
    property TitleFont: TFont read GetTitleFont write SetTitleFont;
    property SubtitleFont: TFont read GetSubtitleFont write SetSubtitleFont;
    property SectionFont: TFont read GetSectionFont write SetSectionFont;
    property BodyFont: TFont read GetBodyFont write SetBodyFont;
    property LegendFont: TFont read GetLegendFont write SetLegendFont;
    property NumberFont: TFont read GetNumberFont write SetNumberFont;
    property KpiValueFont: TFont read GetKpiValueFont write SetKpiValueFont;
    property AccentColor: TColor read FAccentColor write SetAccentColor default clDefault;
    property AccentTextColor: TColor read FAccentTextColor write SetAccentTextColor default clDefault;
    property DividerColor: TColor read FDividerColor write SetDividerColor default clDefault;
    property Name: string read FName write SetName;
    property CanvasColor: TColor read FCanvasColor write SetCanvasColor;
    property SurfaceColor: TColor read FSurfaceColor write SetSurfaceColor;
    property WindowColor: TColor read GetWindowColor write SetWindowColor stored StoreWindowColor;
    property TopSurfaceColor: TColor index 1 read GetSurfaceColor write SetSurfaceToneColor stored StoreSurfaceColor;
    property BottomSurfaceColor: TColor index 2 read GetSurfaceColor write SetSurfaceToneColor stored StoreSurfaceColor;
    property PrimarySurfaceColor: TColor index 3 read GetSurfaceColor write SetSurfaceToneColor stored StoreSurfaceColor;
    property SecondarySurfaceColor: TColor index 4 read GetSurfaceColor write SetSurfaceToneColor stored StoreSurfaceColor;
    property TextColor: TColor read FTextColor write SetTextColor;
    property BorderColor: TColor read FBorderColor write SetBorderColor;
    property FocusColor: TColor read FFocusColor write SetFocusColor;
    property MutedTextColor: TColor read FMutedTextColor write SetMutedTextColor;
    property ButtonColor: TColor read FButtonColor write SetButtonColor default clDefault;
    property HoverColor: TColor read FHoverColor write SetHoverColor;
    property SecondaryColor: TColor read FSecondaryColor write SetSecondaryColor default clDefault;
    property PrimaryColor: TColor read FPrimaryColor write SetPrimaryColor default clDefault;
    property InfoColor: TColor read FInfoColor write SetInfoColor default clDefault;
    property SuccessColor: TColor read FSuccessColor write SetSuccessColor default clDefault;
    property WarningColor: TColor read FWarningColor write SetWarningColor default clDefault;
    property ErrorColor: TColor read FErrorColor write SetErrorColor;
    property GridFooterBackgroundColor: TColor read FGridFooterBackgroundColor
      write SetGridFooterBackgroundColor default clDefault;
    property GridFooterTextColor: TColor read FGridFooterTextColor write SetGridFooterTextColor default clDefault;
    property GridFilterBackgroundColor: TColor read FGridFilterBackgroundColor
      write SetGridFilterBackgroundColor default clDefault;
    property GridFilterTextColor: TColor read FGridFilterTextColor write SetGridFilterTextColor default clDefault;
    property GridRowHoverColor: TColor read FGridRowHoverColor write SetGridRowHoverColor default clDefault;
    property GridHeaderColor: TColor read FGridHeaderColor write SetGridHeaderColor;
    property GridAlternateRowColor: TColor read FGridAlternateRowColor write SetGridAlternateRowColor;
    property SelectionColor: TColor read FSelectionColor write SetSelectionColor;
  end;

  TModernThemes = class(TOwnedCollection)
  private
    function GetItem(AIndex: Integer): TModernTheme;
  protected
    procedure SetItemName(Item: TCollectionItem); override;
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TModernThemeManager);
    procedure Assign(Source: TPersistent); override;
    function Add: TModernTheme;
    function Find(const AName: string): TModernTheme;
    property Items[AIndex: Integer]: TModernTheme read GetItem; default;
  end;

  TModernThemeManager = class(TComponent)
  private
    FThemes: TModernThemes;
    FActiveTheme: string;
    FOnChange: TNotifyEvent;
    function GetCurrentTheme: TModernTheme;
    function GetCurrentSurfaceColor(AIndex: Integer): TColor;
    function GetCurrentWindowColor: TColor;
    procedure SetThemes(AValue: TModernThemes);
    procedure SetActiveTheme(const AValue: string);
    procedure ReadEmptyThemes(AReader: TReader);
    procedure ReadInactiveTheme(AReader: TReader);
    procedure WriteTrue(AWriter: TWriter);
    procedure ThemesChanged;
  protected
    procedure DefineProperties(Filer: TFiler); override;
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property CurrentTheme: TModernTheme read GetCurrentTheme;
    property WindowColor: TColor read GetCurrentWindowColor;
    property SurfaceColor: TColor index 0 read GetCurrentSurfaceColor;
    property TopSurfaceColor: TColor index 1 read GetCurrentSurfaceColor;
    property BottomSurfaceColor: TColor index 2 read GetCurrentSurfaceColor;
    property PrimarySurfaceColor: TColor index 3 read GetCurrentSurfaceColor;
    property SecondarySurfaceColor: TColor index 4 read GetCurrentSurfaceColor;
  published
    property Themes: TModernThemes read FThemes write SetThemes;
    property ActiveTheme: string read FActiveTheme write SetActiveTheme;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TModernControlTheme = class(TComponent, IFPObserver)
  private
    FManager: TModernThemeManager;
    FOnChange: TNotifyEvent;
    procedure FPOObservedChanged(ASender: TObject; Operation: TFPObservedOperation; Data: Pointer);
    procedure SetManager(AValue: TModernThemeManager);
  public
    destructor Destroy; override;
    class function ManagerOf(Binding: TModernControlTheme): TModernThemeManager; static;
    class function PaletteOf(Binding: TModernControlTheme): TModernTheme; static;
    class procedure Bind(Control: TControl; var Binding: TModernControlTheme;
      Manager: TModernThemeManager; OnChange: TNotifyEvent = nil); static;
  end;

const
  ModernDefaultStyleFontSizes: array[mtsDisplay..mtsKpiValue] of Integer =
    (32, 24, 18, 14, 11, 9, 11, 24);

function ModernContrastColor(Background: TColor): TColor;

implementation

uses Math;

constructor TModernTheme.Create(ACollection: TCollection);
const
  BoldStyles = [mtsDisplay, mtsTitle, mtsSection, mtsKpiValue];
var
  AStyle: TModernTextStyle;
  Tone: TModernSurfaceTone;
begin
  FTertiaryColor := clDefault;
  FPrimaryTextColor := clDefault;
  FSecondaryTextColor := clDefault;
  FTertiaryTextColor := clDefault;
  FFocusTextColor := clDefault;
  FSelectionTextColor := clDefault;
  FInfoTextColor := clDefault;
  FErrorTextColor := clDefault;
  FWarningTextColor := clDefault;
  FSuccessTextColor := clDefault;
  for AStyle := Low(FFonts) to High(FFonts) do
  begin
    FFonts[AStyle] := TFont.Create;
    FFonts[AStyle].Size := ModernDefaultStyleFontSizes[AStyle];
    if AStyle in BoldStyles then
      FFonts[AStyle].Style := [fsBold];
    FFonts[AStyle].OnChange := @FontChanged;
  end;
  FAccentColor    := clDefault;
  FAccentTextColor  := clDefault;
  FDividerColor   := clDefault;
  FButtonColor    := clDefault;
  // Standard neutral OS light palette, in TColor (BGR) byte order.
  FCanvasColor    := $F3F3F3;
  FSurfaceColor   := $F7F7F7;
  FWindowColor    := clDefault;
  for Tone := Low(FSurfaceColors) to High(FSurfaceColors) do FSurfaceColors[Tone] := clDefault;
  FTextColor      := $1A1A1A;
  FBorderColor    := $8A8A8A;
  FFocusColor     := $C06700;
  FMutedTextColor := $5C5C5C;
  FHoverColor     := $EAEAEA;
  FSecondaryColor := clDefault;
  FPrimaryColor := clDefault;
  FInfoColor      := clDefault;
  FSuccessColor   := clDefault;
  FWarningColor   := clDefault;
  FErrorColor     := $1C2BC4;
  FGridHeaderColor := $ECECEC;
  FGridRowHoverColor := clDefault;
  FGridFilterBackgroundColor := clDefault;
  FGridFilterTextColor := clDefault;
  FGridFooterBackgroundColor := clDefault;
  FGridFooterTextColor := clDefault;
  FGridAlternateRowColor := $F7F7F7;
  FSelectionColor := $FAEBDC;
  inherited Create(ACollection);
end;

destructor TModernTheme.Destroy;
var
  AStyle: TModernTextStyle;
begin
  for AStyle := Low(FFonts) to High(FFonts) do
    FFonts[AStyle].Free;
  inherited Destroy;
end;

procedure TModernTheme.FontChanged(Sender: TObject);
begin
  Changed(False);
end;

function TModernTheme.GetStyleFont(AStyle: TModernTextStyle): TFont;
begin
  if AStyle = mtsDefault then
    Exit(nil);
  Result := FFonts[AStyle];
end;

procedure TModernTheme.SetStyleFont(AStyle: TModernTextStyle; AValue: TFont);
begin
  if (AValue <> nil) and (AValue <> FFonts[AStyle]) then
    FFonts[AStyle].Assign(AValue);
end;

function TModernTheme.GetDisplayFont: TFont;
begin
  Result := FFonts[mtsDisplay];
end;

procedure TModernTheme.SetDisplayFont(AValue: TFont);
begin
  SetStyleFont(mtsDisplay, AValue);
end;

function TModernTheme.GetTitleFont: TFont;
begin
  Result := FFonts[mtsTitle];
end;

procedure TModernTheme.SetTitleFont(AValue: TFont);
begin
  SetStyleFont(mtsTitle, AValue);
end;

function TModernTheme.GetSubtitleFont: TFont;
begin
  Result := FFonts[mtsSubtitle];
end;

procedure TModernTheme.SetSubtitleFont(AValue: TFont);
begin
  SetStyleFont(mtsSubtitle, AValue);
end;

function TModernTheme.GetSectionFont: TFont;
begin
  Result := FFonts[mtsSection];
end;

procedure TModernTheme.SetSectionFont(AValue: TFont);
begin
  SetStyleFont(mtsSection, AValue);
end;

function TModernTheme.GetBodyFont: TFont;
begin
  Result := FFonts[mtsBody];
end;

procedure TModernTheme.SetBodyFont(AValue: TFont);
begin
  SetStyleFont(mtsBody, AValue);
end;

function TModernTheme.GetLegendFont: TFont;
begin
  Result := FFonts[mtsLegend];
end;

procedure TModernTheme.SetLegendFont(AValue: TFont);
begin
  SetStyleFont(mtsLegend, AValue);
end;

function TModernTheme.GetNumberFont: TFont;
begin
  Result := FFonts[mtsNumber];
end;

procedure TModernTheme.SetNumberFont(AValue: TFont);
begin
  SetStyleFont(mtsNumber, AValue);
end;

function TModernTheme.GetKpiValueFont: TFont;
begin
  Result := FFonts[mtsKpiValue];
end;

procedure TModernTheme.SetKpiValueFont(AValue: TFont);
begin
  SetStyleFont(mtsKpiValue, AValue);
end;

procedure TModernTheme.SetTertiaryColor(AValue: TColor);
begin
  if FTertiaryColor = AValue then
    Exit;
  FTertiaryColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetPrimaryTextColor(AValue: TColor);
begin
  if FPrimaryTextColor = AValue then
    Exit;
  FPrimaryTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetSecondaryTextColor(AValue: TColor);
begin
  if FSecondaryTextColor = AValue then
    Exit;
  FSecondaryTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetTertiaryTextColor(AValue: TColor);
begin
  if FTertiaryTextColor = AValue then
    Exit;
  FTertiaryTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetFocusTextColor(AValue: TColor);
begin
  if FFocusTextColor = AValue then
    Exit;
  FFocusTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetSelectionTextColor(AValue: TColor);
begin
  if FSelectionTextColor = AValue then
    Exit;
  FSelectionTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetInfoTextColor(AValue: TColor);
begin
  if FInfoTextColor = AValue then
    Exit;
  FInfoTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetErrorTextColor(AValue: TColor);
begin
  if FErrorTextColor = AValue then
    Exit;
  FErrorTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetWarningTextColor(AValue: TColor);
begin
  if FWarningTextColor = AValue then
    Exit;
  FWarningTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetSuccessTextColor(AValue: TColor);
begin
  if FSuccessTextColor = AValue then
    Exit;
  FSuccessTextColor := AValue;
  Changed(False);
end;

function TModernTheme.GetSurfaceColor(AIndex: Integer): TColor;
begin
  Result := ResolveSurfaceColor(TModernSurfaceTone(AIndex));
end;

procedure TModernTheme.SetSurfaceToneColor(AIndex: Integer; Value: TColor);
begin
  if FSurfaceColors[TModernSurfaceTone(AIndex)] = Value then Exit;
  FSurfaceColors[TModernSurfaceTone(AIndex)] := Value;
  Changed(False);
end;

procedure TModernTheme.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  Filer.DefineProperty('MiddleSurfaceColor', @ReadLegacyMiddleSurfaceColor, nil, False);
end;

procedure TModernTheme.ReadLegacyMiddleSurfaceColor(Reader: TReader);
var
  Color: LongInt;
begin
  if Reader.NextValue = vaIdent then
  begin
    if not IdentToColor(Reader.ReadIdent, Color) then Exit;
  end
  else
    Color := Reader.ReadInteger;
  if Color <> clDefault then SurfaceColor := Color;
end;

function TModernTheme.StoreSurfaceColor(AIndex: Integer): Boolean;
begin
  Result := FSurfaceColors[TModernSurfaceTone(AIndex)] <> clDefault;
end;

function TModernTheme.ResolveSurfaceColor(Tone: TModernSurfaceTone): TColor;
var
  Overlay, Base: TColor;
  Percent: Integer;

  function MixChannel(A, B: Byte): Byte;
  begin
    Result := (A * (100 - Percent) + B * Percent + 50) div 100;
  end;

begin
  if Tone in [mstTopSurface..mstSecondarySurface] then
  begin
    Result := FSurfaceColors[Tone];
    if Result <> clDefault then Exit;
  end;
  Result := FSurfaceColor;
  Percent := 12;
  case Tone of
    mstTopSurface:
      begin
        Overlay := clWhite;
        Percent := 8;
      end;
    mstBottomSurface:
      begin
        Overlay := clBlack;
        Percent := 6;
      end;
    mstPrimarySurface:
      begin
        Overlay := FPrimaryColor;
        if Overlay = clDefault then Overlay := EffectiveAccentColor;
      end;
    mstSecondarySurface:
      Overlay := FSecondaryColor;
    else Exit;
  end;
  if ((Result = clNone) or (Result = clDefault)) or (Overlay = clDefault) or (Overlay = clNone) then Exit;
  Base := ColorToRGB(Result);
  Overlay := ColorToRGB(Overlay);
  Result := RGBToColor(MixChannel(Red(Base), Red(Overlay)), MixChannel(Green(Base), Green(Overlay)),
    MixChannel(Blue(Base), Blue(Overlay)));
end;

function TModernTheme.EffectiveAccentColor: TColor;
begin
  Result := FAccentColor;
  if Result = clDefault then
    Result := FFocusColor;
end;

function ModernContrastColor(Background: TColor): TColor;
var
  Luminance: Double;

  function LinearChannel(Value: Byte): Double;
  begin
    Result := Value / 255;
    if Result <= 0.04045 then
      Result := Result / 12.92
    else
      Result := Power((Result + 0.055) / 1.055, 2.4);
  end;

begin
  Background := ColorToRGB(Background);
  Luminance  := 0.2126 * LinearChannel(Red(Background)) + 0.7152 * LinearChannel(Green(Background)) +
    0.0722 * LinearChannel(Blue(Background));
  // At this luminance, black and white give equal contrast.
  if Luminance >= Sqrt(0.0525) - 0.05 then
    Result := clBlack
  else
    Result := clWhite;
end;

function TModernTheme.EffectiveOnAccentColor: TColor;
begin
  if FAccentTextColor <> clDefault then
    Exit(FAccentTextColor);
  Result := ModernContrastColor(EffectiveAccentColor);
end;

function TModernTheme.EffectiveDividerColor: TColor;
begin
  Result := FDividerColor;
  if Result = clDefault then
    Result := FBorderColor;
end;

function TModernTheme.EffectiveButtonColor: TColor;
var
  Surface, Ink: TColor;
begin
  if FButtonColor <> clDefault then
    Exit(FButtonColor);
  Surface := ColorToRGB(FSurfaceColor);
  Ink     := ColorToRGB(FTextColor);
  // A neutral tint gives a borderless button its own surface on either palette.
  Result  := RGBToColor((88 * Red(Surface) + 12 * Red(Ink) + 50) div 100,
    (88 * Green(Surface) + 12 * Green(Ink) + 50) div 100, (88 * Blue(Surface) + 12 * Blue(Ink) + 50) div 100);
end;

function TModernTheme.GetDisplayName: string;
begin
  Result := FName;
end;

procedure TModernTheme.SetName(const AValue: string);
var
  NewName: string;
  Themes: TModernThemes;
  Existing: TModernTheme;
  Manager: TModernThemeManager;
begin
  NewName := Trim(AValue);
  if NewName = FName then
    Exit;
  if NewName = '' then
    raise EComponentError.Create('A theme name cannot be empty.');
  if Collection is TModernThemes then
  begin
    Themes   := TModernThemes(Collection);
    Existing := Themes.Find(NewName);
    if Assigned(Existing) and (Existing <> Self) then
      raise EComponentError.CreateFmt('Theme "%s" already exists.', [NewName]);
    Manager := TModernThemeManager(Themes.Owner);
    if not (csLoading in Manager.ComponentState) and SameText(Manager.FActiveTheme, FName) then
      Manager.FActiveTheme := NewName;
  end;
  FName := NewName;
  Changed(False);
end;

procedure TModernTheme.Assign(Source: TPersistent);
var
  Theme: TModernTheme;
  AStyle: TModernTextStyle;
begin
  if not (Source is TModernTheme) then
  begin
    inherited Assign(Source);
    Exit;
  end;
  Theme := TModernTheme(Source);
  if Theme = Self then
    Exit;
  if Assigned(Collection) then
    Collection.BeginUpdate;
  try
    Name := Theme.Name;
    FDividerColor := Theme.FDividerColor;
    FAccentTextColor := Theme.FAccentTextColor;
    FAccentColor := Theme.FAccentColor;
    FCanvasColor := Theme.FCanvasColor;
    FSurfaceColor := Theme.FSurfaceColor;
    FWindowColor := Theme.FWindowColor;
    FSurfaceColors := Theme.FSurfaceColors;
    FTextColor := Theme.FTextColor;
    FBorderColor := Theme.FBorderColor;
    FFocusColor := Theme.FFocusColor;
    FHoverColor := Theme.FHoverColor;
    FButtonColor := Theme.FButtonColor;
    FMutedTextColor := Theme.FMutedTextColor;
    FSecondaryColor := Theme.FSecondaryColor;
    FPrimaryColor := Theme.FPrimaryColor;
    FInfoColor := Theme.FInfoColor;
    FSuccessColor := Theme.FSuccessColor;
    FWarningColor := Theme.FWarningColor;
    FErrorColor := Theme.FErrorColor;
    FGridHeaderColor := Theme.FGridHeaderColor;
    FGridRowHoverColor := Theme.FGridRowHoverColor;
    FGridFilterBackgroundColor := Theme.FGridFilterBackgroundColor;
    FGridFilterTextColor := Theme.FGridFilterTextColor;
    FGridFooterBackgroundColor := Theme.FGridFooterBackgroundColor;
    FGridFooterTextColor := Theme.FGridFooterTextColor;
    FGridAlternateRowColor := Theme.FGridAlternateRowColor;
    FSelectionColor := Theme.FSelectionColor;
    FTertiaryColor := Theme.FTertiaryColor;
    FPrimaryTextColor := Theme.FPrimaryTextColor;
    FSecondaryTextColor := Theme.FSecondaryTextColor;
    FTertiaryTextColor := Theme.FTertiaryTextColor;
    FFocusTextColor := Theme.FFocusTextColor;
    FSelectionTextColor := Theme.FSelectionTextColor;
    FInfoTextColor := Theme.FInfoTextColor;
    FErrorTextColor := Theme.FErrorTextColor;
    FWarningTextColor := Theme.FWarningTextColor;
    FSuccessTextColor := Theme.FSuccessTextColor;
    for AStyle := Low(FFonts) to High(FFonts) do
      SetStyleFont(AStyle, Theme.FFonts[AStyle]);
    Changed(False);
  finally
    if Assigned(Collection) then
      Collection.EndUpdate;
  end;
end;

procedure TModernTheme.SetAccentColor(AValue: TColor);
begin
  if FAccentColor = AValue then
    Exit;
  FAccentColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetAccentTextColor(AValue: TColor);
begin
  if FAccentTextColor = AValue then
    Exit;
  FAccentTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetDividerColor(AValue: TColor);
begin
  if FDividerColor = AValue then
    Exit;
  FDividerColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetCanvasColor(AValue: TColor);
begin
  if FCanvasColor = AValue then
    Exit;
  FCanvasColor := AValue;
  Changed(False);
end;

function TModernTheme.GetWindowColor: TColor;
begin
  Result := FWindowColor;
  if Result = clDefault then Result := TopSurfaceColor;
end;

function TModernTheme.StoreWindowColor: Boolean;
begin
  Result := FWindowColor <> clDefault;
end;

procedure TModernTheme.SetWindowColor(AValue: TColor);
begin
  if FWindowColor = AValue then Exit;
  FWindowColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetSurfaceColor(AValue: TColor);
begin
  if FSurfaceColor = AValue then
    Exit;
  FSurfaceColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetTextColor(AValue: TColor);
begin
  if FTextColor = AValue then
    Exit;
  FTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetBorderColor(AValue: TColor);
begin
  if FBorderColor = AValue then
    Exit;
  FBorderColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetFocusColor(AValue: TColor);
begin
  if FFocusColor = AValue then
    Exit;
  FFocusColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetMutedTextColor(AValue: TColor);
begin
  if FMutedTextColor = AValue then
    Exit;
  FMutedTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetButtonColor(AValue: TColor);
begin
  if FButtonColor = AValue then
    Exit;
  FButtonColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetHoverColor(AValue: TColor);
begin
  if FHoverColor = AValue then
    Exit;
  FHoverColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetSecondaryColor(AValue: TColor);
begin
  if FSecondaryColor = AValue then
    Exit;
  FSecondaryColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetPrimaryColor(AValue: TColor);
begin
  if FPrimaryColor = AValue then
    Exit;
  FPrimaryColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetInfoColor(AValue: TColor);
begin
  if FInfoColor = AValue then
    Exit;
  FInfoColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetSuccessColor(AValue: TColor);
begin
  if FSuccessColor = AValue then
    Exit;
  FSuccessColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetWarningColor(AValue: TColor);
begin
  if FWarningColor = AValue then
    Exit;
  FWarningColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetErrorColor(AValue: TColor);
begin
  if FErrorColor = AValue then
    Exit;
  FErrorColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetGridRowHoverColor(AValue: TColor);
begin
  if FGridRowHoverColor = AValue then
    Exit;
  FGridRowHoverColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetGridHeaderColor(AValue: TColor);
begin
  if FGridHeaderColor = AValue then
    Exit;
  FGridHeaderColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetGridFilterBackgroundColor(AValue: TColor);
begin
  if FGridFilterBackgroundColor = AValue then
    Exit;
  FGridFilterBackgroundColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetGridFilterTextColor(AValue: TColor);
begin
  if FGridFilterTextColor = AValue then
    Exit;
  FGridFilterTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetGridFooterTextColor(AValue: TColor);
begin
  if FGridFooterTextColor = AValue then
    Exit;
  FGridFooterTextColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetGridFooterBackgroundColor(AValue: TColor);
begin
  if FGridFooterBackgroundColor = AValue then
    Exit;
  FGridFooterBackgroundColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetGridAlternateRowColor(AValue: TColor);
begin
  if FGridAlternateRowColor = AValue then
    Exit;
  FGridAlternateRowColor := AValue;
  Changed(False);
end;

procedure TModernTheme.SetSelectionColor(AValue: TColor);
begin
  if FSelectionColor = AValue then
    Exit;
  FSelectionColor := AValue;
  Changed(False);
end;

constructor TModernThemes.Create(AOwner: TModernThemeManager);
begin
  inherited Create(AOwner, TModernTheme);
end;

procedure TModernThemes.Assign(Source: TPersistent);
var
  Manager: TModernThemeManager;
  ActiveName: string;
begin
  if Source = Self then
    Exit;
  Manager    := TModernThemeManager(Owner);
  ActiveName := Manager.FActiveTheme;
  BeginUpdate;
  try
    inherited Assign(Source);
  finally
    Manager.FActiveTheme := ActiveName;
    EndUpdate;
  end;
end;

function TModernThemes.Add: TModernTheme;
begin
  Result := TModernTheme(inherited Add);
end;

procedure TModernThemes.SetItemName(Item: TCollectionItem);
var
  Theme: TModernTheme;
  Suffix: Integer;
begin
  Theme := TModernTheme(Item);
  if (Theme.Name <> '') and (Find(Theme.Name) = Theme) then
    Exit;
  Suffix := Count;
  repeat
    Theme.FName := 'Theme' + IntToStr(Suffix);
    Inc(Suffix);
  until Find(Theme.Name) = Theme;
end;

function TModernThemes.GetItem(AIndex: Integer): TModernTheme;
begin
  Result := TModernTheme(inherited Items[AIndex]);
end;

function TModernThemes.Find(const AName: string): TModernTheme;
var
  I: Integer;
begin
  if AName <> '' then
    for I := 0 to Count - 1 do
      if SameText(Items[I].Name, AName) then
        Exit(Items[I]);
  Result := nil;
end;

procedure TModernThemes.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  TModernThemeManager(Owner).ThemesChanged;
end;

constructor TModernThemeManager.Create(AOwner: TComponent);

  procedure AddPreset(const AName: string;
    ACanvas, ASurface, AWindow, AText, AMutedText, ABorder, ADivider, AFocus,
    AAccent, AAccentText, ASelection, AHover, AGridHeader, AGridAltRow,
    AError, ASuccess, AWarning, AInfo, ASecondary, APrimary, ATertiary: TColor);
  var
    Theme: TModernTheme;
  begin
    Theme := FThemes.Add;
    Theme.Name := AName;
    Theme.FCanvasColor := ACanvas;
    Theme.FSurfaceColor := ASurface;
    Theme.FSurfaceColors[mstTopSurface] := RGBToColor(
      (94 * 255 + 6 * Red(ASurface)) div 100,
      (94 * 255 + 6 * Green(ASurface)) div 100,
      (94 * 255 + 6 * Blue(ASurface)) div 100);
    Theme.FWindowColor := AWindow;
    Theme.FTextColor := AText;
    Theme.FMutedTextColor := AMutedText;
    Theme.FBorderColor := ABorder;
    Theme.FDividerColor := ADivider;
    Theme.FFocusColor := AFocus;
    Theme.FAccentColor := AAccent;
    Theme.FAccentTextColor := AAccentText;
    Theme.FSelectionColor := ASelection;
    Theme.FHoverColor := AHover;
    Theme.FGridHeaderColor := AGridHeader;
    Theme.FGridAlternateRowColor := AGridAltRow;
    Theme.FErrorColor := AError;
    Theme.FSuccessColor := ASuccess;
    Theme.FWarningColor := AWarning;
    Theme.FInfoColor := AInfo;
    Theme.FSecondaryColor := ASecondary;
    Theme.FPrimaryColor := APrimary;
    Theme.FTertiaryColor := ATertiary;
    // Store editable foreground defaults for each preset background.
    Theme.FPrimaryTextColor := ModernContrastColor(APrimary);
    Theme.FSecondaryTextColor := ModernContrastColor(ASecondary);
    Theme.FTertiaryTextColor := ModernContrastColor(ATertiary);
    Theme.FFocusTextColor := ModernContrastColor(AFocus);
    Theme.FSelectionTextColor := ModernContrastColor(ASelection);
    Theme.FInfoTextColor := ModernContrastColor(AInfo);
    Theme.FErrorTextColor := ModernContrastColor(AError);
    Theme.FWarningTextColor := ModernContrastColor(AWarning);
    Theme.FSuccessTextColor := ModernContrastColor(ASuccess);
  end;

begin
  inherited Create(AOwner);
  FThemes := TModernThemes.Create(Self);
  FThemes.BeginUpdate;
  try
    // Standard OS neutral light palette.
    AddPreset('Light',
      $F3F3F3, $F7F7F7, clWhite, $1A1A1A, $5C5C5C, $8A8A8A, $E0E0E0,
      $C06700, $C06700, $FFFFFF, $FAEBDC, $EAEAEA, $ECECEC, $F7F7F7,
      $1C2BC4, $0F7B0F, $005D9D, $B87200, $616161, $9A4C6B, $736D00);

    // Standard OS neutral dark palette.
    AddPreset('Dark',
      $1E1E1E, $2B2B2B, $3C3C3C, $F0F0F0, $B3B3B3, $787878, $3D3D3D,
      $FFCD60, $FFCD60, $141414, $4D3B26, $383838, $333333, $232323,
      $A499FF, $5FCB6C, $00B9FF, $F0B85C, $A0A0A0, $E89CC5, $CED066);

    // Xolmis catalog light palette.
    AddPreset('Xolmis Light',
      $FEF9F8, $FAF6F5, clWhite, $201C19, $4F4744, $988D8A, $ECE2E0,
      $9B4248, $C5666B, $FFFFFF, $FAECEC, $F8F1F0, $F8F1F0, $FEF9F8,
      $1E26B3, $327D2E, $0953B4, $BD7702, $60655F, $A5426F, $5D6828);

    // Xolmis catalog dark palette.
    AddPreset('Xolmis Dark',
      $231B1A, $2E2423, $3F3635, $EEE5E4, $C0B3B0, $8E7F7C, $4A3C3A,
      $E09BA7, $E09BA7, $231B1A, $4A2C2E, $413130, $413130, $231B1A,
      $808AFF, $76CF6F, $54B4FF, $F0B85C, $A1A6A0, $DE9AB9, $B5C980);

    // Wheat Light palette (based on the catalog's Campo theme).
    AddPreset('Wheat Light',
      $DFEEF4, $F4FCFF, clWhite, $10181B, $2C3E45, $4F666F, $B1CBD6,
      $89353B, $B3545A, $FFFFFF, $F3E2E6, $CEE2EA, $CEE2EA, $DFEEF4,
      $1E26B3, $327D2E, $0953B4, $BD7702, $60655F, $A5426F, $215B56);

    // Wheat Dark palette (dark counterpart to Wheat Light).
    AddPreset('Wheat Dark',
      $141A1D, $1B2327, $2D3538, $E0ECF2, $A3B8C2, $6B808B, $2E3B42,
      $E89EA7, $E89EA7, $141A1D, $4A3034, $242F35, $222D33, $171E21,
      $808AFF, $76CF6F, $54B4FF, $F0B85C, $95A2A8, $DE9AB9, $78C8C1);

    FActiveTheme := 'Light';
  finally
    FThemes.EndUpdate;
  end;
end;

destructor TModernThemeManager.Destroy;
begin
  FOnChange := nil;
  inherited Destroy;
  FreeAndNil(FThemes);
end;

function TModernThemeManager.GetCurrentWindowColor: TColor;
var
  Theme: TModernTheme;
begin
  Theme := CurrentTheme;
  if Theme = nil then Result := clDefault
  else Result := Theme.WindowColor;
end;

function TModernThemeManager.GetCurrentSurfaceColor(AIndex: Integer): TColor;
var
  Theme: TModernTheme;
begin
  Theme := CurrentTheme;
  if Theme = nil then
    Result := clDefault
  else
    Result := Theme.ResolveSurfaceColor(TModernSurfaceTone(AIndex));
end;

function TModernThemeManager.GetCurrentTheme: TModernTheme;
begin
  Result := FThemes.Find(FActiveTheme);
end;

procedure TModernThemeManager.SetThemes(AValue: TModernThemes);
begin
  FThemes.Assign(AValue);
end;

procedure TModernThemeManager.SetActiveTheme(const AValue: string);
var
  Theme: TModernTheme;
  NewName: string;
begin
  NewName := Trim(AValue);
  if csLoading in ComponentState then
  begin
    FActiveTheme := NewName;
    Exit;
  end;
  if NewName <> '' then
  begin
    Theme := FThemes.Find(NewName);
    if not Assigned(Theme) then
      raise EComponentError.CreateFmt('Theme "%s" does not exist.', [NewName]);
    NewName := Theme.Name;
  end;
  if FActiveTheme = NewName then
    Exit;
  FActiveTheme := NewName;
  ThemesChanged;
end;

procedure TModernThemeManager.ThemesChanged;
var
  Theme: TModernTheme;
begin
  if not Assigned(FThemes) or ([csLoading, csDestroying] * ComponentState <> []) then
    Exit;
  if FActiveTheme <> '' then
  begin
    Theme := CurrentTheme;
    if not Assigned(Theme) and (FThemes.Count > 0) then
      Theme := FThemes[0];
    if Assigned(Theme) then
      FActiveTheme := Theme.Name
    else
      FActiveTheme := '';
  end;
  FPONotifyObservers(Self, ooChange, nil);
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernThemeManager.Loaded;
begin
  inherited Loaded;
  ThemesChanged;
end;

procedure TModernThemeManager.DefineProperties(Filer: TFiler);
var
  AncestorHasThemes, AncestorHasActiveTheme: Boolean;
begin
  inherited DefineProperties(Filer);
  AncestorHasThemes      := True;
  AncestorHasActiveTheme := True;
  if Filer.Ancestor is TModernThemeManager then
  begin
    AncestorHasThemes      := TModernThemeManager(Filer.Ancestor).Themes.Count > 0;
    AncestorHasActiveTheme :=
      TModernThemeManager(Filer.Ancestor).ActiveTheme <> '';
  end;
  // An empty collection in a stream does not clear constructor or inherited items.
  Filer.DefineProperty('EmptyThemes', @ReadEmptyThemes, @WriteTrue,
    (FThemes.Count = 0) and AncestorHasThemes);
  // The writer can omit an empty string, while the constructor selects Light.
  Filer.DefineProperty('InactiveTheme', @ReadInactiveTheme, @WriteTrue,
    (FActiveTheme = '') and AncestorHasActiveTheme);
end;

procedure TModernThemeManager.ReadEmptyThemes(AReader: TReader);
begin
  if AReader.ReadBoolean then
    FThemes.Clear;
end;

procedure TModernThemeManager.ReadInactiveTheme(AReader: TReader);
begin
  if AReader.ReadBoolean then
    FActiveTheme := '';
end;

procedure TModernThemeManager.WriteTrue(AWriter: TWriter);
begin
  AWriter.WriteBoolean(True);
end;

class function TModernControlTheme.ManagerOf(Binding: TModernControlTheme): TModernThemeManager;
begin
  Result := nil;
  if Binding <> nil then
    Result := Binding.FManager;
end;

class function TModernControlTheme.PaletteOf(Binding: TModernControlTheme): TModernTheme;
var
  Manager: TModernThemeManager;
begin
  Result  := nil;
  Manager := ManagerOf(Binding);
  if Manager <> nil then
    Result := Manager.CurrentTheme;
end;

class procedure TModernControlTheme.Bind(Control: TControl; var Binding: TModernControlTheme;
  Manager: TModernThemeManager; OnChange: TNotifyEvent);
begin
  if ManagerOf(Binding) = Manager then
    Exit;
  if Binding = nil then
    Binding := TModernControlTheme.Create(Control);
  Binding.FOnChange := OnChange;
  Binding.SetManager(Manager);
end;

procedure TModernControlTheme.SetManager(AValue: TModernThemeManager);
begin
  if FManager <> nil then
    FManager.FPODetachObserver(Self);
  FManager := AValue;
  if FManager <> nil then
    FManager.FPOAttachObserver(Self);
  FPOObservedChanged(FManager, ooChange, nil);
end;

procedure TModernControlTheme.FPOObservedChanged(ASender: TObject; Operation: TFPObservedOperation; Data: Pointer);
begin
  if ASender <> FManager then
    Exit;
  if Operation = ooFree then
    FManager := nil;
  if (Operation in [ooChange, ooFree]) and not (csDestroying in Owner.ComponentState) then
  begin
    if Assigned(FOnChange) then
      FOnChange(Self)
    else
      TControl(Owner).Invalidate;
  end;
end;

destructor TModernControlTheme.Destroy;
begin
  if FManager <> nil then
    FManager.FPODetachObserver(Self);
  inherited Destroy;
end;

initialization
  RegisterClass(TModernThemeManager);

end.
