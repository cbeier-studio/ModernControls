program ModernRatingTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Math, Controls, Graphics, Types,
  LCLType, ModernThemeManager, ModernRating;

{$R ../icons/modernrating_palette.res}

type
  TRatingAccess = class(TModernRating)
  private
    FOverrideScale: Double;
    FOverrideFocused: Boolean;
  protected
    function EffectiveCanvasScale: Double; override;
    function IsFocusedForPaint: Boolean; override;
  public
    property OverrideScale: Double read FOverrideScale write FOverrideScale;
    property OverrideFocused: Boolean read FOverrideFocused write FOverrideFocused;
    procedure Render(Bitmap: TBitmap);
    procedure SimulateMove(X, Y: Integer);
    procedure SimulateDown(X, Y: Integer);
    procedure SimulateUp(X, Y: Integer);
    procedure SimulateLeave;
    procedure SimulateCaptureChanged;
    procedure SimulateKey(Key: Word; Shift: TShiftState = []);
  end;

  TChangeCounter = class
  public
    Count: Integer;
    LastValue: Double;
    procedure HandleChange(Sender: TObject);
  end;

function TRatingAccess.EffectiveCanvasScale: Double;
begin
  if FOverrideScale > 0.0 then
    Result := FOverrideScale
  else
    Result := inherited EffectiveCanvasScale;
end;

function TRatingAccess.IsFocusedForPaint: Boolean;
begin
  if FOverrideFocused then
    Result := True
  else
    Result := inherited IsFocusedForPaint;
end;

procedure TRatingAccess.Render(Bitmap: TBitmap);
begin
  Bitmap.SetSize(Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TRatingAccess.SimulateMove(X, Y: Integer);
begin
  MouseMove([], X, Y);
end;

procedure TRatingAccess.SimulateDown(X, Y: Integer);
begin
  MouseDown(mbLeft, [ssLeft], X, Y);
end;

procedure TRatingAccess.SimulateUp(X, Y: Integer);
begin
  MouseUp(mbLeft, [], X, Y);
end;

procedure TRatingAccess.SimulateLeave;
begin
  MouseLeave;
end;

procedure TRatingAccess.SimulateCaptureChanged;
begin
  CaptureChanged;
end;

procedure TRatingAccess.SimulateKey(Key: Word; Shift: TShiftState);
var
  K: Word;
begin
  K := Key;
  KeyDown(K, Shift);
end;

procedure TChangeCounter.HandleChange(Sender: TObject);
begin
  Inc(Count);
  if Sender is TModernRating then
    LastValue := TModernRating(Sender).Value;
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

procedure TestPaletteResources;
const
  ResNames: array[0..2] of string = (
    'TMODERNRATING',
    'TMODERNRATING_150',
    'TMODERNRATING_200'
  );
  ExpectedSizes: array[0..2] of Integer = (24, 36, 48);
var
  I: Integer;
  Stream: TResourceStream;
  Png: TPortableNetworkGraphic;
begin
  for I := Low(ResNames) to High(ResNames) do
  begin
    Stream := TResourceStream.Create(HINSTANCE, ResNames[I], RT_RCDATA);
    Png := TPortableNetworkGraphic.Create;
    try
      Png.LoadFromStream(Stream);
      Check((Png.Width = ExpectedSizes[I]) and (Png.Height = ExpectedSizes[I]),
        Format('Palette icon %s size %dx%d (expected %dx%d)',
          [ResNames[I], Png.Width, Png.Height, ExpectedSizes[I], ExpectedSizes[I]]));
    finally
      Png.Free;
      Stream.Free;
    end;
  end;
end;

procedure TestStreaming;
var
  Source: TStringStream;
  Stream: TMemoryStream;
  Rating: TModernRating;
begin
  // Deliberately place Value before AllowHalf and Max to test streaming order independence.
  Source := TStringStream.Create(
    'object Rating: TModernRating' + LineEnding +
    '  Value = 3.5' + LineEnding +
    '  AllowHalf = True' + LineEnding +
    '  AllowClear = False' + LineEnding +
    '  ReadOnly = True' + LineEnding +
    '  Max = 4' + LineEnding +
    '  Symbol = mrsHeart' + LineEnding +
    '  SymbolSize = 28' + LineEnding +
    '  SymbolSpacing = 6' + LineEnding +
    '  ActiveColor = clRed' + LineEnding +
    '  InactiveColor = clSilver' + LineEnding +
    '  HoverColor = clYellow' + LineEnding +
    '  BorderColor = clBlack' + LineEnding +
    '  BorderWidth = 2' + LineEnding +
    '  DisabledColor = clGray' + LineEnding +
    '  ShowFocus = False' + LineEnding +
    '  FocusColor = clBlue' + LineEnding +
    'end');
  Stream := TMemoryStream.Create;
  Rating := nil;
  try
    ObjectTextToBinary(Source, Stream);
    Stream.Position := 0;
    Rating := TModernRating(Stream.ReadComponent(nil));
    Check((Rating.Max = 4) and (Abs(Rating.Value - 3.5) < 1e-6) and
      Rating.AllowHalf and not Rating.AllowClear and Rating.ReadOnly and
      (Rating.Symbol = mrsHeart) and (Rating.SymbolSize = 28) and
      (Rating.SymbolSpacing = 6) and (Rating.ActiveColor = clRed) and
      (Rating.InactiveColor = clSilver) and (Rating.HoverColor = clYellow) and
      (Rating.BorderColor = clBlack) and (Rating.BorderWidth = 2) and
      (Rating.DisabledColor = clGray) and not Rating.ShowFocus and
      not Rating.ShowFocusBorder and (Rating.FocusColor = clBlue),
      'Read streamed rating properties');

    Stream.Clear;
    Stream.WriteComponent(Rating);
    FreeAndNil(Rating);
    Stream.Position := 0;
    Rating := TModernRating(Stream.ReadComponent(nil));
    Check((Rating.Max = 4) and (Abs(Rating.Value - 3.5) < 1e-6) and
      Rating.AllowHalf and not Rating.AllowClear and Rating.ReadOnly and
      (Rating.Symbol = mrsHeart) and (Rating.SymbolSize = 28) and
      (Rating.SymbolSpacing = 6) and (Rating.ActiveColor = clRed) and
      (Rating.InactiveColor = clSilver) and (Rating.HoverColor = clYellow) and
      (Rating.BorderColor = clBlack) and (Rating.BorderWidth = 2) and
      (Rating.DisabledColor = clGray) and not Rating.ShowFocus and
      (Rating.FocusColor = clBlue),
      'Round-trip streamed rating properties');

    // Legacy ShowFocusBorder LFM compatibility check.
    FreeAndNil(Rating);
    Source.Free;
    Source := TStringStream.Create(
      'object LegacyRating: TModernRating' + LineEnding +
      '  ShowFocusBorder = False' + LineEnding +
      'end');
    Stream.Clear;
    ObjectTextToBinary(Source, Stream);
    Stream.Position := 0;
    Rating := TModernRating(Stream.ReadComponent(nil));
    Check(not Rating.ShowFocus, 'Legacy ShowFocusBorder maps to ShowFocus');
  finally
    Rating.Free;
    Stream.Free;
    Source.Free;
  end;
end;

procedure TestModelAndInteraction(Form: TForm; Rating: TRatingAccess);
var
  Counter: TChangeCounter;
  R0, R1, R2: TRect;
begin
  Counter := TChangeCounter.Create;
  try
    Rating.OnChange := @Counter.HandleChange;
    Rating.AutoSize := False;
    Rating.SetBounds(0, 0, 144, 32);

    // Max clamping to 3..5
    Rating.Max := 1;
    Check(Rating.Max = 3, 'Max clamps minimum to 3');
    Rating.Max := 10;
    Check(Rating.Max = 5, 'Max clamps maximum to 5');
    Rating.Max := 4;
    Check(Rating.Max = 4, 'Max accepts 4');
    Rating.Max := 5;

    // Integer mode quantization (AllowHalf = False)
    Rating.AllowHalf := False;
    Rating.Value := 2.4;
    Check(Abs(Rating.Value - 2.0) < 1e-6, 'Integer mode rounds 2.4 to 2');
    Check(Counter.Count = 1, 'OnChange fired once on Value change');
    Rating.Value := 2.0;
    Check(Counter.Count = 1, 'OnChange does not fire when Value unchanged');
    Rating.Value := 2.6;
    Check(Abs(Rating.Value - 3.0) < 1e-6, 'Integer mode rounds 2.6 to 3');
    Rating.Value := -5.0;
    Check(Abs(Rating.Value - 0.0) < 1e-6, 'Negative Value clamps to 0');
    Rating.Value := 99.0;
    Check(Abs(Rating.Value - 5.0) < 1e-6, 'Excessive Value clamps to Max');
    Rating.Value := NaN;
    Check(Abs(Rating.Value - 0.0) < 1e-6, 'NaN Value sanitizes to 0');

    // Half-point mode quantization (AllowHalf = True)
    Rating.AllowHalf := True;
    Rating.Value := 1.5;
    Check(Abs(Rating.Value - 1.5) < 1e-6, 'Half mode preserves 1.5');
    Rating.Value := 2.26;
    Check(Abs(Rating.Value - 2.5) < 1e-6, 'Half mode rounds 2.26 to 2.5');
    Rating.Value := 2.24;
    Check(Abs(Rating.Value - 2.0) < 1e-6, 'Half mode rounds 2.24 to 2.0');

    // Switching AllowHalf from True to False quantizes half value to integer
    Rating.Value := 2.5;
    Rating.AllowHalf := False;
    Check(Abs(Rating.Value - 3.0) < 1e-6, 'Disabling AllowHalf rounds 2.5 to 3');

    // Decreasing Max clamps Value
    Rating.Value := 5.0;
    Rating.Max := 3;
    Check(Abs(Rating.Value - 3.0) < 1e-6, 'Reducing Max to 3 clamps Value to 3');
    Rating.Max := 5;
    Rating.Value := 0.0;

    // LTR hit-test & mouse interaction (AllowHalf = True)
    Rating.BiDiMode := bdLeftToRight;
    Rating.AllowHalf := True;
    Rating.AllowClear := True;
    Rating.ReadOnly := False;
    R0 := Rating.SymbolRect(0);
    R1 := Rating.SymbolRect(1);
    R2 := Rating.SymbolRect(2);
    Check((R0.Left < R1.Left) and (R1.Left < R2.Left), 'LTR symbols ordered left-to-right');
    Check(Abs(Rating.RatingAt(R1.Left + 3, (R1.Top + R1.Bottom) div 2) - 1.5) < 1e-6,
      'LTR left half of 2nd symbol hits 1.5');
    Check(Abs(Rating.RatingAt(R1.Right - 3, (R1.Top + R1.Bottom) div 2) - 2.0) < 1e-6,
      'LTR right half of 2nd symbol hits 2.0');
    Check(Rating.RatingAt(0, 0) < 0.0, 'Outside symbols returns -1');

    // Hover preview and click commit (including Win32 order where CaptureChanged fires before MouseUp)
    Rating.SimulateMove(R1.Left + 3, (R1.Top + R1.Bottom) div 2);
    Check(Abs(Rating.HoverValue - 1.5) < 1e-6, 'HoverValue tracks left half');
    Rating.SimulateDown(R1.Left + 3, (R1.Top + R1.Bottom) div 2);
    Rating.SimulateCaptureChanged;
    Rating.SimulateUp(R1.Left + 3, (R1.Top + R1.Bottom) div 2);
    Check(Abs(Rating.Value - 1.5) < 1e-6, 'Click commits 1.5 even after CaptureChanged before MouseUp');
    Check(Rating.HoverValue < 0.0, 'HoverValue clears immediately after click commit');
    Rating.SimulateLeave;
    Check(Abs(Rating.Value - 1.5) < 1e-6, 'Value remains 1.5 after MouseLeave');

    // Clicking same value again with AllowClear = True clears to 0 immediately
    Rating.SimulateDown(R1.Left + 3, (R1.Top + R1.Bottom) div 2);
    Rating.SimulateCaptureChanged;
    Rating.SimulateUp(R1.Left + 3, (R1.Top + R1.Bottom) div 2);
    Check(Abs(Rating.Value - 0.0) < 1e-6, 'Second click clears value when AllowClear = True');
    Check(Rating.HoverValue < 0.0, 'HoverValue stays cleared after clear-click');

    // AllowClear = False preserves value on second click
    Rating.AllowClear := False;
    Rating.SimulateDown(R1.Right - 3, (R1.Top + R1.Bottom) div 2);
    Rating.SimulateUp(R1.Right - 3, (R1.Top + R1.Bottom) div 2);
    Check(Abs(Rating.Value - 2.0) < 1e-6, 'Click sets 2.0');
    Rating.SimulateDown(R1.Right - 3, (R1.Top + R1.Bottom) div 2);
    Rating.SimulateUp(R1.Right - 3, (R1.Top + R1.Bottom) div 2);
    Check(Abs(Rating.Value - 2.0) < 1e-6, 'Second click preserves 2.0 when AllowClear = False');
    Rating.SimulateLeave;
    Check(Rating.HoverValue < 0.0, 'MouseLeave clears HoverValue');

    // RTL hit-test
    Rating.BiDiMode := bdRightToLeft;
    R0 := Rating.SymbolRect(0);
    R1 := Rating.SymbolRect(1);
    Check(R0.Left > R1.Left, 'RTL places symbol 0 to the right of symbol 1');
    Check(Abs(Rating.RatingAt(R1.Right - 3, (R1.Top + R1.Bottom) div 2) - 1.5) < 1e-6,
      'RTL right half of 2nd symbol hits 1.5');
    Check(Abs(Rating.RatingAt(R1.Left + 3, (R1.Top + R1.Bottom) div 2) - 2.0) < 1e-6,
      'RTL left half of 2nd symbol hits 2.0');
    Rating.BiDiMode := bdLeftToRight;

    // Keyboard interaction
    Rating.AllowClear := True;
    Rating.AllowHalf := True;
    Rating.Value := 2.0;
    Rating.SimulateKey(VK_RIGHT);
    Check(Abs(Rating.Value - 2.5) < 1e-6, 'VK_RIGHT increments by 0.5 in half mode');
    Rating.SimulateKey(VK_LEFT);
    Check(Abs(Rating.Value - 2.0) < 1e-6, 'VK_LEFT decrements by 0.5 in half mode');
    Rating.SimulateKey(VK_END);
    Check(Abs(Rating.Value - 5.0) < 1e-6, 'VK_END sets Value to Max');
    Rating.SimulateKey(VK_HOME);
    Check(Abs(Rating.Value - 0.0) < 1e-6, 'VK_HOME sets Value to 0 when AllowClear = True');
    Rating.SimulateKey(VK_4);
    Check(Abs(Rating.Value - 4.0) < 1e-6, 'VK_4 sets Value to 4');
    Rating.SimulateKey(VK_DELETE);
    Check(Abs(Rating.Value - 0.0) < 1e-6, 'VK_DELETE clears Value to 0');

    // ReadOnly blocks mouse and keyboard changes
    Rating.Value := 3.0;
    Rating.ReadOnly := True;
    Rating.SimulateDown(R0.Left + 4, (R0.Top + R0.Bottom) div 2);
    Rating.SimulateUp(R0.Left + 4, (R0.Top + R0.Bottom) div 2);
    Rating.SimulateKey(VK_RIGHT);
    Check(Abs(Rating.Value - 3.0) < 1e-6, 'ReadOnly blocks mouse and keyboard edits');
    Rating.ReadOnly := False;
  finally
    Rating.OnChange := nil;
    Counter.Free;
  end;
end;

procedure TestPaintingAndAA(Form: TForm; Rating: TRatingAccess; Bitmap: TBitmap);
var
  ThemeMgr: TModernThemeManager;
  Sym: TModernRatingSymbol;
  R0, R1, R2: TRect;
  X, Y, MidY, MidPixelCount: Integer;
  ActiveRGB, InactiveRGB, SurfaceRGB, Px: TColor;
begin
  ThemeMgr := TModernThemeManager.Create(Form);
  try
    Rating.ParentColor := False;
    Rating.Color := clWhite;
    Rating.AutoSize := False;
    Rating.SetBounds(0, 0, 144, 32);
    Rating.Max := 5;
    Rating.AllowHalf := True;
    Rating.Value := 1.5;
    Rating.ActiveColor := RGBToColor(0, 196, 70);
    Rating.InactiveColor := RGBToColor(215, 244, 224);
    Rating.BorderColor := clNone;
    Rating.BiDiMode := bdLeftToRight;
    Rating.SimulateLeave;

    ActiveRGB := ColorToRGB(Rating.ActiveColor);
    InactiveRGB := ColorToRGB(Rating.InactiveColor);
    SurfaceRGB := ColorToRGB(clWhite);

    for Sym := Low(TModernRatingSymbol) to High(TModernRatingSymbol) do
    begin
      Rating.Symbol := Sym;
      Rating.Render(Bitmap);
      R0 := Rating.SymbolRect(0);
      R1 := Rating.SymbolRect(1);
      R2 := Rating.SymbolRect(2);
      MidY := (R0.Top + R0.Bottom) div 2;

      // Full first symbol center must be active color.
      Px := ColorToRGB(Bitmap.Canvas.Pixels[(R0.Left + R0.Right) div 2, MidY]);
      Check(ColorDistance(Px, ActiveRGB) < 15,
        Format('Symbol %d full center matches ActiveColor', [Ord(Sym)]));

      // Half second symbol: left-of-center active, right-of-center inactive.
      Px := ColorToRGB(Bitmap.Canvas.Pixels[R1.Left + (R1.Right - R1.Left) div 4 + 2, MidY]);
      Check(ColorDistance(Px, ActiveRGB) < 25,
        Format('Symbol %d half left interior matches ActiveColor', [Ord(Sym)]));
      Px := ColorToRGB(Bitmap.Canvas.Pixels[R1.Right - (R1.Right - R1.Left) div 4 - 2, MidY]);
      Check(ColorDistance(Px, InactiveRGB) < 25,
        Format('Symbol %d half right interior matches InactiveColor', [Ord(Sym)]));

      // Empty third symbol center must be inactive color.
      Px := ColorToRGB(Bitmap.Canvas.Pixels[(R2.Left + R2.Right) div 2, MidY]);
      Check(ColorDistance(Px, InactiveRGB) < 15,
        Format('Symbol %d empty center matches InactiveColor', [Ord(Sym)]));

      // Anti-aliasing check: verify intermediate blended edge pixels exist around first symbol.
      MidPixelCount := 0;
      for Y := R0.Top to R0.Bottom - 1 do
        for X := R0.Left to R0.Right - 1 do
        begin
          Px := ColorToRGB(Bitmap.Canvas.Pixels[X, Y]);
          if (ColorDistance(Px, ActiveRGB) > 20) and (ColorDistance(Px, SurfaceRGB) > 20) then
            Inc(MidPixelCount);
        end;
      Check(MidPixelCount >= 8,
        Format('Symbol %d produces anti-aliased edge pixels (found %d)', [Ord(Sym), MidPixelCount]));
    end;

    // RTL half-fill check: right half active, left half inactive.
    Rating.Symbol := mrsCircle;
    Rating.BiDiMode := bdRightToLeft;
    Rating.Render(Bitmap);
    R1 := Rating.SymbolRect(1);
    MidY := (R1.Top + R1.Bottom) div 2;
    Px := ColorToRGB(Bitmap.Canvas.Pixels[R1.Right - (R1.Right - R1.Left) div 4 - 2, MidY]);
    Check(ColorDistance(Px, ActiveRGB) < 25, 'RTL half right interior matches ActiveColor');
    Px := ColorToRGB(Bitmap.Canvas.Pixels[R1.Left + (R1.Right - R1.Left) div 4 + 2, MidY]);
    Check(ColorDistance(Px, InactiveRGB) < 25, 'RTL half left interior matches InactiveColor');
    Rating.BiDiMode := bdLeftToRight;

    // ShowFocus visual check (focused with ShowFocus = True draws border; False suppresses it).
    Rating.FocusColor := clBlue;
    Rating.OverrideFocused := True;
    Rating.ShowFocus := True;
    Rating.Render(Bitmap);
    Px := ColorToRGB(Bitmap.Canvas.Pixels[Rating.Width div 2, 0]);
    Check(ColorDistance(Px, ColorToRGB(clBlue)) < 15,
      'ShowFocus = True draws focus border when focused');
    Rating.ShowFocus := False;
    Rating.Render(Bitmap);
    Px := ColorToRGB(Bitmap.Canvas.Pixels[Rating.Width div 2, 0]);
    Check(ColorDistance(Px, SurfaceRGB) < 15,
      'ShowFocus = False hides focus border when focused');
    Rating.ShowFocus := True;
    Rating.OverrideFocused := False;
    Rating.FocusColor := clDefault;

    // Default transparent background preserves parent canvas on default TForm
    Rating.ParentColor := True;
    Rating.Color := clDefault;
    Check(Rating.ParentBackground and not (csOpaque in Rating.ControlStyle),
      'Default TModernRating enables ParentBackground and omits csOpaque');
    Bitmap.SetSize(Rating.Width, Rating.Height);
    Bitmap.Canvas.Brush.Style := bsSolid;
    Bitmap.Canvas.Brush.Color := clFuchsia;
    Bitmap.Canvas.FillRect(0, 0, Rating.Width, Rating.Height);
    Rating.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[0, 0]) = ColorToRGB(clFuchsia),
      'Default TModernRating preserves transparent parent backdrop');

    // ThemeManager Light/Dark integration check
    Rating.ActiveColor := clDefault;
    Rating.InactiveColor := clDefault;
    Rating.ThemeManager := ThemeMgr;
    ThemeMgr.ActiveTheme := 'Light';
    Rating.Render(Bitmap);
    ThemeMgr.ActiveTheme := 'Dark';
    Rating.Render(Bitmap);
    Rating.ThemeManager := nil;
  finally
    ThemeMgr.Free;
  end;
end;

procedure TestHiDPI(Form: TForm; Rating: TRatingAccess; Bitmap: TBitmap);
const
  TestDPIs: array[0..2] of Integer = (96, 144, 192);
var
  I, ExpectedW, ExpectedH: Integer;
  R2: TRect;
begin
  Rating.AutoSize := True;
  Rating.Max := 5;
  Rating.SymbolSize := 24;
  Rating.SymbolSpacing := 4;
  Rating.AllowHalf := True;
  Rating.Symbol := mrsStar;
  Rating.Value := 2.5;
  Rating.ActiveColor := ModernRatingDefaultActiveColor;
  Rating.InactiveColor := clDefault;

  for I := Low(TestDPIs) to High(TestDPIs) do
  begin
    Form.Font.PixelsPerInch := TestDPIs[I];
    Form.PixelsPerInch := TestDPIs[I];
    Rating.InvalidatePreferredSize;
    Rating.AdjustSize;
    ExpectedW := 2 * Math.Max(1, Rating.Scale96ToForm(4)) +
      5 * Math.Max(1, Rating.Scale96ToForm(24)) +
      4 * Math.Max(0, Rating.Scale96ToForm(4));
    ExpectedH := 2 * Math.Max(1, Rating.Scale96ToForm(4)) +
      Math.Max(1, Rating.Scale96ToForm(24));
    Check((Rating.Width = ExpectedW) and (Rating.Height = ExpectedH),
      Format('DPI %d: expected %dx%d, got %dx%d',
        [TestDPIs[I], ExpectedW, ExpectedH, Rating.Width, Rating.Height]));

    // Render at both 1x and simulated 2x Retina canvas scale.
    Rating.OverrideScale := 1.0;
    Rating.Render(Bitmap);
    Rating.OverrideScale := 2.0;
    Rating.Render(Bitmap);
    Rating.OverrideScale := 0.0;

    R2 := Rating.SymbolRect(2);
    Check(Abs(Rating.RatingAt(R2.Left + 2, (R2.Top + R2.Bottom) div 2) - 2.5) < 1e-6,
      Format('DPI %d: hit-test aligns with scaled 3rd symbol left half', [TestDPIs[I]]));
  end;

  Form.Font.PixelsPerInch := 96;
  Form.PixelsPerInch := 96;
end;

procedure SavePreviewSheet(Form: TForm; Rating: TRatingAccess; const OutputPath: string);
var
  Sheet: TBitmap;
  RowBmp: TBitmap;
  Png: TPortableNetworkGraphic;
  Y: Integer;

  procedure DrawSample(RowY: Integer; Bg: TColor; Sym: TModernRatingSymbol;
    AMax: Integer; AAllowHalf: Boolean; AVal: Double; AActive, ABorder: TColor);
  begin
    Rating.AutoSize := False;
    Rating.ParentColor := False;
    Rating.Color := Bg;
    Rating.SetBounds(0, 0, 260, 48);
    Rating.SymbolSize := 34;
    Rating.SymbolSpacing := 6;
    Rating.Symbol := Sym;
    Rating.Max := AMax;
    Rating.AllowHalf := AAllowHalf;
    Rating.Value := AVal;
    Rating.ActiveColor := AActive;
    Rating.InactiveColor := clDefault;
    Rating.BorderColor := ABorder;
    Rating.BorderWidth := 1;
    Rating.BiDiMode := bdLeftToRight;
    Rating.SimulateLeave;
    Rating.OverrideScale := 2.0;
    Rating.Render(RowBmp);
    Rating.OverrideScale := 0.0;
    Sheet.Canvas.Draw(20, RowY, RowBmp);
  end;

begin
  Sheet := TBitmap.Create;
  RowBmp := TBitmap.Create;
  Png := TPortableNetworkGraphic.Create;
  try
    Sheet.SetSize(300, 320);
    Sheet.Canvas.Brush.Color := clWhite;
    Sheet.Canvas.FillRect(0, 0, 300, 220);
    Sheet.Canvas.Brush.Color := RGBToColor(30, 27, 26);
    Sheet.Canvas.FillRect(0, 220, 300, 320);

    Y := 12;
    DrawSample(Y, clWhite, mrsStar, 5, False, 2.0, RGBToColor(255, 149, 0), clNone);
    Inc(Y, 52);
    DrawSample(Y, clWhite, mrsStar, 5, True, 1.5, RGBToColor(0, 196, 70), clNone);
    Inc(Y, 52);
    DrawSample(Y, clWhite, mrsHeart, 5, True, 3.5, RGBToColor(255, 92, 95), clNone);
    Inc(Y, 52);
    DrawSample(Y, clWhite, mrsCircle, 4, True, 2.5, RGBToColor(10, 132, 255), clNone);
    Inc(Y, 58);
    DrawSample(Y, RGBToColor(30, 27, 26), mrsStar, 5, True, 3.5, RGBToColor(255, 159, 10), clNone);
    Inc(Y, 46);
    DrawSample(Y, RGBToColor(30, 27, 26), mrsHeart, 3, False, 2.0, RGBToColor(255, 99, 112), RGBToColor(255, 200, 205));

    Png.Assign(Sheet);
    Png.SaveToFile(OutputPath);
  finally
    Png.Free;
    RowBmp.Free;
    Sheet.Free;
  end;
end;

var
  Form: TForm;
  Rating: TRatingAccess;
  Bitmap: TBitmap;
begin
  try
    Application.Initialize;
    RegisterClass(TModernRating);
    TestPaletteResources;
    TestStreaming;

    Form := TForm.Create(nil);
    Rating := TRatingAccess.Create(Form);
    Bitmap := TBitmap.Create;
    try
      Rating.Parent := Form;
      Form.Show;
      Application.ProcessMessages;

      Check((Rating.Symbol = mrsStar) and (Rating.Max = 5) and
        (Abs(Rating.Value - 0.0) < 1e-6) and not Rating.AllowHalf and
        Rating.AllowClear and not Rating.ReadOnly and
        (Rating.SymbolSize = 24) and (Rating.SymbolSpacing = 4) and
        (Rating.ActiveColor = ModernRatingDefaultActiveColor) and
        (Rating.InactiveColor = clDefault) and (Rating.HoverColor = clDefault) and
        (Rating.BorderColor = clNone) and (Rating.BorderWidth = 1) and
        Rating.ShowFocus and Rating.TabStop and not Rating.AutoSize,
        'Default property values');

      TestModelAndInteraction(Form, Rating);
      TestPaintingAndAA(Form, Rating, Bitmap);
      TestHiDPI(Form, Rating, Bitmap);

      if (ParamCount >= 2) and (ParamStr(1) = '--preview') then
        SavePreviewSheet(Form, Rating, ParamStr(2));

      WriteLn('PASS: ModernRating');
    finally
      Bitmap.Free;
      Form.Free;
    end;
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
