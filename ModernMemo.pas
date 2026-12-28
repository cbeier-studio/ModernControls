unit ModernMemo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Controls, Graphics, StdCtrls, Forms, LCLType,
  LMessages, LCLIntf, LazUTF8, Clipbrd, ModernEdit, ModernEditUnicode, ModernThemeManager, ModernScrollBar;

type
  TModernMemo = class(TCustomControl)
  private
  type
    TVisualLine = record
      First, Last: Integer;
      Display: string;
      Edges: array of Integer;
    end;

    TSnapshot = record
      Value: string;
      Anchor, Caret: Integer;
    end;
    THistory = array of TSnapshot;
  private
    FThemeBinding: TModernControlTheme;
    FValue: string;
    FLines: TStringList;
    FSyncingLines: Boolean;
    FBoundaries: TModernGraphemeBoundaries;
    FRows: array of TVisualLine;
    FMinLines, FMaxLines: Integer;
    FAutoHeight, FUpdatingHeight: Boolean;
    FPendingCaretReveal: Boolean;
    FUpdatingScroll, FRevealOnPaint, FLayoutValid, FWordWrap, FDragging, FReadOnly, FWantTabs: Boolean;
    FWantReturns: Boolean;
    FRoundedCorners: Boolean;
    FCornerRadius: Integer;
    FPadding: TModernEditPadding;
    FScroll, FHorzScroll: TModernScrollBar;
    FScrollBars: TScrollStyle;
    FHorzScrollNeeded: Boolean;
    FLayoutWidth: Integer;
    FScrollNeeded: Boolean;
    FTop, FLeft, FLineHeight, FMaxLength, FAnchor, FCaret: Integer;
    FPreferredX, FPreferredRow: Integer;
    FBorderColor, FFocusColor, FSelectionColor, FSelectionTextColor: TColor;
    FOnChange: TNotifyEvent;
    FUndo, FRedo: THistory;
    FUseLocalThemeBackgroundColor: Boolean;
    procedure SetScrollBars(Value: TScrollStyle);
    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    procedure SetUseLocalThemeBackgroundColor(AValue: Boolean);
    procedure LinesChanged(Sender: TObject);
    procedure SyncLines;
    procedure SetLines(AValue: TStrings);
    function GetLines: TStrings;
    procedure SetPadding(AValue: TModernEditPadding);
    procedure SetWordWrap(AValue: Boolean);
    procedure SetReadOnly(AValue: Boolean);
    procedure SetMaxLength(AValue: Integer);
    procedure SetVisualColor(Index: Integer; AValue: TColor);
    procedure LayoutChanged(Sender: TObject);
    procedure ScrollChanged(Sender: TObject);
    procedure UpdateScroll;
    procedure SetScrollBarVisible(Bar: TModernScrollBar; Value: Boolean);
    {$IFDEF LCLCocoa}
    procedure RepaintAfterScrollBarHide(Data: PtrInt);
    {$ENDIF}
    function TextArea: TRect;
    function EffectiveCornerRadius: Integer;
    procedure SetRoundedCorners(Value: Boolean);
    procedure SetCornerRadius(Value: Integer);
    procedure SetMinLines(Value: Integer);
    procedure SetMaxLines(Value: Integer);
    procedure SetAutoHeight(Value: Boolean);
    procedure UpdateAutoHeight;
    procedure BuildLayout;
    procedure AddRow(var ACount: Integer; AFirst, ALast: Integer; const ADisplay: string;
      const AEdges: array of Integer);
    function RowAt(APosition: Integer): Integer;
    function NearestEdge(ARow, AX: Integer): Integer;
    procedure MoveCaret(APosition: Integer; AExtend: Boolean; ARow: Integer = -1);
    procedure RevealCaret;
    function GetCaretPos: TPoint;
    procedure SetCaretPos(const AValue: TPoint);
    function GetSelStart: Integer;
    function GetSelLength: Integer;
    function GetSelText: string;
    procedure SetSelStart(AValue: Integer);
    procedure SetSelLength(AValue: Integer);
    procedure InsertTypedKey(const Value: TUTF8Char);
    procedure SetSelText(const AValue: string);
    procedure ReplaceRange(AStart, ALength: Integer; const AValue: string);
    procedure ApplyValue(const AValue: string; AAnchor, ACaret: Integer; AFromLines: Boolean = False);
    procedure PushHistory(var AHistory: THistory);
    procedure RestoreHistory(var ASource, ADestination: THistory);
    procedure CMWantSpecialKey(var Message: TCMWantSpecialKey); message CM_WANTSPECIALKEY;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    function CanChangeText(Interactive: Boolean): Boolean; virtual;
    procedure ValueChanged; virtual;
    function RealGetText: TCaption; override;
    procedure RealSetText(const AValue: TCaption); override;
    procedure SetColor(Value: TColor); override;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure Paint; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure Resize; override;
    procedure FontChanged(Sender: TObject); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure EditingDone; override;
    procedure SelectAll;
    procedure CopyToClipboard;
    procedure CutToClipboard;
    procedure PasteFromClipboard;
    procedure Undo;
    procedure Redo;
    procedure ClearUndo;
    property Text;
    procedure ScrollToEnd;
    property CaretPos: TPoint read GetCaretPos write SetCaretPos;
    property SelStart: Integer read GetSelStart write SetSelStart;
    property SelLength: Integer read GetSelLength write SetSelLength;
    property SelText: string read GetSelText write SetSelText;
  published
    property UseLocalThemeBackgroundColor: Boolean read FUseLocalThemeBackgroundColor
      write SetUseLocalThemeBackgroundColor;
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property AccessibleName;
    property AccessibleDescription;
    property Align;
    property Anchors;
    property BorderSpacing;
    property Color default clWindow;
    property Constraints;
    property Enabled;
    property Font;
    property ParentFont;
    property PopupMenu;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property Lines: TStrings read GetLines write SetLines;
    property MinLines: Integer read FMinLines write SetMinLines default 0;
    property MaxLines: Integer read FMaxLines write SetMaxLines default 0;
    property AutoHeight: Boolean read FAutoHeight write SetAutoHeight default False;
    property ScrollBars: TScrollStyle read FScrollBars write SetScrollBars default ssAutoVertical;
    property WordWrap: Boolean read FWordWrap write SetWordWrap default True;
    property ReadOnly: Boolean read FReadOnly write SetReadOnly default False;
    property WantReturns: Boolean read FWantReturns write FWantReturns default True;
    property WantTabs: Boolean read FWantTabs write FWantTabs default False;
    property MaxLength: Integer read FMaxLength write SetMaxLength default 0;
    property Padding: TModernEditPadding read FPadding write SetPadding;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property BorderColor: TColor index 0 read FBorderColor write SetVisualColor default clBtnShadow;
    property FocusColor: TColor index 1 read FFocusColor write SetVisualColor default clHighlight;
    property SelectionColor: TColor index 2 read FSelectionColor write SetVisualColor default clHighlight;
    property SelectionTextColor: TColor index 3 read FSelectionTextColor write SetVisualColor default clHighlightText;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyUp;
    property OnUTF8KeyPress;
    property OnClick;
    property OnDblClick;
    property OnContextPopup;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnResize;
    property OnChangeBounds;
    property OnEditingDone;
    property OnKeyPress;
  end;

implementation

uses ModernButton, ModernComponentGuard;

function TModernMemo.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernMemo.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
  if FScroll <> nil then FScroll.ThemeManager := AValue;
  if FHorzScroll <> nil then FHorzScroll.ThemeManager := AValue;
end;

function NormalizeLines(const AValue: string): string;
begin
  Result := StringReplace(AValue, #13#10, #10, [rfReplaceAll]);
  Result := StringReplace(Result, #13, #10, [rfReplaceAll]);
end;

constructor TModernMemo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FLines  := TStringList.Create;
  FLines.LineBreak := #10;
  FLines.OnChange := @LinesChanged;
  FBoundaries := ModernGraphemeBoundaries('');
  FPadding := TModernEditPadding.Create(@LayoutChanged);
  FWordWrap := True;
  FWantReturns := True;
  FRoundedCorners := True;
  FPreferredX := -1;
  FPreferredRow := -1;
  FBorderColor := clBtnShadow;
  FCornerRadius := 4;
  FFocusColor := clHighlight;
  FSelectionColor := clHighlight;
  FSelectionTextColor := clHighlightText;
  FScroll := TModernScrollBar.Create(Self);
  FScroll.Kind := sbVertical;
  { The designer must also honor the visibility of this internal child. }
  FScroll.ControlStyle := FScroll.ControlStyle + [csNoDesignVisible];
  FScroll.TabStop := False;
  FScroll.Visible := False;
  FScroll.OnChange := @ScrollChanged;
  FScroll.Parent := Self;
  FScrollBars := ssAutoVertical;
  FHorzScroll := TModernScrollBar.Create(Self);
  FHorzScroll.Kind := sbHorizontal;
  FHorzScroll.ControlStyle := FHorzScroll.ControlStyle + [csNoDesignVisible];
  FHorzScroll.TabStop := False;
  FHorzScroll.Visible := False;
  FHorzScroll.OnChange := @ScrollChanged;
  FHorzScroll.Parent := Self;
  Color   := clWindow;
  TabStop := True;
  Cursor  := crIBeam;
  AccessibleRole := larTextEditorMultiline;
  SetInitialBounds(0, 0, 240, 64);
end;

destructor TModernMemo.Destroy;
begin
  {$IFDEF LCLCocoa}
  Application.RemoveAsyncCalls(Self);
  {$ENDIF}
  FreeAndNil(FHorzScroll);
  FreeAndNil(FScroll);
  FreeAndNil(FPadding);
  FreeAndNil(FLines);
  inherited Destroy;
end;

procedure TModernMemo.GetChildren(Proc: TGetChildProc; Root: TComponent);
begin
  { The scrollbar is created by the control. }
end;

function TModernMemo.RealGetText: TCaption;
begin
  Result := FValue;
end;

procedure TModernMemo.RealSetText(const AValue: TCaption);
var
  Value: string;
begin
  Value := NormalizeLines(AValue);
  if (Value = FValue) or not CanChangeText(False) then
    Exit;
  ClearUndo;
  ApplyValue(Value, 0, 0);
end;

function TModernMemo.GetLines: TStrings;
begin
  Result := FLines;
end;

procedure TModernMemo.SetLines(AValue: TStrings);
begin
  FLines.Assign(AValue);
end;

procedure TModernMemo.LinesChanged(Sender: TObject);
var
  Value: string;
begin
  if FSyncingLines then
    Exit;
  Value := FLines.Text;
  if (FLines.Count > 0) and FLines.TrailingLineBreak then
    SetLength(Value, Length(Value) - Length(FLines.LineBreak));
  Value := NormalizeLines(Value);
  if Value = FValue then
    Exit;
  if not CanChangeText(False) then
  begin
    SyncLines;
    Exit;
  end;
  ClearUndo;
  ApplyValue(Value, 0, 0, True);
end;

procedure TModernMemo.ApplyValue(const AValue: string; AAnchor, ACaret: Integer; AFromLines: Boolean);
var
  HasChanged: Boolean;
begin
  HasChanged := AValue <> FValue;
  FValue := AValue;
  FPendingCaretReveal := False;
  if HasChanged then
    FBoundaries := ModernGraphemeBoundaries(FValue);
  FAnchor := FBoundaries[ModernBoundaryIndex(FBoundaries, AAnchor, False)];
  FCaret  := FBoundaries[ModernBoundaryIndex(FBoundaries, ACaret, True)];
  if AAnchor = ACaret then
    FAnchor     := FCaret;
  FPreferredX   := -1;
  FPreferredRow := -1;
  FLayoutValid  := False;
  if HasChanged and not AFromLines then
    SyncLines;
  UpdateAutoHeight;
  RevealCaret;
  Invalidate;
  if HasChanged and not (csLoading in ComponentState) then
    ValueChanged;
end;

function TModernMemo.CanChangeText(Interactive: Boolean): Boolean;
begin
  Result := True;
end;

procedure TModernMemo.ValueChanged;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TModernMemo.SyncLines;
var
  First, I: Integer;
begin
  FSyncingLines := True;
  FLines.BeginUpdate;
  try
    FLines.Clear;
    First := 1;
    if FValue <> '' then
      for I := 1 to Length(FValue) + 1 do
        if (I > Length(FValue)) or (FValue[I] = #10) then
        begin
          FLines.Add(Copy(FValue, First, I - First));
          First := I + 1;
        end;
  finally
    try
      FLines.EndUpdate;
    finally
      FSyncingLines := False;
    end;
  end;
end;

procedure TModernMemo.SetPadding(AValue: TModernEditPadding);
begin
  FPadding.Assign(AValue);
end;

procedure TModernMemo.SetScrollBars(Value: TScrollStyle);
begin
  if FScrollBars = Value then
    Exit;
  FScrollBars := Value;
  if not (Value in [ssHorizontal, ssBoth, ssAutoHorizontal, ssAutoBoth]) then
    SetScrollBarVisible(FHorzScroll, False);
  if not (Value in [ssVertical, ssBoth, ssAutoVertical, ssAutoBoth]) then
    SetScrollBarVisible(FScroll, False);
  LayoutChanged(Self);
end;

procedure TModernMemo.SetWordWrap(AValue: Boolean);
begin
  if FWordWrap = AValue then
    Exit;
  FWordWrap := AValue;
  if FWordWrap then SetScrollBarVisible(FHorzScroll, False);
  FLeft     := 0;
  LayoutChanged(Self);
end;

procedure TModernMemo.SetReadOnly(AValue: Boolean);
begin
  if FReadOnly = AValue then
    Exit;
  FReadOnly := AValue;
  Invalidate;
end;

procedure TModernMemo.SetMaxLength(AValue: Integer);
begin
  FMaxLength := Max(0, AValue);
end;

procedure TModernMemo.SetVisualColor(Index: Integer; AValue: TColor);
begin
  case Index of
    0:
      FBorderColor    := AValue;
    1:
      FFocusColor     := AValue;
    2:
      FSelectionColor := AValue;
    3:
      FSelectionTextColor := AValue;
  end;
  Invalidate;
end;

procedure TModernMemo.LayoutChanged(Sender: TObject);
begin
  FLayoutValid   := False;
  FPreferredRow  := -1;
  FPreferredX    := -1;
  FRevealOnPaint := True;
  UpdateAutoHeight;
  Invalidate;
end;

procedure TModernMemo.Resize;
begin
  inherited Resize;
  LayoutChanged(Self);
end;

procedure TModernMemo.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  LayoutChanged(Self);
end;

procedure TModernMemo.SetRoundedCorners(Value: Boolean);
begin
  if FRoundedCorners = Value then
    Exit;
  FRoundedCorners := Value;
  LayoutChanged(Self);
end;

procedure TModernMemo.SetCornerRadius(Value: Integer);
begin
  Value := Max(0, Value);
  if FCornerRadius = Value then
    Exit;
  FCornerRadius := Value;
  if FRoundedCorners then
    LayoutChanged(Self);
end;

function TModernMemo.EffectiveCornerRadius: Integer;
var
  Limit: Integer;
begin
  if not FRoundedCorners then
    Exit(0);
  Limit  := Min(ClientWidth, ClientHeight) div 2;
  Result := Min(Limit, Scale96ToFont(Min(FCornerRadius, Max(ClientWidth, ClientHeight))));
end;

function TModernMemo.TextArea: TRect;
var
  DPI, Inset: Integer;
begin
  DPI    := Max(1, Font.PixelsPerInch);
  Inset  := EffectiveCornerRadius;
  Result := Rect(Max(Inset, 1 + MulDiv(FPadding.Left, DPI, 96)), Max(Inset, 1 + MulDiv(FPadding.Top, DPI, 96)),
    ClientWidth - Max(Inset, 1 + MulDiv(FPadding.Right, DPI, 96)), ClientHeight -
    Max(Inset, 1 + MulDiv(FPadding.Bottom, DPI, 96)));
  if FScrollNeeded then
    Dec(Result.Right, FScroll.Width);
  if FHorzScrollNeeded then
    Dec(Result.Bottom, FHorzScroll.Height);
  Result.Right  := Max(Result.Left, Result.Right);
  Result.Bottom := Max(Result.Top, Result.Bottom);
end;

procedure TModernMemo.AddRow(var ACount: Integer; AFirst, ALast: Integer; const ADisplay: string;
  const AEdges: array of Integer);
var
  I: Integer;
begin
  if ACount = Length(FRows) then
    SetLength(FRows, Max(16, ACount * 2));
  with FRows[ACount] do
  begin
    First   := AFirst;
    Last    := ALast;
    Display := ADisplay;
    SetLength(Edges, Length(AEdges));
    for I := 0 to High(AEdges) do
      Edges[I] := AEdges[I];
  end;
  Inc(ACount);
end;

procedure TModernMemo.BuildLayout;
var
  Area: TRect;
  RowCount, First, I, W, BytePosition, ByteCount, BreakByte, BreakAt: Integer;
  BarsAdded: Boolean;
  Display, Part: string;
  NextByte: PChar;
  Edges, DisplayEnds: array of Integer;
begin
  if FLayoutValid then
    Exit;
  Canvas.Font.Assign(Font);
  FLineHeight   := Max(1, Canvas.TextHeight('Mg'));
  FScroll.Width := Min(Max(12, MulDiv(16, Font.PixelsPerInch, 96)), Max(1, ClientWidth -
    2 * Max(1, EffectiveCornerRadius)));
  FHorzScroll.Height := Min(Max(12, MulDiv(16, Font.PixelsPerInch, 96)), Max(1, ClientHeight -
    2 * Max(1, EffectiveCornerRadius)));
  if FAutoHeight then FHorzScroll.Height := Max(12, MulDiv(16, Font.PixelsPerInch, 96));
  FScrollNeeded := FScrollBars in [ssVertical, ssBoth];
  FHorzScrollNeeded := not FWordWrap and (FScrollBars in [ssHorizontal, ssBoth]);
  repeat
    Area := TextArea;
    RowCount := 0;
    First := 0;
    I := 0;
    BytePosition := 1;
    BreakByte := 1;
    BreakAt := 0;
    Display := '';
    SetLength(Edges, Length(FBoundaries));
    SetLength(DisplayEnds, Length(FBoundaries));
    Edges[0] := 0;
    DisplayEnds[0] := 0;
    while I < High(FBoundaries) do
    begin
      if FValue[BytePosition] = #10 then
      begin
        AddRow(RowCount, First, I, Display, Slice(Edges, I - First + 1));
        Inc(I);
        Inc(BytePosition);
        First     := I;
        BreakByte := BytePosition;
        BreakAt   := First;
        Display   := '';
        Continue;
      end;

      NextByte := UTF8CodepointStart(@FValue[BytePosition], Length(FValue) - BytePosition +
        1, FBoundaries[I + 1] - FBoundaries[I]);
      if NextByte = nil then
        ByteCount := Length(FValue) - BytePosition + 1
      else
        ByteCount := NextByte - @FValue[BytePosition];
      Part := Copy(FValue, BytePosition, ByteCount);
      if Part = #9 then
        Part := '    ';
      W      := Canvas.TextWidth(Display + Part);
      if FWordWrap and (I > First) and (W >= Area.Right - Area.Left) then
      begin
        if BreakAt > First then
        begin
          I := BreakAt;
          BytePosition := BreakByte;
          SetLength(Display, DisplayEnds[I - First]);
        end;
        AddRow(RowCount, First, I, Display, Slice(Edges, I - First + 1));
        First   := I;
        BreakAt := First;
        Display := '';
        Continue;
      end;
      Display += Part;
      Inc(I);
      Inc(BytePosition, ByteCount);
      Edges[I - First] := W;
      DisplayEnds[I - First] := Length(Display);
      if Part = ' ' then
      begin
        BreakAt   := I;
        BreakByte := BytePosition;
      end;
    end;
    AddRow(RowCount, First, I, Display, Slice(Edges, I - First + 1));
    FLayoutWidth := 0;
    for I := 0 to RowCount - 1 do
      FLayoutWidth := Max(FLayoutWidth, FRows[I].Edges[High(FRows[I].Edges)]);
    BarsAdded := False;
    if not FScrollNeeded and (FScrollBars in [ssAutoVertical, ssAutoBoth]) and
      ((FAutoHeight and (FMaxLines > 0) and (RowCount > Max(FMinLines, FMaxLines))) or
      (not FAutoHeight and (RowCount * FLineHeight > Area.Bottom - Area.Top))) and
      (ClientWidth > FScroll.Width + 2) then
    begin
      FScrollNeeded := True;
      BarsAdded := True;
    end;
    if not FWordWrap and not FHorzScrollNeeded and
      (FScrollBars in [ssAutoHorizontal, ssAutoBoth]) and
      (FLayoutWidth > Area.Right - Area.Left) and (FAutoHeight or (ClientHeight > FHorzScroll.Height + 2)) then
    begin
      FHorzScrollNeeded := True;
      BarsAdded := True;
    end;
  until not BarsAdded;
  SetLength(FRows, RowCount);
  FLayoutValid := True;
  UpdateScroll;
end;

procedure TModernMemo.UpdateScroll;
var
  Area: TRect;
  Page, LastTop, Inset, WidthPage, LastLeft, VWidth, HHeight: Integer;
begin
  Area := TextArea;
  Page := Max(1, (Area.Bottom - Area.Top) div FLineHeight);
  LastTop := Max(0, Length(FRows) - Page);
  FTop := EnsureRange(FTop, 0, LastTop);
  WidthPage := Max(1, Area.Right - Area.Left);
  LastLeft := Max(0, FLayoutWidth - WidthPage + 1);
  FLeft := EnsureRange(FLeft, 0, LastLeft);
  Inset := Max(1, EffectiveCornerRadius);
  VWidth := 0;
  HHeight := 0;
  if FScrollNeeded then
    VWidth := FScroll.Width;
  if FHorzScrollNeeded then
    HHeight := FHorzScroll.Height;

  FUpdatingScroll := True;
  try
    if FScrollNeeded then
    begin
      FScroll.SetBounds(Max(Inset, ClientWidth - VWidth - Inset), Inset,
        VWidth, Max(0, ClientHeight - 2 * Inset - HHeight));
      FScroll.SetParams(FTop, 0, Max(0, High(FRows)), Page);
      FScroll.LargeChange := Page;
    end;
    if FHorzScrollNeeded then
    begin
      FHorzScroll.SetBounds(Inset, Max(Inset, ClientHeight - HHeight - Inset),
        Max(0, ClientWidth - 2 * Inset - VWidth), HHeight);
      FHorzScroll.SetParams(FLeft, 0, FLayoutWidth, WidthPage);
      FHorzScroll.LargeChange := WidthPage;
    end;
    SetScrollBarVisible(FScroll, FScrollNeeded);
    SetScrollBarVisible(FHorzScroll, FHorzScrollNeeded);
  finally
    FUpdatingScroll := False;
  end;
end;

procedure TModernMemo.SetScrollBarVisible(Bar: TModernScrollBar; Value: Boolean);
begin
  if (Bar = nil) or (Bar.Visible = Value) then Exit;
  Bar.Visible := Value;
  {$IFDEF LCLCocoa}
  // The active paint clip can still exclude the old child view.
  if not Value and HandleAllocated then
    Application.QueueAsyncCall(@RepaintAfterScrollBarHide, 0);
  {$ENDIF}
end;

{$IFDEF LCLCocoa}
procedure TModernMemo.RepaintAfterScrollBarHide(Data: PtrInt);
begin
  Invalidate;
end;
{$ENDIF}

procedure TModernMemo.ScrollChanged(Sender: TObject);
begin
  if FUpdatingScroll or not FLayoutValid then
    Exit;
  if Sender = FHorzScroll then
    FLeft := FHorzScroll.Position
  else
    FTop := FScroll.Position;
  UpdateScroll;
  Invalidate;
end;

function TModernMemo.RowAt(APosition: Integer): Integer;
var
  L, R, M: Integer;
begin
  if (FPreferredRow >= 0) and (FPreferredRow <= High(FRows)) and (APosition >= FRows[FPreferredRow].First) and
    (APosition <= FRows[FPreferredRow].Last) then
    Exit(FPreferredRow);
  L := 0;
  R := High(FRows);
  while L < R do
  begin
    M := (L + R + 1) div 2;
    if FRows[M].First <= APosition then
      L := M
    else
      R := M - 1;
  end;
  Result := L;
end;

function TModernMemo.NearestEdge(ARow, AX: Integer): Integer;
var
  I: Integer;
begin
  with FRows[ARow] do
  begin
    for I := 0 to High(Edges) - 1 do
      if AX < (Edges[I] + Edges[I + 1]) div 2 then
        Exit(First + I);
    Result := Last;
  end;
end;

procedure TModernMemo.RevealCaret;
var
  Area: TRect;
  Position, Row, Page, X, W: Integer;
begin
  if not HandleAllocated or (FPadding = nil) then
    Exit;
  FPendingCaretReveal := False;
  BuildLayout;
  Position := ModernBoundaryIndex(FBoundaries, FCaret, False);
  Row      := RowAt(Position);
  Area     := TextArea;
  Page     := Max(1, (Area.Bottom - Area.Top) div FLineHeight);
  FTop     := EnsureRange(FTop, Max(0, Row - Page + 1), Row);
  if not FWordWrap then
  begin
    X     := FRows[Row].Edges[Position - FRows[Row].First];
    W     := Max(1, Area.Right - Area.Left);
    FLeft := EnsureRange(FLeft, Max(0, X - W + 1), X);
  end;
  UpdateScroll;
end;

procedure TModernMemo.MoveCaret(APosition: Integer; AExtend: Boolean; ARow: Integer);
begin
  FCaret := FBoundaries[EnsureRange(APosition, 0, High(FBoundaries))];
  if not AExtend then
    FAnchor     := FCaret;
  FPreferredRow := ARow;
  RevealCaret;
  Invalidate;
end;

procedure TModernMemo.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := True;
  ControlStyle     := ControlStyle - [csOpaque];
end;

procedure TModernMemo.CreateWnd;
begin
  inherited CreateWnd;
  {$IFDEF LCLCocoa}
  PrepareModernAlphaWindow(Self);
  {$ENDIF}
  UpdateAutoHeight;
end;

procedure TModernMemo.Loaded;
begin
  inherited Loaded;
  UpdateAutoHeight;
end;

procedure TModernMemo.SetMinLines(Value: Integer);
begin
  Value := Max(0, Value);
  if FMinLines = Value then Exit;
  FMinLines := Value;
  LayoutChanged(Self);
end;

procedure TModernMemo.SetMaxLines(Value: Integer);
begin
  Value := Max(0, Value);
  if FMaxLines = Value then Exit;
  FMaxLines := Value;
  LayoutChanged(Self);
end;

procedure TModernMemo.SetAutoHeight(Value: Boolean);
begin
  if FAutoHeight = Value then Exit;
  FAutoHeight := Value;
  LayoutChanged(Self);
end;

procedure TModernMemo.UpdateAutoHeight;
var
  RowCount, DesiredHeight, Inset, DPI: Integer;
begin
  if not FAutoHeight or FUpdatingHeight or (FScroll = nil) or not HandleAllocated or
    (ComponentState * [csLoading, csDestroying] <> []) then Exit;
  FUpdatingHeight := True;
  try
    BuildLayout;
    RowCount := Max(Max(1, FMinLines), Length(FRows));
    if FMaxLines > 0 then RowCount := Min(RowCount, Max(FMinLines, FMaxLines));
    Inset := Max(1, EffectiveCornerRadius);
    DPI := Font.PixelsPerInch;
    DesiredHeight := Min(High(SmallInt), Int64(RowCount) * FLineHeight +
      Max(Inset, 1 + MulDiv(FPadding.Top, DPI, 96)) +
      Max(Inset, 1 + MulDiv(FPadding.Bottom, DPI, 96)) +
      Int64(Height - ClientHeight));
    if FHorzScrollNeeded then
      DesiredHeight := Min(High(SmallInt), DesiredHeight + FHorzScroll.Height);
    if Height <> DesiredHeight then Height := DesiredHeight;
    BuildLayout;
  finally
    FUpdatingHeight := False;
  end;
end;

procedure TModernMemo.SetUseLocalThemeBackgroundColor(AValue: Boolean);
begin
  if FUseLocalThemeBackgroundColor = AValue then
    Exit;
  FUseLocalThemeBackgroundColor := AValue;
  Invalidate;
end;

procedure TModernMemo.Paint;
var
  Area, LineRect, Selected, Clipped: TRect;
  I, X, Y, A, B, StartPos, EndPos, CaretBoundary, CaretRow: Integer;
  TextColor, Surface, BorderInk, FocusInk, SelectionFill, SelectionInk: TColor;
  Palette: TModernTheme;
  ClipState, SelectionState, Radius: Integer;
begin
  inherited Paint;
  BuildLayout;
  if FPendingCaretReveal or (FRevealOnPaint and Focused) then
    RevealCaret;
  FRevealOnPaint := False;
  Palette      := TModernControlTheme.PaletteOf(FThemeBinding);
  Surface      := GetRGBColorResolvingParent;
  BorderInk    := FBorderColor;
  FocusInk     := FFocusColor;
  SelectionFill := FSelectionColor;
  SelectionInk := FSelectionTextColor;
  if Palette <> nil then
  begin
    if IsEnabled then
    begin
      if not FUseLocalThemeBackgroundColor then
        Surface := Palette.WindowColor;
      SelectionFill := Palette.SelectionColor;
      SelectionInk := Palette.TextColor;
    end
    else
    begin
      Surface      := Palette.CanvasColor;
      SelectionFill := Palette.EffectiveDividerColor;
      SelectionInk := Palette.MutedTextColor;
    end;
    BorderInk    := Palette.BorderColor;
    FocusInk     := Palette.FocusColor;
  end
  else if not IsEnabled then
  begin
    if ColorToRGB(clBtnFace) <> ColorToRGB(Surface) then
      Surface := clBtnFace
    else
      Surface := ModernBlendColor(Surface, clBtnShadow, 14);
    SelectionFill := ModernBlendColor(Surface, clBtnShadow, 24);
    SelectionInk := clGrayText;
  end;
  if Focused and IsEnabled then
    BorderInk := FocusInk;
  Radius      := EffectiveCornerRadius;
  Canvas.Brush.Style := bsSolid;
  if Radius > 0 then
  begin
    {$IFDEF LCLCocoa}
    ClearModernAlphaWindow(Self);
{$ELSE}
    PaintModernSurface(Canvas, ClientRect, ModernParentSurfaceColor(Self));
    {$ENDIF}
    DrawModernRoundedRect(Canvas, ClientRect, Radius, Max(1, Scale96ToFont(1)),
      Surface, BorderInk, clNone, GetCanvasScaleFactor);
  end
  else
  begin
    Canvas.Brush.Color := Surface;
    Canvas.FillRect(ClientRect);
    Canvas.Pen.Color   := BorderInk;
    Canvas.Brush.Style := bsClear;
    if BorderInk <> clNone then
      Canvas.Rectangle(ClientRect);
  end;
  Area := TextArea;
  if IsRectEmpty(Area) then
    Exit;
  ClipState := SaveDC(Canvas.Handle);
  try
    IntersectClipRect(Canvas.Handle, Area.Left, Area.Top, Area.Right, Area.Bottom);
    Canvas.Font.Assign(Font);
    TextColor := Font.Color;
    if not IsEnabled then
      TextColor := clGrayText;
    if Palette <> nil then
    begin
      TextColor := Palette.TextColor;
      if not IsEnabled then
        TextColor := Palette.MutedTextColor;
    end;
    StartPos := ModernBoundaryIndex(FBoundaries, SelStart, False);
    EndPos := ModernBoundaryIndex(FBoundaries, SelStart + SelLength, True);
    CaretBoundary := ModernBoundaryIndex(FBoundaries, FCaret, False);
    CaretRow := RowAt(CaretBoundary);
    X := Area.Left - FLeft;
    Y := Area.Top;
    for I := FTop to High(FRows) do
    begin
      if Y >= Area.Bottom then
        Break;
      with FRows[I] do
      begin
        LineRect := Rect(Area.Left, Y, Area.Right, Min(Area.Bottom, Y + FLineHeight));
        Canvas.Font.Color := TextColor;
        Canvas.Brush.Style := bsClear;
        Canvas.TextOut(X, Y, Display);
        A := Max(First, StartPos);
        B := Min(Last, EndPos);
        if (A < B) or ((StartPos <= Last) and (EndPos > Last) and (Last < High(FBoundaries)) and
          ((I = High(FRows)) or (FRows[I + 1].First > Last))) then
        begin
          Selected := Rect(X + Edges[A - First], Y, X + Edges[B - First], Y + FLineHeight);
          if EndPos > Last then
            if (I < High(FRows)) and (FRows[I + 1].First > Last) then
              Inc(Selected.Right, Max(2, Canvas.TextWidth(' ')));
          if IntersectRect(Clipped, Selected, LineRect) then
          begin
            Canvas.Brush.Style := bsSolid;
            Canvas.Brush.Color := SelectionFill;
            Canvas.FillRect(Clipped);
            Canvas.Brush.Style := bsClear;
            Canvas.Font.Color  := SelectionInk;
            SelectionState     := SaveDC(Canvas.Handle);
            try
              IntersectClipRect(Canvas.Handle, Clipped.Left, Clipped.Top,
                Clipped.Right, Clipped.Bottom);
              Canvas.TextOut(X, Y, Display);
            finally
              RestoreDC(Canvas.Handle, SelectionState);
              Canvas.Refresh;
            end;
          end;
        end;
        if Focused and IsEnabled and (I = CaretRow) then
        begin
          A := X + Edges[CaretBoundary - First];
          Canvas.Pen.Color := TextColor;
          Canvas.Line(A, Y, A, Y + FLineHeight);
        end;
      end;
      Inc(Y, FLineHeight);
    end;
  finally
    RestoreDC(Canvas.Handle, ClipState);
    Canvas.Refresh;
  end;
end;

function TModernMemo.GetCaretPos: TPoint;
var
  ByteIndex, ByteCount, Offset: Integer;
  Codepoint: Cardinal;
begin
  Result := Point(0, 0);
  ByteIndex := 1;
  for Offset := 1 to FCaret do
  begin
    if ByteIndex > Length(FValue) then Break;
    Codepoint := UTF8CodepointToUnicode(@FValue[ByteIndex], ByteCount);
    if Codepoint = 10 then
    begin
      Inc(Result.Y);
      Result.X := 0;
    end
    else
      Inc(Result.X);
    if (ByteCount <= 0) or (ByteCount > Length(FValue) - ByteIndex + 1) then
      ByteCount := 1;
    Inc(ByteIndex, ByteCount);
  end;
end;

procedure TModernMemo.SetCaretPos(const AValue: TPoint);
var
  ByteIndex, ByteCount, Offset, Line, Column: Integer;
  Codepoint: Cardinal;
begin
  ByteIndex := 1;
  Offset := 0;
  Line := Max(0, AValue.Y);
  Column := Max(0, AValue.X);
  while ByteIndex <= Length(FValue) do
  begin
    Codepoint := UTF8CodepointToUnicode(@FValue[ByteIndex], ByteCount);
    if (Line = 0) and ((Column = 0) or (Codepoint = 10)) then Break;
    if Codepoint = 10 then
      Dec(Line)
    else if Line = 0 then
      Dec(Column);
    if (ByteCount <= 0) or (ByteCount > Length(FValue) - ByteIndex + 1) then
      ByteCount := 1;
    Inc(ByteIndex, ByteCount);
    Inc(Offset);
  end;
  SetSelStart(Offset);
end;

procedure TModernMemo.ScrollToEnd;
begin
  SetSelStart(FBoundaries[High(FBoundaries)]);
end;

function TModernMemo.GetSelStart: Integer;
begin
  Result := Min(FAnchor, FCaret);
end;

function TModernMemo.GetSelLength: Integer;
begin
  Result := Abs(FCaret - FAnchor);
end;

function TModernMemo.GetSelText: string;
begin
  Result := UTF8Copy(FValue, SelStart + 1, SelLength);
end;

procedure TModernMemo.SetSelStart(AValue: Integer);
begin
  FPreferredX := -1;
  FPendingCaretReveal := True;
  MoveCaret(ModernBoundaryIndex(FBoundaries, AValue, False), False);
end;

procedure TModernMemo.SetSelLength(AValue: Integer);
var
  Start: Integer;
begin
  Start   := SelStart;
  FAnchor := Start;
  MoveCaret(ModernBoundaryIndex(FBoundaries, Start + EnsureRange(AValue, 0, FBoundaries[High(FBoundaries)] - Start),
    True), True);
end;

procedure TModernMemo.SetSelText(const AValue: string);
begin
  ReplaceRange(SelStart, SelLength, AValue);
end;

procedure TModernMemo.ReplaceRange(AStart, ALength: Integer; const AValue: string);
var
  Inserted, Value: string;
  Limit, Count: Integer;
  Bounds: TModernGraphemeBoundaries;
begin
  if FReadOnly or not Enabled then
    Exit;
  Inserted := NormalizeLines(AValue);
  Count    := UTF8Length(Inserted);
  if FMaxLength > 0 then
  begin
    Limit := Max(0, FMaxLength - FBoundaries[High(FBoundaries)] + ALength);
    if Count > Limit then
    begin
      Bounds := ModernGraphemeBoundaries(Inserted);
      Count  := Bounds[ModernBoundaryIndex(Bounds, Limit, False)];
      if Count = 0 then
        Exit;
      Inserted := UTF8Copy(Inserted, 1, Count);
    end;
  end;
  Value := UTF8Copy(FValue, 1, AStart) + Inserted + UTF8Copy(FValue, AStart + ALength + 1, MaxInt);
  if FValue <> Value then
  begin
    if not CanChangeText(True) then
      Exit;
    PushHistory(FUndo);
    FRedo := nil;
  end;
  ApplyValue(Value, AStart + Count, AStart + Count);
end;

procedure TModernMemo.PushHistory(var AHistory: THistory);
const
  HistoryLimit = 32;
var
  I: Integer;
begin
  if Length(AHistory) < HistoryLimit then
    SetLength(AHistory, Length(AHistory) + 1)
  else
    for I := 0 to High(AHistory) - 1 do
      AHistory[I] := AHistory[I + 1];
  AHistory[High(AHistory)].Value := FValue;
  AHistory[High(AHistory)].Anchor := FAnchor;
  AHistory[High(AHistory)].Caret := FCaret;
end;

procedure TModernMemo.RestoreHistory(var ASource, ADestination: THistory);
var
  State: TSnapshot;
begin
  if FReadOnly or not Enabled or (Length(ASource) = 0) then
    Exit;
  if not CanChangeText(True) or (Length(ASource) = 0) then
    Exit;
  PushHistory(ADestination);
  State := ASource[High(ASource)];
  SetLength(ASource, High(ASource));
  ApplyValue(State.Value, State.Anchor, State.Caret);
end;

procedure TModernMemo.ClearUndo;
begin
  FUndo := nil;
  FRedo := nil;
end;

procedure TModernMemo.Undo;
begin
  RestoreHistory(FUndo, FRedo);
end;

procedure TModernMemo.Redo;
begin
  RestoreHistory(FRedo, FUndo);
end;

procedure TModernMemo.SelectAll;
begin
  FAnchor := 0;
  MoveCaret(High(FBoundaries), True);
end;

procedure TModernMemo.CopyToClipboard;
begin
  if SelLength > 0 then
    Clipboard.AsText := SelText;
end;

procedure TModernMemo.CutToClipboard;
begin
  if FReadOnly or not Enabled or (SelLength = 0) then
    Exit;
  CopyToClipboard;
  SelText := '';
end;

procedure TModernMemo.PasteFromClipboard;
begin
  if Enabled and not FReadOnly and Clipboard.HasFormat(CF_TEXT) then
    SelText := Clipboard.AsText;
end;

procedure TModernMemo.CMWantSpecialKey(var Message: TCMWantSpecialKey);
begin
  case Message.CharCode of
    VK_TAB:
      if FWantTabs then
      begin
        Message.Result := 1;
        Exit;
      end;
    VK_RETURN:
      if FWantReturns then
      begin
        Message.Result := 1;
        Exit;
      end;
    VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN, VK_HOME, VK_END, VK_NEXT, VK_PRIOR,
    VK_DELETE, VK_BACK:
    begin
      Message.Result := 1;
      Exit;
    end;
  end;
  inherited;
end;

procedure TModernMemo.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTCHARS or DLGC_WANTARROWS;
  if FWantTabs then
    Message.Result := Message.Result or DLGC_WANTTAB;
end;

procedure TModernMemo.DoEnter;
begin
  RevealCaret;
  Invalidate;
  inherited DoEnter;
end;

procedure TModernMemo.DoExit;
begin
  if FDragging then
    MouseCapture := False;
  FDragging      := False;
  Invalidate;
  inherited DoExit;
end;

procedure TModernMemo.EditingDone;
begin
  if not ReadOnly then
    inherited EditingDone;
end;

procedure TModernMemo.KeyDown(var Key: Word; Shift: TShiftState);
var
  Position, Row, Target, Delta: Integer;
  Extend, Command: Boolean;
  Area: TRect;
begin
  inherited KeyDown(Key, Shift);
  if Key = 0 then
    Exit;
  Extend  := ssShift in Shift;
  Command := (ssCtrl in Shift) or (ssMeta in Shift);
  if Command and not (ssAlt in Shift) then
  begin
    case Key of
      VK_A:
        SelectAll;
      VK_C:
        CopyToClipboard;
      VK_X:
        CutToClipboard;
      VK_V:
        PasteFromClipboard;
      VK_Z:
        if Extend then
          Redo
        else
          Undo;
      VK_Y:
        Redo;
      else
        Command := False;
    end;
    if Command then
    begin
      Key := 0;
      Exit;
    end;
  end;
  Command := (ssCtrl in Shift) or (ssMeta in Shift);
  BuildLayout;
  Position := ModernBoundaryIndex(FBoundaries, FCaret, False);
  Row      := RowAt(Position);
  if not (Key in [VK_UP, VK_DOWN, VK_PRIOR, VK_NEXT]) then
    FPreferredX := -1;
  case Key of
    VK_LEFT:
      if not Extend and (SelLength > 0) then
        SetSelStart(SelStart)
      else
        MoveCaret(Position - 1, Extend);
    VK_RIGHT:
      if not Extend and (SelLength > 0) then
        SetSelStart(SelStart + SelLength)
      else
        MoveCaret(Position + 1, Extend);
    VK_HOME:
      if Command then
        MoveCaret(0, Extend)
      else
        MoveCaret(FRows[Row].First, Extend, Row);
    VK_END:
      if Command then
        MoveCaret(High(FBoundaries), Extend)
      else
        MoveCaret(FRows[Row].Last, Extend, Row);
    VK_UP, VK_DOWN, VK_PRIOR, VK_NEXT:
    begin
      if FPreferredX < 0 then
        FPreferredX := FRows[Row].Edges[Position - FRows[Row].First];
      Delta := 1;
      Area  := TextArea;
      if Key in [VK_PRIOR, VK_NEXT] then
        Delta := Max(1, (Area.Bottom - Area.Top) div FLineHeight);
      if Key in [VK_UP, VK_PRIOR] then
        Delta := -Delta;
      Target  := EnsureRange(Row + Delta, 0, High(FRows));
      MoveCaret(NearestEdge(Target, FPreferredX), Extend, Target);
    end;
    VK_BACK, VK_DELETE:
      if Enabled and not FReadOnly then
      begin
        if SelLength > 0 then
          SelText := ''
        else
        if (Key = VK_BACK) and (Position > 0) then
          ReplaceRange(FBoundaries[Position - 1], FCaret - FBoundaries[Position - 1], '')
        else
        if (Key = VK_DELETE) and (Position < High(FBoundaries)) then
          ReplaceRange(FCaret, FBoundaries[Position + 1] - FCaret, '');
      end;
    VK_RETURN, VK_TAB:
      begin
        if Command or ((Key = VK_RETURN) and not FWantReturns) or
          ((Key = VK_TAB) and (not FWantTabs or Extend)) then
          Exit;
        // Consume before callbacks, just as for printable UTF-8 input.
        Target := Key;
        Key := 0;
        InsertTypedKey(Chr(Target));
        Exit;
      end;
    else
      Exit;
  end;
  Key := 0;
end;

procedure TModernMemo.InsertTypedKey(const Value: TUTF8Char);
var
  KeyMessage: TLMKey;
  Guard: TModernComponentGuard;
begin
  if Length(Value) <> 1 then
  begin
    SelText := Value;
    Exit;
  end;
  KeyMessage := Default(TLMKey);
  KeyMessage.CharCode := Ord(Value[1]);
  Guard := TModernComponentGuard.Create(Self);
  try
    if DoKeyPress(KeyMessage) or (Guard.Target = nil) then Exit;
    case KeyMessage.CharCode of
      13: if FWantReturns then SelText := #10;
      9: if FWantTabs then SelText := #9;
      32..126, 128..255: SelText := UnicodeToUTF8(KeyMessage.CharCode);
    end;
  finally
    Guard.Free;
  end;
end;

procedure TModernMemo.UTF8KeyPress(var UTF8Key: TUTF8Char);
var
  Value: TUTF8Char;
  Guard: TModernComponentGuard;
begin
  Guard := TModernComponentGuard.Create(Self);
  try
    inherited UTF8KeyPress(UTF8Key);
    if Guard.Target = nil then
    begin
      UTF8Key := '';
      Exit;
    end;
    if (UTF8Key = '') or (UTF8Key[1] < ' ') or (UTF8Key[1] = #127) then Exit;
    Value := UTF8Key;
    UTF8Key := '';
    InsertTypedKey(Value);
  finally
    Guard.Free;
  end;
end;

procedure TModernMemo.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and CanFocus then
  begin
    SetFocus;
    FDragging    := True;
    MouseCapture := True;
    if not (ssShift in Shift) then
    begin
      BuildLayout;
      FAnchor := FBoundaries[NearestEdge(EnsureRange(FTop + (Y - TextArea.Top) div
        FLineHeight, 0, High(FRows)), X - TextArea.Left + FLeft)];
    end;
    MouseMove(Shift, X, Y);
  end;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TModernMemo.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Area: TRect;
  Row: Integer;
begin
  if FDragging and MouseCapture then
  begin
    BuildLayout;
    Area := TextArea;
    Row  := EnsureRange(FTop + (Y - Area.Top) div FLineHeight, 0, High(FRows));
    MoveCaret(NearestEdge(Row, X - Area.Left + FLeft), True, Row);
    FPreferredX := -1;
  end;
  inherited MouseMove(Shift, X, Y);
end;

procedure TModernMemo.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and FDragging then
  begin
    FDragging    := False;
    MouseCapture := False;
  end;
  inherited MouseUp(Button, Shift, X, Y);
end;

function TModernMemo.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  OldTop: Integer;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if Result or (WheelDelta = 0) then
    Exit;
  BuildLayout;
  OldTop := FTop;
  FTop   := Max(0, FTop - Sign(WheelDelta) * 3);
  UpdateScroll;
  Result := FTop <> OldTop;
  if Result then
    Invalidate;
end;

initialization
  RegisterClass(TModernMemo);

end.
