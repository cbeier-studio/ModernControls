program ModernGridStringFacadeTest;
{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, TypInfo, ModernGrid;

type
  TTrackedObject = class
    destructor Destroy; override;
  end;

var
  DestroyedObjectCount: Integer;

destructor TTrackedObject.Destroy;
begin
  Inc(DestroyedObjectCount);
  inherited Destroy;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

procedure ExpectRangeError(AGrid: TModernGrid);
begin
  try
    AGrid.RowStrings[AGrid.RowCount];
    raise Exception.Create('Expected invalid row string index');
  except
    on E: ERangeError do ;
  end;
  try
    AGrid.ColumnStrings[AGrid.ColCount];
    raise Exception.Create('Expected invalid column string index');
  except
    on E: ERangeError do ;
  end;
  try
    AGrid.RowStrings[0].Strings[AGrid.ColCount];
    raise Exception.Create('Expected invalid cell string index');
  except
    on E: ERangeError do ;
  end;
end;

procedure ExpectStructureError(AStrings: TStrings);
begin
  try
    AStrings.Insert(0, 'not inserted');
    raise Exception.Create('Expected fixed-size insert rejection');
  except
    on E: EInvalidOperation do ;
  end;
  try
    AStrings.Delete(0);
    raise Exception.Create('Expected fixed-size delete rejection');
  except
    on E: EInvalidOperation do ;
  end;
end;

var
  Grid: TModernGrid;
  Source: TStringList;
  Stream: TMemoryStream;
  ErrorText, Document: string;
  SharedObject: TObject;
  OwnedObject: TTrackedObject;
begin
  DestroyedObjectCount := 0;
  Grid := TModernGrid.Create(nil);
  Source := TStringList.Create;
  Stream := TMemoryStream.Create;
  try
    Grid.Columns.Add;
    Grid.Columns.Add;
    Grid.Columns.Add;
    Grid.Rows.Add;
    Grid.Rows.Add;
    Grid.MarkClean;

    Check((Grid.RowStrings[0] = Grid.RowStrings[0]) and
      (Grid.RowStrings[0].Count = Grid.ColCount) and
      (Grid.ColumnStrings[0].Count = Grid.RowCount),
      'facades are cached and expose the opposite dimension');
    Check((GetPropInfo(Grid, 'RowStrings') = nil) and
      (GetPropInfo(Grid, 'ColumnStrings') = nil),
      'facades are runtime adapters and do not alter component streaming');
    Check((Grid.RowStrings[0].Strings[2] = '') and not Grid.Modified,
      'reading an empty cell does not change grid data');
    Grid.RowStrings[0].Strings[2] := '';
    Check(not Grid.Modified, 'writing an empty value remains a no-op');

    Grid.RowStrings[0].Strings[0] := 'Unicode: café';
    Grid.RowStrings[0].Strings[1] := 'shared';
    Grid.ColumnStrings[1].Strings[0] := 'updated by column';
    Check((Grid.Cells[0, 0] = 'Unicode: café') and
      (Grid.RowStrings[0].Strings[1] = 'updated by column') and
      (Grid.ColumnStrings[1].Strings[0] = 'updated by column'),
      'row and column facades address the same stored cells');
    Check(Grid.Modified, 'writing through a facade marks data modified');

    Grid.RowStrings[0].Clear;
    Check((Grid.RowStrings[0].Add('one') = 0) and
      (Grid.RowStrings[0].Add('two') = 1) and
      (Grid.RowStrings[0].Add('three') = 2) and
      (Grid.RowStrings[0].Add('overflow') = -1),
      'Add fills available cells without expanding the grid');
    Check((Grid.RowCount = 2) and (Grid.ColCount = 3),
      'fixed-size facade operations preserve grid structure');
    ExpectStructureError(Grid.RowStrings[0]);

    Grid.RowStrings[1].Strings[0] := 'kept';
    Grid.RowStrings[1].Strings[1] := 'replaced';
    Grid.RowStrings[1].Strings[2] := 'tail';
    SharedObject := TObject.Create;
    Source.Add('copied');
    Source.AddObject('paired', SharedObject);
    Grid.RowStrings[1].Assign(Source);
    Check((Grid.RowStrings[1].Strings[0] = 'copied') and
      (Grid.RowStrings[1].Strings[1] = 'paired') and
      (Grid.RowStrings[1].Strings[2] = 'tail') and
      (Grid.RowStrings[1].Objects[1] = SharedObject),
      'Assign copies strings and objects up to source count');
    Grid.RowStrings[1].Clear;
    SharedObject.Free;
    Source.Clear;

    Grid.RowStrings[0].Clear;
    Check((Grid.RowStrings[0].Add('after clear') = 0) and
      (Grid.RowStrings[0].Strings[0] = 'after clear'),
      'Clear resets the Add position');

    Grid.OwnsCellObjects := True;
    OwnedObject := TTrackedObject.Create;
    Grid.RowStrings[0].Objects[2] := OwnedObject;
    Grid.RowStrings[0].Clear;
    Check((DestroyedObjectCount = 1) and
      (Grid.RowStrings[0].Objects[2] = nil) and
      (Grid.RowCount = 2) and (Grid.ColCount = 3),
      'Clear removes cell objects using the grid ownership policy');
    Grid.OwnsCellObjects := False;

    Grid.Rows.Add;
    Check((Grid.RowStrings[0].Count = 3) and
      (Grid.ColumnStrings[0].Count = 3),
      'facade counts track later structural changes');
    ExpectRangeError(Grid);

    Grid.RowStrings[0].Strings[0] := 'persisted through data API';
    Grid.SaveDataJSON(Stream);
    Document := '';
    SetLength(Document, Stream.Size);
    if Stream.Size > 0 then Move(Stream.Memory^, Document[1], Stream.Size);
    Check(Pos('"objects"', Document) = 0,
      'data persistence does not serialize objects assigned through facades');
    Stream.Position := 0;
    Check(Grid.LoadDataJSON(Stream, ErrorText), ErrorText);
    Check((Grid.RowCount = 3) and
      (Grid.RowStrings[0].Strings[0] = 'persisted through data API'),
      'existing data persistence remains compatible with facade values');
    Check(Grid.RowStrings[0] = Grid.RowStrings[0],
      'cached facade remains usable after data rows are replaced');
  finally
    Grid.Free;
    Stream.Free;
    Source.Free;
  end;
  Check(DestroyedObjectCount = 1, 'owned cell object was released exactly once');
  WriteLn('PASS: row and column string facades, fixed structure, objects and persistence');
end.
