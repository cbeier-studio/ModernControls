unit ModernDBDateEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, ModernDateEdit;

type
  TModernDBDateEdit = class(TModernDateEdit)
  private
    FTextForNull: string;
    procedure SetTextForNull(const Value: string);
  protected
    function EmptyDisplayText: string; override;
    procedure LoadBoundField; override;
    procedure StoreBoundField(AField: TField; const Value: string); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Reset;
    property Field: TField read GetBoundField;
  published
    property DataSource;
    property DataField;
    property ReadOnly: Boolean read GetBoundReadOnly write SetBoundReadOnly default False;
    property Text stored False;
    property TextForNull: string read FTextForNull write SetTextForNull;
  end;

implementation

uses
  SysUtils, DateUtils;

constructor TModernDBDateEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CreateDataBinding;
end;

procedure TModernDBDateEdit.Reset;
begin
  DataBinding.Reset;
end;

procedure TModernDBDateEdit.SetTextForNull(const Value: string);
begin
  if FTextForNull = Value then Exit;
  FTextForNull := Value;
  Invalidate;
end;

function TModernDBDateEdit.EmptyDisplayText: string;
begin
  if (FTextForNull <> '') and (Field <> nil) and Field.IsNull then
    Result := FTextForNull
  else
    Result := inherited EmptyDisplayText;
end;

procedure TModernDBDateEdit.LoadBoundField;
begin
  if (Field = nil) or Field.IsNull then
    Text := ''
  else if Field.DataType in [ftDate, ftDateTime, ftTimeStamp] then
    Text := FormatDate(DateOf(Field.AsDateTime))
  else
    Text := Field.Text;
  Invalidate;
end;

procedure TModernDBDateEdit.StoreBoundField(AField: TField; const Value: string);
var
  ValuePart: TDateTime;
begin
  case ParseDate(Value, ValuePart) of
    mdsEmpty: AField.Clear;
    mdsValid:
      begin
        if not AField.IsNull and (AField.DataType in [ftDateTime, ftTimeStamp]) then
          ValuePart := ComposeDateTime(ValuePart, AField.AsDateTime);
        AField.AsDateTime := ValuePart;
      end;
  end;
end;

end.
