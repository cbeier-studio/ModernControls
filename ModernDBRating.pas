unit ModernDBRating;

{$mode objfpc}{$H+}
{$macro on}

interface

uses
  Classes, DB, Controls, LMessages, ModernFieldBinding, ModernRating;

type
  TModernDBRating = class(TModernRating)
    {$I ModernDBControl.inc}
    property Value stored False;
  end;

implementation

uses SysUtils;

{$define DBControl:=TModernDBRating}
{$I ModernDBControlImpl.inc}

procedure TModernDBRating.LoadField(Sender: TObject);
begin
  inherited ReadOnly := not FBinding.CanWrite;
  if (Field = nil) or Field.IsNull then Value := 0
  else Value := Field.AsFloat;
end;

procedure TModernDBRating.StoreField(Sender: TObject);
begin
  FBinding.CheckTarget(Field, FBinding.Revision);
  Field.AsFloat := Value;
end;

end.
