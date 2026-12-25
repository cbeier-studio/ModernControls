program ModernGridTrySelectCellTest;
{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, ModernGrid, ModernMemo;

type
  TObserver = class
    Veto, Mutate, Reenter, RejectEdit: Boolean;
    BeforeCalls, Changes: Integer;
    procedure BeforeSelect(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
    procedure SelectionChanged(Sender: TObject);
    procedure ValidateEdit(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
  end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then
    raise Exception.Create(AMessage);
end;

procedure TObserver.BeforeSelect(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
var
  Grid: TModernGrid;
begin
  Grid := TModernGrid(Sender);
  Inc(BeforeCalls);
  Allow := not Veto;
  if Reenter then
    Check(not Grid.TrySelectCell(0, 0), 'Recursive selection is blocked');
  if Mutate then
    Grid.Cells[0, 0] := 'callback mutation';
end;

procedure TObserver.SelectionChanged(Sender: TObject);
begin
  Inc(Changes);
end;

procedure TObserver.ValidateEdit(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Accept := not RejectEdit;
end;

var
  Grid: TModernGrid;
  Observer: TObserver;
  Span: TModernGridSelection;
  Session: TModernGridEditSession;
  I: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Observer := TObserver.Create;
  try
    Grid.OnBeforeSelectCell := @Observer.BeforeSelect;
    Grid.OnSelectionChanged := @Observer.SelectionChanged;
    Check(not Grid.TrySelectCell(0, 0), 'Empty grid rejects selection');
    Grid.SetBounds(0, 0, 220, 140);
    Grid.ColCount := 4;
    Grid.RowCount := 30;
    Grid.Columns[1].Visible := False;
    Observer.Changes := 0;
    Check(not Grid.TrySelectCell(-1, 0) and not Grid.TrySelectCell(0, 30) and
      not Grid.TrySelectCell(1, 0) and (Observer.BeforeCalls = 0) and
      (Observer.Changes = 0), 'Invalid and hidden targets are rejected before callbacks');

    Observer.Reenter := True;
    Check(Grid.TrySelectCell(3, 29) and (Grid.SelectedColumn = 3) and (Grid.SelectedRow = 29) and
      (Grid.HorizontalScrollPosition > 0) and (Grid.VerticalScrollPosition > 0) and
      (Observer.Changes = 1), 'Selection activates and reveals a distant cell');
    Observer.Reenter := False;
    Check(Grid.TrySelectCell(3, 29) and (Observer.Changes = 1), 'An unchanged selection is accepted without notification');
    Observer.Veto := True;
    Check(not Grid.TrySelectCell(0, 0) and (Grid.SelectedRow = 29) and
      (Observer.Changes = 1), 'Veto preserves the selection');
    Observer.Veto := False;
    Observer.Mutate := True;
    Check(not Grid.TrySelectCell(0, 0) and (Grid.SelectedRow = 29),
      'Callback data mutation interrupts selection');
    Observer.Mutate := False;

    Grid.Cells[0, 5] := 'keep';
    Grid.Cells[0, 9] := 'keep';
    Check(Grid.SetTextFilter(0, mtfEquals, 'keep'), 'Filter set');
    Check(not Grid.TrySelectCell(0, 0) and Grid.TrySelectCell(0, 9) and
      (Grid.SelectedRow = 9), 'Filter rejects excluded rows and retains model indices');
    Check(Grid.ClearFilters, 'Filter cleared');

    Span.LeftColumn := 2;
    Span.RightColumn := 3;
    Span.TopRow := 1;
    Span.BottomRow := 2;
    Check(Grid.MergeRange(Span), 'Merge setup');
    Check(Grid.TrySelectCell(3, 2) and (Grid.SelectedColumn = 2) and
      (Grid.SelectedRow = 1), 'A merged member selects its anchor');

    Grid.Options := Grid.Options + [mgoEditing];
    Grid.Columns[0].EditorKind := mcekMemo;
    Grid.OnValidateEdit := @Observer.ValidateEdit;
    Check(Grid.TrySelectCell(0, 0) and Grid.TryBeginEdit, 'Edit setup');
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernMemo) and TModernMemo(Grid.Components[I]).Visible then
        TModernMemo(Grid.Components[I]).Text := 'edited';
    Observer.RejectEdit := True;
    Check(not Grid.TrySelectCell(0, 5) and (Grid.SelectedRow = 0) and Grid.TryGetEditSession(Session),
      'Rejected commit retains the active cell and editor');
    Observer.RejectEdit := False;
    Check(Grid.TrySelectCell(0, 5) and (Grid.SelectedRow = 5) and (Grid.Cells[0, 0] = 'edited'),
      'Accepted commit stores the value and selects the destination');
    WriteLn('PASS: programmatic cell selection, visibility, veto, merge and pending edits');
  finally
    Grid.Free;
    Observer.Free;
  end;
end.
