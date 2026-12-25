program ModernCheckListTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Controls, Graphics, StdCtrls,
  Types, LCLType, ModernThemeManager, ModernListBox, ModernCheckList;

{$R ../icons/modernchecklist_palette.res}

type
  TStreamingRoot = class(TComponent)
  protected
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
  end;

  TCheckListAccess = class(TModernCheckList)
  public
    procedure Render(Bitmap: TBitmap);
    procedure SimulateMouseDown(X, Y: Integer; Shift: TShiftState = [ssLeft]);
    procedure SimulateKeyDown(var Key: Word; Shift: TShiftState = []);
    procedure SimulateUTF8KeyPress(var Key: TUTF8Char);
    procedure SimulateScale(NewPPI: Integer);
    procedure EnterDesignMode;
  end;

  TEventRecorder = class
  public
    ClickCheckCount: Integer;
    ItemCheckCount: Integer;
    LastItemCheckIndex: Integer;
    LastObservedCheckedCount: Integer;
    LastObservedCheckedText: string;
    ChangingCount: Integer;
    LastChangingIndex: Integer;
    LastChangingNextState: TCheckBoxState;
    VetoNext: Boolean;
    ClearOnChanging: Boolean;
    SetReadOnlyOnChanging: Boolean;
    DrawItemCount: Integer;
    LastDrawRect: TRect;
    LastDrawState: TOwnerDrawState;
    procedure HandleClickCheck(Sender: TObject);
    procedure HandleItemCheck(Sender: TObject; Index: Integer);
    procedure HandleCheckChanging(Sender: TObject; Index: Integer;
      NewState: TCheckBoxState; var Allow: Boolean);
    procedure HandleDrawItem(Control: TWinControl; Index: Integer;
      ARect: TRect; State: TOwnerDrawState);
  end;

procedure TStreamingRoot.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  for I := 0 to ComponentCount - 1 do
    Proc(Components[I]);
end;

procedure TCheckListAccess.Render(Bitmap: TBitmap);
begin
  Bitmap.SetSize(Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TCheckListAccess.SimulateMouseDown(X, Y: Integer; Shift: TShiftState);
begin
  MouseDown(mbLeft, Shift, X, Y);
end;

procedure TCheckListAccess.SimulateKeyDown(var Key: Word; Shift: TShiftState);
begin
  KeyDown(Key, Shift);
end;

procedure TCheckListAccess.SimulateUTF8KeyPress(var Key: TUTF8Char);
begin
  UTF8KeyPress(Key);
end;

procedure TCheckListAccess.SimulateScale(NewPPI: Integer);
var
  OldPPI: Integer;
begin
  OldPPI := Font.PixelsPerInch;
  if OldPPI <= 0 then
    OldPPI := 96;
  Font.PixelsPerInch := NewPPI;
  ChangeScale(NewPPI, OldPPI);
end;

procedure TEventRecorder.HandleClickCheck(Sender: TObject);
var
  List: TModernCheckList;
begin
  Inc(ClickCheckCount);
  List := Sender as TModernCheckList;
  LastObservedCheckedCount := List.CheckedCount;
  LastObservedCheckedText := List.CheckedItems.CommaText;
end;

procedure TEventRecorder.HandleItemCheck(Sender: TObject; Index: Integer);
begin
  Inc(ItemCheckCount);
  LastItemCheckIndex := Index;
end;

procedure TEventRecorder.HandleCheckChanging(Sender: TObject; Index: Integer;
  NewState: TCheckBoxState; var Allow: Boolean);
var
  List: TModernCheckList;
begin
  Inc(ChangingCount);
  LastChangingIndex := Index;
  LastChangingNextState := NewState;
  List := Sender as TModernCheckList;
  if ClearOnChanging then
  begin
    ClearOnChanging := False;
    List.Items.Clear;
    Exit;
  end;
  if SetReadOnlyOnChanging then
  begin
    SetReadOnlyOnChanging := False;
    List.ReadOnly := True;
    Exit;
  end;
  if VetoNext then
    Allow := False;
end;

procedure TEventRecorder.HandleDrawItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: TOwnerDrawState);
begin
  Inc(DrawItemCount);
  LastDrawRect := ARect;
  LastDrawState := State;
end;

procedure Check(Condition: Boolean; const MessageText: string);
begin
  if not Condition then
    raise Exception.Create(MessageText);
end;

procedure TestPaletteResources;
const
  ResNames: array[0..2] of string = (
    'TMODERNCHECKLIST',
    'TMODERNCHECKLIST_150',
    'TMODERNCHECKLIST_200'
  );
  ExpectedSizes: array[0..2] of Integer = (24, 36, 48);
var
  I: Integer;
  Stream: TResourceStream;
  Png: TPortableNetworkGraphic;
begin
  for I := Low(ResNames) to High(ResNames) do
  begin
    Stream := TResourceStream.Create(HINSTANCE, ResNames[I], RT_RCDATA);
    Png := TPortableNetworkGraphic.Create;
    try
      Png.LoadFromStream(Stream);
      Check((Png.Width = ExpectedSizes[I]) and (Png.Height = ExpectedSizes[I]),
        Format('Palette icon %s size mismatch (%dx%d)', [ResNames[I], Png.Width, Png.Height]));
    finally
      Png.Free;
      Stream.Free;
    end;
  end;
end;

procedure TCheckListAccess.EnterDesignMode;
begin
  SetDesigning(True);
end;

procedure TestPadding;
var
  List: TCheckListAccess;
  Before, After: TRect;
  I: Integer;
begin
  List := TCheckListAccess.Create(nil);
  try
    List.SetBounds(0, 0, 180, 90);
    List.EnterDesignMode;
    List.Items.Add('Entry');
    Check(csNoDesignVisible in List.Controls[0].ControlStyle, 'Designer hides an unnecessary scrollbar');
    for I := 1 to 12 do List.Items.Add('Extra item');
    Check(List.Controls[0].Visible and not (csNoDesignVisible in List.Controls[0].ControlStyle),
      'Designer exposes the scrollbar when items overflow');
    List.Items.Clear;
    List.Items.Add('Entry');
    Check(not List.Controls[0].Visible and (csNoDesignVisible in List.Controls[0].ControlStyle),
      'Designer hides the scrollbar again after deleting items');
    Before := List.ItemRect(0);
    List.Padding.Left := 9;
    List.Padding.Top := 6;
    List.Padding.Right := 12;
    List.Padding.Bottom := 8;
    After := List.ItemRect(0);
    Check((After.Left = Before.Left + List.Scale96ToFont(9)) and
      (After.Top = Before.Top + List.Scale96ToFont(6)) and
      (After.Right = Before.Right - List.Scale96ToFont(12)), 'Padding insets item bounds');
    Check(List.ItemAtPos(Point(Before.Left, Before.Top), True) = -1, 'Padding excludes mouse hits');
    Check(List.ItemAtPos(After.TopLeft, True) = 0, 'Padded item remains selectable');
    List.SimulateScale(192);
    Before := List.ItemRect(0);
    List.Padding.Left := 0;
    Check(Before.Left - List.ItemRect(0).Left = 18, 'Padding scales at 192 DPI');
  finally
    List.Free;
  end;
end;

procedure TestDefaultsAndCheckedAPI;
var
  List: TModernCheckList;
  CopyList: TStringList;
  Indices: TModernCheckListIndexArray;
  ObjA, ObjC: TObject;
begin
  List := TModernCheckList.Create(nil);
  CopyList := TStringList.Create;
  ObjA := TObject.Create;
  ObjC := TObject.Create;
  try
    Check(not List.AllowGrayed, 'Default AllowGrayed = False');
    Check(not List.CheckOnClick, 'Default CheckOnClick = False');
    Check(not List.ReadOnly, 'Default ReadOnly = False');
    Check(List.CheckBoxSize = 16, 'Default CheckBoxSize = 16');
    Check(List.CheckBoxSpacing = 8, 'Default CheckBoxSpacing = 8');
    Check(List.CheckBoxCornerRadius = 4, 'Default CheckBoxCornerRadius = 4');
    Check(List.HeaderBackgroundColor = clInfoBk, 'Default HeaderBackgroundColor = clInfoBk');
    Check(List.HeaderColor = clInfoText, 'Default HeaderColor = clInfoText');
    Check(List.CheckedCount = 0, 'Empty CheckedCount = 0');
    Check(List.CheckedItems.Count = 0, 'Empty CheckedItems.Count = 0');

    List.Items.Add('Section');
    List.Items.AddObject('Alpha', ObjA);
    List.Items.Add('Beta');
    List.Items.AddObject('Gamma', ObjC);
    List.Items.Add('Disabled');

    List.Header[0] := True;
    List.Checked[0] := True;
    Check(not List.Checked[0] and (List.State[0] = cbUnchecked),
      'Header item cannot be checked');

    List.Checked[1] := True;
    List.State[2] := cbGrayed;
    List.Checked[3] := True;
    List.ItemEnabled[4] := False;

    Check(List.CheckedCount = 2, 'CheckedCount counts only cbChecked non-header items');
    Check(List.CheckedItems.Count = 2, 'CheckedItems.Count matches CheckedCount');
    Check((List.CheckedItems[0] = 'Alpha') and (List.CheckedItems.Objects[0] = ObjA),
      'CheckedItems[0] preserves text and object');
    Check((List.CheckedItems[1] = 'Gamma') and (List.CheckedItems.Objects[1] = ObjC),
      'CheckedItems[1] preserves text and object');

    List.GetCheckedItems(CopyList, False);
    Check((CopyList.Count = 2) and (CopyList.CommaText = 'Alpha,Gamma'),
      'GetCheckedItems without grayed');
    List.GetCheckedItems(CopyList, True);
    Check((CopyList.Count = 3) and (CopyList.CommaText = 'Alpha,Beta,Gamma'),
      'GetCheckedItems with IncludeGrayed');

    Indices := List.CheckedIndices(False);
    Check((Length(Indices) = 2) and (Indices[0] = 1) and (Indices[1] = 3),
      'CheckedIndices without grayed');
    Indices := List.CheckedIndices(True);
    Check((Length(Indices) = 3) and (Indices[0] = 1) and (Indices[1] = 2) and (Indices[2] = 3),
      'CheckedIndices with grayed');

    // Toggle without AllowGrayed
    List.Toggle(1);
    Check(List.State[1] = cbUnchecked, 'Toggle cbChecked -> cbUnchecked');
    List.Toggle(1);
    Check(List.State[1] = cbChecked, 'Toggle cbUnchecked -> cbChecked');
    List.Toggle(0);
    Check(List.State[0] = cbUnchecked, 'Toggle on header is a no-op');

    // Toggle with AllowGrayed
    List.AllowGrayed := True;
    List.Toggle(1);
    Check(List.State[1] = cbGrayed, 'AllowGrayed Toggle cbChecked -> cbGrayed');
    List.Toggle(1);
    Check(List.State[1] = cbUnchecked, 'AllowGrayed Toggle cbGrayed -> cbUnchecked');

    // CheckAll options
    List.State[1] := cbGrayed;
    List.State[2] := cbUnchecked;
    List.State[4] := cbUnchecked;
    List.CheckAll(cbChecked, False, False);
    Check(List.State[0] = cbUnchecked, 'CheckAll skips header');
    Check(List.State[1] = cbGrayed, 'CheckAll(aAllowGrayed=False) preserves cbGrayed');
    Check(List.State[2] = cbChecked, 'CheckAll checks enabled unchecked item');
    Check(List.State[4] = cbUnchecked, 'CheckAll(aAllowDisabled=False) skips disabled item');

    List.CheckAll(cbChecked, True, True);
    Check((List.State[0] = cbUnchecked) and (List.State[1] = cbChecked) and
      (List.State[2] = cbChecked) and (List.State[3] = cbChecked) and
      (List.State[4] = cbChecked), 'CheckAll(True, True) checks all non-header items');
  finally
    ObjC.Free;
    ObjA.Free;
    CopyList.Free;
    List.Free;
  end;
end;

procedure TestItemsMutationsAndSorting;
var
  List, Clone: TModernCheckList;
begin
  List := TModernCheckList.Create(nil);
  Clone := TModernCheckList.Create(nil);
  try
    List.Items.Add('Delta');
    List.Items.Add('Alpha');
    List.Items.Add('Charlie');
    List.Items.Add('Bravo');

    List.Checked[0] := True;       // Delta checked
    List.ItemEnabled[1] := False;  // Alpha disabled
    List.State[2] := cbGrayed;     // Charlie grayed
    List.Header[3] := True;        // Bravo header

    // Insert at index 1
    List.Items.Insert(1, 'Echo');
    Check(List.Checked[0] and (not List.Checked[1]) and (not List.ItemEnabled[2]) and
      (List.State[3] = cbGrayed) and List.Header[4],
      'Insert shifts metadata cleanly');

    // Delete inserted item
    List.Items.Delete(1);
    Check(List.Checked[0] and (not List.ItemEnabled[1]) and
      (List.State[2] = cbGrayed) and List.Header[3],
      'Delete removes metadata cleanly');

    // Exchange via CheckList.Exchange
    List.Exchange(0, 2);
    Check((List.Items[0] = 'Charlie') and (List.State[0] = cbGrayed) and
      (List.Items[2] = 'Delta') and List.Checked[2],
      'Exchange swaps items and metadata');

    // Move
    List.Items.Move(2, 0);
    Check((List.Items[0] = 'Delta') and List.Checked[0] and
      (List.Items[1] = 'Charlie') and (List.State[1] = cbGrayed),
      'Move preserves metadata');

    // Rename in place
    List.Items[0] := 'DeltaRenamed';
    Check(List.Checked[0] and (List.CheckedItems.CommaText = 'DeltaRenamed'),
      'In-place string update preserves check state and refreshes CheckedItems');

    // Assign between checklists
    Clone.Items.Assign(List.Items);
    Check((Clone.Count = List.Count) and Clone.Checked[0] and
      (Clone.State[1] = cbGrayed) and (not Clone.ItemEnabled[2]) and Clone.Header[3],
      'Assign copies per-item metadata');

    // Sorted := True moves metadata with each item
    List.Items[0] := 'Delta';
    List.Sorted := True;
    Check((List.Items[0] = 'Alpha') and (not List.ItemEnabled[0]),
      'Sorted preserves disabled flag on Alpha');
    Check((List.Items[1] = 'Bravo') and List.Header[1],
      'Sorted preserves Header flag on Bravo');
    Check((List.Items[2] = 'Charlie') and (List.State[2] = cbGrayed),
      'Sorted preserves cbGrayed on Charlie');
    Check((List.Items[3] = 'Delta') and List.Checked[3],
      'Sorted preserves Checked on Delta');

    List.Clear;
    Check((List.Count = 0) and (List.CheckedCount = 0) and (List.CheckedItems.Count = 0),
      'Clear resets items and CheckedItems');
  finally
    Clone.Free;
    List.Free;
  end;
end;

procedure TestMouseKeyboardAndVeto;
var
  List: TCheckListAccess;
  Rec: TEventRecorder;
  Box, Row: TRect;
  Key: Word;
  Ch: TUTF8Char;
begin
  List := TCheckListAccess.Create(nil);
  Rec := TEventRecorder.Create;
  try
    List.SetBounds(0, 0, 240, 160);
    List.Items.Add('Header');
    List.Items.Add('Apple');
    List.Items.Add('Banana');
    List.Items.Add('Cherry');
    List.Header[0] := True;
    List.ItemEnabled[3] := False;
    List.OnClickCheck := @Rec.HandleClickCheck;
    List.OnItemCheck := @Rec.HandleItemCheck;
    List.OnCheckChanging := @Rec.HandleCheckChanging;

    // Click checkbox of Apple (index 1)
    Box := List.CheckBoxRect(1);
    Check(not IsRectEmpty(Box), 'CheckBoxRect(1) is non-empty');
    Check(IsRectEmpty(List.CheckBoxRect(0)), 'CheckBoxRect(0) for header is empty');
    List.SimulateMouseDown((Box.Left + Box.Right) div 2, (Box.Top + Box.Bottom) div 2);
    Check(List.Checked[1], 'Clicking checkbox checks Apple');
    Check((Rec.ClickCheckCount = 1) and (Rec.ItemCheckCount = 1) and (Rec.LastItemCheckIndex = 1),
      'OnClickCheck and OnItemCheck fired once for Apple');
    Check((Rec.LastObservedCheckedCount = 1) and (Rec.LastObservedCheckedText = 'Apple'),
      'OnClickCheck observes updated CheckedCount and CheckedItems');

    // Click text area of Banana (index 2) with CheckOnClick = False
    Row := List.ItemRect(2);
    List.SimulateMouseDown(Row.Right - 10, (Row.Top + Row.Bottom) div 2);
    Check((List.ItemIndex = 2) and (not List.Checked[2]),
      'Clicking text selects Banana without toggling when CheckOnClick=False');
    Check(Rec.ClickCheckCount = 1, 'OnClickCheck not fired on text click');

    // Click text area of Banana with CheckOnClick = True
    List.CheckOnClick := True;
    List.SimulateMouseDown(Row.Right - 10, (Row.Top + Row.Bottom) div 2);
    Check(List.Checked[2] and (Rec.ClickCheckCount = 2) and (Rec.LastItemCheckIndex = 2),
      'CheckOnClick=True toggles on text click');

    // Disabled item click does not toggle
    Box := List.CheckBoxRect(3);
    List.SimulateMouseDown((Box.Left + Box.Right) div 2, (Box.Top + Box.Bottom) div 2);
    Check((not List.Checked[3]) and (Rec.ClickCheckCount = 2),
      'Disabled item cannot be toggled by click');

    // Header click does not toggle
    Row := List.ItemRect(0);
    List.SimulateMouseDown(Row.Left + 10, (Row.Top + Row.Bottom) div 2);
    Check((not List.Checked[0]) and (Rec.ClickCheckCount = 2),
      'Header item cannot be toggled by click');

    // Space key toggles current item
    List.ItemIndex := 1;
    Key := VK_SPACE;
    List.SimulateKeyDown(Key, []);
    Check((Key = 0) and (not List.Checked[1]) and (Rec.ClickCheckCount = 3),
      'Space key unchecks focused Apple');

    // Space key when ItemIndex = -1 selects 0 (header: no toggle)
    List.ItemIndex := -1;
    Key := VK_SPACE;
    List.SimulateKeyDown(Key, []);
    Check((List.ItemIndex = 0) and (not List.Checked[0]) and (Rec.ClickCheckCount = 3),
      'Space with ItemIndex=-1 selects item 0');

    // Space UTF8KeyPress does not trigger prefix search
    List.ItemIndex := 2;
    Ch := ' ';
    List.SimulateUTF8KeyPress(Ch);
    Check(List.ItemIndex = 2, 'Space UTF8KeyPress does not jump selection');

    // Normal prefix search still works
    Ch := 'a';
    List.SimulateUTF8KeyPress(Ch);
    Check(List.ItemIndex = 1, 'Prefix search finds Apple');

    // Veto via OnCheckChanging
    Rec.VetoNext := True;
    Key := VK_SPACE;
    List.SimulateKeyDown(Key, []);
    Check((not List.Checked[1]) and (Rec.ClickCheckCount = 3) and
      (Rec.LastChangingIndex = 1) and (Rec.LastChangingNextState = cbChecked),
      'OnCheckChanging veto prevents state change and suppresses OnClickCheck');
    Rec.VetoNext := False;

    // ReadOnly blocks user interaction
    List.ReadOnly := True;
    Key := VK_SPACE;
    List.SimulateKeyDown(Key, []);
    Check((not List.Checked[1]) and (Rec.ClickCheckCount = 3),
      'ReadOnly blocks Space toggle');
    List.ReadOnly := False;

    // Callback mutating ReadOnly during OnCheckChanging aborts safely
    Rec.SetReadOnlyOnChanging := True;
    Key := VK_SPACE;
    List.SimulateKeyDown(Key, []);
    Check((not List.Checked[1]) and (Rec.ClickCheckCount = 3),
      'Enabling ReadOnly inside OnCheckChanging aborts toggle');
    List.ReadOnly := False;

    // Callback clearing Items during OnCheckChanging aborts safely
    Rec.ClearOnChanging := True;
    Key := VK_SPACE;
    List.SimulateKeyDown(Key, []);
    Check((List.Count = 0) and (Rec.ClickCheckCount = 3),
      'Clearing Items inside OnCheckChanging aborts safely without crash');
  finally
    Rec.Free;
    List.Free;
  end;
end;

procedure TestRTLMultiColumnAndHiDPI;
var
  List: TCheckListAccess;
  Box96, Box144, Box192, RowLTR, BoxLTR, RowRTL, BoxRTL: TRect;
  W96, W144, W192: Integer;
begin
  List := TCheckListAccess.Create(nil);
  try
    List.SetBounds(0, 0, 320, 160);
    List.Items.Add('One');
    List.Items.Add('Two');
    List.Items.Add('Three');
    List.Items.Add('Four');

    // LTR vs RTL checkbox position
    RowLTR := List.ItemRect(0);
    BoxLTR := List.CheckBoxRect(0);
    Check((BoxLTR.Left > RowLTR.Left) and (BoxLTR.Right < (RowLTR.Left + RowLTR.Right) div 2),
      'LTR checkbox sits on the left side');

    List.BiDiMode := bdRightToLeft;
    RowRTL := List.ItemRect(0);
    BoxRTL := List.CheckBoxRect(0);
    Check((BoxRTL.Right < RowRTL.Right) and (BoxRTL.Left > (RowRTL.Left + RowRTL.Right) div 2),
      'RTL checkbox sits on the right side');
    List.SimulateMouseDown((BoxRTL.Left + BoxRTL.Right) div 2, (BoxRTL.Top + BoxRTL.Bottom) div 2);
    Check(List.Checked[0], 'RTL hit-test toggles item 0');

    // Multi-column check hit-test
    List.BiDiMode := bdLeftToRight;
    List.Columns := 2;
    BoxLTR := List.CheckBoxRect(1);
    Check(BoxLTR.Left > List.Width div 2 - 20, 'Column 2 checkbox positioned in second column');
    List.SimulateMouseDown((BoxLTR.Left + BoxLTR.Right) div 2, (BoxLTR.Top + BoxLTR.Bottom) div 2);
    Check(List.Checked[1], 'Multi-column hit-test toggles column 2 item');

    // HiDPI scaling at 96, 144, 192 DPI
    List.Columns := 1;
    List.Font.PixelsPerInch := 96;
    Box96 := List.CheckBoxRect(0);
    W96 := List.CheckWidth;

    List.SimulateScale(144);
    Box144 := List.CheckBoxRect(0);
    W144 := List.CheckWidth;

    List.SimulateScale(192);
    Box192 := List.CheckBoxRect(0);
    W192 := List.CheckWidth;

    Check((W144 > W96) and (W192 > W144),
      Format('CheckWidth scales with DPI (%d -> %d -> %d)', [W96, W144, W192]));
    Check(((Box144.Right - Box144.Left) > (Box96.Right - Box96.Left)) and
      ((Box192.Right - Box192.Left) > (Box144.Right - Box144.Left)),
      'CheckBoxRect scales with DPI');

    // Hit-test still works after scaling to 192 DPI
    List.Checked[2] := False;
    Box192 := List.CheckBoxRect(2);
    List.SimulateMouseDown((Box192.Left + Box192.Right) div 2, (Box192.Top + Box192.Bottom) div 2);
    Check(List.Checked[2], 'Hit-test aligned at 192 DPI');
  finally
    List.Free;
  end;
end;

procedure TestThemePaintingAndOwnerDraw;
var
  Manager: TModernThemeManager;
  List: TCheckListAccess;
  BmpLight, BmpDark, BmpCustom: TBitmap;
  Rec: TEventRecorder;
  HeaderRow, Box0: TRect;
  HeaderPixelLight, HeaderPixelDark: TColor;
begin
  Manager := TModernThemeManager.Create(nil);
  List := TCheckListAccess.Create(nil);
  BmpLight := TBitmap.Create;
  BmpDark := TBitmap.Create;
  BmpCustom := TBitmap.Create;
  Rec := TEventRecorder.Create;
  try
    List.SetBounds(0, 0, 220, 140);
    List.Items.Add('Group A');
    List.Items.Add('Checked item');
    List.Items.Add('Grayed item');
    List.Items.Add('Disabled item');
    List.Header[0] := True;
    List.Checked[1] := True;
    List.State[2] := cbGrayed;
    List.ItemEnabled[3] := False;
    List.ItemIndex := 1;

    List.ThemeManager := Manager;
    Manager.ActiveTheme := 'Light';
    Manager.CurrentTheme.WindowColor := clAqua;
    List.Render(BmpLight);
    Check(ColorToRGB(BmpLight.Canvas.Pixels[List.Width div 2, List.Height - 8]) =
      ColorToRGB(clAqua), 'Checklist body uses the active WindowColor');
    HeaderRow := List.ItemRect(0);
    HeaderPixelLight := BmpLight.Canvas.Pixels[HeaderRow.Right - 4, HeaderRow.Top + 2];

    Manager.ActiveTheme := 'Dark';
    List.Render(BmpDark);
    HeaderPixelDark := BmpDark.Canvas.Pixels[HeaderRow.Right - 4, HeaderRow.Top + 2];
    Check(HeaderPixelLight <> HeaderPixelDark,
      'Light and Dark themes paint distinct themed surfaces/headers');

    // Verify OnDrawItem receives odChecked / odGrayed and shifted ARect
    List.OnDrawItem := @Rec.HandleDrawItem;
    List.Render(BmpCustom);
    Check(Rec.DrawItemCount >= 4, 'OnDrawItem called for visible items');
    Box0 := List.ItemRect(3);
    Check(Rec.LastDrawRect.Left > Box0.Left,
      'OnDrawItem ARect is shifted past checkbox prefix');
    Check(odDisabled in Rec.LastDrawState,
      'OnDrawItem receives odDisabled for disabled item');

    // Freeing ThemeManager cleanly unbinds
    FreeAndNil(Manager);
    Check(List.ThemeManager = nil, 'Freeing ThemeManager clears binding');
    List.OnDrawItem := nil;
    List.Render(BmpLight);
  finally
    Rec.Free;
    BmpCustom.Free;
    BmpDark.Free;
    BmpLight.Free;
    List.Free;
    Manager.Free;
  end;
end;

procedure TestStreamingRoundTrip;
var
  Root, ReloadedRoot: TStreamingRoot;
  Manager, ReloadedManager: TModernThemeManager;
  List, Reloaded: TModernCheckList;
  Stream: TMemoryStream;
begin
  Root := TStreamingRoot.Create(nil);
  ReloadedRoot := TStreamingRoot.Create(nil);
  Stream := TMemoryStream.Create;
  try
    Manager := TModernThemeManager.Create(Root);
    Manager.Name := 'ThemeMgr';
    Manager.ActiveTheme := 'Dark';

    List := TModernCheckList.Create(Root);
    List.Name := 'CheckList1';
    List.ThemeManager := Manager;
    List.AllowGrayed := True;
    List.CheckOnClick := True;
    List.ReadOnly := True;
    List.CheckBoxSize := 18;
    List.CheckBoxSpacing := 10;
    List.CheckBoxCornerRadius := 3;
    List.HeaderBackgroundColor := clYellow;
    List.HeaderColor := clNavy;
    List.Items.Add('Section 1');
    List.Items.Add('First');
    List.Items.Add('Second');
    List.Items.Add('Third');
    List.Header[0] := True;
    List.Checked[1] := True;
    List.State[2] := cbGrayed;
    List.ItemEnabled[3] := False;

    Stream.WriteComponent(Root);
    Stream.Position := 0;
    Stream.ReadComponent(ReloadedRoot);

    ReloadedManager := ReloadedRoot.FindComponent('ThemeMgr') as TModernThemeManager;
    Reloaded := ReloadedRoot.FindComponent('CheckList1') as TModernCheckList;
    Check((ReloadedManager <> nil) and (Reloaded <> nil), 'Reloaded components exist');
    Check(Reloaded.ThemeManager = ReloadedManager, 'Stream preserves ThemeManager link');
    Check(Reloaded.AllowGrayed and Reloaded.CheckOnClick and Reloaded.ReadOnly,
      'Stream preserves boolean properties');
    Check((Reloaded.CheckBoxSize = 18) and (Reloaded.CheckBoxSpacing = 10) and
      (Reloaded.CheckBoxCornerRadius = 3), 'Stream preserves checkbox metrics');
    Check((Reloaded.HeaderBackgroundColor = clYellow) and (Reloaded.HeaderColor = clNavy),
      'Stream preserves header colors');
    Check((Reloaded.Count = 4) and Reloaded.Header[0] and Reloaded.Checked[1] and
      (Reloaded.State[2] = cbGrayed) and (not Reloaded.ItemEnabled[3]),
      'Stream preserves Items, Data states, and ItemFlags');
    Check((Reloaded.CheckedCount = 1) and (Reloaded.CheckedItems.CommaText = 'First'),
      'Streamed component exposes accurate CheckedItems');
  finally
    Stream.Free;
    ReloadedRoot.Free;
    Root.Free;
  end;
end;

begin
  try
    RegisterClass(TStreamingRoot);
    Application.Initialize;
    TestPaletteResources;
    TestPadding;
    TestDefaultsAndCheckedAPI;
    TestItemsMutationsAndSorting;
    TestMouseKeyboardAndVeto;
    TestRTLMultiColumnAndHiDPI;
    TestThemePaintingAndOwnerDraw;
    TestStreamingRoundTrip;
    WriteLn('ModernCheckList tests passed.');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, 'FAIL: ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
