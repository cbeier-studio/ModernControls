program ModernGridCheckboxStateTest;

{$mode objfpc}{$H+}

uses Interfaces, Classes, Controls, Forms, Graphics, LCLType, StdCtrls, SysUtils,
  ModernGrid;

type
  TCheckGrid = class(TModernGrid)
  public
    procedure Render(Bitmap: TBitmap);
    procedure ToggleBySpace;
    procedure ClickCell;
  end;

  TObserver = class
    DefaultState, OverrideState: TCheckBoxState;
    OverrideEnabled, Veto, DeleteRow, DeleteAfterEdit: Boolean;
    Calls, Edited, Toggled: Integer;
    RawValue, Candidate, OldValue, NewValue: string;
    procedure GetState(Sender: TObject; AColumn, ARow: Integer;
      const AValue: string; var AState: TCheckBoxState);
    procedure Validate(Sender: TObject; AColumn, ARow: Integer;
      var AValue: string; var Accept: Boolean);
    procedure CellEdited(Sender: TObject; AColumn, ARow: Integer; const AValue: string);
    procedure CheckboxToggled(Sender: TObject; AColumn, ARow: Integer;
      const AOldValue, ANewValue: string);
  end;

procedure Check(Condition: Boolean; const Failure: string);
begin
  if not Condition then
    raise Exception.Create(Failure);
end;

procedure TCheckGrid.Render(Bitmap: TBitmap);
begin
  Bitmap.SetSize(Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TCheckGrid.ToggleBySpace;
var
  Key: Word;
begin
  Key := VK_SPACE;
  KeyDown(Key, []);
end;

procedure TCheckGrid.ClickCell;
var
  Bounds: TRect;
  X, Y: Integer;
begin
  Bounds := CellRect(0, 0);
  X := (Bounds.Left + Bounds.Right) div 2;
  Y := (Bounds.Top + Bounds.Bottom) div 2;
  MouseDown(mbLeft, [ssLeft], X, Y);
  MouseUp(mbLeft, [], X, Y);
end;

procedure TObserver.GetState(Sender: TObject; AColumn, ARow: Integer;
  const AValue: string; var AState: TCheckBoxState);
begin
  Check((AColumn = 0) and (ARow = 0), 'Query uses model indexes');
  Inc(Calls);
  RawValue := AValue;
  DefaultState := AState;
  if OverrideEnabled then
    AState := OverrideState;
  if DeleteRow then
    TModernGrid(Sender).Rows.Delete(ARow);
end;

procedure TObserver.Validate(Sender: TObject; AColumn, ARow: Integer;
  var AValue: string; var Accept: Boolean);
begin
  Candidate := AValue;
  Accept := not Veto;
end;

procedure TObserver.CellEdited(Sender: TObject; AColumn, ARow: Integer;
  const AValue: string);
begin
  Inc(Edited);
  if DeleteAfterEdit then
    TModernGrid(Sender).DeleteRow(ARow);
end;

procedure TObserver.CheckboxToggled(Sender: TObject; AColumn, ARow: Integer;
  const AOldValue, ANewValue: string);
begin
  Inc(Toggled);
  Check((AColumn = 0) and (ARow = 0) and (Toggled = Edited) and
    (TModernGrid(Sender).Cells[AColumn, ARow] = ANewValue),
    'Checkbox event follows CellEdited and sees the committed value');
  OldValue := AOldValue;
  NewValue := ANewValue;
  TCheckGrid(Sender).ToggleBySpace;
end;

procedure CheckRenderedStates(Grid: TCheckGrid; Host: TCustomDesignControl;
  Observer: TObserver; Bitmap: TBitmap);
const
  Scales: array[0..2] of Integer = (96, 144, 192);
var
  Samples: array[TCheckBoxState, -4..4, -4..4] of TColor;
  Bounds: TRect;
  State: TCheckBoxState;
  PPI, X, Y, CenterX, CenterY: Integer;
begin
  for PPI in Scales do
  begin
    Host.PixelsPerInch := PPI;
    Grid.Font.PixelsPerInch := PPI;
    Bounds := Grid.CellRect(0, 0);
    CenterX := (Bounds.Left + Bounds.Right) div 2;
    CenterY := (Bounds.Top + Bounds.Bottom) div 2;
    for State := Low(TCheckBoxState) to High(TCheckBoxState) do
    begin
      Observer.OverrideState := State;
      Grid.Render(Bitmap);
      for Y := -4 to 4 do
        for X := -4 to 4 do
          Samples[State, X, Y] := Bitmap.Canvas.Pixels[CenterX + X, CenterY + Y];
    end;
    Check(not CompareMem(@Samples[cbChecked], @Samples[cbUnchecked], SizeOf(Samples[cbChecked])) and
      not CompareMem(@Samples[cbChecked], @Samples[cbGrayed], SizeOf(Samples[cbChecked])) and
      not CompareMem(@Samples[cbGrayed], @Samples[cbUnchecked], SizeOf(Samples[cbGrayed])),
      Format('The three checkbox states paint differently at %d DPI', [PPI]));
  end;
  Host.PixelsPerInch := 96;
  Grid.Font.PixelsPerInch := 96;
end;

var
  Host: TCustomDesignControl;
  Grid: TCheckGrid;
  Observer: TObserver;
  Bitmap: TBitmap;
  Range: TModernGridSelection;
begin
  Host := TCustomDesignControl.Create(nil);
  Grid := TCheckGrid.Create(Host);
  Observer := TObserver.Create;
  Bitmap := TBitmap.Create;
  try
    Grid.Parent := Host;
    Grid.SetBounds(0, 0, 300, 180);
    Grid.Options := Grid.Options + [mgoEditing];
    Grid.Columns.Add.DataType := mcdBoolean;
    Grid.Rows.Add;
    Grid.Cells[0, 0] := 'legacy-marked';
    Grid.OnGetCheckboxState := @Observer.GetState;
    Grid.OnValidateEdit := @Observer.Validate;
    Grid.OnCellEdited := @Observer.CellEdited;
    Grid.OnCheckboxToggled := @Observer.CheckboxToggled;

    Observer.OverrideEnabled := True;
    CheckRenderedStates(Grid, Host, Observer, Bitmap);
    Observer.Calls := 0;
    Observer.OverrideState := cbChecked;
    Grid.Render(Bitmap);
    Check((Observer.Calls = 1) and (Observer.DefaultState = cbGrayed) and
      (Observer.RawValue = 'legacy-marked') and (Grid.Cells[0, 0] = 'legacy-marked'),
      'Painting resolves legacy state without changing storage');
    Grid.ClickCell;
    Check((Grid.Cells[0, 0] = 'false') and (Observer.Edited = 1) and (Observer.Toggled = 1) and
      (Observer.OldValue = 'legacy-marked') and (Observer.NewValue = 'false'),
      'Click turns the displayed checked state off');

    Observer.OverrideState := cbGrayed;
    Observer.Veto := True;
    Grid.ToggleBySpace;
    Check((Observer.Candidate = 'true') and (Grid.Cells[0, 0] = 'false') and
      (Observer.Edited = 1) and (Observer.Toggled = 1), 'Mixed state proposes true and honors validation veto');

    Observer.Veto := False;
    Observer.OverrideState := cbUnchecked;
    Grid.ToggleBySpace;
    Check((Grid.Cells[0, 0] = 'true') and (Observer.Edited = 2) and (Observer.Toggled = 2),
      'Space turns the displayed unchecked state on');
    Grid.ToggleBySpace;
    Check((Observer.Edited = 2) and (Observer.Toggled = 2), 'Matching canonical value does not emit a change');

    Observer.OverrideEnabled := False;
    Grid.Render(Bitmap);
    Check(Observer.DefaultState = cbChecked, 'True defaults to checked');
    Grid.ToggleBySpace;
    Grid.Render(Bitmap);
    Check(Observer.DefaultState = cbUnchecked, 'False defaults to unchecked');
    Grid.Cells[0, 0] := '';
    Grid.Render(Bitmap);
    Check(Observer.DefaultState = cbGrayed, 'Empty storage defaults to mixed');

    Observer.DeleteRow := True;
    Grid.ToggleBySpace;
    Check((Grid.RowCount = 0) and (Observer.Edited = 3),
      'Mutation in the state query cancels the pending toggle');
    Grid.Rows.Add;
    Grid.Render(Bitmap);
    Check(Grid.RowCount = 0, 'Painting stops if a state callback deletes the row');

    Observer.DeleteRow := False;
    Grid.RowCount := 2;
    Grid.Options := Grid.Options + [mgoRowCheckBoxes];
    Check(Grid.SetRowChecked(0, True) and (Observer.Toggled = 3),
      'Independent row checkboxes do not emit the cell event');
    FillChar(Range, SizeOf(Range), 0);
    Grid.Selection := Range;
    Observer.DeleteAfterEdit := True;
    Grid.ToggleBySpace;
    Check((Grid.RowCount = 1) and (Observer.Edited = 4) and (Observer.Toggled = 3),
      'Deleting the target during CellEdited suppresses a stale checkbox event');

    WriteLn('PASS: checkbox painting, toggle, validation and mutation');
  finally
    Bitmap.Free;
    Observer.Free;
    Host.Free;
  end;
end.
