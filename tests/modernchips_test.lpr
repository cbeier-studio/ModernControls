program ModernChipsTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Controls, StdCtrls, ExtCtrls, Graphics, LCLType,
  ModernChips, ModernThemeManager, ModernEdit, ModernScrollBox;

type
  TTypingEdit = class(TModernEdit)
  public
    procedure TypeChar(const Value: TUTF8Char);
  end;

  TTestEdit = class(TModernChipsEdit)
    property Editor: TModernEdit read FEditor;
    function CanAutoSize(var NewWidth, NewHeight: Integer): Boolean; override;
    procedure ApplyAutoSize;
  end;

  TChangeObserver = class
    Count: Integer;
    procedure Changed(Sender: TObject);
  end;

procedure TTypingEdit.TypeChar(const Value: TUTF8Char);
var Key: TUTF8Char;
begin
  Key := Value;
  UTF8KeyPress(Key);
end;

function TTestEdit.CanAutoSize(var NewWidth, NewHeight: Integer): Boolean;
begin
  Result := inherited CanAutoSize(NewWidth, NewHeight);
end;

procedure TTestEdit.ApplyAutoSize;
begin
  DoAutoSize;
end;

procedure CheckAutoHeight;
var Edit: TTestEdit; W, H, EmptyHeight: Integer;
begin
  Edit := TTestEdit.Create(nil);
  try
    Edit.Width := 371;
    Edit.AutoSize := True;
    Edit.GetPreferredSize(W, EmptyHeight, True);
    if W <> 0 then raise Exception.Create('AutoSize must leave preferred width undefined');
    Edit.AddChip('A long recipient that exceeds the visible field width');
    Edit.Padding.Top := Edit.Padding.Top + 10;
    Edit.GetPreferredSize(W, H, True);
    if H < EmptyHeight + 10 then raise Exception.Create('AutoSize must include vertical padding');
    W := 900;
    Edit.CanAutoSize(W, H);
    if W <> 371 then raise Exception.Create('AutoSize must preserve configured width');
    Edit.Clear;
    Edit.GetPreferredSize(W, H, True);
    if H < EmptyHeight + 10 then raise Exception.Create('Empty field must retain chip insertion height');
  finally
    Edit.Free;
  end;
end;

procedure CheckAutoHeightWithFrame;
var
  Frame: TFrame;
  Edit: TTestEdit;
  I, W, H: Integer;
begin
  Frame := TFrame.Create(nil);
  try
    Edit := TTestEdit.Create(Frame);
    Edit.Parent := Frame;
    Edit.SetBounds(0, 0, 280, 90);
    Edit.AutoSize := True;
    for I := 1 to 4 do
    begin
      Edit.Border.Width := I;
      Edit.Padding.Top := I + 4;
      Edit.AddChip('A recipient wider than the visible field');
      Edit.ApplyAutoSize;
      Edit.GetPreferredSize(W, H, True);
      if (W <> 0) or (Edit.Width <> 280) or (Edit.Height <> H) then
        raise Exception.Create('The host height must settle independently of the viewport bounds');
      Edit.Clear;
    end;
  finally
    Frame.Free;
  end;
end;

procedure CheckAutoHeightWithParent;
var
  Form: TForm;
  Edit: TTestEdit;
  W, H: Integer;
begin
  Form := TForm.CreateNew(nil);
  Edit := TTestEdit.Create(Form);
  try
    Form.SetBounds(0, 0, 600, 400);
    Edit.Parent := Form;
    Form.Show;
    Edit.Width := 371;
    Edit.HandleNeeded;
    Edit.AutoSize := True;
    Edit.AddChip('A long recipient that exceeds the visible field width');
    Edit.Padding.Top := Edit.Padding.Top + 10;
    Edit.GetPreferredSize(W, H, True);
    Application.ProcessMessages;
    if Edit.Width <> 371 then
      raise Exception.Create('AutoSize must preserve width with a parent handle');
    if Edit.Height <> H then
      raise Exception.CreateFmt('AutoSize height mismatch: actual %d, preferred %d',
        [Edit.Height, H]);
  finally
    Edit.Free;
    Form.Free;
  end;
end;

procedure TChangeObserver.Changed(Sender: TObject);
begin
  Inc(Count);
end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then raise Exception.Create(Description);
end;

procedure CheckValues(Control: TCustomModernChips; const Values: array of string);
var
  I: Integer;
begin
  Check(Control.Items.Count = Length(Values), 'Unexpected number of chips');
  for I := 0 to High(Values) do
    Check((Control.Items[I] = Values[I]) and (Control.Chips[I].Caption = Values[I]),
      'Unexpected value at index ' + IntToStr(I));
end;

procedure CheckModel;
var
  Edit: TTestEdit;
  Panel: TModernChipsPanel;
  Observer: TChangeObserver;
  Theme: TModernThemeManager;
  Key: Word;
  I: Integer;
begin
  Edit := TTestEdit.Create(nil);
  Panel := TModernChipsPanel.Create(nil);
  Observer := TChangeObserver.Create;
  Theme := TModernThemeManager.Create(nil);
  try
    Edit.OnChange := @Observer.Changed;
    Edit.MaxChips := 2;
    Edit.Items.BeginUpdate;
    try
      Edit.Items.Add('one');
      Edit.Items.Insert(0, 'two');
      Check(Edit.Items.Add('three') = -1, 'Bounded Items.Add');
      {$if FPC_FULLVERSION < 30204}
      try
        Edit.Items.InsertObject(0, 'discard', Observer);
        Check(False, 'Full InsertObject must raise on the older RTL');
      except
        on EListError do ;
      end;
      {$else}
      Edit.Items.InsertObject(0, 'discard', Observer);
      {$endif}
    finally
      Edit.Items.EndUpdate;
    end;
    Check(Observer.Count = 1, 'Batched change notification');
    CheckValues(Edit, ['two', 'one']);
    Check(Edit.Items.Objects[0] = nil, 'Rejected insertion preserves objects');
    Edit.Text := '  北京 😀  ';
    Check(not Edit.CommitText and (Edit.Text <> ''), 'Limit preserves pending text');
    Edit.DeleteChip(0);
    Check(Edit.CommitText and (Edit.Text = ''), 'Commit clears pending text');
    CheckValues(Edit, ['one', '北京 😀']);
    Key := VK_BACK;
    Edit.Editor.OnKeyDown(Edit.Editor, Key, []);
    Check(Key = 0, 'Backspace consumed');
    CheckValues(Edit, ['one']);

    Edit.MaxChips := 0;
    Edit.Delimiter := ';';
    Edit.Items.Clear;
    Edit.Items.Add(' a;b ');
    Edit.Items.Add('東京 "引用"');
    Edit.Items.Add('first' + #10 + 'second');
    Edit.Items.Add('');
    Panel.Delimiter := Edit.Delimiter;
    Panel.DelimitedText := Edit.DelimitedText;
    Check(Panel.ToJSONArray = Edit.ToJSONArray, 'DelimitedText round trip');
    Panel.FromJSONArray(Edit.ToJSONArray);
    Check(Panel.ToJSONArray = Edit.ToJSONArray, 'JSON round trip');
    Panel.FromCSV(Edit.ToCSV);
    Check(Panel.ToJSONArray = Edit.ToJSONArray, 'CSV round trip');
    try
      Panel.FromJSONArray('["changed", 42]');
      Check(False, 'Invalid JSON item must raise');
    except
      on EConvertError do Check(Panel.ToJSONArray = Edit.ToJSONArray, 'Atomic JSON validation');
    end;
    try
      Panel.FromCSV('first' + LineEnding + 'second');
      Check(False, 'Multiple CSV records must raise');
    except
      on EConvertError do Check(Panel.ToJSONArray = Edit.ToJSONArray, 'Atomic CSV validation');
    end;

    Panel.MaxChips := 1;
    CheckValues(Panel, [' a;b ']);
    Panel.FromJSONArray('["first", "second"]');
    CheckValues(Panel, ['first']);
    Panel.FromCSV('""');
    CheckValues(Panel, ['']);
    Panel.FromCSV('');
    CheckValues(Panel, []);

    Edit.ThemeManager := Theme;
    Panel.ThemeManager := Theme;
    Panel.AddChip('themed');
    Theme.ActiveTheme := 'Dark';
    Check(Edit.Chips[0].ThemeManager = Theme, 'Theme binds existing chips');
    Check(Panel.Chips[0].ThemeManager = Theme, 'Theme binds new chips');
    FreeAndNil(Theme);
    Check((Edit.ThemeManager = nil) and (Panel.Chips[0].ThemeManager = nil),
      'Removing manager releases references');

    Edit.SetBounds(0, 0, 265, 68);
    Edit.MinEditWidth := 115;
    for I := 1 to 12 do Edit.AddChip('test ' + IntToStr(I));
    Check(Edit.Editor.Width >= Edit.Scale96ToFont(115), 'Overflow reserves space for editor');
    Check(Edit.Editor.Parent = Edit.Chips[0].Parent, 'Chips and editor share one viewport');
    Check(not TScrollBox(Edit.Editor.Parent).HorzScrollBar.Visible,
      'Overflow does not show a horizontal scrollbar');
    Check(Edit.Editor.BoundsRect.Right <= Edit.Editor.Parent.ClientWidth,
      'Editor stays within viewport when no chip has focus');
  finally
    Theme.Free;
    Edit.Free;
    Panel.Free;
    Observer.Free;
  end;
end;

type
  TInputObserver = class
    ExpectedSender: TObject;
    TextChanges, KeyCalls, EditDone, Clicks: Integer;
    procedure TextChanged(Sender: TObject);
    procedure KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditingDone(Sender: TObject);
    procedure Click(Sender: TObject);
    procedure ChipClick(Sender: TObject; Index: Integer; Chip: TModernChip);
    procedure Validate(Sender: TObject; var Value: string; var Accept: Boolean;
      var ErrorMessage: string);
  end;

procedure TInputObserver.TextChanged(Sender: TObject);
begin
  Check(Sender = ExpectedSender, 'Text-change sender');
  Inc(TextChanges);
end;

procedure TInputObserver.KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  Check(Sender = ExpectedSender, 'Key sender');
  Inc(KeyCalls);
  Key := 0;
end;

procedure TInputObserver.EditingDone(Sender: TObject);
begin
  Check(Sender = ExpectedSender, 'EditingDone sender');
  Inc(EditDone);
end;

procedure TInputObserver.Click(Sender: TObject);
begin
  Check(Sender = ExpectedSender, 'Click sender');
  Inc(Clicks);
end;

procedure TInputObserver.ChipClick(Sender: TObject; Index: Integer; Chip: TModernChip);
begin
  Check(Sender = ExpectedSender, 'Chip-click sender');
  Check((Index = 0) and (Chip = TModernChipsPanel(Sender).Chips[Index]),
    'Chip-click index and control');
  Check(Chip.Selected, 'Filter selected before chip-click callback');
  Chip.Selected := False;
end;

procedure TInputObserver.Validate(Sender: TObject; var Value: string;
  var Accept: Boolean; var ErrorMessage: string);
begin
  Check(Sender = ExpectedSender, 'Validation sender');
  Accept := Value <> 'invalid';
  if Accept then Value := UpperCase(Value)
  else ErrorMessage := 'Enter a recipient';
end;

procedure CheckCustomization;
var
  Edit: TTestEdit;
  Panel: TModernChipsPanel;
  Observer: TInputObserver;
  Key: Word;
  PreferredWidth, PreferredHeight: Integer;
begin
  Edit := TTestEdit.Create(nil);
  Panel := TModernChipsPanel.Create(nil);
  Observer := TInputObserver.Create;
  try
    Observer.ExpectedSender := Edit;
    Edit.OnTextChange := @Observer.TextChanged;
    Edit.OnEditingDone := @Observer.EditingDone;
    Edit.OnValidate := @Observer.Validate;
    Edit.OnKeyDown := @Observer.KeyDown;
    Edit.Text := 'invalid';
    Check(not Edit.CommitText and Edit.Invalid and (Edit.Text = 'invalid') and
      (Edit.ValidationMessage = 'Enter a recipient'), 'Rejected text stays pending');
    Edit.Text := 'abc';
    Key := VK_RETURN;
    Edit.Editor.OnKeyDown(Edit.Editor, Key, []);
    Check((Key = 0) and (Observer.KeyCalls = 1) and (Edit.Text = 'abc') and
      (Edit.Items.Count = 0), 'External handler can consume commit key');
    Check(Edit.CommitText and (Observer.TextChanges = 3), 'Separate pending-text event');
    CheckValues(Edit, ['ABC']);
    Edit.Editor.EditingDone;
    Check(Observer.EditDone = 1, 'Editing completion relayed');
    Edit.ReadOnly := True;
    Edit.Text := 'next';
    Check(not Edit.CommitText and not Edit.Chips[0].Removable, 'Read-only user input');
    Edit.AddChip('programmatic');
    Check(not Edit.Chips[1].Removable, 'New read-only chip');

    Edit.Border.Width := 3;
    Edit.Padding.Left := 20;
    Edit.Padding.Top := 8;
    Edit.Padding.Bottom := 9;
    Edit.GetPreferredSize(PreferredWidth, PreferredHeight, True);
    Check(Edit.Editor.Parent.Left = 23, 'Padding and border inset the viewport');
    Check(PreferredHeight >= Edit.Chips[0].Height + 23, 'Preferred height includes chip and insets');

    Observer.ExpectedSender := Panel;
    Panel.OnClick := @Observer.Click;
    Panel.OnKeyDown := @Observer.KeyDown;
    Panel.ChipKind := mckFilter;
    Panel.AddChip('Alpha');
    Panel.Chips[0].Click;
    Key := VK_LEFT;
    Panel.Chips[0].OnKeyDown(Panel.Chips[0], Key, []);
    Check((Observer.Clicks = 1) and Panel.Chips[0].Selected and
      (Observer.KeyCalls = 2) and (Key = 0), 'Panel reports chip events and selects filter');
    Panel.Chips[0].Click;
    Check(not Panel.Chips[0].Selected, 'Second click deselects filter');
    Panel.OnChipClick := @Observer.ChipClick;
    Panel.Chips[0].Click;
    Check(not Panel.Chips[0].Selected, 'Chip-click handler can customize selection');
  finally
    Edit.Free;
    Panel.Free;
    Observer.Free;
  end;
end;

type
  TLifecycleObserver = class
    Added, Removed, SelectionChanges: Integer;
    LastID: string;
    DeleteOnAdd, FreeHostOnAdd: Boolean;
    procedure ChipAdded(Sender: TObject; Index: Integer; Chip: TModernChip);
    procedure ChipRemoved(Sender: TObject; Index: Integer; Chip: TModernChip);
    procedure ChipSelected(Sender: TObject);
  end;

procedure TLifecycleObserver.ChipAdded(Sender: TObject; Index: Integer; Chip: TModernChip);
begin
  Inc(Added);
  LastID := Chip.ID;
  Check(TCustomModernChips(Sender).Chips[Index] = Chip, 'Added chip is in current list');
  if FreeHostOnAdd then TCustomModernChips(Sender).Free
  else if DeleteOnAdd then TCustomModernChips(Sender).DeleteChip(Index);
end;

procedure TLifecycleObserver.ChipRemoved(Sender: TObject; Index: Integer; Chip: TModernChip);
begin
  Inc(Removed);
  LastID := Chip.ID;
  Check((Chip.Caption <> '') and (Index >= 0), 'Removed chip metadata is available');
end;

procedure TLifecycleObserver.ChipSelected(Sender: TObject);
begin
  Inc(SelectionChanges);
end;

procedure CheckChipMetrics;
var Chip, Restored: TModernChip;
    Stream: TMemoryStream;
    W, H, Wider, Taller, DPI: Integer;
begin
  Chip := TModernChip.Create(nil);
  try
    Chip.Caption := 'Metrics';
    Chip.ID := 'metric-id';
    Chip.ColorIndex := 5;
    Chip.SelectedBorderColor := clBlue;
    Chip.UnselectedTextColor := clGreen;
    Chip.ShowBorder := False;
    Chip.CornerRadius := 3;
    Chip.AutoSize := False;
    for DPI in [96, 144, 192] do
    begin
      Chip.Font.PixelsPerInch := DPI;
      Chip.Padding := 12;
      Chip.GetPreferredSize(W, H, True);
      Chip.Padding := 20;
      Chip.GetPreferredSize(Wider, Taller, True);
      Check((Wider - W = 2 * (Chip.Scale96ToFont(20) - Chip.Scale96ToFont(12))) and
        (H = Taller), 'Chip padding scales with DPI without changing height');
    end;
    Stream := TMemoryStream.Create;
    try
      Stream.WriteComponent(Chip);
      Stream.Position := 0;
      Restored := TModernChip(Stream.ReadComponent(nil));
      try
        Check((Restored.ID = 'metric-id') and (Restored.ColorIndex = 5) and
          (Restored.SelectedBorderColor = clBlue) and (Restored.UnselectedTextColor = clGreen) and
          (Restored.Padding = 20) and (Restored.CornerRadius = 3) and not Restored.ShowBorder,
          'Standalone chip metadata and appearance streaming');
      finally
        Restored.Free;
      end;
    finally
      Stream.Free;
    end;
  finally
    Chip.Free;
  end;
end;

procedure CheckEnhancedChips;
var
  Panel: TModernChipsPanel;
  Edit: TTestEdit;
  Observer: TLifecycleObserver;
  First, Second: TModernChip;
  IDs: TModernChipIDs;
  Values: TStringList;
  Stream: TMemoryStream;
  Restored: TModernChipsPanel;
  W, H, TallHeight: Integer;
begin
  Panel := TModernChipsPanel.Create(nil);
  Edit := TTestEdit.Create(nil);
  Observer := TLifecycleObserver.Create;
  Values := TStringList.Create;
  Stream := TMemoryStream.Create;
  try
    Check((Panel.ChipKind = mckFilter) and Panel.Selectable and not Panel.MultiSelect,
      'Panel selection defaults');
    Panel.AddChip('Duplicate', 'first');
    Panel.AddChip('Duplicate', 'second');
    First := Panel.Chips[0];
    Second := Panel.Chips[1];
    First.Data := Observer;
    First.ColorIndex := 4;
    First.OnChipSelected := @Observer.ChipSelected;
    Panel.SelectByID('FIRST');
    Check(First.Selected and not Second.Selected, 'ID selection ignores case');
    Panel.SelectByID('second');
    Check(not First.Selected and Second.Selected, 'Single selection enforces exclusivity');
    Panel.MultiSelect := True;
    Panel.SelectByCaption('duplicate');
    IDs := Panel.SelectedIDs;
    Check((Length(IDs) = 2) and (IDs[0] = 'first') and (IDs[1] = 'second'),
      'Selection arrays retain item order');
    Panel.SelectedIDs(Values);
    Check(Values.Count = 2, 'Selected IDs copied to TStrings');
    Panel.Items.Insert(0, 'Inserted');
    Panel.Items.Delete(0);
    Panel.Items.Move(0, 1);
    Check((Panel.Chips[1] = First) and First.Selected and (First.ID = 'first') and
      (First.Data = Pointer(Observer)) and (First.ColorIndex = 4) and (First.Index = 1),
      'Metadata and selection follow reordered duplicate values');
    Panel.Items.Exchange(0, 1);
    Check(Panel.Chips[0] = First, 'Metadata follows Exchange');
    Panel.Items.Delete(0);
    Check((Panel.Chips[0] = Second) and (Second.ID = 'second'), 'Deletion preserves surviving chip');
    Panel.ClearSelection;
    Check(Length(Panel.SelectedChips) = 0, 'Clear selection');
    Values.Clear;
    Values.Add('second');
    Panel.SelectByIDs(Values);
    Check(Second.Selected, 'Select IDs from TStrings');
    Panel.Selectable := False;
    Second.Click;
    Check(not Second.Selected and (Panel.Items.Count = 1), 'Nonselectable clicks preserve values');
    Panel.Selectable := True;
    Panel.MultiSelect := False;
    Panel.SelectByCaption('Duplicate');
    Check(Second.Selected, 'Re-enabled selection');

    Panel.ColorMode := mccPalette;
    Panel.ColorPalette.Add.Color := clYellow;
    Panel.ColorPalette.Add.Color := clBlue;
    Panel.ChipPadding := 20;
    Panel.ChipSpacing := 9;
    Panel.ChipCornerRadius := 3;
    Panel.SelectedTextColor := clBlack;
    Panel.UnselectedBorderColor := clGreen;
    Panel.AutoSize := True;
    Panel.Width := 130;
    Panel.AddChip('Another item');
    Panel.GetPreferredSize(W, TallHeight, True);
    Panel.Width := 600;
    Panel.GetPreferredSize(W, H, True);
    Check((W = 0) and (TallHeight > H), 'Panel AutoSize wraps and preserves width');
    Stream.WriteComponent(Panel);
    Stream.Position := 0;
    Restored := TModernChipsPanel(Stream.ReadComponent(nil));
    try
      Check((Restored.ColorPalette.Count = 2) and
        (Restored.ColorPalette[1].Color = clBlue) and (Restored.ChipPadding = 20) and
        (Restored.ChipSpacing = 9) and (Restored.ChipCornerRadius = 3) and
        (Restored.SelectedTextColor = clBlack) and Restored.AutoSize,
        'Panel style and palette streaming');
    finally
      Restored.Free;
    end;

    Edit.OnChipAdded := @Observer.ChipAdded;
    Edit.OnChipRemoved := @Observer.ChipRemoved;
    Edit.InvalidTokens.Add('blocked@example.org');
    Check(not Edit.AddChip(' BLOCKED@example.org '), 'Blocked direct addition');
    Edit.Text := 'blocked@example.org';
    Check(not Edit.CommitText and Edit.Invalid and (Edit.Text <> ''), 'Blocked commit preserves text');
    Edit.AutoCompleteMinChars := 2;
    Edit.AutoCompleteTokens.Add('alex@example.org');
    Edit.AutoCompleteTokens.Add('blocked@example.org');
    Edit.Text := '';
    TTypingEdit(Edit.Editor).TypeChar('a');
    Check(Edit.Text = 'a', 'Autocomplete waits for minimum characters');
    TTypingEdit(Edit.Editor).TypeChar('l');
    Check((Edit.Text = 'alex@example.org') and (Edit.Editor.SelText = 'ex@example.org'),
      'Autocomplete selects only suggested suffix');
    Check(Edit.CommitText and (Observer.Added = 1), 'Autocomplete commit emits added event');
    Edit.DeleteChip(0);
    Check((Observer.Removed = 1) and (Observer.LastID = 'alex@example.org'), 'Removal event includes ID');
    Edit.AddChip('Named', 'custom-id');
    Check(Observer.LastID = 'custom-id', 'Added event sees custom ID');
    Edit.AddChip('Alpha', 'alpha');
    First := Edit.Chips[0];
    TStringList(Edit.Items).Sort;
    Check((Edit.Chips[1] = First) and (Edit.Chips[1].ID = 'custom-id'),
      'Metadata follows sorting');
    Edit.Clear;
    Observer.DeleteOnAdd := True;
    Edit.AddChip('Delete during callback');
    Check(Edit.Items.Count = 0, 'Reentrant removal during added callback');
    Check(Observer.SelectionChanges > 0, 'Selection notifications');
    Observer.FreeHostOnAdd := True;
    Edit.AddChip('Free editor during callback');
    Edit := nil;
  finally
    Stream.Free;
    Values.Free;
    Edit.Free;
    Panel.Free;
    Observer.Free;
  end;
end;

procedure CheckPanelScrollRange;
var
  Panel: TModernChipsPanel;
  ScrollBox: TModernScrollBox;
  LastChip: TModernChip;
  I, ScrollLimit: Integer;
begin
  Panel := TModernChipsPanel.Create(nil);
  try
    Panel.SetBounds(0, 0, 210, 130);
    for I := 1 to 16 do
      Panel.Items.Add('A longer chip ' + IntToStr(I));
    ScrollBox := TModernScrollBox(Panel.Controls[0]);
    LastChip := Panel.Chips[Panel.Items.Count - 1];
    ScrollLimit := ScrollBox.VertScrollBar.Range - ScrollBox.VertScrollBar.Page;
    Check(ScrollLimit > 0, 'Wrapped chips should overflow the viewport');
    ScrollBox.VertScrollBar.Position := MaxInt;
    Check(ScrollBox.VertScrollBar.Position = ScrollLimit, 'Vertical scroll must clamp to content');
    Check(LastChip.Top + LastChip.Height = ScrollBox.Content.Height,
      'At the scroll limit, the last row should end at the bottom of the viewport');
    ScrollBox.ScrollInView(LastChip);
    Check(ScrollBox.VertScrollBar.Position = ScrollLimit, 'A visible chip should not move the viewport');
    Panel.Items.Clear;
    Check((ScrollBox.VertScrollBar.Position = 0) and (ScrollBox.VertScrollBar.Range = 0),
      'Removing all chips should reset the vertical scroll range');
  finally
    Panel.Free;
  end;
end;

procedure CheckStreaming;
var
  Source: TStringStream;
  Stream: TMemoryStream;
  Edit: TModernChipsEdit;
begin
  Source := TStringStream.Create(
    'object Recipients: TModernChipsEdit' + LineEnding +
    '  Items.Strings = (''first'' ''second'' ''extra'')' + LineEnding +
    '  MaxChips = 2' + LineEnding +
    '  Delimiter = '';''' + LineEnding +
    '  Text = ''pending''' + LineEnding + 'end');
  Stream := TMemoryStream.Create;
  Edit := nil;
  try
    ObjectTextToBinary(Source, Stream);
    Stream.Position := 0;
    Edit := TModernChipsEdit(Stream.ReadComponent(nil));
    CheckValues(Edit, ['first', 'second']);
    Check((Edit.MaxChips = 2) and (Edit.Text = 'pending') and
      (Edit.Delimiter = ';'), 'Streamed properties');
    Edit.InvalidTokens.Add('blocked');
    Edit.AutoCompleteTokens.Add('suggested');
    Edit.AutoCompleteMinChars := 3;
    Edit.RoundedCorners := True;
    Edit.Border.Style := psDash;
    Edit.Padding.Left := 15;
    Edit.Appearance.ReadOnly.Color := clYellow;
    Edit.SelectionTextColor := clRed;
    Edit.Alignment := taRightJustify;
    Edit.Layout := tlBottom;
    Edit.TabStop := False;
    Stream.Clear;
    Stream.WriteComponent(Edit);
    FreeAndNil(Edit);
    Stream.Position := 0;
    Edit := TModernChipsEdit(Stream.ReadComponent(nil));
    CheckValues(Edit, ['first', 'second']);
    Check(Edit.Text = 'pending', 'Round trip pending text');
    Check((Edit.InvalidTokens.Count = 1) and (Edit.AutoCompleteTokens.Count = 1) and
      (Edit.AutoCompleteMinChars = 3), 'Round trip token configuration');
    Check(Edit.RoundedCorners and (Edit.Border.Style = psDash) and
      (Edit.Padding.Left = 15) and (Edit.Appearance.ReadOnly.Color = clYellow) and
      (Edit.SelectionTextColor = clRed) and (Edit.Alignment = taRightJustify) and
      (Edit.Layout = tlBottom) and not Edit.TabStop, 'Round trip edit appearance');
  finally
    Edit.Free;
    Stream.Free;
    Source.Free;
  end;
end;

begin
  try
    Application.Initialize;
    if ParamStr(1) = '--autosize-frame-only' then
    begin
      CheckAutoHeight;
      CheckAutoHeightWithFrame;
    end
    else if ParamStr(1) = '--model-only' then
    begin
      CheckAutoHeight;
      CheckAutoHeightWithFrame;
      CheckModel;
      CheckCustomization;
      CheckChipMetrics;
      CheckEnhancedChips;
      CheckPanelScrollRange;
      CheckStreaming;
    end
    else if ParamStr(1) = '--autosize-only' then
    begin
      CheckAutoHeight;
      CheckAutoHeightWithFrame;
      CheckAutoHeightWithParent;
    end
    else
    begin
      CheckAutoHeight;
      CheckAutoHeightWithFrame;
      CheckAutoHeightWithParent;
      CheckModel;
      CheckCustomization;
      CheckChipMetrics;
      CheckEnhancedChips;
      CheckPanelScrollRange;
      CheckStreaming;
    end;
    WriteLn('modernchips_test: PASS');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      DumpExceptionBackTrace(StdErr);
      Halt(1);
    end;
  end;
end.
