unit ModernSearchBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Types, ImgList, Menus, LCLType, LMessages, ExtCtrls, ModernEditButton, ModernButton;

type
  TModernSearchBox = class(TModernEditButton)
  private
    FSearchTimer: TTimer;
    FSearchDelay, FHistoryMax: Integer;
    FHistory: TStringList;
    FClearButton: TModernButton;
    FShowIcon: Boolean;
    FShowClearButton, FClearOnlyWhenNotEmpty: Boolean;
    FOnSearch, FOnClearClick: TNotifyEvent;
    FButtonImageIndex, FClearImageIndex: TImageIndex;
    procedure SetSearchDelay(Value: Integer);
    procedure SetHistoryMax(Value: Integer);
    procedure SetHistory(Value: TStrings);
    function GetHistory: TStrings;
    procedure HistoryChanged(Sender: TObject);
    procedure SearchTimerTick(Sender: TObject);
    procedure ExecuteSearch;
    function GetShowButton: Boolean;
    procedure SetShowButton(Value: Boolean);
    function GetButtonDropDownMenu: TPopupMenu;
    procedure SetButtonDropDownMenu(Value: TPopupMenu);
    function GetClearHint: TTranslateString;
    procedure SetClearHint(const Value: TTranslateString);
    function StoreClearHint: Boolean;
    procedure SetShowIcon(Value: Boolean);
    procedure SetShowClearButton(Value: Boolean);
    procedure SetClearOnlyWhenNotEmpty(Value: Boolean);
    function ClearButtonShown: Boolean;
    function ClearButtonBounds: TRect;
    procedure SetButtonImageIndex(Value: TImageIndex);
    procedure SetClearImageIndex(Value: TImageIndex);
    procedure ReadLegacyAction(Reader: TReader);
    procedure ClearClicked(Sender: TObject);
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    procedure DefineProperties(Filer: TFiler); override;
    function CreateButton: TModernButton; override;
    procedure LeadingImageChanged(Sender: TObject); override;
    function ButtonBounds: TRect; override;
    function ContentArea: TRect; override;
    procedure UpdateEmbeddedLayout; override;
    function DefaultLeadingImageSize: Integer; override;
    procedure PaintDefaultLeadingImage(const Bounds: TRect); override;
    procedure Changed; override;
    procedure Loaded; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property RoundedCorners default True;
    property ShowButton: Boolean read GetShowButton write SetShowButton stored False;
    property ShowIcon: Boolean read FShowIcon write SetShowIcon default True;
    property ShowClearButton: Boolean read FShowClearButton write SetShowClearButton default True;
    property ClearOnlyWhenNotEmpty: Boolean read FClearOnlyWhenNotEmpty write SetClearOnlyWhenNotEmpty default False;
    property ButtonImageIndex: TImageIndex read FButtonImageIndex write SetButtonImageIndex default -1;
    property ButtonDropDownMenu: TPopupMenu read GetButtonDropDownMenu write SetButtonDropDownMenu stored False;
    property ClearHint: TTranslateString read GetClearHint write SetClearHint stored StoreClearHint;
    property ClearImageIndex: TImageIndex read FClearImageIndex write SetClearImageIndex default -1;
    property OnClearClick: TNotifyEvent read FOnClearClick write FOnClearClick;
    property SearchDelay: Integer read FSearchDelay write SetSearchDelay default 0;
    property History: TStrings read GetHistory write SetHistory;
    property HistoryMax: Integer read FHistoryMax write SetHistoryMax default 10;
    property OnSearch: TNotifyEvent read FOnSearch write FOnSearch;
  end;

implementation

uses
  Graphics, Forms, Math, TypInfo, LazUTF8, ModernComponentGuard;

resourcestring
  SClearSearch = 'Clear search';

type
  TSearchReader = class(TReader);

  TSearchActionButton = class(TModernEditEmbeddedButton)
  protected
    procedure Paint; override;
  end;

  TSearchClearButton = class(TModernButton)
  protected
    procedure Paint; override;
  end;

function SearchButtonImage(Box: TModernSearchBox; Index, PPI: Integer; Scale: Double): TScaledImageListResolution;
begin
  Result := Default(TScaledImageListResolution);
  if (Box.Images <> nil) and (Index >= 0) and (Index < Box.Images.Count) then
    Result := Box.Images.ResolutionForPPI[Box.ImageWidth, PPI, Scale];
end;

procedure DrawSearchButtonImage(Canvas: TCanvas; const Bounds: TRect; const Image: TScaledImageListResolution;
  Index: TImageIndex; Enabled: Boolean);
var
  Fit: Double;
  W, H, X, Y: Integer;
begin
  if (Bounds.Right <= Bounds.Left) or (Bounds.Bottom <= Bounds.Top) or (Image.Width <= 0) or
    (Image.Height <= 0) then
    Exit;
  Fit := Min(1.0, Min((Bounds.Right - Bounds.Left) / Image.Width, (Bounds.Bottom - Bounds.Top) / Image.Height));
  W   := Max(1, Round(Image.Width * Fit));
  H   := Max(1, Round(Image.Height * Fit));
  X   := Bounds.Left + (Bounds.Right - Bounds.Left - W) div 2;
  Y   := Bounds.Top + (Bounds.Bottom - Bounds.Top - H) div 2;
  if (W = Image.Width) and (H = Image.Height) then
    Image.Draw(Canvas, X, Y, Index, Enabled)
  else
    Image.StretchDraw(Canvas, Index, Rect(X, Y, X + W, Y + H), Enabled);
end;

procedure TSearchActionButton.Paint;
var
  Image: TScaledImageListResolution;
  Index: TImageIndex;
  R: TRect;
begin
  Index := TModernSearchBox(Owner).ButtonImageIndex;
  Image := SearchButtonImage(TModernSearchBox(Owner), Index, Font.PixelsPerInch, GetCanvasScaleFactor);
  if not Image.Valid then
  begin
    inherited Paint;
    Exit;
  end;
  UpdateState(False);
  R := ClientRect;
  PaintBackground(R);
  DrawSearchButtonImage(Canvas, R, Image, Index, IsEnabled);
end;

procedure TSearchClearButton.Paint;
var
  Image: TScaledImageListResolution;
  Index: TImageIndex;
  R: TRect;
  Span, Stroke: Integer;
begin
  if Parent is TModernSearchBox then
  begin
    Index := TModernSearchBox(Parent).ClearImageIndex;
    Image := SearchButtonImage(TModernSearchBox(Parent), Index, Font.PixelsPerInch, GetCanvasScaleFactor);
    if Image.Valid then
    begin
      UpdateState(False);
      R := ClientRect;
      PaintBackground(R);
      DrawSearchButtonImage(Canvas, R, Image, Index, IsEnabled);
      Exit;
    end;
  end;
  inherited Paint;
  Stroke := Max(1, Scale96ToFont(1));
  Span   := Min(Scale96ToFont(4), (Min(ClientWidth, ClientHeight) - Stroke) div 2);
  DrawModernCross(Canvas, ClientRect, Span, Stroke,
    EffectiveSymbolColor(Font.Color), GetCanvasScaleFactor);
end;

constructor TModernSearchBox.Create(AOwner: TComponent);
begin
  FButtonImageIndex := -1;
  FClearImageIndex  := -1;
  FShowClearButton := True;
  FShowIcon := True;
  inherited Create(AOwner);
  FHistoryMax := 10;
  FHistory := TStringList.Create;
  FHistory.OnChange := @HistoryChanged;
  FSearchTimer := TTimer.Create(Self);
  FSearchTimer.Enabled := False;
  FSearchTimer.OnTimer := @SearchTimerTick;
  RoundedCorners := True;
  Button.Caption := '⋯';
  Button.Transparent := True;
  Button.Flat  := True;
  FClearButton := TSearchClearButton.Create(nil);
  FClearButton.Transparent := True;
  FClearButton.ControlStyle := FClearButton.ControlStyle + [csNoDesignVisible, csNoDesignSelectable];
  FClearButton.Flat := True;
  FClearButton.Hint := SClearSearch;
  FClearButton.ShowHint := True;
  FClearButton.OnClick := @ClearClicked;
  FClearButton.Parent := Self;
  VisualChanged(Self);
end;

destructor TModernSearchBox.Destroy;
begin
  FreeAndNil(FSearchTimer);
  FreeAndNil(FHistory);
  FreeAndNil(FClearButton);
  inherited Destroy;
end;

function TModernSearchBox.GetShowButton: Boolean;
begin
  Result := (Button <> nil) and TModernEditEmbeddedButton(Button).Visible;
end;

procedure TModernSearchBox.SetShowButton(Value: Boolean);
begin
  if Button <> nil then Button.Visible := Value;
end;

function TModernSearchBox.GetButtonDropDownMenu: TPopupMenu;
begin
  Result := Button.DropDownMenu;
end;

procedure TModernSearchBox.SetButtonDropDownMenu(Value: TPopupMenu);
begin
  Button.DropDownMenu := Value;
end;

function TModernSearchBox.GetClearHint: TTranslateString;
begin
  Result := FClearButton.Hint;
end;

procedure TModernSearchBox.SetClearHint(const Value: TTranslateString);
begin
  FClearButton.Hint := Value;
end;

function TModernSearchBox.StoreClearHint: Boolean;
begin
  Result := ClearHint <> SClearSearch;
end;

procedure TModernSearchBox.SetShowIcon(Value: Boolean);
begin
  if FShowIcon = Value then Exit;
  FShowIcon := Value;
  LeadingImageChanged(Self);
end;

procedure TModernSearchBox.SetShowClearButton(Value: Boolean);
begin
  if FShowClearButton = Value then Exit;
  FShowClearButton := Value;
  VisualChanged(Self);
end;

procedure TModernSearchBox.SetClearOnlyWhenNotEmpty(Value: Boolean);
begin
  if FClearOnlyWhenNotEmpty = Value then Exit;
  FClearOnlyWhenNotEmpty := Value;
  VisualChanged(Self);
end;

function TModernSearchBox.ClearButtonShown: Boolean;
begin
  Result := (FClearButton <> nil) and FShowClearButton and
    (not FClearOnlyWhenNotEmpty or (Text <> ''));
end;

function TModernSearchBox.ClearButtonBounds: TRect;
var
  LeftLimit, SlotWidth: Integer;
begin
  Result := inherited ButtonBounds;
  LeftLimit    := Min(Result.Right, FieldBounds.Left + EmbeddedButtonInset + Scale96ToFont(20));
  SlotWidth := Min(Result.Width, (Result.Right - LeftLimit) div (1 + Ord(ActionButtonShown)));
  Result.Left := Result.Right - SlotWidth;
end;

function TModernSearchBox.ButtonBounds: TRect;
var
  ClearArea: TRect;
begin
  Result := inherited ButtonBounds;
  if ClearButtonShown then
  begin
    ClearArea := ClearButtonBounds;
    Result.Right := ClearArea.Left;
    Result.Left := Result.Right - ClearArea.Width;
  end;
end;

function TModernSearchBox.ContentArea: TRect;
var
  Trailing: TRect;
begin
  Result := inherited ContentArea;
  if not ActionButtonShown and ClearButtonShown then
  begin
    Trailing := ClearButtonBounds;
    Result.Right := Min(Result.Right, Max(Result.Left, Trailing.Left - Padding.Right));
  end;
end;

procedure TModernSearchBox.UpdateEmbeddedLayout;
var
  R: TRect;
begin
  inherited UpdateEmbeddedLayout;
  if FClearButton = nil then
    Exit;
  R := ClearButtonBounds;
  FClearButton.Visible := ClearButtonShown and not IsRectEmpty(R);
  FClearButton.SetEmbeddedCornerRadius(Max(0, FieldCornerRadius - EmbeddedButtonInset));
  if not EqualRect(FClearButton.BoundsRect, R) then
    FClearButton.BoundsRect := R;
end;

function TModernSearchBox.DefaultLeadingImageSize: Integer;
begin
  if FShowIcon then Result := Scale96ToFont(16)
  else Result := 0;
end;

procedure TModernSearchBox.PaintDefaultLeadingImage(const Bounds: TRect);
begin
  if FShowIcon then
    DrawModernMagnifier(Canvas, Bounds, EffectiveTextColor, GetCanvasScaleFactor);
end;

function TModernSearchBox.CreateButton: TModernButton;
begin
  Result := TSearchActionButton.Create(Self);
end;

procedure TModernSearchBox.DefineProperties(Filer: TFiler);
begin
  inherited DefineProperties(Filer);
  Filer.DefineProperty('OnAction', @ReadLegacyAction, nil, False);
end;

procedure TModernSearchBox.ReadLegacyAction(Reader: TReader);
begin
  TSearchReader(Reader).ReadPropValue(Self, GetPropInfo(Self, 'OnButtonClick'));
end;

procedure TModernSearchBox.SetButtonImageIndex(Value: TImageIndex);
begin
  if FButtonImageIndex = Value then
    Exit;
  FButtonImageIndex := Value;
  if Button <> nil then
    Button.Invalidate;
end;

procedure TModernSearchBox.SetClearImageIndex(Value: TImageIndex);
begin
  if FClearImageIndex = Value then
    Exit;
  FClearImageIndex := Value;
  if FClearButton <> nil then
    FClearButton.Invalidate;
end;

procedure TModernSearchBox.LeadingImageChanged(Sender: TObject);
begin
  inherited LeadingImageChanged(Sender);
  if csDestroying in ComponentState then
    Exit;
  if Button <> nil then
    Button.Invalidate;
  if FClearButton <> nil then
    FClearButton.Invalidate;
end;

procedure TModernSearchBox.ClearClicked(Sender: TObject);
begin
  if ReadOnly or not IsEnabled then
    Exit;
  if Assigned(FOnClearClick) then
    FOnClearClick(Self)
  else
  if Text <> '' then
    Clear;
end;

procedure TModernSearchBox.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited WMGetDlgCode(Message);
  if Message.CharCode in [VK_RETURN, VK_ESCAPE] then
    Message.Result := Message.Result or DLGC_WANTALLKEYS;
end;

procedure TModernSearchBox.SetSearchDelay(Value: Integer);
begin
  Value := Max(0, Value);
  if FSearchDelay = Value then Exit;
  FSearchDelay := Value;
  FSearchTimer.Enabled := False;
  if Value > 0 then FSearchTimer.Interval := Value;
end;

procedure TModernSearchBox.SetHistoryMax(Value: Integer);
begin
  FHistoryMax := Max(0, Value);
  HistoryChanged(FHistory);
end;

function TModernSearchBox.GetHistory: TStrings;
begin
  Result := FHistory;
end;

procedure TModernSearchBox.SetHistory(Value: TStrings);
begin
  FHistory.Assign(Value);
end;

procedure TModernSearchBox.HistoryChanged(Sender: TObject);
begin
  if (csLoading in ComponentState) or (FHistory.Count <= FHistoryMax) then Exit;
  FHistory.BeginUpdate;
  try
    while FHistory.Count > FHistoryMax do FHistory.Delete(FHistory.Count - 1);
  finally
    FHistory.EndUpdate;
  end;
end;

procedure TModernSearchBox.Loaded;
begin
  inherited Loaded;
  HistoryChanged(FHistory);
end;

procedure TModernSearchBox.Changed;
var
  Host: TCustomForm;
  Guard: TModernComponentGuard;
  RestoreAutoSelect: Boolean;
begin
  if (FSearchTimer <> nil) and (FSearchDelay > 0) and
    (ComponentState * [csLoading, csDesigning, csDestroying] = []) then
  begin
    FSearchTimer.Enabled := False;
    FSearchTimer.Enabled := True;
  end;
  Host := GetParentForm(Self);
  if (Host = nil) or not Focused or
    (ComponentState * [csLoading, csDesigning, csDestroying] <> []) then
  begin
    inherited Changed;
    Exit;
  end;
  Guard := TModernComponentGuard.Create(Self);
  try
    inherited Changed;
    if (Guard.Target <> nil) and not Focused and (GetParentForm(Self) = Host) and
      (Screen.ActiveCustomForm = Host) and CanFocus then
    begin
      RestoreAutoSelect := AutoSelect;
      AutoSelect := False;
      try
        SetFocus;
      finally
        if (Guard.Target <> nil) and RestoreAutoSelect then AutoSelect := True;
      end;
    end;
  finally
    Guard.Free;
  end;
end;

procedure TModernSearchBox.SearchTimerTick(Sender: TObject);
begin
  FSearchTimer.Enabled := False;
  if IsEnabled and Assigned(FOnSearch) then FOnSearch(Self);
end;

procedure TModernSearchBox.ExecuteSearch;
var
  Index: Integer;
begin
  FSearchTimer.Enabled := False;
  if (FHistoryMax > 0) and (Trim(Text) <> '') then
  begin
    Index := FHistory.IndexOf(Text);
    if Index >= 0 then FHistory.Move(Index, 0)
    else FHistory.Insert(0, Text);
  end;
  if Assigned(FOnSearch) then FOnSearch(Self);
end;

procedure TModernSearchBox.KeyDown(var Key: Word; Shift: TShiftState);
var
  KeyMessage: TLMKey;
  Guard: TModernComponentGuard;
begin
  inherited KeyDown(Key, Shift);
  if (Shift <> []) or not Enabled then
    Exit;
  case Key of
    VK_RETURN:
    begin
      Key := 0;
      // Consuming Enter here suppresses CN_CHAR. Allow KeyPreview and
      // OnKeyPress to veto the search before updating the history.
      KeyMessage := Default(TLMKey);
      KeyMessage.CharCode := VK_RETURN;
      Guard := TModernComponentGuard.Create(Self);
      try
        if DoKeyPress(KeyMessage) or (Guard.Target = nil) then Exit;
        if KeyMessage.CharCode = VK_RETURN then
          ExecuteSearch
        else if (KeyMessage.CharCode >= 32) and (KeyMessage.CharCode <> 127)
          and Enabled and not ReadOnly then
          SelText := UnicodeToUTF8(KeyMessage.CharCode);
      finally
        Guard.Free;
      end;
    end;
    VK_ESCAPE:
      if FShowClearButton and not ReadOnly and (Text <> '') then
      begin
        Key := 0;
        ClearClicked(Self);
      end;
  end;
end;

end.
