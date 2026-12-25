unit ModernCheckGroup;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, ExtCtrls, Graphics, ModernChoiceGroup, ModernCheckBox,
  ModernThemeManager;

type
  TModernCheckGroup = class(TCustomModernChoiceGroup)
  private
    FBoxColors: array[0..4] of TColor;
    FBoxCornerRadius: Integer;
    FShowFocusBorder, FHasPendingCheckedIndices: Boolean;
    FPendingCheckedIndices: String;
    FOnItemClick: TCheckGroupClicked;
    function GetChecked(Index: Integer): Boolean;
    procedure SetChecked(Index: Integer; AValue: Boolean);
    function GetCheckEnabled(Index: Integer): Boolean;
    procedure SetCheckEnabled(Index: Integer; AValue: Boolean);
    function GetCheckedIndices: String;
    procedure SetCheckedIndices(const AValue: String);
    function GetBoxColor(Index: Integer): TColor;
    procedure SetBoxColor(Index: Integer; AValue: TColor);
    procedure SetBoxCornerRadius(AValue: Integer);
    procedure SetShowFocusBorder(AValue: Boolean);
    procedure ApplyCheckAppearance(Button: TModernCheckBox);
    procedure OptionClicked(Sender: TObject);
  protected
    procedure Loaded; override;
    function CreateOption: TWinControl; override;
    procedure SetThemeManager(AValue: TModernThemeManager); override;
  public
    constructor Create(AOwner: TComponent); override;
    property Checked[Index: Integer]: Boolean read GetChecked write SetChecked;
    property CheckEnabled[Index: Integer]: Boolean read GetCheckEnabled write SetCheckEnabled;
  published
    property CheckedIndices: String read GetCheckedIndices write SetCheckedIndices;
    property BoxColor: TColor index 0 read GetBoxColor write SetBoxColor default clWindow;
    property BoxBorderColor: TColor index 1 read GetBoxColor write SetBoxColor default clBtnShadow;
    property CheckedColor: TColor index 2 read GetBoxColor write SetBoxColor default clHighlight;
    property MarkColor: TColor index 3 read GetBoxColor write SetBoxColor default clHighlightText;
    property FocusColor: TColor index 4 read GetBoxColor write SetBoxColor default clHighlight;
    property BoxCornerRadius: Integer read FBoxCornerRadius write SetBoxCornerRadius default 4;
    property ShowFocusBorder: Boolean read FShowFocusBorder write SetShowFocusBorder default False;
    property OnItemClick: TCheckGroupClicked read FOnItemClick write FOnItemClick;
  end;

implementation

uses SysUtils, Math;

type
  TCheckGroupOption = class(TModernCheckBox)
  public
    procedure Click; override;
  end;

procedure TCheckGroupOption.Click;
var
  WasChecked: Boolean;
begin
  WasChecked := Checked;
  inherited Click;
  // Notify after the checkbox has finished its own click transaction.
  if (WasChecked <> Checked) and (Parent is TModernCheckGroup) then
    TModernCheckGroup(Parent).OptionClicked(Self);
end;

constructor TModernCheckGroup.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FBoxColors[0] := clWindow;
  FBoxColors[1] := clBtnShadow;
  FBoxColors[2] := clHighlight;
  FBoxColors[3] := clHighlightText;
  FBoxColors[4] := clHighlight;
  FBoxCornerRadius := 4;
end;

function TModernCheckGroup.GetChecked(Index: Integer): Boolean;
begin
  Result := TModernCheckBox(Options[Index]).Checked;
end;

procedure TModernCheckGroup.SetChecked(Index: Integer; AValue: Boolean);
begin
  TModernCheckBox(Options[Index]).Checked := AValue;
end;

function TModernCheckGroup.GetCheckEnabled(Index: Integer): Boolean;
begin
  Result := Options[Index].Enabled;
end;

procedure TModernCheckGroup.SetCheckEnabled(Index: Integer; AValue: Boolean);
begin
  Options[Index].Enabled := AValue;
end;

function TModernCheckGroup.GetCheckedIndices: String;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to OptionCount - 1 do
    if Checked[I] then
    begin
      if Result <> '' then Result := Result + ',';
      Result := Result + IntToStr(I);
    end;
end;

procedure TModernCheckGroup.SetCheckedIndices(const AValue: String);
var
  Tokens: TStringList;
  Marked: array of Boolean;
  I, Index: Integer;
begin
  if csLoading in ComponentState then
  begin
    FPendingCheckedIndices := AValue;
    FHasPendingCheckedIndices := True;
    Exit;
  end;

  SetLength(Marked, OptionCount);
  Tokens := TStringList.Create;
  try
    Tokens.StrictDelimiter := True;
    Tokens.Delimiter := ',';
    Tokens.DelimitedText := AValue;
    for I := 0 to Tokens.Count - 1 do
      if TryStrToInt(Trim(Tokens[I]), Index) and (Index >= 0) and (Index < OptionCount) then
        Marked[Index] := True;
  finally
    Tokens.Free;
  end;
  for I := 0 to OptionCount - 1 do
    Checked[I] := Marked[I];
end;

procedure TModernCheckGroup.Loaded;
begin
  inherited Loaded;
  if FHasPendingCheckedIndices then
  begin
    CheckedIndices := FPendingCheckedIndices;
    FHasPendingCheckedIndices := False;
    FPendingCheckedIndices := '';
  end;
end;

function TModernCheckGroup.GetBoxColor(Index: Integer): TColor;
begin
  Result := FBoxColors[Index];
end;

procedure TModernCheckGroup.SetBoxColor(Index: Integer; AValue: TColor);
var
  I: Integer;
begin
  if FBoxColors[Index] = AValue then Exit;
  FBoxColors[Index] := AValue;
  for I := 0 to OptionCount - 1 do
    ApplyCheckAppearance(TModernCheckBox(Options[I]));
end;

procedure TModernCheckGroup.SetBoxCornerRadius(AValue: Integer);
var
  I: Integer;
begin
  AValue := EnsureRange(AValue, 0, 8);
  if FBoxCornerRadius = AValue then Exit;
  FBoxCornerRadius := AValue;
  for I := 0 to OptionCount - 1 do
    TModernCheckBox(Options[I]).CornerRadius := AValue;
end;

procedure TModernCheckGroup.SetShowFocusBorder(AValue: Boolean);
var
  I: Integer;
begin
  if FShowFocusBorder = AValue then Exit;
  FShowFocusBorder := AValue;
  for I := 0 to OptionCount - 1 do
    TModernCheckBox(Options[I]).ShowFocusBorder := AValue;
end;

procedure TModernCheckGroup.ApplyCheckAppearance(Button: TModernCheckBox);
begin
  Button.BoxColor := BoxColor;
  Button.BorderColor := BoxBorderColor;
  Button.CheckedColor := CheckedColor;
  Button.MarkColor := MarkColor;
  Button.FocusColor := FocusColor;
  Button.CornerRadius := BoxCornerRadius;
  Button.ShowFocusBorder := ShowFocusBorder;
end;

function TModernCheckGroup.CreateOption: TWinControl;
var
  Button: TModernCheckBox;
begin
  Button := TCheckGroupOption.Create(Self);
  try
    Button.ThemeManager := ThemeManager;
    ApplyCheckAppearance(Button);
  except
    Button.Free;
    raise;
  end;
  Result := Button;
end;

procedure TModernCheckGroup.SetThemeManager(AValue: TModernThemeManager);
var
  I: Integer;
begin
  inherited SetThemeManager(AValue);
  for I := 0 to OptionCount - 1 do
    TModernCheckBox(Options[I]).ThemeManager := AValue;
end;

procedure TModernCheckGroup.OptionClicked(Sender: TObject);
var
  Index: Integer;
begin
  if ([csLoading, csDesigning, csDestroying] * ComponentState <> []) or
    not Assigned(FOnItemClick) then Exit;
  Index := IndexOfOption(Sender);
  if Index >= 0 then FOnItemClick(Self, Index);
end;

initialization
  RegisterClass(TModernCheckGroup);

end.
