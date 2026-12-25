program ModernGridHeaderEventsTest;

{$mode objfpc}{$H+}

uses Interfaces, Forms, Classes, SysUtils, Controls, ModernGrid;

type
  THeaderGrid = class(TModernGrid)
  public
    procedure Press(X: Integer);
    procedure Drag(X: Integer);
    procedure Release(X: Integer);
    procedure FitDivider(X: Integer);
  end;

  TObserver = class
    Clicks, Proposals, Completions, OldWidth, NewWidth: Integer;
    Veto, DeleteColumn, ReplaceWidth: Boolean;
    procedure ClickHeader(Sender: TObject; AColumn: Integer;
      AShift: TShiftState; var AllowSort: Boolean);
    procedure SizeHeader(Sender: TObject; AColumn: Integer;
      var AWidth: Integer; var Allow: Boolean);
    procedure SizedHeader(Sender: TObject; AColumn, AOldWidth, ANewWidth: Integer);
  end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then
    raise Exception.Create(Description);
end;

procedure THeaderGrid.Press(X: Integer);
begin
  MouseDown(mbLeft, [ssLeft], X, HeaderOptions.Height div 2);
end;

procedure THeaderGrid.Drag(X: Integer);
begin
  MouseMove([ssLeft], X, HeaderOptions.Height div 2);
end;

procedure THeaderGrid.Release(X: Integer);
begin
  MouseUp(mbLeft, [], X, HeaderOptions.Height div 2);
end;

procedure THeaderGrid.FitDivider(X: Integer);
begin
  Press(X);
  DblClick;
  Release(X);
end;

procedure TObserver.ClickHeader(Sender: TObject; AColumn: Integer;
  AShift: TShiftState; var AllowSort: Boolean);
begin
  Inc(Clicks);
  AllowSort := not Veto;
  if DeleteColumn then
    TModernGrid(Sender).Columns.Delete(AColumn);
end;

procedure TObserver.SizeHeader(Sender: TObject; AColumn: Integer;
  var AWidth: Integer; var Allow: Boolean);
begin
  Inc(Proposals);
  Allow := not Veto;
  if ReplaceWidth then
    AWidth := 500;
  if DeleteColumn then
    TModernGrid(Sender).Columns.Delete(AColumn);
end;

procedure TObserver.SizedHeader(Sender: TObject; AColumn, AOldWidth,
  ANewWidth: Integer);
begin
  Inc(Completions);
  OldWidth := AOldWidth;
  NewWidth := ANewWidth;
  Check(TModernGrid(Sender).Columns[AColumn].Width = ANewWidth,
    'Completion observes the committed width');
end;

var
  Grid: THeaderGrid;
  Observer: TObserver;
  Center, Divider, ProposalsBeforeFit: Integer;
begin
  try
    Observer := TObserver.Create;
    Observer.ReplaceWidth := True;
    try
      Grid := THeaderGrid.Create(nil);
      Grid.SetBounds(0, 0, 300, 180);
      Grid.Options := Grid.Options + [mgoResizeColumns];
      Grid.Columns.Add.Title := 'A title long enough to increase the width';
      Grid.Columns[0].Width := 60;
      Grid.Columns[0].MaxWidth := 120;
      Grid.Columns.Add.Title := 'Other';
      Grid.Columns[1].Width := 75;
      Grid.Rows.Add;
      Grid.OnHeaderClick := @Observer.ClickHeader;
      Grid.OnHeaderSizing := @Observer.SizeHeader;
      Grid.OnHeaderSized := @Observer.SizedHeader;
      Center := Grid.CellRect(0, 0).Left + 20;
      Divider := Grid.CellRect(0, 0).Right - 1;

      Grid.Press(Center);
      Grid.Release(Center);
      Check(Observer.Clicks = 1, 'Header click is independent of sorting');

      Grid.HeaderOptions.Sorting := True;
      Observer.Veto := True;
      Grid.Press(Center);
      Grid.Release(Center);
      Check(Grid.SortDirection = msdNone, 'Header click can veto sorting');
      Grid.Press(Divider);
      Grid.Drag(Divider + 20);
      Grid.Release(Divider + 20);
      Check((Observer.Proposals = 1) and (Observer.Completions = 0) and
        (Grid.Columns[0].Width = 60), 'Veto leaves width unchanged');

      Observer.Veto := False;
      Grid.Press(Center);
      Grid.Release(Center);
      Check(Grid.SortDirection = msdAscending, 'Accepted header click sorts');
      Grid.Press(Divider);
      Grid.Drag(Divider + 20);
      Check((Grid.Columns[0].Width = 120) and (Observer.Completions = 0),
        'Drag clamps the replacement width and defers completion');
      Grid.Release(Divider + 20);
      Check((Observer.Clicks = 3) and (Observer.Completions = 1) and
        (Observer.OldWidth = 60) and (Observer.NewWidth = 120),
        'Divider drag emits one resize completion and no click');

      Grid.Columns[0].Width := 60;
      Grid.FitDivider(Divider);
      Check((Observer.Completions = 2) and (Grid.Columns[0].Width = 120),
        'Double-click best fit passes through resize events');
      Grid.Columns[0].Width := 60;
      ProposalsBeforeFit := Observer.Proposals;
      Grid.BestFitColumn(0);
      Check((Observer.Proposals = ProposalsBeforeFit) and (Observer.Completions = 2),
        'Programmatic best fit is independent of header events');
      Grid.Columns[0].Width := 60;

      Observer.ReplaceWidth := False;
      Grid.Press(Divider);
      Grid.Drag(Divider + 20);
      Grid.Drag(Divider);
      Grid.Release(Divider);
      Check((Grid.Columns[0].Width = 60) and (Observer.Completions = 2),
        'A drag that returns to the original width has no completion');

      Observer.DeleteColumn := True;
      Grid.Press(Divider);
      Grid.Drag(Divider + 20);
      Grid.Drag(Divider + 30);
      Grid.Release(Divider + 30);
      Check((Grid.Columns.Count = 1) and (Grid.Columns[0].Width = 75) and
        (Observer.Completions = 2), 'Deleting the resize target leaves its neighbor alone');

      Grid.ClearSort;
      Grid.Press(Center);
      Grid.Release(Center);
      Check((Grid.Columns.Count = 0) and (Grid.SortDirection = msdNone),
        'Deleting the clicked column prevents the default sort');
      WriteLn('Header events passed');
    finally
      Grid.Free;
      Observer.Free;
    end;
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      DumpExceptionBackTrace(StdErr);
      Halt(1);
    end;
  end;
end.
