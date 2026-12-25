program ModernControlsAppearanceFixesTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Controls, Graphics, Types, Math,
  ModernThemeManager, ModernButton, ModernButtonGroup, ModernColorGrid,
  ModernTabs, ModernNavDrawer, ModernMemo, ModernTimeEdit, ModernChips;

type
  TButtonGroupAccess = class(TModernButtonGroup)
  public
    procedure Render(Bmp: TBitmap);
  end;

  TColorGridAccess = class(TModernColorGrid)
  public
    procedure Render(Bmp: TBitmap);
  end;

  TTabsAccess = class(TModernTabs)
  public
    procedure Render(Bmp: TBitmap);
  end;

  TNavDrawerAccess = class(TModernNavDrawer)
  public
    procedure Render(Bmp: TBitmap);
  end;

  TMemoAccess = class(TModernMemo)
  public
    procedure Render(Bmp: TBitmap);
  end;

  TChipAccess = class(TModernChip)
  public
    procedure Render(Bmp: TBitmap);
  end;

procedure TButtonGroupAccess.Render(Bmp: TBitmap);
begin
  Bmp.SetSize(Width, Height);
  Bmp.Canvas.Brush.Style := bsSolid;
  Bmp.Canvas.Brush.Color := clWhite;
  Bmp.Canvas.FillRect(0, 0, Width, Height);
  Canvas.Handle := Bmp.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TColorGridAccess.Render(Bmp: TBitmap);
begin
  Bmp.SetSize(Width, Height);
  Bmp.Canvas.Brush.Style := bsSolid;
  Bmp.Canvas.Brush.Color := clWhite;
  Bmp.Canvas.FillRect(0, 0, Width, Height);
  Canvas.Handle := Bmp.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TTabsAccess.Render(Bmp: TBitmap);
begin
  Bmp.SetSize(Width, Height);
  Bmp.Canvas.Brush.Style := bsSolid;
  Bmp.Canvas.Brush.Color := clWhite;
  Bmp.Canvas.FillRect(0, 0, Width, Height);
  Canvas.Handle := Bmp.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TNavDrawerAccess.Render(Bmp: TBitmap);
begin
  Bmp.SetSize(Width, Height);
  Bmp.Canvas.Brush.Style := bsSolid;
  Bmp.Canvas.Brush.Color := clWhite;
  Bmp.Canvas.FillRect(0, 0, Width, Height);
  Canvas.Handle := Bmp.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TMemoAccess.Render(Bmp: TBitmap);
begin
  Bmp.SetSize(Width, Height);
  Bmp.Canvas.Brush.Style := bsSolid;
  Bmp.Canvas.Brush.Color := clWhite;
  Bmp.Canvas.FillRect(0, 0, Width, Height);
  Canvas.Handle := Bmp.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TChipAccess.Render(Bmp: TBitmap);
begin
  Bmp.SetSize(Width, Height);
  Bmp.Canvas.Brush.Style := bsSolid;
  Bmp.Canvas.Brush.Color := clWhite;
  Bmp.Canvas.FillRect(0, 0, Width, Height);
  Canvas.Handle := Bmp.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure Check(Cond: Boolean; const Msg: string);
begin
  if not Cond then
    raise Exception.Create('Assertion failed: ' + Msg);
end;

function ColorDistance(A, B: TColor): Integer;
var
  R1, G1, B1, R2, G2, B2: Byte;
begin
  RedGreenBlue(ColorToRGB(A), R1, G1, B1);
  RedGreenBlue(ColorToRGB(B), R2, G2, B2);
  Result := Abs(R1 - R2) + Abs(G1 - G2) + Abs(B1 - B2);
end;

procedure TestDisabledButtonGroup(Form: TForm; TM: TModernThemeManager; Bmp: TBitmap);
var
  BG: TButtonGroupAccess;
  EnabledPx, DisabledPx: TColor;
begin
  BG := TButtonGroupAccess.Create(Form);
  try
    BG.Parent := Form;
    BG.SetBounds(10, 10, 200, 32);
    BG.Items.Add.Caption := 'One';
    BG.Items.Add.Caption := 'Two';
    BG.ItemIndex := 0;
    BG.HandleNeeded;

    // Unthemed
    BG.Enabled := True;
    BG.Render(Bmp);
    EnabledPx := ColorToRGB(Bmp.Canvas.Pixels[10, 4]);
    BG.Enabled := False;
    BG.Render(Bmp);
    DisabledPx := ColorToRGB(Bmp.Canvas.Pixels[10, 4]);
    Check(DisabledPx <> EnabledPx, 'TModernButtonGroup unthemed disabled selection differs from enabled');

    // Themed Light & Dark
    BG.ThemeManager := TM;
    TM.ActiveTheme := 'Light';
    BG.Enabled := True;
    BG.Render(Bmp);
    EnabledPx := ColorToRGB(Bmp.Canvas.Pixels[10, 4]);
    BG.Enabled := False;
    BG.Render(Bmp);
    DisabledPx := ColorToRGB(Bmp.Canvas.Pixels[10, 4]);
    Check(DisabledPx = ColorToRGB(TM.CurrentTheme.EffectiveDividerColor),
      'TModernButtonGroup Light disabled selection uses EffectiveDividerColor');
    Check(DisabledPx <> EnabledPx, 'TModernButtonGroup Light disabled differs from enabled');

    TM.ActiveTheme := 'Dark';
    BG.Enabled := False;
    BG.Render(Bmp);
    DisabledPx := ColorToRGB(Bmp.Canvas.Pixels[10, 4]);
    Check(DisabledPx = ColorToRGB(TM.CurrentTheme.EffectiveDividerColor),
      'TModernButtonGroup Dark disabled selection uses EffectiveDividerColor');
  finally
    BG.Free;
  end;
end;

procedure TestDisabledColorGrid(Form: TForm; TM: TModernThemeManager; Bmp: TBitmap);
var
  CG: TColorGridAccess;
  X, Y, EnabledAccentHits, DisabledAccentHits, DisabledMutedHits: Integer;
  Px, AccentRGB, MutedRGB: TColor;
begin
  CG := TColorGridAccess.Create(Form);
  try
    CG.Parent := Form;
    CG.SetBounds(10, 50, 180, 60);
    CG.Items.Clear;
    CG.Items.Add.Color := clRed;
    CG.Items.Add.Color := clLime;
    CG.Items[0].Selected := True;
    CG.ThemeManager := TM;
    TM.ActiveTheme := 'Light';
    CG.HandleNeeded;

    AccentRGB := ColorToRGB(TM.CurrentTheme.EffectiveAccentColor);
    MutedRGB := ColorToRGB(TM.CurrentTheme.BorderColor);

    CG.Enabled := True;
    CG.Render(Bmp);
    EnabledAccentHits := 0;
    for Y := 0 to CG.Height - 1 do
      for X := 0 to CG.Width - 1 do
        if ColorDistance(Bmp.Canvas.Pixels[X, Y], AccentRGB) < 12 then
          Inc(EnabledAccentHits);
    Check(EnabledAccentHits > 0, 'TModernColorGrid enabled selection draws accent ring');

    CG.Enabled := False;
    CG.Render(Bmp);
    DisabledAccentHits := 0;
    DisabledMutedHits := 0;
    for Y := 0 to CG.Height - 1 do
      for X := 0 to CG.Width - 1 do
      begin
        Px := Bmp.Canvas.Pixels[X, Y];
        if ColorDistance(Px, AccentRGB) < 12 then
          Inc(DisabledAccentHits);
        if ColorDistance(Px, MutedRGB) < 12 then
          Inc(DisabledMutedHits);
      end;
    Check(DisabledAccentHits = 0, 'TModernColorGrid disabled selection does not draw accent ring');
    Check(DisabledMutedHits > 0, 'TModernColorGrid disabled selection draws muted border ring');
  finally
    CG.Free;
  end;
end;

procedure TestDisabledTabs(Form: TForm; TM: TModernThemeManager; Bmp: TBitmap);
var
  Tabs: TTabsAccess;
  EnabledPx, DisabledPx: TColor;
begin
  Tabs := TTabsAccess.Create(Form);
  try
    Tabs.Parent := Form;
    Tabs.SetBounds(10, 120, 260, 36);
    Tabs.Tabs.Add.Caption := 'Alpha';
    Tabs.Tabs.Add.Caption := 'Beta';
    Tabs.TabIndex := 0;
    Tabs.ThemeManager := TM;
    TM.ActiveTheme := 'Light';
    Tabs.HandleNeeded;

    // mtsBorder indicator bar at bottom of first tab
    Tabs.Style := mtsBorder;
    Tabs.Enabled := True;
    Tabs.Render(Bmp);
    EnabledPx := ColorToRGB(Bmp.Canvas.Pixels[30, Tabs.Height - 1]);
    Tabs.Enabled := False;
    Tabs.Render(Bmp);
    DisabledPx := ColorToRGB(Bmp.Canvas.Pixels[30, Tabs.Height - 1]);
    Check(EnabledPx = ColorToRGB(TM.CurrentTheme.EffectiveAccentColor),
      'TModernTabs mtsBorder enabled uses EffectiveAccentColor');
    Check(DisabledPx = ColorToRGB(TM.CurrentTheme.BorderColor),
      'TModernTabs mtsBorder disabled uses BorderColor');

    // mtsBox selection fill
    Tabs.Style := mtsBox;
    Tabs.Enabled := True;
    Tabs.Render(Bmp);
    EnabledPx := ColorToRGB(Bmp.Canvas.Pixels[12, 6]);
    Tabs.Enabled := False;
    Tabs.Render(Bmp);
    DisabledPx := ColorToRGB(Bmp.Canvas.Pixels[12, 6]);
    Check(EnabledPx = ColorToRGB(TM.CurrentTheme.SelectionColor),
      'TModernTabs mtsBox enabled uses SelectionColor');
    Check(DisabledPx = ColorToRGB(TM.CurrentTheme.EffectiveDividerColor),
      'TModernTabs mtsBox disabled uses EffectiveDividerColor');
  finally
    Tabs.Free;
  end;
end;

procedure TestDisabledNavDrawer(Form: TForm; TM: TModernThemeManager; Bmp: TBitmap);
var
  Nav: TNavDrawerAccess;
  EnabledPx, DisabledPx, EnabledBarPx, DisabledBarPx: TColor;
begin
  Nav := TNavDrawerAccess.Create(Form);
  try
    Nav.Parent := Form;
    Nav.SetBounds(10, 170, 220, 180);
    Nav.Items.Add.Caption := 'Home';
    Nav.Items.Add.Caption := 'Settings';
    Nav.SelectedIndex := 0;
    Nav.ThemeManager := TM;
    TM.ActiveTheme := 'Light';
    Nav.HandleNeeded;

    // First item row is right below title row (RowHeight = 40 -> Y ~ 60)
    Nav.Enabled := True;
    Nav.Render(Bmp);
    EnabledPx := ColorToRGB(Bmp.Canvas.Pixels[180, 60]);
    EnabledBarPx := ColorToRGB(Bmp.Canvas.Pixels[11, 60]);

    Nav.Enabled := False;
    Nav.Render(Bmp);
    DisabledPx := ColorToRGB(Bmp.Canvas.Pixels[180, 60]);
    DisabledBarPx := ColorToRGB(Bmp.Canvas.Pixels[11, 60]);

    Check(EnabledPx = ColorToRGB(TM.CurrentTheme.SelectionColor),
      'TModernNavDrawer enabled selection uses SelectionColor');
    Check(DisabledPx = ColorToRGB(TM.CurrentTheme.EffectiveDividerColor),
      'TModernNavDrawer disabled selection uses EffectiveDividerColor');
    Check(EnabledBarPx = ColorToRGB(TM.CurrentTheme.EffectiveAccentColor),
      'TModernNavDrawer enabled indicator uses EffectiveAccentColor');
    Check(DisabledBarPx = ColorToRGB(TM.CurrentTheme.BorderColor),
      'TModernNavDrawer disabled indicator uses BorderColor');
  finally
    Nav.Free;
  end;
end;

procedure TestDisabledMemo(Form: TForm; TM: TModernThemeManager; Bmp: TBitmap);
var
  Memo: TMemoAccess;
  EnabledPx, DisabledPx: TColor;
begin
  Memo := TMemoAccess.Create(Form);
  try
    Memo.Parent := Form;
    Memo.SetBounds(250, 10, 200, 80);
    Memo.Lines.Text := 'Hello world';
    Memo.HandleNeeded;

    // Unthemed
    Memo.Enabled := True;
    Memo.Render(Bmp);
    EnabledPx := ColorToRGB(Bmp.Canvas.Pixels[100, 40]);
    Memo.Enabled := False;
    Memo.Render(Bmp);
    DisabledPx := ColorToRGB(Bmp.Canvas.Pixels[100, 40]);
    Check(DisabledPx <> EnabledPx, 'TModernMemo unthemed disabled surface differs from enabled');

    // Themed Light & Dark
    Memo.ThemeManager := TM;
    TM.ActiveTheme := 'Light';
    Memo.Enabled := True;
    Memo.Render(Bmp);
    EnabledPx := ColorToRGB(Bmp.Canvas.Pixels[100, 40]);
    Memo.Enabled := False;
    Memo.Render(Bmp);
    DisabledPx := ColorToRGB(Bmp.Canvas.Pixels[100, 40]);
    Check(EnabledPx = ColorToRGB(TM.CurrentTheme.SurfaceColor),
      'TModernMemo themed enabled uses SurfaceColor');
    Check(DisabledPx = ColorToRGB(TM.CurrentTheme.CanvasColor),
      'TModernMemo themed disabled uses CanvasColor');

    TM.ActiveTheme := 'Dark';
    Memo.Enabled := False;
    Memo.Render(Bmp);
    DisabledPx := ColorToRGB(Bmp.Canvas.Pixels[100, 40]);
    Check(DisabledPx = ColorToRGB(TM.CurrentTheme.CanvasColor),
      'TModernMemo Dark disabled uses CanvasColor');
  finally
    Memo.Free;
  end;
end;

procedure TestTimeEditClockAA(Bmp: TBitmap);
var
  X, Y, SolidInk, BlendedInk: Integer;
  Px: TColor;
begin
  Bmp.SetSize(24, 24);
  Bmp.Canvas.Brush.Style := bsSolid;
  Bmp.Canvas.Brush.Color := clWhite;
  Bmp.Canvas.FillRect(0, 0, 24, 24);
  DrawModernClock(Bmp.Canvas, Rect(4, 4, 20, 20), clBlack, 2.0);

  Check(ColorToRGB(Bmp.Canvas.Pixels[0, 0]) = ColorToRGB(clWhite),
    'DrawModernClock preserves backdrop outside icon');
  Check(ColorToRGB(Bmp.Canvas.Pixels[4, 4]) = ColorToRGB(clWhite),
    'DrawModernClock preserves backdrop at icon corner (colTransparent)');

  SolidInk := 0;
  BlendedInk := 0;
  for Y := 4 to 19 do
    for X := 4 to 19 do
    begin
      Px := ColorToRGB(Bmp.Canvas.Pixels[X, Y]);
      if ColorDistance(Px, clBlack) < 90 then
        Inc(SolidInk)
      else if ColorDistance(Px, clWhite) >= 20 then
        Inc(BlendedInk);
    end;
  Check(SolidInk > 10, 'DrawModernClock renders crisp dark clock stroke');
  Check(BlendedInk > 10, 'DrawModernClock renders smooth antialiased edge pixels');
end;

procedure TestChipsEditChipContrast(Form: TForm; TM: TModernThemeManager; Bmp: TBitmap);
const
  ThemeNames: array[0..5] of string = (
    'Light', 'Dark', 'Xolmis Light', 'Xolmis Dark', 'Wheat Light', 'Wheat Dark'
  );
var
  Edit: TModernChipsEdit;
  Chip: TModernChip;
  I: Integer;
  FieldBg, ChipPx: TColor;
begin
  Edit := TModernChipsEdit.Create(Form);
  try
    Edit.Parent := Form;
    Edit.SetBounds(250, 110, 240, 36);
    Edit.Text := 'alpha';
    Edit.HandleNeeded;
    Edit.AddChip('alpha');
    Check(Edit.Items.Count = 1, 'TModernChipsEdit created one chip');
    Chip := Edit.Chips[0];

    // Unthemed
    TChipAccess(Chip).Render(Bmp);
    FieldBg := ColorToRGB(Edit.Color);
    if Edit.Color = clWindow then
      FieldBg := ColorToRGB(clWindow);
    ChipPx := ColorToRGB(Bmp.Canvas.Pixels[Chip.Width div 2, 3]);
    Check(ChipPx <> FieldBg,
      'TModernChipsEdit unthemed chip fill differs from field background');

    // All 6 built-in themes
    Edit.ThemeManager := TM;
    for I := Low(ThemeNames) to High(ThemeNames) do
    begin
      TM.ActiveTheme := ThemeNames[I];
      FieldBg := ColorToRGB(TM.CurrentTheme.SurfaceColor);
      TChipAccess(Chip).Render(Bmp);
      ChipPx := ColorToRGB(Bmp.Canvas.Pixels[Chip.Width div 2, 3]);
      Check(ChipPx <> FieldBg,
        Format('TModernChipsEdit chip fill differs from SurfaceColor in theme "%s"', [ThemeNames[I]]));
    end;
  finally
    Edit.Free;
  end;
end;

var
  Form: TForm;
  TM: TModernThemeManager;
  Bmp: TBitmap;
begin
  try
    Application.Initialize;
    Form := TForm.CreateNew(nil);
    TM := TModernThemeManager.Create(Form);
    Bmp := TBitmap.Create;
    try
      Form.SetBounds(100, 100, 600, 420);
      Form.HandleNeeded;

      TestDisabledButtonGroup(Form, TM, Bmp);
      TestDisabledColorGrid(Form, TM, Bmp);
      TestDisabledTabs(Form, TM, Bmp);
      TestDisabledNavDrawer(Form, TM, Bmp);
      TestDisabledMemo(Form, TM, Bmp);
      TestTimeEditClockAA(Bmp);
      TestChipsEditChipContrast(Form, TM, Bmp);

      WriteLn('PASS: ModernControls appearance fixes verified');
    finally
      Bmp.Free;
      Form.Free;
    end;
  except
    on E: Exception do
    begin
      WriteLn(StdErr, 'FAIL ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
