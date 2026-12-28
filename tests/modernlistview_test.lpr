program ModernListViewTest;

{$mode objfpc}{$H+}{$C+}

uses Interfaces, Forms, Classes, SysUtils, Graphics, LCLType, Controls, ComCtrls, ModernThemeManager, ModernListView;

{$R ../icons/modernlistview_palette.res}

procedure TestPaletteResources;
const
  ResNames: array[0..2] of string = (
    'TMODERNLISTVIEW', 'TMODERNLISTVIEW_150', 'TMODERNLISTVIEW_200'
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
      Assert((PNG.Width = ExpectedSizes[I]) and (PNG.Height = ExpectedSizes[I]),
        Format('Palette icon %s size expected %d, got %dx%d',
          [ResNames[I], ExpectedSizes[I], PNG.Width, PNG.Height]));
    finally
      PNG.Free;
      Stream.Free;
    end;
  end;
end;

var
  Host: TForm;
  A, B: TModernListView;
  Stream: TMemoryStream;
  Manager: TModernThemeManager;
  Gap: Integer;
begin
  Application.Initialize;
  TestPaletteResources;
  Host := TForm.CreateNew(nil);
  Stream := TMemoryStream.Create;
  try
    A := TModernListView.Create(Host);
    A.Parent := Host;
    A.ViewStyle := vsReport;
    A.Columns.Add.Caption := 'Name';
    A.Columns.Add.Caption := 'Type';
    with A.Items.Add do
    begin
      Caption := 'São Paulo';
      SubItems.Add('City');
    end;
    A.MultiSelect := True;
    Stream.WriteComponent(A);
    Stream.Position := 0;
    B := TModernListView.Create(Host);
    Stream.ReadComponent(B);
    B.Parent := Host;
    Assert(B.MultiSelect and (B.ViewStyle = vsReport));
    Assert((B.Columns.Count = 2) and (B.Items.Count = 1));
    Assert(B.Items[0].Caption = 'São Paulo');
    Assert(B.Items[0].SubItems[0] = 'City');
    Assert(B.ControlCount = 1);
    Host.Show;
    Application.ProcessMessages;
    Gap := B.NativeList.Left;
    B.RoundedCorners := False;
    Assert(B.NativeList.Left < Gap);
    Manager := TModernThemeManager.Create(Host);
    B.ThemeManager := Manager;
    Assert(B.NativeList.Color = B.EffectiveSurfaceColor);
    B.ThemeManager := nil;
    B.Color := clYellow;
    Assert(B.NativeList.Color = clYellow);
  finally
    Stream.Free;
    Host.Free;
  end;
  WriteLn('OK');
end.
