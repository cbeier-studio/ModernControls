unit ModernDBTimeEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, ModernTimeEdit;

type
  TModernDBTimeEdit = class(TModernTimeEdit)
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

constructor TModernDBTimeEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CreateDataBinding;
end;

procedure TModernDBTimeEdit.Reset;
begin
  DataBinding.Reset;
end;

procedure TModernDBTimeEdit.SetTextForNull(const Value: string);
begin
  if FTextForNull = Value then Exit;
  FTextForNull := Value;
  Invalidate;
end;

function TModernDBTimeEdit.EmptyDisplayText: string;
begin
  if (FTextForNull <> '') and (Field <> nil) and Field.IsNull then
    Result := FTextForNull
  else
    Result := inherited EmptyDisplayText;
end;

procedure TModernDBTimeEdit.LoadBoundField;
begin
  if (Field = nil) or Field.IsNull then
    Text := ''
  else if Field.DataType in [ftTime, ftDateTime, ftTimeStamp] then
    Text := FormatTime(TimeOf(Field.AsDateTime))
  else
    Text := Field.Text;
  Invalidate;
end;

procedure TModernDBTimeEdit.StoreBoundField(AField: TField; const Value: string);
var
  ValuePart: TDateTime;
begin
  case ParseTime(Value, ValuePart) of
    mtsEmpty: AField.Clear;
    mtsValid:
      begin
        if not AField.IsNull and (AField.DataType in [ftDateTime, ftTimeStamp]) then
          ValuePart := ComposeDateTime(AField.AsDateTime, ValuePart);
        AField.AsDateTime := ValuePart;
      end;
  end;
end;

end.
