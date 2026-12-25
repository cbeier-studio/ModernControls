program ModernGridMergePaintTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Controls, StdCtrls, Graphics, LCLType,
  ModernGrid, ModernEdit, ModernScrollBar;

type
  TMergePaintGrid = class(TModernGrid)
  public
    procedure Render(Target: TBitmap);
    procedure HoverAt(X, Y: Integer);
  end;

procedure TMergePaintGrid.Render(Target: TBitmap);
begin
  Target.SetSize(Width, Height);
  PaintTo(Target.Canvas, 0, 0);
end;

procedure TMergePaintGrid.HoverAt(X, Y: Integer);
begin
  MouseMove([], X, Y);
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

function Selection(AColumn, ARow: Integer): TModernGridSelection;
begin
  Result.LeftColumn := AColumn;
  Result.RightColumn := AColumn;
  Result.TopRow := ARow;
  Result.BottomRow := ARow;
end;

procedure TestAtPPI(PPI: Integer);
var
  Form: TForm;
  Grid: TMergePaintGrid;
  Bitmap: TBitmap;
  VBar: TModernScrollBar;
  Bounds, Visible: TRect;
  Editor: TModernEdit;
  EditorHost: TWinControl;
  Scale, I: Integer;
begin
  Form := TForm.CreateNew(nil);
  Grid := TMergePaintGrid.Create(Form);
  Bitmap := TBitmap.Create;
  try
    Scale := PPI div 96;
    Form.Font.PixelsPerInch := PPI;
    Grid.Parent := Form;
    Form.Show;
    Grid.Font.PixelsPerInch := PPI;
    Grid.SetBounds(0, 0, 240 * Scale, 180 * Scale);
    Grid.HeaderOptions.Height := 24 * Scale;
    Grid.ScrollOptions.Bars := ssBoth;
    Grid.Options := Grid.Options + [mgoEditing, mgoIndicator];
    Grid.Color := clNavy;
    Grid.Appearance.Cell.BackgroundColor := clGreen;
    Grid.Appearance.Hover.BackgroundColor := clBlue;
    Grid.Appearance.Selection.BackgroundColor := clRed;
    Grid.Appearance.GridLines.Color := clYellow;
    for I := 0 to 2 do
    begin
      Grid.Columns.Add.Name := 'C' + IntToStr(I);
      Grid.Columns[I].Width := 60 * Scale;
      Grid.Rows.Add.Height := 36 * Scale;
    end;
    Grid.Cell[0, 0].Value := 'merged';
    Grid.Cell[0, 0].ColumnSpan := 2;
    Grid.Cell[0, 0].RowSpan := 2;
    Grid.Selection := Selection(2, 2);

    VBar := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernScrollBar) and
        (TModernScrollBar(Grid.Components[I]).Kind = sbVertical) then
        VBar := TModernScrollBar(Grid.Components[I]);
    Check(VBar <> nil, 'Vertical scrollbar exists at test PPI');
    VBar.Position := 24 * Scale;
    Bounds := Grid.CellRect(0, 0);
    Visible := Grid.CellRect(0, 0, True);
    Grid.HoverAt((Visible.Left + Visible.Right) div 2,
      (Visible.Top + Visible.Bottom) div 2);
    Grid.Render(Bitmap);
    Check((Visible.Right > Visible.Left) and
      (Visible.Bottom > Visible.Top),
      'Partially scrolled merge remains visible at test PPI');
    Check((Bitmap.Width = Grid.Width) and
      (Bitmap.Height = Grid.Height),
      'Merged grid paints to the effective target dimensions at test PPI');

    Grid.Selection := Selection(0, 0);
    Grid.BeginEdit;
    Visible := Grid.CellRect(0, 0, True);
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernEdit) and
        TModernEdit(Grid.Components[I]).Visible then
      begin
        Editor := TModernEdit(Grid.Components[I]);
        Break;
      end;
    Check(Editor <> nil, 'Merged editor opens at test PPI');
    EditorHost := Editor.Parent;
    Check((EditorHost <> nil) and
      (EditorHost.Left >= Visible.Left) and
      (EditorHost.Top >= Visible.Top) and
      (EditorHost.Left + EditorHost.Width <= Visible.Right) and
      (EditorHost.Top + EditorHost.Height <= Visible.Bottom),
      Format('Merged editor bounds at PPI %d: (%d,%d)-(%d,%d), cell (%d,%d)-(%d,%d)',
        [PPI, EditorHost.Left, EditorHost.Top,
         EditorHost.Left + EditorHost.Width,
         EditorHost.Top + EditorHost.Height, Visible.Left, Visible.Top,
         Visible.Right, Visible.Bottom]));
    Check((Bounds.Right - Bounds.Left = 120 * Scale) and
      (Bounds.Bottom - Bounds.Top = 72 * Scale),
      'Merged geometry follows the effective test DPI');
  finally
    Bitmap.Free;
    Grid.Free;
    Form.Free;
  end;
end;

begin
  Application.Initialize;
  try
    TestAtPPI(96);
    TestAtPPI(144);
    TestAtPPI(192);
    WriteLn('PASS: merged painting and editor geometry at 100%, 150% and 200% PPI');
  except
    on E: Exception do
    begin
      WriteLn('FAIL: ' + E.ClassName + ': ' + E.Message);
      Halt(1);
    end;
  end;
end.
