unit ModernDBComboBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, DB, ModernComboBox;

type
  TModernDBComboBox = class(TModernComboBox)
  protected
    function BoundTextReadOnly: Boolean; override;
    procedure LoadBoundField; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Reset;
    property Field: TField read GetBoundField;
  published
    property DataSource;
    property DataField;
    property ReadOnly: Boolean read GetBoundReadOnly write SetBoundReadOnly default False;
    property Text stored False;
    property ItemIndex stored False;
  end;

implementation

uses
  StdCtrls;

constructor TModernDBComboBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CreateDataBinding;
end;

procedure TModernDBComboBox.Reset;
begin
  DataBinding.Reset;
end;

function TModernDBComboBox.BoundTextReadOnly: Boolean;
begin
  Result := not (Style in [csDropDown, csSimple, csOwnerDrawEditableFixed, csOwnerDrawEditableVariable]);
end;

procedure TModernDBComboBox.LoadBoundField;
var
  Value: string;
  Index: Integer;
begin
  Value := '';
  if Field <> nil then
    Value := Field.Text;
  Index := Items.IndexOf(Value);
  if Index >= 0 then
    ItemIndex := Index
  else
    Text := Value;
end;

end.
