program ModernGridClearSelectionValuesTest;
{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, Controls, Types, ModernEdit, ModernGrid;

type
  TSelectionClearGrid = class(TModernGrid)
  public
    procedure DragSelection(AStartColumn, AStartRow, AEndColumn,
      AEndRow: Integer);
  end;

  TClearSelectionEvents = class
    AllowEdit, AddRowAfterEdit, RedirectSelectionAfterEdit: Boolean;
    EditedCount: Integer;
    procedure Validate(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
    procedure CellEdited(Sender: TObject; AColumn, ARow: Integer;
      const AValue: string);
  end;

function MakeSelection(ALeftColumn, ATopRow, ARightColumn,
  ABottomRow: Integer): TModernGridSelection;
begin
  Result.LeftColumn := ALeftColumn;
  Result.TopRow := ATopRow;
  Result.RightColumn := ARightColumn;
  Result.BottomRow := ABottomRow;
end;

procedure TSelectionClearGrid.DragSelection(AStartColumn, AStartRow,
  AEndColumn, AEndRow: Integer);
var
  StartRect, EndRect: TRect;
begin
  StartRect := DataCellRect(AStartColumn, AStartRow);
  EndRect := DataCellRect(AEndColumn, AEndRow);
  MouseDown(mbLeft, [], StartRect.Left + 5, StartRect.Top + 5);
  if (AStartColumn <> AEndColumn) or (AStartRow <> AEndRow) then
    MouseMove([ssLeft], EndRect.Left + 5, EndRect.Top + 5);
  MouseUp(mbLeft, [], EndRect.Left + 5, EndRect.Top + 5);
end;

procedure TClearSelectionEvents.Validate(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Accept := AllowEdit;
end;

procedure TClearSelectionEvents.CellEdited(Sender: TObject; AColumn, ARow: Integer;
  const AValue: string);
var
  Grid: TModernGrid;
begin
  Inc(EditedCount);
  Grid := TModernGrid(Sender);
  if AddRowAfterEdit then
  begin
    AddRowAfterEdit := False;
    TCollection(Grid.Rows).Add;
  end;
  if RedirectSelectionAfterEdit then
  begin
    RedirectSelectionAfterEdit := False;
    Grid.Selection := MakeSelection(1, 0, 1, 0);
  end;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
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
  Grid: TSelectionClearGrid;
  Events: TClearSelectionEvents;
  Editor: TModernEdit;
  ObjectValue: TObject;
  Failed: Boolean;
  ValueRange: TModernGridSelection;
begin
  Grid := TSelectionClearGrid.Create(nil);
  Events := TClearSelectionEvents.Create;
  try
    Grid.SetBounds(0, 0, 320, 180);
    Grid.Options := Grid.Options + [mgoMultiSelect];
    Grid.OnValidateEdit := @Events.Validate;
    Grid.OnCellEdited := @Events.CellEdited;
    Grid.Columns.Add.Name := 'First';
    Grid.Columns.Add.Name := 'Second';
    Grid.Columns.Add.Name := 'Third';
    Grid.Rows.Add;
    Grid.Rows.Add;
    Grid.Rows.Add;
    Grid.Cell[0, 0].Value := 'r0c0';
    Grid.Cell[1, 0].Value := 'r0c1';
    Grid.Cell[2, 0].Value := 'r0c2';
    Grid.Cell[0, 1].Value := 'r1c0';
    Grid.Cell[1, 1].Value := 'r1c1';
    Grid.Cell[2, 1].Value := 'r1c2';
    Grid.Cell[0, 2].Value := 'r2c0';
    Grid.Cell[1, 2].Value := 'r2c1';
    Grid.Cell[2, 2].Value := 'r2c2';
    Grid.OwnsCellObjects := True;
    ObjectValue := TObject.Create;
    Grid.Objects[0, 0] := ObjectValue;
    Grid.MarkClean;

    Grid.Selection := MakeSelection(0, 0, 1, 1);
    Grid.AddSelectionRange(MakeSelection(1, 1, 2, 2));
    Check(Grid.ClearSelectionValues,
      'Clear all selected ranges as a single operation');
    Check((Grid.Cell[0, 0].Value = '') and (Grid.Cell[1, 0].Value = '') and
      (Grid.Cell[0, 1].Value = '') and (Grid.Cell[1, 1].Value = '') and
      (Grid.Cell[2, 1].Value = '') and (Grid.Cell[1, 2].Value = '') and
      (Grid.Cell[2, 2].Value = ''),
      'The union of selected ranges, including overlap, is cleared');
    Check((Grid.Cell[2, 0].Value = 'r0c2') and
      (Grid.Cell[0, 2].Value = 'r2c0') and
      (Grid.Objects[0, 0] = ObjectValue) and (Grid.RowCount = 3) and
      (Grid.ColCount = 3) and (Length(Grid.SelectionRanges) = 2) and
      Grid.Modified and (Events.EditedCount = 0),
      'Unselected data, schema, selection, objects and event contract are preserved');

    Grid.Cell[0, 0].Value := 'B';
    Grid.Cell[1, 0].Value := 'B-value';
    Grid.Cell[0, 1].Value := 'A';
    Grid.Cell[1, 1].Value := 'A-value';
    Grid.Cell[0, 2].Value := 'C';
    Grid.Cell[2, 2].Value := 'C-tail';
    Grid.ClearSelectionRanges;
    Grid.Selection := MakeSelection(0, 0, 0, 0);
    Grid.DragSelection(0, 0, 1, 1);
    Check(Grid.SortBy(0, msdAscending), 'Sort rows for visual selection clear');
    Check(Grid.IsCellSelected(0, 0) and Grid.IsCellSelected(1, 0) and
      Grid.IsCellSelected(0, 1) and Grid.IsCellSelected(1, 1) and
      not Grid.IsCellSelected(0, 2) and not Grid.IsCellSelected(2, 2),
      'The test range selects the first two visual rows after sorting');
    Check(Grid.ClearSelectionValues and (Grid.Cell[0, 0].Value = '') and
      (Grid.Cell[1, 0].Value = '') and (Grid.Cell[0, 1].Value = '') and
      (Grid.Cell[1, 1].Value = '') and (Grid.Cell[0, 2].Value = 'C') and
      (Grid.Cell[2, 2].Value = 'C-tail'),
      'Visual selection clears the selected rows after sorting');
    Grid.ClearSort;

    Grid.Cell[0, 0].Value := 'visible row';
    Grid.Cell[1, 0].Value := 'visible column';
    Grid.Cell[2, 0].Value := 'visible hidden-column value';
    Grid.Cell[0, 1].Value := 'filtered row one';
    Grid.Cell[1, 1].Value := 'row one column one';
    Grid.Cell[2, 1].Value := 'row one hidden column';
    Grid.Cell[0, 2].Value := 'filtered row two';
    Grid.Cell[1, 2].Value := 'row two column one';
    Grid.Cell[2, 2].Value := 'row two hidden column';
    Grid.Columns[2].Visible := False;
    Check(Grid.SetTextFilter(0, mtfEquals, 'visible row'),
      'Filter the grid before clearing an explicit range');
    Grid.Selection := MakeSelection(0, 0, 0, 0);
    ValueRange := MakeSelection(2, 2, 1, 1);
    Check(Grid.ClearValuesInRange(ValueRange) and
      (Grid.Cell[1, 1].Value = '') and (Grid.Cell[2, 1].Value = '') and
      (Grid.Cell[1, 2].Value = '') and (Grid.Cell[2, 2].Value = '') and
      (Grid.Cell[0, 1].Value = 'filtered row one') and
      (Grid.Cell[0, 2].Value = 'filtered row two') and
      (Grid.Cell[1, 0].Value = 'visible column') and
      (Grid.Cell[2, 0].Value = 'visible hidden-column value') and
      (Grid.SelectedColumn = 0) and (Grid.SelectedRow = 0),
      'An inverted model range clears filtered rows and hidden columns independently of selection');
    Grid.ClearFilters;
    Grid.Columns[2].Visible := True;

    ValueRange := MakeSelection(-1, 0, 0, 0);
    Failed := False;
    try
      Grid.ClearValuesInRange(ValueRange);
    except
      on E: ERangeError do Failed := True;
    end;
    Check(Failed and (Grid.Cell[0, 0].Value = 'visible row'),
      'An invalid explicit range raises ERangeError without changing values');

    Grid.Columns[1].ReadOnly := True;
    Grid.Columns[0].AllowEmpty := False;
    Grid.Cell[0, 0].Value := 'editable';
    Grid.Cell[1, 0].Value := 'readonly';
    Grid.Selection := MakeSelection(0, 0, 1, 0);
    Check(not Grid.ClearSelectionValues and
      (Grid.Cell[0, 0].Value = 'editable') and
      (Grid.Cell[1, 0].Value = 'readonly'),
      'A nonempty read-only cell rejects the entire selection atomically');
    Check(not Grid.ClearValuesInRange(MakeSelection(0, 0, 1, 0)) and
      (Grid.Cell[0, 0].Value = 'editable') and
      (Grid.Cell[1, 0].Value = 'readonly'),
      'A read-only cell rejects an explicit range atomically');
    Grid.Cell[1, 0].Value := '';
    Grid.Columns[0].AllowEmpty := True;
    Check(Grid.ClearSelectionValues and (Grid.Cell[0, 0].Value = ''),
      'An empty read-only cell does not block clearing editable selected cells');
    Grid.MarkClean;
    Check(Grid.ClearSelectionValues and not Grid.Modified,
      'Clearing already-empty selected cells is a successful data no-op');

    Grid.Columns[1].ReadOnly := False;
    Grid.Columns[1].AllowEmpty := False;
    Grid.Cell[0, 0].Value := 'editable before required';
    Grid.Cell[1, 0].Value := 'required';
    Grid.Selection := MakeSelection(0, 0, 1, 0);
    Failed := False;
    try
      Grid.ClearValuesInRange(MakeSelection(1, 0, 0, 0));
    except
      on E: EConvertError do Failed := True;
    end;
    Check(Failed and (Grid.Cell[0, 0].Value = 'editable before required') and
      (Grid.Cell[1, 0].Value = 'required'),
      'A required nonempty cell rejects the whole range before any value is cleared');
    Grid.Columns[1].AllowEmpty := True;

    Grid.ReadOnly := True;
    Grid.Cell[0, 0].Value := 'grid readonly';
    Check(not Grid.ClearSelectionValues and
      (Grid.Cell[0, 0].Value = 'grid readonly'),
      'Grid ReadOnly rejects a value-changing selection clear');
    Grid.ReadOnly := False;

    Grid.Selection := MakeSelection(-1, -1, -1, -1);
    Check(Grid.ClearSelectionValues,
      'An empty selection is a successful no-op');

    Grid.Cell[0, 0].Value := 'before edit';
    Grid.Selection := MakeSelection(0, 0, 0, 0);
    Grid.BeginEdit;
    Editor := FindEditor(Grid);
    Check((Editor <> nil) and Editor.Visible, 'Begin an edit in the selection');
    Editor.Text := 'pending';
    Events.AllowEdit := False;
    Check(not Grid.ClearSelectionValues and Editor.Visible and
      (Grid.Cell[0, 0].Value = 'before edit'),
      'A rejected pending edit leaves the selection and values unchanged');
    Events.AllowEdit := True;
    Check(Grid.ClearSelectionValues and not Editor.Visible and
      (Grid.Cell[0, 0].Value = '') and (Events.EditedCount = 1),
      'An accepted pending edit commits first and only its commit raises OnCellEdited');

    Grid.Cell[0, 0].Value := 'before explicit-range edit';
    Grid.Selection := MakeSelection(0, 0, 0, 0);
    Grid.BeginEdit;
    Editor := FindEditor(Grid);
    Editor.Text := 'pending explicit-range edit';
    Check(Grid.ClearValuesInRange(MakeSelection(0, 0, 0, 0)) and
      not Editor.Visible and (Grid.Cell[0, 0].Value = '') and
      (Events.EditedCount = 2),
      'An explicit-range clear commits an accepted pending edit before clearing');

    Grid.Cell[0, 0].Value := 'callback value';
    Grid.Selection := MakeSelection(0, 0, 0, 0);
    Grid.BeginEdit;
    Editor := FindEditor(Grid);
    Editor.Text := 'committed before row add';
    Events.AddRowAfterEdit := True;
    Check(not Grid.ClearSelectionValues and (Grid.RowCount = 4) and
      (Grid.Cell[0, 0].Value = 'committed before row add'),
      'A structural callback mutation cancels clearing but keeps the accepted edit');

    Grid.Rows.Delete(Grid.RowCount - 1);
    Grid.Cell[0, 0].Value := 'callback selection';
    Grid.Cell[1, 0].Value := 'must remain';
    Grid.Selection := MakeSelection(0, 0, 0, 0);
    Grid.BeginEdit;
    Editor := FindEditor(Grid);
    Editor.Text := 'committed before selection change';
    Events.RedirectSelectionAfterEdit := True;
    Check(not Grid.ClearSelectionValues and
      (Grid.Cell[0, 0].Value = 'committed before selection change') and
      (Grid.Cell[1, 0].Value = 'must remain') and
      (Grid.SelectedColumn = 1),
      'A selection mutation in the edit callback cancels the bulk clear');

    Grid.Cell[0, 0].Value := 'before explicit range selection change';
    Grid.Selection := MakeSelection(0, 0, 0, 0);
    Grid.BeginEdit;
    Editor := FindEditor(Grid);
    Editor.Text := 'committed before explicit range clear';
    Events.RedirectSelectionAfterEdit := True;
    Check(Grid.ClearValuesInRange(MakeSelection(0, 0, 0, 0)) and
      (Grid.Cell[0, 0].Value = '') and
      (Grid.Cell[1, 0].Value = 'must remain') and
      (Grid.SelectedColumn = 1),
      'An explicit range stays fixed when the pending edit callback changes selection');
  finally
    Grid.Free;
    Events.Free;
  end;
  WriteLn('PASS: selected cell value clearing');
end.
