program ModernGridCutTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, Clipbrd, Controls, LCLType, SysUtils, ModernGrid
  {$IFDEF LCLnogui}, InterfaceBase, NoGUIInt{$ENDIF};

type
  {$IFDEF LCLnogui}
  TClipboardTestWidgetSet = class(TNoGUIWidgetSet)
  private
    FText: RawByteString;
  public
    function ClipboardRegisterFormat(const AMimeType: string): TClipboardFormat; override;
    function ClipboardGetOwnerShip(ClipboardType: TClipboardType;
      OnRequestProc: TClipboardRequestEvent; FormatCount: Integer;
      Formats: PClipboardFormat): Boolean; override;
    function ClipboardGetData(ClipboardType: TClipboardType;
      FormatID: TClipboardFormat; Stream: TStream): Boolean; override;
  end;
  {$ENDIF}

  TCutGrid = class(TModernGrid)
  public
    procedure CutByShortcut;
  end;

  TCutObserver = class
    Veto, ReplaceEmpty, ChangeSelection, ChangeSelectionMode: Boolean;
    Validated, Edited, Copied: Integer;
    procedure Validate(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
    procedure CellEdited(Sender: TObject; AColumn, ARow: Integer;
      const AValue: string);
    procedure CopyCell(Sender: TObject; AColumn, ARow: Integer; var AText: string);
    procedure ClipboardRequest(const AFormat: TClipboardFormat; AStream: TStream);
  end;

{$IFDEF LCLnogui}
function TClipboardTestWidgetSet.ClipboardRegisterFormat(
  const AMimeType: string): TClipboardFormat;
begin
  Result := 1;
end;

function TClipboardTestWidgetSet.ClipboardGetOwnerShip(ClipboardType: TClipboardType;
  OnRequestProc: TClipboardRequestEvent; FormatCount: Integer;
  Formats: PClipboardFormat): Boolean;
var
  Stream: TStringStream;
begin
  FText := '';
  Result := True;
  if (FormatCount = 0) or not Assigned(OnRequestProc) then
    Exit;
  Stream := TStringStream.Create('');
  try
    OnRequestProc(Formats^, Stream);
    FText := Stream.DataString;
  finally
    Stream.Free;
  end;
end;

function TClipboardTestWidgetSet.ClipboardGetData(ClipboardType: TClipboardType;
  FormatID: TClipboardFormat; Stream: TStream): Boolean;
begin
  Result := FText <> '';
  if Result then
    Stream.WriteBuffer(FText[1], Length(FText));
end;
{$ENDIF}

function CellRange(AColumn, ARow: Integer): TModernGridSelection;
begin
  Result.LeftColumn := AColumn;
  Result.RightColumn := AColumn;
  Result.TopRow := ARow;
  Result.BottomRow := ARow;
end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then
    raise Exception.Create(Description);
end;

procedure TCutGrid.CutByShortcut;
var
  Key: Word;
begin
  Key := Ord('X');
  KeyDown(Key, [ssModifier]);
  Check(Key = 0, 'The grid consumes the cut shortcut');
end;

procedure TCutObserver.Validate(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Check(AValue = '', 'Cut validates an empty candidate');
  Inc(Validated);
  if Veto and (AColumn = 3) then
    Accept := False;
  if ReplaceEmpty then
    AValue := 'replacement';
  if ChangeSelection then
    TModernGrid(Sender).Selection := CellRange(2, 0);
  if ChangeSelectionMode then
    TModernGrid(Sender).Options := TModernGrid(Sender).Options + [mgoRowSelect];
end;

procedure TCutObserver.CellEdited(Sender: TObject; AColumn, ARow: Integer;
  const AValue: string);
begin
  Inc(Edited);
end;

procedure TCutObserver.CopyCell(Sender: TObject; AColumn, ARow: Integer; var AText: string);
begin
  Inc(Copied);
  AText := 'transformed';
end;

procedure TCutObserver.ClipboardRequest(const AFormat: TClipboardFormat; AStream: TStream);
begin
end;

var
  Grid: TCutGrid;
  Observer: TCutObserver;
  CellObject: TObject;
  Error, PreviousClipboard, Expected: string;
  Index: Integer;
  Range: TModernGridSelection;
begin
  {$IFDEF LCLnogui}
  WidgetSet.Free;
  WidgetSet := TClipboardTestWidgetSet.Create;
  {$ENDIF}
  Grid := TCutGrid.Create(nil);
  Observer := TCutObserver.Create;
  CellObject := TObject.Create;
  PreviousClipboard := Clipboard.AsText;
  try
    Grid.Options := Grid.Options + [mgoEditing, mgoMultiSelect];
    Grid.ColCount := 5;
    Grid.RowCount := 2;
    for Index := 0 to Grid.ColCount - 1 do
      Grid.Columns[Index].Title := 'C' + IntToStr(Index);
    Grid.Columns[4].Visible := False;
    Grid.Cells[0, 0] := 'São Paulo' + #9 + 'SP';
    Grid.Cells[1, 0] := 'covered';
    Grid.Cells[2, 0] := 'gap';
    Grid.Cells[3, 0] := 'right';
    Grid.Cells[4, 0] := 'hidden';
    Grid.Cells[0, 1] := 'outside selection';
    Grid.Cell[0, 0].ColumnSpan := 2;
    Grid.Objects[0, 0] := CellObject;
    Grid.Selection := CellRange(0, 0);
    Grid.AddSelectionRange(CellRange(3, 0));
    Expected := Grid.SelectionAsTSV(True);
    Check(Expected = 'C0' + #9 + 'C1' + #9 + 'C2' + #9 + 'C3' + #13#10 +
      '"São Paulo' + #9 + 'SP"' + #9#9#9 + 'right', 'Visual selection includes placeholders');

    Clipboard.AsText := 'before cut';
    Grid.OnCopyCell := @Observer.CopyCell;
    Grid.OnValidateEdit := @Observer.Validate;
    Grid.OnCellEdited := @Observer.CellEdited;
    Grid.MarkClean;
    Grid.Columns[3].ReadOnly := True;
    Check(not Grid.CutSelection(Error) and (Error <> '') and (Observer.Validated = 0),
      'A read-only source refuses the complete cut');
    Grid.Columns[3].ReadOnly := False;
    Grid.Columns[3].AllowEmpty := False;
    Check(not Grid.CutSelection(Error) and (Error <> '') and (Observer.Validated = 0),
      'A required source value refuses the complete cut');
    Grid.Columns[3].AllowEmpty := True;
    Grid.Columns[3].FreezeSide := mfsRight;
    Grid.EditingOptions.AllowFrozenColumnEditing := False;
    Check(not Grid.CutSelection(Error) and (Error <> '') and (Observer.Validated = 0),
      'A protected frozen source refuses the complete cut');
    Grid.EditingOptions.AllowFrozenColumnEditing := True;
    Grid.Columns[3].FreezeSide := mfsNone;

    Observer.Veto := True;
    Check(not Grid.CutSelection(Error) and (Error <> '') and (Observer.Validated = 2),
      'A veto after an earlier accepted candidate leaves all cells intact');
    Observer.Veto := False;
    Observer.ReplaceEmpty := True;
    Check(not Grid.CutSelection(Error) and (Error <> ''), 'Cut rejects nonempty replacement text');
    Observer.ReplaceEmpty := False;
    Observer.ChangeSelection := True;
    Check(not Grid.CutSelection(Error) and (Error <> ''), 'Selection mutation aborts the staged cut');
    Observer.ChangeSelection := False;
    Observer.ChangeSelectionMode := True;
    Check(not Grid.CutSelection(Error) and (Error <> ''), 'A selection mode change aborts the cut');
    Observer.ChangeSelectionMode := False;
    Grid.Options := Grid.Options - [mgoRowSelect];
    Clipboard.OnRequest := @Observer.ClipboardRequest;
    try
      Check(not Grid.CutSelection(Error) and (Error <> ''), 'Unavailable clipboard aborts the cut');
    finally
      Clipboard.OnRequest := nil;
    end;
    Check((Grid.Cells[0, 0] = 'São Paulo' + #9 + 'SP') and (Grid.Cells[3, 0] = 'right') and
      (Clipboard.AsText = 'before cut') and (Observer.Edited = 0) and not Grid.Modified,
      'Refused cuts preserve clipboard, values, modified state and change notifications');

    Grid.Selection := CellRange(0, 0);
    Grid.AddSelectionRange(CellRange(3, 0));
    if ParamStr(1) = '--clipboard-unavailable' then
    begin
      Check(not Grid.CutSelection(Error, True) and (Error <> '') and
        (Grid.Cells[0, 0] = 'São Paulo' + #9 + 'SP') and (Grid.Cells[3, 0] = 'right'),
        'Unconfirmed widgetset write preserves every source value');
      WriteLn('PASS: clipboard readback failure preserves grid data');
      Exit;
    end;
    Check(Grid.CutSelection(Error, True), 'Cut succeeds: ' + Error);
    Check((Clipboard.AsText = Expected) and (Grid.Cells[0, 0] = '') and
      (Grid.Cells[3, 0] = '') and (Observer.Edited = 2) and Grid.Modified,
      'Cut publishes TSV before clearing the copied cells');
    Check((Grid.Cells[1, 0] = 'covered') and (Grid.Cells[2, 0] = 'gap') and
      (Grid.Cells[4, 0] = 'hidden') and (Grid.Cells[0, 1] = 'outside selection') and
      (Grid.Cell[0, 0].ColumnSpan = 2) and (Grid.Objects[0, 0] = CellObject),
      'Cut preserves covered cells, gaps, hidden data, spans and objects');
    Check(not Grid.CutSelection(Error) and (Error = '') and (Clipboard.AsText = Expected),
      'Cutting an empty selection preserves the clipboard');
    Check(Grid.UndoEdit and (Grid.Cells[0, 0] = 'São Paulo' + #9 + 'SP') and
      (Grid.Cells[3, 0] = 'right'), 'One undo restores every cut value');
    Check(Grid.RedoEdit and (Grid.Cells[0, 0] = '') and (Grid.Cells[3, 0] = ''),
      'One redo clears the same cells');
    Check(Grid.UndoEdit, 'Restore data for the shortcut');
    Grid.CutByShortcut;
    Check((Grid.Cells[0, 0] = '') and (Grid.Cells[3, 0] = ''),
      'Cut shortcut clears the selected values without headers');
    Grid.Cells[2, 0] := 'visible';
    Grid.Cells[2, 1] := 'filtered';
    Check(Grid.SetTextFilter(2, mtfEquals, 'visible'), 'Apply source filter');
    Range := CellRange(0, 0);
    Range.BottomRow := 1;
    Grid.Selection := Range;
    Grid.Cells[0, 0] := 'visible source';
    Check(Grid.CutSelection(Error) and (Grid.Cells[0, 0] = '') and
      (Grid.Cells[0, 1] = 'outside selection'), 'Cut excludes filtered rows');
    Check(Observer.Copied = 0, 'Cut bypasses the copy transformation');
    WriteLn('PASS: cut TSV, protection, callback veto and mutation, spans, disjoint ranges and undo');
  finally
    Clipboard.AsText := PreviousClipboard;
    Grid.Free;
    CellObject.Free;
    Observer.Free;
  end;
end.
