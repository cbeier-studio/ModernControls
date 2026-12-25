program ModernGridHitTestVisibilityTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, StdCtrls, Classes, SysUtils, ModernGrid,
  ModernScrollBar;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

var
  Grid: TModernGrid;
  HBar, VBar: TModernScrollBar;
  OriginalFirstColumn, AddedColumn: TModernColumn;
  CellBounds: TRect;
  Column, Row, I, DataStart, FirstCellLeft, OldHorizontalPosition,
    OldVerticalPosition: Integer;
begin
  Grid := TModernGrid.Create(nil);
  try
    Grid.Options := [mgoIndicator];
    Grid.ScrollOptions.Bars := ssBoth;
    Grid.HeaderOptions.Height := 20;
    Grid.FilterRowOptions.Visible := True;
    Grid.FilterRowOptions.Height := 10;
    Grid.FooterOptions.Visible := True;
    Grid.FooterOptions.Height := 15;
    Grid.SetBounds(0, 0, 210, 150);
    for I := 0 to 3 do
    begin
      AddedColumn := Grid.Columns.Add;
      AddedColumn.Width := 80 + I * 10;
    end;
    for I := 0 to 3 do
    begin
      Grid.Rows.Add.Height := 40;
      Grid.Cells[0, I] := 'A' + IntToStr(I);
    end;

    HBar := nil;
    VBar := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernScrollBar then
        if TModernScrollBar(Grid.Components[I]).Kind = sbHorizontal then
          HBar := TModernScrollBar(Grid.Components[I])
        else
          VBar := TModernScrollBar(Grid.Components[I]);
    Check((HBar <> nil) and (VBar <> nil), 'Both scrollbars exist');

    CellBounds := Grid.CellRect(0, 0, True);
    DataStart := Grid.CellRect(0, 0).Top;
    FirstCellLeft := Grid.CellRect(0, 0).Left;
    Check((CellBounds.Right > CellBounds.Left) and
      (CellBounds.Bottom > CellBounds.Top), 'First cell has visible area');
    Check(Grid.MouseToCell((CellBounds.Left + CellBounds.Right) div 2,
      (CellBounds.Top + CellBounds.Bottom) div 2, Column, Row),
      'Visible cell coordinates map to a cell');
    Check((Column = 0) and (Row = 0),
      'Hit test returns storage indices for the first cell');

    Column := 99;
    Row := 99;
    Check(not Grid.MouseToCell(FirstCellLeft div 2,
      DataStart + 1, Column, Row), 'Indicator does not hit a cell');
    Check((Column = -1) and (Row = -1),
      'Failed hit tests reset both output indices');
    Check(not Grid.MouseToCell(FirstCellLeft + 1,
      Grid.HeaderOptions.Height div 2, Column, Row), 'Header does not hit a cell');
    Check(not Grid.MouseToCell(FirstCellLeft + 1,
      Grid.HeaderOptions.Height + 1, Column, Row), 'Filter row does not hit a cell');
    Check(not Grid.MouseToCell(FirstCellLeft + 1,
      Grid.ClientHeight - HBar.Height - Grid.FooterOptions.Height, Column, Row),
      'Footer does not hit a cell');
    Check(not Grid.MouseToCell(Grid.ClientWidth - VBar.Width + 1,
      DataStart + 1, Column, Row), 'Vertical scrollbar does not hit a cell');

    OriginalFirstColumn := Grid.Columns[0];
    Grid.MoveColumn(0, 3);
    Check(Grid.Columns[3] = OriginalFirstColumn,
      'Column move changes storage order for subsequent hit tests');
    Check(Grid.EnsureCellVisible(3, 0),
      'Moved column can be brought into the viewport');
    CellBounds := Grid.CellRect(3, 0, True);
    Check(Grid.MouseToCell((CellBounds.Left + CellBounds.Right) div 2,
      (CellBounds.Top + CellBounds.Bottom) div 2, Column, Row),
      'Moved column coordinates still hit');
    Check((Column = 3) and (Row = 0),
      'Hit test returns the moved column storage index');

    Check(Grid.EnsureCellVisible(2, 3),
      'EnsureCellVisible reveals an offscreen center cell');
    Check((HBar.Position > 0) and (VBar.Position > 0),
      'EnsureCellVisible scrolls both axes');
    CellBounds := Grid.CellRect(2, 3, True);
    Check((CellBounds.Right > CellBounds.Left) and
      (CellBounds.Bottom > CellBounds.Top), 'Revealed cell has visible area');
    Check(Grid.MouseToCell((CellBounds.Left + CellBounds.Right) div 2,
      (CellBounds.Top + CellBounds.Bottom) div 2, Column, Row),
      'Revealed cell coordinates hit');
    Check((Column = 2) and (Row = 3),
      'Revealed cell hit test returns storage indices');
    OldHorizontalPosition := HBar.Position;
    OldVerticalPosition := VBar.Position;
    Check(Grid.EnsureCellVisible(2, 3), 'Visible cell remains visible');
    Check((HBar.Position = OldHorizontalPosition) and
      (VBar.Position = OldVerticalPosition),
      'Ensuring an already visible cell does not change scroll positions');

    Grid.Columns[0].Width := 40;
    Grid.Columns[0].FreezeSide := mfsLeft;
    Grid.Columns[3].Width := 40;
    Grid.Columns[3].FreezeSide := mfsRight;
    HBar.Position := 20;
    OldHorizontalPosition := HBar.Position;
    Check(Grid.EnsureCellVisible(0, 0),
      'Frozen left cell can be brought into vertical view');
    Check(HBar.Position = OldHorizontalPosition,
      'Revealing a frozen left column does not shift center scrolling');
    Check(Grid.EnsureCellVisible(3, 3),
      'Frozen right cell can be brought into vertical view');
    Check(HBar.Position = OldHorizontalPosition,
      'Revealing a frozen right column does not shift center scrolling');
    CellBounds := Grid.CellRect(3, 3, True);
    Check(Grid.MouseToCell((CellBounds.Left + CellBounds.Right) div 2,
      (CellBounds.Top + CellBounds.Bottom) div 2, Column, Row),
      'Frozen right cell coordinates hit');
    Check((Column = 3) and (Row = 3),
      'Frozen-zone hit test returns storage indices');

    Grid.Columns[1].Visible := False;
    OldHorizontalPosition := HBar.Position;
    OldVerticalPosition := VBar.Position;
    Check(not Grid.EnsureCellVisible(1, 2),
      'Hidden column cannot be revealed');
    Check((HBar.Position = OldHorizontalPosition) and
      (VBar.Position = OldVerticalPosition),
      'Hidden column does not change scroll positions');
    Grid.Columns[1].Visible := True;

    Check(Grid.SetTextFilter(3, mtfEquals, 'A0'), 'Filter setup succeeds');
    OldHorizontalPosition := HBar.Position;
    OldVerticalPosition := VBar.Position;
    Check(not Grid.EnsureCellVisible(2, 3),
      'Filtered row cannot be revealed');
    Check((HBar.Position = OldHorizontalPosition) and
      (VBar.Position = OldVerticalPosition),
      'Filtered row does not change scroll positions');
    Grid.ClearFilters;

    for I := 0 to Grid.Columns.Count - 1 do
    begin
      Grid.Columns[I].FreezeSide := mfsNone;
      Grid.Columns[I].Width := 25;
    end;
    CellBounds := Grid.CellRect(Grid.Columns.Count - 1, 0);
    Check(not Grid.MouseToCell(CellBounds.Right + 5,
      DataStart + 1, Column, Row), 'Empty data area does not hit a cell');

    try
      Grid.EnsureCellVisible(-1, 0);
      raise Exception.Create('Expected invalid column index failure');
    except
      on E: ERangeError do ;
    end;
    try
      Grid.EnsureCellVisible(0, Grid.RowCount);
      raise Exception.Create('Expected invalid row index failure');
    except
      on E: ERangeError do ;
    end;
  finally
    Grid.Free;
  end;
  WriteLn('PASS: grid hit testing and cell visibility with scrolling and frozen zones');
end.
