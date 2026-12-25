program ModernColorGridTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Math, Controls, Graphics, Types,
  LCLType, LazUTF8, ModernThemeManager, ModernColorGrid, ModernColorButton;

type
  TColorGridAccess = class(TModernColorGrid)
  public
    procedure Render(Bitmap: TBitmap);
  end;

procedure TColorGridAccess.Render(Bitmap: TBitmap);
begin
  Bitmap.SetSize(Width, Height);
  Bitmap.Canvas.Brush.Style := bsSolid;
  Bitmap.Canvas.Brush.Color := clWindow;
  Bitmap.Canvas.FillRect(0, 0, Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure Check(Condition: Boolean; const MessageText: string);
begin
  if not Condition then
    raise Exception.Create(MessageText);
end;

function ColorDistance(C1, C2: TColor): Integer;
var
  R1, G1, B1, R2, G2, B2: Byte;
begin
  RedGreenBlue(ColorToRGB(C1), R1, G1, B1);
  RedGreenBlue(ColorToRGB(C2), R2, G2, B2);
  Result := Abs(Integer(R1) - Integer(R2)) +
            Abs(Integer(G1) - Integer(G2)) +
            Abs(Integer(B1) - Integer(B2));
end;

function Brightness(C: TColor): Integer;
var
  R, G, B: Byte;
begin
  RedGreenBlue(ColorToRGB(C), R, G, B);
  Result := (299 * Integer(R) + 587 * Integer(G) + 114 * Integer(B)) div 1000;
end;

function CountDistinctInteriorPixels(Bitmap: TBitmap; const Rect: TRect;
  BackgroundColor: TColor; out LighterCount, DarkerCount: Integer): Integer;
var
  X, Y, BaseLum, PixLum: Integer;
  Pix: TColor;
begin
  Result := 0;
  LighterCount := 0;
  DarkerCount := 0;
  BaseLum := Brightness(BackgroundColor);
  for Y := Rect.Top to Rect.Bottom - 1 do
    for X := Rect.Left to Rect.Right - 1 do
    begin
      Pix := Bitmap.Canvas.Pixels[X, Y];
      if ColorDistance(Pix, BackgroundColor) > 24 then
      begin
        Inc(Result);
        PixLum := Brightness(Pix);
        if PixLum > BaseLum then
          Inc(LighterCount)
        else if PixLum < BaseLum then
          Inc(DarkerCount);
      end;
    end;
end;

function RectPixelsEqual(A, B: TBitmap; const Rect: TRect): Boolean;
var
  X, Y: Integer;
begin
  if (A.Width <> B.Width) or (A.Height <> B.Height) then
    Exit(False);
  for Y := Rect.Top to Rect.Bottom - 1 do
    for X := Rect.Left to Rect.Right - 1 do
      if ColorDistance(A.Canvas.Pixels[X, Y], B.Canvas.Pixels[X, Y]) > 4 then
        Exit(False);
  Result := True;
end;

procedure TestDefaultsAndStreaming;
var
  Grid, Loaded: TModernColorGrid;
  Button: TModernColorButton;
  I: Integer;
  BinStream: TMemoryStream;
  TextStream: TStringStream;
  SavedText: string;
begin
  Grid := TModernColorGrid.Create(nil);
  Button := TModernColorButton.Create(nil);
  try
    Check((Grid.Columns = 5) and (Grid.Items.Count = 15), 'Default palette and columns');
    Check(Button.Items.Count = Grid.Items.Count, 'Grid and button have the same default count');
    for I := 0 to Grid.Items.Count - 1 do
      Check(Grid.Items[I].Color = Button.Items[I].Color, 'Grid and button use the same colors');
    Check(not Grid.ShowCaption, 'ShowCaption must default to False');
    Check(Grid.ParentFont, 'ParentFont must default to True');

    // Default ShowCaption=False should not be serialized.
    BinStream := TMemoryStream.Create;
    TextStream := TStringStream.Create('');
    try
      BinStream.WriteComponent(Grid);
      BinStream.Position := 0;
      ObjectBinaryToText(BinStream, TextStream);
      SavedText := TextStream.DataString;
      Check(Pos('ShowCaption', SavedText) = 0,
        'Default ShowCaption=False should be omitted from LFM text');
    finally
      TextStream.Free;
      BinStream.Free;
    end;

    // ShowCaption=True and custom Font should round-trip cleanly.
    Grid.Items.Clear;
    Grid.ShowCaption := True;
    Grid.Font.Style := [fsBold];
    with Grid.Items.Add do
    begin
      Color := clTeal;
      DisplayText := 'Teal';
      Selected := True;
    end;

    BinStream := TMemoryStream.Create;
    TextStream := TStringStream.Create('');
    Loaded := TModernColorGrid.Create(nil);
    try
      BinStream.WriteComponent(Grid);
      BinStream.Position := 0;
      ObjectBinaryToText(BinStream, TextStream);
      SavedText := TextStream.DataString;
      Check(Pos('ShowCaption = True', SavedText) > 0,
        'ShowCaption = True must be serialized to LFM text');

      BinStream.Position := 0;
      BinStream.ReadComponent(Loaded);
      Check(Loaded.ShowCaption, 'Loaded ShowCaption must be True');
      Check(fsBold in Loaded.Font.Style, 'Loaded Font.Style must include fsBold');
      Check(Loaded.Items.Count = 1, 'Loaded item count mismatch');
      Check(Loaded.Items[0].DisplayText = 'Teal', 'Loaded DisplayText mismatch');

      Grid.Items.Clear;
      BinStream.Clear;
      BinStream.WriteComponent(Grid);
      BinStream.Position := 0;
      BinStream.ReadComponent(Loaded);
      Check(Loaded.Items.Count = 0, 'An explicitly empty palette survives streaming');
    finally
      Loaded.Free;
      TextStream.Free;
      BinStream.Free;
    end;
  finally
    Button.Free;
    Grid.Free;
  end;
end;

function RenderSingleSwatch(ColorValue: TColor; const TextValue: string;
  Shape: TModernColorTokenShape; TokenSide: Integer; ShowCap: Boolean;
  Theme: TModernThemeManager = nil; DPI: Integer = 96): TBitmap;
var
  Form: TForm;
  Grid: TColorGridAccess;
  PrefW, PrefH: Integer;
begin
  Form := TForm.CreateNew(nil);
  try
    Form.Width := 400;
    Form.Height := 300;
    Grid := TColorGridAccess.Create(Form);
    Grid.Parent := Form;
    Grid.ThemeManager := Theme;
    Grid.Items.Clear;
    Grid.Columns := 1;
    Grid.SwatchSize := TokenSide;
    Grid.SwatchShape := Shape;
    Grid.ShowSelection := False;
    Grid.ShowFocusBorder := False;
    Grid.ShowCaption := ShowCap;
    with Grid.Items.Add do
    begin
      Color := ColorValue;
      DisplayText := TextValue;
    end;
    if DPI <> 96 then
      Grid.Font.PixelsPerInch := DPI;
    PrefW := 0;
    PrefH := 0;
    Grid.GetPreferredSize(PrefW, PrefH);
    Grid.SetBounds(0, 0, PrefW, PrefH);
    Result := TBitmap.Create;
    Grid.Render(Result);
  finally
    Form.Free;
  end;
end;

procedure TestDynamicContrastAndVisibility;
var
  BmpOff, BmpDark, BmpLight, BmpEmpty, BmpNoneLight, BmpNoneDark: TBitmap;
  Interior: TRect;
  Count, Lighter, Darker: Integer;
  Manager: TModernThemeManager;
begin
  // Default SwatchSize=32 at 96 DPI: Inset=8, Side=32, Swatch inset=4 -> Chip at [12..36, 12..36]
  Interior := Rect(14, 14, 34, 34);

  // ShowCaption=False must leave the swatch interior uniform.
  BmpOff := RenderSingleSwatch(clNavy, 'Navy', mctsSquare, 32, False);
  try
    Count := CountDistinctInteriorPixels(BmpOff, Interior, clNavy, Lighter, Darker);
    Check(Count = 0, Format('ShowCaption=False drew %d unexpected pixels inside swatch', [Count]));
  finally
    BmpOff.Free;
  end;

  // Empty or whitespace-only DisplayText must draw no caption pixels even when ShowCaption=True.
  BmpEmpty := RenderSingleSwatch(clNavy, '   ', mctsSquare, 32, True);
  try
    Count := CountDistinctInteriorPixels(BmpEmpty, Interior, clNavy, Lighter, Darker);
    Check(Count = 0, Format('Whitespace DisplayText drew %d unexpected pixels', [Count]));
  finally
    BmpEmpty.Free;
  end;

  // Dark token -> light caption (all contrasting pixels lighter than token).
  BmpDark := RenderSingleSwatch(clNavy, 'Navy', mctsSquare, 32, True);
  try
    Count := CountDistinctInteriorPixels(BmpDark, Interior, clNavy, Lighter, Darker);
    Check(Count > 10, Format('Expected visible caption pixels on dark token, got %d', [Count]));
    Check((Lighter = Count) and (Darker = 0),
      Format('Dark token must use light caption (lighter=%d darker=%d)', [Lighter, Darker]));
  finally
    BmpDark.Free;
  end;

  // Dark teal token -> light caption.
  BmpDark := RenderSingleSwatch(clTeal, 'Teal', mctsRoundedSquare, 32, True);
  try
    Count := CountDistinctInteriorPixels(BmpDark, Interior, clTeal, Lighter, Darker);
    Check(Count > 10, Format('Expected visible caption pixels on teal token, got %d', [Count]));
    Check((Lighter = Count) and (Darker = 0),
      Format('Teal token must use light caption (lighter=%d darker=%d)', [Lighter, Darker]));
  finally
    BmpDark.Free;
  end;

  // Light white token -> dark caption.
  BmpLight := RenderSingleSwatch(clWhite, 'White', mctsCircle, 32, True);
  try
    Count := CountDistinctInteriorPixels(BmpLight, Interior, clWhite, Lighter, Darker);
    Check(Count > 10, Format('Expected visible caption pixels on white token, got %d', [Count]));
    Check((Darker = Count) and (Lighter = 0),
      Format('White token must use dark caption (lighter=%d darker=%d)', [Lighter, Darker]));
  finally
    BmpLight.Free;
  end;

  // Light yellow token -> dark caption.
  BmpLight := RenderSingleSwatch(clYellow, 'Sun', mctsSquare, 32, True);
  try
    Count := CountDistinctInteriorPixels(BmpLight, Interior, clYellow, Lighter, Darker);
    Check(Count > 10, Format('Expected visible caption pixels on yellow token, got %d', [Count]));
    Check((Darker = Count) and (Lighter = 0),
      Format('Yellow token must use dark caption (lighter=%d darker=%d)', [Lighter, Darker]));
  finally
    BmpLight.Free;
  end;

  // clNone token contrasts against active theme surface.
  Manager := TModernThemeManager.Create(nil);
  try
    Manager.ActiveTheme := 'Light';
    BmpNoneLight := RenderSingleSwatch(clNone, 'None', mctsSquare, 32, True, Manager);
    try
      Count := CountDistinctInteriorPixels(BmpNoneLight, Interior,
        Manager.CurrentTheme.SurfaceColor, Lighter, Darker);
      Check((Count > 10) and (Darker = Count),
        Format('clNone on Light surface must draw dark caption (count=%d darker=%d)', [Count, Darker]));
    finally
      BmpNoneLight.Free;
    end;

    Manager.ActiveTheme := 'Dark';
    BmpNoneDark := RenderSingleSwatch(clNone, 'None', mctsSquare, 32, True, Manager);
    try
      Count := CountDistinctInteriorPixels(BmpNoneDark, Interior,
        Manager.CurrentTheme.SurfaceColor, Lighter, Darker);
      Check((Count > 10) and (Lighter = Count),
        Format('clNone on Dark surface must draw light caption (count=%d lighter=%d)', [Count, Lighter]));
    finally
      BmpNoneDark.Free;
    end;
  finally
    Manager.Free;
  end;
end;

procedure TestTruncationAndUnicode;
var
  BmpLong, BmpThree, BmpFull, BmpShort: TBitmap;
  SmallInterior, LargeInterior: TRect;
begin
  SmallInterior := Rect(12, 12, 36, 36);
  LargeInterior := Rect(12, 12, 68, 68);

  // On default 32px token, 'Maroon' does not fit -> must match 'Mar' pixel-for-pixel.
  BmpLong := RenderSingleSwatch(clMaroon, 'Maroon', mctsRoundedSquare, 32, True);
  BmpThree := RenderSingleSwatch(clMaroon, 'Mar', mctsRoundedSquare, 32, True);
  try
    Check(RectPixelsEqual(BmpLong, BmpThree, SmallInterior),
      'Long caption "Maroon" at 32px should render identically to "Mar"');
  finally
    BmpThree.Free;
    BmpLong.Free;
  end;

  // Unicode multi-byte truncation: 'Água' must truncate to 3 UTF-8 characters 'Águ'.
  BmpLong := RenderSingleSwatch(clNavy, 'Água', mctsSquare, 32, True);
  BmpThree := RenderSingleSwatch(clNavy, 'Águ', mctsSquare, 32, True);
  try
    Check(RectPixelsEqual(BmpLong, BmpThree, SmallInterior),
      'Unicode caption "Água" at 32px should truncate to 3 UTF-8 chars "Águ"');
  finally
    BmpThree.Free;
    BmpLong.Free;
  end;

  // Trailing space after 3-char slice: 'No Color' -> 'No'.
  BmpLong := RenderSingleSwatch(clPurple, 'No Color', mctsCircle, 32, True);
  BmpShort := RenderSingleSwatch(clPurple, 'No', mctsCircle, 32, True);
  try
    Check(RectPixelsEqual(BmpLong, BmpShort, SmallInterior),
      'Caption "No Color" truncated to 3 chars should trim trailing space to match "No"');
  finally
    BmpShort.Free;
    BmpLong.Free;
  end;

  // On large 64px token, 'Teal' fits completely and must NOT be truncated to 'Tea'.
  BmpFull := RenderSingleSwatch(clTeal, 'Teal', mctsRoundedSquare, 64, True);
  BmpThree := RenderSingleSwatch(clTeal, 'Tea', mctsRoundedSquare, 64, True);
  try
    Check(not RectPixelsEqual(BmpFull, BmpThree, LargeInterior),
      'Caption "Teal" fits in 64px token and must not be truncated to "Tea"');
  finally
    BmpThree.Free;
    BmpFull.Free;
  end;

  // On large 64px token, 'Mediterranean Blue' is too long -> must truncate to 'Med'.
  BmpLong := RenderSingleSwatch(clTeal, 'Mediterranean Blue', mctsRoundedSquare, 64, True);
  BmpThree := RenderSingleSwatch(clTeal, 'Med', mctsRoundedSquare, 64, True);
  try
    Check(RectPixelsEqual(BmpLong, BmpThree, LargeInterior),
      'Long caption "Mediterranean Blue" at 64px should render identically to "Med"');
  finally
    BmpThree.Free;
    BmpLong.Free;
  end;
end;

procedure TestHiDPIAndCircleBounds;
const
  DPIs: array[0..2] of Integer = (96, 144, 192);
var
  I, Count, Lighter, Darker: Integer;
  Bmp: TBitmap;
  CenterBox: TRect;
begin
  for I := Low(DPIs) to High(DPIs) do
  begin
    Bmp := RenderSingleSwatch(clNavy, 'Midnight', mctsCircle, 32, True, nil, DPIs[I]);
    try
      CenterBox := Rect(Bmp.Width div 4, Bmp.Height div 4,
        (Bmp.Width * 3) div 4, (Bmp.Height * 3) div 4);
      Count := CountDistinctInteriorPixels(Bmp, CenterBox, clNavy, Lighter, Darker);
      Check((Count > 10) and (Lighter = Count),
        Format('Circle caption at %d DPI failed (count=%d lighter=%d)', [DPIs[I], Count, Lighter]));
      // Inside surface just past outer border and outside the circle must stay untouched (clWindow).
      Check(ColorDistance(Bmp.Canvas.Pixels[Bmp.Width div 6, Bmp.Height div 6], clWindow) < 20,
        Format('Unexpected pixel outside circle at %d DPI', [DPIs[I]]));
    finally
      Bmp.Free;
    end;
  end;
end;

procedure SavePreviewSheet(const OutputPath: string);
var
  Sheet, Part: TBitmap;
  Form: TForm;
  Manager: TModernThemeManager;
  Grid1, Grid2, Grid3, Grid4: TColorGridAccess;
  Png: TPortableNetworkGraphic;
  Y: Integer;

  procedure AddItem(G: TModernColorGrid; C: TColor; const S: string; Sel: Boolean = False);
  begin
    with G.Items.Add do
    begin
      Color := C;
      DisplayText := S;
      Selected := Sel;
    end;
  end;

  procedure BlitGrid(G: TColorGridAccess; X, TopY: Integer; const Title: string);
  var
    PrefW, PrefH: Integer;
  begin
    PrefW := 0;
    PrefH := 0;
    G.GetPreferredSize(PrefW, PrefH);
    G.SetBounds(0, 0, PrefW, PrefH);
    Part := TBitmap.Create;
    try
      G.Render(Part);
      Sheet.Canvas.Font.Color := clBlack;
      Sheet.Canvas.Font.Height := -12;
      Sheet.Canvas.Brush.Style := bsClear;
      Sheet.Canvas.TextOut(X, TopY, Title);
      Sheet.Canvas.Draw(X, TopY + 18, Part);
    finally
      Part.Free;
    end;
  end;

begin
  Sheet := TBitmap.Create;
  Manager := TModernThemeManager.Create(nil);
  Form := TForm.CreateNew(nil);
  try
    Sheet.SetSize(560, 420);
    Sheet.Canvas.Brush.Style := bsSolid;
    Sheet.Canvas.Brush.Color := $F4F4F4;
    Sheet.Canvas.FillRect(0, 0, Sheet.Width, Sheet.Height);

    Form.Width := 600;
    Form.Height := 500;

    // 1. Default 32px RoundedSquare (Light theme) - mix of dark/light + long/short/unicode
    Manager.ActiveTheme := 'Light';
    Grid1 := TColorGridAccess.Create(Form);
    Grid1.Parent := Form;
    Grid1.ThemeManager := Manager;
    Grid1.Items.Clear;
    Grid1.Columns := 6;
    Grid1.SwatchShape := mctsRoundedSquare;
    Grid1.ShowCaption := True;
    AddItem(Grid1, clTeal, 'Teal', True);
    AddItem(Grid1, clNavy, 'Navy');
    AddItem(Grid1, clMaroon, 'Maroon');
    AddItem(Grid1, clYellow, 'Sun');
    AddItem(Grid1, clWhite, 'White');
    AddItem(Grid1, clPurple, 'Água');
    BlitGrid(Grid1, 16, 12, '1. 32px RoundedSquare (Light theme, ShowCaption=True)');

    // 2. Default 32px Circle (Dark theme)
    Manager.ActiveTheme := 'Dark';
    Grid2 := TColorGridAccess.Create(Form);
    Grid2.Parent := Form;
    Grid2.ThemeManager := Manager;
    Grid2.Items.Clear;
    Grid2.Columns := 6;
    Grid2.SwatchShape := mctsCircle;
    Grid2.MultiSelect := True;
    Grid2.ShowCaption := True;
    AddItem(Grid2, clOlive, 'Olive', True);
    AddItem(Grid2, clPurple, 'Purple', True);
    AddItem(Grid2, clWhite, 'White');
    AddItem(Grid2, clGray, 'Gray');
    AddItem(Grid2, clBlack, 'OK');
    AddItem(Grid2, clLime, 'A');
    BlitGrid(Grid2, 16, 92, '2. 32px Circle (Dark theme, MultiSelect, ShowCaption=True)');

    // 3. Large 64px Square (Light theme) - short & medium fit fully, very long truncates to 3
    Manager.ActiveTheme := 'Light';
    Grid3 := TColorGridAccess.Create(Form);
    Grid3.Parent := Form;
    Grid3.ThemeManager := Manager;
    Grid3.Items.Clear;
    Grid3.Columns := 5;
    Grid3.SwatchSize := 64;
    Grid3.SwatchShape := mctsSquare;
    Grid3.ShowCaption := True;
    AddItem(Grid3, clTeal, 'Teal', True);
    AddItem(Grid3, clMaroon, 'Maroon');
    AddItem(Grid3, clYellow, 'Mediterranean Blue');
    AddItem(Grid3, clSilver, 'Ébano Escuro');
    AddItem(Grid3, clNavy, 'OK');
    BlitGrid(Grid3, 16, 176, '3. 64px Square (Teal/Maroon fit; long names -> 3 chars)');

    // 4. ShowCaption=False comparison
    Grid4 := TColorGridAccess.Create(Form);
    Grid4.Parent := Form;
    Grid4.ThemeManager := Manager;
    Grid4.Items.Clear;
    Grid4.Columns := 6;
    Grid4.SwatchShape := mctsRoundedSquare;
    Grid4.ShowCaption := False;
    AddItem(Grid4, clTeal, 'Teal', True);
    AddItem(Grid4, clNavy, 'Navy');
    AddItem(Grid4, clYellow, 'Sun');
    AddItem(Grid4, clWhite, 'White');
    Y := 294;
    BlitGrid(Grid4, 16, Y, '4. 32px RoundedSquare (ShowCaption=False)');

    Png := TPortableNetworkGraphic.Create;
    try
      Png.Assign(Sheet);
      Png.SaveToFile(OutputPath);
    finally
      Png.Free;
    end;
  finally
    Form.Free;
    Manager.Free;
    Sheet.Free;
  end;
end;

begin
  try
    Application.Initialize;
    RegisterClass(TModernColorGrid);
    TestDefaultsAndStreaming;
    TestDynamicContrastAndVisibility;
    TestTruncationAndUnicode;
    TestHiDPIAndCircleBounds;
    if ParamCount >= 1 then
      SavePreviewSheet(ParamStr(1));
    WriteLn('PASS: ModernColorGrid');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
