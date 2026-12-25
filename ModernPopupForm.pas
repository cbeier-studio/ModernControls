unit ModernPopupForm;

{$mode objfpc}{$H+}
{$IFDEF LCLCocoa}
{$modeswitch objectivec1}
{$modeswitch cblocks}
{$ENDIF}

interface

uses Classes, Forms, Types, Graphics, Controls, LCLType;

type
  TModernPopupForm = class(TForm)
  private
    FOnOutsideWheel: TNotifyEvent;
    FAnchorOrigin: TPoint;
    FWatchingWheel, FWheelCloseQueued: Boolean;
    procedure WatchOutsideWheel;
    procedure StopWatchingOutsideWheel;
    procedure CheckAnchor(Sender: TObject; var Done: Boolean);
    procedure UserInput(Sender: TObject; Msg: Cardinal);
    procedure QueueOutsideWheel;
    procedure DispatchOutsideWheel(Data: PtrInt);
  protected
    procedure DoShow; override;
    procedure DoHide; override;
    {$IF DEFINED(LCLWin32) or DEFINED(LCLCocoa)}
    procedure CreateWnd; override;
    {$ENDIF}
    {$IFDEF LCLWin32}
    procedure DestroyWnd; override;
    {$ENDIF}
  public
    destructor Destroy; override;
    procedure ApplyNativeFrame(const PopupBounds: Types.TRect); virtual;
    property OnOutsideWheel: TNotifyEvent read FOnOutsideWheel write FOnOutsideWheel;
  end;

  TModernMenuPopupForm = class(TModernPopupForm)
  private
    FMaterialView: Pointer;
    FMaterialActive: Boolean;
  protected
    {$IFDEF LCLCocoa}
    class procedure WSRegisterClass; override;
    procedure CreateWnd; override;
    procedure DestroyWnd; override;
    procedure EraseBackground(DC: HDC); override;
    {$ENDIF}
  public
    class function ShadowMargin: Integer; static;
    procedure ApplyNativeFrame(const PopupBounds: Types.TRect); override;
    procedure ConfigureMaterial(Surface: TWinControl; UseMaterial: Boolean);
    function PaintMaterialTint(Surface: TWinControl; Tint: TColor): Boolean;
  end;

procedure PaintMenuHighlight(C: TCanvas; const R: TRect; Color: TColor; Diameter: Integer);
{$IFDEF LCLWin32}
procedure StyleNativeMenuWindow(DC: LCLType.HDC; Border: TColor; Diameter: Integer);
{$ENDIF}

implementation

uses LMessages
  {$IFDEF LCLCocoa}, ModernButton{$ENDIF}
  {$IFDEF LCLCocoa}, CocoaAll, CocoaWSForms, CocoaWindows, CocoaPrivate, WSLCLClasses, MacOSAll{$ENDIF}
  {$IFDEF LCLWin32}, Windows, CommCtrl{$ENDIF};

procedure PaintMenuHighlight(C: TCanvas; const R: TRect; Color: TColor; Diameter: Integer);
begin
  C.Brush.Style := bsSolid;
  C.Brush.Color := Color;
  C.Pen.Color := Color;
  C.RoundRect(R.Left, R.Top, R.Right, R.Bottom, Diameter, Diameter);
end;

{$IFDEF LCLCocoa}
type
  TPopupScrollMonitor = reference to function(Event: NSEvent): NSEvent; cdecl; cblock;

  TMenuMaterialView = objcclass(NSVisualEffectView)
    function hitTest(Point: NSPoint): NSView; override;
  end;

  TMenuWindow = objcclass(TCocoaWindow)
    function canBecomeKeyWindow: LCLObjCBoolean; override;
    function canBecomeMainWindow: ObjCBOOL; override;
  end;

  TCocoaMenuPopupForm = class(TCocoaWSCustomForm)
    class function AllocWindowHandle: TCocoaWindow; override;
  end;

var
  WheelPopups: TFPList;
  WheelMonitor: id;

function MonitorPopupScroll(Event: NSEvent): NSEvent;
var
  I: Integer;
  Popup: TModernPopupForm;
begin
  Result := Event;
  for I := 0 to WheelPopups.Count - 1 do
  begin
    Popup := TModernPopupForm(WheelPopups[I]);
    if Popup.HandleAllocated and (NSView(Popup.Handle).window <> Event.window) then
      Popup.QueueOutsideWheel;
  end;
end;

procedure TModernPopupForm.CreateWnd;
var
  Window: NSWindow;
  Content: NSView;
begin
  inherited CreateWnd;
  Window := NSView(Handle).window;
  Window.setOpaque(False);
  Window.setBackgroundColor(NSColor.clearColor);
  Content := Window.contentView;
  Content.setWantsLayer(True);
  Content.layer.setCornerRadius(8);
  Content.layer.setMasksToBounds(True);
end;

function TMenuMaterialView.hitTest(Point: NSPoint): NSView;
begin
  Result := nil;
end;

function TMenuWindow.canBecomeKeyWindow: LCLObjCBoolean;
begin
  Result := False;
end;

function TMenuWindow.canBecomeMainWindow: ObjCBOOL;
begin
  Result := False;
end;

class function TCocoaMenuPopupForm.AllocWindowHandle: TCocoaWindow;
begin
  Result := TCocoaWindow(TMenuWindow.alloc);
end;

class procedure TModernMenuPopupForm.WSRegisterClass;
begin
  inherited WSRegisterClass;
  RegisterWSComponent(TModernMenuPopupForm, TCocoaMenuPopupForm);
end;

procedure TModernMenuPopupForm.CreateWnd;
var
  Window: NSWindow;
begin
  inherited CreateWnd;
  Window := NSView(Handle).window;
  Window.setHasShadow(False);
  NSView(Window.contentView).layer.setMasksToBounds(False);
  NSView(Window.contentView).layer.setCornerRadius(0);
  Window.setExcludedFromWindowsMenu(True);
  Window.setCollectionBehavior(Window.collectionBehavior or
    NSWindowCollectionBehaviorTransient or NSWindowCollectionBehaviorIgnoresCycle);
end;

procedure TModernMenuPopupForm.EraseBackground(DC: HDC);
begin
  // Keep the margin around the menu transparent.
end;

procedure TModernMenuPopupForm.DestroyWnd;
begin
  FMaterialView := nil;
  FMaterialActive := False;
  inherited DestroyWnd;
end;
{$ENDIF}

{$IFDEF LCLWin32}
function DwmSetWindowAttribute(Window: LCLType.HWND; Attribute: DWORD;
  Value: Pointer; ValueSize: DWORD): LongInt; stdcall;
  external 'dwmapi.dll' name 'DwmSetWindowAttribute';

function DwmGetWindowAttribute(Window: LCLType.HWND; Attribute: DWORD;
  Value: Pointer; ValueSize: DWORD): LongInt; stdcall;
  external 'dwmapi.dll' name 'DwmGetWindowAttribute';

function SetFrameAttribute(Window: Windows.HWND; Attribute, Value: DWORD): Boolean;
var
  Current: DWORD;
begin
  if (DwmGetWindowAttribute(Window, Attribute, @Current, SizeOf(Current)) = 0)
    and (Current = Value) then Exit(True);
  Result := DwmSetWindowAttribute(Window, Attribute, @Value, SizeOf(Value)) = 0;
end;

function RoundPopupWindow(Window: Windows.HWND): Boolean;
const
  WindowCornerPreference = 33;
  RoundSmall = 3;
begin
  Result := SetFrameAttribute(Window, WindowCornerPreference, RoundSmall);
end;

procedure StyleNativeMenuWindow(DC: LCLType.HDC; Border: TColor; Diameter: Integer);
const
  WindowBorderColor = 34;
var
  Window: Windows.HWND;
  NameBuffer: array[0..31] of WideChar;
  Bounds: Types.TRect;
  Clip, Current: Windows.HRGN;
begin
  // WM_DRAWITEM may also supply a memory DC or the form's DC.
  Window := Windows.WindowFromDC(DC);
  if (Window = 0) or
    (Windows.GetClassNameW(Window, @NameBuffer[0], Length(NameBuffer)) <> 6) or
    (WideString(PWideChar(@NameBuffer[0])) <> '#32768') then Exit;
  if RoundPopupWindow(Window) then
  begin
    SetFrameAttribute(Window, WindowBorderColor, Graphics.ColorToRGB(Border));
    Exit;
  end;
  // Older Windows versions lack the DWM corner preference.
  if not Windows.GetWindowRect(Window, Bounds) then Exit;
  Clip := Windows.CreateRoundRectRgn(0, 0, Bounds.Right - Bounds.Left + 1,
    Bounds.Bottom - Bounds.Top + 1, Diameter, Diameter);
  if Clip = 0 then Exit;
  Current := Windows.CreateRectRgn(0, 0, 0, 0);
  try
    if (Current <> 0) and (Windows.GetWindowRgn(Window, Current) <> 0)
      and Windows.EqualRgn(Current, Clip) then Exit;
    // On success Windows owns the region. Avoid recursive painting.
    if Windows.SetWindowRgn(Window, Clip, False) <> 0 then Clip := 0;
  finally
    if Current <> 0 then Windows.DeleteObject(Current);
    if Clip <> 0 then Windows.DeleteObject(Clip);
  end;
end;

function PopupSubclass(Window: Windows.HWND; Msg: Windows.UINT;
  WParam: Windows.WPARAM; LParam: Windows.LPARAM;
  SubclassID: Windows.UINT_PTR; Data: Windows.DWORD_PTR): Windows.LRESULT; stdcall;
begin
  case Msg of
    Windows.WM_NCCALCSIZE: Exit(0);
    Windows.WM_GETMINMAXINFO:
      begin
        Result := CommCtrl.DefSubclassProc(Window, Msg, WParam, LParam);
        { WS_THICKFRAME supplies the shadow but also brings a native
          minimum tracking size that can widen a short drop-down. }
        Windows.PMinMaxInfo(LParam)^.ptMinTrackSize.X := 1;
        Windows.PMinMaxInfo(LParam)^.ptMinTrackSize.Y := 1;
        Exit;
      end;
    Windows.WM_NCHITTEST:
      begin
        Result := CommCtrl.DefSubclassProc(Window, Msg, WParam, LParam);
        if Result in [HTLEFT, HTRIGHT, HTTOP, HTTOPLEFT, HTTOPRIGHT,
          HTBOTTOM, HTBOTTOMLEFT, HTBOTTOMRIGHT, HTCAPTION] then
          Result := HTCLIENT;
        Exit;
      end;
    Windows.WM_SYSCOMMAND:
      if ((WParam and $FFF0) = SC_SIZE) or
        ((WParam and $FFF0) = SC_MOVE) then Exit(0);
  end;
  Result := CommCtrl.DefSubclassProc(Window, Msg, WParam, LParam);
end;

procedure TModernPopupForm.CreateWnd;
var
  Style: LongInt;
begin
  inherited CreateWnd;
  if not CommCtrl.SetWindowSubclass(Handle, @PopupSubclass, 1, 0) then Exit;
  Style := Windows.GetWindowLong(Handle, GWL_STYLE);
  Windows.SetWindowLong(Handle, GWL_STYLE, Style or WS_THICKFRAME);
  RoundPopupWindow(Handle);
  Windows.SetWindowPos(Handle, 0, 0, 0, 0, 0,
    SWP_FRAMECHANGED or SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE);
end;

procedure TModernPopupForm.DestroyWnd;
begin
  CommCtrl.RemoveWindowSubclass(Handle, @PopupSubclass, 1);
  inherited DestroyWnd;
end;

{$ENDIF}

class function TModernMenuPopupForm.ShadowMargin: Integer;
begin
  {$IFDEF LCLCocoa}
  Result := 10;
  {$ELSE}
  Result := 0;
  {$ENDIF}
end;

procedure TModernMenuPopupForm.ApplyNativeFrame(const PopupBounds: Types.TRect);
{$IFDEF LCLCocoa}
var
  Content: NSView;
  Path: CGPathRef;
  Margin: Integer;
{$ENDIF}
begin
  {$IFDEF LCLCocoa}
  Content := NSView(Handle).window.contentView;
  Margin := ShadowMargin;
  Path := CGPathCreateWithRoundedRect(
    CGRectMake(Margin, Margin, PopupBounds.Width - 2 * Margin,
      PopupBounds.Height - 2 * Margin), 6, 6, nil);
  try
    Content.layer.setShadowPath(Path);
  finally
    CGPathRelease(Path);
  end;
  Content.layer.setShadowOpacity(0.22);
  Content.layer.setShadowRadius(3);
  Content.layer.setShadowOffset(CGSizeMake(0, -2));
  {$ELSE}
  inherited ApplyNativeFrame(PopupBounds);
  {$ENDIF}
end;

procedure TModernMenuPopupForm.ConfigureMaterial(Surface: TWinControl; UseMaterial: Boolean);
{$IFDEF LCLCocoa}
const
  MenuMaterial = 5; // NSVisualEffectMaterialMenu, macOS 10.11.
var
  View, Container: NSView;
  Material: TMenuMaterialView;
{$ENDIF}
begin
  FMaterialActive := False;
  {$IFDEF LCLCocoa}
  View := NSView(Surface.Handle);
  View.setWantsLayer(True);
  View.layer.setCornerRadius(6);
  View.layer.setMasksToBounds(True);
  if UseMaterial and (FMaterialView = nil) then
  begin
    Container := View.superview;
    if Container <> nil then
    begin
      Material := TMenuMaterialView(TMenuMaterialView.alloc.initWithFrame(View.frame));
      Material.setMaterial(MenuMaterial);
      Material.setBlendingMode(NSVisualEffectBlendingModeBehindWindow);
      Material.setState(NSVisualEffectStateActive);
      Material.setWantsLayer(True);
      Material.layer.setCornerRadius(6);
      Material.layer.setMasksToBounds(True);
      Container.addSubview_positioned_relativeTo(Material, NSWindowBelow, View);
      FMaterialView := Pointer(Material);
      Material.release;
      PrepareModernAlphaWindow(Surface);
    end;
  end;
  FMaterialActive := UseMaterial and (FMaterialView <> nil);
  if FMaterialView <> nil then
  begin
    NSView(FMaterialView).setFrame(View.frame);
    NSView(FMaterialView).setHidden(not FMaterialActive);
  end;
  {$ENDIF}
end;

function TModernMenuPopupForm.PaintMaterialTint(Surface: TWinControl; Tint: TColor): Boolean;
{$IFDEF LCLCocoa}
var
  RGB: TColor;
{$ENDIF}
begin
  Result := FMaterialActive;
  {$IFDEF LCLCocoa}
  if Result then
  begin
    ClearModernAlphaWindow(Surface);
    RGB := ColorToRGB(Tint);
    NSColor.colorWithCalibratedRed_green_blue_alpha(
      (RGB and $FF) / 255, ((RGB shr 8) and $FF) / 255,
      ((RGB shr 16) and $FF) / 255, 0.75).set_;
    NSRectFillUsingOperation(NSMakeRect(0, 0, Surface.ClientWidth, Surface.ClientHeight),
      NSCompositeSourceOver);
  end;
  {$ENDIF}
end;

procedure TModernPopupForm.WatchOutsideWheel;
{$IFDEF LCLCocoa}
var
  ScrollHandler: TPopupScrollMonitor;
{$ENDIF}
begin
  if FWatchingWheel or not Assigned(FOnOutsideWheel) then Exit;
  FWatchingWheel := True;
  if Owner is TControl then
  begin
    FAnchorOrigin := TControl(Owner).ClientToScreen(Types.Point(0, 0));
    Application.AddOnIdleHandler(@CheckAnchor);
  end;
  {$IFDEF LCLCocoa}
  if WheelPopups = nil then
  begin
    ScrollHandler := @MonitorPopupScroll;
    WheelMonitor := NSEvent.addLocalMonitorForEventsMatchingMask_handler(
      NSScrollWheelMask, OpaqueCBlock(ScrollHandler));
    if WheelMonitor <> nil then WheelPopups := TFPList.Create;
  end;
  if WheelPopups <> nil then
  begin
    WheelPopups.Add(Self);
    Exit;
  end;
  {$ENDIF}
  Application.AddOnUserInputHandler(@UserInput);
end;

procedure TModernPopupForm.StopWatchingOutsideWheel;
begin
  if not FWatchingWheel then Exit;
  FWatchingWheel := False;
  if Owner is TControl then Application.RemoveOnIdleHandler(@CheckAnchor);
  if FWheelCloseQueued then
  begin
    FWheelCloseQueued := False;
    Application.RemoveAsyncCalls(Self);
  end;
  {$IFDEF LCLCocoa}
  if (WheelPopups <> nil) and (WheelPopups.Remove(Self) >= 0) then
  begin
    if WheelPopups.Count = 0 then
    begin
      NSEvent.removeMonitor(WheelMonitor);
      WheelMonitor := nil;
      WheelPopups.Free;
      WheelPopups := nil;
    end;
    Exit;
  end;
  {$ENDIF}
  Application.RemoveOnUserInputHandler(@UserInput);
end;

procedure TModernPopupForm.DoShow;
begin
  WatchOutsideWheel;
  inherited DoShow;
end;

procedure TModernPopupForm.DoHide;
begin
  StopWatchingOutsideWheel;
  inherited DoHide;
end;

destructor TModernPopupForm.Destroy;
begin
  StopWatchingOutsideWheel;
  inherited Destroy;
end;

procedure TModernPopupForm.CheckAnchor(Sender: TObject; var Done: Boolean);
var
  Anchor: TControl;
  Origin: TPoint;
begin
  Anchor := TControl(Owner);
  Origin := Anchor.ClientToScreen(Types.Point(0, 0));
  if not Anchor.IsVisible or (Origin.X <> FAnchorOrigin.X) or
    (Origin.Y <> FAnchorOrigin.Y) then
    QueueOutsideWheel;
end;

procedure TModernPopupForm.UserInput(Sender: TObject; Msg: Cardinal);
begin
  if (Msg <> LM_MOUSEWHEEL) and (Msg <> LM_MOUSEHWHEEL) then Exit;
  if (Sender is TControl) and ContainsControl(TControl(Sender)) then Exit;
  QueueOutsideWheel;
end;

procedure TModernPopupForm.QueueOutsideWheel;
begin
  if FWheelCloseQueued or not Visible then Exit;
  FWheelCloseQueued := True;
  { Let the current input or layout pass finish before dismissing the popup. }
  Application.QueueAsyncCall(@DispatchOutsideWheel, 0);
end;

procedure TModernPopupForm.DispatchOutsideWheel(Data: PtrInt);
begin
  FWheelCloseQueued := False;
  if Visible and Assigned(FOnOutsideWheel) then FOnOutsideWheel(Self);
end;

procedure TModernPopupForm.ApplyNativeFrame(const PopupBounds: Types.TRect);
begin
  {$IFDEF LCLWin32}
  { The LCL includes native frame extents in the requested window size. }
  Windows.SetWindowPos(Handle, 0, PopupBounds.Left, PopupBounds.Top,
    PopupBounds.Right - PopupBounds.Left, PopupBounds.Bottom - PopupBounds.Top,
    SWP_NOZORDER or SWP_NOACTIVATE);
{$ENDIF}
  {$IFDEF LCLCocoa}
  NSView(Handle).window.setHasShadow(True);
  NSView(Handle).window.invalidateShadow;
{$ENDIF}
end;

end.
