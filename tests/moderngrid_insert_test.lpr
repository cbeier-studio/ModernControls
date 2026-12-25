program ModernGridInsertTest;
{$mode objfpc}{$H+}

uses Interfaces, SysUtils, Types, ModernGrid;

type
  TInsertGrid = class(TModernGrid)
    function FirstRowTop: Integer;
  end;

  TInsertObserver = class
    InsertedCount: Integer;
    procedure Validate(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
    procedure Inserted(Sender: TObject);
  end;

function TInsertGrid.FirstRowTop: Integer;
var Bounds: TRect;
begin
  Bounds := DataCellRect(0, 0);
  Result := Bounds.Top;
end;

procedure TInsertObserver.Validate(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  if ARow <> -1 then raise Exception.Create('Insert candidates must not have a row index');
  if AColumn = 0 then
  begin
    AValue := Trim(AValue);
    Accept := AValue <> 'veto';
  end;
end;

procedure TInsertObserver.Inserted(Sender: TObject);
begin
  Inc(InsertedCount);
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

var
  Grid: TInsertGrid;
  Observer: TInsertObserver;
  ErrorText: string;
  OriginalTop: Integer;
begin
  Grid := TInsertGrid.Create(nil);
  Observer := TInsertObserver.Create;
  try
    Grid.Options := Grid.Options + [mgoEditing];
    Grid.Columns.Add.Title := 'Name';
    Grid.Columns[0].AllowEmpty := False;
    Grid.Columns.Add.Title := 'Amount';
    Grid.Columns[1].DataType := mcdNumber;
    Grid.Columns[1].DecimalSeparator := ',';
    Grid.Columns.Add.Title := 'Date';
    Grid.Columns[2].DataType := mcdDate;
    Grid.Columns.Add.Title := 'Internal';
    Grid.Columns[3].Visible := False;
    Grid.OnValidateEdit := @Observer.Validate;
    Grid.OnRowInserted := @Observer.Inserted;

    Check(not Grid.InsertRow(['', '3,5', '2026-11-18', ''], ErrorText) and
      (Grid.Rows.Count = 0) and (Pos('Name', ErrorText) > 0), 'required field');
    Check(not Grid.InsertRow(['Ada', 'invalid', '2026-11-18', ''], ErrorText) and
      (Grid.Rows.Count = 0) and (Pos('Amount', ErrorText) > 0), 'typed value');
    Check(not Grid.InsertRow(['veto', '3,5', '2026-11-18', ''], ErrorText) and
      (Grid.Rows.Count = 0) and (Observer.InsertedCount = 0), 'validation veto');
    Check(not Grid.InsertRow(['Ada', '3,5', '2026-11-18', 'hidden'], ErrorText) and
      (Grid.Rows.Count = 0), 'hidden column rejects supplied values');
    Check(Grid.InsertRow([' Ada ', '3,5', '2026-11-18', ''], ErrorText), ErrorText);
    Check((Grid.Rows.Count = 1) and (Grid.Cell[0, 0].Value = 'Ada') and
      (Grid.Cell[1, 0].Value = '3,5') and (Observer.InsertedCount = 1), 'append after validation');

    Grid.FilterRowOptions.Visible := True;
    OriginalTop := Grid.FirstRowTop;
    Check(not Grid.InsertRowVisible, 'insertion row is opt-in');
    Grid.InsertRowVisible := True;
    Check(Grid.FirstRowTop > OriginalTop, 'insertion band follows the filter row');
    Grid.InsertRowVisible := False;
    Check(Grid.FirstRowTop = OriginalTop, 'hiding the band restores geometry');
    Check(Grid.SetTextFilter(0, mtfEquals, 'Ada'), 'filter setup');
    Check(Grid.InsertRow(['Bia', '2,5', '2026-11-18', ''], ErrorText), ErrorText);
    Check((Grid.Rows.Count = 2) and (Grid.VisibleRowCount = 1), 'active filter is preserved');
    Grid.ReadOnly := True;
    Check(not Grid.InsertRow(['Cia', '2,5', '2026-11-18', ''], ErrorText) and
      (Grid.Rows.Count = 2) and (Observer.InsertedCount = 2), 'read-only grid');
    WriteLn('PASS: insertion band geometry, typed validation, veto, permissions and projection');
  finally
    Grid.Free;
    Observer.Free;
  end;
end.
