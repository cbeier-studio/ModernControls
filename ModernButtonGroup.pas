unit ModernButtonGroup;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Graphics, Controls, ImgList, LMessages, ModernThemeManager;

type
  TModernButtonGroupItem = class(TCollectionItem)
  private
    FCaption: string;
    FEnabled: Boolean;
    FImageIndex: TImageIndex;
    procedure SetImageIndex(Value: TImageIndex);
    procedure SetCaption(const Value: string);
    procedure SetEnabled(Value: Boolean);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(ACollection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property Enabled: Boolean read FEnabled write SetEnabled default True;
  end;

  TModernButtonGroupItems = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TModernButtonGroupItem;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TPersistent);
    function Add: TModernButtonGroupItem;
    property Items[Index: Integer]: TModernButtonGroupItem read GetItem; default;
  end;

  TModernButtonGroup = class(TCustomControl)
  private
    FItems: TModernButtonGroupItems;
    FSelectedID: Integer;
    FLoadingIndex: Integer;
    FHotIndex: Integer;
    FPressedIndex: Integer;
    FImages: TCustomImageList;
    FImageLink: TChangeLink;
    FImagesWidth: Integer;
    FShowCheckmark, FShowCaption: Boolean;
    FActivationGuard: PBoolean;
    FThemeBinding: TModernControlTheme;
    FOnChange: TNotifyEvent;
    FRoundedCorners: Boolean;
    FCornerRadius: Integer;
    procedure SetImages(Value: TCustomImageList);
    procedure SetImagesWidth(Value: Integer);
    procedure SetShowCheckmark(Value: Boolean);
    procedure SetShowCaption(Value: Boolean);
    procedure ActivateItem(Index: Integer);
    procedure ImagesChanged(Sender: TObject);
    procedure SetRoundedCorners(Value: Boolean);
    procedure SetCornerRadius(Value: Integer);
    function GetItemIndex: Integer;
    procedure SetItemIndex(Value: Integer);
    procedure SetItems(Value: TModernButtonGroupItems);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure ItemsChanged;
    function SegmentRect(Index: Integer): TRect;
    function HitTest(X, Y: Integer): Integer;
    function CanSelect(Index: Integer): Boolean;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    procedure Loaded; override;
    procedure SetColor(Value: TColor); override;
    {$IFDEF LCLCocoa}
    procedure CreateWnd; override;
{$ENDIF}
    procedure Paint; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure MouseLeave; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Align;
    property Anchors;
    property BorderSpacing;
    property Color default clBtnFace;
    property Constraints;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property Enabled;
    property Font;
    property Hint;
    property Images: TCustomImageList read FImages write SetImages;
    property ImagesWidth: Integer read FImagesWidth write SetImagesWidth default 0;
    property ShowCaption: Boolean read FShowCaption write SetShowCaption default True;
    property ShowCheckmark: Boolean read FShowCheckmark write SetShowCheckmark default False;
    property OnClick;
    property OnDblClick;
    property Items: TModernButtonGroupItems read FItems write SetItems;
    property ItemIndex: Integer read GetItemIndex write SetItemIndex default -1;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Visible;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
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
    property OnResize;
  end;

implementation

uses
  SysUtils, Math, Forms, LCLType, LCLIntf, ModernButton;

const
  NoStreamedIndex = -2;

constructor TModernButtonGroupItem.Create(ACollection: TCollection);
begin
  FEnabled := True;
  FImageIndex := -1;
  inherited Create(ACollection);
end;

procedure TModernButtonGroupItem.SetImageIndex(Value: TImageIndex);
begin
  if FImageIndex = Value then Exit;
  FImageIndex := Value;
  Changed(False);
end;

procedure TModernButtonGroupItem.SetCaption(const Value: string);
begin
  if FCaption = Value then
    Exit;
  FCaption := Value;
  Changed(False);
end;

procedure TModernButtonGroupItem.SetEnabled(Value: Boolean);
begin
  if FEnabled = Value then
    Exit;
  FEnabled := Value;
  Changed(False);
end;

function TModernButtonGroupItem.GetDisplayName: string;
begin
  Result := Caption;
  if Result = '' then
    Result := inherited GetDisplayName;
end;

procedure TModernButtonGroupItem.Assign(Source: TPersistent);
var
  Item: TModernButtonGroupItem;
begin
  if Source is TModernButtonGroupItem then
  begin
    Item     := TModernButtonGroupItem(Source);
    FCaption := Item.Caption;
    FEnabled := Item.Enabled;
    FImageIndex := Item.ImageIndex;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;

constructor TModernButtonGroupItems.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TModernButtonGroupItem);
end;

function TModernButtonGroupItems.GetItem(Index: Integer): TModernButtonGroupItem;
begin
  Result := TModernButtonGroupItem(inherited Items[Index]);
end;

function TModernButtonGroupItems.Add: TModernButtonGroupItem;
begin
  Result := TModernButtonGroupItem(inherited Add);
end;

procedure TModernButtonGroupItems.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  TModernButtonGroup(GetOwner).ItemsChanged;
end;

constructor TModernButtonGroup.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csClickEvents] + [csDoubleClicks];
  FImageLink := TChangeLink.Create;
  FImageLink.OnChange := @ImagesChanged;
  FSelectedID := -1;
  FLoadingIndex := NoStreamedIndex;
  FHotIndex := -1;
  FPressedIndex := -1;
  FRoundedCorners := True;
  FShowCaption := True;
  FItems  := TModernButtonGroupItems.Create(Self);
  FCornerRadius := 4;
  Color   := clBtnFace;
  TabStop := True;
  SetInitialBounds(0, 0, 240, 32);
end;

destructor TModernButtonGroup.Destroy;
begin
  TModernControlTheme.Bind(Self, FThemeBinding, nil);
  if FActivationGuard <> nil then FActivationGuard^ := False;
  SetImages(nil);
  FreeAndNil(FImageLink);
  FreeAndNil(FItems);
  inherited Destroy;
end;

procedure TModernButtonGroup.SetImages(Value: TCustomImageList);
begin
  if FImages = Value then Exit;
  if FImages <> nil then
  begin
    FImages.UnRegisterChanges(FImageLink);
    FImages.RemoveFreeNotification(Self);
  end;
  FImages := Value;
  if FImages <> nil then
  begin
    FImages.FreeNotification(Self);
    FImages.RegisterChanges(FImageLink);
  end;
  Invalidate;
end;

procedure TModernButtonGroup.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FImages) then SetImages(nil);
end;

procedure TModernButtonGroup.ImagesChanged(Sender: TObject);
begin
  Invalidate;
end;

procedure TModernButtonGroup.SetImagesWidth(Value: Integer);
begin
  Value := Max(0, Value);
  if FImagesWidth = Value then Exit;
  FImagesWidth := Value;
  Invalidate;
end;

procedure TModernButtonGroup.SetShowCaption(Value: Boolean);
begin
  if FShowCaption = Value then Exit;
  FShowCaption := Value;
  Invalidate;
end;

procedure TModernButtonGroup.SetShowCheckmark(Value: Boolean);
begin
  if FShowCheckmark = Value then Exit;
  FShowCheckmark := Value;
  Invalidate;
end;

procedure TModernButtonGroup.ItemsChanged;
begin
  if (FItems = nil) or (csDestroying in ComponentState) then
    Exit;
  if (FSelectedID >= 0) and (FItems.FindItemID(FSelectedID) = nil) then
    FSelectedID := -1;
  FHotIndex     := -1;
  FPressedIndex := -1;
  Invalidate;
end;

procedure TModernButtonGroup.SetItems(Value: TModernButtonGroupItems);
begin
  if (Value <> nil) and (Value <> FItems) then
    FItems.Assign(Value);
end;

function TModernButtonGroup.GetItemIndex: Integer;
var
  Item: TCollectionItem;
begin
  if (csLoading in ComponentState) and (FLoadingIndex <> NoStreamedIndex) then
    Exit(FLoadingIndex);
  Result := -1;
  if FSelectedID < 0 then
    Exit;
  Item := FItems.FindItemID(FSelectedID);
  if Item <> nil then
    Result := Item.Index;
end;

procedure TModernButtonGroup.SetItemIndex(Value: Integer);
var
  SelectedID: Integer;
begin
  if csLoading in ComponentState then
  begin
    FLoadingIndex := Max(-1, Value);
    Exit;
  end;
  SelectedID := -1;
  if (Value >= 0) and (Value < FItems.Count) then
    SelectedID := FItems[Value].ID;
  if FSelectedID = SelectedID then
    Exit;
  FSelectedID := SelectedID;
  Invalidate;
  if not (csDesigning in ComponentState) and Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernButtonGroup.Loaded;
begin
  inherited Loaded;
  if (FLoadingIndex >= 0) and (FLoadingIndex < FItems.Count) then
    FSelectedID := FItems[FLoadingIndex].ID
  else
  if FLoadingIndex <> NoStreamedIndex then
    FSelectedID := -1;
  FLoadingIndex := NoStreamedIndex;
  Invalidate;
end;

function TModernButtonGroup.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernButtonGroup.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

function TModernButtonGroup.SegmentRect(Index: Integer): TRect;
var
  Span: Integer;
begin
  Span   := Max(0, ClientWidth - 2);
  Result := Rect(1 + Int64(Index) * Span div FItems.Count, 1, 1 + Int64(Index + 1) * Span div
    FItems.Count, ClientHeight - 1);
end;

function TModernButtonGroup.HitTest(X, Y: Integer): Integer;
var
  I: Integer;
begin
  for I := 0 to FItems.Count - 1 do
    if PtInRect(SegmentRect(I), Point(X, Y)) then
      Exit(I);
  Result := -1;
end;

function TModernButtonGroup.CanSelect(Index: Integer): Boolean;
begin
  Result := IsEnabled and (Index >= 0) and (Index < FItems.Count) and FItems[Index].Enabled;
end;

procedure TModernButtonGroup.SetRoundedCorners(Value: Boolean);
begin
  if FRoundedCorners = Value then
    Exit;
  FRoundedCorners := Value;
  Invalidate;
end;

procedure TModernButtonGroup.SetCornerRadius(Value: Integer);
begin
  Value := Max(0, Value);
  if FCornerRadius = Value then
    Exit;
  FCornerRadius := Value;
  Invalidate;
end;

procedure TModernButtonGroup.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := True;
  ControlStyle     := ControlStyle - [csOpaque];
end;

{$IFDEF LCLCocoa}
procedure TModernButtonGroup.CreateWnd;
begin
  inherited CreateWnd;
  PrepareModernAlphaWindow(Self);
end;
{$ENDIF}

procedure TModernButtonGroup.Paint;
var
  Palette: TModernTheme;
  Track, Border, Ink, Muted, Hover, Selection, SelectedInk, Focus: TColor;
  I, Selected, Padding, Radius, SavedDC, DividerInset, EdgeDistance: Integer;
  Frame, Fill: TColor;
  R, PaintBounds, TextBounds: TRect;
  Style: TTextStyle;
  DesignControl: TCustomDesignControl;
  Resolution: TScaledImageListResolution;
  ImageIndex, ImageWidth, MarkWidth, Gap, ContentWidth, TextWidth, X, Y: Integer;
begin
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  Track   := Color;
  Border  := clBtnShadow;
  Ink     := Font.Color;
  Muted   := clGrayText;
  Hover   := clBtnHighlight;
  Selection := clHighlight;
  SelectedInk := clHighlightText;
  Focus   := clHighlight;
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    Track  := Palette.SurfaceColor;
    Border := Palette.BorderColor;
    Ink    := Palette.TextColor;
    Muted  := Palette.MutedTextColor;
    Hover  := Palette.HoverColor;
    Selection := Palette.SelectionColor;
    SelectedInk := Ink;
    Focus  := Palette.FocusColor;
  end;

  Canvas.Font.Assign(Font);
  Style   := Canvas.TextStyle;
  Style.Alignment := taCenter;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.EndEllipsis := True;
  Style.ShowPrefix := False;
  Style.Clipping := True;
  Style.Opaque := False;
  Padding := 8;
  DesignControl := GetParentDesignControl(Self);
  if DesignControl <> nil then
  begin
    Padding := MulDiv(Padding, DesignControl.PixelsPerInch, 96);
  end;

  Radius := 0;
  if FRoundedCorners then
    Radius := Min(Min(ClientWidth, ClientHeight) div 2,
      Scale96ToFont(Min(FCornerRadius, Max(ClientWidth, ClientHeight))));
  {$IFDEF LCLCocoa}
  if Radius > 0 then ClearModernAlphaWindow(Self);
{$ELSE}
  if Radius > 0 then
    PaintModernSurface(Canvas, ClientRect, ModernParentSurfaceColor(Self));
  {$ENDIF}
  Frame := Border;
  if Focused and IsEnabled then
    Frame := Focus;
  if (FItems.Count = 0) or (ClientWidth <= 2) or (ClientHeight <= 2) then
    DrawModernRoundedRect(Canvas, ClientRect, Radius, 1, Track, Frame, clNone,
      GetCanvasScaleFactor);

  Selected := ItemIndex;
  for I := 0 to FItems.Count - 1 do
  begin
    R := SegmentRect(I);
    if (R.Right <= R.Left) or (R.Bottom <= R.Top) then
      Continue;
    Fill := Track;
    Canvas.Font.Color := Ink;
    if I = Selected then
    begin
      if CanSelect(I) then
      begin
        Fill := Selection;
        Canvas.Font.Color := SelectedInk;
      end
      else
      begin
        if Palette <> nil then
          Fill := Palette.EffectiveDividerColor
        else if ColorToRGB(Track) <> ColorToRGB(clBtnFace) then
          Fill := clBtnFace
        else
          Fill := ModernBlendColor(Track, clBtnShadow, 22);
        Canvas.Font.Color := Muted;
      end;
    end
    else
    if CanSelect(I) and ((I = FHotIndex) or (I = FPressedIndex)) then
      Fill := Hover;
    if not CanSelect(I) then
    begin
      Canvas.Font.Color := Muted;
    end;
    // Paint each portion of the shared frame once so edge alpha is not accumulated.
    PaintBounds := Rect(R.Left, 0, R.Right, ClientHeight);
    if R.Left = 1 then
      PaintBounds.Left := 0;
    if R.Right = ClientWidth - 1 then
      PaintBounds.Right := ClientWidth;
    SavedDC := SaveDC(Canvas.Handle);
    try
      IntersectClipRect(Canvas.Handle, PaintBounds.Left, PaintBounds.Top,
        PaintBounds.Right, PaintBounds.Bottom);
      DrawModernRoundedRect(Canvas, ClientRect, Radius, 1, Fill, Frame, clNone,
        GetCanvasScaleFactor);
    finally
      RestoreDC(Canvas.Handle, SavedDC);
    end;
    Canvas.Brush.Style := bsClear;
    if I > 0 then
    begin
      EdgeDistance := Min(R.Left, ClientWidth - R.Left);
      DividerInset := 1;
      if EdgeDistance < Radius then
        DividerInset := 1 + Ceil(Radius - Sqrt(Sqr(Double(Radius)) - Sqr(Double(Radius - EdgeDistance))));
      if DividerInset < ClientHeight - DividerInset then
      begin
        Canvas.Brush.Style := bsSolid;
        Canvas.Brush.Color := Border;
        if Palette <> nil then
          Canvas.Brush.Color := Palette.EffectiveDividerColor;
        if Canvas.Brush.Color <> clNone then
          Canvas.FillRect(Rect(R.Left, DividerInset, R.Left + 1, ClientHeight - DividerInset));
        Canvas.Brush.Style := bsClear;
      end;
    end;
    TextBounds := R;
    InflateRect(TextBounds, -Padding, 0);
    if TextBounds.Right <= TextBounds.Left then Continue;
    ImageWidth := 0;
    ImageIndex := FItems[I].ImageIndex;
    if (FImages <> nil) and (ImageIndex >= 0) and (ImageIndex < FImages.Count) then
    begin
      Resolution := FImages.ResolutionForPPI[FImagesWidth, Font.PixelsPerInch, GetCanvasScaleFactor];
      ImageWidth := Resolution.Width;
    end;
    MarkWidth := 0;
    Gap := Scale96ToFont(4);
    if ShowCheckmark and (I = Selected) then MarkWidth := Scale96ToFont(12);
    if (ImageWidth > 0) or (MarkWidth > 0) then
    begin
      TextWidth := 0;
      if ShowCaption then TextWidth := Canvas.TextWidth(FItems[I].Caption);
      ContentWidth := TextWidth + ImageWidth + MarkWidth +
        Gap * (Ord(ImageWidth > 0) + Ord(MarkWidth > 0) + Ord(TextWidth > 0) - 1);
      X := TextBounds.Left + Max(0, (TextBounds.Right - TextBounds.Left - ContentWidth) div 2);
      SavedDC := SaveDC(Canvas.Handle);
      try
        IntersectClipRect(Canvas.Handle, TextBounds.Left, TextBounds.Top, TextBounds.Right, TextBounds.Bottom);
        if MarkWidth > 0 then
        begin
          Y := R.Top + (R.Bottom - R.Top - MarkWidth) div 2;
          DrawModernCheckMark(Canvas, Types.Bounds(X, Y, MarkWidth, MarkWidth),
            Max(1, Scale96ToFont(1)), Canvas.Font.Color);
          Inc(X, MarkWidth + Gap);
        end;
        if ImageWidth > 0 then
        begin
          Y := R.Top + (R.Bottom - R.Top - Resolution.Height) div 2;
          Resolution.Draw(Canvas, X, Y, ImageIndex, CanSelect(I));
          Inc(X, ImageWidth + Gap);
        end;
      finally
        RestoreDC(Canvas.Handle, SavedDC);
      end;
      TextBounds.Left := X;
      TextBounds.Right := Min(TextBounds.Right, X + TextWidth);
    end;
    if ShowCaption and (TextBounds.Right > TextBounds.Left) then
      Canvas.TextRect(TextBounds, TextBounds.Left, TextBounds.Top, FItems[I].Caption, Style);
  end;
end;

procedure TModernButtonGroup.DoEnter;
begin
  Invalidate;
  inherited DoEnter;
end;

procedure TModernButtonGroup.DoExit;
begin
  FPressedIndex := -1;
  Invalidate;
  inherited DoExit;
end;

procedure TModernButtonGroup.MouseLeave;
begin
  FHotIndex     := -1;
  FPressedIndex := -1;
  Invalidate;
  inherited MouseLeave;
end;

procedure TModernButtonGroup.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  Index := HitTest(X, Y);
  if Index = FHotIndex then
    Exit;
  FHotIndex := Index;
  Invalidate;
end;

procedure TModernButtonGroup.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button <> mbLeft then
    Exit;
  if CanFocus then
    SetFocus;
  Index := HitTest(X, Y);
  FPressedIndex := -1;
  if CanSelect(Index) then
    FPressedIndex := Index;
  Invalidate;
  if (FPressedIndex >= 0) and (ssDouble in Shift) then DblClick;
end;

procedure TModernButtonGroup.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  inherited MouseUp(Button, Shift, X, Y);
  if Button <> mbLeft then
    Exit;
  Index := FPressedIndex;
  FPressedIndex := -1;
  Invalidate;
  if CanSelect(Index) and (Index = HitTest(X, Y)) then
    ActivateItem(Index);
end;

procedure TModernButtonGroup.ActivateItem(Index: Integer);
var
  Alive: Boolean;
  PreviousGuard: PBoolean;
  ID: Integer;
begin
  ID := FItems[Index].ID;
  Alive := True;
  PreviousGuard := FActivationGuard;
  FActivationGuard := @Alive;
  try
    ItemIndex := Index;
    if Alive and (FSelectedID = ID) then Click;
  finally
    if Alive then FActivationGuard := PreviousGuard
    else if PreviousGuard <> nil then PreviousGuard^ := False;
  end;
end;

procedure TModernButtonGroup.KeyDown(var Key: Word; Shift: TShiftState);
var
  Index, Step, Remaining: Integer;
begin
  inherited KeyDown(Key, Shift);
  if (Shift <> []) or not IsEnabled then
    Exit;
  if Key in [VK_RETURN, VK_SPACE] then
  begin
    if CanSelect(ItemIndex) then
    begin
      Key := 0;
      ActivateItem(ItemIndex);
    end;
    Exit;
  end;
  if not (Key in [VK_LEFT, VK_RIGHT, VK_HOME, VK_END]) then
    Exit;

  Index := ItemIndex;
  Step  := 1;
  if Key in [VK_LEFT, VK_END] then
    Step := -1;
  if Key in [VK_HOME, VK_END] then
    Index := -1;
  Key     := 0;
  for Remaining := 1 to FItems.Count do
  begin
    Inc(Index, Step);
    if Index < 0 then
      Index := FItems.Count - 1;
    if Index >= FItems.Count then
      Index := 0;
    if CanSelect(Index) then
    begin
      ItemIndex := Index;
      Exit;
    end;
  end;
end;

procedure TModernButtonGroup.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS or DLGC_WANTCHARS;
end;

end.
