program ModernControlsInputPropertiesTest;
{$mode objfpc}{$H+}
uses Interfaces, Classes, SysUtils, Forms, Controls, Graphics, StdCtrls, LCLType, Types,
 ModernCalendar, ModernEdit, ModernNumberBox, ModernDateEdit, ModernTimeEdit, ModernListBox,
 ModernEditButton, ModernMemo, ModernScrollBar, ModernThemeManager, ModernLabel, ModernDBEditButton, ModernPanel, ModernSearchBox, ImgList,
 ModernComboBox, ModernDBComboBox, TypInfo;

type
  {$IFDEF LCLCocoa}
  TTestMemo = class(TModernMemo)
  public
    procedure Render(Target: TBitmap);
  end;
  {$ENDIF}

  TTestButton = class(TModernEditButton)
  public
    procedure FocusState(Active: Boolean);
  end;

{$IFDEF LCLCocoa}
procedure TTestMemo.Render(Target: TBitmap);
begin
  Canvas.Handle := Target.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;
{$ENDIF}

procedure TTestButton.FocusState(Active: Boolean);
begin
  if Active then DoEnter else DoExit;
end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then
    raise Exception.Create(Description);
end;

type
  TLabelAccess = class(TModernLabel)
  public
    function ResolvedInk: TColor;
  end;

  {$IFDEF LCLCocoa}
  TDBEditPaintAccess = class(TModernDBEditButton)
  public
    procedure RenderFrame(Target: TBitmap);
  end;
  {$ENDIF}

function TLabelAccess.ResolvedInk: TColor;
var
  Palette: TModernTheme;
begin
  Palette := EffectiveTheme;
  if Palette <> nil then Result := ThemeTextColor(Palette)
  else Result := Font.Color;
end;

{$IFDEF LCLCocoa}
procedure TDBEditPaintAccess.RenderFrame(Target: TBitmap);
begin
  Canvas.Handle := Target.Canvas.Handle;
  try
    PaintFieldFrame;
  finally
    Canvas.Handle := 0;
  end;
end;
{$ENDIF}

procedure CheckEditorLabelThemes;
var
  Host: TModernPanel;
  Editor: TModernDBEditButton;
  Theme: TModernThemeManager;
  LightInk, LightError: TColor;
  {$IFDEF LCLCocoa}
  Bitmap: TBitmap;
  {$ENDIF}
begin
  Host := TModernPanel.Create(nil);
  try
    {$IFDEF LCLCocoa}
    Editor := TDBEditPaintAccess.Create(Host);
    {$ELSE}
    Editor := TModernDBEditButton.Create(Host);
    {$ENDIF}
    Theme := TModernThemeManager.Create(Host);
    Editor.Parent := Host;
    Editor.SetBounds(0, 0, 200, 100);
    Editor.EditLabel.Caption := 'Code';
    Editor.MessageLabel.Caption := 'Required';
    Editor.ShowLabel := True;
    Editor.ShowMessageLabel := True;
    Editor.ThemeManager := Theme;
    Theme.ActiveTheme := 'Light';
    LightInk := TLabelAccess(Editor.EditLabel).ResolvedInk;
    LightError := TLabelAccess(Editor.MessageLabel).ResolvedInk;
    Check(LightInk = Theme.CurrentTheme.TextColor, 'DB editor label uses the light palette');
    Check(LightError = Theme.CurrentTheme.ErrorColor, 'DB editor message uses the light error color');
    Theme.ActiveTheme := 'Dark';
    Theme.CurrentTheme.ErrorColor := clFuchsia;
    Check((TLabelAccess(Editor.EditLabel).ResolvedInk = Theme.CurrentTheme.TextColor) and
      (LightInk <> Theme.CurrentTheme.TextColor), 'DB editor label follows the theme switch');
    Check((TLabelAccess(Editor.MessageLabel).ResolvedInk = clFuchsia) and
      (LightError <> clFuchsia), 'DB editor message follows the active error color');
    Editor.InvalidColor := clAqua;
    Check(TLabelAccess(Editor.MessageLabel).ResolvedInk = clAqua, 'Explicit message color is preserved');
    {$IFDEF LCLCocoa}
    Bitmap := TBitmap.Create;
    try
      Host.ThemeManager := Theme;
      Theme.CurrentTheme.SurfaceColor := RGBToColor(32, 42, 52);
      Bitmap.SetSize(Editor.Width, Editor.Height);
      Bitmap.Canvas.Brush.Color := clWhite;
      Bitmap.Canvas.FillRect(Rect(0, 0, Bitmap.Width, Bitmap.Height));
      TDBEditPaintAccess(Editor).RenderFrame(Bitmap);
      Check(ColorToRGB(Bitmap.Canvas.Pixels[2, Editor.EditLabel.Top + 1]) =
        ColorToRGB(Host.EffectiveSurfaceColor), 'Cocoa paints the backdrop behind the label');
      Check(ColorToRGB(Bitmap.Canvas.Pixels[2, Editor.MessageLabel.Top + 1]) =
        ColorToRGB(Host.EffectiveSurfaceColor), 'Cocoa paints the backdrop behind the message');
      Theme.ActiveTheme := 'Light';
      TDBEditPaintAccess(Editor).RenderFrame(Bitmap);
      Check(ColorToRGB(Bitmap.Canvas.Pixels[2, Editor.EditLabel.Top + 1]) =
        ColorToRGB(Host.EffectiveSurfaceColor), 'Cocoa repaints the label backdrop after a theme switch');
      Check(ColorToRGB(Bitmap.Canvas.Pixels[2, Editor.MessageLabel.Top + 1]) =
        ColorToRGB(Host.EffectiveSurfaceColor), 'Cocoa repaints the message backdrop after a theme switch');
    finally
      Bitmap.Free;
    end;
    {$ENDIF}
  finally
    Host.Free;
  end;
end;

procedure CheckSearchAndEmbeddedButtons;
var
  Search: TModernSearchBox;
  Action, Reloaded: TModernEditButton;
  Images, Replacement: TImageList;
  Stream: TMemoryStream;
  ClearButton: TControl;
  I: Integer;
begin
  Search := TModernSearchBox.Create(nil);
  Action := TModernEditButton.Create(nil);
  Images := TImageList.Create(nil);
  Replacement := TImageList.Create(nil);
  Stream := TMemoryStream.Create;
  Reloaded := TModernEditButton.Create(nil);
  try
    Action.Flat := True;
    Action.ButtonEnabled := False;
    Action.ButtonCaption := 'Find';
    Action.ButtonImageIndex := 2;
    Action.Images := Images;
    Check(Action.Button.Flat and not Action.Button.Enabled and
      (Action.Button.Caption = 'Find') and (Action.Button.ImageIndex = 2) and
      (Action.Button.Images = Images), 'Embedded button aliases and late image-list binding');
    Action.Button.Images := Replacement;
    Action.Images := nil;
    Check(Action.Button.Images = nil, 'Clearing editor images clears a separately assigned button list');
    Action.Images := Replacement;
    Check(Action.Button.Images = Replacement, 'Changing editor images relinks the button');
    FreeAndNil(Replacement);
    Check((Action.Images = nil) and (Action.Button.Images = nil), 'Removing a shared list clears both references');
    Action.ButtonHint := 'Find the next result';
    Check((Action.Button.Hint = Action.ButtonHint) and Action.Button.ShowHint,
      'ButtonHint configures the embedded tooltip');
    Stream.WriteComponent(Action);
    Stream.Position := 0;
    Stream.ReadComponent(Reloaded);
    Check((Reloaded.ButtonHint = Action.ButtonHint) and Reloaded.Button.ShowHint,
      'ButtonHint survives streaming through the button');
    ClearButton := nil;
    for I := 0 to Search.ControlCount - 1 do
      if Search.Controls[I].ClassName = 'TSearchClearButton' then ClearButton := Search.Controls[I];
    Check((ClearButton <> nil) and Search.ShowButton and Search.ShowClearButton and
      ClearButton.Visible, 'Search starts with both buttons available');
    Search.ClearOnlyWhenNotEmpty := True;
    Check(not ClearButton.Visible, 'Clear button hides for empty text');
    Search.Text := 'Filter';
    Check(ClearButton.Visible, 'Clear button reappears on text change');
    Search.ShowButton := False;
    Check(not Search.Button.Visible and ClearButton.Visible, 'Action and clear visibility are independent');
    Search.ShowClearButton := False;
    Check(not ClearButton.Visible, 'Clear button can be explicitly hidden');
  finally
    Reloaded.Free;
    Stream.Free;
    Replacement.Free;
    Images.Free;
    Action.Free;
    Search.Free;
  end;
  Check((GetPropInfo(TModernComboBox, 'OnDrawItem') <> nil) and
    (GetPropInfo(TModernDBComboBox, 'OnGetItems') <> nil) and
    (GetPropInfo(TModernDBComboBox, 'OnMeasureItem') <> nil), 'Combo events are published');
end;

var
  Editor, Reloaded: TModernEdit;
  DateEdit: TModernDateEdit;
  TimeEdit: TModernTimeEdit;
  Number: TModernNumberBox;
  List: TModernListBox;
  Action: TTestButton;
  Data: TMemoryStream;
  Owner: TComponent;
  {$IFDEF LCLCocoa}
  Memo: TTestMemo;
  Bitmap: TBitmap;
  I: Integer;
  Horizontal, Vertical: TModernScrollBar;
  FormerTrack: TRect;
  HorizontalMode: TScrollStyle;
  Theme: TModernThemeManager;
  {$ENDIF}
  DT: TDateTime;
  Key: TUTF8Char;
  Value: string;
begin
  Application.Initialize;
  CheckEditorLabelThemes;
  CheckSearchAndEmbeddedButtons;
  RegisterClass(TModernEdit);
  Owner := TComponent.Create(nil);
  Data := TMemoryStream.Create;
  try
    Editor := TModernEdit.Create(Owner);
    Editor.DefaultContextMenu := False;
    Editor.SetBounds(0, 0, 200, 100);
    Editor.Text := 'secret';
    Editor.EchoMode := emPassword;
    Check(Editor.AccessibleValue = '', 'concealed accessibility value');
    Editor.EchoMode := emNone;
    Check(Editor.AccessibleValue = '', 'hidden accessibility value');
    Editor.EchoMode := emNormal;
    Check(Editor.AccessibleValue = 'secret', 'normal accessibility value');
    Editor.EditLabel.Caption := 'Input';
    Editor.MessageLabel.Caption := 'Digits only';
    Editor.ShowLabel := True;
    Editor.ShowMessageLabel := True;
    Editor.InvalidColor := clMaroon;
    Editor.LabelSpacing := 7;
    Editor.ImageWidth := 24;
    Check(Editor.MessageLabel.Font.Color = clMaroon, 'message color');
    Check(Editor.MessageLabel.Top > Editor.EditLabel.Top, 'label placement');
    Editor.NumbersOnly := True;
    Editor.SelectAll;
    Editor.SelText := '12x';
    Check((Editor.Text = 'secret') and (Editor.SelLength = 6), 'rejected digits preserve selection');
    Editor.SelText := '123';
    Check(Editor.Text = '123', 'accepted digits');
    Data.WriteComponent(Editor);
    Data.Position := 0;
    Reloaded := TModernEdit.Create(nil);
    try
      Data.ReadComponent(Reloaded);
      Check(Reloaded.ShowLabel and Reloaded.ShowMessageLabel and
        (Reloaded.EditLabel.Caption = 'Input') and (Reloaded.MessageLabel.Caption = 'Digits only') and
        (Reloaded.LabelSpacing = 7) and (Reloaded.MessageLabel.Font.Color = clMaroon) and
        (Reloaded.ControlCount = 2) and (Reloaded.ImageWidth = 24), 'editor streaming');
    finally
      Reloaded.Free;
    end;

    Number := TModernNumberBox.Create(Owner);
    Number.DirectInput := False;
    Number.Value := 15;
    Number.SelectAll;
    Key := '9';
    Number.IntfUTF8KeyPress(Key, 1, False);
    Check(Number.Value = 15, 'number typing blocked');
    Number.DirectInput := True;
    Key := '9';
    Number.IntfUTF8KeyPress(Key, 1, False);
    Check(Number.Value = 9, 'number typing restored');

    DateEdit := TModernDateEdit.Create(Owner);
    DateEdit.DisplayFormat := 'yyyy-mm-dd';
    DateEdit.DisabledDates.Add('2026-11-30');
    DateEdit.DisabledWeekDays := [mcwdTuesday];
    DateEdit.Text := '2026-11-30';
    Check(not DateEdit.TryValidate(Value), 'disabled date');
    DateEdit.Text := '2026-12-01';
    Check(not DateEdit.TryValidate(Value), 'disabled weekday');
    DateEdit.Date := EncodeDate(2026, 12, 2);
    Check(DateEdit.TryValidate(Value), 'permitted date');
    DateEdit.Clear;
    DateEdit.DisabledWeekDays := [];
    DateEdit.DisabledDates.Clear;
    DateEdit.DefaultToday := True;
    Check((DateEdit.TryGetDate(DT) = mdsValid) and (DT = SysUtils.Date), 'default today');

    TimeEdit := TModernTimeEdit.Create(Owner);
    TimeEdit.Time := EncodeTime(18, 35, 0, 0);
    TimeEdit.TimeSeparator := '.';
    TimeEdit.TimeAMString := 'morning';
    TimeEdit.TimePMString := 'evening';
    TimeEdit.TimeFormat := 'hh:nn ampm';
    Check(TimeEdit.Text = '06.35 evening', 'formatted PM value: ' + TimeEdit.Text);
    Check((TimeEdit.TryGetTime(DT) = mtsValid) and
      (Abs(DT - EncodeTime(18, 35, 0, 0)) < 1e-9), 'parse custom PM');
    TimeEdit.Text := '';
    TimeEdit.DefaultNow := True;
    Check(TimeEdit.TryGetTime(DT) = mtsValid, 'default now');

    List := TModernListBox.Create(Owner);
    List.ShowFocus := False;
    Check(not (lboDrawFocusRect in List.Options), 'focus option alias');
    Action := TTestButton.Create(Owner);
    Action.ButtonOnlyWhenFocused := True;
    Check(not Action.Button.Visible and (Action.Button.Width = 0), 'hidden action');
    Action.FocusState(True);
    Check(Action.Button.Visible and (Action.Button.Width > 0), 'focused action');
    Action.FocusState(False);
    Check(not Action.Button.Visible and (Action.Button.Width = 0), 'action after blur');
    Action.Button.Visible := False;
    Action.FocusState(True);
    Check(not Action.Button.Visible, 'explicitly hidden action stays hidden');

    {$IFDEF LCLCocoa}
    Memo := TTestMemo.Create(Owner);
    Theme := TModernThemeManager.Create(Owner);
    Bitmap := TBitmap.Create;
    try
      Memo.SetBounds(0, 0, 180, 80);
      Bitmap.SetSize(Memo.Width, Memo.Height);
      for I := 0 to Memo.ControlCount - 1 do
        if Memo.Controls[I] is TModernScrollBar then
          if TModernScrollBar(Memo.Controls[I]).Kind = sbHorizontal then
            Horizontal := TModernScrollBar(Memo.Controls[I])
          else
            Vertical := TModernScrollBar(Memo.Controls[I]);
      Check((Horizontal <> nil) and (Vertical <> nil), 'both scrollbar axes');
      Memo.ThemeManager := Theme;
      Check((Horizontal.ThemeManager = Theme) and (Vertical.ThemeManager = Theme),
        'memo theme is shared with both scrollbars');
      Memo.ScrollBars := ssAutoBoth;
      Memo.WordWrap := False;
      Memo.Text := StringOfChar('x', 100) + LineEnding + StringOfChar(#10, 20);
      Memo.Render(Bitmap);
      Check(Horizontal.Visible and Vertical.Visible, 'automatic overflow on both axes');
      Check(Horizontal.Top + Horizontal.Height <= Memo.Height, 'horizontal scrollbar fits');
      Horizontal.Position := 10;
      Memo.WordWrap := True;
      Memo.Render(Bitmap);
      Check(not Horizontal.Visible and Vertical.Visible, 'wrapped memo hides horizontal scrollbar');
      Memo.ScrollBars := ssNone;
      Memo.Render(Bitmap);
      Check(not Horizontal.Visible and not Vertical.Visible, 'hidden scrollbar policy');
      Memo.WordWrap := False;
      for HorizontalMode in [ssHorizontal, ssAutoHorizontal] do
      begin
        Memo.ScrollBars := HorizontalMode;
        Memo.Render(Bitmap);
        Check(Horizontal.Visible, 'horizontal mode displays the bar');
        FormerTrack := Horizontal.BoundsRect;
        Bitmap.Canvas.Brush.Color := clBlack;
        Bitmap.Canvas.FillRect(FormerTrack);
        Memo.ScrollBars := ssNone;
        Check(not Horizontal.Visible, 'changing mode hides the child before the next paint');
        Memo.Render(Bitmap);
        Check(ColorToRGB(Bitmap.Canvas.Pixels[FormerTrack.Left + 1, FormerTrack.Top + 1]) =
          ColorToRGB(Theme.CurrentTheme.SurfaceColor), 'memo repaints the former track');
      end;
    finally
      Bitmap.Free;
    end;
    {$ENDIF}
  finally
    Data.Free;
    Owner.Free;
  end;
  WriteLn('ModernControls input properties test passed.');
end.
