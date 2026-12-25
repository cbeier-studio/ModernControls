unit ModernToggleButton;

{$mode objfpc}{$H+}

interface

uses Classes, Graphics, Buttons, StdCtrls, ImgList, ModernBitButton;

type
  TModernToggleButton = class(TModernBitButton)
  private
    FState: TCheckBoxState;
    FAllowGrayed: Boolean;
    FCheckedImageIndex, FGrayedImageIndex: TImageIndex;
    FOnChange: TNotifyEvent;
    function GetChecked: Boolean;
    procedure SetChecked(Value: Boolean);
    procedure SetState(Value: TCheckBoxState);
    procedure SetStateImage(Index: Integer; Value: TImageIndex);
    function GetStateImage(Index: Integer): TImageIndex;
  protected
    function AdjustStateFill(AState: TButtonState; Fill, RestFill: TColor): TColor; override;
    function CurrentState: TButtonState; override;
    function EffectiveImageIndex: Integer; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Click; override;
  published
    property AllowGrayed: Boolean read FAllowGrayed write FAllowGrayed default False;
    property Checked: Boolean read GetChecked write SetChecked stored False;
    property State: TCheckBoxState read FState write SetState default cbUnchecked;
    property CheckedImageIndex: TImageIndex index 0 read GetStateImage write SetStateImage default -1;
    property GrayedImageIndex: TImageIndex index 1 read GetStateImage write SetStateImage default -1;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

implementation

uses ModernButton, ModernComponentGuard;

constructor TModernToggleButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FCheckedImageIndex := -1;
  FGrayedImageIndex := -1;
end;

function TModernToggleButton.GetChecked: Boolean;
begin
  Result := FState = cbChecked;
end;

procedure TModernToggleButton.SetChecked(Value: Boolean);
begin
  if Value then State := cbChecked else State := cbUnchecked;
end;

procedure TModernToggleButton.SetState(Value: TCheckBoxState);
begin
  if FState = Value then Exit;
  FState := Value;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
  if (ComponentState * [csLoading, csDesigning, csDestroying] = []) and
    Assigned(FOnChange) then FOnChange(Self);
end;

function TModernToggleButton.GetStateImage(Index: Integer): TImageIndex;
begin
  if Index = 0 then Result := FCheckedImageIndex else Result := FGrayedImageIndex;
end;

procedure TModernToggleButton.SetStateImage(Index: Integer; Value: TImageIndex);
begin
  if Index = 0 then FCheckedImageIndex := Value else FGrayedImageIndex := Value;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

function TModernToggleButton.AdjustStateFill(AState: TButtonState; Fill, RestFill: TColor): TColor;
begin
  Result := inherited AdjustStateFill(AState, Fill, RestFill);
  if (State = cbGrayed) and (AState in [bsExclusive, bsDown]) and (Result <> clNone) then
    Result := ModernBlendColor(Result, RestFill, 30);
end;

function TModernToggleButton.CurrentState: TButtonState;
begin
  Result := inherited CurrentState;
  if (FState <> cbUnchecked) and (Result in [bsUp, bsHot]) then
    Result := bsExclusive;
end;

function TModernToggleButton.EffectiveImageIndex: Integer;
begin
  Result := inherited EffectiveImageIndex;
  if (FState = cbChecked) and (FCheckedImageIndex >= 0) then
    Result := FCheckedImageIndex
  else if (FState = cbGrayed) and (FGrayedImageIndex >= 0) then
    Result := FGrayedImageIndex;
end;

procedure TModernToggleButton.Click;
var
  Guard: TModernComponentGuard;
begin
  if not IsEnabled or (ComponentState * [csDesigning, csDestroying] <> []) then Exit;
  Guard := TModernComponentGuard.Create(Self);
  try
    case FState of
      cbUnchecked: State := cbChecked;
      cbChecked: if AllowGrayed then State := cbGrayed else State := cbUnchecked;
      cbGrayed: State := cbUnchecked;
    end;
    if Guard.Target <> nil then inherited Click;
  finally
    Guard.Free;
  end;
end;

end.
