unit ModernStatusBar;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Types, Buttons, ImgList, LMessages, LCLType, Forms,
  ModernThemeManager, ModernBadge;

type
  TModernStatusHintPosition = (mshpMouse, mshpAbovePanel);

  TModernStatusPanelKind = (mspkText, mspkIndicator, mspkProgressBar,
    mspkProgressRing, mspkSlider);

  TModernStatusPanel = class(TCollectionItem)
  private
    FKind: TModernStatusPanelKind;
    FTone: TModernBadgeTone;
    FContentWidth: Integer;
    FMax: Integer;
    FValue: Integer;
    FStep: Integer;
    FIndeterminate, FShowSliderButtons: Boolean;
    FVisual: TControl;
    FOnChange: TNotifyEvent;
    FText: string;
    FHint: string;
    FHintPosition: TModernStatusHintPosition;
    FImageIndex: TImageIndex;
    FLayout: TButtonLayout;
    FAutoSize: Boolean;
    FFont: TFont;
    FParentFont: Boolean;
    FColor: TColor;
    FOnClick: TNotifyEvent;
    FWidth, FMinWidth, FMaxWidth: Integer;
    FSpring: Boolean;
    FAlignment: TAlignment;
    procedure ReleaseVisual;
    procedure SliderChanged(Sender: TObject);
    procedure SetKind(AValue: TModernStatusPanelKind);
    procedure SetTone(AValue: TModernBadgeTone);
    procedure SetContentWidth(AValue: Integer);
    procedure SetMax(AValue: Integer);
    procedure SetValue(AValue: Integer);
    procedure SetStep(AValue: Integer);
    procedure SetShowSliderButtons(AValue: Boolean);
    procedure SetIndeterminate(AValue: Boolean);
    procedure SetHint(const Value: string);
    procedure SetText(const Value: string);
    procedure SetWidth(Value: Integer);
    procedure SetMinWidth(Value: Integer);
    procedure SetMaxWidth(Value: Integer);
    procedure SetSpring(Value: Boolean);
    procedure SetAlignment(Value: TAlignment);
    procedure SetImageIndex(Value: TImageIndex);
    procedure SetLayout(Value: TButtonLayout);
    procedure SetAutoSize(Value: Boolean);
    procedure SetColor(Value: TColor);
    procedure SetFont(Value: TFont);
    procedure SetParentFont(Value: Boolean);
    procedure FontChanged(Sender: TObject);
    function IsFontStored: Boolean;
  protected
    procedure SetCollection(Value: TCollection); override;
    function GetDisplayName: string; override;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
  published
    property Kind: TModernStatusPanelKind read FKind write SetKind default mspkText;
    property Tone: TModernBadgeTone read FTone write SetTone default mbtNeutral;
    property ContentWidth: Integer read FContentWidth write SetContentWidth default 0;
    property Max: Integer read FMax write SetMax default 100;
    property Value: Integer read FValue write SetValue default 0;
    property ShowSliderButtons: Boolean read FShowSliderButtons write SetShowSliderButtons default False;
    property Step: Integer read FStep write SetStep default 1;
    property Indeterminate: Boolean read FIndeterminate write SetIndeterminate default False;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property Text: string read FText write SetText;
    property AutoSize: Boolean read FAutoSize write SetAutoSize default False;
    property Color: TColor read FColor write SetColor default clDefault;
    property Font: TFont read FFont write SetFont stored IsFontStored;
    property ParentFont: Boolean read FParentFont write SetParentFont default True;
    property Hint: string read FHint write SetHint;
    property HintPosition: TModernStatusHintPosition read FHintPosition write FHintPosition default mshpMouse;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    property Layout: TButtonLayout read FLayout write SetLayout default blGlyphLeft;
    property OnClick: TNotifyEvent read FOnClick write FOnClick;
    property Width: Integer read FWidth write SetWidth default 100;
    property MinWidth: Integer read FMinWidth write SetMinWidth default 0;
    property MaxWidth: Integer read FMaxWidth write SetMaxWidth default 0;
    property Spring: Boolean read FSpring write SetSpring default False;
    property Alignment: TAlignment read FAlignment write SetAlignment default taLeftJustify;
  end;

  TModernStatusPanels = class(TOwnedCollection)
  private
    function GetPanel(Index: Integer): TModernStatusPanel;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    function Add: TModernStatusPanel;
    property Items[Index: Integer]: TModernStatusPanel read GetPanel; default;
  end;

  TModernStatusPanelClickEvent = procedure(Sender: TObject;
    Panel: TModernStatusPanel) of object;

  TModernStatusPanelRects = array of TRect;
  TModernStatusBar = class(TCustomControl)
  private
    FOnPanelClick: TModernStatusPanelClickEvent;
    FUpdatingPanels: Boolean;
    FPanels: TModernStatusPanels;
    FImages: TCustomImageList;
    FImagesWidth: Integer;
    FImageLink: TChangeLink;
    FPressedPanelID: Integer;
    FMeasureBitmap: TBitmap;
    FSimplePanel, FSizeGrip: Boolean;
    FSimpleText: string;
    FBorderColor: TColor;
    FSeparatorColor: TColor;
    FPanelPadding: Integer;
    FThemeBinding: TModernControlTheme;
    procedure UpdatePanels;
    procedure FreeVisual(Data: PtrInt);
    procedure UpdateVisual(Panel: TModernStatusPanel; const Area: TRect);
    function MeasureText(Panel: TModernStatusPanel): Integer;
    function PreferredContentWidth(Panel: TModernStatusPanel): Integer;
    function VisualBounds(Panel: TModernStatusPanel; var TextArea: TRect): TRect;
    function InnerPanelBounds(const Area: TRect): TRect;
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure SetPanels(Value: TModernStatusPanels);
    procedure SetImagesWidth(Value: Integer);
    procedure SetImages(Value: TCustomImageList);
    procedure ImagesChanged(Sender: TObject);
    function CurrentPPI: Integer;
    function ScaleMetric(Value, Limit: Integer): Integer;
    function ImageResolution: TScaledImageListResolution;
    procedure SelectPanelFont(Target: TCanvas; Panel: TModernStatusPanel);
    function PanelRects(const Resolution: TScaledImageListResolution): TModernStatusPanelRects;
    function PreferredPanelWidth(Index: Integer; const Resolution: TScaledImageListResolution): Integer;
    function GripWidth: Integer;
    procedure SetSizeGrip(Value: Boolean);
    function PanelAt(const Position: TPoint; out Area: TRect): TModernStatusPanel;
    procedure PositionPanelHint(Info: PHintInfo; const Area: TRect);
    procedure CMHintShow(var Message: TCMHintShow); message CM_HINTSHOW;
    procedure SetSimplePanel(Value: Boolean);
    procedure SetSimpleText(const Value: string);
    procedure SetBorderColor(Value: TColor);
    procedure SetSeparatorColor(Value: TColor);
    procedure SetPanelPadding(Value: Integer);
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure Paint; override;
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Resize; override;
    procedure FontChanged(Sender: TObject); override;
    procedure SetParent(NewParent: TWinControl); override;
    procedure ChangeScale(Multiplier, Divider: Integer); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    function PanelSurfaceColor(Visual: TControl = nil): TColor;
    destructor Destroy; override;
  published
    property SizeGrip: Boolean read FSizeGrip write SetSizeGrip default False;
    property Align default alBottom;
    property Anchors;
    property BorderSpacing;
    property Color default clBtnFace;
    property Constraints;
    property Enabled;
    property Font;
    property ParentColor default False;
    property ParentFont;
    property Hint;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property Visible;
    property Panels: TModernStatusPanels read FPanels write SetPanels;
    property Images: TCustomImageList read FImages write SetImages;
    property ImagesWidth: Integer read FImagesWidth write SetImagesWidth default 0;
    property SimplePanel: Boolean read FSimplePanel write SetSimplePanel default False;
    property SimpleText: string read FSimpleText write SetSimpleText;
    property BorderColor: TColor read FBorderColor write SetBorderColor default clBtnShadow;
    property SeparatorColor: TColor read FSeparatorColor write SetSeparatorColor default clBtnShadow;
    property PanelPadding: Integer read FPanelPadding write SetPanelPadding default 8;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnPanelClick: TModernStatusPanelClickEvent read FOnPanelClick write FOnPanelClick;
    property OnChangeBounds;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
  end;

implementation

uses
  Math, SysUtils, ModernButton, ModernProgressBar, ModernProgressRing, ModernSlider;

type
  TStatusProgressBar = class(TModernProgressBar)
    procedure CMHitTest(var Message: TLMessage); message CM_HITTEST;
  end;

  TStatusProgressRing = class(TModernProgressRing)
    procedure CMHitTest(var Message: TLMessage); message CM_HITTEST;
  end;

procedure TStatusProgressBar.CMHitTest(var Message: TLMessage);
begin
  Message.Result := 0;
end;

procedure TStatusProgressRing.CMHitTest(var Message: TLMessage);
begin
  Message.Result := 0;
end;

constructor TModernStatusPanel.Create(ACollection: TCollection);
begin
  FMax := 100;
  FStep := 1;
  FWidth := 100;
  FImageIndex := -1;
  FColor := clDefault;
  FParentFont := True;
  FFont := TFont.Create;
  FFont.OnChange := @FontChanged;
  inherited Create(ACollection);
end;

destructor TModernStatusPanel.Destroy;
begin
  inherited Destroy;
  FreeAndNil(FFont);
end;

procedure TModernStatusPanel.Assign(Source: TPersistent);
var
  Panel: TModernStatusPanel;
begin
  if Source is TModernStatusPanel then
  begin
    Panel := TModernStatusPanel(Source);
    if Panel = Self then
      Exit;
    if FKind <> Panel.Kind then
      ReleaseVisual;
    FKind := Panel.Kind;
    FTone := Panel.Tone;
    FContentWidth := Panel.ContentWidth;
    FMax := Panel.Max;
    FValue := Panel.Value;
    FStep := Panel.Step;
    FShowSliderButtons := Panel.ShowSliderButtons;
    FIndeterminate := Panel.Indeterminate;
    FOnChange := Panel.OnChange;
    FText      := Panel.Text;
    FWidth     := Panel.Width;
    FMinWidth := Panel.MinWidth;
    FMaxWidth := Panel.MaxWidth;
    FSpring := Panel.Spring;
    FAlignment := Panel.Alignment;
    FHint      := Panel.Hint;
    FHintPosition := Panel.HintPosition;
    FImageIndex := Panel.ImageIndex;
    FLayout    := Panel.Layout;
    FAutoSize  := Panel.AutoSize;
    FColor     := Panel.Color;
    FOnClick   := Panel.OnClick;
    FFont.OnChange := nil;
    try
      FFont.Assign(Panel.Font);
    finally
      FFont.OnChange := @FontChanged;
    end;
    FParentFont := Panel.ParentFont;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;


procedure TModernStatusPanel.SetCollection(Value: TCollection);
begin
  if Collection <> Value then
    ReleaseVisual;
  inherited SetCollection(Value);
end;

procedure TModernStatusPanel.ReleaseVisual;
var
  Visual: TControl;
  Bar: TModernStatusBar;
begin
  Visual := FVisual;
  if Visual = nil then
    Exit;
  FVisual := nil;
  Bar := TModernStatusBar(Visual.Owner);
  if csDestroying in Bar.ComponentState then
    Exit;
  if Visual is TModernSlider then
    TModernSlider(Visual).OnChange := nil;
  Visual.Hide;
  Visual.SetBounds(0, 0, 0, 0);
  // A slider event can remove its own panel while LCL is dispatching input.
  Application.QueueAsyncCall(@Bar.FreeVisual, PtrInt(Visual));
end;

procedure TModernStatusPanel.SliderChanged(Sender: TObject);
begin
  FValue := TModernSlider(Sender).Value;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernStatusPanel.SetKind(AValue: TModernStatusPanelKind);
begin
  if FKind = AValue then
    Exit;
  ReleaseVisual;
  FKind := AValue;
  Changed(False);
end;

procedure TModernStatusPanel.SetTone(AValue: TModernBadgeTone);
begin
  if FTone = AValue then
    Exit;
  FTone := AValue;
  Changed(False);
end;

procedure TModernStatusPanel.SetContentWidth(AValue: Integer);
begin
  AValue := Math.Max(0, AValue);
  if FContentWidth = AValue then
    Exit;
  FContentWidth := AValue;
  Changed(False);
end;

procedure TModernStatusPanel.SetMax(AValue: Integer);
begin
  AValue := Math.Max(1, AValue);
  if FMax = AValue then
    Exit;
  FMax := AValue;
  FValue := Math.Min(FMax, FValue);
  Changed(False);
end;

procedure TModernStatusPanel.SetValue(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 0, FMax);
  if FValue = AValue then
    Exit;
  FValue := AValue;
  Changed(False);
end;

procedure TModernStatusPanel.SetShowSliderButtons(AValue: Boolean);
begin
  if FShowSliderButtons = AValue then Exit;
  FShowSliderButtons := AValue;
  Changed(False);
end;

procedure TModernStatusPanel.SetStep(AValue: Integer);
begin
  AValue := Math.Max(1, AValue);
  if FStep = AValue then
    Exit;
  FStep := AValue;
  Changed(False);
end;

procedure TModernStatusPanel.SetIndeterminate(AValue: Boolean);
begin
  if FIndeterminate = AValue then
    Exit;
  FIndeterminate := AValue;
  Changed(False);
end;

function TModernStatusPanel.GetDisplayName: string;
begin
  Result := FText;
  if Result = '' then
    Result := inherited GetDisplayName;
end;

procedure TModernStatusPanel.SetHint(const Value: string);
begin
  if FHint = Value then
    Exit;
  FHint := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetText(const Value: string);
begin
  if FText = Value then
    Exit;
  FText := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetWidth(Value: Integer);
begin
  Value := Math.Max(0, Value);
  if FWidth = Value then
    Exit;
  FWidth := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetMinWidth(Value: Integer);
begin
  Value := Math.Max(0, Value);
  if FMinWidth = Value then Exit;
  FMinWidth := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetMaxWidth(Value: Integer);
begin
  Value := Math.Max(0, Value);
  if FMaxWidth = Value then Exit;
  FMaxWidth := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetSpring(Value: Boolean);
begin
  if FSpring = Value then Exit;
  FSpring := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetAlignment(Value: TAlignment);
begin
  if FAlignment = Value then
    Exit;
  FAlignment := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetImageIndex(Value: TImageIndex);
begin
  if FImageIndex = Value then
    Exit;
  FImageIndex := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetLayout(Value: TButtonLayout);
begin
  if FLayout = Value then
    Exit;
  FLayout := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetAutoSize(Value: Boolean);
begin
  if FAutoSize = Value then
    Exit;
  FAutoSize := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetColor(Value: TColor);
begin
  if FColor = Value then
    Exit;
  FColor := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetParentFont(Value: Boolean);
begin
  if FParentFont = Value then
    Exit;
  FParentFont := Value;
  Changed(False);
end;

procedure TModernStatusPanel.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
  SetParentFont(False);
end;

procedure TModernStatusPanel.FontChanged(Sender: TObject);
begin
  FParentFont := False;
  Changed(False);
end;

function TModernStatusPanel.IsFontStored: Boolean;
begin
  Result := not FParentFont;
end;

function TModernStatusPanels.GetPanel(Index: Integer): TModernStatusPanel;
begin
  Result := TModernStatusPanel(inherited Items[Index]);
end;

function TModernStatusPanels.Add: TModernStatusPanel;
begin
  Result := TModernStatusPanel(inherited Add);
end;

procedure TModernStatusPanels.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if not (csDestroying in TModernStatusBar(GetOwner).ComponentState) then
    TModernStatusBar(GetOwner).UpdatePanels;
end;

class function TModernStatusBar.GetControlClassDefaultSize: TSize;
begin
  Result := Size(200, 28);
end;

constructor TModernStatusBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPanels := TModernStatusPanels.Create(Self, TModernStatusPanel);
  FPressedPanelID := -1;
  FImageLink := TChangeLink.Create;
  FImageLink.OnChange := @ImagesChanged;
  FBorderColor := clBtnShadow;
  FSeparatorColor := clBtnShadow;
  FPanelPadding := 8;
  ControlStyle := (ControlStyle - [csAcceptsControls]) + [csOpaque, csClickEvents, csCaptureMouse];
  ParentColor := False;
  Color := clBtnFace;
  Align := alBottom;
  SetInitialBounds(0, 0, GetControlClassDefaultSize.CX, GetControlClassDefaultSize.CY);
end;

destructor TModernStatusBar.Destroy;
begin
  Destroying;
  Application.RemoveAsyncCalls(Self);
  SetImages(nil);
  FreeAndNil(FImageLink);
  FreeAndNil(FMeasureBitmap);
  FreeAndNil(FPanels);
  inherited Destroy;
end;

function TModernStatusBar.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernStatusBar.SetThemeManager(Value: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, Value);
  UpdatePanels;
end;

procedure TModernStatusBar.SetPanels(Value: TModernStatusPanels);
begin
  if Value <> FPanels then
    FPanels.Assign(Value);
end;

procedure TModernStatusBar.SetSimplePanel(Value: Boolean);
begin
  if FSimplePanel = Value then
    Exit;
  FSimplePanel    := Value;
  FPressedPanelID := -1;
  UpdatePanels;
end;

procedure TModernStatusBar.SetSimpleText(const Value: string);
begin
  if FSimpleText = Value then
    Exit;
  FSimpleText := Value;
  if FSimplePanel then
    Invalidate;
end;

procedure TModernStatusBar.SetBorderColor(Value: TColor);
begin
  if FBorderColor = Value then
    Exit;
  FBorderColor := Value;
  UpdatePanels;
end;

procedure TModernStatusBar.SetSeparatorColor(Value: TColor);
begin
  if FSeparatorColor = Value then
    Exit;
  FSeparatorColor := Value;
  UpdatePanels;
end;

procedure TModernStatusBar.SetPanelPadding(Value: Integer);
begin
  Value := Math.Max(0, Value);
  if FPanelPadding = Value then
    Exit;
  FPanelPadding := Value;
  UpdatePanels;
end;

procedure TModernStatusBar.SetImages(Value: TCustomImageList);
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

procedure TModernStatusBar.SetImagesWidth(Value: Integer);
begin
  Value := Max(0, Value);
  if FImagesWidth = Value then Exit;
  FImagesWidth := Value;
  ImagesChanged(Self);
end;

procedure TModernStatusBar.ImagesChanged(Sender: TObject);
begin
  if not (csDestroying in ComponentState) then
    UpdatePanels;
end;

procedure TModernStatusBar.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FImages) then
    SetImages(nil);
end;

function TModernStatusBar.CurrentPPI: Integer;
var
  DesignControl: TCustomDesignControl;
begin
  DesignControl := GetParentDesignControl(Self);
  if DesignControl <> nil then
    Result := DesignControl.PixelsPerInch
  else
    Result := 96;
end;

function TModernStatusBar.ScaleMetric(Value, Limit: Integer): Integer;
begin
  Result := Min(Int64(Limit), (Int64(Value) * CurrentPPI + 48) div 96);
end;

function TModernStatusBar.ImageResolution: TScaledImageListResolution;
begin
  Result := Default(TScaledImageListResolution);
  if FImages <> nil then
    Result := FImages.ResolutionForPPI[FImagesWidth, CurrentPPI, GetCanvasScaleFactor];
end;

procedure TModernStatusBar.SelectPanelFont(Target: TCanvas; Panel: TModernStatusPanel);
begin
  if (Panel = nil) or Panel.ParentFont then
    Target.Font.Assign(Font)
  else
  begin
    Target.Font.Assign(Panel.Font);
    Target.Font.PixelsPerInch := CurrentPPI;
  end;
end;

function HasImage(Panel: TModernStatusPanel; const Resolution: TScaledImageListResolution): Boolean;
begin
  Result := Resolution.Valid and (Panel.ImageIndex >= 0) and (Panel.ImageIndex < Resolution.Count);
end;

function TModernStatusBar.MeasureText(Panel: TModernStatusPanel): Integer;
begin
  if Panel.Text = '' then
    Exit(0);
  if FMeasureBitmap = nil then
  begin
    FMeasureBitmap := TBitmap.Create;
    FMeasureBitmap.SetSize(1, 1);
  end;
  SelectPanelFont(FMeasureBitmap.Canvas, Panel);
  try
    Result := FMeasureBitmap.Canvas.TextWidth(Panel.Text);
  except
    on EInvalidOperation do
    begin
      // A headless widgetset can stream and lay out panels without a drawing DC.
      if FMeasureBitmap.Canvas.HandleAllocated then
        raise;
      Result := 0;
    end;
  end;
end;

function TModernStatusBar.PreferredContentWidth(Panel: TModernStatusPanel): Integer;
var
  LogicalWidth: Integer;
begin
  LogicalWidth := Panel.ContentWidth;
  if LogicalWidth = 0 then
    case Panel.Kind of
      mspkIndicator: LogicalWidth := 10;
      mspkProgressRing: LogicalWidth := 20;
      mspkProgressBar, mspkSlider: LogicalWidth := 80;
    end;
  Result := ScaleMetric(LogicalWidth, Width);
end;

function TModernStatusBar.InnerPanelBounds(const Area: TRect): TRect;
var
  Padding, Stroke: Integer;
begin
  Result := Area;
  Stroke := Max(1, ScaleMetric(1, Height));
  if (Result.Left > 0) and (FSeparatorColor <> clNone) then
    Result.Left := Min(Result.Right, Result.Left + Stroke);
  Padding := ScaleMetric(FPanelPadding, (Result.Right - Result.Left) div 2);
  Inc(Result.Left, Padding);
  Dec(Result.Right, Padding);
end;

function TModernStatusBar.VisualBounds(Panel: TModernStatusPanel;
  var TextArea: TRect): TRect;
var
  VisualWidth, VisualHeight, TextWidth, Gap, GroupWidth, Start: Integer;
begin
  if Panel.Kind = mspkSlider then
  begin
    Result := TextArea;
    if (Result.Left > 0) and (FSeparatorColor <> clNone) then
      Result.Left := Min(Result.Right, Result.Left + Max(1, ScaleMetric(1, Height)));
    TextArea := Rect(0, 0, 0, 0);
    Exit;
  end;
  TextArea := InnerPanelBounds(TextArea);
  Result := Rect(0, 0, 0, 0);
  if (TextArea.Right <= TextArea.Left) or (TextArea.Bottom <= TextArea.Top) then
    Exit;
  VisualWidth := Min(PreferredContentWidth(Panel), TextArea.Right - TextArea.Left);
  VisualHeight := TextArea.Bottom - TextArea.Top;
  case Panel.Kind of
    mspkIndicator, mspkProgressRing:
      begin
        VisualWidth := Min(VisualWidth, VisualHeight);
        VisualHeight := VisualWidth;
      end;
    mspkProgressBar: VisualHeight := Min(VisualHeight, ScaleMetric(8, Height));
  end;
  if (Panel.Kind = mspkProgressBar) and (Panel.ContentWidth = 0) then
    VisualWidth := 0;
  Gap := 0;
  if Panel.Text <> '' then
    Gap := ScaleMetric(4, TextArea.Right - TextArea.Left - VisualWidth);
  TextWidth := Min(MeasureText(Panel), TextArea.Right - TextArea.Left - VisualWidth - Gap);
  if (Panel.Kind = mspkProgressBar) and (Panel.ContentWidth = 0) then
    VisualWidth := TextArea.Right - TextArea.Left - Gap - TextWidth;
  GroupWidth := VisualWidth + Gap + TextWidth;
  Start := TextArea.Left;
  case Panel.Alignment of
    taCenter: Inc(Start, (TextArea.Right - TextArea.Left - GroupWidth) div 2);
    taRightJustify: Start := TextArea.Right - GroupWidth;
  end;
  Result := Bounds(Start, TextArea.Top + (TextArea.Bottom - TextArea.Top - VisualHeight) div 2,
    VisualWidth, VisualHeight);
  TextArea.Left := Result.Right + Gap;
  TextArea.Right := TextArea.Left + TextWidth;
end;

function TModernStatusBar.PreferredPanelWidth(Index: Integer; const Resolution: TScaledImageListResolution): Integer;
var
  Panel: TModernStatusPanel;
  ContentWidth: Int64;
begin
  Panel := FPanels[Index];
  if Panel.AutoSize then
  begin
    if Panel.Kind = mspkSlider then
      ContentWidth := PreferredContentWidth(Panel)
    else
    begin
      ContentWidth := MeasureText(Panel);
      if Panel.Kind <> mspkText then
      begin
        Inc(ContentWidth, PreferredContentWidth(Panel));
        if Panel.Text <> '' then
          Inc(ContentWidth, ScaleMetric(4, Width));
      end
      else if HasImage(Panel, Resolution) then
        if Panel.Layout in [blGlyphTop, blGlyphBottom] then
          ContentWidth := Max(ContentWidth, Resolution.Width)
        else
        begin
          Inc(ContentWidth, Resolution.Width);
          if Panel.Text <> '' then
            Inc(ContentWidth, ScaleMetric(4, Width));
        end;
      Inc(ContentWidth, 2 * Int64(ScaleMetric(FPanelPadding, Width div 2)));
    end;
    if (Index > 0) and (FSeparatorColor <> clNone) then
      Inc(ContentWidth, Max(1, ScaleMetric(1, Height)));
    Result := Min(Width, ContentWidth);
  end
  else
    Result := ScaleMetric(Panel.Width, Width);
end;

function TModernStatusBar.GripWidth: Integer;
begin
  Result := 0;
  if FSizeGrip then Result := ScaleMetric(16, Min(ClientWidth, ClientHeight));
end;

procedure TModernStatusBar.SetSizeGrip(Value: Boolean);
begin
  if FSizeGrip = Value then Exit;
  FSizeGrip := Value;
  UpdatePanels;
end;

function TModernStatusBar.PanelRects(const Resolution: TScaledImageListResolution): TModernStatusPanelRects;
type
  TPanelWidth = record
    Minimum, Maximum, Size: Integer;
    Spring: Boolean;
  end;
var
  Widths: array of TPanelWidth;
  Available, Remaining, I, L, H, M, Edge, TopEdge: Integer;
  Used: Int64;
  HasSpring: Boolean;
begin
  Result := nil;
  Available := Max(0, ClientWidth - GripWidth);
  SetLength(Result, FPanels.Count);
  SetLength(Widths, FPanels.Count);
  Remaining := Available;
  HasSpring := False;
  for I := 0 to High(Widths) do
    with Widths[I] do
    begin
      Minimum := ScaleMetric(FPanels[I].MinWidth, Available);
      Maximum := Available;
      if FPanels[I].MaxWidth > 0 then
        Maximum := Max(Minimum, ScaleMetric(FPanels[I].MaxWidth, Available));
      Spring := FPanels[I].Spring;
      HasSpring := HasSpring or Spring;
      if not Spring then
      begin
        Size := EnsureRange(PreferredPanelWidth(I, Resolution), Minimum, Maximum);
        Remaining := Max(0, Remaining - Size);
      end;
    end;
  // Find the largest common spring width that fits after applying individual limits.
  L := 0;
  H := Remaining;
  while HasSpring and (L < H) do
  begin
    M := L + (H - L) div 2 + 1;
    Used := 0;
    for I := 0 to High(Widths) do
      with Widths[I] do
        if Spring then Inc(Used, EnsureRange(M, Minimum, Maximum));
    if Used <= Remaining then L := M else H := M - 1;
  end;
  for I := 0 to High(Widths) do
    with Widths[I] do
      if Spring then
      begin
        Size := EnsureRange(L, Minimum, Maximum);
        Remaining := Max(0, Remaining - Size);
      end;
  Edge := 0;
  TopEdge := 0;
  if FBorderColor <> clNone then TopEdge := Max(1, ScaleMetric(1, Height));
  for I := 0 to High(Widths) do
    with Widths[I] do
    begin
      if Spring and (Size = L) and (Size < Maximum) and (Remaining > 0) then
      begin
        Inc(Size);
        Dec(Remaining);
      end;
      Result[I] := Rect(Edge, TopEdge, Edge + Min(Size, Available - Edge), Height);
      Edge := Result[I].Right;
    end;
end;

function TModernStatusBar.PanelAt(const Position: TPoint; out Area: TRect): TModernStatusPanel;
var
  Areas: TModernStatusPanelRects;
  Index: Integer;
begin
  Result := nil;
  if FSimplePanel or not PtInRect(ClientRect, Position) then Exit;
  Areas := PanelRects(ImageResolution);
  for Index := 0 to High(Areas) do
    if PtInRect(Areas[Index], Position) then
    begin
      Area := Areas[Index];
      Exit(FPanels[Index]);
    end;
end;

procedure TModernStatusBar.PositionPanelHint(Info: PHintInfo; const Area: TRect);
var
  Anchor: TPoint;
  Monitor: TMonitor;
  WorkArea, HintBounds: TRect;
  HintWindow: THintWindow;
  HintClass: THintWindowClass;
  HintWidth, HintHeight, Gap: Integer;
begin
  Anchor  := ClientToScreen(Point(Area.Left + (Area.Right - Area.Left) div 2, Area.Top));
  Monitor := Screen.MonitorFromPoint(Anchor);
  if Monitor = nil then
    Exit;
  WorkArea := Monitor.WorkareaRect;
  if (WorkArea.Right <= WorkArea.Left) or (WorkArea.Bottom <= WorkArea.Top) then
    Exit;

  if (Info^.HintWindowClass <> nil) and Info^.HintWindowClass.InheritsFrom(THintWindow) then
    HintClass := THintWindowClass(Info^.HintWindowClass)
  else
    HintClass := HintWindowClass;
  if Info^.HintMaxWidth > 0 then
    Info^.HintMaxWidth := Min(Info^.HintMaxWidth, WorkArea.Right - WorkArea.Left)
  else
    Info^.HintMaxWidth := WorkArea.Right - WorkArea.Left;

  // Measure with the same hint class and monitor DPI used by the LCL.
  HintWindow := HintClass.Create(nil);
  try
    HintWindow.HintControl := Self;
    HintWindow.BiDiMode := BiDiMode;
    HintWindow.Left := Anchor.X;
    HintWindow.Top := Anchor.Y;
    HintBounds := HintWindow.CalcHintRect(Info^.HintMaxWidth, Info^.HintStr, Info^.HintData);
    HintWidth := HintBounds.Right - HintBounds.Left;
    HintHeight := HintBounds.Bottom - HintBounds.Top;
    Gap := ScaleMetric(4, Height);
    Info^.HintPos.X := EnsureRange(Anchor.X - HintWidth div 2, WorkArea.Left,
      Max(WorkArea.Left, WorkArea.Right - HintWidth));
    Info^.HintPos.Y := Anchor.Y - Gap - HintHeight;
    if Info^.HintPos.Y < WorkArea.Top then
      Info^.HintPos.Y := ClientToScreen(Point(Area.Left, Area.Bottom)).Y + Gap;
    Info^.HintPos.Y   := EnsureRange(Info^.HintPos.Y, WorkArea.Top, Max(WorkArea.Top,
      WorkArea.Bottom - HintHeight));
    if HintWindow.UseRightToLeftAlignment then
      Inc(Info^.HintPos.X, HintWidth);
  finally
    HintWindow.Free;
  end;
end;

procedure TModernStatusBar.CMHintShow(var Message: TCMHintShow);
var
  Panel: TModernStatusPanel;
  Area: TRect;
  AbovePanel: Boolean;
begin
  AbovePanel := False;
  Panel      := PanelAt(Message.HintInfo^.CursorPos, Area);
  if Panel <> nil then
  begin
    if Panel.Hint <> '' then
    begin
      Message.HintInfo^.HintStr := Panel.Hint;
      Message.Result := 0;
    end;
    Message.HintInfo^.CursorRect := Area;
    AbovePanel := Panel.HintPosition = mshpAbovePanel;
  end;
  inherited CMHintShow(TLMessage(Message));
  if AbovePanel and (Message.Result = 0) and (Message.HintInfo^.HintStr <> '') then
    PositionPanelHint(Message.HintInfo, Area);
end;

procedure TModernStatusBar.FreeVisual(Data: PtrInt);
begin
  TControl(Pointer(Data)).Free;
end;

procedure TModernStatusBar.UpdateVisual(Panel: TModernStatusPanel; const Area: TRect);
var
  VisualArea, TextArea: TRect;
  Slider: TModernSlider;
begin
  if Panel.Kind in [mspkText, mspkIndicator] then
    Exit;
  // The designer paints a static preview without a child control or timer.
  if (Panel.Kind = mspkProgressBar) and (csDesigning in ComponentState) then
    Exit;
  TextArea := Area;
  VisualArea := VisualBounds(Panel, TextArea);
  if IsRectEmpty(VisualArea) then
  begin
    if Panel.FVisual <> nil then
    begin
      Panel.FVisual.Hide;
      Panel.FVisual.SetBounds(0, 0, 0, 0);
    end;
    Exit;
  end;
  if Panel.FVisual = nil then
  begin
    case Panel.Kind of
      mspkProgressBar: Panel.FVisual := TStatusProgressBar.Create(Self);
      mspkProgressRing: Panel.FVisual := TStatusProgressRing.Create(Self);
      mspkSlider: Panel.FVisual := TModernSlider.Create(Self);
    end;
    Panel.FVisual.ControlStyle := Panel.FVisual.ControlStyle + [csNoDesignSelectable];
    Panel.FVisual.Parent := Self;
  end;

  case Panel.Kind of
    mspkProgressBar:
      with TStatusProgressBar(Panel.FVisual) do
      begin
        ThemeManager := Self.ThemeManager;
        Tone := Panel.Tone;
        Max := Panel.Max;
        Position := Panel.Value;
        Indeterminate := Panel.Indeterminate;
      end;
    mspkProgressRing:
      with TStatusProgressRing(Panel.FVisual) do
      begin
        ThemeManager := Self.ThemeManager;
        Thickness := 2;
        Tone := Panel.Tone;
        Max := Panel.Max;
        Position := Panel.Value;
        Indeterminate := Panel.Indeterminate;
      end;
    mspkSlider:
      begin
        Slider := TModernSlider(Panel.FVisual);
        Slider.OnChange := nil;
        try
          Slider.ThemeManager := ThemeManager;
          Slider.Step := Panel.Step;
          Slider.ShowButtons := Panel.ShowSliderButtons;
          if Slider.Max <> Panel.Max then
            Slider.Max := Panel.Max;
          Slider.Value := Panel.Value;
          Slider.Hint := Panel.Hint;
        finally
          Slider.OnChange := @Panel.SliderChanged;
        end;
      end;
  end;
  Panel.FVisual.AccessibleName := Panel.Text;
  if Panel.Text = '' then
    Panel.FVisual.AccessibleName := Panel.Hint;
  Panel.FVisual.BoundsRect := VisualArea;
  Panel.FVisual.Show;
end;

procedure TModernStatusBar.UpdatePanels;
var
  Index: Integer;
  Area: TRect;
  Areas: TModernStatusPanelRects;
begin
  if (FPanels = nil) or FUpdatingPanels or
    (ComponentState * [csLoading, csDestroying] <> []) then
    Exit;
  FUpdatingPanels := True;
  try
    if not FSimplePanel then Areas := PanelRects(ImageResolution);
    for Index := 0 to FPanels.Count - 1 do
    begin
      if FSimplePanel then
        Area := Rect(0, 0, 0, 0)
      else
        Area := Areas[Index];
      UpdateVisual(FPanels[Index], Area);
    end;
  finally
    FUpdatingPanels := False;
  end;
  Invalidate;
end;

procedure TModernStatusBar.Loaded;
begin
  inherited Loaded;
  UpdatePanels;
end;

procedure TModernStatusBar.GetChildren(Proc: TGetChildProc; Root: TComponent);
begin
  // Visual controls are recreated from the streamed panel collection.
  if Root <> Self then
    inherited GetChildren(Proc, Root);
end;

procedure TModernStatusBar.Resize;
begin
  UpdatePanels;
  inherited Resize;
end;

procedure TModernStatusBar.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  UpdatePanels;
end;

procedure TModernStatusBar.SetParent(NewParent: TWinControl);
begin
  inherited SetParent(NewParent);
  UpdatePanels;
end;

procedure TModernStatusBar.ChangeScale(Multiplier, Divider: Integer);
begin
  inherited ChangeScale(Multiplier, Divider);
  UpdatePanels;
end;

function TModernStatusBar.PanelSurfaceColor(Visual: TControl): TColor;
var
  Index: Integer;
  Palette: TModernTheme;
begin
  if (Visual <> nil) and (FPanels <> nil) then
    for Index := 0 to FPanels.Count - 1 do
      if FPanels[Index].FVisual = Visual then
      begin
        if (FPanels[Index].Color <> clDefault) and (FPanels[Index].Color <> clNone) then
          Exit(FPanels[Index].Color);
        Break;
      end;
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
    Result := Palette.SurfaceColor
  else
    Result := GetRGBColorResolvingParent;
end;

procedure TModernStatusBar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Panel: TModernStatusPanel;
  Area: TRect;
begin
  if Button = mbLeft then
  begin
    FPressedPanelID := -1;
    Panel := PanelAt(Point(X, Y), Area);
    if Panel <> nil then
      FPressedPanelID := Panel.ID;
  end;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TModernStatusBar.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Panel: TModernStatusPanel;
  Area: TRect;
  PressedID: Integer;
begin
  PressedID := FPressedPanelID;
  if Button = mbLeft then
    FPressedPanelID := -1;
  inherited MouseUp(Button, Shift, X, Y);
  if (Button <> mbLeft) or (PressedID < 0) or not IsEnabled then
    Exit;
  Panel := PanelAt(Point(X, Y), Area);
  if (Panel = nil) or (Panel.ID <> PressedID) then
    Exit;
  if Assigned(Panel.OnClick) then
    Panel.OnClick(Panel);
  if Assigned(FOnPanelClick) and IsEnabled and not FSimplePanel then
  begin
    Panel := TModernStatusPanel(FPanels.FindItemID(PressedID));
    if Panel <> nil then
      FOnPanelClick(Self, Panel);
  end;
end;

procedure TModernStatusBar.Paint;
var
  Palette: TModernTheme;
  Resolution: TScaledImageListResolution;
  Areas: TModernStatusPanelRects;
  Background, Border, Separator: TColor;
  Stroke, Padding, ContentTop, Index: Integer;
  Panel: TModernStatusPanel;
  Area, Dot: TRect;
  DotColor: TColor;

  procedure Fill(const Bounds: TRect; FillColor: TColor);
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := FillColor;
    Canvas.FillRect(Bounds);
  end;

  procedure DrawProgressPreview(R: TRect);
  var
    Track, Ink: TColor;
  begin
    Track := clBtnShadow;
    Ink := clHighlight;
    if Palette <> nil then
    begin
      Track := Palette.SelectionColor;
      Ink := Palette.EffectiveAccentColor;
    end;
    if Panel.Tone <> mbtNeutral then
      Ink := ModernToneColor(Panel.Tone, Palette, PanelSurfaceColor(nil));
    Fill(R, Track);
    if Panel.Indeterminate then
      InflateRect(R, -(R.Right - R.Left) div 3, 0)
    else
      R.Right := R.Left + Round((R.Right - R.Left) * (Panel.Value / Max(1, Panel.Max)));
    if not IsRectEmpty(R) then Fill(R, Ink);
  end;

  procedure DrawContent(Bounds: TRect; const Value: string; Alignment: TAlignment; Item: TModernStatusPanel);
  var
    Style: TTextStyle;
    Layout: TButtonLayout;
    Gap, ImageX, ImageY, GroupLeft, GroupWidth, TextHeight, TextWidth: Integer;
  begin
    if (Item = nil) or (Item.Kind = mspkText) then
    begin
      Inc(Bounds.Left, Padding);
      Dec(Bounds.Right, Padding);
    end;
    if (Bounds.Right <= Bounds.Left) or (Bounds.Bottom <= Bounds.Top) then
      Exit;

    SelectPanelFont(Canvas, Item);
    if Palette <> nil then
      if IsEnabled then
        Canvas.Font.Color := Palette.TextColor
      else
        Canvas.Font.Color := Palette.MutedTextColor
    else
    if not IsEnabled then
      Canvas.Font.Color := clGrayText;

    if (Item <> nil) and (Item.Kind = mspkText) and HasImage(Item, Resolution) and (Resolution.Width <= Bounds.Right - Bounds.Left) and
      (Resolution.Height <= Bounds.Bottom - Bounds.Top) then
    begin
      Layout := Item.Layout;
      Gap    := 0;
      if Value <> '' then
        Gap  := ScaleMetric(4, Max(Width, Height));
      ImageY := Bounds.Top + (Bounds.Bottom - Bounds.Top - Resolution.Height) div 2;
      if Layout in [blGlyphTop, blGlyphBottom] then
      begin
        ImageX := Bounds.Left;
        case Alignment of
          taCenter:
            Inc(ImageX, (Bounds.Right - Bounds.Left - Resolution.Width) div 2);
          taRightJustify:
            ImageX := Bounds.Right - Resolution.Width;
        end;
        TextHeight := Min(Canvas.TextHeight(Value), Max(0, Bounds.Bottom - Bounds.Top -
          Resolution.Height - Gap));
        if (Value <> '') and (TextHeight > 0) then
        begin
          ImageY := Bounds.Top + (Bounds.Bottom - Bounds.Top - Resolution.Height - Gap - TextHeight) div 2;
          if Layout = blGlyphTop then
          begin
            Bounds.Top    := ImageY + Resolution.Height + Gap;
            Bounds.Bottom := Bounds.Top + TextHeight;
          end
          else
          begin
            Bounds.Top := ImageY;
            Bounds.Bottom := Bounds.Top + TextHeight;
            ImageY := Bounds.Bottom + Gap;
          end;
        end
        else
          Bounds.Bottom := Bounds.Top;
      end
      else
      begin
        Gap := Min(Gap, Bounds.Right - Bounds.Left - Resolution.Width);
        TextWidth := Min(Canvas.TextWidth(Value), Bounds.Right - Bounds.Left - Resolution.Width - Gap);
        GroupWidth := Resolution.Width + Gap + TextWidth;
        GroupLeft := Bounds.Left;
        case Alignment of
          taCenter:
            Inc(GroupLeft, (Bounds.Right - Bounds.Left - GroupWidth) div 2);
          taRightJustify:
            GroupLeft := Bounds.Right - GroupWidth;
        end;
        ImageX      := GroupLeft;
        Bounds.Left := GroupLeft + Resolution.Width + Gap;
        if Layout = blGlyphRight then
        begin
          Bounds.Left := GroupLeft;
          ImageX      := GroupLeft + TextWidth + Gap;
        end;
        Bounds.Right := Bounds.Left + TextWidth;
      end;
      Resolution.Draw(Canvas, ImageX, ImageY, Item.ImageIndex, IsEnabled);
    end;
    if (Value = '') or (Bounds.Left >= Bounds.Right) or (Bounds.Top >= Bounds.Bottom) then
      Exit;

    Style := Canvas.TextStyle;
    Style.Alignment := Alignment;
    Style.Layout := tlCenter;
    Style.SingleLine := True;
    Style.Clipping := True;
    Style.ShowPrefix := False;
    Style.EndEllipsis := True;
    Style.Opaque := False;
    Canvas.Brush.Style := bsClear;
    Canvas.TextRect(Bounds, Bounds.Left, Bounds.Top, Value, Style);
  end;

begin
  if (Width <= 0) or (Height <= 0) then
    Exit;
  Stroke     := Max(1, ScaleMetric(1, Height));
  Padding    := ScaleMetric(FPanelPadding, Width div 2);
  Background := PanelSurfaceColor;
  Border     := FBorderColor;
  Separator  := FSeparatorColor;
  Palette    := TModernControlTheme.PaletteOf(FThemeBinding);
  if Palette <> nil then
  begin
    if Border <> clNone then
      Border := Palette.EffectiveDividerColor;
    if Separator <> clNone then
      Separator := Palette.EffectiveDividerColor;
  end;

  Fill(ClientRect, Background);
  ContentTop := 0;
  if Border <> clNone then
  begin
    Fill(Rect(0, 0, Width, Stroke), Border);
    ContentTop := Stroke;
  end;
  if ContentTop >= Height then
    Exit;
  if GripWidth > 0 then
  begin
    Canvas.Pen.Color := Separator;
    if Separator = clNone then Canvas.Pen.Color := clBtnShadow;
    Canvas.Pen.Width := Stroke;
    for Index := 1 to 3 do
      Canvas.Line(Width - Stroke * (2 + Index * 3), Height - 2 * Stroke,
        Width - 2 * Stroke, Height - Stroke * (2 + Index * 3));
  end;
  if FSimplePanel then
  begin
    DrawContent(Rect(0, ContentTop, Width - GripWidth, Height), FSimpleText, taLeftJustify, nil);
    Exit;
  end;

  Resolution := ImageResolution;
  Areas := PanelRects(Resolution);
  for Index := 0 to FPanels.Count - 1 do
  begin
    Panel := FPanels[Index];
    Area  := Areas[Index];
    if Area.Right <= Area.Left then
      Continue;
    if (Panel.Color <> clDefault) and (Panel.Color <> clNone) then
      Fill(Area, Panel.Color);
    if (Area.Left > 0) and (Separator <> clNone) then
    begin
      Fill(Rect(Area.Left, Area.Top, Area.Left + Min(Stroke, Area.Right - Area.Left), Area.Bottom), Separator);
    end;
    if Panel.Kind = mspkText then
    begin
      if (Area.Left > 0) and (Separator <> clNone) then
        Inc(Area.Left, Min(Stroke, Area.Right - Area.Left));
    end
    else
    begin
      Dot := VisualBounds(Panel, Area);
      if (Panel.Kind = mspkProgressBar) and (csDesigning in ComponentState) and
        not IsRectEmpty(Dot) then
        DrawProgressPreview(Dot);
      if (Panel.Kind = mspkIndicator) and not IsRectEmpty(Dot) then
      begin
        DotColor := Background;
        if (Panel.Color <> clDefault) and (Panel.Color <> clNone) then
          DotColor := Panel.Color;
        DotColor := ModernToneColor(Panel.Tone, Palette, DotColor);
        if not IsEnabled then
        begin
          DotColor := clGrayText;
          if Palette <> nil then
            DotColor := Palette.MutedTextColor;
        end;
        DrawModernCircle(Canvas, Dot, 0, clNone, DotColor, clNone, 0, 0,
          GetCanvasScaleFactor);
      end;
    end;
    if Panel.Kind <> mspkSlider then
      DrawContent(Area, Panel.Text, Panel.Alignment, Panel);
  end;
end;

initialization
  RegisterClass(TModernStatusBar);

end.
