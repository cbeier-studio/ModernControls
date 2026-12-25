unit ModernDBSliderEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, ModernSliderEdit;

type
  TModernDBSliderEdit = class(TModernSliderEdit)
  protected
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
  end;

implementation

uses SysUtils;

constructor TModernDBSliderEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CreateDataBinding;
end;

procedure TModernDBSliderEdit.Reset;
begin
  DataBinding.Reset;
end;

procedure TModernDBSliderEdit.LoadBoundField;
begin
  if (Field = nil) or Field.IsNull then
  begin
    if Slider.RangeMode then Slider.SetRange(Slider.Min, Slider.Max)
    else Slider.Value := Slider.Min;
    Text := '';
  end
  else if Text = Field.AsString then SyncSliderFromText
  else Text := Field.AsString;
end;

procedure TModernDBSliderEdit.StoreBoundField(AField: TField; const Value: string);
begin
  if Slider.RangeMode then
    AField.AsString := Value
  else
    AField.AsInteger := StrToInt(Trim(Value));
end;

end.
