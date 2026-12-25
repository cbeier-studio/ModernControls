program ModernGridCustomDrawTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Classes, SysUtils, Controls, StdCtrls, Graphics, LCLType, ImgList, Types, ModernEdit,
  ModernGrid;

type
  {$IFDEF MODERNGRID_HEADLESS_PAINT}
  TDrawTestForm = class(TForm)
    procedure AfterConstruction; override;
    procedure SetFocus; override;
  end;
  {$ELSE}
  TDrawTestForm = TForm;
  {$ENDIF}

  TDrawGrid = class(TModernGrid)
  public
    procedure Render(Target: TBitmap);
    procedure Hover(AColumn, ARow: Integer);
    procedure ClickAt(X, Y: Integer);
  end;

  TDrawObserver = class
    PrepareCount, DrawCount: Integer;
    OverlayCalls, CenterOverlayCalls: Integer;
    OverlayBounds: TRect;
    MutateHeader: Boolean;
    SawSelected, SawMerged: Boolean;
    HandleColumnOne, DrawDefault, MutateBeforeDefault: Boolean;
    DefaultAccepted, RepeatAccepted, ReentryBlocked, MutationBlocked: Boolean;
    CheckboxCalls, DefaultDrawCalls: Integer;
    procedure HeaderOverlay(Sender: TObject; ACanvas: TCanvas; AColumn: Integer; const ABounds: TRect);
    procedure CheckboxState(Sender: TObject; AColumn, ARow: Integer;
      const AValue: string; var AState: TCheckBoxState);
    procedure Prepare(Sender: TObject; ACanvas: TCanvas;
      AColumn, ARow: Integer; const ARect: TRect;
      const AState: TModernGridDrawStates);
    procedure Draw(Sender: TObject; ACanvas: TCanvas;
      AColumn, ARow: Integer; const ARect: TRect;
      const AState: TModernGridDrawStates; var AHandled: Boolean);
    procedure HeaderHint(Sender: TObject; AColumn: Integer;
      var AHint: string);
  end;

{$IFDEF MODERNGRID_HEADLESS_PAINT}
procedure TDrawTestForm.AfterConstruction;
begin
  { The bitmap paint does not need a native form window. }
end;

procedure TDrawTestForm.SetFocus;
begin
  { Keep synthetic editor interactions separate from native window focus. }
end;
{$ENDIF}

procedure TDrawGrid.Render(Target: TBitmap);
begin
  Target.SetSize(Width, Height);
  {$IFNDEF MODERNGRID_HEADLESS_PAINT}
  HandleNeeded;
  {$ENDIF}
  Canvas.Handle := Target.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TDrawGrid.Hover(AColumn, ARow: Integer);
var Bounds: TRect;
begin
  Bounds := CellRect(AColumn, ARow);
  MouseMove([], (Bounds.Left + Bounds.Right) div 2,
    (Bounds.Top + Bounds.Bottom) div 2);
end;

procedure TDrawGrid.ClickAt(X, Y: Integer);
begin
  MouseDown(mbLeft, [], X, Y);
  MouseUp(mbLeft, [], X, Y);
end;

procedure TDrawObserver.Prepare(Sender: TObject; ACanvas: TCanvas;
  AColumn, ARow: Integer; const ARect: TRect;
  const AState: TModernGridDrawStates);
begin
  Inc(PrepareCount);
  SawSelected := SawSelected or (mgdsSelected in AState);
  SawMerged := SawMerged or (mgdsMerged in AState);
  ACanvas.Font.Color := clBlue;
end;

procedure TDrawObserver.Draw(Sender: TObject; ACanvas: TCanvas;
  AColumn, ARow: Integer; const ARect: TRect;
  const AState: TModernGridDrawStates; var AHandled: Boolean);
begin
  Inc(DrawCount);
  if (AColumn = 1) and (ARow = 0) and DrawDefault then
  begin
    if MutateBeforeDefault then
    begin
      TModernGrid(Sender).Cells[1, 0] := 'false';
      MutationBlocked := not TModernGrid(Sender).TryDrawDefaultCellContent;
      Exit;
    end;
    Inc(DefaultDrawCalls);
    DefaultAccepted := TModernGrid(Sender).TryDrawDefaultCellContent;
    RepeatAccepted := TModernGrid(Sender).TryDrawDefaultCellContent;
    ACanvas.Brush.Style := bsSolid;
    ACanvas.Brush.Color := clLime;
    ACanvas.FillRect(Rect(ARect.Left + 2, ARect.Top + 2, ARect.Right - 2, ARect.Bottom - 2));
    Exit;
  end;
  if HandleColumnOne and (AColumn = 1) then
  begin
    ACanvas.Brush.Color := clLime;
    ACanvas.FillRect(ARect);
    AHandled := True;
  end;
end;

procedure TDrawObserver.CheckboxState(Sender: TObject; AColumn, ARow: Integer;
  const AValue: string; var AState: TCheckBoxState);
begin
  if (AColumn = 1) and (ARow = 0) then
  begin
    Inc(CheckboxCalls);
    ReentryBlocked := not TModernGrid(Sender).TryDrawDefaultCellContent;
  end;
end;

procedure TDrawObserver.HeaderOverlay(Sender: TObject; ACanvas: TCanvas;
  AColumn: Integer; const ABounds: TRect);
begin
  Inc(OverlayCalls);
  if AColumn <> 1 then
    Exit;
  Inc(CenterOverlayCalls);
  OverlayBounds := ABounds;
  ACanvas.Brush.Color := clLime;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.FillRect(Rect(0, 0, 500, 500));
  ACanvas.Pen.Color := clRed;
  ACanvas.Pen.Width := 8;
  ACanvas.Font.Color := clRed;
  ACanvas.Font.Size := 28;
  ACanvas.Brush.Style := bsClear;
  if MutateHeader then
    TModernGrid(Sender).Columns[AColumn].Width := TModernGrid(Sender).Columns[AColumn].Width + 5;
end;

procedure TDrawObserver.HeaderHint(Sender: TObject; AColumn: Integer;
  var AHint: string);
begin
  AHint := 'Header ' + IntToStr(AColumn) + ': ' + AHint;
end;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  if not ACondition then raise Exception.Create(AMessage);
end;

procedure TestHeaderOverlay(AForm: TForm);
var
  Grid: TDrawGrid;
  Observer: TDrawObserver;
  Baseline, Overlay, Icon: TBitmap;
  Images: TImageList;
  Keys: array[0..1] of TModernGridSortKey;
  Bounds, FullCell: TRect;
  C, X, Y, ImageLeft: Integer;
  SawImage, SawSortInk: Boolean;
begin
  Grid := TDrawGrid.Create(AForm);
  Observer := TDrawObserver.Create;
  Baseline := TBitmap.Create;
  Overlay := TBitmap.Create;
  Icon := TBitmap.Create;
  Images := TImageList.Create(nil);
  try
    Grid.Parent := AForm;
    Grid.SetBounds(0, 0, 210, 140);
    Grid.ScrollOptions.Bars := ssNone;
    Grid.ColCount := 4;
    Grid.RowCount := 2;
    Grid.Columns[0].Width := 52;
    Grid.Columns[0].FreezeSide := mfsLeft;
    Grid.Columns[1].Width := 170;
    Grid.Columns[1].Title := 'Center title';
    Grid.Columns[2].Visible := False;
    Grid.Columns[3].Width := 60;
    Grid.Columns[3].FreezeSide := mfsRight;
    Grid.Columns[3].Title := 'Right';
    Grid.Appearance.Header.BackgroundColor := clWhite;
    Grid.Appearance.Header.Font.Color := clBlack;
    Grid.FilterRowOptions.Visible := True;
    Grid.Cells[1, 0] := 'keep';
    Grid.Cells[1, 1] := 'hide';
    Check(Grid.SetTextFilter(1, mtfEquals, 'keep'), 'Filter setup');
    Keys[0].Column := 1;
    Keys[0].Direction := msdAscending;
    Keys[1].Column := 3;
    Keys[1].Direction := msdDescending;
    Check(Grid.SortBy(Keys), 'Multicolumn sort setup');
    Images.Width := 10;
    Images.Height := 10;
    Icon.SetSize(10, 10);
    Icon.Canvas.Brush.Color := clFuchsia;
    Icon.Canvas.FillRect(Rect(0, 0, 10, 10));
    Grid.HeaderOptions.Images := Images;
    Grid.Columns[1].HeaderImageIndex := Images.Add(Icon, nil);
    Grid.HorizontalScrollPosition := High(Integer);
    Grid.Render(Baseline);
    Grid.OnDrawHeaderOverlay := @Observer.HeaderOverlay;
    Grid.Render(Overlay);
    Check((Observer.OverlayCalls = 3) and (Observer.CenterOverlayCalls = 1),
      Format('Only the final pass emits one event per visible header (%d, %d)',
        [Observer.OverlayCalls, Observer.CenterOverlayCalls]));
    Bounds := Observer.OverlayBounds;
    FullCell := Grid.CellRect(1, 0);
    ImageLeft := FullCell.Right - Grid.Appearance.CellPadding.Right - Images.Width;
    Check((Bounds.Left > FullCell.Left) and (Bounds.Right < ImageLeft) and
      (Bounds.Top = 0) and (Bounds.Bottom = Grid.HeaderOptions.Height - 1),
      'The overlay is clipped by the frozen zone and leaves room for image, sort and divider');
    SawImage := False;
    SawSortInk := False;
    for Y := 0 to Grid.CellRect(1, 0).Top - 1 do
      for X := 0 to Grid.ClientWidth - 1 do
      begin
        C := ColorToRGB(Baseline.Canvas.Pixels[X, Y]);
        if (Y < Grid.HeaderOptions.Height - 1) and (X >= ImageLeft) and (X < ImageLeft + Images.Width) then
          SawImage := SawImage or (C = ColorToRGB(clFuchsia));
        if (Y < Grid.HeaderOptions.Height - 1) and (X > Bounds.Right) and (X < ImageLeft) then
          SawSortInk := SawSortInk or (C <> ColorToRGB(clWhite));
        if not Types.PtInRect(Bounds, Point(X, Y)) then
          Check(ColorToRGB(Overlay.Canvas.Pixels[X, Y]) = C,
            Format('Overlay changed reserved pixel (%d, %d)', [X, Y]));
      end;
    Check(SawImage and SawSortInk, 'Baseline contains both the header image and sort ink');
    Check(ColorToRGB(Overlay.Canvas.Pixels[Bounds.Left, Bounds.Bottom - 1]) = ColorToRGB(clLime),
      'The overlay is painted inside its clip');
    Observer.MutateHeader := True;
    Observer.OverlayCalls := 0;
    Grid.Render(Overlay);
    Check(Observer.OverlayCalls = 2, 'Changing column geometry aborts the stale header pass');
  finally
    Grid.Free;
    Images.Free;
    Icon.Free;
    Overlay.Free;
    Baseline.Free;
    Observer.Free;
  end;
end;

procedure TestFilterOverlay(AForm: TForm);
var
  Grid: TDrawGrid;
  Observer: TDrawObserver;
  Baseline, Overlay: TBitmap;
  Bounds, DataBounds, FullCell: TRect;
  X, Y, I: Integer;
  Editor: TModernEdit;
  SawClearInk: Boolean;
begin
  Grid := TDrawGrid.Create(AForm);
  Observer := TDrawObserver.Create;
  Baseline := TBitmap.Create;
  Overlay := TBitmap.Create;
  try
    Grid.Parent := AForm;
    Grid.SetBounds(0, 0, 240, 140);
    Grid.ScrollOptions.Bars := ssNone;
    Grid.ColCount := 4;
    Grid.RowCount := 2;
    Grid.Columns[0].Width := 48;
    Grid.Columns[0].FreezeSide := mfsLeft;
    Grid.Columns[0].Filterable := False;
    Grid.Columns[1].Width := 180;
    Grid.Columns[2].Visible := False;
    Grid.Columns[3].Width := 48;
    Grid.Columns[3].FreezeSide := mfsRight;
    Grid.FilterRowOptions.Visible := True;
    Grid.Appearance.FilterRowBottomBorder.Width := 3;
    Grid.Cells[1, 0] := 'keep';
    Grid.Cells[1, 1] := 'hide';
    Check(Grid.SetTextFilter(1, mtfEquals, 'keep'), 'Filter setup');
    Grid.HorizontalScrollPosition := High(Integer);
    Grid.Render(Baseline);
    Grid.OnDrawFilterOverlay := @Observer.HeaderOverlay;
    Grid.Render(Overlay);
    Check((Observer.OverlayCalls = 2) and (Observer.CenterOverlayCalls = 1),
      'Only visible filterable columns receive a filter overlay');
    Bounds := Observer.OverlayBounds;
    DataBounds := Grid.GetDataViewportRect;
    FullCell := Grid.CellRect(1, 0);
    Check((Bounds.Left > FullCell.Left) and (Bounds.Right < FullCell.Right - 5) and
      (Bounds.Top = Grid.HeaderOptions.Height) and (Bounds.Bottom = DataBounds.Top - 3),
      'The overlay reserves the clear button, the frozen zone and the lower divider');
    SawClearInk := False;
    for Y := 0 to DataBounds.Top - 1 do
      for X := 0 to Grid.ClientWidth - 1 do
      begin
        if (Y >= Bounds.Top) and (Y < Bounds.Bottom) and (X >= Bounds.Right) and
          (X < FullCell.Right - 1) then
          SawClearInk := SawClearInk or (ColorToRGB(Baseline.Canvas.Pixels[X, Y]) <>
            ColorToRGB(Baseline.Canvas.Pixels[Bounds.Right, Bounds.Top]));
        if not Types.PtInRect(Bounds, Point(X, Y)) then
          Check(ColorToRGB(Overlay.Canvas.Pixels[X, Y]) = ColorToRGB(Baseline.Canvas.Pixels[X, Y]),
            Format('Filter overlay changed reserved pixel (%d, %d)', [X, Y]));
      end;
    Check(SawClearInk, 'The baseline contains clear-button ink');
    Check(ColorToRGB(Overlay.Canvas.Pixels[Bounds.Left, Bounds.Bottom - 1]) = ColorToRGB(clLime),
      'The filter overlay is painted inside its clip');

    Y := (Bounds.Top + Bounds.Bottom) div 2;
    Grid.ClickAt((Bounds.Left + Bounds.Right) div 2, Y);
    Grid.HorizontalScrollPosition := High(Integer);
    Editor := nil;
    for I := 0 to Grid.ComponentCount - 1 do
      if (Grid.Components[I] is TModernEdit) and TModernEdit(Grid.Components[I]).Visible then
        Editor := TModernEdit(Grid.Components[I]);
    Check((Editor <> nil) and (Editor.BoundsRect.Right <= Bounds.Right), 'The filter editor reserves the button');
    Observer.OverlayCalls := 0;
    Observer.CenterOverlayCalls := 0;
    Grid.Render(Overlay);
    Check((Observer.OverlayCalls = 1) and (Observer.CenterOverlayCalls = 0) and Editor.Visible,
      'Only the column with the visible filter editor suppresses the overlay');
    Grid.ClickAt(Bounds.Right + 2, Y);
    Check((Grid.VisibleRowCount = 2) and not Editor.Visible, 'Clicking the reserved button clears and closes the filter');
    Grid.Render(Overlay);
    Check(Observer.CenterOverlayCalls = 1, 'Closing the filter editor resumes the overlay');
    Grid.FilterRowOptions.Visible := False;
    Observer.OverlayCalls := 0;
    Grid.Render(Overlay);
    Check(Observer.OverlayCalls = 0, 'A hidden filter row emits no overlay');
  finally
    Grid.Free;
    Overlay.Free;
    Baseline.Free;
    Observer.Free;
  end;
end;

procedure TestFooterOverlay(AForm: TForm);
var
  Grid: TDrawGrid;
  Observer: TDrawObserver;
  Baseline, Overlay: TBitmap;
  Bounds, FullCell: TRect;
  X, Y, FooterTop: Integer;
  BaselinePixel, OverlayPixel: TColor;
  SawFill, SawSummary, SawDivider: Boolean;
begin
  Grid := TDrawGrid.Create(AForm);
  Observer := TDrawObserver.Create;
  Baseline := TBitmap.Create;
  Overlay := TBitmap.Create;
  try
    Grid.Parent := AForm;
    Grid.SetBounds(0, 0, 240, 140);
    Grid.ScrollOptions.Bars := ssNone;
    Grid.ColCount := 4;
    Grid.RowCount := 2;
    Grid.Columns[0].Width := 48;
    Grid.Columns[0].FreezeSide := mfsLeft;
    Grid.Columns[1].Width := 180;
    Grid.Columns[1].Alignment := mgaRight;
    Grid.Columns[1].SummaryKind := mskCountRows;
    Grid.Columns[1].SummaryCaption := 'Rows: ';
    Grid.Columns[2].Visible := False;
    Grid.Columns[3].Width := 48;
    Grid.Columns[3].FreezeSide := mfsRight;
    Grid.Appearance.Footer.BackgroundColor := clWhite;
    Grid.Appearance.Footer.Font.Color := clBlack;
    Grid.Appearance.FooterTopBorder.Color := clBlue;
    Grid.Appearance.FooterTopBorder.Width := 3;
    Grid.FooterOptions.Height := 25;
    Grid.FooterOptions.Visible := True;
    Grid.HorizontalScrollPosition := High(Integer);
    Check(Grid.GetSummaryText(1) = 'Rows: 2', 'Footer summary setup');
    Grid.Render(Baseline);
    Grid.OnDrawFooterOverlay := @Observer.HeaderOverlay;
    Grid.Render(Overlay);
    Check((Observer.OverlayCalls = 3) and (Observer.CenterOverlayCalls = 1),
      'Only visible columns receive footer overlays, including those without summaries');
    Bounds := Observer.OverlayBounds;
    FooterTop := Grid.GetDataViewportRect.Bottom;
    FullCell := Grid.CellRect(1, 0);
    Check((Bounds.Left > FullCell.Left) and (Bounds.Right = FullCell.Right - 1) and
      (Bounds.Top = FooterTop + 3), 'Footer overlay respects frozen columns and reserves both divisors');
    SawFill := False;
    SawSummary := False;
    SawDivider := False;
    for Y := FooterTop to Grid.ClientHeight - 1 do
      for X := 0 to Grid.ClientWidth - 1 do
      begin
        BaselinePixel := ColorToRGB(Baseline.Canvas.Pixels[X, Y]);
        OverlayPixel := ColorToRGB(Overlay.Canvas.Pixels[X, Y]);
        if Types.PtInRect(Bounds, Point(X, Y)) then
        begin
          SawFill := SawFill or (OverlayPixel = ColorToRGB(clLime));
          if BaselinePixel <> ColorToRGB(clWhite) then
            SawSummary := SawSummary or (OverlayPixel <> ColorToRGB(clLime));
        end
        else
        begin
          Check(OverlayPixel = BaselinePixel, Format('Footer overlay changed reserved pixel (%d, %d)', [X, Y]));
          if (Y < Bounds.Top) and (X >= Bounds.Left) and (X < Bounds.Right) then
            SawDivider := SawDivider or (BaselinePixel = ColorToRGB(clBlue));
        end;
      end;
    Check(SawFill and SawSummary and SawDivider, 'Footer overlay remains beneath summary ink and below the divider');
    Observer.MutateHeader := True;
    Observer.OverlayCalls := 0;
    Grid.Render(Overlay);
    Check(Observer.OverlayCalls = 2, 'Changing column width aborts the stale footer pass');
    Grid.FooterOptions.Visible := False;
    Observer.OverlayCalls := 0;
    Grid.Render(Overlay);
    Check(Observer.OverlayCalls = 0, 'A hidden footer emits no overlay');
  finally
    Grid.Free;
    Overlay.Free;
    Baseline.Free;
    Observer.Free;
  end;
end;

var
  Form: TForm;
  Grid: TDrawGrid;
  Observer: TDrawObserver;
  Bitmap: TBitmap;
  Header: TRect;
  PreviousDrawCalls: Integer;
  Selection: TModernGridSelection;
begin
  Application.Initialize;
  try
    Form := TDrawTestForm.CreateNew(nil);
    Grid := TDrawGrid.Create(Form);
    Observer := TDrawObserver.Create;
    Bitmap := TBitmap.Create;
    try
    Grid.Parent := Form;
    {$IFNDEF MODERNGRID_HEADLESS_PAINT}
    Form.Show;
    {$ENDIF}
    Form.ClientWidth := 400;
    Form.ClientHeight := 240;
    Grid.SetBounds(0, 0, 360, 200);
    Grid.ScrollOptions.Bars := ssNone;
    {$IFNDEF MODERNGRID_HEADLESS_PAINT}
    Application.ProcessMessages;
    {$ENDIF}
    Grid.Columns.Add.Title := 'First column';
    Grid.Columns.Add.Title := 'Second column';
    Grid.Rows.Add;
    Grid.Rows.Add;
    Grid.Cell[0, 0].Value := 'anchor';
    Grid.Cell[1, 0].Value := 'custom';
    Grid.Cell[0, 1].Value := 'covered';
    Grid.Cell[0, 0].RowSpan := 2;
    Selection.LeftColumn := 0;
    Selection.RightColumn := 0;
    Selection.TopRow := 0;
    Selection.BottomRow := 0;
    Grid.Selection := Selection;
    Grid.OnPrepareCanvas := @Observer.Prepare;
    Grid.OnDrawCell := @Observer.Draw;
    Grid.OnGetHeaderHint := @Observer.HeaderHint;
    Grid.ShowHint := True;
    Observer.HandleColumnOne := True;
    Header := Grid.CellRect(0, 0);
    Check((Header.Right > Header.Left) and
      (Header.Bottom > Header.Top), 'Cell has a visible paint rectangle');

    Grid.Render(Bitmap);
    Check((Observer.PrepareCount > 0) and (Observer.DrawCount > 0),
      Format('Prepare and draw callbacks receive visible cells; prepare=%d draw=%d rows=%d width=%d',
        [Observer.PrepareCount, Observer.DrawCount, Grid.VisibleRowCount,
         Grid.Width]));
    Check((Observer.SawSelected) and (Observer.SawMerged),
      'Draw state reports selection and merge');
    Grid.MouseMove([], (Header.Left + Header.Right) div 2,
      Grid.HeaderOptions.Height div 2);
    Check(Grid.Hint = 'Header 0: First column',
      'Header hover publishes the transformed header hint: ' + Grid.Hint);
    Check(Grid.GetHeaderHint(1) = 'Header 1: Second column',
      'Header hint query uses the callback');
    Grid.Hover(1, 0);
    Check(Observer.DrawCount > 0,
      'Cell hover remains compatible with custom drawing');
    Check(not Grid.TryDrawDefaultCellContent, 'Default drawing is available only in OnDrawCell');
    Grid.Columns[1].DataType := mcdBoolean;
    Grid.Cells[1, 0] := 'true';
    Grid.OnGetCheckboxState := @Observer.CheckboxState;
    Observer.DrawDefault := True;
    Observer.HandleColumnOne := False;
    Observer.CheckboxCalls := 0;
    Grid.Render(Bitmap);
    Check(Observer.DefaultAccepted and Observer.RepeatAccepted and Observer.ReentryBlocked and
      (Observer.DefaultDrawCalls > 0) and (Observer.CheckboxCalls = Observer.DefaultDrawCalls), 'The explicit default content draws once and blocks recursion');
    Header := Grid.CellRect(1, 0);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[(Header.Left + Header.Right) div 2,
      (Header.Top + Header.Bottom) div 2]) = ColorToRGB(clLime),
      'The custom overlay remains on top of the checkbox when Handled is false');

    Observer.MutateBeforeDefault := True;
    Observer.CheckboxCalls := 0;
    Grid.Render(Bitmap);
    Check(Observer.MutationBlocked and (Observer.CheckboxCalls = 0) and
      not Grid.TryDrawDefaultCellContent, 'Mutation invalidates and clears the active context');
    Observer.MutateBeforeDefault := False;
    PreviousDrawCalls := Observer.DefaultDrawCalls;
    Grid.Render(Bitmap);
    Check((Observer.CheckboxCalls > 0) and
      (Observer.CheckboxCalls = Observer.DefaultDrawCalls - PreviousDrawCalls),
      'A fresh paint has a valid default content context');
    TestHeaderOverlay(Form);
    TestFilterOverlay(Form);
    TestFooterOverlay(Form);
    WriteLn('PASS: clipped header, filter and footer overlays, active editor, hints and default cell content');
    finally
      Bitmap.Free;
      Observer.Free;
      Grid.Free;
      Form.Free;
    end;
  except
    on E: Exception do
    begin
      WriteLn('FAIL: ' + E.ClassName + ': ' + E.Message);
      Halt(1);
    end;
  end;
end.
