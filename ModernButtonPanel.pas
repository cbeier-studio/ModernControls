unit ModernButtonPanel;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, ImgList, Types, ModernPanel, ModernBitButton,
  ModernThemeManager;

type
  TModernPanelButton = (mpbNone, mpbCancel, mpbClose, mpbHelp, mpbOK,
    mpbNext, mpbPrevious);
  TModernPanelButtons = set of TModernPanelButton;
  TModernButtonPanelBorderPosition = (mbpbNone, mbpbAbove, mbpbBelow,
    mbpbLeft, mbpbRight);

  TModernButtonPanelOrder = (mbpoOKCancelClose, mbpoCloseCancelOK,
    mbpoCancelOKClose, mbpoCloseOKCancel);

const
  ModernButtonPanelDefaultOrder = mbpoCloseCancelOK;

type
  TModernButtonPanel = class(TModernPanel)
  private
    FButtons: array[mpbCancel..mpbPrevious] of TModernBitButton;
    FButtonOrder: TModernButtonPanelOrder;
    FButtonWidth: Integer;
    FBorder: TPen;
    FBorderPosition: TModernButtonPanelBorderPosition;
    FShowButtons, FShowGlyphs: TModernPanelButtons;
    FDefaultButton: TModernPanelButton;
    FImages: TCustomImageList;
    FImagesWidth: Integer;
    function GetButton(AButton: Integer): TModernBitButton;
    function GetButtonClick(ARole: Integer): TNotifyEvent;
    procedure SetButtonClick(ARole: Integer; AValue: TNotifyEvent);
    function BorderPixels: Integer;
    procedure BorderChanged(Sender: TObject);
    procedure UpdateButtons;
    function MeasureButtons(WithThemeSpace: Boolean): TSize;
    procedure SetBorder(AValue: TPen);
    procedure SetBorderPosition(AValue: TModernButtonPanelBorderPosition);
    procedure SetButtonOrder(AValue: TModernButtonPanelOrder);
    procedure SetButtonWidth(AValue: Integer);
    procedure SetDefaultButton(AValue: TModernPanelButton);
    procedure SetShowButtons(AValue: TModernPanelButtons);
    procedure SetShowGlyphs(AValue: TModernPanelButtons);
    procedure SetImages(AValue: TCustomImageList);
    procedure SetImagesWidth(AValue: Integer);
  protected
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure SetParent(NewParent: TWinControl); override;
    procedure SetThemeManager(AValue: TModernThemeManager); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    function CustomAlignInsertBefore(AControl1, AControl2: TControl): Boolean; override;
    procedure CustomAlignPosition(AControl: TControl; var ANewLeft, ANewTop,
      ANewWidth, ANewHeight: Integer; var AlignRect: TRect; AlignInfo: TAlignInfo); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Align default alBottom;
    property AutoSize default True;
    property RoundedCorners default False;
    property ShowBorder default False;
    property Border: TPen read FBorder write SetBorder;
    property BorderPosition: TModernButtonPanelBorderPosition
      read FBorderPosition write SetBorderPosition default mbpbAbove;
    property CancelButton: TModernBitButton index Ord(mpbCancel) read GetButton;
    property CloseButton: TModernBitButton index Ord(mpbClose) read GetButton;
    property HelpButton: TModernBitButton index Ord(mpbHelp) read GetButton;
    property OKButton: TModernBitButton index Ord(mpbOK) read GetButton;
    property NextButton: TModernBitButton index Ord(mpbNext) read GetButton;
    property PreviousButton: TModernBitButton index Ord(mpbPrevious) read GetButton;
    property ShowButtons: TModernPanelButtons read FShowButtons write SetShowButtons
      default [mpbCancel, mpbOK];
    property ShowGlyphs: TModernPanelButtons read FShowGlyphs write SetShowGlyphs
      default [mpbCancel..mpbPrevious];
    property ButtonOrder: TModernButtonPanelOrder read FButtonOrder write SetButtonOrder
      default ModernButtonPanelDefaultOrder;
    property ButtonWidth: Integer read FButtonWidth write SetButtonWidth default 0;
    property OnHelpButtonClick: TNotifyEvent index Ord(mpbHelp)
      read GetButtonClick write SetButtonClick stored False;
    property OnOKButtonClick: TNotifyEvent index Ord(mpbOK)
      read GetButtonClick write SetButtonClick stored False;
    property OnCancelButtonClick: TNotifyEvent index Ord(mpbCancel)
      read GetButtonClick write SetButtonClick stored False;
    property OnCloseButtonClick: TNotifyEvent index Ord(mpbClose)
      read GetButtonClick write SetButtonClick stored False;
    property OnPreviousButtonClick: TNotifyEvent index Ord(mpbPrevious)
      read GetButtonClick write SetButtonClick stored False;
    property OnNextButtonClick: TNotifyEvent index Ord(mpbNext)
      read GetButtonClick write SetButtonClick stored False;
    property DefaultButton: TModernPanelButton read FDefaultButton write SetDefaultButton default mpbOK;
    property Images: TCustomImageList read FImages write SetImages;
    property ImagesWidth: Integer read FImagesWidth write SetImagesWidth default 0;
  end;

implementation

uses
  Math, SysUtils, LCLStrConsts;

const
  ButtonNames: array[mpbCancel..mpbPrevious] of string =
    ('Cancel', 'Close', 'Help', 'OK', 'Next', 'Previous');
  ButtonOrders: array[TModernButtonPanelOrder, 0..4] of TModernPanelButton = (
    (mpbPrevious, mpbNext, mpbOK, mpbCancel, mpbClose),
    (mpbPrevious, mpbNext, mpbClose, mpbCancel, mpbOK),
    (mpbPrevious, mpbNext, mpbCancel, mpbOK, mpbClose),
    (mpbPrevious, mpbNext, mpbClose, mpbOK, mpbCancel));
  PanelPadding = 8;
  ButtonGap = 8;

resourcestring
  rsPreviousButton = '&Previous';
  rsNextButton = '&Next';

constructor TModernButtonPanel.Create(AOwner: TComponent);
var
  Role: TModernPanelButton;
  Button: TModernBitButton;
begin
  inherited Create(AOwner);
  DisableAutoSizing;
  try
    ControlStyle := (ControlStyle + [csOwnedChildrenNotSelectable]) - [csSetCaption];
    Align := alBottom;
    Caption := '';
    ShowBorder := False;
    RoundedCorners := False;
    FBorder := TPen.Create;
    FBorder.Color := clDefault;
    FBorder.OnChange := @BorderChanged;
    FBorderPosition := mbpbAbove;
    FShowButtons := [mpbCancel, mpbOK];
    FShowGlyphs := [mpbCancel..mpbPrevious];
    FDefaultButton := mpbOK;
    for Role := mpbCancel to mpbPrevious do
    begin
      Button := TModernBitButton.Create(Self);
      FButtons[Role] := Button;
      Button.Name := ButtonNames[Role] + 'Button';
      Button.SetSubComponent(True);
      Button.AutoSize := True;
      Button.Align := alCustom;
      case Role of
        mpbCancel: begin Button.Caption := rsMbCancel; Button.ModalResult := mrCancel; end;
        mpbClose: begin Button.Caption := rsMbClose; Button.ModalResult := mrClose; end;
        mpbHelp: Button.Caption := rsMbHelp;
        mpbOK: begin Button.Caption := rsMbOK; Button.ModalResult := mrOK; end;
        mpbNext: Button.Caption := rsNextButton;
        mpbPrevious: Button.Caption := rsPreviousButton;
      end;
      Button.Parent := Self;
    end;
    FButtonOrder := ModernButtonPanelDefaultOrder;
    UpdateButtons;
    AutoSize := True;
  finally
    EnableAutoSizing;
  end;
end;

destructor TModernButtonPanel.Destroy;
begin
  FreeAndNil(FBorder);
  inherited Destroy;
end;

function TModernButtonPanel.GetButton(AButton: Integer): TModernBitButton;
begin
  Result := FButtons[TModernPanelButton(AButton)];
end;

function TModernButtonPanel.GetButtonClick(ARole: Integer): TNotifyEvent;
begin
  Result := nil;
  if GetButton(ARole) <> nil then Result := GetButton(ARole).OnClick;
end;

procedure TModernButtonPanel.SetButtonClick(ARole: Integer; AValue: TNotifyEvent);
begin
  if GetButton(ARole) <> nil then GetButton(ARole).OnClick := AValue;
end;

procedure TModernButtonPanel.SetButtonOrder(AValue: TModernButtonPanelOrder);
begin
  if FButtonOrder = AValue then Exit;
  FButtonOrder := AValue;
  UpdateButtons;
end;

procedure TModernButtonPanel.SetButtonWidth(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FButtonWidth = AValue then Exit;
  FButtonWidth := AValue;
  UpdateButtons;
end;

procedure TModernButtonPanel.UpdateButtons;
var
  Role: TModernPanelButton;
  Button: TModernBitButton;
  I: Integer;
begin
  if ComponentState * [csLoading, csDestroying] <> [] then Exit;
  DisableAutoSizing;
  try
    for Role := mpbCancel to mpbPrevious do
    begin
      Button := FButtons[Role];
      if Button = nil then Continue;
      if Role in FShowButtons then
        Button.ControlStyle := Button.ControlStyle - [csNoDesignVisible]
      else
        Button.ControlStyle := Button.ControlStyle + [csNoDesignVisible];
      Button.Visible := Role in FShowButtons;
      Button.ShowImage := Role in FShowGlyphs;
      Button.Images := FImages;
      Button.ImageWidth := FImagesWidth;
      Button.AutoSize := FButtonWidth = 0;
      if FButtonWidth > 0 then Button.Width := Scale96ToFont(FButtonWidth);
      if (Role <> FDefaultButton) or not Button.Visible then Button.Default := False;
    end;
    if FDefaultButton in FShowButtons then
    begin
      Button := GetButton(Ord(FDefaultButton));
      if Button <> nil then Button.Default := True;
    end;
    if CancelButton <> nil then CancelButton.Cancel := mpbCancel in FShowButtons;
    if HelpButton <> nil then HelpButton.TabOrder := 0;
    for I := Low(ButtonOrders[FButtonOrder]) to High(ButtonOrders[FButtonOrder]) do
    begin
      Button := FButtons[ButtonOrders[FButtonOrder, I]];
      if Button <> nil then Button.TabOrder := I + 1;
    end;
    InvalidatePreferredSize;
    Realign;
  finally
    EnableAutoSizing;
  end;
end;

procedure TModernButtonPanel.SetThemeManager(AValue: TModernThemeManager);
var
  Role: TModernPanelButton;
begin
  inherited SetThemeManager(AValue);
  for Role := mpbCancel to mpbPrevious do
    if FButtons[Role] <> nil then FButtons[Role].ThemeManager := AValue;
end;

procedure TModernButtonPanel.SetParent(NewParent: TWinControl);
begin
  if Parent = NewParent then Exit;
  if ComponentState * [csLoading, csDestroying] = [] then
  begin
    if FDefaultButton in FShowButtons then
      if FButtons[FDefaultButton] <> nil then FButtons[FDefaultButton].Default := False;
    if CancelButton <> nil then CancelButton.Cancel := False;
  end;
  inherited SetParent(NewParent);
  if FBorder <> nil then UpdateButtons;
end;

procedure TModernButtonPanel.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  // The published button properties stream their owned subcomponents.
  for I := 0 to ControlCount - 1 do
    if (Controls[I].Owner = Root) and
      not ((Root = Self) and (Controls[I] is TModernBitButton)) then
      Proc(Controls[I]);
end;

procedure TModernButtonPanel.Loaded;
begin
  inherited Loaded;
  UpdateButtons;
end;

procedure TModernButtonPanel.Notification(AComponent: TComponent; Operation: TOperation);
var
  Role: TModernPanelButton;
begin
  if Operation = opRemove then
  begin
    if AComponent = FImages then SetImages(nil);
    for Role := mpbCancel to mpbPrevious do
      if AComponent = FButtons[Role] then FButtons[Role] := nil;
  end;
  inherited Notification(AComponent, Operation);
end;

procedure TModernButtonPanel.SetShowButtons(AValue: TModernPanelButtons);
begin
  Exclude(AValue, mpbNone);
  if FShowButtons = AValue then Exit;
  FShowButtons := AValue;
  UpdateButtons;
end;

procedure TModernButtonPanel.SetShowGlyphs(AValue: TModernPanelButtons);
begin
  Exclude(AValue, mpbNone);
  if FShowGlyphs = AValue then Exit;
  FShowGlyphs := AValue;
  UpdateButtons;
end;

procedure TModernButtonPanel.SetDefaultButton(AValue: TModernPanelButton);
begin
  if FDefaultButton = AValue then Exit;
  FDefaultButton := AValue;
  UpdateButtons;
end;

procedure TModernButtonPanel.SetImages(AValue: TCustomImageList);
begin
  if FImages = AValue then Exit;
  if FImages <> nil then FImages.RemoveFreeNotification(Self);
  FImages := AValue;
  if FImages <> nil then FImages.FreeNotification(Self);
  UpdateButtons;
end;

procedure TModernButtonPanel.SetImagesWidth(AValue: Integer);
begin
  AValue := Max(0, AValue);
  if FImagesWidth = AValue then Exit;
  FImagesWidth := AValue;
  UpdateButtons;
end;

procedure TModernButtonPanel.SetBorder(AValue: TPen);
begin
  FBorder.Assign(AValue);
end;

procedure TModernButtonPanel.SetBorderPosition(AValue: TModernButtonPanelBorderPosition);
begin
  if FBorderPosition = AValue then Exit;
  FBorderPosition := AValue;
  BorderChanged(FBorder);
end;

procedure TModernButtonPanel.BorderChanged(Sender: TObject);
begin
  DoAdjustClientRectChange;
  Invalidate;
end;

function TModernButtonPanel.BorderPixels: Integer;
begin
  if (FBorder = nil) or (FBorderPosition = mbpbNone) or
    (FBorder.Style = psClear) or (FBorder.Color = clNone) then Exit(0);
  Result := Max(1, Scale96ToFont(FBorder.Width));
end;

procedure TModernButtonPanel.AdjustClientRect(var ARect: TRect);
var
  Stroke: Integer;
begin
  inherited AdjustClientRect(ARect);
  InflateRect(ARect, -Scale96ToFont(PanelPadding), -Scale96ToFont(PanelPadding));
  Stroke := BorderPixels;
  case FBorderPosition of
    mbpbAbove: Inc(ARect.Top, Stroke);
    mbpbBelow: Dec(ARect.Bottom, Stroke);
    mbpbLeft: Inc(ARect.Left, Stroke);
    mbpbRight: Dec(ARect.Right, Stroke);
  end;
end;

function TModernButtonPanel.MeasureButtons(WithThemeSpace: Boolean): TSize;
var
  Role: TModernPanelButton;
  Button: TModernBitButton;
  W, H, Count: Integer;
begin
  Result := Size(0, 0);
  Count := 0;
  for Role := mpbCancel to mpbPrevious do
  begin
    Button := FButtons[Role];
    if (Button = nil) or not Button.Visible then Continue;
    if Button.AutoSize then
      Button.GetPreferredSize(W, H, False, WithThemeSpace)
    else
    begin
      W := Button.Width;
      H := Button.BaseBounds.Height;
      if H <= 0 then H := Button.Height;
      if FButtonWidth > 0 then W := Scale96ToFont(FButtonWidth);
    end;
    Inc(Result.cx, W);
    Result.cy := Max(Result.cy, H);
    Inc(Count);
  end;
  Inc(Result.cx, Max(0, Count - 1) * Scale96ToFont(ButtonGap));
end;

procedure TModernButtonPanel.CalculatePreferredSize(var PreferredWidth,
  PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  Buttons, Margins: TSize;
begin
  Buttons := MeasureButtons(WithThemeSpace);
  Margins := ContentMargins;
  PreferredWidth := Buttons.cx + Margins.cx + 2 * ChildSizing.LeftRightSpacing;
  PreferredHeight := Buttons.cy + Margins.cy + 2 * ChildSizing.TopBottomSpacing;
end;

function TModernButtonPanel.CustomAlignInsertBefore(AControl1, AControl2: TControl): Boolean;
var
  I: Integer;
begin
  // The LCL passes the candidate to insert as the second control.
  if AControl2 = HelpButton then Exit(True);
  if AControl1 = HelpButton then Exit(False);
  if (AControl1.Owner = Self) and (AControl2.Owner = Self) then
    for I := High(ButtonOrders[FButtonOrder]) downto Low(ButtonOrders[FButtonOrder]) do
    begin
      if AControl2 = FButtons[ButtonOrders[FButtonOrder, I]] then Exit(True);
      if AControl1 = FButtons[ButtonOrders[FButtonOrder, I]] then Exit(False);
    end;
  Result := inherited CustomAlignInsertBefore(AControl1, AControl2);
end;

procedure TModernButtonPanel.CustomAlignPosition(AControl: TControl;
  var ANewLeft, ANewTop, ANewWidth, ANewHeight: Integer; var AlignRect: TRect;
  AlignInfo: TAlignInfo);
begin
  inherited CustomAlignPosition(AControl, ANewLeft, ANewTop, ANewWidth,
    ANewHeight, AlignRect, AlignInfo);
  if (AControl.Owner <> Self) or not (AControl is TModernBitButton) then Exit;
  if FButtonWidth > 0 then ANewWidth := Scale96ToFont(FButtonWidth);
  ANewHeight := MeasureButtons(True).cy;
  ANewTop := AlignRect.Top + Max(0, (AlignRect.Bottom - AlignRect.Top - ANewHeight) div 2);
  if AControl = HelpButton then
  begin
    ANewLeft := AlignRect.Left;
    Inc(AlignRect.Left, ANewWidth + Scale96ToFont(ButtonGap));
  end
  else
  begin
    ANewLeft := AlignRect.Right - ANewWidth;
    AlignRect.Right := ANewLeft - Scale96ToFont(ButtonGap);
  end;
end;

procedure TModernButtonPanel.Paint;
var
  Bounds: TRect;
  Stroke, X, Y: Integer;
  Theme: TModernTheme;
begin
  inherited Paint;
  Stroke := BorderPixels;
  Bounds := SurfaceRect;
  if (Stroke = 0) or IsRectEmpty(Bounds) then Exit;

  Canvas.Pen.Assign(FBorder);
  Canvas.Pen.Width := Stroke;
  if FBorder.Color = clDefault then
  begin
    Theme := Palette;
    if Theme <> nil then Canvas.Pen.Color := Theme.EffectiveDividerColor
    else Canvas.Pen.Color := clBtnShadow;
  end;
  case FBorderPosition of
    mbpbAbove, mbpbBelow:
      begin
        Y := Bounds.Top + Stroke div 2;
        if FBorderPosition = mbpbBelow then
          Y := Bounds.Bottom - (Stroke + 1) div 2;
        Canvas.Line(Bounds.Left, Y, Bounds.Right, Y);
      end;
    mbpbLeft, mbpbRight:
      begin
        X := Bounds.Left + Stroke div 2;
        if FBorderPosition = mbpbRight then
          X := Bounds.Right - (Stroke + 1) div 2;
        Canvas.Line(X, Bounds.Top, X, Bounds.Bottom);
      end;
  end;
end;

end.
