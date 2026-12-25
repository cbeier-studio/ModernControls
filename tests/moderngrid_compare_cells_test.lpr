program ModernGridCompareCellsTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, Controls, SysUtils, ModernEdit, ModernGrid;

type
  TSortGrid = class(TModernGrid)
  public
    procedure AddSecondarySort(X: Integer);
  end;

  TObserver = class
    Changes, Calls, VetoColumn, BeforeCalls: Integer;
    ReverseLength, RejectEditor: Boolean;
    Mutate, RejectReentry, ReadProjection: Boolean;
    procedure Compare(Sender: TObject; AColumn, ALeftRow, ARightRow: Integer;
      const ALeftValue, ARightValue: string; var AOrder: Integer; var AHandled: Boolean);
    procedure SortChanged(Sender: TObject);
    procedure BeforeSort(Sender: TObject; AColumn: Integer;
      ADirection: TModernSortDirection; var Allow: Boolean);
    procedure ValidateEdit(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
  end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then
    raise Exception.Create(Description);
end;

procedure TSortGrid.AddSecondarySort(X: Integer);
begin
  MouseDown(mbLeft, [ssModifier], X, HeaderOptions.Height div 2);
  MouseUp(mbLeft, [ssModifier], X, HeaderOptions.Height div 2);
end;

procedure TObserver.Compare(Sender: TObject; AColumn, ALeftRow, ARightRow: Integer;
  const ALeftValue, ARightValue: string; var AOrder: Integer; var AHandled: Boolean);
var
  Grid: TModernGrid;
begin
  Inc(Calls);
  Grid := TModernGrid(Sender);
  Check((Grid.Cells[AColumn, ALeftRow] = ALeftValue) and
    (Grid.Cells[AColumn, ARightRow] = ARightValue), 'The hook receives raw values and model indices');
  if ReadProjection then
    Check(Grid.VisibleRowCount > 1, 'Reading the projection does not recurse into the comparator');
  if RejectReentry then
    Check(not Grid.SortBy(0, msdAscending), 'Sorting cannot reenter the comparator');
  if Mutate then
  begin
    Mutate := False;
    Grid.Rows.Delete(Grid.RowCount - 1);
  end;
  if (AColumn = 0) and (ALeftValue <> '') and (ARightValue <> '') then
  begin
    AOrder := Length(ALeftValue) - Length(ARightValue);
    if ReverseLength then
      AOrder := -AOrder;
    if AOrder < 0 then
      AOrder := Low(Integer);
    AHandled := True;
  end;
end;

procedure TObserver.SortChanged(Sender: TObject);
begin
  Inc(Changes);
end;

procedure TObserver.BeforeSort(Sender: TObject; AColumn: Integer;
  ADirection: TModernSortDirection; var Allow: Boolean);
begin
  Inc(BeforeCalls);
  Allow := AColumn <> VetoColumn;
end;

procedure TObserver.ValidateEdit(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Accept := not RejectEditor;
end;

procedure CheckOrder(Grid: TModernGrid; const Rows: array of Integer);
var
  I: Integer;
begin
  Check(Grid.VisibleRowCount = Length(Rows), 'Expected row count');
  for I := 0 to High(Rows) do
    Check((Grid.ModelRowIndex(I) = Rows[I]) and (Grid.ViewRowIndex(Rows[I]) = I),
      Format('Projection or inverse mapping at position %d', [I]));
end;

var
  Grid: TSortGrid;
  Observer: TObserver;
  PreviousChanges, PreviousCalls, I: Integer;
  Selection: TModernGridSelection;
  Editor: TModernEdit;
  EditedRowID: Integer;
  Keys: array[0..1] of TModernGridSortKey;
begin
  Grid := TSortGrid.Create(nil);
  Observer := TObserver.Create;
  try
    Grid.SetBounds(0, 0, 400, 240);
    Grid.Columns.Add.Width := 90;
    Grid.Columns.Add.DataType := mcdNumber;
    Grid.RowCount := 5;
    Grid.Cells[0, 0] := 'bbb';
    Grid.Cells[0, 1] := 'z';
    Grid.Cells[0, 2] := 'a';
    Grid.Cells[0, 3] := '';
    Grid.Cells[0, 4] := 'cc';
    Grid.Cells[1, 0] := '20';
    Grid.Cells[1, 1] := '10';
    Grid.Cells[1, 2] := '2';
    Grid.Cells[1, 3] := '1';
    Grid.Cells[1, 4] := '3';
    Grid.OnCompareCells := @Observer.Compare;
    Grid.OnSortChanged := @Observer.SortChanged;
    Observer.ReadProjection := True;
    Observer.RejectReentry := True;
    Check(not Grid.ReapplySort, 'Without active keys there is nothing to reapply');
    Check(Grid.SortBy(0, msdAscending), 'Custom ascending sort succeeds');
    CheckOrder(Grid, [1, 2, 4, 0, 3]);
    Check(Grid.SortBy(0, msdDescending), 'Custom descending sort succeeds');
    CheckOrder(Grid, [0, 4, 1, 2, 3]);

    Keys[0].Column := 0;
    Keys[0].Direction := msdAscending;
    Keys[1].Column := 0;
    Keys[1].Direction := msdAscending;
    Observer.VetoColumn := -1;
    Grid.OnBeforeSort := @Observer.BeforeSort;
    PreviousChanges := Observer.Changes;
    Check(not Grid.SortBy(Keys) and (Observer.BeforeCalls = 0), 'Duplicate keys are rejected before veto');
    Keys[1].Column := 2;
    Check(not Grid.SortBy(Keys), 'Out-of-range key is rejected');
    Keys[1].Column := 1;
    Keys[1].Direction := msdNone;
    Check(not Grid.SortBy(Keys), 'An inactive direction is rejected');
    Keys[1].Direction := msdDescending;
    Grid.Columns[1].Sortable := False;
    Check(not Grid.SortBy(Keys), 'A disabled key is rejected');
    Grid.Columns[1].Sortable := True;

    Observer.VetoColumn := 1;
    Check(not Grid.SortBy(Keys) and (Observer.BeforeCalls = 2) and
      (Observer.Changes = PreviousChanges) and (Grid.SortDirection = msdDescending),
      'Veto of the last key preserves the previous sort');
    CheckOrder(Grid, [0, 4, 1, 2, 3]);
    Observer.VetoColumn := -1;
    Keys[1].Direction := msdAscending;
    Check(Grid.SortBy(Keys) and (Observer.Changes = PreviousChanges + 1) and
      (Grid.SortCount = 2) and (Grid.SortColumnAt(1) = 1) and
      (Grid.SortDirectionAt(1) = msdAscending), 'Two keys are applied with one notification');
    CheckOrder(Grid, [2, 1, 4, 0, 3]);
    Grid.OnBeforeSort := nil;
    Check(Grid.SortBy([]) and (Grid.SortCount = 0), 'An empty key list clears sorting');
    Observer.BeforeCalls := 0;

    Check(Grid.SortBy(0, msdAscending), 'Restore ascending primary sort');
    Grid.HeaderOptions.Sorting := True;
    Grid.AddSecondarySort(115);
    Check(Grid.SortCount = 2, 'Header gesture adds the typed secondary key');
    CheckOrder(Grid, [2, 1, 4, 0, 3]);

    Observer.VetoColumn := 1;
    Grid.OnBeforeSort := @Observer.BeforeSort;
    PreviousChanges := Observer.Changes;
    PreviousCalls := Observer.Calls;
    Observer.ReverseLength := True;
    Check(not Grid.ReapplySort and (Observer.BeforeCalls = 2) and
      (Observer.Changes = PreviousChanges) and (Observer.Calls = PreviousCalls),
      'Veto of a secondary key leaves the projection alone');
    CheckOrder(Grid, [2, 1, 4, 0, 3]);
    Observer.VetoColumn := -1;

    Selection.LeftColumn := 0;
    Selection.RightColumn := 0;
    Selection.TopRow := 2;
    Selection.BottomRow := 2;
    Grid.Selection := Selection;
    EditedRowID := Grid.Rows[2].ID;
    Grid.Options := Grid.Options + [mgoEditing];
    Grid.OnValidateEdit := @Observer.ValidateEdit;
    Grid.BeginEdit;
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernEdit) and TModernEdit(Grid.Components[I]).Visible then
        Editor := TModernEdit(Grid.Components[I]);
    Check(Editor <> nil, 'Open an editor before reapplying the sort');
    Editor.Text := 'aaaa';
    Observer.RejectEditor := True;
    Check(not Grid.ReapplySort and (Grid.Cells[0, 2] = 'a') and
      (Observer.Changes = PreviousChanges) and (Observer.Calls = PreviousCalls),
      'A rejected edit prevents any comparison or notification');
    Observer.RejectEditor := False;
    Check(Grid.ReapplySort and (Grid.Cells[0, 2] = 'aaaa') and
      (Observer.Changes = PreviousChanges + 1), 'Accepted edit is committed before reapplying');
    Check((Grid.Rows[Grid.SelectedRow].ID = EditedRowID) and (Grid.SortCount = 2) and
      (Grid.SortColumnAt(0) = 0) and (Grid.SortColumnAt(1) = 1),
      'Reapplying keeps active row identity and all key priorities');
    CheckOrder(Grid, [2, 0, 4, 1, 3]);

    Grid.OnBeforeSort := nil;
    Observer.ReverseLength := False;
    Grid.Cells[0, 2] := 'a';
    CheckOrder(Grid, [2, 1, 4, 0, 3]);

    Grid.Rows[0].FreezeSide := mrfsTop;
    Grid.Rows[3].FreezeSide := mrfsBottom;
    CheckOrder(Grid, [0, 2, 1, 4, 3]);
    Grid.Rows[0].FreezeSide := mrfsNone;
    Grid.Rows[3].FreezeSide := mrfsNone;

    PreviousChanges := Observer.Changes;
    PreviousCalls := Observer.Calls;
    Observer.Mutate := True;
    Check(not Grid.ReapplySort, 'Mutation cancels the requested reapplication');
    Check((Grid.SortCount = 2) and (Grid.SortColumn = 0) and
      (Observer.Changes = PreviousChanges) and (Observer.Calls = PreviousCalls + 1),
      'Rejected sort restores the earlier keys without a sort notification or callback retry');
    CheckOrder(Grid, [2, 0, 1, 3]);

    Observer.Mutate := True;
    Grid.Cells[0, 0] := 'zz';
    CheckOrder(Grid, [2, 1, 0]);
    Check(Grid.SortCount = 2, 'An implicit rebuild can fall back to typed sort after mutation');

    Observer.Mutate := True;
    Keys[1].Direction := msdDescending;
    Check(not Grid.SortBy(Keys) and (Grid.SortCount = 2),
      'Mutation also cancels a request for a different sort key');
    CheckOrder(Grid, [1, 0]);
    Grid.OnCompareCells := nil;
    Check(Grid.SortBy(1, msdAscending), 'Typed sorting still works after removing the hook');
    CheckOrder(Grid, [1, 0]);
    WriteLn('PASS: custom comparison, sort reapplication, edit and veto, stable keys and mutation rollback');
  finally
    Observer.Free;
    Grid.Free;
  end;
end.
