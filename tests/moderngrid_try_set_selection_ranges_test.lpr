program ModernGridTrySetSelectionRangesTest;
{$mode objfpc}{$H+}

uses Interfaces, SysUtils, ModernGrid, ModernMemo;

type
  TObserver = class
    BeforeCalls, Changes, LastColumn, LastRow: Integer;
    Veto, RejectEdit, HideEndpointOnCommit, HideActiveOnCommit: Boolean;
    procedure BeforeSelect(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
    procedure SelectionChanged(Sender: TObject);
    procedure ValidateEdit(Sender: TObject; AColumn, ARow: Integer; var AValue: string; var Accept: Boolean);
    procedure CellEdited(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
  end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then
    raise Exception.Create(AMessage);
end;

function SingleCell(AColumn, ARow: Integer): TModernGridSelection;
begin
  Result.LeftColumn := AColumn;
  Result.RightColumn := AColumn;
  Result.TopRow := ARow;
  Result.BottomRow := ARow;
end;

procedure TObserver.BeforeSelect(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
begin
  Inc(BeforeCalls);
  LastColumn := AColumn;
  LastRow := ARow;
  Allow := not Veto;
  Check(not TModernGrid(Sender).TrySetSelectionRanges([]), 'Reentrant replacement is blocked');
end;

procedure TObserver.SelectionChanged(Sender: TObject);
begin
  Inc(Changes);
end;

procedure TObserver.ValidateEdit(Sender: TObject; AColumn, ARow: Integer; var AValue: string; var Accept: Boolean);
begin
  Accept := not RejectEdit;
end;

procedure TObserver.CellEdited(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
begin
  if HideEndpointOnCommit then
    TModernGrid(Sender).Columns[1].Visible := False;
  if HideActiveOnCommit then
    TModernGrid(Sender).Columns[2].Visible := False;
end;

procedure SetMemoText(AGrid: TModernGrid; const AText: string);
var
  I: Integer;
begin
  for I := 0 to AGrid.ComponentCount - 1 do
    if (AGrid.Components[I] is TModernMemo) and TModernMemo(AGrid.Components[I]).Visible then
    begin
      TModernMemo(AGrid.Components[I]).Text := AText;
      Exit;
    end;
  raise Exception.Create('Memo editor is missing');
end;

var
  Grid: TModernGrid;
  Observer: TObserver;
  Target: TModernGridSelectionArray;
  Saved: TModernGridSelectionEndpointsArray;
  ActiveIndex: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Observer := TObserver.Create;
  try
    Grid.SetBounds(0, 0, 330, 200);
    Grid.ColCount := 3;
    Grid.RowCount := 4;
    Grid.Options := Grid.Options + [mgoEditing, mgoMultiSelect];
    Grid.Columns[0].EditorKind := mcekMemo;
    Grid.SelectionRanges := [SingleCell(0, 0), SingleCell(0, 1)];
    Target := [SingleCell(1, 0), SingleCell(2, 3)];
    Grid.OnBeforeSelectCell := @Observer.BeforeSelect;
    Grid.OnSelectionChanged := @Observer.SelectionChanged;
    Grid.OnValidateEdit := @Observer.ValidateEdit;
    Grid.OnCellEdited := @Observer.CellEdited;
    Check(not Grid.TrySetSelectionRanges([SingleCell(1, 0), SingleCell(3, 0)]) and
      not Grid.TrySetSelectionRanges([SingleCell(0, -1), SingleCell(2, 3)]) and
      (Observer.BeforeCalls = 0), 'All endpoints are validated before callbacks');
    Grid.Cells[0, 1] := 'keep';
    Grid.Cells[0, 3] := 'keep';
    Check(Grid.SetTextFilter(0, mtfEquals, 'keep'), 'Filter setup');
    Check(not Grid.TrySetSelectionRanges(Target) and (Observer.BeforeCalls = 0),
      'A filtered additional endpoint rejects the list');
    Check(Grid.ClearFilters, 'Filter cleared');
    Observer.Changes := 0;
    Observer.Veto := True;
    Check(not Grid.TrySetSelectionRanges(Target) and (Length(Grid.SelectionRanges) = 2) and
      Grid.IsCellSelected(0, 0) and Grid.IsCellSelected(0, 1) and
      (Observer.BeforeCalls = 1) and (Observer.Changes = 0), 'Veto retains the previous list');

    Observer.Veto := False;
    Check(Grid.TryBeginEdit, 'Pending edit setup');
    SetMemoText(Grid, 'first edit');
    Observer.RejectEdit := True;
    Check(not Grid.TrySetSelectionRanges(Target) and (Grid.SelectedRow = 1) and
      (Length(Grid.SelectionRanges) = 2) and (Observer.Changes = 0), 'Rejected edit retains the list');
    Observer.RejectEdit := False;
    Observer.HideEndpointOnCommit := True;
    Check(not Grid.TrySetSelectionRanges(Target) and (Grid.Cells[0, 1] = 'first edit') and
      Grid.IsCellSelected(0, 0) and Grid.IsCellSelected(0, 1) and (Observer.Changes = 0),
      'A committed edit may invalidate an additional endpoint without installing the list');

    Grid.Columns[1].Visible := True;
    Observer.HideEndpointOnCommit := False;
    Check(Grid.TryBeginEdit, 'Second pending edit setup');
    SetMemoText(Grid, 'second edit');
    Check(Grid.TrySetSelectionRanges(Target) and (Grid.Cells[0, 1] = 'second edit') and
      (Length(Grid.SelectionRanges) = 2) and Grid.IsCellSelected(1, 0) and
      not Grid.IsCellSelected(0, 0) and (Grid.SelectedColumn = 2) and (Grid.SelectedRow = 3) and
      (Observer.LastColumn = 2) and (Observer.LastRow = 3) and (Observer.Changes = 1),
      'Accepted list replaces the old one and activates the last range');
    Check(Grid.TrySetSelectionRanges(Target) and (Observer.Changes = 1), 'Identical list is silent');
    Check(Grid.TrySetSelectionRanges([]) and (Length(Grid.SelectionRanges) = 0) and
      (Observer.Changes = 2), 'Empty list clears the selection');
    Check(Grid.TrySetSelectionRanges(Target), 'Set up selection to save');
    Saved := Grid.GetSelectionRangeEndpoints(ActiveIndex);
    Check(Grid.TrySelectCell(0, 1) and Grid.TryBeginEdit, 'Set up pending edit before restoring');
    SetMemoText(Grid, 'restored edit');
    Observer.Changes := 0;
    Observer.Veto := True;
    Check(not Grid.TryRestoreSelectionRangeEndpoints(Saved, ActiveIndex) and
      (Grid.SelectedRow = 1) and (Observer.Changes = 0), 'Veto preserves the previous selection');
    Observer.Veto := False;
    Observer.RejectEdit := True;
    Check(not Grid.TryRestoreSelectionRangeEndpoints(Saved, ActiveIndex) and
      (Grid.Cells[0, 1] = 'second edit') and (Observer.Changes = 0), 'Rejected edit blocks restoration');
    Observer.RejectEdit := False;
    Observer.HideActiveOnCommit := True;
    Check(not Grid.TryRestoreSelectionRangeEndpoints(Saved, ActiveIndex) and
      (Grid.SelectedColumn = 0) and (Grid.Cells[0, 1] = 'restored edit') and
      (Observer.Changes = 0), 'Commit callback can invalidate the active target');
    Observer.HideActiveOnCommit := False;
    Grid.Columns[2].Visible := True;
    Grid.Columns[1].Visible := False;
    Check(Grid.TryRestoreSelectionRangeEndpoints(Saved, ActiveIndex) and
      (Grid.SelectedColumn = 2) and (Length(Grid.SelectionRanges) = 2),
      'Hidden additional endpoint retains its stored range');
    WriteLn('PASS: validated selection replacement and restoration, veto, commit and notification');
  finally
    Grid.Free;
    Observer.Free;
  end;
end.
