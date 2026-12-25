unit ModernTDINotebook;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Controls, Forms, Graphics, ModernThemeManager;

type
  TModernTDIBeforeActivateEvent = procedure(Sender: TObject;
    CurrentForm, NewForm: TCustomForm; var Allow: Boolean) of object;
  TModernTDIBeforeCloseEvent = procedure(Sender: TObject;
    PageForm: TCustomForm; var Allow: Boolean) of object;

  TModernTDINotebook = class(TCustomControl)
  private
    FPages, FClosingForms: TFPList;
    FActiveForm: TCustomForm;
    FVisibleForm: TCustomForm;
    FReportedForm: TCustomForm;
    FUpdating: Boolean;
    FPagesChanged: Boolean;
    FThemeBinding: TModernControlTheme;
    FOnBeforeActivate: TModernTDIBeforeActivateEvent;
    FOnBeforeClose: TModernTDIBeforeCloseEvent;
    FOnPagesChanged, FOnActiveFormChanged: TNotifyEvent;
    function GetPage(Index: Integer): TCustomForm;
    function GetPageCount: Integer;
    function GetActiveIndex: Integer;
    procedure SetActiveIndex(AValue: Integer);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure RemovePage(Index: Integer);
    procedure UpdatePages;
  protected
    class function GetControlClassDefaultSize: TSize; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function AddForm(AForm: TCustomForm): Boolean;
    function ActivateForm(AForm: TCustomForm): Boolean;
    function CloseForm(AForm: TCustomForm): Boolean;
    function CloseActiveForm: Boolean;
    function ClosePage(AIndex: Integer): Boolean;
    procedure CloseAllForms;
    procedure FirstPage;
    procedure LastPage;
    function IndexOf(AForm: TCustomForm): Integer;
    property Pages[Index: Integer]: TCustomForm read GetPage;
    property PageCount: Integer read GetPageCount;
    property ActiveForm: TCustomForm read FActiveForm;
    property ActiveIndex: Integer read GetActiveIndex write SetActiveIndex;
  published
    property Align;
    property Anchors;
    property BorderSpacing;
    property Color default clWindow;
    property Constraints;
    property Enabled;
    property ParentColor default False;
    property PopupMenu;
    property TabOrder;
    property Visible;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property OnResize;
    property OnBeforeActivate: TModernTDIBeforeActivateEvent read FOnBeforeActivate write FOnBeforeActivate;
    property OnBeforeClose: TModernTDIBeforeCloseEvent read FOnBeforeClose write FOnBeforeClose;
    property OnPagesChanged: TNotifyEvent read FOnPagesChanged write FOnPagesChanged;
    property OnActiveFormChanged: TNotifyEvent read FOnActiveFormChanged write FOnActiveFormChanged;
  end;

implementation

uses
  SysUtils, ModernComponentGuard;

constructor TModernTDINotebook.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPages := TFPList.Create;
  FClosingForms := TFPList.Create;
  ControlStyle := ControlStyle + [csOpaque] - [csAcceptsControls];
  ParentColor := False;
  Color := clWindow;
end;

destructor TModernTDINotebook.Destroy;
var
  Page: TCustomForm;
begin
  FUpdating := True;
  if FPages <> nil then
    while FPages.Count > 0 do
    begin
      Page := GetPage(FPages.Count - 1);
      RemovePage(FPages.Count - 1);
      Page.RemoveFreeNotification(Self);
      if not (csDestroying in Page.ComponentState) then
        Page.Free;
    end;
  if FClosingForms <> nil then
    while FClosingForms.Count > 0 do
    begin
      Page := TCustomForm(FClosingForms.Last);
      FClosingForms.Delete(FClosingForms.Count - 1);
      Page.RemoveFreeNotification(Self);
      if not (csDestroying in Page.ComponentState) then
        Page.Free;
    end;
  FreeAndNil(FClosingForms);
  FreeAndNil(FPages);
  inherited Destroy;
end;

class function TModernTDINotebook.GetControlClassDefaultSize: TSize;
begin
  Result := Size(320, 200);
end;

procedure TModernTDINotebook.GetChildren(Proc: TGetChildProc; Root: TComponent);
begin
  // Hosted forms are runtime pages and keep their own form resources.
end;

function TModernTDINotebook.GetPage(Index: Integer): TCustomForm;
begin
  Result := TCustomForm(FPages[Index]);
end;

function TModernTDINotebook.GetPageCount: Integer;
begin
  Result := FPages.Count;
end;

function TModernTDINotebook.IndexOf(AForm: TCustomForm): Integer;
begin
  Result := FPages.IndexOf(AForm);
end;

function TModernTDINotebook.GetActiveIndex: Integer;
begin
  Result := IndexOf(FActiveForm);
end;

procedure TModernTDINotebook.SetActiveIndex(AValue: Integer);
begin
  if AValue = -1 then
    ActivateForm(nil)
  else
    ActivateForm(Pages[AValue]);
end;

function TModernTDINotebook.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernTDINotebook.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
end;

procedure TModernTDINotebook.Paint;
var
  Palette: TModernTheme;
begin
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  Canvas.Brush.Style := bsSolid;
  if Palette <> nil then
    Canvas.Brush.Color := Palette.CanvasColor
  else
    Canvas.Brush.Color := GetRGBColorResolvingParent;
  Canvas.FillRect(ClientRect);
end;

procedure TModernTDINotebook.RemovePage(Index: Integer);
var
  Page: TCustomForm;
begin
  Page := Pages[Index];
  FPages.Delete(Index);
  FPagesChanged := True;
  if FVisibleForm = Page then
    FVisibleForm := nil;
  if FActiveForm = Page then
  begin
    FActiveForm := nil;
    if PageCount > 0 then
    begin
      if Index = PageCount then
        Dec(Index);
      FActiveForm := Pages[Index];
    end;
  end;
end;

procedure TModernTDINotebook.Notification(AComponent: TComponent; Operation: TOperation);
var
  Index: Integer;
begin
  inherited Notification(AComponent, Operation);
  if (Operation <> opRemove) or (FPages = nil) or
    not (AComponent is TCustomForm) then
    Exit;
  if FClosingForms <> nil then
    FClosingForms.Remove(AComponent);
  Index := IndexOf(TCustomForm(AComponent));
  if Index < 0 then
    Exit;
  RemovePage(Index);
  if not FUpdating and not (csDestroying in ComponentState) then
    UpdatePages;
end;

procedure TModernTDINotebook.UpdatePages;
var
  Previous: TCustomForm;
begin
  FUpdating := True;
  try
    repeat
      if FVisibleForm <> FActiveForm then
      begin
        Previous := FVisibleForm;
        FVisibleForm := nil;
        if Previous <> nil then
          Previous.Hide;
        FVisibleForm := FActiveForm;
        if FVisibleForm <> nil then
          FVisibleForm.Visible := True;
      end;
      if FPagesChanged then
      begin
        FPagesChanged := False;
        if Assigned(FOnPagesChanged) then
          FOnPagesChanged(Self);
      end;
      if (FVisibleForm = FActiveForm) and (FReportedForm <> FActiveForm) then
      begin
        FReportedForm := FActiveForm;
        if Assigned(FOnActiveFormChanged) then
          FOnActiveFormChanged(Self);
      end;
    until not FPagesChanged and (FVisibleForm = FActiveForm);
  finally
    FUpdating := False;
  end;
end;

function TModernTDINotebook.AddForm(AForm: TCustomForm): Boolean;
begin
  Result := False;
  if FUpdating or ([csDesigning, csDestroying] * ComponentState <> []) or
    (AForm = nil) or (AForm.Parent <> nil) or (AForm.Visible) or
    (AForm.FormStyle <> fsNormal) or (AForm = Application.MainForm) or
    (fsModal in AForm.FormState) or (csDestroying in AForm.ComponentState) or
    AForm.IsParentOf(Self) then
    Exit;

  FUpdating := True;
  try
    AForm.FreeNotification(Self);
    FPages.Add(AForm);
    try
      AForm.BorderStyle := bsNone;
      AForm.WindowState := wsNormal;
      AForm.Align := alClient;
      AForm.Parent := Self;
    except
      if IndexOf(AForm) >= 0 then
      begin
        FPages.Remove(AForm);
        AForm.RemoveFreeNotification(Self);
        if AForm.Parent = Self then
          AForm.Parent := nil;
      end;
      raise;
    end;
    Result := IndexOf(AForm) >= 0;
    if Result then
    begin
      FPagesChanged := True;
      if PageCount = 1 then
        FActiveForm := AForm;
    end;
  finally
    UpdatePages;
  end;
end;

function TModernTDINotebook.ActivateForm(AForm: TCustomForm): Boolean;
var
  Allow: Boolean;
begin
  Result := False;
  if FUpdating or (csDestroying in ComponentState) or
    ((AForm <> nil) and (IndexOf(AForm) < 0)) then
    Exit;
  if AForm = FActiveForm then
    Exit(True);

  FUpdating := True;
  try
    Allow := True;
    if Assigned(FOnBeforeActivate) then
      FOnBeforeActivate(Self, FActiveForm, AForm, Allow);
    if Allow and ((AForm = nil) or (IndexOf(AForm) >= 0)) then
    begin
      FActiveForm := AForm;
      Result := True;
    end;
  finally
    UpdatePages;
  end;
  Result := Result and (FActiveForm = AForm);
end;

function TModernTDINotebook.CloseForm(AForm: TCustomForm): Boolean;
var
  Allow: Boolean;
  Index: Integer;
  Guard: TModernComponentGuard;
begin
  Result := False;
  if FUpdating or (csDestroying in ComponentState) or (IndexOf(AForm) < 0) then
    Exit;

  Guard := TModernComponentGuard.Create(Self);
  FUpdating := True;
  try
    Allow := True;
    if Assigned(FOnBeforeClose) then
      FOnBeforeClose(Self, AForm, Allow);
    if (Guard.Target = nil) or not Allow or (IndexOf(AForm) < 0) or not AForm.CloseQuery then
      Exit;
    if Guard.Target = nil then Exit;
    Index := IndexOf(AForm);
    if Index < 0 then
      Exit;
    AForm.Hide;
    if Guard.Target = nil then Exit;
    Index := IndexOf(AForm);
    if Index < 0 then
      Exit;
    // Keep the hidden form parented until Release so it never becomes a window.
    // The notebook still disposes of pending forms if it is destroyed first.
    FClosingForms.Add(AForm);
    RemovePage(Index);
    AForm.Release;
    Result := True;
  finally
    try
      if Guard.Target <> nil then UpdatePages;
    finally
      Guard.Free;
    end;
  end;
end;

function TModernTDINotebook.CloseActiveForm: Boolean;
begin
  Result := CloseForm(FActiveForm);
end;

function TModernTDINotebook.ClosePage(AIndex: Integer): Boolean;
begin
  Result := False;
  if (AIndex >= 0) and (AIndex < PageCount) then
    Result := CloseForm(Pages[AIndex]);
end;

procedure TModernTDINotebook.CloseAllForms;
var
  Snapshot: array of TModernComponentGuard;
  Index: Integer;
  Guard: TModernComponentGuard;
begin
  if FUpdating or (csDestroying in ComponentState) then Exit;
  SetLength(Snapshot, PageCount);
  Guard := TModernComponentGuard.Create(Self);
  try
    for Index := 0 to High(Snapshot) do
      Snapshot[Index] := TModernComponentGuard.Create(Pages[Index]);
    for Index := High(Snapshot) downto 0 do
    begin
      if Guard.Target = nil then Break;
      if Snapshot[Index].Target <> nil then
        CloseForm(TCustomForm(Snapshot[Index].Target));
    end;
  finally
    Guard.Free;
    for Index := 0 to High(Snapshot) do
      Snapshot[Index].Free;
  end;
end;

procedure TModernTDINotebook.FirstPage;
begin
  if PageCount > 0 then ActivateForm(Pages[0]);
end;

procedure TModernTDINotebook.LastPage;
begin
  if PageCount > 0 then ActivateForm(Pages[PageCount - 1]);
end;

initialization
  RegisterClass(TModernTDINotebook);

end.
