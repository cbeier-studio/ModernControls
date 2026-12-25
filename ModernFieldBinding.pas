unit ModernFieldBinding;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, DBCtrls, Controls;

type
  TModernFieldBinding = class(TFieldDataLink)
  private
    FReading, FWriting, FStarting, FPending, FRefreshRequested: Boolean;
    FRevision: QWord;
    FLoad: TNotifyEvent;
  protected
    procedure RecordChanged(AField: TField); override;
    procedure UpdateData; override;
  public
    constructor Create(AControl: TControl; ALoad, AStore: TNotifyEvent);
    destructor Destroy; override;
    procedure BindSource(Value: TDataSource);
    function CanWrite: Boolean;
    function BeginChange: Boolean;
    procedure Changed;
    procedure Flush;
    procedure Refresh(Sender: TObject);
    procedure CheckTarget(AField: TField; Revision: QWord);
    property Reading: Boolean read FReading;
    property Pending: Boolean read FPending;
    property Revision: QWord read FRevision;
  end;

implementation

resourcestring
  rsBindingChanged = 'The field binding changed during editing.';

constructor TModernFieldBinding.Create(AControl: TControl; ALoad, AStore: TNotifyEvent);
begin
  inherited Create;
  Control := AControl;
  OnDataChange := @Refresh;
  OnActiveChange := @Refresh;
  FLoad := ALoad;
  OnUpdateData := AStore;
end;

destructor TModernFieldBinding.Destroy;
begin
  OnActiveChange := nil;
  OnDataChange := nil;
  BindSource(nil);
  inherited Destroy;
end;

procedure TModernFieldBinding.BindSource(Value: TDataSource);
begin
  ChangeDataSource(TControl(Control), Self, Value);
end;

function TModernFieldBinding.CanWrite: Boolean;
begin
  Result := Active and (Field <> nil) and (Field.DataType <> ftAutoInc) and
    (Field.FieldKind in [fkData, fkLookup]) and CanModify and Assigned(OnUpdateData);
end;

function TModernFieldBinding.BeginChange: Boolean;
var
  PreviousField: TField;
  PreviousSource: TDataSource;
begin
  if FReading then
    Exit(True);
  if FWriting or FStarting or not TControl(Control).IsEnabled or not CanWrite or
    (csLoading in Control.ComponentState) then
    Exit(False);
  PreviousField := Field;
  PreviousSource := DataSource;
  FStarting := True;
  try
    Result := Edit and (DataSource = PreviousSource) and (Field = PreviousField) and CanWrite;
  finally
    FStarting := False;
    if FRefreshRequested then
    begin
      Result := False;
      Refresh(Self);
    end;
  end;
end;

procedure TModernFieldBinding.Changed;
begin
  if not FReading and not FWriting and Editing then
  begin
    FPending := True;
    Modified;
  end;
end;

procedure TModernFieldBinding.Flush;
begin
  if Editing and FPending and not FWriting then
  begin
    Modified;
    UpdateRecord;
  end;
end;

procedure TModernFieldBinding.Refresh(Sender: TObject);
begin
  if (csDestroying in Control.ComponentState) or (csLoading in Control.ComponentState) then
    Exit;
  Inc(FRevision);
  if FStarting or FWriting or FReading then
  begin
    FRefreshRequested := True;
    Exit;
  end;
  repeat
    FRefreshRequested := False;
    FPending := False;
    FReading := True;
    try
      FLoad(Self);
    finally
      FReading := False;
    end;
  until not FRefreshRequested;
end;

procedure TModernFieldBinding.RecordChanged(AField: TField);
begin
  if FStarting then
    Exit;
  if FPending and (AField = Field) then
  begin
    if FWriting then
      Inc(FRevision);
    Exit;
  end;
  inherited RecordChanged(AField);
end;

procedure TModernFieldBinding.UpdateData;
begin
  if FWriting or not FPending then
    Exit;
  FWriting := True;
  try
    try
      inherited UpdateData;
      FPending := False;
    except
      if Editing and FPending then
        Modified;
      raise;
    end;
  finally
    FWriting := False;
    if FRefreshRequested then
      Refresh(Self);
  end;
end;

procedure TModernFieldBinding.CheckTarget(AField: TField; Revision: QWord);
begin
  if (Field <> AField) or (FRevision <> Revision) or not Editing or not CanWrite then
    DatabaseError(rsBindingChanged);
end;

end.
