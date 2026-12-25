unit ModernStatBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, ExtCtrls, Graphics, StdCtrls, Types, ImgList, ModernPanel;

type
  TModernStatBox = class(TModernPanel)
  private
    FLabels: array[0..3] of TModernPanelLabel;
    FIcon: TImage;
    FImages: TCustomImageList;
    FImageLink: TChangeLink;
    FImageIndex: TImageIndex;
    FImageWidth: Integer;
    FListIconVisible: Boolean;
    FActionButton: TModernPanelAction;
    FContentPadding: Integer;
    FTextFonts: TModernPanelTextFonts;
    FOnActionClick: TNotifyEvent;
    procedure SetImages(Value: TCustomImageList);
    procedure SetImageIndex(Value: TImageIndex);
    procedure SetImageWidth(Value: Integer);
    procedure ImagesChanged(Sender: TObject);
    function GetText(Index: Integer): TCaption;
    procedure SetText(Index: Integer; const AValue: TCaption);
    function GetIcon: TPicture;
    procedure SetIcon(AValue: TPicture);
    procedure SetContentPadding(AValue: Integer);
    procedure ContentChanged(Sender: TObject);
    procedure LayoutContent;
    function IconNaturalSize: TSize;
    function HasListIcon: Boolean;
    function GetTextFont(Index: Integer): TFont;
    procedure SetTextFont(Index: Integer; Value: TFont);
    function StoreTextFont(Index: Integer): Boolean;
    procedure TextFontChanged(Sender: TObject);
    procedure ActionClick(Sender: TObject);
  protected
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure Resize; override;
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    procedure ThemeChanged; override;
    procedure FontChanged(Sender: TObject); override;
    procedure Paint; override;
    class function GetControlClassDefaultSize: TSize; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property TitleFont: TFont index 0 read GetTextFont write SetTextFont stored StoreTextFont;
    property SubtitleFont: TFont index 1 read GetTextFont write SetTextFont stored StoreTextFont;
    property ValueFont: TFont index 2 read GetTextFont write SetTextFont stored StoreTextFont;
    property DescriptionFont: TFont index 3 read GetTextFont write SetTextFont stored StoreTextFont;
    property ActionFont: TFont index 4 read GetTextFont write SetTextFont stored StoreTextFont;
    property Title: TCaption index 0 read GetText write SetText;
    property Subtitle: TCaption index 1 read GetText write SetText;
    property Value: TCaption index 2 read GetText write SetText;
    property Description: TCaption index 3 read GetText write SetText;
    property ActionCaption: TCaption index 4 read GetText write SetText;
    property Images: TCustomImageList read FImages write SetImages;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property ImageWidth: Integer read FImageWidth write SetImageWidth default 0;
    property Icon: TPicture read GetIcon write SetIcon;
    property ContentPadding: Integer read FContentPadding write SetContentPadding default 16;
    property OnActionClick: TNotifyEvent read FOnActionClick write FOnActionClick;
  end;

implementation

uses
  SysUtils, Math, ModernThemeManager;

constructor TModernStatBox.Create(AOwner: TComponent);
var
  LabelControl: TModernPanelLabel;
  I: Integer;
begin
  inherited Create(AOwner);
  ControlStyle    := ControlStyle - [csAcceptsControls];
  FContentPadding := 16;
  FImageIndex     := -1;
  FImageLink      := TChangeLink.Create;
  FImageLink.OnChange := @ImagesChanged;
  for I := Low(FLabels) to High(FLabels) do
  begin
    LabelControl := TModernPanelLabel.Create(Self);
    FLabels[I]   := LabelControl;
    LabelControl.ControlStyle := LabelControl.ControlStyle + [csNoDesignSelectable];
    LabelControl.AutoSize := False;
    LabelControl.Transparent := True;
    LabelControl.ShowAccelChar := False;
    LabelControl.Parent := Self;
  end;
  FLabels[1].Muted := True;
  FLabels[3].Muted := True;
  FLabels[3].WordWrap := True;
  FIcon := TImage.Create(Self);
  FIcon.ControlStyle := FIcon.ControlStyle + [csNoDesignSelectable];
  FIcon.Stretch := True;
  FIcon.Proportional := True;
  FIcon.Center := True;
  FIcon.Parent := Self;
  FIcon.OnPictureChanged := @ContentChanged;

  FActionButton := TModernPanelAction.Create(Self);
  FActionButton.ControlStyle := FActionButton.ControlStyle + [csNoDesignSelectable];
  FActionButton.Parent := Self;
  FActionButton.Button.OnClick := @ActionClick;
  FTextFonts    := TModernPanelTextFonts.Create(Self, @TextFontChanged);
  FTextFonts.Add(FLabels[0], True);
  FTextFonts.Add(FLabels[1]);
  FTextFonts.Add(FLabels[2], True, 0, mtsKpiValue);
  FTextFonts.Add(FLabels[3], False, -2);
  FTextFonts.Add(FActionButton);
  FTextFonts.Apply;
  LayoutContent;
end;

destructor TModernStatBox.Destroy;
begin
  SetImages(nil);
  FImageLink.Free;
  FreeAndNil(FTextFonts);
  inherited Destroy;
end;

procedure TModernStatBox.SetImages(Value: TCustomImageList);
begin
  if FImages = Value then
    Exit;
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
  ImagesChanged(Self);
end;

procedure TModernStatBox.SetImageIndex(Value: TImageIndex);
begin
  Value := Max(-1, Value);
  if Value = FImageIndex then
    Exit;
  FImageIndex := Value;
  ImagesChanged(Self);
end;

procedure TModernStatBox.SetImageWidth(Value: Integer);
begin
  Value := Max(0, Value);
  if Value = FImageWidth then
    Exit;
  FImageWidth := Value;
  ImagesChanged(Self);
end;

procedure TModernStatBox.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FImages) then
    SetImages(nil);
end;

procedure TModernStatBox.ImagesChanged(Sender: TObject);
begin
  if (FTextFonts = nil) or ([csLoading, csDestroying] * ComponentState <> []) then
    Exit;
  InvalidatePreferredSize;
  if AutoSize then
    AdjustSize;
  LayoutContent;
  Invalidate;
end;

class function TModernStatBox.GetControlClassDefaultSize: TSize;
begin
  Result := Size(288, 208);
end;

function TModernStatBox.GetText(Index: Integer): TCaption;
begin
  if Index = 4 then
    Result := FActionButton.Caption
  else
    Result := FLabels[Index].Caption;
end;

procedure TModernStatBox.SetText(Index: Integer; const AValue: TCaption);
begin
  if GetText(Index) = AValue then
    Exit;
  if Index = 4 then
    FActionButton.Caption  := AValue
  else
    FLabels[Index].Caption := AValue;
  ContentChanged(Self);
end;

function TModernStatBox.GetIcon: TPicture;
begin
  Result := FIcon.Picture;
end;

procedure TModernStatBox.SetIcon(AValue: TPicture);
begin
  FIcon.Picture.Assign(AValue);
end;

procedure TModernStatBox.SetContentPadding(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FContentPadding = AValue then
    Exit;
  FContentPadding := AValue;
  ContentChanged(Self);
end;

procedure TModernStatBox.ContentChanged(Sender: TObject);
begin
  ImagesChanged(Sender);
end;

procedure TModernStatBox.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  // Constructor-owned controls are restored from the published content properties.
  for I := 0 to ControlCount - 1 do
    if (Controls[I].Owner = Root) and not ((Root = Self) and (csNoDesignSelectable in
      Controls[I].ControlStyle)) then
      Proc(Controls[I]);
end;

procedure TModernStatBox.Loaded;
begin
  inherited Loaded;
  ContentChanged(Self);
end;

procedure TModernStatBox.AdjustClientRect(var ARect: TRect);
begin
  inherited AdjustClientRect(ARect);
  InflateRect(ARect, -Scale96ToFont(FContentPadding), -Scale96ToFont(FContentPadding));
end;

procedure TModernStatBox.Resize;
begin
  LayoutContent;
  inherited Resize;
end;

procedure TModernStatBox.ThemeChanged;
begin
  inherited ThemeChanged;
  if FTextFonts <> nil then
  begin
    FTextFonts.Apply;
    ContentChanged(Self);
  end;
end;

procedure TModernStatBox.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  if FTextFonts <> nil then
    FTextFonts.Apply;
  ContentChanged(Self);
end;

function TModernStatBox.GetTextFont(Index: Integer): TFont;
begin
  Result := FTextFonts.GetFont(Index);
end;

procedure TModernStatBox.SetTextFont(Index: Integer; Value: TFont);
begin
  FTextFonts.SetFont(Index, Value);
end;

function TModernStatBox.StoreTextFont(Index: Integer): Boolean;
begin
  Result := FTextFonts.IsCustomized(Index);
end;

procedure TModernStatBox.TextFontChanged(Sender: TObject);
begin
  ContentChanged(Self);
  Invalidate;
end;

function TModernStatBox.HasListIcon: Boolean;
begin
  Result := (FImages <> nil) and (FImageIndex >= 0) and (FImageIndex < FImages.Count);
end;

function TModernStatBox.IconNaturalSize: TSize;
var
  ImageWidthPx: Integer;
begin
  Result := Size(0, 0);
  if HasListIcon then
    Result := FImages.SizeForPPI[0, Font.PixelsPerInch]
  else
  if (FIcon.Picture.Graphic <> nil) and not FIcon.Picture.Graphic.Empty then
    Result := Size(Scale96ToFont(FIcon.Picture.Width), Scale96ToFont(FIcon.Picture.Height));

  if (FImageWidth > 0) and (Result.cx > 0) then
  begin
    ImageWidthPx := Scale96ToFont(FImageWidth);
    Result.cy    := Max(1, Int64(Result.cy) * ImageWidthPx div Result.cx);
    Result.cx    := ImageWidthPx;
  end;
end;

procedure TModernStatBox.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  Content, IconSize, Needed: TSize;
  I, Gap, MinHeight, ButtonWidth, ButtonHeight: Integer;
  Margins: TSize;
begin
  if FTextFonts = nil then
    Exit;
  Gap     := Scale96ToFont(4);
  Content := Size(0, 0);
  for I := Low(FLabels) to High(FLabels) do
  begin
    if FLabels[I].Caption = '' then
      Continue;
    Needed    := FLabels[I].MeasureContent;
    MinHeight := Scale96ToFont(18);
    if I = 2 then
      MinHeight := Scale96ToFont(36);
    if I = High(FLabels) then
      MinHeight := 0;
    if Content.cy > 0 then
      Inc(Content.cy, Gap);
    Inc(Content.cy, Max(MinHeight, Needed.cy));
    Content.cx := Max(Content.cx, Needed.cx);
  end;

  IconSize := IconNaturalSize;
  if (IconSize.cx > 0) and (IconSize.cy > 0) then
  begin
    if Content.cx > 0 then
      Content.cx := Max(Content.cx, Scale96ToFont(64)) + IconSize.cx + 2 * Gap
    else
      Content.cx := IconSize.cx;
    Content.cy := Max(Content.cy, IconSize.cy);
  end;
  if ActionCaption <> '' then
  begin
    FActionButton.GetPreferredSize(ButtonWidth, ButtonHeight);
    Content.cx := Max(Content.cx, Max(Scale96ToFont(80), ButtonWidth));
    Content.cy := Max(Scale96ToFont(48), Content.cy + 2 * Gap) + Max(Scale96ToFont(32), ButtonHeight);
  end;
  Margins := ContentMargins;
  PreferredWidth := Max(1, Content.cx) + Margins.cx;
  PreferredHeight := Max(1, Content.cy) + Margins.cy;
end;

procedure TModernStatBox.LayoutContent;
var
  LeftEdge, Gap, RightEdge, TopEdge, BottomEdge, IconBottom, ImageLimit, TextRight, LabelWidth,
  LabelHeight, ButtonWidth, ButtonHeight, I: Integer;
  LabelControl: TModernPanelLabel;
  HasListImage, IconFits: Boolean;
  IconSize: TSize;
  Area: TRect;
begin
  if (FActionButton = nil) or (csLoading in ComponentState) or (csDestroying in ComponentState) then
    Exit;
  Gap  := Scale96ToFont(4);
  Area := ClientRect;
  AdjustClientRect(Area);
  LeftEdge   := Area.Left;
  RightEdge  := Max(LeftEdge, Area.Right);
  TopEdge    := Area.Top;
  BottomEdge := Max(TopEdge, Area.Bottom);

  DisableAlign;
  try
    FActionButton.GetPreferredSize(ButtonWidth, ButtonHeight);
    ButtonHeight := Max(Scale96ToFont(32), ButtonHeight);
    FActionButton.Visible := (ActionCaption <> '') and (RightEdge > LeftEdge) and
      (BottomEdge - TopEdge >= ButtonHeight + Scale96ToFont(48));
    if FActionButton.Visible then
    begin
      Dec(BottomEdge, ButtonHeight);
      ButtonWidth := Min(RightEdge - LeftEdge, Max(Scale96ToFont(80), ButtonWidth));
      FActionButton.SetBounds(RightEdge - ButtonWidth, BottomEdge,
        ButtonWidth, ButtonHeight);
      Dec(BottomEdge, 2 * Gap);
    end;

    HasListImage := HasListIcon;
    IconSize     := IconNaturalSize;

    ImageLimit := RightEdge - LeftEdge;
    for LabelControl in FLabels do
      if LabelControl.Caption <> '' then
      begin
        Dec(ImageLimit, Scale96ToFont(64) + 2 * Gap);
        Break;
      end;

    IconBottom    := TopEdge;
    IconFits      := (IconSize.cx > 0) and (IconSize.cy > 0) and (IconSize.cx <= ImageLimit) and
      (IconSize.cy <= BottomEdge - TopEdge);
    FListIconVisible := HasListImage and IconFits;
    FIcon.Visible := not HasListImage and IconFits;
    if FListIconVisible or FIcon.Visible then
    begin
      FIcon.SetBounds(RightEdge - IconSize.cx, TopEdge, IconSize.cx, IconSize.cy);
      Inc(IconBottom, IconSize.cy + Gap);
    end;

    for I := Low(FLabels) to High(FLabels) do
    begin
      LabelControl := FLabels[I];
      TextRight    := RightEdge;
      if TopEdge < IconBottom then
        Dec(TextRight, IconSize.cx + 2 * Gap);
      LabelControl.Visible := (LabelControl.Caption <> '') and (TextRight > LeftEdge) and
        (BottomEdge > TopEdge);
      if not LabelControl.Visible then
        Continue;
      if I = High(FLabels) then
        LabelHeight := BottomEdge - TopEdge
      else
      begin
        LabelControl.GetPreferredSize(LabelWidth, LabelHeight);
        if I = 2 then
          LabelHeight := Max(Scale96ToFont(36), LabelHeight)
        else
          LabelHeight := Max(Scale96ToFont(18), LabelHeight);
        LabelHeight := Min(BottomEdge - TopEdge, LabelHeight);
      end;
      LabelControl.SetBounds(LeftEdge, TopEdge, TextRight - LeftEdge, LabelHeight);
      Inc(TopEdge, LabelHeight + Gap);
    end;
  finally
    EnableAlign;
  end;
end;

procedure TModernStatBox.Paint;
var
  Glyph: TScaledImageListResolution;
begin
  inherited Paint;
  if FListIconVisible then
  begin
    Glyph := FImages.ResolutionForPPI[FImageWidth, Font.PixelsPerInch, GetCanvasScaleFactor];
    Glyph.StretchDraw(Canvas, FImageIndex, FIcon.BoundsRect, IsEnabled);
  end;
end;

procedure TModernStatBox.ActionClick(Sender: TObject);
begin
  if Assigned(FOnActionClick) then
    FOnActionClick(Self);
end;

end.
