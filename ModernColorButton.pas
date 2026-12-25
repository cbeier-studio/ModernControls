unit ModernColorButton;

{$mode objfpc}{$H+}

interface

uses Classes, Types, Controls, Buttons, Graphics, Dialogs, ModernButton,
  ModernColorGrid, ModernPopupForm;

const
  ModernColorButtonSwatchSize = 16;

type
  TModernColorButton = class(TModernButton)
  private
    FGrid: TModernColorGrid;
    FShowSwatchBorder: Boolean;
    FSwatchBorderColor: TColor;
    FPopup: TModernPopupForm;
    FTokenColor: TColor;
    FTokenSize: Integer;
    FUseDropDownGrid, FTokenAutoSize, FOpening, FExecutingDialog: Boolean;
    FOnChange, FOnColorSelect: TNotifyEvent;
    procedure SelectColor(Value: TColor);
    procedure SetShowSwatchBorder(Value: Boolean);
    procedure SetSwatchBorderColor(Value: TColor);
    function GetItems: TModernColorGridItems;
    procedure SetItems(Value: TModernColorGridItems);
    function GetColumns: Integer;
    procedure SetColumns(Value: Integer);
    function GetShowAddButton: Boolean;
    procedure SetShowAddButton(Value: Boolean);
    function GetTokenShape: TModernColorTokenShape;
    procedure SetTokenShape(Value: TModernColorTokenShape);
    function GetColorDialog: TColorDialog;
    procedure SetColorDialog(Value: TColorDialog);
    procedure SetTokenColor(Value: TColor);
    procedure SetTokenSize(Value: Integer);
    procedure SetTokenAutoSize(Value: Boolean);
    function GetShowCaption: Boolean;
    procedure SetShowCaption(Value: Boolean);
    procedure ReadLegacySwatchColor(Reader: TReader);
    procedure ReadEmptyItems(Reader: TReader);
    procedure WriteEmptyItems(Writer: TWriter);
    procedure SetUseDropDownGrid(Value: Boolean);
    procedure TokenClick(Sender: TObject; Index: Integer);
    procedure PopupDeactivate(Sender: TObject);
    procedure PopupKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DrawToken(ACanvas: TCanvas; const Bounds: TRect);
    procedure RunColorDialog;
  protected
    function HasDropDownArrow: Boolean; override;
    class function GetControlClassDefaultSize: TSize; override;
    function GetGlyphSize(Drawing: Boolean; PaintRect: TRect): TSize; override;
    function DrawGlyph(ACanvas: TCanvas; const AClient: TRect; const AOffset: TPoint;
      AState: TButtonState; ATransparent: Boolean; BiDiFlags: Longint): TRect; override;
    procedure PaintBackground(var PaintRect: TRect); override;
    procedure Loaded; override;
    procedure DefineProperties(Filer: TFiler); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Click; override;
    procedure DropDown; override;
  published
    property ShowImage stored False;
    property SelectedImageIndex stored False;
    property Primary stored False;
    property PressedImageIndex stored False;
    property NumGlyphs stored False;
    property ImageWidth stored False;
    property Images stored False;
    property ImageIndex stored False;
    property HotImageIndex stored False;
    property GroupIndex stored False;
    property DropDownMenu stored False;
    property DisabledImageIndex stored False;
    property Columns: Integer read GetColumns write SetColumns default 5;
    property Items: TModernColorGridItems read GetItems write SetItems;
    property ShowAddButton: Boolean read GetShowAddButton write SetShowAddButton default False;
    property SwatchShape: TModernColorTokenShape read GetTokenShape write SetTokenShape default mctsSquare;
    property ColorDialog: TColorDialog read GetColorDialog write SetColorDialog;
    property SelectedColor: TColor read FTokenColor write SetTokenColor default clBlack;
    property SwatchSize: Integer read FTokenSize write SetTokenSize default ModernColorButtonSwatchSize;
    property ShowSwatchBorder: Boolean read FShowSwatchBorder write SetShowSwatchBorder default False;
    property SwatchBorderColor: TColor read FSwatchBorderColor write SetSwatchBorderColor default clDefault;
    property ShowCaption: Boolean read GetShowCaption write SetShowCaption default True;
    property SwatchAutoSize: Boolean read FTokenAutoSize write SetTokenAutoSize default False;
    property UseDropDownGrid: Boolean read FUseDropDownGrid write SetUseDropDownGrid default True;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnColorSelect: TNotifyEvent read FOnColorSelect write FOnColorSelect;
  end;

implementation

uses Forms, Math, LCLType, ModernComponentGuard, ModernThemeManager;

class function TModernColorButton.GetControlClassDefaultSize: TSize;
begin
  Result := Size(ModernColorButtonSwatchSize + ModernDropDownArrowWidth, ModernColorButtonSwatchSize);
end;

procedure TModernColorButton.SetShowSwatchBorder(Value: Boolean);
begin
  if FShowSwatchBorder = Value then Exit;
  FShowSwatchBorder := Value;
  Invalidate;
end;

procedure TModernColorButton.SetSwatchBorderColor(Value: TColor);
begin
  if FSwatchBorderColor = Value then Exit;
  FSwatchBorderColor := Value;
  Invalidate;
end;

constructor TModernColorButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FUseDropDownGrid := True;
  FTokenSize := ModernColorButtonSwatchSize;
  FSwatchBorderColor := clDefault;
  FGrid := TModernColorGrid.Create(Self);
  FGrid.AutoSize := False;
  FGrid.RoundedCorners := False;
  FGrid.OnSwatchClick := @TokenClick;
end;

function TModernColorButton.GetItems: TModernColorGridItems;
begin
  Result := FGrid.Items;
end;

procedure TModernColorButton.SetItems(Value: TModernColorGridItems);
begin
  FGrid.Items := Value;
end;

function TModernColorButton.GetColumns: Integer;
begin
  Result := FGrid.Columns;
end;

procedure TModernColorButton.SetColumns(Value: Integer);
begin
  FGrid.Columns := Value;
end;

function TModernColorButton.GetShowAddButton: Boolean;
begin
  Result := FGrid.ShowAddButton;
end;

procedure TModernColorButton.SetShowAddButton(Value: Boolean);
begin
  FGrid.ShowAddButton := Value;
end;

function TModernColorButton.GetTokenShape: TModernColorTokenShape;
begin
  Result := FGrid.SwatchShape;
end;

procedure TModernColorButton.SetTokenShape(Value: TModernColorTokenShape);
begin
  FGrid.SwatchShape := Value;
  Invalidate;
end;

function TModernColorButton.GetColorDialog: TColorDialog;
begin
  Result := FGrid.ColorDialog;
end;

procedure TModernColorButton.SetColorDialog(Value: TColorDialog);
begin
  FGrid.ColorDialog := Value;
end;

procedure TModernColorButton.SetTokenColor(Value: TColor);
begin
  if FTokenColor = Value then Exit;
  FTokenColor := Value;
  Invalidate;
  if (ComponentState * [csLoading, csDesigning, csDestroying] = []) and
    Assigned(FOnChange) then FOnChange(Self);
end;

procedure TModernColorButton.SetTokenSize(Value: Integer);
begin
  Value := EnsureRange(Value, 1, High(SmallInt));
  if FTokenSize = Value then Exit;
  FTokenSize := Value;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

procedure TModernColorButton.SetTokenAutoSize(Value: Boolean);
begin
  if FTokenAutoSize = Value then Exit;
  FTokenAutoSize := Value;
  if Value then ShowCaption := False;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

function TModernColorButton.GetShowCaption: Boolean;
begin
  Result := TModernButton(Self).ShowCaption;
end;

procedure TModernColorButton.SetShowCaption(Value: Boolean);
begin
  TModernButton(Self).ShowCaption := Value and not FTokenAutoSize;
end;

procedure TModernColorButton.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  Filer.DefineProperty('SwatchColor', @ReadLegacySwatchColor, nil, False);
  // FPC's collection reader keeps constructor items when the stream is empty.
  Filer.DefineProperty('EmptyItems', @ReadEmptyItems, @WriteEmptyItems, Items.Count = 0);
end;

procedure TModernColorButton.ReadLegacySwatchColor(Reader: TReader);
var
  Value: LongInt;
begin
  if Reader.NextValue = vaIdent then
  begin
    if not IdentToColor(Reader.ReadIdent, Value) then Exit;
  end
  else
    Value := Reader.ReadInteger;
  SelectedColor := Value;
end;

procedure TModernColorButton.ReadEmptyItems(Reader: TReader);
begin
  if Reader.ReadBoolean then Items.Clear;
end;

procedure TModernColorButton.WriteEmptyItems(Writer: TWriter);
begin
  Writer.WriteBoolean(True);
end;

procedure TModernColorButton.Loaded;
begin
  inherited Loaded;
  if FTokenAutoSize then ShowCaption := False;
end;

procedure TModernColorButton.SetUseDropDownGrid(Value: Boolean);
begin
  if FUseDropDownGrid = Value then Exit;
  FUseDropDownGrid := Value;
  if not Value and (FPopup <> nil) then FPopup.Hide;
  InvalidatePreferredSize;
  AdjustSize;
  Invalidate;
end;

function TModernColorButton.HasDropDownArrow: Boolean;
begin
  Result := FUseDropDownGrid;
end;

function TModernColorButton.GetGlyphSize(Drawing: Boolean; PaintRect: TRect): TSize;
var
  Side: Integer;
begin
  Side := Scale96ToFont(FTokenSize);
  Result := Size(Side, Side);
end;

procedure TModernColorButton.DrawToken(ACanvas: TCanvas; const Bounds: TRect);
var
  Radius, Side, Stroke: Integer;
  Area: TRect;
  Outline: TColor;
  Theme: TModernTheme;
begin
  Area := Bounds;
  Side := Min(Area.Right - Area.Left, Area.Bottom - Area.Top);
  if Side <= 0 then Exit;
  Radius := 0;
  if RoundedCorners or (SwatchShape = mctsRoundedSquare) then
    Radius := Min(Side div 2, Scale96ToFont(CornerRadius));
  if SwatchShape = mctsCircle then
  begin
    OffsetRect(Area, ((Area.Right - Area.Left) - Side) div 2,
      ((Area.Bottom - Area.Top) - Side) div 2);
    Area.Right := Area.Left + Side;
    Area.Bottom := Area.Top + Side;
    Radius := Side div 2;
  end;
  Outline := clNone;
  Stroke := 0;
  if ShowSwatchBorder then
  begin
    Outline := SwatchBorderColor;
    if Outline = clDefault then
    begin
      Theme := CurrentTheme;
      if Theme <> nil then Outline := Theme.EffectiveDividerColor
      else Outline := clBtnShadow;
    end;
    Stroke := Max(1, Scale96ToFont(1));
  end;
  DrawModernRoundedRect(ACanvas, Area, Radius, Stroke, FTokenColor, Outline,
      clNone, GetCanvasScaleFactor);
end;

function TModernColorButton.DrawGlyph(ACanvas: TCanvas; const AClient: TRect;
  const AOffset: TPoint; AState: TButtonState; ATransparent: Boolean;
  BiDiFlags: Longint): TRect;
var
  Side: Integer;
begin
  Side := Scale96ToFont(FTokenSize);
  Result := Types.Bounds(AClient.Left + AOffset.X, AClient.Top + AOffset.Y, Side, Side);
  if not FTokenAutoSize and IntersectRect(Result, Result, AClient) then
    DrawToken(ACanvas, Result);
end;

procedure TModernColorButton.PaintBackground(var PaintRect: TRect);
var
  Area: TRect;
begin
  inherited PaintBackground(PaintRect);
  if FTokenAutoSize then
  begin
    Area := PaintRect;
    InflateRect(Area, -Scale96ToFont(3), -Scale96ToFont(3));
    DrawToken(Canvas, Area);
  end;
end;

procedure TModernColorButton.SelectColor(Value: TColor);
var
  Guard: TModernComponentGuard;
begin
  Guard := TModernComponentGuard.Create(Self);
  try
    SelectedColor := Value;
    if (Guard.Target <> nil) and Assigned(FOnColorSelect) then
      FOnColorSelect(Self);
  finally
    Guard.Free;
  end;
end;

procedure TModernColorButton.TokenClick(Sender: TObject; Index: Integer);
var
  Value: TColor;
begin
  Value := Items[Index].Color;
  FPopup.Hide;
  SelectColor(Value);
end;

procedure TModernColorButton.PopupDeactivate(Sender: TObject);
begin
  if not FOpening and not FGrid.AddingColor then FPopup.Hide;
end;

procedure TModernColorButton.PopupKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key <> VK_ESCAPE then Exit;
  Key := 0;
  FPopup.Hide;
end;

procedure TModernColorButton.DropDown;
var
  Host: TCustomForm;
  Origin, TopEdge: TPoint;
  Work, PopupBounds: TRect;
  X, Y, W, H: Integer;
  Guard: TModernComponentGuard;
begin
  if not FUseDropDownGrid or FOpening or not IsEnabled or not IsVisible or
    (ComponentState * [csDesigning, csLoading, csDestroying] <> []) then Exit;
  Host := GetParentForm(Self);
  if (Host = nil) or (Screen.MonitorCount = 0) then Exit;
  if FPopup = nil then
  begin
    FPopup := TModernPopupForm.CreateNew(Self);
    FPopup.BorderStyle := bsNone;
    FPopup.PopupMode := pmExplicit;
    FPopup.ShowInTaskBar := stNever;
    FPopup.AutoScroll := False;
    FPopup.Scaled := False;
    FPopup.KeyPreview := True;
    FPopup.OnKeyDown := @PopupKeyDown;
    FPopup.OnDeactivate := @PopupDeactivate;
    FPopup.OnOutsideWheel := @PopupDeactivate;
    FGrid.Parent := FPopup;
    FGrid.Align := alClient;
  end;
  FPopup.PopupParent := Host;
  FGrid.Font.Assign(Font);
  FGrid.ThemeManager := ThemeManager;
  FGrid.SelectedColor := FTokenColor;
  W := 0;
  H := 0;
  FGrid.GetPreferredSize(W, H, True);
  Origin := ClientToScreen(Point(0, Height));
  TopEdge := ClientToScreen(Point(0, 0));
  Work := Screen.MonitorFromPoint(Origin).WorkareaRect;
  W := Min(W, Work.Right - Work.Left);
  H := Min(H, Work.Bottom - Work.Top);
  if (W <= 0) or (H <= 0) then Exit;
  X := Origin.X;
  if UseRightToLeftAlignment then Inc(X, Width - W);
  X := EnsureRange(X, Work.Left, Work.Right - W);
  Y := Origin.Y;
  if (Y + H > Work.Bottom) and (TopEdge.Y - Work.Top > Work.Bottom - Y) then
    Y := TopEdge.Y - H;
  Y := EnsureRange(Y, Work.Top, Work.Bottom - H);
  PopupBounds := Types.Bounds(X, Y, W, H);
  FPopup.SetBounds(X, Y, W, H);
  FOpening := True;
  Guard := TModernComponentGuard.Create(Self);
  try
    FPopup.ActiveControl := FGrid;
    FPopup.Show;
    if (Guard.Target <> nil) and FPopup.Visible then FPopup.ApplyNativeFrame(PopupBounds);
  finally
    if Guard.Target <> nil then FOpening := False;
    Guard.Free;
  end;
end;

procedure TModernColorButton.RunColorDialog;
var
  Dialog: TColorDialog;
  OwnDialog: Boolean;
  Guard: TModernComponentGuard;
begin
  if FExecutingDialog then Exit;
  Dialog := ColorDialog;
  OwnDialog := Dialog = nil;
  if OwnDialog then Dialog := TColorDialog.Create(nil);
  Guard := TModernComponentGuard.Create(Self);
  FExecutingDialog := True;
  try
    Dialog.Color := ColorToRGB(SelectedColor);
    if Dialog.Execute and (Guard.Target <> nil) and (OwnDialog or (ColorDialog = Dialog)) then
      SelectColor(Dialog.Color);
  finally
    if Guard.Target <> nil then FExecutingDialog := False;
    Guard.Free;
    if OwnDialog then Dialog.Free;
  end;
end;

procedure TModernColorButton.Click;
var
  Guard: TModernComponentGuard;
  WasOpen: Boolean;
begin
  if not IsEnabled or (ComponentState * [csDesigning, csDestroying] <> []) then Exit;
  Guard := TModernComponentGuard.Create(Self);
  try
    WasOpen := (FPopup <> nil) and FPopup.Visible;
    inherited Click;
    if (Guard.Target = nil) or not IsEnabled then Exit;
    if FUseDropDownGrid then
    begin
      if WasOpen then FPopup.Hide
      else if (FPopup = nil) or not FPopup.Visible then DropDown;
    end
    else
      RunColorDialog;
  finally
    Guard.Free;
  end;
end;

end.
