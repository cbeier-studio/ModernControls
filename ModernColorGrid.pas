unit ModernColorGrid;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, LCLType, LMessages, Forms, Dialogs, ModernThemeManager, ModernButton;

type
  TModernColorGrid = class;
  TModernColorTokenShape = (mctsSquare, mctsRoundedSquare, mctsCircle);
  TModernColorArray = array of TColor;

  TModernColorGridItem = class(TCollectionItem)
  private
    FColor: TColor;
    FDisplayText: string;
    FSelected: Boolean;
    procedure SetColor(Value: TColor);
    procedure SetDisplayText(const Value: string);
    procedure SetSelected(Value: Boolean);
  protected
    function GetDisplayName: string; override;
  public
    procedure Assign(Source: TPersistent); override;
  published
    property Color: TColor read FColor write SetColor default clBlack;
    property DisplayText: string read FDisplayText write SetDisplayText;
    property Selected: Boolean read FSelected write SetSelected default False;
  end;

  TModernColorGridItems = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TModernColorGridItem;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TModernColorGrid);
    function Add: TModernColorGridItem;
    property Items[Index: Integer]: TModernColorGridItem read GetItem; default;
  end;

  TModernColorGridTokenEvent = procedure(Sender: TObject; Index: Integer) of object;

  TModernColorGridAddEvent = procedure(Sender: TObject; Dialog: TColorDialog;
    var Allow: Boolean) of object;

  TModernColorGrid = class(TCustomControl)
  private
    FItems: TModernColorGridItems;
    FBorder, FSelectionBorder: TPen;
    FThemeBinding: TModernControlTheme;
    FColumns, FTokenSize, FFocusIndex, FLayoutCount: Integer;
    FMultiSelect, FShowCaption, FShowSelection, FShowFocusBorder, FRoundedCorners: Boolean;
    FShowSwatchBorder: Boolean;
    FSwatchBorderColor: TColor;
    FTokenShape: TModernColorTokenShape;
    FOnChange, FOnSelect: TNotifyEvent;
    FOnSwatchClick: TModernColorGridTokenEvent;
    FActivationGuard: PBoolean;
    FColorDialog: TColorDialog;
    FAddButton: TModernButton;
    FOnAddButtonClick: TModernColorGridAddEvent;
    FShowAddButton, FAddingColor: Boolean;
    procedure SetColorDialog(Value: TColorDialog);
    procedure SetShowAddButton(Value: Boolean);
    procedure AddButtonClick(Sender: TObject);
    function AddButtonHeight: Integer;
    procedure LayoutAddButton;
    procedure ReadEmptyItems(Reader: TReader);
    procedure WriteEmptyItems(Writer: TWriter);
    procedure SetItems(Value: TModernColorGridItems);
    procedure SetBorder(Value: TPen);
    procedure SetSelectionBorder(Value: TPen);
    procedure SetColumns(Value: Integer);
    procedure SetTokenSize(Value: Integer);
    procedure SetMultiSelect(Value: Boolean);
    procedure SetShowCaption(Value: Boolean);
    procedure SetShowFocusBorder(Value: Boolean);
    procedure SetShowSelection(Value: Boolean);
    procedure SetRoundedCorners(Value: Boolean);
    procedure SetShowSwatchBorder(Value: Boolean);
    procedure SetSwatchBorderColor(Value: TColor);
    procedure SetTokenShape(Value: TModernColorTokenShape);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    function GetSelectedColor: TColor;
    procedure SetSelectedColor(Value: TColor);
    function GetSelectedColors: TModernColorArray;
    procedure SetSelectedColors(const Value: TModernColorArray);
    procedure KeepSelection(Keep: TModernColorGridItem);
    procedure ItemsChanged;
    procedure MetricsChanged;
    procedure BorderChanged(Sender: TObject);
    procedure SelectionBorderChanged(Sender: TObject);
    function BorderPixels(Pen: TPen): Integer;
    function ContentInset: Integer;
    function ColumnCount: Integer;
    function RowCount: Integer;
    function Layout(out Origin: TPoint; out Gap: Integer): Integer;
    function TokenRadius(Side: Integer): Integer;
    function AvailableCaptionWidth(const Chip: TRect; TextHeight: Integer): Integer;
    procedure DrawTokenCaption(const Chip: TRect; Swatch, Surface: TColor; const AText: string);
    function ItemAt(X, Y: Integer; out Bounds: TRect): Integer;
    procedure DrawShape(const Bounds: TRect; Radius: Integer; Fill, Stroke: TColor;
      Outline: TPen; CanvasScale: Double; Circle: Boolean = False);
    procedure ActivateItem(Index: Integer);
    procedure CMHintShow(var Message: TCMHintShow); message CM_HINTSHOW;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    procedure DefineProperties(Filer: TFiler); override;
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Resize; override;
    procedure FontChanged(Sender: TObject); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure SetColor(Value: TColor); override;
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    {$IFDEF LCLCocoa}
    procedure CreateWnd; override;
    {$ENDIF}
    class function GetControlClassDefaultSize: TSize; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property AddingColor: Boolean read FAddingColor;
    property AddButton: TModernButton read FAddButton;
    property SelectedColor: TColor read GetSelectedColor write SetSelectedColor;
    property SelectedColors: TModernColorArray read GetSelectedColors write SetSelectedColors;
  published
    property Align;
    property Anchors;
    property AutoSize default True;
    property BorderSpacing;
    property Constraints;
    property Color default clWindow;
    property Enabled;
    property Font;
    property Hint;
    property ParentColor default False;
    property ParentFont;
    property ParentShowHint default False;
    property PopupMenu;
    property ShowHint default True;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property Items: TModernColorGridItems read FItems write SetItems;
    property Border: TPen read FBorder write SetBorder;
    property SelectionBorder: TPen read FSelectionBorder write SetSelectionBorder;
    property ShowCaption: Boolean read FShowCaption write SetShowCaption default False;
    property ShowFocusBorder: Boolean read FShowFocusBorder write SetShowFocusBorder default True;
    property ShowSelection: Boolean read FShowSelection write SetShowSelection default True;
    property MultiSelect: Boolean read FMultiSelect write SetMultiSelect default False;
    property ShowSwatchBorder: Boolean read FShowSwatchBorder write SetShowSwatchBorder default False;
    property SwatchBorderColor: TColor read FSwatchBorderColor write SetSwatchBorderColor default clDefault;
    property SwatchShape: TModernColorTokenShape read FTokenShape write SetTokenShape default mctsSquare;
    property Columns: Integer read FColumns write SetColumns default 5;
    property SwatchSize: Integer read FTokenSize write SetTokenSize default 32;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property ColorDialog: TColorDialog read FColorDialog write SetColorDialog;
    property ShowAddButton: Boolean read FShowAddButton write SetShowAddButton default False;
    property OnAddButtonClick: TModernColorGridAddEvent read FOnAddButtonClick write FOnAddButtonClick;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnSelect: TNotifyEvent read FOnSelect write FOnSelect;
    property OnSwatchClick: TModernColorGridTokenEvent read FOnSwatchClick write FOnSwatchClick;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnChangeBounds;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnResize;
  end;

implementation

uses
  Math, SysUtils, LazUTF8;

type
  TColorGridBorder = class(TPen)
  published
    property Color default clDefault;
  end;

  TColorGridSelectionBorder = class(TColorGridBorder)
  published
    property Width default 2;
  end;

procedure TModernColorGridItem.SetColor(Value: TColor);
begin
  if FColor = Value then
    Exit;
  FColor := Value;
  Changed(False);
end;

procedure TModernColorGridItem.SetDisplayText(const Value: string);
begin
  if FDisplayText = Value then
    Exit;
  FDisplayText := Value;
  Changed(False);
end;

procedure TModernColorGridItem.SetSelected(Value: Boolean);
var
  Grid: TModernColorGrid;
begin
  if FSelected = Value then
    Exit;
  FSelected := Value;
  if Value and (Collection is TModernColorGridItems) then
  begin
    Grid := TModernColorGrid(TModernColorGridItems(Collection).GetOwner);
    if not Grid.MultiSelect and not (csLoading in Grid.ComponentState) then
      Grid.KeepSelection(Self);
  end;
  Changed(False);
end;

function TModernColorGridItem.GetDisplayName: string;
begin
  if DisplayText <> '' then
    Result := DisplayText
  else
    Result := ColorToString(Color);
end;

procedure TModernColorGridItem.Assign(Source: TPersistent);
var
  Item: TModernColorGridItem;
begin
  if not (Source is TModernColorGridItem) then
  begin
    inherited Assign(Source);
    Exit;
  end;
  Item := TModernColorGridItem(Source);
  FColor := Item.Color;
  FDisplayText := Item.DisplayText;
  if FSelected = Item.Selected then
    Changed(False)
  else
    Selected := Item.Selected;
end;

constructor TModernColorGridItems.Create(AOwner: TModernColorGrid);
begin
  inherited Create(AOwner, TModernColorGridItem);
end;

function TModernColorGridItems.Add: TModernColorGridItem;
begin
  Result := TModernColorGridItem(inherited Add);
end;

function TModernColorGridItems.GetItem(Index: Integer): TModernColorGridItem;
begin
  Result := TModernColorGridItem(inherited Items[Index]);
end;

procedure TModernColorGridItems.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  TModernColorGrid(GetOwner).ItemsChanged;
end;

resourcestring
  SAddColor = 'Add color…';

constructor TModernColorGrid.Create(AOwner: TComponent);
const
  // TColor literals store RGB channels in BGR order.
  Colors: array[0..14] of TColor = (
    $B5513F, $F39621, $D4BC00, $889600, $50AF4C,
    $39DCCD, $3BEBFF, $0098FF, $3643F4, $631EE9,
    $B0279C, $485579, $9E9E9E, clWhite, clBlack);
var
  Swatch: TColor;
begin
  inherited Create(AOwner);
  FSwatchBorderColor := clDefault;
  ControlStyle := ControlStyle + [csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop];
  FItems := TModernColorGridItems.Create(Self);
  FBorder := TColorGridBorder.Create;
  FBorder.Color := clDefault;
  FBorder.OnChange := @BorderChanged;
  FSelectionBorder := TColorGridSelectionBorder.Create;
  FSelectionBorder.Color := clDefault;
  FSelectionBorder.Width := 2;
  FSelectionBorder.OnChange := @SelectionBorderChanged;
  FColumns := 5;
  FTokenSize := 32;
  FFocusIndex := -1;
  FRoundedCorners := True;
  FShowSelection := True;
  FShowFocusBorder := True;
  ParentColor := False;
  Color := clWindow;
  ParentShowHint := False;
  ShowHint := True;
  TabStop := True;
  FAddButton := TModernButton.Create(Self);
  FAddButton.ControlStyle := FAddButton.ControlStyle + [csNoDesignVisible, csNoDesignSelectable];
  FAddButton.Caption := SAddColor;
  FAddButton.Transparent := True;
  FAddButton.Visible := False;
  FAddButton.OnClick := @AddButtonClick;
  FAddButton.Parent := Self;
  FItems.BeginUpdate;
  try
    for Swatch in Colors do FItems.Add.Color := Swatch;
  finally
    FItems.EndUpdate;
  end;
  AutoSize := True;
end;

destructor TModernColorGrid.Destroy;
begin
  if FActivationGuard <> nil then FActivationGuard^ := False;
  SetColorDialog(nil);
  FreeAndNil(FAddButton);
  FreeAndNil(FItems);
  FreeAndNil(FSelectionBorder);
  FreeAndNil(FBorder);
  inherited Destroy;
end;

class function TModernColorGrid.GetControlClassDefaultSize: TSize;
begin
  Result := Size(158, 46);
end;

procedure TModernColorGrid.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  for I := 0 to ControlCount - 1 do
    if (Controls[I] <> FAddButton) and (Controls[I].Owner = Root) then
      Proc(Controls[I]);
end;

procedure TModernColorGrid.Loaded;
begin
  inherited Loaded;
  if not MultiSelect then
    SetMultiSelect(False);
  MetricsChanged;
end;

procedure TModernColorGrid.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  // FPC leaves constructor items intact when reading an empty collection.
  Filer.DefineProperty('EmptyItems', @ReadEmptyItems, @WriteEmptyItems, Items.Count = 0);
end;

procedure TModernColorGrid.ReadEmptyItems(Reader: TReader);
begin
  if Reader.ReadBoolean then Items.Clear;
end;

procedure TModernColorGrid.WriteEmptyItems(Writer: TWriter);
begin
  Writer.WriteBoolean(True);
end;

procedure TModernColorGrid.SetItems(Value: TModernColorGridItems);
begin
  if (Value <> nil) and (Value <> FItems) then
    FItems.Assign(Value);
end;

procedure TModernColorGrid.SetBorder(Value: TPen);
begin
  if Value <> nil then
    FBorder.Assign(Value);
end;

procedure TModernColorGrid.SetSelectionBorder(Value: TPen);
begin
  if Value <> nil then
    FSelectionBorder.Assign(Value);
end;

procedure TModernColorGrid.SetColumns(Value: Integer);
begin
  Value := Max(1, Value);
  if FColumns = Value then
    Exit;
  FColumns := Value;
  MetricsChanged;
end;

procedure TModernColorGrid.SetTokenSize(Value: Integer);
begin
  Value := Max(1, Value);
  if FTokenSize = Value then
    Exit;
  FTokenSize := Value;
  MetricsChanged;
end;

procedure TModernColorGrid.SetMultiSelect(Value: Boolean);
var
  I: Integer;
begin
  FMultiSelect := Value;
  if Value or (csLoading in ComponentState) then
    Exit;
  for I := 0 to FItems.Count - 1 do
    if FItems[I].Selected then
    begin
      KeepSelection(FItems[I]);
      Break;
    end;
  Invalidate;
end;

procedure TModernColorGrid.SetShowCaption(Value: Boolean);
begin
  if FShowCaption = Value then
    Exit;
  FShowCaption := Value;
  Invalidate;
end;

procedure TModernColorGrid.SetShowFocusBorder(Value: Boolean);
begin
  if FShowFocusBorder = Value then
    Exit;
  FShowFocusBorder := Value;
  Invalidate;
end;

procedure TModernColorGrid.SetShowSelection(Value: Boolean);
begin
  if FShowSelection = Value then
    Exit;
  FShowSelection := Value;
  Invalidate;
end;

procedure TModernColorGrid.SetRoundedCorners(Value: Boolean);
begin
  if FRoundedCorners = Value then
    Exit;
  FRoundedCorners := Value;
  MetricsChanged;
end;

procedure TModernColorGrid.SetShowSwatchBorder(Value: Boolean);
begin
  if FShowSwatchBorder = Value then Exit;
  FShowSwatchBorder := Value;
  Invalidate;
end;

procedure TModernColorGrid.SetSwatchBorderColor(Value: TColor);
begin
  if FSwatchBorderColor = Value then Exit;
  FSwatchBorderColor := Value;
  Invalidate;
end;

procedure TModernColorGrid.SetTokenShape(Value: TModernColorTokenShape);
begin
  if FTokenShape = Value then
    Exit;
  FTokenShape := Value;
  Invalidate;
end;

function TModernColorGrid.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernColorGrid.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
  if FAddButton <> nil then FAddButton.ThemeManager := Value;
end;

procedure TModernColorGrid.SetColorDialog(Value: TColorDialog);
begin
  if FColorDialog = Value then Exit;
  if FColorDialog <> nil then FColorDialog.RemoveFreeNotification(Self);
  FColorDialog := Value;
  if FColorDialog <> nil then FColorDialog.FreeNotification(Self);
end;

procedure TModernColorGrid.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FColorDialog) then FColorDialog := nil;
end;

procedure TModernColorGrid.SetShowAddButton(Value: Boolean);
begin
  if FShowAddButton = Value then Exit;
  FShowAddButton := Value;
  FAddButton.Visible := Value;
  MetricsChanged;
end;

function TModernColorGrid.AddButtonHeight: Integer;
begin
  Result := 0;
  if FShowAddButton then
    Result := Scale96ToFont(28);
end;

procedure TModernColorGrid.LayoutAddButton;
var
  Inset, ButtonWidth, ButtonHeight: Integer;
begin
  if (FAddButton = nil) or not FShowAddButton then Exit;
  Inset := ContentInset;
  ButtonWidth := Min(Scale96ToFont(108), Max(0, ClientWidth - 2 * Inset));
  ButtonHeight := Min(AddButtonHeight, Max(0, ClientHeight - 2 * Inset));
  FAddButton.SetBounds((ClientWidth - ButtonWidth) div 2,
    Max(Inset, ClientHeight - Inset - ButtonHeight), ButtonWidth, ButtonHeight);
end;

procedure TModernColorGrid.Resize;
begin
  LayoutAddButton;
  inherited Resize;
end;

procedure TModernColorGrid.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  if (FItems <> nil) and (FBorder <> nil) then MetricsChanged;
end;

procedure TModernColorGrid.AddButtonClick(Sender: TObject);
var
  Dialog: TColorDialog;
  Item: TModernColorGridItem;
  Allow, Alive, OwnDialog: Boolean;
  PreviousGuard: PBoolean;
begin
  if FAddingColor or not IsEnabled or not FShowAddButton or (csDesigning in ComponentState) then Exit;
  Dialog := FColorDialog;
  OwnDialog := Dialog = nil;
  if OwnDialog then
  begin
    Dialog := TColorDialog.Create(nil);
    if SelectedColor <> clNone then Dialog.Color := ColorToRGB(SelectedColor);
  end;
  Alive := True;
  PreviousGuard := FActivationGuard;
  FActivationGuard := @Alive;
  FAddingColor := True;
  try
    Allow := True;
    if Assigned(FOnAddButtonClick) then FOnAddButtonClick(Self, Dialog, Allow);
    if not Alive or not Allow or (not OwnDialog and (Dialog <> FColorDialog)) then Exit;
    if not Dialog.Execute or not Alive or (not OwnDialog and (Dialog <> FColorDialog)) then Exit;
    FItems.BeginUpdate;
    try
      Item := FItems.Add;
      Item.Color := Dialog.Color;
    finally
      FItems.EndUpdate;
    end;
  finally
    if OwnDialog then Dialog.Free;
    if Alive then
    begin
      FAddingColor := False;
      FActivationGuard := PreviousGuard;
    end
    else if PreviousGuard <> nil then PreviousGuard^ := False;
  end;
end;

procedure TModernColorGrid.KeepSelection(Keep: TModernColorGridItem);
var
  I: Integer;
begin
  for I := 0 to FItems.Count - 1 do
    if FItems[I] <> Keep then
      FItems[I].FSelected := False;
end;

function TModernColorGrid.GetSelectedColor: TColor;
var
  I: Integer;
begin
  for I := 0 to FItems.Count - 1 do
    if FItems[I].Selected then
      Exit(FItems[I].Color);
  Result := clNone;
end;

procedure TModernColorGrid.SetSelectedColor(Value: TColor);
var
  I: Integer;
begin
  FItems.BeginUpdate;
  try
    KeepSelection(nil);
    if Value <> clNone then
      for I := 0 to FItems.Count - 1 do
        if FItems[I].Color = Value then
        begin
          FItems[I].Selected := True;
          Break;
        end;
  finally
    FItems.EndUpdate;
  end;
end;

function TModernColorGrid.GetSelectedColors: TModernColorArray;
var
  I, Count: Integer;
begin
  Result := nil;
  SetLength(Result, FItems.Count);
  Count := 0;
  for I := 0 to FItems.Count - 1 do
    if FItems[I].Selected then
    begin
      Result[Count] := FItems[I].Color;
      Inc(Count);
    end;
  SetLength(Result, Count);
end;

procedure TModernColorGrid.SetSelectedColors(const Value: TModernColorArray);
var
  I, J: Integer;
  Found: Boolean;
begin
  FItems.BeginUpdate;
  try
    KeepSelection(nil);
    for I := 0 to FItems.Count - 1 do
    begin
      Found := False;
      for J := 0 to High(Value) do
        if FItems[I].Color = Value[J] then
        begin
          Found := True;
          Break;
        end;
      if Found then
      begin
        FItems[I].Selected := True;
        if not MultiSelect then
          Break;
      end;
    end;
  finally
    FItems.EndUpdate;
  end;
end;

procedure TModernColorGrid.ItemsChanged;
begin
  if (FItems = nil) or (csDestroying in ComponentState) then
    Exit;
  FFocusIndex := Min(FFocusIndex, FItems.Count - 1);
  if FLayoutCount <> FItems.Count then
  begin
    FLayoutCount := FItems.Count;
    MetricsChanged;
  end
  else
    Invalidate;
end;

procedure TModernColorGrid.MetricsChanged;
begin
  InvalidatePreferredSize;
  if AutoSize and not (csLoading in ComponentState) then
    AdjustSize;
  LayoutAddButton;
  Invalidate;
end;

procedure TModernColorGrid.BorderChanged(Sender: TObject);
begin
  MetricsChanged;
end;

procedure TModernColorGrid.SelectionBorderChanged(Sender: TObject);
begin
  Invalidate;
end;

function TModernColorGrid.BorderPixels(Pen: TPen): Integer;
begin
  Result := 0;
  if (Pen.Style <> psClear) and (Pen.Color <> clNone) then
    Result := Max(1, Scale96ToFont(Min(Pen.Width, High(SmallInt))));
end;

function TModernColorGrid.ContentInset: Integer;
begin
  Result := Scale96ToFont(6) + BorderPixels(FBorder);
  if RoundedCorners then
    Result := Max(Result, Scale96ToFont(8));
end;

function TModernColorGrid.ColumnCount: Integer;
begin
  Result := Min(Columns, Max(1, FItems.Count));
end;

function TModernColorGrid.RowCount: Integer;
begin
  Result := 1;
  if FItems.Count > 0 then
    Result := 1 + (FItems.Count - 1) div ColumnCount;
end;

procedure TModernColorGrid.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  Side, Gap, Inset: Integer;
begin
  if (FItems = nil) or (FBorder = nil) then
    Exit;
  Side := Max(1, Scale96ToFont(Min(SwatchSize, High(SmallInt))));
  Gap := Max(1, Scale96ToFont(4));
  Inset := ContentInset;
  PreferredWidth := Min(Int64(High(Word)), Int64(ColumnCount) * (Side + Gap) - Gap + 2 * Inset);
  PreferredHeight := Min(Int64(High(Word)), Int64(RowCount) * (Side + Gap) - Gap + 2 * Inset +
    AddButtonHeight + Ord(FShowAddButton) * Scale96ToFont(6));
  if FShowAddButton then PreferredWidth := Max(PreferredWidth, Scale96ToFont(108) + 2 * Inset);
end;

function TModernColorGrid.Layout(out Origin: TPoint; out Gap: Integer): Integer;
var
  Inset, Cols, Rows, AvailableWidth, AvailableHeight: Integer;
begin
  Inset := ContentInset;
  Cols := ColumnCount;
  Rows := RowCount;
  AvailableWidth := ClientWidth - 2 * Inset;
  AvailableHeight := ClientHeight - 2 * Inset - AddButtonHeight - Ord(FShowAddButton) * Scale96ToFont(6);
  Gap := Max(1, Scale96ToFont(4));
  // Reduce gaps first when the available space is very small.
  if Cols > 1 then
    Gap := Min(Gap, Max(0, (AvailableWidth - Cols) div (Cols - 1)));
  if Rows > 1 then
    Gap := Min(Gap, Max(0, (AvailableHeight - Rows) div (Rows - 1)));
  Result := Max(0, Min((AvailableWidth - (Cols - 1) * Gap) div Cols,
    (AvailableHeight - (Rows - 1) * Gap) div Rows));
  if AutoSize then
    Result := Min(Result, Max(1, Scale96ToFont(Min(SwatchSize, High(SmallInt)))));
  Origin := Point(Inset, Inset);
  if Result > 0 then
  begin
    Inc(Origin.X, (AvailableWidth - Cols * Result - (Cols - 1) * Gap) div 2);
    Inc(Origin.Y, (AvailableHeight - Rows * Result - (Rows - 1) * Gap) div 2);
  end;
end;

function TModernColorGrid.TokenRadius(Side: Integer): Integer;
begin
  case SwatchShape of
    mctsRoundedSquare: Result := Min(Side div 2, Scale96ToFont(4));
    mctsCircle: Result := Side div 2;
  else
    Result := 0;
  end;
end;

function TModernColorGrid.AvailableCaptionWidth(const Chip: TRect; TextHeight: Integer): Integer;
var
  Pad: Integer;
  InnerRadius, HalfHeight: Double;
begin
  Pad := Max(1, Scale96ToFont(2));
  if SwatchShape = mctsCircle then
  begin
    InnerRadius := Chip.Width / 2 - Pad;
    HalfHeight := TextHeight / 2;
    if InnerRadius <= HalfHeight then
      Exit(0);
    Result := Floor(2 * Sqrt(InnerRadius * InnerRadius - HalfHeight * HalfHeight));
  end
  else
    Result := Max(0, Chip.Width - 2 * Pad);
end;

procedure TModernColorGrid.DrawTokenCaption(const Chip: TRect; Swatch, Surface: TColor;
  const AText: string);
var
  CaptionText: string;
  Pad, MaxHeight, MaxWidth, FontPx, MinFontPx: Integer;
  TextSize: TSize;
  TextRect: TRect;
  Style: TTextStyle;
begin
  CaptionText := Trim(AText);
  if CaptionText = '' then
    Exit;
  Pad := Max(1, Scale96ToFont(1));
  MaxHeight := Chip.Height - 2 * Pad;
  if (Chip.Width <= 2 * Pad) or (MaxHeight <= 0) then
    Exit;
  MinFontPx := Max(1, Scale96ToFont(6));
  if MaxHeight < MinFontPx then
    Exit;

  Canvas.Font.Assign(Font);
  if Swatch = clNone then
    Canvas.Font.Color := ModernContrastColor(Surface)
  else
    Canvas.Font.Color := ModernContrastColor(Swatch);

  TextSize := Canvas.TextExtent(CaptionText);
  if Canvas.Font.Height <> 0 then
    FontPx := Abs(Canvas.Font.Height)
  else
    FontPx := Max(1, TextSize.cy);

  if TextSize.cy > MaxHeight then
  begin
    FontPx := Max(MinFontPx, Min(FontPx - 1, MaxHeight));
    Canvas.Font.Height := -FontPx;
    TextSize := Canvas.TextExtent(CaptionText);
    while (TextSize.cy > MaxHeight) and (FontPx > MinFontPx) do
    begin
      Dec(FontPx);
      Canvas.Font.Height := -FontPx;
      TextSize := Canvas.TextExtent(CaptionText);
    end;
  end;

  MaxWidth := AvailableCaptionWidth(Chip, TextSize.cy);
  if (UTF8Length(CaptionText) > 3) and
     ((MaxWidth <= 0) or (TextSize.cx > MaxWidth)) then
  begin
    CaptionText := Trim(UTF8Copy(CaptionText, 1, 3));
    if CaptionText = '' then
      Exit;
    TextSize := Canvas.TextExtent(CaptionText);
    MaxWidth := AvailableCaptionWidth(Chip, TextSize.cy);
  end;

  while ((TextSize.cy > MaxHeight) or (MaxWidth <= 0) or (TextSize.cx > MaxWidth)) and
        (FontPx > MinFontPx) do
  begin
    Dec(FontPx);
    Canvas.Font.Height := -FontPx;
    TextSize := Canvas.TextExtent(CaptionText);
    MaxWidth := AvailableCaptionWidth(Chip, TextSize.cy);
  end;

  TextRect := Chip;
  InflateRect(TextRect, -Pad, -Pad);
  if IsRectEmpty(TextRect) then
    Exit;

  Canvas.Brush.Style := bsClear;
  Style := Canvas.TextStyle;
  Style.Alignment := taCenter;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.Clipping := True;
  Style.ShowPrefix := False;
  Style.Opaque := False;
  Canvas.TextRect(TextRect, TextRect.Left, TextRect.Top, CaptionText, Style);
end;

function TModernColorGrid.ItemAt(X, Y: Integer; out Bounds: TRect): Integer;
var
  Origin: TPoint;
  Side, Gap, Pitch, Col, Row, Index, DX, DY, Radius: Integer;
begin
  Result := -1;
  Side := Layout(Origin, Gap);
  Dec(X, Origin.X);
  Dec(Y, Origin.Y);
  if (Side = 0) or (X < 0) or (Y < 0) then
    Exit;
  Pitch := Side + Gap;
  Col := X div Pitch;
  Row := Y div Pitch;
  if (Col >= ColumnCount) or (Row >= RowCount) then
    Exit;
  Index := Row * ColumnCount + Col;
  X := X mod Pitch;
  Y := Y mod Pitch;
  if (Index >= FItems.Count) or (X >= Side) or (Y >= Side) then
    Exit;
  if SwatchShape = mctsCircle then
  begin
    DX := 2 * X + 1 - Side;
    DY := 2 * Y + 1 - Side;
    if Sqr(Int64(DX)) + Sqr(Int64(DY)) > Sqr(Int64(Side)) then
      Exit;
  end
  else
  begin
    Radius := TokenRadius(Side);
    DX := Max(0, 2 * Radius - 1 - 2 * Min(X, Side - 1 - X));
    DY := Max(0, 2 * Radius - 1 - 2 * Min(Y, Side - 1 - Y));
    if Sqr(Int64(DX)) + Sqr(Int64(DY)) > Sqr(Int64(2 * Radius)) then
      Exit;
  end;
  Bounds := Types.Bounds(Origin.X + Col * Pitch, Origin.Y + Row * Pitch, Side, Side);
  Result := Index;
end;

procedure TModernColorGrid.DrawShape(const Bounds: TRect; Radius: Integer;
  Fill, Stroke: TColor; Outline: TPen; CanvasScale: Double; Circle: Boolean);
var
  StrokeWidth, Diameter: Integer;
  Path: TRect;
begin
  StrokeWidth := 0;
  if Outline <> nil then
    StrokeWidth := Min(BorderPixels(Outline), Min(Bounds.Width, Bounds.Height) div 2);
  if (StrokeWidth = 0) or (Stroke = clNone) then
    Stroke := clNone;
  if (Stroke = clNone) or ((Outline.Style = psSolid) and (Outline.Mode = pmCopy)) then
  begin
    if Circle then
      DrawModernCircle(Canvas, Bounds, StrokeWidth, Stroke, Fill, clNone, 0, 0, CanvasScale)
    else
      DrawModernRoundedRect(Canvas, Bounds, Radius, StrokeWidth, Fill, Stroke, clNone, CanvasScale);
    Exit;
  end;
  DrawModernRoundedRect(Canvas, Bounds, Radius, 0, Fill, clNone, clNone, CanvasScale);
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Assign(Outline);
  Canvas.Pen.Color := Stroke;
  Canvas.Pen.Width := StrokeWidth;
  Path := Bounds;
  Inc(Path.Left, StrokeWidth div 2);
  Inc(Path.Top, StrokeWidth div 2);
  Dec(Path.Right, (StrokeWidth - 1) div 2);
  Dec(Path.Bottom, (StrokeWidth - 1) div 2);
  Diameter := Max(0, 2 * Radius - StrokeWidth);
  if Circle then
    Canvas.Ellipse(Path)
  else if Diameter = 0 then
    Canvas.Rectangle(Path)
  else
    Canvas.RoundRect(Path.Left, Path.Top, Path.Right, Path.Bottom, Diameter, Diameter);
end;

procedure TModernColorGrid.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := True;
  ControlStyle := ControlStyle - [csOpaque];
end;

procedure TModernColorGrid.Paint;
var
  Theme: TModernTheme;
  Surface, Stroke, SelectionInk, Swatch, SwatchOutline: TColor;
  Side, Gap, Pitch, ColumnsInUse, I, Radius, Inset, SwatchRadius, SwatchStroke: Integer;
  Origin: TPoint;
  Area, Chip: TRect;
  CanvasScale: Double;
begin
  if IsRectEmpty(ClientRect) then
    Exit;
  Theme := TModernControlTheme.PaletteOf(FThemeBinding);
  Surface := GetRGBColorResolvingParent;
  Stroke := FBorder.Color;
  SelectionInk := FSelectionBorder.Color;
  if Theme <> nil then
    Surface := Theme.SurfaceColor;
  if Stroke = clDefault then
    if Theme <> nil then
      Stroke := Theme.EffectiveDividerColor
    else
      Stroke := clBtnShadow;
  if not IsEnabled then
  begin
    if Theme <> nil then
      SelectionInk := Theme.BorderColor
    else
      SelectionInk := clGrayText;
  end
  else if SelectionInk = clDefault then
    if Theme <> nil then
      SelectionInk := Theme.EffectiveAccentColor
    else
      SelectionInk := clHighlight;

  Radius := 0;
  if RoundedCorners then
    Radius := Min(Scale96ToFont(12), Min(ClientWidth, ClientHeight) div 2);
  {$IFDEF LCLCocoa}
  ClearModernAlphaWindow(Self);
  {$ELSE}
  if Radius > 0 then
    PaintModernSurface(Canvas, ClientRect, ModernParentSurfaceColor(Self));
  {$ENDIF}
  CanvasScale := GetCanvasScaleFactor;
  DrawShape(ClientRect, Radius, Surface, Stroke, FBorder, CanvasScale);

  Side := Layout(Origin, Gap);
  if Side = 0 then
    Exit;
  Pitch := Side + Gap;
  ColumnsInUse := ColumnCount;
  Radius := TokenRadius(Side);
  Inset := Min((Side - 1) div 2, BorderPixels(FSelectionBorder) + Scale96ToFont(2));
  for I := 0 to FItems.Count - 1 do
  begin
    Area := Types.Bounds(Origin.X + (I mod ColumnsInUse) * Pitch,
      Origin.Y + (I div ColumnsInUse) * Pitch, Side, Side);
    Chip := Area;
    InflateRect(Chip, -Inset, -Inset);
    SwatchRadius := TokenRadius(Chip.Width);
    Swatch := FItems[I].Color;
    if Swatch = clDefault then
      Swatch := clBlack;
    SwatchOutline := clNone;
    if ShowSwatchBorder then
    begin
      SwatchOutline := SwatchBorderColor;
      if SwatchOutline = clDefault then
      begin
        if Theme <> nil then SwatchOutline := Theme.EffectiveDividerColor
        else SwatchOutline := clBtnShadow;
      end;
    end
    else if (Swatch <> clNone) and (ColorToRGB(Swatch) = ColorToRGB(Surface)) then
      SwatchOutline := clBtnShadow;
    SwatchStroke := Ord(SwatchOutline <> clNone) * Max(1, Scale96ToFont(1));
    if SwatchShape = mctsCircle then
      DrawModernCircle(Canvas, Chip, SwatchStroke,
        SwatchOutline, Swatch, clNone, 0, 0, CanvasScale)
    else
      DrawModernRoundedRect(Canvas, Chip, SwatchRadius, SwatchStroke,
        Swatch, SwatchOutline, clNone, CanvasScale);
    if ShowCaption then
      DrawTokenCaption(Chip, Swatch, Surface, FItems[I].DisplayText);
    if ShowSelection and FItems[I].Selected then
      DrawShape(Area, Radius, clNone, SelectionInk, FSelectionBorder, CanvasScale, SwatchShape = mctsCircle);
    if ShowFocusBorder and IsEnabled and Focused and (I = FFocusIndex) then
    begin
      if Gap >= 2 then
        InflateRect(Area, 1, 1);
      Canvas.DrawFocusRect(Area);
    end;
  end;
end;

{$IFDEF LCLCocoa}
procedure TModernColorGrid.CreateWnd;
begin
  inherited CreateWnd;
  PrepareModernAlphaWindow(Self);
end;
{$ENDIF}

procedure TModernColorGrid.ActivateItem(Index: Integer);
var
  Item: TModernColorGridItem;
  ID: Integer;
  Alive, SelectionChanged, Selected: Boolean;
  PreviousGuard: PBoolean;
begin
  if not IsEnabled or (Index < 0) or (Index >= FItems.Count) then Exit;
  Item := FItems[Index];
  ID := Item.ID;
  SelectionChanged := not Item.Selected or MultiSelect;
  if SelectionChanged then Item.Selected := not Item.Selected;
  Selected := Item.Selected;
  Alive := True;
  PreviousGuard := FActivationGuard;
  FActivationGuard := @Alive;
  try
    if SelectionChanged and Assigned(FOnChange) then FOnChange(Self);
    if not Alive then Exit;
    Item := TModernColorGridItem(FItems.FindItemID(ID));
    if SelectionChanged and Selected and (Item <> nil) and Item.Selected and Assigned(FOnSelect) then
      FOnSelect(Self);
    if not Alive then Exit;
    Item := TModernColorGridItem(FItems.FindItemID(ID));
    if (Item <> nil) and Assigned(FOnSwatchClick) then FOnSwatchClick(Self, Item.Index);
  finally
    if Alive then FActivationGuard := PreviousGuard
    else if PreviousGuard <> nil then PreviousGuard^ := False;
  end;
end;

procedure TModernColorGrid.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
  Area: TRect;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button <> mbLeft then
    Exit;
  Index := ItemAt(X, Y, Area);
  if Index < 0 then
    Exit;
  if CanFocus then
    SetFocus;
  Index := ItemAt(X, Y, Area);
  if Index < 0 then
    Exit;
  FFocusIndex := Index;
  Invalidate;
  ActivateItem(Index);
end;

procedure TModernColorGrid.KeyDown(var Key: Word; Shift: TShiftState);
var
  Cols, Next: Integer;
begin
  inherited KeyDown(Key, Shift);
  if (Shift <> []) or not IsEnabled then Exit;
  if (Key = VK_INSERT) and ShowAddButton then
  begin
    Key := 0;
    AddButtonClick(FAddButton);
    Exit;
  end;
  if FItems.Count = 0 then Exit;
  Cols := ColumnCount;
  Next := Max(0, FFocusIndex);
  case Key of
    VK_LEFT: if Next mod Cols > 0 then Dec(Next);
    VK_RIGHT: if Next mod Cols < Cols - 1 then Inc(Next);
    VK_UP: if Next >= Cols then Dec(Next, Cols);
    VK_DOWN: if Next < FItems.Count - Cols then Inc(Next, Cols);
    VK_HOME: Next := 0;
    VK_END: Next := FItems.Count - 1;
    VK_RETURN, VK_SPACE:
      begin
        Key := 0;
        ActivateItem(Next);
        Exit;
      end;
  else
    Exit;
  end;
  Key := 0;
  if Next < FItems.Count then
    FFocusIndex := Next;
  Invalidate;
end;

procedure TModernColorGrid.DoEnter;
var
  I: Integer;
begin
  if (FFocusIndex < 0) and (FItems.Count > 0) then
  begin
    FFocusIndex := 0;
    for I := 0 to FItems.Count - 1 do
      if FItems[I].Selected then
      begin
        FFocusIndex := I;
        Break;
      end;
  end;
  Invalidate;
  inherited DoEnter;
end;

procedure TModernColorGrid.DoExit;
begin
  Invalidate;
  inherited DoExit;
end;

procedure TModernColorGrid.CMHintShow(var Message: TCMHintShow);
var
  Index: Integer;
  Area: TRect;
begin
  Index := ItemAt(Message.HintInfo^.CursorPos.X, Message.HintInfo^.CursorPos.Y, Area);
  if Index < 0 then
    Message.HintInfo^.CursorRect := Types.Bounds(Message.HintInfo^.CursorPos.X,
      Message.HintInfo^.CursorPos.Y, 1, 1)
  else
  begin
    Message.HintInfo^.HintStr := FItems[Index].DisplayName;
    Message.HintInfo^.CursorRect := Area;
    Message.Result := 0;
  end;
  inherited CMHintShow(TLMessage(Message));
end;

procedure TModernColorGrid.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS;
  if (Message.CharCode in [VK_RETURN, VK_SPACE, VK_HOME, VK_END]) or
    ((Message.CharCode = VK_INSERT) and ShowAddButton) then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

end.
