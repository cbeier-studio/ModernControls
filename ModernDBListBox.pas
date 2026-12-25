unit ModernDBListBox;

{$mode objfpc}{$H+}
{$macro on}

interface

uses
  Classes, DB, Controls, LMessages, ModernFieldBinding, ModernListBox;

type
  TModernDBListBox = class(TModernListBox)
  protected
    procedure ItemsDidChange; override;
    {$I ModernDBControl.inc}
    property ItemIndex stored False;
  end;

implementation

uses SysUtils;

{$define DBControl:=TModernDBListBox}
{$I ModernDBControlImpl.inc}

procedure TModernDBListBox.ItemsDidChange;
begin
  inherited;
  if FBinding <> nil then FBinding.Refresh(Self);
end;

procedure TModernDBListBox.LoadField(Sender: TObject);
begin
  if (Field = nil) or Field.IsNull then
    ItemIndex := -1
  else
    ItemIndex := Items.IndexOf(Field.AsString);
end;

procedure TModernDBListBox.StoreField(Sender: TObject);
begin
  FBinding.CheckTarget(Field, FBinding.Revision);
  if ItemIndex < 0 then Field.Clear
  else Field.AsString := Items[ItemIndex];
end;

end.
