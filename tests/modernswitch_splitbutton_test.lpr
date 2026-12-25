program ModernSwitchSplitButtonTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Controls, Types, Menus,
  ModernSwitch, ModernSplitButton;

type
  TRecordingMenu = class(TPopupMenu)
  public
    LastX, LastY: Integer;
    PopupCalls: Integer;
    procedure PopUp(X, Y: Integer); override;
  end;

procedure TRecordingMenu.PopUp(X, Y: Integer);
begin
  LastX := X;
  LastY := Y;
  Inc(PopupCalls);
end;

procedure Check(Cond: Boolean; const Msg: string);
begin
  if not Cond then
    raise Exception.Create('Assertion failed: ' + Msg);
end;

procedure TestSwitchCaptionAndAutoSize(Form: TForm);
var
  Sw: TModernSwitch;
  Layout: TModernSwitchLayout;
begin
  Sw := TModernSwitch.Create(Form);
  try
    Sw.Parent := Form;
    Sw.SetBounds(16, 16, 56, 32);
    Sw.HandleNeeded;

    Check(Sw.ControlCount = 1, 'TModernSwitch owns internal caption label');
    Check(csNoDesignVisible in Sw.Controls[0].ControlStyle,
      'Internal caption label has csNoDesignVisible');
    Check(csNoDesignSelectable in Sw.Controls[0].ControlStyle,
      'Internal caption label has csNoDesignSelectable');
    Check((csAutoSizeKeepChildLeft in Sw.ControlStyle) and
      (csAutoSizeKeepChildTop in Sw.ControlStyle),
      'TModernSwitch preserves child label coordinates during AutoSize');
    Check(not Sw.Controls[0].Visible, 'Internal caption label hidden when ShowCaption = False');
    Check(Sw.Controls[0].Caption = '', 'Internal caption label text empty when ShowCaption = False');

    Sw.AutoSize := True;
    Sw.ShowCaption := True;
    for Layout := Low(TModernSwitchLayout) to High(TModernSwitchLayout) do
    begin
      Sw.Layout := Layout;
      Sw.Checked := not Sw.Checked;
      Sw.CaptionChecked := 'Enabled';
      Sw.CaptionUnchecked := 'Disabled';
      Sw.AdjustSize;
      Application.ProcessMessages;
      Check(Sw.Controls[0].Visible, 'Internal caption label visible when ShowCaption = True');
      Check((Sw.Controls[0].Width > 0) and (Sw.Controls[0].Height > 0),
        'Internal caption label has positive size under AutoSize');
      case Layout of
        mslRight: Check(Sw.Controls[0].Left > 0, 'mslRight places caption to the right of switch');
        mslBottom: Check(Sw.Controls[0].Top > 0, 'mslBottom places caption below switch');
      end;
    end;

    Sw.ShowCaption := False;
    Application.ProcessMessages;
    Check((not Sw.Controls[0].Visible) and (Sw.Controls[0].Caption = ''),
      'Disabling ShowCaption hides and clears internal caption label');
  finally
    Sw.Free;
  end;
end;

procedure TestSplitButtonDropDownSpacing(Form: TForm);
var
  Btn, LoadedBtn: TModernSplitButton;
  Menu: TRecordingMenu;
  Stream: TMemoryStream;
  Expected: TPoint;
begin
  Btn := TModernSplitButton.Create(Form);
  Menu := TRecordingMenu.Create(Form);
  Stream := TMemoryStream.Create;
  LoadedBtn := nil;
  try
    Btn.Parent := Form;
    Btn.SetBounds(16, 100, 144, 32);
    Btn.HandleNeeded;
    Btn.DropDownMenu := Menu;

    Check(Btn.DropDownSpacing = 2, 'Default DropDownSpacing is 2');
    Btn.DropDown;
    Expected := Btn.ClientToScreen(Point(0, Btn.ClientHeight + 2));
    Check((Menu.PopupCalls = 1) and (Menu.LastX = Expected.X) and (Menu.LastY = Expected.Y),
      'DropDown applies default spacing of 2 px at 96 DPI');

    Btn.DropDownSpacing := 8;
    Btn.DropDown;
    Expected := Btn.ClientToScreen(Point(0, Btn.ClientHeight + 8));
    Check((Menu.PopupCalls = 2) and (Menu.LastX = Expected.X) and (Menu.LastY = Expected.Y),
      'DropDown applies custom spacing of 8 px at 96 DPI');

    // HiDPI scaling at 144 DPI (1.5x -> 8 * 1.5 = 12)
    Form.PixelsPerInch := 144;
    Btn.DropDown;
    Expected := Btn.ClientToScreen(Point(0, Btn.ClientHeight + 12));
    Check((Menu.PopupCalls = 3) and (Menu.LastX = Expected.X) and (Menu.LastY = Expected.Y),
      'DropDown scales DropDownSpacing for 144 DPI');
    Form.PixelsPerInch := 96;

    // Clamping negative values
    Btn.DropDownSpacing := -4;
    Check(Btn.DropDownSpacing = 0, 'Negative DropDownSpacing clamps to 0');
    Btn.DropDown;
    Expected := Btn.ClientToScreen(Point(0, Btn.ClientHeight));
    Check((Menu.PopupCalls = 4) and (Menu.LastX = Expected.X) and (Menu.LastY = Expected.Y),
      'DropDown with spacing 0 aligns flush with bottom edge');

    // Streaming round-trip
    Btn.DropDownSpacing := 6;
    Btn.DropDownMenu := nil;
    Stream.WriteComponent(Btn);
    Stream.Position := 0;
    RegisterClass(TModernSplitButton);
    LoadedBtn := TModernSplitButton(Stream.ReadComponent(nil));
    Check(LoadedBtn.DropDownSpacing = 6, 'DropDownSpacing streams cleanly');
  finally
    LoadedBtn.Free;
    Stream.Free;
    Menu.Free;
    Btn.Free;
  end;
end;

var
  Form: TForm;
begin
  try
    Application.Initialize;
    Form := TForm.CreateNew(nil);
    try
      Form.SetBounds(100, 100, 400, 300);
      Form.Show;
      Application.ProcessMessages;

      TestSwitchCaptionAndAutoSize(Form);
      TestSplitButtonDropDownSpacing(Form);
      WriteLn('PASS: ModernSwitch and ModernSplitButton.DropDownSpacing');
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
