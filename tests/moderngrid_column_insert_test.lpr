program ModernGridColumnInsertTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, StdCtrls, Classes, SysUtils, ModernEdit,
  ModernScrollBar, ModernGrid;

type
  TReorderEvents = class(TComponent, IFPObserver)
  public
    AllowChanges, RejectEdit, MutateBefore, RawAddBefore, RawAddAfterEdit,
      TryReenter: Boolean;
    ReentryRejected, CheckIdentity: Boolean;
    CheckCells, FailNextObservation: Boolean;
    Observations: Integer;
    ObservedRow, ObservedOtherRow: TModernRow;
    ObservedColumns: array[0..3] of TModernColumn;
    ObservedCells: array[0..3] of TModernCell;
    BeforeCount, ChangedCount, SelectionChanges, ExpectedColumnID: Integer;
    LastArea: TModernGridStructureArea;
    LastKind: TModernGridStructureChange;
    LastIndex, LastTargetIndex: Integer;
    procedure BeforeChange(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer;
      var Allow: Boolean);
    procedure Changed(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer);
    procedure SelectionChanged(Sender: TObject);
    procedure Validate(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
    procedure CellEdited(Sender: TObject; AColumn, ARow: Integer;
      const AValue: string);
    procedure FPOObservedChanged(ASender: TObject;
      Operation: TFPObservedOperation; Data: Pointer);
  end;

procedure TReorderEvents.BeforeChange(Sender: TObject;
  AArea: TModernGridStructureArea; AChange: TModernGridStructureChange;
  AIndex, ATargetIndex: Integer; var Allow: Boolean);
var
  Grid: TModernGrid;
begin
  Grid := TModernGrid(Sender);
  Inc(BeforeCount);
  Allow := AllowChanges;
  if MutateBefore then
  begin
    MutateBefore := False;
    Grid.Cell[0, 0].Value := 'callback';
  end;
  if RawAddBefore then
  begin
    RawAddBefore := False;
    TCollection(Grid.Columns).Add;
  end;
  if TryReenter then
  begin
    TryReenter := False;
    try
      Grid.Columns.Exchange(0, 1);
    except
      on E: EInvalidOperation do ReentryRejected := True;
    end;
  end;
end;

procedure TReorderEvents.Changed(Sender: TObject;
  AArea: TModernGridStructureArea; AChange: TModernGridStructureChange;
  AIndex, ATargetIndex: Integer);
var
  Grid: TModernGrid;
begin
  Grid := TModernGrid(Sender);
  Inc(ChangedCount);
  LastArea := AArea;
  LastKind := AChange;
  LastIndex := AIndex;
  LastTargetIndex := ATargetIndex;
  if CheckIdentity and ((Grid.SelectedColumn < 0) or
    (Grid.Columns[Grid.SelectedColumn].ID <> ExpectedColumnID)) then
    raise Exception.Create('Structural callback observed the wrong selected column');
end;

procedure TReorderEvents.SelectionChanged(Sender: TObject);
begin
  Inc(SelectionChanges);
end;

procedure TReorderEvents.Validate(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Accept := not RejectEdit;
end;

procedure TReorderEvents.CellEdited(Sender: TObject; AColumn, ARow: Integer;
  const AValue: string);
begin
  if RawAddAfterEdit then
  begin
    RawAddAfterEdit := False;
    TCollection(TModernGrid(Sender).Rows).Add;
  end;
end;

procedure TReorderEvents.FPOObservedChanged(ASender: TObject;
  Operation: TFPObservedOperation; Data: Pointer);
var
  I: Integer;
begin
  if Operation <> ooChange then Exit;
  Inc(Observations);
  if CheckCells then
  begin
    for I := 0 to 3 do
      if ObservedRow.Cell(ObservedColumns[I].Index) <> ObservedCells[I] then
        raise Exception.Create('Cell observer saw a partial permutation');
    if ObservedOtherRow.Cell(ObservedColumns[0].Index).Value <> 'short' then
      raise Exception.Create('Cell observer saw another row partially reordered');
  end;
  if FailNextObservation then
  begin
    FailNextObservation := False;
    raise Exception.Create('Cell observer failure');
  end;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

procedure SelectCell(AGrid: TModernGrid; AColumn, ARow: Integer);
var
  Selection: TModernGridSelection;
begin
  Selection.LeftColumn := AColumn;
  Selection.RightColumn := AColumn;
  Selection.TopRow := ARow;
  Selection.BottomRow := ARow;
  AGrid.Selection := Selection;
end;

procedure CheckUniqueColumnNames(AGrid: TModernGrid);
var
  I, J: Integer;
begin
  for I := 0 to AGrid.Columns.Count - 1 do
    for J := I + 1 to AGrid.Columns.Count - 1 do
      Check(not SameText(AGrid.Columns[I].Name, AGrid.Columns[J].Name),
        'Column names remain unique after insertion');
end;

procedure TestTypedColumnReordering;
var
  Grid: TModernGrid;
  Events: TReorderEvents;
  ColumnA, ColumnB, ColumnC, ColumnD: TModernColumn;
  Row, ShortRow: TModernRow;
  CellA, CellB, CellC, CellD: TModernCell;
  Editor: TModernEdit;
  Ranges: TModernGridSelectionArray;
  FilterText: string;
  I, BeforeCount, ChangedCount, SelectionCount, ObservationCount: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Events := TReorderEvents.Create(nil);
  try
    Grid.SetBounds(0, 0, 500, 220);
    Grid.Options := Grid.Options + [mgoEditing, mgoMultiSelect];
    ColumnA := Grid.Columns.Add;
    ColumnB := Grid.Columns.Add;
    ColumnC := Grid.Columns.Add;
    ColumnD := Grid.Columns.Add;
    Row := Grid.Rows.Add;
    Row.Cell(0).Value := 'A';
    Row.Cell(1).Value := 'B';
    Row.Cell(2).Value := 'C';
    Row.Cell(3).Value := 'D';
    CellA := Row.Cell(0);
    CellB := Row.Cell(1);
    CellC := Row.Cell(2);
    CellD := Row.Cell(3);
    ShortRow := Grid.Rows.Add;
    ShortRow.Cell(0).Value := 'short';
    Grid.OnBeforeStructureChange := @Events.BeforeChange;
    Grid.OnStructureChanged := @Events.Changed;
    Grid.OnSelectionChanged := @Events.SelectionChanged;
    Grid.OnValidateEdit := @Events.Validate;
    SelectCell(Grid, 2, 0);
    Grid.BeginEdit;
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernEdit then
        Editor := TModernEdit(Grid.Components[I]);
    Check((Editor <> nil) and Editor.Visible, 'Editor starts before column reordering');
    Editor.Text := 'pending';
    Events.AllowChanges := False;
    try
      Grid.Columns.Move(0, 3);
      raise Exception.Create('Expected column move veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.Columns[0] = ColumnA) and Editor.Visible and
          (Row.Cell(2).Value = 'C') and (Events.ChangedCount = 0),
          'Veto precedes edit commit and preserves column order');
    end;
    try
      Grid.Columns.Exchange(0, 3);
      raise Exception.Create('Expected column exchange veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.Columns[0] = ColumnA) and Editor.Visible and
          (Events.ChangedCount = 0),
          'Veto cancels the entire exchange without committing the edit');
    end;
    Events.AllowChanges := True;
    Events.RejectEdit := True;
    try
      Grid.Columns.Exchange(0, 3);
      raise Exception.Create('Expected edit validation rejection');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.Columns[0] = ColumnA) and Editor.Visible and
          (Row.Cell(2).Value = 'C') and (Events.ChangedCount = 0),
          'Rejected edit prevents column exchange');
    end;
    Events.RejectEdit := False;
    BeforeCount := Events.BeforeCount;
    try
      Grid.Columns.Move(-1, 0);
      raise Exception.Create('Expected invalid column move index');
    except
      on E: ERangeError do Check(Events.BeforeCount = BeforeCount,
        'Invalid column move does not invoke callbacks');
    end;
    try
      Grid.Columns.Exchange(0, Grid.ColCount);
      raise Exception.Create('Expected invalid column exchange index');
    except
      on E: ERangeError do Check(Events.BeforeCount = BeforeCount,
        'Invalid column exchange does not invoke callbacks');
    end;
    Grid.Columns.Move(0, 0);
    Grid.Columns.Exchange(0, 0);
    Check((Events.BeforeCount = BeforeCount) and Editor.Visible,
      'Same-index reordering does not commit the edit or notify');
    Events.TryReenter := True;
    Grid.Columns.Move(0, 3);
    Check((Grid.Columns[3] = ColumnA) and (Grid.Columns[1] = ColumnC) and
      (Grid.SelectedColumn = 1) and not Editor.Visible and
      (CellC.Value = 'pending') and (Row.Cell(1) = CellC) and
      (Row.Cell(3) = CellA) and (ShortRow.Cell(3).Value = 'short') and
      Events.ReentryRejected and (Events.ChangedCount = 1) and
      (Events.LastArea = mgsaColumns) and (Events.LastKind = mgscMove) and
      (Events.LastIndex = 0) and (Events.LastTargetIndex = 3),
      'Typed column move commits editing and preserves cell identities');

    Events.ObservedRow := Row;
    Events.ObservedOtherRow := ShortRow;
    Events.ObservedColumns[0] := ColumnA;
    Events.ObservedColumns[1] := ColumnB;
    Events.ObservedColumns[2] := ColumnC;
    Events.ObservedColumns[3] := ColumnD;
    Events.ObservedCells[0] := CellA;
    Events.ObservedCells[1] := CellB;
    Events.ObservedCells[2] := CellC;
    Events.ObservedCells[3] := CellD;
    Events.CheckCells := True;
    CellA.Collection.FPOAttachObserver(Events);
    Check(Grid.SetTextFilter(0, mtfEquals, 'B'), 'Filter before column exchange');
    Check(Grid.SortBy(1, msdAscending), 'Sort before column exchange');
    SetLength(Ranges, 2);
    Ranges[0].LeftColumn := 0;
    Ranges[0].RightColumn := 0;
    Ranges[0].TopRow := 0;
    Ranges[0].BottomRow := 0;
    Ranges[1] := Ranges[0];
    Ranges[1].LeftColumn := 3;
    Ranges[1].RightColumn := 3;
    Grid.SelectionRanges := Ranges;
    Events.CheckIdentity := True;
    Events.ExpectedColumnID := ColumnA.ID;
    SelectionCount := Events.SelectionChanges;
    Grid.BeginUpdate;
    Grid.Columns.BeginUpdate;
    try
      Grid.Columns.Exchange(0, 3);
      Ranges := Grid.SelectionRanges;
      Check((Grid.Columns[0] = ColumnA) and (Grid.Columns[3] = ColumnB) and
        (Grid.Columns[1] = ColumnC) and (Grid.Columns[2] = ColumnD) and
        (Row.Cell(0) = CellA) and (Row.Cell(1) = CellC) and
        (Row.Cell(2) = CellD) and (Row.Cell(3) = CellB) and
        (Grid.SelectedColumn = 0) and (Ranges[0].LeftColumn = 3) and
        (Ranges[1].LeftColumn = 0) and (Grid.SortColumn = 1) and
        (Grid.GetTextFilter(3, FilterText) = mtfEquals) and (FilterText = 'B') and
        (Grid.VisibleRowCount = 1) and (Grid.ModelRowIndex(0) = 0) and
        (Events.ChangedCount = 2) and (Events.LastKind = mgscExchange) and
        (Events.LastIndex = 0) and (Events.LastTargetIndex = 3) and
        (Events.SelectionChanges = SelectionCount),
        'Atomic exchange preserves cells, ranges, sort and filter inside a batch');
    finally
      Grid.Columns.EndUpdate;
      Grid.EndUpdate;
    end;
    Check(Events.SelectionChanges = SelectionCount + 1,
      'Column exchange coalesces selection notifications');
    Check(Events.Observations > 0,
      'Cell observers are notified after the complete permutation');
    Events.CheckIdentity := False;
    Check(Grid.ClearSort and Grid.ClearFilters, 'Clear sort and filter');
    Grid.Columns.Exchange(3, 0);
    Check((Grid.Columns[0] = ColumnB) and (Grid.Columns[3] = ColumnA) and
      (Row.Cell(0) = CellB) and (Row.Cell(3) = CellA),
      'Reverse-index exchange preserves both cell identities');
    Grid.Columns.Exchange(3, 0);
    Grid.Columns.Move(3, 0);
    Check((Grid.Columns[0] = ColumnB) and (Row.Cell(0) = CellB),
      'Reverse column move preserves cell identity');
    Grid.Columns.Move(0, 3);
    ChangedCount := Events.ChangedCount;
    Events.MutateBefore := True;
    try
      Grid.Columns.Exchange(0, 3);
      raise Exception.Create('Expected callback mutation to cancel exchange');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.Columns[0] = ColumnA) and (CellA.Value = 'callback') and
          (Events.ChangedCount = ChangedCount),
          'Callback mutation cancels exchange and preserves callback data');
    end;
    Events.RawAddBefore := True;
    Grid.Columns.BeginUpdate;
    try
      try
        Grid.Columns.Move(0, 3);
        raise Exception.Create('Expected batched mutation to cancel move');
      except
        on E: EModernGridStructureChangeCanceled do
          Check((Grid.ColCount = 5) and (Grid.Columns[0] = ColumnA) and
            (Events.ChangedCount = ChangedCount),
            'Raw structural mutation in collection batch cancels column move');
      end;
    finally
      Grid.Columns.EndUpdate;
    end;
    TCollection(Grid.Columns).Delete(Grid.ColCount - 1);
    Events.FailNextObservation := True;
    try
      Grid.Columns.Exchange(0, 3);
      raise Exception.Create('Expected cell observer failure');
    except
      on E: Exception do
        Check(E.Message = 'Cell observer failure',
          'Cell observer exception is propagated');
    end;
    ObservationCount := Events.Observations;
    CellA.Value := 'after observer error';
    Check(Events.Observations = ObservationCount + 1,
      'Cell updates remain enabled after an observer exception');
    CellA.Collection.FPODetachObserver(Events);
    Grid.OnCellEdited := @Events.CellEdited;
    Events.RawAddAfterEdit := True;
    SelectCell(Grid, ColumnA.Index, 0);
    Grid.BeginEdit;
    Editor.Text := 'committed before mutation';
    ChangedCount := Events.ChangedCount;
    Grid.Rows.BeginUpdate;
    try
      try
        Grid.Columns.Exchange(0, 3);
        raise Exception.Create('Expected edit callback mutation to cancel exchange');
      except
        on E: EModernGridStructureChangeCanceled do
          Check((Grid.RowCount = 3) and
            (CellA.Value = 'committed before mutation') and
            (Events.ChangedCount = ChangedCount),
            'Edit callback structural mutation cancels exchange after the accepted commit');
      end;
    finally
      Grid.Rows.EndUpdate;
    end;
  finally
    Events.Free;
    Grid.Free;
  end;
end;

var
  Grid, LoadedGrid, EmptyGrid: TModernGrid;
  ColumnA, ColumnB, ColumnC, Inserted, InsertedBeforeB: TModernColumn;
  InsertedAtStart, InsertedAtEnd: TModernColumn;
  Row, ShortRow: TModernRow;
  CellB, CellC: TModernCell;
  Editor: TModernEdit;
  Selection: TModernGridSelection;
  FilterText: string;
  FilterOperation: TModernTextFilter;
  Stream: TMemoryStream;
  I, CountBefore: Integer;
begin
  RegisterClass(TModernScrollBar);
  TestTypedColumnReordering;
  Grid := TModernGrid.Create(nil);
  try
    Grid.SetBounds(0, 0, 360, 220);
    Grid.Options := Grid.Options + [mgoEditing];
    ColumnA := Grid.Columns.Add;
    ColumnB := Grid.Columns.Add;
    ColumnC := Grid.Columns.Add;
    Row := Grid.Rows.Add;
    Row.Cell(0).Value := 'A0';
    Row.Cell(1).Value := 'B0';
    Row.Cell(2).Value := 'C0';
    ShortRow := Grid.Rows.Add;
    ShortRow.Cell(0).Value := 'short';
    CellB := Row.Cell(1);
    CellC := Row.Cell(2);

    SelectCell(Grid, 2, 0);
    Grid.BeginEdit;
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernEdit then
        Editor := TModernEdit(Grid.Components[I]);
    Check(Editor <> nil, 'Text editor created');
    Editor.Text := 'Candidate';

    Grid.Columns.BeginUpdate;
    try
      Inserted := Grid.Columns.Insert(1);
      Check(Grid.CellRect(2, 0, False).Left = Grid.CellRect(1, 0, False).Right,
        'Column geometry updates inside a collection batch');
    finally
      Grid.Columns.EndUpdate;
    end;
    Check((Grid.ColCount = 4) and (Grid.Columns[0] = ColumnA) and
      (Grid.Columns[1] = Inserted) and (Grid.Columns[2] = ColumnB) and
      (Grid.Columns[3] = ColumnC), 'Insert column at storage index');
    CheckUniqueColumnNames(Grid);
    Check((Row.Cell(0).Value = 'A0') and (Row.Cell(1).Value = '') and
      (Row.Cell(2) = CellB) and (Row.Cell(2).Value = 'B0') and
      (Row.Cell(3) = CellC) and (Row.Cell(3).Value = 'C0'),
      'Existing cell objects and values follow their columns');
    Check((ShortRow.Cell(0).Value = 'short') and
      (ShortRow.Cell(1).Value = '') and (ShortRow.Cell(2).Value = '') and
      (ShortRow.Cell(3).Value = ''),
      'Short rows are padded without losing stored values');
    Check((Grid.SelectedColumn = 3) and (Grid.Selection.LeftColumn = 3) and
      (Editor.Text = 'Candidate'), 'Selection and editor follow the original column');
    Grid.CommitEdit;
    Check(Row.Cell(3).Value = 'Candidate',
      'Editor commits to the original column after insertion');

    Selection.LeftColumn := 0;
    Selection.RightColumn := 3;
    Selection.TopRow := 0;
    Selection.BottomRow := 0;
    Grid.Selection := Selection;
    Check(Grid.SetTextFilter(2, mtfEquals, 'B0'), 'Filter setup');
    Check(Grid.SortBy(2, msdAscending), 'Sort setup');
    InsertedBeforeB := Grid.Columns.Insert(2);
    Check((Grid.Columns[3] = ColumnB) and (Grid.Columns[4] = ColumnC) and
      (Grid.SortColumn = 3) and (Grid.SortCount = 1),
      'Sort continues to refer to the original column');
    FilterOperation := Grid.GetTextFilter(3, FilterText);
    Check((FilterOperation = mtfEquals) and (FilterText = 'B0') and
      (Grid.VisibleRowCount = 1) and (Grid.ModelRowIndex(0) = 0),
      'Filter continues to refer to the original column');
    Check((Grid.SelectedColumn = 4) and (Grid.Selection.LeftColumn = 0) and
      (Grid.Selection.RightColumn = 4),
      'Active cell and selection range follow a second insertion');
    Check(Grid.ClearSort, 'Clear sort');
    Check(Grid.ClearFilters, 'Clear filters');

    InsertedAtStart := Grid.Columns.Insert(0);
    InsertedAtEnd := Grid.Columns.Insert(Grid.ColCount);
    Check((Grid.ColCount = 7) and (Grid.Columns[0] = InsertedAtStart) and
      (Grid.Columns[1] = ColumnA) and (Grid.Columns[3] = InsertedBeforeB) and
      (Grid.Columns[4] = ColumnB) and (Grid.Columns[5] = ColumnC) and
      (Grid.Columns[6] = InsertedAtEnd),
      'Insertion at the beginning and end preserves column identities');
    Check((Row.Cell(1).Value = 'A0') and (Row.Cell(4).Value = 'B0') and
      (Row.Cell(5).Value = 'Candidate'),
      'Values remain attached after boundary insertions');
    CheckUniqueColumnNames(Grid);

    CountBefore := Grid.ColCount;
    try
      Grid.Columns.Insert(-1);
      raise Exception.Create('Expected negative column index failure');
    except
      on E: ERangeError do Check(Grid.ColCount = CountBefore,
        'Negative index preserves columns');
    end;
    try
      Grid.Columns.Insert(CountBefore + 1);
      raise Exception.Create('Expected out-of-range column index failure');
    except
      on E: ERangeError do Check(Grid.ColCount = CountBefore,
        'Out-of-range index preserves columns');
    end;

  finally
    Grid.Free;
  end;

  EmptyGrid := TModernGrid.Create(nil);
  try
    Check((EmptyGrid.InsertColumnAt(0) <> nil) and
      (EmptyGrid.ColCount = 1) and (EmptyGrid.RowCount = 0),
      'Insert first column into an empty grid');
    InsertedAtStart := EmptyGrid.InsertColumnAt(0);
    InsertedAtStart.Title := 'First inserted';
    InsertedAtEnd := EmptyGrid.InsertColumnAt(EmptyGrid.ColCount);
    InsertedAtEnd.Title := 'Last inserted';
    Stream := TMemoryStream.Create;
    try
      Stream.WriteComponent(EmptyGrid);
      Stream.Position := 0;
      LoadedGrid := TModernGrid.Create(nil);
      try
        Stream.ReadComponent(LoadedGrid);
        Check((LoadedGrid.ColCount = 3) and
          (LoadedGrid.Columns[0].Title = 'First inserted') and
          (LoadedGrid.Columns[2].Title = 'Last inserted'),
          'Inserted columns survive component streaming');
      finally
        LoadedGrid.Free;
      end;
    finally
      Stream.Free;
    end;
  finally
    EmptyGrid.Free;
  end;

  WriteLn('PASS: column insertion, identity, values, editor, filters and streaming');
end.
