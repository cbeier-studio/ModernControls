unit ModernComponentGuard;

{$mode objfpc}{$H+}

interface

uses Classes;

type
  TModernComponentGuard = class(TComponent)
  private
    FTarget: TComponent;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(ATarget: TComponent); override;
    property Target: TComponent read FTarget;
  end;

implementation

constructor TModernComponentGuard.Create(ATarget: TComponent);
begin
  inherited Create(nil);
  FTarget := ATarget;
  FTarget.FreeNotification(Self);
end;

procedure TModernComponentGuard.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent = FTarget) then
    FTarget := nil;
  inherited Notification(AComponent, Operation);
end;

end.
