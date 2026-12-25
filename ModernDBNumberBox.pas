unit ModernDBNumberBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, ModernNumberBox;

type
  TModernDBNumberBox = class(TModernNumberBox)
  protected
    procedure LoadBoundField; override;
    procedure StoreBoundField(AField: TField; const Candidate: string); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Reset;
    property Field: TField read GetBoundField;
  published
    property DataSource;
    property DataField;
    property ReadOnly: Boolean read GetBoundReadOnly write SetBoundReadOnly default False;
    property Text stored False;
    property Value stored False;
  end;

implementation

uses
  SysUtils;

constructor TModernDBNumberBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CreateDataBinding;
end;

procedure TModernDBNumberBox.Reset;
begin
  DataBinding.Reset;
end;

procedure TModernDBNumberBox.LoadBoundField;
begin
  if (Field = nil) or Field.IsNull then
    Text := ''
  else if Field.DataType in [ftSmallint, ftInteger, ftWord, ftLargeint, ftAutoInc] then
    Text := IntToStr(Field.AsLargeInt)
  else if Field.DataType in [ftFloat, ftCurrency, ftBCD, ftFMTBcd] then
    Text := FormatNumber(Field.AsFloat)
  else
    Text := Field.Text;
end;

procedure TModernDBNumberBox.StoreBoundField(AField: TField; const Candidate: string);
var
  IntegerValue: Int64;
  FloatValue: Double;
begin
  case Parse(Candidate, IntegerValue, FloatValue) of
    mnsEmpty: AField.Clear;
    mnsValid:
      if ValueType = mntInteger then
        AField.AsLargeInt := IntegerValue
      else
        AField.AsFloat := FloatValue;
  end;
end;

end.
