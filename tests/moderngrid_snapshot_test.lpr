program ModernGridSnapshotTest;
{$mode objfpc}{$H+}

uses Interfaces, Classes, SysUtils, Graphics, StdCtrls, Forms, ModernGrid, ModernScrollBar;

type
  TVeto = class
    procedure BeforeSort(Sender: TObject; AColumn: Integer;
      Direction: TModernSortDirection; var Allow: Boolean);
  end;

procedure TVeto.BeforeSort(Sender: TObject; AColumn: Integer;
  Direction: TModernSortDirection; var Allow: Boolean);
begin
  Allow := False;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

var
  Grid: TModernGrid;
  Veto: TVeto;
  View, Mixed, DefaultSave, Invalid: TStringStream;
  Component: TComponent;
  H, V: TModernScrollBar;
  ErrorText: string;
  Sel: TModernGridSelection;
  SelectedID, I: Integer;
begin
  Grid := TModernGrid.Create(nil);
  Veto := TVeto.Create;
  View := TStringStream.Create('');
  Mixed := TStringStream.Create('');
  DefaultSave := TStringStream.Create('');
  H := nil;
  V := nil;
  try
    Grid.SetBounds(0, 0, 150, 120);
    Grid.ScrollOptions.Bars := ssBoth;
    Grid.Columns.Add.Name := 'A';
    Grid.Columns.Add.Name := 'B';
    Grid.Columns.Add.Name := 'C';
    for I := 0 to 39 do
    begin
      Grid.Rows.Add;
      Grid.Cell[0, I].Value := 'value' + IntToStr(I);
    end;
    for Component in Grid do
      if Component is TModernScrollBar then
        if TModernScrollBar(Component).Kind = sbHorizontal then H := TModernScrollBar(Component)
        else V := TModernScrollBar(Component);
    Check(Assigned(H) and Assigned(V), 'locate scrollbars');
    Sel.LeftColumn := 1;
    Sel.RightColumn := 1;
    Sel.TopRow := 4;
    Sel.BottomRow := 4;
    Grid.Selection := Sel;
    SelectedID := Grid.Rows[4].ID;
    H.Position := 127;
    V.Position := 76;
    Grid.SaveSnapshot(View, [mpsSelection, mpsScroll], mgpfXML);
    Grid.MoveColumn(1, 0);
    Grid.Rows[0].Index := 39;
    H.Position := 0;
    V.Position := 0;
    Sel.LeftColumn := 2;
    Sel.RightColumn := 2;
    Sel.TopRow := 0;
    Sel.BottomRow := 0;
    Grid.Selection := Sel;
    View.Position := 0;
    Check(Grid.LoadSnapshot(View, ErrorText, [mpsSelection, mpsScroll], mgpfXML), ErrorText);
    Check((Grid.SelectedColumn = 0) and (Grid.Rows[Grid.SelectedRow].ID = SelectedID),
      'selection restored by column name and row ID');
    Check((H.Position = 7) and (V.Position = 52), 'both scroll axes follow their anchors');

    Grid.PersistenceOptions.SnapshotParts := [mpsAppearance];
    Grid.SaveSnapshot(DefaultSave);
    Check((Pos('"appearance"', DefaultSave.DataString) > 0) and
      (Pos('"columns"', DefaultSave.DataString) = 0) and
      (Pos('"data"', DefaultSave.DataString) = 0), 'property selects default snapshot contents');

    Grid.Appearance.Header.BackgroundColor := clYellow;
    Check(Grid.SortBy(1, msdDescending), 'sort setup');
    Grid.SaveSnapshot(Mixed, [mpsAppearance, mpsSorting, mpsData]);
    Grid.Appearance.Header.BackgroundColor := clAqua;
    Grid.Columns[0].Width := 170;
    Check(Grid.ClearSort, 'clear sort setup');
    Grid.Cell[1, 0].Value := 'live';
    Invalid := TStringStream.Create(StringReplace(Mixed.DataString, '"descending"', '"invalid"', []));
    try
      Check(not Grid.LoadSnapshot(Invalid, ErrorText, [mpsAppearance, mpsSorting, mpsData]) and
        (Grid.Appearance.Header.BackgroundColor = clAqua) and (Grid.Cell[1, 0].Value = 'live'),
        'invalid nested criteria preserve every requested scope');
    finally
      Invalid.Free;
    end;
    Grid.OnBeforeSort := @Veto.BeforeSort;
    Mixed.Position := 0;
    Check(not Grid.LoadSnapshot(Mixed, ErrorText, [mpsAppearance, mpsSorting, mpsData]) and
      (Grid.Appearance.Header.BackgroundColor = clAqua) and (Grid.Cell[1, 0].Value = 'live'),
      'veto preserves every requested scope');
    Grid.OnBeforeSort := nil;
    Mixed.Position := 0;
    Check(Grid.LoadSnapshot(Mixed, ErrorText, [mpsAppearance, mpsSorting, mpsData]), ErrorText);
    Check((Grid.Appearance.Header.BackgroundColor = clYellow) and (Grid.Columns[0].Width = 170) and
      (Grid.Cell[1, 0].Value = 'value1') and (Grid.SortColumn = 1),
      'selective snapshot restores only requested scopes');
    WriteLn('PASS: snapshot parts, selection and scroll identities, data opt-in, veto and XML');
  finally
    DefaultSave.Free;
    Mixed.Free;
    View.Free;
    Veto.Free;
    Grid.Free;
  end;
end.
