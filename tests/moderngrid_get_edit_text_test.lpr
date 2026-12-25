program ModernGridGetEditTextTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, ModernGrid, ModernEdit, ModernMemo, ModernNumberBox;

type
  TObserver = class
    Calls, Validated, Edited, MaskCalls: Integer;
    Veto, DeleteRow, Masked, ReentrantBegin: Boolean;
    Initial, Candidate, Mask, ExpectedColumnMask: string;
    ReplaceMask, DeleteInMask, DeleteInSelect: Boolean;
    Kind: TModernColumnEditorKind;
    KindCalls: Integer;
    procedure SelectEditor(Sender: TObject; AColumn, ARow: Integer;
      var AEditorKind: TModernColumnEditorKind);
    procedure BeforeEdit(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
    procedure GetMask(Sender: TObject; AColumn, ARow: Integer; var AMask: string);
    procedure GetText(Sender: TObject; AColumn, ARow: Integer; var AText: string);
    procedure Validate(Sender: TObject; AColumn, ARow: Integer; var AText: string;
      var Accept: Boolean);
    procedure CellEdited(Sender: TObject; AColumn, ARow: Integer; const AText: string);
  end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then
    raise Exception.Create(Description);
end;

procedure TObserver.BeforeEdit(Sender: TObject; AColumn, ARow: Integer; var Allow: Boolean);
begin
  ReentrantBegin := TModernGrid(Sender).TryBeginEdit;
  Allow := not Veto;
end;

procedure TObserver.SelectEditor(Sender: TObject; AColumn, ARow: Integer;
  var AEditorKind: TModernColumnEditorKind);
begin
  Inc(KindCalls);
  AEditorKind := Kind;
  TModernGrid(Sender).BeginEdit;
  if DeleteInSelect then
    TModernGrid(Sender).Rows.Delete(ARow);
end;

procedure TObserver.GetMask(Sender: TObject; AColumn, ARow: Integer; var AMask: string);
begin
  Inc(MaskCalls);
  Check((AColumn = 0) and (ARow = 0) and (AMask = ExpectedColumnMask),
    'Mask hook sees storage indices and the column default');
  if ReplaceMask then
    AMask := Mask;
  if DeleteInMask then
    TModernGrid(Sender).Rows.Delete(ARow);
end;

procedure TObserver.GetText(Sender: TObject; AColumn, ARow: Integer; var AText: string);
begin
  Inc(Calls);
  Check((AColumn = 0) and (ARow = 0), 'Receives storage indices');
  Initial := AText;
  TModernGrid(Sender).BeginEdit;
  if Masked then
    AText := 'AB1234'
  else
    AText := 'Sugestão 東京';
  if DeleteRow then
    TModernGrid(Sender).Rows.Delete(ARow);
end;

procedure TObserver.Validate(Sender: TObject; AColumn, ARow: Integer; var AText: string;
  var Accept: Boolean);
begin
  Inc(Validated);
  Candidate := AText;
end;

procedure TObserver.CellEdited(Sender: TObject; AColumn, ARow: Integer; const AText: string);
begin
  Inc(Edited);
end;

function VisibleTextEditor(Grid: TModernGrid): TModernEdit;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Grid.ComponentCount - 1 do
    if (Grid.Components[I] is TModernEdit) and TModernEdit(Grid.Components[I]).Visible then
      Exit(TModernEdit(Grid.Components[I]));
end;

function VisibleMemo(Grid: TModernGrid): TModernMemo;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Grid.ComponentCount - 1 do
    if (Grid.Components[I] is TModernMemo) and TModernMemo(Grid.Components[I]).Visible then
      Exit(TModernMemo(Grid.Components[I]));
end;

var
  Grid: TModernGrid;
  Observer: TObserver;
  Selection: TModernGridSelection;
  Editor: TModernEdit;
  Memo: TModernMemo;
  Calls, I: Integer;
  NumberEditor: TModernNumberBox;
begin
  Grid := TModernGrid.Create(nil);
  Observer := TObserver.Create;
  try
    Grid.ColCount := 1;
    Grid.RowCount := 2;
    Grid.Options := Grid.Options + [mgoEditing];
    Grid.Cells[0, 0] := 'legacy';
    FillChar(Selection, SizeOf(Selection), 0);
    Grid.Selection := Selection;
    Grid.OnBeforeEdit := @Observer.BeforeEdit;
    Grid.OnGetEditText := @Observer.GetText;
    Grid.OnValidateEdit := @Observer.Validate;
    Grid.OnCellEdited := @Observer.CellEdited;
    Grid.MarkClean;

    Grid.Columns[0].ReadOnly := True;
    Check(not Grid.TryBeginEdit and (Observer.Calls = 0), 'A protected cell cannot open an editor');
    Grid.Columns[0].ReadOnly := False;
    Observer.Veto := True;
    Check(not Grid.TryBeginEdit and not Observer.ReentrantBegin and
      (Observer.Calls = 0) and (VisibleTextEditor(Grid) = nil),
      'BeforeEdit can veto the hook and a reentrant call is rejected');
    Observer.Veto := False;

    Check(Grid.TryBeginEdit and not Observer.ReentrantBegin, 'The original call can open the editor');
    Check(Grid.TryBeginEdit and (Observer.Calls = 1), 'Calling again keeps the visible session');
    Editor := VisibleTextEditor(Grid);
    Check((Editor <> nil) and (Editor.Text = 'Sugestão 東京') and (Observer.Initial = 'legacy') and
      (Observer.Calls = 1), 'The editor receives the transformed text and blocks reentry');
    Grid.CommitEdit;
    Check((Grid.Cells[0, 0] = 'legacy') and (Observer.Validated = 0) and (Observer.Edited = 0) and
      not Grid.Modified, 'Untouched commit preserves raw value and skips notifications');

    Grid.BeginEdit;
    VisibleTextEditor(Grid).Text := 'discard';
    Grid.CancelEdit;
    Check((Grid.Cells[0, 0] = 'legacy') and not Grid.Modified, 'Cancel preserves raw value');

    Grid.BeginEdit;
    VisibleTextEditor(Grid).Text := 'changed';
    Grid.CommitEdit;
    Check((Grid.Cells[0, 0] = 'changed') and (Observer.Candidate = 'changed') and
      (Observer.Edited = 1), 'A changed candidate follows standard validation and commit');

    Grid.Columns[0].EditMask := '>LL-0000;0;_';
    Observer.ExpectedColumnMask := Grid.Columns[0].EditMask;
    Grid.OnGetEditMask := @Observer.GetMask;
    Observer.Masked := True;
    Grid.BeginEdit;
    Check(VisibleTextEditor(Grid).Text = 'AB-1234', 'The mask formats the replacement text');
    Grid.CommitEdit;
    Check((Grid.Cells[0, 0] = 'changed') and (Observer.Edited = 1),
      'Untouched masked commit preserves the stored value');
    Observer.ReplaceMask := True;
    Observer.Mask := '>LL\/0000;1;_';
    Grid.BeginEdit;
    Editor := VisibleTextEditor(Grid);
    Check((Editor <> nil) and (Editor.Text = 'AB/1234') and (Observer.MaskCalls = 2),
      'An alternate mask is applied before the initial text');
    Observer.Mask := '>LL-0000;0;_';
    Editor.Text := 'CD/5678';
    Grid.CommitEdit;
    Check((Grid.Cells[0, 0] = 'CD/5678') and (Observer.Candidate = 'CD/5678') and
      (Observer.MaskCalls = 2) and (Observer.Edited = 2),
      'Commit uses the effective session mask once, with its literal policy');

    Observer.Mask := '';
    Grid.BeginEdit;
    Editor := VisibleTextEditor(Grid);
    Check((Editor <> nil) and (Editor.Text = 'AB1234'),
      'The hook can disable the column mask for this session');
    Editor.Text := 'discard';
    Grid.CancelEdit;
    Check(Grid.Cells[0, 0] = 'CD/5678', 'Cancel preserves the stored value after an override');

    Grid.Columns[0].EditMask := '';
    Observer.ExpectedColumnMask := '';
    Observer.Masked := False;
    Grid.Columns[0].EditorKind := mcekMemo;
    Grid.BeginEdit;
    Memo := VisibleMemo(Grid);
    Check((Memo <> nil) and (Memo.Text = 'Sugestão 東京'), 'The memo receives the transformed text');
    Grid.CommitEdit;
    Check((Grid.Cells[0, 0] = 'CD/5678') and (Observer.Edited = 2) and (Observer.MaskCalls = 3),
      'Untouched memo commit preserves raw value and bypasses the mask hook');

    Grid.Columns[0].EditorKind := mcekAuto;
    Grid.Columns[0].DataType := mcdNumber;
    Grid.Cells[0, 0] := '21';
    Calls := Observer.Calls;
    Grid.BeginEdit;
    Editor := VisibleTextEditor(Grid);
    Check((Editor <> nil) and (Editor.Text = '21') and (Observer.Calls = Calls) and
      (Observer.MaskCalls = 3),
      'Numeric columns bypass the text hook');
    Grid.CancelEdit;

    Grid.OnSelectEditor := @Observer.SelectEditor;
    Observer.Kind := mcekMemo;
    Check(not Grid.TryBeginEdit and (VisibleTextEditor(Grid) = nil) and (Observer.KindCalls = 1),
      'A memo is incompatible with a number column');
    Observer.Kind := mcekNumberBox;
    Grid.BeginEdit;
    NumberEditor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernNumberBox) and TModernNumberBox(Grid.Components[I]).Visible then
        NumberEditor := TModernNumberBox(Grid.Components[I]);
    Check((NumberEditor <> nil) and (Observer.KindCalls = 2), 'A number column can select NumberBox');
    NumberEditor.Text := '42';
    Grid.CommitEdit;
    Check(Grid.Cells[0, 0] = '42', 'The effective NumberBox can commit its value');

    Grid.Columns[0].DataType := mcdText;
    Grid.Columns[0].EditMask := '>LL-0000;0;_';
    Observer.ExpectedColumnMask := Grid.Columns[0].EditMask;
    Observer.Kind := mcekMemo;
    Grid.BeginEdit;
    Check((VisibleMemo(Grid) = nil) and (Observer.MaskCalls = 3) and (Observer.Calls = Calls),
      'A configured text mask rejects the memo before mask and text hooks');
    Grid.Columns[0].EditMask := '';
    Observer.ExpectedColumnMask := '';
    Grid.BeginEdit;
    Memo := VisibleMemo(Grid);
    Check((Memo <> nil) and (Observer.MaskCalls = 3), 'A memo override bypasses the mask callback');
    Observer.Kind := mcekAuto;
    Memo.Text := 'line one'#10'line two';
    Grid.CommitEdit;
    Check((Grid.Cells[0, 0] = 'line one'#10'line two') and (Observer.KindCalls = 4),
      'The effective memo remains active through commit without querying the callback again');

    Observer.DeleteInSelect := True;
    Calls := Observer.Calls;
    Check(not Grid.TryBeginEdit and (Grid.RowCount = 1) and (VisibleTextEditor(Grid) = nil) and (Observer.Calls = Calls),
      'Mutation during editor selection stops the remaining hooks');
    Grid.OnSelectEditor := nil;
    Grid.Rows.Add;
    Grid.Selection := Selection;
    Observer.DeleteInMask := True;
    Grid.BeginEdit;
    Check((Grid.RowCount = 1) and (VisibleTextEditor(Grid) = nil) and (Observer.Calls = Calls),
      'Mutation in the mask callback prevents the text callback and editor opening');
    Observer.DeleteInMask := False;
    Grid.Rows.Add;
    Grid.Selection := Selection;
    Observer.DeleteRow := True;
    Grid.BeginEdit;
    Check((Grid.RowCount = 1) and (VisibleTextEditor(Grid) = nil),
      'Mutation in the callback prevents a stale editor');
    WriteLn('PASS: editor opening result, per-cell editors, masks, commit and callback mutation');
  finally
    Observer.Free;
    Grid.Free;
  end;
end.
