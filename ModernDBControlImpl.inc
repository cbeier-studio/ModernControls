constructor DBControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FBinding := TModernFieldBinding.Create(Self, @LoadField, @StoreField);
  FBinding.Refresh(Self);
end;

destructor DBControl.Destroy;
begin
  FBinding.Free;
  FBinding := nil;
  inherited Destroy;
end;

function DBControl.GetDataSource: TDataSource;
begin
  Result := FBinding.DataSource;
end;

function DBControl.GetDataField: string;
begin
  Result := FBinding.FieldName;
end;

function DBControl.GetField: TField;
begin
  Result := FBinding.Field;
end;

procedure DBControl.SetDataSource(AValue: TDataSource);
begin
  FBinding.BindSource(AValue);
end;

procedure DBControl.SetDataField(const AValue: string);
begin
  FBinding.FieldName := AValue;
end;

function DBControl.GetDBReadOnly: Boolean;
begin
  Result := FBinding.ReadOnly;
end;

procedure DBControl.SetDBReadOnly(AValue: Boolean);
begin
  if FBinding.ReadOnly <> AValue then
  begin
    FBinding.ReadOnly := AValue;
    FBinding.Reset;
  end;
end;

procedure DBControl.Loaded;
begin
  inherited Loaded;
  FBinding.Refresh(Self);
end;

procedure DBControl.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (FBinding <> nil) and (AComponent = FBinding.DataSource) then
    FBinding.BindSource(nil);
end;

procedure DBControl.CMGetDataLink(var Message: TLMessage);
begin
  Message.Result := PtrInt(FBinding);
end;

function DBControl.ExecuteAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited ExecuteAction(AAction) or ((FBinding <> nil) and FBinding.ExecuteAction(AAction));
end;

function DBControl.UpdateAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited UpdateAction(AAction) or ((FBinding <> nil) and FBinding.UpdateAction(AAction));
end;

function DBControl.AcceptValueChange: Boolean;
begin
  Result := True;
  if (FBinding = nil) or FBinding.Reading or
    (ComponentState * [csDesigning, csLoading, csDestroying] <> []) then Exit;
  Result := False;
  try
    if (Field = nil) or (Field.FieldKind <> fkData) or not FBinding.BeginChange then Exit;
    FBinding.Changed;
    FBinding.Flush;
    Result := True;
  finally
    if not Result then FBinding.Reset;
  end;
end;
