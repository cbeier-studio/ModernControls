unit ModernMainMenu;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Graphics, ImgList, Menus, LCLType, ModernThemeManager;

type
  TModernMainMenu = class(TMainMenu, IFPObserver)
  private
    FFont: TFont;
    FThemeManager: TModernThemeManager;
    FColors: array[0..4] of TColor;
    procedure SetColor(Index: Integer; Value: TColor);
    procedure SetFont(Value: TFont);
    procedure RefreshMenu(Sender: TObject);
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure FPOObservedChanged(ASender: TObject; Operation: TFPObservedOperation; Data: Pointer);
    procedure MeasureEntry(Sender: TObject; C: TCanvas; var W, H: Integer);
    procedure DrawEntry(Sender: TObject; C: TCanvas; R: TRect; State: TOwnerDrawState);
    procedure Layout(Item: TMenuItem; C: TCanvas; out PPI, Pad, Slot, Row: Integer;
      out Factor: Double; out List: TCustomImageList; out ImageWidth: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property ThemeManager: TModernThemeManager read FThemeManager write SetThemeManager;
    property Font: TFont read FFont write SetFont;
    property Color: TColor index 0 read FColors[0] write SetColor default clMenu;
    property BorderColor: TColor index 1 read FColors[1] write SetColor default clBtnShadow;
    property HighlightColor: TColor index 2 read FColors[2] write SetColor default clHighlight;
    property HighlightTextColor: TColor index 3 read FColors[3] write SetColor default clHighlightText;
    property DisabledTextColor: TColor index 4 read FColors[4] write SetColor default clGrayText;

  end;

implementation

uses
  Math, Forms, Controls, LCLProc, LCLIntf, ModernButton, ModernPopupForm;

constructor TModernMainMenu.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FFont := TFont.Create;
  FFont.Color := clMenuText;
  FFont.OnChange := @RefreshMenu;
  FColors[0] := clMenu;
  FColors[1] := clBtnShadow;
  FColors[2] := clHighlight;
  FColors[3] := clHighlightText;
  FColors[4] := clGrayText;
  {$IFNDEF LCLCocoa}
  OwnerDraw := True;
  OnMeasureItem := @MeasureEntry;
  OnDrawItem := @DrawEntry;
  {$ENDIF}
end;

destructor TModernMainMenu.Destroy;
begin
  if FThemeManager <> nil then
    FThemeManager.FPODetachObserver(Self);
  FFont.Free;
  inherited Destroy;
end;

procedure TModernMainMenu.RefreshMenu(Sender: TObject);
begin
  if OwnerDraw and (WindowHandle <> 0) and
    (ComponentState * [csLoading, csDestroying] = []) then
    ItemChanged;
end;

procedure TModernMainMenu.SetColor(Index: Integer; Value: TColor);
begin
  if FColors[Index] = Value then Exit;
  FColors[Index] := Value;
  RefreshMenu(Self);
end;

procedure TModernMainMenu.SetThemeManager(Value: TModernThemeManager);
begin
  if FThemeManager = Value then
    Exit;
  if FThemeManager <> nil then
    FThemeManager.FPODetachObserver(Self);
  FThemeManager := Value;
  if FThemeManager <> nil then
    FThemeManager.FPOAttachObserver(Self);
  FPOObservedChanged(FThemeManager, ooChange, nil);
end;

procedure TModernMainMenu.FPOObservedChanged(ASender: TObject; Operation: TFPObservedOperation; Data: Pointer);
begin
  if ASender <> FThemeManager then
    Exit;
  if Operation = ooFree then
    FThemeManager := nil;
  if (Operation in [ooChange, ooFree]) then
    RefreshMenu(Self);
end;

procedure TModernMainMenu.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
end;

procedure TModernMainMenu.Layout(Item: TMenuItem; C: TCanvas;
  out PPI, Pad, Slot, Row: Integer; out Factor: Double;
  out List: TCustomImageList; out ImageWidth: Integer);
var
  Resolution: TScaledImageListResolution;
begin
  PPI := Screen.PixelsPerInch;
  Factor := 1;
  if Parent is TCustomForm then
  begin
    PPI := TCustomForm(Parent).PixelsPerInch;
    Factor := TCustomForm(Parent).GetCanvasScaleFactor;
  end;
  C.Font.Assign(Font);
  C.Font.PixelsPerInch := PPI;
  if Item.Default then C.Font.Style := C.Font.Style + [fsBold];
  Pad := Max(1, MulDiv(8, PPI, 96));
  Row := Max(4 * Pad, C.TextHeight('Mg') + Pad);
  Slot := MulDiv(18, PPI, 96);
  List := nil;
  ImageWidth := 0;
  Item.GetImageList(List, ImageWidth);
  if (List <> nil) and (Item.ImageIndex >= 0) and (Item.ImageIndex < List.Count) then
  begin
    if ImageWidth <= 0 then ImageWidth := List.Width;
    Resolution := List.ResolutionForPPI[ImageWidth, PPI, Factor];
    Slot := Max(Slot, Resolution.Width);
    Row := Max(Row, Resolution.Height + Pad);
  end
  else
  begin
    List := nil;
    if Item.IsInMenuBar and not Item.Checked and not Item.HasBitmap then
      Slot := 0;
  end;
end;

procedure TModernMainMenu.MeasureEntry(Sender: TObject; C: TCanvas; var W, H: Integer);
var
  Item: TMenuItem;
  PPI, Pad, Slot, ImageWidth: Integer;
  Factor: Double;
  List: TCustomImageList;
begin
  Item := TMenuItem(Sender);
  Layout(Item, C, PPI, Pad, Slot, H, Factor, List, ImageWidth);
  W := C.TextWidth(StripHotkey(Item.Caption)) + 2 * Pad;
  if Slot > 0 then Inc(W, Slot + Pad);
  if not Item.IsInMenuBar then
  begin
    Inc(W, 3 * Pad);
    if Item.ShortCut <> 0 then Inc(W, C.TextWidth(ShortCutToText(Item.ShortCut)) + Pad);
    W := Max(W, MulDiv(160, PPI, 96));
  end;
  if Item.IsLine then H := Pad;
end;

procedure TModernMainMenu.DrawEntry(Sender: TObject; C: TCanvas; R: TRect;
  State: TOwnerDrawState);
var
  Item: TMenuItem;
  PPI, Pad, Slot, Row, ImageWidth, X, Y, Size, Flags: Integer;
  Factor: Double;
  List: TCustomImageList;
  Resolution: TScaledImageListResolution;
  Theme: TModernTheme;
  Surface, Ink, Hover, HoverInk, Muted, Divider, Border: TColor;
  Hot, Disabled, InBar: Boolean;
  Shortcut: string;
begin
  Item := TMenuItem(Sender);
  Layout(Item, C, PPI, Pad, Slot, Row, Factor, List, ImageWidth);
  Surface := Color;
  Ink := Font.Color;
  Hover := HighlightColor;
  HoverInk := HighlightTextColor;
  Muted := DisabledTextColor;
  Border := BorderColor;
  Divider := Border;
  Theme := nil;
  if ThemeManager <> nil then Theme := ThemeManager.CurrentTheme;
  if Theme <> nil then
  begin
    Surface := Theme.SurfaceColor;
    Ink := Theme.TextColor;
    Hover := Theme.HoverColor;
    HoverInk := Ink;
    Muted := Theme.MutedTextColor;
    Border := Theme.BorderColor;
    Divider := Theme.EffectiveDividerColor;
  end;
  InBar := Item.IsInMenuBar;
  Disabled := not Item.Enabled or (odDisabled in State);
  Hot := not Disabled and not Item.IsLine and (State * [odSelected, odHotLight] <> []);
  {$IFDEF LCLWin32}
  if not InBar then StyleNativeMenuWindow(C.Handle, Border, Pad);
  {$ENDIF}
  C.Brush.Style := bsSolid;
  C.Brush.Color := Surface;
  C.FillRect(R);
  if not InBar then InflateRect(R, -MulDiv(4, PPI, 96), 0);
  if Disabled then Ink := Muted
  else if Hot then
  begin
    if InBar then
    begin
      C.Brush.Color := Hover;
      C.FillRect(R);
    end
    else
      PaintMenuHighlight(C, R, Hover, Pad);
    Ink := HoverInk;
  end;
  Y := (R.Top + R.Bottom) div 2;
  Inc(R.Left, Pad);
  Dec(R.Right, Pad);
  if Item.IsLine then
  begin
    C.Pen.Color := Divider;
    C.Line(R.Left, Y, R.Right, Y);
    Exit;
  end;
  X := R.Left + Slot div 2;
  if Item.Checked then
  begin
    Size := MulDiv(5, PPI, 96);
    if Item.RadioItem then
      DrawModernCircle(C, Types.Bounds(X - Size div 2, Y - Size div 2, Size, Size),
        0, clNone, Ink, clNone, 0, 0, Factor)
    else
    begin
      Size := MulDiv(18, PPI, 96);
      DrawModernCheckMark(C, Types.Bounds(X - Size div 2, Y - Size div 2, Size, Size),
        Max(1, MulDiv(1, PPI, 96)), Ink, Factor);
    end;
  end
  else if List <> nil then
  begin
    Resolution := List.ResolutionForPPI[ImageWidth, PPI, Factor];
    List.DrawForPPI(C, X - Resolution.Width div 2, Y - Resolution.Height div 2,
      Item.ImageIndex, ImageWidth, PPI, Factor, Item.Enabled);
  end
  else if Item.HasBitmap then
    C.StretchDraw(Rect(X - Pad, Y - Pad, X + Pad, Y + Pad), Item.Bitmap);
  if Slot > 0 then Inc(R.Left, Slot + Pad);
  C.Brush.Style := bsClear;
  C.Font.Color := Ink;
  Flags := DT_SINGLELINE or DT_VCENTER;
  if not Item.IsInMenuBar then
  begin
    Dec(R.Right, 2 * Pad);
    if Item.ShortCut <> 0 then
    begin
      Shortcut := ShortCutToText(Item.ShortCut);
      if not Hot then C.Font.Color := Muted;
      DrawText(C.Handle, PChar(Shortcut), -1, R, Flags or DT_RIGHT or DT_NOPREFIX);
      C.Font.Color := Ink;
      Dec(R.Right, C.TextWidth(Shortcut) + Pad);
    end;
  end;
  if odNoAccel in State then Flags := Flags or DT_HIDEPREFIX;
  DrawText(C.Handle, PChar(Item.Caption), -1, R, Flags);
end;

end.
