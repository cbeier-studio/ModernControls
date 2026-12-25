program ModernPageControlTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Classes, Types, Controls, Forms, Graphics, StdCtrls, SysUtils, LCLType,
  ModernPageControl, ModernPanel, ModernTabs, ModernThemeManager;

type
  TDesignPageControl = class(TModernPageControl)
  public
    procedure EnterDesignMode;
    procedure ClickAt(X, Y: Integer);
  end;

  TTabSheetAccess = class(TModernTabSheet);

  TDesignPanel = class(TModernPanel)
  public
    procedure RenderCorner(Bitmap: TBitmap);
  end;

  TSelectionRecorder = class
    Reject: Boolean;
    RemoveTarget: Boolean;
    Changes: Integer;
    procedure Changing(Sender: TObject; OldIndex, NewIndex: Integer;
      var AllowChange: Boolean);
    procedure Changed(Sender: TObject);
  end;

procedure Check(Value: Boolean; const MessageText: string);
begin
  if not Value then
  begin
    WriteLn(StdErr, MessageText);
    Halt(1);
  end;
end;

procedure TSelectionRecorder.Changing(Sender: TObject; OldIndex, NewIndex: Integer;
  var AllowChange: Boolean);
begin
  AllowChange := not Reject;
  if RemoveTarget then TModernPageControl(Sender).Pages[NewIndex].Free;
end;

procedure TSelectionRecorder.Changed(Sender: TObject);
begin
  Inc(Changes);
end;

procedure TDesignPageControl.EnterDesignMode;
begin
  SetDesigning(True);
end;

procedure TDesignPageControl.ClickAt(X, Y: Integer);
begin
  MouseDown(mbLeft, [ssLeft], X, Y);
end;

procedure TDesignPanel.RenderCorner(Bitmap: TBitmap);
begin
  SetDesigning(True);
  Bitmap.SetSize(Width, Height);
  Bitmap.Canvas.Brush.Color := clFuchsia;
  Bitmap.Canvas.FillRect(0, 0, Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TestPanelCorners(Page: TModernTabSheet);
var
  Panel: TDesignPanel;
  Bitmap: TBitmap;
begin
  Panel := TDesignPanel.Create(Page);
  Bitmap := TBitmap.Create;
  try
    Panel.Parent := Page;
    Panel.SetBounds(0, 0, 120, 64);
    Panel.Color := clWhite;
    Panel.CornerRadius := 16;
    Panel.RoundedCorners := True;
    Page.Color := clBlue;
    Panel.RenderCorner(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[0, 0]) = ColorToRGB(clBlue),
      'Design-time rounded panel corner matches its sheet color');
    Page.Color := clDefault;
    Panel.RenderCorner(Bitmap);
    Check(ColorToRGB(Bitmap.Canvas.Pixels[0, 0]) = ColorToRGB(Page.PageControl.PageColor),
      'The corner tracks the page control fallback');
  finally
    Bitmap.Free;
    Panel.Free;
  end;
end;

procedure TestDesignerRouting;
var
  Host: TDesignPageControl;
  First, Second: TModernTabSheet;
  X, Y: Integer;
begin
  Host := TDesignPageControl.Create(nil);
  try
    Host.EnterDesignMode;
    First := Host.AddTabSheet;
    First.Caption := 'General';
    Second := Host.AddTabSheet;
    Second.Caption := 'Details';
    X := 200;
    Y := 12;
    Check((csAcceptsControls in First.ControlStyle) and
      not (csNoDesignVisible in First.ControlStyle) and
      (csNoDesignVisible in Second.ControlStyle), 'Only the active page accepts designer hit testing');
    Check(Host.Perform(CM_DESIGNHITTEST, MK_LBUTTON, X or (Y shl 16)) = 1,
      'The designer routes clicks on real tabs to the page control');
    Check(Host.Perform(CM_DESIGNHITTEST, 0, X or (80 shl 16)) = 0,
      'The designer keeps ordinary clicks in the page content');
    Host.ClickAt(X, Y);
    Check(Host.Perform(CM_DESIGNHITTEST, MK_LBUTTON, X or (80 shl 16)) = 1,
      'A pressed tab keeps mouse moves out of designer selection');
    Check(Host.Perform(CM_DESIGNHITTEST, 0, X or (Y shl 16)) = 0,
      'The IDE receives button release even while over a tab');
    Check(Host.Perform(CM_DESIGNHITTEST, MK_RBUTTON, X or (Y shl 16)) = 0,
      'The IDE receives the right-click for its context menu');
    Check((Host.ActivePage = Second) and not (csNoDesignVisible in Second.ControlStyle)
      and (csNoDesignVisible in First.ControlStyle), 'A designer tab click exposes its page');
  finally
    Host.Free;
  end;
end;

var
  Host, Restored: TModernPageControl;
  GeneralPage, DetailsPage: TModernTabSheet;
  Edit: TEdit;
  Strip: TModernTabs;
  Recorder: TSelectionRecorder;
  ThemeManager: TModernThemeManager;
  LightTheme, DarkTheme: TModernTheme;
  Stream: TMemoryStream;
  PPI: Integer;
  PageArea: TRect;
begin
  Application.Initialize;
  RegisterClass(TEdit);
  TestDesignerRouting;
  Host := TModernPageControl.Create(nil);
  Recorder := TSelectionRecorder.Create;
  ThemeManager := TModernThemeManager.Create(nil);
  Stream := TMemoryStream.Create;
  try
    GeneralPage := Host.AddTabSheet;
    GeneralPage.Name := 'GeneralPage';
    GeneralPage.Caption := 'General';
    DetailsPage := Host.AddTabSheet;
    DetailsPage.Name := 'DetailsPage';
    DetailsPage.Caption := 'Details';
    Edit := TEdit.Create(Host);
    Edit.Name := 'DetailEdit';
    Edit.Parent := DetailsPage;
    Edit.Text := 'Persisted';
    Check((Host.ActivePage = GeneralPage) and GeneralPage.Visible and
      not DetailsPage.Visible, 'First sheet must be the only visible sheet');
    Strip := TModernTabs(Host.Controls[0]);
    Host.OnChanging := @Recorder.Changing;
    Host.OnChange := @Recorder.Changed;
    Recorder.Reject := True;
    Strip.TabIndex := 1;
    Check((Host.ActivePage = GeneralPage) and (Strip.TabIndex = 0) and
      (Recorder.Changes = 0), 'Veto must preserve both page and highlight');
    Recorder.Reject := False;
    Strip.TabIndex := 1;
    Check((Host.ActivePage = DetailsPage) and (Recorder.Changes = 1) and
      not GeneralPage.Visible and DetailsPage.Visible, 'Accepted strip selection');
    DetailsPage.PageIndex := 0;
    Check((Host.Pages[0] = DetailsPage) and (Strip.Tabs[0].Caption = 'Details') and
      (Host.ActivePage = DetailsPage) and (Edit.Text = 'Persisted'), 'Reorder');
    DetailsPage.TabVisible := False;
    Check((Host.ActivePage = GeneralPage) and (Strip.Tabs.Count = 1),
      'Hiding the active tab selects a visible sheet');
    GeneralPage.TabVisible := False;
    Check((Host.ActivePageIndex = -1) and not Strip.Visible, 'All tabs hidden');
    DetailsPage.TabVisible := True;
    GeneralPage.TabVisible := True;
    Host.ActivePage := GeneralPage;
    Host.TabPosition := mtpLeft;
    Host.StripSize := 48;
    Check((Strip.Align = alLeft) and (Strip.Width = Host.Scale96ToFont(48)),
      'Left strip logical size');
    PPI := Host.Font.PixelsPerInch;
    Host.AutoAdjustLayout(lapAutoAdjustForDPI, PPI, 144, 0, 0);
    Check((Host.StripSize = 48) and (Strip.Width = 72), '144 DPI strip width');
    Host.AutoAdjustLayout(lapAutoAdjustForDPI, 144, 192, 0, 0);
    Host.TabPosition := mtpBottom;
    Check((Strip.Align = alBottom) and (Strip.Height = 96), '192 DPI strip height');
    Host.AutoAdjustLayout(lapAutoAdjustForDPI, 192, 96, 0, 0);
    Host.TabPosition := mtpLeft;
    Check(Strip.Width = 48, 'Returning to 96 DPI preserves logical size');
    Host.ShowTabs := False;
    Check(not Strip.Visible, 'Hide the strip without changing selection');

    LightTheme := ThemeManager.Themes.Add;
    LightTheme.Name := 'Light test';
    LightTheme.WindowColor := clWhite;
    DarkTheme := ThemeManager.Themes.Add;
    DarkTheme.Name := 'Dark test';
    DarkTheme.WindowColor := clBlack;
    Host.ThemeManager := ThemeManager;
    ThemeManager.ActiveTheme := LightTheme.Name;
    Check(GeneralPage.GetColorResolvingParent = clWhite, 'Light page surface');
    ThemeManager.ActiveTheme := DarkTheme.Name;
    Check(GeneralPage.GetColorResolvingParent = clBlack, 'Dark page surface');
    Host.PageColor := clRed;
    Check((GeneralPage.Color = clDefault) and (GeneralPage.GetColorResolvingParent = clRed),
      'Default sheet color tracks PageColor');
    DetailsPage.Color := clBlue;
    Check(DetailsPage.GetColorResolvingParent = clBlue, 'Explicit sheet color');
    Host.PageColor := clYellow;
    Check((DetailsPage.GetColorResolvingParent = clBlue) and
      (GeneralPage.GetColorResolvingParent = clYellow), 'Sheet override survives PageColor changes');
    DetailsPage.Color := clDefault;
    Check(DetailsPage.GetColorResolvingParent = clYellow, 'Reset restores the fallback');
    DetailsPage.Color := clBlue;
    Host.PageColor := clRed;
    TestPanelCorners(GeneralPage);

    Host.ShowPageBorder := True;
    PageArea := Rect(0, 0, 80, 80);
    TTabSheetAccess(DetailsPage).AdjustClientRect(PageArea);
    Check((PageArea.Left = DetailsPage.Scale96ToFont(1)) and
      (PageArea.Right = 80 - DetailsPage.Scale96ToFont(1)), 'Border insets the page alignment area');

    Host.OnChanging := nil;
    Host.OnChange := nil;
    Host.ThemeManager := nil;
    Stream.WriteComponent(Host);
    Stream.Position := 0;
    Restored := TModernPageControl(Stream.ReadComponent(nil));
    try
      Check((Restored.PageCount = 2) and
        (Restored.ActivePage.Name = 'GeneralPage') and
        (Restored.TabPosition = mtpLeft) and (Restored.PageColor = clRed) and
        Restored.ShowPageBorder,
        'Round-trip page order, selection and appearance');
      Check((Restored.Pages[0].Color = clBlue) and
        (Restored.ActivePage.Color = clDefault) and
        (Restored.ActivePage.GetColorResolvingParent = clRed), 'Stream sheet color and fallback');
      Edit := TEdit(Restored.FindComponent('DetailEdit'));
      Check((Edit <> nil) and (Edit.Parent = Restored.Pages[0]) and
        (Edit.Text = 'Persisted'), 'Round-trip child control');
    finally
      Restored.Free;
    end;

    Host.OnChanging := @Recorder.Changing;
    Recorder.RemoveTarget := True;
    Host.ActivePage := DetailsPage;
    Check((Host.ActivePage = GeneralPage) and (Host.PageCount = 1),
      'Removing the requested page in the veto callback is safe');
  finally
    Stream.Free;
    ThemeManager.Free;
    Recorder.Free;
    Host.Free;
  end;
  WriteLn('ModernPageControl tests passed');
end.
