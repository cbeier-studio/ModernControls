program ModernGridTryClearSelectionTest;
{$mode objfpc}{$H+}

uses Interfaces, SysUtils, ModernGrid, ModernMemo;

type
  TObserver = class
    RejectEdit: Boolean;
    Changes, BeforeCalls, Commits: Integer;
    procedure Changed(Sender: TObject);
    procedure BeforeSelect(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
    procedure ValidateEdit(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
    procedure CellEdited(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
  end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then
    raise Exception.Create(AMessage);
end;

procedure TObserver.Changed(Sender: TObject);
begin
  Inc(Changes);
end;

procedure TObserver.BeforeSelect(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
begin
  Inc(BeforeCalls);
  Allow := False;
end;

procedure TObserver.ValidateEdit(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Check(not TModernGrid(Sender).TryClearSelection, 'Reentrant clear from validation is blocked');
  Accept := not RejectEdit;
end;

procedure TObserver.CellEdited(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
begin
  Check(not TModernGrid(Sender).TryClearSelection, 'Reentrant clear from the commit notification is blocked');
  Inc(Commits);
end;

var
  Grid: TModernGrid;
  Observer: TObserver;
  First, Last: TModernGridSelection;
  Session: TModernGridEditSession;
  Editor: TModernMemo;
  I: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Observer := TObserver.Create;
  try
    Grid.OnSelectionChanged := @Observer.Changed;
    Check(Grid.TryClearSelection and (Observer.Changes = 0), 'An empty selection clears silently');
    Grid.SetBounds(0, 0, 300, 160);
    Grid.ColCount := 2;
    Grid.RowCount := 2;
    Grid.Options := Grid.Options + [mgoMultiSelect, mgoEditing];
    Grid.Columns[1].EditorKind := mcekMemo;
    Grid.Cells[1, 1] := 'original';
    FillChar(First, SizeOf(First), 0);
    Last.LeftColumn := 1;
    Last.RightColumn := 1;
    Last.TopRow := 1;
    Last.BottomRow := 1;
    Grid.SelectionRanges := [First, Last];
    Check((Length(Grid.SelectionRanges) = 2) and Grid.TryBeginEdit, 'Disjoint selection and edit setup');
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernMemo) and TModernMemo(Grid.Components[I]).Visible then
        Editor := TModernMemo(Grid.Components[I]);
    Check(Editor <> nil, 'Memo editor exists');
    Editor.Text := 'updated';
    Grid.OnBeforeSelectCell := @Observer.BeforeSelect;
    Grid.OnValidateEdit := @Observer.ValidateEdit;
    Grid.OnCellEdited := @Observer.CellEdited;
    Observer.Changes := 0;
    Observer.RejectEdit := True;
    Check(not Grid.TryClearSelection and (Length(Grid.SelectionRanges) = 2) and
      (Grid.SelectedColumn = 1) and (Grid.SelectedRow = 1) and Grid.TryGetEditSession(Session) and
      (Editor.Text = 'updated') and (Grid.Cells[1, 1] = 'original') and
      (Observer.Changes = 0) and (Observer.Commits = 0), 'Rejected edit preserves ranges and candidate');

    Observer.RejectEdit := False;
    Check(Grid.TryClearSelection and (Length(Grid.SelectionRanges) = 0) and
      (Grid.SelectedColumn = -1) and (Grid.SelectedRow = -1) and not Grid.TryGetEditSession(Session) and
      (Grid.Cells[1, 1] = 'updated') and (Observer.Changes = 1) and (Observer.Commits = 1) and
      (Observer.BeforeCalls = 0), 'Accepted edit commits and clears all ranges with one notification');

    Grid.OnBeforeSelectCell := nil;
    Grid.SelectionRanges := [First, Last];
    Grid.DeleteSelectionRange(1);
    Check((Grid.SelectedRow = -1) and (Length(Grid.SelectionRanges) = 1), 'Only an additional range remains');
    Observer.Changes := 0;
    Check(Grid.TryClearSelection and (Length(Grid.SelectionRanges) = 0) and
      (Observer.Changes = 1), 'Clearing additional ranges alone notifies');
    Check(Grid.TryClearSelection and (Observer.Changes = 1), 'Repeating a clear is silent');
    WriteLn('PASS: clearing selection, additional ranges, pending edit and notification');
  finally
    Grid.Free;
    Observer.Free;
  end;
end.
