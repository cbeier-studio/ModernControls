program ModernGridRectangularSpanTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Controls, Classes, SysUtils, LCLType, ModernEdit, ModernGrid;

type
  TRectSpanGrid = class(TModernGrid)
  public
    procedure ClickAt(X, Y: Integer);
    procedure PressGridKey(AKey: Word);
  end;

procedure TRectSpanGrid.ClickAt(X, Y: Integer);
begin
  MouseDown(mbLeft, [], X, Y);
  MouseUp(mbLeft, [], X, Y);
end;

procedure TRectSpanGrid.PressGridKey(AKey: Word);
begin
  KeyDown(AKey, []);
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

function Selection(AColumn, ARow: Integer): TModernGridSelection;
begin
  Result.LeftColumn := AColumn;
  Result.RightColumn := AColumn;
  Result.TopRow := ARow;
  Result.BottomRow := ARow;
end;

var
  Grid: TRectSpanGrid;
  Bounds: TRect;
  RectSelection: TModernGridSelection;
  Column, Row, I: Integer;
  Edit: TModernEdit;
  Stream: TStringStream;
  ErrorText: string;
  Raised: Boolean;
begin
  Grid := TRectSpanGrid.Create(nil);
  Stream := TStringStream.Create('');
  try
    Grid.Options := Grid.Options + [mgoEditing, mgoIndicator];
    Grid.SetBounds(0, 0, 360, 220);
    for I := 0 to 2 do
    begin
      Grid.Columns.Add.Name := 'Column' + IntToStr(I);
      Grid.Columns[I].Width := 50;
      Grid.Rows.Add.Height := 30;
    end;
    for Row := 0 to 2 do
      for Column := 0 to 2 do
        Grid.Cell[Column, Row].Value :=
          'r' + IntToStr(Row) + 'c' + IntToStr(Column);

    Grid.Cell[0, 0].ColumnSpan := 2;
    Grid.Cell[0, 0].RowSpan := 2;
    Bounds := Grid.CellRect(0, 0);
    Check((Bounds.Right - Bounds.Left = 100) and
      (Bounds.Bottom - Bounds.Top = 60),
      'The anchor geometry covers a 2x2 rectangle');
    Check((Grid.CellRect(1, 0).Left = Bounds.Left) and
      (Grid.CellRect(0, 1).Top = Bounds.Top) and
      (Grid.CellRect(1, 1).Top = Bounds.Top) and
      (Grid.CellRect(1, 1).Left = Bounds.Left),
      'All covered rectangle coordinates resolve to the anchor geometry');
    Check(Grid.MouseToCell(Bounds.Left + 75, Bounds.Top + 45,
      Column, Row) and (Column = 0) and (Row = 0),
      'Hit testing the covered rectangle resolves diagonally to the anchor');
    Grid.ClickAt(Bounds.Left + 75, Bounds.Top + 45);
    Check((Grid.SelectedColumn = 0) and (Grid.SelectedRow = 0),
      'Clicking a rectangle selects its anchor');
    Grid.Selection := Selection(1, 1);
    Check((Grid.SelectedColumn = 0) and (Grid.SelectedRow = 0),
      'Programmatic selection resolves rectangle covers to the anchor');

    Grid.BeginEdit;
    Edit := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernEdit) and
        TModernEdit(Grid.Components[I]).Visible then
      begin
        Edit := TModernEdit(Grid.Components[I]);
        Break;
      end;
    Check(Edit <> nil, 'Editing the rectangle opens the anchor editor');
    Edit.Text := 'merged';
    Grid.CommitEdit;
    Check((Grid.Cell[0, 0].Value = 'merged') and
      (Grid.Cell[1, 0].Value = 'r0c1') and
      (Grid.Cell[0, 1].Value = 'r1c0') and
      (Grid.Cell[1, 1].Value = 'r1c1'),
      'Editing the anchor preserves every covered value');

    Grid.PressGridKey(VK_RIGHT);
    Check(Grid.SelectedColumn = 2, 'Right navigation skips the rectangle width');
    Grid.Selection := Selection(0, 0);
    Grid.PressGridKey(VK_DOWN);
    Check(Grid.SelectedRow = 2, 'Down navigation skips the rectangle height');

    Grid.Selection := Selection(0, 0);
    Grid.PressGridKey(VK_RIGHT);
    RectSelection.LeftColumn := 0;
    RectSelection.RightColumn := 1;
    RectSelection.TopRow := 0;
    RectSelection.BottomRow := 1;
    Grid.Selection := RectSelection;
    Check(Grid.SelectionAsTSV = 'merged' + #9#13#10#9,
      'Clipboard emits only the rectangle anchor and empty covered positions');

    Raised := False;
    try
      Grid.Cell[1, 0].ColumnSpan := 2;
    except
      on E: EInvalidOperation do Raised := True;
    end;
    Check(Raised, 'A distinct span cannot start inside the covered rectangle');
    Raised := False;
    try
      Grid.Cell[1, 1].RowSpan := 2;
    except
      on E: EInvalidOperation do Raised := True;
    end;
    Check(Raised, 'A vertical span cannot overlap a rectangle side');

    Raised := False;
    try
      Grid.Columns[1].FreezeSide := mfsRight;
    except
      on E: EInvalidOperation do Raised := True;
    end;
    Check(Raised, 'A rectangular merge cannot be split across column zones');
    Raised := False;
    try
      Grid.Rows[1].FreezeSide := mrfsTop;
    except
      on E: EInvalidOperation do Raised := True;
    end;
    Check(Raised, 'A rectangular merge cannot be split across row zones');

    Grid.SaveDataJSON(Stream);
    Grid.Cell[0, 0].ColumnSpan := 1;
    Grid.Cell[0, 0].RowSpan := 1;
    Stream.Position := 0;
    Check(Grid.LoadDataJSON(Stream, ErrorText), ErrorText);
    Check((Grid.Cell[0, 0].ColumnSpan = 2) and
      (Grid.Cell[0, 0].RowSpan = 2),
      'Data v2 restores a rectangular merge as one anchor');

    Raised := False;
    try
      Grid.InsertColumnAt(1);
    except
      on E: EInvalidOperation do Raised := True;
    end;
    Check(Raised, 'Inserting a column inside a rectangle is rejected');
    Raised := False;
    try
      Grid.InsertRowAt(1);
    except
      on E: EInvalidOperation do Raised := True;
    end;
    Check(Raised, 'Inserting a row inside a rectangle is rejected');

    WriteLn('PASS: rectangular cell merges, interaction, clipboard, guards and persistence');
  finally
    Stream.Free;
    Grid.Free;
  end;
end.
