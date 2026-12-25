program ModernGridRowCheckBoxesTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, LCLType, Classes, SysUtils, Types, fpjson,
  jsonparser, ModernGrid;

type
  TCheckGrid = class(TModernGrid)
  public
    BlockCheck: Boolean;
    MoveCheckedRow: Boolean;
    BeforeCount, AfterCount, LastAfterRow: Integer;
    procedure BeforeRowCheck(Sender: TObject; ARow: Integer;
      var AChecked, Allow: Boolean);
    procedure RowChecked(Sender: TObject; ARow: Integer; AChecked: Boolean);
    procedure ClickCheckBox(ARow: Integer);
    procedure PressSpace;
  end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

procedure TCheckGrid.BeforeRowCheck(Sender: TObject; ARow: Integer;
  var AChecked, Allow: Boolean);
begin
  Inc(BeforeCount);
  if BlockCheck then Allow := False;
  if MoveCheckedRow then
  begin
    MoveCheckedRow := False;
    MoveRow(ARow, 0);
  end;
end;

procedure TCheckGrid.RowChecked(Sender: TObject; ARow: Integer;
  AChecked: Boolean);
begin
  Inc(AfterCount);
  LastAfterRow := ARow;
end;

procedure TCheckGrid.ClickCheckBox(ARow: Integer);
var
  CellBounds: TRect;
  X, Y: Integer;
begin
  CellBounds := CellRect(0, ARow);
  X := CellBounds.Left div 2;
  Y := CellBounds.Top + (CellBounds.Bottom - CellBounds.Top) div 2;
  MouseDown(mbLeft, [], X, Y);
  MouseUp(mbLeft, [], X, Y);
end;

procedure TCheckGrid.PressSpace;
var
  Key: Word;
begin
  Key := VK_SPACE;
  KeyDown(Key, []);
end;

procedure RemoveCheckedRows(AStream: TMemoryStream);
var
  Text: string;
  Document: TJSONData;
  Selection: TJSONObject;
begin
  SetLength(Text, AStream.Size);
  AStream.Position := 0;
  if Length(Text) > 0 then AStream.ReadBuffer(Text[1], Length(Text));
  Document := GetJSON(Text);
  try
    Selection := TJSONObject(TJSONObject(Document).Find('selection'));
    Selection.Delete('checkedRows');
    Text := Document.AsJSON;
    AStream.Clear;
    if Length(Text) > 0 then AStream.WriteBuffer(Text[1], Length(Text));
  finally
    Document.Free;
  end;
  AStream.Position := 0;
end;

var
  Grid: TCheckGrid;
  Row: TModernRow;
  Column: TModernColumn;
  Snapshot, LegacySnapshot, Layout: TMemoryStream;
  RowID, I: Integer;
  ErrorText: string;
  ActiveSelection: TModernGridSelection;
begin
  Grid := TCheckGrid.Create(nil);
  try
    Check(not (mgoRowCheckBoxes in Grid.Options),
      'Row checkboxes remain disabled by default');
    Grid.SetBounds(0, 0, 320, 200);
    Grid.Options := [mgoCellSelect, mgoEditing, mgoRowCheckBoxes];
    Column := Grid.Columns.Add;
    Column.Width := 120;
    Column := Grid.Columns.Add;
    Column.Width := 120;
    Column.DataType := mcdBoolean;
    for I := 0 to 2 do
    begin
      Row := Grid.Rows.Add;
      Row.Cell(0).Value := 'row ' + IntToStr(I);
      Row.Cell(1).Value := 'false';
    end;
    Grid.OnBeforeRowCheck := @Grid.BeforeRowCheck;
    Grid.OnRowChecked := @Grid.RowChecked;
    Grid.MarkClean;

    Check(not Grid.Rows[0].Checked,
      'New rows start unchecked');
    Check(Grid.CellRect(0, 0).Left > 0,
      'An enabled checkbox reserves a gutter');
    ActiveSelection.LeftColumn := 0;
    ActiveSelection.RightColumn := 0;
    ActiveSelection.TopRow := 0;
    ActiveSelection.BottomRow := 0;
    Grid.Selection := ActiveSelection;
    Grid.ClickCheckBox(1);
    Check(Grid.Rows[1].Checked, 'Mouse toggles the clicked row check');
    Check((Grid.SelectedColumn = 0) and (Grid.SelectedRow = 0) and
      Grid.IsCellSelected(0, 0) and not Grid.IsCellSelected(0, 1),
      'Checking a row does not change the active cell or selection');
    Check((Grid.BeforeCount = 1) and (Grid.AfterCount = 1) and
      not Grid.Modified, 'Accepted checks notify without setting Modified');

    Grid.BlockCheck := True;
    Check(not Grid.SetRowChecked(2, True) and not Grid.Rows[2].Checked,
      'The before event can veto a check');
    Check(Grid.AfterCount = 1, 'Vetoed checks do not raise the after event');
    Grid.BlockCheck := False;

    ActiveSelection.LeftColumn := 1;
    ActiveSelection.RightColumn := 1;
    Grid.Selection := ActiveSelection;
    Grid.PressSpace;
    Check((Grid.Cell[1, 0].Value = 'true') and not Grid.Rows[0].Checked,
      'Space still toggles an active boolean cell');
    Grid.MarkClean;
    ActiveSelection.LeftColumn := 0;
    ActiveSelection.RightColumn := 0;
    Grid.Selection := ActiveSelection;
    Grid.PressSpace;
    Check(Grid.Rows[0].Checked and not Grid.Modified,
      'Space toggles the active row check outside boolean cells');

    Grid.MoveCheckedRow := True;
    RowID := Grid.Rows[2].ID;
    Check(Grid.SetRowChecked(2, True),
      'A check survives a row move from the before callback');
    Row := Grid.FindRowByID(RowID);
    Check((Row <> nil) and (Row.Index = 0) and Row.Checked and
      (Grid.LastAfterRow = 0),
      'Callbacks resolve the row again by identity after structural changes');
    Check(Grid.SetTextFilter(0, mtfEquals, 'row 2') and
      (Grid.VisibleRowCount = 1) and Row.Checked,
      'Filtering does not discard a row check');
    Check(Grid.ClearFilters, 'The row-check filter can be cleared');
    Grid.MarkClean;

    Row := Grid.FindRowByID(Grid.Rows[1].ID);
    Row.Checked := True;
    Snapshot := TMemoryStream.Create;
    LegacySnapshot := TMemoryStream.Create;
    Layout := TMemoryStream.Create;
    try
      Grid.SaveSnapshot(Snapshot, [mpsSelection]);
      Snapshot.Position := 0;
      LegacySnapshot.CopyFrom(Snapshot, 0);
      RemoveCheckedRows(LegacySnapshot);

      Row.Checked := False;
      Grid.FindRowByID(RowID).Checked := False;
      Snapshot.Position := 0;
      Check(Grid.LoadSnapshot(Snapshot, ErrorText, [mpsSelection]),
        'Selection snapshot restores checked rows: ' + ErrorText);
      Check(Grid.FindRowByID(RowID).Checked and
        Grid.FindRowByID(Grid.Rows[1].ID).Checked and not Grid.Modified,
        'Snapshot restores checks by row ID without modifying data');

      Grid.FindRowByID(RowID).Checked := False;
      Check(Grid.LoadSnapshot(LegacySnapshot, ErrorText, [mpsSelection]),
        'Older selection snapshots remain valid: ' + ErrorText);
      Check(not Grid.FindRowByID(RowID).Checked,
        'Older snapshots without checked rows leave checks unchanged');

      Grid.FindRowByID(Grid.Rows[0].ID).Checked := False;
      Grid.FindRowByID(Grid.Rows[1].ID).Checked := False;
      Snapshot.Clear;
      Grid.SaveSnapshot(Snapshot, [mpsSelection]);
      Grid.FindRowByID(RowID).Checked := True;
      Snapshot.Position := 0;
      Check(Grid.LoadSnapshot(Snapshot, ErrorText, [mpsSelection]) and
        not Grid.FindRowByID(RowID).Checked,
        'An empty checked-row list clears the restored check state');

      Grid.Options := Grid.Options + [mgoIndicator, mgoRowNumbers];
      Check(Grid.CellRect(0, 0).Left > 48,
        'Checkbox, indicator, and row-number gutters remain separate');
      Grid.SaveColumnLayoutJSON(Layout);
      Grid.Options := Grid.Options - [mgoRowCheckBoxes];
      Layout.Position := 0;
      Check(Grid.LoadColumnLayoutJSON(Layout, ErrorText),
        'Layout with row checkboxes loads: ' + ErrorText);
      Check(mgoRowCheckBoxes in Grid.Options,
        'Layout snapshots preserve the row-checkbox option');
    finally
      Layout.Free;
      LegacySnapshot.Free;
      Snapshot.Free;
    end;
  finally
    Grid.Free;
  end;
  WriteLn('PASS: independent row checkboxes, callbacks and snapshots');
end.
