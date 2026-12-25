program ModernGridInvalidateCellTest;

{$mode objfpc}{$H+}

uses Interfaces, InterfaceBase, NoGUIInt, Controls, Forms, StdCtrls, Types, SysUtils,
  GraphType, LCLType, ModernGrid;

type
  TRecordingWidgetSet = class(TNoGUIWidgetSet)
  public
    Calls: Integer;
    Bounds: TRect;
    Rectangles: array[0..63] of TRect;
    Target: HWND;
    Erase: Boolean;
    function DCGetPixel(CanvasHandle: HDC; X, Y: Integer): TGraphicsColor; override;
    procedure DCSetPixel(CanvasHandle: HDC; X, Y: Integer; AColor: TGraphicsColor); override;
    procedure DCRedraw(CanvasHandle: HDC); override;
    function InvalidateRect(AHandle: HWND; ARect: PRect; AErase: Boolean): Boolean; override;
  end;

function TRecordingWidgetSet.DCGetPixel(CanvasHandle: HDC; X, Y: Integer): TGraphicsColor;
begin
  Result := 0;
end;

procedure TRecordingWidgetSet.DCSetPixel(CanvasHandle: HDC; X, Y: Integer; AColor: TGraphicsColor);
begin
end;

procedure TRecordingWidgetSet.DCRedraw(CanvasHandle: HDC);
begin
end;

function TRecordingWidgetSet.InvalidateRect(AHandle: HWND; ARect: PRect;
  AErase: Boolean): Boolean;
begin
  Inc(Calls);
  Target := AHandle;
  Erase := AErase;
  if ARect = nil then
    raise Exception.Create('Cell invalidation must pass a rectangle');
  Bounds := ARect^;
  Rectangles[Calls - 1] := Bounds;
  Result := True;
end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then
    raise Exception.Create(Description);
end;

const
  TestHandle = 1;

var
  Recorder: TRecordingWidgetSet;
  PPI: Integer;

procedure CheckInvalidation(Grid: TModernGrid; AColumn, ARow: Integer; const Expected: TRect);
begin
  Recorder.Calls := 0;
  Grid.Handle := TestHandle;
  try
    Grid.InvalidateCell(AColumn, ARow);
  finally
    Grid.Handle := 0;
  end;
  if IsRectEmpty(Expected) then
    Check(Recorder.Calls = 0, 'Invisible cells do not request invalidation')
  else
  begin
    Check((Recorder.Calls = 1) and (Recorder.Target = TestHandle) and not Recorder.Erase,
      'Exactly one client invalidation without background erase');
    Check(EqualRect(Recorder.Bounds, Expected), 'Widgetset receives the clipped client rectangle');
  end;
end;

function ModelRange(Left, Top, Right, Bottom: Integer): TModernGridSelection;
begin
  Result.LeftColumn := Left;
  Result.TopRow := Top;
  Result.RightColumn := Right;
  Result.BottomRow := Bottom;
end;

procedure CheckRange(Grid: TModernGrid; const Range: TModernGridSelection;
  const Expected: array of TRect);
var
  Index: Integer;
begin
  Recorder.Calls := 0;
  Grid.Handle := TestHandle;
  try
    Grid.InvalidateRange(Range);
  finally
    Grid.Handle := 0;
  end;
  Check(Recorder.Calls = Length(Expected),
    Format('Range sent %d invalidations instead of %d', [Recorder.Calls, Length(Expected)]));
  for Index := 0 to High(Expected) do
    Check(EqualRect(Recorder.Rectangles[Index], Expected[Index]), 'Unexpected range update rectangle');
end;

procedure CheckAxis(Grid: TModernGrid; IsRow: Boolean; Index: Integer;
  ExpectedCount: Integer = -1);
var
  Range: TModernGridSelection;
  Expected: array of TRect;
  I: Integer;
begin
  Grid.Handle := TestHandle;
  try
    Recorder.Calls := 0;
    if IsRow and (Grid.ColCount > 0) then
    begin
      Range := ModelRange(0, Index, Grid.ColCount - 1, Index);
      Grid.InvalidateRange(Range);
    end
    else if not IsRow and (Grid.RowCount > 0) then
    begin
      Range := ModelRange(Index, 0, Index, Grid.RowCount - 1);
      Grid.InvalidateRange(Range);
    end;
    SetLength(Expected, Recorder.Calls);
    for I := 0 to High(Expected) do
      Expected[I] := Recorder.Rectangles[I];
    if ExpectedCount >= 0 then
      Check(Length(Expected) = ExpectedCount, 'Expected visible rectangles for the selected axis');

    Recorder.Calls := 0;
    if IsRow then
      Grid.InvalidateRow(Index)
    else
      Grid.InvalidateCol(Index);
    Check(Recorder.Calls = Length(Expected), 'Axis invalidation matches the equivalent range');
    for I := 0 to High(Expected) do
      Check(EqualRect(Recorder.Rectangles[I], Expected[I]), 'Axis invalidation preserves clipping');
  finally
    Grid.Handle := 0;
  end;
end;

procedure CheckEmptyAxes;
var
  Grid: TModernGrid;
begin
  Grid := TModernGrid.Create(nil);
  try
    Grid.ColCount := 1;
    CheckAxis(Grid, False, 0, 0);
    try
      Grid.InvalidateCol(1);
      raise Exception.Create('Expected invalid column error with no rows');
    except
      on E: ERangeError do ;
    end;
    Grid.ColCount := 0;
    Grid.RowCount := 1;
    CheckAxis(Grid, True, 0, 0);
    try
      Grid.InvalidateRow(-1);
      raise Exception.Create('Expected invalid row error with no columns');
    except
      on E: ERangeError do ;
    end;
  finally
    Grid.Free;
  end;
end;

procedure CheckGrid(APPI: Integer);
var
  Host: TCustomDesignControl;
  Grid: TModernGrid;
  Column, Row, ScrollX, ScrollY: Integer;
  Merge: TModernGridSelection;
  Clipped, Full, LeftCell, RightCell, Center, FirstRow, SecondRow: TRect;
begin
  Host := TCustomDesignControl.Create(nil);
  Host.PixelsPerInch := APPI;
  try
    Grid := TModernGrid.Create(Host);
    Grid.Parent := Host;
    Grid.Font.PixelsPerInch := APPI;
    Grid.SetBounds(0, 0, 240, 250);
    Grid.Options := [mgoIndicator];
    Grid.ScrollOptions.Bars := ssBoth;
    Grid.HeaderOptions.Height := 24;
    Grid.FilterRowOptions.Visible := True;
    Grid.FilterRowOptions.Height := 20;
    Grid.FooterOptions.Visible := True;
    Grid.FooterOptions.Height := 20;
    Grid.RowCount := 8;
    for Row := 0 to Grid.RowCount - 1 do
      Grid.Rows[Row].Height := 35;
    Grid.Rows[0].FreezeSide := mrfsTop;
    Grid.Rows[7].FreezeSide := mrfsBottom;
    Grid.ColCount := 6;
    for Column := 0 to Grid.ColCount - 1 do
      Grid.Columns[Column].Width := 65;
    Grid.Columns[0].FreezeSide := mfsLeft;
    Grid.Columns[5].FreezeSide := mfsRight;

    Merge.LeftColumn := 1;
    Merge.RightColumn := 2;
    Merge.TopRow := 1;
    Merge.BottomRow := 2;
    Check(Grid.MergeRange(Merge), 'Create a rectangular merge in the scrolling area');
    Grid.HorizontalScrollPosition := 75;
    Grid.VerticalScrollPosition := 40;
    ScrollX := Grid.HorizontalScrollPosition;
    ScrollY := Grid.VerticalScrollPosition;

    Grid.MarkClean;
    Recorder.Calls := 0;
    Grid.InvalidateCell(2, 2);
    Grid.InvalidateRange(Merge);
    Check((Recorder.Calls = 0) and not Grid.HandleAllocated,
      'Invalidation does not create a native handle');

    Clipped := Grid.CellRect(1, 1, True);
    Full := Grid.CellRect(1, 1);
    Check(not IsRectEmpty(Clipped) and (Clipped.Left > Full.Left) and
      (Clipped.Top > Full.Top), 'A merged anchor scrolled out on both axes still has a visible area');
    Check((Clipped.Left = Grid.CellRect(0, 0).Right) and
      (Clipped.Top = Grid.CellRect(0, 0).Bottom) and
      (Clipped.Right <= Grid.CellRect(5, 7).Left) and
      (Clipped.Bottom <= Grid.CellRect(5, 7).Top),
      'The merge rectangle respects frozen row and column boundaries');
    CheckInvalidation(Grid, 1, 1, Clipped);
    CheckInvalidation(Grid, 2, 2, Clipped);
    CheckInvalidation(Grid, 0, 0, Grid.CellRect(0, 0, True));
    CheckInvalidation(Grid, 5, 7, Grid.CellRect(5, 7, True));
    CheckInvalidation(Grid, 3, 6, Rect(0, 0, 0, 0));
    CheckRange(Grid, ModelRange(1, 1, 1, 1), [Clipped]);
    CheckRange(Grid, ModelRange(2, 2, 2, 2), [Clipped]);
    CheckRange(Grid, ModelRange(3, 6, 3, 6), []);
    LeftCell := Grid.CellRect(0, 0, True);
    RightCell := Grid.CellRect(5, 0, True);
    Center := Rect(LeftCell.Right, LeftCell.Top, RightCell.Left, LeftCell.Bottom);
    CheckRange(Grid, ModelRange(5, 0, 0, 0), [LeftCell, Center, RightCell]);
    CheckAxis(Grid, True, 0, 3);
    CheckAxis(Grid, True, 1);
    CheckAxis(Grid, False, 1);
    CheckAxis(Grid, False, 2);
    Check((Grid.HorizontalScrollPosition = ScrollX) and (Grid.VerticalScrollPosition = ScrollY)
      and not Grid.Modified, 'Repaint requests leave scrolling and Modified alone');

    Grid.VerticalScrollPosition := 0;
    Clipped := Grid.CellRect(1, 1, True);
    FirstRow := Grid.CellRect(0, 1, True);
    SecondRow := Grid.CellRect(0, 2, True);
    CheckRange(Grid, ModelRange(2, 2, 2, 2), [
      Rect(Clipped.Left, Clipped.Top, Clipped.Right, FirstRow.Bottom),
      Rect(Clipped.Left, SecondRow.Top, Clipped.Right, Clipped.Bottom)]);

    Grid.Columns[4].Visible := False;
    CheckRange(Grid, ModelRange(4, 0, 4, 7), []);
    CheckAxis(Grid, False, 4, 0);
    CheckInvalidation(Grid, 4, 0, Rect(0, 0, 0, 0));
    Check(Grid.UnmergeRange(Merge), 'Remove merge before filtering');
    Grid.Cells[0, 0] := 'keep';
    Grid.Cells[0, 2] := 'keep';
    Check(Grid.SetTextFilter(0, mtfEquals, 'keep'), 'Filter setup');
    CheckInvalidation(Grid, 0, 1, Rect(0, 0, 0, 0));
    CheckRange(Grid, ModelRange(0, 1, 0, 1), []);
    CheckAxis(Grid, True, 1, 0);
    CheckRange(Grid, ModelRange(0, 0, 0, 2), [Grid.CellRect(0, 0, True), Grid.CellRect(0, 2, True)]);
    try
      Grid.InvalidateRange(ModelRange(0, 0, 0, Grid.RowCount));
      raise Exception.Create('Expected invalid range error');
    except
      on E: ERangeError do ;
    end;

    try
      Grid.InvalidateCell(-1, 0);
      raise Exception.Create('Expected invalid column error');
    except
      on E: ERangeError do ;
    end;
    try
      Grid.InvalidateCell(0, Grid.RowCount);
      raise Exception.Create('Expected invalid row error');
    except
      on E: ERangeError do ;
    end;

  finally
    Host.Free;
  end;
end;

procedure CheckSortedRows;
var
  Grid: TModernGrid;
begin
  Grid := TModernGrid.Create(nil);
  try
    Grid.SetBounds(0, 0, 240, 250);
    Grid.ColCount := 1;
    Grid.RowCount := 4;
    Grid.Cells[0, 0] := 'D';
    Grid.Cells[0, 1] := 'B';
    Grid.Cells[0, 2] := 'C';
    Grid.Cells[0, 3] := 'A';
    Check(Grid.SortBy(0, msdAscending), 'Sort rows before invalidating a model range');
    CheckRange(Grid, ModelRange(0, 0, 0, 1), [
      Grid.CellRect(0, 1, True), Grid.CellRect(0, 0, True)]);
  finally
    Grid.Free;
  end;
end;

begin
  WidgetSet.Free;
  Recorder := TRecordingWidgetSet.Create;
  WidgetSet := Recorder;
  for PPI in [96, 144, 192] do
    CheckGrid(PPI);
  CheckSortedRows;
  CheckEmptyAxes;
  WriteLn('PASS: cell, range, row and column invalidation, spans, zones, hidden and sorted rows at 96/144/192 DPI');
end.
