unit ModernDBMemo;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, Controls, LMessages, ModernFieldBinding, ModernMemo, LCLType;

type
  TModernDBMemo = class(TModernMemo)
  private
    FBinding: TModernFieldBinding;
    function GetDataSource: TDataSource;
    function GetDataField: string;
    function GetField: TField;
    procedure SetDataSource(Value: TDataSource);
    procedure SetDataField(const Value: string);
    procedure CMGetDataLink(var Message: TLMessage); message CM_GETDATALINK;
    procedure LoadField(Sender: TObject);
    function GetDBReadOnly: Boolean;
    procedure SetDBReadOnly(Value: Boolean);
    procedure StoreField(Sender: TObject);
  protected
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    function CanChangeText(Interactive: Boolean): Boolean; override;
    procedure ValueChanged; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function ExecuteAction(AAction: TBasicAction): Boolean; override;
    function UpdateAction(AAction: TBasicAction): Boolean; override;
    property Field: TField read GetField;
    procedure EditingDone; override;
    procedure Reset;
  published
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property DataField: string read GetDataField write SetDataField;
    property ReadOnly: Boolean read GetDBReadOnly write SetDBReadOnly default False;
    property Lines stored False;
  end;

implementation

constructor TModernDBMemo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FBinding := TModernFieldBinding.Create(Self, @LoadField, @StoreField);
  FBinding.Refresh(Self);
end;

destructor TModernDBMemo.Destroy;
begin
  FBinding.Free;
  FBinding := nil;
  inherited Destroy;
end;

function TModernDBMemo.GetDataSource: TDataSource;
begin
  Result := FBinding.DataSource;
end;

function TModernDBMemo.GetDataField: string;
begin
  Result := FBinding.FieldName;
end;

function TModernDBMemo.GetField: TField;
begin
  Result := FBinding.Field;
end;

procedure TModernDBMemo.SetDataSource(Value: TDataSource);
begin
  FBinding.BindSource(Value);
end;

procedure TModernDBMemo.SetDataField(const Value: string);
begin
  FBinding.FieldName := Value;
end;

function TModernDBMemo.GetDBReadOnly: Boolean;
begin
  Result := FBinding.ReadOnly;
end;

procedure TModernDBMemo.SetDBReadOnly(Value: Boolean);
begin
  if FBinding.ReadOnly <> Value then
  begin
    FBinding.ReadOnly := Value;
    FBinding.Reset;
  end;
end;

procedure TModernDBMemo.Loaded;
begin
  inherited Loaded;
  FBinding.Refresh(Self);
end;

procedure TModernDBMemo.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (FBinding <> nil) and (AComponent = FBinding.DataSource) then
    FBinding.BindSource(nil);
end;

procedure TModernDBMemo.CMGetDataLink(var Message: TLMessage);
begin
  Message.Result := PtrInt(FBinding);
end;

function TModernDBMemo.ExecuteAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited ExecuteAction(AAction) or ((FBinding <> nil) and FBinding.ExecuteAction(AAction));
end;

function TModernDBMemo.UpdateAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited UpdateAction(AAction) or ((FBinding <> nil) and FBinding.UpdateAction(AAction));
end;

function TModernDBMemo.CanChangeText(Interactive: Boolean): Boolean;
begin
  Result := (FBinding = nil) or FBinding.Reading or
    ((Interactive or FBinding.Editing) and (Field <> nil) and
      (Field.FieldKind = fkData) and FBinding.BeginChange);
end;

procedure TModernDBMemo.ValueChanged;
begin
  if FBinding <> nil then
    FBinding.Changed;
  inherited ValueChanged;
end;

procedure TModernDBMemo.LoadField(Sender: TObject);
begin
  inherited ReadOnly := not FBinding.CanWrite or (Field.FieldKind <> fkData);
  ClearUndo;
  if (Field = nil) or Field.IsNull then
    Text := ''
  else if Assigned(Field.OnGetText) then
    Text := Field.Text
  else
    Text := Field.AsString;
end;

procedure TModernDBMemo.StoreField(Sender: TObject);
begin
  FBinding.CheckTarget(Field, FBinding.Revision);
  if Assigned(Field.OnSetText) then
    Field.Text := Text
  else
    Field.AsString := Text;
end;

procedure TModernDBMemo.DoExit;
begin
  if not (csDestroying in ComponentState) then
    FBinding.Flush;
  inherited DoExit;
end;

procedure TModernDBMemo.EditingDone;
begin
  FBinding.Flush;
  inherited EditingDone;
end;

procedure TModernDBMemo.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (Key = VK_ESCAPE) and FBinding.Pending then
  begin
    Key := 0;
    Reset;
  end;
end;

procedure TModernDBMemo.Reset;
begin
  FBinding.Reset;
end;

end.
