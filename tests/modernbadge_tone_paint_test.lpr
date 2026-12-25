program ModernBadgeTonePaintTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Graphics, Types, SysUtils, ModernBadge, ModernThemeManager;

procedure CheckColor(Bitmap: TBitmap; Color: TColor; const Scenario: string; Tolerance: Integer = 0);
var
  X, Y: Integer;
  Pixel: TColor;
begin
  Color := ColorToRGB(Color);
  for Y := 0 to Bitmap.Height - 1 do
    for X := 0 to Bitmap.Width - 1 do
    begin
      Pixel := ColorToRGB(Bitmap.Canvas.Pixels[X, Y]);
      if (Abs(Red(Pixel) - Red(Color)) <= Tolerance) and
        (Abs(Green(Pixel) - Green(Color)) <= Tolerance) and
        (Abs(Blue(Pixel) - Blue(Color)) <= Tolerance) then
        Exit;
    end;
  raise Exception.CreateFmt('%s: color %s was not painted', [Scenario, ColorToString(Color)]);
end;

procedure CheckBadgeTones;
var
  Badge: TModernBadge;
  Manager: TModernThemeManager;
  Palette: TModernTheme;
  Bitmap: TBitmap;
  BadgeSize: TModernBadgeSize;
  Variant: TModernBadgeVariant;
  Extent: TSize;
  Surface, SoftFill, BaseColor, SolidText: TColor;
  Scenario: string;

  procedure Draw(HostEnabled: Boolean; HostPalette: TModernTheme);
  begin
    Bitmap.Canvas.Brush.Color := Surface;
    Bitmap.Canvas.Brush.Style := bsSolid;
    Bitmap.Canvas.FillRect(Rect(0, 0, Bitmap.Width, Bitmap.Height));
    Badge.DrawBadge(Bitmap.Canvas, Bounds(4, 4, Extent.cx, Extent.cy),
      Surface, 1, HostEnabled, HostPalette);
  end;

begin
  Manager := TModernThemeManager.Create(nil);
  Badge := TModernBadge.Create(nil);
  Bitmap := TBitmap.Create;
  try
    Palette := Manager.CurrentTheme;
    Palette.SurfaceColor := clBlack;
    Palette.InfoColor := RGBToColor(100, 150, 200);
    Palette.InfoTextColor := clYellow;
    Palette.MutedTextColor := clOlive;
    Surface := clWhite;
    SoftFill := RGBToColor(236, 242, 248);
    BaseColor := Palette.InfoColor;
    SolidText := Palette.InfoTextColor;
    Bitmap.SetSize(180, 80);
    Badge.ThemeManager := Manager;
    Badge.Tone := mbtInfo;

    for BadgeSize := Low(TModernBadgeSize) to High(TModernBadgeSize) do
      for Variant := Low(TModernBadgeVariant) to High(TModernBadgeVariant) do
      begin
        Scenario := IntToStr(Ord(BadgeSize)) + '/' + IntToStr(Ord(Variant));
        Badge.BadgeSize := BadgeSize;
        Badge.Variant := Variant;
        Badge.Caption := '';
        Badge.GlyphKind := mbgNone;
        Extent := Badge.MeasureBadge(Bitmap.Canvas);
        Draw(True, nil);
        // Small circular strokes can be antialiased at every pixel.
        if Variant in [mbvSoft, mbvOutline] then
          CheckColor(Bitmap, BaseColor, Scenario + ' dot', 30)
        else
          CheckColor(Bitmap, BaseColor, Scenario + ' dot');
        Badge.GlyphKind := mbgSquare;
        Extent := Badge.MeasureBadge(Bitmap.Canvas);
        Draw(True, nil);
        CheckColor(Bitmap, BaseColor, Scenario + ' glyph badge base');
        if Variant = mbvSoft then
          CheckColor(Bitmap, SoftFill, Scenario + ' host surface blend');
        if Variant = mbvSolid then
          CheckColor(Bitmap, SolidText, Scenario + ' solid glyph');
        Draw(False, nil);
        CheckColor(Bitmap, Palette.MutedTextColor, Scenario + ' disabled');
      end;

    Badge.ThemeManager := nil;
    Draw(True, Palette);
    CheckColor(Bitmap, BaseColor, 'host palette');
    Badge.Tone := mbtCustom;
    Badge.Color := clFuchsia;
    Draw(True, Palette);
    CheckColor(Bitmap, clFuchsia, 'custom tone');
  finally
    Bitmap.Free;
    Badge.Free;
    Manager.Free;
  end;
end;

procedure CheckBadgeGlyphs;
const
  UpGlyphs: array[0..3] of TModernBadgeGlyphKind =
    (mbgTriangleUp, mbgChevronUp, mbgArrowUp, mbgArrowTrendUp);
  DownGlyphs: array[0..3] of TModernBadgeGlyphKind =
    (mbgTriangleDown, mbgChevronDown, mbgArrowDown, mbgArrowTrendDown);
  SymmetricGlyphs = [mbgCircle, mbgTriangleUp, mbgTriangleDown, mbgStar,
    mbgChevronUp, mbgChevronDown, mbgArrowUp, mbgArrowDown, mbgCross,
    mbgPlus, mbgMinus, mbgError, mbgWarning, mbgInfo, mbgAlert];
var
  Badge: TModernBadge;
  First, Second: TBitmap;
  BadgeSize: TModernBadgeSize;
  Glyph: TModernBadgeGlyphKind;
  Side, Scale, X, Y, I, Channel: Integer;
  HasInk, HasAntialiasing: Boolean;

  procedure Draw(Bitmap: TBitmap; Kind: TModernBadgeGlyphKind);
  begin
    Badge.GlyphKind := Kind;
    Bitmap.Canvas.Brush.Style := bsSolid;
    Bitmap.Canvas.Brush.Color := clWhite;
    Bitmap.Canvas.FillRect(Rect(0, 0, Bitmap.Width, Bitmap.Height));
    Badge.DrawBadge(Bitmap.Canvas, Bounds(0, 0, Side, Side), clWhite, Scale);
  end;

  function InkAt(Bitmap: TBitmap; AX, AY: Integer): Integer;
  begin
    Result := Red(ColorToRGB(Bitmap.Canvas.Pixels[AX, AY]));
  end;

  procedure CheckMirror(Horizontal: Boolean; Reference: TBitmap; const Scenario: string);
  var
    SourceX, SourceY, MirrorX, MirrorY: Integer;
  begin
    for SourceY := 0 to First.Height - 1 do
      for SourceX := 0 to First.Width - 1 do
      begin
        MirrorX := SourceX;
        MirrorY := SourceY;
        if Horizontal then
          MirrorX := First.Width - 1 - SourceX
        else
          MirrorY := First.Height - 1 - SourceY;
        if Abs(InkAt(First, SourceX, SourceY) - InkAt(Reference, MirrorX, MirrorY)) > 1 then
          raise Exception.CreateFmt('%s: asymmetric at size %d and scale %d',
            [Scenario, Ord(BadgeSize), Scale]);
      end;
  end;

begin
  Badge := TModernBadge.Create(nil);
  First := TBitmap.Create;
  Second := TBitmap.Create;
  try
    Badge.Tone := mbtCustom;
    Badge.Color := clBlack;
    Badge.Variant := mbvGhost;
    Badge.Font.PixelsPerInch := 96;
    for BadgeSize := Low(TModernBadgeSize) to High(TModernBadgeSize) do
    begin
      Badge.BadgeSize := BadgeSize;
      Badge.GlyphKind := mbgCircle;
      Side := Badge.MeasureBadge(nil).cx;
      First.SetSize(Side, Side);
      Second.SetSize(Side, Side);
      for Scale := 1 to 2 do
      begin
        for Glyph := Succ(mbgNone) to High(TModernBadgeGlyphKind) do
        begin
          Draw(First, Glyph);
          HasInk := False;
          HasAntialiasing := False;
          for Y := 0 to First.Height - 1 do
            for X := 0 to First.Width - 1 do
            begin
              Channel := InkAt(First, X, Y);
              HasInk := HasInk or (Channel < 255);
              HasAntialiasing := HasAntialiasing or ((Channel > 0) and (Channel < 255));
            end;
          if not HasInk then
            raise Exception.CreateFmt('Glyph %d was not painted', [Ord(Glyph)]);
          if (Glyph <> mbgSquare) and not HasAntialiasing then
            raise Exception.CreateFmt('Glyph %d has no partial coverage', [Ord(Glyph)]);
          if Glyph in SymmetricGlyphs then
            CheckMirror(True, First, 'Horizontal symmetry of glyph ' + IntToStr(Ord(Glyph)));
        end;
        for I := Low(UpGlyphs) to High(UpGlyphs) do
        begin
          Draw(First, UpGlyphs[I]);
          Draw(Second, DownGlyphs[I]);
          CheckMirror(False, Second, 'Opposite glyph directions');
        end;
      end;
    end;
  finally
    Second.Free;
    First.Free;
    Badge.Free;
  end;
end;

begin
  try
    Application.Initialize;
    CheckBadgeTones;
    CheckBadgeGlyphs;
    WriteLn('Badge tone and glyph paint checks passed');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.Message);
      Halt(1);
    end;
  end;
end.
