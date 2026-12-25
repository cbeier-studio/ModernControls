program ModernEditGraphemeTest;
{$mode objfpc}{$H+}
uses Classes, SysUtils, StrUtils, LazUTF8, ModernEditUnicode;
const
  BreakMarker: string = #$C3#$B7;
  JoinMarker: string = #$C3#$97;
var
  Lines: TStringList;
  Line, Token, Text, Filename: string;
  Expected, Actual: TModernGraphemeBoundaries;
  I, J, N, Position, WordIndex, Cases: Integer;
begin
  Filename := 'tests/unicode/GraphemeBreakTest-17.0.0.txt';
  if ParamCount > 0 then Filename := ParamStr(1);
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(Filename); Cases := 0;
    for I := 0 to Lines.Count - 1 do
    begin
      Line := Trim(ExtractWord(1, Lines[I], ['#']));
      if (Line = '') or (Lines[I][1] = '#') then Continue;
      Text := ''; Expected := nil; Position := 0; WordIndex := 1;
      repeat
        Token := ExtractWord(WordIndex, Line, [' ', #9]); Inc(WordIndex);
        if Token = BreakMarker then
        begin
          N := Length(Expected); SetLength(Expected, N + 1);
          Expected[N] := Position;
        end
        else if (Token <> '') and (Token <> JoinMarker) then
        begin Text := Text + UnicodeToUTF8(StrToInt('$' + Token)); Inc(Position); end;
      until Token = '';
      Actual := ModernGraphemeBoundaries(Text);
      if Length(Actual) <> Length(Expected) then
        raise Exception.CreateFmt('Boundary count mismatch, source line %d', [I + 1]);
      for J := 0 to High(Expected) do
      begin
        if Actual[J] <> Expected[J] then
          raise Exception.CreateFmt('Boundary mismatch, source line %d', [I + 1]);
        if ModernBoundaryIndex(Actual, Actual[J], False) <> J then
          raise Exception.Create('Boundary lookup failed');
      end;
      Inc(Cases);
    end;
    if Cases = 0 then raise Exception.Create('No Unicode test cases read');
    Actual := ModernGraphemeBoundaries('');
    if (Length(Actual) <> 1) or (Actual[0] <> 0) then raise Exception.Create('Empty');
    WriteLn('PASS: Unicode 17 default extended grapheme conformance, ', Cases, ' cases');
  finally Lines.Free; end;
end.
