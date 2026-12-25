program ModernGridEditorSettingsTest;
{$mode objfpc}{$H+}
uses Interfaces, Forms, LCLType, SysUtils, Classes, Graphics, Types, StdCtrls, Controls, ModernComboBox, ModernDateEdit, ModernEdit, ModernNumberBox, ModernTimeEdit, ModernMemo, ModernThemeManager, ModernGrid;
type
  TBoundsGrid = class(TModernGrid)
  public
    HideReentries, SummariesCreated, SummariesFreed: Integer;
    FailSummary, MutateSummary: Boolean;
    procedure CreateSummary(Sender: TObject; AColumn: Integer;
      var AAccumulator: TModernSummaryAccumulator);
    procedure ClickCell(X, Y: Integer);
    procedure DragHeader(AFromX, AToX: Integer);
    function InnerRect(const R: TRect): TRect;
    procedure RelayoutOnHide(Sender: TObject);
    function ScreenCell(AColumn, ARow: Integer): TRect;
    function ColumnLeft(AColumn: Integer): Integer;
    function ClipCell(const R: TRect; AColumn: Integer = -1): TRect;
    procedure Navigate(AKey: Word);
  end;
  TTestSummary = class(TModernSummaryAccumulator)
  public
    Grid: TBoundsGrid;
    Count: Integer;
    procedure Accumulate(ARowID: Integer; const AValue: string); override;
    function Finish: string; override;
    destructor Destroy; override;
  end;

procedure TBoundsGrid.CreateSummary(Sender: TObject; AColumn: Integer;
  var AAccumulator: TModernSummaryAccumulator);
var
  Accumulator: TTestSummary;
begin
  Accumulator := TTestSummary.Create;
  Accumulator.Grid := Self;
  AAccumulator := Accumulator;
  Inc(SummariesCreated);
end;

procedure TTestSummary.Accumulate(ARowID: Integer; const AValue: string);
begin
  if Grid.FailSummary then raise Exception.Create('Invalid custom summary');
  if Grid.MutateSummary then
  begin
    Grid.MutateSummary := False;
    Grid.Cell[0, 0].Value := 'Mutated';
  end;
  if AValue = '' then Inc(Count);
end;

function TTestSummary.Finish: string;
begin
  Result := IntToStr(Count);
end;

destructor TTestSummary.Destroy;
begin
  Inc(Grid.SummariesFreed);
  inherited Destroy;
end;

procedure TBoundsGrid.ClickCell(X, Y: Integer);
begin
  MouseDown(mbLeft, [], X, Y);
  MouseUp(mbLeft, [], X, Y);
end;

procedure TBoundsGrid.DragHeader(AFromX, AToX: Integer);
begin
  MouseDown(mbLeft, [], AFromX, HeaderOptions.Height div 2);
  MouseMove([ssLeft], AToX, HeaderOptions.Height div 2);
  MouseUp(mbLeft, [], AToX, HeaderOptions.Height div 2);
end;

procedure TBoundsGrid.RelayoutOnHide(Sender: TObject);
begin
  { Reproduce native visibility -> parent layout reentry during commit. }
  if not TControl(Sender).Visible then
  begin
    Inc(HideReentries);
    Resize;
  end;
end;
function TBoundsGrid.ColumnLeft(AColumn: Integer): Integer;
begin Result := ColumnScreenLeft(AColumn); end;
function TBoundsGrid.ScreenCell(AColumn, ARow: Integer): TRect;
begin Result := DataCellRect(AColumn, ARow); end;
function TBoundsGrid.ClipCell(const R: TRect; AColumn: Integer): TRect;
begin Result := EditorClipRect(R, AColumn); end;

procedure TBoundsGrid.Navigate(AKey: Word);
begin
  KeyDown(AKey, []);
end;
function TBoundsGrid.InnerRect(const R: TRect): TRect;
begin Result := TextEditorCellRect(R); end;
procedure CheckRect(const Actual, Expected: TRect);
begin
  if (Actual.Left <> Expected.Left) or (Actual.Top <> Expected.Top) or
    (Actual.Right <> Expected.Right) or (Actual.Bottom <> Expected.Bottom) then
    raise Exception.Create('editor outside expected cell interior');
end;
var G: TBoundsGrid; Loaded: TModernGrid; M: TMemoryStream;
  Combo: TModernComboBox; DateEditor: TModernDateEdit;
  FilterEditor: TModernEdit;
  FilterTheme: TModernThemeManager;
  FilterKey: Word;
  Query: string;
  TimeEditor: TModernTimeEdit;
  MemoEditor: TModernMemo;
  NumberEditor: TModernNumberBox;
  Edit: TModernEdit; Sel: TModernGridSelection; Expected: TRect;
  HBar, VBar: TScrollBar; I: Integer; BeforeScroll, AfterScroll: TRect;
begin
  RegisterClass(TScrollBar);
  G := TBoundsGrid.Create(nil);
  try
    if (G.EditingOptions.TextEditorKind <> mtekModern) or (G.EditingOptions.TextEditorLayout <> tlCenter) then
      raise Exception.Create('defaults');
    G.EditingOptions.TextEditorKind := mtekNative;
    if G.EditingOptions.TextEditorKind <> mtekModern then raise Exception.Create('legacy backend migration');
    G.Options := G.Options + [mgoShowHorizontalLines, mgoShowVerticalLines];
    G.Appearance.GridLines.Color := clGray;
    G.Appearance.GridLines.Style := psSolid;
    G.Appearance.GridLines.Width := 1;
    CheckRect(G.InnerRect(Rect(10, 30, 130, 70)), Rect(10, 30, 129, 69));
    G.Appearance.GridLines.Width := 3;
    CheckRect(G.InnerRect(Rect(10, 30, 130, 70)), Rect(11, 31, 128, 68));
    G.Options := G.Options - [mgoShowVerticalLines];
    CheckRect(G.InnerRect(Rect(10, 30, 130, 70)), Rect(10, 31, 130, 68));
    G.Appearance.GridLines.Style := psClear;
    CheckRect(G.InnerRect(Rect(10, 30, 130, 70)), Rect(10, 30, 130, 70));
    G.Appearance.GridLines.Style := psSolid;
    G.Appearance.GridLines.Color := clNone;
    CheckRect(G.InnerRect(Rect(10, 30, 130, 70)), Rect(10, 30, 130, 70));
    G.Appearance.GridLines.Color := clGray;
    G.Options := G.Options + [mgoShowVerticalLines];
    G.Appearance.GridLines.Width := 100;
    CheckRect(G.InnerRect(Rect(10, 30, 34, 42)), Rect(34, 42, 34, 42));
    G.EditingOptions.TextEditorKind := mtekModern; G.EditingOptions.TextEditorLayout := tlBottom;
    if G.Appearance.FilterRowBottomBorder.Width <> 2 then
      raise Exception.Create('filter divider defaults to two logical pixels');
    G.Appearance.FilterRowBottomBorder.Width := 1;
    G.Appearance.FilterRowBottomBorder.Color := clBlack;
    G.Columns.Add.FilterHint := 'Filter by name';
    G.Columns.Add.FilterHint := '';
    G.Columns[1].MinWidth := 135;
    G.Columns[1].MaxWidth := 150;
    G.Columns[1].Width := 500;
    M := TMemoryStream.Create;
    try
      M.WriteComponent(G); M.Position := 0;
      Loaded := TModernGrid.Create(nil);
      try
        M.ReadComponent(Loaded);
        if (Loaded.EditingOptions.TextEditorKind <> mtekModern) or (Loaded.EditingOptions.TextEditorLayout <> tlBottom) then
          raise Exception.Create('streaming');
        if (Loaded.Appearance.FilterRowBottomBorder.Width <> 1) or
          (Loaded.Appearance.FilterRowBottomBorder.Color <> clBlack) then
          raise Exception.Create('filter divider streams explicit width and color');
        if (Loaded.Columns.Count <> 2) or (Loaded.Columns[0].FilterHint <> 'Filter by name') or
          (Loaded.Columns[1].FilterHint <> '') then
          raise Exception.Create('custom and empty filter hints survive streaming');
        if (Loaded.Columns[1].MinWidth <> 135) or (Loaded.Columns[1].MaxWidth <> 150) or
          (Loaded.Columns[1].Width <> 150) then raise Exception.Create('column limits survive streaming');


      finally Loaded.Free; end;
    finally M.Free; end;
    G.Columns.Clear;
    G.Appearance.FilterRowBottomBorder.Width := 2;
    G.Appearance.FilterRowBottomBorder.Color := clDefault;
    G.Appearance.GridLines.Width := 1;
    G.Options := [mgoShowHorizontalLines, mgoShowVerticalLines, mgoEditing, mgoCellSelect];
    G.ScrollOptions.Bars := ssBoth; G.SetBounds(0, 0, 120, 100);
    G.Columns.Add.Width := 80; G.Columns.Add.Width := 120; G.Columns.Add.Width := 80;
    G.Rows.Add.Height := 40; G.Rows.Add.Height := 60; G.Rows.Add.Height := 40;
    HBar := nil; VBar := nil;
    for I := 0 to G.ComponentCount - 1 do
      if G.Components[I] is TScrollBar then
        if TScrollBar(G.Components[I]).Kind = sbHorizontal then HBar := TScrollBar(G.Components[I])
        else VBar := TScrollBar(G.Components[I]);
    if (HBar = nil) or (VBar = nil) then raise Exception.Create('scrollbars');
    if (G.ColumnLeft(0) <> 0) or (G.ColumnLeft(1) <> 80) then
      raise Exception.Create('column painting origin at zero scroll');
    BeforeScroll := G.ScreenCell(1, 1);
    HBar.Position := 20; VBar.Position := 10;
    AfterScroll := G.ScreenCell(1, 1);
    if (G.ColumnLeft(1) <> 60) or (AfterScroll.Left <> G.ColumnLeft(1)) then
      raise Exception.Create('painting/editor horizontal origin mismatch');
    G.Columns[0].Visible := False;
    if G.ColumnLeft(1) <> -HBar.Position then raise Exception.Create('hidden column origin');
    G.Columns[0].Visible := True;
    CheckRect(AfterScroll, Rect(BeforeScroll.Left - 20, BeforeScroll.Top - 10,
      BeforeScroll.Right - 20, BeforeScroll.Bottom - 10));
    CheckRect(G.ClipCell(Rect(-20, G.HeaderOptions.Height - 10, 60, G.HeaderOptions.Height + 40)),
      Rect(0, G.HeaderOptions.Height, 60, G.HeaderOptions.Height + 40));
    Sel.LeftColumn := 0; Sel.RightColumn := 0; Sel.TopRow := 1; Sel.BottomRow := 1;
    HBar.Position := 0; VBar.Position := 0;
    G.Rows[1].Cell(0).Value := 'original'; G.Selection := Sel; G.BeginEdit;
    Edit := nil;
    for I := 0 to G.ComponentCount - 1 do
      if G.Components[I] is TModernEdit then Edit := TModernEdit(G.Components[I]);
    if Edit = nil then raise Exception.Create('modern default editor');
    Edit.Text := 'pending';
    HBar.Position := 20; VBar.Position := 10;
    Expected := G.InnerRect(G.ScreenCell(0, 1));
    CheckRect(Rect(Edit.Parent.Left + Edit.Left, Edit.Parent.Top + Edit.Top,
      Edit.Parent.Left + Edit.Left + Edit.Width,
      Edit.Parent.Top + Edit.Top + Edit.Height), Expected);
    HBar.Position := 100;
    if Edit.Visible or (G.Rows[1].Cell(0).Value <> 'original') or (Edit.Text <> 'pending') then
      raise Exception.Create('offscreen editor must retain pending text');
    HBar.Position := 0; VBar.Position := 0;
    if not Edit.Visible then raise Exception.Create('editor restored on scroll back');
    G.CommitEdit;
    if G.Rows[1].Cell(0).Value <> 'pending' then raise Exception.Create('text commit');
    G.Columns[0].DataType := mcdNumber; G.Columns[0].DecimalSeparator := '.';
    G.Rows[1].Cell(0).Value := '12'; G.BeginEdit;
    Edit.Text := '12.50'; G.CommitEdit;
    if G.Rows[1].Cell(0).Value <> '12.50' then raise Exception.Create('numeric text preservation');
    G.BeginEdit; Edit.Text := 'invalid'; G.CommitEdit;
    if (G.Rows[1].Cell(0).Value <> '12.50') or not Edit.Visible then
      raise Exception.Create('numeric veto keeps editor');
    G.CancelEdit;
    G.Columns[0].DataType := mcdList;
    G.Columns[0].ListItems.Add('first'); G.Columns[0].ListItems.Add('second');
    G.Rows[1].Cell(0).Value := 'first'; G.BeginEdit;
    Combo := nil;
    for I := 0 to G.ComponentCount - 1 do
      if G.Components[I] is TModernComboBox then Combo := TModernComboBox(G.Components[I]);
    if Combo = nil then raise Exception.Create('combo editor');
    Combo.ItemIndex := Combo.Items.IndexOf('second');
    HBar.Position := 0; VBar.Position := 0;
    BeforeScroll := Rect(Combo.Parent.Left + Combo.Left, Combo.Parent.Top + Combo.Top, 0, 0);
    HBar.Position := 20; VBar.Position := 10;
    if (Combo.Parent.Left + Combo.Left <> BeforeScroll.Left - 20) or
      (Combo.Parent.Top + Combo.Top <> BeforeScroll.Top - 10) then
      raise Exception.Create('combo must scroll with full cell');
    HBar.Position := 100;
    if Combo.Visible or (G.Rows[1].Cell(0).Value <> 'first') then
      raise Exception.Create('combo offscreen session');
    Combo.AddHandlerOnVisibleChanged(@G.RelayoutOnHide);
    HBar.Position := 0; VBar.Position := 0; G.CommitEdit;
    if Combo.Visible or Combo.Parent.Visible then
      raise Exception.Create('layout during hide must not resurrect editor or host');
    Combo.RemoveHandlerOnVisibleChanged(@G.RelayoutOnHide);
    if G.HideReentries = 0 then raise Exception.Create('hide reentry was not exercised');
    if G.Rows[1].Cell(0).Value <> 'second' then raise Exception.Create('combo commit');
    G.Columns[0].DataType := mcdDate; G.Columns[0].DisplayFormat := 'dd/mm/yyyy';
    G.Rows[1].Cell(0).Value := '2026-11-09'; G.BeginEdit;
    DateEditor := nil;
    for I := 0 to G.ComponentCount - 1 do
      if G.Components[I] is TModernDateEdit then DateEditor := TModernDateEdit(G.Components[I]);
    if DateEditor = nil then raise Exception.Create('date editor');
    HBar.Position := 0; VBar.Position := 0;
    BeforeScroll := Rect(DateEditor.Parent.Left + DateEditor.Left,
      DateEditor.Parent.Top + DateEditor.Top, 0, 0);
    HBar.Position := 20; VBar.Position := 10;
    if (DateEditor.Parent.Left + DateEditor.Left <> BeforeScroll.Left - 20) or
      (DateEditor.Parent.Top + DateEditor.Top <> BeforeScroll.Top - 10) then
      raise Exception.Create('date must scroll with full cell');
    HBar.Position := 100;
    if DateEditor.Visible or (G.Rows[1].Cell(0).Value <> '2026-11-09') then
      raise Exception.Create('date offscreen session');
    HBar.Position := 0; VBar.Position := 0; G.CancelEdit;
    G.Columns[0].DisplayFormat := 'd-m-yy';
    G.Columns[0].AllowEmpty := False;
    G.BeginEdit;
    if DateEditor.Text <> '9-11-26' then raise Exception.Create('date display format');
    DateEditor.Text := '';
    G.CommitEdit;
    if not DateEditor.Visible then raise Exception.Create('required date rejected');
    DateEditor.Text := '31-2-26';
    G.CommitEdit;
    if not DateEditor.Visible or (G.Rows[1].Cell(0).Value <> '2026-11-09') then
      raise Exception.Create('invalid date must keep candidate and original');
    DateEditor.Text := '3-2-26';
    G.CommitEdit;
    if DateEditor.Visible or (G.Rows[1].Cell(0).Value <> '2026-02-03') then
      raise Exception.Create('date commit must store ISO');
    G.Rows[1].Cell(0).Value := 'legacy date';
    G.BeginEdit;
    G.CommitEdit;
    if DateEditor.Visible or (G.Rows[1].Cell(0).Value <> 'legacy date') then
      raise Exception.Create('untouched legacy date');
    G.Columns[0].DataType := mcdList;
    G.Rows[1].Cell(0).Value := 'legacy item';
    G.BeginEdit;
    if Combo.Text <> 'legacy item' then raise Exception.Create('legacy list candidate');
    G.CommitEdit;
    if Combo.Visible or (G.Rows[1].Cell(0).Value <> 'legacy item') then
      raise Exception.Create('untouched legacy list item');
    G.Columns.Add.Width := 160; G.Columns.Add.Width := 200;
    G.SetBounds(0, 0, 400, 200);
    HBar.Position := 0; VBar.Position := 0;
    Sel.LeftColumn := 1; Sel.RightColumn := 1; G.Selection := Sel;
    G.Rows[1].Cell(1).Value := 'fully visible'; G.BeginEdit;
    BeforeScroll := G.InnerRect(G.ScreenCell(1, 1));
    HBar.Position := 20;
    Expected := G.InnerRect(G.ScreenCell(1, 1));
    if (Edit.Parent.Left + Edit.Left <> BeforeScroll.Left - 20) or
      (Edit.Parent.Left + Edit.Left <> G.ColumnLeft(1)) or
      (Edit.Parent.Width <> Expected.Right - Expected.Left) then
      raise Exception.Create('fully visible editor must follow horizontal scroll');
    HBar.Position := 100;
    Expected := G.InnerRect(G.ScreenCell(1, 1));
    if (Edit.Parent.Left + Edit.Left <> Expected.Left) or (Edit.Left >= 0) then
      raise Exception.Create('left clipped editor must keep full-cell origin');
    G.CancelEdit;
    HBar.Position := 0;
    G.Columns[1].DataType := mcdNumber;
    G.Columns[1].DecimalSeparator := ',';
    G.Columns[1].AllowEmpty := False;
    G.Columns[1].EditorKind := mcekNumberBox;
    G.Cell[1, 1].Value := 'legacy';
    G.BeginEdit;
    NumberEditor := nil;
    for I := 0 to G.ComponentCount - 1 do
      if G.Components[I] is TModernNumberBox then
        NumberEditor := TModernNumberBox(G.Components[I]);
    if (NumberEditor = nil) or not NumberEditor.Visible or
      (NumberEditor.Text <> 'legacy') or (NumberEditor.DecimalSeparator <> ',') then
      raise Exception.Create('explicit numeric editor and raw candidate');
    G.CommitEdit;
    if NumberEditor.Visible or (G.Cell[1, 1].Value <> 'legacy') then
      raise Exception.Create('untouched legacy number');
    G.BeginEdit;
    NumberEditor.Text := '';
    G.CommitEdit;
    if not NumberEditor.Visible then raise Exception.Create('required number rejected');
    NumberEditor.Text := '002,50';
    G.CommitEdit;
    if NumberEditor.Visible or (G.Cell[1, 1].Value <> '002,50') then
      raise Exception.Create('numeric commit preserves candidate text');
    G.BeginEdit;
    NumberEditor.Text := '3,75';
    G.Columns[1].EditorKind := mcekAuto;
    if NumberEditor.Visible or (G.Cell[1, 1].Value <> '002,50') then
      raise Exception.Create('changing editor cancels edit');
    G.BeginEdit;
    if not Edit.Visible then raise Exception.Create('automatic numeric editor');
    G.CancelEdit;
    G.Options := G.Options + [mgoBorder];
    G.Appearance.Border.Width := 2;
    G.SetBounds(0, 0, 120, 160);
    G.Columns[1].Width := 80;
    HBar.Position := 0;
    VBar.Position := 0;
    if (HBar.Top + HBar.Height <> G.ClientHeight - 2) or
      (VBar.Left + VBar.Width <> G.ClientWidth - 2) then
      raise Exception.Create('scrollbars must stay inside the border');
    G.ClickCell(90, G.HeaderOptions.Height + 5);
    if (G.SelectedColumn <> 1) or (HBar.Position <= 0) or
      (G.ScreenCell(1, 0).Right <> VBar.Left - 2) then
      raise Exception.Create('click must fully reveal the partly visible column');
    G.Columns[1].DataType := mcdTime;
    G.Columns[1].DisplayFormat := 'hh:nn';
    G.Cell[1, 0].Value := 'legacy time';
    DefaultFormatSettings.TimeSeparator := '.';
    G.BeginEdit;
    TimeEditor := nil;
    for I := 0 to G.ComponentCount - 1 do
      if G.Components[I] is TModernTimeEdit then
        TimeEditor := TModernTimeEdit(G.Components[I]);
    if (TimeEditor = nil) or not TimeEditor.Visible or not TimeEditor.ShowSeconds then
      raise Exception.Create('time editor');
    G.CommitEdit;
    if G.Cell[1, 0].Value <> 'legacy time' then
      raise Exception.Create('untouched legacy time');
    G.BeginEdit;
    TimeEditor.Text := '24.00.00';
    G.CommitEdit;
    if not TimeEditor.Visible then raise Exception.Create('invalid hour rejected');
    TimeEditor.Text := '';
    G.CommitEdit;
    if not TimeEditor.Visible then raise Exception.Create('required time rejected');
    TimeEditor.Text := '09.05.07';
    G.CommitEdit;
    if TimeEditor.Visible or (G.Cell[1, 0].Value <> '09:05:07') or
      (G.Cell[1, 0].AsTime <> EncodeTime(9, 5, 7, 0)) then
      raise Exception.Create('time commit stores canonical value');
    G.Cell[1, 1].AsTime := EncodeTime(2, 0, 0, 0);
    G.Cell[1, 2].Value := 'legacy';
    if not G.SortBy(1, msdAscending) or (G.ModelRowIndex(0) <> 1) or
      (G.ModelRowIndex(1) <> 0) or (G.ModelRowIndex(2) <> 2) then
      raise Exception.Create('civil time sorting');
    G.ClearSort;
    G.Columns[1].DataType := mcdDateTime;
    G.Columns[1].DisplayFormat := 'dd/mm/yyyy hh:nn';
    G.Cell[1, 1].AsDateTime := ComposeDateTime(EncodeDate(1899, 12, 29), EncodeTime(2, 0, 0, 0));
    G.Cell[1, 0].AsDateTime := ComposeDateTime(EncodeDate(1899, 12, 29), EncodeTime(20, 0, 0, 0));
    if (G.Cell[1, 0].Value <> '1899-12-29T20:00:00') or
      (G.Cell[1, 0].AsDateTime <> ComposeDateTime(EncodeDate(1899, 12, 29),
        EncodeTime(20, 0, 0, 0))) then raise Exception.Create('civil date-time round trip');
    if not G.SortBy(1, msdAscending) or (G.ModelRowIndex(0) <> 1) then
      raise Exception.Create('chronological order before TDateTime epoch');
    G.BeginEdit;
    if not Edit.Visible or (Edit.Text <> '1899-12-29T20:00:00') then
      raise Exception.Create('date-time editor uses canonical value');
    Edit.Text := '2025-02-29T07:08:09';
    G.CommitEdit;
    if not Edit.Visible then raise Exception.Create('reject invalid date-time');
    Edit.Text := '2024-02-29T07:08:09Z';
    G.CommitEdit;
    if not Edit.Visible then raise Exception.Create('reject timezone suffix');
    if G.SetTextFilter(1, mtfStartsWith, '1899') or (G.VisibleRowCount <> G.Rows.Count) then
      raise Exception.Create('invalid candidate vetoes filter');

    Edit.Text := '2024-02-29T07:08:09';
    G.CommitEdit;
    if Edit.Visible or (G.Cell[1, 0].Value <> '2024-02-29T07:08:09') then
      raise Exception.Create('commit valid civil date-time');
    if not G.SetTextFilter(1, mtfStartsWith, '1899') or (G.VisibleRowCount <> 1) or
      (G.ModelRowIndex(0) <> 1) or (G.ViewRowIndex(0) <> -1) or (G.SelectedRow <> 1) then
      raise Exception.Create('filtered mapping, sorting and selection');
    G.Columns[1].Visible := False;
    if G.VisibleRowCount <> 1 then raise Exception.Create('hidden column keeps filter');
    if not G.SetTextFilter(0, mtfEquals, 'absent') or (G.VisibleRowCount <> 0) or
      (G.SelectedRow <> -1) or (G.Rows.Count <> 3) then
      raise Exception.Create('filters combine and leave storage intact');
    if not G.ClearFilters or (G.VisibleRowCount <> 3) or (G.ModelRowIndex(0) <> 1) then
      raise Exception.Create('clear restores rows and preserves sorting');
    G.FilterRowOptions.Visible := True;
    G.FilterRowOptions.Height := 30;
    HBar.Position := 0; VBar.Position := 0;
    G.Cell[0, 0].Value := 'Team A';
    G.Cell[0, 1].Value := 'Team B';
    G.Cell[0, 2].Value := 'Team C';
    if G.ScreenCell(0, 1).Top <> G.HeaderOptions.Height + 30 then
      raise Exception.Create('filter row contributes to the data origin');
    G.Appearance.FilterRow.BackgroundColor := clAqua;
    Sel.LeftColumn := 0; Sel.RightColumn := 0;
    Sel.TopRow := 1; Sel.BottomRow := 1;
    G.Selection := Sel;
    G.ClickCell(10, G.HeaderOptions.Height + 5);
    FilterEditor := nil;
    for I := 0 to G.ComponentCount - 1 do
      if (G.Components[I] is TModernEdit) and (TModernEdit(G.Components[I]).Parent = G) then
        FilterEditor := TModernEdit(G.Components[I]);
    if (FilterEditor = nil) or not FilterEditor.Visible or
      (FilterEditor.Top <> G.HeaderOptions.Height) then
      raise Exception.Create('filter row hit test and fixed editor position');
    if (G.SelectedRow <> 1) or (G.SelectedColumn <> 0) then
      raise Exception.Create('focusing the filter preserves the active cell');
    if (FilterEditor.Width <> G.Columns[0].Width - 1) or
      (FilterEditor.Height <> G.FilterRowOptions.Height - 2) or
      (FilterEditor.Color <> clAqua) then
      raise Exception.Create('filter editor preserves grid lines and local style');
    G.Columns[0].FilterHint := 'Filter by name';
    if FilterEditor.TextHint <> 'Filter by name' then
      raise Exception.Create('filter editor reflects changed column hint');

    G.Appearance.FilterRowBottomBorder.Width := 4;
    if FilterEditor.Height <> G.FilterRowOptions.Height - 4 then
      raise Exception.Create('filter editor reserves custom divider width');
    G.Appearance.FilterRowBottomBorder.Style := psClear;
    if FilterEditor.Height <> G.FilterRowOptions.Height then
      raise Exception.Create('hidden filter divider releases its space');
    G.Appearance.FilterRowBottomBorder.Width := 2;
    G.Appearance.FilterRowBottomBorder.Style := psSolid;

    FilterTheme := TModernThemeManager.Create(nil);
    try
      G.ThemeManager := FilterTheme;
      FilterTheme.CurrentTheme.GridFilterBackgroundColor := clNavy;
      FilterTheme.CurrentTheme.GridFilterTextColor := clYellow;
      if (FilterEditor.Color <> clNavy) or (FilterEditor.Font.Color <> clYellow) then
        raise Exception.Create('filter editor follows live theme changes');
    finally
      FilterTheme.Free;
    end;
    if FilterEditor.Color <> clAqua then raise Exception.Create('local filter style restored');

    VBar.Position := 10;
    if FilterEditor.Top <> G.HeaderOptions.Height then
      raise Exception.Create('filter editor stays fixed during vertical scroll');
    FilterEditor.Text := 'Team B';
    FilterKey := VK_RETURN;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);
    if FilterEditor.Visible or (G.SelectedRow <> 1) or (G.VisibleRowCount <> 1) or
      (G.GetTextFilter(0, Query) <> mtfContains) or (Query <> 'Team B') then
      raise Exception.Create('Enter applies filter');
    G.ClickCell(10, G.HeaderOptions.Height + 5);
    FilterEditor.Text := 'Team C';
    FilterKey := VK_ESCAPE;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);
    if FilterEditor.Visible or (G.ModelRowIndex(0) <> 1) then
      raise Exception.Create('Escape retains the applied filter');
    G.FilterRowOptions.Visible := False;
    if (G.VisibleRowCount <> 1) or (G.ScreenCell(0, 1).Top <> G.HeaderOptions.Height) then
      raise Exception.Create('hiding the filter row preserves active criteria');
    G.FilterRowOptions.Visible := True;
    HBar.Position := 0;
    if not G.SetTextFilter(1, mtfIsNotEmpty) then raise Exception.Create('second filter');
    G.ClickCell(G.Columns[0].Width - 8, G.HeaderOptions.Height + 10);
    if FilterEditor.Visible or (G.GetTextFilter(0, Query) <> mtfNone) or
      (G.GetTextFilter(1, Query) <> mtfIsNotEmpty) then
      raise Exception.Create('clear button removes only the clicked filter');

    if not G.SetTextFilter(0, mtfEquals, 'missing') or (G.VisibleRowCount <> 0) or
      (G.SelectedColumn <> -1) or (G.SelectedRow <> -1) then
      raise Exception.Create('no result clears the active cell safely');

    G.ClearFilters;
    G.Columns[0].DataType := mcdNumber;
    G.Columns[0].DecimalSeparator := ',';
    G.Cell[0, 0].Value := '2,5';
    G.Cell[0, 1].Value := '10,0';
    G.Cell[0, 2].Value := 'legacy';
    G.ClickCell(10, G.HeaderOptions.Height + 5);
    FilterEditor.Text := '>= 2,5';
    FilterKey := VK_RETURN;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);
    if FilterEditor.Visible or (G.VisibleRowCount <> 2) or
      (G.GetTextFilter(0, Query) <> mtfGreaterOrEqual) or (Query <> '2,5') then
      raise Exception.Create('numeric comparison uses column locale and includes the boundary');
    G.ClickCell(10, G.HeaderOptions.Height + 5);
    if FilterEditor.Text <> '>=2,5' then raise Exception.Create('comparison prefix is restored');
    FilterEditor.Text := '>=invalid';
    FilterKey := VK_RETURN;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);
    if not FilterEditor.Visible or not FilterEditor.Invalid or (G.VisibleRowCount <> 2) then
      raise Exception.Create('invalid comparison keeps the candidate and applied filter');
    FilterKey := VK_ESCAPE;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);
    if not G.SetTextFilter(0, mtfLess, '10') or (G.VisibleRowCount <> 1) or
      (G.ModelRowIndex(0) <> 0) then raise Exception.Create('strict numeric upper bound');
    G.ClickCell(10, G.HeaderOptions.Height + 5);
    FilterEditor.Text := '2,5 .. 10,0';
    FilterKey := VK_RETURN;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);
    if FilterEditor.Visible or (G.VisibleRowCount <> 2) or
      (G.GetTextFilter(0, Query) <> mtfBetween) then
      raise Exception.Create('numeric range includes both bounds and skips invalid values');
    G.ClickCell(10, G.HeaderOptions.Height + 5);
    if FilterEditor.Text <> '2,5 .. 10,0' then
      raise Exception.Create('range reopens with both bounds');
    FilterEditor.Text := '10,0..2,5';
    FilterKey := VK_RETURN;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);
    if not FilterEditor.Invalid or not FilterEditor.Visible or (G.VisibleRowCount <> 2) then
      raise Exception.Create('reversed range preserves applied filter');
    FilterKey := VK_ESCAPE;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);

    G.ClearFilters;
    if not G.SetTextFilter(1, mtfLessOrEqual, '1899-12-29T02:00:00') or
      (G.VisibleRowCount <> 1) or (G.ModelRowIndex(0) <> 1) then
      raise Exception.Create('date-time comparison before the TDateTime epoch');
    if not G.SetTextFilter(1, mtfBetween, '1899-12-29T02:00:00..2024-02-29T07:08:09') or
      (G.VisibleRowCount <> 2) then raise Exception.Create('chronological date-time range');

    G.ClearFilters;
    G.Columns[0].DataType := mcdText;
    G.Cell[0, 0].Value := 'Álvaro';
    if not G.SetTextFilter(0, mtfContains, 'álV') or (G.VisibleRowCount <> 0) then
      raise Exception.Create('text filters distinguish case by default');
    G.Columns[0].FilterCaseSensitive := False;
    if (G.VisibleRowCount <> 1) or (G.ModelRowIndex(0) <> 0) or
      (G.GetTextFilter(0, Query) <> mtfContains) or (Query <> 'álV') then
      raise Exception.Create('UTF-8 case option refreshes the active filter and preserves its text');
    if not G.SetTextFilter(0, mtfEquals, 'ÁLVARO') or (G.VisibleRowCount <> 1) or
      not G.SetTextFilter(0, mtfStartsWith, 'álv') or (G.VisibleRowCount <> 1) then
      raise Exception.Create('all textual operators support case-insensitive comparison');
    G.ClickCell(10, G.HeaderOptions.Height + 5);
    if not FilterEditor.Visible then raise Exception.Create('filter editor opens before disabling');
    G.Columns[0].Filterable := False;
    if FilterEditor.Visible or (G.GetTextFilter(0, Query) <> mtfNone) or
      (G.VisibleRowCount <> G.Rows.Count) or G.SetTextFilter(0, mtfContains, 'álv') then
      raise Exception.Create('disabling filtering removes the criterion and closes the editor');
    G.ClickCell(10, G.HeaderOptions.Height + 5);
    if FilterEditor.Visible then raise Exception.Create('disabled column refuses filter click');
    G.Columns[0].Filterable := True;
    if (G.GetTextFilter(0, Query) <> mtfNone) or
      not G.SetTextFilter(0, mtfContains, 'álv') or (G.VisibleRowCount <> 1) then
      raise Exception.Create('filtering can be enabled again');
    G.Columns[1].Visible := True;
    Sel := G.Selection;
    HBar.Position := 0;
    G.ClickCell(90, G.HeaderOptions.Height + 5);
    if not FilterEditor.Visible or (HBar.Position <= 0) or
      (G.ScreenCell(1, 0).Right <> VBar.Left - 2) or
      (G.Selection.LeftColumn <> Sel.LeftColumn) or
      (G.Selection.TopRow <> Sel.TopRow) then
      raise Exception.Create('opening a clipped filter reveals its column and preserves selection');
    FilterKey := VK_ESCAPE;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);
    G.ClearFilters;
    G.Columns[0].DataType := mcdBoolean;
    G.Cell[0, 0].Value := 'TRUE';
    G.Cell[0, 1].Value := 'false';
    G.Cell[0, 2].Value := 'legacy';
    HBar.Position := 0;
    G.ClickCell(10, G.HeaderOptions.Height + 5);
    FilterEditor.Text := '=false';
    FilterKey := VK_RETURN;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);
    if FilterEditor.Visible or (G.VisibleRowCount <> 1) or (G.ModelRowIndex(0) <> 1) then
      raise Exception.Create('boolean filter excludes true and invalid values');
    if G.SetTextFilter(0, mtfGreater, 'false') or (G.VisibleRowCount <> 1) then
      raise Exception.Create('boolean filter rejects ordering operators');
    G.Columns[0].DataType := mcdList;
    G.Columns[0].ListItems.Add('Álvaro');
    G.Columns[0].ListItems.Add('Other');
    G.Cell[0, 0].Value := 'Álvaro';
    G.Cell[0, 1].Value := 'Other';
    G.Cell[0, 2].Value := 'legacy';
    if not G.SetTextFilter(0, mtfValueEquals, 'álvaro') or (G.VisibleRowCount <> 1) or
      (G.ModelRowIndex(0) <> 0) then
      raise Exception.Create('list equality matches configured item using column case option');
    G.ClickCell(10, G.HeaderOptions.Height + 5);
    FilterEditor.Text := '=legacy';
    FilterKey := VK_RETURN;
    FilterEditor.OnKeyDown(FilterEditor, FilterKey, []);
    if not FilterEditor.Invalid or not FilterEditor.Visible or (G.VisibleRowCount <> 1) then
      raise Exception.Create('invalid list item preserves the applied filter');
    G.Options := G.Options + [mgoIndicator];
    if (HBar.Left <> G.Appearance.Border.Width) or
      (HBar.Left + HBar.Width <> VBar.Left) then
      raise Exception.Create('horizontal scrollbar spans the indicator gutter');
    G.ClearFilters;
    G.Columns[0].DataType := mcdNumber;
    G.Columns[0].DecimalSeparator := ',';
    G.Cell[0, 0].Value := '2,5';
    G.Cell[0, 1].Value := '4';
    G.Cell[0, 2].Value := 'legacy';
    G.Columns[0].SummaryKind := mskSum;
    G.Columns[0].SummaryFormat := '0.00';
    G.Columns[1].SummaryKind := mskCountRows;
    G.FooterOptions.Visible := True;
    G.FooterOptions.Height := 24;
    if (G.Appearance.FooterTopBorder.Width <> 2) or
      (G.ClipCell(Rect(30, G.HeaderOptions.Height + 40, 60, G.ClientHeight)).Bottom <> HBar.Top - 24) then
      raise Exception.Create('footer reserves height above the scrollbar');
    if (G.GetSummaryText(0) <> '6,50') or (G.GetSummaryText(1) <> '3') then
      raise Exception.Create('sum and row count across all visible model rows');
    if not G.SetTextFilter(0, mtfGreater, '3') or (G.GetSummaryText(0) <> '4,00') or
      (G.GetSummaryText(1) <> '1') then raise Exception.Create('summaries follow filters');
    G.FooterOptions.SummaryScope := mssAllRows;
    if G.GetSummaryText(0) <> '6,50' then raise Exception.Create('summary can include filtered-out rows');
    G.BeginUpdate;
    try
      G.Cell[0, 1].Value := '5';
      G.Cell[0, 2].Value := '';
    finally
      G.EndUpdate;
    end;
    if G.GetSummaryText(0) <> '7,50' then raise Exception.Create('summary updates after batch');
    G.Columns[0].SummaryKind := mskCount;
    G.Columns[0].SummaryFormat := '';
    if G.GetSummaryText(0) <> '2' then raise Exception.Create('count ignores empty cells');
    G.FooterOptions.SummaryScope := mssFiltered;
    G.SetTextFilter(0, mtfGreater, '10');
    if (G.GetSummaryText(0) <> '0') or (G.GetSummaryText(1) <> '0') then
      raise Exception.Create('empty projection has zero count');
    G.Columns[0].SummaryKind := mskAverage;
    G.Columns[0].SummaryEmptyText := '-';
    if G.GetSummaryText(0) <> '-' then raise Exception.Create('empty average uses configured text');
    G.ClearFilters;
    G.Columns[0].SummaryFormat := '0.00';
    if G.GetSummaryText(0) <> '3,75' then raise Exception.Create('numeric average ignores empty');
    G.Cell[0, 2].Value := 'invalid';
    if G.GetSummaryText(0) <> '3,75' then raise Exception.Create('numeric average ignores invalid');
    G.Columns[0].SummaryKind := mskMin;
    if G.GetSummaryText(0) <> '2,50' then raise Exception.Create('numeric minimum');
    G.Columns[0].SummaryKind := mskMax;
    if G.GetSummaryText(0) <> '5,00' then raise Exception.Create('numeric maximum');
    G.Columns[1].SummaryKind := mskMin;
    G.Columns[1].SummaryFormat := 'yyyy-mm-dd hh":"nn';
    G.Cell[1, 0].Value := '1899-12-29T20:00:00';
    G.Cell[1, 1].Value := '1899-12-29T02:00:00';
    G.Cell[1, 2].Value := 'legacy';
    if G.GetSummaryText(1) <> '1899-12-29 02:00' then
      raise Exception.Create('minimum date-time before TDateTime epoch');
    G.Columns[1].SummaryKind := mskMax;
    if G.GetSummaryText(1) <> '1899-12-29 20:00' then
      raise Exception.Create('maximum date-time formatted');
    G.Columns[0].SummaryKind := mskAverage;
    G.Columns[0].DecimalSeparator := '.';
    G.Columns[0].SummaryFormat := '';
    G.Cell[0, 0].Value := '1e308';
    G.Cell[0, 1].Value := '1e308';
    if G.GetSummaryText(0) = 'Error' then raise Exception.Create('average avoids sum overflow');
    G.Columns[0].SummaryKind := mskDistinct;
    G.Columns[0].DecimalSeparator := ',';
    G.Cell[0, 0].Value := '2,5';
    G.Cell[0, 1].Value := '2,50';
    G.Cell[0, 2].Value := 'legacy';
    if G.GetSummaryText(0) <> '1' then
      raise Exception.Create('distinct numbers use value equivalence and skip invalid input');
    G.Cell[0, 2].Value := '8';
    if G.GetSummaryText(0) <> '2' then raise Exception.Create('adding a distinct value');
    G.SetTextFilter(0, mtfLess, '8');
    if G.GetSummaryText(0) <> '1' then raise Exception.Create('distinct uses filtered rows');
    G.FooterOptions.SummaryScope := mssAllRows;
    if G.GetSummaryText(0) <> '2' then raise Exception.Create('distinct can include all rows');
    G.ClearFilters;
    G.Columns[0].DataType := mcdText;
    G.Cell[0, 0].Value := 'Álvaro';
    G.Cell[0, 1].Value := 'álvaro';
    G.Cell[0, 2].Value := 'alvaro';
    if G.GetSummaryText(0) <> '3' then raise Exception.Create('text distinct is case-sensitive by default');
    G.Columns[0].SummaryCaseSensitive := False;
    if G.GetSummaryText(0) <> '2' then raise Exception.Create('distinct folds case and retains accents');
    G.Cell[0, 2].Value := '';
    if G.GetSummaryText(0) <> '1' then raise Exception.Create('distinct skips empty cells');
    G.SetTextFilter(0, mtfEquals, 'missing');
    G.FooterOptions.SummaryScope := mssFiltered;
    if G.GetSummaryText(0) <> '0' then raise Exception.Create('empty distinct returns zero');
    G.ClearFilters;
    G.Columns[0].SummaryKind := mskCustom;
    G.Columns[0].SummaryCaption := 'Empty: ';
    G.OnCreateSummaryAccumulator := @G.CreateSummary;
    if (G.GetSummaryText(0) <> 'Empty: 1') or (G.SummariesCreated <> 1) or
      (G.SummariesFreed <> 1) then raise Exception.Create('custom summary owns its accumulator');
    G.SetTextFilter(0, mtfIsNotEmpty);
    if (G.GetSummaryText(0) <> 'Empty: 0') or (G.SummariesCreated <> 2) then
      raise Exception.Create('custom summary follows scope');
    G.FailSummary := True;
    G.InvalidateSummaries;
    if (G.GetSummaryText(0) <> 'Empty: Error') or
      (G.SummariesCreated <> G.SummariesFreed) then
      raise Exception.Create('custom summary frees accumulator on error');
    G.FailSummary := False;
    G.MutateSummary := True;
    G.InvalidateSummaries;
    if (G.GetSummaryText(0) <> '') or (G.SummariesCreated <> G.SummariesFreed) then
      raise Exception.Create('custom summary abandons result after callback mutation');
    if G.GetSummaryText(0) <> 'Empty: 0' then raise Exception.Create('custom summary recomputes');
    G.ClearFilters;
    G.Columns[1].Visible := True;
    G.Columns[0].Width := 80;
    G.Columns[1].Width := 70;
    G.Columns[1].FreezeSide := mfsLeft;
    G.Columns[2].Width := 200;
    G.SetBounds(0, 0, 220, 190);
    HBar.Position := 0; VBar.Position := 0;
    BeforeScroll := G.ScreenCell(1, G.ModelRowIndex(0));
    if (BeforeScroll.Left <> 24) or (G.ColumnLeft(0) <> BeforeScroll.Right) then
      raise Exception.Create('frozen zone precedes storage column zero');
    HBar.Position := 35;
    if (G.ColumnLeft(1) <> BeforeScroll.Left) or (G.ColumnLeft(0) <> BeforeScroll.Right - 35) then
      raise Exception.Create('only the center zone scrolls horizontally');
    AfterScroll := G.ScreenCell(0, G.ModelRowIndex(0));
    if G.ClipCell(AfterScroll, 0).Left <> BeforeScroll.Right then
      raise Exception.Create('center editor is clipped at the frozen boundary');
    G.ClickCell(BeforeScroll.Left + 10, BeforeScroll.Top + 5);
    if (G.SelectedColumn <> 1) or (HBar.Position <> 35) then
      raise Exception.Create('frozen hit test and selection preserve horizontal scroll');
    G.Navigate(VK_RIGHT);
    if G.SelectedColumn <> 0 then raise Exception.Create('navigation uses visual column order');
    G.Navigate(VK_LEFT);
    G.BeginEdit;
    if not Edit.Visible then raise Exception.Create('frozen columns are editable by default');
    G.EditingOptions.AllowFrozenColumnEditing := False;
    G.BeginEdit;
    if Edit.Visible then raise Exception.Create('disabling frozen edit closes and blocks the editor');
    G.Columns[1].Width := 500;
    if HBar.PageSize < G.MinScrollableWidth then raise Exception.Create('minimum scrollable width');
    G.Columns[1].Visible := False;
    HBar.Position := 0;
    if G.ColumnLeft(0) <> 24 then raise Exception.Create('hidden frozen column leaves no gap');
    G.Columns[1].Width := 50;
    G.Columns[1].Visible := True;
    G.Columns[0].Width := 200;
    G.Columns[2].Width := 60;
    G.Columns[2].FreezeSide := mfsRight;
    for I := 3 to G.Columns.Count - 1 do G.Columns[I].Visible := False;
    G.Options := G.Options + [mgoResizeColumns];
    G.EditingOptions.AllowFrozenColumnEditing := True;
    HBar.Position := 0; VBar.Position := 0;
    BeforeScroll := G.ScreenCell(2, G.ModelRowIndex(0));
    if (BeforeScroll.Right <> VBar.Left - G.Appearance.Border.Width) or
      (G.ColumnLeft(1) <> 24) then raise Exception.Create('both frozen edges are anchored');
    HBar.Position := 35;
    AfterScroll := G.ScreenCell(2, G.ModelRowIndex(0));
    CheckRect(AfterScroll, BeforeScroll);
    Expected := G.ClipCell(G.ScreenCell(0, G.ModelRowIndex(0)), 0);
    if (Expected.Left <> 74) or (Expected.Right <> BeforeScroll.Left) then
      raise Exception.Create('center cell is clipped between both frozen zones');
    G.ClickCell(BeforeScroll.Right - 10, BeforeScroll.Top + 5);
    if (G.SelectedColumn <> 2) or (HBar.Position <> 35) then
      raise Exception.Create('right frozen selection does not scroll');
    G.Navigate(VK_LEFT);
    if G.SelectedColumn <> 0 then raise Exception.Create('left from right frozen moves to center');
    G.Navigate(VK_END);
    if G.SelectedColumn <> 2 then raise Exception.Create('End reaches right frozen column');
    G.DragHeader(G.ColumnLeft(2) + 1, G.ColumnLeft(2) - 9);
    if (G.Columns[2].Width <> 70) or
      (G.ScreenCell(2, G.ModelRowIndex(0)).Right <> BeforeScroll.Right) then
      raise Exception.Create('right frozen resize keeps the right edge anchored');
    G.Columns[1].Width := 500;
    Expected := G.ClipCell(G.ScreenCell(2, G.ModelRowIndex(0)), 2);
    if (Expected.Right <> Expected.Left) or (HBar.PageSize < G.MinScrollableWidth) then
      raise Exception.Create('narrow layout gives priority to left and reserves center');
    G.Columns[0].MinWidth := 42;
    G.Columns[0].MaxWidth := 80;
    G.Columns[0].Width := 12;
    if G.Columns[0].Width <> 42 then raise Exception.Create('width clamps to minimum');
    G.Columns[0].Width := 400;
    if G.Columns[0].Width <> 80 then raise Exception.Create('width clamps to maximum');
    try
      G.Columns[0].MaxWidth := 20;
      raise Exception.Create('expected invalid width limit rejection');
    except
      on E: ERangeError do
        if G.Columns[0].MaxWidth <> 80 then raise Exception.Create('invalid maximum changes state');
    end;
    G.Columns[0].MinWidth := 80;
    G.BestFitColumn(0, mbfsAllRows, 0);
    if G.Columns[0].Width <> 80 then raise Exception.Create('auto-fit observes both limits');
    G.ClearFilters;
    G.ClearSort;
    G.Columns[0].DataType := mcdText;
    G.Columns[0].WordWrap := True;
    G.Columns[0].EditorKind := mcekMemo;
    G.Columns[0].AllowEmpty := False;
    G.Columns[1].Visible := False;
    G.Columns[2].Visible := False;
    G.Cell[0, 0].Value := 'First' + #13#10 + 'Second';
    Sel.LeftColumn := 0; Sel.RightColumn := 0;
    Sel.TopRow := 0; Sel.BottomRow := 0;
    G.Selection := Sel;
    VBar.Position := 0;
    G.BeginEdit;
    MemoEditor := nil;
    for I := 0 to G.ComponentCount - 1 do
      if G.Components[I] is TModernMemo then MemoEditor := TModernMemo(G.Components[I]);
    if (MemoEditor = nil) or not MemoEditor.Visible or
      (MemoEditor.Text <> 'First' + #10 + 'Second') then
      raise Exception.Create('multiline editor loads canonical line endings');
    G.CommitEdit;
    if MemoEditor.Visible or (G.Cell[0, 0].Value <> 'First' + #13#10 + 'Second') then
      raise Exception.Create('unchanged memo preserves raw line endings');
    G.BeginEdit;
    MemoEditor.Text := '';
    G.CommitEdit;
    if not MemoEditor.Visible then raise Exception.Create('memo respects AllowEmpty');
    MemoEditor.Text := 'Álvaro' + #10 + 'Second line';
    G.CommitEdit;
    if MemoEditor.Visible or (G.Cell[0, 0].Value <> 'Álvaro' + #10 + 'Second line') then
      raise Exception.Create('memo commit preserves newlines');
    G.BeginEdit;
    MemoEditor.Text := 'Discard';
    G.CancelEdit;
    if MemoEditor.Visible or (G.Cell[0, 0].Value <> 'Álvaro' + #10 + 'Second line') then
      raise Exception.Create('memo cancel preserves original value');
    WriteLn('PASS: editor defaults, streaming, clipping, scrolling and commits');
  finally G.Free; end;
end.
