program ModernGridHeaderMenuTest;

{$mode objfpc}{$H+}

{ Run against a graphical widgetset. The LCL nogui menu backend lacks native menu support. }

uses Interfaces, SysUtils, Menus, ModernGrid;

type
  THeaderGrid = class(TModernGrid)
  public
    function MenuFor(AColumn: Integer): TPopupMenu;
  end;

function THeaderGrid.MenuFor(AColumn: Integer): TPopupMenu;
begin
  Result := PrepareHeaderMenu(AColumn);
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

function Command(AMenu: TPopupMenu; const ACaption: string): TMenuItem;
var
  I: Integer;
begin
  for I := 0 to AMenu.Items.Count - 1 do
    if AMenu.Items[I].Caption = ACaption then Exit(AMenu.Items[I]);
  raise Exception.Create('Missing command ' + ACaption);
end;

var
  Grid: THeaderGrid;
  Popup, Custom: TPopupMenu;
  Target: TModernColumn;
  Filter: string;
begin
  Grid := THeaderGrid.Create(nil);
  Custom := TPopupMenu.Create(nil);
  try
    Grid.Columns.Add.Title := 'First';
    Target := Grid.Columns.Add;
    Target.Title := 'Target';
    Grid.Rows.Add;
    Grid.Cell[1, 0].Value := 'match';
    Check(Grid.MenuFor(1) = nil, 'built-in menu must be opt-in');
    Grid.HeaderOptions.UseDefaultMenu := True;
    Popup := Grid.MenuFor(1);
    Check(Assigned(Popup), 'visible header must have a menu');
    Check(not Command(Popup, 'Clear sorting').Enabled, 'no sort to clear');
    Check(not Command(Popup, 'Edit column filter').Enabled, 'hidden filter row');
    Grid.FilterRowOptions.Visible := True;
    Target.Filterable := False;
    Popup := Grid.MenuFor(1);
    Check(not Command(Popup, 'Edit column filter').Enabled, 'column disallows filter');
    Target.Filterable := True;
    Check(Grid.SetTextFilter(1, mtfEquals, 'match'), 'filter setup');
    Popup := Grid.MenuFor(1);
    Check(Command(Popup, 'Edit column filter').Enabled, 'column allows filter');
    Check(Command(Popup, 'Clear column filter').Enabled, 'active filter can be cleared');
    Command(Popup, 'Clear column filter').Click;
    Check(Grid.GetTextFilter(1, Filter) = mtfNone, 'clear filter command');
    Command(Popup, 'Sort descending').Click;
    Popup := Grid.MenuFor(1);
    Check((Grid.SortColumn = 1) and Command(Popup, 'Sort descending').Checked,
      'sort command targets the header and shows active direction');
    Command(Popup, 'Clear sorting').Click;
    Check(Grid.SortCount = 0, 'clear sorting command');

    Grid.MoveColumn(1, 0);
    Command(Popup, 'Freeze right').Click;
    Check((Target.Index = 0) and (Target.FreezeSide = mfsRight),
      'menu command follows column identity after reordering');
    Popup := Grid.MenuFor(0);
    Check(not Command(Popup, 'Freeze right').Enabled, 'already frozen on the right');
    Command(Popup, 'Unfreeze column').Click;
    Check(Target.FreezeSide = mfsNone, 'unfreeze command');

    Grid.HeaderOptions.PopupMenu := Custom;
    Check(Grid.MenuFor(0) = Custom, 'custom header menu has precedence');
    Grid.HeaderOptions.PopupMenu := nil;
    Target.Visible := False;
    Check(Grid.MenuFor(0) = nil, 'hidden column has no menu');
    WriteLn('PASS: header commands, state, column identity and custom menu precedence');
  finally
    Grid.Free;
    Custom.Free;
  end;
end.
