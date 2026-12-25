{ TModernParchmentEdit - WYSIWYG editor for Lazarus/LCL using the Parchment
  (Quill Delta) format, inspired by Fleather (Flutter).

  Supports bold, italic, underline, strikeout, inline code, links, text and
  background colors, headings, lists, quotes, code blocks, alignment,
  indentation, horizontal rules, and images.

  Content is loaded and saved as Delta JSON: }
    //  [{"insert":"Hello "},{"insert":"world","attributes":{"b":true}},{"insert":"\n"}] }
unit ModernParchmentEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Contnrs, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Clipbrd, LCLType, LCLIntf, LMessages, fpjson, jsonparser,
  ModernParchmentDelta, ModernParchmentDocument, ModernParchmentCodec, ModernThemeManager,
  ModernScrollBar;

type
  TParchLinkEvent = procedure(Sender: TObject; const URL: string;
    var Handled: Boolean) of object;

  TRunStyle = record
    Bold, Italic, Underline, Strike, Code: Boolean;
    Link: string;
    Fg, Bg: TColor;
  end;

  TLRow = record
    A, B: Integer;      // intervalo de caracteres [A,B) dentro da linha
    X0, Y, H: Integer;  // X0 relativo a PageMargin; Y relativo ao topo da linha
  end;

  TLLine = class
  public
    Start, Len: Integer;
    Text: UnicodeString;
    SIdx: array of Integer;   // estilo de cada caractere
    W: array of Integer;      // largura de cada caractere
    Rows: array of TLRow;
    Y, H: Integer;
    Block, Align: string;
    Heading, Indent, Number: Integer;
    Checked: Boolean;
    LeftOff, SpBefore, SpAfter: Integer;
    IsEmbed: Boolean;
    EmbedType, EmbedSrc: string;
    EmbedW, EmbedH: Integer;
  end;

  TModernParchmentEdit = class(TCustomControl)
  private
    FThemeBinding: TModernControlTheme;
    FDoc: TParchDocument;
    FLines: TObjectList;
    FStyles: array of TRunStyle;
    FLayoutDirty: Boolean;
    FAnchor, FCaret: Integer;
    FDesiredX: Integer;
    FScrollY, FDocH, FLayoutScrollWidth: Integer;
    FScrollNeeded: Boolean;
    FVScroll: TModernScrollBar;
    FInScrollUpdate: Boolean;
    FBlink: TTimer;
    FCaretOn: Boolean;
    FDragging: Boolean;
    FReadOnly: Boolean;
    FWantTabs: Boolean;
    FTypingAttrs: TJSONObject;
    FTypingValid: Boolean;
    FTypingChain: Boolean;
    FLastTick: QWord;
    FWidthCache: array[0..63] of array of Integer;
    FFontH: array[0..63] of Integer;
    FMeasure: TBitmap;
    FPad: Integer;
    FLinkColor, FCodeBackground, FSelectionColor, FQuoteColor: TColor;
    FBorderColor, FFocusColor: TColor;
    FPaintTextColor, FPaintLinkColor, FPaintCodeBackground: TColor;
    FPaintSelectionColor, FPaintSelectionTextColor, FPaintQuoteColor: TColor;
    FPaintBorderColor, FPaintFocusColor: TColor;
    FRoundedCorners: Boolean;
    FCornerRadius: Integer;
    FCodeFont: string;
    FImages: TStringList;
    FImageBase: string;
    FClipFmt: TClipboardFormat;
    FListeners: array of TNotifyEvent;
    FOnChange, FOnSelectionChange: TNotifyEvent;
    FOnLinkClick: TParchLinkEvent;

    function GetThemeManager: TModernThemeManager;
    procedure SetThemeManager(AValue: TModernThemeManager);
    function Line(I: Integer): TLLine;
    function ScaleMetric(Value: Integer): Integer;
    function BaseSize: Integer;
    function StyleIndex(const S: TRunStyle): Integer;
    function KeyFor(L: TLLine; SI: Integer): Integer;
    procedure ApplyFont(C: TCanvas; Key: Integer; Extra: TFontStyles);
    function FontH(Key: Integer): Integer;
    function CharWidth(Key: Integer; Ch: WideChar): Integer;
    function MeasureStr(Key: Integer; const S: UnicodeString): Integer;
    procedure ClearMetrics;
    function GetPicture(const Src: string): TPicture;
    procedure Relayout;
    procedure BuildLayout;
    procedure EnsureLayout;
    function EffectiveCornerRadius: Integer;
    function ContentBottom: Integer;
    function ContentMargin: Integer;
    function ScrollBarInset: Integer;
    function ScrollBarWidth: Integer;
    procedure UpdateScrollBar;
    procedure VScrollChange(Sender: TObject);
    procedure SetScrollY(V: Integer);
    procedure BlinkTimer(Sender: TObject);
    procedure DocChanged(Sender: TObject);
    procedure NotifyState;
    function LineIndexOfPos(Idx: Integer): Integer;
    function LineIndexOfY(Y: Integer): Integer;
    function RowOfRel(L: TLLine; Rel: Integer): Integer;
    procedure IndexToPoint(Idx: Integer; out X, Y, H: Integer);
    function IndexAt(X, Y: Integer): Integer;
    function FixPos(P: Integer): Integer;
    function XOfChar(L: TLLine; const Rw: TLRow; K: Integer): Integer;
    procedure PaintLine(L: TLLine; Oy: Integer);
    function MarkerRect(L: TLLine): TRect;
    function WordLeft(P: Integer): Integer;
    function WordRight(P: Integer): Integer;
    function GetSelStart: Integer;
    function GetSelLength: Integer;
    procedure SetSelStart(V: Integer);
    procedure SetSelLength(V: Integer);
    function GetAsJSON: string;
    procedure SetAsJSON(const V: string);
    function GetPlainText: string;
    function InheritAttrs(Index: Integer): TJSONObject;
    function LineAttrsOfSel: TJSONObject;
    procedure FormatLines(Attrs: TJSONObject);
    procedure FormatSelInline(const Key: string; Value: TJSONData);
    procedure DoBackspace;
    procedure DoDelete;
    procedure HandleEnter;
    procedure InsertBlockEmbed(E: TJSONObject);
    procedure MoveVertical(Dir: Integer; Extend: Boolean);
    procedure ApplyInlineValue(const Key: string; Value: TJSONData);
    function LinkAtIndex(Idx: Integer): string;
    procedure ToggleCheckbox(L: TLLine);
    procedure AfterHistory(const Before: UnicodeString);
    procedure SetPad(V: Integer);
    procedure SetCodeFontName(const V: string);
    procedure SetImageBasePath(const V: string);
    procedure SetReadOnly(V: Boolean);
    procedure SetRoundedCorners(V: Boolean);
    procedure SetCornerRadius(V: Integer);
    procedure SetColorProp(Index: Integer; V: TColor);
    function GetCurrentHeading: Integer;
    function GetCurrentBlock: string;
    function GetCurrentAlignment: string;
    function GetCurrentIndent: Integer;
    function GetCurrentLink: string;
    procedure WMGetDlgCode(var Message: TLMessage); message LM_GETDLGCODE;
  protected
    procedure Paint; override;
    procedure EraseBackground(DC: HDC); override;
    procedure Resize; override;
    procedure ChangeScale(Multiplier, Divider: Integer); override;
    procedure SetColor(Value: TColor); override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    {$IFDEF LCLCocoa}
    procedure CreateWnd; override;
    {$ENDIF}
    procedure FontChanged(Sender: TObject); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure DoEnter; override;
    procedure DoExit; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    { --- conteúdo --- }
    procedure Clear;
    procedure LoadFromFile(const FileName: string);
    procedure SaveToFile(const FileName: string);
    function ExportHTML: string;
    property AsJSON: string read GetAsJSON write SetAsJSON;
    property PlainText: string read GetPlainText;
    property Document: TParchDocument read FDoc;

    { --- seleção / navegação --- }
    procedure SetSel(AAnchor, ACaret: Integer);
    function HasSelection: Boolean;
    procedure SelectAll;
    procedure ScrollToCaret;
    property SelStart: Integer read GetSelStart write SetSelStart;
    property SelLength: Integer read GetSelLength write SetSelLength;

    { --- edição --- }
    procedure InsertText(const S: UnicodeString);
    procedure DeleteSelection;
    procedure Undo;
    procedure Redo;
    function CanUndo: Boolean;
    function CanRedo: Boolean;
    procedure CutToClipboard;
    procedure CopyToClipboard;
    procedure PasteFromClipboard;

    { --- formatação inline --- }
    procedure ToggleInline(const Key: string);   // 'b','i','u','s','c'
    function IsInlineActive(const Key: string): Boolean;
    procedure SetLink(const URL: string);        // '' remove
    procedure SetForeColor(C: TColor);           // clNone remove
    procedure SetBackColor(C: TColor);
    procedure ClearFormatting;

    { --- formatação de linha --- }
    procedure SetHeading(Level: Integer); overload;
    procedure SetHeading(Level: Integer; ToggleIfActive: Boolean); overload;
    procedure SetBlock(const Block: string);     // 'ul','ol','cl','quote','code'
    procedure SetAlignment(const AAlign: string); // 'left','center','right','justify'
    procedure ChangeIndent(Delta: Integer);

    { --- embeds --- }
    procedure InsertHorizontalRule;
    procedure InsertImage(const Source: string);

    { --- estado atual (para barras de ferramentas) --- }
    property CurrentHeading: Integer read GetCurrentHeading;
    property CurrentBlock: string read GetCurrentBlock;
    property CurrentAlignment: string read GetCurrentAlignment;
    property CurrentIndent: Integer read GetCurrentIndent;
    property CurrentLink: string read GetCurrentLink;
    procedure AttachListener(AListener: TNotifyEvent);
    procedure DetachListener(AListener: TNotifyEvent);
  published
    property ThemeManager: TModernThemeManager read GetThemeManager write SetThemeManager;
    property AccessibleName;
    property AccessibleDescription;
    property AccessibleRole default larTextEditorMultiline;
    property Align;
    property Anchors;
    property BorderSpacing;
    property Color default clWindow;
    property Constraints;
    property Enabled;
    property Font;
    property PopupMenu;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property ReadOnly: Boolean read FReadOnly write SetReadOnly default False;
    property WantTabs: Boolean read FWantTabs write FWantTabs default True;
    property PageMargin: Integer read FPad write SetPad default 12;
    property CodeFontName: string read FCodeFont write SetCodeFontName;
    property ImageBasePath: string read FImageBase write SetImageBasePath;
    property RoundedCorners: Boolean read FRoundedCorners write SetRoundedCorners default True;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 4;
    property BorderColor: TColor index 4 read FBorderColor write SetColorProp default clBtnShadow;
    property FocusColor: TColor index 5 read FFocusColor write SetColorProp default clHighlight;
    property LinkColor: TColor index 0 read FLinkColor write SetColorProp default clBlue;
    property CodeBackground: TColor index 1 read FCodeBackground write SetColorProp default $00EEEEEE;
    property SelectionColor: TColor index 2 read FSelectionColor write SetColorProp default $00F5D9B8;
    property QuoteColor: TColor index 3 read FQuoteColor write SetColorProp default clSilver;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnSelectionChange: TNotifyEvent read FOnSelectionChange write FOnSelectionChange;
    property OnLinkClick: TParchLinkEvent read FOnLinkClick write FOnLinkClick;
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

uses
  ModernButton;

const
  IndentPx = 28;
  HeadScale: array[0..6] of Double = (1.0, 2.0, 1.5, 1.25, 1.1, 1.0, 0.9);

{ ---------------- utilidades ---------------- }

function ARGBToColor(V: Int64): TColor;
begin
  Result := RGBToColor((V shr 16) and $FF, (V shr 8) and $FF, V and $FF);
end;

function ColorToARGB(C: TColor): Int64;
begin
  C := ColorToRGB(C);
  Result := $FF000000 or (Int64(Red(C)) shl 16) or (Int64(Green(C)) shl 8) or Blue(C);
end;

function IsHighSur(C: WideChar): Boolean;
begin
  Result := (C >= #$D800) and (C <= #$DBFF);
end;

function IsLowSur(C: WideChar): Boolean;
begin
  Result := (C >= #$DC00) and (C <= #$DFFF);
end;

function IsWordCh(C: WideChar): Boolean;
begin
  Result := (C > #127) or (C in ['0'..'9', 'A'..'Z', 'a'..'z', '_']);
end;

function SameStyle(const A, B: TRunStyle): Boolean;
begin
  Result := (A.Bold = B.Bold) and (A.Italic = B.Italic) and (A.Underline = B.Underline) and
    (A.Strike = B.Strike) and (A.Code = B.Code) and (A.Link = B.Link) and
    (A.Fg = B.Fg) and (A.Bg = B.Bg);
end;

function StyleOf(A: TJSONObject): TRunStyle;
var
  V: TJSONData;
begin
  Result.Bold := AttrIsTrue(A, 'b');
  Result.Italic := AttrIsTrue(A, 'i');
  Result.Underline := AttrIsTrue(A, 'u');
  Result.Strike := AttrIsTrue(A, 's');
  Result.Code := AttrIsTrue(A, 'c');
  Result.Link := '';
  Result.Fg := clNone;
  Result.Bg := clNone;
  if A = nil then Exit;
  V := A.Find('a');
  if (V <> nil) and (V.JSONType = jtString) then Result.Link := V.AsString;
  V := A.Find('fg');
  if (V <> nil) and (V.JSONType = jtNumber) then Result.Fg := ARGBToColor(V.AsInt64);
  V := A.Find('bg');
  if (V <> nil) and (V.JSONType = jtNumber) then Result.Bg := ARGBToColor(V.AsInt64);
end;

function NumberLabel(Level, N: Integer): string;
begin
  if Level = 1 then Result := Chr(Ord('a') + ((N - 1) mod 26)) + '.'
  else Result := IntToStr(N) + '.';
end;

{ ---------------- construção ---------------- }

constructor TModernParchmentEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csClickEvents, csDoubleClicks, csTripleClicks];
  ControlStyle := ControlStyle - [csOpaque];
  ParentBackground := True;
  DoubleBuffered := True;
  TabStop := True;
  Cursor := crIBeam;
  Color := clWindow;
  AccessibleRole := larTextEditorMultiline;
  Font.Size := 11;
  FPad := 12;
  FWantTabs := True;
  FRoundedCorners := True;
  FCornerRadius := 4;
  FBorderColor := clBtnShadow;
  FFocusColor := clHighlight;
  FLinkColor := clBlue;
  FCodeBackground := $00EEEEEE;
  FSelectionColor := $00F5D9B8;
  FQuoteColor := clSilver;
  {$IFDEF MSWINDOWS}FCodeFont := 'Consolas';{$ELSE}{$IFDEF DARWIN}FCodeFont := 'Menlo';{$ELSE}FCodeFont := 'Monospace';{$ENDIF}{$ENDIF}
  FDesiredX := -1;
  FLines := TObjectList.Create(True);
  FImages := TStringList.Create;
  FImages.CaseSensitive := False;
  FMeasure := TBitmap.Create;
  FMeasure.SetSize(8, 8);
  FClipFmt := RegisterClipboardFormat('application/x-parchment-delta');
  FDoc := TParchDocument.Create;
  FDoc.OnChange := @DocChanged;
  FVScroll := TModernScrollBar.Create(Self);
  FVScroll.ControlStyle := FVScroll.ControlStyle + [csNoDesignVisible];
  FVScroll.Kind := sbVertical;
  FVScroll.TabStop := False;
  FVScroll.Visible := False;
  FVScroll.OnChange := @VScrollChange;
  FVScroll.Parent := Self;
  FBlink := TTimer.Create(Self);
  FBlink.Enabled := False;
  FBlink.Interval := 530;
  FBlink.OnTimer := @BlinkTimer;
  FLayoutDirty := True;
  SetInitialBounds(0, 0, 480, 320);
end;

destructor TModernParchmentEdit.Destroy;
var
  I: Integer;
begin
  FTypingAttrs.Free;
  for I := 0 to FImages.Count - 1 do FImages.Objects[I].Free;
  FImages.Free;
  FMeasure.Free;
  FDoc.Free;
  FLines.Free;
  inherited Destroy;
end;

function TModernParchmentEdit.GetThemeManager: TModernThemeManager;
begin
  Result := TModernControlTheme.ManagerOf(FThemeBinding);
end;

procedure TModernParchmentEdit.SetThemeManager(AValue: TModernThemeManager);
begin
  TModernControlTheme.Bind(Self, FThemeBinding, AValue);
  if FVScroll <> nil then
    FVScroll.ThemeManager := AValue;
end;

function TModernParchmentEdit.Line(I: Integer): TLLine;
begin
  Result := TLLine(FLines[I]);
end;

function TModernParchmentEdit.ScaleMetric(Value: Integer): Integer;
begin
  Result := Scale96ToFont(Value);
end;

{ ---------------- métricas de fonte ---------------- }

function TModernParchmentEdit.BaseSize: Integer;
begin
  if Font.Size > 0 then Result := Font.Size else Result := 11;
end;

procedure TModernParchmentEdit.ClearMetrics;
var
  I: Integer;
begin
  for I := 0 to High(FWidthCache) do
  begin
    SetLength(FWidthCache[I], 0);
    FFontH[I] := 0;
  end;
end;

procedure TModernParchmentEdit.FontChanged(Sender: TObject);
begin
  inherited FontChanged(Sender);
  ClearMetrics;
  FLayoutDirty := True;
  Invalidate;
end;

procedure TModernParchmentEdit.ChangeScale(Multiplier, Divider: Integer);
begin
  inherited ChangeScale(Multiplier, Divider);
  ClearMetrics;
  FLayoutDirty := True;
  Invalidate;
end;

procedure TModernParchmentEdit.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ParentBackground := True;
  ControlStyle := ControlStyle - [csOpaque];
  Invalidate;
end;

procedure TModernParchmentEdit.GetChildren(Proc: TGetChildProc; Root: TComponent);
begin
end;

procedure TModernParchmentEdit.ApplyFont(C: TCanvas; Key: Integer; Extra: TFontStyles);
var
  H: Integer;
  St: TFontStyles;
  N: string;
begin
  H := (Key shr 3) and 7;
  if H > 6 then H := 6;
  if (Key and 4) <> 0 then N := FCodeFont else N := Font.Name;
  if C.Font.Name <> N then C.Font.Name := N;
  C.Font.Size := Max(6, Round(BaseSize * HeadScale[H]));
  St := Extra;
  if ((Key and 1) <> 0) or (H > 0) then Include(St, fsBold);
  if (Key and 2) <> 0 then Include(St, fsItalic);
  C.Font.Style := St;
end;

function TModernParchmentEdit.FontH(Key: Integer): Integer;
begin
  Result := FFontH[Key];
  if Result = 0 then
  begin
    ApplyFont(FMeasure.Canvas, Key, []);
    Result := FMeasure.Canvas.TextHeight('Hg');
    FFontH[Key] := Result;
  end;
end;

function TModernParchmentEdit.MeasureStr(Key: Integer; const S: UnicodeString): Integer;
begin
  ApplyFont(FMeasure.Canvas, Key, []);
  Result := FMeasure.Canvas.TextWidth(UTF8Encode(S));
end;

function TModernParchmentEdit.CharWidth(Key: Integer; Ch: WideChar): Integer;
var
  T: Integer;
begin
  if Ch = #9 then Exit(4 * CharWidth(Key, ' '));
  if Length(FWidthCache[Key]) = 0 then
  begin
    SetLength(FWidthCache[Key], 65536);
    FillChar(FWidthCache[Key][0], 65536 * SizeOf(SmallInt), $FF);
  end;
  T := FWidthCache[Key][Ord(Ch)];
  if T < 0 then
  begin
    T := MeasureStr(Key, UnicodeString(Ch));
    FWidthCache[Key][Ord(Ch)] := T;
  end;
  Result := T;
end;

function TModernParchmentEdit.StyleIndex(const S: TRunStyle): Integer;
begin
  for Result := 0 to High(FStyles) do
    if SameStyle(FStyles[Result], S) then Exit;
  SetLength(FStyles, Length(FStyles) + 1);
  FStyles[High(FStyles)] := S;
  Result := High(FStyles);
end;

function TModernParchmentEdit.KeyFor(L: TLLine; SI: Integer): Integer;
var
  St: TRunStyle;
begin
  Result := Min(L.Heading, 6) shl 3;
  if L.Block = 'code' then Result := Result or 4;
  if SI >= 0 then
  begin
    St := FStyles[SI];
    if St.Bold then Result := Result or 1;
    if St.Italic then Result := Result or 2;
    if St.Code then Result := Result or 4;
  end;
end;

function TModernParchmentEdit.GetPicture(const Src: string): TPicture;
var
  I: Integer;
  Path: string;
begin
  I := FImages.IndexOf(Src);
  if I >= 0 then Exit(TPicture(FImages.Objects[I]));
  Result := nil;
  Path := Src;
  if (not FileExists(Path)) and (FImageBase <> '') then
    Path := IncludeTrailingPathDelimiter(FImageBase) + Src;
  if FileExists(Path) then
  begin
    Result := TPicture.Create;
    try
      Result.LoadFromFile(Path);
    except
      FreeAndNil(Result);
    end;
  end;
  FImages.AddObject(Src, Result);
end;

{ ---------------- layout ---------------- }

procedure TModernParchmentEdit.EnsureLayout;
begin
  if FLayoutDirty then Relayout;
end;

procedure TModernParchmentEdit.Relayout;
begin
  FLayoutScrollWidth := 0;
  BuildLayout;
  if (FDocH > ContentBottom) and (ScrollBarWidth > 0) and
    (ClientHeight > 2 * ScrollBarInset) then
  begin
    // Width-dependent images can shrink on this pass. Keep the gutter to
    // avoid alternating between the two widths when the scrollbar hides.
    FLayoutScrollWidth := ScrollBarWidth + ScrollBarInset;
    BuildLayout;
  end;
  FLayoutDirty := False;
  UpdateScrollBar;
end;

procedure TModernParchmentEdit.BuildLayout;
var
  Src: TObjectList;
  SL: TParchLine;
  L: TLLine;
  Run: TParchRun;
  I, J, K, N, P, SI, Key, Y, Avail, RowY, LastBreak, A, X, Pad, Indent: Integer;
  Counters: array[0..15] of Integer;
  Ch: WideChar;
  Pic: TPicture;

  procedure AddRow(RA, RB: Integer; IsLast: Boolean);
  var
    R: TLRow;
    K2, Hh, Fh, RowW, Trail, Sp, Free_, Extra, Rem: Integer;
  begin
    R.A := RA;
    R.B := RB;
    Hh := 0;
    for K2 := RA to RB - 1 do
    begin
      Fh := FontH(KeyFor(L, L.SIdx[K2]));
      if Fh > Hh then Hh := Fh;
    end;
    if Hh = 0 then Hh := FontH(KeyFor(L, -1));
    R.H := Hh + ScaleMetric(3);
    Trail := RB;
    while (Trail > RA) and (L.Text[Trail] = ' ') do Dec(Trail);
    RowW := 0;
    for K2 := RA to Trail - 1 do Inc(RowW, L.W[K2]);
    if (L.Align = 'justify') and not IsLast then
    begin
      Sp := 0;
      for K2 := RA to Trail - 1 do
        if L.Text[K2 + 1] = ' ' then Inc(Sp);
      Free_ := Avail - RowW;
      if (Sp > 0) and (Free_ > 0) then
      begin
        Extra := Free_ div Sp;
        Rem := Free_ mod Sp;
        for K2 := RA to Trail - 1 do
          if L.Text[K2 + 1] = ' ' then
          begin
            Inc(L.W[K2], Extra);
            if Rem > 0 then
            begin
              Inc(L.W[K2]);
              Dec(Rem);
            end;
          end;
        RowW := Avail;
      end;
    end;
    R.X0 := L.LeftOff;
    if L.Align = 'center' then Inc(R.X0, Max(0, (Avail - RowW) div 2))
    else if L.Align = 'right' then Inc(R.X0, Max(0, Avail - RowW));
    R.Y := RowY;
    Inc(RowY, R.H);
    SetLength(L.Rows, Length(L.Rows) + 1);
    L.Rows[High(L.Rows)] := R;
  end;

begin
  FLines.Clear;
  SetLength(FStyles, 0);
  FillChar(Counters, SizeOf(Counters), 0);
  Src := TObjectList.Create(True);
  try
    FDoc.BuildLines(Src);
    Pad := ContentMargin;
    Indent := ScaleMetric(IndentPx);
    Y := Pad;
    for I := 0 to Src.Count - 1 do
    begin
      SL := TParchLine(Src[I]);
      L := TLLine.Create;
      FLines.Add(L);
      L.Start := SL.Start;
      L.Len := SL.Len;
      L.Block := SL.StrAttr('block');
      L.Heading := EnsureRange(SL.IntAttr('heading'), 0, 6);
      L.Indent := EnsureRange(SL.IntAttr('indent'), 0, 8);
      L.Align := SL.StrAttr('alignment');
      L.Checked := SL.BoolAttr('checked');

      // numeração de listas ordenadas
      if L.Block = 'ol' then
      begin
        Inc(Counters[L.Indent]);
        for J := L.Indent + 1 to 15 do Counters[J] := 0;
        L.Number := Counters[L.Indent];
      end
      else if L.Block = '' then
        FillChar(Counters, SizeOf(Counters), 0)
      else
        for J := L.Indent to 15 do Counters[J] := 0;

      // texto + estilos por caractere
      SetLength(L.Text, SL.Len);
      SetLength(L.SIdx, SL.Len);
      SetLength(L.W, SL.Len);
      P := 0;
      for J := 0 to SL.Runs.Count - 1 do
      begin
        Run := TParchRun(SL.Runs[J]);
        SI := StyleIndex(StyleOf(Run.Attrs));
        if Run.Embed <> nil then
        begin
          L.Text[P + 1] := EmbedChar;
          L.SIdx[P] := SI;
          Inc(P);
        end
        else
          for K := 1 to Run.Len do
          begin
            L.Text[P + 1] := Run.Text[K];
            L.SIdx[P] := SI;
            Inc(P);
          end;
      end;

      L.LeftOff := L.Indent * Indent;
      if (L.Block = 'ul') or (L.Block = 'ol') or (L.Block = 'cl') then Inc(L.LeftOff, Indent)
      else if L.Block = 'quote' then Inc(L.LeftOff, ScaleMetric(18))
      else if L.Block = 'code' then Inc(L.LeftOff, ScaleMetric(12));
      if L.Heading > 0 then L.SpBefore := IfThen(I = 0, 0, ScaleMetric(8));
      if (L.Block = 'code') or (L.Block = 'quote') then L.SpAfter := 0
      else if L.Block <> '' then L.SpAfter := ScaleMetric(2)
      else L.SpAfter := ScaleMetric(6);

      Avail := Max(1, ClientWidth - FLayoutScrollWidth - 2 * Pad - L.LeftOff);
      L.Y := Y;
      RowY := L.SpBefore;

      // linha de embed de bloco (hr / imagem)
      if (SL.Runs.Count = 1) and (SL.Len = 1) and (TParchRun(SL.Runs[0]).Embed <> nil) and
         not TParchRun(SL.Runs[0]).Embed.Get('_inline', False) then
      begin
        L.IsEmbed := True;
        L.EmbedType := TParchRun(SL.Runs[0]).Embed.Get('_type', '');
        L.EmbedSrc := TParchRun(SL.Runs[0]).Embed.Get('source', '');
        if L.EmbedType = 'image' then
        begin
          Pic := GetPicture(L.EmbedSrc);
          if (Pic <> nil) and (Pic.Width > 0) then
          begin
            L.EmbedW := Pic.Width;
            L.EmbedH := Pic.Height;
            if L.EmbedW > Avail then
            begin
              L.EmbedH := L.EmbedH * Avail div L.EmbedW;
              L.EmbedW := Avail;
            end;
          end
          else
          begin
            L.EmbedW := Min(Avail, ScaleMetric(220));
            L.EmbedH := ScaleMetric(90);
          end;
        end
        else
        begin
          L.EmbedW := Avail;
          L.EmbedH := ScaleMetric(12);
        end;
        L.W[0] := L.EmbedW;
        SetLength(L.Rows, 1);
        L.Rows[0].A := 0;
        L.Rows[0].B := 1;
        L.Rows[0].X0 := L.LeftOff;
        L.Rows[0].Y := RowY;
        L.Rows[0].H := L.EmbedH + ScaleMetric(6);
        Inc(RowY, L.Rows[0].H);
      end
      else
      begin
        // larguras
        N := SL.Len;
        K := 0;
        while K < N do
        begin
          Ch := L.Text[K + 1];
          Key := KeyFor(L, L.SIdx[K]);
          if IsHighSur(Ch) and (K + 1 < N) and IsLowSur(L.Text[K + 2]) then
          begin
            L.W[K] := MeasureStr(Key, Copy(L.Text, K + 1, 2));
            L.W[K + 1] := 0;
            Inc(K, 2);
          end
          else
          begin
            if Ch = EmbedChar then L.W[K] := ScaleMetric(18) else L.W[K] := CharWidth(Key, Ch);
            Inc(K);
          end;
        end;
        // quebra de linhas (greedy, em espaços)
        A := 0;
        X := 0;
        LastBreak := -1;
        K := 0;
        while K < N do
        begin
          if (L.Text[K + 1] <> ' ') and (K > A) and (X + L.W[K] > Avail) then
          begin
            if LastBreak > A then
            begin
              AddRow(A, LastBreak, False);
              A := LastBreak;
              K := A;
            end
            else
              begin
                AddRow(A, K, False);
                A := K;
              end;
            X := 0;
            LastBreak := -1;
            Continue;
          end;
          Inc(X, L.W[K]);
          if L.Text[K + 1] = ' ' then LastBreak := K + 1;
          Inc(K);
        end;
        AddRow(A, N, True);
      end;
      L.H := RowY + L.SpAfter;
      Inc(Y, L.H);
    end;
    FDocH := Y + Pad;
  finally
    Src.Free;
  end;
end;

function TModernParchmentEdit.EffectiveCornerRadius: Integer;
begin
  Result := 0;
  if FRoundedCorners then
    Result := Min(Min(ClientWidth, ClientHeight) div 2,
      ScaleMetric(Min(FCornerRadius, Max(ClientWidth, ClientHeight))));
end;

function TModernParchmentEdit.ContentBottom: Integer;
begin
  Result := Max(1, ClientHeight - ScrollBarInset);
end;

function TModernParchmentEdit.ContentMargin: Integer;
begin
  Result := Max(ScrollBarInset, ScaleMetric(FPad));
end;

function TModernParchmentEdit.ScrollBarInset: Integer;
begin
  Result := Max(ScaleMetric(1), EffectiveCornerRadius);
end;

function TModernParchmentEdit.ScrollBarWidth: Integer;
begin
  Result := EnsureRange(ClientWidth - 2 * ScrollBarInset - 1, 0, ScaleMetric(16));
end;

procedure TModernParchmentEdit.UpdateScrollBar;
var
  Inset, BarWidth, Page: Integer;
begin
  Inset := ScrollBarInset;
  BarWidth := ScrollBarWidth;
  Page := ContentBottom;
  FScrollNeeded := (FLayoutScrollWidth > 0) and (FDocH > Page);
  FScrollY := EnsureRange(FScrollY, 0, Max(0, FDocH - Page));
  FInScrollUpdate := True;
  try
    if FScrollNeeded then
    begin
      FVScroll.SetBounds(ClientWidth - BarWidth - Inset, Inset, BarWidth,
        ClientHeight - 2 * Inset);
      FVScroll.SetParams(FScrollY, 0, FDocH - 1, Page);
      FVScroll.LargeChange := Min(High(TScrollBarInc),
        Max(ScaleMetric(20), Page - ScaleMetric(40)));
      FVScroll.SmallChange := ScaleMetric(24);
    end;
    FVScroll.Visible := FScrollNeeded;
  finally
    FInScrollUpdate := False;
  end;
end;

procedure TModernParchmentEdit.VScrollChange(Sender: TObject);
begin
  if FInScrollUpdate then Exit;
  FScrollY := FVScroll.Position;
  Invalidate;
end;

procedure TModernParchmentEdit.SetScrollY(V: Integer);
begin
  V := EnsureRange(V, 0, Max(0, FDocH - ContentBottom));
  if V = FScrollY then Exit;
  FScrollY := V;
  FInScrollUpdate := True;
  try
    if FScrollNeeded then
      FVScroll.Position := V;
  finally
    FInScrollUpdate := False;
  end;
  Invalidate;
end;

procedure TModernParchmentEdit.Resize;
begin
  inherited Resize;
  FLayoutDirty := True;
  Invalidate;
end;

{ ---------------- posições <-> pixels ---------------- }

function TModernParchmentEdit.LineIndexOfPos(Idx: Integer): Integer;
var
  Lo, Hi, Mid: Integer;
begin
  EnsureLayout;
  Result := 0;
  Lo := 0;
  Hi := FLines.Count - 1;
  while Lo <= Hi do
  begin
    Mid := (Lo + Hi) div 2;
    if Line(Mid).Start <= Idx then
    begin
      Result := Mid;
      Lo := Mid + 1;
    end
    else
      Hi := Mid - 1;
  end;
end;

function TModernParchmentEdit.LineIndexOfY(Y: Integer): Integer;
var
  Lo, Hi, Mid: Integer;
begin
  Result := 0;
  Lo := 0;
  Hi := FLines.Count - 1;
  while Lo <= Hi do
  begin
    Mid := (Lo + Hi) div 2;
    if Line(Mid).Y <= Y then
    begin
      Result := Mid;
      Lo := Mid + 1;
    end
    else
      Hi := Mid - 1;
  end;
end;

function TModernParchmentEdit.RowOfRel(L: TLLine; Rel: Integer): Integer;
var
  R: Integer;
begin
  for R := 0 to High(L.Rows) - 1 do
    if Rel < L.Rows[R].B then Exit(R);
  Result := High(L.Rows);
end;

function TModernParchmentEdit.XOfChar(L: TLLine; const Rw: TLRow; K: Integer): Integer;
var
  J: Integer;
begin
  Result := ContentMargin + Rw.X0;
  if L.IsEmbed then
  begin
    if K >= 1 then Inc(Result, L.EmbedW);
    Exit;
  end;
  for J := Rw.A to K - 1 do Inc(Result, L.W[J]);
end;

procedure TModernParchmentEdit.IndexToPoint(Idx: Integer; out X, Y, H: Integer);
var
  L: TLLine;
  Rel, R: Integer;
  Rw: TLRow;
begin
  EnsureLayout;
  L := Line(LineIndexOfPos(Idx));
  Rel := EnsureRange(Idx - L.Start, 0, L.Len);
  R := RowOfRel(L, Rel);
  Rw := L.Rows[R];
  X := XOfChar(L, Rw, Rel);
  Y := L.Y + Rw.Y;
  H := Rw.H;
end;

function TModernParchmentEdit.IndexAt(X, Y: Integer): Integer;
var
  DY, LI, R, K, Acc: Integer;
  L: TLLine;
  Rw: TLRow;
begin
  EnsureLayout;
  DY := Y + FScrollY;
  if DY < 0 then Exit(0);
  LI := LineIndexOfY(DY);
  L := Line(LI);
  if (LI = FLines.Count - 1) and (DY >= L.Y + L.H) then Exit(FDoc.TextLength - 1);
  R := High(L.Rows);
  for K := 0 to High(L.Rows) do
    if DY < L.Y + L.Rows[K].Y + L.Rows[K].H then
    begin
      R := K;
      Break;
    end;
  Rw := L.Rows[R];
  if L.IsEmbed then
  begin
    if X < ContentMargin + Rw.X0 + L.EmbedW div 2 then Exit(L.Start) else Exit(L.Start + 1);
  end;
  Acc := ContentMargin + Rw.X0;
  for K := Rw.A to Rw.B - 1 do
  begin
    if X < Acc + (L.W[K] + 1) div 2 then Exit(L.Start + K);
    Inc(Acc, L.W[K]);
  end;
  if R < High(L.Rows) then Result := L.Start + Max(Rw.A, Rw.B - 1)
  else Result := L.Start + Rw.B;
end;

function TModernParchmentEdit.FixPos(P: Integer): Integer;
var
  T: UnicodeString;
begin
  Result := P;
  T := FDoc.Text;
  if (P > 0) and (P < Length(T)) and IsHighSur(T[P]) and IsLowSur(T[P + 1]) then Inc(Result);
end;

procedure TModernParchmentEdit.ScrollToCaret;
var
  X, Y, H: Integer;
begin
  IndexToPoint(FCaret, X, Y, H);
  if Y < FScrollY + ScrollBarInset then
    SetScrollY(Y - ScrollBarInset - ScaleMetric(4))
  else if Y + H > FScrollY + ContentBottom then
    SetScrollY(Y + H - ContentBottom + ScaleMetric(4));
end;

{ ---------------- pintura ---------------- }

procedure TModernParchmentEdit.EraseBackground(DC: HDC);
begin
  // tudo é desenhado em Paint (evita flicker)
end;

function TModernParchmentEdit.MarkerRect(L: TLLine): TRect;
var
  X, Y, Pad, Indent, Side: Integer;
begin
  Pad := ContentMargin;
  Indent := ScaleMetric(IndentPx);
  Side := ScaleMetric(13);
  X := Pad + L.Indent * Indent + ScaleMetric(6);
  Y := L.Y - FScrollY + L.SpBefore + (L.Rows[0].H - Side) div 2;
  Result := Rect(X, Y, X + Side, Y + Side);
end;

procedure TModernParchmentEdit.PaintLine(L: TLLine; Oy: Integer);
var
  C: TCanvas;
  R, K, X, X1, X2, Ry, Lo, Hi, SA, SB, CurSI, CurKey, Key, Tx, Ty: Integer;
  Rw: TLRow;
  St: TRunStyle;
  Bg: TColor;
  NlSel: Boolean;
  Ex: TFontStyles;
  S: UnicodeString;
  Rc: TRect;
  Pic: TPicture;
  Lbl: string;
  Pad, Indent: Integer;
begin
  C := Canvas;
  SA := Min(FAnchor, FCaret) - L.Start;
  SB := Max(FAnchor, FCaret) - L.Start;
  Pad := ContentMargin;
  Indent := ScaleMetric(IndentPx);
  X1 := Pad + L.Indent * Indent;

  // decoração de bloco
  if L.Block = 'code' then
  begin
    C.Brush.Style := bsSolid;
    C.Brush.Color := FPaintCodeBackground;
    C.FillRect(Rect(X1, Oy, ClientWidth - FLayoutScrollWidth - Pad, Oy + L.H));
  end
  else if L.Block = 'quote' then
  begin
    C.Brush.Style := bsSolid;
    C.Brush.Color := FPaintQuoteColor;
    C.FillRect(Rect(X1 + ScaleMetric(4), Oy, X1 + ScaleMetric(7), Oy + L.H));
  end;

  for R := 0 to High(L.Rows) do
  begin
    Rw := L.Rows[R];
    Ry := Oy + Rw.Y;
    if (Ry > ClientHeight) or (Ry + Rw.H < 0) then Continue;

    if L.IsEmbed then
    begin
      Rc := Rect(Pad + Rw.X0, Ry + ScaleMetric(3),
        Pad + Rw.X0 + L.EmbedW, Ry + ScaleMetric(3) + L.EmbedH);
      if L.EmbedType = 'hr' then
      begin
        C.Pen.Color := FPaintBorderColor;
        C.Pen.Width := Max(1, ScaleMetric(2));
        C.MoveTo(Rc.Left, Ry + Rw.H div 2);
        C.LineTo(Rc.Right, Ry + Rw.H div 2);
        C.Pen.Width := Max(1, ScaleMetric(1));
      end
      else if L.EmbedType = 'image' then
      begin
        Pic := GetPicture(L.EmbedSrc);
        if Pic <> nil then C.StretchDraw(Rc, Pic.Graphic)
        else
        begin
          C.Brush.Style := bsSolid;
          C.Brush.Color := $00F0F0F0;
          C.Pen.Color := clSilver;
          C.Rectangle(Rc);
          C.Brush.Style := bsClear;
          C.Font.Color := FPaintTextColor;
          ApplyFont(C, 0, []);
          C.TextOut(Rc.Left + ScaleMetric(8), Rc.Top + ScaleMetric(8),
            UTF8Encode('[image] ' + UnicodeString(L.EmbedSrc)));
        end;
      end;
      if (SA <= 0) and (SB >= 1) and (FAnchor <> FCaret) then
      begin
        C.Brush.Style := bsClear;
        C.Pen.Color := clHighlight;
        C.Pen.Width := Max(1, ScaleMetric(2));
        C.Rectangle(Rc.Left - ScaleMetric(1), Rc.Top - ScaleMetric(1),
          Rc.Right + ScaleMetric(1), Rc.Bottom + ScaleMetric(1));
        C.Pen.Width := Max(1, ScaleMetric(1));
      end;
      Continue;
    end;

    // passe 1: fundos (código inline, cor de fundo) e seleção
    C.Brush.Style := bsSolid;
    X := Pad + Rw.X0;
    for K := Rw.A to Rw.B - 1 do
    begin
      St := FStyles[L.SIdx[K]];
      Bg := St.Bg;
      if (Bg = clNone) and St.Code and (L.Block <> 'code') then Bg := FPaintCodeBackground;
      if (Bg <> clNone) and (L.W[K] > 0) then
      begin
        C.Brush.Color := Bg;
        C.FillRect(Rect(X, Ry, X + L.W[K], Ry + Rw.H));
      end;
      Inc(X, L.W[K]);
    end;
    if FAnchor <> FCaret then
    begin
      Lo := Max(Rw.A, SA);
      Hi := Min(Rw.B, SB);
      NlSel := (R = High(L.Rows)) and (SB > L.Len) and (SA <= L.Len);
      if (Lo <= Hi) and ((Lo < Hi) or NlSel) then
      begin
        X1 := XOfChar(L, Rw, Lo);
        X2 := XOfChar(L, Rw, Hi);
        if NlSel then Inc(X2, ScaleMetric(6));
        C.Brush.Color := FPaintSelectionColor;
        C.FillRect(Rect(X1, Ry, X2, Ry + Rw.H));
      end;
    end;

    // passe 2: texto
    C.Brush.Style := bsClear;
    CurSI := -1;
    CurKey := -1;
    X := Pad + Rw.X0;
    K := Rw.A;
    while K < Rw.B do
    begin
      if IsLowSur(L.Text[K + 1]) and (L.W[K] = 0) then
      begin
        Inc(K);
        Continue;
      end;
      if (L.Text[K + 1] <> ' ') and (L.Text[K + 1] <> #9) then
      begin
        if L.Text[K + 1] = EmbedChar then
        begin
          C.Pen.Color := clGray;
          C.Brush.Style := bsClear;
          C.Rectangle(X + ScaleMetric(1), Ry + ScaleMetric(2),
            X + L.W[K] - ScaleMetric(1), Ry + Rw.H - ScaleMetric(2));
        end
        else
        begin
          St := FStyles[L.SIdx[K]];
          Key := KeyFor(L, L.SIdx[K]);
          if (L.SIdx[K] <> CurSI) or (Key <> CurKey) then
          begin
            Ex := [];
            if St.Underline or (St.Link <> '') then Include(Ex, fsUnderline);
            if St.Strike then Include(Ex, fsStrikeOut);
            ApplyFont(C, Key, Ex);
            CurSI := L.SIdx[K];
            CurKey := Key;
          end;
          if St.Fg <> clNone then C.Font.Color := St.Fg
          else if St.Link <> '' then C.Font.Color := FPaintLinkColor
          else C.Font.Color := FPaintTextColor;
          if IsHighSur(L.Text[K + 1]) and (K + 1 < Rw.B) then S := Copy(L.Text, K + 1, 2)
          else S := L.Text[K + 1];
          if (FAnchor <> FCaret) and
             (L.Start + K >= Min(FAnchor, FCaret)) and
             (L.Start + K < Max(FAnchor, FCaret)) then
            C.Font.Color := FPaintSelectionTextColor;
          Ty := Ry + Rw.H - FontH(Key) - ScaleMetric(1);
          C.TextOut(X, Ty, UTF8Encode(S));
        end;
      end;
      Inc(X, L.W[K]);
      Inc(K);
    end;

    // marcador de lista na primeira linha visual
    if R = 0 then
    begin
      Tx := Pad + L.Indent * Indent;
      if L.Block = 'ul' then
      begin
        C.Brush.Style := bsSolid;
        C.Brush.Color := FPaintTextColor;
        C.Pen.Color := FPaintTextColor;
        C.Ellipse(Tx + ScaleMetric(11), Ry + Rw.H div 2 - ScaleMetric(3),
          Tx + ScaleMetric(17), Ry + Rw.H div 2 + ScaleMetric(3));
      end
      else if L.Block = 'ol' then
      begin
        Lbl := NumberLabel(L.Indent, L.Number);
        ApplyFont(C, 0, []);
        C.Font.Color := FPaintTextColor;
        C.Brush.Style := bsClear;
        C.TextOut(Tx + Indent - ScaleMetric(6) - C.TextWidth(Lbl),
          Ry + Rw.H - FontH(0) - ScaleMetric(1), Lbl);
      end
      else if L.Block = 'cl' then
      begin
        Rc := MarkerRect(L);
        C.Brush.Style := bsSolid;
        C.Brush.Color := clWhite;
        C.Pen.Color := clGray;
        C.Rectangle(Rc);
        if L.Checked then
        begin
          C.Pen.Color := clHighlight;
          C.Pen.Width := Max(1, ScaleMetric(2));
          C.MoveTo(Rc.Left + ScaleMetric(3), Rc.Top + ScaleMetric(7));
          C.LineTo(Rc.Left + ScaleMetric(6), Rc.Top + ScaleMetric(10));
          C.LineTo(Rc.Left + ScaleMetric(11), Rc.Top + ScaleMetric(3));
          C.Pen.Width := Max(1, ScaleMetric(1));
        end;
      end;
    end;
  end;
end;

procedure TModernParchmentEdit.Paint;
var
  I, X, Y, H: Integer;
  L: TLLine;
  Palette: TModernTheme;
  Surface, BorderInk: TColor;
  Radius, Inset, ContentRight, ClipState: Integer;
begin
  inherited Paint;
  EnsureLayout;
  Palette := TModernControlTheme.PaletteOf(FThemeBinding);
  Surface := GetRGBColorResolvingParent;
  FPaintTextColor := Font.Color;
  FPaintLinkColor := FLinkColor;
  FPaintCodeBackground := FCodeBackground;
  FPaintSelectionColor := FSelectionColor;
  FPaintSelectionTextColor := Font.Color;
  FPaintQuoteColor := FQuoteColor;
  BorderInk := FBorderColor;
  FPaintFocusColor := FFocusColor;
  if Palette <> nil then
  begin
    if IsEnabled then
    begin
      Surface := Palette.SurfaceColor;
      FPaintTextColor := Palette.TextColor;
      FPaintLinkColor := Palette.EffectiveAccentColor;
      FPaintCodeBackground := Palette.CanvasColor;
      FPaintSelectionColor := Palette.SelectionColor;
      FPaintSelectionTextColor := Palette.TextColor;
      FPaintQuoteColor := Palette.CanvasColor;
    end
    else
    begin
      Surface := Palette.CanvasColor;
      FPaintTextColor := Palette.MutedTextColor;
      FPaintLinkColor := Palette.MutedTextColor;
      FPaintCodeBackground := Palette.CanvasColor;
      FPaintSelectionColor := Palette.EffectiveDividerColor;
      FPaintSelectionTextColor := Palette.MutedTextColor;
      FPaintQuoteColor := Palette.CanvasColor;
    end;
    BorderInk := Palette.BorderColor;
    FPaintFocusColor := Palette.FocusColor;
  end
  else if not IsEnabled then
  begin
    Surface := clBtnFace;
    FPaintTextColor := clGrayText;
    FPaintLinkColor := clGrayText;
    FPaintSelectionColor := clBtnShadow;
    FPaintSelectionTextColor := clGrayText;
  end;
  if Focused and IsEnabled then
    BorderInk := FPaintFocusColor;
  FPaintBorderColor := BorderInk;
  Radius := EffectiveCornerRadius;
  if Radius > 0 then
  begin
    {$IFDEF LCLCocoa}
    ClearModernAlphaWindow(Self);
    {$ELSE}
    PaintModernSurface(Canvas, ClientRect, ModernParentSurfaceColor(Self));
    {$ENDIF}
    DrawModernRoundedRect(Canvas, ClientRect, Radius, Max(1, ScaleMetric(1)),
      Surface, BorderInk, clNone, GetCanvasScaleFactor);
  end
  else
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := Surface;
    Canvas.FillRect(ClientRect);
    if BorderInk <> clNone then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.Pen.Color := BorderInk;
      Canvas.Pen.Width := 1;
      Canvas.Rectangle(ClientRect);
    end;
  end;
  Inset := ScrollBarInset;
  ContentRight := ClientWidth - Inset;
  if FScrollNeeded then
    ContentRight := FVScroll.Left;
  if (ContentRight <= Inset) or (ContentBottom <= Inset) then Exit;
  ClipState := SaveDC(Canvas.Handle);
  try
    IntersectClipRect(Canvas.Handle, Inset, Inset, ContentRight, ContentBottom);
    I := LineIndexOfY(FScrollY);
    while I < FLines.Count do
    begin
      L := Line(I);
      if L.Y - FScrollY >= ContentBottom then Break;
      if L.Y + L.H - FScrollY >= 0 then PaintLine(L, L.Y - FScrollY);
      Inc(I);
    end;
    if Focused and IsEnabled and FCaretOn and (FAnchor = FCaret) and not FReadOnly then
    begin
      IndexToPoint(FCaret, X, Y, H);
      Canvas.Pen.Style := psSolid;
      Canvas.Pen.Width := Max(1, ScaleMetric(2));
      Canvas.Pen.Color := FPaintTextColor;
      Canvas.MoveTo(X, Y - FScrollY + 1);
      Canvas.LineTo(X, Y - FScrollY + H - 1);
      Canvas.Pen.Width := Max(1, ScaleMetric(1));
    end;
  finally
    RestoreDC(Canvas.Handle, ClipState);
  end;
end;

procedure TModernParchmentEdit.BlinkTimer(Sender: TObject);
begin
  if FReadOnly or not Focused then Exit;
  FCaretOn := not FCaretOn;
  Invalidate;
end;

procedure TModernParchmentEdit.DoEnter;
begin
  inherited DoEnter;
  FCaretOn := True;
  FBlink.Enabled := not FReadOnly;
  Invalidate;
end;

procedure TModernParchmentEdit.DoExit;
begin
  inherited DoExit;
  FBlink.Enabled := False;
  FDragging := False;
  MouseCapture := False;
  FCaretOn := False;
  Invalidate;
end;

{ ---------------- seleção ---------------- }

function TModernParchmentEdit.HasSelection: Boolean;
begin
  Result := FAnchor <> FCaret;
end;

function TModernParchmentEdit.GetSelStart: Integer;
begin
  Result := Min(FAnchor, FCaret);
end;

function TModernParchmentEdit.GetSelLength: Integer;
begin
  Result := Abs(FAnchor - FCaret);
end;

procedure TModernParchmentEdit.SetSelStart(V: Integer);
begin
  SetSel(V, V);
end;

procedure TModernParchmentEdit.SetSelLength(V: Integer);
begin
  SetSel(SelStart, SelStart + EnsureRange(V, 0,
    FDoc.TextLength - 1 - SelStart));
end;

procedure TModernParchmentEdit.SetSel(AAnchor, ACaret: Integer);
var
  Mx: Integer;
begin
  Mx := FDoc.TextLength - 1;
  AAnchor := FixPos(EnsureRange(AAnchor, 0, Mx));
  ACaret := FixPos(EnsureRange(ACaret, 0, Mx));
  if (AAnchor = FAnchor) and (ACaret = FCaret) then Exit;
  FAnchor := AAnchor;
  FCaret := ACaret;
  FTypingValid := False;
  FTypingChain := False;
  FCaretOn := True;
  Invalidate;
  NotifyState;
  if Assigned(FOnSelectionChange) then FOnSelectionChange(Self);
end;

procedure TModernParchmentEdit.SelectAll;
begin
  SetSel(0, FDoc.TextLength - 1);
end;

procedure TModernParchmentEdit.AttachListener(AListener: TNotifyEvent);
var
  I: Integer;
begin
  if not Assigned(AListener) then Exit;
  for I := 0 to High(FListeners) do
    if CompareMem(@FListeners[I], @AListener, SizeOf(TNotifyEvent)) then Exit;
  SetLength(FListeners, Length(FListeners) + 1);
  FListeners[High(FListeners)] := AListener;
end;

procedure TModernParchmentEdit.DetachListener(AListener: TNotifyEvent);
var
  I, J: Integer;
begin
  for I := High(FListeners) downto 0 do
    if CompareMem(@FListeners[I], @AListener, SizeOf(TNotifyEvent)) then
    begin
      for J := I to High(FListeners) - 1 do FListeners[J] := FListeners[J + 1];
      SetLength(FListeners, Length(FListeners) - 1);
    end;
end;

procedure TModernParchmentEdit.NotifyState;
var
  Listeners: array of TNotifyEvent;
  I: Integer;
begin
  Listeners := Copy(FListeners, 0, Length(FListeners));
  for I := 0 to High(Listeners) do
    if Assigned(Listeners[I]) then Listeners[I](Self);
end;

procedure TModernParchmentEdit.DocChanged(Sender: TObject);
var
  Mx, OldAnchor, OldCaret: Integer;
begin
  FLayoutDirty := True;
  Mx := FDoc.TextLength - 1;
  OldAnchor := FAnchor;
  OldCaret := FCaret;
  FAnchor := FixPos(EnsureRange(FAnchor, 0, Mx));
  FCaret := FixPos(EnsureRange(FCaret, 0, Mx));
  Invalidate;
  NotifyState;
  if ((OldAnchor <> FAnchor) or (OldCaret <> FCaret)) and
     Assigned(FOnSelectionChange) then FOnSelectionChange(Self);
  if Assigned(FOnChange) then FOnChange(Self);
end;

{ ---------------- conteúdo ---------------- }

procedure TModernParchmentEdit.Clear;
begin
  FScrollY := 0;
  FTypingValid := False;
  FTypingChain := False;
  FreeAndNil(FTypingAttrs);
  FDoc.Clear;
end;

function TModernParchmentEdit.GetAsJSON: string;
begin
  Result := FDoc.SaveToJSON;
end;

procedure TModernParchmentEdit.SetAsJSON(const V: string);
var
  Parsed: TParchDocument;
  OldAnchor, OldCaret: Integer;
begin
  Parsed := TParchDocument.Create;
  try
    Parsed.LoadFromJSON(V);
    OldAnchor := FAnchor;
    OldCaret := FCaret;
    FAnchor := 0;
    FCaret := 0;
    FScrollY := 0;
    FTypingValid := False;
    FTypingChain := False;
    FreeAndNil(FTypingAttrs);
    FDoc.LoadFromJSON(Parsed.SaveToJSON);
    if ((OldAnchor <> 0) or (OldCaret <> 0)) and
       Assigned(FOnSelectionChange) then FOnSelectionChange(Self);
  finally
    Parsed.Free;
  end;
end;

function TModernParchmentEdit.GetPlainText: string;
begin
  Result := DocumentToPlainText(FDoc);
end;

procedure TModernParchmentEdit.LoadFromFile(const FileName: string);
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  try
    SL.LoadFromFile(FileName);
    SetAsJSON(SL.Text);
  finally
    SL.Free;
  end;
end;

procedure TModernParchmentEdit.SaveToFile(const FileName: string);
begin
  FDoc.SaveToFile(FileName);
end;

function TModernParchmentEdit.ExportHTML: string;
begin
  Result := DocumentToHTML(FDoc);
end;

{ ---------------- edição ---------------- }

function TModernParchmentEdit.InheritAttrs(Index: Integer): TJSONObject;
var
  T: UnicodeString;
  Nxt: TJSONObject;
  V, V2: TJSONData;
  Idx: Integer;
begin
  Result := nil;
  T := FDoc.Text;
  if (Index > 0) and (Index <= Length(T)) and (T[Index] <> #10) then
  begin
    Result := FDoc.AttrsAt(Index - 1);
    if Result = nil then Exit;
    Idx := Result.IndexOfName('a');   // links não "vazam" para além do fim
    if Idx >= 0 then
    begin
      V2 := nil;
      Nxt := nil;
      if (Index < Length(T)) and (T[Index + 1] <> #10) then Nxt := FDoc.AttrsAt(Index);
      try
        if Nxt <> nil then V2 := Nxt.Find('a');
        V := Result.Items[Idx];
        if (V2 = nil) or (V2.AsJSON <> V.AsJSON) then Result.Delete(Idx);
      finally
        Nxt.Free;
      end;
    end;
    if Result.Count = 0 then FreeAndNil(Result);
  end
  else if (Index < Length(T)) and (T[Index + 1] <> #10) then
    Result := FDoc.AttrsAt(Index);   // início de linha: herda do primeiro caractere
end;

procedure TModernParchmentEdit.InsertText(const S: UnicodeString);
var
  A: TJSONObject;
  Idx: Integer;
  Coal: Boolean;
begin
  if FReadOnly or (S = '') then Exit;
  Idx := SelStart;
  if FTypingValid then A := ComposeAttrs(FTypingAttrs, nil, False)
  else A := InheritAttrs(Idx);
  Coal := FTypingChain and not HasSelection and (S <> #10) and
    (GetTickCount64 - FLastTick < 1500);
  try
    FDoc.Replace(Idx, SelLength, S, A, Coal);
  finally
    A.Free;
  end;
  SetSel(Idx + Length(S), Idx + Length(S));
  FTypingChain := True;
  FLastTick := GetTickCount64;
  ScrollToCaret;
end;

procedure TModernParchmentEdit.DeleteSelection;
var
  A: Integer;
begin
  if FReadOnly or not HasSelection then Exit;
  A := SelStart;
  FDoc.Replace(A, SelLength, '');
  SetSel(A, A);
end;

procedure TModernParchmentEdit.DoBackspace;
var
  aText: UnicodeString;
  Start: Integer;
begin
  if FReadOnly then Exit;
  if HasSelection then
  begin
    DeleteSelection;
    Exit;
  end;
  if FCaret <= 0 then Exit;
  aText := FDoc.Text;
  Start := FCaret - 1;
  if (Start > 0) and IsLowSur(aText[Start + 1]) and IsHighSur(aText[Start]) then
    Dec(Start);
  FDoc.Replace(Start, FCaret - Start, '');
  SetSel(Start, Start);
  ScrollToCaret;
end;

procedure TModernParchmentEdit.DoDelete;
var
  aText: UnicodeString;
  Count: Integer;
begin
  if FReadOnly then Exit;
  if HasSelection then
  begin
    DeleteSelection;
    Exit;
  end;
  if FCaret >= FDoc.TextLength - 1 then Exit;
  aText := FDoc.Text;
  Count := 1;
  if IsHighSur(aText[FCaret + 1]) and (FCaret + 2 <= Length(aText)) and
     IsLowSur(aText[FCaret + 2]) then
    Inc(Count);
  FDoc.Replace(FCaret, Count, '');
  SetSel(FCaret, FCaret);
  ScrollToCaret;
end;

procedure TModernParchmentEdit.HandleEnter;
var
  NewC: Integer;
begin
  if FReadOnly then Exit;
  FDoc.BeginGroup;
  try
    if HasSelection then DeleteSelection;
    NewC := FDoc.InsertLineBreak(FCaret);
    SetSel(NewC, NewC);
  finally
    FDoc.EndGroup;
  end;
  ScrollToCaret;
end;

{ ---------------- histórico ---------------- }

function TModernParchmentEdit.CanUndo: Boolean;
begin
  Result := (not FReadOnly) and FDoc.CanUndo;
end;

function TModernParchmentEdit.CanRedo: Boolean;
begin
  Result := (not FReadOnly) and FDoc.CanRedo;
end;

procedure TModernParchmentEdit.AfterHistory(const Before: UnicodeString);
var
  After: UnicodeString;
  P, S, MinL: Integer;
begin
  After := FDoc.Text;
  FTypingChain := False;
  if After = Before then Exit;            // só formatação mudou: mantém seleção
  MinL := Min(Length(After), Length(Before));
  P := 0;
  while (P < MinL) and (After[P + 1] = Before[P + 1]) do Inc(P);
  S := 0;
  while (S < MinL - P) and (After[Length(After) - S] = Before[Length(Before) - S]) do Inc(S);
  P := Length(After) - S;
  SetSel(P, P);
  ScrollToCaret;
end;

procedure TModernParchmentEdit.Undo;
var
  B: UnicodeString;
begin
  if not CanUndo then Exit;
  B := FDoc.Text;
  FDoc.Undo;
  AfterHistory(B);
end;

procedure TModernParchmentEdit.Redo;
var
  B: UnicodeString;
begin
  if not CanRedo then Exit;
  B := FDoc.Text;
  FDoc.Redo;
  AfterHistory(B);
end;

{ ---------------- clipboard ---------------- }

procedure TModernParchmentEdit.CopyToClipboard;
var
  Sl: TDelta;
  Js, Txt: string;
  MsD, MsT: TMemoryStream;
begin
  if not HasSelection then Exit;
  Txt := UTF8Encode(FDoc.PlainText(SelStart, SelLength));
  Sl := FDoc.GetSlice(SelStart, SelLength);
  MsD := TMemoryStream.Create;
  MsT := TMemoryStream.Create;
  try
    Js := Sl.ToJSON;
    MsD.WriteBuffer(Js[1], Length(Js));
    if Txt <> '' then MsT.WriteBuffer(Txt[1], Length(Txt));
    Clipboard.Open;
    try
      Clipboard.Clear;
      Clipboard.AddFormat(PredefinedClipboardFormat(pcfText), MsT);
      Clipboard.AddFormat(FClipFmt, MsD);
    finally
      Clipboard.Close;
    end;
  finally
    MsD.Free;
    MsT.Free;
    Sl.Free;
  end;
end;

procedure TModernParchmentEdit.CutToClipboard;
begin
  if FReadOnly or not HasSelection then Exit;
  CopyToClipboard;
  DeleteSelection;
end;

procedure TModernParchmentEdit.PasteFromClipboard;
var
  MS: TMemoryStream;
  Js, Txt: string;
  D: TDelta;
  Idx: Integer;
  Done, ValidDelta: Boolean;
begin
  if FReadOnly then Exit;
  Done := False;
  if Clipboard.HasFormat(FClipFmt) then
  begin
    MS := TMemoryStream.Create;
    D := TDelta.Create;
    try
      Clipboard.GetFormat(FClipFmt, MS);
      MS.Position := 0;
      SetLength(Js, MS.Size);
      if MS.Size > 0 then MS.ReadBuffer(Js[1], MS.Size);
      ValidDelta := True;
      try
        D.LoadFromJSON(Js);
      except
        on E: EJSONParser do ValidDelta := False;
        on E: Exception do
          if E.Message = 'Delta JSON inválido' then
            ValidDelta := False
          else
            raise;
      end;
      if ValidDelta then
      begin
        if D.DocLength > 0 then
        begin
          Idx := SelStart;
          FDoc.InsertDelta(Idx, SelLength, D);
          SetSel(Idx + D.DocLength, Idx + D.DocLength);
        end;
        Done := True;
      end;
    finally
      D.Free;
      MS.Free;
    end;
  end;
  if not Done then
  begin
    Txt := Clipboard.AsText;
    Txt := StringReplace(Txt, #13#10, #10, [rfReplaceAll]);
    Txt := StringReplace(Txt, #13, #10, [rfReplaceAll]);
    if Txt <> '' then InsertText(UTF8Decode(Txt));
  end;
  FTypingChain := False;
  ScrollToCaret;
end;

{ ---------------- formatação ---------------- }

function AttrStr(A: TJSONObject; const Key: string): string;
var
  V: TJSONData;
begin
  Result := '';
  if A = nil then Exit;
  V := A.Find(Key);
  if (V <> nil) and (V.JSONType = jtString) then Result := V.AsString;
end;

function AttrInt(A: TJSONObject; const Key: string): Integer;
var
  V: TJSONData;
begin
  Result := 0;
  if A = nil then Exit;
  V := A.Find(Key);
  if (V <> nil) and (V.JSONType = jtNumber) then Result := V.AsInteger;
end;

function TModernParchmentEdit.LineAttrsOfSel: TJSONObject;
begin
  Result := FDoc.AttrsAt(FDoc.LineEndAt(SelStart));
end;

function TModernParchmentEdit.GetCurrentHeading: Integer;
var
  A: TJSONObject;
begin
  A := LineAttrsOfSel;
  try
    Result := AttrInt(A, 'heading');
  finally
    A.Free;
  end;
end;

function TModernParchmentEdit.GetCurrentBlock: string;
var
  A: TJSONObject;
begin
  A := LineAttrsOfSel;
  try
    Result := AttrStr(A, 'block');
  finally
    A.Free;
  end;
end;

function TModernParchmentEdit.GetCurrentAlignment: string;
var
  A: TJSONObject;
begin
  A := LineAttrsOfSel;
  try
    Result := AttrStr(A, 'alignment');
  finally
    A.Free;
  end;
  if Result = '' then Result := 'left';
end;

function TModernParchmentEdit.GetCurrentIndent: Integer;
var
  A: TJSONObject;
begin
  A := LineAttrsOfSel;
  try
    Result := AttrInt(A, 'indent');
  finally
    A.Free;
  end;
end;

function TModernParchmentEdit.IsInlineActive(const Key: string): Boolean;
var
  I: Integer;
  A: TJSONObject;
  T: UnicodeString;
begin
  Result := False;
  if HasSelection then
  begin
    T := FDoc.Text;
    for I := SelStart to SelStart + SelLength - 1 do
      if T[I + 1] <> #10 then
      begin
        A := FDoc.AttrsAt(I);
        Result := AttrIsTrue(A, Key);
        A.Free;
        Exit;
      end;
  end
  else if FTypingValid then
    Result := AttrIsTrue(FTypingAttrs, Key)
  else
  begin
    A := InheritAttrs(FCaret);
    Result := AttrIsTrue(A, Key);
    A.Free;
  end;
end;

procedure TModernParchmentEdit.ApplyInlineValue(const Key: string; Value: TJSONData);
var
  A: TJSONObject;
  Idx: Integer;
begin
  if FReadOnly then
  begin
    Value.Free;
    Exit;
  end;
  if HasSelection then
  begin
    A := TJSONObject.Create;
    try
      if Value = nil then A.Add(Key, TJSONNull.Create) else A.Add(Key, Value);
      FDoc.FormatAttrs(SelStart, SelLength, A, False);
    finally
      A.Free;
    end;
  end
  else
  begin
    // cursor sem seleção: vale para o próximo texto digitado
    if not FTypingValid then
    begin
      FreeAndNil(FTypingAttrs);
      FTypingAttrs := InheritAttrs(FCaret);
      FTypingValid := True;
    end;
    if FTypingAttrs = nil then FTypingAttrs := TJSONObject.Create;
    Idx := FTypingAttrs.IndexOfName(Key);
    if Idx >= 0 then FTypingAttrs.Delete(Idx);
    if Value <> nil then FTypingAttrs.Add(Key, Value);
    NotifyState;
    Invalidate;
  end;
  FTypingChain := False;
end;

procedure TModernParchmentEdit.ToggleInline(const Key: string);
begin
  if not ((Key = 'b') or (Key = 'i') or (Key = 'u') or
    (Key = 's') or (Key = 'c')) then
    raise EArgumentException.CreateFmt('Unsupported inline format: %s', [Key]);
  if IsInlineActive(Key) then ApplyInlineValue(Key, nil)
  else ApplyInlineValue(Key, TJSONBoolean.Create(True));
end;

procedure TModernParchmentEdit.FormatSelInline(const Key: string; Value: TJSONData);
begin
  ApplyInlineValue(Key, Value);
end;

procedure TModernParchmentEdit.SetLink(const URL: string);
var
  S, E: Integer;
  A: TJSONObject;
begin
  if FReadOnly then Exit;
  if (not HasSelection) then
  begin
    // sem seleção: age no link sob o cursor, se houver
    if not (FDoc.AttrRangeAt(FCaret, 'a', S, E) or
       ((FCaret > 0) and FDoc.AttrRangeAt(FCaret - 1, 'a', S, E))) then Exit;
    A := TJSONObject.Create;
    try
      if URL = '' then A.Add('a', TJSONNull.Create) else A.Add('a', URL);
      FDoc.FormatAttrs(S, E - S, A, False);
    finally
      A.Free;
    end;
    Exit;
  end;
  if URL = '' then ApplyInlineValue('a', nil)
  else ApplyInlineValue('a', TJSONString.Create(URL));
end;

function TModernParchmentEdit.GetCurrentLink: string;
var
  A: TJSONObject;
begin
  Result := '';
  if HasSelection then A := FDoc.AttrsAt(SelStart)
  else A := InheritAttrs(FCaret);
  try
    Result := AttrStr(A, 'a');
  finally
    A.Free;
  end;
end;

procedure TModernParchmentEdit.SetForeColor(C: TColor);
begin
  if C = clNone then ApplyInlineValue('fg', nil)
  else ApplyInlineValue('fg', TJSONInt64Number.Create(ColorToARGB(C)));
end;

procedure TModernParchmentEdit.SetBackColor(C: TColor);
begin
  if C = clNone then ApplyInlineValue('bg', nil)
  else ApplyInlineValue('bg', TJSONInt64Number.Create(ColorToARGB(C)));
end;

procedure TModernParchmentEdit.FormatLines(Attrs: TJSONObject);
begin
  if FReadOnly then Exit;
  FDoc.FormatAttrs(SelStart, SelLength, Attrs, True);
  FTypingChain := False;
end;

procedure TModernParchmentEdit.SetHeading(Level: Integer);
begin
  SetHeading(Level, True);
end;

procedure TModernParchmentEdit.SetHeading(Level: Integer; ToggleIfActive: Boolean);
var
  A: TJSONObject;
begin
  if (Level < 0) or (Level > 6) then
    raise ERangeError.Create('Heading level must be between 0 and 6');
  if ToggleIfActive and (GetCurrentHeading = Level) then Level := 0;
  A := TJSONObject.Create;
  try
    if Level > 0 then A.Add('heading', Level) else A.Add('heading', TJSONNull.Create);
    A.Add('block', TJSONNull.Create);
    A.Add('checked', TJSONNull.Create);
    FormatLines(A);
  finally
    A.Free;
  end;
end;

procedure TModernParchmentEdit.SetBlock(const Block: string);
var
  A: TJSONObject;
begin
  if not ((Block = '') or (Block = 'ul') or (Block = 'ol') or
    (Block = 'cl') or (Block = 'quote') or (Block = 'code')) then
    raise EArgumentException.CreateFmt('Unsupported block type: %s', [Block]);
  A := TJSONObject.Create;
  try
    if GetCurrentBlock = Block then A.Add('block', TJSONNull.Create)
    else A.Add('block', Block);
    A.Add('heading', TJSONNull.Create);
    A.Add('checked', TJSONNull.Create);
    FormatLines(A);
  finally
    A.Free;
  end;
end;

procedure TModernParchmentEdit.SetAlignment(const AAlign: string);
var
  A: TJSONObject;
begin
  if not ((AAlign = '') or (AAlign = 'left') or (AAlign = 'center') or
    (AAlign = 'right') or (AAlign = 'justify')) then
    raise EArgumentException.CreateFmt('Unsupported alignment: %s', [AAlign]);
  A := TJSONObject.Create;
  try
    if (AAlign = '') or (AAlign = 'left') then A.Add('alignment', TJSONNull.Create)
    else A.Add('alignment', AAlign);
    FormatLines(A);
  finally
    A.Free;
  end;
end;

procedure TModernParchmentEdit.ChangeIndent(Delta: Integer);
var
  A: TJSONObject;
  N: Integer;
begin
  N := EnsureRange(GetCurrentIndent + Delta, 0, 8);
  A := TJSONObject.Create;
  try
    if N > 0 then A.Add('indent', N) else A.Add('indent', TJSONNull.Create);
    FormatLines(A);
  finally
    A.Free;
  end;
end;

procedure TModernParchmentEdit.ClearFormatting;
const
  Inl: array[0..7] of string = ('b', 'i', 'u', 's', 'c', 'a', 'fg', 'bg');
  Blk: array[0..5] of string = ('block', 'heading', 'alignment', 'indent', 'checked', 'direction');
var
  A: TJSONObject;
  I: Integer;
begin
  if FReadOnly then Exit;
  FDoc.BeginGroup;
  try
    A := TJSONObject.Create;
    try
      for I := 0 to High(Inl) do A.Add(Inl[I], TJSONNull.Create);
      if HasSelection then FDoc.FormatAttrs(SelStart, SelLength, A, False);
    finally
      A.Free;
    end;
    A := TJSONObject.Create;
    try
      for I := 0 to High(Blk) do A.Add(Blk[I], TJSONNull.Create);
      FDoc.FormatAttrs(SelStart, SelLength, A, True);
    finally
      A.Free;
    end;
  finally
    FDoc.EndGroup;
  end;
  if not HasSelection then
  begin
    FreeAndNil(FTypingAttrs);
    FTypingAttrs := TJSONObject.Create;
    FTypingValid := True;
    NotifyState;
  end;
end;

procedure TModernParchmentEdit.InsertBlockEmbed(E: TJSONObject);
var
  NC: Integer;
begin
  try
    if FReadOnly then Exit;
    FDoc.BeginGroup;
    try
      if HasSelection then DeleteSelection;
      FDoc.InsertEmbedLine(FCaret, E, NC);
    finally
      FDoc.EndGroup;
    end;
    SetSel(NC, NC);
    ScrollToCaret;
  finally
    E.Free;
  end;
end;

procedure TModernParchmentEdit.InsertHorizontalRule;
var
  E: TJSONObject;
begin
  E := TJSONObject.Create;
  E.Add('_type', 'hr');
  E.Add('_inline', False);
  InsertBlockEmbed(E);
end;

procedure TModernParchmentEdit.InsertImage(const Source: string);
var
  E: TJSONObject;
begin
  if Source = '' then
    raise EArgumentException.Create('Image source cannot be empty');
  E := TJSONObject.Create;
  E.Add('_type', 'image');
  E.Add('source', Source);
  E.Add('_inline', False);
  InsertBlockEmbed(E);
end;

procedure TModernParchmentEdit.ToggleCheckbox(L: TLLine);
var
  A: TJSONObject;
begin
  if FReadOnly then Exit;
  A := TJSONObject.Create;
  try
    if L.Checked then A.Add('checked', TJSONNull.Create) else A.Add('checked', True);
    FDoc.FormatAttrs(L.Start, 0, A, True);
  finally
    A.Free;
  end;
end;

function TModernParchmentEdit.LinkAtIndex(Idx: Integer): string;
var
  A: TJSONObject;
begin
  Result := '';
  if (Idx >= 0) and (Idx < FDoc.TextLength) then
  begin
    A := FDoc.AttrsAt(Idx);
    try
      Result := AttrStr(A, 'a');
    finally
      A.Free;
    end;
  end;
  if (Result = '') and (Idx > 0) then
  begin
    A := FDoc.AttrsAt(Idx - 1);
    try
      Result := AttrStr(A, 'a');
    finally
      A.Free;
    end;
  end;
end;

{ ---------------- navegação ---------------- }

function TModernParchmentEdit.WordLeft(P: Integer): Integer;
var
  T: UnicodeString;
begin
  T := FDoc.Text;
  Result := P;
  while (Result > 0) and (not IsWordCh(T[Result])) and (T[Result] <> #10) do Dec(Result);
  while (Result > 0) and IsWordCh(T[Result]) do Dec(Result);
  if (Result = P) and (P > 0) then Result := P - 1;
end;

function TModernParchmentEdit.WordRight(P: Integer): Integer;
var
  T: UnicodeString;
  Mx: Integer;
begin
  T := FDoc.Text;
  Mx := Length(T) - 1;
  Result := P;
  while (Result < Mx) and IsWordCh(T[Result + 1]) do Inc(Result);
  while (Result < Mx) and (not IsWordCh(T[Result + 1])) and (T[Result + 1] <> #10) do Inc(Result);
  if (Result = P) and (P < Mx) then Result := P + 1;
end;

procedure TModernParchmentEdit.MoveVertical(Dir: Integer; Extend: Boolean);
var
  X, Y, H, LI, R, TY, P: Integer;
  L: TLLine;
begin
  EnsureLayout;
  IndexToPoint(FCaret, X, Y, H);
  if FDesiredX < 0 then FDesiredX := X;
  LI := LineIndexOfPos(FCaret);
  L := Line(LI);
  R := RowOfRel(L, FCaret - L.Start);
  if Dir < 0 then
  begin
    if R > 0 then TY := L.Y + L.Rows[R - 1].Y + 1
    else if LI > 0 then TY := Line(LI - 1).Y + Line(LI - 1).Rows[High(Line(LI - 1).Rows)].Y + 1
    else TY := -1;
  end
  else
  begin
    if R < High(L.Rows) then TY := L.Y + L.Rows[R + 1].Y + 1
    else TY := L.Y + L.H + 1;
  end;
  if TY < 0 then P := 0 else P := IndexAt(FDesiredX, TY - FScrollY);
  if Extend then SetSel(FAnchor, P) else SetSel(P, P);
  ScrollToCaret;
end;

procedure TModernParchmentEdit.KeyDown(var Key: Word; Shift: TShiftState);
var
  Ctrl, Shf, Handled: Boolean;
  P, X, Y, H, LI, R: Integer;
  L: TLLine;
  S: string;

  procedure Go(NewPos: Integer; KeepX: Boolean);
  begin
    if Shf then SetSel(FAnchor, NewPos) else SetSel(NewPos, NewPos);
    if not KeepX then FDesiredX := -1;
    ScrollToCaret;
  end;

begin
  inherited KeyDown(Key, Shift);
  if Key = 0 then Exit;
  Ctrl := ((ssCtrl in Shift) or (ssMeta in Shift)) and not (ssAlt in Shift);
  Shf := ssShift in Shift;
  Handled := True;
  EnsureLayout;
  case Key of
    VK_LEFT:
      if HasSelection and not Shf and not Ctrl then Go(SelStart, False)
      else if Ctrl then Go(WordLeft(FCaret), False)
      else if (FCaret >= 2) and IsLowSur(FDoc.Text[FCaret]) and IsHighSur(FDoc.Text[FCaret - 1]) then
        Go(FCaret - 2, False)
      else Go(FCaret - 1, False);
    VK_RIGHT:
      if HasSelection and not Shf and not Ctrl then Go(SelStart + SelLength, False)
      else if Ctrl then Go(WordRight(FCaret), False)
      else if (FCaret + 2 <= Length(FDoc.Text)) and IsHighSur(FDoc.Text[FCaret + 1]) and
              IsLowSur(FDoc.Text[FCaret + 2]) then Go(FCaret + 2, False)
      else Go(FCaret + 1, False);
    VK_UP:
      begin
        if HasSelection and not Shf then SetSel(SelStart, SelStart);
        MoveVertical(-1, Shf);
      end;
    VK_DOWN:
      begin
        if HasSelection and not Shf then SetSel(SelStart + SelLength, SelStart + SelLength);
        MoveVertical(1, Shf);
      end;
    VK_HOME:
      if Ctrl then Go(0, False)
      else
      begin
        LI := LineIndexOfPos(FCaret);
        L := Line(LI);
        R := RowOfRel(L, FCaret - L.Start);
        Go(L.Start + L.Rows[R].A, False);
      end;
    VK_END:
      if Ctrl then Go(FDoc.TextLength - 1, False)
      else
      begin
        LI := LineIndexOfPos(FCaret);
        L := Line(LI);
        R := RowOfRel(L, FCaret - L.Start);
        if R < High(L.Rows) then Go(L.Start + Max(L.Rows[R].A, L.Rows[R].B - 1), False)
        else Go(L.Start + L.Rows[R].B, False);
      end;
    VK_PRIOR, VK_NEXT:
      begin
        IndexToPoint(FCaret, X, Y, H);
        if FDesiredX < 0 then FDesiredX := X;
        P := Max(1, ContentBottom - ScrollBarInset);
        if Key = VK_PRIOR then P := -P;
        SetScrollY(FScrollY + P);
        Go(IndexAt(FDesiredX, Y + P - FScrollY), True);
      end;
    VK_BACK: DoBackspace;
    VK_DELETE:
      if Shf and not Ctrl then CutToClipboard else DoDelete;
    VK_RETURN: HandleEnter;
    VK_TAB:
      if FWantTabs and not Ctrl and not FReadOnly then
      begin
        if GetCurrentBlock <> '' then
        begin
          if Shf then ChangeIndent(-1) else ChangeIndent(1);
        end
        else if not Shf then InsertText('    ')
        else Handled := False;
      end
      else Handled := False;
    VK_INSERT:
      if Ctrl then CopyToClipboard
      else if Shf then PasteFromClipboard
      else Handled := False;
  else
    Handled := False;
  end;

  if (not Handled) and Ctrl then
  begin
    Handled := True;
    case Key of
      VK_A: SelectAll;
      VK_C: CopyToClipboard;
      VK_X: CutToClipboard;
      VK_V: PasteFromClipboard;
      VK_Z: if Shf then Redo else Undo;
      VK_Y: Redo;
      VK_B: ToggleInline('b');
      VK_I: ToggleInline('i');
      VK_U: ToggleInline('u');
      VK_K:
        if not FReadOnly then
        begin
          S := GetCurrentLink;
          if InputQuery('Insert link', 'URL (leave empty to remove the link):', S) then SetLink(S);
        end;
    else
      Handled := False;
    end;
  end;
  if Handled then
  begin
    Key := 0;
    FCaretOn := True;
    Invalidate;
  end;
end;

procedure TModernParchmentEdit.UTF8KeyPress(var UTF8Key: TUTF8Char);
begin
  inherited UTF8KeyPress(UTF8Key);
  if FReadOnly or (UTF8Key = '') then Exit;
  if (UTF8Key[1] < #32) or (UTF8Key[1] = #127) then Exit;
  InsertText(UTF8Decode(UTF8Key));
  UTF8Key := '';
end;

procedure TModernParchmentEdit.WMGetDlgCode(var Message: TLMessage);
begin
  Message.Result := DLGC_WANTARROWS or DLGC_WANTCHARS;
  if FWantTabs then Message.Result := Message.Result or DLGC_WANTTAB;
end;

{ ---------------- mouse ---------------- }

procedure TModernParchmentEdit.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Idx, LI, S, E: Integer;
  L: TLLine;
  Url: string;
  Handled: Boolean;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if CanFocus and not Focused then SetFocus;
  if Button <> mbLeft then Exit;
  EnsureLayout;
  LI := LineIndexOfY(Y + FScrollY);
  L := Line(LI);
  if (L.Block = 'cl') and PtInRect(MarkerRect(L), Point(X, Y)) then
  begin
    ToggleCheckbox(L);
    Exit;
  end;
  Idx := IndexAt(X, Y);
  if (ssCtrl in Shift) or (ssMeta in Shift) then
  begin
    Url := LinkAtIndex(Idx);
    if Url <> '' then
    begin
      Handled := False;
      if Assigned(FOnLinkClick) then FOnLinkClick(Self, Url, Handled);
      if not Handled then OpenURL(Url);
      Exit;
    end;
  end;
  if ssTriple in Shift then
    SetSel(FDoc.LineStartAt(Idx), FDoc.LineEndAt(Idx))
  else if ssDouble in Shift then
  begin
    S := Idx;
    E := Idx;
    while (S > 0) and IsWordCh(FDoc.Text[S]) do Dec(S);
    while (E < FDoc.TextLength - 1) and IsWordCh(FDoc.Text[E + 1]) do Inc(E);
    SetSel(S, E);
  end
  else if ssShift in Shift then SetSel(FAnchor, Idx)
  else SetSel(Idx, Idx);
  FDesiredX := -1;
  FDragging := True;
  MouseCapture := True;
  Invalidate;
end;

procedure TModernParchmentEdit.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Idx: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  if FDragging then
  begin
    Idx := IndexAt(X, Y);
    SetSel(FAnchor, Idx);
    if Y < ScrollBarInset then SetScrollY(FScrollY - ScaleMetric(24))
    else if Y >= ContentBottom then SetScrollY(FScrollY + ScaleMetric(24));
  end
  else
  begin
    EnsureLayout;
    if ((ssCtrl in Shift) or (ssMeta in Shift)) and (LinkAtIndex(IndexAt(X, Y)) <> '') then
      Cursor := crHandPoint
    else
      Cursor := crIBeam;
  end;
end;

procedure TModernParchmentEdit.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  if FDragging then
  begin
    FDragging := False;
    MouseCapture := False;
  end;
end;

function TModernParchmentEdit.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
var
  OldScrollY: Integer;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if not Result and IsEnabled and (WheelDelta <> 0) then
  begin
    EnsureLayout;
    OldScrollY := FScrollY;
    SetScrollY(FScrollY - WheelDelta * ScaleMetric(48) div 120);
    Result := FScrollY <> OldScrollY;
  end;
end;

{ ---------------- propriedades ---------------- }

procedure TModernParchmentEdit.SetPad(V: Integer);
begin
  V := Max(0, V);
  if V = FPad then Exit;
  FPad := V;
  FLayoutDirty := True;
  Invalidate;
end;

procedure TModernParchmentEdit.SetCodeFontName(const V: string);
begin
  if FCodeFont = V then Exit;
  FCodeFont := V;
  ClearMetrics;
  FLayoutDirty := True;
  Invalidate;
end;

procedure TModernParchmentEdit.SetImageBasePath(const V: string);
var
  I: Integer;
begin
  if FImageBase = V then Exit;
  FImageBase := V;
  for I := 0 to FImages.Count - 1 do
    FImages.Objects[I].Free;
  FImages.Clear;
  FLayoutDirty := True;
  Invalidate;
end;

procedure TModernParchmentEdit.SetReadOnly(V: Boolean);
begin
  if FReadOnly = V then Exit;
  FReadOnly := V;
  if FReadOnly then
    FBlink.Enabled := False
  else if Focused then
  begin
    FCaretOn := True;
    FBlink.Enabled := True;
  end;
  Invalidate;
  NotifyState;
end;

procedure TModernParchmentEdit.SetRoundedCorners(V: Boolean);
begin
  if FRoundedCorners = V then Exit;
  FRoundedCorners := V;
  FLayoutDirty := True;
  Invalidate;
end;

procedure TModernParchmentEdit.SetCornerRadius(V: Integer);
begin
  V := Max(0, V);
  if FCornerRadius = V then Exit;
  FCornerRadius := V;
  if FRoundedCorners then
  begin
    FLayoutDirty := True;
    Invalidate;
  end;
end;

procedure TModernParchmentEdit.SetColorProp(Index: Integer; V: TColor);
begin
  case Index of
    0: FLinkColor := V;
    1: FCodeBackground := V;
    2: FSelectionColor := V;
    3: FQuoteColor := V;
    4: FBorderColor := V;
    5: FFocusColor := V;
  end;
  Invalidate;
end;

{$IFDEF LCLCocoa}
procedure TModernParchmentEdit.CreateWnd;
begin
  inherited CreateWnd;
  PrepareModernAlphaWindow(Self);
end;
{$ENDIF}

initialization
  RegisterClass(TModernParchmentEdit);

end.
