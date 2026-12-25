program ModernGridInteractionJSONTest;
{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, ModernGrid;

type
  TObserver = class
    VetoColumn: Integer;
    SortChanges, FilterChanges: Integer;
    procedure BeforeSort(Sender: TObject; AColumn: Integer;
      ADirection: TModernSortDirection; var Allow: Boolean);
    procedure SortChanged(Sender: TObject);
    procedure FilterChanged(Sender: TObject);
  end;

procedure TObserver.BeforeSort(Sender: TObject; AColumn: Integer;
  ADirection: TModernSortDirection; var Allow: Boolean);
begin
  Allow := AColumn <> VetoColumn;
end;

procedure TObserver.SortChanged(Sender: TObject);
begin
  Inc(SortChanges);
end;

procedure TObserver.FilterChanged(Sender: TObject);
begin
  Inc(FilterChanges);
end;

procedure Check(Condition: Boolean; const MessageText: string);
begin
  if not Condition then raise Exception.Create(MessageText);
end;

const
  StateJSON = '{"format":"ModernGrid.Interaction","version":1,' +
    '"sort":[{"name":"Equipe","direction":"ascending"},{"name":"Nota","direction":"descending"}],' +
    '"filters":[{"name":"Nota","operation":"between","text":"2,5..4,5","type":"mcdNumber","decimalSeparator":","}]}';

var
  Grid: TModernGrid;
  Observer: TObserver;
  Output: TStringStream;
  Stored, FilterText, ErrorText: string;

  function Load(const Text: string): Boolean;
  var Input: TStringStream;
  begin
    Input := TStringStream.Create(Text);
    try
      Result := Grid.LoadInteractionJSON(Input, ErrorText);
    finally
      Input.Free;
    end;
  end;

begin
  Grid := TModernGrid.Create(nil);
  Observer := TObserver.Create;
  Output := TStringStream.Create('');
  try
    Grid.Columns.Add.Name := 'Nota';
    Grid.Columns[0].DataType := mcdNumber;
    Grid.Columns[0].DecimalSeparator := ',';
    Grid.Columns.Add.Name := 'Equipe';
    Grid.Rows.Add;
    Grid.Rows.Add;
    Grid.Rows.Add;
    Grid.Cell[0, 0].Value := '2,5';
    Grid.Cell[0, 1].Value := '4,5';
    Grid.Cell[0, 2].Value := '5,5';
    Grid.Cell[1, 0].Value := 'Équipe';
    Grid.Cell[1, 1].Value := 'Équipe';
    Grid.Cell[1, 2].Value := 'Other';
    Grid.OnBeforeSort := @Observer.BeforeSort;
    Grid.OnSortChanged := @Observer.SortChanged;
    Grid.OnFilterChanged := @Observer.FilterChanged;

    Observer.VetoColumn := 0;
    Check(not Load(StateJSON) and (Grid.SortCount = 0) and (Grid.VisibleRowCount = 3),
      'veto on second key must reject the entire state');
    Check((Observer.SortChanges = 0) and (Observer.FilterChanges = 0), 'no events on veto');
    Observer.VetoColumn := -2;
    Check(Load(StateJSON), ErrorText);
    Check((Grid.SortCount = 2) and (Grid.SortColumnAt(0) = 1) and
      (Grid.SortDirectionAt(1) = msdDescending), 'preserve sort priority');
    Check((Grid.VisibleRowCount = 2) and (Grid.ModelRowIndex(0) = 1), 'restore numeric range');
    Check((Observer.SortChanges = 1) and (Observer.FilterChanges = 1), 'emit once per changed scope');
    Check(Load(StateJSON) and (Observer.SortChanges = 1) and (Observer.FilterChanges = 1),
      'unchanged state emits no events');

    Grid.SaveInteractionJSON(Output);
    Stored := Output.DataString;
    Check(Pos('Équipe', Stored) = 0, 'row values are excluded');
    Check(not Load(StringReplace(StateJSON, '"Equipe"', '"Nota"', [])) and
      (Grid.SortCount = 2) and (Grid.VisibleRowCount = 2), 'duplicate keys preserve live state');
    Check(not Load(StringReplace(StateJSON, '2,5..4,5', '4,5..2,5', [])),
      'invalid filter operand is rejected');
    Check(Grid.ClearSort and Grid.ClearFilters, 'clear live state');
    Grid.MoveColumn(1, 0);
    Grid.Columns[1].DecimalSeparator := '.';
    Grid.Cell[1, 0].Value := '2.5';
    Grid.Cell[1, 1].Value := '4.5';
    Grid.Cell[1, 2].Value := '5.5';
    Check(Load(Stored), ErrorText);
    Check((Grid.SortColumnAt(0) = 0) and (Grid.VisibleRowCount = 2) and
      (Grid.GetTextFilter(1, FilterText) = mtfBetween) and (FilterText = '2.5..4.5'),
      'load after column move and decimal separator change');
    Check((Grid.Cell[0, 0].Value = 'Équipe') and (Grid.Cell[1, 1].Value = '4.5'),
      'loading interaction preserves model values and layout');
    WriteLn('PASS: JSON interaction, priorities, locale, veto and atomic validation');
  finally
    Output.Free;
    Grid.Free;
    Observer.Free;
  end;
end.
