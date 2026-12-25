program ModernButtonTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Classes, SysUtils, TypInfo, Types, Math, Graphics, Controls, Forms,
  Menus, Buttons, ImgList, LResources,
  ModernButton, ModernBadge, ModernThemeManager;

type
  TRecordingMenu = class(TPopupMenu)
  public
    LastX, LastY: Integer;
    PopupCalls: Integer;
    LastPopupComponent: TComponent;
    procedure PopUp(X, Y: Integer); override;
  end;

  TButtonAccess = class(TModernButton)
  public
    procedure PaintToBitmap(ABitmap: TBitmap; ABackdrop: TColor);
    procedure MeasurePreferred(out W, H: Integer; WithThemeSpace: Boolean = True);
  end;

  TClickHelper = class
  public
    ClickCount: Integer;
    ClearMenuOnClick: Boolean;
    DisableOnClick: Boolean;
    FreeButtonOnClick: Boolean;
    TargetButton: TModernButton;
    procedure HandleClick(Sender: TObject);
  end;

procedure TRecordingMenu.PopUp(X, Y: Integer);
begin
  LastX := X;
  LastY := Y;
  LastPopupComponent := PopupComponent;
  Inc(PopupCalls);
end;

procedure TButtonAccess.PaintToBitmap(ABitmap: TBitmap; ABackdrop: TColor);
begin
  ABitmap.SetSize(Max(1, Width), Max(1, Height));
  ABitmap.Canvas.Brush.Style := bsSolid;
  ABitmap.Canvas.Brush.Color := ABackdrop;
  ABitmap.Canvas.FillRect(0, 0, ABitmap.Width, ABitmap.Height);
  Canvas.Handle := ABitmap.Canvas.Handle;
  try
    Canvas.Font.Assign(Font);
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TButtonAccess.MeasurePreferred(out W, H: Integer; WithThemeSpace: Boolean);
begin
  W := 0;
  H := 0;
  CalculatePreferredSize(W, H, WithThemeSpace);
end;

procedure TClickHelper.HandleClick(Sender: TObject);
begin
  Inc(ClickCount);
  if ClearMenuOnClick and (Sender is TModernButton) then
    TModernButton(Sender).DropDownMenu := nil;
  if DisableOnClick and (Sender is TModernButton) then
    TModernButton(Sender).Enabled := False;
  if FreeButtonOnClick and (TargetButton <> nil) then
  begin
    FreeAndNil(TargetButton);
  end;
end;

procedure Check(Condition: Boolean; const Msg: string);
begin
  if not Condition then
    raise Exception.Create('Assertion failed: ' + Msg);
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

function CountColorNear(Bitmap: TBitmap; const Area: TRect; Target: TColor; Tolerance: Integer = 24): Integer;
var
  X, Y: Integer;
  R: TRect;
begin
  Result := 0;
  if not IntersectRect(R, Area, Rect(0, 0, Bitmap.Width, Bitmap.Height)) then
    Exit;
  for Y := R.Top to R.Bottom - 1 do
    for X := R.Left to R.Right - 1 do
      if ColorDistance(Bitmap.Canvas.Pixels[X, Y], Target) <= Tolerance then
        Inc(Result);
end;

function CountDiffPixels(A, B: TBitmap; const Area: TRect; Tolerance: Integer = 16): Integer;
var
  X, Y: Integer;
  R: TRect;
begin
  Result := 0;
  if not IntersectRect(R, Area, Rect(0, 0, Min(A.Width, B.Width), Min(A.Height, B.Height))) then
    Exit;
  for Y := R.Top to R.Bottom - 1 do
    for X := R.Left to R.Right - 1 do
      if ColorDistance(A.Canvas.Pixels[X, Y], B.Canvas.Pixels[X, Y]) > Tolerance then
        Inc(Result);
end;

function CreateSolidGlyph(SizePx: Integer; FillColor: TColor): TBitmap;
begin
  Result := TBitmap.Create;
  Result.SetSize(SizePx, SizePx);
  Result.Canvas.Brush.Color := FillColor;
  Result.Canvas.FillRect(0, 0, SizePx, SizePx);
end;

procedure TestPublishedRTTI;
begin
  Check(GetPropInfo(TModernButton, 'Badge') = nil, 'Badge must NOT be published');
  Check(GetPropInfo(TModernButton, 'DropDownMenu') <> nil, 'DropDownMenu must be published');
  Check(GetPropInfo(TModernButton, 'ShowDropDownArrow') <> nil, 'ShowDropDownArrow must be published');
  Check(GetPropInfo(TModernButton, 'ShowImage') <> nil, 'ShowImage must be published');
  Check(GetPropInfo(TModernButton, 'ShowBadge') <> nil, 'ShowBadge must be published');
  Check(GetPropInfo(TModernButton, 'BadgePosition') <> nil, 'BadgePosition must be published');
  Check(GetPropInfo(TModernButton, 'BadgeSize') <> nil, 'BadgeSize must be published');
  Check(GetPropInfo(TModernButton, 'BadgeCaption') <> nil, 'BadgeCaption must be published');
  Check(GetPropInfo(TModernButton, 'BadgeColor') <> nil, 'BadgeColor must be published');
  Check(GetPropInfo(TModernButton, 'BadgeFont') <> nil, 'BadgeFont must be published');
  Check(GetPropInfo(TModernButton, 'BadgeTone') <> nil, 'BadgeTone must be published');
  Check(GetPropInfo(TModernButton, 'BadgeVariant') <> nil, 'BadgeVariant must be published');
end;

procedure TestDefaultsAndStreaming;
var
  Src, Dst: TModernButton;
  BinStream, TextStream, ReloadBin: TMemoryStream;
  LfmText: string;
begin
  RegisterClass(TModernButton);
  Src := TModernButton.Create(nil);
  Dst := TModernButton.Create(nil);
  BinStream := TMemoryStream.Create;
  TextStream := TMemoryStream.Create;
  ReloadBin := TMemoryStream.Create;
  try
    Src.Name := 'BtnDefault';
    Check(Src.DropDownMenu = nil, 'Default DropDownMenu = nil');
    Check(Src.ShowDropDownArrow = True, 'Default ShowDropDownArrow = True');
    Check(Src.ShowImage = True, 'Default ShowImage = True');
    Check(Src.ShowBadge = False, 'Default ShowBadge = False');
    Check(Src.BadgePosition = mbbpRight, 'Default BadgePosition = mbbpRight');
    Check(Src.BadgeSize = mbsMedium, 'Default BadgeSize = mbsMedium');
    Check(Src.BadgeCaption = '', 'Default BadgeCaption = empty');
    Check(Src.BadgeColor = clDefault, 'Default BadgeColor = clDefault');
    Check(Src.BadgeTone = mbtNeutral, 'Default BadgeTone = mbtNeutral');
    Check(Src.BadgeVariant = mbvSoft, 'Default BadgeVariant = mbvSoft');

    // Defaults must NOT be serialized to LFM.
    BinStream.WriteComponent(Src);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
    Check(Pos('Badge.', LfmText) = 0, 'No legacy Badge.* in LFM');
    Check(Pos('DropDownMenu', LfmText) = 0, 'Default DropDownMenu omitted');
    Check(Pos('ShowDropDownArrow', LfmText) = 0, 'Default ShowDropDownArrow omitted');
    Check(Pos('ShowImage', LfmText) = 0, 'Default ShowImage omitted');
    Check(Pos('ShowBadge', LfmText) = 0, 'Default ShowBadge omitted');
    Check(Pos('BadgePosition', LfmText) = 0, 'Default BadgePosition omitted');
    Check(Pos('BadgeSize', LfmText) = 0, 'Default BadgeSize omitted');
    Check(Pos('BadgeCaption', LfmText) = 0, 'Default BadgeCaption omitted');
    Check(Pos('BadgeColor', LfmText) = 0, 'Default BadgeColor omitted');
    Check(Pos('BadgeFont', LfmText) = 0, 'Default BadgeFont omitted');
    Check(Pos('BadgeTone', LfmText) = 0, 'Default BadgeTone omitted');
    Check(Pos('BadgeVariant', LfmText) = 0, 'Default BadgeVariant omitted');

    // Non-default round-trip.
    Src.ShowDropDownArrow := False;
    Src.ShowImage := False;
    Src.ShowBadge := True;
    Src.BadgePosition := mbbpTopRight;
    Src.BadgeSize := mbsLarge;
    Src.BadgeCaption := '99+';
    Src.BadgeColor := RGBToColor(140, 60, 210);
    Src.BadgeFont.Style := [fsBold];
    Src.BadgeFont.Size := 11;
    Src.BadgeTone := mbtCustom;
    Src.BadgeVariant := mbvSolid;

    BinStream.Clear;
    TextStream.Clear;
    BinStream.WriteComponent(Src);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
    Check(Pos('ShowDropDownArrow = False', LfmText) > 0, 'LFM has ShowDropDownArrow');
    Check(Pos('ShowImage = False', LfmText) > 0, 'LFM has ShowImage');
    Check(Pos('ShowBadge = True', LfmText) > 0, 'LFM has ShowBadge');
    Check(Pos('BadgePosition = mbbpTopRight', LfmText) > 0, 'LFM has BadgePosition');
    Check(Pos('BadgeSize = mbsLarge', LfmText) > 0, 'LFM has BadgeSize');
    Check(Pos('BadgeCaption = ''99+''', LfmText) > 0, 'LFM has BadgeCaption');
    Check(Pos('BadgeColor = ', LfmText) > 0, 'LFM has BadgeColor');
    Check(Pos('BadgeFont.', LfmText) > 0, 'LFM has BadgeFont');
    Check(Pos('BadgeTone = mbtCustom', LfmText) > 0, 'LFM has BadgeTone');
    Check(Pos('BadgeVariant = mbvSolid', LfmText) > 0, 'LFM has BadgeVariant');

    TextStream.Position := 0;
    ObjectTextToBinary(TextStream, ReloadBin);
    ReloadBin.Position := 0;
    ReloadBin.ReadComponent(Dst);

    Check(Dst.ShowDropDownArrow = False, 'Round-trip ShowDropDownArrow');
    Check(Dst.ShowImage = False, 'Round-trip ShowImage');
    Check(Dst.ShowBadge = True, 'Round-trip ShowBadge');
    Check(Dst.BadgePosition = mbbpTopRight, 'Round-trip BadgePosition');
    Check(Dst.BadgeSize = mbsLarge, 'Round-trip BadgeSize');
    Check(Dst.BadgeCaption = '99+', 'Round-trip BadgeCaption');
    Check(Dst.BadgeColor = RGBToColor(140, 60, 210), 'Round-trip BadgeColor');
    Check(Dst.BadgeFont.Style = [fsBold], 'Round-trip BadgeFont.Style');
    Check(Dst.BadgeFont.Size = 11, 'Round-trip BadgeFont.Size');
    Check(Dst.BadgeTone = mbtCustom, 'Round-trip BadgeTone');
    Check(Dst.BadgeVariant = mbvSolid, 'Round-trip BadgeVariant');

    // Resetting BadgeFont := nil stops serializing BadgeFont.
    Dst.BadgeFont := nil;
    BinStream.Clear;
    TextStream.Clear;
    BinStream.WriteComponent(Dst);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
    Check(Pos('BadgeFont', LfmText) = 0, 'BadgeFont := nil stops streaming BadgeFont');
  finally
    ReloadBin.Free;
    TextStream.Free;
    BinStream.Free;
    Dst.Free;
    Src.Free;
  end;
end;

procedure TestDropDownBehavior(Form: TForm);
var
  Btn: TButtonAccess;
  Menu: TRecordingMenu;
  Helper: TClickHelper;
  ExpectedOrigin: TPoint;
  WNoMenu, WWithMenu, WNoArrow, H: Integer;
  BmpNoMenu, BmpWithMenu, BmpNoArrow, BmpRTL: TBitmap;
begin
  Menu := TRecordingMenu.Create(Form);
  Helper := TClickHelper.Create;
  BmpNoMenu := TBitmap.Create;
  BmpWithMenu := TBitmap.Create;
  BmpNoArrow := TBitmap.Create;
  BmpRTL := TBitmap.Create;
  Btn := TButtonAccess.Create(Form);
  try
    Btn.Parent := Form;
    Btn.SetBounds(20, 20, 120, 32);
    Btn.Caption := 'Actions';
    Btn.OnClick := @Helper.HandleClick;

    Btn.MeasurePreferred(WNoMenu, H);
    Btn.PaintToBitmap(BmpNoMenu, clWhite);

    // Assign DropDownMenu: preferred width grows and chevron paints on right.
    Btn.DropDownMenu := Menu;
    Btn.MeasurePreferred(WWithMenu, H);
    Check(WWithMenu > WNoMenu, Format('DropDownMenu adds arrow width (%d > %d)', [WWithMenu, WNoMenu]));
    Btn.PaintToBitmap(BmpWithMenu, clWhite);
    Check(CountDiffPixels(BmpNoMenu, BmpWithMenu, Rect(Btn.Width - 20, 0, Btn.Width, Btn.Height)) > 0,
      'Chevron draws on right trailing side in LTR');

    // ShowDropDownArrow = False hides chevron and restores preferred width.
    Btn.ShowDropDownArrow := False;
    Btn.MeasurePreferred(WNoArrow, H);
    Check(WNoArrow = WNoMenu, Format('ShowDropDownArrow=False restores width (%d = %d)', [WNoArrow, WNoMenu]));
    Btn.PaintToBitmap(BmpNoArrow, clWhite);
    Check(CountDiffPixels(BmpNoMenu, BmpNoArrow, Rect(0, 0, Btn.Width, Btn.Height)) = 0,
      'ShowDropDownArrow=False paints identically to no menu');

    // Clicking still opens DropDownMenu even when ShowDropDownArrow = False.
    Btn.Click;
    ExpectedOrigin := Btn.ClientToScreen(Point(0, Btn.ClientHeight + Btn.Scale96ToFont(2)));
    Check(Helper.ClickCount = 1, 'OnClick fired before DropDown');
    Check(Menu.PopupCalls = 1, 'DropDownMenu opened on Click');
    Check(Menu.LastPopupComponent = Btn, 'PopupComponent assigned to button');
    Check((Menu.LastX = ExpectedOrigin.X) and (Menu.LastY = ExpectedOrigin.Y),
      Format('Popup origin (%d,%d) matches expected (%d,%d)',
        [Menu.LastX, Menu.LastY, ExpectedOrigin.X, ExpectedOrigin.Y]));

    // RTL places chevron on left side.
    Btn.ShowDropDownArrow := True;
    Btn.BiDiMode := bdRightToLeft;
    Btn.PaintToBitmap(BmpRTL, clWhite);
    Check(CountDiffPixels(BmpNoMenu, BmpRTL, Rect(0, 0, 20, Btn.Height)) > 0,
      'Chevron draws on left trailing side in RTL');
    Btn.BiDiMode := bdLeftToRight;

    // Disabled button does not pop up menu.
    Btn.Enabled := False;
    Btn.DropDown;
    Check(Menu.PopupCalls = 1, 'Disabled button does not open DropDownMenu');
    Btn.Enabled := True;

    // OnClick clearing DropDownMenu prevents PopUp.
    Helper.ClearMenuOnClick := True;
    Btn.Click;
    Check(Menu.PopupCalls = 1, 'Clearing DropDownMenu in OnClick suppresses PopUp');
    Helper.ClearMenuOnClick := False;
    Btn.DropDownMenu := Menu;

    // OnClick disabling button prevents PopUp.
    Helper.DisableOnClick := True;
    Btn.Click;
    Check(Menu.PopupCalls = 1, 'Disabling button in OnClick suppresses PopUp');
    Helper.DisableOnClick := False;
    Btn.Enabled := True;

    // FreeNotification clears DropDownMenu when menu is destroyed.
    FreeAndNil(Menu);
    Check(Btn.DropDownMenu = nil, 'Destroying DropDownMenu clears button reference');
    Btn.MeasurePreferred(WNoArrow, H);
    Check(WNoArrow = WNoMenu, 'Width shrinks back after DropDownMenu destroyed');

    // OnClick freeing button does not crash.
    Menu := TRecordingMenu.Create(Form);
    Btn.DropDownMenu := Menu;
    Helper.TargetButton := Btn;
    Helper.FreeButtonOnClick := True;
    Btn.Click;
    Check(Helper.TargetButton = nil, 'Button freed safely inside OnClick');
    Check(Menu.PopupCalls = 0, 'Destroyed button does not open menu');
    Btn := nil;
  finally
    Btn.Free;
    BmpRTL.Free;
    BmpNoArrow.Free;
    BmpWithMenu.Free;
    BmpNoMenu.Free;
    Helper.Free;
    Menu.Free;
  end;
end;

procedure TestShowImage(Form: TForm);
var
  Btn: TButtonAccess;
  GlyphBmp, BmpShown, BmpHidden: TBitmap;
  WShown, WHidden, H: Integer;
  GlyphColor: TColor;
begin
  GlyphColor := RGBToColor(220, 40, 180);
  GlyphBmp := CreateSolidGlyph(16, GlyphColor);
  BmpShown := TBitmap.Create;
  BmpHidden := TBitmap.Create;
  Btn := TButtonAccess.Create(Form);
  try
    Btn.Parent := Form;
    Btn.SetBounds(20, 60, 120, 32);
    Btn.Caption := 'Save';
    Btn.Glyph.Assign(GlyphBmp);

    Btn.MeasurePreferred(WShown, H);
    Btn.PaintToBitmap(BmpShown, clWhite);
    Check(CountColorNear(BmpShown, Rect(0, 0, Btn.Width, Btn.Height), GlyphColor) > 50,
      'Glyph pixels visible when ShowImage = True');

    Btn.ShowImage := False;
    Btn.MeasurePreferred(WHidden, H);
    Check(WHidden < WShown, Format('ShowImage=False shrinks preferred width (%d < %d)', [WHidden, WShown]));
    Btn.PaintToBitmap(BmpHidden, clWhite);
    Check(CountColorNear(BmpHidden, Rect(0, 0, Btn.Width, Btn.Height), GlyphColor) = 0,
      'Glyph pixels hidden when ShowImage = False');
    Check(not Btn.Glyph.Empty, 'ShowImage=False preserves Glyph data');

    Btn.ShowImage := True;
    Btn.MeasurePreferred(WHidden, H);
    Check(WHidden = WShown, 'Restoring ShowImage=True restores preferred width');
    Btn.PaintToBitmap(BmpHidden, clWhite);
    Check(CountColorNear(BmpHidden, Rect(0, 0, Btn.Width, Btn.Height), GlyphColor) > 50,
      'Restoring ShowImage=True paints glyph again');
  finally
    Btn.Free;
    BmpHidden.Free;
    BmpShown.Free;
    GlyphBmp.Free;
  end;
end;

procedure TestBadgePositionsAndAppearance(Form: TForm);
var
  Btn: TButtonAccess;
  Bmp: TBitmap;
  CustomCol: TColor;
  WBase, HBase, WRight, HRight, WTop, HTop, WXS, WM, WXL, WSmallFont, WBigFont, WCorner, HCorner: Integer;
  LeftHits, RightHits, TopHits, BottomHits: Integer;
begin
  CustomCol := RGBToColor(235, 90, 20);
  Bmp := TBitmap.Create;
  Btn := TButtonAccess.Create(Form);
  try
    Btn.Parent := Form;
    Btn.SetBounds(20, 100, 140, 48);
    Btn.Caption := 'Alerts';
    Btn.BadgeCaption := '9';
    Btn.BadgeTone := mbtCustom;
    Btn.BadgeColor := CustomCol;
    Btn.BadgeVariant := mbvSolid;
    Btn.BadgeSize := mbsSmall;

    // Hidden badge has zero impact.
    Btn.ShowBadge := False;
    Btn.MeasurePreferred(WBase, HBase);
    Btn.PaintToBitmap(Bmp, clWhite);
    Check(CountColorNear(Bmp, Rect(0, 0, Btn.Width, Btn.Height), CustomCol) = 0,
      'Hidden badge does not paint');

    // Inline right (default).
    Btn.ShowBadge := True;
    Btn.BadgePosition := mbbpRight;
    Btn.MeasurePreferred(WRight, HRight);
    Check(WRight > WBase, 'mbbpRight increases preferred width');
    Btn.PaintToBitmap(Bmp, clWhite);
    LeftHits := CountColorNear(Bmp, Rect(0, 0, Btn.Width div 2, Btn.Height), CustomCol);
    RightHits := CountColorNear(Bmp, Rect(Btn.Width div 2, 0, Btn.Width, Btn.Height), CustomCol);
    Check((RightHits > 40) and (LeftHits = 0),
      Format('mbbpRight draws badge on right side (L=%d, R=%d)', [LeftHits, RightHits]));

    // Inline right in RTL mirrors to left side.
    Btn.BiDiMode := bdRightToLeft;
    Btn.PaintToBitmap(Bmp, clWhite);
    LeftHits := CountColorNear(Bmp, Rect(0, 0, Btn.Width div 2, Btn.Height), CustomCol);
    RightHits := CountColorNear(Bmp, Rect(Btn.Width div 2, 0, Btn.Width, Btn.Height), CustomCol);
    Check((LeftHits > 40) and (RightHits = 0),
      Format('mbbpRight mirrors to left in RTL (L=%d, R=%d)', [LeftHits, RightHits]));
    Btn.BiDiMode := bdLeftToRight;

    // Inline left.
    Btn.BadgePosition := mbbpLeft;
    Btn.PaintToBitmap(Bmp, clWhite);
    LeftHits := CountColorNear(Bmp, Rect(0, 0, Btn.Width div 2, Btn.Height), CustomCol);
    RightHits := CountColorNear(Bmp, Rect(Btn.Width div 2, 0, Btn.Width, Btn.Height), CustomCol);
    Check((LeftHits > 40) and (RightHits = 0),
      Format('mbbpLeft draws badge on left side (L=%d, R=%d)', [LeftHits, RightHits]));

    // Inline top.
    Btn.BadgePosition := mbbpTop;
    Btn.MeasurePreferred(WTop, HTop);
    Check(HTop > HBase, 'mbbpTop increases preferred height');
    Btn.PaintToBitmap(Bmp, clWhite);
    TopHits := CountColorNear(Bmp, Rect(0, 0, Btn.Width, Btn.Height div 2), CustomCol);
    BottomHits := CountColorNear(Bmp, Rect(0, Btn.Height div 2, Btn.Width, Btn.Height), CustomCol);
    Check((TopHits > 40) and (BottomHits = 0),
      Format('mbbpTop draws badge in top half (T=%d, B=%d)', [TopHits, BottomHits]));

    // Inline bottom.
    Btn.BadgePosition := mbbpBottom;
    Btn.PaintToBitmap(Bmp, clWhite);
    TopHits := CountColorNear(Bmp, Rect(0, 0, Btn.Width, Btn.Height div 2), CustomCol);
    BottomHits := CountColorNear(Bmp, Rect(0, Btn.Height div 2, Btn.Width, Btn.Height), CustomCol);
    Check((BottomHits > 40) and (TopHits = 0),
      Format('mbbpBottom draws badge in bottom half (T=%d, B=%d)', [TopHits, BottomHits]));

    // Corner top-right.
    Btn.BadgePosition := mbbpTopRight;
    Btn.BadgeSize := mbsExtraSmall;
    Btn.MeasurePreferred(WCorner, HCorner);
    Check(WCorner < WRight, 'Corner badge does not expand inline width');
    Btn.PaintToBitmap(Bmp, clWhite);
    Check(CountColorNear(Bmp, Rect(Btn.Width - 30, 0, Btn.Width, 24), CustomCol) > 20,
      'mbbpTopRight draws badge in top-right corner');

    // Corner top-left.
    Btn.BadgePosition := mbbpTopLeft;
    Btn.PaintToBitmap(Bmp, clWhite);
    Check(CountColorNear(Bmp, Rect(0, 0, 30, 24), CustomCol) > 20,
      'mbbpTopLeft draws badge in top-left corner');

    // Corner bottom-right.
    Btn.BadgePosition := mbbpBottomRight;
    Btn.PaintToBitmap(Bmp, clWhite);
    Check(CountColorNear(Bmp, Rect(Btn.Width - 30, Btn.Height - 24, Btn.Width, Btn.Height), CustomCol) > 20,
      'mbbpBottomRight draws badge in bottom-right corner');

    // Corner bottom-left.
    Btn.BadgePosition := mbbpBottomLeft;
    Btn.PaintToBitmap(Bmp, clWhite);
    Check(CountColorNear(Bmp, Rect(0, Btn.Height - 24, 30, Btn.Height), CustomCol) > 20,
      'mbbpBottomLeft draws badge in bottom-left corner');

    // BadgeSize scaling.
    Btn.BadgePosition := mbbpRight;
    Btn.BadgeSize := mbsExtraSmall;
    Btn.MeasurePreferred(WXS, HBase);
    Btn.BadgeSize := mbsMedium;
    Btn.MeasurePreferred(WM, HBase);
    Btn.BadgeSize := mbsExtraLarge;
    Btn.MeasurePreferred(WXL, HBase);
    Check((WM > WXS) and (WXL > WM),
      Format('BadgeSize increases preferred width monotonically (%d < %d < %d)', [WXS, WM, WXL]));

    // BadgeFont affects badge measurement.
    Btn.BadgeSize := mbsSmall;
    Btn.BadgeCaption := 'Status';
    Btn.BadgeFont.Size := 8;
    Btn.MeasurePreferred(WSmallFont, HBase);
    Btn.BadgeFont.Size := 16;
    Btn.MeasurePreferred(WBigFont, HBase);
    Check(WBigFont > WSmallFont,
      Format('Larger BadgeFont increases preferred width (%d > %d)', [WBigFont, WSmallFont]));
  finally
    Btn.Free;
    Bmp.Free;
  end;
end;

procedure TestHiDPIAndPreviewSheet(Form: TForm);
const
  DPIs: array[0..2] of Integer = (96, 144, 192);
var
  Btn: TButtonAccess;
  Menu: TRecordingMenu;
  ThemeMgr: TModernThemeManager;
  Sheet, Tile, GlyphBmp: TBitmap;
  Widths: array[0..2] of Integer;
  I, RowY, ColX, H, ThemeIdx: Integer;
  Surface: TColor;
  OutPath: string;
begin
  Menu := TRecordingMenu.Create(Form);
  ThemeMgr := TModernThemeManager.Create(Form);
  GlyphBmp := CreateSolidGlyph(14, RGBToColor(50, 140, 230));
  Btn := TButtonAccess.Create(Form);
  Sheet := TBitmap.Create;
  Tile := TBitmap.Create;
  try
    Btn.Parent := Form;
    Btn.Caption := 'Export';
    Btn.Glyph.Assign(GlyphBmp);
    Btn.DropDownMenu := Menu;
    Btn.ShowDropDownArrow := True;
    Btn.ShowBadge := True;
    Btn.BadgeCaption := '5';
    Btn.BadgeTone := mbtError;
    Btn.BadgeVariant := mbvSolid;
    Btn.BadgeSize := mbsExtraSmall;

    for I := Low(DPIs) to High(DPIs) do
    begin
      Form.Font.PixelsPerInch := DPIs[I];
      Btn.Font.PixelsPerInch := DPIs[I];
      Btn.MeasurePreferred(Widths[I], H);
    end;
    Check((Widths[1] > Widths[0]) and (Widths[2] > Widths[1]),
      Format('HiDPI widths grow monotonically: 96=%d, 144=%d, 192=%d',
        [Widths[0], Widths[1], Widths[2]]));
    Form.Font.PixelsPerInch := 96;
    Btn.Font.PixelsPerInch := 96;

    // Render visual preview sheet in Light and Dark themes if output path given.
    if ParamCount >= 1 then
    begin
      OutPath := ParamStr(1);
      Sheet.SetSize(640, 220);
      Btn.ThemeManager := ThemeMgr;
      for ThemeIdx := 0 to 1 do
      begin
        if ThemeIdx = 0 then
          ThemeMgr.ActiveTheme := 'Light'
        else
          ThemeMgr.ActiveTheme := 'Dark';
        Surface := ThemeMgr.CurrentTheme.SurfaceColor;
        RowY := ThemeIdx * 110;
        Sheet.Canvas.Brush.Color := Surface;
        Sheet.Canvas.FillRect(0, RowY, Sheet.Width, RowY + 110);

        // 1: DropDown + Icon + Caption
        ColX := 16;
        Btn.SetBounds(0, 0, 110, 34);
        Btn.Caption := 'Export';
        Btn.ShowImage := True;
        Btn.ShowBadge := False;
        Btn.DropDownMenu := Menu;
        Btn.ShowDropDownArrow := True;
        Btn.PaintToBitmap(Tile, Surface);
        Sheet.Canvas.Draw(ColX, RowY + 16, Tile);

        // 2: DropDown + ShowDropDownArrow=False
        Inc(ColX, 122);
        Btn.SetBounds(0, 0, 110, 34);
        Btn.Caption := 'No arrow';
        Btn.ShowImage := False;
        Btn.ShowDropDownArrow := False;
        Btn.PaintToBitmap(Tile, Surface);
        Sheet.Canvas.Draw(ColX, RowY + 16, Tile);

        // 3: Inline badge Left + DropDown
        Inc(ColX, 122);
        Btn.SetBounds(0, 0, 124, 34);
        Btn.Caption := 'Inbox';
        Btn.ShowImage := False;
        Btn.ShowDropDownArrow := True;
        Btn.ShowBadge := True;
        Btn.BadgePosition := mbbpLeft;
        Btn.BadgeCaption := '3';
        Btn.BadgeTone := mbtInfo;
        Btn.BadgeVariant := mbvSoft;
        Btn.BadgeSize := mbsExtraSmall;
        Btn.PaintToBitmap(Tile, Surface);
        Sheet.Canvas.Draw(ColX, RowY + 16, Tile);

        // 4: Corner badge TopRight + Custom color + Bold font
        Inc(ColX, 136);
        Btn.SetBounds(0, 0, 110, 42);
        Btn.Caption := 'Alerts';
        Btn.ShowImage := True;
        Btn.DropDownMenu := nil;
        Btn.ShowBadge := True;
        Btn.BadgePosition := mbbpTopRight;
        Btn.BadgeCaption := '9+';
        Btn.BadgeTone := mbtCustom;
        Btn.BadgeColor := RGBToColor(139, 92, 246);
        Btn.BadgeVariant := mbvSolid;
        Btn.BadgeSize := mbsExtraSmall;
        Btn.BadgeFont.Style := [fsBold];
        Btn.PaintToBitmap(Tile, Surface);
        Sheet.Canvas.Draw(ColX, RowY + 12, Tile);
        Btn.BadgeFont := nil;

        // Second row inside each theme: Badge Top, Badge Bottom, Dot Corner, Primary + DropDown + Badge
        ColX := 16;
        Btn.SetBounds(0, 0, 110, 44);
        Btn.Caption := 'Updates';
        Btn.ShowImage := False;
        Btn.DropDownMenu := nil;
        Btn.BadgePosition := mbbpTop;
        Btn.BadgeCaption := 'NEW';
        Btn.BadgeTone := mbtSuccess;
        Btn.BadgeVariant := mbvSoft;
        Btn.PaintToBitmap(Tile, Surface);
        Sheet.Canvas.Draw(ColX, RowY + 58, Tile);

        Inc(ColX, 122);
        Btn.SetBounds(0, 0, 110, 44);
        Btn.Caption := 'Tasks';
        Btn.BadgePosition := mbbpBottom;
        Btn.BadgeCaption := '12';
        Btn.BadgeTone := mbtWarning;
        Btn.BadgeVariant := mbvOutline;
        Btn.PaintToBitmap(Tile, Surface);
        Sheet.Canvas.Draw(ColX, RowY + 58, Tile);

        Inc(ColX, 122);
        Btn.SetBounds(0, 0, 44, 44);
        Btn.Caption := '';
        Btn.ShowImage := True;
        Btn.BadgePosition := mbbpTopRight;
        Btn.BadgeCaption := '';
        Btn.BadgeTone := mbtError;
        Btn.BadgeVariant := mbvSolid;
        Btn.BadgeSize := mbsSmall;
        Btn.PaintToBitmap(Tile, Surface);
        Sheet.Canvas.Draw(ColX, RowY + 58, Tile);

        Inc(ColX, 56);
        Btn.SetBounds(0, 0, 160, 36);
        Btn.Caption := 'Publish';
        Btn.Primary := True;
        Btn.Tone := mbtPrimary;
        Btn.ShowImage := True;
        Btn.DropDownMenu := Menu;
        Btn.ShowDropDownArrow := True;
        Btn.BadgePosition := mbbpRight;
        Btn.BadgeCaption := '2';
        Btn.BadgeTone := mbtAccent;
        Btn.BadgeVariant := mbvSolid;
        Btn.BadgeSize := mbsExtraSmall;
        Btn.PaintToBitmap(Tile, Surface);
        Sheet.Canvas.Draw(ColX, RowY + 62, Tile);
        Btn.Primary := False;
        Btn.Tone := mbtNeutral;
      end;
      Sheet.SaveToFile(OutPath);
    end;
  finally
    Tile.Free;
    Sheet.Free;
    Btn.Free;
    GlyphBmp.Free;
    ThemeMgr.Free;
    Menu.Free;
  end;
end;

var
  Form: TForm;
begin
  Application.Initialize;
  TestPublishedRTTI;
  TestDefaultsAndStreaming;
  Form := TForm.CreateNew(nil);
  try
    Form.SetBounds(0, 0, 400, 300);
    Form.HandleNeeded;
    TestDropDownBehavior(Form);
    TestShowImage(Form);
    TestBadgePositionsAndAppearance(Form);
    TestHiDPIAndPreviewSheet(Form);
  finally
    Form.Free;
  end;
  WriteLn('ModernButtonTest: ALL PASSED');
end.
