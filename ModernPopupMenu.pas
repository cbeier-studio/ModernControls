unit ModernPopupMenu;

{$mode objfpc}{$H+}
{$IFDEF LCLCocoa}
{$modeswitch objectivec1}
{$modeswitch cblocks}
{$ENDIF}

interface

uses
  Classes, Types, Controls, Forms, Graphics, Menus, ModernPopupForm, ModernThemeManager;

type
  TModernPopupMenu = class(TPopupMenu, IFPObserver)
  private
  type
    TEntry = record
      Item: TMenuItem;
      Bounds: TRect;
      Command: Boolean;
    end;
  private
    FForm: TModernMenuPopupForm;
    FParentMenu, FChildMenu: TModernPopupMenu;
    FBranch: TMenuItem;
    FHooksInstalled: Boolean;
    {$IFDEF LCLCocoa}
    FMouseMonitor: Pointer;
    {$ENDIF}
    FIconWidth, FCommandDividerY: Integer;
    FUseTranslucentMaterial: Boolean;
    FSurface: TCustomControl;
    FEntries: array of TEntry;
    FFont: TFont;
    FThemeManager: TModernThemeManager;
    FColor, FBorderColor, FHighlightColor, FHighlightTextColor, FDisabledTextColor: TColor;
    FCommandBarCount, FPPI, FHot, FScroll, FContentHeight, FWidth: Integer;
    FOpening, FSkipPopup, FCustomOpen: Boolean;
    FAlive: PBoolean;
    FPending: TMenuItem;
    procedure SetUseTranslucentMaterial(Value: Boolean);
    procedure SetThemeManager(Value: TModernThemeManager);
    procedure FPOObservedChanged(ASender: TObject; Operation: TFPObservedOperation; Data: Pointer);
    procedure SetFont(Value: TFont);
    procedure SetCommandBarCount(Value: Integer);
    function Scale(Value: Integer): Integer;
    function CanSelect(Index: Integer): Boolean;
    procedure BuildLayout(MaxWidth: Integer);
    procedure PaintMenu(Sender: TObject);
    procedure MovePointer(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure LeavePointer(Sender: TObject);
    function EntryAt(X, Y: Integer): Integer;
    procedure ClickPointer(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure KeyMenu(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure WheelMenu(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint; var Handled: Boolean);
    procedure DeactivateMenu(Sender: TObject);
    procedure UserInput(Sender: TObject; Msg: Cardinal);
    procedure RouteKey(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure InstallHooks;
    procedure RemoveHooks;
    function RootMenu: TModernPopupMenu;
    function LevelItems: TMenuItem;
    procedure HideLevel;
    procedure OpenBranch(Index: Integer; SelectFirst: Boolean);
    procedure PopUpAt(X, Y: Integer; const Anchor: TRect);
    procedure ShowLevel(X, Y: Integer; ParentForm: TCustomForm; const Anchor: TRect);
    procedure UpdateScroll(Value: Integer);
    procedure SelectEntry(Index: Integer);
    procedure InvokeEntry(Index: Integer);
    procedure DispatchEntry(Data: PtrInt);
    procedure ClearEntries;
  protected
    // Present a main-menu branch without moving or cloning its items.
    procedure OpenMenuBranch(Item: TMenuItem; X, Y: Integer; SelectFirst: Boolean);
    procedure SwitchMenuBranch(Step: Integer); virtual;
    property MenuBranch: TMenuItem read FBranch;
    procedure DoPopup(Sender: TObject); override;
    procedure DoClose; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure PopUp(X, Y: Integer); override; overload;
    procedure PopUp; overload;
    procedure PopUpBeside(const Anchor: TRect);
  published
    property ThemeManager: TModernThemeManager read FThemeManager write SetThemeManager;
    property Color: TColor read FColor write FColor default clMenu;
    property BorderColor: TColor read FBorderColor write FBorderColor default clBtnShadow;
    property HighlightColor: TColor read FHighlightColor write FHighlightColor default clHighlight;
    property HighlightTextColor: TColor read FHighlightTextColor write FHighlightTextColor default clHighlightText;
    property DisabledTextColor: TColor read FDisabledTextColor write FDisabledTextColor default clGrayText;
    property Font: TFont read FFont write SetFont;
    property UseTranslucentMaterial: Boolean read FUseTranslucentMaterial
      write SetUseTranslucentMaterial default False;
    property CommandBarCount: Integer read FCommandBarCount write SetCommandBarCount default 0;
  end;

implementation

uses
  SysUtils, Math, ImgList, LCLType, LCLIntf, LCLProc, LMessages, ModernButton
  {$IFDEF LCLCocoa}, CocoaAll{$ENDIF};

type
  TPopupMenuSurface = class(TCustomControl)
  public
    constructor Create(AOwner: TComponent); override;
    property OnMouseMove;
    property OnMouseLeave;
    property OnMouseUp;
    property OnMouseWheel;
  end;

{$IFDEF LCLCocoa}
type
  TMenuMouseMonitor = reference to function(Event: NSEvent): NSEvent; cdecl; cblock;

function MonitorMenuPointer(Event: NSEvent): NSEvent;
var
  Menu, Level: TModernPopupMenu;
  Window: NSWindow;
begin
  Result := Event;
  if not (ActivePopupMenu is TModernPopupMenu) then
    Exit;
  Menu := TModernPopupMenu(ActivePopupMenu);
  if not Menu.FCustomOpen or Menu.FOpening then
    Exit;
  Window := Event.window;
  Level := Menu;
  while (Level <> nil) and Level.FCustomOpen do
  begin
    if Level.FForm.HandleAllocated and (NSView(Level.FForm.Handle).window = Window) then
      Exit;
    Level := Level.FChildMenu;
  end;
  Menu.Close;
end;
{$ENDIF}

constructor TPopupMenuSurface.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  TabStop := False;
end;

constructor TModernPopupMenu.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FFont  := TFont.Create;
  FFont.Color := clMenuText;
  FColor := clMenu;
  FBorderColor := clBtnShadow;
  FHighlightColor := clHighlight;
  FHighlightTextColor := clHighlightText;
  FDisabledTextColor := clGrayText;
end;

destructor TModernPopupMenu.Destroy;
begin
  if FAlive <> nil then
    FAlive^ := False;
  if FThemeManager <> nil then
    FThemeManager.FPODetachObserver(Self);
  RemoveHooks;
  Application.RemoveAsyncCalls(Self);
  FreeAndNil(FChildMenu);
  if ActivePopupMenu = Self then
    ActivePopupMenu := nil;
  ClearEntries;
  FreeAndNil(FForm);
  FreeAndNil(FFont);
  inherited Destroy;
end;

procedure TModernPopupMenu.SetThemeManager(Value: TModernThemeManager);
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

procedure TModernPopupMenu.FPOObservedChanged(ASender: TObject; Operation: TFPObservedOperation; Data: Pointer);
begin
  if ASender <> FThemeManager then
    Exit;
  if Operation = ooFree then
    FThemeManager := nil;
  if (Operation in [ooChange, ooFree]) and FCustomOpen and not (csDestroying in ComponentState) then
    FSurface.Invalidate;
end;

procedure TModernPopupMenu.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
end;

procedure TModernPopupMenu.SetUseTranslucentMaterial(Value: Boolean);
begin
  if FUseTranslucentMaterial = Value then
    Exit;
  FUseTranslucentMaterial := Value;
  if FCustomOpen then
  begin
    FForm.ConfigureMaterial(FSurface, Value);
    FSurface.Invalidate;
  end;
  if FChildMenu <> nil then
    FChildMenu.UseTranslucentMaterial := Value;
end;

procedure TModernPopupMenu.SetCommandBarCount(Value: Integer);
begin
  FCommandBarCount := Max(0, Value);
end;

function TModernPopupMenu.Scale(Value: Integer): Integer;
begin
  Result := MulDiv(Value, FPPI, 96);
end;

procedure TModernPopupMenu.Notification(AComponent: TComponent; Operation: TOperation);
var
  I: Integer;
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then
    Exit;
  if AComponent = FBranch then
  begin
    FBranch := nil;
    if ActivePopupMenu = Self then Close else HideLevel;
  end;
  if AComponent = FPending then
    FPending := nil;
  for I := 0 to High(FEntries) do
    if FEntries[I].Item = AComponent then
      FEntries[I].Item := nil;
end;

procedure TModernPopupMenu.ClearEntries;
var
  I: Integer;
begin
  FPending := nil;
  if FBranch <> nil then
  begin
    FBranch.RemoveFreeNotification(Self);
    FBranch := nil;
  end;
  for I := 0 to High(FEntries) do
    if FEntries[I].Item <> nil then
      FEntries[I].Item.RemoveFreeNotification(Self);
  FEntries := nil;
end;

function TModernPopupMenu.CanSelect(Index: Integer): Boolean;
var
  Item: TMenuItem;
begin
  if (Index < 0) or (Index > High(FEntries)) then
    Exit(False);
  Item   := FEntries[Index].Item;
  Result := (Item <> nil) and (Item.Parent = LevelItems) and Item.Visible and Item.Enabled and
    (Item.Caption <> '-');
end;

procedure TModernPopupMenu.BuildLayout(MaxWidth: Integer);
var
  I, N, Commands, CommandWidth, Padding, Y, H, TextWidth, IconHeight, ImageWidth,
  ShortcutWidth, LabelWidth: Integer;
  Branch: TMenuItem;
  Item: TMenuItem;
  List: TCustomImageList;
  Resolution: TScaledImageListResolution;
begin
  Branch := LevelItems;
  SetLength(FEntries, Branch.Count);
  N      := 0;
  Commands := 0;
  Padding := Scale(4);
  CommandWidth := Scale(64);
  IconHeight := Scale(16);
  FWidth := Scale(160);
  FIconWidth := Scale(18);
  LabelWidth := 0;
  for I := 0 to Branch.Count - 1 do
  begin
    Item := Branch[I];
    if not Item.Visible then
      Continue;
    FEntries[N].Item := Item;
    Item.FreeNotification(Self);
    if (RootMenu.FBranch <> nil) and Item.Default then
      FSurface.Canvas.Font.Style := FSurface.Font.Style + [fsBold];
    TextWidth := FSurface.Canvas.TextWidth(StripHotkey(Item.Caption));
    List := nil;
    if not Item.Checked then Item.GetImageList(List, ImageWidth);
    if (List <> nil) and (Item.ImageIndex >= 0) and (Item.ImageIndex < List.Count) then
    begin
      if ImageWidth <= 0 then
        ImageWidth := List.Width;
      Resolution   := List.ResolutionForPPI[ImageWidth, FPPI, FSurface.GetCanvasScaleFactor];
      ImageWidth   := Resolution.Width;
      IconHeight   := Max(IconHeight, Resolution.Height);
    end
    else
      ImageWidth  := Scale(16);
    FIconWidth := Max(FIconWidth, ImageWidth);
    ShortcutWidth := 0;
    if Item.ShortCut <> 0 then
      ShortcutWidth := FSurface.Canvas.TextWidth(ShortCutToText(Item.ShortCut)) + Padding;
    if (N = Commands) and (Commands < FCommandBarCount) and (Item.Caption <> '-') then
    begin
      Inc(Commands);
      CommandWidth := Max(CommandWidth, Max(TextWidth, ImageWidth) + 2 * Padding);
    end;
    if (RootMenu.FBranch <> nil) and Item.Default then
      FSurface.Canvas.Font.Style := FSurface.Font.Style;
    LabelWidth := Max(LabelWidth, TextWidth + ShortcutWidth);
    FWidth := Max(FWidth, LabelWidth + FIconWidth + Scale(48));
    Inc(N);
  end;
  SetLength(FEntries, N);
  if Commands > (MaxWidth - 2 * Padding) div CommandWidth then
    Commands := 0;
  FWidth := Min(MaxWidth, Max(FWidth, Commands * CommandWidth + 2 * Padding));
  FCommandDividerY := -1;
  Y := Scale(5);
  H := Max(Scale(32), FSurface.Canvas.TextHeight('Hg') + 2 * Padding);
  for I := 0 to High(FEntries) do
  begin
    if I < Commands then
    begin
      FEntries[I].Command := True;
      FEntries[I].Bounds  := Rect(Padding + I * CommandWidth, Y, Padding + (I + 1) *
        CommandWidth, Y + H + IconHeight);
      if I = Commands - 1 then
      begin
        Inc(Y, H + IconHeight);
        FCommandDividerY := Y + Scale(4);
        Inc(Y, Scale(8));
      end;
      Continue;
    end;
    if FEntries[I].Item.Caption = '-' then
    begin
      H := Scale(8);
      if (Commands > 0) and (I = Commands) then
        H := 0; // The command divider already represents this separator.
    end
    else
      H := Max(Scale(32), Max(FSurface.Canvas.TextHeight('Hg'), IconHeight) + Padding);
    FEntries[I].Bounds := Rect(Padding, Y, FWidth - Padding, Y + H);
    Inc(Y, H);
  end;
  FContentHeight := Y + Scale(5);
end;

procedure TModernPopupMenu.PaintMenu(Sender: TObject);
var
  C: TCanvas;
  Item: TMenuItem;
  List: TCustomImageList;
  Resolution: TScaledImageListResolution;
  R, TextRect: TRect;
  I, X, Y, Pad, ImageWidth, IconX, Flags, MarkSize: Integer;
  CanvasScale: Double;
  Text, Shortcut: string;
  Command: Boolean;
  Palette: TModernTheme;
  Surface, Border, Divider, Ink, Muted, Hover, HoverInk: TColor;
begin
  Surface  := Color;
  Border   := BorderColor;
  Divider  := BorderColor;
  Ink      := Font.Color;
  Muted    := DisabledTextColor;
  Hover    := HighlightColor;
  HoverInk := HighlightTextColor;
  if FThemeManager <> nil then
  begin
    Palette := FThemeManager.CurrentTheme;
    if Palette <> nil then
    begin
      Surface  := Palette.SurfaceColor;
      Border   := Palette.BorderColor;
      Divider  := Palette.EffectiveDividerColor;
      Ink      := Palette.TextColor;
      Muted    := Palette.MutedTextColor;
      Hover    := Palette.HoverColor;
      HoverInk := Ink;
    end;
  end;
  C := FSurface.Canvas;
  C.Font.Assign(FSurface.Font);
  C.Brush.Style := bsSolid;
  C.Brush.Color := Surface;
  if not FForm.PaintMaterialTint(FSurface, Surface) then
    C.FillRect(FSurface.ClientRect);
  CanvasScale := FSurface.GetCanvasScaleFactor;
  Pad := Scale(8);
  if FCommandDividerY >= 0 then
  begin
    Y := FCommandDividerY - FScroll;
    C.Pen.Color := Divider;
    C.Line(Scale(4), Y, FSurface.ClientWidth - Scale(4), Y);
  end;
  for I := 0 to High(FEntries) do
  begin
    R := FEntries[I].Bounds;
    Types.OffsetRect(R, 0, -FScroll);
    if (R.Bottom <= Max(0, R.Top)) or (R.Top >= FSurface.ClientHeight) then
      Continue;
    Item := FEntries[I].Item;
    if (Item = nil) or (Item.Parent <> LevelItems) or not Item.Visible then
      Continue;
    Y := (R.Top + R.Bottom) div 2;
    if Item.Caption = '-' then
    begin
      C.Pen.Color := Divider;
      C.Line(R.Left + Pad, Y, R.Right - Pad, Y);
      Continue;
    end;
    if RootMenu.FBranch <> nil then
    begin
      if Item.Default then C.Font.Style := FSurface.Font.Style + [fsBold]
      else C.Font.Style := FSurface.Font.Style;
    end;
    C.Font.Color := Ink;
    if not Item.Enabled then
      C.Font.Color := Muted
    else
    if I = FHot then
    begin
      PaintMenuHighlight(C, R, Hover, Scale(8));
      C.Font.Color := HoverInk;
    end;
    Command := FEntries[I].Command;
    X := R.Left + Pad;
    List := nil;
    if Item.Checked then
    begin
      IconX := X + FIconWidth div 2;
      if Command then
      begin
        IconX := (R.Left + R.Right) div 2;
        Y := R.Top + Pad + Scale(8);
      end;
      if Item.RadioItem then
      begin
        MarkSize := Scale(5);
        DrawModernCircle(C, Types.Bounds(IconX - MarkSize div 2,
          Y - MarkSize div 2, MarkSize, MarkSize), 0, clNone, C.Font.Color,
          clNone, 0, 0, CanvasScale);
      end
      else
      begin
        MarkSize := Scale(18);
        DrawModernCheckMark(C, Types.Bounds(IconX - MarkSize div 2,
          Y - MarkSize div 2, MarkSize, MarkSize), Max(1, Scale(1)),
          C.Font.Color, CanvasScale);
      end;
    end
    else
      Item.GetImageList(List, ImageWidth);
    if List <> nil then
    begin
      if ImageWidth <= 0 then
        ImageWidth := List.Width;
      Resolution := List.ResolutionForPPI[ImageWidth, FPPI, FSurface.GetCanvasScaleFactor];
      IconX := X + (FIconWidth - Resolution.Width) div 2;
      if Command then
      begin
        IconX := (R.Left + R.Right - Resolution.Width) div 2;
        Y     := R.Top + Pad + Resolution.Height div 2;
      end;
      if (Item.ImageIndex >= 0) and (Item.ImageIndex < List.Count) then
        List.DrawForPPI(C, IconX, Y - Resolution.Height div 2, Item.ImageIndex,
          ImageWidth, FPPI, FSurface.GetCanvasScaleFactor, Item.Enabled);

    end
    else
    if not Item.Checked and not Item.Bitmap.Empty then
    begin
      ImageWidth := Scale(16);
      IconX      := X + (FIconWidth - ImageWidth) div 2;
      if Command then
      begin
        IconX := (R.Left + R.Right - ImageWidth) div 2;
        Y     := R.Top + Pad + ImageWidth div 2;
      end;
      C.StretchDraw(Rect(IconX, Y - ImageWidth div 2, IconX + ImageWidth, Y - ImageWidth div 2 + ImageWidth),
        Item.Bitmap);

    end;
    if not Command then
      Inc(X, FIconWidth + Pad);
    C.Brush.Style := bsClear;
    Text     := StripHotkey(Item.Caption);
    TextRect := Rect(X, R.Top, R.Right - Pad, R.Bottom);
    Flags    := DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS or DT_NOPREFIX;
    if Command then
    begin
      TextRect.Left := R.Left;
      if Item.Checked or ((List <> nil) and (Item.ImageIndex >= 0) and (Item.ImageIndex < List.Count)) or
        ((List = nil) and not Item.Bitmap.Empty) then
        TextRect.Top := R.Bottom - C.TextHeight('Hg') - Pad;
      Flags := Flags or DT_CENTER;
    end;
    if Item.Count > 0 then
    begin
      if Command then
        Y := (TextRect.Top + TextRect.Bottom) div 2;
      MarkSize := Scale(12);
      DrawModernChevron(C, Types.Bounds(R.Right - Pad - MarkSize, Y - MarkSize div 2,
        MarkSize, MarkSize), Scale(4), Scale(2), Max(1, Scale(1)),
        C.Font.Color, mcdRight, CanvasScale);
      Dec(TextRect.Right, Scale(12));
    end;
    if not Command and (Item.ShortCut <> 0) then
    begin
      Shortcut := ShortCutToText(Item.ShortCut);
      if Item.Enabled and (I <> FHot) then
        C.Font.Color := Muted;
      DrawText(C.Handle, PChar(Shortcut), Length(Shortcut), TextRect, Flags or DT_RIGHT);
      Dec(TextRect.Right, C.TextWidth(Shortcut) + Pad);
      if Item.Enabled then
      begin
        C.Font.Color := Ink;
        if I = FHot then
          C.Font.Color := HoverInk;
      end;
    end;
    if TextRect.Left < TextRect.Right then
      DrawText(C.Handle, PChar(Text), Length(Text), TextRect, Flags);
    C.Brush.Style := bsSolid;
  end;
  C.Brush.Style := bsClear;
  C.Pen.Color := Border;
  C.Pen.Width := Max(1, Scale(1));
  R := FSurface.ClientRect;
  {$IFDEF LCLWin32}
  // The window clips the menu surface before the first paint.
  C.Rectangle(R.Left, R.Top, R.Right, R.Bottom);
  {$ELSE}
  C.RoundRect(R.Left, R.Top, R.Right, R.Bottom, Scale(16), Scale(16));
  {$ENDIF}
  C.Pen.Width := 1;
  C.Brush.Style := bsSolid;
end;

procedure TModernPopupMenu.UpdateScroll(Value: Integer);
begin
  FScroll := EnsureRange(Value, 0, Max(0, FContentHeight - FSurface.ClientHeight));
  FSurface.Invalidate;
end;

procedure TModernPopupMenu.SelectEntry(Index: Integer);
begin
  if (FHot <> Index) and (FChildMenu <> nil) then
    FChildMenu.HideLevel;
  FHot := Index;
  if FEntries[Index].Bounds.Top < FScroll then
    UpdateScroll(FEntries[Index].Bounds.Top - Scale(8))
  else
  if FEntries[Index].Bounds.Bottom > FScroll + FSurface.ClientHeight then
    UpdateScroll(FEntries[Index].Bounds.Bottom - FSurface.ClientHeight + Scale(8))
  else
    FSurface.Invalidate;
end;

function TModernPopupMenu.EntryAt(X, Y: Integer): Integer;
begin
  for Result := 0 to High(FEntries) do
    if CanSelect(Result) and PtInRect(FEntries[Result].Bounds, Point(X, Y + FScroll)) then
      Exit;
  Result := -1;
end;

procedure TModernPopupMenu.MovePointer(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  Index := EntryAt(X, Y);
  if Index < 0 then
    LeavePointer(Sender)
  else if FHot <> Index then
  begin
    SelectEntry(Index);
    OpenBranch(Index, False);
  end;
end;

procedure TModernPopupMenu.LeavePointer(Sender: TObject);
begin
  if (FChildMenu <> nil) and FChildMenu.FCustomOpen then
    Exit;
  FHot := -1;
  FSurface.Invalidate;
end;

procedure TModernPopupMenu.ClickPointer(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button <> mbLeft) and ((Button <> mbRight) or (TrackButton <> tbRightButton)) then
    Exit;
  InvokeEntry(EntryAt(X, Y));
end;

procedure TModernPopupMenu.WheelMenu(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint; var Handled: Boolean);
begin
  if FChildMenu <> nil then
    FChildMenu.HideLevel;
  FHot := -1;
  UpdateScroll(FScroll - Sign(WheelDelta) * Scale(32));
  Handled := True;
end;

procedure TModernPopupMenu.KeyMenu(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  I, Step, Attempt: Integer;
begin
  if (RootMenu.FBranch <> nil) and (Key in [VK_LEFT, VK_RIGHT]) and
    (((Key = VK_LEFT) and (FParentMenu = nil)) or
     ((Key = VK_RIGHT) and (not CanSelect(FHot) or (FEntries[FHot].Item.Count = 0)))) then
  begin
    Step := 1;
    if Key = VK_LEFT then Step := -1;
    Key := 0;
    RootMenu.SwitchMenuBranch(Step);
    Exit;
  end;
  I    := FHot;
  Step := 1;
  case Key of
    VK_ESCAPE:
    begin
      Key := 0;
      if FParentMenu <> nil then
        HideLevel
      else
        Close;
      Exit;
    end;
    VK_RETURN, VK_SPACE:
    begin
      Key := 0;
      InvokeEntry(I);
      Exit;
    end;
    VK_HOME:
      I := -1;
    VK_END:
    begin
      I    := Length(FEntries);
      Step := -1;
    end;
    VK_LEFT:
      if FParentMenu <> nil then
      begin
        Key := 0;
        HideLevel;
        Exit;
      end
      else
        Step := -1;
    VK_RIGHT:
      if CanSelect(I) and (FEntries[I].Item.Count > 0) then
      begin
        Key := 0;
        OpenBranch(I, True);
        Exit;
      end;
    VK_UP:
      Step := -1;
    VK_DOWN: ;
    else
    begin
      if RootMenu.FBranch <> nil then
        for I := 0 to High(FEntries) do
          if CanSelect(I) and IsAccel(Key, FEntries[I].Item.Caption) then
          begin
            Key := 0;
            InvokeEntry(I);
            Exit;
          end;
      Exit;
    end;
  end;
  Key := 0;
  if (I < 0) and (Step < 0) then
    I := Length(FEntries);
  for Attempt := 1 to Length(FEntries) do
  begin
    I := (I + Step + Length(FEntries)) mod Length(FEntries);
    if CanSelect(I) then
    begin
      SelectEntry(I);
      Exit;
    end;
  end;
end;

procedure TModernPopupMenu.InvokeEntry(Index: Integer);
begin
  if (FPending <> nil) or not CanSelect(Index) then
    Exit;
  SelectEntry(Index);
  if FEntries[Index].Item.Count > 0 then
  begin
    OpenBranch(Index, True);
    Exit;
  end;
  FPending := FEntries[Index].Item;
  Application.QueueAsyncCall(@DispatchEntry, 0);
end;

function TModernPopupMenu.RootMenu: TModernPopupMenu;
begin
  Result := Self;
  while Result.FParentMenu <> nil do
    Result := Result.FParentMenu;
end;

function TModernPopupMenu.LevelItems: TMenuItem;
begin
  if (FParentMenu = nil) and (FBranch = nil) then
    Result := Items
  else
    Result := FBranch;
end;

procedure TModernPopupMenu.HideLevel;
begin
  if FChildMenu <> nil then
    FChildMenu.HideLevel;
  Application.RemoveAsyncCalls(Self);
  FCustomOpen := False;
  ClearEntries;
  if FForm <> nil then
    FForm.Hide;
end;

procedure TModernPopupMenu.OpenBranch(Index: Integer; SelectFirst: Boolean);
var
  Item: TMenuItem;
  Anchor: TRect;
  Origin: TPoint;
  Key: Word;
  Root: TModernPopupMenu;
  Alive, WasOpening: Boolean;
  Guard: PBoolean;
begin
  if not CanSelect(Index) then
    Exit;
  Item := FEntries[Index].Item;
  if Item.Count = 0 then
    Exit;
  if FChildMenu = nil then
  begin
    FChildMenu := TModernPopupMenu.Create(nil);
    FChildMenu.FParentMenu := Self;
  end;
  if FChildMenu.FBranch <> Item then
  begin
    FChildMenu.HideLevel;
    FChildMenu.FBranch := Item;
    Item.FreeNotification(FChildMenu);
    FChildMenu.Font := Font;
    FChildMenu.Color := Color;
    FChildMenu.BorderColor := BorderColor;
    FChildMenu.HighlightColor := HighlightColor;
    FChildMenu.HighlightTextColor := HighlightTextColor;
    FChildMenu.DisabledTextColor := DisabledTextColor;
    FChildMenu.ThemeManager := ThemeManager;
    FChildMenu.TrackButton := TrackButton;
    FChildMenu.UseTranslucentMaterial := UseTranslucentMaterial;
    Anchor := FEntries[Index].Bounds;
    Origin := FSurface.ClientToScreen(Point(0, -FScroll));
    Types.OffsetRect(Anchor, Origin.X, Origin.Y);
    Anchor.Left := Origin.X;
    Anchor.Right := Origin.X + FSurface.ClientWidth;
    Root := RootMenu;
    Guard := Root.FAlive;
    Alive := True;
    if Guard = nil then
      Root.FAlive := @Alive;
    WasOpening := Root.FOpening;
    Root.FOpening := True;
    try
      if Root.FBranch <> nil then Item.Click;
      if not Alive or ((Guard <> nil) and not Guard^) or (FChildMenu.FBranch <> Item) then Exit;
      FChildMenu.ShowLevel(Anchor.Right - 1, Anchor.Top, FForm, Anchor);
    finally
      if Alive and ((Guard = nil) or Guard^) then
      begin
        Root.FAlive := Guard;
        Root.FOpening := WasOpening;
      end;
    end;
    if not Alive or ((Guard <> nil) and not Guard^) then
      Exit;
  end;
  if not FChildMenu.FCustomOpen then
  begin
    FChildMenu.HideLevel;
    Exit;
  end;
  if SelectFirst then
  begin
    Key := VK_HOME;
    FChildMenu.KeyMenu(nil, Key, []);
  end;
end;

procedure TModernPopupMenu.DispatchEntry(Data: PtrInt);
var
  Item: TMenuItem;
  Root, Level: TModernPopupMenu;
  Alive: Boolean;
begin
  Root := RootMenu;
  if not FCustomOpen or (ActivePopupMenu <> Root) then
    Exit;
  Alive := True;
  Root.FAlive := @Alive;
  Root.FOpening := True;
  try
    Level := Root;
    while (Level.FChildMenu <> nil) and Level.FChildMenu.FCustomOpen do
      Level := Level.FChildMenu;
    while Level <> nil do
    begin
      Level.FForm.Hide;
      if not Alive then
        Exit;
      Level := Level.FParentMenu;
    end;
    Item := FPending;
    FPending := nil;
    if (Item <> nil) and (Item.Parent = LevelItems) and Item.Visible and
      (Item.Count = 0) and (Item.Caption <> '-') then
      Item.Click;
  finally
    if Alive then
    begin
      Root.FOpening := False;
      Root.FAlive := nil;
      if ActivePopupMenu = Root then
        Root.Close;
    end;
  end;
end;

procedure TModernPopupMenu.DeactivateMenu(Sender: TObject);
begin
  if FCustomOpen and (ActivePopupMenu = Self) then
    Close;
end;

procedure TModernPopupMenu.UserInput(Sender: TObject; Msg: Cardinal);
var
  Level: TModernPopupMenu;
begin
  if FOpening or not FCustomOpen or
    not ((Msg = LM_MOUSEWHEEL) or (Msg = LM_MOUSEHWHEEL) or (Msg = LM_LBUTTONDOWN) or (Msg = LM_RBUTTONDOWN) or
      (Msg = LM_MBUTTONDOWN) or (Msg = LM_LBUTTONDBLCLK) or
      (Msg = LM_RBUTTONDBLCLK) or (Msg = LM_MBUTTONDBLCLK)) then
    Exit;
  Level := Self;
  while (Level <> nil) and Level.FCustomOpen do
  begin
    if Sender = Level.FSurface then
      Exit;
    Level := Level.FChildMenu;
  end;
  Close;
end;

procedure TModernPopupMenu.RouteKey(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Level: TModernPopupMenu;
begin
  if not FCustomOpen or (Shift * [ssCtrl, ssAlt, ssMeta] <> []) then
    Exit;
  Level := Self;
  while (Level.FChildMenu <> nil) and Level.FChildMenu.FCustomOpen do
    Level := Level.FChildMenu;
  Level.KeyMenu(Sender, Key, Shift);
end;

procedure TModernPopupMenu.InstallHooks;
{$IFDEF LCLCocoa}
var
  Monitor: TMenuMouseMonitor;
{$ENDIF}
begin
  {$IFDEF LCLCocoa}
  { A click on native window chrome can bypass the LCL input handlers. }
  Monitor := @MonitorMenuPointer;
  FMouseMonitor := Pointer(NSEvent.addLocalMonitorForEventsMatchingMask_handler(
    NSLeftMouseDownMask or NSRightMouseDownMask or NSOtherMouseDownMask or NSScrollWheelMask,
    OpaqueCBlock(Monitor)));
  if FMouseMonitor = nil then
  {$ENDIF}
    Application.AddOnUserInputHandler(@UserInput);
  Application.AddOnKeyDownBeforeHandler(@RouteKey);
  Application.AddOnDeactivateHandler(@DeactivateMenu);
  FHooksInstalled := True;
end;

procedure TModernPopupMenu.RemoveHooks;
begin
  if not FHooksInstalled then
    Exit;
  FHooksInstalled := False;
  {$IFDEF LCLCocoa}
  if FMouseMonitor <> nil then
  begin
    NSEvent.removeMonitor(id(FMouseMonitor));
    FMouseMonitor := nil;
  end
  else
  {$ENDIF}
    Application.RemoveOnUserInputHandler(@UserInput);
  Application.RemoveOnKeyDownBeforeHandler(@RouteKey);
  Application.RemoveOnDeactivateHandler(@DeactivateMenu);
end;

procedure TModernPopupMenu.DoPopup(Sender: TObject);
begin
  if FSkipPopup then
    FSkipPopup := False
  else
    inherited DoPopup(Sender);
end;

procedure TModernPopupMenu.DoClose;
begin
  if FCustomOpen then
  begin
    RemoveHooks;
    HideLevel;
  end;
  inherited DoClose;
end;

procedure TModernPopupMenu.PopUp;
begin
  inherited PopUp;
end;

procedure TModernPopupMenu.PopUp(X, Y: Integer);
begin
  PopUpAt(X, Y, Rect(0, 0, 0, 0));
end;

procedure TModernPopupMenu.PopUpBeside(const Anchor: TRect);
begin
  PopUpAt(Anchor.Right, Anchor.Top, Anchor);
end;

procedure TModernPopupMenu.SwitchMenuBranch(Step: Integer);
begin
end;

procedure TModernPopupMenu.OpenMenuBranch(Item: TMenuItem; X, Y: Integer; SelectFirst: Boolean);
var
  Alive: Boolean;
  Key: Word;
begin
  if FOpening or (Item = nil) or not Item.Enabled or not Item.Visible then Exit;
  if ActivePopupMenu = Self then Close;
  FBranch := Item;
  Item.FreeNotification(Self);
  Alive := True;
  FAlive := @Alive;
  FOpening := True;
  try
    if ActivePopupMenu <> nil then ActivePopupMenu.Close;
    if not Alive or (FBranch = nil) then Exit;
    SetPopupPoint(Point(X, Y));
    ReleaseCapture;
    if not Alive or (FBranch = nil) then Exit;
    DoPopup(Self);
    if not Alive or (FBranch = nil) then Exit;
    Item.Click;
    if not Alive or (FBranch = nil) or not Item.Visible or not Item.Enabled or
      (Item.Count = 0) then Exit;
    if not (PopupComponent is TCustomForm) then Exit;
    ShowLevel(X, Y, TCustomForm(PopupComponent), Rect(0, 0, 0, 0));
    if Alive and FCustomOpen and SelectFirst then
    begin
      Key := VK_HOME;
      KeyMenu(nil, Key, []);
    end;
  finally
    if Alive then
    begin
      FOpening := False;
      FAlive := nil;
      if not FCustomOpen then ClearEntries;
    end;
  end;
end;

procedure TModernPopupMenu.PopUpAt(X, Y: Integer; const Anchor: TRect);
var
  Alive, UseNative: Boolean;
  ParentForm: TCustomForm;
begin
  if FOpening or (ComponentState * [csDesigning, csDestroying, csLoading] <> []) then
    Exit;
  Alive    := True;
  FAlive   := @Alive;
  FOpening := True;
  try
    if ActivePopupMenu <> nil then
      ActivePopupMenu.Close;
    if not Alive then
      Exit;
    SetPopupPoint(Point(X, Y));
    ReleaseCapture;
    DoPopup(Self);
    if not Alive or (Items.Count = 0) then
      Exit;
    UseNative := OwnerDraw or IsRightToLeft;
    if UseNative then
    begin
      FSkipPopup := True;
      inherited PopUp(X, Y);
      Exit;
    end;
    ParentForm := Screen.ActiveCustomForm;
    if PopupComponent is TControl then
      ParentForm := GetParentForm(TControl(PopupComponent));
    ShowLevel(X, Y, ParentForm, Anchor);
  finally
    if Alive then
    begin
      FOpening := False;
      FAlive := nil;
    end;
  end;
end;

procedure TModernPopupMenu.ShowLevel(X, Y: Integer; ParentForm: TCustomForm;
  const Anchor: TRect);
var
  H, I, LeftSpace, RightSpace, Overlap, Margin: Integer;
  Alive: PBoolean;
  Branch: TMenuItem;
  Monitor: TMonitor;
  Work, Frame: TRect;
begin
  Alive := RootMenu.FAlive;
  Branch := LevelItems;
  I := 0;
  while I < Branch.Count do
  begin
    Branch[I].InitiateAction;
    if ((Alive <> nil) and not Alive^) or (LevelItems <> Branch) then
      Exit;
    Inc(I);
  end;
  if IsRectEmpty(Anchor) then
    Monitor := Screen.MonitorFromPoint(Point(X, Y))
  else
    Monitor := Screen.MonitorFromPoint(Point(Anchor.Right - 1, Anchor.Top));
  if Monitor = nil then
    Exit;
  Work := Monitor.WorkareaRect;
  if (Work.Right <= Work.Left) or (Work.Bottom <= Work.Top) then
    Exit;
  FPPI := Max(96, Monitor.PixelsPerInch);
  if FForm = nil then
  begin
    FForm    := TModernMenuPopupForm.CreateNew(Self);
    FForm.BorderStyle := bsNone;
    FForm.BorderIcons := [];
    FForm.PopupMode := pmExplicit;
    FForm.ShowInTaskBar := stNever;
    FForm.Scaled := False;
    FForm.AutoScroll := False;
    { The menu scrolls its entries directly and needs the full client area. }
    FForm.HorzScrollBar.Visible := False;
    FForm.VertScrollBar.Visible := False;
    FSurface := TPopupMenuSurface.Create(FForm);
    FSurface.Parent := FForm;
    FSurface.OnPaint := @PaintMenu;
    with TPopupMenuSurface(FSurface) do
    begin
      OnMouseMove  := @MovePointer;
      OnMouseLeave := @LeavePointer;
      OnMouseUp    := @ClickPointer;
      OnMouseWheel := @WheelMenu;
    end;
  end;
  FForm.PopupParent := ParentForm;
  FForm.SetBounds(X, Y, 1, 1);
  FForm.Font.Assign(FFont);
  FForm.Font.Height := MulDiv(FFont.Height, FPPI, Max(1, FFont.PixelsPerInch));
  FSurface.Font.Assign(FForm.Font);
  FSurface.Canvas.Font.Assign(FSurface.Font);
  BuildLayout(Work.Right - Work.Left);
  if Length(FEntries) = 0 then
    Exit;
  H := Min(FContentHeight, Work.Bottom - Work.Top);
  if not IsRectEmpty(Anchor) then
  begin
    Overlap := 0;
    if FParentMenu <> nil then Overlap := Scale(4);
    LeftSpace := Anchor.Left - Work.Left + Overlap;
    RightSpace := Work.Right - Anchor.Right + Overlap;
    X := Anchor.Right - Overlap;
    if (RightSpace < FWidth) and (LeftSpace > RightSpace) then
      X := Anchor.Left - FWidth + Overlap;
  end
  else
  case Alignment of
    paRight:
      Dec(X, FWidth);
    paCenter:
      Dec(X, FWidth div 2);
  end;
  if IsRectEmpty(Anchor) and (Y + H > Work.Bottom) and (Y - H >= Work.Top) then
    Dec(Y, H);
  X    := EnsureRange(X, Work.Left, Work.Right - FWidth);
  Y    := EnsureRange(Y, Work.Top, Work.Bottom - H);
  FHot := -1;
  FScroll := 0;
  Margin := FForm.ShadowMargin;
  Frame := Types.Bounds(X - Margin, Y - Margin, FWidth + 2 * Margin, H + 2 * Margin);
  FForm.BoundsRect := Frame;
  FSurface.SetBounds(Margin, Margin, FWidth, H);
  FForm.ConfigureMaterial(FSurface, UseTranslucentMaterial);
  FCustomOpen := True;
  if FParentMenu = nil then
  begin
    ActivePopupMenu := Self;
    if Assigned(OnMenuPopupHandler) then
      OnMenuPopupHandler(Self);
    if ((Alive <> nil) and not Alive^) or not FCustomOpen then
      Exit;
    InstallHooks;
  end;
  {$IFDEF LCLWin32}
  if RootMenu.FBranch <> nil then FForm.PrepareMainMenuFrame(Frame, Scale(16));
  if ((Alive <> nil) and not Alive^) or not FCustomOpen then Exit;
  {$ENDIF}
  FForm.Show;
  if ((Alive <> nil) and not Alive^) or not FCustomOpen then
    Exit;
  FForm.ApplyNativeFrame(Frame);
  FSurface.SetBounds(Margin, Margin, FForm.ClientWidth - 2 * Margin,
    FForm.ClientHeight - 2 * Margin);
  FSurface.Invalidate;
end;

initialization
  RegisterClass(TModernPopupMenu);

end.
