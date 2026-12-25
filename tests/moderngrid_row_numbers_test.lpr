program ModernGridRowNumbersTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, Classes, SysUtils, ModernGrid;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

var
  Grid: TModernGrid;
  Row: TModernRow;
  Column: TModernColumn;
  Stream: TMemoryStream;
  FirstRect, SecondRect: TRect;
  ColumnIndex, RowIndex, I, WideGutter, NarrowGutter: Integer;
  ErrorText: string;
begin
  Grid := TModernGrid.Create(nil);
  try
    Check(not (mgoRowNumbers in Grid.Options),
      'Row numbers remain disabled by default');
    Grid.Options := [mgoIndicator];
    Grid.SetBounds(0, 0, 260, 180);
    Column := Grid.Columns.Add;
    Column.Width := 180;
    for I := 0 to 11 do
    begin
      Row := Grid.Rows.Add;
      Row.Cell(0).Value := Format('R%.2d', [I]);
    end;

    Check(Grid.CellRect(0, 0).Left = 24,
      'The default indicator keeps its existing width');
    Grid.Options := Grid.Options + [mgoRowNumbers];
    WideGutter := Grid.CellRect(0, 0).Left;
    Check(WideGutter > 24, 'Row numbers reserve an additional gutter');
    Check(Grid.SortBy(0, msdDescending), 'Sort setup succeeds');
    Check((Grid.ModelRowIndex(0) = 11) and (Grid.ModelRowIndex(1) = 10),
      'View order follows sorting');
    FirstRect := Grid.CellRect(0, 11);
    SecondRect := Grid.CellRect(0, 10);
    Check(FirstRect.Top < SecondRect.Top,
      'Sorted rows use visible projection positions');

    Check(Grid.SetTextFilter(0, mtfStartsWith, 'R1'),
      'Filter setup succeeds');
    Check((Grid.VisibleRowCount = 2) and (Grid.ModelRowIndex(0) = 11) and
      (Grid.ModelRowIndex(1) = 10),
      'Filtered and sorted projection keeps its visible order');
    NarrowGutter := Grid.CellRect(0, 11).Left;
    Check(NarrowGutter < WideGutter,
      'Gutter shrinks when the largest visible number has fewer digits');
    FirstRect := Grid.CellRect(0, 11);
    Check(not Grid.MouseToCell(NarrowGutter - 1, FirstRect.Top + 1,
      ColumnIndex, RowIndex),
      'Expanded number gutter does not hit a cell');

    Grid.Options := Grid.Options - [mgoIndicator];
    Check(Grid.CellRect(0, 11).Left > 0,
      'Row numbers can reserve a gutter without the active-row indicator');
    Grid.Options := Grid.Options - [mgoRowNumbers];
    Check(Grid.CellRect(0, 11).Left = 0,
      'Disabling row numbers releases the gutter when no indicator remains');

    Grid.Options := Grid.Options + [mgoRowNumbers];
    Stream := TMemoryStream.Create;
    try
      Grid.SaveColumnLayoutJSON(Stream);
      Grid.Options := Grid.Options - [mgoRowNumbers];
      Stream.Position := 0;
      Check(Grid.LoadColumnLayoutJSON(Stream, ErrorText),
        'Layout with row numbers loads: ' + ErrorText);
      Check(mgoRowNumbers in Grid.Options,
        'Layout snapshots preserve the row-number option');
    finally
      Stream.Free;
    end;
  finally
    Grid.Free;
  end;
  WriteLn('PASS: grid row numbering follows the visible projection');
end.
