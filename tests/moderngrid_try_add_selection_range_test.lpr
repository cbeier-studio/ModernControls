program ModernGridTryAddSelectionRangeTest;
{$mode objfpc}{$H+}

uses Interfaces, SysUtils, ModernGrid, ModernMemo;

type
  TObserver = class
    Calls, Changes, LastColumn, LastRow: Integer;
    Veto, Mutate, RejectEdit: Boolean;
    procedure BeforeSelect(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
    procedure SelectionChanged(Sender: TObject);
    procedure ValidateEdit(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
  end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then
    raise Exception.Create(AMessage);
end;

function CellRange(AFirstColumn, AFirstRow, ALastColumn, ALastRow: Integer): TModernGridSelection;
begin
  Result.LeftColumn := AFirstColumn;
  Result.TopRow := AFirstRow;
  Result.RightColumn := ALastColumn;
  Result.BottomRow := ALastRow;
end;

procedure TObserver.BeforeSelect(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
var
  Grid: TModernGrid;
begin
  Grid := TModernGrid(Sender);
  Inc(Calls);
  LastColumn := AColumn;
  LastRow := ARow;
  Allow := not Veto;
  Check(not Grid.TryAddSelectionRange(CellRange(0, 0, 0, 0)), 'Recursive selection is rejected');
  if Mutate then
    Grid.Columns[AColumn].Visible := False;
end;

procedure TObserver.SelectionChanged(Sender: TObject);
begin
  Inc(Changes);
end;

procedure TObserver.ValidateEdit(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Accept := not RejectEdit;
end;

var
  Grid: TModernGrid;
  Observer: TObserver;
  Target: TModernGridSelection;
  I: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Observer := TObserver.Create;
  try
    Grid.SetBounds(0, 0, 300, 150);
    Grid.ColCount := 4;
    Grid.RowCount := 25;
    Grid.Options := Grid.Options + [mgoEditing, mgoMultiSelect];
    Grid.SelectionRanges := [CellRange(0, 0, 0, 0), CellRange(1, 1, 1, 1)];
    Grid.OnBeforeSelectCell := @Observer.BeforeSelect;
    Grid.OnSelectionChanged := @Observer.SelectionChanged;
    Grid.Columns[2].Visible := False;
    Check(not Grid.TryAddSelectionRange(CellRange(-1, -1, -1, -1)) and
      not Grid.TryAddSelectionRange(CellRange(0, 0, 3, 25)) and
      not Grid.TryAddSelectionRange(CellRange(2, 0, 3, 2)) and (Observer.Calls = 0),
      'Invalid or hidden endpoints are rejected before the veto callback');
    Observer.Veto := True;
    Target := CellRange(0, 0, 3, 24);
    Check(not Grid.TryAddSelectionRange(Target) and (Length(Grid.SelectionRanges) = 2) and
      (Observer.Changes = 0), 'Veto preserves the disjoint selection');
    Observer.Veto := False;
    Observer.Mutate := True;
    Check(not Grid.TryAddSelectionRange(Target) and (Length(Grid.SelectionRanges) = 2),
      'Schema mutation rejects the pending selection');
    Observer.Mutate := False;
    Grid.Columns[3].Visible := True;
    Check(Grid.TryAddSelectionRange(Target) and (Length(Grid.SelectionRanges) = 3) and
      (Grid.SelectedColumn = 3) and (Grid.SelectedRow = 24) and
      Grid.IsCellSelected(1, 8) and (Grid.VerticalScrollPosition > 0) and
      (Observer.Changes = 1), 'Addition retains ranges and reveals the active endpoint');
    Check(Grid.TryAddSelectionRange(Target) and (Observer.Changes = 1), 'An unchanged range is accepted silently');

    Check(Grid.IsCellSelected(0, 0) and Grid.IsCellSelected(1, 1),
      'Both previous ranges remain selected');
    Check(Grid.TryAddSelectionRange(CellRange(0, 0, 0, 0)) and
      (Length(Grid.SelectionRanges) = 3) and (Grid.SelectedColumn = 0) and
      (Grid.SelectedRow = 0), 'An existing range is promoted without duplication');
    Check(Grid.TryClearSelection, 'Clear the selection before projection checks');
    Grid.Cells[0, 1] := 'keep';
    Grid.Cells[0, 6] := 'keep';
    Check(Grid.SetTextFilter(0, mtfEquals, 'keep'), 'Filter setup');
    Check(not Grid.TryAddSelectionRange(CellRange(0, 0, 1, 6)) and
      Grid.TryAddSelectionRange(CellRange(1, 6, 0, 1)) and (Grid.SelectedRow = 1),
      'Filtered endpoints are rejected and reversed endpoints retain their roles');
    Check(Grid.ClearFilters, 'Filter reset');

    Check(Grid.MergeRange(CellRange(0, 2, 1, 3)), 'Merge setup');
    Check(Grid.TryAddSelectionRange(CellRange(3, 6, 1, 3)) and
      (Grid.SelectedColumn = 0) and (Grid.SelectedRow = 2) and
      (Observer.LastColumn = 0) and (Observer.LastRow = 2),
      'Merged endpoint resolves to the anchor for selection and veto');
    Check(Grid.TryAddSelectionRange(CellRange(3, 10, 3, 11)) and
      Grid.IsCellSelected(0, 2) and Grid.IsCellSelected(3, 11) and
      not Grid.IsCellSelected(1, 8), 'Disjoint ranges preserve the gap');
    Grid.Columns[0].EditorKind := mcekMemo;
    Grid.OnValidateEdit := @Observer.ValidateEdit;
    Check(Grid.TryAddSelectionRange(CellRange(0, 0, 0, 0)) and Grid.TryBeginEdit,
      'Pending edit setup');
    Observer.Changes := 0;
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernMemo) and TModernMemo(Grid.Components[I]).Visible then
        TModernMemo(Grid.Components[I]).Text := 'edited';
    Observer.RejectEdit := True;
    Check(not Grid.TryAddSelectionRange(Target) and (Grid.SelectedRow = 0) and
      (Grid.Cells[0, 0] = '') and (Length(Grid.SelectionRanges) = 4) and
      (Observer.Changes = 0), 'Rejected edit preserves all ranges and the value');
    Observer.RejectEdit := False;
    Check(Grid.TryAddSelectionRange(Target) and (Grid.SelectedRow = 24) and
      (Grid.Cells[0, 0] = 'edited') and (Length(Grid.SelectionRanges) = 5) and
      (Observer.Changes = 1), 'Accepted edit commits and adds the range');
    WriteLn('PASS: adding ranges, promotion, veto, mutation and pending edits');
  finally
    Grid.Free;
    Observer.Free;
  end;
end.
