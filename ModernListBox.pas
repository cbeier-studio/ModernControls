unit ModernListBox;

{$mode objfpc}{$H+}

interface

uses Classes, Types, Controls, Graphics, StdCtrls, Forms, LCLType, LMessages, ModernThemeManager, ModernScrollBar;

type
  TModernListBox = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FItems, FPreviousItems: TStringList;
    FSelection: TBits;
    FScroll: TModernScrollBar;
    FBorder: TPen;
    FRoundedCorners, FMultiSelect, FIntegralHeight: Boolean;
    FExtendedSelect, FClickOnSelChange, FUpdatingScroll: Boolean;
    FCornerRadius, FItemIndex, FAnchor, FTopIndex, FItemHeight: Integer;
    FPendingIndex, FPendingTop, FColumns, FBaseRowHeight: Integer;
    FRowOffsets: array of Int64;
    FMeasurementsDirty: Boolean;
    FSelectionColor, FSelectionTextColor: TColor;
    FOptions: TListBoxOptions;
    FOnSelectionChange: TSelectionChangeEvent;
    FOnDrawItem: TDrawItemEvent;
    FOnMeasureItem: TMeasureItemEvent;
    FSearch: string;
    FSearchTick: QWord;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure BorderChanged(Sender: TObject);
    procedure ScrollChanged(Sender: TObject);
    procedure ItemsChanging(Sender: TObject);
    procedure ItemsChanged(Sender: TObject);
    procedure SetBorder(Value: TPen);
    procedure SetRoundedCorners(Value: Boolean);
    procedure SetCornerRadius(Value: Integer);
    procedure SetSelectionColor(Value: TColor);
    procedure SetSelectionTextColor(Value: TColor);
    procedure SetItems(Value: TStrings);
    function GetItems: TStrings;
    function GetCount: Integer;
    function GetSelCount: Integer;
    function GetSelected(Index: Integer): Boolean;
    procedure SetSelected(Index: Integer; Value: Boolean);
    procedure SetItemIndex(Value: Integer);
    procedure SetTopIndex(Value: Integer);
    procedure SetItemHeight(Value: Integer);
    procedure SetColumns(Value: Integer);
    procedure SetIntegralHeight(Value: Boolean);
    procedure SetOnMeasureItem(Value: TMeasureItemEvent);
    procedure RefreshMeasurements;
    procedure SetMultiSelect(Value: Boolean);
    function GetSorted: Boolean;
    procedure SetSorted(Value: Boolean);
    function GetShowFocus: Boolean;
    procedure SetShowFocus(Value: Boolean);
    procedure SetOptions(Value: TListBoxOptions);
    function FrameViewport: TRect;
    function Viewport: TRect;
    function VisibleRows: Integer;
    function RowCount: Integer;
    function RowOffset(Row: Integer): Int64;
    function RowAtOffset(Offset: Int64): Integer;
    function LastTopRow: Integer;
    procedure PaintRows;
  protected
    function AcceptValueChange: Boolean; virtual;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
    function CreateItems: TStringList; virtual;
    function ActivePalette: TModernTheme;
    function ItemInsets: TRect; virtual;
    function ItemViewport: TRect;
    function RowHeight: Integer; virtual;
    function IsItemEnabled(Index: Integer): Boolean; virtual;
    function ItemPrefixWidth: Integer; virtual;
    procedure PaintItemPrefix(Index: Integer; var TextBounds: TRect); virtual;
    procedure PaintItem(Index: Integer; const ARect: TRect; State: TOwnerDrawState;
      const TextStyle: TTextStyle); virtual;
    procedure SelectIndex(Index: Integer; Shift: TShiftState; User: Boolean; Keyboard: Boolean = False);
    function HandleSpaceKey(Shift: TShiftState): Boolean; virtual;
    procedure ItemsDidChange; virtual;
    procedure InvalidateMeasurements;
    procedure SetColor(Value: TColor); override;
    procedure CreateWnd; override;
    procedure Paint; override;
    procedure Resize; override;
    procedure Loaded; override;
    procedure FontChanged(Sender: TObject); override;
    procedure ChangeScale(Multiplier, Divider: Integer); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Clear;
    procedure ClearSelection;
    function GetSelectedText: string;
    procedure SelectAll;
    function PreferredListWidth(ShowScrollBar: Boolean): Integer;
    function RowsHeight(FirstRow, NumberOfRows: Integer): Int64;
    function ItemRect(Index: Integer): TRect;
    function ItemAtPos(const Position: TPoint; Existing: Boolean): Integer;
    property Canvas;
    property Count: Integer read GetCount;
    property SelCount: Integer read GetSelCount;
    property Selected[Index: Integer]: Boolean read GetSelected write SetSelected;
  published
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Align;
    property Anchors;
    property BorderSpacing;
    property Constraints;
    property Color default clWindow;
    property Font;
    property ParentColor default False;
    property ParentFont;
    property BidiMode;
    property ParentBidiMode;
    property Enabled;
    property Visible;
    property TabOrder;
    property TabStop default True;
    property OnClick;
    property OnDblClick;
    property OnKeyDown;
    property OnKeyUp;
    property OnKeyPress;
    property OnUTF8KeyPress;
    property PopupMenu;
    property OnEnter;
    property OnExit;
    property Hint;
    property ShowHint;
    property OnShowHint;
    property ParentShowHint;
    property Border: TPen read FBorder write SetBorder;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property SelectionColor: TColor read FSelectionColor write SetSelectionColor default clHighlight;
    property SelectionTextColor: TColor read FSelectionTextColor write SetSelectionTextColor default clHighlightText;
    property Items: TStrings read GetItems write SetItems;
    property ItemIndex: Integer read FItemIndex write SetItemIndex default -1;
    property TopIndex: Integer read FTopIndex write SetTopIndex default 0;
    property Columns: Integer read FColumns write SetColumns default 1;
    property ItemHeight: Integer read FItemHeight write SetItemHeight default 0;
    property MultiSelect: Boolean read FMultiSelect write SetMultiSelect default False;
    property ExtendedSelect: Boolean read FExtendedSelect write FExtendedSelect default True;
    property ClickOnSelChange: Boolean read FClickOnSelChange write FClickOnSelChange default True;
    property IntegralHeight: Boolean read FIntegralHeight write SetIntegralHeight default False;
    property Sorted: Boolean read GetSorted write SetSorted default False;
    property ShowFocus: Boolean read GetShowFocus write SetShowFocus stored False;
    property Options: TListBoxOptions read FOptions write SetOptions default [lboDrawFocusRect];
    property OnSelectionChange: TSelectionChangeEvent read FOnSelectionChange write FOnSelectionChange;
    property OnMeasureItem: TMeasureItemEvent read FOnMeasureItem write SetOnMeasureItem;
    property OnDrawItem: TDrawItemEvent read FOnDrawItem write FOnDrawItem;
    property OnMouseDown;
    property OnMouseUp;
    property OnMouseMove;
    property OnMouseWheel;
    property OnContextPopup;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnResize;
    property OnChangeBounds;
  end;

implementation

uses Math, SysUtils, LazUTF8, LCLIntf, ModernButton, ModernScrollBox;

type
  TModernListScrollBar = class(TModernScrollBar)
  protected
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
  end;

function TModernListScrollBar.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
var
  List: TModernListBox;
begin
  List := TModernListBox(Owner);
  Result := List.DoMouseWheel(Shift, WheelDelta, ClientToParent(MousePos, List));
end;

function TModernListBox.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

function TModernListBox.AcceptValueChange: Boolean;
begin
  Result := True;
end;

procedure TModernListBox.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
  if FScroll <> nil then
    FScroll.ThemeManager := AValue;
end;

function TModernListBox.CreateItems: TStringList;
begin
  Result := TStringList.Create;
end;

function TModernListBox.ActivePalette: TModernTheme;
begin
  Result := TModernControlTheme.PaletteOf(FThemeBinding);
end;

constructor TModernListBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FItems  := CreateItems;
  FPreviousItems := TStringList.Create;
  FItems.OnChanging := @ItemsChanging;
  FItems.OnChange := @ItemsChanged;
  FSelection := TBits.Create;
  FBorder := TPen.Create;
  FBorder.Color := clBtnShadow;
  FBorder.OnChange := @BorderChanged;
  FCornerRadius := 4;
  FColumns := 1;
  FRoundedCorners := True;
  FItemIndex := -1;
  FPendingIndex := -1;
  FAnchor := -1;
  FExtendedSelect := True;
  FClickOnSelChange := True;
  FOptions := [lboDrawFocusRect];
  FSelectionColor := clHighlight;
  FSelectionTextColor := clHighlightText;
  ParentColor := False;
  Color   := clWindow;
  TabStop := True;
  SetInitialBounds(0, 0, 160, 112);
  FScroll      := TModernListScrollBar.Create(Self);
  FScroll.ControlStyle := FScroll.ControlStyle + [csNoDesignVisible, csNoDesignSelectable];
  FScroll.Kind := sbVertical;
  FScroll.Visible := False;
  FScroll.TabStop := False;
  FScroll.OnChange := @ScrollChanged;
  FScroll.Parent := Self;
  BorderChanged(Self);
end;

destructor TModernListBox.Destroy;
begin
  FreeAndNil(FScroll);
  FreeAndNil(FBorder);
  FreeAndNil(FSelection);
  FreeAndNil(FItems);
  FreeAndNil(FPreviousItems);
  inherited Destroy;
end;

procedure TModernListBox.GetChildren(Proc: TGetChildProc; Root: TComponent);
begin
  { The scrollbar is a runtime child. }
end;

procedure TModernListBox.Loaded;
begin
  inherited Loaded;
  InvalidateMeasurements;
  SetItemIndex(FPendingIndex);
  SetTopIndex(FPendingTop);
end;

procedure TModernListBox.Resize;
begin
  inherited Resize;
  InvalidateMeasurements;
end;

procedure TModernListBox.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  InvalidateMeasurements;
end;

procedure TModernListBox.ChangeScale(Multiplier, Divider: Integer);
begin
  if Divider <> 0 then
    FItemHeight := MulDiv(FItemHeight, Multiplier, Divider);
  inherited ChangeScale(Multiplier, Divider);
  InvalidateMeasurements;
end;

procedure TModernListBox.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernListBox.DoExit;
begin
  FSearch := '';
  Invalidate;
  inherited DoExit;
end;

function TModernListBox.FrameViewport: TRect;
var
  Inset: Integer;
begin
  Inset := 0;
  if FBorder.Style <> psClear then
    Inset := Max(1, Scale96ToFont(FBorder.Width));
  Result  := Rect(Inset, Inset, Max(Inset, ClientWidth - Inset), Max(Inset, ClientHeight - Inset));
end;

function TModernListBox.ItemInsets: TRect;
begin
  Result := Rect(0, 0, 0, 0);
end;

function TModernListBox.Viewport: TRect;
var
  Insets: TRect;
begin
  Result := FrameViewport;
  Insets := ItemInsets;
  Result.Left := Min(Result.Right, Int64(Result.Left) + Insets.Left);
  Result.Top := Min(Result.Bottom, Int64(Result.Top) + Insets.Top);
  Result.Right := Max(Result.Left, Result.Right - Insets.Right);
  Result.Bottom := Max(Result.Top, Result.Bottom - Insets.Bottom);
end;

function TModernListBox.RowHeight: Integer;
begin
  if FItemHeight > 0 then
    Exit(FItemHeight);
  if not HandleAllocated then
    Exit(Max(1, Abs(Font.Height) + Scale96ToFont(6)));
  Canvas.Font.Assign(Font);
  Result := Max(1, Canvas.TextHeight('Mg') + Scale96ToFont(6));
end;

procedure TModernListBox.InvalidateMeasurements;
begin
  FMeasurementsDirty := True;
  SetLength(FRowOffsets, 0);
  BorderChanged(Self);
end;

procedure TModernListBox.RefreshMeasurements;
var
  Offsets: array of Int64;
  Index, Row, MaxHeight, MeasuredHeight, DefaultHeight, ItemCount, ColumnCount: Integer;
begin
  if not FMeasurementsDirty or (csLoading in ComponentState) then
    Exit;
  FMeasurementsDirty := False;
  if not Assigned(FOnMeasureItem) or (Count = 0) then
    Exit;
  ColumnCount := FColumns;
  ItemCount := Count;
  DefaultHeight := FBaseRowHeight;
  SetLength(Offsets, RowCount + 1);
  MaxHeight := 1;
  for Index := 0 to ItemCount - 1 do
  begin
    MeasuredHeight := DefaultHeight;
    FOnMeasureItem(Self, Index, MeasuredHeight);
    if FMeasurementsDirty then
      Exit;
    MaxHeight := Max(MaxHeight, EnsureRange(MeasuredHeight, 1, High(SmallInt)));
    if ((Index + 1) mod ColumnCount = 0) or (Index = ItemCount - 1) then
    begin
      Row := Index div ColumnCount;
      Offsets[Row + 1] := Offsets[Row] + MaxHeight;
      MaxHeight := 1;
    end;
  end;
  FRowOffsets := Offsets;
end;

function TModernListBox.RowCount: Integer;
begin
  Result := (Int64(Count) + FColumns - 1) div FColumns;
end;

function TModernListBox.RowOffset(Row: Integer): Int64;
begin
  if (Row >= 0) and (Length(FRowOffsets) > 0) then
  begin
    if Row < Length(FRowOffsets) then
      Exit(FRowOffsets[Row]);
    Exit(FRowOffsets[High(FRowOffsets)] +
      Int64(Row - High(FRowOffsets)) * Max(1, FBaseRowHeight));
  end;
  Result := Int64(Row) * Max(1, FBaseRowHeight);
end;

function TModernListBox.RowAtOffset(Offset: Int64): Integer;
var
  First, Last, Middle: Integer;
begin
  if Length(FRowOffsets) = 0 then
    Exit(Integer(Min(Int64(MaxInt), Max(Int64(0), Offset) div Max(1, FBaseRowHeight))));
  First := 0;
  Last := High(FRowOffsets);
  if Offset >= FRowOffsets[Last] then
    Exit(Min(Int64(MaxInt), Last + (Offset - FRowOffsets[Last]) div Max(1, FBaseRowHeight)));
  while First < Last do
  begin
    Middle := First + (Last - First + 1) div 2;
    if FRowOffsets[Middle] <= Offset then
      First := Middle
    else
      Last := Middle - 1;
  end;
  Result := First;
end;

function TModernListBox.VisibleRows: Integer;
var
  R: TRect;
  TopRow, BottomRow: Integer;
begin
  R := Viewport;
  TopRow := FTopIndex div FColumns;
  BottomRow := RowAtOffset(RowOffset(TopRow) + R.Bottom - R.Top);
  Result := Max(1, BottomRow - TopRow);
end;

function TModernListBox.LastTopRow: Integer;
var
  R: TRect;
  First, Rows: Integer;
  StartOffset: Int64;
begin
  R := Viewport;
  Rows := RowCount;
  StartOffset := RowOffset(Rows) - (R.Bottom - R.Top);
  if StartOffset <= 0 then
    Exit(0);
  First := RowAtOffset(StartOffset);
  if RowOffset(First) < StartOffset then
    Inc(First);
  Result := Min(First, Rows - 1);
end;

function TModernListBox.ItemViewport: TRect;
begin
  Result := Viewport;
  if FScroll.Visible then
    Result.Right := FScroll.Left;
end;

procedure TModernListBox.BorderChanged(Sender: TObject);
var
  R: TRect;
  W, Page, CornerInset, LastRow: Integer;
  ShowScroll: Boolean;
begin
  if (FScroll = nil) or (FBorder = nil) or FUpdatingScroll then
    Exit;
  FUpdatingScroll := True;
  try
    FBaseRowHeight := RowHeight;
    RefreshMeasurements;
    R := Viewport;
    LastRow := LastTopRow;
    FTopIndex := Min(FTopIndex div FColumns, LastRow) * FColumns;
    Page := VisibleRows;
    W := Min(R.Right - R.Left, Scale96ToFont(16));
    CornerInset := 0;
    if FRoundedCorners then
      CornerInset := Min(Scale96ToFont(FCornerRadius), (R.Bottom - R.Top) div 2);
    FScroll.SetBounds(R.Right - W, R.Top + CornerInset, W,
      R.Bottom - R.Top - 2 * CornerInset);
    FScroll.SetParams(FTopIndex div FColumns, 0, Min(Int64(MaxInt), Int64(LastRow) + Page - 1), Page);
    FScroll.LargeChange := Min(Page, High(TScrollBarInc));
    ShowScroll := (LastRow > 0) and (W > 0) and (FScroll.Height > 0);
    if ShowScroll then
      FScroll.ControlStyle := FScroll.ControlStyle - [csNoDesignVisible]
    else
      FScroll.ControlStyle := FScroll.ControlStyle + [csNoDesignVisible];
    FScroll.Visible := ShowScroll;
  finally
    FUpdatingScroll := False;
  end;
  Invalidate;
end;

procedure TModernListBox.ScrollChanged(Sender: TObject);
begin
  if not FUpdatingScroll then
    SetTopIndex(Min(Int64(MaxInt), Int64(FScroll.Position) * FColumns));
end;

procedure TModernListBox.SetBorder(Value: TPen);
begin
  if Value <> nil then
    FBorder.Assign(Value);
end;

procedure TModernListBox.SetRoundedCorners(Value: Boolean);
begin
  if FRoundedCorners = Value then
    Exit;
  FRoundedCorners := Value;
  BorderChanged(Self);
end;

procedure TModernListBox.SetCornerRadius(Value: Integer);
begin
  Value := EnsureRange(Value, 0, 32);
  if FCornerRadius = Value then
    Exit;
  FCornerRadius := Value;
  BorderChanged(Self);
end;

procedure TModernListBox.SetSelectionColor(Value: TColor);
begin
  if FSelectionColor = Value then
    Exit;
  FSelectionColor := Value;
  Invalidate;
end;

procedure TModernListBox.SetSelectionTextColor(Value: TColor);
begin
  if FSelectionTextColor = Value then
    Exit;
  FSelectionTextColor := Value;
  Invalidate;
end;

procedure TModernListBox.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := True;
  ControlStyle     := ControlStyle - [csOpaque];
end;

procedure TModernListBox.CreateWnd;
begin
  inherited CreateWnd;
  {$IFDEF LCLCocoa}
  PrepareModernAlphaWindow(Self);
  {$ENDIF}
  InvalidateMeasurements;
end;

procedure TModernListBox.Paint;
var
  Radius, Inset, SavedDC, Y, Cut: Integer;
  Bounds: TRect;
  Clip, Strip: HRGN;
  StrokeColor, Surface, BorderInk, Backdrop: TColor;
  Palette: TModernTheme;
begin
  Palette   := TModernControlTheme.PaletteOf(FThemeBinding);
  Surface   := GetColorResolvingParent;
  BorderInk := FBorder.Color;
  if Palette <> nil then
  begin
    Surface   := Palette.WindowColor;
    BorderInk := Palette.BorderColor;
  end;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Surface;
  Canvas.Pen.Assign(FBorder);
  Canvas.Pen.Color := BorderInk;
  Canvas.Pen.Width := Max(1, Scale96ToFont(FBorder.Width));
  Inset := 0;
  if FBorder.Style <> psClear then
    Inset := Canvas.Pen.Width div 2;
  Bounds  := ClientRect;
  InflateRect(Bounds, -Inset, -Inset);
  if IsRectEmpty(Bounds) then
    Exit;
  Radius := Min(Scale96ToFont(FCornerRadius), Min(Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top) div 2);
  if FRoundedCorners and (Radius > 0) then
  begin
    Backdrop := ModernParentSurfaceColor(Self);
    PaintModernSurface(Canvas, ClientRect, Backdrop);
    StrokeColor := clNone;
    if FBorder.Style = psSolid then
      StrokeColor := BorderInk;
    DrawModernRoundedRect(Canvas, ClientRect, Radius,
      Max(1, Scale96ToFont(FBorder.Width)), Surface, StrokeColor, Backdrop,
      GetCanvasScaleFactor);
    if not (FBorder.Style in [psClear, psSolid]) then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.RoundRect(Bounds.Left, Bounds.Top, Bounds.Right, Bounds.Bottom,
        Radius * 2, Radius * 2);
    end;
  end
  else
  begin
    Canvas.FillRect(ClientRect);
    Canvas.Rectangle(Bounds);
  end;
  if not FRoundedCorners or (Radius = 0) then
  begin
    PaintRows;
    Exit;
  end;

  Bounds := FrameViewport;
  if IsRectEmpty(Bounds) then
    Exit;
  Radius := EnsureRange(Radius - Bounds.Left, 0,
    Min(Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top) div 2);
  if Radius = 0 then
  begin
    PaintRows;
    Exit;
  end;
  // Build symmetric pixel bands so row painting preserves the antialiased frame.
  Clip := CreateRectRgn(Bounds.Left, Bounds.Top + Radius, Bounds.Right, Bounds.Bottom - Radius);
  if Clip = 0 then
  begin
    PaintRows;
    Exit;
  end;
  try
    for Y := 0 to Radius - 1 do
    begin
      Cut := Radius - Floor(Sqrt(Sqr(Radius) - Sqr(Radius - Y)));
      Strip := CreateRectRgn(Bounds.Left + Cut, Bounds.Top + Y,
        Bounds.Right - Cut, Bounds.Top + Y + 1);
      CombineRgn(Clip, Clip, Strip, RGN_OR);
      DeleteObject(Strip);
      Strip := CreateRectRgn(Bounds.Left + Cut, Bounds.Bottom - Y - 1,
        Bounds.Right - Cut, Bounds.Bottom - Y);
      CombineRgn(Clip, Clip, Strip, RGN_OR);
      DeleteObject(Strip);
    end;
    SavedDC := SaveDC(Canvas.Handle);
    try
      if SavedDC <> 0 then
        ExtSelectClipRgn(Canvas.Handle, Clip, RGN_AND);
      PaintRows;
    finally
      if SavedDC <> 0 then
        RestoreDC(Canvas.Handle, SavedDC);
    end;
  finally
    DeleteObject(Clip);
  end;
end;


function TModernListBox.IsItemEnabled(Index: Integer): Boolean;
begin
  Result := IsEnabled;
end;

function TModernListBox.ItemPrefixWidth: Integer;
begin
  Result := 0;
end;

procedure TModernListBox.PaintItemPrefix(Index: Integer; var TextBounds: TRect);
begin
end;

procedure TModernListBox.PaintItem(Index: Integer; const ARect: TRect; State: TOwnerDrawState;
  const TextStyle: TTextStyle);
var
  Row: TRect;
  Palette: TModernTheme;
begin
  Row := ARect;
  if Assigned(FOnDrawItem) then
  begin
    FOnDrawItem(Self, Index, Row, State);
    Exit;
  end;
  Palette := ActivePalette;
  Canvas.Brush.Style := bsSolid;
  Canvas.Font.Assign(Font);
  Canvas.Brush.Color := GetColorResolvingParent;
  if odSelected in State then
  begin
    Canvas.Brush.Color := FSelectionColor;
    Canvas.Font.Color  := FSelectionTextColor;
  end;
  if odDisabled in State then
    Canvas.Font.Color := clGrayText;
  if Palette <> nil then
  begin
    Canvas.Brush.Color := Palette.WindowColor;
    if odSelected in State then
      Canvas.Brush.Color := Palette.SelectionColor;
    Canvas.Font.Color    := Palette.TextColor;
    if odDisabled in State then
      Canvas.Font.Color := Palette.MutedTextColor;
  end;
  if odSelected in State then
    Canvas.FillRect(Row);
  if odFocused in State then
    Canvas.DrawFocusRect(Row);
  InflateRect(Row, -Scale96ToFont(6), 0);
  if not IsRectEmpty(Row) then
  begin
    PaintItemPrefix(Index, Row);
    if not IsRectEmpty(Row) then
      Canvas.TextRect(Row, Row.Left, Row.Top, Items[Index], TextStyle);
  end;
end;

procedure TModernListBox.PaintRows;
var
  R, Row: TRect;
  Index: Integer;
  State: TOwnerDrawState;
  TextStyle: TTextStyle;
begin
  R := ItemViewport;
  if IsRectEmpty(R) then
    Exit;
  TextStyle := Canvas.TextStyle;
  TextStyle.Layout := tlCenter;
  TextStyle.SingleLine := True;
  TextStyle.Clipping := True;
  TextStyle.EndEllipsis := True;
  TextStyle.Opaque := False;
  TextStyle.ShowPrefix := False;
  TextStyle.RightToLeft := UseRightToLeftReading;
  if UseRightToLeftAlignment then
    TextStyle.Alignment := taRightJustify
  else
    TextStyle.Alignment := taLeftJustify;
  Index := FTopIndex;
  while Index < Count do
  begin
    Row := ItemRect(Index);
    if (Row.Top >= R.Bottom) or (FIntegralHeight and (Row.Bottom > R.Bottom)) then
      Break;
    Row.Bottom := Min(R.Bottom, Row.Bottom);
    State      := [];
    if Selected[Index] then
      Include(State, odSelected);
    if Focused and (Index = ItemIndex) and (lboDrawFocusRect in Options) then
      Include(State, odFocused);
    if not IsItemEnabled(Index) then
      Include(State, odDisabled);
    PaintItem(Index, Row, State, TextStyle);
    Inc(Index);
  end;
end;

function TModernListBox.GetItems: TStrings;
begin
  Result := FItems;
end;

procedure TModernListBox.SetItems(Value: TStrings);
begin
  FItems.Assign(Value);
end;

function TModernListBox.GetCount: Integer;
begin
  Result := FItems.Count;
end;

procedure TModernListBox.ItemsChanging(Sender: TObject);
begin
  if (FSelection <> nil) and ((FItemIndex >= 0) or (SelCount > 0)) then
    FPreviousItems.Assign(FItems);
end;

procedure TModernListBox.ItemsChanged(Sender: TObject);
var
  Index: Integer;
  SamePrefix: Boolean;
begin
  SamePrefix := FPreviousItems.Count <= Count;
  for Index := 0 to FPreviousItems.Count - 1 do
    if not SamePrefix or (FPreviousItems[Index] <> FItems[Index]) then
    begin
      SamePrefix := False;
      Break;
    end;
  if not SamePrefix then
  begin
    FSelection.Size := 0;
    FItemIndex := -1;
    FAnchor := -1;
  end;
  FSelection.Size := Count;
  FPreviousItems.Clear;
  ItemsDidChange;
  InvalidateMeasurements;
end;

procedure TModernListBox.ItemsDidChange;
begin
end;

function TModernListBox.GetSelected(Index: Integer): Boolean;
begin
  Result := (Index >= 0) and (Index < Count) and FSelection[Index];
end;

function TModernListBox.GetSelCount: Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to Count - 1 do
    if FSelection[Index] then
      Inc(Result);
end;

procedure TModernListBox.SetSelected(Index: Integer; Value: Boolean);
begin
  if (Index < 0) or (Index >= Count) or (FSelection[Index] = Value) then
    Exit;
  if not MultiSelect then
  begin
    if Value then
      SetItemIndex(Index)
    else
      SetItemIndex(-1);
    Exit;
  end;
  FSelection[Index] := Value;
  Invalidate;
  if Assigned(FOnSelectionChange) then
    FOnSelectionChange(Self, False);
end;

procedure TModernListBox.SelectIndex(Index: Integer; Shift: TShiftState; User: Boolean; Keyboard: Boolean);
var
  I, First, Last, ViewHeight: Integer;
  R: TRect;
  SelectionUpdated, Value, Toggle, Extend: Boolean;
begin
  if (Index < 0) or (Index >= Count) then
    Index := -1;
  Extend  := User and MultiSelect and ExtendedSelect and (ssShift in Shift) and (FAnchor >= 0) and (Index >= 0);
  Toggle  := User and MultiSelect and ((ssCtrl in Shift) or (ssMeta in Shift) or not ExtendedSelect) and
    not Extend and (Index >= 0);
  if not Extend then
    FAnchor := Index;
  First     := Min(FAnchor, Index);
  Last      := Max(FAnchor, Index);
  SelectionUpdated := FItemIndex <> Index;
  FItemIndex := Index;
  for I := 0 to Count - 1 do
  begin
    if Toggle then
    begin
      if I <> Index then
        Continue;
      Value := not FSelection[I];
    end
    else
      Value := (I >= First) and (I <= Last);
    if FSelection[I] <> Value then
    begin
      FSelection[I]    := Value;
      SelectionUpdated := True;
    end;
  end;
  if Index >= 0 then
  begin
    if Index < TopIndex then
      TopIndex := Index
    else if Index div FColumns >= TopIndex div FColumns + VisibleRows then
    begin
      Last := Index div FColumns;
      R := Viewport;
      ViewHeight := R.Bottom - R.Top;
      First := RowAtOffset(Max(Int64(0), RowOffset(Last + 1) - ViewHeight));
      if RowOffset(Last + 1) - RowOffset(First) > ViewHeight then
        Inc(First);
      TopIndex := Min(Last, First) * FColumns;
    end;
  end;
  if not SelectionUpdated then
    Exit;
  Invalidate;
  if not AcceptValueChange then Exit;
  if Keyboard and ClickOnSelChange then
    Click;
  if Assigned(FOnSelectionChange) then
    FOnSelectionChange(Self, User);
end;

procedure TModernListBox.SetItemIndex(Value: Integer);
begin
  if csLoading in ComponentState then
    FPendingIndex := Value
  else
    SelectIndex(Value, [], False);
end;

procedure TModernListBox.SetTopIndex(Value: Integer);
begin
  if csLoading in ComponentState then
  begin
    FPendingTop := Value;
    Exit;
  end;
  Value := EnsureRange(Value div FColumns, 0, LastTopRow) * FColumns;
  if FTopIndex = Value then
    Exit;
  FTopIndex := Value;
  BorderChanged(Self);
end;

procedure TModernListBox.SetItemHeight(Value: Integer);
begin
  Value := Max(0, Value);
  if FItemHeight = Value then
    Exit;
  FItemHeight := Value;
  InvalidateMeasurements;
end;

procedure TModernListBox.SetColumns(Value: Integer);
begin
  Value := EnsureRange(Value, 1, High(SmallInt));
  if FColumns = Value then
    Exit;
  FColumns := Value;
  InvalidateMeasurements;
end;

procedure TModernListBox.SetIntegralHeight(Value: Boolean);
begin
  if FIntegralHeight = Value then
    Exit;
  FIntegralHeight := Value;
  Invalidate;
end;

procedure TModernListBox.SetOnMeasureItem(Value: TMeasureItemEvent);
begin
  FOnMeasureItem := Value;
  InvalidateMeasurements;
end;

procedure TModernListBox.SetMultiSelect(Value: Boolean);
begin
  if FMultiSelect = Value then
    Exit;
  FMultiSelect := Value;
  if not Value then
    SetItemIndex(ItemIndex);
end;

function TModernListBox.GetSorted: Boolean;
begin
  Result := FItems.Sorted;
end;

procedure TModernListBox.SetSorted(Value: Boolean);
begin
  FItems.Sorted := Value;
end;

function TModernListBox.GetShowFocus: Boolean;
begin
  Result := lboDrawFocusRect in FOptions;
end;

procedure TModernListBox.SetShowFocus(Value: Boolean);
begin
  if Value then
    SetOptions(FOptions + [lboDrawFocusRect])
  else
    SetOptions(FOptions - [lboDrawFocusRect]);
end;

procedure TModernListBox.SetOptions(Value: TListBoxOptions);
begin
  FOptions := Value;
  Invalidate;
end;

procedure TModernListBox.Clear;
begin
  FItems.Clear;
end;

procedure TModernListBox.ClearSelection;
begin
  SetItemIndex(-1);
end;

procedure TModernListBox.SelectAll;
var
  Index: Integer;
  SelectionUpdated: Boolean;
begin
  if not MultiSelect then
    Exit;
  SelectionUpdated := False;
  for Index := 0 to Count - 1 do
    if not FSelection[Index] then
    begin
      FSelection[Index] := True;
      SelectionUpdated  := True;
    end;
  if not SelectionUpdated then
    Exit;
  Invalidate;
  if Assigned(FOnSelectionChange) then
    FOnSelectionChange(Self, False);
end;

function TModernListBox.GetSelectedText: string;
begin
  if (ItemIndex >= 0) and (ItemIndex < Count) then
    Exit(Items[ItemIndex]);
  Result := '';
end;

function TModernListBox.PreferredListWidth(ShowScrollBar: Boolean): Integer;
var
  Index, ContentWidth: Integer;
  Insets: TRect;
begin
  Canvas.Font.Assign(Font);
  ContentWidth := 0;
  for Index := 0 to Count - 1 do
    ContentWidth := Max(ContentWidth, Canvas.TextWidth(Items[Index]));
  Insets := ItemInsets;
  Result := Min(Int64(MaxInt - Scale96ToFont(16)),
    Int64(FColumns) * (ContentWidth + ItemPrefixWidth + 2 * Scale96ToFont(6)) + 2 * FrameViewport.Left + Insets.Left + Insets.Right);
  if ShowScrollBar then
    Inc(Result, Scale96ToFont(16));
end;

function TModernListBox.RowsHeight(FirstRow, NumberOfRows: Integer): Int64;
begin
  FirstRow := EnsureRange(FirstRow, 0, RowCount);
  NumberOfRows := EnsureRange(NumberOfRows, 0, RowCount - FirstRow);
  Result := RowOffset(FirstRow + NumberOfRows) - RowOffset(FirstRow);
end;

function TModernListBox.ItemRect(Index: Integer): TRect;
var
  R: TRect;
  Row, Column, AreaWidth: Integer;
  Offset: Int64;
begin
  if (Index < 0) or (Index >= Count) then
    Exit(Rect(0, 0, 0, 0));
  R := ItemViewport;
  Row := Index div FColumns;
  Column := Index mod FColumns;
  if UseRightToLeftAlignment then
    Column := FColumns - 1 - Column;
  AreaWidth := R.Right - R.Left;
  Result.Left := R.Left + Int64(Column) * AreaWidth div FColumns;
  Result.Right := R.Left + Int64(Column + 1) * AreaWidth div FColumns;
  Offset := RowOffset(FTopIndex div FColumns);
  Result.Top := EnsureRange(R.Top + RowOffset(Row) - Offset, Int64(Low(Integer)), Int64(High(Integer)));
  Result.Bottom := EnsureRange(R.Top + RowOffset(Row + 1) - Offset, Int64(Low(Integer)), Int64(High(Integer)));
end;

function TModernListBox.ItemAtPos(const Position: TPoint; Existing: Boolean): Integer;
var
  R: TRect;
  Row, Column: Integer;
  Offset: Int64;
begin
  R := ItemViewport;
  if not PtInRect(R, Position) then
    Exit(-1);
  Offset := RowOffset(FTopIndex div FColumns);
  Row := RowAtOffset(Offset + Position.Y - R.Top);
  if FIntegralHeight and (R.Top + RowOffset(Row + 1) - Offset > R.Bottom) then
    Exit(-1);
  Column := ((Int64(Position.X - R.Left) + 1) * FColumns - 1) div (R.Right - R.Left);
  if UseRightToLeftAlignment then
    Column := FColumns - 1 - Column;
  Result := Min(Int64(MaxInt), Int64(Row) * FColumns + Column);
  if Existing and (Result >= Count) then
    Result := -1;
end;

procedure TModernListBox.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button <> mbLeft) or not IsEnabled then
    Exit;
  if CanFocus then
    SetFocus;
  Index := ItemAtPos(Point(X, Y), True);
  if Index >= 0 then
    SelectIndex(Index, Shift, True);
end;

procedure TModernListBox.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTCHARS or DLGC_WANTARROWS;
end;

procedure TModernListBox.KeyDown(var Key: Word; Shift: TShiftState);
var
  Index: Integer;
begin
  inherited KeyDown(Key, Shift);
  if (Count = 0) or not IsEnabled then
    Exit;
  Index := ItemIndex;
  case Key of
    VK_UP:
      Dec(Index, FColumns);
    VK_DOWN:
      if Index < 0 then
        Index := 0
      else if Index <= Count - 1 - FColumns then
        Inc(Index, FColumns)
      else if Index div FColumns < (Count - 1) div FColumns then
        Index := Count - 1;
    VK_LEFT, VK_RIGHT:
    begin
      if FColumns = 1 then
        Exit;
      if (Key = VK_LEFT) xor UseRightToLeftAlignment then
        Dec(Index)
      else
        Inc(Index);
    end;
    VK_HOME:
      Index := 0;
    VK_END:
      Index := Count - 1;
    VK_PRIOR:
      Index := Max(0, Int64(Index) - Int64(VisibleRows) * FColumns);
    VK_NEXT:
      Index := Min(Count - 1, Int64(Index) + Int64(VisibleRows) * FColumns);
    VK_SPACE:
    begin
      if HandleSpaceKey(Shift) then
        Key := 0;
      Exit;
    end;
    else
      Exit;
  end;
  Exclude(Shift, ssCtrl);
  Key := 0;
  SelectIndex(EnsureRange(Index, 0, Count - 1), Shift, True, True);
end;

function TModernListBox.HandleSpaceKey(Shift: TShiftState): Boolean;
begin
  if ItemIndex < 0 then
    Exit(False);
  Include(Shift, ssCtrl);
  SelectIndex(EnsureRange(ItemIndex, 0, Count - 1), Shift, True, True);
  Result := True;
end;

procedure TModernListBox.UTF8KeyPress(var UTF8Key: TUTF8Char);
var
  Index: Integer;
  Tick: QWord;
  Prefix: string;
begin
  inherited UTF8KeyPress(UTF8Key);
  if (UTF8Key = '') or (Ord(UTF8Key[1]) < 32) or not IsEnabled then
    Exit;
  Tick := GetTickCount64;
  if Tick - FSearchTick > 1000 then
    FSearch   := '';
  FSearchTick := Tick;
  Prefix      := FSearch + UTF8LowerCase(UTF8Key);
  for Index := 0 to Count - 1 do
    if Copy(UTF8LowerCase(Items[Index]), 1, Length(Prefix)) = Prefix then
    begin
      FSearch := Prefix;
      UTF8Key := '';
      SelectIndex(Index, [], True, True);
      Exit;
    end;
end;

function TModernListBox.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  PreviousTop: Integer;
begin
  {$IFDEF LCLCocoa}
  if ModernMouseWheelAlreadyHandled then
    Exit(True);
  {$ENDIF}
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if not Result and IsEnabled and (WheelDelta <> 0) and FScroll.Visible then
  begin
    PreviousTop := TopIndex;
    TopIndex := EnsureRange(Int64(TopIndex) -
      Int64(Sign(WheelDelta)) * Max(1, Abs(Int64(WheelDelta)) div 120) * 3 * FColumns,
      Int64(0), Int64(MaxInt));
    Result := TopIndex <> PreviousTop;
  end;
  Result := RouteModernChildMouseWheel(Self, Shift, WheelDelta, MousePos, Result);
end;

end.
