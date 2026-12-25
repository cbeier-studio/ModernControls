unit ModernChoiceGroup;

{$mode objfpc}{$H+}

interface

uses Classes, Types, Controls, ModernGroupBox;

type
  TCustomModernChoiceGroup = class(TModernGroupBox)
  private
    FItems: TStringList;
    FOptions: array of TWinControl;
    FColumns, FPadding, FColumnSpacing, FRowSpacing: Integer;
    FUpdatingItems: Boolean;
    function GetItems: TStrings;
    procedure SetItems(AValue: TStrings);
    function GetOption(Index: Integer): TWinControl;
    function GetOptionCount: Integer;
    procedure SetColumns(AValue: Integer);
    procedure SetSpacing(Index: Integer; AValue: Integer);
    function GetSpacing(Index: Integer): Integer;
    procedure UpdateOptions;
    procedure GetOptionGrid(out ColCount, RowsInColumn: Integer);
  protected
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure AlignControls(AControl: TControl;
      var RemainingClientRect: TRect); override;
    class function GetControlClassDefaultSize: TSize; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure ItemsChanged(Sender: TObject); virtual;
    function CreateOption: TWinControl; virtual; abstract;
    procedure SyncOptions; virtual;
    function IndexOfOption(Sender: TObject): Integer;
    property OptionCount: Integer read GetOptionCount;
    property Options[Index: Integer]: TWinControl read GetOption;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property BiDiMode;
    property ParentBiDiMode;
    property Items: TStrings read GetItems write SetItems;
    property Columns: Integer read FColumns write SetColumns default 1;
    property Padding: Integer index 0 read GetSpacing write SetSpacing default 8;
    property ColumnSpacing: Integer index 1 read GetSpacing write SetSpacing default 8;
    property RowSpacing: Integer index 2 read GetSpacing write SetSpacing default 4;
  end;

implementation

uses Graphics, Math, SysUtils, LCLType;

type
  TOptionAccess = class(TWinControl);

constructor TCustomModernChoiceGroup.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := (ControlStyle - [csAcceptsControls]) +
    [csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop];
  FColumns := 1;
  FPadding := 8;
  FColumnSpacing := 8;
  FRowSpacing := 4;
  FItems := TStringList.Create;
  FItems.OnChange := @ItemsChanged;
end;

destructor TCustomModernChoiceGroup.Destroy;
begin
  FreeAndNil(FItems);
  inherited Destroy;
end;

class function TCustomModernChoiceGroup.GetControlClassDefaultSize: TSize;
begin
  Result := Size(240, 144);
end;

function TCustomModernChoiceGroup.GetItems: TStrings;
begin
  Result := FItems;
end;

procedure TCustomModernChoiceGroup.SetItems(AValue: TStrings);
begin
  FItems.Assign(AValue);
end;

function TCustomModernChoiceGroup.GetOption(Index: Integer): TWinControl;
begin
  if (Index < 0) or (Index >= OptionCount) then
    raise EListError.CreateFmt('Option index %d is out of bounds.', [Index]);
  Result := FOptions[Index];
end;

function TCustomModernChoiceGroup.GetOptionCount: Integer;
begin
  Result := Length(FOptions);
end;

function TCustomModernChoiceGroup.IndexOfOption(Sender: TObject): Integer;
var
  I: Integer;
begin
  for I := 0 to OptionCount - 1 do
    if FOptions[I] = Sender then Exit(I);
  Result := -1;
end;

procedure TCustomModernChoiceGroup.SetColumns(AValue: Integer);
begin
  AValue := Max(1, AValue);
  if FColumns = AValue then Exit;
  FColumns := AValue;
  InvalidatePreferredSize;
  Realign;
end;

function TCustomModernChoiceGroup.GetSpacing(Index: Integer): Integer;
begin
  case Index of
    0: Result := FPadding;
    1: Result := FColumnSpacing;
    else Result := FRowSpacing;
  end;
end;

procedure TCustomModernChoiceGroup.SetSpacing(Index: Integer; AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, High(SmallInt));
  if GetSpacing(Index) = AValue then Exit;
  case Index of
    0: FPadding := AValue;
    1: FColumnSpacing := AValue;
    2: FRowSpacing := AValue;
  end;
  InvalidatePreferredSize;
  Realign;
end;

procedure TCustomModernChoiceGroup.Loaded;
begin
  inherited Loaded;
  UpdateOptions;
end;

procedure TCustomModernChoiceGroup.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  if Root <> Self then
    inherited GetChildren(Proc, Root)
  else
    for I := 0 to ControlCount - 1 do
      if (Controls[I].Owner = Root) and (IndexOfOption(Controls[I]) < 0) then
        Proc(Controls[I]);
end;

procedure TCustomModernChoiceGroup.ItemsChanged(Sender: TObject);
begin
  if not (csLoading in ComponentState) then UpdateOptions;
end;

procedure TCustomModernChoiceGroup.SyncOptions;
begin
end;

procedure TCustomModernChoiceGroup.UpdateOptions;
var
  I: Integer;
  Option: TWinControl;
begin
  FUpdatingItems := True;
  DisableAlign;
  try
    while OptionCount > Items.Count do
    begin
      Option := FOptions[High(FOptions)];
      SetLength(FOptions, High(FOptions));
      Option.Free;
    end;
    for I := OptionCount to Items.Count - 1 do
    begin
      Option := CreateOption;
      try
        Option.ControlStyle := Option.ControlStyle + [csNoDesignSelectable];
        Option.Parent := Self;
        SetLength(FOptions, I + 1);
        FOptions[I] := Option;
      except
        Option.Free;
        raise;
      end;
    end;
    for I := 0 to OptionCount - 1 do
      TOptionAccess(FOptions[I]).Caption := Items[I];
    SyncOptions;
    InvalidatePreferredSize;
  finally
    FUpdatingItems := False;
    EnableAlign;
  end;
  Realign;
end;

procedure TCustomModernChoiceGroup.GetOptionGrid(out ColCount, RowsInColumn: Integer);
begin
  ColCount := Max(1, Min(Columns, OptionCount));
  RowsInColumn := (OptionCount + ColCount - 1) div ColCount;
end;

procedure TCustomModernChoiceGroup.CalculatePreferredSize(var PreferredWidth,
  PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  Measure: TBitmap;
  TextSize, Margins: TSize;
  I, ColCount, RowsInColumn, RowHeight, LabelWidth, HeaderWidth: Integer;
begin
  if FItems = nil then
  begin
    inherited CalculatePreferredSize(PreferredWidth, PreferredHeight, WithThemeSpace);
    Exit;
  end;
  // The child bounds are the result of alignment and must not feed back into sizing.
  GetOptionGrid(ColCount, RowsInColumn);
  Margins := ContentMargins;
  RowHeight := Scale96ToFont(24);
  LabelWidth := 0;
  HeaderWidth := 0;
  Measure := TBitmap.Create;
  try
    Measure.SetSize(1, 1);
    Measure.Canvas.Font.Assign(Font);
    for I := 0 to Items.Count - 1 do
    begin
      TextSize := Measure.Canvas.TextExtent(Items[I]);
      LabelWidth := Max(LabelWidth, TextSize.cx);
      RowHeight := Max(RowHeight, TextSize.cy + Scale96ToFont(4));
    end;
    if Caption <> '' then
    begin
      Measure.Canvas.Font.Assign(HeaderFont);
      HeaderWidth := Measure.Canvas.TextWidth(Caption) + 2 * Scale96ToFont(12);
    end;
  finally
    Measure.Free;
  end;

  PreferredWidth := Margins.cx + Max(HeaderWidth,
    ColCount * (LabelWidth + Scale96ToFont(32)) +
    (ColCount - 1) * Scale96ToFont(ColumnSpacing) + 2 * Scale96ToFont(Padding));
  PreferredHeight := Margins.cy + RowsInColumn * RowHeight +
    Max(0, RowsInColumn - 1) * Scale96ToFont(RowSpacing) + 2 * Scale96ToFont(Padding);
end;

procedure TCustomModernChoiceGroup.AlignControls(AControl: TControl;
  var RemainingClientRect: TRect);
var
  Area: TRect;
  I, ColCount, RowCount, ExtraRows, RowsInColumn, Col, Row, VisualCol: Integer;
  Pad, VerticalPad, VerticalSlack, MinRowHeight, GapX, GapY, SpaceX, SpaceY: Integer;
  X, Y, CellWidth, CellHeight: Integer;
begin
  inherited AlignControls(AControl, RemainingClientRect);
  if FUpdatingItems or (OptionCount = 0) or
    ([csLoading, csDestroying] * ComponentState <> []) then Exit;

  GetAdjustedLogicalClientRect(Area);
  GetOptionGrid(ColCount, RowsInColumn);
  RowCount := OptionCount div ColCount;
  ExtraRows := OptionCount mod ColCount;

  // Keep as much height as possible for the indicators and captions.
  MinRowHeight := Max(Scale96ToFont(16), Abs(Font.Height));
  VerticalSlack := Max(0, Area.Height - RowsInColumn * MinRowHeight);
  Pad := Scale96ToFont(Padding);
  VerticalPad := Min(Pad, VerticalSlack div 2);
  InflateRect(Area, -Min(Pad, Area.Width div 2), -VerticalPad);
  GapX := Min(Scale96ToFont(ColumnSpacing), Max(0, Area.Width div ColCount - 1));
  GapY := Min(Scale96ToFont(RowSpacing),
    (VerticalSlack - 2 * VerticalPad) div Max(1, RowsInColumn - 1));
  SpaceX := Area.Width - (ColCount - 1) * GapX;
  SpaceY := Area.Height - (RowsInColumn - 1) * GapY;
  Col := 0;
  Row := 0;
  for I := 0 to OptionCount - 1 do
  begin
    VisualCol := Col;
    if UseRightToLeftAlignment then VisualCol := ColCount - 1 - Col;
    X := MulDiv(VisualCol, SpaceX, ColCount);
    Y := MulDiv(Row, SpaceY, RowsInColumn);
    CellWidth := MulDiv(VisualCol + 1, SpaceX, ColCount) - X;
    CellHeight := MulDiv(Row + 1, SpaceY, RowsInColumn) - Y;
    FOptions[I].SetBounds(Area.Left + X + VisualCol * GapX,
      Area.Top + Y + Row * GapY, CellWidth, CellHeight);
    Inc(Row);
    if Row = RowCount + Ord(Col < ExtraRows) then
    begin
      Row := 0;
      Inc(Col);
    end;
  end;
end;

end.
