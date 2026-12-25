program ModernRadioGroupTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Types, Graphics, Controls, LCLType, LResources,
  ModernRadioGroup, ModernRadioButton, ModernThemeManager;

{$R ../icons/modernradiogroup_palette.res}

type
  TRadioGroupAccess = class(TModernRadioGroup)
  protected
    function AutoSizePhases: TControlAutoSizePhases; override;
  end;
  TRadioButtonAccess = class(TModernRadioButton);

  TSelectionObserver = class
    Count: Integer;
    procedure Changed(Sender: TObject);
  end;

function TRadioGroupAccess.AutoSizePhases: TControlAutoSizePhases;
begin
  // Run the LCL sizing calculation without opening a window.
  Result := inherited AutoSizePhases + [caspComputingBounds];
end;

procedure Check(Condition: Boolean; const Context: String);
begin
  if not Condition then
    raise Exception.Create(Context);
end;

function Radio(Group: TModernRadioGroup; Index: Integer): TModernRadioButton;
begin
  Result := Group.Controls[Index] as TModernRadioButton;
end;

procedure TSelectionObserver.Changed(Sender: TObject);
var
  Group: TModernRadioGroup;
  I: Integer;
begin
  Group := Sender as TModernRadioGroup;
  for I := 0 to Group.ControlCount - 1 do
    Check(Radio(Group, I).Checked = (I = Group.ItemIndex), 'Event sees synchronized selection');
  Inc(Count);
end;

procedure TestGroup;
var
  Group, Copy: TModernRadioGroup;
  Observer: TSelectionObserver;
  Theme: TModernThemeManager;
  TextStream, BinaryStream: TMemoryStream;
  DPI: Integer;
  Client: TRect;
begin
  Group := TModernRadioGroup.Create(nil);
  Observer := TSelectionObserver.Create;
  TextStream := TMemoryStream.Create;
  BinaryStream := TMemoryStream.Create;
  Theme := TModernThemeManager.Create(nil);
  try
    Group.Name := 'DeliveryOptions';
    Group.Caption := 'Delivery';
    Group.OnSelectionChanged := @Observer.Changed;
    Group.Items.BeginUpdate;
    try
      Group.Items.Add('Standard');
      Group.Items.Add('Expresso — São Paulo');
      Group.Items.Add('Pickup');
    finally
      Group.Items.EndUpdate;
    end;
    Check((Group.ControlCount = 3) and (Group.ItemIndex = -1), 'Batch populates options');
    Check(Radio(Group, 0).TabStop and not Radio(Group, 1).TabStop, 'Initial tab stop');
    Radio(Group, 1).Click;
    Radio(Group, 1).Click;
    Check((Group.ItemIndex = 1) and (Observer.Count = 1), 'Click changes selection once');
    Check(Radio(Group, 1).TabStop and not Radio(Group, 0).TabStop, 'Selected tab stop');
    Group.Enabled := False;
    Radio(Group, 0).Click;
    Check(Group.ItemIndex = 1, 'Disabled options cannot be activated');
    Group.Enabled := True;
    Group.ItemIndex := 2;
    Group.Items.Delete(2);
    Check((Group.ItemIndex = -1) and (Observer.Count = 3), 'Removed index clears selection');

    Group.Items.Add('Scheduled');
    Group.Columns := 2;
    Group.ThemeManager := Theme;
    Group.DotColor := clRed;
    Group.ShowFocusBorder := True;
    Check((Radio(Group, 2).ThemeManager = Theme) and (Radio(Group, 0).DotColor = clRed) and
      Radio(Group, 0).ShowFocusBorder, 'Shared appearance reaches each option');
    Group.ThemeManager := nil;
    Check(Radio(Group, 2).ThemeManager = nil, 'Options unlink from the theme');

    for DPI in [96, 144, 192] do
    begin
      Group.Font.PixelsPerInch := DPI;
      Group.SetBounds(0, 0, 4 * DPI, 2 * DPI);
      Client := Group.ClientRect;
      TRadioGroupAccess(Group).AlignControls(nil, Client);
      Check(Radio(Group, 0).Left = Radio(Group, 1).Left, 'Column-major order');
      Check(Radio(Group, 2).Left - Radio(Group, 0).BoundsRect.Right =
        Group.Scale96ToFont(Group.ColumnSpacing), 'Scaled column spacing');
      Check(Radio(Group, 1).Top - Radio(Group, 0).BoundsRect.Bottom =
        Group.Scale96ToFont(Group.RowSpacing), 'Scaled row spacing');
    end;

    Group.BiDiMode := bdRightToLeft;
    Client := Group.ClientRect;
    TRadioGroupAccess(Group).AlignControls(nil, Client);
    Check(Radio(Group, 0).Left > Radio(Group, 2).Left, 'RTL mirrors the columns');

    Group.ItemIndex := 1;
    Group.OnSelectionChanged := nil;
    BinaryStream.WriteComponent(Group);
    BinaryStream.Position := 0;
    LRSObjectBinaryToText(BinaryStream, TextStream);
    TextStream.Position := 0;
    BinaryStream.Clear;
    LRSObjectTextToBinary(TextStream, BinaryStream);
    BinaryStream.Position := 0;
    Copy := BinaryStream.ReadComponent(nil) as TModernRadioGroup;
    try
      Check((Copy.ControlCount = 3) and (Copy.ItemIndex = 1) and
        Radio(Copy, 1).Checked and (Copy.Items[1] = Group.Items[1]), 'Standalone streaming');
      Check((Copy.Columns = 2) and (Copy.DotColor = clRed) and
        Copy.ShowFocusBorder, 'Appearance streaming');
    finally
      Copy.Free;
    end;
  finally
    Theme.Free;
    BinaryStream.Free;
    TextStream.Free;
    Observer.Free;
    Group.Free;
  end;
end;

procedure TestCompactDesignerLayout;
var
  Group: TRadioGroupAccess;
  Button: TRadioButtonAccess;
  Labels: TStringList;
  Bitmap: TBitmap;
  Area: TRect;
  DPI, I, Y, X, PreviousBottom: Integer;
  Background: TColor;
  IndicatorPainted, CaptionPainted: Boolean;
begin
  Group := TRadioGroupAccess.Create(nil);
  Labels := TStringList.Create;
  Bitmap := TBitmap.Create;
  try
    Group.SetDesigning(True);
    Group.Caption := 'Cycle';
    Labels.Text := 'U - Unknown molt cycle' + LineEnding + 'D - Definitive molt cycle' +
      LineEnding + 'F - First molt cycle' + LineEnding + 'S - Second molt cycle' +
      LineEnding + 'T - Third molt cycle' + LineEnding + '4 - Fourth molt cycle' +
      LineEnding + '5 - Fifth molt cycle';
    Group.Items := Labels;
    Check(Group.ControlCount = 7, 'Designer list assignment creates all options');
    for DPI in [96, 144, 192] do
    begin
      Group.Font.PixelsPerInch := DPI;
      Group.Font.Height := -Group.Scale96ToFont(12);
      Group.SetBounds(0, 0, Group.Scale96ToFont(312), Group.Scale96ToFont(133));
      Area := Group.ClientRect;
      Group.AlignControls(nil, Area);
      PreviousBottom := 0;
      for I := 0 to Group.ControlCount - 1 do
      begin
        Button := TRadioButtonAccess(Radio(Group, I));
        Check(Button.Visible and (Button.Caption = Labels[I]), 'Option is visible with its caption');
        Check(Button.Height >= Group.Scale96ToFont(11), 'Compact rows retain space for content');
        Check((Button.Top >= PreviousBottom) and (Button.BoundsRect.Bottom <= Group.ClientHeight),
          'Compact rows do not overlap or leave the group');
        PreviousBottom := Button.BoundsRect.Bottom;

        Bitmap.SetSize(Button.Width, Button.Height);
        Button.Canvas.Handle := Bitmap.Canvas.Handle;
        try
          Button.Paint;
        finally
          Button.Canvas.Handle := 0;
        end;
        Background := ColorToRGB(Bitmap.Canvas.Pixels[0, 0]);
        IndicatorPainted := False;
        CaptionPainted := False;
        for Y := 0 to Bitmap.Height - 1 do
          for X := 0 to Group.Scale96ToFont(200) do
            if ColorToRGB(Bitmap.Canvas.Pixels[X, Y]) <> Background then
            begin
              if X < Group.Scale96ToFont(20) then IndicatorPainted := True;
              if X >= Group.Scale96ToFont(28) then CaptionPainted := True;
            end;
        Check(IndicatorPainted and CaptionPainted,
          Format('Compact option %d at %d DPI (%d px): indicator=%s, caption=%s',
            [I, DPI, Button.Height, BoolToStr(IndicatorPainted, True), BoolToStr(CaptionPainted, True)]));
      end;
    end;
  finally
    Bitmap.Free;
    Labels.Free;
    Group.Free;
  end;
end;

procedure TestAutoSize;
var
  Group: TRadioGroupAccess;
  Area, StableBounds, FirstRow: TRect;
  I, TallHeight: Integer;
begin
  Group := TRadioGroupAccess.Create(nil);
  try
    Group.Font.PixelsPerInch := 96;
    Group.SetBounds(0, 0, 312, 133);
    Group.Items.BeginUpdate;
    try
      for I := 1 to 7 do Group.Items.Add('Molt cycle ' + IntToStr(I));
    finally
      Group.Items.EndUpdate;
    end;

    Group.AutoSize := True;
    Group.DoAutoSize;
    Check(Group.Height >= Group.Scale96ToFont(7 * 24), 'AutoSize fits all seven rows');
    Area := Group.ClientRect;
    Group.AlignControls(nil, Area);
    StableBounds := Group.BoundsRect;
    FirstRow := Radio(Group, 0).BoundsRect;
    for I := 1 to 4 do
    begin
      Group.InvalidatePreferredSize;
      Group.DoAutoSize;
      Check((Group.BoundsRect = StableBounds) and (Radio(Group, 0).BoundsRect = FirstRow),
        'Repeated AutoSize neither resizes the group nor translates its rows');
      Area := Group.ClientRect;
      Group.AlignControls(nil, Area);
    end;

    Group.Padding := Group.Padding + 4;
    Group.DoAutoSize;
    TallHeight := Group.Height;
    Check(TallHeight = StableBounds.Height + Group.Scale96ToFont(8), 'Padding updates AutoSize');
    Group.Columns := 2;
    Group.DoAutoSize;
    Check(Group.Height < TallHeight, 'Columns update AutoSize');
    Group.Items.Add('Another molt cycle');
    Group.Items.Add('One more molt cycle');
    TallHeight := Group.Height;
    Group.DoAutoSize;
    Check(Group.Height > TallHeight, 'Adding a row updates AutoSize');
  finally
    Group.Free;
  end;
end;

procedure TestPaletteIcons;
const
  Names: array[0..2] of String = ('TMODERNRADIOGROUP', 'TMODERNRADIOGROUP_150',
    'TMODERNRADIOGROUP_200');
var
  Icon: TPortableNetworkGraphic;
  Resource: TResourceStream;
  I: Integer;
begin
  Icon := TPortableNetworkGraphic.Create;
  try
    for I := Low(Names) to High(Names) do
    begin
      Resource := TResourceStream.Create(HInstance, Names[I], RT_RCDATA);
      try
        Icon.LoadFromStream(Resource);
        Check((Icon.Width = 24 + I * 12) and (Icon.Height = Icon.Width), Names[I]);
      finally
        Resource.Free;
      end;
    end;
  finally
    Icon.Free;
  end;
end;

begin
  try
    Application.Initialize;
    TestGroup;
    TestCompactDesignerLayout;
    TestAutoSize;
    TestPaletteIcons;
    WriteLn('ModernRadioGroup tests passed');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
