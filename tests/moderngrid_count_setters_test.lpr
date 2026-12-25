program ModernGridCountSettersTest;
{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, Classes, SysUtils, ModernEdit, ModernGrid;

type
  TCountEvents = class
    BeforeCount, ChangedCount, VetoAt: Integer;
    MutateNext: Boolean;
    MutationText: string;
    LastArea: TModernGridStructureArea;
    LastChange: TModernGridStructureChange;
    procedure BeforeChange(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer;
      var Allow: Boolean);
    procedure Changed(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer);
  end;

procedure TCountEvents.BeforeChange(Sender: TObject;
  AArea: TModernGridStructureArea; AChange: TModernGridStructureChange;
  AIndex, ATargetIndex: Integer; var Allow: Boolean);
begin
  Inc(BeforeCount);
  Allow := (VetoAt = 0) or (BeforeCount <> VetoAt);
  if MutateNext then
  begin
    MutateNext := False;
    TModernGrid(Sender).Cells[0, 0] := MutationText;
  end;
end;

procedure TCountEvents.Changed(Sender: TObject;
  AArea: TModernGridStructureArea; AChange: TModernGridStructureChange;
  AIndex, ATargetIndex: Integer);
begin
  Inc(ChangedCount);
  LastArea := AArea;
  LastChange := AChange;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

procedure SetActiveCell(AGrid: TModernGrid; AColumn, ARow: Integer);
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

procedure ExpectCanceledRowCount(AGrid: TModernGrid; AValue: Integer);
var
  Canceled: Boolean;
begin
  Canceled := False;
  try
    AGrid.RowCount := AValue;
  except
    on E: EModernGridStructureChangeCanceled do Canceled := True;
  end;
  Check(Canceled, 'Expected RowCount structural cancellation');
end;

procedure ExpectCanceledColCount(AGrid: TModernGrid; AValue: Integer);
var
  Canceled: Boolean;
begin
  Canceled := False;
  try
    AGrid.ColCount := AValue;
  except
    on E: EModernGridStructureChangeCanceled do Canceled := True;
  end;
  Check(Canceled, 'Expected ColCount structural cancellation');
end;

procedure TestCountsAndCallbacks;
var
  Grid: TModernGrid;
  Events: TCountEvents;
  FirstRow, SecondRow: TModernRow;
  FirstColumn: TModernColumn;
  FirstCell: TModernCell;
  FirstRowID, SecondRowID: Integer;
  BeforeCount, ChangedCount, OldCount: Integer;
  Failed: Boolean;
begin
  Grid := TModernGrid.Create(nil);
  Events := TCountEvents.Create;
  try
    Grid.SetBounds(0, 0, 300, 200);
    Grid.Columns.Add.Name := 'First';
    Grid.Columns.Add.Name := 'Second';
    Grid.Rows.Add.Cell(0).Value := 'row0';
    Grid.Rows.Add.Cell(0).Value := 'row1';
    Grid.Rows.Add.Cell(0).Value := 'row2';
    Grid.Rows[0].Cell(1).Value := 'column1';
    FirstRow := Grid.Rows[0];
    SecondRow := Grid.Rows[1];
    FirstColumn := Grid.Columns[0];
    FirstCell := FirstRow.Cell(0);
    FirstRowID := FirstRow.ID;
    SecondRowID := SecondRow.ID;
    Grid.OnBeforeStructureChange := @Events.BeforeChange;
    Grid.OnStructureChanged := @Events.Changed;

    Failed := False;
    try
      Grid.RowCount := -1;
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed and (Grid.RowCount = 3), 'Negative RowCount is rejected');
    Failed := False;
    try
      Grid.ColCount := -1;
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed and (Grid.ColCount = 2), 'Negative ColCount is rejected');

    BeforeCount := Events.BeforeCount;
    ChangedCount := Events.ChangedCount;
    Grid.RowCount := Grid.RowCount;
    Grid.ColCount := Grid.ColCount;
    Check((Events.BeforeCount = BeforeCount) and
      (Events.ChangedCount = ChangedCount),
      'Assigning the current counts is a no-op');

    Grid.BeginUpdate;
    try
      Grid.RowCount := 5;
      Grid.ColCount := 4;
      Check((Grid.RowCount = 5) and (Grid.ColCount = 4),
        'Count setters work inside an existing update batch');
    finally
      Grid.EndUpdate;
    end;
    Check((Grid.Rows[0] = FirstRow) and (Grid.Rows[1] = SecondRow) and
      (Grid.Columns[0] = FirstColumn) and
      (FirstRow.Cell(0) = FirstCell) and
      (Grid.Cells[0, 0] = 'row0') and (Grid.Cells[0, 3] = '') and
      (Grid.Cells[2, 0] = ''),
      'Growing counts preserves the prefix and adds empty rows and columns');
    Check((Grid.Rows[3].ID > SecondRowID) and
      (Grid.Rows[4].ID > Grid.Rows[3].ID),
      'New rows receive fresh monotonic IDs');
    Check((Events.ChangedCount = 4) and
      (Events.LastArea = mgsaColumns) and (Events.LastChange = mgscInsert),
      'Each accepted row and column addition emits its structural event');

    Grid.RowCount := 2;
    Grid.ColCount := 1;
    Check((Grid.RowCount = 2) and (Grid.ColCount = 1) and
      (Grid.Rows[0] = FirstRow) and (Grid.Rows[1] = SecondRow) and
      (Grid.Rows[0].ID = FirstRowID) and (Grid.Rows[1].ID = SecondRowID) and
      (Grid.Rows[0].Cell(0) = FirstCell) and
      (Grid.Cells[0, 0] = 'row0'),
      'Shrinking counts deletes from the end and preserves the prefix');

    OldCount := Grid.RowCount;
    Events.VetoAt := Events.BeforeCount + 2;
    ChangedCount := Events.ChangedCount;
    ExpectCanceledRowCount(Grid, OldCount + 3);
    Check((Grid.RowCount = OldCount + 1) and
      (Events.ChangedCount = ChangedCount + 1),
      'A later row-add veto preserves earlier accepted additions');
    Events.VetoAt := 0;

    OldCount := Grid.ColCount;
    Events.VetoAt := Events.BeforeCount + 2;
    ChangedCount := Events.ChangedCount;
    ExpectCanceledColCount(Grid, OldCount + 3);
    Check((Grid.ColCount = OldCount + 1) and
      (Events.ChangedCount = ChangedCount + 1),
      'A later column-add veto preserves earlier accepted additions');
    Events.VetoAt := 0;

    OldCount := Grid.RowCount;
    Events.VetoAt := Events.BeforeCount + 2;
    ChangedCount := Events.ChangedCount;
    ExpectCanceledRowCount(Grid, 0);
    Check((Grid.RowCount = OldCount - 1) and
      (Events.ChangedCount = ChangedCount + 1),
      'A later row-delete veto preserves earlier accepted deletions');
    Events.VetoAt := 0;

    OldCount := Grid.ColCount;
    Events.VetoAt := Events.BeforeCount + 2;
    ChangedCount := Events.ChangedCount;
    ExpectCanceledColCount(Grid, 0);
    Check((Grid.ColCount = OldCount - 1) and
      (Events.ChangedCount = ChangedCount + 1),
      'A later column-delete veto preserves earlier accepted deletions');
    Events.VetoAt := 0;

    OldCount := Grid.RowCount;
    Events.MutateNext := True;
    Events.MutationText := 'Changed by row callback';
    ExpectCanceledRowCount(Grid, OldCount + 1);
    Check((Grid.RowCount = OldCount) and
      (Grid.Cells[0, 0] = 'Changed by row callback'),
      'A mutating before callback cancels growth but keeps its own data change');

    OldCount := Grid.ColCount;
    Events.MutateNext := True;
    Events.MutationText := 'Changed by column callback';
    ExpectCanceledColCount(Grid, OldCount - 1);
    Check((Grid.ColCount = OldCount) and
      (Grid.Cells[0, 0] = 'Changed by column callback'),
      'A mutating before callback cancels reduction without changing the schema');
  finally
    Grid.Free;
    Events.Free;
  end;
end;

procedure TestPendingEdits;
var
  Grid: TModernGrid;
  Editor: TModernEdit;
begin
  Grid := TModernGrid.Create(nil);
  try
    Grid.SetBounds(0, 0, 300, 200);
    Grid.Options := Grid.Options + [mgoEditing];
    Grid.Columns.Add.Name := 'First';
    Grid.Columns.Add.Name := 'Second';
    Grid.Rows.Add.Cell(0).Value := 'row0';
    Grid.Rows.Add.Cell(0).Value := 'row1';
    Grid.Rows.Add.Cell(0).Value := 'row2';
    SetActiveCell(Grid, 0, 0);
    Grid.BeginEdit;
    Editor := FindEditor(Grid);
    Check((Editor <> nil) and Editor.Visible, 'Row edit starts');
    Grid.RowCount := 2;
    Check(Editor.Visible, 'Shrinking unrelated rows preserves the edit');

    Grid.CancelEdit;
    SetActiveCell(Grid, 0, 1);
    Grid.BeginEdit;
    Check(Editor.Visible, 'Edit starts on the row to be removed');
    Grid.RowCount := 1;
    Check(not Editor.Visible, 'Removing the edited row cancels the edit');

    Grid.ColCount := 2;
    SetActiveCell(Grid, 0, 0);
    Grid.BeginEdit;
    Check(Editor.Visible, 'Column edit starts');
    Grid.ColCount := 1;
    Check(Editor.Visible, 'Shrinking unrelated columns preserves the edit');

    Grid.CancelEdit;
    Grid.ColCount := 2;
    SetActiveCell(Grid, 1, 0);
    Grid.BeginEdit;
    Check(Editor.Visible, 'Edit starts on the column to be removed');
    Grid.ColCount := 1;
    Check(not Editor.Visible, 'Removing the edited column cancels the edit');
  finally
    Grid.Free;
  end;
end;

begin
  TestCountsAndCallbacks;
  TestPendingEdits;
end.
