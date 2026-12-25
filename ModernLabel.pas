unit ModernLabel;

{$mode objfpc}{$H+}

interface

uses
  Classes, StdCtrls, Types, Graphics, ModernThemeManager;

type
  TModernLabelTone = (mltDefault, mltPrimary, mltSecondary, mltTertiary,
    mltFocus, mltSelection, mltMuted, mltInfo, mltError, mltWarning, mltSuccess,
    mltOnPrimary, mltOnSecondary, mltOnTertiary, mltOnFocus, mltOnSelection,
    mltOnInfo, mltOnError, mltOnWarning, mltOnSuccess, mltCustom);

  TModernLabel = class(TLabel)
  private
    FThemeBinding: TModernControlTheme;
    FStyle: TModernTextStyle;
    FTone: TModernLabelTone;
    procedure SetStyle(Value: TModernTextStyle);
    procedure SetTone(Value: TModernLabelTone);
    procedure ThemeChanged(Sender: TObject);
    function ToneColor(APalette: TModernTheme): TColor;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
  protected
    function EffectiveTheme: TModernTheme; virtual;
    function ThemeTextColor(APalette: TModernTheme): TColor; virtual;
    procedure DoDrawText(var Rect: TRect; Flags: Longint); override;
  published
    property Style: TModernTextStyle read FStyle write SetStyle default mtsDefault;
    property Tone: TModernLabelTone read FTone write SetTone default mltDefault;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
  end;

implementation

uses
  LCLType;

function TModernLabel.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernLabel.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value, @ThemeChanged);
end;

function TModernLabel.EffectiveTheme: TModernTheme;
begin
  Result := TModernControlTheme.PaletteOf(FThemeBinding);
end;

function TModernLabel.ThemeTextColor(APalette: TModernTheme): TColor;
begin
  Result := APalette.TextColor;
end;

procedure TModernLabel.SetStyle(Value: TModernTextStyle);
begin
  if FStyle = Value then
    Exit;
  FStyle := Value;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernLabel.SetTone(Value: TModernLabelTone);
begin
  if FTone = Value then
    Exit;
  FTone := Value;
  Invalidate;
end;

procedure TModernLabel.ThemeChanged(Sender: TObject);
begin
  if FStyle <> mtsDefault then
  begin
    InvalidatePreferredSize;
    AdjustSize;
  end;
  Invalidate;
end;

function TModernLabel.ToneColor(APalette: TModernTheme): TColor;
var
  Background: TColor;
  OnColor: Boolean;
begin
  case FTone of
    mltCustom: Exit(Font.Color);
    mltDefault: Exit(ThemeTextColor(APalette));
    mltMuted: Exit(APalette.MutedTextColor);
  end;
  OnColor := FTone in [mltOnPrimary..mltOnSuccess];
  case FTone of
    mltPrimary, mltOnPrimary: Background := APalette.PrimaryColor;
    mltSecondary, mltOnSecondary: Background := APalette.SecondaryColor;
    mltTertiary, mltOnTertiary: Background := APalette.TertiaryColor;
    mltFocus, mltOnFocus: Background := APalette.FocusColor;
    mltSelection, mltOnSelection: Background := APalette.SelectionColor;
    mltInfo, mltOnInfo: Background := APalette.InfoColor;
    mltError, mltOnError: Background := APalette.ErrorColor;
    mltWarning, mltOnWarning: Background := APalette.WarningColor;
    mltSuccess, mltOnSuccess: Background := APalette.SuccessColor;
  else
    Background := APalette.TextColor;
  end;
  if (Background = clDefault) or (Background = clNone) then
    case FTone of
      mltPrimary, mltOnPrimary: Background := APalette.EffectiveAccentColor;
      mltTertiary, mltOnTertiary: Background := APalette.MutedTextColor;
    else
      Background := APalette.TextColor;
    end;
  if not OnColor then
    Exit(Background);

  case FTone of
    mltOnPrimary: Result := APalette.PrimaryTextColor;
    mltOnSecondary: Result := APalette.SecondaryTextColor;
    mltOnTertiary: Result := APalette.TertiaryTextColor;
    mltOnFocus: Result := APalette.FocusTextColor;
    mltOnSelection: Result := APalette.SelectionTextColor;
    mltOnInfo: Result := APalette.InfoTextColor;
    mltOnError: Result := APalette.ErrorTextColor;
    mltOnWarning: Result := APalette.WarningTextColor;
    mltOnSuccess: Result := APalette.SuccessTextColor;
  else
    Result := clDefault;
  end;
  if (Result = clDefault) or (Result = clNone) then
    Result := ModernContrastColor(Background);
end;

procedure TModernLabel.DoDrawText(var Rect: TRect; Flags: Longint);
var
  Palette: TModernTheme;
  Styled: Boolean;
  SavedColor: TColor;
begin
  Palette := EffectiveTheme;
  if Palette = nil then
  begin
    inherited DoDrawText(Rect, Flags);
    Exit;
  end;

  Styled := FStyle <> mtsDefault;
  SavedColor := Canvas.Font.Color;
  try
    if Styled then
    begin
      Canvas.Font.PixelsPerInch := Font.PixelsPerInch;
      Canvas.Font.Assign(Palette.StyleFonts[FStyle]);
      // TLabel uses the control's orientation when calculating its geometry.
      Canvas.Font.Orientation := Font.Orientation;
    end;
    if (Flags and DT_CALCRECT = 0) and IsEnabled then
      Canvas.Font.Color := ToneColor(Palette);
    inherited DoDrawText(Rect, Flags);
  finally
    if Styled then
      Canvas.Font.Assign(Font);
    Canvas.Font.Color := SavedColor;
  end;
end;

initialization
  RegisterClass(TModernLabel);

end.
