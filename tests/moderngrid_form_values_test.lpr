program ModernGridFormValuesTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, ModernGrid, ModernScrollBar;

const
  Multiline = 'Sabiá — 東京 😀'#13#10'Keep "quotes" and '#9'tab';
  ManualForm = 'object Grid: TModernGrid'#10 +
    '  CellValues = (0 1 ''from early property'')'#10 +
    '  PersistenceOptions.StoreCellValues = True'#10 +
    '  Columns = <item Name = ''First'' end item Name = ''Second'' end>'#10 +
    '  Rows = <item end>'#10'end';
  BadForm = 'object Grid: TModernGrid'#10 +
    '  Columns = <item Name = ''First'' end>'#10 +
    '  Rows = <item end>'#10 +
    '  CellValues = (0 0 ''first'' 1 0 ''bad row'')'#10'end';

procedure Check(Condition: Boolean; const Failure: string);
begin
  if not Condition then
    raise Exception.Create(Failure);
end;

procedure LoadForm(Grid: TModernGrid; const FormText: string);
var
  Binary: TMemoryStream;
  Text: TStringStream;
begin
  Text := TStringStream.Create(FormText);
  Binary := TMemoryStream.Create;
  try
    ObjectTextToBinary(Text, Binary);
    Binary.Position := 0;
    Binary.ReadComponent(Grid);
  finally
    Binary.Free;
    Text.Free;
  end;
end;

function SaveForm(Grid: TModernGrid; Ancestor: TModernGrid = nil): string;
var
  Binary: TMemoryStream;
  Text: TStringStream;
  Writer: TWriter;
begin
  Binary := TMemoryStream.Create;
  Text := TStringStream.Create('');
  try
    if Ancestor = nil then
      Binary.WriteComponent(Grid)
    else
    begin
      Writer := TWriter.Create(Binary, 4096);
      try
        Writer.WriteDescendent(Grid, Ancestor);
      finally
        Writer.Free;
      end;
    end;
    Binary.Position := 0;
    ObjectBinaryToText(Binary, Text);
    Result := Text.DataString;
  finally
    Text.Free;
    Binary.Free;
  end;
end;

var
  Grid, Target, Derived: TModernGrid;
  RuntimeObject: TObject;
  FormText: string;
begin
  RegisterClass(TModernScrollBar);
  Grid := TModernGrid.Create(nil);
  Target := TModernGrid.Create(nil);
  Derived := TModernGrid.Create(nil);
  RuntimeObject := TObject.Create;
  try
    Grid.Name := 'Grid';
    Grid.ColCount := 12;
    Grid.RowCount := 4;
    Grid.Columns[2].DataType := mcdNumber;
    Grid.Columns[2].AllowEmpty := False;
    Grid.Rows[1].Height := 36;
    Grid.Cells[2, 1] := 'legacy invalid';
    Grid.Cells[11, 3] := Multiline;
    Grid.Objects[11, 3] := RuntimeObject;

    FormText := SaveForm(Grid);
    Check((Pos('CellValues', FormText) = 0) and (Pos('StoreCellValues', FormText) = 0),
      'Legacy forms omit cell data by default');
    LoadForm(Target, FormText);
    Check((Target.RowCount = 4) and (Target.ColCount = 12) and
      (Target.Rows[1].Height = 36) and (Target.Cells[11, 3] = ''),
      'Existing forms still restore schema and row metadata');

    Grid.PersistenceOptions.StoreCellValues := True;
    FormText := SaveForm(Grid);
    Check(Pos('CellValues', FormText) > 0, 'Opt-in writes a cell payload');
    LoadForm(Target, FormText);
    Check(Target.PersistenceOptions.StoreCellValues and not Target.Modified and
      (Target.Cells[11, 3] = Multiline) and (Target.Cells[2, 1] = 'legacy invalid') and
      (Target.Cells[7, 3] = '') and (Target.Objects[11, 3] = nil),
      'Sparse values round-trip with Unicode, raw legacy data and no object references');

    LoadForm(Derived, FormText);
    Derived.Cells[11, 3] := '';
    Derived.Cells[2, 1] := '';
    FormText := SaveForm(Derived, Grid);
    Check(Pos('CellValues = (  )', FormText) > 0, 'A descendant writes an empty value override');
    LoadForm(Target, 'inherited Grid: TModernGrid'#10'  CellValues = ()'#10'end');
    Check((Target.Cells[11, 3] = '') and (Target.Cells[2, 1] = ''),
      'The empty descendant payload clears inherited values');

    LoadForm(Target, ManualForm);
    Check(Target.Cells[1, 0] = 'from early property', 'Read payload before rows and columns');
    try
      LoadForm(Target, BadForm);
      raise Exception.Create('Out-of-bounds payload unexpectedly loaded');
    except
      on E: EReadError do
        Check(Target.Cells[0, 0] = '', 'Invalid payload does not apply earlier entries');
    end;
    WriteLn('PASS: opt-in sparse form values, Unicode, inheritance, validation and compatibility');
  finally
    Derived.Free;
    Target.Free;
    Grid.Free;
    RuntimeObject.Free;
  end;
end.
