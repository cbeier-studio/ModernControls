program ModernGridRowIdentityTest;
{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, Classes, SysUtils, Types, ModernEdit,
  ModernScrollBar, ModernGrid;

type
  TTestGrid = class(TModernGrid)
  public
    procedure DragRow(AFromIndex, AToIndex: Integer);
  end;

  TMutations = class
    procedure RemovePrecedingRow(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
  end;

  TRowChangeEvents = class
    AllowChanges, MutateBefore, MutateAfter, TryReenter: Boolean;
    RawAddBefore, RawMoveBefore, RemoveAddedAfter, TryTypedMove: Boolean;
    ReplaceRowsBefore, ReplaceRowsAfter: Boolean;
    ReplacementData: TMemoryStream;
    ReentryRejected, TryReenterAfter, AfterReentryRejected: Boolean;
    CheckSelectedIdentity: Boolean;
    ExpectedSelectedRowID: Integer;
    BeforeCount, ChangedCount: Integer;
    LastArea: TModernGridStructureArea;
    LastKind: TModernGridStructureChange;
    LastIndex, LastTargetIndex: Integer;
    procedure BeforeChange(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer;
      var Allow: Boolean);
    procedure Changed(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer);
  end;

  TDeleteEvents = class
    VetoEnabled, AddRawBefore, AddRawAfter, TryClearAfter, ClearRejected: Boolean;
    VetoArea, LastArea: TModernGridStructureArea;
    VetoIndex, BeforeCount, ChangedCount, SelectionChanges, LastIndex: Integer;
    procedure BeforeChange(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer;
      var Allow: Boolean);
    procedure Changed(Sender: TObject; AArea: TModernGridStructureArea;
      AChange: TModernGridStructureChange; AIndex, ATargetIndex: Integer);
    procedure SelectionChanged(Sender: TObject);
  end;

procedure TTestGrid.DragRow(AFromIndex, AToIndex: Integer);
var
  SourceBounds, TargetBounds: TRect;
  StartY, EndY: Integer;
begin
  SourceBounds := DataCellRect(0, AFromIndex);
  TargetBounds := DataCellRect(0, AToIndex);
  StartY := SourceBounds.Top + (SourceBounds.Bottom - SourceBounds.Top) div 2;
  EndY := TargetBounds.Bottom - 1;
  MouseDown(mbLeft, [], 8, StartY);
  MouseMove([ssLeft], 8, EndY);
  MouseUp(mbLeft, [], 8, EndY);
end;

procedure TMutations.RemovePrecedingRow(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  TModernGrid(Sender).Rows.Delete(0);
end;

procedure TRowChangeEvents.BeforeChange(Sender: TObject;
  AArea: TModernGridStructureArea; AChange: TModernGridStructureChange;
  AIndex, ATargetIndex: Integer; var Allow: Boolean);
var
  ErrorText: string;
begin
  Inc(BeforeCount);
  LastArea := AArea;
  LastKind := AChange;
  LastIndex := AIndex;
  LastTargetIndex := ATargetIndex;
  Allow := AllowChanges;
  if MutateBefore then
  begin
    MutateBefore := False;
    TModernGrid(Sender).Cell[0, 0].Value := 'Changed by before callback';
  end;
  if TryReenter then
  begin
    TryReenter := False;
    try
      TModernGrid(Sender).InsertRowAt(TModernGrid(Sender).RowCount);
    except
      on E: EInvalidOperation do ReentryRejected := True;
    end;
  end;
  if TryTypedMove then
  begin
    TryTypedMove := False;
    try
      TModernGrid(Sender).Rows.Move(0, 1);
    except
      on E: EInvalidOperation do ReentryRejected := True;
    end;
  end;
  if RawMoveBefore then
  begin
    RawMoveBefore := False;
    TCollection(TModernGrid(Sender).Rows).Move(2, 1);
  end;
  if RawAddBefore then
  begin
    RawAddBefore := False;
    if AArea = mgsaRows then TCollection(TModernGrid(Sender).Rows).Add
    else TCollection(TModernGrid(Sender).Columns).Add;
  end;
  if ReplaceRowsBefore then
  begin
    ReplaceRowsBefore := False;
    ReplacementData.Position := 0;
    if not TModernGrid(Sender).LoadDataJSON(ReplacementData, ErrorText) then
      raise Exception.Create('Before callback data load failed: ' + ErrorText);
  end;
end;

procedure TRowChangeEvents.Changed(Sender: TObject;
  AArea: TModernGridStructureArea; AChange: TModernGridStructureChange;
  AIndex, ATargetIndex: Integer);
var
  Grid: TModernGrid;
  ErrorText: string;
begin
  Inc(ChangedCount);
  LastArea := AArea;
  LastKind := AChange;
  LastIndex := AIndex;
  LastTargetIndex := ATargetIndex;
  if CheckSelectedIdentity and
    ((TModernGrid(Sender).SelectedRow < 0) or
     (TModernGrid(Sender).Rows[TModernGrid(Sender).SelectedRow].ID <>
      ExpectedSelectedRowID)) then
    raise Exception.Create('Structural callback observed the wrong selected row');
  if TryReenterAfter then
  begin
    TryReenterAfter := False;
    Grid := TModernGrid(Sender);
    try
      Grid.DeleteRow(0);
    except
      on E: EInvalidOperation do AfterReentryRejected := True;
    end;
  end;
  if MutateAfter then
  begin
    MutateAfter := False;
    TModernGrid(Sender).Cell[0, 0].Value := 'Changed by after callback';
  end;
  if RemoveAddedAfter then
  begin
    RemoveAddedAfter := False;
    if AArea = mgsaRows then
      TCollection(TModernGrid(Sender).Rows).Delete(ATargetIndex)
    else TCollection(TModernGrid(Sender).Columns).Delete(ATargetIndex);
  end;
  if ReplaceRowsAfter then
  begin
    ReplaceRowsAfter := False;
    ReplacementData.Position := 0;
    if not TModernGrid(Sender).LoadDataJSON(ReplacementData, ErrorText) then
      raise Exception.Create('After callback data load failed: ' + ErrorText);
  end;
end;

procedure TDeleteEvents.BeforeChange(Sender: TObject;
  AArea: TModernGridStructureArea; AChange: TModernGridStructureChange;
  AIndex, ATargetIndex: Integer; var Allow: Boolean);
begin
  Inc(BeforeCount);
  if VetoEnabled and (AChange = mgscDelete) and (AArea = VetoArea) and
    (AIndex = VetoIndex) then Allow := False;
  if AddRawBefore and (AArea = mgsaRows) and (AChange = mgscDelete) then
  begin
    AddRawBefore := False;
    TCollection(TModernGrid(Sender).Rows).Add;
  end;
end;

procedure TDeleteEvents.Changed(Sender: TObject;
  AArea: TModernGridStructureArea; AChange: TModernGridStructureChange;
  AIndex, ATargetIndex: Integer);
var
  Grid: TModernGrid;
begin
  Grid := TModernGrid(Sender);
  Inc(ChangedCount);
  LastArea := AArea;
  LastIndex := AIndex;
  if (Grid.SelectedRow >= Grid.RowCount) or
    (Grid.SelectedColumn >= Grid.ColCount) then
    raise Exception.Create('Structural callback observed an invalid selection');
  if AddRawAfter then
  begin
    AddRawAfter := False;
    TCollection(Grid.Rows).Add;
  end;
  if TryClearAfter then
  begin
    TryClearAfter := False;
    try
      Grid.Clear;
    except
      on E: EInvalidOperation do ClearRejected := True;
    end;
  end;
end;

procedure TDeleteEvents.SelectionChanged(Sender: TObject);
begin
  Inc(SelectionChanges);
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

procedure SelectRow(AGrid: TModernGrid; ARow: Integer);
var
  Selection: TModernGridSelection;
begin
  Selection.LeftColumn := 0;
  Selection.RightColumn := 0;
  Selection.TopRow := ARow;
  Selection.BottomRow := ARow;
  AGrid.Selection := Selection;
end;

procedure TestDirectAddEvents;
var
  Grid, LoadedGrid: TModernGrid;
  Events: TRowChangeEvents;
  Stream: TMemoryStream;
  ErrorText: string;
  BeforeCount, ChangedCount: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Events := TRowChangeEvents.Create;
  Stream := TMemoryStream.Create;
  try
    Grid.Columns.Add.Name := 'Value';
    Grid.Rows.Add.Cell(0).Value := 'original';
    Grid.OnBeforeStructureChange := @Events.BeforeChange;
    Grid.OnStructureChanged := @Events.Changed;
    Events.AllowChanges := False;
    try
      Grid.Rows.Add;
      raise Exception.Create('Expected row insertion veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.RowCount = 1) and (Events.ChangedCount = 0),
          'Vetoed direct row add raises without changing rows');
    end;
    try
      Grid.Columns.Add;
      raise Exception.Create('Expected column insertion veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.ColCount = 1) and (Events.ChangedCount = 0),
          'Vetoed direct column add raises without changing columns');
    end;
    Events.AllowChanges := True;
    Events.MutateBefore := True;
    try
      Grid.Rows.Add;
      raise Exception.Create('Expected mutated row insertion to be canceled');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.RowCount = 1) and
          (Grid.Cell[0, 0].Value = 'Changed by before callback'),
          'Callback mutation cancels direct insertion but preserves its own change');
    end;
    Grid.BeginUpdate;
    try
      Grid.Rows.Add;
      Check((Events.LastArea = mgsaRows) and (Events.LastKind = mgscInsert) and
        (Events.LastIndex = -1) and (Events.LastTargetIndex = 1),
        'Direct row add in a grid batch reports its destination');
      Grid.Columns.BeginUpdate;
      try
        Grid.Columns.Add;
      finally
        Grid.Columns.EndUpdate;
      end;
      Check((Events.LastArea = mgsaColumns) and (Events.LastKind = mgscInsert) and
        (Events.LastIndex = -1) and (Events.LastTargetIndex = 1) and
        (Events.ChangedCount = 2),
        'Direct column add in a collection batch reports exactly one event');
      Events.AllowChanges := False;
      try
        Grid.Rows.Add;
        raise Exception.Create('Expected veto in the middle of a batch');
      except
        on E: EModernGridStructureChangeCanceled do
          Check((Grid.RowCount = 2) and (Grid.ColCount = 2) and
            (Events.ChangedCount = 2),
            'A veto leaves earlier accepted batch items intact');
      end;
      Events.AllowChanges := True;
    finally
      Grid.EndUpdate;
    end;
    Events.TryReenter := True;
    Grid.Rows.Add;
    Check(Events.ReentryRejected, 'Direct add protects against event reentry');
    Events.RawAddBefore := True;
    Grid.Rows.BeginUpdate;
    try
      try
        Grid.Rows.Add;
        raise Exception.Create('Expected batched callback mutation to cancel insertion');
      except
        on E: EModernGridStructureChangeCanceled do
          Check(Grid.RowCount = 4,
            'Raw structural mutation in a collection batch cancels the outer add');
      end;
    finally
      Grid.Rows.EndUpdate;
    end;
    TCollection(Grid.Rows).Delete(Grid.RowCount - 1);
    Events.RemoveAddedAfter := True;
    try
      Grid.Rows.Add;
      raise Exception.Create('Expected removed inserted row failure');
    except
      on E: EInvalidOperation do
        Check(Grid.RowCount = 3,
          'Removal by an after callback does not return a dangling row');
    end;
    Grid.SaveDataJSON(Stream);
    Stream.Position := 0;
    BeforeCount := Events.BeforeCount;
    ChangedCount := Events.ChangedCount;
    Events.AllowChanges := False;
    Check(Grid.LoadDataJSON(Stream, ErrorText), 'Data loading succeeds: ' + ErrorText);
    Check((Events.BeforeCount = BeforeCount) and
      (Events.ChangedCount = ChangedCount) and (Grid.RowCount = 3),
      'Staged data loading does not emit direct add events');
    Stream.Clear;
    Grid.OnBeforeStructureChange := nil;
    Grid.OnStructureChanged := nil;
    Stream.WriteComponent(Grid);
    Stream.Position := 0;
    RegisterClass(TModernScrollBar);
    LoadedGrid := TModernGrid.Create(nil);
    try
      LoadedGrid.Columns.Add.Name := 'Existing';
      LoadedGrid.OnBeforeStructureChange := @Events.BeforeChange;
      LoadedGrid.OnStructureChanged := @Events.Changed;
      Stream.ReadComponent(LoadedGrid);
      Check((LoadedGrid.ColCount = 2) and
        (Events.BeforeCount = BeforeCount) and (Events.ChangedCount = ChangedCount),
        'Component streaming loads columns without structural callbacks');
    finally
      LoadedGrid.Free;
    end;
  finally
    Stream.Free;
    Events.Free;
    Grid.Free;
  end;
end;

procedure TestDirectInsertEvents;
var
  Grid: TModernGrid;
  Events: TRowChangeEvents;
  ActiveRow, InsertedRow: TModernRow;
  ActiveColumn: TModernColumn;
  Editor: TModernEdit;
  I, BeforeCount, ChangedCount: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Events := TRowChangeEvents.Create;
  Events.ReplacementData := TMemoryStream.Create;
  try
    Grid.SetBounds(0, 0, 300, 200);
    Grid.Columns.Add.Name := 'First';
    ActiveColumn := Grid.Columns.Add;
    Grid.Rows.Add.Cell(0).Value := 'first';
    ActiveRow := Grid.Rows.Add;
    ActiveRow.Cell(1).Value := 'original';
    Grid.OnBeforeStructureChange := @Events.BeforeChange;
    Grid.OnStructureChanged := @Events.Changed;
    Events.AllowChanges := False;
    try
      Grid.Rows.Insert(0);
      raise Exception.Create('Expected row insertion veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.RowCount = 2) and (Events.ChangedCount = 0),
          'Vetoed indexed row insertion preserves rows');
    end;
    try
      Grid.Columns.Insert(0);
      raise Exception.Create('Expected column insertion veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.ColCount = 2) and (Events.ChangedCount = 0),
          'Vetoed indexed column insertion preserves columns');
    end;
    Events.AllowChanges := True;
    BeforeCount := Events.BeforeCount;
    try
      Grid.Rows.Insert(-1);
      raise Exception.Create('Expected invalid row insertion index');
    except
      on E: ERangeError do Check(Events.BeforeCount = BeforeCount,
        'Invalid row index does not invoke callbacks');
    end;
    try
      Grid.Columns.Insert(Grid.ColCount + 1);
      raise Exception.Create('Expected invalid column insertion index');
    except
      on E: ERangeError do Check(Events.BeforeCount = BeforeCount,
        'Invalid column index does not invoke callbacks');
    end;
    SelectRow(Grid, 1);
    Grid.BeginEdit;
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernEdit then
        Editor := TModernEdit(Grid.Components[I]);
    Check((Editor <> nil) and Editor.Visible, 'Editor starts before insertion');
    Editor.Text := 'pending';
    Events.TryReenter := True;
    Grid.BeginUpdate;
    Grid.Rows.BeginUpdate;
    try
      InsertedRow := Grid.Rows.Insert(0);
      Check((Grid.Rows[0] = InsertedRow) and (Grid.Rows[2] = ActiveRow) and
        (Grid.SelectedRow = 2) and Editor.Visible and
        (Events.BeforeCount = BeforeCount + 1) and (Events.ChangedCount = 1) and
        (Events.LastArea = mgsaRows) and (Events.LastKind = mgscInsert) and
        (Events.LastIndex = -1) and (Events.LastTargetIndex = 0) and
        Events.ReentryRejected,
        'Indexed row insertion in nested batches preserves identity and emits one event');
    finally
      Grid.Rows.EndUpdate;
      Grid.EndUpdate;
    end;
    Grid.CommitEdit;
    Check(ActiveRow.Cell(0).Value = 'pending',
      'Editor commits to the original row after indexed insertion');

    ChangedCount := Events.ChangedCount;
    Events.MutateBefore := True;
    try
      Grid.Columns.Insert(1);
      raise Exception.Create('Expected mutation to cancel indexed insertion');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.ColCount = 2) and (Events.ChangedCount = ChangedCount) and
          (Grid.Cell[0, 0].Value = 'Changed by before callback'),
          'Callback data mutation cancels indexed column insertion');
    end;
    Events.RawAddBefore := True;
    Grid.Columns.BeginUpdate;
    try
      try
        Grid.Columns.Insert(1);
        raise Exception.Create('Expected raw mutation to cancel insertion');
      except
        on E: EModernGridStructureChangeCanceled do
          Check((Grid.ColCount = 3) and (Grid.Columns[1] = ActiveColumn) and
            (Events.ChangedCount = ChangedCount),
            'Raw structural mutation in a collection batch cancels indexed insertion');
      end;
    finally
      Grid.Columns.EndUpdate;
    end;
    TCollection(Grid.Columns).Delete(Grid.ColCount - 1);
    Events.RemoveAddedAfter := True;
    try
      Grid.Rows.Insert(Grid.RowCount);
      raise Exception.Create('Expected removed inserted row failure');
    except
      on E: EInvalidOperation do
        Check(not (E is EModernGridStructureChangeCanceled) and
          (Grid.RowCount = 3), 'Removed row is not reported as a veto');
    end;
    Events.RemoveAddedAfter := True;
    try
      Grid.Columns.Insert(Grid.ColCount);
      raise Exception.Create('Expected removed inserted column failure');
    except
      on E: EInvalidOperation do
        Check(not (E is EModernGridStructureChangeCanceled) and
          (Grid.ColCount = 2), 'Removed column is not reported as a veto');
    end;
    Grid.SaveDataJSON(Events.ReplacementData);
    Events.ReplaceRowsBefore := True;
    try
      Grid.Rows.Insert(0);
      raise Exception.Create('Expected replacement to cancel insertion');
    except
      on E: EModernGridStructureChangeCanceled do
        Check(Grid.RowCount = 3,
          'Replacing rows in the before callback cancels indexed insertion');
    end;
    Events.ReplaceRowsAfter := True;
    try
      Grid.Rows.Insert(0);
      raise Exception.Create('Expected replacement to remove inserted row');
    except
      on E: EInvalidOperation do
        Check(not (E is EModernGridStructureChangeCanceled) and
          (Grid.RowCount = 3), 'Replacing rows after insertion does not return a stale item');
    end;
    Grid.BeginUpdate;
    try
      Grid.Rows.Insert(0);
      Events.AllowChanges := False;
      try
        Grid.Rows.Insert(0);
        raise Exception.Create('Expected indexed insertion veto in batch');
      except
        on E: EModernGridStructureChangeCanceled do
          Check(Grid.RowCount = 4,
            'A veto preserves earlier accepted indexed insertions in a batch');
      end;
    finally
      Grid.EndUpdate;
    end;
  finally
    Events.ReplacementData.Free;
    Events.Free;
    Grid.Free;
  end;
end;

procedure TestTypedRowReordering;
var
  Grid: TModernGrid;
  Events: TRowChangeEvents;
  SelectionEvents: TDeleteEvents;
  ActiveRow, FirstRow, OtherRow: TModernRow;
  Editor: TModernEdit;
  Ranges: TModernGridSelectionArray;
  I, BeforeCount, ChangedCount, SelectionCount: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Events := TRowChangeEvents.Create;
  SelectionEvents := TDeleteEvents.Create;
  Events.ReplacementData := TMemoryStream.Create;
  try
    Grid.SetBounds(0, 0, 300, 200);
    Grid.Options := Grid.Options + [mgoEditing, mgoMultiSelect];
    Grid.Columns.Add.Name := 'Value';
    for I := 0 to 3 do
      Grid.Rows.Add.Cell(0).Value := 'row' + IntToStr(I);
    FirstRow := Grid.Rows[0];
    ActiveRow := Grid.Rows[2];
    SetLength(Ranges, 2);
    Ranges[0].LeftColumn := 0;
    Ranges[0].RightColumn := 0;
    Ranges[0].TopRow := 1;
    Ranges[0].BottomRow := 1;
    Ranges[1] := Ranges[0];
    Ranges[1].TopRow := 2;
    Ranges[1].BottomRow := 2;
    Grid.SelectionRanges := Ranges;
    Grid.BeginEdit;
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernEdit then
        Editor := TModernEdit(Grid.Components[I]);
    Check((Editor <> nil) and Editor.Visible, 'Editor starts before typed reordering');
    Editor.Text := 'pending';
    Grid.OnBeforeStructureChange := @Events.BeforeChange;
    Grid.OnStructureChanged := @Events.Changed;
    Grid.OnSelectionChanged := @SelectionEvents.SelectionChanged;
    Events.AllowChanges := False;
    try
      Grid.Rows.Move(0, 3);
      raise Exception.Create('Expected typed move veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.Rows[0] = FirstRow) and (Grid.Rows[2] = ActiveRow) and
          Editor.Visible and (Events.ChangedCount = 0),
          'Vetoed typed move preserves rows and editor');
    end;
    try
      Grid.Rows.Exchange(0, 2);
      raise Exception.Create('Expected typed exchange veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.Rows[0] = FirstRow) and (Grid.Rows[2] = ActiveRow) and
          (Events.ChangedCount = 0), 'Vetoed typed exchange preserves rows');
    end;
    Events.AllowChanges := True;
    BeforeCount := Events.BeforeCount;
    try
      Grid.Rows.Move(-1, 0);
      raise Exception.Create('Expected invalid typed move index');
    except
      on E: ERangeError do Check(Events.BeforeCount = BeforeCount,
        'Invalid typed move does not invoke callbacks');
    end;
    try
      Grid.Rows.Exchange(0, Grid.RowCount);
      raise Exception.Create('Expected invalid typed exchange index');
    except
      on E: ERangeError do Check(Events.BeforeCount = BeforeCount,
        'Invalid typed exchange does not invoke callbacks');
    end;
    Grid.Rows.Move(1, 1);
    Grid.Rows.Exchange(1, 1);
    Check((Events.BeforeCount = BeforeCount) and (Events.ChangedCount = 0),
      'Same-index typed reordering is a silent no-op');

    Events.TryTypedMove := True;
    Events.CheckSelectedIdentity := True;
    Events.ExpectedSelectedRowID := ActiveRow.ID;
    SelectionCount := SelectionEvents.SelectionChanges;
    Grid.BeginUpdate;
    Grid.Rows.BeginUpdate;
    try
      Grid.Rows.Move(0, 3);
      Ranges := Grid.SelectionRanges;
      Check((Grid.Rows[3] = FirstRow) and (Grid.SelectedRow = 1) and
        (Grid.Rows[Grid.SelectedRow] = ActiveRow) and
        (Ranges[0].TopRow = 0) and (Ranges[1].TopRow = 1) and
        Editor.Visible and (Editor.Text = 'pending') and
        Events.ReentryRejected and (Events.ChangedCount = 1) and
        (Events.LastKind = mgscMove) and (Events.LastIndex = 0) and
        (Events.LastTargetIndex = 3),
        'Typed move preserves identities in nested batches and notifies once');
      OtherRow := Grid.Rows[3];
      Grid.Rows.Exchange(1, 3);
      Ranges := Grid.SelectionRanges;
      Check((Grid.Rows[1] = OtherRow) and (Grid.Rows[3] = ActiveRow) and
        (Grid.SelectedRow = 3) and (Ranges[0].TopRow = 0) and
        (Ranges[1].TopRow = 3) and (Events.ChangedCount = 2) and
        (Events.LastKind = mgscExchange) and (Events.LastIndex = 1) and
        (Events.LastTargetIndex = 3) and
        (SelectionEvents.SelectionChanges = SelectionCount),
        'Typed exchange updates selection before notification in a batch');
    finally
      Grid.Rows.EndUpdate;
      Grid.EndUpdate;
    end;
    Check(SelectionEvents.SelectionChanges = SelectionCount + 1,
      'Batched reordering coalesces selection notifications');
    Grid.CommitEdit;
    Events.CheckSelectedIdentity := False;
    Check(ActiveRow.Cell(0).Value = 'pending',
      'Editor commits to the row identity after typed reordering');

    ChangedCount := Events.ChangedCount;
    Events.RawAddBefore := True;
    Grid.Rows.BeginUpdate;
    try
      try
        Grid.Rows.Move(0, 2);
        raise Exception.Create('Expected callback mutation to cancel move');
      except
        on E: EModernGridStructureChangeCanceled do
          Check((Grid.RowCount = 5) and (Events.ChangedCount = ChangedCount),
            'Raw structural mutation in a collection batch cancels the move');
      end;
    finally
      Grid.Rows.EndUpdate;
    end;
    Events.RawMoveBefore := True;
    Grid.Rows.BeginUpdate;
    try
      OtherRow := Grid.Rows[2];
      try
        Grid.Rows.Exchange(0, 2);
        raise Exception.Create('Expected target mutation to cancel exchange');
      except
        on E: EModernGridStructureChangeCanceled do
          Check((Grid.Rows[1] = OtherRow) and
            (Events.ChangedCount = ChangedCount),
            'Changed target in a collection batch cancels the exchange');
      end;
    finally
      Grid.Rows.EndUpdate;
    end;
    Grid.BeginUpdate;
    try
      FirstRow := Grid.Rows[0];
      Grid.Rows.Move(0, 1);
      Events.AllowChanges := False;
      try
        Grid.Rows.Exchange(0, 1);
        raise Exception.Create('Expected veto in reorder batch');
      except
        on E: EModernGridStructureChangeCanceled do
          Check(Grid.Rows[1] = FirstRow,
            'Veto preserves earlier accepted reordering in the batch');
      end;
    finally
      Events.AllowChanges := True;
      Grid.EndUpdate;
    end;
    ChangedCount := Events.ChangedCount;
    Grid.SaveDataJSON(Events.ReplacementData);
    Events.ReplaceRowsBefore := True;
    try
      Grid.Rows.Move(0, 1);
      raise Exception.Create('Expected row replacement to cancel move');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.RowCount = 5) and (Events.ChangedCount = ChangedCount),
          'Replacing rows in the before callback cancels typed movement');
    end;
    BeforeCount := Events.BeforeCount;
    Check(Grid.SortBy(0, msdAscending), 'Sort before typed row reordering');
    try
      Grid.Rows.Exchange(0, 1);
      raise Exception.Create('Expected sorted exchange rejection');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Events.BeforeCount = BeforeCount) and
          (Events.ChangedCount = ChangedCount),
          'Typed exchange is rejected while sorting without callbacks');
    end;
    try
      Grid.Rows.Move(0, 1);
      raise Exception.Create('Expected sorted move rejection');
    except
      on E: EModernGridStructureChangeCanceled do
        Check(Events.BeforeCount = BeforeCount,
          'Typed move is rejected while sorting without callbacks');
    end;
    Grid.Rows.Move(0, 0);
    Grid.Rows.Exchange(0, 0);
    Check(Grid.ClearSort, 'Clear sort before filter test');
    for I := 0 to Grid.RowCount - 1 do
      if Grid.Cell[0, I].Value = 'pending' then Break;
    Grid.Rows.Move(I, Grid.RowCount - 1);
    Check(Grid.SetTextFilter(0, mtfEquals, 'pending'),
      'Filter before typed row reordering');
    I := Grid.ModelRowIndex(0);
    Check(I = Grid.RowCount - 1, 'Filtered row starts at the end of storage');
    Grid.Rows.BeginUpdate;
    try
      Grid.Rows.Move(I, 0);
      Check((Grid.VisibleRowCount = 1) and (Grid.ModelRowIndex(0) = 0) and
        (Grid.Cell[0, 0].Value = 'pending'),
        'Typed movement refreshes the filtered projection inside a collection batch');
    finally
      Grid.Rows.EndUpdate;
    end;
  finally
    Events.ReplacementData.Free;
    SelectionEvents.Free;
    Events.Free;
    Grid.Free;
  end;
end;

procedure TestControlledDeletion;
var
  Grid: TModernGrid;
  Events: TDeleteEvents;
  Editor: TModernEdit;
  KeptCell: TModernCell;
  OriginalMiddle, NewMiddle: TRect;
  I: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Events := TDeleteEvents.Create;
  try
    Grid.SetBounds(0, 0, 300, 200);
    Grid.Columns.Add.Name := 'First';
    Grid.Columns.Add.Name := 'Middle';
    Grid.Columns.Add.Name := 'Last';
    for I := 0 to 2 do
    begin
      Grid.Rows.Add.Cell(0).Value := 'row' + IntToStr(I);
      Grid.Rows[I].Cell(1).Value := 'middle' + IntToStr(I);
      Grid.Rows[I].Cell(2).Value := 'last' + IntToStr(I);
    end;
    Grid.OnBeforeStructureChange := @Events.BeforeChange;
    Grid.OnStructureChanged := @Events.Changed;
    Grid.OnSelectionChanged := @Events.SelectionChanged;
    SelectRow(Grid, 1);
    Grid.BeginEdit;
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernEdit then
        Editor := TModernEdit(Grid.Components[I]);
    Check((Editor <> nil) and Editor.Visible, 'Editor starts before direct delete');
    Events.VetoEnabled := True;
    Events.VetoArea := mgsaRows;
    Events.VetoIndex := 1;
    try
      Grid.Rows.Delete(1);
      raise Exception.Create('Expected direct row deletion veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.RowCount = 3) and Editor.Visible and
          (Grid.SelectedRow = 1) and (Events.ChangedCount = 0),
          'Vetoed direct deletion preserves the row, selection and editor');
    end;
    Events.VetoEnabled := False;
    Events.TryClearAfter := True;
    Grid.Rows.Delete(1);
    Check((Grid.RowCount = 2) and (Grid.SelectedRow = 1) and
      not Editor.Visible and (Grid.Rows[1].Cell(0).Value = 'row2') and
      (Events.ChangedCount = 1) and (Events.LastArea = mgsaRows) and
      (Events.LastIndex = 1) and Events.ClearRejected,
      'Accepted row deletion cancels its edit and rejects callback reentry');

    KeptCell := Grid.Rows[0].Cell(2);
    Events.VetoEnabled := True;
    Events.VetoArea := mgsaColumns;
    Events.VetoIndex := 1;
    try
      Grid.Columns.Delete(1);
      raise Exception.Create('Expected direct column deletion veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.ColCount = 3) and (Grid.Rows[0].Cell(2) = KeptCell),
          'Vetoed column deletion preserves schema and cell identity');
    end;
    Events.VetoEnabled := False;
    OriginalMiddle := Grid.CellRect(1, 0, False);
    Grid.Columns.BeginUpdate;
    try
      Grid.Columns.Delete(1);
      NewMiddle := Grid.CellRect(1, 0, False);
      Check(NewMiddle.Left = OriginalMiddle.Left,
        'Column geometry updates inside a collection batch');
    finally
      Grid.Columns.EndUpdate;
    end;
    Check((Grid.ColCount = 2) and (Grid.Rows[0].Cell(1) = KeptCell) and
      (KeptCell.Value = 'last0') and (Events.LastArea = mgsaColumns) and
      (Events.LastIndex = 1),
      'Direct column deletion preserves the remaining cell identity and value');

    Grid.Rows.Add.Cell(0).Value := 'row3';
    Grid.Rows.Add.Cell(0).Value := 'row4';
    SelectRow(Grid, 3);
    Events.SelectionChanges := 0;
    Events.ChangedCount := 0;
    Events.VetoEnabled := True;
    Events.VetoArea := mgsaRows;
    Events.VetoIndex := 1;
    try
      Grid.Rows.Clear;
      raise Exception.Create('Expected partial row clear veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.RowCount = 2) and (Grid.ColCount = 2) and
          (Grid.SelectedRow = 1) and (Events.ChangedCount = 2) and
          (Events.SelectionChanges = 1),
          'Clear stops at the veto and preserves earlier deletions and selection');
    end;

    Events.VetoEnabled := False;
    Grid.Columns.Add.Name := 'Extra';
    Grid.Rows[0].Cell(2).Value := 'extra';
    Events.ChangedCount := 0;
    Events.VetoEnabled := True;
    Events.VetoArea := mgsaColumns;
    Events.VetoIndex := 1;
    try
      Grid.Columns.Clear;
      raise Exception.Create('Expected partial column clear veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.ColCount = 2) and (Grid.RowCount = 2) and
          (Grid.Rows[0].Cell(1) = KeptCell) and (Events.ChangedCount = 1),
          'Column clear stops at veto without detaching surviving values');
    end;

    Events.VetoIndex := 0;
    Events.ChangedCount := 0;
    try
      Grid.Clear;
      raise Exception.Create('Expected grid clear veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.RowCount = 0) and (Grid.ColCount = 1) and
          (Grid.SelectedRow = -1) and (Grid.SelectedColumn = -1) and
          (Events.ChangedCount = 3),
          'Grid clear reports partial row and column deletions');
    end;
    Events.VetoEnabled := False;
    Grid.Clear;
    Check((Grid.RowCount = 0) and (Grid.ColCount = 0),
      'Grid clear finishes after veto is removed');
    Grid.Columns.Add.Name := 'New';
    Grid.Rows.Add;
    Grid.Rows.Add;
    SelectRow(Grid, 1);
    Events.ChangedCount := 0;
    Grid.Rows.BeginUpdate;
    try
      Grid.Rows.Delete(1);
      Check((Grid.RowCount = 1) and (Grid.SelectedRow = 0) and
        (Events.ChangedCount = 1), 'Collection batch deletion updates row references');
    finally
      Grid.Rows.EndUpdate;
    end;

    Grid.Rows.Add;
    Events.AddRawBefore := True;
    Grid.Rows.BeginUpdate;
    try
      try
        Grid.Rows.Delete(0);
        raise Exception.Create('Expected callback mutation to cancel deletion');
      except
        on E: EModernGridStructureChangeCanceled do
          Check(Grid.RowCount = 3,
            'Raw callback mutation in a collection batch cancels the deletion');
      end;
    finally
      Grid.Rows.EndUpdate;
    end;
    TCollection(Grid.Rows).Delete(Grid.RowCount - 1);
    Events.AddRawAfter := True;
    try
      Grid.Rows.Clear;
      raise Exception.Create('Expected raw mutation during clear to fail');
    except
      on E: EInvalidOperation do
        Check(Grid.RowCount = 2,
          'Clear stops when a callback changes the underlying collection');
    end;
    Grid.Clear;
    Grid.Columns.Add.Name := 'Filter';
    Grid.Columns.Add.Name := 'Sort';
    Grid.Rows.Add.Cell(0).Value := 'keep';
    Grid.Rows[0].Cell(1).Value := 'two';
    Grid.Rows.Add.Cell(0).Value := 'other';
    Grid.Rows[1].Cell(1).Value := 'one';
    Check(Grid.SetTextFilter(0, mtfEquals, 'keep') and
      Grid.SortBy(1, msdAscending), 'Set filter and sort before clearing');
    Grid.Clear;
    Check((Grid.RowCount = 0) and (Grid.ColCount = 0) and
      (Grid.SortCount = 0) and (Grid.SelectedRow = -1),
      'Grid clear removes filter and sort references with the columns');
    Grid.Columns.Add.Name := 'Edited';
    Grid.Rows.Add.Cell(0).Value := 'original';
    SelectRow(Grid, 0);
    Grid.BeginEdit;
    Check((Editor <> nil) and Editor.Visible, 'Editor starts before grid clear');
    Editor.Text := 'pending';
    Events.VetoEnabled := True;
    Events.VetoArea := mgsaRows;
    Events.VetoIndex := 0;
    try
      Grid.Clear;
      raise Exception.Create('Expected edited-row clear veto');
    except
      on E: EModernGridStructureChangeCanceled do
        Check((Grid.RowCount = 1) and Editor.Visible and
          (Grid.Cell[0, 0].Value = 'original'),
          'Vetoed grid clear preserves the pending edit');
    end;
    Events.VetoEnabled := False;
    Grid.Clear;
    Check((Grid.RowCount = 0) and not Editor.Visible,
      'Accepted grid clear cancels the pending edit');
  finally
    Grid.Free;
    Events.Free;
  end;
end;

var
  Grid: TTestGrid;
  Mutations: TMutations;
  RowChangeEvents: TRowChangeEvents;
  ActiveRow: TModernRow;
  InsertedRow: TModernRow;
  InsertedColumn: TModernColumn;
  OtherRow: TModernRow;
  Editor: TModernEdit;
  RemovedID, I: Integer;
  FilterText: string;
begin
  TestDirectAddEvents;
  TestDirectInsertEvents;
  TestTypedRowReordering;
  TestControlledDeletion;
  Grid := TTestGrid.Create(nil);
  Mutations := TMutations.Create;
  RowChangeEvents := TRowChangeEvents.Create;
  try
    Grid.SetBounds(0, 0, 300, 200);
    Check(not (mgoMoveRows in Grid.Options), 'Row dragging is off by default');
    Grid.Options := Grid.Options + [mgoEditing];
    Grid.Columns.Add.Name := 'Value';
    InsertedRow := Grid.InsertRowAt(Grid.RowCount);
    Check((Grid.RowCount = 1) and (Grid.Rows[0] = InsertedRow),
      'Insert into an empty collection');
    Grid.DeleteRow(0);
    Check(Grid.ModelRowIndex(0) = -1, 'Empty view');
    Grid.Rows.Add.Cell(0).Value := 'First';
    ActiveRow := Grid.Rows.Add;
    ActiveRow.Cell(0).Value := 'Second';
    RemovedID := Grid.Rows.Add.ID;
    Check(Grid.ModelRowIndex(2) = 2, 'View to model');
    Check(Grid.ViewRowIndex(1) = 1, 'Model to view');
    Check(Grid.ViewRowIndex(3) = -1, 'Out-of-range model');
    Check(Grid.FindColumnByName('value') = Grid.Columns[0], 'Column lookup');
    Check(Grid.FindRowByID(ActiveRow.ID) = ActiveRow, 'Row lookup');
    Check(Grid.Cell[0, 1] = ActiveRow.Cell(0), 'Cell access');
    Check(Grid.Cell[1, 0] = nil, 'Invalid cell access');
    RemovedID := Grid.Rows[2].ID;
    InsertedRow := Grid.InsertRowAt(1);
    InsertedRow.Cell(0).Value := 'Inserted';
    Check((Grid.Rows.Count = 4) and (Grid.Rows[1] = InsertedRow) and
      (InsertedRow.ID > RemovedID), 'Insert at storage index with a fresh ID');
    Grid.DeleteRow(1);
    Check((Grid.Rows.Count = 3) and (Grid.FindRowByID(InsertedRow.ID) = nil),
      'Delete inserted row by storage index');
    try
      Grid.InsertRowAt(4);
      raise Exception.Create('Expected invalid insertion index failure');
    except
      on E: ERangeError do Check(Grid.Rows.Count = 3, 'Invalid insertion preserves rows');
    end;
    try
      Grid.DeleteRow(3);
      raise Exception.Create('Expected invalid deletion index failure');
    except
      on E: ERangeError do Check(Grid.Rows.Count = 3, 'Invalid deletion preserves rows');
    end;

    RowChangeEvents.AllowChanges := False;
    Grid.OnBeforeStructureChange := @RowChangeEvents.BeforeChange;
    Grid.OnStructureChanged := @RowChangeEvents.Changed;
    Check(Grid.InsertRowAt(1) = nil,
      'Before callback can veto insertion without changing the collection');
    Check((Grid.RowCount = 3) and (RowChangeEvents.ChangedCount = 0) and
      (RowChangeEvents.LastArea = mgsaRows) and
      (RowChangeEvents.LastKind = mgscInsert) and
      (RowChangeEvents.LastIndex = -1) and
      (RowChangeEvents.LastTargetIndex = 1),
      'Vetoed insertion reports source/destination and has no after event');
    Grid.DeleteRow(1);
    Check((Grid.RowCount = 3) and (RowChangeEvents.ChangedCount = 0),
      'Vetoed deletion leaves rows unchanged');
    Check(not Grid.MoveRow(0, 1) and not Grid.ExchangeRows(0, 1),
      'Before callback can veto row movement and exchange');

    RowChangeEvents.AllowChanges := True;
    InsertedRow := Grid.InsertRowAt(1);
    Check((InsertedRow <> nil) and (Grid.Rows[1] = InsertedRow) and
      (RowChangeEvents.ChangedCount = 1) and
      (RowChangeEvents.LastArea = mgsaRows) and
      (RowChangeEvents.LastKind = mgscInsert) and
      (RowChangeEvents.LastIndex = -1) and
      (RowChangeEvents.LastTargetIndex = 1),
      'Accepted insertion raises its after event with destination index');
    Grid.DeleteRow(1);
    Check((Grid.RowCount = 3) and (RowChangeEvents.ChangedCount = 2) and
      (RowChangeEvents.LastArea = mgsaRows) and
      (RowChangeEvents.LastKind = mgscDelete) and
      (RowChangeEvents.LastIndex = 1) and
      (RowChangeEvents.LastTargetIndex = -1),
      'Accepted deletion raises its after event with source index');
    Check(Grid.MoveRow(0, 1) and (RowChangeEvents.ChangedCount = 3) and
      (RowChangeEvents.LastArea = mgsaRows) and
      (RowChangeEvents.LastKind = mgscMove) and
      (RowChangeEvents.LastIndex = 0) and
      (RowChangeEvents.LastTargetIndex = 1),
      'Accepted row move raises its after event');
    Check(Grid.ExchangeRows(0, 1) and (RowChangeEvents.ChangedCount = 4) and
      (RowChangeEvents.LastArea = mgsaRows) and
      (RowChangeEvents.LastKind = mgscExchange) and
      (RowChangeEvents.LastIndex = 0) and
      (RowChangeEvents.LastTargetIndex = 1),
      'Accepted row exchange raises its after event');
    RowChangeEvents.MutateBefore := True;
    InsertedRow := Grid.InsertRowAt(1);
    Check((InsertedRow = nil) and (Grid.RowCount = 3) and
      (Grid.Cell[0, 0].Value = 'Changed by before callback') and
      (RowChangeEvents.ChangedCount = 4),
      'A before callback that changes data aborts the pending row operation');
    Grid.Cell[0, 0].Value := 'First';
    RowChangeEvents.MutateAfter := True;
    InsertedRow := Grid.InsertRowAt(1);
    Check((InsertedRow <> nil) and (Grid.RowCount = 4) and
      (Grid.Cell[0, 0].Value = 'Changed by after callback') and
      (RowChangeEvents.ChangedCount = 5),
      'After callback runs after acceptance and may change cell data');
    Grid.DeleteRow(1);
    RowChangeEvents.TryReenter := True;
    InsertedRow := Grid.InsertRowAt(1);
    Check((InsertedRow <> nil) and RowChangeEvents.ReentryRejected,
      'Reentrant row operations from callbacks fail explicitly');
    Grid.DeleteRow(1);
    RowChangeEvents.TryReenterAfter := True;
    InsertedRow := Grid.InsertRowAt(1);
    Check((InsertedRow <> nil) and RowChangeEvents.AfterReentryRejected and
      (Grid.RowCount = 4),
      'After-change handlers also reject reentrant grid structural calls');
    Grid.DeleteRow(1);

    RowChangeEvents.BeforeCount := 0;
    RowChangeEvents.ChangedCount := 0;
    RowChangeEvents.AllowChanges := False;
    Check(Grid.InsertColumnAt(1) = nil,
      'Before callback can veto column insertion');
    Check(Grid.ColCount = 1, 'Vetoed column insertion preserves schema');
    RowChangeEvents.AllowChanges := True;
    Grid.Columns.Add.Name := 'Second';
    RowChangeEvents.AllowChanges := False;
    RowChangeEvents.ChangedCount := 0;
    Check(Grid.ColCount = 2, 'Add a column for structural event tests');
    Grid.DeleteColumnAt(1);
    Check(Grid.ColCount = 2, 'Before callback can veto column deletion');
    Grid.MoveColumn(0, 1);
    Check((Grid.Columns[0].Name = 'Value') and (Grid.Columns[1].Name = 'Second'),
      'Before callback can veto column movement');

    RowChangeEvents.AllowChanges := True;
    RowChangeEvents.MutateBefore := True;
    FilterText := Grid.Cell[0, 0].Value;
    Check(Grid.InsertColumnAt(1) = nil,
      'A before callback that changes data aborts column insertion');
    Check((Grid.ColCount = 2) and
      (Grid.Cell[0, 0].Value = 'Changed by before callback') and
      (RowChangeEvents.ChangedCount = 0),
      'Aborted column operation preserves callback changes without notification');
    Grid.Cell[0, 0].Value := FilterText;

    InsertedColumn := Grid.InsertColumnAt(1);
    Check((InsertedColumn <> nil) and (Grid.ColCount = 3) and
      (RowChangeEvents.LastArea = mgsaColumns) and
      (RowChangeEvents.LastKind = mgscInsert) and
      (RowChangeEvents.LastIndex = -1) and
      (RowChangeEvents.LastTargetIndex = 1) and
      (RowChangeEvents.ChangedCount = 1),
      'Accepted column insertion uses the shared structural event contract');
    Grid.DeleteColumnAt(1);
    Check((Grid.ColCount = 2) and (RowChangeEvents.LastKind = mgscDelete) and
      (RowChangeEvents.LastIndex = 1) and (RowChangeEvents.ChangedCount = 2),
      'Accepted column deletion raises the shared after event');
    Grid.MoveColumn(0, 1);
    Check((Grid.Columns[1].Name = 'Value') and
      (RowChangeEvents.LastKind = mgscMove) and
      (RowChangeEvents.LastIndex = 0) and
      (RowChangeEvents.LastTargetIndex = 1) and
      (RowChangeEvents.ChangedCount = 3),
      'Accepted column movement raises the shared after event');
    RowChangeEvents.AllowChanges := False;
    Grid.MoveColumn(1, 0);
    Check(Grid.Columns[1].Name = 'Value',
      'Before callback can veto column movement after accepted changes');
    RowChangeEvents.AllowChanges := True;
    Grid.MoveColumn(1, 0);
    Check((Grid.Columns[0].Name = 'Value') and
      (RowChangeEvents.ChangedCount = 4),
      'Column movement succeeds after veto is removed');
    Grid.OnBeforeStructureChange := nil;
    Grid.OnStructureChanged := nil;

    Check(Grid.SortBy(0, msdAscending), 'Sort before row move');
    Check(not Grid.ExchangeRows(0, 1),
      'Manual row exchange is rejected while sorted');
    Check(not Grid.MoveRow(1, 0), 'Manual row movement is rejected while sorted');
    Check(Grid.ClearSort, 'Clear sort before row move');
    Check(Grid.ExchangeRows(1, 1), 'Exchanging a row with itself is a no-op');
    Check(Grid.MoveRow(1, 1), 'Moving a row to its current index is a no-op');
    try
      Grid.ExchangeRows(-1, 0);
      raise Exception.Create('Expected invalid row exchange index failure');
    except
      on E: ERangeError do Check(Grid.Rows.Count = 3,
        'Invalid row exchange preserves rows');
    end;
    try
      Grid.ExchangeRows(0, 3);
      raise Exception.Create('Expected out-of-range row exchange failure');
    except
      on E: ERangeError do Check(Grid.Rows.Count = 3,
        'Out-of-range row exchange preserves rows');
    end;
    try
      Grid.MoveRow(-1, 0);
      raise Exception.Create('Expected invalid row index failure');
    except
      on E: ERangeError do Check(Grid.Rows.Count = 3, 'Invalid row move preserves rows');
    end;

    SelectRow(Grid, 1);
    Grid.BeginEdit;
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernEdit then
        Editor := TModernEdit(Grid.Components[I]);
    Check(Editor <> nil, 'Text editor created');
    Editor.Text := 'Candidate';
    Check(Grid.MoveRow(1, 0), 'Move selected row');
    Check(Grid.SelectedRow = 0, 'Active index follows reorder');
    Check(Editor.Text = 'Candidate', 'Candidate survives reorder');
    OtherRow := Grid.Rows[2];
    Check(Grid.ExchangeRows(0, 2), 'Exchange selected row');
    Check((Grid.Rows[0] = OtherRow) and (Grid.Rows[2] = ActiveRow),
      'Exchange preserves row identities and their values');
    Check((Grid.Rows[0].Cell(0).Value = '') and
      (Grid.Rows[2].Cell(0).Value = 'Second'),
      'Exchange preserves values with their row identities');
    Check(Grid.SelectedRow = 2, 'Active index follows row exchange');
    Check(Editor.Text = 'Candidate', 'Candidate survives row exchange');
    Grid.CommitEdit;
    Check(ActiveRow.Cell(0).Value = 'Candidate',
      'Editor commits to the exchanged row identity');
    ActiveRow.Cell(0).Value := 'Second';
    Grid.BeginEdit;
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernEdit then
        Editor := TModernEdit(Grid.Components[I]);
    Check(Editor <> nil, 'Editor can be reopened after row exchange');
    Editor.Text := 'Candidate';
    Check(Grid.ExchangeRows(0, 2), 'Exchange rows back');
    Grid.BeginUpdate;
    try
      Check(Grid.ExchangeRows(0, 2), 'Exchange rows inside update batch');
      Check(Grid.ExchangeRows(0, 2), 'Restore order inside update batch');
      Check(Grid.MoveRow(0, 2), 'Move row inside update batch');
      Grid.DeleteRow(1);
    finally
      Grid.EndUpdate;
    end;
    Check(Grid.FindRowByID(RemovedID) = nil, 'Removed row ID');
    Check(Grid.Rows[Grid.SelectedRow] = ActiveRow, 'Reorder preserves selection');
    Grid.OnValidateEdit := @Mutations.RemovePrecedingRow;
    Grid.CommitEdit;
    Check(ActiveRow.Cell(0).Value = 'Second', 'Abort commit after callback mutation');
    Check(Grid.SelectedRow = 0, 'Active index follows deletion');
    Check(Editor.Text = 'Candidate', 'Candidate survives deletion of another row');
    Grid.OnValidateEdit := nil;
    Grid.CommitEdit;
    Check(ActiveRow.Cell(0).Value = 'Candidate', 'Commit to surviving record');

    RemovedID := ActiveRow.ID;
    Grid.Rows.Add.Cell(0).Value := 'Next';
    Grid.BeginEdit;
    Editor.Text := 'Discard';
    Grid.DeleteRow(Grid.SelectedRow);
    Grid.CommitEdit;
    Check(Grid.SelectedRow = 0, 'Selection falls back to the next record');
    Check(Grid.Cell[0, 0].Value = 'Next', 'Canceled edit leaves replacement intact');
    Grid.Rows.Clear;
    Check(Grid.SelectedRow = -1, 'Clear selection when no rows remain');
    Check(Grid.Rows.Add.ID > RemovedID, 'ID is not reused after clear');
    Grid.Rows.Add.Cell(0).Value := 'Other';
    Grid.Rows.Add.Cell(0).Value := 'Match';
    Check(Grid.SetTextFilter(0, mtfEquals, 'Match'), 'Filter before row move');
    Check(Grid.MoveRow(2, 0), 'Move row while filtering');
    Check((Grid.VisibleRowCount = 1) and (Grid.Rows[0].Cell(0).Value = 'Match') and
      (Grid.GetTextFilter(0, FilterText) = mtfEquals) and (FilterText = 'Match'),
      'Move preserves the active filter and reapplies the projection');
    Check(Grid.ExchangeRows(0, 2), 'Exchange rows while filtering');
    Check((Grid.VisibleRowCount = 1) and (Grid.ModelRowIndex(0) = 2) and
      (Grid.Rows[2].Cell(0).Value = 'Match'),
      'Exchange preserves the active filter and reapplies the projection');
    Check(Grid.ClearFilters, 'Clear filters before drag test');
    Grid.Rows.Clear;
    Grid.Rows.Add.Cell(0).Value := 'Drag first';
    Grid.Rows.Add.Cell(0).Value := 'Drag second';
    Grid.Rows.Add.Cell(0).Value := 'Drag third';
    Grid.Options := Grid.Options + [mgoIndicator];
    Grid.Options := Grid.Options - [mgoMoveRows];
    Grid.DragRow(0, 2);
    Check(Grid.Rows[0].Cell(0).Value = 'Drag first',
      'Row dragging is disabled unless its option is enabled');
    Grid.Options := Grid.Options + [mgoMoveRows];
    Grid.DragRow(0, 2);
    Check((Grid.Rows[2].Cell(0).Value = 'Drag first') and
      (Grid.Rows[Grid.SelectedRow].Cell(0).Value = 'Drag first'),
      'Dragging from the indicator reorders the row and follows selection');
    InsertedRow := Grid.InsertRowAt(1);
    InsertedRow.Cell(0).Value := 'Hidden';
    Check(Grid.SetTextFilter(0, mtfContains, 'Drag'),
      'Filter before dragging visible rows');
    Grid.DragRow(0, 3);
    Check((Grid.Rows[3].Cell(0).Value = 'Drag second') and
      (Grid.VisibleRowCount = 3) and
      (Grid.GetTextFilter(0, FilterText) = mtfContains) and
      (FilterText = 'Drag'), 'Filtered row drag preserves hidden records and filter');
    Check(Grid.ClearFilters, 'Clear filtered drag test');
    Check(Grid.SortBy(0, msdAscending), 'Sort before drag rejection');
    RemovedID := Grid.Rows[2].ID;
    Grid.DragRow(2, 0);
    Check(Grid.Rows[2].ID = RemovedID,
      'Dragging rows is disabled while sorting is active');
  finally
    RowChangeEvents.Free;
    Mutations.Free;
    Grid.Free;
  end;
  WriteLn('PASS: row identity, index mapping, lookup, and edit continuity');
end.
