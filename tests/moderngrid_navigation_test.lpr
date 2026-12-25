program ModernGridNavigationTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Classes, SysUtils, Controls, LCLType, ModernEdit, ModernGrid;

type
  TNavigationGrid = class(TModernGrid)
    procedure PressGridKey(AKey: Word; AShift: TShiftState = []);
    procedure PressEditorKey(AKey: Word; AShift: TShiftState = []);
    procedure ClickCell(AColumn, ARow: Integer; AShift: TShiftState = []);
    procedure DragCell(AFromColumn, AFromRow, AToColumn, AToRow: Integer);
  end;

  TSelectionVeto = class
    CallCount: Integer;
    TargetColumn, TargetRow: Integer;
    MutateExistingCell: Boolean;
    procedure BeforeSelect(Sender: TObject; AColumn, ARow: Integer;
      var Allow: Boolean);
  end;

  TEditVeto = class
    CallCount: Integer;
    procedure BeforeEdit(Sender: TObject; AColumn, ARow: Integer;
      var Allow: Boolean);
  end;

  TEditValidation = class
    procedure Validate(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
  end;

  TRowChangeRecorder = class
    Allow: Boolean;
    BeforeCount, ChangedCount: Integer;
    LastArea: TModernGridStructureArea;
    LastKind: TModernGridStructureChange;
    LastIndex, LastTargetIndex: Integer;
    procedure BeforeChange(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer;
      var AAllow: Boolean);
    procedure Changed(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer);
  end;

procedure TNavigationGrid.PressGridKey(AKey: Word; AShift: TShiftState);
begin
  KeyDown(AKey, AShift);
end;

procedure TNavigationGrid.PressEditorKey(AKey: Word; AShift: TShiftState);
var
  I: Integer;
  Edit: TModernEdit;
begin
  Edit := nil;
  for I := 0 to ComponentCount - 1 do
    if (Components[I] is TModernEdit) and TModernEdit(Components[I]).Visible then
    begin
      Edit := TModernEdit(Components[I]);
      Break;
    end;
  if (Edit = nil) or not Assigned(Edit.OnKeyDown) then
    raise Exception.Create('Active editor key handler is unavailable.');
  Edit.OnKeyDown(Edit, AKey, AShift);
  if AKey <> 0 then raise Exception.Create('Editor did not consume navigation key.');
end;

procedure TNavigationGrid.ClickCell(AColumn, ARow: Integer;
  AShift: TShiftState);
var
  R: TRect;
begin
  R := CellRect(AColumn, ARow, True);
  MouseDown(mbLeft, AShift, (R.Left + R.Right) div 2,
    (R.Top + R.Bottom) div 2);
  MouseUp(mbLeft, AShift, (R.Left + R.Right) div 2,
    (R.Top + R.Bottom) div 2);
end;

procedure TNavigationGrid.DragCell(AFromColumn, AFromRow, AToColumn,
  AToRow: Integer);
var
  StartRect, EndRect: TRect;
begin
  StartRect := CellRect(AFromColumn, AFromRow, True);
  EndRect := CellRect(AToColumn, AToRow, True);
  MouseDown(mbLeft, [], (StartRect.Left + StartRect.Right) div 2,
    (StartRect.Top + StartRect.Bottom) div 2);
  MouseMove([ssLeft], (EndRect.Left + EndRect.Right) div 2,
    (EndRect.Top + EndRect.Bottom) div 2);
  MouseUp(mbLeft, [], (EndRect.Left + EndRect.Right) div 2,
    (EndRect.Top + EndRect.Bottom) div 2);
end;

procedure TSelectionVeto.BeforeSelect(Sender: TObject; AColumn, ARow: Integer;
  var Allow: Boolean);
begin
  Inc(CallCount);
  TargetColumn := AColumn;
  TargetRow := ARow;
  if MutateExistingCell then TModernGrid(Sender).Cell[0, 0].Value :=
    'changed by selection callback';
  Allow := False;
end;

procedure TEditVeto.BeforeEdit(Sender: TObject; AColumn, ARow: Integer;
  var Allow: Boolean);
begin
  Inc(CallCount);
  Allow := False;
end;

procedure TEditValidation.Validate(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Accept := False;
end;

procedure TRowChangeRecorder.BeforeChange(Sender: TObject;
  AArea: TModernGridStructureArea; AChange: TModernGridStructureChange;
  AIndex, ATargetIndex: Integer; var AAllow: Boolean);
begin
  Inc(BeforeCount);
  LastArea := AArea;
  LastKind := AChange;
  LastIndex := AIndex;
  LastTargetIndex := ATargetIndex;
  AAllow := Allow;
end;

procedure TRowChangeRecorder.Changed(Sender: TObject;
  AArea: TModernGridStructureArea; AChange: TModernGridStructureChange;
  AIndex, ATargetIndex: Integer);
begin
  Inc(ChangedCount);
  LastArea := AArea;
  LastKind := AChange;
  LastIndex := AIndex;
  LastTargetIndex := ATargetIndex;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

function Selection(AColumn, ARow: Integer): TModernGridSelection;
begin
  Result.LeftColumn := AColumn;
  Result.TopRow := ARow;
  Result.RightColumn := AColumn;
  Result.BottomRow := ARow;
end;

function VisibleEditor(AGrid: TNavigationGrid): TModernEdit;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to AGrid.ComponentCount - 1 do
    if (AGrid.Components[I] is TModernEdit) and
      TModernEdit(AGrid.Components[I]).Visible then
      Exit(TModernEdit(AGrid.Components[I]));
end;

procedure BeginCellEdit(AGrid: TNavigationGrid; AColumn, ARow: Integer;
  const AText: string);
var
  I: Integer;
  Edit: TModernEdit;
begin
  AGrid.Selection := Selection(AColumn, ARow);
  AGrid.BeginEdit;
  Edit := nil;
  for I := 0 to AGrid.ComponentCount - 1 do
    if (AGrid.Components[I] is TModernEdit) and
      TModernEdit(AGrid.Components[I]).Visible then
    begin
      Edit := TModernEdit(AGrid.Components[I]);
      Break;
    end;
  if Edit = nil then raise Exception.Create('Grid editor did not open.');
  Edit.Text := AText;
end;

var
  Grid: TNavigationGrid;
  Veto: TSelectionVeto;
  EditVeto: TEditVeto;
  EditValidation: TEditValidation;
  RowChangeRecorder: TRowChangeRecorder;
  Edit: TModernEdit;
  I, LastVisibleRow: Integer;
begin
  Grid := TNavigationGrid.Create(nil);
  Veto := TSelectionVeto.Create;
  EditVeto := TEditVeto.Create;
  EditValidation := TEditValidation.Create;
  RowChangeRecorder := TRowChangeRecorder.Create;
  try
    Grid.SetBounds(0, 0, 520, 300);
    Grid.Options := Grid.Options + [mgoEditing];
    for I := 0 to 2 do Grid.Columns.Add;
    for I := 0 to 2 do
    begin
      Grid.Rows.Add;
      if I = 1 then Grid.Cell[0, I].Value := 'skip'
      else Grid.Cell[0, I].Value := 'keep' + IntToStr(I);
      Grid.Cell[1, I].Value := 'middle' + IntToStr(I);
      Grid.Cell[2, I].Value := 'tail' + IntToStr(I);
    end;

    Check(Grid.EditingOptions.EnterAdvanceMode = mgamNone,
      'Enter preserves the active cell by default');
    Check(Grid.EditingOptions.TabAdvanceMode = mgamNextColumn,
      'Tab advances by column by default');
    Check(not Grid.EditingOptions.AutoEdit, 'AutoEdit is disabled by default');

    Grid.EditingOptions.AutoEdit := True;
    Grid.Selection := Selection(0, 0);
    Check(VisibleEditor(Grid) <> nil,
      'Enabling AutoEdit opens the editor for the active cell');
    Grid.PressEditorKey(VK_ESCAPE);
    Check(VisibleEditor(Grid) = nil,
      'Escape cancels AutoEdit without immediately reopening it');
    Grid.Selection := Selection(0, 0);
    Edit := VisibleEditor(Grid);
    Check(Edit <> nil, 'Selecting a cell opens its editor with AutoEdit');
    Edit.Text := 'persistent commit';
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.SelectedColumn = 1) and (Grid.SelectedRow = 0) and
      (VisibleEditor(Grid) <> nil) and
      (VisibleEditor(Grid).Text = Grid.Cell[1, 0].Value),
      'Tab commits and immediately opens the next cell editor');

    Grid.EditingOptions.EnterAdvanceMode := mgamNone;
    Grid.Selection := Selection(0, 0);
    Edit := VisibleEditor(Grid);
    Check(Edit <> nil, 'AutoEdit starts on the selected cell');
    Edit.Text := 'stay and reopen';
    Grid.PressEditorKey(VK_RETURN);
    Check((Grid.SelectedColumn = 0) and (Grid.SelectedRow = 0) and
      (Grid.Cell[0, 0].Value = 'stay and reopen') and
      (VisibleEditor(Grid) <> nil),
      'Enter commits and reopens the editor when selection stays in place');
    Grid.PressEditorKey(VK_ESCAPE);

    Grid.OnBeforeEdit := @EditVeto.BeforeEdit;
    Grid.Selection := Selection(0, 0);
    Check((EditVeto.CallCount > 0) and (VisibleEditor(Grid) = nil),
      'AutoEdit respects OnBeforeEdit veto');
    Grid.OnBeforeEdit := nil;
    Grid.OnValidateEdit := @EditValidation.Validate;
    Grid.Selection := Selection(1, 0);
    Edit := VisibleEditor(Grid);
    Check(Edit <> nil, 'AutoEdit starts after a permitted selection');
    Edit.Text := 'rejected';
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.SelectedColumn = 1) and (Grid.SelectedRow = 0) and
      (Grid.Cell[1, 0].Value = 'middle0') and (VisibleEditor(Grid) <> nil),
      'Rejected validation keeps the cell and editor active');
    Grid.OnValidateEdit := nil;
    Grid.PressEditorKey(VK_ESCAPE);
    Grid.ReadOnly := True;
    Grid.Selection := Selection(1, 0);
    Check(VisibleEditor(Grid) = nil, 'ReadOnly prevents AutoEdit');
    Grid.ReadOnly := False;

    Grid.ClickCell(2, 1);
    Check((Grid.SelectedColumn = 2) and (Grid.SelectedRow = 1) and
      (VisibleEditor(Grid) <> nil), 'A simple cell click starts AutoEdit');
    Grid.PressEditorKey(VK_ESCAPE);
    Grid.DragCell(0, 0, 1, 1);
    Check(VisibleEditor(Grid) = nil,
      'Dragging across cells does not start AutoEdit');
    Grid.Options := Grid.Options + [mgoMultiSelect];
    Grid.ClickCell(2, 1, [ssCtrl]);
    Check(VisibleEditor(Grid) = nil,
      'Ctrl-clicking to add a selection range does not start AutoEdit');
    Grid.EditingOptions.AutoEdit := False;

    BeginCellEdit(Grid, 0, 0, 'edited');
    Grid.PressEditorKey(VK_RETURN);
    Check((Grid.SelectedColumn = 0) and (Grid.SelectedRow = 0) and
      (Grid.Cell[0, 0].Value = 'edited'),
      'Enter commits without moving under the default mode');

    BeginCellEdit(Grid, 0, 0, 'edited again');
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.SelectedColumn = 1) and (Grid.SelectedRow = 0),
      'Default Tab advances to the next visible column');
    BeginCellEdit(Grid, 2, 0, Grid.Cell[2, 0].Value);
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.SelectedColumn = 0) and (Grid.SelectedRow = 1),
      'Tab wraps to the next visible row at the last column');
    BeginCellEdit(Grid, 0, 1, Grid.Cell[0, 1].Value);
    Grid.PressEditorKey(VK_TAB, [ssShift]);
    Check((Grid.SelectedColumn = 2) and (Grid.SelectedRow = 0),
      'Shift+Tab wraps to the previous visible row');
    Grid.EditingOptions.TabAdvanceMode := mgamNone;
    BeginCellEdit(Grid, 2, 1, 'tab stays');
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.SelectedColumn = 2) and (Grid.SelectedRow = 1) and
      (Grid.Cell[2, 1].Value = 'tab stays'),
      'Tab can commit while remaining in the active cell');

    Grid.EditingOptions.EnterAdvanceMode := mgamNextRow;
    BeginCellEdit(Grid, 1, 0, Grid.Cell[1, 0].Value);
    Grid.PressEditorKey(VK_RETURN);
    Check((Grid.SelectedColumn = 1) and (Grid.SelectedRow = 1),
      'Enter can advance vertically');
    BeginCellEdit(Grid, 1, 1, Grid.Cell[1, 1].Value);
    Grid.PressEditorKey(VK_RETURN, [ssShift]);
    Check((Grid.SelectedColumn = 1) and (Grid.SelectedRow = 0),
      'Shift+Enter reverses the configured axis');

    Grid.EditingOptions.TabAdvanceMode := mgamNextRow;
    Check(Grid.SetTextFilter(0, mtfStartsWith, 'keep'),
      'Filter setup for visible-row navigation');
    BeginCellEdit(Grid, 1, 0, Grid.Cell[1, 0].Value);
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.SelectedColumn = 1) and (Grid.SelectedRow = 2),
      'Vertical advancement skips filtered rows');
    Grid.Columns[1].Visible := False;
    Grid.EditingOptions.TabAdvanceMode := mgamNextColumn;
    BeginCellEdit(Grid, 0, 2, Grid.Cell[0, 2].Value);
    Grid.PressEditorKey(VK_TAB);
    Check(Grid.SelectedColumn = 2,
      'Horizontal advancement skips hidden columns');
    Grid.EditingOptions.TabAdvanceMode := mgamNextRow;
    BeginCellEdit(Grid, 2, 2, Grid.Cell[2, 2].Value);
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.SelectedColumn = 2) and (Grid.SelectedRow = 2),
      'Vertical advancement stops at the last visible row');

    Check(Grid.ClearFilters, 'Clear navigation filter');
    Grid.Columns[1].Visible := True;
    Grid.MoveColumn(1, 2);
    Grid.EditingOptions.TabAdvanceMode := mgamNextColumn;
    BeginCellEdit(Grid, 0, 0, Grid.Cell[0, 0].Value);
    Grid.PressEditorKey(VK_TAB);
    Check(Grid.SelectedColumn = 1,
      'Horizontal advancement follows the reordered visual columns');
    Grid.MoveColumn(2, 1);
    Grid.EditingOptions.EnterAdvanceMode := mgamNextRow;
    BeginCellEdit(Grid, 0, 0, 'accepted despite veto');
    Veto.TargetColumn := 0;
    Veto.TargetRow := 1;
    Grid.OnBeforeSelectCell := @Veto.BeforeSelect;
    Grid.PressEditorKey(VK_RETURN);
    Check((Veto.CallCount = 1) and (Veto.TargetColumn = 0) and
      (Veto.TargetRow = 1), 'Advance requests the next cell through the veto');
    Check((Grid.SelectedColumn = 0) and (Grid.SelectedRow = 0) and
      (Grid.Cell[0, 0].Value = 'accepted despite veto'),
      'Selection veto blocks movement but preserves the accepted commit');

    Grid.OnBeforeSelectCell := nil;
    Grid.EditingOptions.EnterAdvanceMode := mgamNextColumn;
    BeginCellEdit(Grid, 2, 2, Grid.Cell[2, 2].Value);
    Grid.PressEditorKey(VK_RETURN);
    Check((Grid.SelectedColumn = 0) and (Grid.SelectedRow = 2),
      'Horizontal advancement remains inside the final grid row');

    Grid.EditingOptions.EnterAdvanceMode := mgamNextColumn;
    Grid.PressGridKey(VK_RETURN);
    Check((Grid.SelectedColumn = 0) and (Grid.SelectedRow = 2),
      'Enter on the grid still starts editing without moving the active cell');
    Grid.PressEditorKey(VK_ESCAPE);

    Check(not Grid.EditingOptions.AutoAdd, 'AutoAdd is disabled by default');
    Check(Grid.RowCount = 3, 'AutoAdd tests start with three rows');
    Grid.EditingOptions.AutoAdd := True;
    RowChangeRecorder.Allow := True;
    Grid.OnBeforeStructureChange := @RowChangeRecorder.BeforeChange;
    Grid.OnStructureChanged := @RowChangeRecorder.Changed;
    Grid.EditingOptions.EnterAdvanceMode := mgamNextRow;
    BeginCellEdit(Grid, 1, 2, Grid.Cell[1, 2].Value);
    Grid.PressEditorKey(VK_RETURN, [ssShift]);
    Check((Grid.RowCount = 3) and (Grid.SelectedRow = 1),
      'Reverse advancement at the final row does not append');

    BeginCellEdit(Grid, 2, 2, 'explicit commit');
    Grid.CommitEdit;
    Check((Grid.RowCount = 3) and (Grid.SelectedRow = 2) and
      (Grid.Cell[2, 2].Value = 'explicit commit'),
      'An explicit commit does not append a row');

    Grid.EditingOptions.TabAdvanceMode := mgamNextColumn;
    BeginCellEdit(Grid, 2, 2, 'last row accepted');
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.RowCount = 4) and (Grid.SelectedColumn = 0) and
      (Grid.SelectedRow = 3) and
      (Grid.Cell[2, 2].Value = 'last row accepted') and
      (Grid.Cell[0, 3].Value = '') and
      (RowChangeRecorder.BeforeCount = 1) and
      (RowChangeRecorder.ChangedCount = 1) and
      (RowChangeRecorder.LastArea = mgsaRows) and
      (RowChangeRecorder.LastKind = mgscInsert) and
      (RowChangeRecorder.LastIndex = -1) and
      (RowChangeRecorder.LastTargetIndex = 3),
      'Tab appends a row and notifies only after its destination is selected');

    Grid.EditingOptions.EnterAdvanceMode := mgamNextRow;
    BeginCellEdit(Grid, 1, 3, 'advance vertically');
    Grid.PressEditorKey(VK_RETURN);
    Check((Grid.RowCount = 5) and (Grid.SelectedColumn = 1) and
      (Grid.SelectedRow = 4) and
      (RowChangeRecorder.BeforeCount = 2) and
      (RowChangeRecorder.ChangedCount = 2),
      'Enter appends a row and keeps the active column');

    Grid.Cell[2, 4].Value := 'original tail';
    Grid.OnValidateEdit := @EditValidation.Validate;
    BeginCellEdit(Grid, 2, 4, 'original tail');
    Edit := VisibleEditor(Grid);
    Edit.Text := 'rejected at boundary';
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.RowCount = 5) and (Grid.SelectedColumn = 2) and
      (Grid.SelectedRow = 4) and
      (Grid.Cell[2, 4].Value = 'original tail') and
      (RowChangeRecorder.BeforeCount = 2) and
      (RowChangeRecorder.ChangedCount = 2),
      'Rejected validation does not append a row');
    Grid.OnValidateEdit := nil;
    Grid.PressEditorKey(VK_ESCAPE);

    BeginCellEdit(Grid, 2, 4, 'accepted but vetoed');
    Veto.CallCount := 0;
    Veto.TargetColumn := 0;
    Veto.TargetRow := 5;
    Grid.OnBeforeSelectCell := @Veto.BeforeSelect;
    Grid.PressEditorKey(VK_TAB);
    Check((Veto.CallCount = 1) and (Veto.TargetColumn = 0) and
      (Veto.TargetRow = 5) and (Grid.RowCount = 5) and
      (Grid.SelectedColumn = 2) and (Grid.SelectedRow = 4) and
      (Grid.Cell[2, 4].Value = 'accepted but vetoed') and
      (RowChangeRecorder.BeforeCount = 3) and
      (RowChangeRecorder.ChangedCount = 2),
      'Selection veto rolls back the row without an after event');
    Grid.OnBeforeSelectCell := nil;

    Check(Grid.SortBy(0, msdAscending), 'Sort setup for AutoAdd');
    LastVisibleRow := Grid.ModelRowIndex(Grid.VisibleRowCount - 1);
    BeginCellEdit(Grid, 2, LastVisibleRow, 'sorted tail');
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.RowCount = 5) and
      (Grid.SelectedRow = LastVisibleRow),
      'AutoAdd is disabled while sorting is active');
    Grid.ClearSort;

    Check(Grid.SetTextFilter(0, mtfStartsWith, 'keep'),
      'Filter setup for AutoAdd');
    LastVisibleRow := Grid.ModelRowIndex(Grid.VisibleRowCount - 1);
    BeginCellEdit(Grid, 2, LastVisibleRow, 'filtered tail');
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.RowCount = 5) and
      (Grid.SelectedRow = LastVisibleRow),
      'AutoAdd is disabled while filtering is active');
    Grid.ClearFilters;
    Grid.EditingOptions.EnterAdvanceMode := mgamNextRow;
    RowChangeRecorder.Allow := False;
    BeginCellEdit(Grid, 1, Grid.RowCount - 1, 'row vetoed');
    Grid.PressEditorKey(VK_RETURN);
    Check((Grid.RowCount = 5) and
      (Grid.Cell[1, 4].Value = 'row vetoed') and
      (RowChangeRecorder.BeforeCount = 4) and
      (RowChangeRecorder.ChangedCount = 2),
      'A row-change veto prevents AutoAdd but preserves the accepted edit');
    Grid.OnBeforeStructureChange := nil;
    Grid.OnStructureChanged := nil;
    Grid.EditingOptions.AutoAdd := False;

    Grid.EditingOptions.AutoAdd := True;
    BeginCellEdit(Grid, 2, Grid.RowCount - 1, 'accepted before callback mutation');
    Veto.CallCount := 0;
    Veto.MutateExistingCell := True;
    Grid.OnBeforeSelectCell := @Veto.BeforeSelect;
    Grid.PressEditorKey(VK_TAB);
    Check((Grid.RowCount = 5) and
      (Grid.Cell[0, 0].Value = 'changed by selection callback') and
      (Grid.Cell[2, 4].Value = 'accepted before callback mutation') and
      (Grid.SelectedRow = 4),
      'A mutating selection veto rolls back only the AutoAdd row');
    Veto.MutateExistingCell := False;
    Grid.OnBeforeSelectCell := nil;
    Grid.EditingOptions.AutoAdd := False;

    WriteLn('PASS: AutoEdit, AutoAdd and configurable Enter/Tab advancement');
  finally
    RowChangeRecorder.Free;
    Veto.Free;
    EditVeto.Free;
    EditValidation.Free;
    Grid.Free;
  end;
end.
