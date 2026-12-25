program ModernGridCellRectTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Controls, StdCtrls, Classes, SysUtils, Math, ModernGrid,
  ModernScrollBar;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

procedure CheckRect(const AActual, AExpected: TRect; const AMessage: string);
begin
  if (AActual.Left <> AExpected.Left) or (AActual.Top <> AExpected.Top) or
    (AActual.Right <> AExpected.Right) or (AActual.Bottom <> AExpected.Bottom) then
    raise Exception.CreateFmt('%s: got (%d,%d)-(%d,%d), expected (%d,%d)-(%d,%d)',
      [AMessage, AActual.Left, AActual.Top, AActual.Right, AActual.Bottom,
       AExpected.Left, AExpected.Top, AExpected.Right, AExpected.Bottom]);
end;

procedure CheckEmptyRect(const ARect: TRect; const AMessage: string);
begin
  Check((ARect.Left = ARect.Right) and (ARect.Top = ARect.Bottom), AMessage);
end;

var
  Grid: TModernGrid;
  HBar, VBar: TModernScrollBar;
  ColumnA, ColumnB, ColumnC: TModernColumn;
  FullRect, ClippedRect: TRect;
  I, ViewRight, CenterRight: Integer;
begin
  Grid := TModernGrid.Create(nil);
  try
    Grid.Options := [mgoIndicator];
    Grid.ScrollOptions.Bars := ssBoth;
    Grid.HeaderOptions.Height := 20;
    Grid.FilterRowOptions.Visible := True;
    Grid.FilterRowOptions.Height := 10;
    Grid.FooterOptions.Visible := True;
    Grid.FooterOptions.Height := 15;
    Grid.SetBounds(0, 0, 180, 125);
    ColumnA := Grid.Columns.Add;
    ColumnA.Width := 80;
    ColumnB := Grid.Columns.Add;
    ColumnB.Width := 120;
    ColumnC := Grid.Columns.Add;
    ColumnC.Width := 80;
    Grid.Rows.Add.Height := 40;
    Grid.Rows.Add.Height := 60;
    Grid.Rows.Add.Height := 40;
    for I := 0 to Grid.RowCount - 1 do
    begin
      Grid.Cell[0, I].Value := 'A' + IntToStr(I);
      Grid.Cell[1, I].Value := 'B' + IntToStr(I);
      Grid.Cell[2, I].Value := 'C' + IntToStr(I);
    end;

    HBar := nil;
    VBar := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if Grid.Components[I] is TModernScrollBar then
        if TModernScrollBar(Grid.Components[I]).Kind = sbHorizontal then
          HBar := TModernScrollBar(Grid.Components[I])
        else
          VBar := TModernScrollBar(Grid.Components[I]);
    Check((HBar <> nil) and (VBar <> nil), 'Grid creates both scrollbars');
    ViewRight := Grid.ClientWidth - VBar.Width;

    FullRect := Grid.CellRect(1, 1);
    CheckRect(FullRect, Rect(104, 70, 224, 130),
      'Full cell rectangle includes indicator, header, filter row and row height');
    ClippedRect := Grid.CellRect(1, 1, True);
    CheckRect(ClippedRect,
      Rect(104, 70, Min(Grid.ClientWidth - VBar.Width, FullRect.Right),
        Min(Grid.ClientHeight - HBar.Height - Grid.FooterOptions.Height, FullRect.Bottom)),
      'Clipped cell rectangle stops at data viewport and scrollbars');

    HBar.Position := 30;
    VBar.Position := 50;
    FullRect := Grid.CellRect(1, 1);
    CheckRect(FullRect, Rect(74, 20, 194, 80),
      'Full cell rectangle follows both scroll axes');
    ClippedRect := Grid.CellRect(1, 1, True);
    CheckRect(ClippedRect,
      Rect(74, Grid.HeaderOptions.Height + Grid.FilterRowOptions.Height, ViewRight, 80),
      'Clipped rectangle intersects the scrolled cell with the data viewport');

    HBar.Position := 0;
    VBar.Position := 0;
    Grid.ClearFilters;
    Grid.Columns[0].FreezeSide := mfsLeft;
    Grid.Columns[0].Width := 45;
    Grid.Columns[1].FreezeSide := mfsNone;
    Grid.Columns[1].Width := 100;
    Grid.Columns[2].FreezeSide := mfsRight;
    Grid.Columns[2].Width := 50;
    ViewRight := Grid.ClientWidth - VBar.Width;
    CenterRight := ViewRight - Grid.Columns[2].Width;
    CheckRect(Grid.CellRect(0, 0), Rect(24, 30, 69, 70),
      'Left frozen column keeps its full rectangle after the indicator');
    CheckRect(Grid.CellRect(1, 0), Rect(69, 30, 169, 70),
      'Center column full rectangle uses the frozen-left boundary');
    CheckRect(Grid.CellRect(1, 0, True), Rect(69, 30, CenterRight, 70),
      'Center column clipping stops at the frozen-right boundary');
    CheckRect(Grid.CellRect(2, 0), Rect(CenterRight, 30, ViewRight, 70),
      'Right frozen column stays anchored to the viewport');
    HBar.Position := 20;
    CheckRect(Grid.CellRect(1, 0), Rect(49, 30, 149, 70),
      'Horizontal scroll moves only the center column geometry');
    CheckRect(Grid.CellRect(1, 0, True), Rect(69, 30, CenterRight, 70),
      'Center clipping remains bounded by frozen zones while scrolling');
    CheckRect(Grid.CellRect(0, 0), Rect(24, 30, 69, 70),
      'Left frozen column does not move with center scrolling');
    CheckRect(Grid.CellRect(2, 0), Rect(CenterRight, 30, ViewRight, 70),
      'Right frozen column does not move with center scrolling');

    Grid.Columns[1].Visible := False;
    CheckEmptyRect(Grid.CellRect(1, 0), 'Hidden columns have no visual rectangle');
    Grid.Columns[1].Visible := True;
    Check(Grid.SetTextFilter(0, mtfEquals, 'A0'), 'Filter setup');
    CheckEmptyRect(Grid.CellRect(0, 1),
      'Filtered-out rows have no visual rectangle');
    CheckRect(Grid.CellRect(0, 0), Rect(24, 30, 69, 70),
      'Visible filtered row still has its expected full rectangle');

    try
      Grid.CellRect(-1, 0);
      raise Exception.Create('Expected invalid column index failure');
    except
      on E: ERangeError do ;
    end;
    try
      Grid.CellRect(0, Grid.RowCount);
      raise Exception.Create('Expected invalid row index failure');
    except
      on E: ERangeError do ;
    end;
  finally
    Grid.Free;
  end;
  WriteLn('PASS: full and clipped cell rectangles, scrolling, frozen/hidden columns and filtered rows');
end.
