unit ModernDBLookupComboBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, DB, Controls, Menus, Contnrs, ModernDBComboBox;

type
  TModernDBLookupComboBox = class(TModernDBComboBox)
  private
    FListSource, FFieldListSource: TDataSource;
    FListLink: TDataLink;
    FLastBoundField: TField;
    FRows: TObjectList;
    FKeyField, FListField, FDisplayEmpty, FEmptyValue: string;
    FListFieldIndex: Integer;
    FPendingKey: Variant;
    FNullValueKey: TShortCut;
    FScrollListDataset, FLookupCache, FCacheLoaded, FScrollingList: Boolean;
    FRefreshing: Boolean;
    procedure SetListSource(Value: TDataSource);
    procedure SetKeyField(const Value: string);
    procedure SetListField(const Value: string);
    procedure SetListFieldIndex(Value: Integer);
    procedure SetDisplayEmpty(const Value: string);
    procedure SetEmptyValue(const Value: string);
    procedure SetScrollListDataset(Value: Boolean);
    procedure SetLookupCache(Value: Boolean);
    function GetKeyValue: Variant;
    procedure SetKeyValue(const Value: Variant);
    function MasterKeyField: TField;
    function EffectiveKeyFieldName: string;
    function FindKeyIndex(const Value: Variant): Integer;
    function RowKey(Index: Integer): Variant;
    function IsEmptyRow(Index: Integer): Boolean;
    procedure LocateListKey(const Value: Variant; IsEmptyEntry: Boolean);
    procedure ListActiveChanged;
    procedure ListDataEvent(Event: TDataEvent);
    procedure ConnectList;
    procedure RefreshList(Sender: TObject);
  protected
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    function CanWriteBoundField: Boolean; override;
    function BoundTextReadOnly: Boolean; override;
    procedure LoadBoundField; override;
    procedure StoreBoundField(AField: TField; const Value: string); override;
    procedure SelectionChanging(NewIndex: Integer); override;
    function EmptySelectionText: string; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property KeyValue: Variant read GetKeyValue write SetKeyValue;
  published
    property ListSource: TDataSource read FListSource write SetListSource;
    property KeyField: string read FKeyField write SetKeyField;
    property ListField: string read FListField write SetListField;
    property ListFieldIndex: Integer read FListFieldIndex write SetListFieldIndex default 0;
    property DisplayEmpty: string read FDisplayEmpty write SetDisplayEmpty;
    property EmptyValue: string read FEmptyValue write SetEmptyValue;
    property ScrollListDataset: Boolean read FScrollListDataset write SetScrollListDataset default False;
    property LookupCache: Boolean read FLookupCache write SetLookupCache default False;
    property NullValueKey: TShortCut read FNullValueKey write FNullValueKey default 0;
    property Items stored False;
    property Sorted stored False;
    property Style stored False;
  end;

implementation

uses
  Variants, LCLType, DBConst;

type
  TLookupRow = class
    Key: Variant;
    IsEmptyValue: Boolean;
  end;

  TLookupListLink = class(TDataLink)
  public
    Owner: TModernDBLookupComboBox;
  protected
    procedure ActiveChanged; override;
    procedure DataEvent(Event: TDataEvent; Info: PtrInt); override;
  end;

procedure CollectFields(DataSet: TDataSet; const Names: string; Target: TList);
var
  Pos: Integer;
  FieldName: string;
  Item: TField;
begin
  Pos := 1;
  while Pos <= Length(Names) do
  begin
    FieldName := ExtractFieldName(Names, Pos);
    Item := DataSet.FindField(FieldName);
    if Item <> nil then
      Target.Add(Item);
  end;
end;

function SameLookupKey(const A, B: Variant): Boolean;
begin
  if VarIsNull(A) or VarIsEmpty(A) or VarIsNull(B) or VarIsEmpty(B) then
    Exit(False);
  try
    Result := VarSameValue(A, B);
  except
    on EVariantError do
      Result := False;
  end;
end;

procedure TLookupListLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Owner <> nil then
    Owner.ListActiveChanged;
end;

procedure TLookupListLink.DataEvent(Event: TDataEvent; Info: PtrInt);
var
  WasActive: Boolean;
begin
  WasActive := Active;
  inherited DataEvent(Event, Info);
  if (Owner <> nil) and (Active = WasActive) and
    (Event in [deUpdateState, deDataSetChange, deFieldChange, deRecordChange, deLayoutChange]) then
    Owner.ListDataEvent(Event);
end;

constructor TModernDBLookupComboBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FRows := TObjectList.Create(True);
  FFieldListSource := TDataSource.Create(Self);
  FListLink := TLookupListLink.Create;
  TLookupListLink(FListLink).Owner := Self;
  FPendingKey := Null;
end;

destructor TModernDBLookupComboBox.Destroy;
begin
  DestroyDataBinding;
  TLookupListLink(FListLink).Owner := nil;
  FreeAndNil(FListLink);
  FreeAndNil(FRows);
  inherited Destroy;
end;

procedure TModernDBLookupComboBox.Loaded;
begin
  inherited Loaded;
  if (FListLink <> nil) and not FCacheLoaded and (Items.Count = 0) then
  begin
    ConnectList;
    RefreshList(Self);
  end;
end;

procedure TModernDBLookupComboBox.SetListSource(Value: TDataSource);
begin
  if Value = FListSource then
    Exit;
  if FListSource <> nil then
    FListSource.RemoveFreeNotification(Self);
  FListSource := Value;
  if Value <> nil then
    Value.FreeNotification(Self);
  FCacheLoaded := False;
  ConnectList;
  RefreshList(Self);
end;

procedure TModernDBLookupComboBox.SetKeyField(const Value: string);
begin
  if FKeyField = Value then
    Exit;
  FKeyField := Value;
  FCacheLoaded := False;
  RefreshList(Self);
end;

procedure TModernDBLookupComboBox.SetListField(const Value: string);
begin
  if FListField = Value then
    Exit;
  FListField := Value;
  FCacheLoaded := False;
  RefreshList(Self);
end;

procedure TModernDBLookupComboBox.SetListFieldIndex(Value: Integer);
begin
  if FListFieldIndex = Value then
    Exit;
  FListFieldIndex := Value;
  FCacheLoaded := False;
  RefreshList(Self);
end;

procedure TModernDBLookupComboBox.SetDisplayEmpty(const Value: string);
begin
  if FDisplayEmpty = Value then
    Exit;
  FDisplayEmpty := Value;
  if FEmptyValue <> '' then
  begin
    FCacheLoaded := False;
    RefreshList(Self);
  end
  else if not DataBinding.Pending then
    DataBinding.Refresh(Self);
end;

procedure TModernDBLookupComboBox.SetEmptyValue(const Value: string);
begin
  if FEmptyValue = Value then
    Exit;
  FEmptyValue := Value;
  FCacheLoaded := False;
  RefreshList(Self);
end;

procedure TModernDBLookupComboBox.SetScrollListDataset(Value: Boolean);
var
  Index: Integer;
begin
  if FScrollListDataset = Value then
    Exit;
  FScrollListDataset := Value;
  if FScrollListDataset and not (csLoading in ComponentState) then
  begin
    Index := ItemIndex;
    if Index >= 0 then
      LocateListKey(RowKey(Index), IsEmptyRow(Index));
  end;
end;

procedure TModernDBLookupComboBox.SetLookupCache(Value: Boolean);
begin
  if FLookupCache = Value then
    Exit;
  FLookupCache := Value;
  FCacheLoaded := False;
  RefreshList(Self);
end;

procedure TModernDBLookupComboBox.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (FListLink <> nil) and (AComponent = FListSource) then
    ListSource := nil;
  inherited Notification(AComponent, Operation);
end;

function TModernDBLookupComboBox.MasterKeyField: TField;
begin
  Result := Field;
  if (Result <> nil) and (Result.FieldKind = fkLookup) then
    Result := Result.DataSet.FindField(Result.KeyFields);
end;

function TModernDBLookupComboBox.EffectiveKeyFieldName: string;
begin
  if (Field <> nil) and (Field.FieldKind = fkLookup) then
    Result := Field.LookupKeyFields
  else
    Result := FKeyField;
end;

function TModernDBLookupComboBox.CanWriteBoundField: Boolean;
var
  Key: TField;
begin
  Result := False;
  if not DataBinding.CanWrite then
    Exit;
  Key := MasterKeyField;
  Result := (Key <> nil) and (Key.FieldKind = fkData) and (Key.DataType <> ftAutoInc) and Key.CanModify;
end;

function TModernDBLookupComboBox.BoundTextReadOnly: Boolean;
begin
  Result := True;
end;

procedure TModernDBLookupComboBox.ConnectList;
begin
  if (Field <> nil) and (Field.FieldKind = fkLookup) then
  begin
    FFieldListSource.DataSet := Field.LookupDataSet;
    FListLink.DataSource := FFieldListSource;
  end
  else
  begin
    FListLink.DataSource := FListSource;
    FFieldListSource.DataSet := nil;
  end;
end;

procedure TModernDBLookupComboBox.ListActiveChanged;
begin
  if FScrollingList then
    Exit;
  FCacheLoaded := False;
  RefreshList(Self);
end;

procedure TModernDBLookupComboBox.ListDataEvent(Event: TDataEvent);
begin
  if FScrollingList then
    Exit;
  if FLookupCache and FCacheLoaded and (Event <> deLayoutChange) then
    Exit;
  RefreshList(Self);
end;

procedure TModernDBLookupComboBox.RefreshList(Sender: TObject);
var
  ListData: TDataSet;
  Key, LabelField: TField;
  ListFields: TList;
  NewRows: TObjectList;
  NewItems: TStringList;
  Bookmark: TBookmark;
  Row: TLookupRow;
  KeyName, LabelName: string;
  CacheReady: Boolean;
begin
  if FRefreshing or FScrollingList or (csLoading in ComponentState) or
    (csDestroying in ComponentState) then
    Exit;
  ListData := FListLink.DataSet;
  if FListLink.Active and (ListData.State in dsEditModes) then
    Exit;
  FRefreshing := True;
  CacheReady := False;
  NewRows := TObjectList.Create(True);
  NewItems := TStringList.Create;
  try
    if FListLink.Active and (ListData <> DataBinding.DataSet) and not ListData.IsUniDirectional then
    begin
      KeyName := EffectiveKeyFieldName;
      LabelName := FListField;
      if (Field <> nil) and (Field.FieldKind = fkLookup) then
        LabelName := Field.LookupResultField;
      Key := ListData.FindField(KeyName);
      if LabelName = '' then
        LabelField := Key
      else
      begin
        ListFields := TList.Create;
        try
          CollectFields(ListData, LabelName, ListFields);
          if ListFields.Count = 0 then
            LabelField := nil
          else if (FListFieldIndex >= 0) and (FListFieldIndex < ListFields.Count) then
            LabelField := TField(ListFields[FListFieldIndex])
          else
            LabelField := TField(ListFields[0]);
        finally
          ListFields.Free;
        end;
      end;
      if (Key <> nil) and (LabelField <> nil) then
      begin
        CacheReady := True;
        if FEmptyValue <> '' then
        begin
          Row := TLookupRow.Create;
          NewRows.Add(Row);
          Row.Key := FEmptyValue;
          Row.IsEmptyValue := True;
          NewItems.AddObject(FDisplayEmpty, Row);
        end;
        if not ListData.IsEmpty then
        begin
          Bookmark := ListData.GetBookmark;
          ListData.DisableControls;
          try
            ListData.First;
            while not ListData.EOF do
            begin
              if not Key.IsNull then
              begin
                Row := TLookupRow.Create;
                NewRows.Add(Row);
                Row.Key := Key.Value;
                NewItems.AddObject(LabelField.DisplayText, Row);
              end;
              ListData.Next;
            end;
          finally
            try
              if ListData.BookmarkValid(Bookmark) then
                ListData.GotoBookmark(Bookmark);
            finally
              ListData.FreeBookmark(Bookmark);
              ListData.EnableControls;
            end;
          end;
        end;
      end;
    end;
    FCacheLoaded := CacheReady;
    Items.Assign(NewItems);
    FRows.Free;
    FRows := NewRows;
    NewRows := nil;
    if not DataBinding.Reading and not DataBinding.Pending then
      DataBinding.Refresh(Self);
  finally
    NewItems.Free;
    NewRows.Free;
    FRefreshing := False;
  end;
end;

function TModernDBLookupComboBox.RowKey(Index: Integer): Variant;
var
  Row: TObject;
begin
  Result := Null;
  if (Index < 0) or (Index >= Items.Count) then
    Exit;
  Row := Items.Objects[Index];
  if Row is TLookupRow then
    Result := TLookupRow(Row).Key;
end;

function TModernDBLookupComboBox.IsEmptyRow(Index: Integer): Boolean;
var
  Row: TObject;
begin
  Result := False;
  if (Index < 0) or (Index >= Items.Count) then
    Exit;
  Row := Items.Objects[Index];
  if Row is TLookupRow then
    Result := TLookupRow(Row).IsEmptyValue;
end;

procedure TModernDBLookupComboBox.LocateListKey(const Value: Variant; IsEmptyEntry: Boolean);
var
  ListData: TDataSet;
  KeyName: string;
begin
  if not FScrollListDataset or FScrollingList or IsEmptyEntry or
    VarIsNull(Value) or VarIsEmpty(Value) or (FListLink = nil) or
    (csLoading in ComponentState) or (csDestroying in ComponentState) then
    Exit;
  ListData := FListLink.DataSet;
  if not FListLink.Active or (ListData = nil) or (ListData = DataBinding.DataSet) or
    ListData.IsUniDirectional or (ListData.State in dsEditModes) or ListData.IsEmpty then
    Exit;
  KeyName := EffectiveKeyFieldName;
  if (KeyName = '') or (ListData.FindField(KeyName) = nil) then
    Exit;
  FScrollingList := True;
  try
    try
      ListData.Locate(KeyName, Value, []);
    except
      on EVariantError do ;
    end;
  finally
    FScrollingList := False;
  end;
end;

function TModernDBLookupComboBox.FindKeyIndex(const Value: Variant): Integer;
begin
  if not VarIsNull(Value) and not VarIsEmpty(Value) then
    for Result := 0 to Items.Count - 1 do
      if SameLookupKey(RowKey(Result), Value) then
        Exit;
  Result := -1;
end;

function TModernDBLookupComboBox.GetKeyValue: Variant;
var
  Key: TField;
begin
  if DataBinding.Pending then
    Exit(FPendingKey);
  Key := MasterKeyField;
  if Key = nil then
    Result := Null
  else
    Result := Key.Value;
end;

procedure TModernDBLookupComboBox.SetKeyValue(const Value: Variant);
var
  Index: Integer;
begin
  Index := FindKeyIndex(Value);
  if (Index >= 0) or VarIsNull(Value) then
    ItemIndex := Index;
end;

procedure TModernDBLookupComboBox.LoadBoundField;
var
  Index: Integer;
begin
  if FListLink = nil then
    Exit;
  if not FRefreshing then
  begin
    ConnectList;
    { Load the initial list even when ListSource was streamed while inactive. }
    if (FLastBoundField <> Field) or (not FCacheLoaded and (Items.Count = 0)) then
    begin
      FLastBoundField := Field;
      RefreshList(Self);
    end;
  end;
  Index := FindKeyIndex(GetKeyValue);
  ItemIndex := Index;
  if FScrollListDataset and (Index >= 0) then
    LocateListKey(RowKey(Index), IsEmptyRow(Index));
end;

function TModernDBLookupComboBox.EmptySelectionText: string;
begin
  Result := FDisplayEmpty;
end;

procedure TModernDBLookupComboBox.SelectionChanging(NewIndex: Integer);
begin
  inherited SelectionChanging(NewIndex);
  if not DataBinding.Reading then
  begin
    FPendingKey := RowKey(NewIndex);
    DataBinding.Changed;
    if FScrollListDataset and (NewIndex >= 0) then
      LocateListKey(FPendingKey, IsEmptyRow(NewIndex));
  end;
end;

procedure TModernDBLookupComboBox.StoreBoundField(AField: TField; const Value: string);
var
  Key: TField;
begin
  Key := MasterKeyField;
  if (Key = nil) or not Key.CanModify then
    DatabaseErrorFmt(SReadOnlyField, [AField.DisplayName], AField.DataSet);
  if VarIsNull(FPendingKey) then
    Key.Clear
  else
    Key.Value := FPendingKey;
end;

procedure TModernDBLookupComboBox.KeyDown(var Key: Word; Shift: TShiftState);
begin
  if (NullValueKey <> 0) and (KeyToShortCut(Key, Shift) = NullValueKey) then
  begin
    Key := 0;
    if DroppedDown then
      DroppedDown := False;
    ItemIndex := -1;
    EditingDone;
  end;
  inherited KeyDown(Key, Shift);
end;

end.
