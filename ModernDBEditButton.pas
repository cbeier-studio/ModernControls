unit ModernDBEditButton;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, ModernEditButton;

type
  TModernDBEditButton = class(TModernEditButton)
  private
    FConfiguredMask: string;
    procedure SetConfiguredMask(const Value: string);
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
    property EditMask: string read FConfiguredMask write SetConfiguredMask;
  end;

implementation

constructor TModernDBEditButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CreateDataBinding;
end;

procedure TModernDBEditButton.Reset;
begin
  DataBinding.Reset;
end;

procedure TModernDBEditButton.SetConfiguredMask(const Value: string);
begin
  if FConfiguredMask <> Value then
  begin
    FConfiguredMask := Value;
    DataBinding.Refresh(Self);
  end;
end;

procedure TModernDBEditButton.LoadBoundField;
var
  Mask, Value: string;
begin
  Mask := FConfiguredMask;
  Value := '';
  if Field <> nil then
  begin
    if Mask = '' then
      Mask := Field.EditMask;
    if (Mask <> '') or (BoundFocus and CanWriteBoundField) then
      Value := Field.Text
    else
      Value := Field.DisplayText;
  end;
  ApplyEditMask(Mask, Value, True);
end;

procedure TModernDBEditButton.StoreBoundField(AField: TField; const Value: string);
var
  StoredValue: string;
begin
  if not TryFormatValue(Value, StoredValue) then
    DatabaseError(ValidationMessage);
  inherited StoreBoundField(AField, StoredValue);
end;

end.
