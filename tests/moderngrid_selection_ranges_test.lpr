program ModernGridSelectionRangesTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, Types, Controls, LCLType, ModernGrid;

type
  TSelectionGrid = class(TModernGrid)
    procedure DragSelection(AStartColumn, AStartRow, AEndColumn, AEndRow: Integer;
      AShift: TShiftState);
  end;

  TSelectionObserver = class
    ChangeCount: Integer;
    procedure SelectionChanged(Sender: TObject);
  end;

procedure TSelectionGrid.DragSelection(AStartColumn, AStartRow, AEndColumn,
  AEndRow: Integer; AShift: TShiftState);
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

procedure TSelectionObserver.SelectionChanged(Sender: TObject);
begin
  Inc(ChangeCount);
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

function Selection(ALeftColumn, ATopRow, ARightColumn,
  ABottomRow: Integer): TModernGridSelection;
begin
  Result.LeftColumn := ALeftColumn;
  Result.TopRow := ATopRow;
  Result.RightColumn := ARightColumn;
  Result.BottomRow := ABottomRow;
end;

var
  Grid: TSelectionGrid;
  Observer: TSelectionObserver;
  Ranges: TModernGridSelectionArray;
  Endpoints: TModernGridSelectionEndpoints;
  Snapshot, Restored: TModernGridSelectionEndpointsArray;
  ActiveIndex: Integer;
  Matches, ProjectedColumns, ProjectedRows: TIntegerDynArray;
  Bounds: TModernGridSelection;
  I, BeforeChanges: Integer;
  FirstRowID, SecondRowID: Integer;
  ActualTSV: string;
begin
  Grid := TSelectionGrid.Create(nil);
  Observer := TSelectionObserver.Create;
  try
    Grid.SetBounds(0, 0, 640, 360);
    Grid.Options := Grid.Options + [mgoMultiSelect, mgoSelectionFill];
    Grid.OnSelectionChanged := @Observer.SelectionChanged;
    for I := 0 to 2 do Grid.Columns.Add;
    for I := 0 to 4 do
    begin
      Grid.Rows.Add;
      Grid.Cell[0, I].Value := 'row' + IntToStr(I);
      Grid.Cell[1, I].Value := 'value' + IntToStr(I);
      Grid.Cell[2, I].Value := 'tail' + IntToStr(I);
    end;

    Check(not Grid.TryGetActiveSelectionRange(Endpoints) and
      (Endpoints.AnchorColumn = -1) and (Endpoints.AnchorRow = -1) and
      (Endpoints.ActiveColumn = -1) and (Endpoints.ActiveRow = -1) and not Endpoints.Visual,
      'No active selection returns sentinel coordinates');
    Check(not Grid.TryGetSelectionRange(0, Endpoints) and (Endpoints.AnchorColumn = -1),
      'Index zero fails when there are no ranges');
    Check(Grid.GetSelectionVisualCellCount = 0, 'Empty selection has an empty union');
    Snapshot := Grid.GetSelectionRangeEndpoints(ActiveIndex);
    Check((Length(Snapshot) = 0) and (ActiveIndex = -1), 'Empty list has no active index');
    Check(Grid.TrySelectRange(Selection(2, 4, 0, 1)), 'Select a reversed model range');
    BeforeChanges := Observer.ChangeCount;
    Check(Grid.TryGetActiveSelectionRange(Endpoints) and
      (Endpoints.AnchorColumn = 2) and (Endpoints.AnchorRow = 4) and
      (Endpoints.ActiveColumn = 0) and (Endpoints.ActiveRow = 1) and not Endpoints.Visual and
      (Observer.ChangeCount = BeforeChanges), 'The query keeps model endpoint orientation and sends no event');

    Grid.Selection := Selection(0, 0, 0, 1);
    BeforeChanges := Observer.ChangeCount;
    Grid.AddSelectionRange(Selection(2, 3, 2, 4));
    Check(Length(Grid.SelectionRanges) = 2,
      'Adding a range retains the existing range');
    Check((Grid.SelectedColumn = 2) and (Grid.SelectedRow = 4),
      'The last range owns the active cell');
    Check(Grid.IsCellSelected(0, 0) and Grid.IsCellSelected(0, 1) and
      Grid.IsCellSelected(2, 3) and Grid.IsCellSelected(2, 4) and
      not Grid.IsCellSelected(1, 2), 'Selection is the union of disjoint ranges');
    Check(Grid.GetSelectionVisualCellCount = 4, 'Disjoint ranges count once per visible cell');
    Check(Grid.IsCellInSelectionRange(0, 1, 0) and not Grid.IsCellInSelectionRange(0, 1, 1) and
      Grid.IsCellInSelectionRange(2, 3, 1) and not Grid.IsCellInSelectionRange(2, 3, 0) and
      not Grid.IsCellInSelectionRange(0, 1, -1) and not Grid.IsCellInSelectionRange(0, 1, 2) and
      not Grid.IsCellInSelectionRange(-1, 1, 0) and not Grid.IsCellInSelectionRange(0, -1, 0),
      'Indexed membership distinguishes disjoint ranges and rejects invalid indices');
    Check(Observer.ChangeCount = BeforeChanges + 1,
      'Adding a range sends one selection notification');
    BeforeChanges := Observer.ChangeCount;
    Check(Grid.TryGetSelectionRange(0, Endpoints) and
      (Endpoints.AnchorColumn = 0) and (Endpoints.AnchorRow = 0) and
      (Endpoints.ActiveColumn = 0) and (Endpoints.ActiveRow = 1) and not Endpoints.Visual,
      'Index zero returns the additional range');
    Check(Grid.TryGetSelectionRange(1, Endpoints) and
      (Endpoints.AnchorColumn = 2) and (Endpoints.AnchorRow = 3) and
      (Endpoints.ActiveColumn = 2) and (Endpoints.ActiveRow = 4),
      'The active range is last');
    Snapshot := Grid.GetSelectionRangeEndpoints(ActiveIndex);
    Check((Length(Snapshot) = 2) and (ActiveIndex = 1) and
      (Snapshot[0].AnchorColumn = 0) and (Snapshot[0].ActiveRow = 1) and
      (Snapshot[1].AnchorColumn = 2) and (Snapshot[1].ActiveRow = 4) and
      (Observer.ChangeCount = BeforeChanges), 'Snapshot returns ordered ranges without notification');
    Check(not Grid.TryGetSelectionRange(-1, Endpoints) and
      not Grid.TryGetSelectionRange(2, Endpoints) and (Endpoints.AnchorColumn = -1) and
      (Endpoints.AnchorRow = -1) and (Endpoints.ActiveColumn = -1) and
      (Endpoints.ActiveRow = -1) and not Endpoints.Visual and
      (Observer.ChangeCount = BeforeChanges), 'Invalid indices reset the output without notifying');
    ActualTSV := Grid.SelectionAsTSV;
    Check(ActualTSV =
      'row0' + #9 + '' + #9 + '' + #13#10 +
      'row1' + #9 + '' + #9 + '' + #13#10 +
      '' + #9 + '' + #9 + '' + #13#10 +
      '' + #9 + '' + #9 + 'tail3' + #13#10 +
      '' + #9 + '' + #9 + 'tail4',
      'Export preserves the rectangular layout and leaves gaps blank');

    Grid.DeleteSelectionRange(0);
    Check((Length(Grid.SelectionRanges) = 1) and
      not Grid.IsCellSelected(0, 0) and Grid.IsCellSelected(2, 3),
      'Deleting a range leaves the active range intact');
    Check((Length(Snapshot) = 2) and (Snapshot[0].ActiveRow = 1),
      'Subsequent deletion does not mutate the snapshot');

    Grid.Selection := Selection(0, 0, 0, 0);
    Grid.DragSelection(0, 0, 1, 1, []);
    Check(Grid.SortBy(1, msdDescending), 'Sort while a visual range is selected');
    Check((Grid.SelectedRow = 1) and (Grid.ViewRowIndex(Grid.SelectedRow) = 3) and
      Grid.IsCellSelected(0, 0) and Grid.IsCellSelected(0, 1) and
      not Grid.IsCellSelected(0, 2),
      'Visual range endpoints follow row identities through sorting');
    Check(Grid.TryGetActiveSelectionRange(Endpoints) and Endpoints.Visual and
      (Endpoints.AnchorColumn = 0) and (Endpoints.AnchorRow = 0) and
      (Endpoints.ActiveColumn = 1) and (Endpoints.ActiveRow = 1),
      'A sorted visual selection reports its storage endpoints and visual mode');
    Check(Grid.ClearSort, 'Clear sort after identity selection test');

    Grid.ClearSelectionRanges;
    SetLength(Ranges, 2);
    Ranges[0] := Selection(0, 0, 0, 1);
    Ranges[1] := Selection(2, 3, 2, 4);
    Grid.SelectionRanges := Ranges;
    Check(Grid.SetTextFilter(0, mtfEquals, 'row1'),
      'Filter while ranges are selected');
    Check((Length(Grid.SelectionRanges) = 2) and
      Grid.IsCellSelected(0, 1),
      'An additional range remains available while its other endpoint is filtered');
    Check(Grid.TryGetSelectionRange(0, Endpoints) and
      (Endpoints.AnchorRow = 0) and (Endpoints.ActiveRow = 1),
      'A filtered endpoint retains the same range index and storage identity');
    Check(not Grid.IsCellInSelectionRange(0, 0, 0) and Grid.IsCellInSelectionRange(0, 1, 0),
      'Filtered cells are excluded from indexed membership');
    Check(Length(Grid.GetCellSelectionRangeIndices(0, 0)) = 0,
      'Batch membership excludes filtered rows');
    Check(Grid.GetSelectionVisualCellCount = 2, 'Filtered rows are excluded from the union');
    Check(Grid.TryGetSelectionRangeVisualBounds(0, Bounds) and
      (Bounds.LeftColumn = 0) and (Bounds.RightColumn = 0) and
      (Bounds.TopRow = 0) and (Bounds.BottomRow = 0),
      'Model range bounds use the remaining filtered projection');
    Check(Grid.TryGetSelectionRangeVisualIndices(0, ProjectedColumns, ProjectedRows) and
      (Length(ProjectedRows) = 1) and (ProjectedRows[0] = 0) and
      (Length(ProjectedColumns) = 1) and (ProjectedColumns[0] = 0),
      'Projected indices include the surviving rows after filtering');
    Check(Grid.GetSelectionRangeVisualCellCount(0) = 1, 'Filtered rows do not count');
    Check(not Grid.TryGetSelectionRangeVisualBounds(-1, Bounds) and
      (Bounds.LeftColumn = -1) and (Bounds.RightColumn = -1) and
      (Bounds.TopRow = -1) and (Bounds.BottomRow = -1), 'Invalid range resets visual bounds');
    Check(Grid.ClearFilters, 'Clear filter after identity selection test');
    Check(Grid.IsCellSelected(0, 0) and Grid.IsCellSelected(0, 1),
      'The additional range is restored when its filtered endpoint returns');

    Grid.ClearSelectionRanges;
    Grid.Selection := Selection(0, 0, 0, 0);
    Grid.DragSelection(1, 1, 2, 3, [ssCtrl]);
    Check((Length(Grid.SelectionRanges) = 2) and
      Grid.IsCellSelected(0, 0) and Grid.IsCellSelected(1, 1) and
      Grid.IsCellSelected(2, 3) and not Grid.IsCellSelected(0, 2),
      'Ctrl-drag adds a separate visual range');
    Grid.DeleteSelectionRange(0);
    Check(not Grid.IsCellSelected(0, 0) and Grid.IsCellSelected(1, 1),
      'Removing the prior range preserves the Ctrl-drag range');
    Check(Grid.TryAddSelectionRange(Selection(0, 4, 0, 4)) and
      Grid.TryGetSelectionRange(0, Endpoints) and Endpoints.Visual and
      (Endpoints.AnchorColumn = 1) and (Endpoints.AnchorRow = 1) and
      (Endpoints.ActiveColumn = 2) and (Endpoints.ActiveRow = 3),
      'A former active visual range retains orientation and mode when it becomes additional');
    Snapshot := Grid.GetSelectionRangeEndpoints(ActiveIndex);
    Check((Length(Snapshot) = 2) and (ActiveIndex = 1) and Snapshot[0].Visual and
      not Snapshot[1].Visual and (Snapshot[0].AnchorRow = 1) and (Snapshot[0].ActiveRow = 3),
      'Batch query preserves mixed selection modes and oriented indices');
    Check(Grid.TryClearSelection, 'Clear saved mixed selection');
    BeforeChanges := Observer.ChangeCount;
    Check(Grid.TryRestoreSelectionRangeEndpoints(Snapshot, ActiveIndex) and
      (Observer.ChangeCount = BeforeChanges + 1) and (Grid.SelectedRow = 4) and
      Grid.IsCellSelected(2, 3) and not Grid.IsCellSelected(0, 2),
      'Restoration reinstates disjoint coverage and notifies once');
    Restored := Grid.GetSelectionRangeEndpoints(ActiveIndex);
    Check((Length(Restored) = 2) and (ActiveIndex = 1) and Restored[0].Visual and
      not Restored[1].Visual and (Restored[0].AnchorRow = 1) and (Restored[0].ActiveRow = 3),
      'Round trip preserves both selection modes and endpoint orientation');
    Check(Grid.TryRestoreSelectionRangeEndpoints(Snapshot, ActiveIndex) and
      (Observer.ChangeCount = BeforeChanges + 1), 'Identical restoration is silent');

    Ranges[0] := Selection(0, 0, 0, 1);
    Ranges[1] := Selection(2, 3, 2, 4);
    Grid.SelectionRanges := Ranges;
    FirstRowID := Grid.Rows[0].ID;
    SecondRowID := Grid.Rows[1].ID;
    Check(Grid.MoveRow(0, 2), 'Move a selected row');
    Check((Grid.Rows[Grid.SelectionRanges[0].TopRow].ID = SecondRowID) and
      (Grid.Rows[Grid.SelectionRanges[0].BottomRow].ID = FirstRowID),
      'Additional range endpoints follow row identities');
    Check((Grid.SelectedRow = 4) and (Grid.SelectedColumn = 2),
      'The active cell remains separate from the additional ranges');
    Grid.DeleteRow(1);
    Check(Length(Grid.SelectionRanges) = 2,
      'Removing an interior row preserves ranges with surviving endpoints');
    Grid.Selection := Selection(1, 1, 1, 1);
    Check(Length(Grid.SelectionRanges) = 1,
      'Assigning the legacy Selection property replaces all ranges');
    Check(Grid.TryAddSelectionRange(Selection(2, 2, 2, 2)) and
      Grid.TryDeleteSelectionRange(1) and (Length(Grid.SelectionRanges) = 1) and
      not Grid.TryGetActiveSelectionRange(Endpoints) and (Endpoints.ActiveRow = -1),
      'Additional-only selection has no active range');
    Check(Grid.TryGetSelectionRange(0, Endpoints) and
      (Endpoints.AnchorColumn = 1) and (Endpoints.AnchorRow = 1) and
      not Grid.TryGetSelectionRange(1, Endpoints), 'An additional-only selection is still indexed');
    Snapshot := Grid.GetSelectionRangeEndpoints(ActiveIndex);
    Check((Length(Snapshot) = 1) and (ActiveIndex = -1) and (Snapshot[0].ActiveRow = 1),
      'Additional-only snapshot has no active index');
    Check(Grid.TryClearSelection and Grid.TryRestoreSelectionRangeEndpoints(Snapshot, ActiveIndex) and
      (Length(Grid.SelectionRanges) = 1) and Grid.IsCellSelected(1, 1) and
      not Grid.TryGetActiveSelectionRange(Endpoints),
      'Restoration preserves additional-only selection');
    Check(Grid.GetSelectionVisualCellCount = 1, 'An additional-only selection contributes to the union');
    Check(not Grid.TryRestoreSelectionRangeEndpoints(Snapshot, 1) and Grid.IsCellSelected(1, 1),
      'Invalid active index preserves selection');

    Ranges[0] := Selection(1, 1, 1, 1);
    Ranges[1] := Selection(2, 2, 2, 2);
    Grid.SelectionRanges := Ranges;
    BeforeChanges := Observer.ChangeCount;
    Grid.BeginUpdate;
    Grid.Rows.BeginUpdate;
    Grid.Columns.BeginUpdate;
    try
      Grid.Rows.Insert(0);
      Grid.Columns.Insert(0);
      Ranges := Grid.SelectionRanges;
      Check((Length(Ranges) = 2) and (Ranges[0].LeftColumn = 2) and
        (Ranges[0].TopRow = 2) and (Ranges[1].LeftColumn = 3) and
        (Ranges[1].TopRow = 3) and (Grid.SelectedColumn = 3) and
        (Grid.SelectedRow = 3) and (Observer.ChangeCount = BeforeChanges),
        'Indexed insertion updates all range identities inside collection batches');
    finally
      Grid.Columns.EndUpdate;
      Grid.Rows.EndUpdate;
      Grid.EndUpdate;
    end;
    Check(Observer.ChangeCount = BeforeChanges + 1,
      'Indexed insertion coalesces selection notifications in a grid batch');

    Grid.Cells[1, 0] := 'a';
    Grid.Cells[1, 1] := 'c';
    Grid.Cells[1, 2] := 'd';
    Grid.Cells[1, 3] := 'b';
    Grid.Cells[1, 4] := 'e';
    Check(Grid.SortBy(1, msdAscending), 'Set up noncontiguous model indices in the visual range');
    Grid.DragSelection(0, 0, 1, 3, []);
    BeforeChanges := Observer.ChangeCount;
    Check(Grid.IsCellInSelectionRange(1, 3, 0) and not Grid.IsCellInSelectionRange(1, 1, 0) and
      (Observer.ChangeCount = BeforeChanges), 'Membership follows sorted visual order without notifying');
    Matches := Grid.GetCellSelectionRangeIndices(1, 3);
    Check((Length(Matches) = 1) and (Matches[0] = 0) and
      (Length(Grid.GetCellSelectionRangeIndices(1, 1)) = 0),
      'Batch membership also follows the sorted visual projection');
    Check(Grid.TryGetSelectionRangeVisualBounds(0, Bounds) and
      (Bounds.LeftColumn = 0) and (Bounds.RightColumn = 1) and
      (Bounds.TopRow = 0) and (Bounds.BottomRow = 1) and
      (Observer.ChangeCount = BeforeChanges), 'Visual range bounds use the projected endpoints');
    Check(Grid.TryGetSelectionRangeVisualIndices(0, ProjectedColumns, ProjectedRows) and
      (Length(ProjectedColumns) = 2) and (ProjectedColumns[1] = 1) and
      (Length(ProjectedRows) = 2) and (ProjectedRows[0] = 0) and (ProjectedRows[1] = 1) and
      (Observer.ChangeCount = BeforeChanges), 'Visual ranges return consecutive projection indices');
    Check(Grid.TrySelectRange(Selection(0, 0, 1, 1)) and
      Grid.TryGetSelectionRangeVisualBounds(0, Bounds) and (Bounds.TopRow = 0) and
      (Bounds.BottomRow = 2) and not Grid.IsCellInSelectionRange(1, 3, 0),
      'Projected model bounds can surround a gap');
    Grid.Columns[1].FreezeSide := mfsRight;
    Check(Grid.TryGetSelectionRangeVisualBounds(0, Bounds) and
      (Bounds.LeftColumn = 0) and (Bounds.RightColumn = 3),
      'Frozen columns use their indices in the full visual order');
    Check(Grid.TryGetSelectionRangeVisualIndices(0, ProjectedColumns, ProjectedRows) and
      (Length(ProjectedColumns) = 2) and (ProjectedColumns[0] = 0) and (ProjectedColumns[1] = 3) and
      (Length(ProjectedRows) = 2) and (ProjectedRows[0] = 0) and (ProjectedRows[1] = 2),
      'Projected model indices skip both the frozen-column and sorted-row gaps');
    Check(Grid.GetSelectionRangeVisualCellCount(0) = 4,
      'Cell count excludes gaps on both projected axes');
    Grid.Columns[1].FreezeSide := mfsNone;
    Grid.Options := Grid.Options + [mgoRowSelect];
    Check(Grid.TryGetSelectionRangeVisualBounds(0, Bounds) and (Bounds.RightColumn = 3),
      'Row selection spans all visible columns');
    Check(Grid.TryGetSelectionRangeVisualIndices(0, ProjectedColumns, ProjectedRows) and
      (Length(ProjectedColumns) = 4) and (ProjectedColumns[3] = 3),
      'Row selection lists every visible column');
    Check(Grid.GetSelectionRangeVisualCellCount(0) = 8,
      'Row selection counts all visible columns for the projected rows');
    Grid.Options := Grid.Options - [mgoRowSelect];
    Check(Grid.ClearSort, 'Clear sort before merging');
    Check(Grid.MergeRange(Selection(1, 1, 2, 2)) and
      Grid.TrySelectCell(1, 1), 'Select the anchor of a two-dimensional merge');
    Check(Grid.IsCellInSelectionRange(2, 2, 0) and not Grid.IsCellInSelectionRange(3, 2, 0),
      'A covered member uses the anchor for membership');
    Check(Grid.GetSelectionRangeVisualCellCount(0) = 1, 'A merged cell counts once');
    Check(Grid.TrySelectRange(Selection(0, 0, 2, 2)), 'Select a range ending at a covered member');
    Check(Grid.GetSelectionRangeVisualCellCount(0) = 4,
      'The range follows the merge anchor even when its footprint extends beyond the endpoints');
    Check(Grid.TrySelectRange(Selection(1, 1, 3, 3)) and
      (Grid.GetSelectionRangeVisualCellCount(0) = 6), 'The merged footprint adds no extra cells');
    Grid.Columns[2].Visible := False;
    Check(Grid.GetSelectionRangeVisualCellCount(0) = 5,
      'Hiding a covered column removes only its unmerged slot');
    Grid.Columns[2].Visible := True;
    Check(Grid.TrySetSelectionRanges([Selection(0, 0, 1, 1), Selection(3, 3, 3, 3),
      Selection(1, 1, 3, 2)]), 'Set up overlapping ranges separated by a nonmatch');
    BeforeChanges := Observer.ChangeCount;
    Matches := Grid.GetCellSelectionRangeIndices(2, 2);
    Check((Length(Matches) = 2) and (Matches[0] = 0) and (Matches[1] = 2) and
      (Observer.ChangeCount = BeforeChanges), 'Merged member returns every match in selection order');
    Check((Grid.GetSelectionVisualCellCount = 7) and (Observer.ChangeCount = BeforeChanges),
      'Overlapping ranges count the shared merge once and send no notification');
    Grid.Columns[2].Visible := False;
    Check(Grid.GetSelectionVisualCellCount = 7, 'A hidden covered-only column adds no count');
    Grid.Columns[2].Visible := True;
    Matches := Grid.GetCellSelectionRangeIndices(3, 3);
    Check((Length(Matches) = 1) and (Matches[0] = 1), 'Nonoverlap returns only its index');
    Check((Length(Grid.GetCellSelectionRangeIndices(-1, 0)) = 0) and
      (Length(Grid.GetCellSelectionRangeIndices(0, 4)) = 0), 'Invalid cells and gaps return an empty array');
    Check(Grid.TrySelectCell(1, 1), 'Restore a single range for the hidden cell checks');
    Grid.Columns[2].Visible := False;
    Check(not Grid.IsCellInSelectionRange(2, 2, 0) and Grid.IsCellInSelectionRange(1, 1, 0),
      'Hidden cells are excluded before resolving the anchor');
    Check(Length(Grid.GetCellSelectionRangeIndices(2, 2)) = 0,
      'Batch membership excludes hidden covered cells');
    Check(Grid.TrySetSelectionRanges([Selection(3, 4, 3, 4), Selection(0, 0, 0, 0)]),
      'Set up an additional range with one column');
    Grid.Columns[3].Visible := False;
    Check(not Grid.TryGetSelectionRangeVisualBounds(0, Bounds) and (Bounds.LeftColumn = -1) and
      (Bounds.TopRow = -1), 'A model range with no visible columns has no visual bounds');

    Check(Grid.UnmergeRange(Selection(1, 1, 2, 2)), 'Remove the merge before filtering');
    Grid.Cells[0, 0] := 'visible';
    Grid.Cells[0, 4] := 'visible';
    Check(Grid.SetTextFilter(0, mtfEquals, 'visible'), 'Filter one visual endpoint');
    Endpoints.AnchorColumn := 0;
    Endpoints.AnchorRow := 0;
    Endpoints.ActiveColumn := 0;
    Endpoints.ActiveRow := 3;
    Endpoints.Visual := True;
    Check(Grid.TryRestoreSelectionRangeEndpoints([Endpoints], -1) and
      not Grid.TryGetSelectionRangeVisualBounds(0, Bounds),
      'A visual range with a filtered endpoint has no visual bounds');
    Check(not Grid.TryGetSelectionRangeVisualIndices(0, ProjectedColumns, ProjectedRows) and
      (Length(ProjectedColumns) = 0) and (Length(ProjectedRows) = 0) and
      not Grid.TryGetSelectionRangeVisualIndices(-1, ProjectedColumns, ProjectedRows),
      'Unprojectable and invalid ranges clear the output arrays');
    Check((Grid.GetSelectionRangeVisualCellCount(0) = 0) and
      (Grid.GetSelectionRangeVisualCellCount(-1) = 0),
      'Unprojectable and invalid ranges have no visible cells');

    WriteLn('PASS: disjoint ranges, identity, mouse gestures, indexed membership, export and compatibility');
  finally
    Observer.Free;
    Grid.Free;
  end;
end.
