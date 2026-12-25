program ModernScrollBoxTest;

{$mode objfpc}{$H+}
{$IFDEF LCLCocoa}{$modeswitch objectivec1}{$ENDIF}

uses
  Interfaces, Forms, Controls, ExtCtrls, Classes, SysUtils, Graphics,
  Types, LCLType, TypInfo,
  ModernScrollBox, ModernScrollBar, ModernThemeManager
  {$IFDEF LCLCocoa}, CocoaAll{$ENDIF};

type
  TDesignPanel = class(TPanel);

  TTestScrollBox = class(TModernScrollBox)
  public
    function Wheel(Delta: Integer): Boolean;
    function HorizontalWheel(Delta: Integer): Boolean;
    procedure PaintBackgroundTo(DC: HDC);
  end;

  TInvalidationPanel = class(TPanel)
  public
    Invalidations: Integer;
    procedure Invalidate; override;
  end;

function TTestScrollBox.Wheel(Delta: Integer): Boolean;
begin
  Result := DoMouseWheel([], Delta, Point(0, 0));
end;

function TTestScrollBox.HorizontalWheel(Delta: Integer): Boolean;
begin
  Result := DoMouseWheelHorz([], Delta, Point(0, 0));
end;

procedure TTestScrollBox.PaintBackgroundTo(DC: HDC);
begin
  PaintWindow(DC);
end;

procedure TInvalidationPanel.Invalidate;
begin
  Inc(Invalidations);
  inherited Invalidate;
end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then raise Exception.Create(Description);
end;

procedure CheckBarStreaming;
var
  ScrollBox, Loaded: TModernScrollBox;
  Stream: TMemoryStream;
begin
  ScrollBox := TModernScrollBox.Create(nil);
  Loaded := nil;
  Stream := TMemoryStream.Create;
  try
    RegisterClass(TModernScrollBox);
    Check(GetPropInfo(TModernScrollBox, 'HorzScrollBar') <> nil,
      'HorzScrollBar remains published');
    Check(GetPropInfo(TModernScrollBox, 'VertScrollBar') <> nil,
      'VertScrollBar remains published');
    Check(GetPropInfo(TModernScrollBox, 'HorizontalScrollBar') = nil,
      'Redundant horizontal scroll bar property is not published');
    Check(GetPropInfo(TModernScrollBox, 'VerticalScrollBar') = nil,
      'Redundant vertical scroll bar property is not published');
    ScrollBox.HorzScrollBar.Increment := 7;
    Check(GetPropInfo(TModernScrollBox, 'BorderStyle') = nil, 'Native border is not published');
    ScrollBox.Border.Color := clBlack;
    ScrollBox.Border.Style := psDash;
    ScrollBox.Border.Width := 4;
    ScrollBox.ShowBorder := False;
    ScrollBox.RoundedCorners := False;
    ScrollBox.CornerRadius := 9;
    Stream.WriteComponent(ScrollBox);
    Stream.Position := 0;
    Loaded := TModernScrollBox(Stream.ReadComponent(nil));
    Check(Loaded.HorzScrollBar.Increment = 7,
      'Scroll bar settings stream');
    Check((Loaded.Border.Color = clBlack) and (Loaded.Border.Style = psDash) and
      (Loaded.Border.Width = 4) and not Loaded.ShowBorder and
      not Loaded.RoundedCorners and (Loaded.CornerRadius = 9),
      'Scroll box border appearance streams');
  finally
    Loaded.Free;
    Stream.Free;
    ScrollBox.Free;
  end;
end;

procedure CheckContentStreaming;
var
  Form, Loaded: TForm;
  Box, LoadedBox: TModernScrollBox;
  Child, LoadedChild: TPanel;
  Stream: TMemoryStream;
begin
  RegisterClass(TForm);
  RegisterClass(TPanel);
  Form := TForm.CreateNew(nil);
  Loaded := nil;
  Stream := TMemoryStream.Create;
  try
    Form.Name := 'TestForm';
    Box := TModernScrollBox.Create(Form);
    Box.Name := 'TestBox';
    Box.Parent := Form;
    Box.ChildSizing.TopBottomSpacing := 12;
    Child := TPanel.Create(Form);
    Child.Name := 'TestChild';
    Child.Parent := Box;
    Child.AnchorSideTop.Control := Box.Content;
    Child.AnchorSideLeft.Control := Box.Content;
    Stream.WriteComponent(Form);
    Stream.Position := 0;
    Loaded := TForm(Stream.ReadComponent(nil));
    LoadedBox := TModernScrollBox(Loaded.FindComponent('TestBox'));
    LoadedChild := TPanel(Loaded.FindComponent('TestChild'));
    Check((LoadedBox <> nil) and (LoadedChild <> nil),
      'Stream retains the scrollbox and its child');
    Check((LoadedChild.Parent = LoadedBox.Content) and
      (LoadedChild.AnchorSideTop.Control = LoadedBox.Content) and
      (LoadedChild.AnchorSideLeft.Control = LoadedBox.Content),
      'Stream restores viewport parent anchors');
    Check(LoadedBox.ChildSizing.TopBottomSpacing = 12,
      'Stream restores viewport child sizing');
  finally
    Stream.Free;
    Loaded.Free;
    Form.Free;
  end;
end;

procedure CheckDesignerAnchors;
var
  DesignRoot, RuntimeRoot, ReopenedRoot: TPanel;
  Box: TModernScrollBox;
  Child: TPanel;
  Stream: TMemoryStream;
begin
  RegisterClass(TPanel);
  RegisterClass(TModernScrollBox);
  DesignRoot := TPanel.Create(nil);
  RuntimeRoot := nil;
  ReopenedRoot := nil;
  Stream := TMemoryStream.Create;
  try
    TDesignPanel(DesignRoot).SetDesigning(True);
    DesignRoot.Name := 'DesignRoot';
    Box := TModernScrollBox.Create(DesignRoot);
    Box.Name := 'DesignBox';
    Box.Parent := DesignRoot;
    Box.ChildSizing.TopBottomSpacing := 12;
    Child := TPanel.Create(DesignRoot);
    Child.Name := 'DesignChild';
    Child.Parent := Box;
    Child.AnchorSideLeft.Control := Box;
    Child.AnchorSideTop.Control := Box;
    Child.AnchorSideRight.Control := Box;
    Child.AnchorSideRight.Side := asrBottom;
    Child.Anchors := [akLeft, akTop, akRight];
    Check((Child.Parent = Box) and (Box.ControlCount = 1),
      'Designer sees the control as a direct child of the scrollbox');
    Check(Child.AnchorSideRight.Control = Box,
      'Designer can anchor the child to the scrollbox');
    Stream.WriteComponent(DesignRoot);
    Stream.Position := 0;
    RuntimeRoot := TPanel(Stream.ReadComponent(nil));
    Box := TModernScrollBox(RuntimeRoot.FindComponent('DesignBox'));
    Child := TPanel(RuntimeRoot.FindComponent('DesignChild'));
    Check((Child.Parent = Box.Content) and
      (Child.AnchorSideLeft.Control = Box.Content) and
      (Child.AnchorSideTop.Control = Box.Content) and
      (Child.AnchorSideRight.Control = Box.Content),
      'Designer stream restores runtime clipping and parent anchors');
    Check(Box.ChildSizing.TopBottomSpacing = 12,
      'Designer stream preserves ChildSizing');
    Stream.Clear;
    Stream.WriteComponent(RuntimeRoot);
    Stream.Position := 0;
    ReopenedRoot := TPanel.Create(nil);
    TDesignPanel(ReopenedRoot).SetDesigning(True);
    Stream.ReadComponent(ReopenedRoot);
    Box := TModernScrollBox(ReopenedRoot.FindComponent('DesignBox'));
    Child := TPanel(ReopenedRoot.FindComponent('DesignChild'));
    Check((Child.Parent = Box) and
      (Child.AnchorSideLeft.Control = Box) and
      (Child.AnchorSideTop.Control = Box) and
      (Child.AnchorSideRight.Control = Box),
      'Designer reopens legacy viewport anchors as direct parent anchors');
  finally
    ReopenedRoot.Free;
    Stream.Free;
    RuntimeRoot.Free;
    DesignRoot.Free;
  end;
end;

procedure CheckViewportBounds;
var
  Form: TForm;
  Box: TModernScrollBox;
  Content: TPanel;
begin
  Form := TForm.CreateNew(nil);
  try
    Box := TModernScrollBox.Create(Form);
    Box.Parent := Form;
    Box.SetBounds(0, 0, 180, 120);
    Content := TPanel.Create(Form);
    Content.Parent := Box;
    Content.SetBounds(0, 0, 300, 300);
    Form.Show;
    Application.ProcessMessages;
    Check((Content.Parent = Box.Content) and (Box.Content.Left > 0) and
      (Box.Content.Top > 0) and
      (Box.Content.Left + Box.Content.Width < Box.Width) and
      (Box.Content.Top + Box.Content.Height < Box.Height),
      'Native viewport stays inside the rounded frame');
    Check((Box.VertScrollBar.Page = Box.Content.ClientHeight) and
      (Box.HorzScrollBar.Page = Box.Content.ClientWidth),
      'Scroll pages match the viewport');
    Check(Box.ControlAtPos(Point(Box.Content.Left + Box.Content.Width - 1,
      Box.Content.Top + Box.Content.Height - 1), True, True) = Box.Content,
      'Outer hit test includes the viewport right and bottom edges');
    Box.VertScrollBar.Position := 40;
    Box.HorzScrollBar.Position := 40;
    Application.ProcessMessages;
    Check((Content.Left = -40) and (Content.Top = -40) and
      (Box.Content.Left > 0) and (Box.Content.Top > 0),
      'Scrolling moves children inside the fixed viewport');
    Box.ShowBorder := False;
    Box.RoundedCorners := False;
    Application.ProcessMessages;
    Check((Box.Content.Left = 0) and (Box.Content.Top = 0),
      'Borderless square viewport uses the available origin');
    Check((Box.VertScrollBar.Position = 40) and
      (Box.HorzScrollBar.Position = 40) and
      (Content.Left = -40) and (Content.Top = -40),
      'Changing the frame preserves both scroll positions');
  finally
    Form.Free;
  end;
end;

procedure CheckLegacyAnchors;
var
  Text: TStringStream;
  Binary: TMemoryStream;
  Form: TForm;
  Box: TModernScrollBox;
  Child: TPanel;
begin
  Text := TStringStream.Create(
    'object OldForm: TForm' + LineEnding +
    '  object OldBox: TModernScrollBox' + LineEnding +
    '    object OldChild: TPanel' + LineEnding +
    '      AnchorSideLeft.Control = OldBox' + LineEnding +
    '      AnchorSideTop.Control = OldBox' + LineEnding +
    '    end' + LineEnding +
    '  end' + LineEnding +
    'end' + LineEnding);
  Binary := TMemoryStream.Create;
  Form := nil;
  try
    ObjectTextToBinary(Text, Binary);
    Binary.Position := 0;
    Form := TForm(Binary.ReadComponent(nil));
    Box := TModernScrollBox(Form.FindComponent('OldBox'));
    Child := TPanel(Form.FindComponent('OldChild'));
    Check((Box <> nil) and (Child <> nil) and
      (Child.Parent = Box.Content) and
      (Child.AnchorSideLeft.Control = Box.Content) and
      (Child.AnchorSideTop.Control = Box.Content),
      'Legacy parent anchors migrate to the viewport');
  finally
    Form.Free;
    Binary.Free;
    Text.Free;
  end;
end;

{$IFDEF LCLCocoa}
procedure CheckNativeBorder;
var
  Form: TForm;
  Box: TModernScrollBox;
  Child: TPanel;
  View: NSView;
  Image: NSBitmapImageRep;
  C: NSColor;

  procedure CheckBlue(X, Y: Integer; const Edge: string);
  begin
    C := Image.colorAtX_y(X, Y).colorUsingColorSpaceName(
      NSCalibratedRGBColorSpace);
    Check((C <> nil) and (C.blueComponent > 0.7) and
      (C.redComponent < 0.3), Edge + ' border remains visible');
  end;

begin
  Form := TForm.CreateNew(nil);
  try
    Box := TModernScrollBox.Create(Form);
    Box.Parent := Form;
    Box.SetBounds(20, 20, 180, 120);
    Box.RoundedCorners := False;
    Box.Border.Color := clBlue;
    Child := TPanel.Create(Form);
    Child.Parent := Box;
    Child.Color := clRed;
    Child.ParentBackground := False;
    Child.SetBounds(0, 0, 300, 300);
    Form.Show;
    Box.VertScrollBar.Position := 40;
    Box.HorzScrollBar.Position := 40;
    Application.ProcessMessages;
    View := NSView(Box.Handle);
    Image := View.bitmapImageRepForCachingDisplayInRect(View.bounds);
    Check(Image <> nil, 'Native scrollbox snapshot is available');
    View.cacheDisplayInRect_toBitmapImageRep(View.bounds, Image);
    CheckBlue(Image.pixelsWide div 2, 0, 'Top');
    CheckBlue(Image.pixelsWide div 2, Image.pixelsHigh - 1, 'Bottom');
    CheckBlue(0, Image.pixelsHigh div 2, 'Left');
    CheckBlue(Image.pixelsWide - 1, Image.pixelsHigh div 2, 'Right');
    C := Image.colorAtX_y(Image.pixelsWide div 2,
      Image.pixelsHigh div 2).colorUsingColorSpaceName(
      NSCalibratedRGBColorSpace);
    Check((C <> nil) and (C.redComponent > 0.7) and
      (C.blueComponent < 0.3), 'Scrolled child is visible inside the border');
    Box.RoundedCorners := True;
    Application.ProcessMessages;
    Image := View.bitmapImageRepForCachingDisplayInRect(View.bounds);
    Check(Image <> nil, 'Rounded scrollbox snapshot is available');
    View.cacheDisplayInRect_toBitmapImageRep(View.bounds, Image);
    CheckBlue(Image.pixelsWide div 2, 0, 'Rounded top');
    C := Image.colorAtX_y(0, 0).colorUsingColorSpaceName(
      NSCalibratedRGBColorSpace);
    Check((C <> nil) and ((C.redComponent < 0.7) or
      (C.greenComponent > 0.3)), 'Child does not cover the rounded corner');
  finally
    Form.Free;
  end;
end;
{$ENDIF}

procedure CheckAnchoredScroll;
var
  Form: TForm;
  Box: TTestScrollBox;
  First, Second: TPanel;
  Bar, HorizontalBar: TModernScrollBar;
  I, FirstTop, SecondTop, FirstLeft, FirstWidth, FirstScreenTop,
    FirstScreenLeft: Integer;
  P: TPoint;
begin
  Form := TForm.CreateNew(nil);
  try
    Box := TTestScrollBox.Create(Form);
    Box.Parent := Form;
    Box.SetBounds(0, 0, 180, 120);
    First := TPanel.Create(Form);
    First.Parent := Box;
    First.SetBounds(10, 10, 300, 90);
    First.AnchorSideTop.Control := Box.Content;
    First.AnchorSideLeft.Control := Box.Content;
    First.AnchorSideRight.Control := Box.Content;
    First.AnchorSideRight.Side := asrBottom;
    First.Anchors := [akTop, akLeft, akRight];
    First.BorderSpacing.Top := 10;
    First.BorderSpacing.Left := 10;
    Second := TPanel.Create(Form);
    Second.Parent := Box;
    Second.SetBounds(10, 110, 300, 180);
    Second.AnchorSideTop.Control := First;
    Second.AnchorSideTop.Side := asrBottom;
    Second.AnchorSideLeft.Control := Box.Content;
    Second.BorderSpacing.Top := 10;
    Second.BorderSpacing.Left := 10;
    Form.Show;
    Application.ProcessMessages;
    Bar := nil;
    HorizontalBar := nil;
    for I := 0 to Form.ControlCount - 1 do
      if (Form.Controls[I] is TModernScrollBar) and
        (Form.Controls[I].Owner = Box) then
        if TModernScrollBar(Form.Controls[I]).Kind = sbVertical then
          Bar := TModernScrollBar(Form.Controls[I])
        else
          HorizontalBar := TModernScrollBar(Form.Controls[I]);
    Check((Bar <> nil) and Bar.Visible and (HorizontalBar <> nil) and
      HorizontalBar.Visible, 'Both visual bars are visible');
    FirstTop := First.Top;
    SecondTop := Second.Top;
    FirstLeft := First.Left;
    FirstWidth := First.Width;
    FirstScreenTop := First.ClientOrigin.Y;
    FirstScreenLeft := First.ClientOrigin.X;
    Bar.Position := 40;
    HorizontalBar.Position := 40;
    Application.ProcessMessages;
    Check(Box.VertScrollBar.Position = 40, 'Bar position stays at 40');
    Check(First.Top = FirstTop - 40,
      Format('Anchored first child moved: %d -> %d', [FirstTop, First.Top]));
    Check(Second.Top = SecondTop - 40,
      Format('Anchored second child moved: %d -> %d', [SecondTop, Second.Top]));
    Check(First.ClientOrigin.Y = FirstScreenTop - 40,
      'Native child window moved on screen');
    Check((First.Left = FirstLeft - 40) and
      (Second.Left = FirstLeft - 40) and
      (First.ClientOrigin.X = FirstScreenLeft - 40) and
      (First.Width = FirstWidth),
      'Horizontal scroll moves anchored children and native windows');
    P := First.ClientToParent(Point(0, 0), Box.Content);
    Check((P.X = First.Left) and (P.Y = First.Top),
      'ClientToParent uses the physical child position');
    P := Box.ScreenToClient(Box.ClientOrigin);
    Check((P.X = 0) and (P.Y = 0) and
      (Box.ClientToScreen(Point(0, 0)) = Box.ClientOrigin),
      'Scrollbox client/screen conversion uses the viewport origin');
    Check(Box.Content.ControlAtPos(Point(10, 10), True, True) = First,
      'Hit testing uses the visible child position');
    Box.Content.Realign;
    Application.ProcessMessages;
    Check((First.Top = FirstTop - 40) and (Second.Top = SecondTop - 40) and
      (First.Left = FirstLeft - 40),
      'Realigning preserves scroll position of anchored children');
    Bar.Position := 65;
    HorizontalBar.Position := 65;
    Application.ProcessMessages;
    Check((First.Top = FirstTop - 65) and (Second.Top = SecondTop - 65) and
      (First.Left = FirstLeft - 65) and (First.Width = FirstWidth),
      'Repeated scrolling preserves anchors');
    Box.SetBounds(0, 0, 190, 130);
    Application.ProcessMessages;
    Check((First.Top = FirstTop - 65) and (Second.Top = SecondTop - 65) and
      (First.Left = FirstLeft - 65), 'Resize preserves scrolled anchors');
    Bar.Position := 0;
    HorizontalBar.Position := 0;
    Application.ProcessMessages;
    Check((First.Top = FirstTop) and (Second.Top = SecondTop) and
      (First.Left = FirstLeft), 'Returning to zero restores anchored bounds');
    Check(Box.Wheel(-120) and Box.HorizontalWheel(-120),
      'Mouse wheel scrolls both axes with anchored children');
    Application.ProcessMessages;
    Check((First.Top = FirstTop - Box.VertScrollBar.Position) and
      (First.Left = FirstLeft - Box.HorzScrollBar.Position),
      'Anchored children follow both mouse wheel axes');
    Bar.Position := 0;
    HorizontalBar.Position := 0;
    Box.ScrollInView(Second);
    Application.ProcessMessages;
    Check((Box.VertScrollBar.Position = SecondTop) and (Second.Top = 0),
      'ScrollInView reveals an oversized anchored child');
  finally
    Form.Free;
  end;
end;

procedure CheckAlignedScroll;
var
  Form: TForm;
  Box: TTestScrollBox;
  Header, Content: TPanel;
  OriginalTop, OriginalWidth: Integer;
begin
  Form := TForm.CreateNew(nil);
  try
    Box := TTestScrollBox.Create(Form);
    Box.Parent := Form;
    Box.SetBounds(0, 0, 180, 120);
    Header := TPanel.Create(Form);
    Header.Parent := Box;
    Header.Height := 40;
    Header.Align := alTop;
    Content := TPanel.Create(Form);
    Content.Parent := Box;
    Content.SetBounds(0, 50, 300, 300);
    Form.Show;
    Application.ProcessMessages;
    OriginalTop := Header.Top;
    OriginalWidth := Header.Width;
    Box.VertScrollBar.Position := 40;
    Application.ProcessMessages;
    Check((Header.Top = OriginalTop - 40) and
      (Header.Width = OriginalWidth), 'Aligned child scrolls without resizing');
    Box.Content.Realign;
    Application.ProcessMessages;
    Check(Header.Top = OriginalTop - 40,
      'Realigning preserves the aligned child scroll position');
    Box.VertScrollBar.Position := 0;
    Application.ProcessMessages;
    Check(Header.Top = OriginalTop, 'Aligned child returns to its origin');
    Content.Visible := False;
    Box.ChildSizing.LeftRightSpacing := 16;
    Box.SetBounds(0, 0, 160, 120);
    Application.ProcessMessages;
    Check(Box.HorzScrollBar.Range <= Box.Content.ClientWidth,
      Format('A top-aligned child does not create horizontal overflow ' +
        'after resizing (%d/%d)', [Box.HorzScrollBar.Range,
        Box.Content.ClientWidth]));
  finally
    Form.Free;
  end;
end;

procedure CheckTrailingChildSpacing;
var
  Form: TForm;
  Box: TTestScrollBox;
  First, Last, Hidden: TPanel;

  procedure CheckEndSpacing(ExpectedRight, ExpectedBottom: Integer);
  begin
    Box.HorzScrollBar.Position := High(Integer);
    Box.VertScrollBar.Position := High(Integer);
    Application.ProcessMessages;
    Check(Box.Content.ClientWidth - (Last.Left + Last.Width) = ExpectedRight,
      Format('Right spacing at end: expected %d, got %d',
        [ExpectedRight, Box.Content.ClientWidth - (Last.Left + Last.Width)]));
    Check(Box.Content.ClientHeight - (Last.Top + Last.Height) = ExpectedBottom,
      Format('Bottom spacing at end: expected %d, got %d',
        [ExpectedBottom, Box.Content.ClientHeight - (Last.Top + Last.Height)]));
    Box.Content.Realign;
    Application.ProcessMessages;
    Check((Box.Content.ClientWidth - (Last.Left + Last.Width) = ExpectedRight) and
      (Box.Content.ClientHeight - (Last.Top + Last.Height) = ExpectedBottom),
      'Realigning preserves the trailing spaces');
  end;

begin
  Form := TForm.CreateNew(nil);
  try
    Box := TTestScrollBox.Create(Form);
    Box.Parent := Form;
    Box.SetBounds(0, 0, 180, 120);
    Box.ChildSizing.LeftRightSpacing := 16;
    Box.ChildSizing.TopBottomSpacing := 16;
    First := TPanel.Create(Form);
    First.Parent := Box;
    First.SetBounds(8, 8, 200, 60);
    Last := TPanel.Create(Form);
    Last.Parent := Box;
    Last.SetBounds(10, 100, 300, 200);
    Last.BorderSpacing.Around := 2;
    Last.BorderSpacing.Right := 3;
    Last.BorderSpacing.Bottom := 4;
    Hidden := TPanel.Create(Form);
    Hidden.Parent := Box;
    Hidden.SetBounds(500, 500, 100, 100);
    Hidden.Visible := False;
    Form.Show;
    Application.ProcessMessages;
    CheckEndSpacing(16, 16);
    Last.BorderSpacing.Right := 22;
    Last.BorderSpacing.Bottom := 25;
    Application.ProcessMessages;
    CheckEndSpacing(24, 27);
    Box.ChildSizing.LeftRightSpacing := 28;
    Box.ChildSizing.TopBottomSpacing := 32;
    Application.ProcessMessages;
    CheckEndSpacing(28, 32);
    Box.ChildSizing.LeftRightSpacing := 8;
    Box.ChildSizing.TopBottomSpacing := 8;
    Application.ProcessMessages;
    Check((Box.Content.ClientWidth - (Last.Left + Last.Width) = 24) and
      (Box.Content.ClientHeight - (Last.Top + Last.Height) = 27),
      Format('Reducing spacing clamps the scrolled content to the new end ' +
        '(right %d, bottom %d, positions %d/%d, ranges %d/%d, sizes %d/%d)',
        [Box.Content.ClientWidth - (Last.Left + Last.Width),
        Box.Content.ClientHeight - (Last.Top + Last.Height),
        Box.HorzScrollBar.Position, Box.VertScrollBar.Position,
        Box.HorzScrollBar.Range, Box.VertScrollBar.Range,
        Box.Content.ClientWidth, Box.Content.ClientHeight]));
    Last.Visible := False;
    First.Visible := False;
    Application.ProcessMessages;
    Check((Box.HorzScrollBar.Range = 0) and (Box.VertScrollBar.Range = 0),
      'Hidden children do not contribute spacing to automatic ranges');
    First.Visible := True;
    First.SetBounds(8, 8, 30, 30);
    Application.ProcessMessages;
    Check((Box.HorzScrollBar.Range <= Box.Content.ClientWidth) and
      (Box.VertScrollBar.Range <= Box.Content.ClientHeight),
      'Content that fits does not require scrolling');
    Box.AutoScroll := False;
    Box.HorzScrollBar.Range := 500;
    Box.VertScrollBar.Range := 600;
    Box.ChildSizing.LeftRightSpacing := 40;
    Box.ChildSizing.TopBottomSpacing := 40;
    Application.ProcessMessages;
    Check((Box.HorzScrollBar.Range = 500) and
      (Box.VertScrollBar.Range = 600),
      'Child spacing does not alter manual ranges');
  finally
    Form.Free;
  end;
end;

procedure CheckAnchoredTrailingSpacing;
var
  Form: TForm;
  Box: TTestScrollBox;
  First, Last, Wide, Inner: TPanel;

  procedure CheckFits(const Stage: String);
  begin
    Check(Box.HorzScrollBar.Range <= Box.Content.ClientWidth,
      Format('%s: right-anchored content fits without horizontal scrolling ' +
        '(range %d, viewport %d, window %d, outer %d, bounds %d+%d)',
        [Stage, Box.HorzScrollBar.Range, Box.Content.ClientWidth, Box.Content.Width,
        Box.ClientWidth, Last.Left, Last.Width]));
    Check(Box.Content.ClientWidth - (Last.Left + Last.Width) = 16,
      'Right-anchored content fits with its trailing spacing');
  end;

begin
  Form := TForm.CreateNew(nil);
  try
    Box := TTestScrollBox.Create(Form);
    Box.Parent := Form;
    Box.SetBounds(0, 0, 220, 130);
    Box.ChildSizing.LeftRightSpacing := 16;
    Box.ChildSizing.TopBottomSpacing := 16;
    First := TPanel.Create(Form);
    First.Parent := Box;
    First.SetBounds(16, 16, 120, 80);
    First.AnchorSideTop.Control := Box.Content;
    First.AnchorSideLeft.Control := Box.Content;
    First.AnchorSideRight.Control := Box.Content;
    First.AnchorSideRight.Side := asrBottom;
    First.Anchors := [akTop, akLeft, akRight];
    Last := TPanel.Create(Form);
    Last.Parent := Box;
    Last.SetBounds(16, 112, 120, 180);
    Last.AnchorSideTop.Control := First;
    Last.AnchorSideTop.Side := asrBottom;
    Last.AnchorSideLeft.Control := Box.Content;
    Last.AnchorSideRight.Control := Box.Content;
    Last.AnchorSideRight.Side := asrBottom;
    Last.Anchors := [akTop, akLeft, akRight];
    Form.Show;
    Application.ProcessMessages;
    CheckFits('Shown');
    Box.VertScrollBar.Position := High(Integer);
    Application.ProcessMessages;
    Check(Box.Content.ClientHeight - (Last.Top + Last.Height) = 16,
      'Sibling-anchored content preserves bottom spacing at the end');
    Box.Content.Realign;
    Application.ProcessMessages;
    Check(Box.Content.ClientHeight - (Last.Top + Last.Height) = 16,
      'Realigning anchored content preserves bottom spacing');
    CheckFits('Realigned');
    Box.SetBounds(0, 0, 180, 130);
    Application.ProcessMessages;
    CheckFits('Shrunk');
    Box.SetBounds(0, 0, 350, 130);
    Application.ProcessMessages;
    CheckFits('Enlarged');

    Wide := TPanel.Create(Form);
    Wide.Parent := Box;
    Wide.SetBounds(16, 16, 400, 40);
    Application.ProcessMessages;
    Check(Box.HorzScrollBar.Range > Box.Content.ClientWidth,
      'A wide independent child still creates horizontal overflow');
    Box.HorzScrollBar.Position := High(Integer);
    Application.ProcessMessages;
    Check(Box.Content.ClientWidth - (Wide.Left + Wide.Width) = 16,
      'A wide child retains its right spacing at the scroll limit');
    Check(Box.Content.ClientWidth - (Last.Left + Last.Width) = 16,
      'Stretched child follows the wider logical scroll area');
    Wide.Visible := False;
    Application.ProcessMessages;
    Check(Box.HorzScrollBar.Position = 0,
      'Hiding the wide child resets the horizontal position');
    CheckFits('Wide hidden');

    Last.Constraints.MinWidth := 400;
    Application.ProcessMessages;
    Check(Box.HorzScrollBar.Range > Box.Content.ClientWidth,
      'A stretched child with a minimum width can overflow');
    Box.HorzScrollBar.Position := High(Integer);
    Application.ProcessMessages;
    Check(Box.Content.ClientWidth - (Last.Left + Last.Width) = 16,
      'A minimum-width child remains reachable with trailing spacing');
    Last.Constraints.MinWidth := 0;
    Application.ProcessMessages;
    CheckFits('Constraint removed');

    Inner := TPanel.Create(Form);
    Inner.Parent := Last;
    Inner.SetBounds(8, 8, 120, 40);
    Last.AutoSize := True;
    Application.ProcessMessages;
    CheckFits('Auto-sized');
  finally
    Form.Free;
  end;
end;

var
  Form: TForm;
  ScrollBox: TTestScrollBox;
  Content: TInvalidationPanel;
  ThemeManager: TModernThemeManager;
  Bitmap: TBitmap;
  OverflowClientWidth, OverflowClientHeight: Integer;
  InitialInvalidations: Integer;
begin
  try
    Application.Initialize;
    CheckBarStreaming;
    CheckDesignerAnchors;
    if ParamStr(1) = '--streaming-only' then
    begin
      WriteLn('PASS: TModernScrollBox streaming and designer anchors');
      Exit;
    end;
    CheckContentStreaming;
    CheckLegacyAnchors;
    CheckViewportBounds;
    {$IFDEF LCLCocoa}CheckNativeBorder;{$ENDIF}
    CheckAnchoredScroll;
    CheckAlignedScroll;
    CheckAnchoredTrailingSpacing;
    CheckTrailingChildSpacing;
    Form := TForm.CreateNew(nil);
    ThemeManager := TModernThemeManager.Create(nil);
    try
      ScrollBox := TTestScrollBox.Create(nil);
      ScrollBox.Parent := Form;
      ScrollBox.SetBounds(0, 0, 180, 120);
      ScrollBox.ThemeManager := ThemeManager;
      Content := TInvalidationPanel.Create(Form);
      Content.Parent := ScrollBox;
      Content.SetBounds(0, 0, 420, 320);
      Form.Show;
      Application.ProcessMessages;

      Check(ScrollBox.HorzScrollBar.Range > ScrollBox.Content.ClientWidth,
        'Horizontal overflow is measured');
      Check(ScrollBox.VertScrollBar.Range > ScrollBox.Content.ClientHeight,
        'Vertical overflow is measured');
      Check(not ScrollBox.HorzScrollBar.IsScrollBarVisible and
        not ScrollBox.VertScrollBar.IsScrollBarVisible,
        'Native bars are hidden');
      OverflowClientWidth := ScrollBox.Content.ClientWidth;
      OverflowClientHeight := ScrollBox.Content.ClientHeight;
      ScrollBox.HorzScrollBar.Position := High(Integer);
      ScrollBox.VertScrollBar.Position := High(Integer);
      Application.ProcessMessages;
      Check((Content.Left < 0) and (Content.Top < 0),
        'Scroll positions move the child content');
      Check((ScrollBox.HorzScrollBar.Position > 0) and
        (ScrollBox.VertScrollBar.Position > 0),
        Format('Both axes can scroll (horizontal %d/%d, vertical %d/%d)',
          [ScrollBox.HorzScrollBar.Position, ScrollBox.HorzScrollBar.Range,
          ScrollBox.VertScrollBar.Position, ScrollBox.VertScrollBar.Range]));
      Bitmap := TBitmap.Create;
      try
        Bitmap.SetSize(ScrollBox.HorzScrollBar.Range,
          ScrollBox.VertScrollBar.Range);
        ScrollBox.PaintBackgroundTo(Bitmap.Canvas.Handle);
        Check(Bitmap.Canvas.Pixels[10, 10] =
          ScrollBox.EffectiveBackgroundColor,
          'The themed background paints the initial scroll area');
        Check(Bitmap.Canvas.Pixels[10, ScrollBox.VertScrollBar.Range - 10] =
          ScrollBox.EffectiveBackgroundColor,
          'The themed background paints the initially hidden scroll area');
      finally
        Bitmap.Free;
      end;
      Check((ScrollBox.VertScrollBar.Range > 0) and
        (ScrollBox.HorzScrollBar.Range > 0) and
        (ScrollBox.Content.ClientWidth = OverflowClientWidth) and
        (ScrollBox.Content.ClientHeight = OverflowClientHeight),
        Format('Scroll ranges remain stable and reserve the viewport edge ' +
          '(horizontal %d, vertical %d, client %d x %d/%d x %d)',
          [ScrollBox.HorzScrollBar.Range, ScrollBox.VertScrollBar.Range,
          ScrollBox.Content.ClientWidth, ScrollBox.Content.ClientHeight,
          OverflowClientWidth, OverflowClientHeight]));

      ScrollBox.Enabled := False;
      ScrollBox.Enabled := True;

      ScrollBox.HorzScrollBar.Position := 0;
      ScrollBox.VertScrollBar.Position := 0;
      Check(ScrollBox.Wheel(-120),
        'Vertical mouse wheel is handled by the scrollbox');
      Check(ScrollBox.VertScrollBar.Position > 0,
        'Vertical mouse wheel scrolls the content');
      Check(ScrollBox.HorizontalWheel(-120),
        'Horizontal mouse wheel is handled by the scrollbox');
      Check(ScrollBox.HorzScrollBar.Position > 0,
        'Horizontal mouse wheel scrolls the content');
      InitialInvalidations := Content.Invalidations;
      ScrollBox.VertScrollBar.Position :=
        ScrollBox.VertScrollBar.Position + ScrollBox.VertScrollBar.Increment;
      Check(Content.Invalidations > InitialInvalidations,
        'Revealed themed content is invalidated after scrolling');

      ScrollBox.HorzScrollBar.Visible := False;
      Application.ProcessMessages;
      Check(ScrollBox.HorzScrollBar.Range >= 0,
        'Inherited visibility disables its horizontal bar');
      ScrollBox.HorzScrollBar.Visible := True;
      Application.ProcessMessages;
      Check(ScrollBox.HorzScrollBar.Visible,
        'Inherited visibility restores its custom bar');

      ScrollBox.SetBounds(0, 0, 500, 360);
      Application.ProcessMessages;
      Check(not (ScrollBox.HorzScrollBar.Range > ScrollBox.Content.ClientWidth) and
        not (ScrollBox.VertScrollBar.Range > ScrollBox.Content.ClientHeight),
        'Bars no longer need to show when content fits');
      Check((ScrollBox.Content.ClientWidth > OverflowClientWidth) and
        (ScrollBox.Content.ClientHeight > OverflowClientHeight),
        'The viewport recovers the reserved space when bars hide');
      Check((ScrollBox.HorzScrollBar.Position = 0) and
        (ScrollBox.VertScrollBar.Position = 0),
        'Positions reset when content fits');
      ThemeManager.Free;
      ThemeManager := nil;
      Check((ScrollBox.ThemeManager = nil) and
        (ScrollBox.VertScrollBar.Range >= 0),
        'Destroying the theme manager detaches the scroll box binding');
    finally
      ThemeManager.Free;
      Form.Free;
    end;
    WriteLn('PASS: TModernScrollBox custom scroll bars');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
