program ModernGridDefaultsTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, SysUtils, ModernGrid;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

var
  Grid: TModernGrid;
begin
  Grid := TModernGrid.Create(nil);
  try
    Check((Grid.Width = 200) and (Grid.Height = 100),
      'New grids start at 200 by 100');
    Check(mgoBorder in Grid.Options,
      'The outer border is enabled by default');
    Check(not (mgoAlternateRowColor in Grid.Options),
      'Alternate row coloring is disabled by default');
  finally
    Grid.Free;
  end;
  WriteLn('PASS: grid size and appearance defaults');
end.
