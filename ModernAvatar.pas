unit ModernAvatar;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, ModernThemeManager;

type
  TModernAvatarShape = (masCircle, masRounded, masSquare);
  TModernAvatarPresence = (mapNone, mapOnline, mapAway, mapBusy, mapOffline);

  TModernAvatar = class(TGraphicControl)
  private
    FPicture: TPicture;
    FInitials: string;
    FShape: TModernAvatarShape;
    FPresence: TModernAvatarPresence;
    FThemeBinding: TModernControlTheme;
    procedure PictureChanged(Sender: TObject);
    procedure SetPicture(Value: TPicture);
    procedure SetInitials(const Value: string);
    procedure SetShape(Value: TModernAvatarShape);
    procedure SetPresence(Value: TModernAvatarPresence);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure PaintPicture(const Area: TRect; Radius: Integer);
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
    property Color default clHighlight;
    property Constraints;
    property Font;
    property ParentFont;
    property Hint;
    property ShowHint;
    property ParentShowHint;
    property DragCursor;
    property DragMode;
    property PopupMenu;
    property Visible;
    property Picture: TPicture read FPicture write SetPicture;
    property Initials: string read FInitials write SetInitials;
    property Shape: TModernAvatarShape read FShape write SetShape default masCircle;
    property Presence: TModernAvatarPresence read FPresence write SetPresence default mapNone;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnMouseWheelHorz;
    property OnMouseWheelLeft;
    property OnMouseWheelRight;
    property OnStartDrag;
    property OnPaint;
    property OnResize;
    property OnChangeBounds;
  end;

implementation

uses
  Forms, Math, FPImage, IntfGraphics, GraphType, ModernButton;

class function TModernAvatar.GetControlClassDefaultSize: TSize;
begin
  Result := Size(48, 48);
end;

constructor TModernAvatar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPicture   := TPicture.Create;
  FPicture.OnChange := @PictureChanged;
  Color      := clHighlight;
  ParentFont := False;
  Font.Color := clHighlightText;
  Font.Style := [fsBold];
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

destructor TModernAvatar.Destroy;
begin
  FPicture.Free;
  inherited Destroy;
end;

procedure TModernAvatar.PictureChanged(Sender: TObject);
begin
  Invalidate;
end;

procedure TModernAvatar.SetPicture(Value: TPicture);
begin
  FPicture.Assign(Value);
end;

procedure TModernAvatar.SetInitials(const Value: string);
begin
  if FInitials = Value then
    Exit;
  FInitials := Value;
  Invalidate;
end;

procedure TModernAvatar.SetShape(Value: TModernAvatarShape);
begin
  if FShape = Value then
    Exit;
  FShape := Value;
  Invalidate;
end;

procedure TModernAvatar.SetPresence(Value: TModernAvatarPresence);
begin
  if FPresence = Value then
    Exit;
  FPresence := Value;
  Invalidate;
end;

function TModernAvatar.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernAvatar.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
end;

procedure TModernAvatar.PaintPicture(const Area: TRect; Radius: Integer);
var
  Source, Masked: TLazIntfImage;
  Raster, OutputBitmap: TBitmap;
  Description: TRawImageDescription;
  Side, Crop, OffsetX, OffsetY, X, Y, SourceX, SourceY: Integer;
  HalfSide, PixelRadius, DX, DY, Coverage: Double;
  Pixel: TFPColor;
begin
  if FPicture.Graphic is TRasterImage then
    Source := TRasterImage(FPicture.Graphic).CreateIntfImage
  else
  begin
    Raster := TBitmap.Create;
    try
      Raster.SetSize(FPicture.Width, FPicture.Height);
      Raster.Canvas.Draw(0, 0, FPicture.Graphic);
      Source := Raster.CreateIntfImage;
    finally
      Raster.Free;
    end;
  end;
  try
    Crop := Min(Source.Width, Source.Height);
    if Crop <= 0 then
      Exit;
    OffsetX  := (Source.Width - Crop) div 2;
    OffsetY  := (Source.Height - Crop) div 2;
    Side     := Max(1, Round((Area.Right - Area.Left) * GetCanvasScaleFactor));
    HalfSide := Side / 2;
    PixelRadius := Radius * Side / (Area.Right - Area.Left);
    {$IFDEF LCLCocoa}
    Description.Init_BPP32_R8G8B8A8_BIO_TTB(Side, Side);
{$ELSE}
    Description.Init_BPP32_B8G8R8A8_BIO_TTB(Side, Side);
    {$ENDIF}
    Masked := TLazIntfImage.Create(0, 0);
    try
      Masked.DataDescription := Description;
      for Y := 0 to Side - 1 do
      begin
        SourceY := OffsetY + Trunc((Y + 0.5) * Crop / Side);
        for X := 0 to Side - 1 do
        begin
          SourceX := OffsetX + Trunc((X + 0.5) * Crop / Side);
          Pixel   := Source.Colors[SourceX, SourceY];
          if Source.Masked[SourceX, SourceY] then
            Pixel.Alpha := 0;
          if PixelRadius > 0 then
          begin
            DX := Max(0, Abs(X + 0.5 - HalfSide) - (HalfSide - PixelRadius));
            DY := Max(0, Abs(Y + 0.5 - HalfSide) - (HalfSide - PixelRadius));
            Coverage := EnsureRange(PixelRadius + 0.5 - Hypot(DX, DY), 0.0, 1.0);
            Pixel.Alpha := Round(Pixel.Alpha * Coverage);
          end;
          if Pixel.Alpha = 0 then
            Pixel := colTransparent;
          Masked.Colors[X, Y] := Pixel;
        end;
      end;
      OutputBitmap := TBitmap.Create;
      try
        OutputBitmap.LoadFromIntfImage(Masked);
        Canvas.StretchDraw(Area, OutputBitmap);
      finally
        OutputBitmap.Free;
      end;
    finally
      Masked.Free;
    end;
  finally
    Source.Free;
  end;
end;

procedure TModernAvatar.Paint;
const
  PresenceColors: array[TModernAvatarPresence] of TColor =
    (clNone, $548610, $00ACF7, $2929C5, $747474);
var
  Side, Radius, DotSize, DotBorder, RoundedRadius, PresenceBorder: Integer;
  Area, Head, Shoulders, Dot: TRect;
  Background, Ink, Surface: TColor;
  Palette: TModernTheme;
  Scale: Double;
  TextSize: TSize;
begin
  Side := Min(ClientWidth, ClientHeight);
  if Side <= 0 then
    Exit;
  Area := Bounds((ClientWidth - Side) div 2, (ClientHeight - Side) div 2, Side, Side);
  RoundedRadius := 8;
  PresenceBorder := 2;
  if GetParentDesignControl(Self) <> nil then
  begin
    RoundedRadius  := Scale96ToForm(RoundedRadius);
    PresenceBorder := Scale96ToForm(PresenceBorder);
  end;
  case FShape of
    masCircle:
      Radius := Side div 2;
    masRounded:
      Radius := Min(Side div 2, RoundedRadius);
    masSquare:
      Radius := 0;
  end;
  Scale   := GetCanvasScaleFactor;
  Background := Color;
  Ink     := Font.Color;
  Surface := clBtnFace;
  if Parent <> nil then
    Surface := Parent.GetRGBColorResolvingParent;
  Palette   := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    Background := Palette.SelectionColor;
    Ink     := Palette.TextColor;
    Surface := Palette.SurfaceColor;
  end;

  DrawModernRoundedRect(Canvas, Area, Radius, 0, Background, clNone, clNone, Scale);
  if (FPicture.Graphic <> nil) and not FPicture.Graphic.Empty then
    PaintPicture(Area, Radius)
  else
  if FInitials <> '' then
  begin
    Canvas.Font.Assign(Font);
    Canvas.Font.Color := Ink;
    Canvas.Font.Height := -Max(1, Side div 3);
    TextSize := Canvas.TextExtent(FInitials);
    while (TextSize.CX > Side * 3 div 4) and (Canvas.Font.Height < -1) do
    begin
      Canvas.Font.Height := Canvas.Font.Height + 1;
      TextSize := Canvas.TextExtent(FInitials);
    end;
    Canvas.Brush.Style := bsClear;
    if (TextSize.CX <= Side) and (TextSize.CY <= Side) then
      Canvas.TextOut(Area.Left + (Side - TextSize.CX) div 2,
        Area.Top + (Side - TextSize.CY) div 2, FInitials);
  end
  else
  if Side >= 8 then
  begin
    Head      := Bounds(Area.Left + Side * 3 div 8, Area.Top + Side div 5, Side div 4, Side div 4);
    Shoulders := Bounds(Area.Left + Side div 4, Area.Top + Side div 2, Side div 2, Side * 3 div 10);
    DrawModernRoundedRect(Canvas, Head, Side div 8, 0, Ink, clNone, clNone, Scale);
    DrawModernRoundedRect(Canvas, Shoulders, Side * 3 div 20, 0, Ink, clNone, clNone, Scale);
  end;

  if (FPresence <> mapNone) and (Side >= 8) then
  begin
    DotSize := Max(4, Side div 3);
    DotBorder := Min(PresenceBorder, Max(1, DotSize div 4));
    Dot := Bounds(Area.Right - DotSize, Area.Bottom - DotSize, DotSize, DotSize);
    DrawModernRoundedRect(Canvas, Dot, DotSize div 2, DotBorder,
      PresenceColors[FPresence], Surface, clNone, Scale);
  end;
  inherited Paint;
end;

end.
