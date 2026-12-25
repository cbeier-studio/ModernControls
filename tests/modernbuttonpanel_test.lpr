program ModernButtonPanelTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Classes, Controls, Forms, Graphics, ImgList, SysUtils, Types,
  ModernButtonPanel;

type
  TButtonPanelAccess = class(TModernButtonPanel)
  public
    Clicked: TObject;
    procedure CaptureClick(Sender: TObject);
    procedure LayoutWithoutHandle;
  end;

procedure TButtonPanelAccess.CaptureClick(Sender: TObject);
begin
  Clicked := Sender;
end;

procedure TButtonPanelAccess.LayoutWithoutHandle;
var
  LayoutRect: TRect;
  PreferredWidth, PreferredHeight: Integer;
begin
  GetPreferredSize(PreferredWidth, PreferredHeight);
  Height := PreferredHeight;
  LayoutRect := ClientRect;
  AlignControls(nil, LayoutRect);
end;

procedure Check(Condition: Boolean; const Failure: string);
begin
  if not Condition then
  begin
    WriteLn(StdErr, Failure);
    Halt(1);
  end;
end;

procedure TestPanel;
var
  Host: TCustomControl;
  Panel, Restored: TModernButtonPanel;
  Images: TImageList;
  Glyph: TBitmap;
  Stream: TMemoryStream;
  InitialHeight, InitialHelpLeft, PreviousLeft, PPI: Integer;
begin
  Application.Initialize;
  RegisterClass(TButtonPanelAccess);
  Host := TCustomControl.Create(nil);
  Stream := TMemoryStream.Create;
  try
    Host.SetBounds(0, 0, 800, 240);
    Panel := TButtonPanelAccess.Create(Host);
    Panel.Parent := Host;
    Check(Panel.OKButton.Visible and Panel.CancelButton.Visible, 'Default visibility');
    Check(Panel.OKButton.Default and Panel.CancelButton.Cancel, 'Dialog roles');
    Panel.ShowButtons := [mpbHelp, mpbPrevious, mpbNext, mpbClose, mpbCancel, mpbOK];
    Panel.ButtonOrder := mbpoCloseOKCancel;
    Panel.Width := 800;
    TButtonPanelAccess(Panel).LayoutWithoutHandle;
    Check(Panel.HelpButton.Left < Panel.PreviousButton.Left, 'Help on the left');
    Check(Panel.PreviousButton.Left < Panel.NextButton.Left, 'Previous before Next');
    Check(Panel.NextButton.Left < Panel.CloseButton.Left, 'Next before Close');
    Check(Panel.CloseButton.Left < Panel.OKButton.Left, 'Close before OK');
    Check(Panel.OKButton.BoundsRect.Right < Panel.CancelButton.Left, 'OK before Cancel');
    Check(Panel.CancelButton.BoundsRect.Right < Panel.ClientWidth, 'Right inset');
    Check(Panel.HelpButton.TabOrder < Panel.PreviousButton.TabOrder, 'Help first in tab order');
    Check(Panel.OKButton.TabOrder < Panel.CancelButton.TabOrder, 'Tab order follows display');
    PreviousLeft := Panel.PreviousButton.Left;
    Panel.Width := Panel.Width + 100;
    TButtonPanelAccess(Panel).LayoutWithoutHandle;
    Check(Panel.PreviousButton.Left = PreviousLeft + 100, 'Right group follows resize');
    Check(Panel.Height >= Panel.OKButton.Height, 'Automatic height');
    InitialHeight := Panel.Height;
    Panel.Border.Width := 4;
    TButtonPanelAccess(Panel).LayoutWithoutHandle;
    Check(Panel.Height > InitialHeight, 'Border width affects automatic height');
    Panel.BorderPosition := mbpbNone;
    TButtonPanelAccess(Panel).LayoutWithoutHandle;
    Check(Panel.Height < InitialHeight, 'Removing border releases height');
    InitialHelpLeft := Panel.HelpButton.Left;
    Panel.BorderPosition := mbpbLeft;
    TButtonPanelAccess(Panel).LayoutWithoutHandle;
    Check(Panel.HelpButton.Left > InitialHelpLeft, 'Left border reserves space');

    Panel.DefaultButton := mpbNext;
    Check(Panel.NextButton.Default and not Panel.OKButton.Default, 'Default reassigned');
    Panel.ShowButtons := [mpbHelp, mpbOK];
    Check(not Panel.NextButton.Visible and not Panel.NextButton.Default, 'Hidden default');
    Check(not Panel.CancelButton.Cancel, 'Hidden cancel');
    Panel.ShowButtons := [mpbHelp, mpbNext, mpbOK];
    Check(Panel.NextButton.Default, 'Restored default');

    Images := TImageList.Create(Host);
    Panel.Images := Images;
    Panel.ImagesWidth := 20;
    Panel.ShowGlyphs := [mpbHelp];
    Check((Panel.HelpButton.Images = Images) and (Panel.OKButton.Images = Images),
      'Shared images');
    Check((Panel.HelpButton.ImageWidth = 20) and Panel.HelpButton.ShowImage and
      not Panel.OKButton.ShowImage, 'Glyph settings');
    Images.Width := 48;
    Images.Height := 48;
    Images.Scaled := False;
    Glyph := TBitmap.Create;
    try
      Glyph.SetSize(48, 48);
      Images.Add(Glyph, nil);
    finally
      Glyph.Free;
    end;
    Panel.ImagesWidth := 0;
    Panel.HelpButton.ImageIndex := 0;
    InitialHeight := Panel.OKButton.Height;
    TButtonPanelAccess(Panel).LayoutWithoutHandle;
    Check((Panel.HelpButton.Height = Panel.OKButton.Height) and
      (Panel.NextButton.Height = Panel.OKButton.Height) and
      (Panel.OKButton.Height > InitialHeight), 'Buttons share the taller image button height');
    Panel.ShowGlyphs := [];
    TButtonPanelAccess(Panel).LayoutWithoutHandle;
    Check((Panel.HelpButton.Height = Panel.OKButton.Height) and
      (Panel.OKButton.Height = InitialHeight), 'Hiding the tall image shrinks the whole row');
    Panel.ShowGlyphs := [mpbHelp];
    Images.Free;
    Check((Panel.Images = nil) and (Panel.HelpButton.Images = nil), 'Images freed');

    Panel.OnNextButtonClick := @TButtonPanelAccess(Panel).CaptureClick;
    Panel.NextButton.Click;
    Check(TButtonPanelAccess(Panel).Clicked = Panel.NextButton, 'Panel click event forwards sender');
    Panel.OnNextButtonClick := nil;
    Panel.ButtonWidth := 100;
    for PPI in [96, 144, 192] do
    begin
      Panel.ScaleFontsPPI(PPI, PPI / Panel.Font.PixelsPerInch);
      TButtonPanelAccess(Panel).LayoutWithoutHandle;
      Check((not Panel.HelpButton.AutoSize) and (not Panel.OKButton.AutoSize) and
        not Panel.CancelButton.AutoSize and
        (Panel.HelpButton.Width = Panel.Scale96ToFont(100)) and
        (Panel.OKButton.Width = Panel.Scale96ToFont(100)), 'Scaled fixed button widths');
      Check(Panel.HelpButton.Left = Panel.Scale96ToFont(12), 'Scaled left inset');
      Check(Panel.ClientWidth - Panel.OKButton.BoundsRect.Right =
        Panel.Scale96ToFont(8), 'Scaled right inset');
      Check(Panel.OKButton.Left - Panel.NextButton.BoundsRect.Right =
        Panel.Scale96ToFont(8), 'Scaled button gap');
    end;

    Panel.ChildSizing.LeftRightSpacing := 11;
    Panel.ChildSizing.TopBottomSpacing := 9;
    Panel.ChildSizing.HorizontalSpacing := 40;
    Panel.ChildSizing.VerticalSpacing := 40;
    TButtonPanelAccess(Panel).LayoutWithoutHandle;
    Check(Panel.HelpButton.Left = Panel.Scale96ToFont(12) + 11, 'Added horizontal inset');
    Check(Panel.Height = Panel.HelpButton.Height + 2 * (Panel.Scale96ToFont(8) + 9),
      'Added vertical inset');
    Check(Panel.OKButton.Left - Panel.NextButton.BoundsRect.Right = Panel.Scale96ToFont(8),
      'Internal gap remains fixed');
    Panel.ButtonWidth := 0;
    Check(Panel.HelpButton.AutoSize and Panel.OKButton.AutoSize, 'Automatic widths restored');
    Panel.ButtonWidth := 100;

    Panel.HelpButton.Caption := 'More information';
    Panel.HelpButton.ImageIndex := 2;
    Stream.WriteComponent(Panel);
    Stream.Position := 0;
    Restored := TModernButtonPanel(Stream.ReadComponent(nil));
    try
      Check(Restored.ComponentCount = 6, 'Owned buttons are streamed once');
      Check(Restored.HelpButton.Caption = Panel.HelpButton.Caption, 'Button caption streamed');
      Check(Restored.HelpButton.ImageIndex = 2, 'Per-button image index streamed');
      Check(Restored.ButtonOrder = Panel.ButtonOrder, 'Order streamed');
      Check(Restored.ButtonWidth = 100, 'Fixed width streamed');
      Check(Restored.ShowButtons = Panel.ShowButtons, 'Visibility streamed');
      Check(Restored.ShowGlyphs = Panel.ShowGlyphs, 'Glyph visibility streamed');
      Check(Restored.DefaultButton = mpbNext, 'Default streamed');
      Check((Restored.BorderPosition = mbpbLeft) and (Restored.Border.Width = 4),
        'Border streamed');
    finally
      Restored.Free;
    end;
  finally
    Stream.Free;
    Host.Free;
  end;
  WriteLn('ModernButtonPanel tests passed');
end;

begin
  try
    TestPanel;
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ' - ', E.Message);
      DumpExceptionBackTrace(StdErr);
      Halt(1);
    end;
  end;
end.
