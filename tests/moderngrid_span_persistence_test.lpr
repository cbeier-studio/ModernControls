program ModernGridSpanPersistenceTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, ModernGrid;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

var
  Grid: TModernGrid;
  JSON, XML, Snapshot, Input: TStringStream;
  StoredJSON, StoredXML, ErrorText: string;
  IndexA, IndexC: Integer;
const
  OldVersion1 = '{"format":"ModernGrid.Data","version":1,' +
    '"columns":[{"name":"A","type":"mcdText"},{"name":"B","type":"mcdText"},' +
    '{"name":"C","type":"mcdText"}],"rows":[{"id":10,"values":["old"]}]}';
  InvalidOverlap = '{"format":"ModernGrid.Data","version":2,' +
    '"columns":[{"name":"A","type":"mcdText"},{"name":"B","type":"mcdText"},' +
    '{"name":"C","type":"mcdText"}],"rows":[' +
    '{"id":10,"values":["a","b","c"],"spans":[' +
    '{"column":"A","columnSpan":2,"rowSpan":1},' +
    '{"column":"B","columnSpan":1,"rowSpan":2}]},' +
    '{"id":11,"values":["d","e","f"]}]}';
  InvalidBounds = '{"format":"ModernGrid.Data","version":2,' +
    '"columns":[{"name":"A","type":"mcdText"},{"name":"B","type":"mcdText"},' +
    '{"name":"C","type":"mcdText"}],"rows":[' +
    '{"id":10,"values":["a","b","c"],"spans":[' +
    '{"column":"C","columnSpan":1,"rowSpan":2}]}]}';
  InvalidSnapshotCriteria = '{"format":"ModernGrid.Snapshot","version":1,' +
    '"data":{"format":"ModernGrid.Data","version":2,' +
    '"columns":[{"name":"A","type":"mcdText"},{"name":"B","type":"mcdText"},' +
    '{"name":"C","type":"mcdText"}],"rows":[' +
    '{"id":10,"values":["a","b","c"],"spans":[' +
    '{"column":"A","columnSpan":1,"rowSpan":2}]},' +
    '{"id":11,"values":["d","e","f"]}]},' +
    '"interaction":{"format":"ModernGrid.Interaction","version":1,' +
    '"sort":[{"name":"A","direction":"ascending"}],"filters":[]}}';
begin
  Grid := TModernGrid.Create(nil);
  JSON := TStringStream.Create('');
  XML := TStringStream.Create('');
  Snapshot := TStringStream.Create('');
  Input := nil;
  try
    Grid.Columns.Add.Name := 'A';
    Grid.Columns.Add.Name := 'B';
    Grid.Columns.Add.Name := 'C';
    Grid.Rows.Add;
    Grid.Rows.Add;
    Grid.Rows.Add;
    Grid.Cell[0, 0].Value := 'anchor horizontal';
    Grid.Cell[1, 0].Value := 'covered horizontal';
    Grid.Cell[2, 0].Value := 'anchor vertical';
    Grid.Cell[2, 1].Value := 'covered vertical';
    Grid.Cell[0, 0].ColumnSpan := 2;
    Grid.Cell[2, 0].RowSpan := 2;

    Grid.SaveDataJSON(JSON);
    StoredJSON := JSON.DataString;
    Check((Pos('"version" : 2', StoredJSON) > 0) or
      (Pos('"version":2', StoredJSON) > 0) or
      (Pos('"version": 2', StoredJSON) > 0),
      'data documents with spans use version 2');
    Check((Pos('"spans"', StoredJSON) > 0) and
    (Pos('"columns"', StoredJSON) > 0) and
      (Pos('columnSpan', StoredJSON) > 0) and
      (Pos('rowSpan', StoredJSON) > 0),
      'JSON persists horizontal and vertical spans');
    Grid.SaveDataXML(XML);
    StoredXML := XML.DataString;
    Check((Pos('<spans', StoredXML) > 0) and
      (Pos('columnSpan', StoredXML) > 0) and
      (Pos('rowSpan', StoredXML) > 0),
      'XML persists horizontal and vertical spans');
    Grid.SaveSnapshot(Snapshot, [mpsData], mgpfJSON);
    Check(Pos('ModernGrid.Data', Snapshot.DataString) > 0,
      'snapshot embeds the versioned data document');

    Grid.Cell[0, 0].ColumnSpan := 1;
    Grid.Cell[2, 0].RowSpan := 1;
    Grid.MoveColumn(2, 0);
    JSON.Position := 0;
    Check(Grid.LoadDataJSON(JSON, ErrorText), ErrorText);
    IndexA := Grid.FindColumnByName('A').Index;
    IndexC := Grid.FindColumnByName('C').Index;
    Check((Grid.Cell[IndexA, 0].ColumnSpan = 2) and
      (Grid.Cell[IndexC, 0].RowSpan = 2),
      'JSON restores spans by stable column names after reordering');
    Check((Grid.Cell[IndexA + 1, 0].Value = 'covered horizontal') and
      (Grid.Cell[IndexC, 1].Value = 'covered vertical'),
      'round-trip preserves covered values');

    Grid.Cell[IndexA, 0].ColumnSpan := 1;
    Grid.Cell[IndexC, 0].RowSpan := 1;
    XML.Position := 0;
    Check(Grid.LoadDataXML(XML, ErrorText), ErrorText);
    Check((Grid.Cell[Grid.FindColumnByName('A').Index, 0].ColumnSpan = 2) and
      (Grid.Cell[Grid.FindColumnByName('C').Index, 0].RowSpan = 2),
      'XML restores span definitions');

    Grid.Cell[Grid.FindColumnByName('A').Index, 0].ColumnSpan := 1;
    Grid.Cell[Grid.FindColumnByName('C').Index, 0].RowSpan := 1;
    Snapshot.Position := 0;
    Check(Grid.LoadSnapshot(Snapshot, ErrorText, [mpsData], mgpfJSON), ErrorText);
    Check((Grid.Cell[Grid.FindColumnByName('A').Index, 0].ColumnSpan = 2) and
      (Grid.Cell[Grid.FindColumnByName('C').Index, 0].RowSpan = 2),
      'snapshot restores span definitions');

    Input := TStringStream.Create(InvalidOverlap);
    Check(not Grid.LoadDataJSON(Input, ErrorText) and
      (Grid.Cell[Grid.FindColumnByName('A').Index, 0].ColumnSpan = 2),
      'overlapping spans are rejected without changing live rows');
    FreeAndNil(Input);
    Input := TStringStream.Create(InvalidBounds);
    Check(not Grid.LoadDataJSON(Input, ErrorText) and
      (Grid.Cell[Grid.FindColumnByName('C').Index, 0].RowSpan = 2),
      'out-of-bounds spans are rejected without changing live rows');
    FreeAndNil(Input);
    Grid.Cell[Grid.FindColumnByName('A').Index, 0].ColumnSpan := 1;
    Grid.Cell[Grid.FindColumnByName('C').Index, 0].RowSpan := 1;
    Check(Grid.SetTextFilter(Grid.FindColumnByName('A').Index,
      mtfContains, 'does not match'), 'filter setup for persistence conflict');
    Input := TStringStream.Create(StoredJSON);
    Check(not Grid.LoadDataJSON(Input, ErrorText) and
      (Grid.Rows.Count = 3),
      'loading vertical spans is rejected while a filter is active');
    FreeAndNil(Input);
    Check(Grid.ClearFilters, 'clear persistence conflict filter');
    Grid.Cell[Grid.FindColumnByName('A').Index, 0].ColumnSpan := 2;
    Grid.Cell[Grid.FindColumnByName('C').Index, 0].RowSpan := 2;
    Input := TStringStream.Create(InvalidSnapshotCriteria);
    Check(not Grid.LoadSnapshot(Input, ErrorText,
      [mpsData, mpsSorting, mpsFilters], mgpfJSON) and
      (Grid.Cell[Grid.FindColumnByName('C').Index, 0].RowSpan = 2),
      'snapshot criteria conflict is rejected before data replacement');
    FreeAndNil(Input);
    Input := TStringStream.Create(OldVersion1);
    Check(Grid.LoadDataJSON(Input, ErrorText), ErrorText);
    Check((Grid.Rows.Count = 1) and (Grid.Cell[Grid.FindColumnByName('A').Index, 0].Value = 'old') and
      (Grid.Cell[Grid.FindColumnByName('A').Index, 0].ColumnSpan = 1) and
      (Grid.Cell[Grid.FindColumnByName('A').Index, 0].RowSpan = 1),
      'version 1 data remains loadable with default spans');

    WriteLn('PASS: span persistence in JSON, XML and snapshots with v1 compatibility');
  finally
    Input.Free;
    Snapshot.Free;
    XML.Free;
    JSON.Free;
    Grid.Free;
  end;
end.
