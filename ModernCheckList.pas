unit ModernCheckList;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Controls, Graphics, StdCtrls, LCLType,
  ModernThemeManager, ModernListBox, ModernEdit;

type
  TModernCheckListPadding = class(TModernEditPadding)
  published
    property Left default 0;
    property Top default 0;
    property Right default 0;
    property Bottom default 0;
  end;

  TModernCheckListClickEvent = procedure(Sender: TObject; Index: Integer) of object;
  TModernCheckListChangingEvent = procedure(Sender: TObject; Index: Integer;
    NewState: TCheckBoxState; var Allow: Boolean) of object;
  TModernCheckListIndexArray = array of Integer;

  TModernCheckList = class(TModernListBox)
  private
    FAllowGrayed: Boolean;
    FCheckOnClick: Boolean;
    FReadOnly: Boolean;
    FChangingCheck: Boolean;
    FCheckBoxSize: Integer;
    FCheckBoxSpacing: Integer;
    FCheckBoxCornerRadius: Integer;
    FCheckBoxColor: TColor;
    FCheckBoxBorderColor: TColor;
    FCheckBoxCheckedColor: TColor;
    FCheckBoxMarkColor: TColor;
    FHeaderBackgroundColor: TColor;
    FHeaderColor: TColor;
    FCheckedItems: TStringList;
    FCheckedItemsDirty: Boolean;
    FPadding: TModernCheckListPadding;
    FOnClickCheck: TNotifyEvent;
    FOnItemCheck: TModernCheckListClickEvent;
    FOnCheckChanging: TModernCheckListChangingEvent;
    procedure CheckItemIndex(AIndex: Integer);
    function GetChecked(AIndex: Integer): Boolean;
    procedure SetChecked(AIndex: Integer; AValue: Boolean);
    function GetState(AIndex: Integer): TCheckBoxState;
    procedure SetState(AIndex: Integer; AValue: TCheckBoxState);
    function GetItemEnabled(AIndex: Integer): Boolean;
    procedure SetItemEnabled(AIndex: Integer; AValue: Boolean);
    function GetHeader(AIndex: Integer): Boolean;
    procedure SetHeader(AIndex: Integer; AValue: Boolean);
    function GetCheckedCount: Integer;
    function GetCheckedItemsList: TStrings;
    procedure RebuildCheckedItems;
    procedure SetCheckBoxSize(AValue: Integer);
    procedure SetCheckBoxSpacing(AValue: Integer);
    procedure SetCheckBoxCornerRadius(AValue: Integer);
    function GetAppearanceColor(Index: Integer): TColor;
    procedure SetAppearanceColor(Index: Integer; AValue: TColor);
    procedure SetPadding(Value: TModernCheckListPadding);
    procedure PaddingChanged(Sender: TObject);
    function ComputeCheckBoxRect(const ContentBounds: TRect; RightToLeft: Boolean): TRect;
    function IsPointInCheckBox(AIndex: Integer; const Position: TPoint): Boolean;
    procedure PaintCheckBox(AIndex: Integer; const ContentBounds: TRect;
      RowSelected, BoxEnabled: Boolean);
    procedure ToggleItemByUser(AIndex: Integer);
    function HasCustomStates: Boolean;
    function HasCustomFlags: Boolean;
    procedure ReadData(Stream: TStream);
    procedure WriteData(Stream: TStream);
    procedure ReadFlags(Stream: TStream);
    procedure WriteFlags(Stream: TStream);
  protected
    function CreateItems: TStringList; override;
    function RowHeight: Integer; override;
    function IsItemEnabled(Index: Integer): Boolean; override;
    function ItemPrefixWidth: Integer; override;
    function ItemInsets: TRect; override;
    procedure PaintItemPrefix(Index: Integer; var TextBounds: TRect); override;
    procedure PaintItem(Index: Integer; const ARect: TRect; AState: TOwnerDrawState;
      const TextStyle: TTextStyle); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function HandleSpaceKey(Shift: TShiftState): Boolean; override;
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
    procedure ItemsDidChange; override;
    procedure DefineProperties(Filer: TFiler); override;
    function CanToggleItem(AIndex: Integer): Boolean; virtual;
    function NextCheckState(ACurrent: TCheckBoxState): TCheckBoxState; virtual;
    procedure ClickCheck; virtual;
    procedure DoItemCheck(AIndex: Integer); virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Toggle(AIndex: Integer);
    procedure CheckAll(AState: TCheckBoxState; aAllowGrayed: Boolean = True;
      aAllowDisabled: Boolean = True);
    procedure UncheckAll;
    procedure Exchange(AIndex1, AIndex2: Integer);
    function CheckBoxRect(AIndex: Integer): TRect;
    function CheckWidth: Integer;
    function CheckedIndices(IncludeGrayed: Boolean = False): TModernCheckListIndexArray;
    procedure GetCheckedItems(Destination: TStrings; IncludeGrayed: Boolean = False);
    property Checked[AIndex: Integer]: Boolean read GetChecked write SetChecked;
    property State[AIndex: Integer]: TCheckBoxState read GetState write SetState;
    property ItemEnabled[AIndex: Integer]: Boolean read GetItemEnabled write SetItemEnabled;
    property Header[AIndex: Integer]: Boolean read GetHeader write SetHeader;
    property CheckedCount: Integer read GetCheckedCount;
    property CheckedItems: TStrings read GetCheckedItemsList;
  published
    property AllowGrayed: Boolean read FAllowGrayed write FAllowGrayed default False;
    property CheckOnClick: Boolean read FCheckOnClick write FCheckOnClick default False;
    property ReadOnly: Boolean read FReadOnly write FReadOnly default False;
    property Padding: TModernCheckListPadding read FPadding write SetPadding;
    property CheckBoxSize: Integer read FCheckBoxSize write SetCheckBoxSize default 16;
    property CheckBoxSpacing: Integer read FCheckBoxSpacing write SetCheckBoxSpacing default 8;
    property CheckBoxCornerRadius: Integer read FCheckBoxCornerRadius write SetCheckBoxCornerRadius default 4;
    property CheckBoxColor: TColor index 0 read GetAppearanceColor write SetAppearanceColor default clWindow;
    property CheckBoxBorderColor: TColor index 1 read GetAppearanceColor write SetAppearanceColor default clBtnShadow;
    property CheckBoxCheckedColor: TColor index 2 read GetAppearanceColor write SetAppearanceColor default clHighlight;
    property CheckBoxMarkColor: TColor index 3 read GetAppearanceColor write SetAppearanceColor default clHighlightText;
    property HeaderBackgroundColor: TColor index 4 read GetAppearanceColor write SetAppearanceColor default clInfoBk;
    property HeaderColor: TColor index 5 read GetAppearanceColor write SetAppearanceColor default clInfoText;
    property OnClickCheck: TNotifyEvent read FOnClickCheck write FOnClickCheck;
    property OnItemCheck: TModernCheckListClickEvent read FOnItemCheck write FOnItemCheck;
    property OnCheckChanging: TModernCheckListChangingEvent read FOnCheckChanging write FOnCheckChanging;
  end;

implementation

uses
  SysUtils, Math, RTLConsts, ModernCheckBox;

type
  TModernCheckItemData = record
    State: TCheckBoxState;
    Enabled: Boolean;
    Header: Boolean;
  end;

  TModernCheckListStrings = class(TStringList)
  private
    FMeta: array of TModernCheckItemData;
    class function DefaultMeta: TModernCheckItemData; static;
    procedure InsertMeta(Index: Integer; const Data: TModernCheckItemData);
    procedure DeleteMeta(Index: Integer);
    procedure SwapMeta(Index1, Index2: Integer);
  protected
    procedure InsertItem(Index: Integer; const S: string; O: TObject); override;
    procedure ExchangeItems(Index1, Index2: Integer); override;
  public
    procedure Clear; override;
    procedure Delete(Index: Integer); override;
    procedure Exchange(Index1, Index2: Integer); override;
    procedure Move(CurIndex, NewIndex: Integer); override;
    procedure Assign(Source: TPersistent); override;
  end;

const
  ItemFlagDisabled = 1;
  ItemFlagHeader   = 2;

{ TModernCheckListStrings }

class function TModernCheckListStrings.DefaultMeta: TModernCheckItemData;
begin
  Result.State := cbUnchecked;
  Result.Enabled := True;
  Result.Header := False;
end;

procedure TModernCheckListStrings.InsertMeta(Index: Integer; const Data: TModernCheckItemData);
var
  OldLen, I: Integer;
begin
  OldLen := Length(FMeta);
  SetLength(FMeta, OldLen + 1);
  for I := OldLen downto Index + 1 do
    FMeta[I] := FMeta[I - 1];
  FMeta[Index] := Data;
end;

procedure TModernCheckListStrings.DeleteMeta(Index: Integer);
var
  LastIdx, I: Integer;
begin
  LastIdx := High(FMeta);
  if (Index < 0) or (Index > LastIdx) then
    Exit;
  for I := Index to LastIdx - 1 do
    FMeta[I] := FMeta[I + 1];
  SetLength(FMeta, LastIdx);
end;

procedure TModernCheckListStrings.SwapMeta(Index1, Index2: Integer);
var
  Temp: TModernCheckItemData;
begin
  if (Index1 = Index2) or (Index1 < 0) or (Index2 < 0) or
     (Index1 >= Length(FMeta)) or (Index2 >= Length(FMeta)) then
    Exit;
  Temp := FMeta[Index1];
  FMeta[Index1] := FMeta[Index2];
  FMeta[Index2] := Temp;
end;

procedure TModernCheckListStrings.InsertItem(Index: Integer; const S: string; O: TObject);
begin
  BeginUpdate;
  try
    inherited InsertItem(Index, S, O);
    InsertMeta(Index, DefaultMeta);
  finally
    EndUpdate;
  end;
end;

procedure TModernCheckListStrings.Delete(Index: Integer);
begin
  BeginUpdate;
  try
    inherited Delete(Index);
    DeleteMeta(Index);
  finally
    EndUpdate;
  end;
end;

procedure TModernCheckListStrings.Clear;
begin
  if Count = 0 then
    Exit;
  BeginUpdate;
  try
    inherited Clear;
    SetLength(FMeta, 0);
  finally
    EndUpdate;
  end;
end;

procedure TModernCheckListStrings.Exchange(Index1, Index2: Integer);
begin
  BeginUpdate;
  try
    inherited Exchange(Index1, Index2);
    SwapMeta(Index1, Index2);
  finally
    EndUpdate;
  end;
end;

procedure TModernCheckListStrings.ExchangeItems(Index1, Index2: Integer);
begin
  inherited ExchangeItems(Index1, Index2);
  SwapMeta(Index1, Index2);
end;

procedure TModernCheckListStrings.Move(CurIndex, NewIndex: Integer);
var
  Saved: TModernCheckItemData;
begin
  if CurIndex = NewIndex then
    Exit;
  if (CurIndex < 0) or (CurIndex >= Count) then
    Error(SListIndexError, CurIndex);
  if (NewIndex < 0) or (NewIndex >= Count) then
    Error(SListIndexError, NewIndex);
  Saved := FMeta[CurIndex];
  BeginUpdate;
  try
    inherited Move(CurIndex, NewIndex);
    FMeta[NewIndex] := Saved;
  finally
    EndUpdate;
  end;
end;

procedure TModernCheckListStrings.Assign(Source: TPersistent);
var
  Src: TModernCheckListStrings;
  I, PrevCount, Idx: Integer;
begin
  if Source is TModernCheckListStrings then
  begin
    Src := TModernCheckListStrings(Source);
    if Src = Self then
      Exit;
    BeginUpdate;
    try
      Clear;
      for I := 0 to Src.Count - 1 do
      begin
        PrevCount := Count;
        Idx := AddObject(Src[I], Src.Objects[I]);
        if (Count > PrevCount) and (Idx >= 0) and (Idx < Length(FMeta)) then
          FMeta[Idx] := Src.FMeta[I];
      end;
    finally
      EndUpdate;
    end;
    Exit;
  end;
  inherited Assign(Source);
end;

{ TModernCheckList }

constructor TModernCheckList.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPadding := TModernCheckListPadding.Create(@PaddingChanged, 0, 0);
  FCheckBoxSize := 16;
  FCheckBoxSpacing := 8;
  FCheckBoxCornerRadius := 4;
  FCheckBoxColor := clWindow;
  FCheckBoxBorderColor := clBtnShadow;
  FCheckBoxCheckedColor := clHighlight;
  FCheckBoxMarkColor := clHighlightText;
  FHeaderBackgroundColor := clInfoBk;
  FHeaderColor := clInfoText;
  FCheckedItems := TStringList.Create;
  FCheckedItemsDirty := True;
  InvalidateMeasurements;
end;

destructor TModernCheckList.Destroy;
begin
  FreeAndNil(FPadding);
  FreeAndNil(FCheckedItems);
  inherited Destroy;
end;

procedure TModernCheckList.SetPadding(Value: TModernCheckListPadding);
begin
  if Value <> nil then FPadding.Assign(Value);
end;

procedure TModernCheckList.PaddingChanged(Sender: TObject);
begin
  InvalidateMeasurements;
end;

function TModernCheckList.ItemInsets: TRect;
begin
  Result := inherited ItemInsets;
  if FPadding = nil then Exit;
  Result := Rect(Scale96ToFont(FPadding.Left), Scale96ToFont(FPadding.Top),
    Scale96ToFont(FPadding.Right), Scale96ToFont(FPadding.Bottom));
end;

function TModernCheckList.CreateItems: TStringList;
begin
  Result := TModernCheckListStrings.Create;
end;

procedure TModernCheckList.CheckItemIndex(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= Count) then
    raise EListError.CreateFmt(SListIndexError, [AIndex]);
end;

function TModernCheckList.GetChecked(AIndex: Integer): Boolean;
var
  List: TModernCheckListStrings;
begin
  CheckItemIndex(AIndex);
  List := TModernCheckListStrings(Items);
  Result := (not List.FMeta[AIndex].Header) and (List.FMeta[AIndex].State = cbChecked);
end;

procedure TModernCheckList.SetChecked(AIndex: Integer; AValue: Boolean);
begin
  if AValue then
    SetState(AIndex, cbChecked)
  else
    SetState(AIndex, cbUnchecked);
end;

function TModernCheckList.GetState(AIndex: Integer): TCheckBoxState;
var
  List: TModernCheckListStrings;
begin
  CheckItemIndex(AIndex);
  List := TModernCheckListStrings(Items);
  if List.FMeta[AIndex].Header then
    Exit(cbUnchecked);
  Result := List.FMeta[AIndex].State;
end;

procedure TModernCheckList.SetState(AIndex: Integer; AValue: TCheckBoxState);
var
  List: TModernCheckListStrings;
begin
  CheckItemIndex(AIndex);
  List := TModernCheckListStrings(Items);
  if List.FMeta[AIndex].Header then
    AValue := cbUnchecked;
  if List.FMeta[AIndex].State = AValue then
    Exit;
  List.FMeta[AIndex].State := AValue;
  FCheckedItemsDirty := True;
  Invalidate;
end;

function TModernCheckList.GetItemEnabled(AIndex: Integer): Boolean;
begin
  CheckItemIndex(AIndex);
  Result := TModernCheckListStrings(Items).FMeta[AIndex].Enabled;
end;

procedure TModernCheckList.SetItemEnabled(AIndex: Integer; AValue: Boolean);
var
  List: TModernCheckListStrings;
begin
  CheckItemIndex(AIndex);
  List := TModernCheckListStrings(Items);
  if List.FMeta[AIndex].Enabled = AValue then
    Exit;
  List.FMeta[AIndex].Enabled := AValue;
  Invalidate;
end;

function TModernCheckList.GetHeader(AIndex: Integer): Boolean;
begin
  CheckItemIndex(AIndex);
  Result := TModernCheckListStrings(Items).FMeta[AIndex].Header;
end;

procedure TModernCheckList.SetHeader(AIndex: Integer; AValue: Boolean);
var
  List: TModernCheckListStrings;
begin
  CheckItemIndex(AIndex);
  List := TModernCheckListStrings(Items);
  if List.FMeta[AIndex].Header = AValue then
    Exit;
  List.FMeta[AIndex].Header := AValue;
  if AValue and (List.FMeta[AIndex].State <> cbUnchecked) then
  begin
    List.FMeta[AIndex].State := cbUnchecked;
    FCheckedItemsDirty := True;
  end;
  Invalidate;
end;

function TModernCheckList.GetCheckedCount: Integer;
var
  I: Integer;
  List: TModernCheckListStrings;
begin
  Result := 0;
  List := TModernCheckListStrings(Items);
  for I := 0 to Count - 1 do
    if (not List.FMeta[I].Header) and (List.FMeta[I].State = cbChecked) then
      Inc(Result);
end;

procedure TModernCheckList.RebuildCheckedItems;
begin
  GetCheckedItems(FCheckedItems, False);
  FCheckedItemsDirty := False;
end;

function TModernCheckList.GetCheckedItemsList: TStrings;
begin
  if FCheckedItemsDirty then
    RebuildCheckedItems;
  Result := FCheckedItems;
end;

procedure TModernCheckList.GetCheckedItems(Destination: TStrings; IncludeGrayed: Boolean);
var
  I: Integer;
  List: TModernCheckListStrings;
  Match: Boolean;
begin
  if Destination = nil then
    Exit;
  List := TModernCheckListStrings(Items);
  Destination.BeginUpdate;
  try
    Destination.Clear;
    for I := 0 to Count - 1 do
    begin
      if List.FMeta[I].Header then
        Continue;
      Match := (List.FMeta[I].State = cbChecked) or
        (IncludeGrayed and (List.FMeta[I].State = cbGrayed));
      if Match then
        Destination.AddObject(List[I], List.Objects[I]);
    end;
  finally
    Destination.EndUpdate;
  end;
end;

function TModernCheckList.CheckedIndices(IncludeGrayed: Boolean): TModernCheckListIndexArray;
var
  I, Found: Integer;
  List: TModernCheckListStrings;
  Match: Boolean;
begin
  Result := nil;
  List := TModernCheckListStrings(Items);
  SetLength(Result, Count);
  Found := 0;
  for I := 0 to Count - 1 do
  begin
    if List.FMeta[I].Header then
      Continue;
    Match := (List.FMeta[I].State = cbChecked) or
      (IncludeGrayed and (List.FMeta[I].State = cbGrayed));
    if Match then
    begin
      Result[Found] := I;
      Inc(Found);
    end;
  end;
  SetLength(Result, Found);
end;

function TModernCheckList.CanToggleItem(AIndex: Integer): Boolean;
var
  List: TModernCheckListStrings;
begin
  if (AIndex < 0) or (AIndex >= Count) then
    Exit(False);
  List := TModernCheckListStrings(Items);
  Result := List.FMeta[AIndex].Enabled and not List.FMeta[AIndex].Header;
end;

function TModernCheckList.NextCheckState(ACurrent: TCheckBoxState): TCheckBoxState;
begin
  case ACurrent of
    cbUnchecked:
      Result := cbChecked;
    cbChecked:
      if FAllowGrayed then
        Result := cbGrayed
      else
        Result := cbUnchecked;
    else
      Result := cbUnchecked;
  end;
end;

procedure TModernCheckList.Toggle(AIndex: Integer);
begin
  CheckItemIndex(AIndex);
  if Header[AIndex] then
    Exit;
  SetState(AIndex, NextCheckState(State[AIndex]));
end;

procedure TModernCheckList.CheckAll(AState: TCheckBoxState; aAllowGrayed: Boolean;
  aAllowDisabled: Boolean);
var
  I: Integer;
  List: TModernCheckListStrings;
  ChangedAny: Boolean;
begin
  List := TModernCheckListStrings(Items);
  ChangedAny := False;
  for I := 0 to Count - 1 do
  begin
    if List.FMeta[I].Header then
      Continue;
    if (not aAllowGrayed) and (List.FMeta[I].State = cbGrayed) then
      Continue;
    if (not aAllowDisabled) and (not List.FMeta[I].Enabled) then
      Continue;
    if List.FMeta[I].State <> AState then
    begin
      List.FMeta[I].State := AState;
      ChangedAny := True;
    end;
  end;
  if ChangedAny then
  begin
    FCheckedItemsDirty := True;
    Invalidate;
  end;
end;

procedure TModernCheckList.UncheckAll;
begin
  CheckAll(cbUnchecked);
end;

procedure TModernCheckList.Exchange(AIndex1, AIndex2: Integer);
begin
  Items.Exchange(AIndex1, AIndex2);
end;

procedure TModernCheckList.ClickCheck;
begin
  if Assigned(FOnClickCheck) then
    FOnClickCheck(Self);
end;

procedure TModernCheckList.DoItemCheck(AIndex: Integer);
begin
  if Assigned(FOnItemCheck) then
    FOnItemCheck(Self, AIndex);
end;

procedure TModernCheckList.ToggleItemByUser(AIndex: Integer);
var
  Previous, NextState: TCheckBoxState;
  Allow: Boolean;
begin
  if FChangingCheck or (csDesigning in ComponentState) or not IsEnabled or FReadOnly then
    Exit;
  if not CanToggleItem(AIndex) then
    Exit;
  Previous := State[AIndex];
  NextState := NextCheckState(Previous);
  Allow := True;
  FChangingCheck := True;
  try
    if Assigned(FOnCheckChanging) then
      FOnCheckChanging(Self, AIndex, NextState, Allow);
    if not Allow or (csDestroying in ComponentState) or not IsEnabled or FReadOnly then
      Exit;
    if not CanToggleItem(AIndex) or (State[AIndex] <> Previous) then
      Exit;
    if (NextState = cbGrayed) and not FAllowGrayed then
      NextState := cbUnchecked;
    SetState(AIndex, NextState);
    if csDestroying in ComponentState then
      Exit;
    ClickCheck;
    if (csDestroying in ComponentState) or (AIndex >= Count) then
      Exit;
    DoItemCheck(AIndex);
  finally
    FChangingCheck := False;
  end;
end;

procedure TModernCheckList.SetCheckBoxSize(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 10, 32);
  if FCheckBoxSize = AValue then
    Exit;
  FCheckBoxSize := AValue;
  InvalidateMeasurements;
end;

procedure TModernCheckList.SetCheckBoxSpacing(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 32);
  if FCheckBoxSpacing = AValue then
    Exit;
  FCheckBoxSpacing := AValue;
  Invalidate;
end;

procedure TModernCheckList.SetCheckBoxCornerRadius(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, 8);
  if FCheckBoxCornerRadius = AValue then
    Exit;
  FCheckBoxCornerRadius := AValue;
  Invalidate;
end;

function TModernCheckList.GetAppearanceColor(Index: Integer): TColor;
begin
  case Index of
    0: Result := FCheckBoxColor;
    1: Result := FCheckBoxBorderColor;
    2: Result := FCheckBoxCheckedColor;
    3: Result := FCheckBoxMarkColor;
    4: Result := FHeaderBackgroundColor;
    else Result := FHeaderColor;
  end;
end;

procedure TModernCheckList.SetAppearanceColor(Index: Integer; AValue: TColor);
begin
  if GetAppearanceColor(Index) = AValue then
    Exit;
  case Index of
    0: FCheckBoxColor := AValue;
    1: FCheckBoxBorderColor := AValue;
    2: FCheckBoxCheckedColor := AValue;
    3: FCheckBoxMarkColor := AValue;
    4: FHeaderBackgroundColor := AValue;
    5: FHeaderColor := AValue;
  end;
  Invalidate;
end;

function TModernCheckList.RowHeight: Integer;
var
  LogicalBox: Integer;
begin
  Result := inherited RowHeight;
  if ItemHeight = 0 then
  begin
    LogicalBox := FCheckBoxSize;
    if LogicalBox <= 0 then
      LogicalBox := 16;
    Result := Max(Result, Scale96ToFont(LogicalBox) + Scale96ToFont(8));
  end;
end;

function TModernCheckList.IsItemEnabled(Index: Integer): Boolean;
begin
  Result := inherited IsItemEnabled(Index);
  if Result and (Index >= 0) and (Index < Count) then
    Result := TModernCheckListStrings(Items).FMeta[Index].Enabled;
end;

function TModernCheckList.CheckWidth: Integer;
begin
  Result := Scale96ToFont(FCheckBoxSize) + Scale96ToFont(FCheckBoxSpacing);
end;

function TModernCheckList.ItemPrefixWidth: Integer;
begin
  Result := CheckWidth;
end;

function TModernCheckList.ComputeCheckBoxRect(const ContentBounds: TRect;
  RightToLeft: Boolean): TRect;
var
  Side, X, Y, AvailW, AvailH: Integer;
begin
  AvailW := ContentBounds.Right - ContentBounds.Left;
  AvailH := ContentBounds.Bottom - ContentBounds.Top - Scale96ToFont(4);
  if AvailH < 1 then
    AvailH := ContentBounds.Bottom - ContentBounds.Top;
  Side := Min(Scale96ToFont(FCheckBoxSize), Min(AvailW, AvailH));
  if Side <= 0 then
    Exit(Rect(0, 0, 0, 0));
  if RightToLeft then
    X := ContentBounds.Right - Side
  else
    X := ContentBounds.Left;
  Y := ContentBounds.Top + (ContentBounds.Bottom - ContentBounds.Top - Side) div 2;
  Result := Rect(X, Y, X + Side, Y + Side);
end;

function TModernCheckList.CheckBoxRect(AIndex: Integer): TRect;
var
  Row, View: TRect;
begin
  if (AIndex < 0) or (AIndex >= Count) or Header[AIndex] then
    Exit(Rect(0, 0, 0, 0));
  Row := ItemRect(AIndex);
  if IsRectEmpty(Row) then
    Exit(Rect(0, 0, 0, 0));
  View := ItemViewport;
  if (Row.Top < View.Bottom) and (Row.Bottom > View.Bottom) then
    Row.Bottom := View.Bottom;
  InflateRect(Row, -Scale96ToFont(6), 0);
  if IsRectEmpty(Row) then
    Exit(Rect(0, 0, 0, 0));
  Result := ComputeCheckBoxRect(Row, UseRightToLeftAlignment);
end;

function TModernCheckList.IsPointInCheckBox(AIndex: Integer; const Position: TPoint): Boolean;
var
  Box, Row, Hit: TRect;
  Slop: Integer;
begin
  Box := CheckBoxRect(AIndex);
  if IsRectEmpty(Box) then
    Exit(False);
  Row := ItemRect(AIndex);
  Slop := Scale96ToFont(2);
  Hit := Box;
  InflateRect(Hit, Slop, Slop);
  if Hit.Left < Row.Left then
    Hit.Left := Row.Left;
  if Hit.Top < Row.Top then
    Hit.Top := Row.Top;
  if Hit.Right > Row.Right then
    Hit.Right := Row.Right;
  if Hit.Bottom > Row.Bottom then
    Hit.Bottom := Row.Bottom;
  Result := PtInRect(Hit, Position);
end;

procedure TModernCheckList.PaintCheckBox(AIndex: Integer; const ContentBounds: TRect;
  RowSelected, BoxEnabled: Boolean);
var
  Box: TRect;
  Palette: TModernTheme;
  BoxState: TCheckBoxState;
  Stroke, MarkStroke, Diameter: Integer;
begin
  Box := ComputeCheckBoxRect(ContentBounds, UseRightToLeftAlignment);
  if IsRectEmpty(Box) then
    Exit;
  Palette := ActivePalette;
  BoxState := State[AIndex];
  Stroke := Max(1, Scale96ToFont(1));
  MarkStroke := Max(1, Scale96ToFont(2));
  Diameter := 2 * Scale96ToFont(FCheckBoxCornerRadius);
  DrawModernCheckBox(Canvas, Box, BoxState, BoxEnabled, Palette, Diameter, Stroke,
    MarkStroke, FCheckBoxColor, FCheckBoxBorderColor, FCheckBoxCheckedColor, FCheckBoxMarkColor);
  if (Palette = nil) and RowSelected and BoxEnabled and (BoxState <> cbUnchecked) and
     (ColorToRGB(FCheckBoxCheckedColor) = ColorToRGB(SelectionColor)) then
  begin
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Style := psSolid;
    Canvas.Pen.Width := Stroke;
    Canvas.Pen.Color := SelectionTextColor;
    Diameter := Min(Box.Right - Box.Left, Diameter);
    if Diameter > 0 then
      Canvas.RoundRect(Box, Diameter, Diameter)
    else
      Canvas.Rectangle(Box);
  end;
  Canvas.Brush.Style := bsClear;
end;

procedure TModernCheckList.PaintItemPrefix(Index: Integer; var TextBounds: TRect);
var
  Box: TRect;
  Step: Integer;
begin
  if (Index < 0) or (Index >= Count) or Header[Index] then
    Exit;
  Box := ComputeCheckBoxRect(TextBounds, UseRightToLeftAlignment);
  if IsRectEmpty(Box) then
    Exit;
  PaintCheckBox(Index, TextBounds, Selected[Index], IsItemEnabled(Index));
  Step := (Box.Right - Box.Left) + Scale96ToFont(FCheckBoxSpacing);
  if UseRightToLeftAlignment then
    TextBounds.Right := Max(TextBounds.Left, TextBounds.Right - Step)
  else
    TextBounds.Left := Min(TextBounds.Right, TextBounds.Left + Step);
end;

procedure TModernCheckList.PaintItem(Index: Integer; const ARect: TRect; AState: TOwnerDrawState;
  const TextStyle: TTextStyle);
var
  Row, BoxArea, PrefixStrip: TRect;
  Palette: TModernTheme;
  PrefixW: Integer;
  IsHeader: Boolean;
begin
  IsHeader := (Index >= 0) and (Index < Count) and Header[Index];
  if (Index >= 0) and (Index < Count) and not IsHeader then
  begin
    case State[Index] of
      cbChecked:
        Include(AState, odChecked);
      cbGrayed:
        Include(AState, odGrayed);
    end;
  end;

  if Assigned(OnDrawItem) then
  begin
    Row := ARect;
    if not IsHeader then
    begin
      Palette := ActivePalette;
      Canvas.Brush.Style := bsSolid;
      if Palette <> nil then
      begin
        if odSelected in AState then
          Canvas.Brush.Color := Palette.SelectionColor
        else
          Canvas.Brush.Color := Palette.WindowColor;
      end
      else if odSelected in AState then
        Canvas.Brush.Color := SelectionColor
      else
        Canvas.Brush.Color := GetColorResolvingParent;

      PrefixW := Scale96ToFont(6) + CheckWidth;
      if UseRightToLeftAlignment then
      begin
        PrefixStrip := Rect(Max(Row.Left, Row.Right - PrefixW), Row.Top, Row.Right, Row.Bottom);
        Canvas.FillRect(PrefixStrip);
        BoxArea := Row;
        InflateRect(BoxArea, -Scale96ToFont(6), 0);
        if not IsRectEmpty(BoxArea) then
          PaintCheckBox(Index, BoxArea, odSelected in AState, not (odDisabled in AState));
        Row.Right := Max(Row.Left, Row.Right - PrefixW);
      end
      else
      begin
        PrefixStrip := Rect(Row.Left, Row.Top, Min(Row.Right, Row.Left + PrefixW), Row.Bottom);
        Canvas.FillRect(PrefixStrip);
        BoxArea := Row;
        InflateRect(BoxArea, -Scale96ToFont(6), 0);
        if not IsRectEmpty(BoxArea) then
          PaintCheckBox(Index, BoxArea, odSelected in AState, not (odDisabled in AState));
        Row.Left := Min(Row.Right, Row.Left + PrefixW);
      end;
    end;
    OnDrawItem(Self, Index, Row, AState);
    Exit;
  end;

  if IsHeader then
  begin
    Row := ARect;
    Palette := ActivePalette;
    Canvas.Brush.Style := bsSolid;
    Canvas.Font.Assign(Font);
    Canvas.Font.Style := Canvas.Font.Style + [fsBold];
    if Palette <> nil then
    begin
      Canvas.Brush.Color := Palette.GridHeaderColor;
      Canvas.Font.Color := Palette.TextColor;
      if odDisabled in AState then
        Canvas.Font.Color := Palette.MutedTextColor;
    end
    else
    begin
      Canvas.Brush.Color := FHeaderBackgroundColor;
      Canvas.Font.Color := FHeaderColor;
      if odDisabled in AState then
        Canvas.Font.Color := clGrayText;
    end;
    Canvas.FillRect(Row);
    if odFocused in AState then
      Canvas.DrawFocusRect(Row);
    InflateRect(Row, -Scale96ToFont(6), 0);
    if not IsRectEmpty(Row) then
      Canvas.TextRect(Row, Row.Left, Row.Top, Items[Index], TextStyle);
    Exit;
  end;

  inherited PaintItem(Index, ARect, AState, TextStyle);
end;

procedure TModernCheckList.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  HitIndex: Integer;
  HitCheck: Boolean;
begin
  HitIndex := -1;
  HitCheck := False;
  if (Button = mbLeft) and IsEnabled and not (csDesigning in ComponentState) then
  begin
    HitIndex := ItemAtPos(Point(X, Y), True);
    if HitIndex >= 0 then
      HitCheck := FCheckOnClick or IsPointInCheckBox(HitIndex, Point(X, Y));
  end;
  inherited MouseDown(Button, Shift, X, Y);
  if HitCheck and IsEnabled and not FReadOnly and not (csDestroying in ComponentState) and
     (HitIndex >= 0) and (HitIndex < Count) and (ItemIndex = HitIndex) and CanToggleItem(HitIndex) then
    ToggleItemByUser(HitIndex);
end;

function TModernCheckList.HandleSpaceKey(Shift: TShiftState): Boolean;
begin
  if Shift <> [] then
    Exit(False);
  if (ItemIndex < 0) and (Count > 0) then
    SelectIndex(0, [], True, True);
  if (ItemIndex >= 0) and CanToggleItem(ItemIndex) then
    ToggleItemByUser(ItemIndex);
  Result := True;
end;

procedure TModernCheckList.UTF8KeyPress(var UTF8Key: TUTF8Char);
begin
  if UTF8Key = ' ' then
    Exit;
  inherited UTF8KeyPress(UTF8Key);
end;

procedure TModernCheckList.ItemsDidChange;
begin
  inherited ItemsDidChange;
  FCheckedItemsDirty := True;
end;

function TModernCheckList.HasCustomStates: Boolean;
var
  I: Integer;
  List: TModernCheckListStrings;
begin
  List := TModernCheckListStrings(Items);
  for I := 0 to Count - 1 do
    if List.FMeta[I].State <> cbUnchecked then
      Exit(True);
  Result := False;
end;

function TModernCheckList.HasCustomFlags: Boolean;
var
  I: Integer;
  List: TModernCheckListStrings;
begin
  List := TModernCheckListStrings(Items);
  for I := 0 to Count - 1 do
    if (not List.FMeta[I].Enabled) or List.FMeta[I].Header then
      Exit(True);
  Result := False;
end;

procedure TModernCheckList.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  Filer.DefineBinaryProperty('Data', @ReadData, @WriteData, HasCustomStates);
  Filer.DefineBinaryProperty('ItemFlags', @ReadFlags, @WriteFlags, HasCustomFlags);
end;

procedure TModernCheckList.ReadData(Stream: TStream);
var
  ChecksCount, I, Limit: LongInt;
  Bytes: array of Byte;
  RawState: Byte;
begin
  if Stream.Size - Stream.Position < SizeOf(LongInt) then
    Exit;
  Stream.ReadBuffer(ChecksCount, SizeOf(LongInt));
  ChecksCount := LEtoN(ChecksCount);
  if ChecksCount <= 0 then
    Exit;
  SetLength(Bytes, ChecksCount);
  Stream.ReadBuffer(Bytes[0], ChecksCount);
  Limit := Min(ChecksCount, Count);
  for I := 0 to Limit - 1 do
  begin
    RawState := Bytes[I];
    if RawState <= Ord(High(TCheckBoxState)) then
      State[I] := TCheckBoxState(RawState)
    else
      State[I] := cbUnchecked;
  end;
end;

procedure TModernCheckList.WriteData(Stream: TStream);
var
  ChecksCount, EncodedCount, I: LongInt;
  Bytes: array of Byte;
  List: TModernCheckListStrings;
begin
  ChecksCount := Count;
  EncodedCount := NtoLE(ChecksCount);
  Stream.WriteBuffer(EncodedCount, SizeOf(LongInt));
  if ChecksCount <= 0 then
    Exit;
  List := TModernCheckListStrings(Items);
  SetLength(Bytes, ChecksCount);
  for I := 0 to ChecksCount - 1 do
    if List.FMeta[I].Header then
      Bytes[I] := Ord(cbUnchecked)
    else
      Bytes[I] := Ord(List.FMeta[I].State);
  Stream.WriteBuffer(Bytes[0], ChecksCount);
end;

procedure TModernCheckList.ReadFlags(Stream: TStream);
var
  FlagsCount, I, Limit: LongInt;
  Bytes: array of Byte;
begin
  if Stream.Size - Stream.Position < SizeOf(LongInt) then
    Exit;
  Stream.ReadBuffer(FlagsCount, SizeOf(LongInt));
  FlagsCount := LEtoN(FlagsCount);
  if FlagsCount <= 0 then
    Exit;
  SetLength(Bytes, FlagsCount);
  Stream.ReadBuffer(Bytes[0], FlagsCount);
  Limit := Min(FlagsCount, Count);
  for I := 0 to Limit - 1 do
  begin
    ItemEnabled[I] := (Bytes[I] and ItemFlagDisabled) = 0;
    Header[I] := (Bytes[I] and ItemFlagHeader) <> 0;
  end;
end;

procedure TModernCheckList.WriteFlags(Stream: TStream);
var
  FlagsCount, EncodedCount, I: LongInt;
  Bytes: array of Byte;
  List: TModernCheckListStrings;
  FlagByte: Byte;
begin
  FlagsCount := Count;
  EncodedCount := NtoLE(FlagsCount);
  Stream.WriteBuffer(EncodedCount, SizeOf(LongInt));
  if FlagsCount <= 0 then
    Exit;
  List := TModernCheckListStrings(Items);
  SetLength(Bytes, FlagsCount);
  for I := 0 to FlagsCount - 1 do
  begin
    FlagByte := 0;
    if not List.FMeta[I].Enabled then
      FlagByte := FlagByte or ItemFlagDisabled;
    if List.FMeta[I].Header then
      FlagByte := FlagByte or ItemFlagHeader;
    Bytes[I] := FlagByte;
  end;
  Stream.WriteBuffer(Bytes[0], FlagsCount);
end;

initialization
  RegisterClass(TModernCheckList);

end.
