program ModernGridColumnDeleteTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, StdCtrls, Classes, SysUtils, ModernEdit, ModernGrid;

type
  TGridObserver = class
    SelectionChanges, SortChanges, FilterChanges, EditCancellations: Integer;
    RestartEditOnCancel: Boolean;
    CanceledColumn, CanceledRow: Integer;
    CanceledValue: string;
    procedure SelectionChanged(Sender: TObject);
    procedure SortChanged(Sender: TObject);
    procedure FilterChanged(Sender: TObject);
    procedure EditCanceled(Sender: TObject; AColumn, ARow: Integer;
      const AOriginalValue: string);
  end;

procedure TGridObserver.SelectionChanged(Sender: TObject);
begin
  Inc(SelectionChanges);
end;

procedure TGridObserver.SortChanged(Sender: TObject);
begin
  Inc(SortChanges);
end;

procedure TGridObserver.FilterChanged(Sender: TObject);
begin
  Inc(FilterChanges);
end;

procedure TGridObserver.EditCanceled(Sender: TObject; AColumn, ARow: Integer;
  const AOriginalValue: string);
begin
  Inc(EditCancellations);
  CanceledColumn := AColumn;
  CanceledRow := ARow;
  CanceledValue := AOriginalValue;
  if RestartEditOnCancel then
  begin
    RestartEditOnCancel := False;
    TModernGrid(Sender).BeginEdit;
  end;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

procedure SelectCell(AGrid: TModernGrid; AColumn, ARow: Integer);
var
  Selection: TModernGridSelection;
begin
  Selection.LeftColumn := AColumn;
  Selection.RightColumn := AColumn;
  Selection.TopRow := ARow;
  Selection.BottomRow := ARow;
  AGrid.Selection := Selection;
end;

function FindEditor(AGrid: TModernGrid): TModernEdit;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to AGrid.ComponentCount - 1 do
    if AGrid.Components[I] is TModernEdit then
      Exit(TModernEdit(AGrid.Components[I]));
end;

var
  Grid, SortGrid: TModernGrid;
  Observer: TGridObserver;
  ColumnA, ColumnB, ColumnC, ColumnD, NewColumn: TModernColumn;
  Row, ShortRow: TModernRow;
  CellA, CellC, CellD: TModernCell;
  Editor: TModernEdit;
  FilterText: string;
  FilterOperation: TModernTextFilter;
  Selection: TModernGridSelection;
  CountBefore: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Observer := TGridObserver.Create;
  try
    Grid.SetBounds(0, 0, 400, 240);
    Grid.Options := Grid.Options + [mgoEditing];
    ColumnA := Grid.Columns.Add;
    ColumnB := Grid.Columns.Add;
    ColumnC := Grid.Columns.Add;
    ColumnD := Grid.Columns.Add;
    Check(Grid.Columns[1] = ColumnB, 'Initial target column');
    Row := Grid.Rows.Add;
    Row.Cell(0).Value := 'A0';
    Row.Cell(1).Value := 'B0';
    Row.Cell(2).Value := 'C0';
    Row.Cell(3).Value := 'D0';
    ShortRow := Grid.Rows.Add;
    ShortRow.Cell(0).Value := 'short';
    CellA := Row.Cell(0);
    CellC := Row.Cell(2);
    CellD := Row.Cell(3);

    SelectCell(Grid, 3, 0);
    Grid.BeginEdit;
    Editor := FindEditor(Grid);
    Check((Editor <> nil) and Editor.Visible, 'Editor starts on the active column');
    Editor.Text := 'D edited';
    Grid.OnSelectionChanged := @Observer.SelectionChanged;
    Grid.OnEditCanceled := @Observer.EditCanceled;
    Grid.DeleteColumnAt(1);
    Check((Grid.ColCount = 3) and (Grid.Columns[0] = ColumnA) and
      (Grid.Columns[1] = ColumnC) and (Grid.Columns[2] = ColumnD),
      'Delete the requested storage column');
    Check((Row.Cell(0) = CellA) and (Row.Cell(1) = CellC) and
      (Row.Cell(2) = CellD) and (Row.Cell(0).Value = 'A0') and
      (Row.Cell(1).Value = 'C0') and (Row.Cell(2).Value = 'D0'),
      'Remaining cell objects and values follow their columns');
    Check((ShortRow.Cell(0).Value = 'short') and
      (Grid.SelectedColumn = 2) and (Grid.Selection.LeftColumn = 2) and
      (Grid.Selection.RightColumn = 2) and (Editor.Visible) and
      (Editor.Text = 'D edited') and (Observer.SelectionChanges = 1),
      'Selection and editing follow an unaffected column');
    Grid.CommitEdit;
    Check(CellD.Value = 'D edited', 'The shifted editor commits to its original column');

    SelectCell(Grid, 1, 0);
    Grid.BeginEdit;
    Editor := FindEditor(Grid);
    Check((Editor <> nil) and Editor.Visible, 'Editor starts on the column to remove');
    Editor.Text := 'discarded edit';
    Observer.SelectionChanges := 0;
    Grid.DeleteColumnAt(1);
    Check((Grid.ColCount = 2) and (Grid.Columns[1] = ColumnD) and
      (Grid.SelectedColumn = 1) and (Grid.Selection.LeftColumn = 1) and
      (Grid.Selection.RightColumn = 1),
      'Deleting the active column selects the next column and collapses the range');
    Check((Observer.EditCancellations = 1) and (Observer.CanceledColumn = 1) and
      (Observer.CanceledRow = 0) and (Observer.CanceledValue = 'C0') and
      not Editor.Visible and (CellD.Value = 'D edited') and
      (Observer.SelectionChanges = 1),
      'The removed column edit is canceled and selection change is reported once');

    SelectCell(Grid, 1, 0);
    Grid.BeginEdit;
    Editor := FindEditor(Grid);
    Observer.RestartEditOnCancel := True;
    try
      Grid.DeleteColumnAt(1);
      raise Exception.Create('Expected restarted edit to prevent deletion');
    except
      on E: EInvalidOperation do
        Check((Grid.ColCount = 2) and (Grid.Columns[1] = ColumnD) and
          (Editor <> nil) and Editor.Visible,
          'A callback-created edit leaves the target column intact');
    end;
    Grid.CancelEdit;

    CountBefore := Grid.ColCount;
    try
      Grid.DeleteColumnAt(-1);
      raise Exception.Create('Expected negative column index failure');
    except
      on E: ERangeError do Check(Grid.ColCount = CountBefore,
        'Negative index preserves columns');
    end;
    try
      Grid.DeleteColumnAt(CountBefore);
      raise Exception.Create('Expected out-of-range column index failure');
    except
      on E: ERangeError do Check(Grid.ColCount = CountBefore,
        'Out-of-range index preserves columns');
    end;
    Grid.DeleteColumnAt(1);
    Check((Grid.ColCount = 1) and (Grid.SelectedColumn = 0),
      'Deleting the active last column falls back to the remaining column');
    Grid.DeleteColumnAt(0);
    Selection := Grid.Selection;
    Check((Grid.ColCount = 0) and (Grid.SelectedColumn = -1) and
      (Grid.SelectedRow = -1) and (Selection.LeftColumn = -1) and
      (Selection.TopRow = -1) and (Selection.RightColumn = -1) and
      (Selection.BottomRow = -1),
      'Deleting the final visible column clears the selection');
  finally
    Grid.Free;
    Observer.Free;
  end;

  SortGrid := TModernGrid.Create(nil);
  Observer := TGridObserver.Create;
  try
    ColumnA := SortGrid.Columns.Add;
    ColumnB := SortGrid.Columns.Add;
    ColumnC := SortGrid.Columns.Add;
    ColumnD := SortGrid.Columns.Add;
    Check(SortGrid.Columns[1] = ColumnB, 'Initial sort/filter target column');
    Row := SortGrid.Rows.Add;
    Row.Cell(0).Value := 'keep';
    Row.Cell(1).Value := 'b0';
    Row.Cell(2).Value := '3';
    Row.Cell(3).Value := 'd0';
    Row := SortGrid.Rows.Add;
    Row.Cell(0).Value := 'drop';
    Row.Cell(1).Value := 'b1';
    Row.Cell(2).Value := '1';
    Row.Cell(3).Value := 'd1';
    Row := SortGrid.Rows.Add;
    Row.Cell(0).Value := 'keep2';
    Row.Cell(1).Value := 'b2';
    Row.Cell(2).Value := '2';
    Row.Cell(3).Value := 'd2';

    Check(SortGrid.SetTextFilter(1, mtfEquals, 'b0') and
      SortGrid.SortBy(1, msdAscending), 'Set sort and filter on the target column');
    SortGrid.OnSortChanged := @Observer.SortChanged;
    SortGrid.OnFilterChanged := @Observer.FilterChanged;
    SortGrid.DeleteColumnAt(1);
    Check((SortGrid.SortCount = 0) and
      (SortGrid.GetTextFilter(1, FilterText) = mtfNone) and
      (SortGrid.VisibleRowCount = 3) and (Observer.SortChanges = 1) and
      (Observer.FilterChanges = 1),
      'Deleting a sort/filter column clears only its interaction references');

    Check(SortGrid.SetTextFilter(0, mtfContains, 'keep') and
      SortGrid.SortBy(2, msdAscending), 'Set sort and filter on remaining columns');
    NewColumn := SortGrid.InsertColumnAt(1);
    NewColumn.Title := 'Transient';
    SortGrid.OnSortChanged := @Observer.SortChanged;
    SortGrid.OnFilterChanged := @Observer.FilterChanged;
    Observer.SortChanges := 0;
    Observer.FilterChanges := 0;
    SortGrid.DeleteColumnAt(1);
    FilterOperation := SortGrid.GetTextFilter(0, FilterText);
    Check((SortGrid.SortCount = 1) and (SortGrid.SortColumn = 2) and
      (FilterOperation = mtfContains) and (FilterText = 'keep') and
      (SortGrid.VisibleRowCount = 2) and (Observer.SortChanges = 0) and
      (Observer.FilterChanges = 0),
      'Sort and filter on other columns remain associated after deletion');
    Check((SortGrid.Columns[0] = ColumnA) and (SortGrid.Columns[1] = ColumnC) and
      (SortGrid.Columns[2] = ColumnD),
      'Deleting an unrelated inserted column preserves column identities');
  finally
    SortGrid.Free;
    Observer.Free;
  end;

  WriteLn('PASS: column deletion, identity, selection, editing, sort and filters');
end.
