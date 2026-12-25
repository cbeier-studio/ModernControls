program ModernGridClearAxisValuesTest;
{$mode objfpc}{$H+}

uses Interfaces, SysUtils, Controls, ModernGrid;

function MakeSelection(ALeftColumn, ATopRow, ARightColumn,
  ABottomRow: Integer): TModernGridSelection;
begin
  Result.LeftColumn := ALeftColumn;
  Result.TopRow := ATopRow;
  Result.RightColumn := ARightColumn;
  Result.BottomRow := ABottomRow;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

var
  Grid, EmptyGrid: TModernGrid;
  ObjectValue: TObject;
  Failed: Boolean;
  RowID: Integer;
begin
  Grid := TModernGrid.Create(nil);
  EmptyGrid := TModernGrid.Create(nil);
  try
    Grid.SetBounds(0, 0, 320, 180);
    Grid.Columns.Add.Name := 'First';
    Grid.Columns.Add.Name := 'Second';
    Grid.Columns.Add.Name := 'Third';
    Grid.Rows.Add;
    Grid.Rows.Add;
    Grid.Rows.Add;
    Grid.Cell[0, 0].Value := 'row 0, first';
    Grid.Cell[1, 0].Value := 'row 0, second';
    Grid.Cell[2, 0].Value := 'row 0, third';
    Grid.Cell[0, 1].Value := 'row 1, first';
    Grid.Cell[1, 1].Value := 'row 1, second';
    Grid.Cell[2, 1].Value := 'row 1, third';
    Grid.Cell[0, 2].Value := 'row 2, first';
    Grid.Cell[1, 2].Value := 'row 2, second';
    Grid.Cell[2, 2].Value := 'row 2, third';
    Grid.OwnsCellObjects := True;
    ObjectValue := TObject.Create;
    Grid.Objects[2, 1] := ObjectValue;
    Grid.Columns[2].Visible := False;
    Check(Grid.SetTextFilter(0, mtfEquals, 'row 0, first'),
      'Filter out the row targeted by ClearRowValues');
    Grid.Selection := MakeSelection(0, 0, 0, 0);
    RowID := Grid.Rows[1].ID;
    Grid.MarkClean;
    Check(Grid.ClearRowValues(1),
      'ClearRowValues clears a filtered row');
    Check((Grid.Cell[0, 1].Value = '') and
      (Grid.Cell[1, 1].Value = '') and (Grid.Cell[2, 1].Value = '') and
      (Grid.Objects[2, 1] = ObjectValue) and (Grid.Rows[1].ID = RowID) and
      (Grid.RowCount = 3) and (Grid.ColCount = 3) and Grid.Modified and
      (Grid.SelectedColumn = 0) and (Grid.SelectedRow = 0),
      'Row clear includes a hidden column while preserving objects, structure, data state and selection');

    Grid.Cell[2, 0].Value := 'column value 0';
    Grid.Cell[2, 1].Value := 'column value 1';
    Grid.Cell[2, 2].Value := 'column value 2';
    Grid.MarkClean;
    Check(Grid.ClearColumnValues(2),
      'ClearColumnValues clears a hidden column');
    Check((Grid.Cell[2, 0].Value = '') and (Grid.Cell[2, 1].Value = '') and
      (Grid.Cell[2, 2].Value = '') and (Grid.Objects[2, 1] = ObjectValue) and
      Grid.Modified and (Grid.RowCount = 3) and (Grid.ColCount = 3),
      'Column clear includes filtered rows and preserves associated objects and grid structure');

    Grid.Columns[1].ReadOnly := True;
    Grid.Cell[0, 0].Value := 'editable';
    Grid.Cell[1, 0].Value := 'read-only';
    Check(not Grid.ClearRowValues(0) and
      (Grid.Cell[0, 0].Value = 'editable') and
      (Grid.Cell[1, 0].Value = 'read-only'),
      'ReadOnly rejects a row clear without partial changes');
    Grid.Columns[1].ReadOnly := False;
    Grid.Columns[0].AllowEmpty := False;
    Failed := False;
    try
      Grid.ClearRowValues(0);
    except
      on E: EConvertError do Failed := True;
    end;
    Check(Failed and (Grid.Cell[0, 0].Value = 'editable') and
      (Grid.Cell[1, 0].Value = 'read-only'),
      'AllowEmpty rejects a row clear without partial changes');
    Grid.Columns[0].AllowEmpty := True;

    Failed := False;
    try
      Grid.ClearRowValues(Grid.RowCount);
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed and (Grid.Cell[0, 0].Value = 'editable'),
      'An invalid row index raises ERangeError before clearing data');
    Failed := False;
    try
      Grid.ClearColumnValues(Grid.ColCount);
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed and (Grid.Cell[0, 0].Value = 'editable'),
      'An invalid column index raises ERangeError before clearing data');

    EmptyGrid.Rows.Add;
    Check(EmptyGrid.ClearRowValues(0),
      'A valid row with no columns is a successful no-op');
    Failed := False;
    try
      EmptyGrid.ClearRowValues(1);
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed, 'An empty-column grid still validates row indices');
    EmptyGrid.Columns.Add;
    EmptyGrid.Rows.Clear;
    Check(EmptyGrid.ClearColumnValues(0),
      'A valid column with no rows is a successful no-op');
    Failed := False;
    try
      EmptyGrid.ClearColumnValues(1);
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed, 'An empty-row grid still validates column indices');
  finally
    Grid.Free;
    EmptyGrid.Free;
  end;
  WriteLn('PASS: row and column value clearing');
end.
