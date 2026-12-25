unit ModernGroupBox;

{$mode objfpc}{$H+}

interface

uses Classes, Types, Controls, Graphics, ModernPanel;

type
  TModernGroupBox = class(TModernPanel)
  private
    FHeaderColor: TColor;
    FHeaderFont: TFont;
    FCustomHeaderFont, FUpdatingHeaderFont: Boolean;
    procedure SetHeaderColor(AValue: TColor);
    procedure SetHeaderFont(AValue: TFont);
    function StoreHeaderFont: Boolean;
    procedure SyncHeaderFont;
    procedure HeaderFontChanged(Sender: TObject);
    procedure KeepChildBelowCaption(Sender: TObject);
    procedure KeepChildrenBelowCaption;
  protected
    function GetSurfaceHeader(out Bottom: Integer; out Fill: TColor): Boolean; override;
    function HeaderDividerVisible: Boolean; virtual;
    function HeaderTextColor: TColor;
    function HeaderBounds: TRect; virtual;
    function HeaderCaptionBounds: TRect; virtual;
    function ProtectContentBorder: Boolean; virtual;
    function ChildTopLimit: Integer; virtual;
    function HeaderPixels: Integer; virtual;
    procedure Loaded; override;
    procedure Resize; override;
    procedure SurfaceLayoutChanged; override;
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure Paint; override;
    procedure TextChanged; override;
    procedure FontChanged(Sender: TObject); override;
    procedure HeaderChanged; virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure InsertControl(AControl: TControl; Index: Integer); override;
    procedure RemoveControl(AControl: TControl); override;
  published
    property Caption;
    property HeaderColor: TColor read FHeaderColor write SetHeaderColor default clDefault;
    property HeaderFont: TFont read FHeaderFont write SetHeaderFont stored StoreHeaderFont;
  end;

implementation

uses Math, SysUtils, LCLType, ModernButton, ModernThemeManager;

constructor TModernGroupBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FHeaderColor := clDefault;
  FHeaderFont := TFont.Create;
  FHeaderFont.OnChange := @HeaderFontChanged;
  SyncHeaderFont;
end;

destructor TModernGroupBox.Destroy;
begin
  FreeAndNil(FHeaderFont);
  inherited Destroy;
end;

procedure TModernGroupBox.SetHeaderColor(AValue: TColor);
begin
  if FHeaderColor = AValue then Exit;
  FHeaderColor := AValue;
  Invalidate;
end;

procedure TModernGroupBox.SetHeaderFont(AValue: TFont);
begin
  if AValue <> nil then
    FHeaderFont.Assign(AValue)
  else if FCustomHeaderFont then
  begin
    FCustomHeaderFont := False;
    SyncHeaderFont;
    HeaderChanged;
  end;
end;

function TModernGroupBox.StoreHeaderFont: Boolean;
begin
  Result := FCustomHeaderFont;
end;

procedure TModernGroupBox.SyncHeaderFont;
begin
  if FHeaderFont = nil then Exit;
  FUpdatingHeaderFont := True;
  try
    if FCustomHeaderFont then
      FHeaderFont.PixelsPerInch := Font.PixelsPerInch
    else
    begin
      FHeaderFont.Assign(Font);
      FHeaderFont.Style := FHeaderFont.Style + [fsBold];
      FHeaderFont.Color := clDefault;
    end;
  finally
    FUpdatingHeaderFont := False;
  end;
end;

procedure TModernGroupBox.HeaderFontChanged(Sender: TObject);
begin
  if FUpdatingHeaderFont or (csDestroying in ComponentState) then Exit;
  FCustomHeaderFont := True;
  if not (csLoading in ComponentState) then HeaderChanged;
end;

function TModernGroupBox.HeaderPixels: Integer;
var
  FontHeight: Integer;
begin
  FontHeight := Abs(Font.Height);
  if FHeaderFont <> nil then FontHeight := Abs(FHeaderFont.Height);
  Result := Max(Scale96ToFont(36), FontHeight + Scale96ToFont(8));
end;

function TModernGroupBox.GetSurfaceHeader(out Bottom: Integer; out Fill: TColor): Boolean;
begin
  Fill := FHeaderColor;
  Result := (Fill <> clDefault) and (Fill <> clNone);
  if Result then Bottom := HeaderBounds.Bottom;
end;

function TModernGroupBox.HeaderDividerVisible: Boolean;
begin
  Result := True;
end;

function TModernGroupBox.HeaderTextColor: TColor;
var
  Theme: TModernTheme;
begin
  if not IsEnabled then Exit(clGrayText);
  if (FHeaderFont <> nil) and (FHeaderFont.Color <> clDefault) then Exit(FHeaderFont.Color);
  Theme := Palette;
  if Theme <> nil then Exit(Theme.TextColor);
  Result := Font.Color;
end;

function TModernGroupBox.HeaderBounds: TRect;
begin
  Result := ClientRect;
  inherited AdjustClientRect(Result);
  Result.Bottom := Min(Result.Bottom, Result.Top + HeaderPixels);
end;

function TModernGroupBox.HeaderCaptionBounds: TRect;
begin
  Result := HeaderBounds;
end;

function TModernGroupBox.ProtectContentBorder: Boolean;
begin
  Result := True;
end;

procedure TModernGroupBox.AdjustClientRect(var ARect: TRect);
var
  Edges: TModernPanelEdges;
  Stroke, Radius, HeaderHeight, BottomInset: Integer;
begin
  inherited AdjustClientRect(ARect);
  HeaderHeight := HeaderPixels;
  if ProtectContentBorder then
  begin
    Edges := VisibleBorderEdges;
    Stroke := Max(1, Scale96ToFont(1));
    if mpeLeft in Edges then ARect.Left := Min(ARect.Right, ARect.Left + Stroke);
    if mpeRight in Edges then ARect.Right := Max(ARect.Left, ARect.Right - Stroke);
    if mpeBottom in Edges then
    begin
      BottomInset := Stroke;
      if RoundedCorners then
      begin
        Radius := Min(Scale96ToFont(CornerRadius), Max(0, Min(ARect.Width, ARect.Height) div 2));
        if Corners * [mcBottomLeft, mcBottomRight] <> [] then
          BottomInset := Max(BottomInset, Radius);
        if Corners * [mcTopLeft, mcTopRight] <> [] then
          HeaderHeight := Max(HeaderHeight, Radius);
      end;
      ARect.Bottom := Max(ARect.Top, ARect.Bottom - BottomInset);
    end;
  end;
  ARect.Top := Min(ARect.Bottom, ARect.Top + HeaderHeight);
end;

function TModernGroupBox.ChildTopLimit: Integer;
begin
  Result := HeaderBounds.Bottom;
end;

procedure TModernGroupBox.KeepChildBelowCaption(Sender: TObject);
var
  Child: TControl;
  Area: TRect;
  NewLeft, NewTop, NewWidth, NewHeight: Integer;
begin
  if [csLoading, csDestroying] * ComponentState <> [] then
    Exit;
  Child := TControl(Sender);
  if (Child.Parent <> Self) or (Child.Align <> alNone) or
    ([csLoading, csDestroying] * Child.ComponentState <> []) then Exit;
  NewWidth := Child.Width;
  NewHeight := Child.Height;
  NewLeft := Child.Left;
  NewTop := Max(Child.Top, ChildTopLimit);
  if ProtectContentBorder then
  begin
    Area := ClientRect;
    AdjustClientRect(Area);
    if (Area.Width > 0) and (NewWidth > Area.Width) then
      NewWidth := Max(Area.Width, Child.Constraints.MinWidth);
    if (Area.Height > 0) and (NewHeight > Area.Height) then
      NewHeight := Max(Area.Height, Child.Constraints.MinHeight);
    NewLeft := EnsureRange(NewLeft, Area.Left, Max(Area.Left, Area.Right - NewWidth));
    NewTop := EnsureRange(NewTop, Area.Top, Max(Area.Top, Area.Bottom - NewHeight));
  end;
  if (NewLeft <> Child.Left) or (NewTop <> Child.Top) or
    (NewWidth <> Child.Width) or (NewHeight <> Child.Height) then
    Child.SetBounds(NewLeft, NewTop, NewWidth, NewHeight);
end;

procedure TModernGroupBox.KeepChildrenBelowCaption;
var
  I: Integer;
begin
  for I := ControlCount - 1 downto 0 do
    if I < ControlCount then
      KeepChildBelowCaption(Controls[I]);
end;

procedure TModernGroupBox.InsertControl(AControl: TControl; Index: Integer);
begin
  inherited InsertControl(AControl, Index);
  if AControl.Parent = Self then
  begin
    AControl.AddHandlerOnChangeBounds(@KeepChildBelowCaption);
    if not (csLoading in AControl.ComponentState) then
      KeepChildBelowCaption(AControl);
  end;
end;

procedure TModernGroupBox.RemoveControl(AControl: TControl);
begin
  AControl.RemoveHandlerOnChangeBounds(@KeepChildBelowCaption);
  inherited RemoveControl(AControl);
end;

procedure TModernGroupBox.Loaded;
begin
  SyncHeaderFont;
  inherited Loaded;
  KeepChildrenBelowCaption;
end;

procedure TModernGroupBox.Resize;
begin
  inherited Resize;
  KeepChildrenBelowCaption;
end;

procedure TModernGroupBox.SurfaceLayoutChanged;
begin
  inherited SurfaceLayoutChanged;
  KeepChildrenBelowCaption;
end;

procedure TModernGroupBox.HeaderChanged;
begin
  InvalidatePreferredSize;
  DoAdjustClientRectChange;
  Realign;
  KeepChildrenBelowCaption;
  Invalidate;
end;

procedure TModernGroupBox.TextChanged;
begin
  inherited TextChanged;
  HeaderChanged;
end;

procedure TModernGroupBox.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  SyncHeaderFont;
  HeaderChanged;
end;

procedure TModernGroupBox.Paint;
var
  Area, Divider: TRect;
  Style: TTextStyle;
  Theme: TModernTheme;
begin
  inherited Paint;
  Area := HeaderBounds;
  if HeaderDividerVisible and not IsRectEmpty(Area) then
  begin
    Divider := Area;
    Divider.Top := Max(Divider.Top, Divider.Bottom - Max(1, Scale96ToFont(1)));
    Theme := Palette;
    if Theme <> nil then Canvas.Brush.Color := Theme.EffectiveDividerColor
    else Canvas.Brush.Color := clBtnShadow;
    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(Divider);
  end;
  if (Caption = '') or (FHeaderFont = nil) then Exit;
  Area := HeaderCaptionBounds;
  InflateRect(Area, -Scale96ToFont(12), 0);
  if IsRectEmpty(Area) then Exit;
  Canvas.Font.Assign(FHeaderFont);
  Canvas.Font.Color := HeaderTextColor;
  Style := Canvas.TextStyle;
  Style.Alignment := taLeftJustify;
  Style.RightToLeft := UseRightToLeftReading;
  if UseRightToLeftAlignment then Style.Alignment := taRightJustify;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.EndEllipsis := True;
  Style.Opaque := False;
  Canvas.TextRect(Area, Area.Left, Area.Top, Caption, Style);
end;

end.
