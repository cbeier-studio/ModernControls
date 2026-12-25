program ModernParchmentToolbarTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Classes, SysUtils, Controls, Graphics, ModernButton,
  ModernDivider, ModernParchmentEdit, ModernParchmentToolbar,
  ModernThemeManager, ModernColorButton, ModernColorGrid, ModernComboBox,
  Dialogs, ImgList, Types;

type
  TToolbarProbe = class(TModernParchmentToolbar)
  public
    function Wheel(Delta: Integer; Horizontal: Boolean): Boolean;
  end;

  TThemeProbeButton = class(TModernButton)
  public
    function EffectiveCaptionColor: TColor;
  end;

function TToolbarProbe.Wheel(Delta: Integer; Horizontal: Boolean): Boolean;
begin
  if Horizontal then
    Result := DoMouseWheelHorz([], Delta, Point(0, 0))
  else
    Result := DoMouseWheel([], Delta, Point(0, 0));
end;

function TThemeProbeButton.EffectiveCaptionColor: TColor;
begin
  Result := EffectiveSymbolColor(Font.Color);
end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then
    raise Exception.Create(Description);
end;

var
  Editor: TModernParchmentEdit;
  Toolbar: TToolbarProbe;
  PanelThemeManager, EditorThemeManager: TModernThemeManager;
  Button: TModernButton;
  Divider: TModernDivider;
  ThemeProbe: TThemeProbeButton;
  I, ButtonCount, DividerCount, WrappedRows, LastButtonTop, FirstLeft, SingleRowHeight: Integer;
  LastButton: TModernButton;
  Heading: TModernComboBox;
  Foreground, Background: TModernColorButton;
  PaletteDialog: TColorDialog;
  Images: TImageList;
  Image: TBitmap;
begin
  Editor := TModernParchmentEdit.Create(nil);
  Toolbar := TToolbarProbe.Create(nil);
  PanelThemeManager := TModernThemeManager.Create(nil);
  EditorThemeManager := TModernThemeManager.Create(nil);
  PaletteDialog := TColorDialog.Create(nil);
  Images := TImageList.Create(nil);
  Image := TBitmap.Create;
  Heading := nil;
  Foreground := nil;
  Background := nil;
  try
    Check(Toolbar.CornerRadius = 6, 'toolbar defaults to a 6 px corner radius');
    Check(Toolbar.OverflowMode = ptomHorizontalScroll,
      'horizontal scrolling is the default overflow mode');
    LastButton := nil;
    ButtonCount := 0;
    DividerCount := 0;
    for I := 0 to Toolbar.ControlCount - 1 do
    begin
      if Toolbar.Controls[I] is TModernButton then
      begin
        Inc(ButtonCount);
        LastButton := TModernButton(Toolbar.Controls[I]);
        if LastButton is TModernColorButton then
        begin
          if LastButton.Tag = Ord(pcForeColor) then
            Foreground := TModernColorButton(LastButton)
          else
            Background := TModernColorButton(LastButton);
        end;
        Check(not Toolbar.Controls[I].Enabled,
          'commands are disabled without an editor');
      end
      else
      if Toolbar.Controls[I] is TModernDivider then
      begin
        Inc(DividerCount);
        Divider := TModernDivider(Toolbar.Controls[I]);
        Check(Divider.Orientation = mdoVertical,
          'button groups use vertical modern dividers');
      end
      else if Toolbar.Controls[I] is TModernComboBox then
        Heading := TModernComboBox(Toolbar.Controls[I])
      else
        Check(False, 'unexpected child control');
    end;
    Check(ButtonCount > 0, 'toolbar creates command buttons');
    Check(DividerCount = 8, 'toolbar creates a divider for each button group');

    Check((Foreground <> nil) and (Background <> nil) and (Heading <> nil),
      'toolbar creates both color selectors and the heading selector');
    Check(not Foreground.AutoSize and not Background.AutoSize and Heading.AutoSize,
      'toolbar owns the bounds of its color buttons');
    Check((Foreground.Caption = '') and (Background.Caption = ''),
      'color buttons can be laid out without captions');
    Check((Heading.Items.Count = 7) and (Heading.Items[0] = 'Normal') and
      (Heading.Items[6] = 'Header 6'), 'heading choices include Normal and all six levels');
    Check(Toolbar.TokenShape = mctsRoundedSquare, 'color tokens default to rounded squares');
    Toolbar.TokenShape := mctsCircle;
    Toolbar.ColorDialog := PaletteDialog;
    Toolbar.ShowAddColorButton := False;
    Check((Foreground.SwatchShape = mctsCircle) and (Background.SwatchShape = mctsCircle) and
      (Foreground.ColorDialog = PaletteDialog) and (Background.ColorDialog = PaletteDialog) and
      not Foreground.ShowAddButton and not Background.ShowAddButton,
      'published settings reach both selectors');
    FreeAndNil(PaletteDialog);
    Check(Toolbar.ColorDialog = nil, 'dialog removal clears the reference');

    Toolbar.Editor := Editor;
    Toolbar.ThemeManager := PanelThemeManager;
    Editor.ThemeManager := EditorThemeManager;
    PanelThemeManager.ActiveTheme := 'Dark';
    Toolbar.Width := 140;
    SingleRowHeight := Toolbar.Height;
    Toolbar.OverflowMode := ptomWrap;
    Check(Toolbar.Height > SingleRowHeight, 'wrap mode grows to fit multiple rows');
    WrappedRows := 0;
    LastButtonTop := -1;
    for I := 0 to Toolbar.ControlCount - 1 do
      if Toolbar.Controls[I] is TModernButton then
      begin
        if TModernButton(Toolbar.Controls[I]).Top <> LastButtonTop then
        begin
          Inc(WrappedRows);
          LastButtonTop := TModernButton(Toolbar.Controls[I]).Top;
        end;
      end;
    Check(WrappedRows > 1, 'wrap mode places buttons on multiple rows');
    for I := 0 to Toolbar.ControlCount - 1 do
      if Toolbar.Controls[I].Visible then
        Check(Toolbar.Controls[I].BoundsRect.Right <= Toolbar.ClientWidth,
          'wrap mode fits commands within the toolbar');
    Check(not Toolbar.Wheel(-120, False), 'wrap mode does not consume vertical wheel');
    Check(not Toolbar.Wheel(-120, True), 'wrap mode does not consume horizontal wheel');
    Toolbar.OverflowMode := ptomHorizontalScroll;
    Check(Toolbar.Height = SingleRowHeight,
      'horizontal scrolling preserves one-row height');
    FirstLeft := LastButton.Left;
    Check(Toolbar.Wheel(-120, False) and (LastButton.Left < FirstLeft),
      'vertical wheel moves commands left in horizontal mode');
    Check(Toolbar.Wheel(3600, True), 'horizontal wheel reaches the last command');
    Check(LastButton.BoundsRect.Right <= Toolbar.ClientWidth,
      'last command is fully visible at the end of the range');
    Check(not Toolbar.Wheel(120, True), 'wheel is released at the end of the range');
    Toolbar.AutoSize := True;
    Toolbar.Width := 2000;
    Check(LastButton.Left = FirstLeft, 'enlarging the toolbar clamps the offset');
    Button := nil;
    for I := 0 to Toolbar.ControlCount - 1 do
      if Toolbar.Controls[I] is TModernButton then
      begin
        if not (TParchCmd(Toolbar.Controls[I].Tag) in [pcUndo, pcRedo]) then
          Check(Toolbar.Controls[I].Enabled, 'formatting commands are enabled with an editor');
        Check(TModernButton(Toolbar.Controls[I]).ThemeManager =
          PanelThemeManager, 'buttons follow the panel theme');
        if TModernButton(Toolbar.Controls[I]).Tag = Ord(pcBold) then
          Button := TModernButton(Toolbar.Controls[I]);
      end
      else
      if Toolbar.Controls[I] is TModernDivider then
        Check(TModernDivider(Toolbar.Controls[I]).ThemeManager =
          PanelThemeManager, 'dividers follow the panel theme');
    Check(Button <> nil, 'bold command exists');
    Button.Click;
    Check(Editor.IsInlineActive('b'), 'modern button executes its editor command');
    Check((Button.Left < Foreground.Left) and (Foreground.Left < Background.Left) and
      (Background.Left < Heading.Left) and (Heading.Left < LastButton.Left),
      'selectors are placed in the requested command order');
    Editor.AsJSON := '[{"insert":"Text\n"}]';
    Check(Foreground.ShowSwatchBorder and Background.ShowSwatchBorder,
      'Foreground and background swatches both show a border');
    Editor.SelLength := 4;
    Foreground.SelectedColor := clRed;
    Foreground.OnColorSelect(Foreground);
    Background.SelectedColor := clYellow;
    Background.OnColorSelect(Background);
    Check((Pos('"fg"', Editor.AsJSON) > 0) and (Pos('"bg"', Editor.AsJSON) > 0),
      'foreground and background selectors write inline Delta attributes');
    for I := 4 to 6 do
    begin
      Heading.ItemIndex := I;
      Heading.OnSelect(Heading);
      Check((Editor.CurrentHeading = I) and (Heading.ItemIndex = I),
        'header applies and remains selected');
    end;
    Heading.ItemIndex := 0;
    Heading.OnSelect(Heading);
    Check(Editor.CurrentHeading = 0, 'Normal clears the heading');
    Toolbar.ShowButtons := [Bold, UndoRedo];
    Check(Button.Visible and LastButton.Visible and not Heading.Visible and not Background.Visible,
      'ShowButtons toggles entire command groups');
    Toolbar.ShowButtons := [];
    for I := 0 to Toolbar.ControlCount - 1 do
      Check(not Toolbar.Controls[I].Visible, 'empty ShowButtons hides controls and dividers');
    Toolbar.ShowButtons := AllParchmentToolbarButtons;
    Image.SetSize(16, 16);
    Images.Add(Image, nil);
    Toolbar.Images := Images;
    Toolbar.ImagesWidth := 16;
    Check((Button.Images = Images) and (Button.ImageIndex = 0) and
      (Button.ImageWidth = 16) and Button.ShowImage and not Button.ShowCaption,
      'images follow the command order and use the requested width');
    Images.Clear;
    Check(Button.ShowCaption, 'clearing the image list restores the command caption');
    FreeAndNil(Images);
    Check((Toolbar.Images = nil) and Button.ShowCaption,
      'removing the image list restores the caption');
    ThemeProbe := TThemeProbeButton.Create(Toolbar);
    ThemeProbe.Parent := Toolbar;
    ThemeProbe.Flat := True;
    ThemeProbe.ThemeManager := PanelThemeManager;
    Check(ThemeProbe.EffectiveCaptionColor =
      PanelThemeManager.CurrentTheme.TextColor,
      'button caption color follows the panel theme');
    WriteLn('PASS: TModernParchmentToolbar uses themed TModernButton controls');
  finally
    Image.Free;
    Images.Free;
    PaletteDialog.Free;
    Toolbar.Free;
    Editor.Free;
    PanelThemeManager.Free;
    EditorThemeManager.Free;
  end;
end.
