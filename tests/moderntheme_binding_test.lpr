program ModernThemeBindingTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Classes, SysUtils, Graphics, Types, StdCtrls, ModernThemeManager,
  ModernEdit, ModernGrid, TypInfo, ModernBadge, ModernButton, ModernBitButton, ModernCalendar,
  ModernCheckBox, ModernColorBox, ModernComboBox, ModernDateEdit, ModernEditButton,
  ModernHyperlink, ModernListBox, ModernCheckList, ModernMaskEdit, ModernMemo, ModernNumberBox,
  ModernRadioButton, ModernSwitch, ModernTabs, ModernTimeEdit,
  ModernCalendarHeatmap, ModernHeatmapBar, ModernPanel;

type
  TThemeEdit = class(TModernEdit)
  public
    function PaintedBackground: TColor;
    function PaintedText: TColor;
  end;

  TThemePanel = class(TModernPanel)
  public
    function PaintedBackground: TColor;
    procedure Render(Bitmap: TBitmap; Erase: Boolean = False);
  end;

  TThemeCombo = class(TModernComboBox)
  public
    function PaintedBackground: TColor;
  end;

  TThemeMemo = class(TModernMemo)
  public
    procedure Render(Bitmap: TBitmap);
  end;

  TThemeSwitch = class(TModernSwitch)
  public
    procedure Render(Bitmap: TBitmap);
  end;

  TThemeGrid = class(TModernGrid)
  public
    function EditorInterior: TRect;
  end;

function TThemeEdit.PaintedBackground: TColor;
begin
  Result := EffectiveBackgroundColor;
end;

function TThemeEdit.PaintedText: TColor;
begin
  Result := EffectiveTextColor;
end;

function TThemePanel.PaintedBackground: TColor;
begin
  Result := EffectiveSurfaceColor;
end;

function TThemeCombo.PaintedBackground: TColor;
begin
  Result := EffectiveBackgroundColor;
end;

procedure TThemePanel.Render(Bitmap: TBitmap; Erase: Boolean);
begin
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    if Erase then EraseBackground(Canvas.Handle);
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TThemeMemo.Render(Bitmap: TBitmap);
begin
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TThemeSwitch.Render(Bitmap: TBitmap);
begin
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

function TThemeGrid.EditorInterior: TRect;
begin
  Result := TextEditorCellRect(Rect(10, 30, 130, 70));
end;

procedure Check(Condition: Boolean; const Failure: string);
begin
  if not Condition then
    raise Exception.Create(Failure);
end;

procedure TestBindings;
var
  Manager: TModernThemeManager;
  Edit, LocalEdit: TThemeEdit;
  Grid: TThemeGrid;
  InlineEdit: TModernEdit;
  Selection: TModernGridSelection;
  LeftBefore, I: Integer;
begin
  Manager := TModernThemeManager.Create(nil);
  Edit := TThemeEdit.Create(nil);
  LocalEdit := TThemeEdit.Create(nil);
  Grid := TThemeGrid.Create(nil);
  try
    Edit.Color := clYellow;
    Edit.Font.Color := clNavy;
    LocalEdit.Color := clLime;
    Grid.Appearance.GridLines.Color := clNone;
    Grid.Appearance.GridLines.Style := psSolid;
    Grid.Appearance.GridLines.Width := 3;
    Grid.Options := Grid.Options + [mgoShowVerticalLines];
    LeftBefore := Grid.EditorInterior.Left;
    Edit.ThemeManager := Manager;
    Grid.ThemeManager := Manager;
    Check(Edit.PaintedBackground = Manager.CurrentTheme.WindowColor, 'Initial light palette');
    Check(Grid.EditorInterior.Left = LeftBefore + 1, 'Visible themed line insets editor');
    Grid.Color := clSilver;
    Grid.SetBounds(0, 0, 200, 100);
    Grid.Options := Grid.Options + [mgoEditing, mgoCellSelect];
    Grid.Columns.Add.Width := 100;
    Grid.Rows.Add.Cell(0).Value := 'original';
    Selection := Grid.Selection;
    Selection.LeftColumn := 0;
    Selection.RightColumn := 0;
    Selection.TopRow := 0;
    Selection.BottomRow := 0;
    Grid.Selection := Selection;
    Grid.BeginEdit;
    InlineEdit := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernEdit then
        InlineEdit := TModernEdit(Grid.Components[I]);
    Check(Assigned(InlineEdit), 'Grid opens editor');
    InlineEdit.Text := 'pending';
    Manager.ActiveTheme := 'Dark';
    Check((InlineEdit.Color = Manager.CurrentTheme.WindowColor) and
      (InlineEdit.Font.Color = Manager.CurrentTheme.TextColor) and
      (InlineEdit.Text = 'pending'), 'Switch updates open editor and keeps its candidate');
    Check(Edit.PaintedBackground = Manager.CurrentTheme.WindowColor, 'Switch to Dark');
    Check(Edit.PaintedText = Manager.CurrentTheme.TextColor, 'Dark text');
    Manager.CurrentTheme.BorderColor := clRed;
    Manager.CurrentTheme.DividerColor := clNone;
    Check(Grid.EditorInterior.Left = LeftBefore, 'Hidden divider releases inset');
    Check(Manager.CurrentTheme.BorderColor = clRed, 'Divider keeps the outer border independent');
    Manager.CurrentTheme.WindowColor := clAqua;
    Check(Edit.PaintedBackground = clAqua, 'Theme changes take effect');
    Check(LocalEdit.PaintedBackground = clLime, 'Unlinked editor keeps its colors');
    Check((Edit.Color = clYellow) and (Edit.Font.Color = clNavy) and
      (Grid.Appearance.GridLines.Color = clNone), 'Local appearance remains intact');
    Manager.ActiveTheme := '';
    Check(Edit.PaintedBackground = clYellow, 'Empty active theme uses local appearance');
    Check((InlineEdit.Color = clSilver) and (InlineEdit.Text = 'pending'),
      'Open editor also restores local colors');
    Manager.ActiveTheme := 'Light';
    Edit.ThemeManager := nil;
    Check(Edit.PaintedBackground = clYellow, 'Unlink uses local appearance');
    Edit.ThemeManager := Manager;
    FreeAndNil(Manager);
    Check((Edit.ThemeManager = nil) and (Grid.ThemeManager = nil) and
      (Edit.PaintedBackground = clYellow) and (Grid.EditorInterior.Left = LeftBefore),
      'Freeing shared manager restores both controls');
    Manager := TModernThemeManager.Create(nil);
    Grid.ThemeManager := Manager;
    Edit.ThemeManager := Manager;
    FreeAndNil(Edit);
    Manager.ActiveTheme := 'Dark';
    Check(Grid.ThemeManager = Manager, 'Removing a subscriber keeps remaining bindings');
  finally
    Grid.Free;
    LocalEdit.Free;
    Edit.Free;
    Manager.Free;
  end;
end;

procedure TestStreaming;
const
  FormText = 'object Sample: TComponent' + LineEnding +
    '  object Editor: TThemeEdit' + LineEnding +
    '    ThemeManager = Manager' + LineEnding +
    '    Color = clYellow' + LineEnding +
    '  end' + LineEnding +
    '  object Grid: TThemeGrid' + LineEnding +
    '    ThemeManager = Manager' + LineEnding +
    '  end' + LineEnding +
    '  object Manager: TModernThemeManager' + LineEnding +
    '    ActiveTheme = ''Dark''' + LineEnding +
    '  end' + LineEnding +
    'end';
var
  Source: TStringStream;
  Binary: TMemoryStream;
  Root: TComponent;
  Manager: TModernThemeManager;
  Edit: TThemeEdit;
  Grid: TThemeGrid;
begin
  Source := TStringStream.Create(FormText);
  Binary := TMemoryStream.Create;
  Root := TComponent.Create(nil);
  try
    ObjectTextToBinary(Source, Binary);
    Binary.Position := 0;
    Binary.ReadComponent(Root);
    Manager := Root.FindComponent('Manager') as TModernThemeManager;
    Edit := Root.FindComponent('Editor') as TThemeEdit;
    Grid := Root.FindComponent('Grid') as TThemeGrid;
    Check((Edit.ThemeManager = Manager) and (Grid.ThemeManager = Manager),
      'Stream fixups restore forward references');
    Check((Edit.Color = clYellow) and
      (Edit.PaintedBackground = Manager.CurrentTheme.WindowColor),
      'Stream preserves theme and local appearance');
  finally
    Root.Free;
    Binary.Free;
    Source.Free;
  end;
end;

procedure TestNewTokens;
const
  LegacyText = 'object Manager: TModernThemeManager' + LineEnding +
    '  Themes = <item' + LineEnding +
    '    Name = ''Legacy''' + LineEnding +
    '    FocusColor = clNavy' + LineEnding +
    '    BorderColor = clNone' + LineEnding +
    '  end>' + LineEnding +
    '  ActiveTheme = ''Legacy''' + LineEnding +
    'end';
var
  Source: TStringStream;
  Binary: TMemoryStream;
  Manager, Reloaded: TModernThemeManager;
  Theme: TModernTheme;
begin
  Source := TStringStream.Create(LegacyText);
  Binary := TMemoryStream.Create;
  Manager := nil;
  Reloaded := nil;
  try
    ObjectTextToBinary(Source, Binary);
    Binary.Position := 0;
    Manager := TModernThemeManager(Binary.ReadComponent(nil));
    Theme := Manager.CurrentTheme;
    Check((Theme.AccentColor = clDefault) and (Theme.DividerColor = clDefault) and
      (Theme.TertiaryColor = clDefault) and (Theme.TertiaryTextColor = clDefault) and
      (Theme.SecondaryTextColor = clDefault) and (Theme.FocusTextColor = clDefault),
      'Legacy themes leave new tokens unset');
    Check((Theme.EffectiveAccentColor = clNavy) and
      (Theme.EffectiveDividerColor = clNone) and
      (Theme.EffectiveOnAccentColor = clWhite), 'Legacy token fallback');
    Theme.AccentColor := clYellow;
    Check(Theme.EffectiveOnAccentColor = clBlack, 'Automatic ink on light accent');
    Theme.AccentTextColor := clMaroon;
    Theme.ButtonColor := clTeal;
    Theme.DividerColor := clSilver;
    Binary.Clear;
    Binary.WriteComponent(Manager);
    Binary.Position := 0;
    Reloaded := TModernThemeManager(Binary.ReadComponent(nil));
    Theme := Reloaded.CurrentTheme;
    Check((Theme.EffectiveAccentColor = clYellow) and
      (Theme.EffectiveOnAccentColor = clMaroon) and
      (Theme.EffectiveButtonColor = clTeal) and
      (Theme.EffectiveDividerColor = clSilver) and
      (Theme.FocusColor = clNavy) and (Theme.BorderColor = clNone),
      'Round trip keeps accent, divider and legacy tokens independent');
  finally
    Reloaded.Free;
    Manager.Free;
    Binary.Free;
    Source.Free;
  end;
end;

procedure TestPaletteSubscribers;
const
  Controls: array[0..21] of TComponentClass = (
    TModernEdit, TModernBadge, TModernButton, TModernBitButton, TModernCalendar, TModernCheckBox,
    TModernColorBox, TModernComboBox, TModernDateEdit, TModernEditButton,
    TModernHyperlink, TModernListBox, TModernCheckList, TModernMaskEdit, TModernMemo,
    TModernNumberBox, TModernRadioButton, TModernSwitch, TModernTabs, TModernTimeEdit,
    TModernCalendarHeatmap, TModernHeatmapBar);
var
  Root, Control: TComponent;
  Manager: TModernThemeManager;
  ControlClass: TComponentClass;
  Index: Integer;
begin
  Root := TComponent.Create(nil);
  Manager := TModernThemeManager.Create(nil);
  try
    for ControlClass in Controls do
    begin
      Control := ControlClass.Create(Root);
      SetObjectProp(Control, 'ThemeManager', Manager);
      Check(GetObjectProp(Control, 'ThemeManager') = Manager,
        Control.ClassName + ' exposes the theme binding');
    end;
    Manager.ActiveTheme := 'Dark';
    FreeAndNil(Manager);
    for Index := 0 to Root.ComponentCount - 1 do
    begin
      Control := Root.Components[Index];
      Check(GetObjectProp(Control, 'ThemeManager') = nil,
        Control.ClassName + ' drops the destroyed theme binding');
    end;
  finally
    Manager.Free;
    Root.Free;
  end;
end;

procedure TestBuiltInThemes;
const
  ExpectedNames: array[0..5] of string = (
    'Light', 'Dark', 'Xolmis Light', 'Xolmis Dark', 'Wheat Light', 'Wheat Dark');
  ExpectDark: array[0..5] of Boolean = (
    False, True, False, True, False, True);
var
  Manager: TModernThemeManager;
  Theme: TModernTheme;
  Edit: TThemeEdit;
  I: Integer;
  function Brightness(Color: TColor): Integer;
  begin
    Color := ColorToRGB(Color);
    Result := Integer(Red(Color)) + Green(Color) + Blue(Color);
  end;

  procedure CheckTextPair(const Token: string; Background, Foreground: TColor);
  begin
    Check((Background <> clDefault) and (Background <> clNone) and
      (Foreground = ModernContrastColor(Background)),
      Theme.Name + ' defines the contrasting text color for ' + Token);
  end;

begin
  Manager := TModernThemeManager.Create(nil);
  Edit := TThemeEdit.Create(nil);
  try
    Check(Manager.Themes.Count = Length(ExpectedNames),
      'Built-in theme count matches the six presets');
    Check(Manager.ActiveTheme = 'Light', 'Default active theme is Light');
    Edit.ThemeManager := Manager;
    for I := 0 to High(ExpectedNames) do
    begin
      Theme := Manager.Themes[I];
      Check(Theme.Name = ExpectedNames[I],
        'Built-in preset name at index ' + IntToStr(I));
      Manager.ActiveTheme := ExpectedNames[I];
      Check(Manager.CurrentTheme = Theme,
        'Activating built-in preset ' + ExpectedNames[I]);
      Check((Edit.PaintedBackground = Theme.WindowColor) and
        (Edit.PaintedText = Theme.TextColor),
        'Linked control follows preset ' + ExpectedNames[I]);
      Check((Brightness(Theme.TopSurfaceColor) > Brightness(Theme.SurfaceColor)) and
        (Brightness(Theme.SurfaceColor) > Brightness(Theme.BottomSurfaceColor)),
        Theme.Name + ' has three distinct elevations');
      Check((Theme.PrimarySurfaceColor <> Theme.SurfaceColor) and
        (Theme.SecondarySurfaceColor <> Theme.SurfaceColor),
        Theme.Name + ' derives both tinted surfaces');
      Check(Brightness(Theme.TopSurfaceColor) >= 3 * 240,
        Theme.Name + ' has a near-white top surface');
      if ExpectDark[I] then
        Check(ModernContrastColor(Theme.WindowColor) = clWhite,
          Theme.Name + ' preserves contrast in the editor')
      else
        Check(Theme.WindowColor = clWhite, Theme.Name + ' uses white editor backgrounds');
      if ExpectDark[I] then
        Check(ModernContrastColor(Theme.SurfaceColor) = clWhite,
          ExpectedNames[I] + ' has a dark surface')
      else
        Check(ModernContrastColor(Theme.SurfaceColor) = clBlack,
          ExpectedNames[I] + ' has a light surface');
      Check((Theme.DividerColor <> clDefault) and
        (Theme.AccentColor <> clDefault) and
        (Theme.AccentTextColor <> clDefault) and
        (Theme.SuccessColor <> clDefault) and
        (Theme.WarningColor <> clDefault) and
        (Theme.InfoColor <> clDefault) and
        (Theme.SecondaryColor <> clDefault) and
        (Theme.PrimaryColor <> clDefault),
        ExpectedNames[I] + ' populates divider, accent and semantic tokens');
      CheckTextPair('Primary', Theme.PrimaryColor, Theme.PrimaryTextColor);
      CheckTextPair('Secondary', Theme.SecondaryColor, Theme.SecondaryTextColor);
      CheckTextPair('Tertiary', Theme.TertiaryColor, Theme.TertiaryTextColor);
      CheckTextPair('Focus', Theme.FocusColor, Theme.FocusTextColor);
      CheckTextPair('Selection', Theme.SelectionColor, Theme.SelectionTextColor);
      CheckTextPair('Info', Theme.InfoColor, Theme.InfoTextColor);
      CheckTextPair('Error', Theme.ErrorColor, Theme.ErrorTextColor);
      CheckTextPair('Warning', Theme.WarningColor, Theme.WarningTextColor);
      CheckTextPair('Success', Theme.SuccessColor, Theme.SuccessTextColor);
    end;

    // Verify neutral OS Light/Dark differ from Xolmis Light/Dark.
    Check(Manager.Themes.Find('Light').FocusColor <>
      Manager.Themes.Find('Xolmis Light').FocusColor,
      'OS Light accent differs from Xolmis Light');
    Check(Manager.Themes.Find('Dark').FocusColor <>
      Manager.Themes.Find('Xolmis Dark').FocusColor,
      'OS Dark accent differs from Xolmis Dark');

    // Verify Wheat Light matches the Campo catalog tokens.
    Theme := Manager.Themes.Find('Wheat Light');
    Check((Theme.CanvasColor = $DFEEF4) and (Theme.SurfaceColor = $F4FCFF) and
      (Theme.TextColor = $10181B) and (Theme.MutedTextColor = $2C3E45) and
      (Theme.BorderColor = $4F666F) and (Theme.DividerColor = $B1CBD6) and
      (Theme.FocusColor = $89353B) and (Theme.AccentColor = $B3545A) and
      (Theme.SelectionColor = $F3E2E6) and (Theme.GridHeaderColor = $CEE2EA),
      'Wheat Light matches Campo catalog tokens');

    // Verify Wheat Dark is a warm dark counterpart.
    Theme := Manager.Themes.Find('Wheat Dark');
    Check((Theme.CanvasColor = $141A1D) and (Theme.SurfaceColor = $1B2327) and
      (Theme.TextColor = $E0ECF2) and (Theme.DividerColor = $2E3B42) and
      (Theme.FocusColor = $E89EA7) and (Theme.SelectionColor = $4A3034),
      'Wheat Dark uses warm dark palette tokens');
  finally
    Edit.Free;
    Manager.Free;
  end;
end;

procedure TestSurfaceColors;
var
  Manager: TModernThemeManager;
  Theme: TModernTheme;
  Panel: TThemePanel;
begin
  Manager := TModernThemeManager.Create(nil);
  Panel := TThemePanel.Create(Manager);
  try
    Theme := Manager.Themes.Add;
    Theme.Name := 'Surface test';
    Manager.ActiveTheme := Theme.Name;
    Theme.SurfaceColor := RGBToColor(100, 100, 100);
    Theme.PrimaryColor := clRed;
    Theme.SecondaryColor := clBlue;
    Check(Manager.SurfaceColor = Theme.SurfaceColor, 'legacy surface fallback');
    Check(Manager.TopSurfaceColor = RGBToColor(112, 112, 112), 'top elevation');
    Check(Manager.BottomSurfaceColor = RGBToColor(94, 94, 94), 'bottom elevation');
    Check(Manager.PrimarySurfaceColor = RGBToColor(119, 88, 88), 'primary tint');
    Check(Manager.SecondarySurfaceColor = RGBToColor(88, 88, 119), 'secondary tint');
    Theme.TopSurfaceColor := clFuchsia;
    Check(Manager.TopSurfaceColor = clFuchsia, 'surface override');
    Panel.ThemeManager := Manager;
    Check(Panel.PaintedBackground = Theme.SurfaceColor, 'panel defaults to middle');
    Panel.Tone := mstTopSurface;
    Check(Panel.PaintedBackground = clFuchsia, 'panel uses the selected surface');
    Panel.Tone := mstBottomSurface;
    Check(Panel.PaintedBackground = Manager.BottomSurfaceColor, 'panel uses bottom surface');
    Panel.Tone := mstPrimarySurface;
    Check(Panel.PaintedBackground = Manager.PrimarySurfaceColor, 'panel uses primary surface');
    Panel.Tone := mstSecondarySurface;
    Check(Panel.PaintedBackground = Manager.SecondarySurfaceColor, 'panel uses secondary surface');
    Theme.SecondarySurfaceColor := clAqua;
    Check(Panel.PaintedBackground = clAqua, 'panel follows surface edits');
    Panel.ParentColor := False;
    Panel.Color := clYellow;
    Panel.Tone := mstCustom;
    Check(Panel.PaintedBackground = clYellow, 'custom panel keeps its local color');
  finally
    Manager.Free;
  end;
end;


procedure TestSurfaceStreaming;
const
  FormText = 'object Manager: TModernThemeManager' + LineEnding +
    '  ActiveTheme = ''Legacy''' + LineEnding +
    '  Themes = <item' + LineEnding +
    '    Name = ''Legacy''' + LineEnding +
    '    SurfaceColor = clYellow' + LineEnding +
    '    MiddleSurfaceColor = clSilver' + LineEnding +
    '    TopSurfaceColor = clWhite' + LineEnding +
    '    WindowColor = clCream' + LineEnding +
    '  end>' + LineEnding +
    'end';
var
  Source: TStringStream;
  Binary: TMemoryStream;
  Manager, Restored: TModernThemeManager;
begin
  Source := TStringStream.Create(FormText);
  Binary := TMemoryStream.Create;
  Manager := TModernThemeManager.Create(nil);
  Restored := TModernThemeManager.Create(nil);
  try
    ObjectTextToBinary(Source, Binary);
    Binary.Position := 0;
    Binary.ReadComponent(Manager);
    Check(Manager.SurfaceColor = clSilver, 'Legacy middle surface migrates');
    Binary.Clear;
    Binary.WriteComponent(Manager);
    Binary.Position := 0;
    Binary.ReadComponent(Restored);
    Check(Restored.TopSurfaceColor = clWhite, 'Explicit surface color streams');
    Check(Restored.WindowColor = clCream, 'Explicit editor color streams');
    Restored.CurrentTheme.WindowColor := clDefault;
    Check(Restored.WindowColor = clWhite, 'Automatic editor color uses top surface');
    Restored.CurrentTheme.SurfaceColor := clRed;
    Check(Restored.BottomSurfaceColor = RGBToColor(240, 0, 0),
      'Derived surface stays automatic after streaming');
  finally
    Restored.Free;
    Manager.Free;
    Binary.Free;
    Source.Free;
  end;
end;
procedure TestWindowAndSwitchPaint;
var
  Manager: TModernThemeManager;
  Memo: TThemeMemo;
  Panel: TThemePanel;
  Combo: TThemeCombo;
  Switch: TThemeSwitch;
  Bitmap: TBitmap;
begin
  Manager := TModernThemeManager.Create(nil);
  Memo := TThemeMemo.Create(Manager);
  Panel := TThemePanel.Create(Manager);
  Combo := TThemeCombo.Create(Manager);
  Switch := TThemeSwitch.Create(Manager);
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(120, 40);
    Memo.SetBounds(0, 0, 120, 40);
    Memo.ThemeManager := Manager;
    Manager.CurrentTheme.WindowColor := clAqua;
    Combo.ThemeManager := Manager;
    Combo.Style := csDropDownList;
    Check(Combo.PaintedBackground = Manager.CurrentTheme.HoverColor,
      'selection-only combo uses its own surface');
    Combo.Style := csDropDown;
    Check(Combo.PaintedBackground = clAqua, 'editable combo uses WindowColor');
    Panel.SetBounds(0, 0, 120, 40);
    Panel.ThemeManager := Manager;
    Panel.Tone := mstPrimarySurface;
    Manager.CurrentTheme.PrimarySurfaceColor := clFuchsia;
    Panel.Render(Bitmap);
    Check(Bitmap.Canvas.Pixels[60, 20] = clFuchsia, 'panel paints its selected surface');
    Memo.Render(Bitmap);
    Check(Bitmap.Canvas.Pixels[60, 20] = clAqua, 'memo uses WindowColor');
    Switch.SetBounds(0, 0, 120, 40);
    Switch.ThemeManager := Manager;
    Switch.Color := clLime;
    Switch.Render(Bitmap);
    Check(Bitmap.Canvas.Pixels[0, 0] = clLime, 'opaque switch uses its own color');
    Switch.Transparent := True;
    Switch.Color := clRed;
    Check(Switch.ParentBackground, 'setting Color preserves transparent background');
    Bitmap.Canvas.Brush.Color := clYellow;
    Bitmap.Canvas.FillRect(0, 0, 120, 40);
    Switch.Render(Bitmap);
    Check(Bitmap.Canvas.Pixels[0, 0] = clYellow, 'transparent switch leaves backdrop visible');
    Check(Bitmap.Canvas.Pixels[60, 20] <> clYellow, 'transparent switch paints the track');
  finally
    Bitmap.Free;
    Manager.Free;
  end;
end;

procedure TestPanelCorners;
var
  Panel: TThemePanel;
  Restored: TModernPanel;
  Stream: TMemoryStream;
  Bitmap: TBitmap;
  Scale: Double;
begin
  Panel := TThemePanel.Create(nil);
  Restored := TModernPanel.Create(nil);
  Stream := TMemoryStream.Create;
  Bitmap := TBitmap.Create;
  try
    Check(Panel.Corners = ModernAllCorners, 'panel defaults to four rounded corners');
    Panel.Corners := [mcTopLeft, mcBottomRight];
    Stream.WriteComponent(Panel);
    Stream.Position := 0;
    Stream.ReadComponent(Restored);
    Check(Restored.Corners = Panel.Corners, 'panel corners survive streaming');
    Bitmap.SetSize(40, 40);
    Scale := 1;
    while Scale <= 2 do
    begin
      Bitmap.Canvas.Brush.Color := clWhite;
      Bitmap.Canvas.FillRect(0, 0, 40, 20);
      Bitmap.Canvas.Brush.Color := clLime;
      Bitmap.Canvas.FillRect(0, 20, 40, 40);
      DrawModernRoundedRect(Bitmap.Canvas, Rect(0, 0, 40, 40), 8, 1,
        clRed, clBlue, clNone, Scale, Panel.Corners);
      Check(Bitmap.Canvas.Pixels[0, 0] = clWhite, 'top-left cutout');
      Check(Bitmap.Canvas.Pixels[39, 39] = clLime, 'bottom-right cutout preserves its own backdrop');
      Check(Bitmap.Canvas.Pixels[39, 0] = clBlue, 'square top-right border');
      Check(Bitmap.Canvas.Pixels[0, 39] = clBlue, 'square bottom-left border');
      Check(Bitmap.Canvas.Pixels[38, 1] = clRed, 'square corner fill');
      Check((Bitmap.Canvas.Pixels[3, 1] <> clWhite) and
        (Bitmap.Canvas.Pixels[3, 1] <> clBlue), 'mixed corners blend the curved edge');
      Scale := Scale + 0.5;
    end;
    {$IFDEF LCLCocoa}
    Panel.SetBounds(0, 0, 40, 40);
    Panel.CornerRadius := 8;
    Panel.Color := clRed;
    Panel.BorderColor := clBlue;
    Bitmap.Canvas.Brush.Color := clWhite;
    Bitmap.Canvas.FillRect(0, 0, 40, 20);
    Bitmap.Canvas.Brush.Color := clLime;
    Bitmap.Canvas.FillRect(0, 20, 40, 40);
    Panel.Render(Bitmap, True);
    Check(Bitmap.Canvas.Pixels[0, 0] = clWhite, 'panel erase leaves the top backdrop intact');
    Check(Bitmap.Canvas.Pixels[39, 39] = clLime, 'panel erase leaves the bottom backdrop intact');
    Check(Bitmap.Canvas.Pixels[39, 0] = clBlue, 'the square corner remains opaque');
    {$ENDIF}
  finally
    Bitmap.Free;
    Stream.Free;
    Restored.Free;
    Panel.Free;
  end;
end;

procedure TestRadioButtonAutoSize;
var
  Radio: TModernRadioButton;
  DPI, W, H: Integer;
begin
  Radio := TModernRadioButton.Create(nil);
  try
    Check(Radio.Height = 32, 'radio button keeps its default fixed height');
    Radio.AutoSize := True;
    for DPI in [96, 144, 192] do
    begin
      Radio.Font.PixelsPerInch := DPI;
      Radio.GetPreferredSize(W, H);
      Check(H = Radio.Scale96ToFont(16) + 2 * Radio.Scale96ToFont(1),
        'compact radio height fits the full indicator at ' + IntToStr(DPI) + ' DPI');
    end;
  finally
    Radio.Free;
  end;
end;

begin
  TestRadioButtonAutoSize;
  TestSurfaceColors;
  TestSurfaceStreaming;
  TestWindowAndSwitchPaint;
  TestPanelCorners;
  RegisterClasses([TThemeEdit, TThemeGrid]);
  TestBuiltInThemes;
  TestBindings;
  TestStreaming;
  TestNewTokens;
  TestPaletteSubscribers;
end.
