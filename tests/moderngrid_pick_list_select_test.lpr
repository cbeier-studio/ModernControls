program ModernGridPickListSelectTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, ModernComboBox, ModernGrid;

type
  TObserver = class
    Events, Picked: string;
    Veto, CancelOnPick, DeleteOnPick: Boolean;
    procedure Pick(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
    procedure Validate(Sender: TObject; AColumn, ARow: Integer; var AValue: string;
      var Accept: Boolean);
    procedure Edited(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
    procedure Canceled(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
  end;

procedure Check(Condition: Boolean; const Message: string);
begin
  if not Condition then
    raise Exception.Create(Message);
end;

procedure TObserver.Pick(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
var
  Grid: TModernGrid;
begin
  Grid := TModernGrid(Sender);
  Check((AColumn = 0) and (ARow = 0) and (Grid.Cells[0, 0] = 'Recife'),
    'Pick reports model indices and leaves the stored value alone');
  Picked := AValue;
  Events := Events + 'P';
  if CancelOnPick then
    Grid.CancelEdit;
  if DeleteOnPick then
    Grid.DeleteRow(ARow);
end;

procedure TObserver.Validate(Sender: TObject; AColumn, ARow: Integer; var AValue: string;
  var Accept: Boolean);
begin
  Events := Events + 'V';
  Accept := not Veto;
end;

procedure TObserver.Edited(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
begin
  Events := Events + 'E';
end;

procedure TObserver.Canceled(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
begin
  Events := Events + 'C';
end;

function ListEditor(Grid: TModernGrid): TModernComboBox;
var
  I: Integer;
begin
  for I := 0 to Grid.ComponentCount - 1 do
    if (Grid.Components[I] is TModernComboBox) and TModernComboBox(Grid.Components[I]).Visible then
      Exit(TModernComboBox(Grid.Components[I]));
  raise Exception.Create('Expected an active list editor');
end;

procedure SimulateAcceptedChoice(Editor: TModernComboBox; const Value: string);
begin
  Editor.ItemIndex := Editor.Items.IndexOf(Value);
  Check(Editor.ItemIndex >= 0, 'Choice exists in the editor list');
  Check(Assigned(Editor.OnSelect), 'Grid listens to the combo choice event');
  Editor.OnSelect(Editor);
end;

var
  Grid: TModernGrid;
  Observer: TObserver;
  Range: TModernGridSelection;
  Editor: TModernComboBox;
begin
  Grid := TModernGrid.Create(nil);
  Observer := TObserver.Create;
  try
    Grid.ColCount := 1;
    Grid.RowCount := 2;
    Grid.Options := Grid.Options + [mgoEditing];
    Grid.Columns[0].DataType := mcdList;
    Grid.Columns[0].ListItems.Add('Recife');
    Grid.Columns[0].ListItems.Add('São Paulo');
    Grid.Cells[0, 0] := 'Recife';
    FillChar(Range, SizeOf(Range), 0);
    Grid.Selection := Range;
    Grid.OnPickListSelect := @Observer.Pick;
    Grid.OnValidateEdit := @Observer.Validate;
    Grid.OnCellEdited := @Observer.Edited;
    Grid.OnEditCanceled := @Observer.Canceled;
    Grid.MarkClean;

    Grid.BeginEdit;
    Editor := ListEditor(Grid);
    Check(Observer.Events = '', 'Opening the editor does not report its initial item');
    Editor.ItemIndex := Editor.Items.IndexOf('São Paulo');
    Check(Observer.Events = '', 'Programmatic ItemIndex assignments do not report a pick');
    SimulateAcceptedChoice(Editor, 'São Paulo');
    Check((Observer.Events = 'P') and (Observer.Picked = 'São Paulo') and not Grid.Modified,
      'Pick is emitted before validation without changing storage');
    Observer.Veto := True;
    Grid.CommitEdit;
    Check((Observer.Events = 'PV') and (Grid.Cells[0, 0] = 'Recife') and Editor.Visible,
      'A rejected commit leaves the candidate open');
    Observer.Veto := False;
    Grid.CommitEdit;
    Check((Observer.Events = 'PVVE') and (Grid.Cells[0, 0] = 'São Paulo'),
      'Accepting commit validates before reporting the stored change');
    Grid.Cells[0, 0] := 'Recife';

    Observer.Events := '';
    Grid.BeginEdit;
    SimulateAcceptedChoice(ListEditor(Grid), '');
    Grid.CancelEdit;
    Check((Observer.Events = 'PC') and (Observer.Picked = '') and (Grid.Cells[0, 0] = 'Recife'),
      'Empty choices are reported and cancel preserves storage');

    Observer.Events := '';
    Observer.CancelOnPick := True;
    Grid.BeginEdit;
    SimulateAcceptedChoice(ListEditor(Grid), 'São Paulo');
    Check((Observer.Events = 'PC') and (Grid.Cells[0, 0] = 'Recife'),
      'A callback may cancel the session');
    Observer.CancelOnPick := False;
    Observer.DeleteOnPick := True;
    Observer.Events := '';
    Grid.BeginEdit;
    SimulateAcceptedChoice(ListEditor(Grid), 'São Paulo');
    Check((Observer.Events = 'PC') and (Grid.RowCount = 1) and (Grid.Cells[0, 0] = ''),
      'Deleting the edited row in the callback does not commit into the next row');

    WriteLn('PASS: pick list notification, ordering, rejected commit, cancel and mutation');
  finally
    Observer.Free;
    Grid.Free;
  end;
end.
