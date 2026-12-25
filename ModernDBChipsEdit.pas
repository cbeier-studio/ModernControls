unit ModernDBChipsEdit;

{$mode objfpc}{$H+}
{$macro on}

interface

uses
  Classes, DB, Controls, LMessages, ModernFieldBinding, ModernChips;

type
  TModernDBChipsEdit = class(TModernChipsEdit)
    {$I ModernDBControl.inc}
    property Items stored False;
    property Text stored False;
  end;

implementation

uses SysUtils;

{$define DBControl:=TModernDBChipsEdit}
{$I ModernDBControlImpl.inc}

procedure TModernDBChipsEdit.LoadField(Sender: TObject);
begin
  inherited ReadOnly := not FBinding.CanWrite;
  Text := '';
  if (Field = nil) or Field.IsNull then Items.Clear
  else DelimitedText := Field.AsString;
end;

procedure TModernDBChipsEdit.StoreField(Sender: TObject);
var
  Encoded: string;
begin
  FBinding.CheckTarget(Field, FBinding.Revision);
  if Items.Count = 0 then
    Field.Clear
  else
  begin
    Encoded := DelimitedText;
    if (Field.DataType in [ftString, ftFixedChar]) and (Field.Size > 0) and
      (Length(Encoded) > Field.Size) then
      DatabaseError('The chips exceed the field size.');
    Field.AsString := Encoded;
  end;
end;

end.
