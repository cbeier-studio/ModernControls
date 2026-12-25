unit ModernStepper;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, ModernThemeManager;

type
  TModernStepperOrientation = (msoHorizontal, msoVertical);

  TModernStepperItem = class(TCollectionItem)
  private
    FCaption: string;
    FMarker: string;
    procedure SetCaption(const Value: string);
    procedure SetMarker(const Value: string);
  protected
    function GetDisplayName: string; override;
  public
    procedure Assign(Source: TPersistent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property Marker: string read FMarker write SetMarker;
  end;

  TModernStepperItems = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TModernStepperItem;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    function Add: TModernStepperItem;
    property Items[Index: Integer]: TModernStepperItem read GetItem; default;
  end;

  TModernStepper = class(TCustomControl)
  private
    FItems: TModernStepperItems;
    FCurrentStep: Integer;
    FOrientation: TModernStepperOrientation;
    FThemeBinding: TModernControlTheme;
    procedure SetItems(Value: TModernStepperItems);
    procedure SetCurrentStep(Value: Integer);
    procedure SetOrientation(Value: TModernStepperOrientation);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Align;
    property Anchors;
    property BorderSpacing;
    property Color;
    property Constraints;
    property Enabled;
    property Font;
    property Hint;
    property Items: TModernStepperItems read FItems write SetItems;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property CurrentStep: Integer read FCurrentStep write SetCurrentStep default -1;
    property Orientation: TModernStepperOrientation read FOrientation write SetOrientation default msoHorizontal;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property Visible;
    property OnChangeBounds;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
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
  ModernButton, Forms, Math, SysUtils, LCLType;

procedure TModernStepperItem.Assign(Source: TPersistent);
var
  Item: TModernStepperItem;
begin
  if Source is TModernStepperItem then
  begin
    Item     := TModernStepperItem(Source);
    FCaption := Item.Caption;
    FMarker  := Item.Marker;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;

function TModernStepperItem.GetDisplayName: string;
begin
  Result := Caption;
  if Result = '' then
    Result := inherited GetDisplayName;
end;

procedure TModernStepperItem.SetCaption(const Value: string);
begin
  if Value = FCaption then
    Exit;
  FCaption := Value;
  Changed(False);
end;

procedure TModernStepperItem.SetMarker(const Value: string);
begin
  if Value = FMarker then
    Exit;
  FMarker := Value;
  Changed(False);
end;

function TModernStepperItems.Add: TModernStepperItem;
begin
  Result := TModernStepperItem(inherited Add);
end;

function TModernStepperItems.GetItem(Index: Integer): TModernStepperItem;
begin
  Result := TModernStepperItem(inherited Items[Index]);
end;

procedure TModernStepperItems.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if not (csDestroying in TModernStepper(GetOwner).ComponentState) then
    TModernStepper(GetOwner).Invalidate;
end;

class function TModernStepper.GetControlClassDefaultSize: TSize;
begin
  Result := Size(360, 64);
end;

constructor TModernStepper.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FItems  := TModernStepperItems.Create(Self, TModernStepperItem);
  FCurrentStep := -1;
  Color   := clDefault;
  ParentColor := True;
  TabStop := False;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

destructor TModernStepper.Destroy;
begin
  FreeAndNil(FItems);
  inherited Destroy;
end;

procedure TModernStepper.SetItems(Value: TModernStepperItems);
begin
  if Value <> FItems then
    FItems.Assign(Value);
end;

procedure TModernStepper.SetCurrentStep(Value: Integer);
begin
  Value := Max(-1, Value);
  if Value = FCurrentStep then
    Exit;
  FCurrentStep := Value;
  Invalidate;
end;

procedure TModernStepper.SetOrientation(Value: TModernStepperOrientation);
begin
  if Value = FOrientation then
    Exit;
  FOrientation := Value;
  Invalidate;
end;

function TModernStepper.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernStepper.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

procedure TModernStepper.Paint;
var
  Palette: TModernTheme;
  DesignControl: TCustomDesignControl;
  Accent, Track, Surface, TextColor, Muted, MarkerFill, MarkerStroke: TColor;
  Style: TTextStyle;
  Axis, I, StartPos, EndPos, Center, Previous, X, Y: Integer;
  PPI, Diameter, Padding, Stroke, MarkerTop, TextHeight: Integer;
  Marker, LabelText: string;
  MarkerRect, LabelRect: TRect;
  Horizontal: Boolean;

  function Boundary(Index: Integer): Integer;
  begin
    Result := Int64(Index) * Axis div Items.Count;
  end;

begin
  if (ClientWidth < 1) or (ClientHeight < 1) then
    Exit;
  if Color <> clNone then
  begin
    if ParentColor and (Parent <> nil) then
      PaintModernSurface(Canvas, ClientRect, ModernParentSurfaceColor(Self))
    else
      PaintModernSurface(Canvas, ClientRect, GetRGBColorResolvingParent);
  end;
  if (Items = nil) or (Items.Count = 0) then
    Exit;

  Canvas.Font.Assign(Font);
  Accent    := clHighlight;
  Track     := clBtnShadow;
  Surface   := clWindow;
  TextColor := Canvas.Font.Color;
  Muted     := clGrayText;
  Palette   := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    Accent    := Palette.EffectiveAccentColor;
    Track     := Palette.EffectiveDividerColor;
    Surface   := Palette.SurfaceColor;
    TextColor := Palette.TextColor;
    Muted     := Palette.MutedTextColor;
  end;
  if not Enabled then
    Accent := Track;

  PPI := 96;
  DesignControl := GetParentDesignControl(Self);
  if DesignControl <> nil then
    PPI      := DesignControl.PixelsPerInch;
  Padding    := Max(1, MulDiv(6, PPI, 96));
  Stroke     := Max(1, MulDiv(2, PPI, 96));
  TextHeight := Canvas.TextHeight('Ag');
  Horizontal := Orientation = msoHorizontal;
  if Horizontal then
    Axis := ClientWidth
  else
    Axis := ClientHeight;
  Diameter := Min(MulDiv(26, PPI, 96), Axis div Items.Count - Max(1, MulDiv(2, PPI, 96)));
  if Horizontal then
    Diameter := Min(Diameter, ClientHeight - Padding)
  else
    Diameter := Min(Diameter, ClientWidth - Padding);
  if Diameter < 1 then
    Exit;
  Stroke := Min(Stroke, Diameter);

  MarkerTop := Max(0, (ClientHeight - Diameter - Padding - TextHeight) div 2);
  Style     := Canvas.TextStyle;
  Style.Alignment := taCenter;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.EndEllipsis := True;
  Style.Clipping := True;

  Canvas.Brush.Style := bsSolid;
  Previous := Boundary(1) div 2;
  for I := 1 to Items.Count - 1 do
  begin
    Center := (Boundary(I) + Boundary(I + 1)) div 2;
    Canvas.Brush.Color := Track;
    if I <= CurrentStep then
      Canvas.Brush.Color := Accent;
    if Horizontal then
    begin
      Y := MarkerTop + (Diameter - Stroke) div 2;
      Canvas.FillRect(Rect(Previous, Y, Center, Y + Stroke));
    end
    else
    begin
      X := Padding + (Diameter - Stroke) div 2;
      Canvas.FillRect(Rect(X, Previous, X + Stroke, Center));
    end;
    Previous := Center;
  end;

  for I := 0 to Items.Count - 1 do
  begin
    StartPos := Boundary(I);
    EndPos   := Boundary(I + 1);
    Center   := (StartPos + EndPos) div 2;
    if Horizontal then
    begin
      X := Center - Diameter div 2;
      Y := MarkerTop;
      LabelRect := Rect(StartPos + 1, Y + Diameter + Padding, EndPos - 1, ClientHeight);
    end
    else
    begin
      X := Padding;
      Y := Center - Diameter div 2;
      LabelRect := Rect(X + Diameter + Padding, StartPos, ClientWidth - Padding, EndPos);
    end;
    MarkerRect   := Rect(X, Y, X + Diameter, Y + Diameter);
    MarkerStroke := Track;
    MarkerFill   := Surface;
    if I <= CurrentStep then
      MarkerStroke := Accent;
    if I < CurrentStep then
      MarkerFill := Accent;
    DrawModernCircle(Canvas, MarkerRect, Max(1, MulDiv(1, PPI, 96)),
      MarkerStroke, MarkerFill, clNone, 0, 0, GetCanvasScaleFactor);
    if (I = CurrentStep) and (Diameter > 2 * Stroke + 2) then
    begin
      InflateRect(MarkerRect, -Stroke, -Stroke);
      DrawModernCircle(Canvas, MarkerRect, Max(1, MulDiv(1, PPI, 96)),
        MarkerStroke, MarkerFill, clNone, 0, 0, GetCanvasScaleFactor);
      MarkerRect := Rect(X, Y, X + Diameter, Y + Diameter);
    end;

    Marker := Items[I].Marker;
    if Marker = '' then
      if I < CurrentStep then
        Marker := '✓'
      else
        Marker := IntToStr(I + 1);
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Color := TextColor;
    if (I < CurrentStep) and Enabled then
    begin
      Canvas.Font.Color := clHighlightText;
      if Palette <> nil then
        Canvas.Font.Color := Palette.EffectiveOnAccentColor;
    end
    else
    if I < CurrentStep then
    begin
      // Choose a contrasting foreground for the theme's filled marker.
      if (299 * Red(ColorToRGB(Accent)) + 587 * Green(ColorToRGB(Accent)) + 114 * Blue(ColorToRGB(Accent))) >=
        128000 then
        Canvas.Font.Color := clBlack
      else
        Canvas.Font.Color := clWhite;
    end;
    Style.Alignment := taCenter;
    Canvas.TextRect(MarkerRect, X, Y, Marker, Style);

    LabelText := Items[I].Caption;
    Canvas.Font.Color := Muted;
    Canvas.Font.Style := Font.Style;
    if Enabled and (I <= CurrentStep) then
      Canvas.Font.Color := TextColor;
    if I = CurrentStep then
      Canvas.Font.Style := Font.Style + [fsBold];
    if not Horizontal then
      Style.Alignment := taLeftJustify;
    if (LabelRect.Right > LabelRect.Left) and (LabelRect.Bottom > LabelRect.Top) then
      Canvas.TextRect(LabelRect, LabelRect.Left, LabelRect.Top, LabelText, Style);
    Canvas.Font.Style := Font.Style;
  end;
end;

initialization
  RegisterClass(TModernStepper);

end.
