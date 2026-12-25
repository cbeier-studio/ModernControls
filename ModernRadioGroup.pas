unit ModernRadioGroup;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, ModernChoiceGroup, ModernRadioButton,
  ModernThemeManager;

type
  TModernRadioGroup = class(TCustomModernChoiceGroup)
  private
    FItemIndex: Integer;
    FRadioColors: array[0..4] of TColor;
    FShowFocusBorder: Boolean;
    FOnSelectionChanged: TNotifyEvent;
    procedure SetItemIndex(AValue: Integer);
    procedure SetShowFocusBorder(AValue: Boolean);
    function GetRadioColor(Index: Integer): TColor;
    procedure SetRadioColor(Index: Integer; AValue: TColor);
    procedure ApplyRadioAppearance(Button: TModernRadioButton);
    procedure UpdateSelection;
    procedure SelectionChanged;
    procedure RadioClick(Sender: TObject);
  protected
    function AcceptValueChange: Boolean; virtual;
    function CreateOption: TWinControl; override;
    procedure ItemsChanged(Sender: TObject); override;
    procedure SyncOptions; override;
    procedure SetThemeManager(AValue: TModernThemeManager); override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property ItemIndex: Integer read FItemIndex write SetItemIndex default -1;
    property CircleColor: TColor index 0 read GetRadioColor write SetRadioColor default clWindow;
    property CircleBorderColor: TColor index 1 read GetRadioColor write SetRadioColor default clBtnShadow;
    property CheckedColor: TColor index 2 read GetRadioColor write SetRadioColor default clHighlight;
    property DotColor: TColor index 3 read GetRadioColor write SetRadioColor default clHighlight;
    property FocusColor: TColor index 4 read GetRadioColor write SetRadioColor default clHighlight;
    property ShowFocusBorder: Boolean read FShowFocusBorder write SetShowFocusBorder default False;
    property OnSelectionChanged: TNotifyEvent read FOnSelectionChanged write FOnSelectionChanged;
  end;

implementation

constructor TModernRadioGroup.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FItemIndex := -1;
  FRadioColors[0] := clWindow;
  FRadioColors[1] := clBtnShadow;
  FRadioColors[2] := clHighlight;
  FRadioColors[3] := clHighlight;
  FRadioColors[4] := clHighlight;
end;

function TModernRadioGroup.AcceptValueChange: Boolean;
begin
  Result := True;
end;

procedure TModernRadioGroup.SetItemIndex(AValue: Integer);
begin
  if not (csLoading in ComponentState) then
    if (AValue < -1) or (AValue >= Items.Count) then
      AValue := -1;
  if FItemIndex = AValue then Exit;
  FItemIndex := AValue;
  if csLoading in ComponentState then Exit;
  UpdateSelection;
  if not AcceptValueChange then Exit;
  SelectionChanged;
end;

function TModernRadioGroup.GetRadioColor(Index: Integer): TColor;
begin
  Result := FRadioColors[Index];
end;

procedure TModernRadioGroup.SetRadioColor(Index: Integer; AValue: TColor);
var
  I: Integer;
begin
  if FRadioColors[Index] = AValue then Exit;
  FRadioColors[Index] := AValue;
  for I := 0 to OptionCount - 1 do
    ApplyRadioAppearance(TModernRadioButton(Options[I]));
end;

procedure TModernRadioGroup.SetShowFocusBorder(AValue: Boolean);
var
  I: Integer;
begin
  if FShowFocusBorder = AValue then Exit;
  FShowFocusBorder := AValue;
  for I := 0 to OptionCount - 1 do
    TModernRadioButton(Options[I]).ShowFocusBorder := AValue;
end;

procedure TModernRadioGroup.ApplyRadioAppearance(Button: TModernRadioButton);
begin
  Button.CircleColor := CircleColor;
  Button.BorderColor := CircleBorderColor;
  Button.CheckedColor := CheckedColor;
  Button.DotColor := DotColor;
  Button.FocusColor := FocusColor;
  Button.ShowFocusBorder := ShowFocusBorder;
end;

procedure TModernRadioGroup.SetThemeManager(AValue: TModernThemeManager);
var
  I: Integer;
begin
  inherited SetThemeManager(AValue);
  for I := 0 to OptionCount - 1 do
    TModernRadioButton(Options[I]).ThemeManager := AValue;
end;

function TModernRadioGroup.CreateOption: TWinControl;
var
  Button: TModernRadioButton;
begin
  Button := TModernRadioButton.Create(Self);
  try
    Button.ThemeManager := ThemeManager;
    ApplyRadioAppearance(Button);
    Button.OnClick := @RadioClick;
  except
    Button.Free;
    raise;
  end;
  Result := Button;
end;

procedure TModernRadioGroup.ItemsChanged(Sender: TObject);
var
  PreviousIndex: Integer;
begin
  PreviousIndex := FItemIndex;
  inherited ItemsChanged(Sender);
  if PreviousIndex <> FItemIndex then SelectionChanged;
end;

procedure TModernRadioGroup.SyncOptions;
begin
  if (FItemIndex < -1) or (FItemIndex >= Items.Count) then
    FItemIndex := -1;
  UpdateSelection;
end;

procedure TModernRadioGroup.UpdateSelection;
var
  I: Integer;
begin
  for I := 0 to OptionCount - 1 do
  begin
    TModernRadioButton(Options[I]).Checked := I = FItemIndex;
    TModernRadioButton(Options[I]).TabStop := (I = FItemIndex) or ((FItemIndex = -1) and (I = 0));
  end;
end;

procedure TModernRadioGroup.SelectionChanged;
begin
  if ([csLoading, csDesigning, csDestroying] * ComponentState = []) and
    Assigned(FOnSelectionChanged) then
    FOnSelectionChanged(Self);
end;

procedure TModernRadioGroup.RadioClick(Sender: TObject);
var
  I: Integer;
begin
  I := IndexOfOption(Sender);
  if I >= 0 then ItemIndex := I;
end;

initialization
  RegisterClass(TModernRadioGroup);

end.
