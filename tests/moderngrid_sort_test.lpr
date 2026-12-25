program ModernGridSortTest;
{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, Types, Controls, LCLType, ModernEdit, ModernGrid;

type
  TSortGrid = class(TModernGrid)
  public
    procedure ClickHeader(X: Integer; Shift: TShiftState = []);
    procedure DragHeader(X, DestX: Integer);
    procedure NavigateDown;
    function RowRect(ARow: Integer): TRect;
  end;

  TSortObserver = class
    Veto, Mutate: Boolean;
    Changes: Integer;
    procedure BeforeSort(Sender: TObject; AColumn: Integer;
      Direction: TModernSortDirection; var Allow: Boolean);
    procedure SortChanged(Sender: TObject);
  end;

procedure TSortGrid.ClickHeader(X: Integer; Shift: TShiftState);
begin
  MouseDown(mbLeft, Shift, X, HeaderOptions.Height div 2);
  MouseUp(mbLeft, Shift, X, HeaderOptions.Height div 2);
end;

procedure TSortGrid.DragHeader(X, DestX: Integer);
begin
  MouseDown(mbLeft, [], X, HeaderOptions.Height div 2);
  MouseMove([ssLeft], DestX, HeaderOptions.Height div 2);
  MouseUp(mbLeft, [], DestX, HeaderOptions.Height div 2);
end;

procedure TSortGrid.NavigateDown;
var
  Key: Word;
begin
  Key := VK_DOWN;
  KeyDown(Key, [ssShift]);
end;

function TSortGrid.RowRect(ARow: Integer): TRect;
begin
  Result := DataCellRect(0, ARow);
end;

procedure TSortObserver.BeforeSort(Sender: TObject; AColumn: Integer;
  Direction: TModernSortDirection; var Allow: Boolean);
begin
  Allow := not Veto;
  if Mutate then TSortGrid(Sender).Cell[0, 0].Value := '3,5';
end;

procedure TSortObserver.SortChanged(Sender: TObject);
begin
  Inc(Changes);
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

procedure CheckOrder(AGrid: TSortGrid; const AExpected: array of Integer);
var
  I: Integer;
begin
  for I := Low(AExpected) to High(AExpected) do
  begin
    Check(AGrid.ModelRowIndex(I) = AExpected[I], 'Visual order');
    Check(AGrid.ViewRowIndex(AExpected[I]) = I, 'Inverse mapping');
  end;
end;

var
  Grid: TSortGrid;
  Observer: TSortObserver;
  NumberColumn, TextColumn: TModernColumn;
  Selection: TModernGridSelection;
  Editor: TModernEdit;
  I: Integer;
begin
  Grid := TSortGrid.Create(nil);
  Observer := TSortObserver.Create;
  try
    Grid.SetBounds(0, 0, 400, 300);
    Grid.Options := Grid.Options + [mgoMultiSelect];
    NumberColumn := Grid.Columns.Add;
    NumberColumn.Title := 'Amount';
    NumberColumn.DataType := mcdNumber;
    NumberColumn.DecimalSeparator := ',';
    NumberColumn.DisplayFormat := '0';
    TextColumn := Grid.Columns.Add;
    TextColumn.Title := 'Amount';
    Check(Grid.FindColumnByTitle('amount') = NumberColumn, 'First matching title');
    Check(Grid.FindColumnByTitle('missing') = nil, 'Unknown title');
    Grid.Rows.Add.Cell(0).Value := '10,5';
    Grid.Rows.Add.Cell(0).Value := '2,5';
    Grid.Rows.Add.Cell(0).Value := '2,50';
    Grid.Rows.Add.Cell(0).Value := ' ';
    Grid.Rows.Add.Cell(0).Value := 'legacy';
    Grid.Rows[1].Height := 39;

    Selection.LeftColumn := 0;
    Selection.RightColumn := 0;
    Selection.TopRow := 1;
    Selection.BottomRow := 1;
    Grid.Selection := Selection;
    Check(Grid.SortBy(0, msdAscending), 'Sort by code');
    CheckOrder(Grid, [1, 2, 0, 3, 4]);
    Check(Grid.SelectedRow = 1, 'Active row preserved');
    Check(Grid.RowRect(1).Top = Grid.HeaderOptions.Height, 'Sorted cell layout');
    Check(Grid.RowRect(2).Top = Grid.HeaderOptions.Height + 39, 'Sorted row heights');
    Grid.NavigateDown;
    Check(Grid.SelectedRow = 2, 'Navigation follows view');
    Check(Grid.IsCellSelected(0, 1) and Grid.IsCellSelected(0, 2) and
      not Grid.IsCellSelected(0, 0), 'Shift extends along sorted rows');

    Grid.OnBeforeSort := @Observer.BeforeSort;
    Grid.OnSortChanged := @Observer.SortChanged;
    Observer.Veto := True;
    Check(not Grid.ClearSort, 'Veto sort');
    CheckOrder(Grid, [1, 2, 0, 3, 4]);
    Observer.Veto := False;
    Observer.Mutate := True;
    Check(not Grid.ClearSort, 'Callback mutation aborts sort request');
    Check(Observer.Changes = 0, 'Rejected updates emit no event');
    Observer.Mutate := False;

    Grid.ClickHeader(20);
    Check(Grid.SortDirection = msdAscending, 'Header sorting defaults off');
    Grid.HeaderOptions.Sorting := True;
    Grid.ClickHeader(NumberColumn.Width - 1);
    Check(Grid.SortDirection = msdAscending, 'Resize boundary does not sort');
    Grid.DragHeader(20, 26);
    Check(Grid.SortDirection = msdAscending, 'Drag does not sort');
    Grid.ClickHeader(20);
    CheckOrder(Grid, [0, 1, 2, 3, 4]);
    Check(Grid.SortDirection = msdDescending, 'Header toggles descending');
    Grid.ClickHeader(20);
    Check(Grid.SortDirection = msdNone, 'Header clears order');
    CheckOrder(Grid, [0, 1, 2, 3, 4]);
    Grid.ClickHeader(20);
    CheckOrder(Grid, [1, 2, 0, 3, 4]);
    Check(Observer.Changes = 3, 'One event per accepted click');

    Grid.BeginEdit;
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernEdit then
        Editor := TModernEdit(Grid.Components[I]);
    Check(Editor <> nil, 'Text editor created');
    Editor.Text := 'invalid';
    Check(not Grid.ClearSort, 'Invalid candidate blocks sort');
    CheckOrder(Grid, [1, 2, 0, 3, 4]);
    Editor.Text := '7,5';
    CheckOrder(Grid, [1, 2, 0, 3, 4]);
    Grid.CommitEdit;
    CheckOrder(Grid, [1, 0, 2, 3, 4]);
    Check(Grid.SelectedRow = 2, 'Commit preserves active record');

    Grid.MoveColumn(0, 1);
    Check(Grid.SortColumn = 1, 'Sort key moves with its column');
    CheckOrder(Grid, [1, 0, 2, 3, 4]);
    NumberColumn.Sortable := False;
    Check(Grid.SortDirection = msdNone, 'Disabling active column clears sort');
    Check(not Grid.SortBy(1, msdAscending), 'Unsortable column rejects request');
    Check(Grid.FindColumnByTitle('Amount') = TextColumn, 'Title lookup follows storage order');

    TextColumn.DataType := mcdDate;
    Grid.Cell[0, 0].AsDate := EncodeDate(2025, 2, 1);
    Grid.Cell[0, 1].AsDate := EncodeDate(2024, 12, 1);
    Grid.Cell[0, 2].Value := '2025-02-30';
    Check(Grid.SortBy(0, msdAscending), 'Date sort');
    CheckOrder(Grid, [1, 0, 3, 4, 2]);
    TextColumn.DataType := mcdText;
    Grid.BeginUpdate;
    try
      Grid.Cell[0, 0].Value := 'á';
      Grid.Cell[0, 1].Value := 'a';
      Grid.Cell[0, 2].Value := 'A';
    finally
      Grid.EndUpdate;
    end;
    CheckOrder(Grid, [2, 1, 0, 3, 4]);
    Grid.Cell[0, 0].Value := 'a';
    NumberColumn.Sortable := True;
    Grid.ClickHeader(TextColumn.Width + 20, [ssModifier]);
    Check(Grid.SortCount = 2, 'Modified click appends a key');
    Check((Grid.SortColumnAt(0) = 0) and (Grid.SortColumnAt(1) = 1), 'Key priorities');
    CheckOrder(Grid, [2, 1, 0, 3, 4]);
    Grid.ClickHeader(TextColumn.Width + 20, [ssModifier]);
    Check(Grid.SortDirectionAt(1) = msdDescending, 'Modified click reverses in place');
    CheckOrder(Grid, [2, 0, 1, 3, 4]);
    Grid.ClickHeader(20, [ssModifier]);
    Grid.ClickHeader(20, [ssModifier]);
    Check((Grid.SortCount = 1) and (Grid.SortColumn = 1), 'Removing primary promotes secondary');
    CheckOrder(Grid, [2, 0, 1, 3, 4]);
    Grid.ClickHeader(20, [ssModifier]);
    Grid.ClickHeader(20);
    Check((Grid.SortCount = 1) and (Grid.SortColumn = 0) and
      (Grid.SortDirection = msdAscending), 'Simple click replaces multiple keys');
    Grid.ClickHeader(TextColumn.Width + 20, [ssModifier]);
    TextColumn.Sortable := False;
    Check((Grid.SortCount = 1) and (Grid.SortColumn = 1), 'Disabled primary is removed');
    Check(Grid.ClearSort and (Grid.SortCount = 0), 'Clear all keys');

  finally
    Observer.Free;
    Grid.Free;
  end;
  WriteLn('PASS: stable typed sorting, header gestures, callbacks and projection');
end.
