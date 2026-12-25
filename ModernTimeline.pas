unit ModernTimeline;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, ModernThemeManager;

type
  TModernTimelineItem = class(TCollectionItem)
  private
    FTimeText, FTitle, FDescription: string;
    FMarkerColor: TColor;
    FFilled: Boolean;
    procedure SetTimeText(const Value: string);
    procedure SetTitle(const Value: string);
    procedure SetDescription(const Value: string);
    procedure SetMarkerColor(Value: TColor);
    procedure SetFilled(Value: Boolean);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(ACollection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
  published
    property TimeText: string read FTimeText write SetTimeText;
    property Title: string read FTitle write SetTitle;
    property Description: string read FDescription write SetDescription;
    property MarkerColor: TColor read FMarkerColor write SetMarkerColor default clDefault;
    property Filled: Boolean read FFilled write SetFilled default False;
  end;

  TModernTimelineItems = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TModernTimelineItem;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TPersistent);
    function Add: TModernTimelineItem;
    property Items[Index: Integer]: TModernTimelineItem read GetItem; default;
  end;

  TModernTimelineItemClickEvent = procedure(Sender: TObject; ItemIndex: Integer) of object;

  TModernTimeline = class(TGraphicControl)
  private
    FItems: TModernTimelineItems;
    FReverse, FShowSelection: Boolean;
    FSelectedID, FPressedID, FLoadedItemIndex: Integer;
    FSelectionColor, FSelectionTextColor: TColor;
    FOnItemClick: TModernTimelineItemClickEvent;
    FThemeBinding: TModernControlTheme;
    procedure SetShowSelection(Value: Boolean);
    procedure SetSelectionColor(Value: TColor);
    procedure SetSelectionTextColor(Value: TColor);
    function GetItemIndex: Integer;
    procedure SetItemIndex(Value: Integer);
    function LayoutItems(Draw: Boolean; const HitPoint: TPoint): Integer;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure SetItems(Value: TModernTimelineItems);
    procedure SetReverse(Value: Boolean);
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure Paint; override;
    procedure Loaded; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure DoContextPopup(MousePos: TPoint; var Handled: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Align;
    property Anchors;
    property BorderSpacing;
    property Constraints;
    property Font;
    property Enabled;
    property PopupMenu;
    property OnContextPopup;
    property OnItemClick: TModernTimelineItemClickEvent read FOnItemClick write FOnItemClick;
    property ItemIndex: Integer read GetItemIndex write SetItemIndex default -1;
    property ShowSelection: Boolean read FShowSelection write SetShowSelection default True;
    property SelectionColor: TColor read FSelectionColor write SetSelectionColor default clDefault;
    property SelectionTextColor: TColor read FSelectionTextColor write SetSelectionTextColor default clDefault;
    property ParentFont;
    property Visible;
    property Items: TModernTimelineItems read FItems write SetItems;
    property Reverse: Boolean read FReverse write SetReverse default False;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnChangeBounds;
    property OnResize;
  end;

implementation

uses
  ModernButton, Forms, Math, LCLIntf, LCLType;

constructor TModernTimelineItem.Create(ACollection: TCollection);
begin
  FMarkerColor := clDefault;
  inherited Create(ACollection);
end;

procedure TModernTimelineItem.Assign(Source: TPersistent);
var
  Item: TModernTimelineItem;
begin
  if Source is TModernTimelineItem then
  begin
    Item      := TModernTimelineItem(Source);
    FTimeText := Item.TimeText;
    FTitle    := Item.Title;
    FDescription := Item.Description;
    FMarkerColor := Item.MarkerColor;
    FFilled   := Item.Filled;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;

function TModernTimelineItem.GetDisplayName: string;
begin
  if FTitle <> '' then
    Result := FTitle
  else
    Result := inherited GetDisplayName;
end;

procedure TModernTimelineItem.SetTimeText(const Value: string);
begin
  if FTimeText = Value then
    Exit;
  FTimeText := Value;
  Changed(False);
end;

procedure TModernTimelineItem.SetTitle(const Value: string);
begin
  if FTitle = Value then
    Exit;
  FTitle := Value;
  Changed(False);
end;

procedure TModernTimelineItem.SetDescription(const Value: string);
begin
  if FDescription = Value then
    Exit;
  FDescription := Value;
  Changed(False);
end;

procedure TModernTimelineItem.SetMarkerColor(Value: TColor);
begin
  if FMarkerColor = Value then
    Exit;
  FMarkerColor := Value;
  Changed(False);
end;

procedure TModernTimelineItem.SetFilled(Value: Boolean);
begin
  if FFilled = Value then
    Exit;
  FFilled := Value;
  Changed(False);
end;

constructor TModernTimelineItems.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TModernTimelineItem);
end;

function TModernTimelineItems.Add: TModernTimelineItem;
begin
  Result := TModernTimelineItem(inherited Add);
end;

function TModernTimelineItems.GetItem(Index: Integer): TModernTimelineItem;
begin
  Result := TModernTimelineItem(inherited Items[Index]);
end;

procedure TModernTimelineItems.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if (GetOwner is TModernTimeline) and not (csDestroying in TModernTimeline(GetOwner).ComponentState) then
    TModernTimeline(GetOwner).Invalidate;
end;

class function TModernTimeline.GetControlClassDefaultSize: TSize;
begin
  Result := Size(320, 180);
end;

constructor TModernTimeline.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csSetCaption, csOpaque];
  FSelectedID := -1;
  FPressedID := -1;
  FLoadedItemIndex := -1;
  FShowSelection := True;
  FSelectionColor := clDefault;
  FSelectionTextColor := clDefault;
  FItems := TModernTimelineItems.Create(Self);
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

destructor TModernTimeline.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

procedure TModernTimeline.SetItems(Value: TModernTimelineItems);
begin
  if (Value <> nil) and (Value <> FItems) then
    FItems.Assign(Value);
end;

procedure TModernTimeline.SetReverse(Value: Boolean);
begin
  if FReverse = Value then
    Exit;
  FReverse := Value;
  Invalidate;
end;

function TModernTimeline.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernTimeline.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

function TModernTimeline.GetItemIndex: Integer;
var
  Item: TCollectionItem;
begin
  Result := -1;
  if FSelectedID < 0 then Exit;
  Item := FItems.FindItemID(FSelectedID);
  if Item <> nil then Result := Item.Index;
end;

procedure TModernTimeline.SetItemIndex(Value: Integer);
var
  ID: Integer;
begin
  if csLoading in ComponentState then
  begin
    FLoadedItemIndex := Value;
    Exit;
  end;
  ID := -1;
  if (Value >= 0) and (Value < FItems.Count) then ID := FItems[Value].ID;
  if ID = FSelectedID then Exit;
  FSelectedID := ID;
  Invalidate;
end;

procedure TModernTimeline.Loaded;
begin
  inherited Loaded;
  ItemIndex := FLoadedItemIndex;
end;

procedure TModernTimeline.SetShowSelection(Value: Boolean);
begin
  if FShowSelection = Value then Exit;
  FShowSelection := Value;
  Invalidate;
end;

procedure TModernTimeline.SetSelectionColor(Value: TColor);
begin
  if FSelectionColor = Value then Exit;
  FSelectionColor := Value;
  Invalidate;
end;

procedure TModernTimeline.SetSelectionTextColor(Value: TColor);
begin
  if FSelectionTextColor = Value then Exit;
  FSelectionTextColor := Value;
  Invalidate;
end;

procedure TModernTimeline.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button <> mbLeft) or not IsEnabled or (csDesigning in ComponentState) then Exit;
  FPressedID := -1;
  Index := LayoutItems(False, Point(X, Y));
  if Index >= 0 then FPressedID := FItems[Index].ID;
end;

procedure TModernTimeline.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Index, PressedID: Integer;
begin
  inherited MouseUp(Button, Shift, X, Y);
  if (Button <> mbLeft) or not IsEnabled or (csDesigning in ComponentState) then Exit;
  PressedID := FPressedID;
  FPressedID := -1;
  if PressedID < 0 then Exit;
  Index := LayoutItems(False, Point(X, Y));
  if (Index < 0) or (FItems[Index].ID <> PressedID) then Exit;
  ItemIndex := Index;
  if Assigned(FOnItemClick) then FOnItemClick(Self, Index);
end;

procedure TModernTimeline.DoContextPopup(MousePos: TPoint; var Handled: Boolean);
var
  Index: Integer;
begin
  if IsEnabled and not (csDesigning in ComponentState) and PtInRect(ClientRect, MousePos) then
  begin
    Index := LayoutItems(False, MousePos);
    if Index >= 0 then ItemIndex := Index;
  end;
  inherited DoContextPopup(MousePos, Handled);
end;

procedure TModernTimeline.Paint;
begin
  LayoutItems(True, Point(-1, -1));
end;

function TModernTimeline.LayoutItems(Draw: Boolean; const HitPoint: TPoint): Integer;
const
  DescriptionFlags = DT_WORDBREAK or DT_NOPREFIX;
var
  Host: TCustomDesignControl;
  Palette: TModernTheme;
  Item: TModernTimelineItem;
  Style: TTextStyle;
  Area, DescriptionArea, ItemArea: TRect;
  TextColor, MutedColor, LineColor, DefaultMarker, MarkerColor, MarkerFill: TColor;
  SelectionFill, SelectionInk, RowText, RowMuted: TColor;
  PPI, Inset, Gap, DotSize, Stroke, LineHeight, TimeWidth: Integer;
  MarkerLeft, MarkerTop, MarkerCenter, TextLeft, TextRight: Integer;
  Row, Index, Y, TextY, NextY, I: Integer;

  function Scale(Value: Integer): Integer;
  begin
    Result := Max(1, MulDiv(Value, PPI, 96));
  end;

begin
  Result := -1;
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;
  Canvas.Font.Assign(Font);
  TextColor := Font.Color;
  MutedColor := Font.Color;
  LineColor := clBtnShadow;
  DefaultMarker := clHighlight;
  SelectionFill := FSelectionColor;
  SelectionInk := FSelectionTextColor;
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    if Draw then PaintModernSurface(Canvas, ClientRect, Palette.SurfaceColor);
    TextColor     := Palette.TextColor;
    MutedColor    := Palette.MutedTextColor;
    LineColor     := Palette.EffectiveDividerColor;
    DefaultMarker := Palette.EffectiveAccentColor;
  end;

  if SelectionFill = clDefault then
  begin
    if Palette <> nil then SelectionFill := Palette.SelectionColor
    else SelectionFill := clHighlight;
  end;
  if SelectionInk = clDefault then
  begin
    if Palette <> nil then SelectionInk := Palette.SelectionTextColor;
    if SelectionInk = clDefault then SelectionInk := ModernContrastColor(SelectionFill);
  end;

  PPI  := 96;
  Host := GetParentDesignControl(Self);
  if Host <> nil then
    PPI   := Host.PixelsPerInch;
  Inset   := Scale(12);
  Gap     := Scale(8);
  DotSize := Scale(10);
  Stroke  := Scale(2);
  LineHeight := Max(DotSize, Canvas.TextHeight('Mg'));
  TimeWidth := 0;
  for I := 0 to FItems.Count - 1 do
    if FItems[I].TimeText <> '' then
      TimeWidth := Max(TimeWidth, Canvas.TextWidth(FItems[I].TimeText));
  TimeWidth     := Min(TimeWidth, ClientWidth div 3);
  MarkerLeft    := Inset;
  if TimeWidth > 0 then
    Inc(MarkerLeft, TimeWidth + Gap);
  MarkerCenter := MarkerLeft + DotSize div 2;
  TextLeft     := MarkerLeft + DotSize + Gap;
  TextRight    := ClientWidth - Inset;
  if TextLeft >= TextRight then
    Exit;

  Style := Canvas.TextStyle;
  Style.SingleLine := True;
  Style.Layout := tlCenter;
  Style.Clipping := True;
  Style.ShowPrefix := False;
  Style.Opaque := False;
  Style.EndEllipsis := True;
  Y     := Inset;
  for Row := 0 to FItems.Count - 1 do
  begin
    if Y >= ClientHeight then
      Break;
    Index := Row;
    if FReverse then
      Index   := FItems.Count - 1 - Row;
    Item      := FItems[Index];
    MarkerTop := Y + (LineHeight - DotSize) div 2;
    TextY := Y + Ord(Item.Title <> '') * LineHeight;
    DescriptionArea := Rect(TextLeft, TextY, TextRight, TextY);
    if Item.Description <> '' then
      DrawText(Canvas.Handle, PChar(Item.Description), Length(Item.Description),
        DescriptionArea, DescriptionFlags or DT_CALCRECT);
    NextY := Max(Y + LineHeight, DescriptionArea.Bottom) + Scale(14);
    ItemArea := Rect(Inset div 2, Y, ClientWidth - Inset div 2,
      Min(ClientHeight, NextY - Scale(7)));
    if not Draw then
    begin
      if PtInRect(ItemArea, HitPoint) then Exit(Index);
      Y := NextY;
      Continue;
    end;
    RowText := TextColor;
    RowMuted := MutedColor;
    if FShowSelection and (Item.ID = FSelectedID) then
    begin
      PaintModernSurface(Canvas, ItemArea, SelectionFill);
      RowText := SelectionInk;
      RowMuted := SelectionInk;
    end;
    MarkerColor := Item.MarkerColor;
    if MarkerColor = clDefault then
      MarkerColor := DefaultMarker;
    MarkerFill    := clNone;
    if Item.Filled then
      MarkerFill := MarkerColor;
    if (Row > 0) and (MarkerTop > Y) then
      PaintModernSurface(Canvas, Rect(MarkerCenter - Stroke div 2, Y,
        MarkerCenter - Stroke div 2 + Stroke, MarkerTop), LineColor);
    DrawModernCircle(Canvas, Rect(MarkerLeft, MarkerTop, MarkerLeft + DotSize, MarkerTop + DotSize),
      Stroke, MarkerColor, MarkerFill, clNone, 0, 0,
      GetCanvasScaleFactor);

    Canvas.Brush.Style := bsClear;
    if (TimeWidth > 0) and (Item.TimeText <> '') then
    begin
      Canvas.Font.Color := RowMuted;
      Style.Alignment   := taRightJustify;
      Canvas.TextRect(Rect(Inset, Y, Inset + TimeWidth, Y + LineHeight),
        Inset, Y, Item.TimeText, Style);
    end;

    if Item.Title <> '' then
    begin
      Canvas.Font.Color := RowText;
      Canvas.Font.Style := Font.Style + [fsBold];
      Style.Alignment   := taLeftJustify;
      Canvas.TextRect(Rect(TextLeft, Y, TextRight, Y + LineHeight),
        TextLeft, Y, Item.Title, Style);
      Canvas.Font.Style := Font.Style;
    end;
    if Item.Description <> '' then
    begin
      Canvas.Font.Color := RowMuted;
      Area := DescriptionArea;
      Area.Right := TextRight;
      Area.Bottom := Min(Area.Bottom, ClientHeight);
      if Area.Top < Area.Bottom then
        DrawText(Canvas.Handle, PChar(Item.Description), Length(Item.Description),
          Area, DescriptionFlags);
    end;

    if (Row < FItems.Count - 1) and (MarkerTop + DotSize < ClientHeight) then
    begin
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := LineColor;
      Canvas.FillRect(Rect(MarkerCenter - Stroke div 2, MarkerTop + DotSize, MarkerCenter -
        Stroke div 2 + Stroke, Min(ClientHeight, NextY + (LineHeight - DotSize) div 2)));
    end;
    Y := NextY;
  end;
end;

end.
