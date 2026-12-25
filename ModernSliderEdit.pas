unit ModernSliderEdit;

{$mode objfpc}{$H+}

interface

uses Classes, Types, Controls, ModernEdit, ModernSlider;

type
  TModernSliderEdit = class(TModernEdit)
  private
    FSlider: TModernSlider;
    FSliderWidth: Integer;
    FSyncing, FSliderHovered: Boolean;
    procedure SetSliderWidth(Value: Integer);
    procedure SliderChanged;
    function SliderBounds: TRect;
    function ParseValues(const Candidate: string; out First, Last: Integer): Boolean;
    function SliderText: string;
  protected
    function ContentArea: TRect; override;
    function FieldHovered: Boolean; override;
    procedure UpdateEmbeddedLayout; override;
    procedure ThemeChanged; override;
    function SyncSliderFromText: Boolean;
    procedure Changed; override;
    procedure DoExit; override;
    procedure Loaded; override;
    function ValidateCandidate(const Value: string; var ErrorText: string): Boolean; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property DirectInput: Boolean read GetDirectInput write SetDirectInput default True;
    property Slider: TModernSlider read FSlider;
    property SliderWidth: Integer read FSliderWidth write SetSliderWidth default 96;
    property Text stored False;
  end;

implementation

uses SysUtils, Math, Graphics, ModernComponentGuard;

resourcestring
  SInvalidSliderValue = 'Enter a value within the slider limits.';
  SInvalidSliderRange = 'Enter two values within the slider limits, separated by "..".';

type
  TEmbeddedSlider = class(TModernSlider)
  private
    function StorePosition: Boolean;
  protected
    procedure DoChange; override;
    procedure SetRangeMode(AValue: Boolean); override;
    function CanAdjust: Boolean; override;
    function SliderBackground: TColor; override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
  published
    property Value stored StorePosition;
    property EndValue stored StorePosition;
  end;

function TEmbeddedSlider.StorePosition: Boolean;
begin
  Result := TModernSliderEdit(Owner).DataBinding = nil;
end;

procedure TEmbeddedSlider.DoChange;
var
  Guard: TModernComponentGuard;
begin
  Guard := TModernComponentGuard.Create(Self);
  try
    if ComponentState * [csLoading, csDestroying] = [] then
      TModernSliderEdit(Owner).SliderChanged;
    if Guard.Target <> nil then inherited DoChange;
  finally
    Guard.Free;
  end;
end;

procedure TEmbeddedSlider.SetRangeMode(AValue: Boolean);
var
  Guard: TModernComponentGuard;
begin
  if AValue = RangeMode then Exit;
  Guard := TModernComponentGuard.Create(Self);
  try
    inherited SetRangeMode(AValue);
    if (Guard.Target <> nil) and (ComponentState * [csLoading, csDestroying] = []) then
      TModernSliderEdit(Owner).SliderChanged;
  finally
    Guard.Free;
  end;
end;

function TEmbeddedSlider.CanAdjust: Boolean;
begin
  Result := inherited CanAdjust and not TModernSliderEdit(Owner).ReadOnly;
end;

function TEmbeddedSlider.SliderBackground: TColor;
begin
  Result := TModernSliderEdit(Owner).EffectiveBackgroundColor;
end;

procedure TEmbeddedSlider.MouseEnter;
var
  Editor: TModernSliderEdit;
begin
  Editor := TModernSliderEdit(Owner);
  Editor.FSliderHovered := True;
  Editor.VisualChanged(Editor);
  inherited MouseEnter;
end;

procedure TEmbeddedSlider.MouseLeave;
var
  Editor: TModernSliderEdit;
begin
  Editor := TModernSliderEdit(Owner);
  Editor.FSliderHovered := False;
  Editor.VisualChanged(Editor);
  inherited MouseLeave;
end;

function TModernSliderEdit.FieldHovered: Boolean;
begin
  Result := inherited FieldHovered or FSliderHovered;
end;

constructor TModernSliderEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop];
  FSliderWidth := 96;
  FSlider := TEmbeddedSlider.Create(Self);
  FSlider.SetSubComponent(True);
  FSlider.ControlStyle := FSlider.ControlStyle + [csNoDesignSelectable];
  FSlider.Parent := Self;
  FSlider.TabStop := True;
  FSlider.Color := clNone;
  Text := SliderText;
end;

procedure TModernSliderEdit.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  for I := 0 to ControlCount - 1 do
    if (Controls[I] <> FSlider) and (Controls[I] <> EditLabel) and
      (Controls[I] <> MessageLabel) and (Controls[I].Owner = Root) then
      Proc(Controls[I]);
end;

procedure TModernSliderEdit.Loaded;
begin
  inherited Loaded;
  if DataBinding = nil then Text := SliderText;
  UpdateEmbeddedLayout;
end;

function TModernSliderEdit.SliderBounds: TRect;
var
  AreaWidth: Integer;
begin
  Result := FieldBounds;
  InflateRect(Result, -Scale96ToFont(4), -Scale96ToFont(2));
  AreaWidth := Min(Scale96ToFont(FSliderWidth), Max(0, (Result.Right - Result.Left) * 2 div 3));
  if UseRightToLeftAlignment then Result.Right := Result.Left + AreaWidth
  else Result.Left := Result.Right - AreaWidth;
end;

function TModernSliderEdit.ContentArea: TRect;
var
  Area: TRect;
begin
  Result := inherited ContentArea;
  if (FSlider = nil) or not FSlider.Visible then Exit;
  Area := SliderBounds;
  if UseRightToLeftAlignment then Result.Left := Min(Result.Right, Max(Result.Left, Area.Right))
  else Result.Right := Max(Result.Left, Min(Result.Right, Area.Left));
end;

procedure TModernSliderEdit.SetSliderWidth(Value: Integer);
begin
  Value := EnsureRange(Value, 1, High(SmallInt));
  if FSliderWidth = Value then Exit;
  FSliderWidth := Value;
  MetricsChanged(Self);
end;

procedure TModernSliderEdit.UpdateEmbeddedLayout;
var
  Area: TRect;
begin
  inherited UpdateEmbeddedLayout;
  if FSlider = nil then Exit;
  Area := SliderBounds;
  FSlider.SetBounds(Area.Left, Area.Top, Max(0, Area.Right - Area.Left),
    Max(0, Area.Bottom - Area.Top));
  FSlider.Invalidate;
end;

procedure TModernSliderEdit.ThemeChanged;
begin
  inherited ThemeChanged;
  if FSlider <> nil then FSlider.ThemeManager := ThemeManager;
end;

function TModernSliderEdit.SliderText: string;
begin
  Result := IntToStr(FSlider.Value);
  if FSlider.RangeMode then Result := Result + ' .. ' + IntToStr(FSlider.EndValue);
end;

function TModernSliderEdit.ParseValues(const Candidate: string; out First, Last: Integer): Boolean;
var
  Separator: SizeInt;
begin
  Last := FSlider.EndValue;
  if FSlider.RangeMode then
  begin
    Separator := Pos('..', Candidate);
    Result := (Separator > 0) and TryStrToInt(Trim(Copy(Candidate, 1, Separator - 1)), First) and
      TryStrToInt(Trim(Copy(Candidate, Separator + 2, MaxInt)), Last) and
      (First <= Last) and (Last <= FSlider.Max);
  end
  else
    Result := TryStrToInt(Trim(Candidate), First);
  Result := Result and (First >= FSlider.Min) and (First <= FSlider.Max);
end;

function TModernSliderEdit.ValidateCandidate(const Value: string; var ErrorText: string): Boolean;
var
  First, Last: Integer;
begin
  Result := inherited ValidateCandidate(Value, ErrorText) and ParseValues(Value, First, Last);
  if not Result and (ErrorText = '') then
    if FSlider.RangeMode then ErrorText := SInvalidSliderRange else ErrorText := SInvalidSliderValue;
end;

function TModernSliderEdit.SyncSliderFromText: Boolean;
var
  First, Last: Integer;
  Guard: TModernComponentGuard;
begin
  Result := True;
  if (FSlider <> nil) and not FSyncing and not (csLoading in ComponentState) and
    ParseValues(Text, First, Last) then
  begin
    Guard := TModernComponentGuard.Create(Self);
    FSyncing := True;
    try
      if FSlider.RangeMode then FSlider.SetRange(First, Last) else FSlider.Value := First;
      Result := Guard.Target <> nil;
    finally
      if Guard.Target <> nil then FSyncing := False;
      Guard.Free;
    end;
  end;
end;

procedure TModernSliderEdit.Changed;
begin
  if SyncSliderFromText then inherited Changed;
end;

procedure TModernSliderEdit.SliderChanged;
begin
  if FSyncing then Exit;
  if (DataBinding = nil) or DataBinding.Reading then
    Text := SliderText
  else if BeginTextChange then
    Text := SliderText
  else
    DataBinding.Reset;
end;

procedure TModernSliderEdit.DoExit;
var
  Guard: TModernComponentGuard;
begin
  Guard := TModernComponentGuard.Create(Self);
  try
    if (FSlider <> nil) and (DataBinding = nil) then Text := SliderText;
    if Guard.Target <> nil then inherited DoExit;
  finally
    Guard.Free;
  end;
end;

end.
