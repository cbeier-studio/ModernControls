program ModernGridSelectionTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, Types, Controls, ModernGrid;

type
  TSelectionGrid = class(TModernGrid)
    procedure Gesture(AStartColumn, AStartRow, AEndColumn, AEndRow: Integer;
      AShift: TShiftState);
  end;

procedure TSelectionGrid.Gesture(AStartColumn, AStartRow, AEndColumn, AEndRow: Integer;
  AShift: TShiftState);
var
  StartRect, EndRect: TRect;
begin
  StartRect := DataCellRect(AStartColumn, AStartRow);
  EndRect := DataCellRect(AEndColumn, AEndRow);
  MouseDown(mbLeft, AShift, StartRect.Left + 5, StartRect.Top + 5);
  if (AStartColumn <> AEndColumn) or (AStartRow <> AEndRow) then
    MouseMove(AShift + [ssLeft], EndRect.Left + 5, EndRect.Top + 5);
  MouseUp(mbLeft, AShift, EndRect.Left + 5, EndRect.Top + 5);
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

var
  Grid: TSelectionGrid;
  I: Integer;
  Expected: string;
begin
  Grid := TSelectionGrid.Create(nil);
  try
    Grid.SetBounds(0, 0, 640, 360);
    Grid.Options := Grid.Options + [mgoMultiSelect, mgoEditing];
    for I := 0 to 3 do Grid.Columns.Add;
    Grid.Columns[2].FreezeSide := mfsLeft;
    Grid.Columns[2].DataType := mcdBoolean;
    Grid.Columns[3].FreezeSide := mfsRight;
    for I := 0 to 3 do
    begin
      Grid.Rows.Add;
      Grid.Cell[0, I].Value := 'a' + IntToStr(I);
      Grid.Cell[1, I].Value := 'b' + IntToStr(I);
      Grid.Cell[2, I].Value := 'false';
    end;
    Grid.Cell[3, 2].Value := 'A';
    Grid.Cell[3, 0].Value := 'B';
    Grid.Cell[3, 1].Value := 'C';
    Check(Grid.SetTextFilter(3, mtfIsNotEmpty, ''), 'filter setup');
    Check(Grid.SortBy(3, msdAscending), 'sort setup');

    Grid.Gesture(2, 2, 1, 0, []);
    Check((Grid.SelectedColumn = 1) and (Grid.SelectedRow = 0), 'drag moves the active cell');
    Check(Grid.IsCellSelected(0, 2) and not Grid.IsCellSelected(0, 1) and
      not Grid.IsCellSelected(3, 0), 'drag uses visual column and row bounds');
    Expected := 'false' + #9 + 'a2' + #9 + 'b2' + #13#10 + 'false' + #9 + 'a0' + #9 + 'b0';
    Check(Grid.SelectionAsTSV = Expected, 'clipboard exports the dragged rectangle');
    Grid.Gesture(1, 1, 1, 1, [ssShift]);
    Check(Grid.IsCellSelected(2, 2) and Grid.IsCellSelected(0, 1),
      'Shift-click extends from the original anchor');
    Check(not Grid.IsCellSelected(0, 3), 'filtered row remains excluded');
    Check(Grid.Cell[2, 2].Value = 'false', 'dragging from a checkbox does not toggle it');
    Grid.Gesture(2, 2, 2, 2, []);
    Check(Grid.Cell[2, 2].Value = 'true', 'click still toggles the checkbox');
    Check(not Grid.IsCellSelected(0, 2), 'plain click replaces the range');
    WriteLn('PASS: mouse drag, Shift-click, visual range, clipboard and boolean click');
  finally
    Grid.Free;
  end;
end.
