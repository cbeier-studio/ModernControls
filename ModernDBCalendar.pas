unit ModernDBCalendar;

{$mode objfpc}{$H+}
{$macro on}

interface

uses
  Classes, DB, Controls, LMessages, ModernFieldBinding, ModernCalendar;

type
  TModernDBCalendar = class(TModernCalendar)
    {$I ModernDBControl.inc}
    property DateTime stored False;
  end;

implementation

uses SysUtils, DateUtils;

{$define DBControl:=TModernDBCalendar}
{$I ModernDBControlImpl.inc}

procedure TModernDBCalendar.LoadField(Sender: TObject);
begin
  if (Field = nil) or Field.IsNull then DateTime := SysUtils.Date
  else DateTime := DateOf(Field.AsDateTime);
end;

procedure TModernDBCalendar.StoreField(Sender: TObject);
begin
  FBinding.CheckTarget(Field, FBinding.Revision);
  if not Field.IsNull and (Field.DataType in [ftDateTime, ftTimeStamp]) then
    Field.AsDateTime := ComposeDateTime(DateTime, Field.AsDateTime)
  else
    Field.AsDateTime := DateTime;
end;

end.
