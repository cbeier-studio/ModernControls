unit ModernDBText;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, Controls, LMessages, ModernFieldBinding, ModernLabel;

type
  TModernDBText = class(TModernLabel)
  private
    FBinding: TModernFieldBinding;
    function GetDataSource: TDataSource;
    function GetDataField: string;
    function GetField: TField;
    procedure SetDataSource(Value: TDataSource);
    procedure SetDataField(const Value: string);
    procedure CMGetDataLink(var Message: TLMessage); message CM_GETDATALINK;
    procedure LoadField(Sender: TObject);
  protected
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;

  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function ExecuteAction(AAction: TBasicAction): Boolean; override;
    function UpdateAction(AAction: TBasicAction): Boolean; override;
    property Field: TField read GetField;
  published
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property DataField: string read GetDataField write SetDataField;
    property Caption stored False;
  end;

implementation

constructor TModernDBText.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FBinding := TModernFieldBinding.Create(Self, @LoadField, nil);
  FBinding.Refresh(Self);
end;

destructor TModernDBText.Destroy;
begin
  FBinding.Free;
  FBinding := nil;
  inherited Destroy;
end;

function TModernDBText.GetDataSource: TDataSource;
begin
  Result := FBinding.DataSource;
end;

function TModernDBText.GetDataField: string;
begin
  Result := FBinding.FieldName;
end;

function TModernDBText.GetField: TField;
begin
  Result := FBinding.Field;
end;

procedure TModernDBText.SetDataSource(Value: TDataSource);
begin
  FBinding.BindSource(Value);
end;

procedure TModernDBText.SetDataField(const Value: string);
begin
  FBinding.FieldName := Value;
end;

procedure TModernDBText.Loaded;
begin
  inherited Loaded;
  FBinding.Refresh(Self);
end;

procedure TModernDBText.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (FBinding <> nil) and (AComponent = FBinding.DataSource) then
    FBinding.BindSource(nil);
end;

procedure TModernDBText.CMGetDataLink(var Message: TLMessage);
begin
  Message.Result := PtrInt(FBinding);
end;

function TModernDBText.ExecuteAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited ExecuteAction(AAction) or ((FBinding <> nil) and FBinding.ExecuteAction(AAction));
end;

function TModernDBText.UpdateAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited UpdateAction(AAction) or ((FBinding <> nil) and FBinding.UpdateAction(AAction));
end;

procedure TModernDBText.LoadField(Sender: TObject);
begin
  if Field <> nil then
    Caption := Field.DisplayText
  else if csDesigning in ComponentState then
    Caption := Name
  else
    Caption := '';
end;

end.
