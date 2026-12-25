unit ModernDBEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, DB, DBCtrls, LMessages, ModernMaskEdit;

type
  TModernDBEdit = class(TCustomModernMaskEdit)
  private
    FDataLink: TFieldDataLink;
    FEditMask: string;
    FFieldRevision: QWord;
    FLoadingField, FWritingField, FEditDisplay, FStartingEdit, FEditValueLoaded: Boolean;
    function GetDataField: string;
    function GetDataSource: TDataSource;
    function GetField: TField;
    function GetReadOnly: Boolean;
    procedure SetDataField(const AValue: string);
    procedure SetDataSource(AValue: TDataSource);
    procedure SetReadOnly(AValue: Boolean);
    procedure SetDBEditMask(const AValue: string);
    function CanEditField: Boolean;
    procedure LoadField(ForEditing: Boolean);
    procedure DataChange(Sender: TObject);
    procedure UpdateData(Sender: TObject);
    procedure CMGetDataLink(var Message: TLMessage); message CM_GETDATALINK;
  protected
    function BeginTextChange: Boolean; override;
    function ReplacementMaxLength: Integer; override;
    procedure Changed; override;
    procedure RealSetText(const AValue: TCaption); override;
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure EditingDone; override;
    procedure Reset;
    function ExecuteAction(AAction: TBasicAction): Boolean; override;
    function UpdateAction(AAction: TBasicAction): Boolean; override;
    property Field: TField read GetField;
  published
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property DataField: string read GetDataField write SetDataField;
    property EditMask: string read FEditMask write SetDBEditMask;
    property ReadOnly: Boolean read GetReadOnly write SetReadOnly default False;
    property Text stored False;
  end;

implementation

uses
  LCLType;

resourcestring
  rsInvalidFieldValue = 'Invalid field value.';
  rsFieldChangedDuringValidation = 'The field binding changed during validation.';

type
  TModernEditDataLink = class(TFieldDataLink)
  protected
    procedure UpdateData; override;
  end;

procedure TModernEditDataLink.UpdateData;
begin
  try
    inherited UpdateData;
  except
    if Editing then
      Modified;
    raise;
  end;
end;

constructor TModernDBEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDataLink := TModernEditDataLink.Create;
  FDataLink.Control := Self;
  FDataLink.OnDataChange := @DataChange;
  FDataLink.OnUpdateData := @UpdateData;
  inherited ReadOnly := True;
end;

destructor TModernDBEdit.Destroy;
begin
  if FDataLink <> nil then
    FDataLink.OnDataChange := nil;
  FreeAndNil(FDataLink);
  inherited Destroy;
end;

function TModernDBEdit.GetDataField: string;
begin
  Result := FDataLink.FieldName;
end;

function TModernDBEdit.GetDataSource: TDataSource;
begin
  Result := FDataLink.DataSource;
end;

function TModernDBEdit.GetField: TField;
begin
  Result := FDataLink.Field;
end;

function TModernDBEdit.GetReadOnly: Boolean;
begin
  Result := (FDataLink <> nil) and FDataLink.ReadOnly;
end;

procedure TModernDBEdit.SetDataField(const AValue: string);
begin
  FDataLink.FieldName := AValue;
end;

procedure TModernDBEdit.SetDataSource(AValue: TDataSource);
begin
  ChangeDataSource(Self, FDataLink, AValue);
end;

procedure TModernDBEdit.SetReadOnly(AValue: Boolean);
begin
  if FDataLink.ReadOnly = AValue then
    Exit;
  FDataLink.ReadOnly := AValue;
  Reset;
end;

procedure TModernDBEdit.SetDBEditMask(const AValue: string);
begin
  if FEditMask = AValue then
    Exit;
  FEditMask := AValue;
  Reset;
end;

function TModernDBEdit.CanEditField: Boolean;
begin
  Result := FDataLink.Active and (Field <> nil) and
    (Field.FieldKind = fkData) and (Field.DataType <> ftAutoInc) and FDataLink.CanModify;
end;

procedure TModernDBEdit.DataChange(Sender: TObject);
begin
  Inc(FFieldRevision);
  LoadField(FEditDisplay);
end;

procedure TModernDBEdit.LoadField(ForEditing: Boolean);
var
  Value, Mask: string;
  Editable: Boolean;
begin
  if FStartingEdit or FWritingField or FLoadingField or
    (csLoading in ComponentState) or (csDestroying in ComponentState) then
    Exit;
  Editable := CanEditField;
  inherited ReadOnly := not Editable;
  Mask := '';
  Value := '';
  FLoadingField := True;
  FEditValueLoaded := ForEditing and Editable;
  try
    if Field <> nil then
    begin
      if FEditValueLoaded then
      begin
        Mask := FEditMask;
        if Mask = '' then
          Mask := Field.EditMask;
        Value := Field.Text;
      end
      else
        Value := Field.DisplayText;
    end;
    ApplyEditMask(Mask, Value, True);
    ClearUndo;
    ClearValidation;
    Modified := False;
  finally
    FLoadingField := False;
  end;
end;

function TModernDBEdit.BeginTextChange: Boolean;
var
  WholeValueSelected: Boolean;
begin
  Result := False;
  if FLoadingField or FWritingField or FStartingEdit or not Enabled or not CanEditField then
    Exit;
  FStartingEdit := True;
  try
    Result := FDataLink.Edit and CanEditField;
  finally
    FStartingEdit := False;
  end;
  if Result and not FEditValueLoaded then
  begin
    WholeValueSelected := (SelStart = 0) and (SelLength > 0) and (SelText = Text);
    LoadField(True);
    if WholeValueSelected then
      SelectAll;
    Result := FDataLink.Editing and CanEditField;
  end;
end;

function TModernDBEdit.ReplacementMaxLength: Integer;
begin
  Result := inherited ReplacementMaxLength;
  if (Result = 0) and (Field <> nil) and
    (Field.DataType in [ftString, ftFixedChar, ftWideString, ftFixedWideChar]) then
    Result := Field.Size;
end;

procedure TModernDBEdit.Changed;
begin
  if (FDataLink <> nil) and not FLoadingField and FDataLink.Editing then
    FDataLink.Modified;
  inherited Changed;
end;

procedure TModernDBEdit.RealSetText(const AValue: TCaption);
begin
  if FLoadingField or ((FDataLink <> nil) and FDataLink.Editing and BeginTextChange) then
    inherited RealSetText(AValue);
end;

procedure TModernDBEdit.UpdateData(Sender: TObject);
var
  BoundField: TField;
  Candidate, Value: string;
  Revision: QWord;
begin
  BoundField := Field;
  Revision := FFieldRevision;
  if FWritingField or not CanEditField then
    DatabaseError(rsInvalidFieldValue);
  FWritingField := True;
  try
    if not TryValidate(Candidate) or not TryFormatValue(Candidate, Value) then
    begin
      if ValidationMessage <> '' then
        DatabaseError(ValidationMessage);
      DatabaseError(rsInvalidFieldValue);
    end;
    if (FFieldRevision <> Revision) or (Field <> BoundField) or
      not FDataLink.Editing or not CanEditField then
      DatabaseError(rsFieldChangedDuringValidation);
    BoundField.Text := Value;
    Modified := False;
  finally
    FWritingField := False;
  end;
end;

procedure TModernDBEdit.Loaded;
begin
  inherited Loaded;
  Reset;
end;

procedure TModernDBEdit.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (FDataLink <> nil) and (AComponent = DataSource) then
    DataSource := nil;
end;

procedure TModernDBEdit.CMGetDataLink(var Message: TLMessage);
begin
  Message.Result := PtrInt(FDataLink);
end;

procedure TModernDBEdit.DoEnter;
begin
  FEditDisplay := True;
  if not FEditValueLoaded then
    LoadField(True);
  inherited DoEnter;
end;

procedure TModernDBEdit.DoExit;
begin
  if not (csDestroying in ComponentState) then
  begin
    if FDataLink.Editing then
      FDataLink.UpdateRecord;
    FEditDisplay := False;
    DataChange(FDataLink);
  end;
  inherited DoExit;
end;

procedure TModernDBEdit.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if (Key = VK_ESCAPE) and FDataLink.Editing then
  begin
    Reset;
    SelectAll;
    Key := 0;
  end;
end;

procedure TModernDBEdit.EditingDone;
begin
  if FDataLink.Editing then
    FDataLink.UpdateRecord;
  inherited EditingDone;
end;

procedure TModernDBEdit.Reset;
begin
  FDataLink.Reset;
end;

function TModernDBEdit.ExecuteAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited ExecuteAction(AAction) or
    ((FDataLink <> nil) and FDataLink.ExecuteAction(AAction));
end;

function TModernDBEdit.UpdateAction(AAction: TBasicAction): Boolean;
begin
  Result := inherited UpdateAction(AAction) or
    ((FDataLink <> nil) and FDataLink.UpdateAction(AAction));
end;

end.
