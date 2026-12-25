program ModernGridEditSessionTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, ModernGrid, ModernMemo;

type
  TObserver = class
    Reject, ReentrantAccepted: Boolean;
    Validations, Commits: Integer;
    procedure ValidateEdit(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
    procedure CellEdited(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
    procedure SelectEditor(Sender: TObject; AColumn, ARow: Integer;
      var AEditorKind: TModernColumnEditorKind);
  end;

procedure Check(Condition: Boolean; const Message: string);
begin
  if not Condition then
    raise Exception.Create(Message);
end;

procedure TObserver.ValidateEdit(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Inc(Validations);
  ReentrantAccepted := TModernGrid(Sender).TryCommitEdit;
  Accept := not Reject;
end;

procedure TObserver.CellEdited(Sender: TObject; AColumn, ARow: Integer;
  const AValue: string);
begin
  Inc(Commits);
end;

procedure TObserver.SelectEditor(Sender: TObject; AColumn, ARow: Integer;
  var AEditorKind: TModernColumnEditorKind);
begin
  if AColumn = 0 then
    AEditorKind := mcekMemo;
end;

var
  Grid: TModernGrid;
  Observer: TObserver;
  Session: TModernGridEditSession;
  Range: TModernGridSelection;
  Editor: TModernMemo;
  I: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Observer := TObserver.Create;
  try
    Grid.SetBounds(0, 0, 190, 140);
    Grid.Options := Grid.Options + [mgoEditing];
    Grid.ColCount := 2;
    Grid.RowCount := 30;
    Grid.Cells[0, 0] := 'original';
    Grid.Columns[1].DataType := mcdDateTime;
    Grid.Cells[1, 0] := '2026-11-23T10:20:30';
    Grid.OnSelectEditor := @Observer.SelectEditor;
    Grid.OnValidateEdit := @Observer.ValidateEdit;
    Grid.OnCellEdited := @Observer.CellEdited;
    FillChar(Range, SizeOf(Range), 0);
    Grid.Selection := Range;
    Check(not Grid.TryGetEditSession(Session) and (Session.Column = -1) and
      (Session.Row = -1) and (Session.EditorType = mgetNone) and not Session.EditorVisible,
      'A selected cell alone does not imply editing');

    Grid.BeginEdit;
    Check(Grid.TryGetEditSession(Session) and (Session.Column = 0) and (Session.Row = 0) and
      (Session.DataType = mcdText) and (Session.EditorType = mgetMemo) and Session.EditorVisible,
      'The session reports the effective editor override and storage indices');
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernMemo) and TModernMemo(Grid.Components[I]).Visible then
        Editor := TModernMemo(Grid.Components[I]);
    Check(Editor <> nil, 'Memo editor is present');
    Editor.Text := 'pending';
    Grid.VerticalScrollPosition := High(Integer);
    Check(Grid.TryGetEditSession(Session) and (Session.Row = 0) and not Session.EditorVisible and
      (Session.EditorType = mgetMemo) and (Grid.Cells[0, 0] = 'original'),
      'Scrolling out of the viewport hides the editor and preserves the session');
    Grid.VerticalScrollPosition := 0;
    Check(Grid.TryGetEditSession(Session) and Session.EditorVisible and (Editor.Text = 'pending'),
      'Scrolling back restores the same editor and candidate');

    Observer.Reject := True;
    Check(not Grid.TryCommitEdit and Grid.TryGetEditSession(Session) and
      Session.EditorVisible and (Editor.Text = 'pending') and (Grid.Cells[0, 0] = 'original') and
      (Observer.Validations = 1) and (Observer.Commits = 0),
      'Rejected public commit retains the editor and candidate');
    Observer.Reject := False;
    Check(Grid.TryCommitEdit and not Observer.ReentrantAccepted and
      (Observer.Validations = 2) and (Observer.Commits = 1),
      'Accepted public commit returns true and blocks reentrant validation');
    Check((Grid.Cells[0, 0] = 'pending') and not Grid.TryGetEditSession(Session) and
      (Session.EditorType = mgetNone) and (Session.Column = -1),
      'Commit closes and resets the session');
    Check(Grid.TryCommitEdit and (Observer.Commits = 1), 'Confirming with no edit is a successful no-op');
    Grid.BeginEdit;
    Check(Grid.TryCommitEdit and (Observer.Validations = 2) and (Observer.Commits = 1),
      'Confirming unchanged text closes it without validation or change events');

    Range.LeftColumn := 1;
    Range.RightColumn := 1;
    Grid.Selection := Range;
    Grid.BeginEdit;
    Check(Grid.TryGetEditSession(Session) and (Session.Column = 1) and
      (Session.DataType = mcdDateTime) and (Session.EditorType = mgetText),
      'Date-time is distinguished from its effective text editor');
    Grid.CancelEdit;
    Check(not Grid.TryGetEditSession(Session), 'Cancel closes the session');

    Grid.BeginEdit;
    Grid.DeleteRow(0);
    Check(not Grid.TryGetEditSession(Session),
      'Removing the edited row cancels the session');
    WriteLn('PASS: edit session indices, effective editor, clipping, commit and cancellation');
  finally
    Observer.Free;
    Grid.Free;
  end;
end.
