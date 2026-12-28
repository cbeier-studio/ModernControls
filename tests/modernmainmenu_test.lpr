program ModernMainMenuTest;

{$mode objfpc}{$H+}
{$ASSERTIONS ON}

uses
  Interfaces, {$IFDEF LCLWin32}Windows,{$ENDIF} SysUtils, Forms, Classes, Menus, Graphics, Types, ModernPopupForm, ModernPopupMenu, ModernMainMenu, ModernThemeManager;

type
  TBranchTest = class(TModernPopupMenu)
  public
    procedure Check(Form: TForm; Root: TMenuItem);
  end;

procedure TBranchTest.Check(Form: TForm; Root: TMenuItem);
var
  Child: TMenuItem;
begin
  Child := Root[0];
  PopupComponent := Form;
  OpenMenuBranch(Root, 100, 100, True);
  Assert(ActivePopupMenu = Self);
  Assert(MenuBranch = Root);
  Assert(Items.Count = 0);
  Assert(Child.Parent = Root);
  Close;
  Assert(MenuBranch = nil);
  Assert(Root[0] = Child);
  OpenMenuBranch(Root, 100, 100, False);
  Assert(ActivePopupMenu = Self);
  Root.Free;
  Assert(ActivePopupMenu <> Self);
  Assert(MenuBranch = nil);
end;

{$IFDEF LCLWin32}
procedure CheckWindowsBar(Form: TForm; Menu: TModernMainMenu);
var
  Second, Child: TMenuItem;
  Info: Windows.MENUINFO;
  Brush: Windows.LOGBRUSH;
  procedure SendBarMessage(Index: Integer; Msg: Windows.UINT);
  var
    R: Windows.TRect;
  begin
    Assert(Windows.GetMenuItemRect(Form.Handle, Menu.Handle, Index, @R));
    Windows.SendMessage(Form.Handle, Msg, Windows.HTMENU,
      Windows.MakeLParam((R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2));
    Application.ProcessMessages;
  end;
begin
  Second := TMenuItem.Create(Menu);
  Second.Caption := '&View';
  Menu.Items.Add(Second);
  Child := TMenuItem.Create(Menu);
  Child.Caption := 'Status bar';
  Second.Add(Child);
  Form.Show;
  Application.ProcessMessages;
  Info := Default(Windows.MENUINFO);
  Info.cbSize := SizeOf(Info);
  Info.fMask := Windows.MIM_BACKGROUND;
  Assert(Windows.GetMenuInfo(Menu.Handle, @Info));
  Assert(Windows.GetObject(Info.hbrBack, SizeOf(Brush), @Brush) <> 0);
  Assert(Brush.lbColor = ColorToRGB(Menu.Color));
  SendBarMessage(0, Windows.WM_NCLBUTTONDOWN);
  Assert(ActivePopupMenu is TModernPopupMenu);
  SendBarMessage(1, Windows.WM_NCMOUSEMOVE);
  Assert(ActivePopupMenu is TModernPopupMenu);
  SendBarMessage(1, Windows.WM_NCLBUTTONDOWN);
  Assert(ActivePopupMenu = nil);
  Second.Free;
end;
{$ENDIF}

procedure CheckHighlight(Scale: Integer);
var
  B: TBitmap;
  R: TRect;
begin
  B := TBitmap.Create;
  try
    B.SetSize(80 * Scale, 16 * Scale);
    B.Canvas.Brush.Color := clWhite;
    B.Canvas.FillRect(Rect(0, 0, B.Width, B.Height));
    R := Rect(2 * Scale, 0, B.Width - 2 * Scale, B.Height);
    PaintMenuHighlight(B.Canvas, R, clBlue, 4 * Scale);
    Assert(ColorToRGB(B.Canvas.Pixels[0, B.Height div 2]) = clWhite);
    Assert(ColorToRGB(B.Canvas.Pixels[R.Left, R.Top]) <> clBlue);
    Assert(ColorToRGB(B.Canvas.Pixels[B.Width div 2, B.Height div 2]) = clBlue);
  finally
    B.Free;
  end;
end;

var
  Form: TForm;
  Menu, CopyMenu: TModernMainMenu;
  Manager: TModernThemeManager;
  Root, Command: TMenuItem;
  Stream: TMemoryStream;
  Popup: TBranchTest;
begin
  try
    Application.Initialize;
    CheckHighlight(2);
    CheckHighlight(3);
    CheckHighlight(4);
    RegisterClass(TMenuItem);
    Form := TForm.CreateNew(nil);
    Stream := TMemoryStream.Create;
    try
      Menu := TModernMainMenu.Create(Form);
      Form.Menu := Menu;
      Assert(Form.Menu = Menu);
      {$IFDEF LCLWin32}
      Assert(Menu.OwnerDraw and Assigned(Menu.OnDrawItem) and Assigned(Menu.OnMeasureItem));
      {$ELSE}
      Assert(not Menu.OwnerDraw and not Assigned(Menu.OnDrawItem));
      {$ENDIF}
      Manager := TModernThemeManager.Create(nil);
      Menu.ThemeManager := Manager;
      Manager.Free;
      Assert(Menu.ThemeManager = nil);
      Menu.Color := clRed;
      Menu.Font.Size := 13;
      Root := TMenuItem.Create(Menu);
      Root.Caption := '&Demo';
      Menu.Items.Add(Root);
      Command := TMenuItem.Create(Menu);
      Command.Caption := 'Ação';
      Command.Checked := True;
      Root.Add(Command);
      Stream.WriteComponent(Menu);
      Stream.Position := 0;
      CopyMenu := TModernMainMenu.Create(Form);
      Stream.ReadComponent(CopyMenu);
      Assert(CopyMenu.Color = clRed);
      Assert(CopyMenu.Font.Size = 13);
      Assert(CopyMenu.Items.Count = 1);
      Assert(CopyMenu.Items[0][0].Checked);
      Assert(CopyMenu.Items[0][0].Caption = Command.Caption);
      {$IFDEF LCLWin32}
      CheckWindowsBar(Form, Menu);
      {$ENDIF}
      Popup := TBranchTest.Create(nil);
      try
        Popup.Check(Form, Root);
      finally
        Popup.Free;
      end;
    finally
      Stream.Free;
      Form.Free;
    end;
    WriteLn('PASS');
  except
    on E: Exception do
    begin
      WriteLn(E.ClassName, E.Message);
      Halt(1);
    end;
  end;
end.
