program ModernGridFileTest;
{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, LazFileUtils, ModernGrid;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

function ReadText(const AFileName: string): string;
var Input: TStringList;
begin
  Input := TStringList.Create;
  try
    Input.LoadFromFile(AFileName);
    Result := Input.Text;
  finally
    Input.Free;
  end;
end;

var
  Grid: TModernGrid;
  UniqueID: TGUID;
  Folder, LayoutPath, StatePath, DataPath, OldContent, ErrorText: string;
  Files: TSearchRec;
  Failed: Boolean;
begin
  Check(CreateGUID(UniqueID) = 0, 'create test folder ID');
  Folder := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'ModernGrid arquivos ' + GUIDToString(UniqueID);
  Check(CreateDirUTF8(Folder), 'create test folder');
  LayoutPath := Folder + PathDelim + 'colunas ç.ini';
  StatePath := Folder + PathDelim + 'interação.xml';
  DataPath := Folder + PathDelim + 'linhas.json';
  Grid := TModernGrid.Create(nil);
  try
    Grid.Columns.Add.Name := 'Price';
    Grid.Rows.Add;
    Grid.Cell[0, 0].Value := 'saved';
    Grid.SaveColumnLayoutFile(LayoutPath, mgpfINI);
    OldContent := ReadText(LayoutPath);
    Check(Pos('[ModernGrid]', OldContent) > 0, 'new INI layout written');
    Grid.Columns[0].Width := 245;
    Grid.SaveColumnLayoutFile(LayoutPath, mgpfINI);
    Check((ReadText(LayoutPath) <> OldContent) and (Pos('width=245', ReadText(LayoutPath)) > 0),
      'existing layout replaced');
    OldContent := ReadText(LayoutPath);
    Grid.Columns[0].DisplayFormat := StringOfChar('x', 1024 * 1024 + 1);
    Failed := False;
    try
      Grid.SaveColumnLayoutFile(LayoutPath, mgpfINI);
    except
      on E: EStreamError do Failed := True;
    end;
    Check(Failed and (ReadText(LayoutPath) = OldContent), 'serialization failure preserves the previous file');
    Check(FindFirstUTF8(Folder + PathDelim + '.moderngrid-*.tmp', faAnyFile, Files) <> 0,
      'temporary file cleaned after failure');
    Grid.Columns[0].Width := 90;
    Check(Grid.LoadColumnLayoutFile(LayoutPath, ErrorText, mgpfINI) and
      (Grid.Columns[0].Width = 245), 'reload replaced INI file');
    Check(not Grid.LoadColumnLayoutFile(LayoutPath, ErrorText, mgpfXML) and
      (Grid.Columns[0].Width = 245), 'wrong codec preserves layout');

    Check(Grid.SortBy(0, msdDescending), 'sort setup');
    Grid.SaveInteractionFile(StatePath, mgpfXML);
    Check(Grid.ClearSort, 'clear sort');
    Check(Grid.LoadInteractionFile(StatePath, ErrorText, mgpfXML) and
      (Grid.SortDirection = msdDescending), 'XML interaction from file');
    Grid.SaveDataFile(DataPath);
    Check(not Grid.LoadDataFile(DataPath, ErrorText, mgpfINI), 'INI data is rejected explicitly');
    Grid.Cell[0, 0].Value := 'live';
    Check(Grid.LoadDataFile(DataPath, ErrorText) and (Grid.Cell[0, 0].Value = 'saved'),
      'JSON data from file');
    Failed := False;
    try
      Grid.SaveDataFile(Folder);
    except
      on E: EStreamError do Failed := True;
    end;
    Check(Failed and DirectoryExistsUTF8(Folder), 'replacement failure preserves the target directory');
    WriteLn('PASS: direct persistence files, UTF-8 paths, safe replacement and failed saves');
  finally
    Grid.Free;
    DeleteFileUTF8(DataPath);
    DeleteFileUTF8(StatePath);
    DeleteFileUTF8(LayoutPath);
    RemoveDirUTF8(Folder);
  end;
end.
