program ModernNavDrawerTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Controls, Graphics, TypInfo, Types, ImgList,
  ModernAvatar, ModernNavDrawer;

type
  TAvatarAccess = class(TModernNavAvatar);

  TTestNavDrawer = class(TModernNavDrawer)
  public
    procedure SetDesignMode(Value: Boolean);
    procedure ClickAt(X, Y: Integer);
    {$IFDEF LCLCocoa}
    procedure Render(Target: TBitmap);
    function Scroll(Delta: Integer): Boolean;
    {$ENDIF}
  end;

  TNavObserver = class
    LastIndex: Integer;
    HeaderClicks: Integer;
    FooterClicks: Integer;
    procedure Navigated(Sender: TObject; Index: Integer);
    procedure HeaderClicked(Sender: TObject);
    procedure FooterClicked(Sender: TObject);
  end;

procedure TTestNavDrawer.SetDesignMode(Value: Boolean);
begin
  SetDesigning(Value);
end;

procedure TTestNavDrawer.ClickAt(X, Y: Integer);
begin
  MouseDown(mbLeft, [], X, Y);
  MouseUp(mbLeft, [], X, Y);
end;

{$IFDEF LCLCocoa}
procedure TTestNavDrawer.Render(Target: TBitmap);
begin
  Canvas.Handle := Target.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;
function TTestNavDrawer.Scroll(Delta: Integer): Boolean;
begin
  Result := DoMouseWheel([], Delta, Point(40, 40));
end;

{$ENDIF}

procedure TNavObserver.Navigated(Sender: TObject; Index: Integer);
begin
  LastIndex := Index;
end;

procedure TNavObserver.HeaderClicked(Sender: TObject);
begin
  Inc(HeaderClicks);
end;

procedure TNavObserver.FooterClicked(Sender: TObject);
begin
  Inc(FooterClicks);
end;

procedure Check(Condition: Boolean; const Failure: string);
begin
  if not Condition then
    raise Exception.Create(Failure);
end;

procedure TestBorderAndSpacingStreaming;
var
  Source, Loaded: TModernNavDrawer;
  BinStream, TextStream, ReloadStream: TMemoryStream;
  LfmText: string;
begin
  Source := TModernNavDrawer.Create(nil);
  Loaded := TModernNavDrawer.Create(nil);
  BinStream := TMemoryStream.Create;
  TextStream := TMemoryStream.Create;
  ReloadStream := TMemoryStream.Create;
  try
    Check(Source.ShowBorder, 'ShowBorder defaults to True');
    Check(Source.HeaderSpacing = 4, 'HeaderSpacing defaults to 4');
    Check(Source.FooterSpacing = 4, 'FooterSpacing defaults to 4');
    Check((Source.Padding.Left = 6) and (Source.Padding.Right = 6) and
      (Source.Padding.Top = 4) and (Source.Padding.Bottom = 4), 'Default drawer padding');
    Source.Padding.Left := 12;

    Source.Name := 'DrawerStream';
    Source.ShowBorder := False;
    Source.HeaderSpacing := -10;
    Check(Source.HeaderSpacing = 0, 'HeaderSpacing clamps negative values to 0');
    Source.FooterSpacing := -5;
    Check(Source.FooterSpacing = 0, 'FooterSpacing clamps negative values to 0');
    Source.HeaderSpacing := 14;
    Source.FooterSpacing := 18;
    Source.Header.Visible := True;
    Source.Header.Avatar.Initials := 'JD';
    Source.Header.Avatar.Shape := masRounded;
    Source.Footer.Visible := True;
    Source.Footer.Avatar.Initials := 'FT';
    Source.Footer.Avatar.Presence := mapOnline;

    BinStream.WriteComponent(Source);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
    Check(Pos('ShowBorder = False', LfmText) > 0, 'ShowBorder serializes to LFM');
    Check(Pos('HeaderSpacing = 14', LfmText) > 0, 'HeaderSpacing serializes to LFM');
    Check(Pos('FooterSpacing = 18', LfmText) > 0, 'FooterSpacing serializes to LFM');
    Check(Pos('Header.Avatar.Initials = ''JD''', LfmText) > 0,
      'Header.Avatar streams inline under Header');
    Check(Pos('Footer.Avatar.Initials = ''FT''', LfmText) > 0,
      'Footer.Avatar streams inline under Footer');

    TextStream.Position := 0;
    ObjectTextToBinary(TextStream, ReloadStream);
    ReloadStream.Position := 0;
    ReloadStream.ReadComponent(Loaded);

    Check(not Loaded.ShowBorder, 'ShowBorder deserializes');
    Check(Loaded.Padding.Left = 12, 'Drawer padding deserializes');
    Check(Loaded.HeaderSpacing = 14, 'HeaderSpacing deserializes');
    Check(Loaded.FooterSpacing = 18, 'FooterSpacing deserializes');
    Check((Loaded.Header.Avatar.Initials = 'JD') and (Loaded.Header.Avatar.Shape = masRounded),
      'Header.Avatar properties deserialize');
    Check((Loaded.Footer.Avatar.Initials = 'FT') and (Loaded.Footer.Avatar.Presence = mapOnline),
      'Footer.Avatar properties deserialize');
  finally
    ReloadStream.Free;
    TextStream.Free;
    BinStream.Free;
    Loaded.Free;
    Source.Free;
  end;
end;

procedure TestDesignAvatar;
var
  Drawer: TTestNavDrawer;
  HeaderAvatar, FooterAvatar: TModernNavAvatar;
begin
  Drawer := TTestNavDrawer.Create(nil);
  try
    Drawer.SetDesignMode(True);
    HeaderAvatar := TModernNavAvatar(GetObjectProp(Drawer.Header, 'Avatar'));
    FooterAvatar := TModernNavAvatar(GetObjectProp(Drawer.Footer, 'Avatar'));
    Check((HeaderAvatar <> nil) and (FooterAvatar <> nil),
      'Header.Avatar and Footer.Avatar return avatar instances');
    Check((csDesigning in HeaderAvatar.ComponentState) and (HeaderAvatar.Owner = nil),
      'Header.Avatar is marked designing and remains ownerless for inline streaming');
    Check((csDesigning in FooterAvatar.ComponentState) and (FooterAvatar.Owner = nil),
      'Footer.Avatar is marked designing and remains ownerless for inline streaming');
    Check(TAvatarAccess(HeaderAvatar).GetOwner = Drawer.Header,
      'Header.Avatar GetOwner points to Header');
    Check(TAvatarAccess(FooterAvatar).GetOwner = Drawer.Footer,
      'Footer.Avatar GetOwner points to Footer');

    SetStrProp(HeaderAvatar, 'Initials', 'AB');
    SetStrProp(FooterAvatar, 'Initials', 'CD');
    Check((Drawer.Header.Avatar.Initials = 'AB') and (Drawer.Footer.Avatar.Initials = 'CD'),
      'RTTI edits on Header.Avatar and Footer.Avatar take effect');

    Drawer.SetDesignMode(False);
    Check(not (csDesigning in Drawer.Header.Avatar.ComponentState),
      'Header.Avatar follows host design state when leaving design mode');
    Check(not (csDesigning in Drawer.Footer.Avatar.ComponentState),
      'Footer.Avatar follows host design state when leaving design mode');
  finally
    Drawer.Free;
  end;
end;

procedure TestSpacingLayoutAndHitTest;
var
  Drawer: TTestNavDrawer;
  Observer: TNavObserver;
  I, ActionTopBefore, ActionTopAfter: Integer;
begin
  Drawer := TTestNavDrawer.Create(nil);
  Observer := TNavObserver.Create;
  try
    Drawer.SetBounds(0, 0, 240, 320);
    Drawer.OverflowMode := nomMenu;
    Drawer.OnNavigate := @Observer.Navigated;
    Drawer.OnHeaderClick := @Observer.HeaderClicked;
    Drawer.OnFooterClick := @Observer.FooterClicked;
    for I := 1 to 10 do
      Drawer.Items.Add.Caption := 'Item ' + IntToStr(I);

    // Title = 0..40, Header hidden -> HeaderSpacing should not push items down
    Drawer.HeaderSpacing := 20;
    Observer.LastIndex := -1;
    Drawer.ClickAt(2, 50);
    Check(Observer.LastIndex = -1, 'The left padding is outside the item');
    Drawer.ClickAt(40, 50);
    Check(Observer.LastIndex = 0,
      'HeaderSpacing has no effect when Header is hidden');

    // Enable Header (40..80) and Footer (280..320)
    Drawer.Header.Visible := True;
    Drawer.Header.Title := 'Account';
    Drawer.Footer.Visible := True;
    Drawer.Footer.Title := 'Settings';
    Drawer.HeaderSpacing := 20;
    Drawer.FooterSpacing := 24;

    // 80..100 is the HeaderSpacing gap: clicking at Y=90 should hit nothing
    Observer.LastIndex := -1;
    Observer.HeaderClicks := 0;
    Drawer.ClickAt(40, 90);
    Check((Observer.LastIndex = -1) and (Observer.HeaderClicks = 0),
      'HeaderSpacing creates empty space between Header and Items');

    // Item 0 now starts at Y=100 (100..140)
    Drawer.ClickAt(40, 110);
    Check(Observer.LastIndex = 0,
      'First item starts after Header + HeaderSpacing');

    // Footer starts at Y=280; FooterSpacing=24 leaves 256..280 empty above Footer
    // Clicking inside FooterSpacing gap (Y=268) must not click Footer or items
    Observer.LastIndex := -1;
    Observer.FooterClicks := 0;
    Drawer.ClickAt(40, 268);
    Check((Observer.LastIndex = -1) and (Observer.FooterClicks = 0),
      'FooterSpacing creates empty space between Items and Footer');

    // Clicking inside Footer (Y=295) still activates Footer
    Drawer.ClickAt(40, 295);
    Check(Observer.FooterClicks = 1, 'Footer remains clickable at the bottom');

    // ActionButton + HeaderSpacing: enabling HeaderSpacing pushes ActionButton down
    Drawer.HeaderSpacing := 0;
    Drawer.ActionButton.Visible := True;
    Drawer.ActionButton.Caption := 'Create';
    ActionTopBefore := Drawer.ActionButton.Top;
    Drawer.HeaderSpacing := 16;
    ActionTopAfter := Drawer.ActionButton.Top;
    Check(ActionTopAfter = ActionTopBefore + 16,
      'HeaderSpacing offsets visible ActionButton below Header');
  finally
    Observer.Free;
    Drawer.Free;
  end;
end;

{$IFDEF LCLCocoa}
procedure TestLargeCollapsedImage;
var
  Drawer: TTestNavDrawer;
  Images: TImageList;
  Icon, Bitmap: TBitmap;
begin
  Drawer := TTestNavDrawer.Create(nil);
  Images := TImageList.Create(Drawer);
  Icon := TBitmap.Create;
  Bitmap := TBitmap.Create;
  try
    Drawer.Color := clWhite;
    Drawer.AllowCollapse := False;
    Drawer.Collapsed := True;
    Drawer.SetBounds(0, 0, 64, 220);
    Images.Width := 64;
    Images.Height := 64;
    Icon.SetSize(64, 64);
    Icon.Canvas.Brush.Color := clRed;
    Icon.Canvas.FillRect(0, 0, 64, 64);
    Images.Add(Icon, nil);
    Drawer.Images := Images;
    Drawer.Items.Add.Caption := 'Large image';
    Drawer.Items[0].ImageIndex := 0;
    Drawer.Items.Add.Caption := 'Next';
    Bitmap.SetSize(64, 220);
    Drawer.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[32, 42]) = ColorToRGB(clRed),
      'Oversized image remains visible in the collapsed drawer');
    Drawer.ClickAt(32, 68);
    Check(Drawer.SelectedIndex = 0, 'The taller image row is hit-testable');
  finally
    Bitmap.Free;
    Icon.Free;
    Drawer.Free;
  end;
end;

procedure TestScrollIndicators;
var
  Drawer: TTestNavDrawer;
  Bitmap: TBitmap;
  I: Integer;

  function HasIndicator(Top: Integer): Boolean;
  var
    X, Y: Integer;
  begin
    for Y := Top to Top + 11 do
      for X := 222 to 233 do
        if ColorToRGB(Bitmap.Canvas.Pixels[X, Y]) <> ColorToRGB(clWhite) then Exit(True);
    Result := False;
  end;

begin
  Drawer := TTestNavDrawer.Create(nil);
  Bitmap := TBitmap.Create;
  try
    Drawer.SetBounds(0, 0, 240, 160);
    Drawer.Color := clWhite;
    Drawer.Font.Color := clBlack;
    Drawer.Title := '';
    Drawer.AllowCollapse := False;
    Drawer.ShowBorder := False;
    Drawer.OverflowMode := nomScroll;
    Bitmap.SetSize(240, 160);
    for I := 1 to 12 do Drawer.Items.Add.Caption := 'Destination ' + IntToStr(I);
    Drawer.Render(Bitmap);
    Check(not HasIndicator(4) and HasIndicator(144), 'Top of the list shows only the lower indicator');
    Check(Drawer.Scroll(-120), 'An overflowing list can scroll down');
    Drawer.Render(Bitmap);
    Check(HasIndicator(4) and HasIndicator(144), 'Both indicators show between the limits');
    Check(Drawer.Scroll(-120 * 20), 'Wheel moves to the bottom of the list');
    Drawer.Render(Bitmap);
    Check(HasIndicator(4) and not HasIndicator(144), 'Bottom of the list shows only the upper indicator');
    Drawer.Items.Clear;
    Drawer.Items.Add.Caption := 'Only destination';
    Drawer.Render(Bitmap);
    Check(not HasIndicator(4) and not HasIndicator(144), 'A list that fits shows no indicators');
  finally
    Bitmap.Free;
    Drawer.Free;
  end;
end;

procedure TestShowBorderPaint;
var
  Drawer: TTestNavDrawer;
  Bitmap: TBitmap;
  EdgeWithBorder, EdgeWithoutBorder: TColor;
begin
  Drawer := TTestNavDrawer.Create(nil);
  Bitmap := TBitmap.Create;
  try
    Drawer.SetBounds(0, 0, 240, 160);
    Drawer.Color := clWhite;
    Bitmap.SetSize(240, 160);

    Drawer.ShowBorder := True;
    Drawer.Render(Bitmap);
    EdgeWithBorder := ColorToRGB(Bitmap.Canvas.Pixels[239, 80]);
    Check(EdgeWithBorder <> ColorToRGB(clWhite),
      'ShowBorder = True paints the right-edge border');

    Drawer.ShowBorder := False;
    Drawer.Render(Bitmap);
    EdgeWithoutBorder := ColorToRGB(Bitmap.Canvas.Pixels[239, 80]);
    Check(EdgeWithoutBorder = ColorToRGB(clWhite),
      'ShowBorder = False omits the right-edge border');
  finally
    Bitmap.Free;
    Drawer.Free;
  end;
end;
{$ENDIF}

begin
  Application.Initialize;
  try
    RegisterClass(TModernNavDrawer);
    TestBorderAndSpacingStreaming;
    TestDesignAvatar;
    TestSpacingLayoutAndHitTest;
    {$IFDEF LCLCocoa}
    TestShowBorderPaint;
    TestScrollIndicators;
    TestLargeCollapsedImage;
    {$ENDIF}
    WriteLn('ModernNavDrawer tests passed.');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
