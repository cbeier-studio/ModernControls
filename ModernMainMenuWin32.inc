{ The native bar keeps the form's menu handle, shortcuts and hit testing.
  The popup owns only the transient windows, never the application items. }
type
  TMainBranchPopup = class(TModernPopupMenu)
  private
    FMenu: TModernMainMenu;
    FWindow: Windows.HWND;
    FHandleBar: Windows.HMENU;
    FBackground: Windows.HBRUSH;
    FBackgroundColor: TColor;
    FRequested: TMenuItem;
    FKeyboard: Boolean;
    procedure Request(Item: TMenuItem; Keyboard: Boolean);
    procedure Present(Data: PtrInt);
    function ItemAt(Index: Integer): TMenuItem;
    function HandleMessage(Msg: UINT; W: WPARAM; L: LPARAM): Boolean;
    procedure UpdateBackground;
    procedure PaintGaps(DC: Windows.HDC);
  protected
    procedure SwitchMenuBranch(Step: Integer); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure DoPopup(Sender: TObject); override;
    procedure DoClose; override;
  public
    procedure Attach(Window: Windows.HWND; Bar: Windows.HMENU);
    destructor Destroy; override;
  end;

function MainBarProc(Window: Windows.HWND; Msg: Windows.UINT;
  W: Windows.WPARAM; L: Windows.LPARAM; ID: Windows.UINT_PTR;
  Data: Windows.DWORD_PTR): Windows.LRESULT; stdcall;
var
  Popup: TMainBranchPopup;
begin
  Popup := TMainBranchPopup(Data);
  if Msg = Windows.WM_NCDESTROY then
  begin
    CommCtrl.RemoveWindowSubclass(Window, @ModernMainMenu.MainBarProc, ID);
    Popup.FWindow := 0;
  end
  else
    try
      if Popup.HandleMessage(Msg, W, L) then Exit(0);
    except
      Application.HandleException(nil);
    end;
  Result := CommCtrl.DefSubclassProc(Window, Msg, W, L);
end;

procedure TMainBranchPopup.UpdateBackground;
var
  Info: Windows.MENUINFO;
  Surface: TColor;
  NewBrush: Windows.HBRUSH;
begin
  if (FHandleBar = 0) or not FMenu.OwnerDraw then Exit;
  Surface := FMenu.Color;
  if (FMenu.ThemeManager <> nil) and (FMenu.ThemeManager.CurrentTheme <> nil) then
    Surface := FMenu.ThemeManager.CurrentTheme.SurfaceColor;
  Surface := Graphics.ColorToRGB(Surface);
  Info := Default(Windows.MENUINFO);
  Info.cbSize := SizeOf(Info);
  Info.fMask := Windows.MIM_BACKGROUND;
  if not Windows.GetMenuInfo(FHandleBar, @Info) then Exit;
  if (FBackground <> 0) and (Info.hbrBack = FBackground) and
    (FBackgroundColor = Surface) then Exit;
  NewBrush := Windows.CreateSolidBrush(Surface);
  if NewBrush = 0 then Exit;
  Info.hbrBack := NewBrush;
  if not Windows.SetMenuInfo(FHandleBar, @Info) then
  begin
    Windows.DeleteObject(NewBrush);
    Exit;
  end;
  if FBackground <> 0 then Windows.DeleteObject(FBackground);
  FBackground := NewBrush;
  FBackgroundColor := Surface;
end;

procedure TMainBranchPopup.Attach(Window: Windows.HWND; Bar: Windows.HMENU);
begin
  if FHandleBar <> Bar then
  begin
    FHandleBar := Bar;
    UpdateBackground;
  end;
  if FWindow = Window then Exit;
  if FWindow <> 0 then
    CommCtrl.RemoveWindowSubclass(FWindow, @ModernMainMenu.MainBarProc, PtrUInt(Self));
  FWindow := 0;
  if (Window <> 0) and CommCtrl.SetWindowSubclass(Window, @ModernMainMenu.MainBarProc,
    PtrUInt(Self), PtrUInt(Self)) then FWindow := Window;
end;

destructor TMainBranchPopup.Destroy;
var
  Info: Windows.MENUINFO;
begin
  if FBackground <> 0 then
  begin
    Info := Default(Windows.MENUINFO);
    Info.cbSize := SizeOf(Info);
    Info.fMask := Windows.MIM_BACKGROUND;
    if Windows.GetMenuInfo(FHandleBar, @Info) and (Info.hbrBack = FBackground) then
    begin
      Info.hbrBack := 0;
      Windows.SetMenuInfo(FHandleBar, @Info);
    end;
    Windows.DeleteObject(FBackground);
  end;
  Attach(0, 0);
  inherited Destroy;
end;

procedure TMainBranchPopup.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent = FRequested) then FRequested := nil;
  inherited Notification(AComponent, Operation);
end;

function NeedsNativeTracking(Branch: TMenuItem): Boolean;
var
  I: Integer;
begin
  Result := Assigned(Branch.OnDrawItem) or Assigned(Branch.OnMeasureItem) or
    (Branch.Merged <> nil);
  if Result then Exit;
  for I := 0 to Branch.Count - 1 do
    if NeedsNativeTracking(Branch[I]) then Exit(True);
end;

function TMainBranchPopup.ItemAt(Index: Integer): TMenuItem;
var
  Visible: TMergedMenuItems;
begin
  Result := nil;
  Visible := FMenu.Items.MergedItems;
  if (Index < 0) or (Index >= Visible.VisibleCount) then Exit;
  Result := Visible.VisibleItems[Index];
  if not Result.Enabled or (Result.Count = 0) or not Result.HandleAllocated or
    (Windows.GetSubMenu(FHandleBar, Index) <> Result.Handle) or
    NeedsNativeTracking(Result) then Result := nil;
end;

function TMainBranchPopup.HandleMessage(Msg: UINT; W: WPARAM; L: LPARAM): Boolean;
var
  P: Windows.TPoint;
  Item: TMenuItem;
begin
  Result := False;
  if not (Msg in [Windows.WM_NCMOUSEMOVE, Windows.WM_NCLBUTTONDOWN]) and
    (Msg <> Windows.WM_INITMENUPOPUP) then Exit;
  if (FWindow = 0) or (FWindow <> FMenu.WindowHandle) or
    (Windows.GetMenu(FWindow) <> FHandleBar) or
    not FMenu.OwnerDraw or FMenu.IsRightToLeft or
    (FMenu.OnDrawItem <> @FMenu.DrawEntry) or (FMenu.OnMeasureItem <> @FMenu.MeasureEntry) or
    (FMenu.ComponentState * [csDesigning, csLoading, csDestroying] <> []) then Exit;
  if Msg = Windows.WM_INITMENUPOPUP then
  begin
    // Keyboard activation has already entered the native tracking loop.
    if HiWord(L) <> 0 then Exit;
    Item := ItemAt(LoWord(L));
    if (Item = nil) or (Item.Handle <> W) or not Windows.EndMenu then Exit;
    Request(Item, True);
    Exit(True);
  end;
  if W <> Windows.HTMENU then Exit;
  if (Msg = Windows.WM_NCMOUSEMOVE) and (ActivePopupMenu <> Self) then Exit;
  P.X := SmallInt(LoWord(L));
  P.Y := SmallInt(HiWord(L));
  Item := ItemAt(Windows.MenuItemFromPoint(FWindow, FHandleBar, P));
  if Item = nil then Exit;
  if (Msg = Windows.WM_NCLBUTTONDOWN) and (MenuBranch = Item) then
    Close
  else if MenuBranch <> Item then
    Request(Item, False);
  Result := True;
end;

procedure TMainBranchPopup.Request(Item: TMenuItem; Keyboard: Boolean);
begin
  if Item = FRequested then Exit;
  if FRequested = nil then Application.QueueAsyncCall(@Present, 0);
  if FRequested <> nil then FRequested.RemoveFreeNotification(Self);
  FRequested := Item;
  Item.FreeNotification(Self);
  FKeyboard := Keyboard;
end;

procedure TMainBranchPopup.Present(Data: PtrInt);
var
  Item: TMenuItem;
  Anchor: Types.TRect;
  Index: Integer;
begin
  Item := FRequested;
  FRequested := nil;
  if Item = nil then Exit;
  Item.RemoveFreeNotification(Self);
  if (FWindow = 0) or (FWindow <> FMenu.WindowHandle) or
    (Windows.GetMenu(FWindow) <> FHandleBar) or
    not FMenu.OwnerDraw or not (FMenu.Parent is TCustomForm) then Exit;
  Index := FMenu.Items.VisibleIndexOf(Item);
  if (ItemAt(Index) <> Item) or
    not Windows.GetMenuItemRect(FWindow, FHandleBar, Index, @Anchor) then Exit;
  PopupComponent := FMenu.Parent;
  ThemeManager := FMenu.ThemeManager;
  Font := FMenu.Font;
  Color := FMenu.Color;
  BorderColor := FMenu.BorderColor;
  HighlightColor := FMenu.HighlightColor;
  HighlightTextColor := FMenu.HighlightTextColor;
  DisabledTextColor := FMenu.DisabledTextColor;
  OpenMenuBranch(Item, Anchor.Left, Anchor.Bottom, FKeyboard);
end;

procedure TMainBranchPopup.SwitchMenuBranch(Step: Integer);
var
  Index, Count, I: Integer;
  Item: TMenuItem;
begin
  Count := FMenu.Items.MergedItems.VisibleCount;
  if MenuBranch = nil then Exit;
  Index := FMenu.Items.VisibleIndexOf(MenuBranch);
  for I := 1 to Count - 1 do
  begin
    Index := (Index + Step + Count) mod Count;
    Item := ItemAt(Index);
    if Item <> nil then
    begin
      Request(Item, True);
      Exit;
    end;
  end;
end;

procedure TMainBranchPopup.DoPopup(Sender: TObject);
begin
  inherited DoPopup(Sender);
  if FWindow <> 0 then Windows.DrawMenuBar(FWindow);
end;

procedure TMainBranchPopup.DoClose;
begin
  if FRequested <> nil then
  begin
    FRequested.RemoveFreeNotification(Self);
    FRequested := nil;
  end;
  inherited DoClose;
  if FWindow <> 0 then Windows.DrawMenuBar(FWindow);
end;

procedure TMainBranchPopup.PaintGaps(DC: Windows.HDC);
const
  MenuObject = -3; // OBJID_MENU
var
  Info: Windows.MENUBARINFO;
  R, Frame: Windows.TRect;
  I, Saved: Integer;
begin
  if FBackground = 0 then Exit;
  Info := Default(Windows.MENUBARINFO);
  Info.cbSize := SizeOf(Info);
  if (FWindow = 0) or not Windows.GetMenuBarInfo(FWindow, MenuObject, 0, @Info)
    or (Info._hmenu <> FHandleBar) or not Windows.GetWindowRect(FWindow, @Frame) then Exit;
  Saved := Windows.SaveDC(DC);
  if Saved = 0 then Exit;
  try
    for I := 0 to Windows.GetMenuItemCount(FHandleBar) - 1 do
    begin
      if not Windows.GetMenuItemRect(FWindow, FHandleBar, I, @R) then Exit;
      Windows.ExcludeClipRect(DC, R.Left - Frame.Left, R.Top - Frame.Top,
        R.Right - Frame.Left, R.Bottom - Frame.Top);
    end;
    R := Info.rcBar;
    Windows.OffsetRect(@R, -Frame.Left, -Frame.Top);
    Windows.FillRect(DC, R, FBackground);
  finally
    Windows.RestoreDC(DC, Saved);
  end;
end;

function TModernMainMenu.GetHandle: LCLType.HMENU;
begin
  Result := inherited GetHandle;
  if (FBarPopup <> nil) and (WindowHandle <> 0) and not (csDesigning in ComponentState) then
    TMainBranchPopup(FBarPopup).Attach(WindowHandle, Result);
end;
