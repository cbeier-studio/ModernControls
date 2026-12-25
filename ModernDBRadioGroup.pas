unit ModernDBRadioGroup;

{$mode objfpc}{$H+}
{$macro on}

interface

uses
  Classes, DB, Controls, LMessages, ModernFieldBinding, ModernRadioGroup;

type
  TModernDBRadioGroup = class(TModernRadioGroup)
  protected
    procedure ItemsChanged(Sender: TObject); override;
    {$I ModernDBControl.inc}
    property ItemIndex stored False;
  end;

implementation

uses SysUtils;

{$define DBControl:=TModernDBRadioGroup}
{$I ModernDBControlImpl.inc}

procedure TModernDBRadioGroup.ItemsChanged(Sender: TObject);
begin
  inherited;
  if FBinding <> nil then FBinding.Refresh(Self);
end;

procedure TModernDBRadioGroup.LoadField(Sender: TObject);
begin
  if (Field = nil) or Field.IsNull then
    ItemIndex := -1
  else
    ItemIndex := Items.IndexOf(Field.AsString);
end;

procedure TModernDBRadioGroup.StoreField(Sender: TObject);
begin
  FBinding.CheckTarget(Field, FBinding.Revision);
  if ItemIndex < 0 then Field.Clear
  else Field.AsString := Items[ItemIndex];
end;

end.
