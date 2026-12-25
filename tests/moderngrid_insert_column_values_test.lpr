program ModernGridInsertColumnValuesTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, ModernGrid;

type
  TObserver = class
    BeforeCalls, AfterCalls: Integer;
    Veto, MutateBefore, MutateConfigure, DuplicateName: Boolean;
    procedure Configure(Sender: TObject; AColumn: TModernColumn);
    procedure BeforeChange(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer; var Allow: Boolean);
    procedure AfterChange(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer);
  end;

procedure Check(Condition: Boolean; const Message: string);
begin
  if not Condition then
    raise Exception.Create(Message);
end;

procedure TObserver.Configure(Sender: TObject; AColumn: TModernColumn);
begin
  Check((AColumn.Collection = nil) and (AColumn.Width = 156),
    'Configuration sees a detached column with the grid default width');
  AColumn.Name := 'Amount';
  if DuplicateName then
    AColumn.Name := LowerCase(TModernGrid(Sender).Columns[0].Name);
  AColumn.Title := 'Initial amount';
  AColumn.DataType := mcdNumber;
  AColumn.DecimalSeparator := '.';
  AColumn.AllowEmpty := False;
  AColumn.ReadOnly := True;
  if MutateConfigure then
    TModernGrid(Sender).Cells[0, 0] := 'Changed by configuration';
end;

procedure TObserver.BeforeChange(Sender: TObject; AArea: TModernGridStructureArea;
  AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer; var Allow: Boolean);
begin
  Check(TModernGrid(Sender).ColCount = 2, 'Veto sees the original schema');
  Inc(BeforeCalls);
  Allow := not Veto;
  if MutateBefore then
    TModernGrid(Sender).Cells[0, 0] := 'Changed by veto callback';
end;

procedure TObserver.AfterChange(Sender: TObject; AArea: TModernGridStructureArea;
  AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer);
var
  Grid: TModernGrid;
begin
  Inc(AfterCalls);
  Grid := TModernGrid(Sender);
  Check((AArea = mgsaColumns) and (AChange = mgscInsert) and (AIndex = -1) and
    (ATargetIndex = 0), 'Insertion uses the regular structural event');
  Check((Grid.Columns[0].Name = 'Amount') and (Grid.Columns[0].Title = 'Initial amount') and
    Grid.Columns[0].ReadOnly, 'The notification sees the configured column');
  Check((Grid.Cells[0, 0] = '02.50') and (Grid.Cells[0, 1] = '') and
    (Grid.Cells[1, 0] = 'Changed by veto callback'), 'The notification sees initialized and shifted values');
end;

var
  Grid: TModernGrid;
  Observer: TObserver;
  Column, OriginalColumn: TModernColumn;
  OriginalCell: TModernCell;
  Selected: TModernGridSelection;
begin
  Grid := TModernGrid.Create(nil);
  Observer := TObserver.Create;
  try
    Grid.DefaultColWidth := 156;
    Grid.ColCount := 2;
    Grid.RowCount := 2;
    OriginalColumn := Grid.Columns[0];
    OriginalCell := Grid.Rows[0].Cell(0);
    OriginalCell.Value := 'Original';
    FillChar(Selected, SizeOf(Selected), 0);
    Grid.Selection := Selected;
    Grid.OnBeforeStructureChange := @Observer.BeforeChange;
    Grid.OnStructureChanged := @Observer.AfterChange;
    Grid.MarkClean;
    try
      Grid.InsertColumnWithValues(0, ['02.50', 'wrong'], @Observer.Configure);
      raise Exception.Create('Expected invalid number rejection');
    except
      on E: EConvertError do ;
    end;
    try
      Grid.InsertColumnWithValues(0, [''], @Observer.Configure);
      raise Exception.Create('Expected explicit empty value rejection');
    except
      on E: EConvertError do ;
    end;
    try
      Grid.InsertColumnWithValues(0, ['1', '2', '3']);
      raise Exception.Create('Expected excess values rejection');
    except
      on E: ERangeError do ;
    end;
    Observer.DuplicateName := True;
    try
      Grid.InsertColumnWithValues(0, ['1'], @Observer.Configure);
      raise Exception.Create('Expected duplicate name rejection');
    except
      on E: EConvertError do ;
    end;
    Observer.DuplicateName := False;
    Check((Grid.ColCount = 2) and (Observer.BeforeCalls = 0) and not Grid.Modified,
      'Invalid input leaves the grid and structure events untouched');
    Observer.MutateConfigure := True;
    Check(Grid.InsertColumnWithValues(0, ['02.50'], @Observer.Configure) = nil,
      'Configuration mutation cancels insertion');
    Observer.MutateConfigure := False;
    Check(Observer.BeforeCalls = 0, 'Configuration mutation stops before the veto callback');
    Observer.Veto := True;
    Check(Grid.InsertColumnWithValues(0, ['02.50'], @Observer.Configure) = nil, 'Veto cancels insertion');
    Observer.Veto := False;
    Observer.MutateBefore := True;
    Check(Grid.InsertColumnWithValues(0, ['02.50'], @Observer.Configure) = nil,
      'Mutation during the veto callback cancels insertion');
    Observer.MutateBefore := False;
    Check((Grid.ColCount = 2) and (Observer.AfterCalls = 0), 'Canceled insertions never notify');

    Column := Grid.InsertColumnWithValues(0, ['02.50'], @Observer.Configure);
    Check((Column <> nil) and (Column = Grid.Columns[0]) and (Observer.AfterCalls = 1),
      'Accepted insertion returns the installed column and notifies once');
    Check((Grid.Columns[1] = OriginalColumn) and (Grid.Rows[0].Cell(1) = OriginalCell) and
      (Grid.Selection.LeftColumn = 1) and (Grid.Selection.RightColumn = 1),
      'Old columns, cells and selection retain their identities');

    Grid.OnBeforeStructureChange := nil;
    Grid.OnStructureChanged := nil;
    Grid.Columns[2].Name := 'Column4';
    Column := Grid.InsertColumnWithValues(Grid.ColCount, ['Tail']);
    Check((Column.Name = 'Column5') and (Grid.Cells[Column.Index, 0] = 'Tail') and
      (Grid.Cells[Column.Index, 1] = ''), 'Default configuration supplies a unique name and allows omitted rows');
    WriteLn('PASS: staged column insertion with initial values');
  finally
    Grid.Free;
    Observer.Free;
  end;
end.
