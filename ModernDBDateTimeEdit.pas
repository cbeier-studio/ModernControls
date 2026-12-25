unit ModernDBDateTimeEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, ModernDateTimeEdit;

type
  TModernDBDateTimeEdit = class(TModernDateTimeEdit)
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
  SysUtils;

constructor TModernDBDateTimeEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CreateDataBinding;
end;

procedure TModernDBDateTimeEdit.Reset;
begin
  DataBinding.Reset;
end;

procedure TModernDBDateTimeEdit.SetTextForNull(const Value: string);
begin
  if FTextForNull = Value then Exit;
  FTextForNull := Value;
  Invalidate;
end;

function TModernDBDateTimeEdit.EmptyDisplayText: string;
begin
  if (FTextForNull <> '') and (Field <> nil) and Field.IsNull then
    Result := FTextForNull
  else
    Result := inherited EmptyDisplayText;
end;

procedure TModernDBDateTimeEdit.LoadBoundField;
begin
  if (Field = nil) or Field.IsNull then
    Text := ''
  else if Field.DataType in [ftDateTime, ftTimeStamp] then
    DateTime := Field.AsDateTime
  else
    Text := Field.Text;
  Invalidate;
end;

procedure TModernDBDateTimeEdit.StoreBoundField(AField: TField; const Value: string);
var
  ValuePart: TDateTime;
begin
  if Trim(Value) = '' then AField.Clear
  else if TryParseDateTime(Value, ValuePart) then AField.AsDateTime := ValuePart
  else DatabaseError('Invalid date and time.');
end;

end.
