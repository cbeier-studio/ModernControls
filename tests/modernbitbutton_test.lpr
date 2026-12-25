program ModernBitButtonTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Classes, SysUtils, Types, TypInfo, Buttons, Controls, Forms,
  Graphics, Menus, LCLType, LMessages, LResources,
  ModernBadge, ModernButton, ModernBitButton, ModernThemeManager;

{$R ../icons/modernbitbutton_palette.res}

type
  TTestBitButton = class(TModernBitButton)
  public
    SimulatedFocus: Boolean;
    SimulatedScale: Double;
    constructor Create(AOwner: TComponent); override;
    function EffectiveCanvasScale: Double; override;
    function IsFocusedForPaint: Boolean; override;
    procedure SimulateMouseDown(X, Y: Integer);
    procedure SimulateMouseMove(X, Y: Integer);
    procedure SimulateMouseUp(X, Y: Integer);
    procedure SimulateMouseLeave;
    procedure SimulateKeyDown(var Key: Word; Shift: TShiftState);
    procedure SimulateKeyUp(var Key: Word; Shift: TShiftState);
    procedure SimulateEnter;
    procedure SimulateExit;
    function SimulateDialogChar(CharCode: Word): Boolean;
    procedure PaintToBitmap(ABitmap: TBitmap; ABackground: TColor);
  end;

  TRecordingMenu = class(TPopupMenu)
  public
    PopupCalls: Integer;
    LastX, LastY: Integer;
    procedure PopUp(X, Y: Integer); override;
  end;

  TEventTracker = class
  public
    ClickCount: Integer;
    EnterCount: Integer;
    ExitCount: Integer;
    LastFormModalResultInClick: TModalResult;
    OverrideModalResult: Boolean;
    OverrideModalResultValue: TModalResult;
    FreeButtonOnClick: Boolean;
    TargetButton: TModernBitButton;
    procedure HandleClick(Sender: TObject);
    procedure HandleEnter(Sender: TObject);
    procedure HandleExit(Sender: TObject);
  end;

procedure Check(Condition: Boolean; const Msg: string);
begin
  if not Condition then
    raise Exception.Create('Assertion failed: ' + Msg);
end;

constructor TTestBitButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  SimulatedScale := 1.0;
end;

function TTestBitButton.EffectiveCanvasScale: Double;
begin
  if SimulatedScale > 0 then
    Result := SimulatedScale
  else
    Result := inherited EffectiveCanvasScale;
end;

function TTestBitButton.IsFocusedForPaint: Boolean;
begin
  Result := SimulatedFocus or inherited IsFocusedForPaint;
end;

procedure TTestBitButton.SimulateMouseDown(X, Y: Integer);
begin
  MouseDown(mbLeft, [ssLeft], X, Y);
end;

procedure TTestBitButton.SimulateMouseMove(X, Y: Integer);
begin
  MouseMove([], X, Y);
end;

procedure TTestBitButton.SimulateMouseUp(X, Y: Integer);
begin
  MouseUp(mbLeft, [], X, Y);
end;

procedure TTestBitButton.SimulateMouseLeave;
begin
  MouseLeave;
end;

procedure TTestBitButton.SimulateKeyDown(var Key: Word; Shift: TShiftState);
begin
  KeyDown(Key, Shift);
end;

procedure TTestBitButton.SimulateKeyUp(var Key: Word; Shift: TShiftState);
begin
  KeyUp(Key, Shift);
end;

procedure TTestBitButton.SimulateEnter;
begin
  SimulatedFocus := True;
  DoEnter;
end;

procedure TTestBitButton.SimulateExit;
begin
  SimulatedFocus := False;
  DoExit;
end;

function TTestBitButton.SimulateDialogChar(CharCode: Word): Boolean;
var
  Msg: TLMKey;
begin
  FillChar(Msg, SizeOf(Msg), 0);
  Msg.CharCode := CharCode;
  Result := DialogChar(Msg);
end;

procedure TTestBitButton.PaintToBitmap(ABitmap: TBitmap; ABackground: TColor);
begin
  ABitmap.SetSize(Width, Height);
  ABitmap.Canvas.Brush.Style := bsSolid;
  ABitmap.Canvas.Brush.Color := ABackground;
  ABitmap.Canvas.FillRect(0, 0, Width, Height);
  PaintTo(ABitmap.Canvas, 0, 0);
end;

procedure TRecordingMenu.PopUp(X, Y: Integer);
begin
  Inc(PopupCalls);
  LastX := X;
  LastY := Y;
end;

procedure TEventTracker.HandleClick(Sender: TObject);
var
  Form: TCustomForm;
begin
  Inc(ClickCount);
  Form := GetParentForm(Sender as TControl);
  if Form <> nil then
  begin
    LastFormModalResultInClick := Form.ModalResult;
    if OverrideModalResult then
      Form.ModalResult := OverrideModalResultValue;
  end;
  if FreeButtonOnClick and (TargetButton <> nil) then
    FreeAndNil(TargetButton);
end;

procedure TEventTracker.HandleEnter(Sender: TObject);
begin
  Inc(EnterCount);
end;

procedure TEventTracker.HandleExit(Sender: TObject);
begin
  Inc(ExitCount);
end;

procedure TestPaletteIcons;
const
  Names: array[0..2] of string = (
    'TMODERNBITBUTTON', 'TMODERNBITBUTTON_150', 'TMODERNBITBUTTON_200');
  Sizes: array[0..2] of Integer = (24, 36, 48);
var
  I: Integer;
  Stream: TResourceStream;
  Png: TPortableNetworkGraphic;
begin
  for I := Low(Names) to High(Names) do
  begin
    Stream := TResourceStream.Create(HInstance, Names[I], RT_RCDATA);
    Png := TPortableNetworkGraphic.Create;
    try
      Png.LoadFromStream(Stream);
      Check((Png.Width = Sizes[I]) and (Png.Height = Sizes[I]),
        Names[I] + ' dimensions mismatch');
    finally
      Png.Free;
      Stream.Free;
    end;
  end;
end;

procedure TestDefaultsAndRTTI;
var
  Btn: TModernBitButton;
begin
  Btn := TModernBitButton.Create(nil);
  try
    Check(Btn is TCustomControl, 'TModernBitButton inherits from TCustomControl');
    Check(Btn.TabStop, 'TabStop defaults to True');
    Check(not Btn.Default, 'Default defaults to False');
    Check(not Btn.Cancel, 'Cancel defaults to False');
    Check(Btn.ModalResult = mrNone, 'ModalResult defaults to mrNone');
    Check(Btn.RoundedCorners, 'RoundedCorners defaults to True');
    Check(Btn.CornerRadius = 4, 'CornerRadius defaults to 4');
    Check(Btn.ShowFocus, 'ShowFocus defaults to True');
    Check(Btn.FocusColor = clDefault, 'FocusColor defaults to clDefault');
    Check(Btn.ShowCaption, 'ShowCaption defaults to True');
    Check(Btn.ShowImage, 'ShowImage defaults to True');
    Check(not Btn.ShowBadge, 'ShowBadge defaults to False');
    Check(Btn.ShowDropDownArrow, 'ShowDropDownArrow defaults to True');
    Check(Btn.Tone = mbtNeutral, 'Tone defaults to mbtNeutral');
    Check(not Btn.Primary, 'Primary defaults to False');
    Check(not Btn.Flat, 'Flat defaults to False');
    Check(Btn.Width = 75, 'Default width is 75');
    Check(Btn.Height = 30, 'Default height is 30');

    Check(GetPropInfo(TModernBitButton, 'TabStop') <> nil, 'TabStop is published');
    Check(GetPropInfo(TModernBitButton, 'TabOrder') <> nil, 'TabOrder is published');
    Check(GetPropInfo(TModernBitButton, 'Default') <> nil, 'Default is published');
    Check(GetPropInfo(TModernBitButton, 'Cancel') <> nil, 'Cancel is published');
    Check(GetPropInfo(TModernBitButton, 'ModalResult') <> nil, 'ModalResult is published');
    Check(GetPropInfo(TModernBitButton, 'BorderSpacing') <> nil, 'BorderSpacing is published');
    Check(GetPropInfo(TModernBitButton, 'Constraints') <> nil, 'Constraints is published');
    Check(GetPropInfo(TModernBitButton, 'ThemeManager') <> nil, 'ThemeManager is published');
  finally
    Btn.Free;
  end;
end;

procedure TestFocusDefaultCancelModalResult(Form: TForm);
var
  Form2: TForm;
  Btn1, Btn2, BtnCancel: TTestBitButton;
  Tracker1, Tracker2, TrackerCancel: TEventTracker;
begin
  Btn1 := TTestBitButton.Create(Form);
  Btn2 := TTestBitButton.Create(Form);
  BtnCancel := TTestBitButton.Create(Form);
  Tracker1 := TEventTracker.Create;
  Tracker2 := TEventTracker.Create;
  TrackerCancel := TEventTracker.Create;
  Form2 := TForm.CreateNew(nil);
  try
    Btn1.Parent := Form;
    Btn1.SetBounds(16, 16, 100, 32);
    Btn1.Caption := '&OK';
    Btn1.TabOrder := 0;
    Btn1.ModalResult := mrOK;
    Btn1.OnClick := @Tracker1.HandleClick;
    Btn1.OnEnter := @Tracker1.HandleEnter;
    Btn1.OnExit := @Tracker1.HandleExit;

    Btn2.Parent := Form;
    Btn2.SetBounds(124, 16, 100, 32);
    Btn2.Caption := '&Save';
    Btn2.TabOrder := 1;
    Btn2.ModalResult := mrYes;
    Btn2.OnClick := @Tracker2.HandleClick;

    BtnCancel.Parent := Form;
    BtnCancel.SetBounds(232, 16, 100, 32);
    BtnCancel.Caption := '&Cancel';
    BtnCancel.TabOrder := 2;
    BtnCancel.Cancel := True;
    BtnCancel.ModalResult := mrCancel;
    BtnCancel.OnClick := @TrackerCancel.HandleClick;

    Btn1.HandleNeeded;
    Btn2.HandleNeeded;
    BtnCancel.HandleNeeded;

    Check(Btn1.CanFocus, 'Visible enabled button can focus');
    Check((Btn1.TabOrder = 0) and (Btn2.TabOrder = 1) and (BtnCancel.TabOrder = 2),
      'TabOrder assigns cleanly');

    // Default role coordination
    Btn1.Default := True;
    Check(Form.DefaultControl = Btn1, 'Form.DefaultControl points to Btn1');
    Check(Btn1.Default and Btn1.Active, 'Btn1 is Default and Active');

    Btn2.Default := True;
    Check(Form.DefaultControl = Btn2, 'Form.DefaultControl switches to Btn2');
    Check(not Btn1.Default, 'Setting Btn2.Default clears Btn1.Default');
    Check(Btn2.Default and Btn2.Active, 'Btn2 is Default and Active');

    // Focusing Btn1 makes Btn1 the ActiveDefaultControl
    Form.ActiveControl := Btn1;
    Btn1.SimulateEnter;
    Check(Tracker1.EnterCount >= 1, 'OnEnter fires');
    Check(Form.ActiveDefaultControl = Btn1, 'Form.ActiveDefaultControl becomes Btn1 on focus');
    Check(Btn1.Active, 'Focused Btn1 becomes Active');

    // ExecuteDefaultAction triggers focused active button
    Form.ModalResult := mrNone;
    Btn1.ExecuteDefaultAction;
    Check(Tracker1.ClickCount = 1, 'ExecuteDefaultAction clicks active Btn1');
    Check(Tracker1.LastFormModalResultInClick = mrOK,
      'Form.ModalResult is set before OnClick');
    Check(Form.ModalResult = mrOK, 'Form.ModalResult updated to mrOK');

    // Override ModalResult inside OnClick
    Form.ModalResult := mrNone;
    Tracker1.OverrideModalResult := True;
    Tracker1.OverrideModalResultValue := mrNone;
    Btn1.Click;
    Check(Tracker1.LastFormModalResultInClick = mrOK, 'ModalResult set before OnClick');
    Check(Form.ModalResult = mrNone, 'OnClick can override Form.ModalResult');
    Tracker1.OverrideModalResult := False;

    // Exiting Btn1 restores Default button (Btn2) as Active
    Btn1.SimulateExit;
    Check(Tracker1.ExitCount >= 1, 'OnExit fires');
    Check(Form.ActiveDefaultControl = nil, 'Form.ActiveDefaultControl cleared on exit');
    Check(Btn2.Active and not Btn1.Active, 'Default Btn2 resumes Active');

    // ExecuteDefaultAction on Btn2 sets mrYes
    Form.ModalResult := mrNone;
    Btn2.ExecuteDefaultAction;
    Check(Tracker2.ClickCount = 1, 'ExecuteDefaultAction clicks Default Btn2');
    Check(Form.ModalResult = mrYes, 'Default Btn2 sets Form.ModalResult = mrYes');

    // Cancel button role and ExecuteCancelAction
    Check(Form.CancelControl = BtnCancel, 'Form.CancelControl points to BtnCancel');
    Form.ModalResult := mrNone;
    BtnCancel.ExecuteCancelAction;
    Check(TrackerCancel.ClickCount = 1, 'ExecuteCancelAction clicks Cancel button');
    Check(Form.ModalResult = mrCancel, 'Cancel button sets Form.ModalResult = mrCancel');

    // ModalResult = mrNone leaves Form.ModalResult untouched
    Form.ModalResult := mrRetry;
    Btn1.ModalResult := mrNone;
    Btn1.Click;
    Check(Form.ModalResult = mrRetry, 'ModalResult=mrNone preserves Form.ModalResult');

    // Reparenting Default button transfers role cleanly
    Btn2.Parent := Form2;
    Check(Form.DefaultControl = nil, 'Reparenting clears old Form.DefaultControl');
    Check(Form2.DefaultControl = Btn2, 'Reparenting attaches DefaultControl to new form');

    // Destroying Default button clears Form2.DefaultControl
    FreeAndNil(Btn2);
    Check(Form2.DefaultControl = nil, 'Destroying Default button clears Form.DefaultControl');
  finally
    Form2.Free;
    TrackerCancel.Free;
    Tracker2.Free;
    Tracker1.Free;
    BtnCancel.Free;
    Btn2.Free;
    Btn1.Free;
  end;
end;

procedure TestMouseKeyboardAndGroup(Form: TForm);
var
  Btn, Grp1, Grp2: TTestBitButton;
  Tracker: TEventTracker;
  Menu: TRecordingMenu;
  Key: Word;
begin
  Btn := TTestBitButton.Create(Form);
  Grp1 := TTestBitButton.Create(Form);
  Grp2 := TTestBitButton.Create(Form);
  Tracker := TEventTracker.Create;
  Menu := TRecordingMenu.Create(Form);
  try
    Btn.Parent := Form;
    Btn.SetBounds(16, 64, 120, 32);
    Btn.Caption := '&Commit';
    Btn.OnClick := @Tracker.HandleClick;
    Btn.HandleNeeded;

    // Click inside triggers once
    Btn.SimulateMouseDown(10, 10);
    Btn.SimulateMouseUp(10, 10);
    Check(Tracker.ClickCount = 1, 'Mouse click inside fires OnClick');

    // Drag outside before MouseUp does NOT click
    Btn.SimulateMouseDown(10, 10);
    Btn.SimulateMouseMove(200, 200);
    Btn.SimulateMouseUp(200, 200);
    Check(Tracker.ClickCount = 1, 'MouseUp outside does not fire OnClick');

    // Space key down + up fires once
    Btn.SimulateEnter;
    Key := VK_SPACE;
    Btn.SimulateKeyDown(Key, []);
    Check(Key = 0, 'Space KeyDown consumes key');
    Check(Tracker.ClickCount = 1, 'Space does not click on KeyDown');
    Key := VK_SPACE;
    Btn.SimulateKeyUp(Key, []);
    Check(Key = 0, 'Space KeyUp consumes key');
    Check(Tracker.ClickCount = 2, 'Space KeyUp fires OnClick');

    // Exit while Space held cancels click
    Key := VK_SPACE;
    Btn.SimulateKeyDown(Key, []);
    Btn.SimulateExit;
    Key := VK_SPACE;
    Btn.SimulateKeyUp(Key, []);
    Check(Tracker.ClickCount = 2, 'Losing focus cancels Space click');

    // Return key clicks immediately
    Btn.SimulateEnter;
    Key := VK_RETURN;
    Btn.SimulateKeyDown(Key, []);
    Check(Key = 0, 'Enter KeyDown consumes key');
    Check(Tracker.ClickCount = 3, 'Enter fires OnClick');

    // Accelerator mnemonic (&Commit -> 'C')
    Check(Btn.SimulateDialogChar(Ord('C')), 'DialogChar matches accelerator');
    Check(Tracker.ClickCount = 4, 'DialogChar fires OnClick');
    Btn.ShowAccelChar := False;
    Check(not Btn.SimulateDialogChar(Ord('C')), 'ShowAccelChar=False disables DialogChar');
    Btn.ShowAccelChar := True;

    // Disabled button ignores mouse, keyboard, and accelerator
    Btn.Enabled := False;
    Btn.SimulateMouseDown(10, 10);
    Btn.SimulateMouseUp(10, 10);
    Key := VK_RETURN;
    Btn.SimulateKeyDown(Key, []);
    Check(not Btn.SimulateDialogChar(Ord('C')), 'Disabled button ignores DialogChar');
    Check(Tracker.ClickCount = 4, 'Disabled button does not click');
    Btn.Enabled := True;

    // DropDownMenu on Click and F4
    Btn.DropDownMenu := Menu;
    Btn.Click;
    Check(Menu.PopupCalls = 1, 'Click opens DropDownMenu');
    Key := VK_F4;
    Btn.SimulateKeyDown(Key, []);
    Check((Key = 0) and (Menu.PopupCalls = 2), 'F4 opens DropDownMenu');

    // GroupIndex / Down / AllowAllUp
    Grp1.Parent := Form;
    Grp1.SetBounds(16, 110, 80, 30);
    Grp1.GroupIndex := 7;
    Grp1.Caption := 'One';
    Grp2.Parent := Form;
    Grp2.SetBounds(104, 110, 80, 30);
    Grp2.GroupIndex := 7;
    Grp2.Caption := 'Two';

    Grp1.Click;
    Check(Grp1.Down and not Grp2.Down, 'Group click selects Grp1');
    Grp1.Click;
    Check(Grp1.Down, 'AllowAllUp=False keeps Grp1 down');
    Grp2.Click;
    Check(Grp2.Down and not Grp1.Down, 'Group click switches selection to Grp2');
    Grp2.AllowAllUp := True;
    Grp2.Click;
    Check(not Grp1.Down and not Grp2.Down, 'AllowAllUp=True allows unpressing');

    // Freeing button inside OnClick with DropDownMenu assigned is safe
    Tracker.FreeButtonOnClick := True;
    Tracker.TargetButton := Btn;
    Btn.Click;
    Check(Tracker.TargetButton = nil, 'Freeing button inside OnClick succeeds safely');
    Btn := nil;
  finally
    Menu.Free;
    Tracker.Free;
    Grp2.Free;
    Grp1.Free;
    Btn.Free;
  end;
end;

procedure TestStreamingRoundTrip;
var
  Source, Loaded: TModernBitButton;
  ParentForm, LoadedForm: TForm;
  Sib1, Sib2, Sib3, ChildBtn: TModernBitButton;
  BinStream, TextStream, ReloadBin: TMemoryStream;
  LfmText: string;
begin
  RegisterClass(TModernBitButton);
  Source := TModernBitButton.Create(nil);
  Loaded := TModernBitButton.Create(nil);
  BinStream := TMemoryStream.Create;
  TextStream := TMemoryStream.Create;
  ReloadBin := TMemoryStream.Create;
  try
    // Default instance should omit default values
    Source.Name := 'BitBtnDefault';
    BinStream.WriteComponent(Source);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
    Check(Pos('TabStop =', LfmText) = 0, 'Default TabStop=True omitted');
    Check(Pos('Default =', LfmText) = 0, 'Default Default=False omitted');
    Check(Pos('Cancel =', LfmText) = 0, 'Default Cancel=False omitted');
    Check(Pos('ModalResult =', LfmText) = 0, 'Default ModalResult=mrNone omitted');
    Check(Pos('RoundedCorners =', LfmText) = 0, 'Default RoundedCorners=True omitted');
    Check(Pos('ShowFocus =', LfmText) = 0, 'Default ShowFocus=True omitted');

    // Non-default properties round-trip cleanly
    BinStream.Clear;
    TextStream.Clear;
    Source.Name := 'BitBtnCustom';
    Source.Caption := '&Confirm';
    Source.TabStop := False;
    Source.Default := True;
    Source.Cancel := True;
    Source.ModalResult := mrOK;
    Source.ShowFocus := False;
    Source.FocusColor := clFuchsia;
    Source.Tone := mbtSuccess;
    Source.Primary := True;
    Source.Flat := True;
    Source.CornerRadius := 8;
    Source.ShowBadge := True;
    Source.BadgeCaption := '9+';
    Source.BadgePosition := mbbpTopRight;
    Source.BadgeTone := mbtError;
    Source.BadgeVariant := mbvSolid;
    Source.ShowImage := False;
    Source.ShowDropDownArrow := False;

    BinStream.WriteComponent(Source);
    BinStream.Position := 0;
    ObjectBinaryToText(BinStream, TextStream);
    SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
    Check(Pos('TabStop = False', LfmText) > 0, 'LFM serializes TabStop=False');
    Check(Pos('Default = True', LfmText) > 0, 'LFM serializes Default=True');
    Check(Pos('ModalResult = 1', LfmText) > 0, 'LFM serializes ModalResult=mrOK');

    TextStream.Position := 0;
    ObjectTextToBinary(TextStream, ReloadBin);
    ReloadBin.Position := 0;
    ReloadBin.ReadComponent(Loaded);

    Check(Loaded.Caption = '&Confirm', 'Caption round-trips');
    Check(not Loaded.TabStop, 'TabStop round-trips');
    Check(Loaded.Default, 'Default round-trips');
    Check(Loaded.Cancel, 'Cancel round-trips');
    Check(Loaded.ModalResult = mrOK, 'ModalResult round-trips');
    Check(not Loaded.ShowFocus, 'ShowFocus round-trips');
    Check(Loaded.FocusColor = clFuchsia, 'FocusColor round-trips');
    Check(Loaded.Tone = mbtSuccess, 'Tone round-trips');
    Check(Loaded.Primary, 'Primary round-trips');
    Check(Loaded.Flat, 'Flat round-trips');
    Check(Loaded.CornerRadius = 8, 'CornerRadius round-trips');
    Check(Loaded.ShowBadge and (Loaded.BadgeCaption = '9+'), 'Badge round-trips');
    Check(Loaded.BadgePosition = mbbpTopRight, 'BadgePosition round-trips');
    Check(not Loaded.ShowImage, 'ShowImage round-trips');
    Check(not Loaded.ShowDropDownArrow, 'ShowDropDownArrow round-trips');

    // TabOrder streaming inside a parent form
    ParentForm := TForm.CreateNew(nil);
    LoadedForm := TForm.CreateNew(nil);
    try
      Sib1 := TModernBitButton.Create(ParentForm);
      Sib1.Name := 'Sib1';
      Sib1.Parent := ParentForm;
      Sib2 := TModernBitButton.Create(ParentForm);
      Sib2.Name := 'Sib2';
      Sib2.Parent := ParentForm;
      Sib3 := TModernBitButton.Create(ParentForm);
      Sib3.Name := 'Sib3';
      Sib3.Parent := ParentForm;
      Sib3.TabOrder := 1;
      Sib3.Default := True;
      Sib3.ModalResult := mrOK;

      BinStream.Clear;
      TextStream.Clear;
      ReloadBin.Clear;
      BinStream.WriteComponent(ParentForm);
      BinStream.Position := 0;
      ObjectBinaryToText(BinStream, TextStream);
      SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
      Check(Pos('TabOrder = 1', LfmText) > 0, 'LFM serializes TabOrder=1 inside parent form');

      TextStream.Position := 0;
      ObjectTextToBinary(TextStream, ReloadBin);
      ReloadBin.Position := 0;
      ReloadBin.ReadComponent(LoadedForm);
      ChildBtn := LoadedForm.FindComponent('Sib3') as TModernBitButton;
      Check(ChildBtn <> nil, 'Reloaded form contains Sib3');
      Check(ChildBtn.TabOrder = 1, 'Reloaded Sib3 preserves TabOrder=1');
      Check(ChildBtn.Default and (LoadedForm.DefaultControl = ChildBtn),
        'Reloaded Sib3 restores DefaultControl on LoadedForm');
      Check(ChildBtn.ModalResult = mrOK, 'Reloaded Sib3 preserves ModalResult=mrOK');
    finally
      LoadedForm.Free;
      ParentForm.Free;
    end;
  finally
    ReloadBin.Free;
    TextStream.Free;
    BinStream.Free;
    Loaded.Free;
    Source.Free;
  end;
end;

function BitmapsDiffer(A, B: TBitmap): Boolean;
var
  X, Y: Integer;
begin
  if (A.Width <> B.Width) or (A.Height <> B.Height) then
    Exit(True);
  for Y := 0 to A.Height - 1 do
    for X := 0 to A.Width - 1 do
      if A.Canvas.Pixels[X, Y] <> B.Canvas.Pixels[X, Y] then
        Exit(True);
  Result := False;
end;

procedure TestPaintingThemesAndHiDPI(Form: TForm);
var
  Manager: TModernThemeManager;
  Btn: TTestBitButton;
  Menu: TRecordingMenu;
  BmpNormal, BmpFocused, BmpDefault, BmpDark, BmpHiDPI: TBitmap;
  DPIs: array[0..2] of Integer = (96, 144, 192);
  I, PrefW, PrefH: Integer;
begin
  Manager := TModernThemeManager.Create(Form);
  Btn := TTestBitButton.Create(Form);
  Menu := TRecordingMenu.Create(Form);
  BmpNormal := TBitmap.Create;
  BmpFocused := TBitmap.Create;
  BmpDefault := TBitmap.Create;
  BmpDark := TBitmap.Create;
  BmpHiDPI := TBitmap.Create;
  try
    Btn.Parent := Form;
    Btn.SetBounds(16, 160, 128, 34);
    Btn.Caption := '&Save changes';
    Btn.ThemeManager := Manager;
    Btn.HandleNeeded;

    // Light normal vs focused vs default must visually differ
    Manager.ActiveTheme := 'Light';
    Btn.PaintToBitmap(BmpNormal, Manager.CurrentTheme.SurfaceColor);

    Btn.SimulatedFocus := True;
    Btn.PaintToBitmap(BmpFocused, Manager.CurrentTheme.SurfaceColor);
    Check(BitmapsDiffer(BmpNormal, BmpFocused), 'Focus ring visibly changes painted button');
    Btn.SimulatedFocus := False;

    Btn.Default := True;
    Btn.PaintToBitmap(BmpDefault, Manager.CurrentTheme.SurfaceColor);
    Check(BitmapsDiffer(BmpNormal, BmpDefault), 'Default state visibly changes painted button');
    Btn.Default := False;

    // Dark theme visibly differs from Light theme
    Manager.ActiveTheme := 'Dark';
    Btn.PaintToBitmap(BmpDark, Manager.CurrentTheme.SurfaceColor);
    Check(BitmapsDiffer(BmpNormal, BmpDark), 'Dark theme visibly changes painted button');

    // Primary, Badge, DropDownArrow, and AutoSize across simulated DPIs & 2x scale
    Btn.Tone := mbtPrimary;
    Btn.Primary := True;
    Btn.ShowBadge := True;
    Btn.BadgeCaption := '3';
    Btn.BadgeTone := mbtAccent;
    Btn.BadgeVariant := mbvSolid;
    Btn.DropDownMenu := Menu;
    Btn.SimulatedFocus := True;

    for I := Low(DPIs) to High(DPIs) do
    begin
      Form.PixelsPerInch := DPIs[I];
      Btn.SimulatedScale := 2.0;
      Btn.GetPreferredSize(PrefW, PrefH);
      Check((PrefW > 40) and (PrefH >= 26), 'Preferred size positive at DPI ' + IntToStr(DPIs[I]));
      Btn.PaintToBitmap(BmpHiDPI, Manager.CurrentTheme.SurfaceColor);
    end;
    Form.PixelsPerInch := 96;
  finally
    BmpHiDPI.Free;
    BmpDark.Free;
    BmpDefault.Free;
    BmpFocused.Free;
    BmpNormal.Free;
    Menu.Free;
    Btn.Free;
    Manager.Free;
  end;
end;

var
  Form: TForm;
begin
  try
    Application.Initialize;
    TestPaletteIcons;
    TestDefaultsAndRTTI;
    TestStreamingRoundTrip;

    Form := TForm.CreateNew(nil);
    try
      Form.SetBounds(100, 100, 480, 320);
      Form.Show;
      Application.ProcessMessages;

      TestFocusDefaultCancelModalResult(Form);
      TestMouseKeyboardAndGroup(Form);
      TestPaintingThemesAndHiDPI(Form);
      WriteLn('PASS: TModernBitButton test suite (icons, defaults, focus, TabOrder/TabStop, Default/Cancel, ModalResult, mouse/keyboard/group/dropdown, streaming, Light/Dark & HiDPI painting)');
    finally
      Form.Free;
    end;
  except
    on E: Exception do
    begin
      WriteLn(StdErr, 'FAIL ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
