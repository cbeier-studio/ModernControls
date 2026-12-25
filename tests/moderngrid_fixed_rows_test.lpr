program ModernGridFixedRowsTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, Classes, SysUtils, Types, ModernGrid;

type
  TTestGrid = class(TModernGrid)
  public
    procedure CheckCellAt(X, Y, ExpectedColumn, ExpectedRow: Integer;
      const AMessage: string);
  end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

procedure TTestGrid.CheckCellAt(X, Y, ExpectedColumn, ExpectedRow: Integer;
  const AMessage: string);
var
  Column, Row: Integer;
begin
  Check(MouseToCell(X, Y, Column, Row), AMessage + ' maps a cell');
  Check((Column = ExpectedColumn) and (Row = ExpectedRow), AMessage);
end;

procedure CheckRect(const AActual, AExpected: TRect; const AMessage: string);
begin
  if (AActual.Left <> AExpected.Left) or (AActual.Top <> AExpected.Top) or
    (AActual.Right <> AExpected.Right) or (AActual.Bottom <> AExpected.Bottom) then
    raise Exception.CreateFmt('%s: got (%d,%d)-(%d,%d), expected (%d,%d)-(%d,%d)',
      [AMessage, AActual.Left, AActual.Top, AActual.Right, AActual.Bottom,
       AExpected.Left, AExpected.Top, AExpected.Right, AExpected.Bottom]);
end;

procedure CheckEmptyRect(const ARect: TRect; const AMessage: string);
begin
  Check((ARect.Right <= ARect.Left) or (ARect.Bottom <= ARect.Top), AMessage);
end;

procedure CheckOrder(AGrid: TModernGrid; const AExpected: array of Integer);
var
  I: Integer;
begin
  for I := Low(AExpected) to High(AExpected) do
  begin
    Check(AGrid.ModelRowIndex(I) = AExpected[I], 'Fixed-row visual order');
    Check(AGrid.ViewRowIndex(AExpected[I]) = I, 'Fixed-row inverse mapping');
  end;
end;

const
  Values: array[0..4] of string = ('D', 'C', 'A', 'E', 'B');
var
  Grid: TTestGrid;
  Column: TModernColumn;
  I: Integer;
  Failed: Boolean;
begin
  Grid := TTestGrid.Create(nil);
  try
    Grid.Options := [];
    Grid.HeaderOptions.Height := 20;
    Grid.SetBounds(0, 0, 180, 140);
    Column := Grid.Columns.Add;
    Column.Width := 80;
    Grid.Rows.Add.Height := 60;
    Grid.Rows.Add.Height := 25;
    Grid.Rows.Add.Height := 35;
    Grid.Rows.Add.Height := 40;
    Grid.Rows.Add.Height := 45;
    Grid.Rows[0].FreezeSide := mrfsTop;
    Grid.Rows[3].FreezeSide := mrfsBottom;
    for I := 0 to Grid.RowCount - 1 do
      Grid.Cells[0, I] := Values[I];

    Check(Grid.VisibleRowCount = 5, 'All rows remain in the visible projection');
    Check(Grid.Rows[1].FreezeSide = mrfsNone,
      'Unpinned rows use the scrollable zone');
    Check(Grid.SortBy(0, msdAscending), 'Sorting succeeds');
    CheckOrder(Grid, [0, 2, 4, 1, 3]);

    CheckRect(Grid.CellRect(0, 0), Rect(0, 20, 80, 80),
      'Top row begins below header');
    CheckRect(Grid.CellRect(0, 3), Rect(0, 115, 80, 155),
      'Bottom row is anchored above the control edge');
    Check(Grid.TopRow = 2, 'TopRow identifies the first scrolling row');
    Grid.VerticalScrollPosition := High(Integer);
    Check(Grid.VerticalScrollPosition = 70,
      'Vertical scrolling is limited to the center-row content');
    CheckRect(Grid.CellRect(0, 0), Rect(0, 20, 80, 80),
      'Top fixed row does not move while scrolling');
    CheckRect(Grid.CellRect(0, 3), Rect(0, 115, 80, 155),
      'Bottom fixed row does not move while scrolling');
    CheckRect(Grid.CellRect(0, 4, True), Rect(0, 80, 80, 90),
      'Center row clipping stops at the fixed-row bands');
    Grid.CheckCellAt(20, 25, 0, 0, 'Top fixed row hit-test');
    Grid.CheckCellAt(20, 120, 0, 3, 'Bottom fixed row hit-test');
    Grid.CheckCellAt(20, 100, 0, 1, 'Scrolled center row hit-test');

    Check(Grid.EnsureCellVisible(0, 0),
      'A visible fixed row is already ensured visible');
    Check(Grid.VerticalScrollPosition = 70,
      'Ensuring a fixed row does not move center scrolling');
    Grid.TopRow := 2;
    Check((Grid.VerticalScrollPosition = 0) and (Grid.TopRow = 2),
      'TopRow aligns a row in the center zone');
    Failed := False;
    try
      Grid.TopRow := 0;
    except
      on E: EInvalidOperation do Failed := True;
    end;
    Check(Failed, 'TopRow rejects a fixed row');

    Grid.Height := 110;
    CheckRect(Grid.CellRect(0, 0, True), Rect(0, 20, 80, 75),
      'Top fixed rows have priority while preserving one center row');
    CheckEmptyRect(Grid.CellRect(0, 3, True),
      'Bottom zone is clipped when the top zone and center row need space');
    CheckRect(Grid.CellRect(0, 2, True), Rect(0, 75, 80, 110),
      'The short viewport keeps a center row visible');

    Grid.Height := 140;
    Check(Grid.SetTextFilter(0, mtfEquals, 'A'),
      'Filtering is applied to fixed rows too');
    Check((Grid.VisibleRowCount = 1) and (Grid.ViewRowIndex(0) = -1),
      'A filtered-out top row is removed from its zone');
    Check(Grid.ClearFilters, 'Clearing the row filter succeeds');
    CheckOrder(Grid, [0, 2, 4, 1, 3]);

    Check(Grid.ClearSort, 'Clearing sorting restores storage order per zone');
    Check(Grid.MoveRow(0, 4), 'Rows can still be moved in storage');
    Check((Grid.Rows[4].FreezeSide = mrfsTop) and
      (Grid.ModelRowIndex(0) = 4),
      'The fixed zone follows row identity through a move');
  finally
    Grid.Free;
  end;
  WriteLn('PASS: fixed row projection, sorting, filtering, geometry and scrolling');
end.
