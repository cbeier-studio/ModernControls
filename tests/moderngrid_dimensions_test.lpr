program ModernGridDimensionsTest;
{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, Classes, SysUtils, ModernScrollBar, ModernGrid;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

var
  Grid, LoadedGrid: TModernGrid;
  Stream: TMemoryStream;
  Failed: Boolean;
  Dimension: Integer;
begin
  Grid := TModernGrid.Create(nil);
  try
    Check((Grid.DefaultColWidth = 120) and (Grid.DefaultRowHeight = 24) and
      (Grid.RowHeight = 24), 'Dimension defaults preserve current values');
    Grid.Columns.Add.Name := 'First';
    Grid.Rows.Add;
    Check(Grid.Rows[0].FreezeSide = mrfsNone,
      'New rows default to the scrollable zone');
    Check((Grid.ColWidths[0] = 120) and (Grid.RowHeights[0] = 24),
      'Indexed dimension accessors return current effective sizes');

    Grid.DefaultColWidth := 200;
    Check(Grid.ColWidths[0] = 120,
      'Changing the default width leaves existing columns unchanged');
    Grid.Columns.Add.Name := 'Second';
    Grid.ColCount := 3;
    Check((Grid.ColWidths[1] = 200) and (Grid.ColWidths[2] = 200),
      'New columns and ColCount use DefaultColWidth');

    Grid.RowHeight := 30;
    Grid.RowCount := 2;
    Check((Grid.RowHeights[0] = 30) and (Grid.RowHeights[1] = 30),
      'New rows inherit RowHeight through DefaultRowHeight');
    Grid.RowHeights[1] := 44;
    Check((Grid.Rows[1].Height = 44) and (Grid.RowHeights[1] = 44),
      'RowHeights writes an individual row override');
    Grid.DefaultRowHeight := 36;
    Check((Grid.RowHeight = 36) and (Grid.RowHeights[0] = 36) and
      (Grid.RowHeights[1] = 44),
      'DefaultRowHeight aliases RowHeight without replacing overrides');
    Grid.RowHeights[1] := 0;
    Check((Grid.Rows[1].Height = 0) and (Grid.RowHeights[1] = 36),
      'Zero row height restores inheritance');
    Grid.RowCount := 3;
    Check(Grid.RowHeights[2] = 36,
      'Rows added by RowCount inherit the current default');
    Grid.MarkClean;

    Grid.Columns[0].MinWidth := 50;
    Grid.Columns[0].MaxWidth := 70;
    Grid.ColWidths[0] := 100;
    Check(Grid.ColWidths[0] = 70,
      'ColWidths delegates to the column width constraints');
    Grid.Columns[0].MinWidth := 24;
    Grid.Columns[0].MaxWidth := 0;
    Grid.ColWidths[0] := 120;
    Check(not Grid.Modified,
      'Dimension defaults and indexed size changes do not mark data modified');

    Failed := False;
    try
      Grid.ColWidths[-1] := 80;
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed, 'Invalid column width index is rejected');
    Failed := False;
    Dimension := 0;
    try
      Dimension := Grid.ColWidths[-1];
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed and (Dimension = 0), 'Invalid column width read is rejected');
    Failed := False;
    try
      Grid.RowHeights[Grid.RowCount] := 30;
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed, 'Invalid row height index is rejected');
    Failed := False;
    Dimension := 0;
    try
      Dimension := Grid.RowHeights[Grid.RowCount];
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed and (Dimension = 0), 'Invalid row height read is rejected');

    Grid.DefaultColWidth := 1;
    Check(Grid.DefaultColWidth = 24,
      'DefaultColWidth respects the minimum column width');
    Grid.DefaultColWidth := 200;
    Grid.Columns[1].Width := 160;
    Grid.RowHeight := 30;
    Grid.Rows[0].Height := 0;
    Grid.Rows[1].Height := 42;
    Grid.Rows[0].FreezeSide := mrfsTop;
    Grid.Rows[2].FreezeSide := mrfsBottom;
    Check(not Grid.Modified,
      'Changing row freeze zones does not mark cell data modified');
    RegisterClass(TModernScrollBar);
    Stream := TMemoryStream.Create;
    try
      Stream.WriteComponent(Grid);
      Stream.Position := 0;
      LoadedGrid := TModernGrid.Create(nil);
      try
        Stream.ReadComponent(LoadedGrid);
        Check((LoadedGrid.DefaultColWidth = 200) and
          (LoadedGrid.Columns[0].Width = 120) and
          (LoadedGrid.Columns[1].Width = 160) and
          (LoadedGrid.Columns[2].Width = 200),
          'Default and explicit column widths survive LFM-style streaming');
        Check((LoadedGrid.RowHeight = 30) and
          (LoadedGrid.RowHeights[0] = 30) and
          (LoadedGrid.RowHeights[1] = 42),
          'Default and explicit row heights survive streaming');
        Check((LoadedGrid.Rows[0].FreezeSide = mrfsTop) and
          (LoadedGrid.Rows[2].FreezeSide = mrfsBottom),
          'Top and bottom row zones survive streaming');
        LoadedGrid.Columns.Add;
        Check(LoadedGrid.Columns[3].Width = 200,
          'Streamed DefaultColWidth applies to columns added later');
      finally
        LoadedGrid.Free;
      end;
    finally
      Stream.Free;
    end;
  finally
    Grid.Free;
  end;
  WriteLn('PASS: grid dimension defaults, shortcuts and streaming');
end.
