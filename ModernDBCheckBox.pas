unit ModernDBCheckBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, Controls, LMessages, ModernFieldBinding, ModernCheckBox, StdCtrls, SysUtils;

type
  TModernDBCheckBox = class(TModernCheckBox)
  private
    FBinding: TModernFieldBinding;
    FValueChecked, FValueUnchecked: string;
    FProposedState: TCheckBoxState;
    function GetDataSource: TDataSource;
    function GetDataField: string;
    function GetField: TField;
    procedure SetDataSource(Value: TDataSource);
    procedure SetDataField(const Value: string);
    procedure CMGetDataLink(var Message: TLMessage); message CM_GETDATALINK;
    procedure LoadField(Sender: TObject);
    function GetDBReadOnly: Boolean;
    procedure SetDBReadOnly(Value: Boolean);
    procedure SetValueChecked(const Value: string);
    procedure SetValueUnchecked(const Value: string);
    procedure StoreField(Sender: TObject);
  protected
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure SetState(Value: TCheckBoxState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function ExecuteAction(AAction: TBasicAction): Boolean; override;
    function UpdateAction(AAction: TBasicAction): Boolean; override;
    property Field: TField read GetField;
  published
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property DataField: string read GetDataField write SetDataField;
    property ReadOnly: Boolean read GetDBReadOnly write SetDBReadOnly default False;
    property State stored False;
    property ValueChecked: string read FValueChecked write SetValueChecked;
    property ValueUnchecked: string read FValueUnchecked write SetValueUnchecked;
  end;

implementation

constructor TModernDBCheckBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FValueChecked := 'True';
  FValueUnchecked := 'False';
  FBinding := TModernFieldBinding.Create(Self, @LoadField, @StoreField);
  FBinding.Refresh(Self);
end;

destructor TModernDBCheckBox.Destroy;
begin
  FBinding.Free;
  FBinding := nil;
  inherited Destroy;
end;

function TModernDBCheckBox.GetDataSource: TDataSource;
begin
  Result := FBinding.DataSource;
end;

function TModernDBCheckBox.GetDataField: string;
begin
  Result := FBinding.FieldName;
end;

function TModernDBCheckBox.GetField: TField;
begin
  Result := FBinding.Field;
end;

procedure TModernDBCheckBox.SetDataSource(Value: TDataSource);
begin
  FBinding.BindSource(Value);
end;

procedure TModernDBCheckBox.SetDataField(const Value: string);
begin
  FBinding.FieldName := Value;
end;

function TModernDBCheckBox.GetDBReadOnly: Boolean;
begin
  Result := FBinding.ReadOnly;
end;

procedure TModernDBCheckBox.SetDBReadOnly(Value: Boolean);
begin
  if FBinding.ReadOnly <> Value then
  begin
    FBinding.ReadOnly := Value;
    FBinding.Reset;
  end;
end;

procedure TModernDBCheckBox.Loaded;
begin
  inherited Loaded;
  FBinding.Refresh(Self);
end;

procedure TModernDBCheckBox.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (FBinding <> nil) and (AComponent = FBinding.DataSource) then
    FBinding.BindSource(nil);
end;

procedure TModernDBCheckBox.CMGetDataLink(var Message: TLMessage);
begin
  Message.Result := PtrInt(FBinding);
end;

function TModernDBCheckBox.ExecuteAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited ExecuteAction(AAction) or ((FBinding <> nil) and FBinding.ExecuteAction(AAction));
end;

function TModernDBCheckBox.UpdateAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited UpdateAction(AAction) or ((FBinding <> nil) and FBinding.UpdateAction(AAction));
end;

procedure TModernDBCheckBox.LoadField(Sender: TObject);
var
  NewState: TCheckBoxState;
begin
  inherited ReadOnly := not FBinding.CanWrite or (Field.FieldKind <> fkData);
  NewState := cbGrayed;
  if Field = nil then
    NewState := cbUnchecked
  else if not Field.IsNull then
  begin
    if Field.DataType = ftBoolean then
    begin
      if Field.AsBoolean then
        NewState := cbChecked
      else
        NewState := cbUnchecked;
    end
    else if SameText(Trim(Field.AsString), Trim(FValueChecked)) then
      NewState := cbChecked
    else if SameText(Trim(Field.AsString), Trim(FValueUnchecked)) then
      NewState := cbUnchecked;
  end;
  inherited SetState(NewState);
end;

procedure TModernDBCheckBox.SetState(Value: TCheckBoxState);
begin
  if (FBinding = nil) or FBinding.Reading then
  begin
    inherited SetState(Value);
    Exit;
  end;
  if (State = Value) or inherited ReadOnly or not FBinding.BeginChange then
    Exit;
  FProposedState := Value;
  FBinding.Changed;
  try
    FBinding.Flush;
  except
    FBinding.Reset;
    raise;
  end;
  inherited SetState(Value);
end;

procedure TModernDBCheckBox.StoreField(Sender: TObject);
begin
  FBinding.CheckTarget(Field, FBinding.Revision);
  if FProposedState = cbGrayed then
    Field.Clear
  else if Field.DataType = ftBoolean then
    Field.AsBoolean := FProposedState = cbChecked
  else if FProposedState = cbChecked then
    Field.AsString := Trim(FValueChecked)
  else
    Field.AsString := Trim(FValueUnchecked);
end;

procedure TModernDBCheckBox.SetValueChecked(const Value: string);
begin
  if FValueChecked <> Value then
  begin
    FValueChecked := Value;
    FBinding.Refresh(Self);
  end;
end;

procedure TModernDBCheckBox.SetValueUnchecked(const Value: string);
begin
  if FValueUnchecked <> Value then
  begin
    FValueUnchecked := Value;
    FBinding.Refresh(Self);
  end;
end;

end.
