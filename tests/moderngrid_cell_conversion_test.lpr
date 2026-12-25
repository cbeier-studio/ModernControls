program ModernGridCellConversionTest;
{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, Math, ModernEdit, ModernGrid;

type
  TClearValuesEvents = class
    AllowEdit, AddRowAfterEdit: Boolean;
    EditedCount, EditedColumn, EditedRow: Integer;
    EditedValue: string;
    procedure Validate(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
    procedure CellEdited(Sender: TObject; AColumn, ARow: Integer;
      const AValue: string);
  end;

procedure TClearValuesEvents.Validate(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Accept := AllowEdit;
end;

procedure TClearValuesEvents.CellEdited(Sender: TObject; AColumn, ARow: Integer;
  const AValue: string);
begin
  Inc(EditedCount);
  EditedColumn := AColumn;
  EditedRow := ARow;
  EditedValue := AValue;
  if AddRowAfterEdit then
  begin
    AddRowAfterEdit := False;
    TCollection(TModernGrid(Sender).Rows).Add;
  end;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

var
  Grid: TModernGrid;
  Column: TModernColumn;
  Cell: TModernCell;
  Number: Extended;
  IntegerValue: Integer;
  WideValue: Int64;
  BooleanValue: Boolean;
  DateValue: TDateTime;
  Events: TClearValuesEvents;
  Row, SecondRow: TModernRow;
  FirstCell, SecondCell: TModernCell;
  OriginalRowID, OriginalColumnID: Integer;
  Selection: TModernGridSelection;
  Editor: TModernEdit;
  I: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Events := TClearValuesEvents.Create;
  try
    Editor := nil;
    Grid.SetBounds(0, 0, 320, 220);
    Grid.Options := Grid.Options + [mgoEditing];
    Check((Grid.ColCount = 0) and (Grid.RowCount = 0), 'empty grid counts');
    Column := Grid.Columns.Add;
    Column.DataType := mcdNumber;
    Column.DecimalSeparator := ',';
    Column.ThousandSeparator := '.';
    Column.DisplayFormat := '#,##0.00';
    Grid.Rows.Add;
    Check((Grid.ColCount = 1) and (Grid.RowCount = 1), 'counts reflect collections');
    Cell := Grid.Cell[0, 0];
    Cell.Value := ' 001,25 ';
    Check(Grid.Cells[0, 0] = ' 001,25 ', 'text Cells reads the stored value');
    Grid.Cells[0, 0] := ' 002,75 ';
    Check((Cell.Value = ' 002,75 ') and (Cell.AsFloat = 2.75),
      'text Cells writes the raw cell value');
    Cell.Value := ' 001,25 ';
    Check(Cell.TryAsFloat(Number) and (Number = 1.25), 'Column locale');
    Check(Cell.Value = ' 001,25 ', 'Read preserves raw value');
    Check(not Cell.TryAsInt64(WideValue), 'Reject fraction');
    Cell.Value := '1.234,50';
    Check(not Cell.TryAsFloat(Number), 'Reject grouped input');
    Cell.AsFloat := 2.5;
    Check((Cell.Value = '2,5') and (Cell.AsFloat = 2.5), 'Float write uses input format');
    Cell.AsInt64 := Low(Int64);
    Check(Cell.AsInt64 = Low(Int64), 'Int64 lower bound');
    Cell.AsInt64 := High(Int64);
    Check(Cell.AsInt64 = High(Int64), 'Int64 upper bound');
    Check(not Cell.TryAsInteger(IntegerValue), 'Integer overflow');
    Cell.Value := '9223372036854775808';
    Check(not Cell.TryAsInt64(WideValue), 'Int64 overflow');
    Cell.Value := '0';
    Check((Cell.AsInteger = 0) and not Cell.IsEmpty, 'Zero is a value');
    Cell.Value := ' ';
    Check(Cell.IsEmpty and not Cell.TryAsFloat(Number), 'Blank number');
    try
      Number := Cell.AsFloat;
      raise Exception.Create('Expected strict getter failure');
    except
      on E: EConvertError do ;
    end;
    Cell.Value := 'NaN';
    Check(not Cell.TryAsFloat(Number), 'Reject non-finite number');
    Column.AllowEmpty := False;
    try
      Cell.Clear;
      raise Exception.Create('Expected clear failure');
    except
      on E: EConvertError do Check(Cell.Value = 'NaN', 'Rejected clear preserves value');
    end;

    Column.DataType := mcdBoolean;
    Cell.AsBoolean := False;
    Check((Cell.Value = 'false') and Cell.TryAsBoolean(BooleanValue) and
      not BooleanValue and not Cell.IsEmpty, 'False is a value');
    try
      Cell.AsInteger := 1;
      raise Exception.Create('Expected incompatible setter failure');
    except
      on E: EConvertError do Check(Cell.Value = 'false', 'Rejected setter preserves value');
    end;

    Column.DataType := mcdDate;
    Column.DisplayFormat := 'dd/mm/yyyy';
    Cell.AsDate := EncodeDate(2024, 2, 29);
    Check((Cell.Value = '2024-02-29') and (Cell.AsDate = EncodeDate(2024, 2, 29)),
      'Civil date round trip');
    Cell.Value := '2023-02-29';
    Check(not Cell.TryAsDate(DateValue), 'Reject invalid leap date');
    try
      Cell.AsDate := EncodeDate(2024, 2, 29) + EncodeTime(12, 0, 0, 0);
      raise Exception.Create('Expected time rejection');
    except
      on E: EConvertError do Check(Cell.Value = '2023-02-29', 'Legacy date preserved');
    end;

    Column.DataType := mcdList;
    Column.ListItems.Add('Ready');
    Cell.AsString := 'Ready';
    Check(Cell.AsString = 'Ready', 'List caption');
    try
      Cell.AsString := 'ready';
      raise Exception.Create('Expected case-sensitive list rejection');
    except
      on E: EConvertError do Check(Cell.Value = 'Ready', 'Rejected caption preserves value');
    end;
    Column.AllowEmpty := True;
    Cell.Clear;
    Check(Cell.IsEmpty and (Cell.Value = ''), 'Clear allowed list');
    try
      Grid.Cells[1, 0] := 'outside';
      raise Exception.Create('Expected invalid cell index failure');
    except
      on E: ERangeError do Check(Grid.ColCount = 1, 'invalid cell index leaves schema intact');
    end;
    try
      Cell.Value := Grid.Cells[0, 1];
      raise Exception.Create('Expected invalid row index failure');
    except
      on E: ERangeError do Check(Grid.RowCount = 1, 'invalid row index leaves rows intact');
    end;
    Grid.Rows.Clear;
    Check((Grid.RowCount = 0) and (Grid.ColCount = 1), 'row removal retains the column count');
    Grid.Columns.Clear;
    Check((Grid.ColCount = 0) and (Grid.RowCount = 0), 'column removal updates the count');

    Column := Grid.Columns.Add;
    Column.Name := 'Editable';
    Grid.Columns.Add.Name := 'Required';
    Grid.Columns[1].AllowEmpty := False;
    Row := Grid.Rows.Add;
    SecondRow := Grid.Rows.Add;
    Row.Height := 38;
    Row.Cell(0).Value := 'first';
    Row.Cell(1).Value := 'required';
    SecondRow.Cell(0).Value := 'second';
    FirstCell := Row.Cell(0);
    SecondCell := Row.Cell(1);
    OriginalRowID := Row.ID;
    OriginalColumnID := Column.ID;
    Selection.LeftColumn := 0;
    Selection.RightColumn := 0;
    Selection.TopRow := 1;
    Selection.BottomRow := 1;
    Grid.Selection := Selection;
    Grid.OnValidateEdit := @Events.Validate;
    Grid.OnCellEdited := @Events.CellEdited;
    Events.AllowEdit := True;
    try
      Grid.ClearValues;
      raise Exception.Create('Expected required-column clear failure');
    except
      on E: EConvertError do
        Check((FirstCell.Value = 'first') and
          (SecondCell.Value = 'required') and (Grid.RowCount = 2) and
          (Grid.ColCount = 2),
          'ClearValues preflights required columns without partial changes');
    end;
    Grid.Columns[1].AllowEmpty := True;
    Selection.TopRow := 0;
    Selection.BottomRow := 0;
    Grid.Selection := Selection;
    Grid.BeginEdit;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernEdit then
        Editor := TModernEdit(Grid.Components[I]);
    Check((Editor <> nil) and Editor.Visible, 'Edit is active before clearing values');
    Editor.Text := 'pending';
    Events.AllowEdit := False;
    Check(not Grid.ClearValues and Editor.Visible and
      (FirstCell.Value = 'first') and (SecondCell.Value = 'required'),
      'Rejected edit leaves values and editor intact');
    Events.AllowEdit := True;
    Check(Grid.ClearValues and not Editor.Visible,
      'Accepted edit commits before clearing values');
    Check((Grid.RowCount = 2) and (Grid.ColCount = 2) and
      (Row.ID = OriginalRowID) and (Column.ID = OriginalColumnID) and
      (Row.Height = 38) and (Grid.Rows[0] = Row) and
      (Grid.Rows[1] = SecondRow) and (Row.Cell(0) = FirstCell) and
      (Row.Cell(1) = SecondCell) and (FirstCell.Value = '') and
      (SecondCell.Value = '') and (SecondRow.Cell(0).Value = '') and
      (Grid.SelectedRow = 0) and (Grid.SelectedColumn = 0),
      'ClearValues preserves schema, row and cell identities, height and selection');
    Check((Events.EditedCount = 1) and (Events.EditedColumn = 0) and
      (Events.EditedRow = 0) and (Events.EditedValue = 'pending') and
      not Grid.CanUndoEdit,
      'Only the accepted pending edit notifies and bulk clear invalidates edit history');

    Row.Cell(0).Value := 'retained after callback mutation';
    Row.Cell(1).Value := 'required after callback mutation';
    Selection.TopRow := 0;
    Selection.BottomRow := 0;
    Grid.Selection := Selection;
    Grid.BeginEdit;
    Editor.Text := 'accepted before callback mutation';
    Events.AddRowAfterEdit := True;
    Check(not Grid.ClearValues and (Grid.RowCount = 3) and
      (FirstCell.Value = 'accepted before callback mutation') and
      (SecondCell.Value = 'required after callback mutation'),
      'Structural mutation by edit callback cancels clearing but keeps its commit');
    TCollection(Grid.Rows).Delete(Grid.RowCount - 1);
    Check(Grid.ClearValues and (Grid.RowCount = 2) and
      (FirstCell.Value = '') and (SecondCell.Value = ''),
      'ClearValues completes after callback mutations stop');
    Check(Grid.ClearValues and (Grid.RowCount = 2) and (Grid.ColCount = 2),
      'Clearing already-empty values is a safe no-op');
  finally
    Events.Free;
    Grid.Free;
  end;
  WriteLn('PASS: typed cell conversions, locale, bounds, and invalid values');
end.
