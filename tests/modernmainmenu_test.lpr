program ModernMainMenuTest;

{$mode objfpc}{$H+}
{$ASSERTIONS ON}

uses
  Interfaces, SysUtils, Forms, Classes, Menus, Graphics, Types, ModernPopupForm, ModernMainMenu, ModernThemeManager;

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
      {$IFDEF LCLCocoa}
      Assert(not Menu.OwnerDraw and not Assigned(Menu.OnDrawItem));
      {$ELSE}
      Assert(Menu.OwnerDraw and Assigned(Menu.OnDrawItem) and Assigned(Menu.OnMeasureItem));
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
