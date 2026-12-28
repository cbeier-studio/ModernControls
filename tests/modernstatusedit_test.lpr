program ModernStatusEditTest;
{$mode objfpc}{$H+}{$C+}
uses Interfaces, Forms, Classes, SysUtils, Controls, ModernEditButton, ModernStatusBar;

type
  TDesignBar = class(TModernStatusBar)
    procedure StartDesign;
  end;

procedure TDesignBar.StartDesign;
begin
  SetDesigning(True);
end;

var
  Host: TForm;
  Bar: TDesignBar;
  Panel: TModernStatusPanel;
  Editor, Restored: TModernEditButton;
  Stream: TMemoryStream;
  InitialWidth: Integer;
begin
  Application.Initialize;
  try
  Host := TForm.CreateNew(nil);
  Stream := TMemoryStream.Create;
  try
    Editor := TModernEditButton.Create(Host);
    Assert(Editor.ButtonDisabledImageIndex = -1);
    Editor.ButtonDisabledImageIndex := 3;
    Assert(Editor.Button.DisabledImageIndex = 3);
    Stream.WriteComponent(Editor);
    Stream.Position := 0;
    Restored := TModernEditButton.Create(Host);
    Stream.ReadComponent(Restored);
    Assert(Restored.ButtonDisabledImageIndex = 3);
    Host.Width := 600;
    Bar := TDesignBar.Create(Host);
    Bar.Parent := Host;
    Bar.Align := alNone;
    Bar.Width := 600;
    Panel := Bar.Panels.Add;
    Panel.Width := 200;
    Panel.Kind := mspkProgressBar;
    Assert(Bar.ControlCount = 1);
    InitialWidth := Bar.Controls[0].Width;
    Panel.Width := 260;
    Assert(Bar.Controls[0].Width > InitialWidth);
    Panel.ContentWidth := 40;
    Assert(Bar.Controls[0].Width < InitialWidth);
    Bar.Free;
    Bar := TDesignBar.Create(Host);
    Bar.StartDesign;
    Bar.Parent := Host;
    Bar.Align := alNone;
    Bar.Width := 600;
    Panel := Bar.Panels.Add;
    Panel.Kind := mspkProgressBar;
    Panel.Indeterminate := True;
    Assert(Bar.ControlCount = 0);
    Panel.Kind := mspkText;
    Panel.Kind := mspkProgressBar;
    Panel.Free;
    Assert(Bar.ControlCount = 0);
  finally
    Stream.Free;
    Host.Free;
  end;
  WriteLn('OK');
  except on E: Exception do begin WriteLn(E.Message); Halt(1); end; end;
end.
