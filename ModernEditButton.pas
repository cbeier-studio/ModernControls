unit ModernEditButton;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Controls, ImgList, LCLType, ModernMaskEdit, ModernButton;

type
  TModernEditEmbeddedButton = class(TModernButton)
  private
    FRequestedVisible, FFocusSuppressed: Boolean;
    procedure SetFocusSuppressed(Value: Boolean);
  protected
    procedure SetVisible(Value: Boolean); override;
    procedure Activate; virtual;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Click; override;
  published
    { An empty caption must override the editor constructor caption. }
    property Caption nodefault;
    property Visible: Boolean read FRequestedVisible write SetVisible default True;
  end;

  TModernEditButton = class(TCustomModernMaskEdit)
  private
    FButton: TModernButton;
    FReadButtonWidthDefault: Boolean;
    FButtonWidth: Integer;
    FLinkedButtonImages: TCustomImageList;
    FButtonOnlyWhenFocused, FEditHasFocus: Boolean;
    FButtonShortCut: TShortCut;
    FOnButtonClick: TNotifyEvent;
    function GetFlat: Boolean;
    procedure SetFlat(Value: Boolean);
    function GetButtonEnabled: Boolean;
    procedure SetButtonEnabled(Value: Boolean);
    function GetButtonHint: TTranslateString;
    procedure SetButtonHint(const Value: TTranslateString);
    function GetButtonCaption: TCaption;
    procedure SetButtonCaption(const Value: TCaption);
    function GetButtonImageIndex: TImageIndex;
    procedure SetButtonImageIndex(Value: TImageIndex);
    function GetButtonDisabledImageIndex: TImageIndex;
    procedure SetButtonDisabledImageIndex(Value: TImageIndex);
    procedure SetButtonOnlyWhenFocused(AValue: Boolean);
    procedure SetButtonWidth(AValue: Integer);
    procedure ButtonVisibilityChanged(Sender: TObject);
  protected
    function ActionButtonShown: Boolean;
    procedure SetImages(AValue: TCustomImageList); override;
    procedure SetImageWidth(AValue: Integer); override;
    procedure ReadState(Reader: TReader); override;
    procedure LeadingImageChanged(Sender: TObject); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    function ButtonBounds: TRect; virtual;
    function CreateButton: TModernButton; virtual;
    function ContentArea: TRect; override;
    procedure UpdateEmbeddedLayout; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Button: TModernButton read FButton;
    property Flat: Boolean read GetFlat write SetFlat stored False;
    property ButtonEnabled: Boolean read GetButtonEnabled write SetButtonEnabled stored False;
    property ButtonHint: TTranslateString read GetButtonHint write SetButtonHint stored False;
    property ButtonCaption: TCaption read GetButtonCaption write SetButtonCaption stored False;
    property ButtonImageIndex: TImageIndex read GetButtonImageIndex write SetButtonImageIndex stored False;
    property ButtonDisabledImageIndex: TImageIndex read GetButtonDisabledImageIndex write SetButtonDisabledImageIndex stored False;
    property ButtonShortCut: TShortCut read FButtonShortCut write FButtonShortCut default VK_F4;
    property OnButtonClick: TNotifyEvent read FOnButtonClick write FOnButtonClick;
    property ButtonOnlyWhenFocused: Boolean read FButtonOnlyWhenFocused
      write SetButtonOnlyWhenFocused default False;
    property ButtonWidth: Integer read FButtonWidth write SetButtonWidth nodefault;
  end;

implementation

uses Menus, Math, Forms, Graphics, LCLIntf;

type
  TEditButtonClickGuard = class(TComponent)
  public
    Editor: TModernEditButton;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  end;

procedure TEditButtonClickGuard.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent = Editor) then
    Editor := nil;
  inherited Notification(AComponent, Operation);
end;

constructor TModernEditEmbeddedButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FRequestedVisible := True;
end;

procedure TModernEditEmbeddedButton.SetVisible(Value: Boolean);
begin
  FRequestedVisible := Value;
  inherited SetVisible(Value and not FFocusSuppressed);
end;

procedure TModernEditEmbeddedButton.SetFocusSuppressed(Value: Boolean);
begin
  if FFocusSuppressed = Value then
    Exit;
  FFocusSuppressed := Value;
  inherited SetVisible(FRequestedVisible and not Value);
end;

procedure TModernEditEmbeddedButton.Activate;
begin
  inherited Click;
end;

procedure TModernEditEmbeddedButton.Click;
var
  Editor: TModernEditButton;
  Guard: TEditButtonClickGuard;
begin
  if (Owner is TModernEditButton) and Assigned(TModernEditButton(Owner).FOnButtonClick) then
  begin
    Editor := TModernEditButton(Owner);
    Guard  := TEditButtonClickGuard.Create(nil);
    try
      Guard.Editor := Editor;
      Editor.FreeNotification(Guard);
      Activate;
      Editor := Guard.Editor;
      if (Editor <> nil) and Assigned(Editor.FOnButtonClick) then
        Editor.FOnButtonClick(Editor);
    finally
      if Guard.Editor <> nil then
        Guard.Editor.RemoveFreeNotification(Guard);
      Guard.Free;
    end;
  end
  else
    Activate;
end;

constructor TModernEditButton.Create(AOwner: TComponent);
begin
  FButtonShortCut := VK_F4;
  inherited Create(AOwner);
  { The embedded button is positioned by UpdateEmbeddedLayout. Do not let
    LCL AutoSize move it to the origin between resize passes. }
  ControlStyle := ControlStyle + [csAutoSizeKeepChildLeft, csAutoSizeKeepChildTop];
  FButtonWidth := 23;
  FButton      := CreateButton;
  FButton.SetSubComponent(True);
  FButton.Parent  := Self;
  FButton.Caption := '…';
  FButton.AddHandlerOnVisibleChanged(@ButtonVisibilityChanged);
  VisualChanged(Self);
end;

function TModernEditButton.CreateButton: TModernButton;
begin
  Result := TModernEditEmbeddedButton.Create(Self);
end;

destructor TModernEditButton.Destroy;
begin
  FButton.Free;
  inherited Destroy;
end;

procedure TModernEditButton.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent = FButton) then
    FButton := nil;
  inherited Notification(AComponent, Operation);
end;

procedure TModernEditButton.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  { Button streams through its published property, including when Self is Root. }
  for I := 0 to ControlCount - 1 do
    if (Controls[I] <> FButton) and (Controls[I] <> EditLabel) and
      (Controls[I] <> MessageLabel) and (Controls[I].Owner = Root) then
      Proc(Controls[I]);
end;

procedure TModernEditButton.Loaded;
begin
  inherited Loaded;
  if (FButton <> nil) and ((FButton.Images = nil) or (FButton.Images = Images)) then
  begin
    FLinkedButtonImages := Images;
    FButton.Images := Images;
  end;
  VisualChanged(Self);
end;

function TModernEditButton.GetFlat: Boolean;
begin
  Result := (FButton <> nil) and FButton.Flat;
end;

procedure TModernEditButton.SetFlat(Value: Boolean);
begin
  if FButton <> nil then FButton.Flat := Value;
end;

function TModernEditButton.GetButtonEnabled: Boolean;
begin
  Result := (FButton <> nil) and FButton.Enabled;
end;

procedure TModernEditButton.SetButtonEnabled(Value: Boolean);
begin
  if FButton <> nil then FButton.Enabled := Value;
end;

function TModernEditButton.GetButtonHint: TTranslateString;
begin
  Result := '';
  if FButton <> nil then Result := FButton.Hint;
end;

procedure TModernEditButton.SetButtonHint(const Value: TTranslateString);
begin
  if FButton = nil then Exit;
  FButton.Hint := Value;
  if Value <> '' then FButton.ShowHint := True;
end;

function TModernEditButton.GetButtonCaption: TCaption;
begin
  Result := '';
  if FButton <> nil then Result := FButton.Caption;
end;

procedure TModernEditButton.SetButtonCaption(const Value: TCaption);
begin
  if FButton <> nil then FButton.Caption := Value;
end;

function TModernEditButton.GetButtonImageIndex: TImageIndex;
begin
  Result := -1;
  if FButton <> nil then Result := FButton.ImageIndex;
end;

procedure TModernEditButton.SetButtonImageIndex(Value: TImageIndex);
begin
  if FButton = nil then Exit;
  FButton.ImageIndex := Value;
  LeadingImageChanged(Self);
end;

function TModernEditButton.GetButtonDisabledImageIndex: TImageIndex;
begin
  Result := -1;
  if FButton <> nil then Result := FButton.DisabledImageIndex;
end;

procedure TModernEditButton.SetButtonDisabledImageIndex(Value: TImageIndex);
begin
  if FButton = nil then Exit;
  FButton.DisabledImageIndex := Value;
  LeadingImageChanged(Self);
end;

procedure TModernEditButton.SetImages(AValue: TCustomImageList);
begin
  if (AValue <> Images) and (FButton <> nil) and
    (ComponentState * [csLoading, csDestroying] = []) and
    ((Images = nil) or not (csDestroying in Images.ComponentState)) then
  begin
    FLinkedButtonImages := AValue;
    FButton.Images := AValue;
  end;
  inherited SetImages(AValue);
end;

procedure TModernEditButton.LeadingImageChanged(Sender: TObject);
begin
  if (FButton <> nil) and not (csDestroying in ComponentState) and
    ((FButton.Images = nil) or (FButton.Images = FLinkedButtonImages)) then
  begin
    FLinkedButtonImages := Images;
    FButton.Images := FLinkedButtonImages;
  end;
  inherited LeadingImageChanged(Sender);
end;

procedure TModernEditButton.ReadState(Reader: TReader);
begin
  // Preserve the width of forms written before the new default.
  if not FReadButtonWidthDefault then
  begin
    FReadButtonWidthDefault := True;
    ButtonWidth := 28;
  end;
  inherited ReadState(Reader);
end;

procedure TModernEditButton.SetButtonWidth(AValue: Integer);
begin
  AValue := EnsureRange(AValue, 1, High(SmallInt));
  if AValue = FButtonWidth then
    Exit;
  FButtonWidth := AValue;
  VisualChanged(Self);
end;

procedure TModernEditButton.ButtonVisibilityChanged(Sender: TObject);
begin
  VisualChanged(Self);
end;

procedure TModernEditButton.SetButtonOnlyWhenFocused(AValue: Boolean);
begin
  if FButtonOnlyWhenFocused = AValue then
    Exit;
  FButtonOnlyWhenFocused := AValue;
  VisualChanged(Self);
end;

function TModernEditButton.ActionButtonShown: Boolean;
begin
  Result := (FButton <> nil) and FButton.Visible and
    (not FButtonOnlyWhenFocused or FEditHasFocus or (csDesigning in ComponentState));
end;

procedure TModernEditButton.SetImageWidth(AValue: Integer);
begin
  if AValue = ImageWidth then
    Exit;
  inherited SetImageWidth(AValue);
  if FButton <> nil then
    FButton.ImageWidth := ImageWidth;
end;

procedure TModernEditButton.DoEnter;
begin
  FEditHasFocus := True;
  VisualChanged(Self);
  inherited DoEnter;
end;

procedure TModernEditButton.DoExit;
begin
  FEditHasFocus := False;
  VisualChanged(Self);
  inherited DoExit;
end;

function TModernEditButton.ButtonBounds: TRect;
var
  Inset, W: Integer;
begin
  Result := FieldBounds;
  Inset := EmbeddedButtonInset;
  InflateRect(Result, -Inset, -Inset);
  W := Min(ScaleFieldMetric(FButtonWidth), Max(0, Result.Right - Result.Left));
  Result.Left := Result.Right - W;
  Result.Bottom := Max(Result.Top, Result.Bottom);
end;

function TModernEditButton.ContentArea: TRect;
var
  R: TRect;
begin
  Result := inherited ContentArea;
  if not ActionButtonShown then
    Exit;
  R := ButtonBounds;
  if (R.Right > R.Left) and (R.Bottom > R.Top) then
    Result.Right := Max(Result.Left, Min(Result.Right, R.Left - Padding.Right));
end;

procedure TModernEditButton.UpdateEmbeddedLayout;
var
  R: TRect;
begin
  if (FButton <> nil) and not (csDestroying in ComponentState) then
  begin
    if FButton is TModernEditEmbeddedButton then
      TModernEditEmbeddedButton(FButton).SetFocusSuppressed(
        FButtonOnlyWhenFocused and not FEditHasFocus and not (csDesigning in ComponentState));
    R := ButtonBounds;
    if not ActionButtonShown then
      R := Types.Rect(0, 0, 0, 0);
    FButton.SetEmbeddedCornerRadius(Max(0, FieldCornerRadius - EmbeddedButtonInset));
    if not EqualRect(FButton.BoundsRect, R) then
      FButton.BoundsRect := R;
  end;
end;

procedure TModernEditButton.KeyDown(var Key: Word; Shift: TShiftState);
begin
  if (Key = 0) or (FButtonShortCut = 0) or (ShortCut(Key, Shift) <> FButtonShortCut) or
    not (Focused or FEditHasFocus) or not IsEnabled or (FButton = nil) or not FButton.Enabled or
    not ActionButtonShown then
  begin
    inherited KeyDown(Key, Shift);
    Exit;
  end;
  Key := 0;
  FButton.Click;
end;

end.
