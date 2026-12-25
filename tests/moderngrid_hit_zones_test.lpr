program ModernGridHitZonesTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, StdCtrls, SysUtils, Types, ModernGrid,
  ModernScrollBar;

procedure Check(Condition: Boolean; const Message: string);
begin
  if not Condition then
    raise Exception.Create(Message);
end;

procedure CheckZone(Grid: TModernGrid; X, Y: Integer; Expected: TModernGridHitZone;
  ExpectedColumn, ExpectedRow: Integer);
var
  Zone: TModernGridHitZone;
  Column, Row: Integer;
begin
  Zone := Grid.MouseToGridZone(X, Y, Column, Row);
  Check((Zone = Expected) and (Column = ExpectedColumn) and (Row = ExpectedRow),
    Format('Point (%d,%d) returned zone %d (%d,%d), expected %d (%d,%d)',
      [X, Y, Ord(Zone), Column, Row, Ord(Expected), ExpectedColumn, ExpectedRow]));
end;

procedure CheckCell(Grid: TModernGrid; Column, Row, ExpectedColumn, ExpectedRow: Integer);
var
  Bounds: TRect;
  X, Y, HitColumn, HitRow: Integer;
begin
  Bounds := Grid.CellRect(Column, Row, True);
  Check(not IsRectEmpty(Bounds), 'Test requires a visible cell');
  X := (Bounds.Left + Bounds.Right) div 2;
  Y := (Bounds.Top + Bounds.Bottom) div 2;
  CheckZone(Grid, X, Y, mghzCell, ExpectedColumn, ExpectedRow);
  Check(Grid.MouseToCell(X, Y, HitColumn, HitRow) and
    (HitColumn = ExpectedColumn) and (HitRow = ExpectedRow), 'The two queries agree on cell anchors');
end;

procedure CheckCellZone(Grid: TModernGrid; Column, Row, AnchorColumn, AnchorRow: Integer;
  ColumnZone: TModernFreezeSide; RowZone: TModernRowFreezeSide);
var
  Zone: TModernGridCellZone;
begin
  Zone := Grid.CellToGridZone(Column, Row);
  Check((Zone.AnchorColumn = AnchorColumn) and (Zone.AnchorRow = AnchorRow) and
    (Zone.ColumnZone = ColumnZone) and (Zone.RowZone = RowZone),
    Format('Unexpected model zone or anchor at (%d, %d)', [Column, Row]));
end;

procedure CheckLayout(PPI: Integer);
var
  Grid: TModernGrid;
  Host: TCustomDesignControl;
  HBar, VBar: TModernScrollBar;
  I, DataY, FooterY, X, ScrollX, ScrollY: Integer;
  Bounds: TRect;
begin
  Host := TCustomDesignControl.Create(nil);
  Host.PixelsPerInch := PPI;
  try
    Grid := TModernGrid.Create(Host);
    Grid.Parent := Host;
    Grid.Font.PixelsPerInch := PPI;
    Grid.SetBounds(0, 0, 260, 235);
    Grid.Options := [mgoIndicator];
    Grid.ScrollOptions.Bars := ssBoth;
    Grid.HeaderOptions.Height := 24;
    Grid.FilterRowOptions.Visible := True;
    Grid.FilterRowOptions.Height := 18;
    Grid.FooterOptions.Visible := True;
    Grid.FooterOptions.Height := 18;
    Grid.ColCount := 6;
    Grid.RowCount := 12;
    for I := 0 to Grid.ColCount - 1 do
      Grid.Columns[I].Width := 75;
    Grid.Columns[0].FreezeSide := mfsLeft;
    Grid.Columns[5].FreezeSide := mfsRight;
    Grid.Columns[4].Visible := False;
    Grid.Rows[0].FreezeSide := mrfsTop;
    Grid.Rows[11].FreezeSide := mrfsBottom;
    Grid.Cell[1, 0].ColumnSpan := 2;
    Grid.Cell[0, 2].RowSpan := 2;
    Grid.HorizontalScrollPosition := 80;
    Grid.VerticalScrollPosition := 20;
    ScrollX := Grid.HorizontalScrollPosition;
    ScrollY := Grid.VerticalScrollPosition;

    HBar := nil;
    VBar := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernScrollBar then
        if TModernScrollBar(Grid.Components[I]).Kind = sbHorizontal then
          HBar := TModernScrollBar(Grid.Components[I])
        else
          VBar := TModernScrollBar(Grid.Components[I]);
    Check((HBar <> nil) and (VBar <> nil) and HBar.Visible and VBar.Visible,
      'Both scrollbars are visible for the test');

    Bounds := Grid.CellRect(0, 0, True);
    X := Bounds.Left;
    DataY := Bounds.Top;
    FooterY := HBar.Top - Grid.Scale96ToForm(Grid.FooterOptions.Height);
    CheckZone(Grid, -1, 0, mghzOutside, -1, -1);
    CheckZone(Grid, Grid.ClientWidth, 0, mghzOutside, -1, -1);
    CheckZone(Grid, X, Grid.HeaderOptions.Height - 1, mghzHeader, 0, -1);
    CheckZone(Grid, 0, 0, mghzHeader, -1, -1);
    CheckZone(Grid, X, Grid.HeaderOptions.Height, mghzFilter, 0, -1);
    CheckZone(Grid, X, DataY - 1, mghzFilter, 0, -1);
    CheckZone(Grid, X, DataY, mghzCell, 0, 0);
    CheckZone(Grid, X - 1, DataY, mghzRowIndicator, -1, 0);
    CheckZone(Grid, X, FooterY, mghzFooter, 0, -1);
    CheckZone(Grid, X, HBar.Top - 1, mghzFooter, 0, -1);
    CheckZone(Grid, X, HBar.Top, mghzHorizontalScrollBar, -1, -1);
    CheckZone(Grid, VBar.Left, DataY, mghzVerticalScrollBar, -1, -1);
    CheckZone(Grid, VBar.Left, HBar.Top, mghzEmpty, -1, -1);

    CheckCell(Grid, 0, 11, 0, 11);
    CheckCell(Grid, 5, 0, 5, 0);
    CheckCell(Grid, 2, 0, 1, 0);
    CheckCellZone(Grid, 0, 11, 0, 11, mfsLeft, mrfsBottom);
    CheckCellZone(Grid, 5, 0, 5, 0, mfsRight, mrfsTop);
    CheckCellZone(Grid, 2, 0, 1, 0, mfsNone, mrfsTop);
    CheckCellZone(Grid, 0, 3, 0, 2, mfsLeft, mrfsNone);
    CheckCellZone(Grid, 4, 0, 4, 0, mfsNone, mrfsTop);
    CheckCellZone(Grid, 0, 10, 0, 10, mfsLeft, mrfsNone);
    Check(Grid.IsCellVisible(1, 0) and Grid.IsCellVisible(2, 0) and
      Grid.IsFixedCellVisible(1, 0) and Grid.IsFixedCellVisible(2, 0),
      'Clipped merge anchor and covered cell both count as visible in the frozen row');
    Check(Grid.IsFixedCellVisible(0, 1) and Grid.IsFixedCellVisible(5, 1),
      'Frozen columns count as fixed for scrolling rows');
    Check(Grid.IsCellVisible(2, 1) and not Grid.IsFixedCellVisible(2, 1),
      'A visible scrolling cell is not fixed');
    Check(not Grid.IsCellVisible(4, 0) and not Grid.IsFixedCellVisible(4, 0),
      'A hidden column does not become visible because the row is fixed');
    Check(not Grid.IsCellVisible(0, 10) and not Grid.IsFixedCellVisible(0, 10),
      'Freezing a column does not keep an offscreen row visible');
    Check((Grid.HorizontalScrollPosition = ScrollX) and
      (Grid.VerticalScrollPosition = ScrollY), 'Hit tests preserve scrolling');
  finally
    Host.Free;
  end;
end;

procedure CheckEmptySpace;
var
  Grid: TModernGrid;
  Bounds: TRect;
begin
  Grid := TModernGrid.Create(nil);
  try
    Grid.SetBounds(0, 0, 300, 200);
    Grid.Options := [mgoIndicator, mgoBorder];
    Grid.ScrollOptions.Bars := ssNone;
    Grid.ColCount := 1;
    Grid.RowCount := 2;
    Grid.Cells[0, 0] := 'keep';
    Check(Grid.SetTextFilter(0, mtfEquals, 'keep'), 'Filter one row away');
    Bounds := Grid.CellRect(0, 0, True);
    CheckZone(Grid, Bounds.Right, Bounds.Top, mghzEmpty, -1, -1);
    CheckZone(Grid, 0, Bounds.Bottom, mghzEmpty, -1, -1);
    CheckZone(Grid, Bounds.Right, 0, mghzHeader, -1, -1);
    CheckZone(Grid, Grid.ClientWidth - 1, Bounds.Top, mghzEmpty, -1, -1);
    Grid.Columns[0].FreezeSide := mfsLeft;
    CheckCellZone(Grid, 0, 1, 0, 1, mfsLeft, mrfsNone);
    Check(not Grid.IsCellVisible(0, 1) and not Grid.IsFixedCellVisible(0, 1),
      'A filtered row is invisible even in a frozen column');
    try
      Grid.CellToGridZone(0, Grid.RowCount);
      raise Exception.Create('Expected invalid row error for zone lookup');
    except
      on E: ERangeError do ;
    end;
    try
      Grid.IsCellVisible(-1, 0);
      raise Exception.Create('Expected invalid column error');
    except
      on E: ERangeError do ;
    end;
    try
      Grid.IsFixedCellVisible(0, Grid.RowCount);
      raise Exception.Create('Expected invalid row error');
    except
      on E: ERangeError do ;
    end;
  finally
    Grid.Free;
  end;
end;

begin
  CheckLayout(96);
  CheckLayout(144);
  CheckLayout(192);
  CheckEmptySpace;
  WriteLn('PASS: grid hit zones, model zones, merged anchors and offscreen cells');
end.
