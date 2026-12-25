program ModernGridClipboardTest;
{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, ModernGrid;

type
  TPasteEvents = class
    EditedCount: Integer;
    procedure Validate(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var AAccept: Boolean);
    procedure Edited(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
  end;

procedure TPasteEvents.Validate(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var AAccept: Boolean);
begin
  AAccept := AValue <> 'veto';
end;

procedure TPasteEvents.Edited(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
begin
  Inc(EditedCount);
end;

procedure CheckCSV(Grid: TModernGrid);
var
  Stream: TStringStream;
  ErrorText, Original, Data: string;

  function Load(const Text: string): Boolean;
  var Input: TStringStream;
  begin
    Input := TStringStream.Create(Text);
    try
      Result := Grid.LoadCSV(Input, ErrorText, True, ';', '~');
    finally
      Input.Free;
    end;
  end;

begin
  Grid.Columns[0].Name := 'amount_key';
  Grid.Columns[1].Name := 'notes_key';
  Grid.Columns[3].Name := 'status_key';
  Original := 'Équipe; ~value~' + #13#10 + 'line';
  Grid.Cell[1, 2].Value := Original;
  Stream := TStringStream.Create('prefix');
  try
    Stream.Position := Stream.Size;
    if not Grid.SaveSelectionCSV(Stream, True, ';', '~') then
      raise Exception.Create('CSV export failed');
    Data := 'notes_key;amount_key;status_key' + #13#10 +
      '~Équipe; ~~value~~' + #13#10 + 'line~;4,5;Zulu';
    if Stream.DataString <> 'prefix' + Data then
      raise Exception.Create('CSV must use column names and preserve raw values and quoting');
    Grid.Cell[1, 2].Value := '';
    Stream.Position := Length('prefix');
    if not Grid.LoadCSV(Stream, ErrorText, True, ';', '~') or
      (Grid.Cell[1, 2].Value <> Original) then
      raise Exception.Create('CSV stream round-trip failed. ' + ErrorText);
  finally
    Stream.Free;
  end;

  Stream := TStringStream.Create('"Unicode, é"' + #13 + '"next row"');
  try
    if not Grid.LoadCSV(Stream, ErrorText) or
      (Grid.Cell[1, 2].Value <> 'Unicode, é') or (Grid.Cell[1, 0].Value <> 'next row') then
      raise Exception.Create('headerless CSV must start at the active cell. ' + ErrorText);
  finally
    Stream.Free;
  end;

  if not Load(#$EF#$BB#$BF + 'amount_key;NOTES_KEY' + #10 + '9,75;updated') or
    (Grid.Cell[0, 2].Value <> '9,75') or (Grid.Cell[1, 2].Value <> 'updated') then
    raise Exception.Create('CSV BOM and reordered named headers must load. ' + ErrorText);
  if Load('notes_key;amount_key' + #10 + 'changed;invalid') or
    (Pos('CSV row 2, column 2', ErrorText) = 0) or (Grid.Cell[1, 2].Value <> 'updated') then
    raise Exception.Create('invalid CSV data must leave the whole grid unchanged');
  if Load('notes_key;NOTES_KEY' + #10 + 'first;second') or (ErrorText = '') then
    raise Exception.Create('duplicate named headers must be rejected');
  if Load('notes_key;Column3' + #10 + 'first;second') or (ErrorText = '') then
    raise Exception.Create('hidden named columns must be rejected');
  if Load('notes_key' + #10 + #$FF) or (ErrorText = '') then
    raise Exception.Create('invalid UTF-8 must be rejected');
end;

procedure CheckSpans;
var
  Grid: TModernGrid;
  Selection: TModernGridSelection;
  Stream: TStringStream;
  PasteError: string;
begin
  Grid := TModernGrid.Create(nil);
  try
    Grid.Options := Grid.Options + [mgoEditing];
    Grid.Columns.Add.Title := 'Anchor';
    Grid.Columns.Add.Title := 'Covered';
    Grid.Columns.Add.Title := 'Third';
    Grid.Rows.Add;
    Grid.Cell[0, 0].Value := 'anchor value';
    Grid.Cell[1, 0].Value := 'covered value';
    Grid.Cell[2, 0].Value := 'third value';
    Grid.Cell[0, 0].ColumnSpan := 2;
    Selection.LeftColumn := 0;
    Selection.RightColumn := 2;
    Selection.TopRow := 0;
    Selection.BottomRow := 0;
    Grid.Selection := Selection;
    if Grid.SelectionAsTSV <> 'anchor value' + #9#9 + 'third value' then
      raise Exception.Create('TSV must leave covered span positions empty');
    Stream := TStringStream.Create('');
    try
      if not Grid.SaveSelectionCSV(Stream) or
        (Stream.DataString <> 'anchor value,,third value') then
        raise Exception.Create('CSV must leave covered span positions empty');
    finally
      Stream.Free;
    end;

    Selection.LeftColumn := 0;
    Selection.RightColumn := 0;
    Grid.Selection := Selection;
    if not Grid.PasteTSV('updated' + #9, PasteError) then
      raise Exception.Create(PasteError);
    if (Grid.Cell[0, 0].Value <> 'updated') or
      (Grid.Cell[1, 0].Value <> 'covered value') then
      raise Exception.Create('empty covered field must preserve stored covered values');
    if Grid.PasteTSV('rejected' + #9 + 'injected', PasteError) or
      (Pos('covered by a cell span', PasteError) = 0) or
      (Grid.Cell[0, 0].Value <> 'updated') or
      (Grid.Cell[1, 0].Value <> 'covered value') then
      raise Exception.Create('non-empty covered destination must reject the whole paste');

    Stream := TStringStream.Create('csv update,');
    try
      if not Grid.LoadCSV(Stream, PasteError) or
        (Grid.Cell[0, 0].Value <> 'csv update') or
        (Grid.Cell[1, 0].Value <> 'covered value') then
        raise Exception.Create('CSV placeholder must preserve the covered value. ' +
          PasteError);
    finally
      Stream.Free;
    end;
    Stream := TStringStream.Create('rejected,injected');
    try
      if Grid.LoadCSV(Stream, PasteError) or
        (Pos('covered by a cell span', PasteError) = 0) or
        (Grid.Cell[0, 0].Value <> 'csv update') then
        raise Exception.Create('CSV must reject non-empty covered destinations atomically');
    finally
      Stream.Free;
    end;

    Grid.Cell[0, 0].ColumnSpan := 1;
    Grid.Rows.Add;
    Grid.Cell[0, 1].Value := 'vertical covered';
    Grid.Cell[0, 0].RowSpan := 2;
    Selection.LeftColumn := 0;
    Selection.RightColumn := 0;
    Selection.TopRow := 0;
    Selection.BottomRow := 1;
    Grid.Selection := Selection;
    if Grid.SelectionAsTSV <> 'csv update' + #13#10 + '""' then
      raise Exception.Create('TSV must emit an empty record for a vertically covered row');
    if not Grid.PasteTSV('vertical updated' + #10 + '""', PasteError) or
      (Grid.Cell[0, 0].Value <> 'vertical updated') or
      (Grid.Cell[0, 1].Value <> 'vertical covered') then
      raise Exception.Create('TSV vertical placeholder must preserve the covered value');
    if Grid.PasteTSV('rejected' + #10 + 'injected', PasteError) or
      (Pos('covered by a cell span', PasteError) = 0) or
      (Grid.Cell[0, 0].Value <> 'vertical updated') then
      raise Exception.Create('TSV must reject a non-empty vertically covered field');
    Stream := TStringStream.Create('csv vertical updated' + #10 + '""');
    try
      if not Grid.LoadCSV(Stream, PasteError) or
        (Grid.Cell[0, 0].Value <> 'csv vertical updated') or
        (Grid.Cell[0, 1].Value <> 'vertical covered') then
        raise Exception.Create('CSV vertical placeholder must preserve the covered value');
    finally
      Stream.Free;
    end;
  finally
    Grid.Free;
  end;
end;

var
  Events: TPasteEvents;
  Grid: TModernGrid;
  Selection: TModernGridSelection;
  Expected, PasteError: string;
  I: Integer;
begin
  Events := TPasteEvents.Create;
  Grid := TModernGrid.Create(nil);
  try
    Grid.Columns.Add.Title := 'Amount';
    Grid.Columns[0].DataType := mcdNumber;
    Grid.Columns[0].DecimalSeparator := ',';
    Grid.Columns[0].DisplayFormat := '0.00';
    Grid.Columns.Add.Title := 'Notes';
    Grid.Columns[1].FreezeSide := mfsLeft;
    Grid.Columns.Add.Title := 'Hidden';
    Grid.Columns[2].Visible := False;
    Grid.Columns.Add.Title := 'Status';
    Grid.Columns[3].FreezeSide := mfsRight;
    for I := 0 to 2 do Grid.Rows.Add;
    Grid.Cell[0, 0].Value := '2,5';
    Grid.Cell[1, 0].Value := 'Équipe' + #9 + '"A"';
    Grid.Cell[2, 0].Value := 'keep';
    Grid.Cell[3, 0].Value := 'Alpha';
    Grid.Cell[2, 1].Value := 'skip';
    Grid.Cell[1, 2].Value := 'Second' + #10 + 'line';
    Grid.Cell[2, 2].Value := 'keep';
    Grid.Cell[3, 2].Value := 'Zulu';
    if not Grid.SetTextFilter(2, mtfEquals, 'keep') or
      not Grid.SortBy(3, msdDescending) then raise Exception.Create('filter and sort setup');
    Selection.LeftColumn := 0;
    Selection.RightColumn := 3;
    Selection.TopRow := 0;
    Selection.BottomRow := 2;
    Grid.Selection := Selection;
    Expected := '"Second' + #10 + 'line"' + #9#9 + 'Zulu' + #13#10 +
      '"Équipe' + #9 + '""A"""' + #9 + '2,5' + #9 + 'Alpha';
    if Grid.SelectionAsTSV <> Expected then
      raise Exception.Create('TSV must preserve visual order, raw values and quoting');
    if Grid.SelectionAsTSV(True) <> 'Notes' + #9 + 'Amount' + #9 + 'Status' + #13#10 + Expected then
      raise Exception.Create('headers must follow the same visible column order');
    Grid.Options := Grid.Options + [mgoRowSelect];
    Selection.LeftColumn := 0;
    Selection.RightColumn := 0;
    Selection.TopRow := 0;
    Selection.BottomRow := 0;
    Grid.Selection := Selection;
    if Grid.SelectionAsTSV <> '"Équipe' + #9 + '""A"""' + #9 + '2,5' + #9 + 'Alpha' then
      raise Exception.Create('row mode copies every visible column');
    Grid.Options := Grid.Options + [mgoEditing];
    Grid.EditingOptions.AllowFrozenColumnEditing := True;
    Selection.LeftColumn := 1;
    Selection.RightColumn := 1;
    Selection.TopRow := 2;
    Selection.BottomRow := 2;
    Grid.Selection := Selection;
    if Grid.PasteTSV('changed' + #9 + '4,5' + #10 + 'rejected' + #9 + 'invalid', PasteError)
      or (Pos('row 2, column 2', PasteError) = 0) then
      raise Exception.Create('invalid second row must reject the entire paste');
    if Grid.Cell[1, 2].Value <> 'Second' + #10 + 'line' then
      raise Exception.Create('failed paste must preserve previously validated cells');
    Grid.OnValidateEdit := @Events.Validate;
    Grid.OnCellEdited := @Events.Edited;
    if Grid.PasteTSV('changed' + #9 + '4,5' + #10 + 'veto' + #9 + '5,5', PasteError) or
      (Grid.Cell[1, 2].Value <> 'Second' + #10 + 'line') or (Events.EditedCount <> 0) then
      raise Exception.Create('validation veto must leave all values and notifications unchanged');
    if not Grid.PasteTSV('"Quoted' + #10 + '""note"""' + #9 + '4,5' + #13#10 +
        '"Équipe' + #9 + '""A"""' + #9 + '5,5' + #13#10, PasteError) then
      raise Exception.Create(PasteError);
    if (Grid.Cell[1, 2].Value <> 'Quoted' + #10 + '"note"') or
      (Grid.Cell[0, 2].Value <> '4,5') or (Grid.Cell[0, 0].Value <> '5,5') or
      (Grid.Cell[2, 1].Value <> 'skip') then
      raise Exception.Create('paste must follow filtered and sorted visual order');
    if Events.EditedCount <> 3 then
      raise Exception.Create('only changed cells must generate edit notifications');
    CheckCSV(Grid);
    Grid.Columns[0].ReadOnly := True;
    if Grid.PasteTSV('reject' + #9 + '8,5', PasteError) or
      (Grid.Cell[1, 2].Value = 'reject') then
      raise Exception.Create('read-only destination must reject the entire paste');
    Grid.SetTextFilter(2, mtfEquals, 'missing');
    if Grid.SelectionAsTSV(True) <> '' then raise Exception.Create('empty selection emits no header');
    if Grid.CopySelection then raise Exception.Create('empty selection must leave clipboard alone');
    WriteLn('PASS: TSV quoting, visual order, headers, filters, row selection, atomic paste and CSV streams');
  finally
    Grid.Free;
    Events.Free;
  end;
  CheckSpans;
  WriteLn('PASS: clipboard spans preserve anchors and reject covered writes');
end.
