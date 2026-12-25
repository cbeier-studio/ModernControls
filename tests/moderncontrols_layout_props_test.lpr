program ModernControlsLayoutPropsTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Classes, SysUtils, TypInfo, Controls, Forms, ExtCtrls, LResources, LCLType, Buttons, StdCtrls, Graphics, Types, Dialogs,
  ModernEdit, ModernCalendar, ModernButton, ModernBitButton, ModernSplitButton, ModernEditButton,
  ModernSearchBox, ModernComboBox, ModernColorBox, ModernColorButton, ModernColorGrid, ModernListBox,
  ModernCheckList, ModernMaskEdit, ModernNumberBox, ModernDateEdit, ModernScrollBox,
  ModernTimeEdit, ModernMemo, ModernCheckBox, ModernRadioButton, ModernBadge,
  ModernSwitch, ModernRating, ModernTabs, ModernHyperlink, ModernProgressBar,
  ModernProgressRing, ModernSegmentedGauge, ModernCalendarHeatmap, ModernHeatmapBar,
  ModernSlider, ModernScrollBar,
  ModernChips, ModernPanel, ModernCard, ModernStatBox, ModernAlert, ModernAvatar,
  ModernBreadcrumb, ModernDivider, ModernNavDrawer, ModernTimeline, ModernStepper,
  ModernButtonGroup, ModernLabel, ModernStatusBar, ModernTDINotebook,
  ModernThemeManager, ModernGroupBox, ModernExpandPanel;

procedure Check(Condition: Boolean; const Failure: string);
begin
  if not Condition then
    raise Exception.Create(Failure);
end;

procedure CheckPublishedLayoutProps(AClass: TControlClass);
begin
  Check(GetPropInfo(AClass, 'BorderSpacing') <> nil,
    AClass.ClassName + ' must publish BorderSpacing');
  Check(GetPropInfo(AClass, 'Constraints') <> nil,
    AClass.ClassName + ' must publish Constraints');
end;

procedure CheckStreamingRoundTrip(AClass: TControlClass);
var
  Source, Loaded: TControl;
  BinStream, TextStream, ReloadBinStream: TMemoryStream;
  LfmText: string;
begin
  RegisterClass(AClass);
  Source := AClass.Create(nil);
  Loaded := AClass.Create(nil);
  BinStream := TMemoryStream.Create;
  TextStream := TMemoryStream.Create;
  ReloadBinStream := TMemoryStream.Create;
  try
    Source.Name := 'TestControl';
    Source.BorderSpacing.Left := 5;
    Source.BorderSpacing.Top := 7;
    Source.BorderSpacing.Right := 9;
    Source.BorderSpacing.Bottom := 11;
    Source.BorderSpacing.Around := 3;
    Source.Constraints.MinWidth := 40;
    Source.Constraints.MinHeight := 24;
    Source.Constraints.MaxWidth := 320;
    Source.Constraints.MaxHeight := 180;

    BinStream.WriteComponent(Source);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
    Check(Pos('BorderSpacing.Left = 5', LfmText) > 0,
      AClass.ClassName + ' LFM must serialize BorderSpacing.Left');
    Check(Pos('BorderSpacing.Around = 3', LfmText) > 0,
      AClass.ClassName + ' LFM must serialize BorderSpacing.Around');
    Check(Pos('Constraints.MinWidth = 40', LfmText) > 0,
      AClass.ClassName + ' LFM must serialize Constraints.MinWidth');
    Check(Pos('Constraints.MaxHeight = 180', LfmText) > 0,
      AClass.ClassName + ' LFM must serialize Constraints.MaxHeight');

    TextStream.Position := 0;
    ObjectTextToBinary(TextStream, ReloadBinStream);
    ReloadBinStream.Position := 0;
    ReloadBinStream.ReadComponent(Loaded);

    Check(Loaded.BorderSpacing.Left = 5, AClass.ClassName + ' BorderSpacing.Left mismatch');
    Check(Loaded.BorderSpacing.Top = 7, AClass.ClassName + ' BorderSpacing.Top mismatch');
    Check(Loaded.BorderSpacing.Right = 9, AClass.ClassName + ' BorderSpacing.Right mismatch');
    Check(Loaded.BorderSpacing.Bottom = 11, AClass.ClassName + ' BorderSpacing.Bottom mismatch');
    Check(Loaded.BorderSpacing.Around = 3, AClass.ClassName + ' BorderSpacing.Around mismatch');
    Check(Loaded.Constraints.MinWidth = 40, AClass.ClassName + ' Constraints.MinWidth mismatch');
    Check(Loaded.Constraints.MinHeight = 24, AClass.ClassName + ' Constraints.MinHeight mismatch');
    Check(Loaded.Constraints.MaxWidth = 320, AClass.ClassName + ' Constraints.MaxWidth mismatch');
    Check(Loaded.Constraints.MaxHeight = 180, AClass.ClassName + ' Constraints.MaxHeight mismatch');
  finally
    ReloadBinStream.Free;
    TextStream.Free;
    BinStream.Free;
    Loaded.Free;
    Source.Free;
  end;
end;

procedure CheckConstraintsClamping(AClass: TControlClass);
var
  Control: TControl;
begin
  Control := AClass.Create(nil);
  try
    Control.AutoSize := False;
    Control.Constraints.MinWidth := 60;
    Control.Constraints.MinHeight := 30;
    Control.Constraints.MaxWidth := 180;
    Control.Constraints.MaxHeight := 90;

    Control.SetBounds(0, 0, 20, 10);
    Check(Control.Width = 60,
      AClass.ClassName + ' Width must respect Constraints.MinWidth (got ' + IntToStr(Control.Width) + ')');
    Check(Control.Height = 30,
      AClass.ClassName + ' Height must respect Constraints.MinHeight (got ' + IntToStr(Control.Height) + ')');

    Control.SetBounds(0, 0, 300, 200);
    Check(Control.Width = 180,
      AClass.ClassName + ' Width must respect Constraints.MaxWidth (got ' + IntToStr(Control.Width) + ')');
    Check(Control.Height = 90,
      AClass.ClassName + ' Height must respect Constraints.MaxHeight (got ' + IntToStr(Control.Height) + ')');
  finally
    Control.Free;
  end;
end;

procedure CheckNavDrawerConstraints;
var
  Drawer: TModernNavDrawer;
begin
  Drawer := TModernNavDrawer.Create(nil);
  try
    Drawer.Constraints.MinWidth := 80;
    Drawer.Constraints.MaxWidth := 200;
    Drawer.Collapsed := True;
    Check(Drawer.Width = 80,
      'TModernNavDrawer collapsed width must respect Constraints.MinWidth (got ' + IntToStr(Drawer.Width) + ')');
    Drawer.Collapsed := False;
    Check(Drawer.Width = 200,
      'TModernNavDrawer expanded width must respect Constraints.MaxWidth (got ' + IntToStr(Drawer.Width) + ')');
  finally
    Drawer.Free;
  end;
end;

type
  TTestSlider = class(TModernSlider)
  public
    procedure ApplyAutoSize;
    procedure Press(X, Y: Integer);
    {$IFDEF LCLCocoa}
    procedure Render(Target: TBitmap);
    {$ENDIF}
  end;

procedure TTestSlider.ApplyAutoSize;
begin
  DoAutoSize;
end;

procedure TTestSlider.Press(X, Y: Integer);
begin
  MouseDown(mbLeft, [], X, Y);
  MouseUp(mbLeft, [], X, Y);
end;

{$IFDEF LCLCocoa}
procedure TTestSlider.Render(Target: TBitmap);
begin
  Canvas.Handle := Target.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure CheckSliderGlyphSymmetry;
var
  Slider: TTestSlider;
  Bitmap: TBitmap;
  X, Y, Ink: Integer;
  HasAntialiasing: Boolean;
begin
  Slider := TTestSlider.Create(nil);
  Bitmap := TBitmap.Create;
  try
    Slider.SetBounds(0, 0, 150, 32);
    Slider.Color := clWhite;
    Slider.Font.Color := clBlack;
    Slider.ShowButtons := True;
    Bitmap.SetSize(150, 32);
    Slider.Render(Bitmap);
    HasAntialiasing := False;
    for Y := 0 to 9 do
      for X := 0 to 9 do
      begin
        Ink := Red(ColorToRGB(Bitmap.Canvas.Pixels[133 + X, 11 + Y]));
        Check(Abs(Ink - Red(ColorToRGB(Bitmap.Canvas.Pixels[133 + Y, 11 + X]))) <= 2,
          'Plus arms are symmetric across the diagonal');
        if (Ink > 0) and (Ink < 255) then HasAntialiasing := True;
      end;
    Check(HasAntialiasing, 'Plus has antialiased edges');
  finally
    Bitmap.Free;
    Slider.Free;
  end;
end;
{$ENDIF}

procedure CheckSliderStepButtons;
var
  Slider: TTestSlider;
begin
  Slider := TTestSlider.Create(nil);
  try
    Check(not Slider.ShowButtons, 'Slider hides step buttons by default');
    Slider.ShowButtons := True;
    Slider.SetBounds(0, 0, 150, 32);
    Slider.Step := 7;
    Slider.Value := 50;
    Slider.Press(2, 16);
    Check(Slider.Value = 43, 'Decrease button subtracts exactly one step');
    Slider.Press(148, 16);
    Check(Slider.Value = 50, 'Increase button adds exactly one step');
    Slider.Value := 99;
    Slider.Press(148, 16);
    Check(Slider.Value = 100, 'Increase button clamps at the maximum');
    Slider.Orientation := msloVertical;
    Slider.SetBounds(0, 0, 32, 150);
    Slider.Press(16, 148);
    Check(Slider.Value = 93, 'Vertical decrease is below the track');
    Slider.RangeMode := True;
    Slider.SetRange(30, 70);
    Slider.Press(16, 148);
    Check((Slider.Value = Slider.Min) and (Slider.EndValue = 70),
      'Range mode uses the former button area as part of the track');
    Slider.RangeMode := False;
    Slider.Value := 50;
    Slider.Press(16, 148);
    Check(Slider.Value = 43, 'Step buttons return when range mode is disabled');
  finally
    Slider.Free;
  end;
end;

procedure CheckStatusSliderButtons;
var
  Status, Loaded: TModernStatusBar;
  Panel: TModernStatusPanel;
  Stream: TMemoryStream;
  I: Integer;
  Found: Boolean;
begin
  Status := TModernStatusBar.Create(nil);
  Loaded := TModernStatusBar.Create(nil);
  Stream := TMemoryStream.Create;
  try
    Status.SetBounds(0, 0, 280, 32);
    Panel := Status.Panels.Add;
    Panel.Kind := mspkSlider;
    Panel.Spring := True;
    Panel.Text := 'Volume';
    Panel.ContentWidth := 80;
    Panel.ShowSliderButtons := True;
    Found := False;
    for I := 0 to Status.ControlCount - 1 do
      if Status.Controls[I] is TModernSlider then
      begin
        Found := TModernSlider(Status.Controls[I]).ShowButtons;
        Check((Status.Controls[I].Left = 0) and
          (Status.Controls[I].Width = Status.ClientWidth),
          'Slider fills the available panel width');
      end;
    Check(Found, 'Status panel forwards the setting to its slider');
    Stream.WriteComponent(Status);
    Stream.Position := 0;
    Stream.ReadComponent(Loaded);
    Check(Loaded.Panels[0].ShowSliderButtons, 'Status slider button setting streams');
  finally
    Stream.Free;
    Loaded.Free;
    Status.Free;
  end;
end;

procedure CheckSliderAutoSizeConstraints;
var
  Slider: TTestSlider;
  PrefW, PrefH: Integer;
begin
  Slider := TTestSlider.Create(nil);
  try
    Slider.Constraints.MinHeight := 48;
    Slider.AutoSize := True;
    Slider.GetPreferredSize(PrefW, PrefH);
    Check(PrefH = 48,
      'TModernSlider GetPreferredSize must respect Constraints.MinHeight (got ' + IntToStr(PrefH) + ')');
    Slider.ApplyAutoSize;
    Check(Slider.Height = 48,
      'TModernSlider AutoSize height must respect Constraints.MinHeight (got Height=' +
      IntToStr(Slider.Height) + ')');
  finally
    Slider.Free;
  end;
end;

type
  TInteractionCombo = class(TModernComboBox)
  public
    procedure TypeText(const Value: TUTF8Char);
    procedure PressDown;
  end;

  TInteractionTabs = class(TModernTabs)
  public
    procedure PressRight;
  end;

  TInteractionColorGrid = class(TModernColorGrid)
  public
    procedure ActivateToken;
    procedure Render(Target: TBitmap);
  end;

  TInteractionButtonGroup = class(TModernButtonGroup)
  public
    procedure ActivateSelection;
  end;

  TInteractionSplitButton = class(TModernSplitButton)
  public
    procedure DoubleClickPrimary;
  end;

  TInteractionObserver = class
    Count: Integer;
    TokenIndex: Integer;
    procedure Notified(Sender: TObject);
    procedure TokenClicked(Sender: TObject; Index: Integer);
  end;

procedure TInteractionCombo.TypeText(const Value: TUTF8Char);
var
  Key: TUTF8Char;
begin
  Key := Value;
  UTF8KeyPress(Key);
end;

procedure TInteractionCombo.PressDown;
var
  Key: Word;
begin
  Key := VK_DOWN;
  KeyDown(Key, []);
end;

procedure TInteractionTabs.PressRight;
var
  Key: Word;
begin
  Key := VK_RIGHT;
  KeyDown(Key, []);
end;

procedure TInteractionColorGrid.ActivateToken;
var
  Key: Word;
begin
  Key := VK_SPACE;
  KeyDown(Key, []);
end;

procedure TInteractionColorGrid.Render(Target: TBitmap);
begin
  Target.SetSize(Width, Height);
  Canvas.Handle := Target.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TInteractionButtonGroup.ActivateSelection;
var
  Key: Word;
begin
  Key := VK_SPACE;
  KeyDown(Key, []);
end;

procedure TInteractionSplitButton.DoubleClickPrimary;
begin
  MouseDown(mbLeft, [ssDouble], 6, Height div 2);
end;

procedure TInteractionObserver.Notified(Sender: TObject);
begin
  Inc(Count);
end;

procedure TInteractionObserver.TokenClicked(Sender: TObject; Index: Integer);
begin
  TokenIndex := Index;
end;

type
  TTestColorDialog = class(TColorDialog)
  public
    Calls: Integer;
    Accepted: Boolean;
    function Execute: Boolean; override;
  end;

  TColorDialogObserver = class
    AllowAddition: Boolean;
    procedure ConfigureDialog(Sender: TObject; Dialog: TColorDialog; var Allow: Boolean);
  end;

function TTestColorDialog.Execute: Boolean;
begin
  Inc(Calls);
  Result := Accepted;
end;

procedure TColorDialogObserver.ConfigureDialog(Sender: TObject; Dialog: TColorDialog; var Allow: Boolean);
begin
  Dialog.Color := clTeal;
  Allow := AllowAddition;
end;

procedure CheckColorGridAddButton;
var
  Grid, Loaded: TModernColorGrid;
  Stream: TMemoryStream;
  Dialog: TTestColorDialog;
  Observer: TColorDialogObserver;
  BaseWidth, BaseHeight, WidthWithButton, HeightWithButton: Integer;
begin
  Grid := TModernColorGrid.Create(nil);
  Loaded := TModernColorGrid.Create(nil);
  Stream := TMemoryStream.Create;
  Dialog := TTestColorDialog.Create(nil);
  Observer := TColorDialogObserver.Create;
  try
    Grid.Items.Clear;
    Grid.GetPreferredSize(BaseWidth, BaseHeight);
    Check(not Grid.AddButton.Visible, 'Add color button defaults to hidden');
    Grid.ShowAddButton := True;
    Grid.GetPreferredSize(WidthWithButton, HeightWithButton);
    Check(Grid.AddButton.Visible and (HeightWithButton > BaseHeight), 'Add button reserves a row');
    Grid.ColorDialog := Dialog;
    Grid.OnAddButtonClick := @Observer.ConfigureDialog;
    Grid.AddButton.Click;
    Check((Dialog.Calls = 0) and (Grid.Items.Count = 0), 'Add event can prevent the dialog');
    Observer.AllowAddition := True;
    Grid.AddButton.Click;
    Check((Dialog.Calls = 1) and (Grid.Items.Count = 0), 'Cancel leaves the palette unchanged');
    Dialog.Accepted := True;
    Grid.AddButton.Click;
    Check((Grid.Items.Count = 1) and (Grid.Items[0].Color = clTeal),
      'Accept adds the dialog color to the palette');
    FreeAndNil(Dialog);
    Check(Grid.ColorDialog = nil, 'Destroyed dialog is released from the grid');
    Observer.AllowAddition := False;
    Grid.AddButton.Click;
    Check(Grid.Items.Count = 1, 'The event can also configure and cancel the default dialog');
    Grid.OnAddButtonClick := nil;
    Stream.WriteComponent(Grid);
    Stream.Position := 0;
    Stream.ReadComponent(Loaded);
    Check(Loaded.ShowAddButton and Loaded.AddButton.Visible and (Loaded.ControlCount = 1),
      'Streaming persists the button option and reconstructs exactly one internal button');
  finally
    Observer.Free;
    Stream.Free;
    Loaded.Free;
    Dialog.Free;
    Grid.Free;
  end;
end;

procedure CheckSelectionAndGlyphProperties;
var
  Combo: TInteractionCombo;
  Tabs: TInteractionTabs;
  ColorGrid: TInteractionColorGrid;
  Group: TInteractionButtonGroup;
  SplitButton: TInteractionSplitButton;
  Chip: TModernChip;
  Badge: TModernBadge;
  Observer: TInteractionObserver;
  Stream: TMemoryStream;
  ReloadedGroup: TModernButtonGroup;
  UnselectedWidth, SelectedWidth, ChipHeight: Integer;
  ReloadedBadge: TModernBadge;
begin
  Combo := TInteractionCombo.Create(nil);
  Tabs := TInteractionTabs.Create(nil);
  ColorGrid := TInteractionColorGrid.Create(nil);
  Group := TInteractionButtonGroup.Create(nil);
  SplitButton := TInteractionSplitButton.Create(nil);
  Chip := TModernChip.Create(nil);
  Badge := TModernBadge.Create(nil);
  Observer := TInteractionObserver.Create;
  Stream := TMemoryStream.Create;
  ReloadedGroup := TModernButtonGroup.Create(nil);
  ReloadedBadge := TModernBadge.Create(nil);
  try
    Check(Combo.AutoComplete and Combo.ReadOnly, 'New combo completes and starts in list mode');
    Combo.ReadOnly := False;
    Check(Combo.ReadOnly, 'List style keeps the text locked');
    Combo.Style := csDropDown;
    Check(not Combo.ReadOnly, 'Dropdown style permits text editing');
    Combo.Style := csSimple;
    Check(not Combo.ReadOnly, 'Simple style permits text editing');
    Combo.Style := csDropDownList;
    Check(Combo.ReadOnly, 'Dropdown list style prevents text editing');
    Combo.Style := csOwnerDrawVariable;
    Check(Combo.ReadOnly, 'Variable owner draw list prevents text editing');
    Combo.Style := csOwnerDrawEditableVariable;
    Check(not Combo.ReadOnly, 'Variable editable owner draw permits text editing');
    Combo.Items.Add('Zulu');
    Combo.Items.Add('Alpine');
    Combo.Items.Add('Alpha');
    Combo.ItemIndex := 0;
    Combo.Sorted := True;
    Check((Combo.ItemIndex = 2) and (Combo.Text = 'Zulu'), 'Sorting preserves selection');
    Combo.ItemIndex := -1;
    Combo.Style := csOwnerDrawEditableFixed;
    Combo.AutoComplete := True;
    Combo.AutoCompleteText := [];
    Combo.TypeText('a');
    Check((Combo.Text = 'Alpine') and (Combo.SelText = 'lpine'),
      'Descending completion uses the last match and item casing');
    Combo.Text := '';
    Combo.AutoCompleteText := [cbactSearchAscending, cbactRetainPrefixCase];
    Combo.TypeText('a');
    Check(Combo.Text = 'alpha', 'Ascending completion preserves typed casing');
    Combo.Text := 'Axxx';
    Combo.SelStart := 1;
    Combo.TypeText('l');
    Check((Combo.Text = 'Alpha') and (Combo.SelText = 'pha'), 'Mid-text completion selects the suffix');
    Combo.Text := '';
    Combo.AutoCompleteText := [cbactSearchCaseSensitive];
    Combo.TypeText('a');
    Check(Combo.Text = 'a', 'Case-sensitive completion ignores other casing');
    Combo.ArrowKeysTraverseList := True;
    Combo.OnSelect := @Observer.Notified;
    Combo.PressDown;
    Check((Combo.ItemIndex = 0) and (Observer.Count = 1), 'Closed combo arrow selects and notifies');

    Tabs.Tabs.Add.Caption := 'First';
    Tabs.Tabs.Add.Caption := 'Second';
    Tabs.OnChange := @Observer.Notified;
    Tabs.Options := [mtoKeyboardTabSwitch];
    Tabs.TabIndex := 0;
    Check(Observer.Count = 1, 'Options suppress programmatic tab notification');
    Tabs.PressRight;
    Check((Tabs.TabIndex = 1) and (Observer.Count = 2), 'Keyboard tab change notifies');
    Tabs.Options := [];
    Tabs.PressRight;
    Check(Tabs.TabIndex = 1, 'Keyboard tab switching can be disabled');

    ColorGrid.Items.Add;
    Observer.TokenIndex := -1;
    ColorGrid.OnSwatchClick := @Observer.TokenClicked;
    ColorGrid.OnSelect := @Observer.Notified;
    ColorGrid.ActivateToken;
    ColorGrid.ActivateToken;
    Check((Observer.TokenIndex = 0) and (Observer.Count = 3),
      'Token activation reports the index and selects once');

    Check(Group.ShowCaption, 'Button group shows captions by default');
    Group.ShowCaption := False;
    Group.Items.Add.ImageIndex := 3;
    Group.ItemIndex := 0;
    Group.ShowCheckmark := True;
    Group.ImagesWidth := 18;
    Group.OnClick := @Observer.Notified;
    Group.ActivateSelection;
    Check(Observer.Count = 4, 'Selected segment can be activated again');
    Group.OnClick := nil;
    Stream.WriteComponent(Group);
    Stream.Position := 0;
    Stream.ReadComponent(ReloadedGroup);
    Check(not ReloadedGroup.ShowCaption and ReloadedGroup.ShowCheckmark and
      (ReloadedGroup.ImagesWidth = 18) and
      (ReloadedGroup.Items[0].ImageIndex = 3), 'Button group image options stream');

    Chip.Kind := mckFilter;
    Chip.Caption := 'Videos';
    Chip.GetPreferredSize(UnselectedWidth, ChipHeight);
    Chip.OnSelect := @Observer.Notified;
    Chip.Selected := True;
    Chip.GetPreferredSize(SelectedWidth, ChipHeight);
    Check(SelectedWidth = UnselectedWidth + Chip.Scale96ToFont(18),
      'Selected filter chip measures only the checkmark and caption');
    Chip.Selected := False;
    Check(Observer.Count = 5, 'Chip OnSelect only fires when selected');

    SplitButton.OnDblClick := @Observer.Notified;
    SplitButton.DoubleClickPrimary;
    Check(Observer.Count = 6, 'Split button reports double-clicks');

    Check(Badge.GlyphKind = mbgNone, 'Badge defaults to no glyph');
    Badge.GlyphKind := mbgArrowTrendDown;
    Stream.Size := 0;
    Stream.Position := 0;
    Stream.WriteComponent(Badge);
    Stream.Position := 0;
    Stream.ReadComponent(ReloadedBadge);
    Check(ReloadedBadge.GlyphKind = mbgArrowTrendDown, 'Badge glyph setting streams');
  finally
    ReloadedBadge.Free;
    ReloadedGroup.Free;
    Stream.Free;
    Observer.Free;
    Badge.Free;
    Chip.Free;
    SplitButton.Free;
    Group.Free;
    ColorGrid.Free;
    Tabs.Free;
    Combo.Free;
  end;
end;

{$IFDEF LCLCocoa}
procedure CheckBadgeGlyphDrawing;
const
  Dpis: array[0..2] of Integer = (96, 144, 192);
var
  Badge: TModernBadge;
  Bitmap: TBitmap;
  Glyph: TModernBadgeGlyphKind;
  Dpi, X, Y, InkPixels: Integer;
  Small, ExtraSmall: TSize;
begin
  Badge := TModernBadge.Create(nil);
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(96, 44);
    Badge.Caption := 'Wide text sample';
    Badge.Font.Size := 12;
    Badge.BadgeSize := mbsSmall;
    Small := Badge.MeasureBadge(Bitmap.Canvas);
    Check(Bitmap.Canvas.Font.Size = Badge.Font.Size - 1, 'Small badge reduces its font by one point');
    Badge.BadgeSize := mbsExtraSmall;
    ExtraSmall := Badge.MeasureBadge(Bitmap.Canvas);
    Check((ExtraSmall.cx < Small.cx) and (Bitmap.Canvas.Font.Size = Badge.Font.Size - 2),
      'Extra small badge scales its text by two points');

    Badge.Caption := '';
    Badge.Variant := mbvGhost;
    Badge.Tone := mbtCustom;
    Badge.Color := clBlack;
    Badge.BadgeSize := mbsLarge;
    for Dpi in Dpis do
    begin
      Badge.Font.PixelsPerInch := Dpi;
      for Glyph := Succ(mbgNone) to High(TModernBadgeGlyphKind) do
      begin
        Badge.GlyphKind := Glyph;
        Bitmap.Canvas.Brush.Style := bsSolid;
        Bitmap.Canvas.Brush.Color := clWhite;
        Bitmap.Canvas.FillRect(Rect(0, 0, Bitmap.Width, Bitmap.Height));
        Badge.DrawBadge(Bitmap.Canvas, Rect(0, 0, Bitmap.Width, Bitmap.Height), clWhite, 2);
        InkPixels := 0;
        for Y := 0 to Bitmap.Height - 1 do
          for X := 0 to Bitmap.Width - 1 do
            if ColorToRGB(Bitmap.Canvas.Pixels[X, Y]) <> ColorToRGB(clWhite) then
              Inc(InkPixels);
        Check(InkPixels > 0, 'Glyph is visible at each DPI, kind ' + IntToStr(Ord(Glyph)));
      end;
    end;
  finally
    Bitmap.Free;
    Badge.Free;
  end;
end;
{$ENDIF}

type
  THyperlinkPaintAccess = class(TModernHyperlink)
  public
    procedure Render(Target: TBitmap);
  end;

procedure THyperlinkPaintAccess.Render(Target: TBitmap);
begin
  Canvas.Handle := Target.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure CheckHyperlinkBackground;
var
  Host: TCustomControl;
  Link: THyperlinkPaintAccess;
  Bitmap: TBitmap;
  PreferredW, PreferredH, BaseHeight: Integer;
begin
  Host := TCustomControl.Create(nil);
  Bitmap := TBitmap.Create;
  try
    Host.Color := clGreen;
    Link := THyperlinkPaintAccess.Create(Host);
    Link.Parent := Host;
    Link.Caption := 'Website';
    Link.SetBounds(4, 8, 160, 32);
    Bitmap.SetSize(160, 32);
    {$IFDEF LCLCocoa}
    Bitmap.Canvas.Brush.Color := clGreen;
    {$ELSE}
    Bitmap.Canvas.Brush.Color := clBlue;
    {$ENDIF}
    Bitmap.Canvas.FillRect(0, 0, Bitmap.Width, Bitmap.Height);
    Link.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[155, 2]) = ColorToRGB(clGreen),
      'Hyperlink preserves the parent surface behind its caption');

    Link.Color := clYellow;
    Link.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[155, 2]) = ColorToRGB(clYellow),
      'An explicit hyperlink color paints its own background');

    Link.Font.Size := 10;
    Link.GetPreferredSize(PreferredW, PreferredH);
    Check((PreferredH > 0) and (PreferredH < Link.Scale96ToFont(32)),
      'Hyperlink preferred height follows a small caption');
    BaseHeight := PreferredH;
    Link.HoverFont.Size := 28;
    Link.GetPreferredSize(PreferredW, PreferredH);
    Check(PreferredH > BaseHeight, 'Preferred height also fits the hover font');

    Link.ParentColor := True;
    Check(Link.ParentBackground, 'Re-enabling ParentColor restores parent background painting');
  finally
    Bitmap.Free;
    Host.Free;
  end;
end;

type
  TGroupBoxAccess = class(TModernGroupBox)
  public
    function HeaderBottom: Integer;
    procedure Render(Target: TBitmap);
  end;

function TGroupBoxAccess.HeaderBottom: Integer;
begin
  Result := HeaderBounds.Bottom;
end;

procedure TGroupBoxAccess.Render(Target: TBitmap);
begin
  Target.SetSize(Width, Height);
  Canvas.Handle := Target.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure CheckContainerPresentation;
var
  Card: TModernCard;
  Stat: TModernStatBox;
  Group, ReloadedGroup: TGroupBoxAccess;
  Child: TLabel;
  Expand: TModernExpandPanel;
  Theme: TModernThemeManager;
  PictureData: TBitmap;
  Preview, TextPreview: TControl;
  I, CenterTop: Integer;
  DrawArea: TRect;
  Legacy, Saved: TStringStream;
  Binary: TMemoryStream;
  Lfm: string;
begin
  Card := TModernCard.Create(nil);
  Stat := TModernStatBox.Create(nil);
  Group := TGroupBoxAccess.Create(nil);
  ReloadedGroup := TGroupBoxAccess.Create(nil);
  Expand := TModernExpandPanel.Create(nil);
  Theme := TModernThemeManager.Create(nil);
  PictureData := TBitmap.Create;
  Legacy := TStringStream.Create(
    'object Card: TModernCard' + LineEnding +
    '  PrimaryCaption = ''Open''' + LineEnding +
    '  SecondaryCaption = ''Dismiss''' + LineEnding +
    '  DecorationPosition = mpdpTop' + LineEnding + 'end' + LineEnding);
  Saved := TStringStream.Create('');
  Binary := TMemoryStream.Create;
  try
    Check((Card.DecorationPosition = mpdpLeft) and (Stat.DecorationPosition = mpdpLeft) and
      (Group.DecorationPosition = mpdpLeft) and (Expand.DecorationPosition = mpdpLeft),
      'Panel descendants default to a left decoration');
    Group.Caption := 'Settings';
    Check(Group.HeaderBottom = Expand.Scale96ToFont(36), 'Group and ExpandPanel use the same header height');
    Child := TLabel.Create(Group);
    Child.SetBounds(16, 0, 80, 20);
    Child.Parent := Group;
    Check(Child.Top >= Group.HeaderBottom, 'A new child stays below the caption');
    Child.Top := 1;
    Check(Child.Top >= Group.HeaderBottom, 'A moved child stays below the caption');
    Group.Caption := '';
    Check(Group.HeaderBottom > 0, 'An empty caption keeps the shared header');
    Group.Color := clWhite;
    Group.HeaderColor := clBlue;
    Group.HeaderFont.Size := 32;
    Check(Group.HeaderBottom > Expand.Scale96ToFont(36), 'A larger header font grows the header');
    Check(Child.Top >= Group.HeaderBottom, 'Children stay below the enlarged header');
    Group.Render(PictureData);
    Check((ColorToRGB(PictureData.Canvas.Pixels[Group.Width div 2, 5]) = ColorToRGB(clBlue)) and
      (ColorToRGB(PictureData.Canvas.Pixels[Group.Width div 2, Group.HeaderBottom + 5]) = ColorToRGB(clWhite)),
      'Header color is confined to the header band');
    Group.HeaderFont.Color := clWhite;
    Binary.WriteComponent(Group);
    Binary.Position := 0;
    Binary.ReadComponent(ReloadedGroup);
    Check((ReloadedGroup.HeaderColor = clBlue) and
      (ReloadedGroup.HeaderFont.Size = Group.HeaderFont.Size) and
      (ReloadedGroup.HeaderFont.Color = clWhite), 'Header appearance survives streaming');
    Binary.Clear;

    Card.ThemeManager := Theme;
    Stat.ThemeManager := Theme;
    Stat.Font.Size := 12;
    Theme.CurrentTheme.TitleFont.Size := 28;
    Theme.CurrentTheme.KpiValueFont.Size := 34;
    Check(Card.TitleFont.Size = 28, 'Card title follows the theme title size');
    Check(Stat.ValueFont.Size = 34, 'Stat value follows the theme KPI size');
    Check(Stat.DescriptionFont.Size = Stat.Font.Size - 2, 'Stat description is two points smaller');

    ObjectTextToBinary(Legacy, Binary);
    Binary.Position := 0;
    Binary.ReadComponent(Card);
    Check(Card.DecorationPosition = mpdpTop, 'Explicit legacy decoration side survives loading');
    Check((Card.OKButtonCaption = 'Open') and (Card.CancelButtonCaption = 'Dismiss'),
      'Legacy action captions populate the renamed properties');
    Check(Card.OKButtonTone = mbtPrimary, 'OK starts with the primary tone');
    Card.ShowButtons := [mcbCancel];
    Check(not Card.OKButton.Parent.Visible and Card.CancelButton.Parent.Visible,
      'ShowButtons hides OK even when it has a caption');

    Card.Title := 'Title';
    Card.PreviewText := 'Preview content';
    TextPreview := nil;
    Preview := nil;
    for I := 0 to Card.ControlCount - 1 do
      if Card.Controls[I] is TImage then
        Preview := Card.Controls[I]
      else if (Card.Controls[I] is TLabel) and
        (TLabel(Card.Controls[I]).Caption = Card.PreviewText) then
        TextPreview := Card.Controls[I];
    Check((TextPreview <> nil) and TextPreview.Visible and
      (TextPreview.Left = Card.Scale96ToFont(16)), 'Text preview defaults to padded sides');
    Card.PreviewPosition := mcppTop;
    Card.PreviewSpacing := 9;
    Check((TextPreview.Left = Card.Scale96ToFont(9)) and (TextPreview.Top = Card.Scale96ToFont(9)),
      'Top text preview uses the configured side and top spacing');
    Card.PreviewPosition := mcppCenter;
    Card.PreviewMode := mcpImage;
    Check((Preview <> nil) and not Preview.Visible and
      (csNoDesignVisible in Preview.ControlStyle), 'An empty image preview is also hidden in the designer');
    PictureData.SetSize(120, 40);
    PictureData.Canvas.Brush.Color := clBlue;
    PictureData.Canvas.FillRect(0, 0, 120, 40);
    Card.PreviewPicture.Bitmap.Assign(PictureData);
    Preview := nil;
    for I := 0 to Card.ControlCount - 1 do
      if Card.Controls[I] is TImage then Preview := Card.Controls[I];
    Check((Preview <> nil) and Preview.Visible, Format('A picture produces a visible preview (%dx%d, card %dx%d)',
      [Card.PreviewPicture.Width, Card.PreviewPicture.Height, Card.ClientWidth, Card.ClientHeight]));
    Check((Preview.Left = 0) and (Preview.Width = Card.ClientWidth), 'Center preview fills the surface width');
    CenterTop := Preview.Top;
    Card.PreviewPosition := mcppTop;
    Check((Preview.Top = 0) and (Preview.Top < CenterTop) and (Preview.Width = Card.ClientWidth),
      'Top preview begins at the top and fills the surface width');
    Preview.SetBounds(0, 0, 160, 80);
    Check(Card.PreviewImageFit = mcifCover, 'Old forms retain the cover fit');
    DrawArea := TImage(Preview).DestRect;
    Check((DrawArea.Left < 0) and (DrawArea.Right > 160) and (DrawArea.Bottom = 80),
      'Cover fills the preview and clips the excess');
    Card.PreviewImageFit := mcifContain;
    DrawArea := TImage(Preview).DestRect;
    Check((DrawArea.Left = 0) and (DrawArea.Top > 0) and (DrawArea.Bottom < 80),
      'Contain centers the entire wide picture');
    Card.PreviewImageFit := mcifFitWidth;
    Check(EqualRect(DrawArea, TImage(Preview).DestRect), 'FitWidth matches the preview width');
    Card.PreviewImageFit := mcifFitHeight;
    DrawArea := TImage(Preview).DestRect;
    Check((DrawArea.Left < 0) and (DrawArea.Right > 160) and (DrawArea.Top = 0) and (DrawArea.Bottom = 80),
      'FitHeight centers and crops a wide picture');
    Card.PreviewImageFit := mcifCenter;
    DrawArea := TImage(Preview).DestRect;
    Check((DrawArea.Right - DrawArea.Left = Card.Scale96ToFont(120)) and
      (DrawArea.Bottom - DrawArea.Top = Card.Scale96ToFont(40)), 'Center uses the natural logical size');
    Card.PreviewImageFit := mcifStretch;
    Check(EqualRect(TImage(Preview).DestRect, Rect(0, 0, 160, 80)), 'Stretch fills both dimensions');
    Card.PreviewPicture.Clear;
    Check(not Preview.Visible, 'Clearing the picture hides the previous image');

    Binary.Clear;
    Binary.WriteComponent(Card);
    Binary.Position := 0;
    ObjectBinaryToText(Binary, Saved);
    Lfm := Saved.DataString;
    Check((Pos('OKButtonCaption =', Lfm) > 0) and (Pos('CancelButtonCaption =', Lfm) > 0) and
      (Pos('PrimaryCaption =', Lfm) = 0) and (Pos('SecondaryCaption =', Lfm) = 0),
      'Card writes the new captions without legacy aliases');
    Check(Pos('PreviewSpacing = 9', Lfm) > 0, 'Card streams custom preview spacing');
    Check(Pos('PreviewImageFit = mcifStretch', Lfm) > 0, 'Card streams the image fit mode');
  finally
    Binary.Free;
    Saved.Free;
    Legacy.Free;
    PictureData.Free;
    Expand.Free;
    ReloadedGroup.Free;
    Group.Free;
    Stat.Free;
    Card.Free;
    Theme.Free;
  end;
end;

type
  TColorSwatchAccess = class(TModernColorButton)
  public
    procedure RenderSwatch(Target: TBitmap);
  end;

  TKindButtonAccess = class(TModernBitButton)
  protected
    function EffectiveCanvasScale: Double; override;
  public
    SimulatedCanvasScale: Double;
    procedure Render(Target: TBitmap);
  end;

  TTimelineAccess = class(TModernTimeline)
  public
    procedure ActivateAt(Target: TBitmap; Y: Integer);
  end;

  TTimelineClickRecorder = class
    LastIndex: Integer;
    procedure Click(Sender: TObject; ItemIndex: Integer);
  end;

procedure TColorSwatchAccess.RenderSwatch(Target: TBitmap);
begin
  Target.SetSize(32, 32);
  DrawGlyph(Target.Canvas, Types.Rect(0, 0, 32, 32), Point(0, 0), bsUp, True, 0);
end;

function TKindButtonAccess.EffectiveCanvasScale: Double;
begin
  if SimulatedCanvasScale > 0 then Result := SimulatedCanvasScale
  else Result := inherited EffectiveCanvasScale;
end;

procedure TKindButtonAccess.Render(Target: TBitmap);
begin
  Target.SetSize(Width, Height);
  Canvas.Handle := Target.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TTimelineAccess.ActivateAt(Target: TBitmap; Y: Integer);
begin
  Canvas.Handle := Target.Canvas.Handle;
  try
    MouseDown(mbLeft, [ssLeft], 24, Y);
    MouseUp(mbLeft, [], 24, Y);
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TTimelineClickRecorder.Click(Sender: TObject; ItemIndex: Integer);
begin
  LastIndex := ItemIndex;
end;

procedure CheckNewPresentationOptions;
var
  Timeline: TTimelineAccess;
  Grid: TInteractionColorGrid;
  Swatch: TColorSwatchAccess;
  X, Y, RedPixels: Integer;
  Recorder: TTimelineClickRecorder;
  Group: TGroupBoxAccess;
  LabelControl: TLabel;
  Button: TKindButtonAccess;
  CopyButton: TModernBitButton;
  Bitmap: TBitmap;
  Data: TMemoryStream;
  Kind: TBitBtnKind;
  DPI, Scale, Pixel: Integer;
  GlyphPixels, BlendedPixels: Integer;
begin
  Timeline := TTimelineAccess.Create(nil);
  Grid := TInteractionColorGrid.Create(nil);
  Swatch := TColorSwatchAccess.Create(nil);
  Recorder := TTimelineClickRecorder.Create;
  Group := TGroupBoxAccess.Create(nil);
  Button := TKindButtonAccess.Create(nil);
  CopyButton := TModernBitButton.Create(nil);
  Bitmap := TBitmap.Create;
  Data := TMemoryStream.Create;
  try
    Check((Swatch.Width = 32) and (Swatch.Height = 16),
      'ColorButton starts at the swatch plus dropdown strip size');
    Swatch.RoundedCorners := False;
    Swatch.SelectedColor := clBlue;
    Swatch.SwatchBorderColor := clRed;
    Swatch.ShowSwatchBorder := True;
    Swatch.RenderSwatch(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[0, Swatch.Scale96ToFont(8)]) = ColorToRGB(clRed),
      'ColorButton paints its configured swatch outline');
    Swatch.ShowSwatchBorder := False;
    Swatch.RenderSwatch(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[0, Swatch.Scale96ToFont(8)]) = ColorToRGB(clBlue),
      'Disabling the ColorButton outline restores the swatch fill');

    Grid.SetBounds(0, 0, 100, 80);
    Grid.Items.Clear;
    Grid.Items.Add.Color := clBlue;
    Grid.SwatchBorderColor := clRed;
    Grid.ShowSwatchBorder := True;
    Grid.Render(Bitmap);
    RedPixels := 0;
    for Y := 0 to Bitmap.Height - 1 do
      for X := 0 to Bitmap.Width - 1 do
        if ColorToRGB(Bitmap.Canvas.Pixels[X, Y]) = ColorToRGB(clRed) then Inc(RedPixels);
    Check(RedPixels > 0, 'ColorGrid paints the configured swatch border');

    Group.SetBounds(0, 0, 240, 140);
    Group.Caption := 'Settings';
    Group.RoundedCorners := False;
    Group.EdgeBorders := [mpeLeft, mpeBottom];
    Group.Color := clWhite;
    Group.BorderColor := clRed;
    Group.Render(Bitmap);
    Check((ColorToRGB(Bitmap.Canvas.Pixels[0, 70]) = ColorToRGB(clRed)) and
      (ColorToRGB(Bitmap.Canvas.Pixels[239, 70]) = ColorToRGB(clWhite)),
      'Square panels paint only their configured edges');
    Group.RoundedCorners := True;
    Group.Render(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[239, 70]) = ColorToRGB(clRed),
      'Rounded panels paint their entire frame');
    LabelControl := TLabel.Create(Group);
    LabelControl.SetBounds(220, 130, 40, 20);
    LabelControl.Parent := Group;
    Check((LabelControl.Left + LabelControl.Width < Group.Width) and
      (LabelControl.Top + LabelControl.Height < Group.Height), 'GroupBox keeps children off its frame');

    for Kind := Succ(Low(TBitBtnKind)) to High(TBitBtnKind) do
    begin
      Button.Kind := Kind;
      Check((Button.Caption = GetButtonCaption(BitBtnImages[Kind])) and
        (Button.ModalResult = BitBtnModalResults[Kind]), 'Built-in button defaults match the LCL');
    end;
    Button.Kind := bkOK;
    Button.Caption := 'Continue';
    Button.ModalResult := mrNone;
    Data.WriteComponent(Button);
    Data.Position := 0;
    Data.ReadComponent(CopyButton);
    Check((CopyButton.Kind = bkOK) and (CopyButton.Caption = 'Continue') and
      (CopyButton.ModalResult = mrNone), 'Kind preserves explicit streaming overrides');
    Button.SetBounds(0, 0, 100, 40);
    Button.ShowCaption := False;
    Button.RoundedCorners := False;
    Button.ShowFocus := False;
    Button.ShowImage := True;
    Button.Color := clWhite;
    Button.Font.Color := clRed;
    for DPI in [96, 144, 192] do
      for Scale in [1, 2] do
      begin
        Button.Font.PixelsPerInch := DPI;
        Button.SimulatedCanvasScale := Scale;
        for Kind := Succ(Low(TBitBtnKind)) to High(TBitBtnKind) do
        begin
          Button.Kind := Kind;
          Button.Render(Bitmap);
          GlyphPixels := 0;
          BlendedPixels := 0;
          for Y := 5 to 34 do
            for X := 28 to 71 do
            begin
              Pixel := ColorToRGB(Bitmap.Canvas.Pixels[X, Y]);
              if Pixel = ColorToRGB(clWhite) then Continue;
              Check((Pixel and $FF = $FF) and (((Pixel shr 8) and $FF) = ((Pixel shr 16) and $FF)),
                'Kind glyph uses only the caption ink and its blends with the background');
              Inc(GlyphPixels);
              if Pixel <> ColorToRGB(clRed) then Inc(BlendedPixels);
            end;
          Check((GlyphPixels > 0) and (BlendedPixels > 0),
            'Each dialog glyph is present and antialiased at the requested scale');
        end;
      end;

    Bitmap.SetSize(320, 180);
    Timeline.Items.Add.Title := 'First';
    Timeline.Items.Add.Title := 'Second';
    Timeline.OnItemClick := @Recorder.Click;
    Recorder.LastIndex := -1;
    Timeline.Reverse := True;
    Timeline.ActivateAt(Bitmap, 13);
    Check((Timeline.ItemIndex = 1) and (Recorder.LastIndex = 1),
      'Reverse timeline clicks report the collection index');
    Timeline.Items[0].Free;
    Check(Timeline.ItemIndex = 0, 'Selection follows the same item when earlier items are deleted');
    Timeline.Items.Clear;
    Check(Timeline.ItemIndex = -1, 'Removing the selected item clears selection');
  finally
    Data.Free;
    Bitmap.Free;
    CopyButton.Free;
    Button.Free;
    Group.Free;
    Recorder.Free;
    Swatch.Free;
    Grid.Free;
    Timeline.Free;
  end;
end;

type
  TExpandPanelDesignRoot = class(TPanel)
  public
    procedure BeginDesign;
  end;

procedure TExpandPanelDesignRoot.BeginDesign;
begin
  SetDesigning(True);
end;

procedure CheckExpandPanelChildLayout;
var
  RuntimeRoot, DesignRoot, ReloadedRoot: TExpandPanelDesignRoot;
  RuntimePanel, DesignPanel, ReloadedPanel: TModernExpandPanel;
  RuntimeChild, DesignChild, ReloadedChild, Dropped: TLabel;
  Data: TMemoryStream;
  ExpectedTop, ExpectedLeft, InsetX, InsetY, AnchorPosition: Integer;
  Reference: TControl;
  ReferenceSide: TAnchorSideReference;
begin
  RegisterClasses([TModernExpandPanel, TLabel]);
  RuntimeRoot := TExpandPanelDesignRoot.Create(nil);
  DesignRoot := TExpandPanelDesignRoot.Create(nil);
  ReloadedRoot := TExpandPanelDesignRoot.Create(nil);
  Data := TMemoryStream.Create;
  try
    RuntimeRoot.Name := 'ExpandLayout';
    RuntimePanel := TModernExpandPanel.Create(RuntimeRoot);
    RuntimePanel.Name := 'Section';
    RuntimePanel.SetBounds(0, 0, 240, 140);
    RuntimePanel.Parent := RuntimeRoot;
    RuntimeChild := TLabel.Create(RuntimeRoot);
    RuntimeChild.Name := 'ChildLabel';
    RuntimeChild.SetBounds(13, 19, 70, 20);
    RuntimeChild.Parent := RuntimePanel;
    InsetX := RuntimePanel.Content.BorderSpacing.Around;
    InsetY := RuntimePanel.Scale96ToFont(36) + InsetX;
    ExpectedLeft := RuntimeChild.Left + InsetX;
    ExpectedTop := RuntimeChild.Top + InsetY;

    Data.WriteComponent(RuntimeRoot);
    Data.Position := 0;
    DesignRoot.BeginDesign;
    Data.ReadComponent(DesignRoot);
    DesignPanel := TModernExpandPanel(DesignRoot.FindComponent('Section'));
    DesignChild := TLabel(DesignRoot.FindComponent('ChildLabel'));
    Check(DesignChild.Parent = DesignPanel, 'Designer sees ExpandPanel as the actual parent');
    Check(DesignPanel.Content.Parent = nil,
      'Design-time Content must not appear among the sibling anchor targets');
    Check((DesignChild.Left = ExpectedLeft) and (DesignChild.Top = ExpectedTop),
      Format('Legacy layout keeps its visual location: expected (%d,%d), got (%d,%d)',
        [ExpectedLeft, ExpectedTop, DesignChild.Left, DesignChild.Top]));

    Dropped := TLabel.Create(DesignRoot);
    Dropped.Name := 'DroppedLabel';
    Dropped.SetBounds(23, ExpectedTop + 17, 50, 20);
    Dropped.Parent := DesignPanel;
    Check((Dropped.Left = 23) and (Dropped.Top = ExpectedTop + 17),
      'Designer placement uses the clicked coordinates');
    Dropped.Top := 1;
    Check(Dropped.Top = InsetY, 'A child moved onto the header returns to the content area');
    Dropped.Top := ExpectedTop + 17;
    DesignChild.BorderSpacing.Top := 19;
    DesignChild.AnchorSide[akTop].Control := DesignPanel;
    DesignChild.AnchorSide[akTop].Side := asrTop;
    DesignChild.AnchorSide[akLeft].Control := DesignPanel;
    DesignChild.BorderSpacing.Left := 13;
    Check(DesignChild.AnchorSide[akTop].CheckSidePosition(DesignPanel,
      asrTop, Reference, ReferenceSide, AnchorPosition) and
      (Reference = DesignPanel) and (AnchorPosition = ExpectedTop),
      'The Lazarus Anchor Editor resolves the parent top to the expanded area');

    Data.Clear;
    Data.WriteComponent(DesignRoot);
    Data.Position := 0;
    Data.ReadComponent(ReloadedRoot);
    ReloadedPanel := TModernExpandPanel(ReloadedRoot.FindComponent('Section'));
    ReloadedChild := TLabel(ReloadedRoot.FindComponent('ChildLabel'));
    Check(ReloadedChild.Parent = ReloadedPanel.Content, 'Runtime keeps the internal content host');
    Check((ReloadedChild.AnchorSide[akTop].Control = ReloadedPanel.Content) and
      (ReloadedChild.AnchorSide[akLeft].Control = ReloadedPanel.Content),
      'Designer parent anchors resolve to the runtime content edges');
    Dropped := TLabel(ReloadedRoot.FindComponent('DroppedLabel'));
    Check((Dropped.Left + InsetX = 23) and
      (Dropped.Top + InsetY = ExpectedTop + 17),
      'Panel-relative form coordinates convert to runtime content coordinates');
    FreeAndNil(DesignRoot);
    DesignRoot := TExpandPanelDesignRoot.Create(nil);
    DesignRoot.BeginDesign;
    Data.Clear;
    Data.WriteComponent(ReloadedRoot);
    Data.Position := 0;
    Data.ReadComponent(DesignRoot);
    DesignPanel := TModernExpandPanel(DesignRoot.FindComponent('Section'));
    DesignChild := TLabel(DesignRoot.FindComponent('ChildLabel'));
    Check((DesignPanel.Content.Parent = nil) and
      (DesignChild.AnchorSide[akTop].Control = DesignPanel),
      'A runtime-saved Content anchor resolves to ExpandPanel in the designer');
  finally
    ReloadedRoot.Free;
    DesignRoot.Free;
    RuntimeRoot.Free;
    Data.Free;
  end;
end;

const
  AllVisualControls: array[0..45] of TControlClass = (
    TModernButton, TModernBitButton, TModernSplitButton, TModernButtonGroup,
    TModernLabel, TModernHyperlink, TModernBadge, TModernChip,
    TModernEdit, TModernEditButton, TModernSearchBox, TModernMaskEdit, TModernNumberBox,
    TModernCalendar, TModernDateEdit, TModernTimeEdit, TModernMemo, TModernChipsEdit,
    TModernCheckBox, TModernRadioButton, TModernSwitch, TModernRating,
    TModernComboBox, TModernColorBox, TModernColorGrid, TModernListBox, TModernCheckList,
    TModernChipsPanel,
    TModernProgressBar, TModernProgressRing, TModernSegmentedGauge,
    TModernCalendarHeatmap, TModernHeatmapBar,
    TModernSlider, TModernScrollBar, TModernBreadcrumb, TModernDivider, TModernTimeline,
    TModernStepper, TModernStatusBar,
    TModernScrollBox, TModernTabs, TModernPanel, TModernCard, TModernStatBox,
    TModernAlert
  );

  ExtraVisualControls: array[0..2] of TControlClass = (
    TModernTDINotebook, TModernNavDrawer, TModernAvatar
  );

  UpdatedControls: array[0..10] of TControlClass = (
    TModernAvatar,
    TModernChipsEdit,
    TModernChipsPanel,
    TModernProgressRing,
    TModernBadge,
    TModernCheckBox,
    TModernRadioButton,
    TModernSlider,
    TModernNavDrawer,
    TModernChip,
    TModernHyperlink
  );

var
  I: Integer;
begin
  for I := Low(AllVisualControls) to High(AllVisualControls) do
    CheckPublishedLayoutProps(AllVisualControls[I]);
  for I := Low(ExtraVisualControls) to High(ExtraVisualControls) do
    CheckPublishedLayoutProps(ExtraVisualControls[I]);

  for I := Low(UpdatedControls) to High(UpdatedControls) do
  begin
    CheckStreamingRoundTrip(UpdatedControls[I]);
    CheckConstraintsClamping(UpdatedControls[I]);
  end;

  CheckHyperlinkBackground;
  CheckContainerPresentation;
  CheckNewPresentationOptions;
  CheckExpandPanelChildLayout;
  CheckNavDrawerConstraints;
  CheckSliderAutoSizeConstraints;
  CheckSliderStepButtons;
  {$IFDEF LCLCocoa}
  CheckSliderGlyphSymmetry;
  {$ENDIF}
  CheckStatusSliderButtons;
  CheckSelectionAndGlyphProperties;
  CheckColorGridAddButton;
  {$IFDEF LCLCocoa}
  CheckBadgeGlyphDrawing;
  {$ENDIF}

  WriteLn('ModernControls layout properties test passed (49 visual controls verified, 11 updated controls round-tripped & clamped).');
end.
