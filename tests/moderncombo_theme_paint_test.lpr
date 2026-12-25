program ModernComboThemePaintTest;
{$mode objfpc}{$H+}
uses Interfaces, Forms, Classes, SysUtils, Controls, Graphics, ModernThemeManager,
  ModernButton, ModernComboBox;
type
  TButtonAccess = class(TModernButton)
    procedure Render(Target: TBitmap);
  end;

procedure TButtonAccess.Render(Target: TBitmap);
begin
  Canvas.Handle := Target.Canvas.Handle;
  try
    Canvas.Font.Assign(Font);
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure Check(Passed: Boolean; const Msg: string);
begin
  if not Passed then raise Exception.Create(Msg);
end;

var
  Manager: TModernThemeManager;
  Combo: TModernComboBox;
  B: TBitmap;
  X, Y, DarkPixels, LightPixels: Integer;
begin
  Application.Initialize;
  Manager := TModernThemeManager.Create(nil);
  Combo := TModernComboBox.Create(nil);
  B := TBitmap.Create;
  try
    Combo.SetBounds(0, 0, 160, 32);
    Combo.Button.Color := clWhite;
    Combo.Button.Font.Color := clNavy;
    Combo.Button.BorderColor := clNone;
    Combo.ThemeManager := Manager;
    Manager.ActiveTheme := 'Dark';
    B.SetSize(Combo.Button.Width, Combo.Button.Height);
    TButtonAccess(Combo.Button).Render(B);
    DarkPixels := 0;
    LightPixels := 0;
    for Y := 2 to B.Height - 3 do
      for X := 2 to B.Width - 3 do
      begin
        if ColorToRGB(B.Canvas.Pixels[X,Y]) = ColorToRGB(Manager.CurrentTheme.EffectiveButtonColor) then
          Inc(DarkPixels);
        if (Red(B.Canvas.Pixels[X,Y]) > 150) and (Y > B.Height div 2 - 4) and
          (Y < B.Height div 2 + 4) and (X > B.Width div 2 - 5) and (X < B.Width div 2 + 5) then
          Inc(LightPixels);
      end;
    Check(DarkPixels > 50, 'Embedded button must draw a dark surface');
    Check(LightPixels > 0, 'Embedded button must draw a contrasting light chevron');
    Check((Combo.Button.Color = clWhite) and (Combo.Button.Font.Color = clNavy),
      'Local colors must survive themed rendering');
    Manager.CurrentTheme.AccentColor := clMaroon;
    Manager.CurrentTheme.AccentTextColor := clYellow;
    Combo.Button.Primary := True;
    TButtonAccess(Combo.Button).Render(B);
    Check(ColorToRGB(B.Canvas.Pixels[3, B.Height div 2]) = ColorToRGB(clMaroon),
      'Primary action uses the accent as its face');
    Check(TButtonAccess(Combo.Button).EffectiveSymbolColor(clNavy) = clYellow,
      'Primary action uses the paired ink for its symbol');
    Combo.Button.Primary := False;
    Manager.ActiveTheme := 'Light';
    Check(Manager.CurrentTheme.EffectiveButtonColor <> Manager.CurrentTheme.SurfaceColor,
      'Default light button surface differs from its field');
    TButtonAccess(Combo.Button).Render(B);
    Check(ColorToRGB(B.Canvas.Pixels[3, B.Height div 2]) =
      ColorToRGB(Manager.CurrentTheme.EffectiveButtonColor), 'Borderless light button face');
    Manager.CurrentTheme.ButtonColor := clNavy;
    TButtonAccess(Combo.Button).Render(B);
    Check(ColorToRGB(B.Canvas.Pixels[3, B.Height div 2]) = ColorToRGB(clNavy),
      'Custom button surface appears without changing the field');
    Check(TButtonAccess(Combo.Button).EffectiveSymbolColor(clNavy) = clWhite,
      'Custom dark surface uses light ink');
    Combo.ThemeManager := nil;
    TButtonAccess(Combo.Button).Render(B);
    Check(ColorToRGB(B.Canvas.Pixels[3, B.Height div 2]) = ColorToRGB(clWhite),
      'Unlinking restores the original button face');
    Writeln('PASS: Cocoa dark embedded button face, chevron and local fallback');
  finally
    B.Free;
    Combo.Free;
    Manager.Free;
  end;
end.
