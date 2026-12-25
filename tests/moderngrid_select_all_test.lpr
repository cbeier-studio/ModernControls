program ModernGridSelectAllTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, Controls, Forms, LCLType, SysUtils, ModernEdit, ModernGrid;

type
  TTestGrid = class(TModernGrid)
  public
    function PressSelectAll: Boolean;
  end;

  TEditorAccess = class(TModernEdit)
  public
    procedure PressSelectAll;
  end;

  TObserver = class
    BeforeCount, Changes: Integer;
    Veto, Mutate: Boolean;
    procedure BeforeSelect(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
    procedure SelectionChanged(Sender: TObject);
  end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then
    raise Exception.Create(Description);
end;

function CellRange(Column, Row: Integer): TModernGridSelection;
begin
  Result.LeftColumn := Column;
  Result.RightColumn := Column;
  Result.TopRow := Row;
  Result.BottomRow := Row;
end;

function TTestGrid.PressSelectAll: Boolean;
var
  Key: Word;
begin
  Key := VK_A;
  KeyDown(Key, [ssModifier]);
  Result := Key = 0;
end;

procedure TEditorAccess.PressSelectAll;
var
  Key: Word;
begin
  Key := VK_A;
  KeyDown(Key, [ssModifier]);
  Check(Key = 0, 'Editor consumed its select-all shortcut');
end;

procedure TObserver.BeforeSelect(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
begin
  Inc(BeforeCount);
  Allow := not Veto;
  if Mutate then
    TModernGrid(Sender).Rows.Delete(ARow);
end;

procedure TObserver.SelectionChanged(Sender: TObject);
begin
  Inc(Changes);
end;

var
  Host: TCustomDesignControl;
  Grid: TTestGrid;
  Observer: TObserver;
  Editor: TModernEdit;
  I, C, R, X, Y: Integer;
  Expected: string;
  Merge: TModernGridSelection;
begin
  Host := TCustomDesignControl.Create(nil);
  Observer := TObserver.Create;
  try
    Grid := TTestGrid.Create(Host);
    Grid.Parent := Host;
    Grid.SetBounds(0, 0, 195, 105);
    Check(not Grid.SelectAll, 'An empty grid has nothing to select');
    Grid.ColCount := 4;
    Grid.RowCount := 6;
    for C := 0 to 3 do
      Grid.Columns[C].Width := 65;
    Grid.Columns[0].Visible := False;
    Grid.Columns[3].FreezeSide := mfsLeft;
    for R := 0 to 5 do
    begin
      Grid.Cells[0, R] := 'skip';
      Grid.Cells[1, R] := 'a' + IntToStr(R);
      Grid.Cells[2, R] := 'b' + IntToStr(R);
      Grid.Cells[3, R] := 'c' + IntToStr(R);
    end;
    for R in [1, 3, 5] do
      Grid.Cells[0, R] := 'keep';
    Check(Grid.SetTextFilter(0, mtfEquals, 'keep'), 'Filter setup');
    Check(Grid.SortBy(1, msdDescending), 'Sort setup');
    Grid.Selection := CellRange(2, 3);
    Grid.Options := Grid.Options - [mgoMultiSelect];
    Check(not Grid.PressSelectAll and not Grid.IsCellSelected(3, 5),
      'The shortcut respects the multiselect option');

    Grid.Options := Grid.Options + [mgoMultiSelect, mgoEditing];
    Grid.AddSelectionRange(CellRange(1, 1));
    Grid.AddSelectionRange(CellRange(2, 3));
    Grid.OnSelectionChanged := @Observer.SelectionChanged;
    Grid.OnBeforeSelectCell := @Observer.BeforeSelect;
    X := Grid.HorizontalScrollPosition;
    Y := Grid.VerticalScrollPosition;
    Grid.MarkClean;
    Check(Grid.PressSelectAll, 'Grid handles the select-all shortcut');
    Check((Grid.SelectedColumn = 2) and (Grid.SelectedRow = 3) and
      (Grid.HorizontalScrollPosition = X) and (Grid.VerticalScrollPosition = Y),
      'An existing active cell and viewport are preserved');
    Check((Length(Grid.SelectionRanges) = 2) and (Observer.Changes = 1) and
      (Observer.BeforeCount = 0) and not Grid.Modified, 'Select-all replaces earlier ranges once');
    for R := 0 to 5 do
      for C := 0 to 3 do
        Check(Grid.IsCellSelected(C, R) = ((C > 0) and Odd(R)),
          'Only visible rows and columns are selected, including cells outside the viewport');
    Expected := 'c5'#9'a5'#9'b5'#13#10'c3'#9'a3'#9'b3'#13#10'c1'#9'a1'#9'b1';
    Check(Grid.SelectionAsTSV = Expected, 'TSV follows the sorted projection and frozen column order');
    Check(Grid.SelectAll and (Observer.Changes = 1), 'Repeated select-all is idempotent');

    Grid.Selection := CellRange(2, 3);
    Grid.BeginEdit;
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernEdit) and TModernEdit(Grid.Components[I]).Visible then
        Editor := TModernEdit(Grid.Components[I]);
    Check(Editor <> nil, 'Open the inline text editor');
    Editor.SelLength := 0;
    TEditorAccess(Editor).PressSelectAll;
    Check((Editor.SelLength = Length(Editor.Text)) and not Grid.PressSelectAll and
      not Grid.IsCellSelected(3, 5), 'Select-all stays in the editor during editing');
    Grid.CancelEdit;

    Grid.ClearSelectionRanges;
    Observer.Veto := True;
    Check(not Grid.SelectAll and (Grid.SelectedRow = -1), 'Veto preserves an empty selection');
    Observer.Veto := False;
    Check(Grid.SelectAll and (Grid.SelectedColumn = 3) and (Grid.SelectedRow = 5),
      'An empty selection chooses the first visual cell');

    Grid.ClearSelectionRanges;
    Observer.Mutate := True;
    Check(not Grid.SelectAll and (Grid.RowCount = 5) and not Grid.IsCellSelected(3, 1),
      'A structural mutation in the veto callback cancels select-all');
    Observer.Mutate := False;
    Check(Grid.ClearSort and Grid.ClearFilters, 'Clear the projection before merging');
    Merge := CellRange(1, 0);
    Merge.RightColumn := 2;
    Merge.BottomRow := 1;
    Check(Grid.MergeRange(Merge), 'Create a rectangular merge');
    Grid.Options := Grid.Options + [mgoRowSelect];
    Check(Grid.SelectAll and Grid.IsCellSelected(2, 1) and Grid.IsCellSelected(3, 4) and
      not Grid.IsCellSelected(0, 4), 'Selection includes covered positions and works in row mode');
    for C := 1 to 3 do
    begin
      if C = 1 then
        Check(Grid.UnmergeRange(Merge), 'Remove the merge before hiding its anchor');
      Grid.Columns[C].Visible := False;
    end;
    Check(not Grid.SelectAll, 'A projection with no visible columns has nothing to select');
    WriteLn('PASS: select-all, projection, active cell, callbacks, TSV and editor shortcut');
  finally
    Host.Free;
    Observer.Free;
  end;
end.
