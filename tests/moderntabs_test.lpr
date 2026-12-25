program ModernTabsTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Controls, Graphics, ImgList, LCLType, TypInfo, Menus, InterfaceBase, LCLPlatformDef,
  ModernBadge, ModernTabs, ModernPopupMenu, ModernThemeManager;

type
  TInputTabs = class(TModernTabs)
  public
    procedure SetDesignMode(Value: Boolean);
  end;

  TBadgeRemovalObserver = class(TComponent)
  public
    Tabs: TModernTabs;
    BadgeRemoved: Boolean;
    CountDuringRemoval: Integer;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  end;

  TTabEventObserver = class
    Allow: Boolean;
    RemoveTarget: Boolean;
    Clicked, DoubleClicked, FromIndex, ToIndex, Changes: Integer;
    procedure Changing(Sender: TObject; OldIndex, NewIndex: Integer; var AllowChange: Boolean);
    procedure Click(Sender: TObject; Index: Integer);
    procedure DoubleClick(Sender: TObject; Index: Integer);
    procedure Move(Sender: TObject; OldIndex, NewIndex: Integer);
    procedure Change(Sender: TObject);
  end;

  TCloseObserver = class
    Events: string;
    AllowClose: Boolean;
    MoveTarget: Boolean;
    RemoveTarget: Boolean;
    ClosedIndex: Integer;
    procedure Closing(Sender: TObject; Index: Integer; var Allow: Boolean);
    procedure Closed(Sender: TObject; Index: Integer);
    procedure Changed(Sender: TObject);
    procedure AddTab(Sender: TObject);
    procedure HandleWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint; var Handled: Boolean);
  end;

procedure TBadgeRemovalObserver.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent is TModernTabBadge) then
  begin
    BadgeRemoved := True;
    CountDuringRemoval := Tabs.Tabs.Count;
  end;
end;

procedure TInputTabs.SetDesignMode(Value: Boolean);
begin
  SetDesigning(Value);
end;

procedure TCloseObserver.AddTab(Sender: TObject);
begin
  TModernTabs(Sender).Tabs.Add.Caption := 'New tab';
  Events := Events + 'add;';
end;

procedure TCloseObserver.HandleWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  Events := Events + 'wheel;';
  Handled := True;
end;

procedure Check(Passed: Boolean; const Test: string);
begin
  if not Passed then raise Exception.Create(Test);
end;

procedure TTabEventObserver.Changing(Sender: TObject; OldIndex, NewIndex: Integer;
  var AllowChange: Boolean);
begin
  AllowChange := Allow;
  if RemoveTarget then TModernTabs(Sender).Tabs.Delete(NewIndex);
end;

procedure TTabEventObserver.Click(Sender: TObject; Index: Integer);
begin
  Clicked := Index;
end;

procedure TTabEventObserver.DoubleClick(Sender: TObject; Index: Integer);
begin
  DoubleClicked := Index;
end;

procedure TTabEventObserver.Move(Sender: TObject; OldIndex, NewIndex: Integer);
begin
  FromIndex := OldIndex;
  ToIndex := NewIndex;
end;

procedure TTabEventObserver.Change(Sender: TObject);
begin
  Inc(Changes);
end;

procedure TestTabEvents;
var
  Tabs: TInputTabs;
  Observer: TTabEventObserver;
  Bounds, Target: TRect;
  Selected: TModernTab;
begin
  Tabs := TInputTabs.Create(nil);
  Observer := TTabEventObserver.Create;
  try
    Tabs.SetBounds(0, 0, 300, 32);
    Tabs.Tabs.Add.Caption := 'First';
    Tabs.Tabs.Add.Caption := 'Second';
    Tabs.Tabs.Add.Caption := 'Third';
    Tabs.TabIndex := 0;
    Tabs.OnChanging := @Observer.Changing;
    Tabs.OnChange := @Observer.Change;
    Tabs.OnTabClick := @Observer.Click;
    Tabs.OnTabDblClick := @Observer.DoubleClick;
    Tabs.OnTabMove := @Observer.Move;
    Observer.Clicked := -1;

    Bounds := Rect(100, 0, 200, 32);
    Tabs.MouseDown(mbLeft, [], Bounds.Left + 8, Bounds.Top + 8);
    Tabs.MouseUp(mbLeft, [], Bounds.Left + 8, Bounds.Top + 8);
    Check((Tabs.TabIndex = 0) and (Observer.Changes = 0) and (Observer.Clicked = 1),
      'Veto suppresses selection change but still reports the tab click');

    Observer.Allow := True;
    Observer.DoubleClicked := -1;
    Tabs.MouseDown(mbLeft, [ssDouble], Bounds.Left + 8, Bounds.Top + 8);
    Tabs.MouseUp(mbLeft, [], Bounds.Left + 8, Bounds.Top + 8);
    Check((Tabs.TabIndex = 1) and (Observer.Changes = 1) and (Observer.DoubleClicked = 1),
      'Double click reports the tab index and selects it');

    Observer.RemoveTarget := True;
    Tabs.TabIndex := 2;
    Check((Tabs.TabIndex = 1) and (Observer.Changes = 1) and (Tabs.Tabs.Count = 2),
      'A tab removed during OnChanging cannot become selected');
    Observer.RemoveTarget := False;

    Selected := Tabs.Tabs[1];
    Tabs.Options := Tabs.Options + [mtoDragReorder];
    Bounds := Rect(150, 0, 300, 32);
    Target := Rect(0, 0, 150, 32);
    Observer.Clicked := -1;
    Tabs.MouseDown(mbLeft, [], Bounds.Left + 8, Bounds.Top + 8);
    Tabs.MouseMove([ssLeft], Target.Left + 8, Target.Top + 8);
    Tabs.MouseUp(mbLeft, [], Target.Left + 8, Target.Top + 8);
    Check((Tabs.Tabs[Tabs.TabIndex] = Selected) and (Observer.FromIndex = 1) and
      (Observer.ToIndex = 0) and (Observer.Clicked = -1), 'Drag reports a move and preserves the selected tab');
    Tabs.MoveTab(0, 1);
    Check((Tabs.Tabs[Tabs.TabIndex] = Selected) and (Observer.FromIndex = 0) and
      (Observer.ToIndex = 1), 'Programmatic MoveTab reports the new index');
  finally
    Observer.Free;
    Tabs.Free;
  end;
end;

procedure TCloseObserver.Closing(Sender: TObject; Index: Integer; var Allow: Boolean);
var
  Tabs: TModernTabs;
begin
  Tabs := TModernTabs(Sender);
  Events := Events + 'closing;';
  Allow := AllowClose;
  if MoveTarget then Tabs.Tabs[Index].Index := 0;
  if RemoveTarget then Tabs.Tabs.Delete(Index);
end;

procedure TCloseObserver.Closed(Sender: TObject; Index: Integer);
begin
  Events := Events + 'closed;';
  ClosedIndex := Index;
end;

procedure TCloseObserver.Changed(Sender: TObject);
begin
  Events := Events + 'change;';
end;

procedure TestStreaming;
var
  Source: TStringStream;
  Stream: TMemoryStream;
  Tabs: TModernTabs;
  Images: TCustomImageList;
  Tab: TModernTab;
begin
  Source := TStringStream.Create('object Navigation: TModernTabs' + LineEnding +
    '  TabIndex = 1' + LineEnding + '  Tabs = <item Caption = ''First'' end item Caption = ''Second'' end>' +
    LineEnding + 'end');
  Stream := TMemoryStream.Create;
  Tabs := nil;
  try
    ObjectTextToBinary(Source, Stream);
    Stream.Position := 0;
    Tabs := TModernTabs(Stream.ReadComponent(nil));
    Check(GetPropInfo(TModernTabs, 'Items') = nil, 'Tabs is the only published collection');
    Check((Tabs.Tabs.Count = 2) and (Tabs.TabIndex = 1) and
      (Tabs.Tabs[1].Caption = 'Second'), 'Tabs collection loaded');
    Tab := Tabs.Tabs[1];
    Tab.ImageIndex := 2;
    Tab.Closable := True;
    Tab.Badge.Caption := '7';
    Tab.Badge.BadgeSize := mbsExtraSmall;
    Tab.Badge.Tone := mbtWarning;
    Tab.Badge.Visible := True;
    Tabs.Tabs[1].Index := 0;
    Check((Tabs.Tabs[0].Caption = 'Second') and (Tabs.Tabs[0] = Tab),
      'Move keeps per-tab options');
    Tabs.Tabs[0].Index := 1;
    Check((Tabs.Tabs[1].Caption = 'Second') and (Tabs.Tabs[1] = Tab),
      'Move back keeps per-tab options');
    Tabs.TabWidth := 90;
    Tabs.IndicatorWidth := 4;
    Tabs.CloseActiveOnly := True;
    Tabs.HoverColor := $00FFEEEE;
    Tabs.Border.Style := psSolid;
    Tabs.Border.Color := clRed;
    Tabs.Border.Width := 2;
    Tabs.TabPosition := mtpRight;
    Tabs.TabSizing := mtsContent;
    Tabs.TabSpacing := 7;
    Tabs.TabDividers := True;
    Tabs.RoundedCorners := False;
    Tabs.ShowAddButton := True;
    Tabs.ButtonPosition := mtbpLeft;
    Tabs.ImagesWidth := 24;
    Tabs.Constraints.MinWidth := 40;
    Tabs.ShowHint := True;
    Stream.Clear;
    Stream.WriteComponent(Tabs);
    FreeAndNil(Tabs);
    Stream.Position := 0;
    Tabs := TModernTabs(Stream.ReadComponent(nil));
    Check((Tabs.TabWidth = 90) and (Tabs.IndicatorWidth = 4) and
      Tabs.CloseActiveOnly and (Tabs.HoverColor = $00FFEEEE), 'Round trip of appearance');
    Check((Tabs.Border.Style = psSolid) and (Tabs.Border.Width = 2) and
      (Tabs.Border.Color = clRed) and (Tabs.TabPosition = mtpRight) and
      (Tabs.TabSizing = mtsContent) and (Tabs.TabSpacing = 7) and Tabs.TabDividers and
      not Tabs.RoundedCorners and Tabs.ShowAddButton and (Tabs.ButtonPosition = mtbpLeft) and
      (Tabs.ImagesWidth = 24) and (Tabs.Constraints.MinWidth = 40) and Tabs.ShowHint,
      'Round trip of new layout, border and LCL properties');
    Tab := Tabs.Tabs[1];
    Check((Tabs.Tabs.Count = 2) and (Tabs.TabIndex = 1) and
      (Tab.ImageIndex = 2) and Tab.Closable and Tab.Badge.Visible and
      (Tab.Badge.Caption = '7') and (Tab.Badge.Tone = mbtWarning) and
      (Tab.Badge.BadgeSize = mbsExtraSmall), 'Round trip of glyph, badge and close options');

    Images := TCustomImageList.Create(nil);
    try
      Tabs.Images := Images;
      Check(Tabs.Images = Images, 'Image list assignment');
    finally
      Images.Free;
    end;
    Check(Tabs.Images = nil, 'Released image list is cleared');
  finally
    Tabs.Free;
    Stream.Free;
    Source.Free;
  end;
end;

procedure TestDesignBadge;
var
  Tabs: TInputTabs;
  Tab: TModernTab;
  Badge: TModernTabBadge;
begin
  Tabs := TInputTabs.Create(nil);
  try
    Tab := Tabs.Tabs.Add;
    Tabs.SetDesignMode(True);
    Badge := TModernTabBadge(GetObjectProp(Tab, 'Badge'));
    Check((csDesigning in Badge.ComponentState) and (Badge.Owner = nil),
      'Inspector expands the inline badge');
    SetStrProp(Badge, 'Caption', '12');
    Check(Tab.Badge.Caption = '12', 'Inspector writes badge properties');
    Tabs.SetDesignMode(False);
    Check(not (csDesigning in Tab.Badge.ComponentState), 'Badge follows host design state');
  finally
    Tabs.Free;
  end;
end;

procedure TestAppearanceHitTest;
var
  Tabs: TInputTabs;
begin
  Tabs := TInputTabs.Create(nil);
  try
    Tabs.Font.PixelsPerInch := 96;
    Tabs.SetBounds(0, 0, 300, 32);
    Tabs.Tabs.Add.Caption := 'First';
    Tabs.Tabs.Add.Caption := 'Second';
    Tabs.TabWidth := 80;
    Tabs.MinTabWidth := 0;
    Tabs.CloseButtonSize := 18;
    Tabs.CloseActiveOnly := True;
    Tabs.Tabs[1].Closable := True;
    Tabs.TabIndex := 0;
    Tabs.MouseDown(mbLeft, [], 225, 16);
    Check(Tabs.TabIndex = 0, 'Unused bar space does not select a tab');
    Tabs.MouseDown(mbLeft, [], 148, 16);
    Tabs.MouseUp(mbLeft, [], 148, 16);
    Check((Tabs.TabIndex = 1) and (Tabs.Tabs.Count = 2),
      'Hidden close button selects the tab');
    Tabs.MouseDown(mbLeft, [], 148, 16);
    Tabs.MouseUp(mbLeft, [], 148, 16);
    Check(Tabs.Tabs.Count = 1, 'Visible close button uses the configured bounds');
    Tabs.Tabs.Add.Caption := 'After resize';
    Tabs.SetBounds(0, 0, 100, 32);
    Tabs.MouseDown(mbLeft, [], 76, 16);
    Check(Tabs.TabIndex = 1, 'Both tabs remain reachable when preferred widths shrink');
  finally
    Tabs.Free;
  end;
end;

procedure TestOverflow;
var
  Tabs: TInputTabs;
  Key: Word;
  Index: Integer;
  Menu, ContextMenu: TPopupMenu;
  Theme: TModernThemeManager;
  Observer: TCloseObserver;
begin
  Observer := TCloseObserver.Create;
  Tabs := TInputTabs.Create(nil);
  try
    Tabs.Font.PixelsPerInch := 96;
    Tabs.SetBounds(0, 0, 300, 32);
    for Index := 0 to 5 do Tabs.Tabs.Add.Caption := IntToStr(Index);
    Tabs.TabIndex := 0;
    Tabs.OnMouseWheel := @Observer.HandleWheel;
    Check(Tabs.DoMouseWheel([], -120, Point(10, 15)) and (Observer.Events = 'wheel;'),
      'Wheel handler receives the event once and consumes it');
    Tabs.MouseDown(mbLeft, [], 10, 15);
    Check(Tabs.TabIndex = 0, 'Consumed wheel event leaves the first visible tab in place');
    Tabs.OnMouseWheel := nil;
    Check(Tabs.DoMouseWheel([], -120, Point(10, 15)) and (Tabs.TabIndex = 0),
      'Scrolling does not change the active tab');
    Tabs.MouseDown(mbLeft, [], 10, 15);
    Check(Tabs.TabIndex = 1, 'Scrolling exposes the next tab');
    Key := VK_END;
    Tabs.KeyDown(Key, []);
    Check(Tabs.TabIndex = 5, 'End selects a hidden tab');
    Tabs.MouseDown(mbLeft, [], 10, 15);
    Check(Tabs.TabIndex = 3, 'Selection reveals the final page of tabs');
    Tabs.Tabs[3].Closable := True;
    Tabs.MouseDown(mbLeft, [], 75, 15);
    Tabs.MouseUp(mbLeft, [], 75, 15);
    Check((Tabs.Tabs.Count = 5) and (Tabs.Tabs[3].Caption = '4'),
      'Close hit testing uses the scrolled viewport');
    if WidgetSet.LCLPlatform <> lpNoGUI then
    begin
      Theme := TModernThemeManager.Create(Tabs);
      ContextMenu := TPopupMenu.Create(Tabs);
      Tabs.PopupMenu := ContextMenu;
      Tabs.ThemeManager := Theme;
      Menu := Tabs.BuildOverflowMenu;
      Check((Menu is TModernPopupMenu) and (TModernPopupMenu(Menu).ThemeManager = Theme),
        'Overflow uses a modern popup with the tabs theme');
      Check(not TModernPopupMenu(Menu).UseTranslucentMaterial, 'Popup defaults to solid');
      Check((GetPropInfo(Tabs, 'PopupMenu') <> nil) and (Tabs.PopupMenu = ContextMenu),
        'Context menu is published and stays separate');
      Tabs.ThemeManager := nil;
      Check(TModernPopupMenu(Menu).ThemeManager = nil, 'Existing overflow follows theme relinking');
      Check((Menu <> nil) and (Menu.Items.Count = Tabs.Tabs.Count),
        'Overflow button lists all tabs');
      Check(Menu.Items[Tabs.TabIndex].Checked, 'Overflow menu marks the active tab');
      Menu.Items[0].Click;
      Check(Tabs.TabIndex = 0, 'Overflow menu selects a hidden tab');
    end;
    Tabs.SetBounds(0, 0, 600, 32);
    Tabs.MouseDown(mbLeft, [], 10, 15);
    Check(Tabs.TabIndex = 0, 'Widening the bar restores the whole list');
    Check(not Tabs.DoMouseWheel([], -120, Point(10, 15)),
      'The bar does not consume wheel events when all tabs fit');
  finally
    Tabs.Free;
    Observer.Free;
  end;
end;

procedure TestContentLayoutAndAddButton;
var
  Tabs: TInputTabs;
  Observer: TCloseObserver;
  Key: Word;
begin
  Tabs := TInputTabs.Create(nil);
  Observer := TCloseObserver.Create;
  try
    Tabs.Font.PixelsPerInch := 96;
    Tabs.SetBounds(0, 0, 520, 32);
    Tabs.TabSizing := mtsContent;
    Tabs.TabSpacing := 8;
    Tabs.Tabs.Add.Caption := '';
    Tabs.Tabs.Add.Caption := 'A longer second tab';
    Tabs.Tabs[1].Badge.Caption := '42';
    Tabs.Tabs[1].Badge.Visible := True;
    Tabs.Tabs[1].Closable := True;
    Tabs.TabIndex := -1;
    Tabs.MouseDown(mbLeft, [], 19, 16);
    Check(Tabs.TabIndex = -1, 'The space between natural tabs does not select');
    Tabs.MouseDown(mbLeft, [], 26, 16);
    Check(Tabs.TabIndex = 1, 'Content-sized tabs start at the beginning');
    Tabs.MouseDown(mbLeft, [], 3, 16);
    Tabs.MouseDown(mbLeft, [], 480, 16);
    Check(Tabs.TabIndex = 0, 'Unused end of the strip does not select');

    Tabs.ShowAddButton := True;
    Tabs.ButtonPosition := mtbpLeft;
    Tabs.OnAddButtonClick := @Observer.AddTab;
    Tabs.MouseDown(mbLeft, [], 12, 16);
    Tabs.MouseUp(mbLeft, [], 38, 16);
    Check(Observer.Events = '', 'Releasing outside the add button cancels');
    Tabs.MouseDown(mbLeft, [], 12, 16);
    Tabs.MouseUp(mbLeft, [], 12, 16);
    Check((Observer.Events = 'add;') and (Tabs.Tabs.Count = 3) and (Tabs.TabIndex = 0),
      'The add event can add a tab without replacing the selection');
    Tabs.TabPosition := mtpLeft;
    Tabs.SetBounds(0, 0, 180, 100);
    Key := VK_DOWN;
    Tabs.KeyDown(Key, []);
    Check(Tabs.TabIndex = 1, 'Down selects the next vertical tab');
    Key := VK_INSERT;
    Tabs.KeyDown(Key, []);
    Check((Key = 0) and (Observer.Events = 'add;add;') and (Tabs.Tabs.Count = 4),
      'Insert invokes the visible add button');
    Key := VK_END;
    Tabs.KeyDown(Key, []);
    Check(Tabs.TabIndex = 3, 'End reveals the last content-sized vertical tab');
  finally
    Tabs.Free;
    Observer.Free;
  end;
end;

procedure TestClosing;
var
  Tabs: TInputTabs;
  Observer: TCloseObserver;
  Key: Word;
begin
  Tabs := TInputTabs.Create(nil);
  Observer := TCloseObserver.Create;
  try
    Tabs.SetBounds(0, 0, 300, 32);
    Tabs.Tabs.Add.Caption := 'Pinned';
    Tabs.Tabs.Add.Caption := 'First';
    Tabs.Tabs.Add.Caption := 'Second';
    Tabs.Tabs[1].Closable := True;
    Tabs.Tabs[2].Closable := True;
    Tabs.TabIndex := 0;
    Tabs.OnTabClosing := @Observer.Closing;
    Tabs.OnTabClosed := @Observer.Closed;
    Tabs.OnChange := @Observer.Changed;
    Check(not Tabs.CloseTab(0) and (Observer.Events = ''), 'Pinned tab cannot close');
    Check(not Tabs.CloseTab(1) and (Tabs.Tabs.Count = 3) and (Tabs.TabIndex = 0)
      and (Observer.Events = 'closing;'), 'Veto preserves tabs and selection');

    Observer.AllowClose := True;
    Observer.Events := '';
    Tabs.MouseDown(mbLeft, [], 186, 16);
    Tabs.MouseUp(mbLeft, [], 140, 16);
    Check((Tabs.Tabs.Count = 3) and (Observer.Events = ''), 'Drag away cancels close');
    Tabs.MouseDown(mbLeft, [], 186, 16);
    Tabs.MouseUp(mbLeft, [], 186, 16);
    Check((Tabs.Tabs.Count = 2) and (Tabs.TabIndex = 0) and
      (Observer.ClosedIndex = 1) and (Observer.Events = 'closing;closed;'),
      'Close an inactive tab without selecting it');

    TModernTab(Tabs.Tabs.Insert(1)).Caption := 'Current';
    Tabs.Tabs[1].Closable := True;
    Tabs.TabIndex := 1;
    Observer.Events := '';
    Key := VK_DELETE;
    Tabs.KeyDown(Key, []);
    Check((Key = 0) and (Tabs.TabIndex = 1) and (Tabs.Tabs[1].Caption = 'Second') and
      (Observer.Events = 'closing;closed;change;'), 'Active close selects next tab at same index');

    Observer.Events := '';
    Check(Tabs.CloseTab(1) and (Tabs.TabIndex = 0) and
      (Observer.Events = 'closing;closed;change;'), 'Closing final position selects previous tab');

    Tabs.Tabs.Add.Caption := 'Moved';
    Tabs.Tabs[1].Closable := True;
    Observer.MoveTarget := True;
    Check(Tabs.CloseTab(1) and (Observer.ClosedIndex = 0) and
      (Tabs.Tabs[0].Caption = 'Pinned'), 'Close follows item through callback reorder');

    Observer.MoveTarget := False;
    Observer.RemoveTarget := True;
    TModernTab(Tabs.Tabs.Insert(0)).Caption := 'Removed by callback';
    Tabs.Tabs[0].Closable := True;
    Observer.Events := '';
    Check(not Tabs.CloseTab(0) and (Tabs.Tabs.Count = 1) and
      (Tabs.Tabs[0].Caption = 'Pinned') and (Observer.Events = 'closing;'),
      'A removed target cannot close its replacement');
  finally
    Tabs.Free;
    Observer.Free;
  end;
end;

procedure TestMultiline;
var
  Tabs, Restored: TInputTabs;
  Stream: TMemoryStream;
  Key: Word;
  DPI: Integer;
begin
  Tabs := TInputTabs.Create(nil);
  Restored := TInputTabs.Create(nil);
  Stream := TMemoryStream.Create;
  try
    Check(not Tabs.Multiline, 'Multiline is opt-in');
    Tabs.SetBounds(0, 0, 190, 32);
    Tabs.Tabs.Add.Caption := 'First';
    Tabs.Tabs.Add.Caption := 'Second';
    Tabs.Tabs.Add.Caption := 'Third';
    Tabs.Tabs.Add.Caption := 'Fourth';
    Tabs.Multiline := True;
    Check(Tabs.Height >= 64, 'Two rows expand the horizontal strip');
    Tabs.MouseDown(mbLeft, [], 12, 48);
    Check(Tabs.TabIndex = 2, 'Lower row responds to hit-test');
    Key := VK_UP;
    Tabs.KeyDown(Key, []);
    Check((Key = 0) and (Tabs.TabIndex = 0), 'Arrow moves to the adjacent row');
    Tabs.Options := Tabs.Options + [mtoDragReorder];
    Tabs.MouseDown(mbLeft, [], 12, 16);
    Tabs.MouseMove([ssLeft], 12, 48);
    Tabs.MouseUp(mbLeft, [], 12, 48);
    Check((Tabs.Tabs[2].Caption = 'First') and (Tabs.TabIndex = 2),
      'Dragging between rows preserves tab identity');
    Stream.WriteComponent(Tabs);
    Stream.Position := 0;
    Stream.ReadComponent(Restored);
    Check(Restored.Multiline and (Restored.Tabs.Count = 4),
      'Multiline survives form streaming');
    Tabs.Width := 500;
    Check(Tabs.Height = Tabs.Scale96ToFont(32), 'Wider strip returns to one row');
    Tabs.TabPosition := mtpLeft;
    Tabs.Height := 190;
    Check(Tabs.Width >= 240, 'Vertical strip wraps into columns');
    Tabs.MouseDown(mbLeft, [], 140, 12);
    Check(Tabs.TabIndex = 2, 'Second column responds to hit-test');

    Tabs.TabPosition := mtpTop;
    Tabs.Width := 190;
    Tabs.Tabs[2].Closable := True;
    Tabs.MouseDown(mbLeft, [], 80, 48);
    Tabs.MouseUp(mbLeft, [], 80, 48);
    Check(Tabs.Tabs.Count = 3, 'Closing works in the lower row');
    Tabs.Tabs.Add.Caption := 'Another tab';
    for DPI in [144, 192] do
    begin
      Tabs.ScaleFontsPPI(DPI, DPI / Tabs.Font.PixelsPerInch);
      Tabs.Width := Tabs.Scale96ToFont(190);
      Check(Tabs.Height = 2 * Tabs.Scale96ToFont(32), 'Row height follows DPI');
    end;
  finally
    Stream.Free;
    Restored.Free;
    Tabs.Free;
  end;
end;

procedure TestTabRemoval;
var
  Tabs: TModernTabs;
  Observer: TBadgeRemovalObserver;
begin
  Tabs := TModernTabs.Create(nil);
  Observer := TBadgeRemovalObserver.Create(nil);
  try
    Observer.Tabs := Tabs;
    Tabs.TabSizing := mtsContent;
    Tabs.Multiline := True;
    Tabs.Tabs.Add.Caption := 'First';
    Tabs.Tabs.Add.Caption := 'Second';
    Tabs.TabIndex := 1;
    Tabs.Tabs[1].Badge.FreeNotification(Observer);
    Tabs.Tabs.Delete(1);
    Check(Observer.BadgeRemoved and (Observer.CountDuringRemoval = 1),
      'Deleted tab is detached before its badge is destroyed');
    Check((Tabs.Tabs.Count = 1) and (Tabs.TabIndex = 0),
      'Deleting a tab updates the collection and selection');
    Tabs.Tabs.BeginUpdate;
    try
      Tabs.Tabs.Add.Caption := 'Temporary';
      Tabs.Tabs.Clear;
    finally
      Tabs.Tabs.EndUpdate;
    end;
    Check((Tabs.Tabs.Count = 0) and (Tabs.TabIndex = -1),
      'Clearing Tabs removes collection items and resets selection');
    Tabs.Tabs.Add.Caption := 'Replacement';
    Check(Tabs.Tabs[0].Caption = 'Replacement', 'Tabs can be reused after clearing');
  finally
    Observer.Free;
    Tabs.Free;
  end;
end;

begin
  Application.Initialize;
  try
    RegisterClass(TModernTabs);
    TestStreaming;
    TestDesignBadge;
    TestAppearanceHitTest;
    TestOverflow;
    TestMultiline;
    TestTabRemoval;
    TestContentLayoutAndAddButton;
    TestClosing;
    TestTabEvents;
    WriteLn('ModernTabs tests passed.');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
