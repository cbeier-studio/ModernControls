unit ModernToast;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Graphics, Forms, ExtCtrls, ImgList, ModernAlert,
  ModernButton, ModernThemeManager;

type
  TModernToastPosition = (mtpTopLeft, mtpTopCenter, mtpTopRight,
    mtpBottomLeft, mtpBottomCenter, mtpBottomRight);

  TModernToast = class(TComponent)
  private
    FKind: TModernAlertKind;
    FPosition: TModernToastPosition;
    FCaption, FPrimaryButton, FSecondaryButton: TCaption;
    FImages: TCustomImageList;
    FImageIndex: TImageIndex;
    FImageWidth: Integer;
    FGlyph: TBitmap;
    FThemeManager: TModernThemeManager;
    FAutoClose, FAnimated: Boolean;
    FAutoCloseInterval: Cardinal;
    FOnPrimaryButtonClick, FOnSecondaryButtonClick, FOnShow, FOnClose: TNotifyEvent;
    FPanel: TModernAlert;
    FTimer: TTimer;
    FState: (tsHidden, tsOpening, tsVisible, tsClosing);
    FStarted, FGeneration: QWord;
    FProgress, FFrom: Double;
    procedure SetGlyph(Value: TBitmap);
    procedure SetImages(Value: TCustomImageList);
    procedure SetThemeManager(Value: TModernThemeManager);
    function GetVisible: Boolean;
    procedure Layout(Sender: TObject);
    procedure Tick(Sender: TObject);
    procedure ButtonClick(Sender: TObject);
    procedure FinishClose;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Show; overload;
    procedure Show(const ACaption: TCaption); overload;
    procedure Close;
    property Visible: Boolean read GetVisible;
  published
    property Caption: TCaption read FCaption write FCaption;
    property Kind: TModernAlertKind read FKind write FKind default makNeutral;
    property Position: TModernToastPosition read FPosition write FPosition default mtpBottomCenter;
    property Images: TCustomImageList read FImages write SetImages;
    property ImageWidth: Integer read FImageWidth write FImageWidth default 0;
    property ImageIndex: TImageIndex read FImageIndex write FImageIndex default -1;
    property Glyph: TBitmap read FGlyph write SetGlyph;
    property ThemeManager: TModernThemeManager read FThemeManager write SetThemeManager;
    property AutoClose: Boolean read FAutoClose write FAutoClose default True;
    property AutoCloseInterval: Cardinal read FAutoCloseInterval write FAutoCloseInterval default 4000;
    property Animated: Boolean read FAnimated write FAnimated default True;
    property PrimaryButton: TCaption read FPrimaryButton write FPrimaryButton;
    property SecondaryButton: TCaption read FSecondaryButton write FSecondaryButton;
    property OnPrimaryButtonClick: TNotifyEvent read FOnPrimaryButtonClick write FOnPrimaryButtonClick;
    property OnSecondaryButtonClick: TNotifyEvent read FOnSecondaryButtonClick write FOnSecondaryButtonClick;
    property OnShow: TNotifyEvent read FOnShow write FOnShow;
    property OnClose: TNotifyEvent read FOnClose write FOnClose;
  end;

implementation

uses SysUtils, Math, Types, ModernComponentGuard;

type
  TToastPanel = class(TModernAlert)
  private
    Primary, Secondary: TModernButton;
    Footer: Integer;
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure Configure(Toast: TModernToast);
    procedure Arrange;
  end;

procedure TToastPanel.AdjustClientRect(var ARect: TRect);
begin
  inherited AdjustClientRect(ARect);
  ARect.Bottom := Max(ARect.Top, ARect.Bottom - Footer);
end;

procedure TToastPanel.Configure(Toast: TModernToast);
  procedure Setup(var Button: TModernButton; const Text: TCaption; IsFlat: Boolean);
  begin
    if Button = nil then
    begin
      Button := TModernButton.Create(Self);
      Button.Parent := Self;
      Button.Flat := IsFlat;
      Button.OnClick := @Toast.ButtonClick;
    end;
    Button.ThemeManager := Toast.ThemeManager;
    Button.Caption := Text;
    Button.Visible := Text <> '';
  end;
begin
  ThemeManager := Toast.ThemeManager;
  Kind := Toast.Kind;
  Images := Toast.Images;
  ImageIndex := Toast.ImageIndex;
  ImageWidth := Toast.ImageWidth;
  Glyph := Toast.Glyph;
  Caption := Toast.Caption;
  Closable := True;
  CloseButton.OnClick := @Toast.ButtonClick;
  Setup(Primary, Toast.PrimaryButton, False);
  Setup(Secondary, Toast.SecondaryButton, True);
end;

procedure TToastPanel.Arrange;
var
  W, H, Gap, Pad, RowH, PW, SW, X, Y: Integer;
  Stacked: Boolean;
  function Measure(Button: TModernButton): Integer;
  var
    BH: Integer;
  begin
    Result := 0;
    if not Button.Visible then Exit;
    BH := 0;
    Button.GetPreferredSize(Result, BH, True);
    RowH := Max(RowH, BH);
    Result := Min(Max(1, Width - 2 * Pad), Max(Scale96ToFont(80), Result));
  end;
  procedure Place(Button: TModernButton; BW: Integer);
  begin
    if BW = 0 then Exit;
    if not UseRightToLeftAlignment then Dec(X, BW);
    Button.SetBounds(X, Y, BW, RowH);
    if UseRightToLeftAlignment then Inc(X, BW + Gap) else Dec(X, Gap);
  end;
begin
  Gap := Scale96ToFont(8);
  Pad := Scale96ToFont(12);
  RowH := Scale96ToFont(32);
  PW := Measure(Primary);
  SW := Measure(Secondary);
  Stacked := (PW > 0) and (SW > 0) and (PW + SW + Gap > Width - 2 * Pad);
  Footer := 0;
  if PW + SW > 0 then Footer := RowH + Gap;
  if Stacked then Inc(Footer, RowH + Gap);
  W := 0;
  H := 0;
  CalculatePreferredSize(W, H, True);
  Height := H;
  if UseRightToLeftAlignment then X := Pad else X := Width - Pad;
  Y := Height - Pad - RowH;
  Place(Primary, PW);
  if Stacked then
  begin
    if UseRightToLeftAlignment then X := Pad else X := Width - Pad;
    Dec(Y, RowH + Gap);
  end;
  Place(Secondary, SW);
end;

constructor TModernToast.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FGlyph := TBitmap.Create;
  FImageIndex := -1;
  FPosition := mtpBottomCenter;
  FAutoClose := True;
  FAutoCloseInterval := 4000;
  FAnimated := True;
  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.OnTimer := @Tick;
end;

destructor TModernToast.Destroy;
begin
  if Assigned(FPanel) and Assigned(FPanel.Parent) then
    FPanel.Parent.RemoveHandlerOnResize(@Layout);
  FreeAndNil(FTimer);
  FPanel.Free;
  FGlyph.Free;
  inherited Destroy;
end;

procedure TModernToast.SetGlyph(Value: TBitmap);
begin
  FGlyph.Assign(Value);
end;

procedure TModernToast.SetImages(Value: TCustomImageList);
begin
  if FImages = Value then Exit;
  if Assigned(FImages) then FImages.RemoveFreeNotification(Self);
  FImages := Value;
  if Assigned(Value) then Value.FreeNotification(Self);
end;

procedure TModernToast.SetThemeManager(Value: TModernThemeManager);
begin
  if FThemeManager = Value then Exit;
  if Assigned(FThemeManager) then FThemeManager.RemoveFreeNotification(Self);
  FThemeManager := Value;
  if Assigned(Value) then Value.FreeNotification(Self);
end;

procedure TModernToast.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then Exit;
  if AComponent = FImages then FImages := nil;
  if AComponent = FThemeManager then FThemeManager := nil;
  if AComponent = FPanel then
  begin
    FPanel := nil;
    FState := tsHidden;
    if Assigned(FTimer) then FTimer.Enabled := False;
  end;
end;

function TModernToast.GetVisible: Boolean;
begin
  Result := FState <> tsHidden;
end;

procedure TModernToast.Layout(Sender: TObject);
var
  X, Y, Margin, CW, CH: Integer;
begin
  if not Visible or (FPanel.Parent = nil) then Exit;
  CW := FPanel.Parent.ClientWidth;
  CH := FPanel.Parent.ClientHeight;
  Margin := FPanel.Scale96ToFont(16);
  if Sender <> FTimer then
  begin
    FPanel.Width := Max(1, Min(FPanel.Scale96ToFont(400), CW - 2 * Margin));
    TToastPanel(FPanel).Arrange;
  end;
  case FPosition of
    mtpTopLeft, mtpBottomLeft: X := Margin;
    mtpTopRight, mtpBottomRight: X := CW - Margin - FPanel.Width;
    else X := (CW - FPanel.Width) div 2;
  end;
  Y := Round(Margin * FProgress);
  if FPosition >= mtpBottomLeft then Y := CH - FPanel.Height - Y;
  FPanel.SetBounds(Max(0, X), Max(0, Y), FPanel.Width, FPanel.Height);
end;

procedure TModernToast.Show(const ACaption: TCaption);
begin
  Caption := ACaption;
  Show;
end;

procedure TModernToast.Show;
var
  Host: TComponent;
begin
  if [csDesigning, csDestroying, csLoading] * ComponentState <> [] then Exit;
  if FPanel = nil then
  begin
    Host := Owner;
    while Assigned(Host) and not (Host is TCustomForm) do Host := Host.Owner;
    if Host = nil then Host := Application.MainForm;
    if Host = nil then raise EInvalidOperation.Create('Toast requires a form');
    FPanel := TToastPanel.Create(Self);
    FPanel.Visible := False;
    FPanel.Parent := TCustomForm(Host);
    FPanel.Parent.AddHandlerOnResize(@Layout);
  end;
  FTimer.Enabled := False;
  Inc(FGeneration);
  TToastPanel(FPanel).Configure(Self);
  FState := tsOpening;
  FStarted := GetTickCount64;
  FFrom := FProgress;
  Layout(nil);
  FPanel.Show;
  FPanel.BringToFront;
  Tick(nil);
  if Assigned(FOnShow) then FOnShow(Self);
end;

procedure TModernToast.Close;
begin
  if FState in [tsHidden, tsClosing] then Exit;
  FState := tsClosing;
  FStarted := GetTickCount64;
  FFrom := FProgress;
  Tick(nil);
end;

procedure TModernToast.FinishClose;
begin
  FTimer.Enabled := False;
  FState := tsHidden;
  FProgress := 0;
  FPanel.Hide;
  if Assigned(FOnClose) then FOnClose(Self);
end;

procedure TModernToast.Tick(Sender: TObject);
var
  T: Double;
begin
  if FState = tsHidden then Exit;
  if FState = tsVisible then
  begin
    FTimer.Enabled := False;
    if FAutoClose then Close;
    Exit;
  end;
  T := Min(1.0, (GetTickCount64 - FStarted) / 160.0);
  if not FAnimated then T := 1;
  if FState = tsClosing then FProgress := FFrom * (1 - Sqr(T))
  else FProgress := 1 - (1 - FFrom) * Sqr(1 - T);
  Layout(FTimer);
  if T < 1 then
  begin
    FTimer.Interval := 16;
    FTimer.Enabled := True;
  end
  else if FState = tsClosing then FinishClose
  else
  begin
    FState := tsVisible;
    FTimer.Interval := Max(Cardinal(1), FAutoCloseInterval);
    FTimer.Enabled := FAutoClose;
  end;
end;

procedure TModernToast.ButtonClick(Sender: TObject);
var
  Guard: TModernComponentGuard;
  Generation: QWord;
  Handler: TNotifyEvent;
begin
  if FState in [tsHidden, tsClosing] then Exit;
  Handler := nil;
  if Sender = TToastPanel(FPanel).Primary then Handler := FOnPrimaryButtonClick
  else if Sender = TToastPanel(FPanel).Secondary then Handler := FOnSecondaryButtonClick;
  Generation := FGeneration;
  Guard := TModernComponentGuard.Create(Self);
  try
    if Assigned(Handler) then Handler(Self);
    if Assigned(Guard.Target) and (Generation = FGeneration) then Close;
  finally
    Guard.Free;
  end;
end;

end.
