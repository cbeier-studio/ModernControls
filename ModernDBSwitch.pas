unit ModernDBSwitch;

{$mode objfpc}{$H+}
{$macro on}

interface

uses
  Classes, DB, Controls, LMessages, ModernFieldBinding, ModernSwitch;

type
  TModernDBSwitch = class(TModernSwitch)
    {$I ModernDBControl.inc}
    property Checked stored False;
  end;

implementation

uses SysUtils;

{$define DBControl:=TModernDBSwitch}
{$I ModernDBControlImpl.inc}

procedure TModernDBSwitch.LoadField(Sender: TObject);
begin
  Checked := (Field <> nil) and not Field.IsNull and Field.AsBoolean;
end;

procedure TModernDBSwitch.StoreField(Sender: TObject);
begin
  FBinding.CheckTarget(Field, FBinding.Revision);
  Field.AsBoolean := Checked;
end;

end.
