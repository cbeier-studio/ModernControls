program ModernAlertTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Math, Controls, Graphics, Types,
  ImgList, LCLType, LCLIntf, ModernThemeManager, ModernPanel, ModernButton,
  ModernScrollBox, ModernAlert;

{$R ../icons/modernalert_palette.res}

type
  TCloseRecorder = class
  public
    Count: Integer;
    LastSender: TObject;
    VisibleDuringCallback: Boolean;
    procedure HandleClose(Sender: TObject);
  end;

  TAlertAccess = class(TModernAlert)
  public
    property CloseButton;
    procedure Render(Bitmap: TBitmap; Backdrop: TColor);
  end;

procedure TCloseRecorder.HandleClose(Sender: TObject);
begin
  Inc(Count);
  LastSender := Sender;
  if Sender is TControl then
    VisibleDuringCallback := TControl(Sender).Visible;
end;

procedure Check(Condition: Boolean; const Msg: string);
begin
  if not Condition then
    raise Exception.Create('FAIL: ' + Msg);
end;

function Brightness(C: TColor): Integer;
begin
  C := ColorToRGB(C);
  Result := (299 * Red(C) + 587 * Green(C) + 114 * Blue(C)) div 1000;
end;

procedure TAlertAccess.Render(Bitmap: TBitmap; Backdrop: TColor);
var
  SavedDC: Integer;
begin
  Bitmap.SetSize(Max(1, Width), Max(1, Height));
  Bitmap.Canvas.Brush.Style := bsSolid;
  Bitmap.Canvas.Brush.Color := Backdrop;
  Bitmap.Canvas.FillRect(0, 0, Bitmap.Width, Bitmap.Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
    SavedDC := SaveDC(Bitmap.Canvas.Handle);
    try
      PaintControls(Bitmap.Canvas.Handle, nil);
    finally
      RestoreDC(Bitmap.Canvas.Handle, SavedDC);
    end;
  finally
    Canvas.Handle := 0;
  end;
end;

function HasColorDifferenceInRect(Bitmap: TBitmap; const Area: TRect; BaseColor: TColor;
  Threshold: Integer = 15): Boolean;
var
  X, Y: Integer;
  P, B: TColor;
begin
  B := ColorToRGB(BaseColor);
  for Y := Max(0, Area.Top) to Min(Bitmap.Height - 1, Area.Bottom - 1) do
    for X := Max(0, Area.Left) to Min(Bitmap.Width - 1, Area.Right - 1) do
    begin
      P := ColorToRGB(Bitmap.Canvas.Pixels[X, Y]);
      if (Abs(Integer(Red(P)) - Integer(Red(B))) > Threshold) or
         (Abs(Integer(Green(P)) - Integer(Green(B))) > Threshold) or
         (Abs(Integer(Blue(P)) - Integer(Blue(B))) > Threshold) then
        Exit(True);
    end;
  Result := False;
end;

function CountMatchingPixels(Bitmap: TBitmap; const Area: TRect; TargetColor: TColor;
  Tolerance: Integer = 25): Integer;
var
  X, Y: Integer;
  P, T: TColor;
begin
  Result := 0;
  T := ColorToRGB(TargetColor);
  for Y := Max(0, Area.Top) to Min(Bitmap.Height - 1, Area.Bottom - 1) do
    for X := Max(0, Area.Left) to Min(Bitmap.Width - 1, Area.Right - 1) do
    begin
      P := ColorToRGB(Bitmap.Canvas.Pixels[X, Y]);
      if (Abs(Integer(Red(P)) - Integer(Red(T))) <= Tolerance) and
         (Abs(Integer(Green(P)) - Integer(Green(T))) <= Tolerance) and
         (Abs(Integer(Blue(P)) - Integer(Blue(T))) <= Tolerance) then
        Inc(Result);
    end;
end;

procedure TestPaletteResources;
const
  ResNames: array[0..2] of string = (
    'TMODERNALERT', 'TMODERNALERT_150', 'TMODERNALERT_200'
  );
  ExpectedSizes: array[0..2] of Integer = (24, 36, 48);
var
  I: Integer;
  Stream: TResourceStream;
  PNG: TPortableNetworkGraphic;
begin
  for I := Low(ResNames) to High(ResNames) do
  begin
    Stream := TResourceStream.Create(HINSTANCE, ResNames[I], RT_RCDATA);
    PNG := TPortableNetworkGraphic.Create;
    try
      PNG.LoadFromStream(Stream);
      Check((PNG.Width = ExpectedSizes[I]) and (PNG.Height = ExpectedSizes[I]),
        Format('Palette icon %s size expected %d, got %dx%d',
          [ResNames[I], ExpectedSizes[I], PNG.Width, PNG.Height]));
    finally
      PNG.Free;
      Stream.Free;
    end;
  end;
end;

procedure TestDefaultsAndStreaming;
var
  Source, Loaded: TModernAlert;
  BinStream, TextStream: TMemoryStream;
  TextContent: string;
begin
  Source := TModernAlert.Create(nil);
  try
    Check(Source.Kind = makNeutral, 'Default Kind is makNeutral');
    Check(Source.Color = clDefault, 'Default Color is clDefault');
    Check(Source.CornerRadius = 8, 'Default CornerRadius is 8');
    Check(Source.ShowBorder, 'Default ShowBorder is True');
    Check(Source.RoundedCorners, 'Default RoundedCorners is True');
    Check(Source.ShowIcon, 'Default ShowIcon is True');
    Check(not Source.Closable, 'Default Closable is False');
    Check(Source.ContentPadding = 12, 'Default ContentPadding is 12');
    Check(Source.ImageIndex = -1, 'Default ImageIndex is -1');
    Check(Source.ImageWidth = 0, 'Default ImageWidth is 0');
    Check(Source.Images = nil, 'Default Images is nil');
    Check(Source.Title = '', 'Default Title is empty');
    Check(fsBold in Source.TitleFont.Style, 'Default TitleFont is bold');
    Check(not (csAcceptsControls in Source.ControlStyle), 'TModernAlert does not accept child controls');

    // Untouched TitleFont should not serialize.
    BinStream := TMemoryStream.Create;
    TextStream := TMemoryStream.Create;
    try
      BinStream.WriteComponent(Source);
      BinStream.Position := 0;
      ObjectBinaryToText(BinStream, TextStream);
      SetString(TextContent, PAnsiChar(TextStream.Memory), TextStream.Size);
      Check(Pos('TitleFont', TextContent) = 0, 'Default TitleFont is not streamed');
      Check(Pos('TAlertCloseButton', TextContent) = 0, 'Internal close button is not streamed');
    finally
      TextStream.Free;
      BinStream.Free;
    end;

    // Customize properties and test full round-trip.
    Source.Kind := makWarning;
    Source.Title := 'Disk quota warning';
    Source.Caption := 'Free up space soon.';
    Source.TitleFont.Size := 14;
    Source.TitleFont.Style := [fsBold, fsItalic];
    Source.TitleFont.Color := clMaroon;
    Source.ImageIndex := 3;
    Source.ImageWidth := 24;
    Source.ShowIcon := False;
    Source.Closable := True;
    Source.ContentPadding := 16;
    Source.CornerRadius := 10;
    Source.Color := clYellow;
    Source.ShowDecoration := True;
    Source.DecorationPosition := mpdpLeft;
    Source.BiDiMode := bdRightToLeft;

    BinStream := TMemoryStream.Create;
    Loaded := TModernAlert.Create(nil);
    try
      BinStream.WriteComponent(Source);
      BinStream.Position := 0;
      BinStream.ReadComponent(Loaded);
      Check(Loaded.Kind = makWarning, 'Streamed Kind');
      Check(Loaded.Title = 'Disk quota warning', 'Streamed Title');
      Check(Loaded.Caption = 'Free up space soon.', 'Streamed Caption');
      Check(Loaded.TitleFont.Size = 14, 'Streamed TitleFont.Size');
      Check(Loaded.TitleFont.Style = [fsBold, fsItalic], 'Streamed TitleFont.Style');
      Check(Loaded.TitleFont.Color = clMaroon, 'Streamed TitleFont.Color');
      Check(Loaded.ImageIndex = 3, 'Streamed ImageIndex');
      Check(Loaded.ImageWidth = 24, 'Streamed ImageWidth');
      Check(not Loaded.ShowIcon, 'Streamed ShowIcon');
      Check(Loaded.Closable, 'Streamed Closable');
      Check(Loaded.ContentPadding = 16, 'Streamed ContentPadding');
      Check(Loaded.CornerRadius = 10, 'Streamed CornerRadius');
      Check(Loaded.Color = clYellow, 'Streamed Color');
      Check(Loaded.ShowDecoration, 'Streamed ShowDecoration');
      Check(Loaded.DecorationPosition = mpdpLeft, 'Streamed DecorationPosition');
      Check(Loaded.BiDiMode = bdRightToLeft, 'Streamed BiDiMode');

      // Resetting TitleFont to nil restores tracking of Font.
      Loaded.Font.Size := 11;
      Loaded.TitleFont := nil;
      Check(Loaded.TitleFont.Size = 11, 'Reset TitleFont tracks Font.Size');
      Check(Loaded.TitleFont.Style = Loaded.Font.Style + [fsBold], 'Reset TitleFont adds fsBold');
    finally
      Loaded.Free;
      BinStream.Free;
    end;
  finally
    Source.Free;
  end;
end;

procedure TestSemanticColorsAndPainting(Form: TForm; Alert: TAlertAccess; Bitmap: TBitmap);
const
  Kinds: array[0..4] of TModernAlertKind = (
    makNeutral, makInfo, makSuccess, makWarning, makError
  );
var
  ThemeMgr: TModernThemeManager;
  SurfacesLight, SurfacesDark: array[0..4] of TColor;
  I, J: Integer;
  Surface, CustomColor: TColor;
  IconBox, TextBox: TRect;
begin
  ThemeMgr := TModernThemeManager.Create(nil);
  try
    Alert.ThemeManager := ThemeMgr;
    Alert.Title := 'Alert Title';
    Alert.Caption := 'Supporting alert caption text.';
    Alert.AutoSize := False;
    Alert.SetBounds(0, 0, 360, 68);

    // Light theme
    ThemeMgr.ActiveTheme := 'Light';
    for I := Low(Kinds) to High(Kinds) do
    begin
      Alert.Kind := Kinds[I];
      Surface := ColorToRGB(Alert.EffectiveSurfaceColor);
      SurfacesLight[I] := Surface;
      Check(Brightness(Surface) > 180, Format('Light surface brightness for kind %d', [I]));
      Alert.Render(Bitmap, ThemeMgr.CurrentTheme.CanvasColor);
      IconBox := Rect(10, 10, 40, 58);
      TextBox := Rect(42, 10, 340, 58);
      Check(HasColorDifferenceInRect(Bitmap, IconBox, Surface),
        Format('Light theme renders semantic icon for kind %d', [I]));
      Check(HasColorDifferenceInRect(Bitmap, TextBox, Surface),
        Format('Light theme renders text for kind %d', [I]));
    end;
    for I := 0 to 3 do
      for J := I + 1 to 4 do
        Check(SurfacesLight[I] <> SurfacesLight[J],
          Format('Light surfaces differ between kinds %d and %d', [I, J]));

    // Dark theme
    ThemeMgr.ActiveTheme := 'Dark';
    for I := Low(Kinds) to High(Kinds) do
    begin
      Alert.Kind := Kinds[I];
      Surface := ColorToRGB(Alert.EffectiveSurfaceColor);
      SurfacesDark[I] := Surface;
      Check(Brightness(Surface) < 120, Format('Dark surface brightness for kind %d', [I]));
      Alert.Render(Bitmap, ThemeMgr.CurrentTheme.CanvasColor);
      IconBox := Rect(10, 10, 40, 58);
      TextBox := Rect(42, 10, 340, 58);
      Check(HasColorDifferenceInRect(Bitmap, IconBox, Surface),
        Format('Dark theme renders semantic icon for kind %d', [I]));
      Check(HasColorDifferenceInRect(Bitmap, TextBox, Surface),
        Format('Dark theme renders text for kind %d', [I]));
      // Icon corner outside the circular/triangular silhouette must preserve the alert surface.
      Check(CountMatchingPixels(Bitmap, Rect(12, 14, 15, 17), Surface, 10) > 0,
        Format('Dark theme icon background stays transparent for kind %d', [I]));
    end;
    for I := 0 to 3 do
      for J := I + 1 to 4 do
        Check(SurfacesDark[I] <> SurfacesDark[J],
          Format('Dark surfaces differ between kinds %d and %d', [I, J]));

    // Custom theme semantic token override
    ThemeMgr.ActiveTheme := 'Light';
    Alert.Kind := makInfo;
    Surface := Alert.EffectiveSurfaceColor;
    ThemeMgr.CurrentTheme.InfoColor := RGBToColor(0, 128, 255);
    Check(Alert.EffectiveSurfaceColor <> Surface, 'Theme InfoColor updates alert surface');

    // Disabled state changes effective surface
    Alert.Kind := makError;
    Surface := Alert.EffectiveSurfaceColor;
    Alert.Enabled := False;
    Check(Alert.EffectiveSurfaceColor <> Surface, 'Disabled alert uses muted surface');
    Alert.Enabled := True;

    // Explicit Color override
    CustomColor := RGBToColor(250, 240, 200);
    Alert.Color := CustomColor;
    Check(ColorToRGB(Alert.EffectiveSurfaceColor) = ColorToRGB(CustomColor),
      'Explicit Color overrides semantic surface');
    Alert.Color := clDefault;

    // Unthemed rendering
    Alert.ThemeManager := nil;
    Alert.Kind := makSuccess;
    Alert.Render(Bitmap, clBtnFace);
    Check(HasColorDifferenceInRect(Bitmap, Rect(10, 10, 40, 58), Alert.EffectiveSurfaceColor),
      'Unthemed alert renders semantic icon');
  finally
    Alert.ThemeManager := nil;
    ThemeMgr.Free;
  end;
end;

procedure TestCustomImagesAndNotification(Alert: TAlertAccess; Bitmap: TBitmap);
var
  ImgList: TImageList;
  Bmp: TBitmap;
  MagentaColor: TColor;
  Matches: Integer;
begin
  MagentaColor := RGBToColor(235, 20, 210);
  ImgList := TImageList.Create(nil);
  try
    ImgList.Width := 16;
    ImgList.Height := 16;
    Bmp := TBitmap.Create;
    try
      Bmp.SetSize(16, 16);
      Bmp.Canvas.Brush.Color := MagentaColor;
      Bmp.Canvas.FillRect(0, 0, 16, 16);
      ImgList.Add(Bmp, nil);
    finally
      Bmp.Free;
    end;

    Alert.Kind := makInfo;
    Alert.Title := 'Custom icon';
    Alert.Caption := 'Loaded from ImageList.';
    Alert.ShowIcon := True;
    Alert.SetBounds(0, 0, 320, 68);
    Alert.Images := ImgList;
    Alert.ImageIndex := 0;
    Alert.ImageWidth := 28;
    Alert.Render(Bitmap, clWhite);
    Matches := CountMatchingPixels(Bitmap, Rect(8, 8, 46, 60), MagentaColor, 30);
    Check(Matches > 400, Format('Custom ImageList icon rendered at ImageWidth=28 (pixels=%d)', [Matches]));

    // Invalid ImageIndex falls back to semantic icon (no magenta pixels)
    Alert.ImageIndex := -1;
    Alert.Render(Bitmap, clWhite);
    Matches := CountMatchingPixels(Bitmap, Rect(8, 8, 46, 60), MagentaColor, 30);
    Check(Matches = 0, 'ImageIndex=-1 restores default semantic icon');

    // Freeing Images clears reference safely via Notification
    Alert.ImageIndex := 0;
    FreeAndNil(ImgList);
    Check(Alert.Images = nil, 'Notification clears Images when TImageList is freed');
    Alert.ImageIndex := -1;
    Alert.ImageWidth := 0;
  finally
    ImgList.Free;
  end;
end;

procedure TestLayoutAutoSizeAndRTL(Alert: TAlertAccess; Bitmap: TBitmap);
var
  TitleOnlyH, TitleCaptionH, NarrowH, WideH, WithIconW, WithoutIconW: Integer;
  Surface: TColor;
begin
  Alert.Kind := makWarning;
  Alert.ShowIcon := True;
  Alert.Images := nil;
  Alert.ImageIndex := -1;
  Alert.ImageWidth := 0;
  Alert.BiDiMode := bdLeftToRight;
  Alert.Anchors := [akTop, akLeft];
  Alert.AutoSize := True;

  Alert.Title := 'Short title';
  Alert.Caption := '';
  Alert.InvalidatePreferredSize;
  Alert.AdjustSize;
  TitleOnlyH := Alert.Height;
  WithIconW := Alert.Width;

  Alert.ShowIcon := False;
  Alert.InvalidatePreferredSize;
  Alert.AdjustSize;
  WithoutIconW := Alert.Width;
  Check(WithoutIconW < WithIconW, 'ShowIcon=False reduces preferred width');

  Alert.ShowIcon := True;
  Alert.Caption := 'A longer caption message explaining what happened and how to resolve it cleanly across lines.';
  Alert.InvalidatePreferredSize;
  Alert.AdjustSize;
  TitleCaptionH := Alert.Height;
  Check(TitleCaptionH > TitleOnlyH, 'Adding Caption increases AutoSize height');

  // Anchored width wrapping
  Alert.Anchors := [akTop, akLeft, akRight];
  Alert.Width := 480;
  Alert.InvalidatePreferredSize;
  Alert.AdjustSize;
  WideH := Alert.Height;

  Alert.Width := 180;
  Alert.InvalidatePreferredSize;
  Alert.AdjustSize;
  NarrowH := Alert.Height;
  Check(NarrowH > WideH, Format('Narrow wrapped height (%d) exceeds wide height (%d)', [NarrowH, WideH]));

  // RTL mirrors icon to the right side
  Alert.AutoSize := False;
  Alert.Anchors := [akTop, akLeft];
  Alert.Title := '';
  Alert.Caption := '';
  Alert.ShowIcon := True;
  Alert.BiDiMode := bdRightToLeft;
  Alert.SetBounds(0, 0, 240, 56);
  Alert.Render(Bitmap, clWhite);
  Surface := Alert.EffectiveSurfaceColor;
  Check(not HasColorDifferenceInRect(Bitmap, Rect(12, 12, 42, 44), Surface),
    'RTL leaves left side empty when only icon is shown');
  Check(HasColorDifferenceInRect(Bitmap, Rect(198, 12, 230, 44), Surface),
    'RTL paints icon on the right side');

  Alert.BiDiMode := bdLeftToRight;
end;

procedure TestScrollBoxAnchoredAutoSize(Form: TForm);
var
  Box: TModernScrollBox;
  Panel, TallPanel: TModernPanel;
  Alert: TModernAlert;
  PrefW, PrefH, WideHeight, NarrowHeight: Integer;
begin
  Box := TModernScrollBox.Create(Form);
  try
    Box.Parent := Form;
    Box.ShowBorder := False;
    Box.RoundedCorners := False;
    Box.SetBounds(0, 0, 500, 220);
    Box.ChildSizing.LeftRightSpacing := 16;
    Box.ChildSizing.TopBottomSpacing := 16;
    Box.ChildSizing.VerticalSpacing := 8;

    Panel := TModernPanel.Create(Form);
    Panel.Parent := Box;
    Panel.SetBounds(16, 16, 468, 120);
    Panel.AnchorSideLeft.Control := Box.Content;
    Panel.AnchorSideTop.Control := Box.Content;
    Panel.AnchorSideRight.Control := Box.Content;
    Panel.AnchorSideRight.Side := asrBottom;
    Panel.Anchors := [akTop, akLeft, akRight];
    Panel.AutoSize := True;
    Panel.ChildSizing.LeftRightSpacing := 16;
    Panel.ChildSizing.TopBottomSpacing := 16;

    Alert := TModernAlert.Create(Form);
    Alert.Parent := Panel;
    Alert.SetBounds(16, 16, 436, 58);
    Alert.AnchorSideLeft.Control := Panel;
    Alert.AnchorSideTop.Control := Panel;
    Alert.AnchorSideRight.Control := Panel;
    Alert.AnchorSideRight.Side := asrBottom;
    Alert.Anchors := [akTop, akLeft, akRight];
    Alert.AutoSize := True;
    Alert.Title := 'Storage almost full';
    Alert.Caption := 'Less than 15% of workspace quota remains. Consider archiving older files soon.';

    TallPanel := TModernPanel.Create(Form);
    TallPanel.Parent := Box;
    TallPanel.SetBounds(16, 144, 468, 360);
    TallPanel.AnchorSideLeft.Control := Box.Content;
    TallPanel.AnchorSideTop.Control := Panel;
    TallPanel.AnchorSideTop.Side := asrBottom;
    TallPanel.AnchorSideRight.Control := Box.Content;
    TallPanel.AnchorSideRight.Side := asrBottom;
    TallPanel.Anchors := [akTop, akLeft, akRight];

    Application.ProcessMessages;
    Box.UpdateScrollBars;

    PrefW := 0;
    PrefH := 0;
    Alert.GetPreferredSize(PrefW, PrefH, True, False);
    Check((PrefW = 0) and (PrefH > 0),
      Format('Width-anchored alert reports flexible preferred width (%d, %d)', [PrefW, PrefH]));
    Check(Box.VertScrollBar.Range > Box.Content.ClientHeight,
      'ScrollBox has vertical overflow in anchored alert test');
    Check(Box.HorzScrollBar.Range <= Box.Content.ClientWidth,
      Format('Anchored alert inside AutoSize panel does not cause horizontal scroll (range=%d, client=%d)',
        [Box.HorzScrollBar.Range, Box.Content.ClientWidth]));
    WideHeight := Alert.Height;

    // Enlarge then shrink: anchored alert must not pin previous width.
    Box.SetBounds(0, 0, 720, 220);
    Application.ProcessMessages;
    Box.SetBounds(0, 0, 260, 220);
    Application.ProcessMessages;
    Box.UpdateScrollBars;
    Check(Box.HorzScrollBar.Range <= Box.Content.ClientWidth,
      Format('Shrinking scrollbox with anchored alert avoids horizontal scroll (range=%d, client=%d)',
        [Box.HorzScrollBar.Range, Box.Content.ClientWidth]));
    NarrowHeight := Alert.Height;
    Check(NarrowHeight > WideHeight,
      Format('Anchored alert wraps taller when scrollbox shrinks (%d > %d)', [NarrowHeight, WideHeight]));

    // Explicit MinWidth constraint is reported in preferred size and respected by ScrollBox.
    Alert.Constraints.MinWidth := 400;
    Alert.InvalidatePreferredSize;
    Panel.InvalidatePreferredSize;
    PrefW := 0;
    PrefH := 0;
    Alert.GetPreferredSize(PrefW, PrefH, True, False);
    Check(PrefW = 400,
      Format('Width-anchored alert reports explicit MinWidth in PreferredWidth (%d)', [PrefW]));
    Panel.GetPreferredSize(PrefW, PrefH, True, False);
    Check(PrefW >= 432,
      Format('AutoSize parent panel reflects alert MinWidth (%d >= 432)', [PrefW]));
    Alert.Constraints.MinWidth := 0;
    Alert.InvalidatePreferredSize;
    Panel.InvalidatePreferredSize;
    Application.ProcessMessages;
    Box.UpdateScrollBars;
    Check(Box.HorzScrollBar.Range <= Box.Content.ClientWidth,
      'Clearing MinWidth on anchored alert keeps scrollbox without horizontal scroll');
  finally
    Box.Free;
  end;
end;

procedure TestClosableAndOnClose(Alert: TAlertAccess; Bitmap: TBitmap);
var
  Recorder: TCloseRecorder;
  WidthWithoutClose, WidthWithClose: Integer;
  Surface: TColor;
  BtnRect: TRect;
begin
  Recorder := TCloseRecorder.Create;
  try
    Alert.OnClose := @Recorder.HandleClose;
    Alert.Kind := makInfo;
    Alert.Title := 'Dismissible alert';
    Alert.Caption := 'Click the top-right close button.';
    Alert.ShowIcon := True;
    Alert.BiDiMode := bdLeftToRight;
    Alert.Anchors := [akTop, akLeft];
    Alert.AutoSize := True;
    Alert.Visible := True;
    Alert.Enabled := True;

    Alert.Closable := False;
    Check(Alert.CloseButton <> nil, 'Internal CloseButton exists');
    Check(Alert.CloseButton.Flat, 'CloseButton uses Flat=True');
    Check(Alert.CloseButton.Transparent, 'CloseButton uses Transparent=True');
    Check(not Alert.CloseButton.Visible, 'CloseButton hidden when Closable=False');
    Alert.InvalidatePreferredSize;
    Alert.AdjustSize;
    WidthWithoutClose := Alert.Width;

    Alert.Closable := True;
    Alert.InvalidatePreferredSize;
    Alert.AdjustSize;
    WidthWithClose := Alert.Width;
    Check(Alert.CloseButton.Visible, 'CloseButton visible when Closable=True');
    Check(WidthWithClose > WidthWithoutClose,
      Format('Closable=True increases preferred width (%d > %d)', [WidthWithClose, WidthWithoutClose]));

    // Top-right corner in LTR
    Alert.AutoSize := False;
    Alert.SetBounds(0, 0, 360, 72);
    BtnRect := Alert.CloseButton.BoundsRect;
    Check(BtnRect.Right > 330, Format('LTR CloseButton at right edge (Right=%d)', [BtnRect.Right]));
    Check(BtnRect.Top <= 16, Format('LTR CloseButton at top edge (Top=%d)', [BtnRect.Top]));

    // Renders anti-aliased cross without solid box artifact
    Alert.Render(Bitmap, clWhite);
    Surface := Alert.EffectiveSurfaceColor;
    Check(HasColorDifferenceInRect(Bitmap, BtnRect, Surface), 'CloseButton paints X symbol');
    Check(CountMatchingPixels(Bitmap, Rect(BtnRect.Left, BtnRect.Top, BtnRect.Left + 3, BtnRect.Top + 3), Surface, 10) > 0,
      'CloseButton corners stay transparent at rest');

    // Top-left corner in RTL
    Alert.BiDiMode := bdRightToLeft;
    BtnRect := Alert.CloseButton.BoundsRect;
    Check(BtnRect.Left <= 16, Format('RTL CloseButton at left edge (Left=%d)', [BtnRect.Left]));
    Check(BtnRect.Top <= 16, Format('RTL CloseButton at top edge (Top=%d)', [BtnRect.Top]));
    Alert.BiDiMode := bdLeftToRight;

    // Disabled alert blocks close button click
    Alert.Enabled := False;
    Alert.CloseButton.Click;
    Check(Alert.Visible and (Recorder.Count = 0), 'Disabled alert ignores close button click');
    Alert.Enabled := True;

    // Clicking close button hides alert and invokes OnClose after Visible=False
    Alert.CloseButton.Click;
    Check(not Alert.Visible, 'CloseButton click hides alert');
    Check(Recorder.Count = 1, 'CloseButton click fires OnClose once');
    Check(Recorder.LastSender = Alert, 'OnClose Sender is the alert');
    Check(not Recorder.VisibleDuringCallback, 'Alert is already hidden when OnClose runs');

    // Calling Close while already hidden is a no-op
    Alert.Close;
    Check(Recorder.Count = 1, 'Close while hidden does not fire OnClose again');

    // Re-showing and calling Close programmatically works
    Alert.Visible := True;
    Alert.Close;
    Check((not Alert.Visible) and (Recorder.Count = 2), 'Programmatic Close hides alert and fires OnClose');

    Alert.Visible := True;
    Alert.Closable := False;
    Alert.OnClose := nil;
  finally
    Recorder.Free;
  end;
end;

procedure TestHiDPI(Form: TForm; Alert: TAlertAccess; Bitmap: TBitmap);
const
  TestDPIs: array[0..2] of Integer = (96, 144, 192);
var
  I: Integer;
  Heights: array[0..2] of Integer;
begin
  Alert.Kind := makInfo;
  Alert.ShowIcon := True;
  Alert.Title := 'HiDPI Alert';
  Alert.Caption := 'Scaled cleanly across 96, 144, and 192 DPI.';
  Alert.Anchors := [akTop, akLeft];
  Alert.AutoSize := True;
  for I := Low(TestDPIs) to High(TestDPIs) do
  begin
    Form.Font.PixelsPerInch := TestDPIs[I];
    Form.PixelsPerInch := TestDPIs[I];
    Alert.Font.PixelsPerInch := TestDPIs[I];
    Alert.InvalidatePreferredSize;
    Alert.AdjustSize;
    Heights[I] := Alert.Height;
    Alert.Render(Bitmap, clWhite);
    Check(HasColorDifferenceInRect(Bitmap, Rect(0, 0, Alert.Width, Alert.Height),
      Alert.EffectiveSurfaceColor), Format('DPI %d paints content', [TestDPIs[I]]));
  end;
  Check((Heights[1] > Heights[0]) and (Heights[2] > Heights[1]),
    Format('HiDPI heights increase monotonically: 96=%d, 144=%d, 192=%d',
      [Heights[0], Heights[1], Heights[2]]));
  Form.Font.PixelsPerInch := 96;
  Form.PixelsPerInch := 96;
  Alert.Font.PixelsPerInch := 96;
end;

procedure RenderPreviewSheet(Form: TForm; const OutDir: string);
const
  Kinds: array[0..4] of TModernAlertKind = (
    makNeutral, makInfo, makSuccess, makWarning, makError
  );
  Titles: array[0..4] of string = (
    'Maintenance window',
    'New version available',
    'Backup completed',
    'Storage almost full',
    'Connection failed'
  );
  Captions: array[0..4] of string = (
    'Scheduled system maintenance starts Sunday at 02:00 UTC.',
    'Version 2.4 includes faster exports and updated theme tokens.',
    'All 1,284 records were synced without errors.',
    'Less than 15% of workspace quota remains. Consider archiving older files.',
    'Unable to reach the sync endpoint. Verify your credentials and try again.'
  );
  ThemeNames: array[0..1] of string = ('Light', 'Dark');
var
  ThemeMgr: TModernThemeManager;
  Alert: TAlertAccess;
  Sheet, ItemBmp: TBitmap;
  PNG: TPortableNetworkGraphic;
  T, I, YPos: Integer;
begin
  ThemeMgr := TModernThemeManager.Create(nil);
  Alert := TAlertAccess.Create(Form);
  Sheet := TBitmap.Create;
  ItemBmp := TBitmap.Create;
  PNG := TPortableNetworkGraphic.Create;
  try
    Alert.Parent := Form;
    Alert.ThemeManager := ThemeMgr;
    for T := Low(ThemeNames) to High(ThemeNames) do
    begin
      ThemeMgr.ActiveTheme := ThemeNames[T];
      Sheet.SetSize(560, 520);
      Sheet.Canvas.Brush.Style := bsSolid;
      Sheet.Canvas.Brush.Color := ThemeMgr.CurrentTheme.CanvasColor;
      Sheet.Canvas.FillRect(0, 0, Sheet.Width, Sheet.Height);
      YPos := 16;

      Alert.Anchors := [akTop, akLeft, akRight];
      Alert.AutoSize := True;
      for I := 0 to 4 do
      begin
        Alert.ShowDecoration := False;
        Alert.Closable := (I in [1, 3, 4]);
        Alert.Kind := Kinds[I];
        Alert.Title := Titles[I];
        Alert.Caption := Captions[I];
        Alert.Width := 528;
        Alert.InvalidatePreferredSize;
        Alert.AdjustSize;
        Alert.Render(ItemBmp, ThemeMgr.CurrentTheme.CanvasColor);
        Sheet.Canvas.Draw(16, YPos, ItemBmp);
        Inc(YPos, ItemBmp.Height + 10);
      end;

      // 6th sample: left semantic decoration bar with wrapped caption and close button
      Alert.Kind := makWarning;
      Alert.Closable := True;
      Alert.ShowDecoration := True;
      Alert.DecorationPosition := mpdpLeft;
      Alert.Title := 'Accent decoration strip';
      Alert.Caption := 'TModernPanel ShowDecoration automatically adopts the semantic accent color and wraps cleanly when AutoSize is enabled.';
      Alert.Width := 528;
      Alert.InvalidatePreferredSize;
      Alert.AdjustSize;
      Alert.Render(ItemBmp, ThemeMgr.CurrentTheme.CanvasColor);
      Sheet.Canvas.Draw(16, YPos, ItemBmp);

      PNG.Assign(Sheet);
      PNG.SaveToFile(IncludeTrailingPathDelimiter(OutDir) +
        'modernalert_preview_' + LowerCase(ThemeNames[T]) + '.png');
    end;
  finally
    PNG.Free;
    ItemBmp.Free;
    Sheet.Free;
    Alert.Free;
    ThemeMgr.Free;
  end;
end;

var
  Form: TForm;
  Alert: TAlertAccess;
  Bitmap: TBitmap;
begin
  try
    Application.Initialize;
    RegisterClass(TModernAlert);
    TestPaletteResources;
    TestDefaultsAndStreaming;

    Form := TForm.Create(nil);
    Alert := TAlertAccess.Create(Form);
    Bitmap := TBitmap.Create;
    try
      Alert.Parent := Form;
      Form.Show;
      Application.ProcessMessages;

      TestSemanticColorsAndPainting(Form, Alert, Bitmap);
      TestCustomImagesAndNotification(Alert, Bitmap);
      TestLayoutAutoSizeAndRTL(Alert, Bitmap);
      TestScrollBoxAnchoredAutoSize(Form);
      TestClosableAndOnClose(Alert, Bitmap);
      TestHiDPI(Form, Alert, Bitmap);

      if (ParamCount >= 2) and (ParamStr(1) = '--preview') then
        RenderPreviewSheet(Form, ParamStr(2));

      WriteLn('PASS: ModernAlert');
    finally
      Bitmap.Free;
      Form.Free;
    end;
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      DumpExceptionBackTrace(StdErr);
      Halt(1);
    end;
  end;
end.
