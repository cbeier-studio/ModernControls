{ ParchmentToolbar - ready-made toolbar for TModernParchmentEdit.
  Assign the Editor property to reflect the current selection state. }
unit ModernParchmentToolbar;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Graphics, Controls, StdCtrls, ExtCtrls, Buttons,
  Dialogs, ModernButton, ModernDivider, ModernPanel, ModernParchmentEdit,
  ModernThemeManager, ModernColorButton, ModernColorGrid, ModernComboBox, ImgList;

type
  TParchCmd = (pcBold, pcItalic, pcUnderline, pcStrike, pcCode, pcSep1,
    pcH1, pcH2, pcH3, pcSep2,
    pcUL, pcOL, pcCL, pcQuote, pcCodeBlock, pcSep3,
    pcLeft, pcCenter, pcRight, pcJustify, pcOutdent, pcIndent, pcSep4,
    pcLink, pcForeColor, pcHR, pcImage, pcClear, pcSep5, pcUndo, pcRedo, pcBackColor, pcStyle, pcSep6, pcSep7, pcSep8);

  TModernParchmentToolbarOverflowMode = (ptomHorizontalScroll, ptomWrap);

  TParchmentToolbarButton = (Bold, Italic, Underline, Strikeout, InlineCode,
    ForegroundColor, BackgroundColor, Alignment, Indentation, Style,
    NumberedList, BulletList, CheckList, CodeBlock, QuoteBlock, AddLink,
    AddDivider, AddImage, ClearFormatting, UndoRedo);
  TParchmentToolbarButtons = set of TParchmentToolbarButton;

const
  AllParchmentToolbarButtons = [Low(TParchmentToolbarButton)..High(TParchmentToolbarButton)];

type
  TModernParchmentToolbar = class(TModernPanel)
  private
    FEditor: TModernParchmentEdit;
    FScrollOffset, FMaxScrollOffset: Integer;
    FButtons: array[TParchCmd] of TModernButton;
    FDividers: array[TParchCmd] of TModernDivider;
    FOverflowMode: TModernParchmentToolbarOverflowMode;
    FUpdatingLayout: Boolean;
    FColorDialog: TColorDialog;
    FOpenDlg: TOpenDialog;
    FHeading: TModernComboBox;
    FImages: TCustomImageList;
    FImageChanges: TChangeLink;
    FImagesWidth: Integer;
    FShowButtons: TParchmentToolbarButtons;
    function GetTokenShape: TModernColorTokenShape;
    procedure SetTokenShape(Value: TModernColorTokenShape);
    procedure SetColorDialog(Value: TColorDialog);
    function GetShowAddColorButton: Boolean;
    procedure SetShowAddColorButton(Value: Boolean);
    procedure SetImages(Value: TCustomImageList);
    procedure SetImagesWidth(Value: Integer);
    procedure SetShowButtons(Value: TParchmentToolbarButtons);
    procedure UpdateImages;
    procedure ImagesChanged(Sender: TObject);
    procedure ColorSelected(Sender: TObject);
    procedure HeadingSelected(Sender: TObject);
    procedure SetEditor(V: TModernParchmentEdit);
    procedure SetOverflowMode(Value: TModernParchmentToolbarOverflowMode);
    procedure SyncButtonThemeManager;
    procedure BuildButtons;
    procedure LayoutButtons;
    function ScrollCommands(WheelDelta: Integer): Boolean;
    procedure ButtonClick(Sender: TObject);
    procedure EditorState(Sender: TObject);
    procedure UpdateState;
  protected
    procedure CreateWnd; override;
    procedure Resize; override;
    procedure DoAutoSize; override;
    procedure Loaded; override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
    procedure ChangeScale(Multiplier, Divider: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint): Boolean; override;
    function DoMouseWheelHorz(Shift: TShiftState; WheelDelta: Integer;
      MousePos: TPoint): Boolean; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure SetThemeManager(AValue: TModernThemeManager); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property TokenShape: TModernColorTokenShape read GetTokenShape write SetTokenShape default mctsRoundedSquare;
    property ColorDialog: TColorDialog read FColorDialog write SetColorDialog;
    property ShowAddColorButton: Boolean read GetShowAddColorButton write SetShowAddColorButton default True;
    property Images: TCustomImageList read FImages write SetImages;
    property ImagesWidth: Integer read FImagesWidth write SetImagesWidth default 0;
    property ShowButtons: TParchmentToolbarButtons read FShowButtons write SetShowButtons default AllParchmentToolbarButtons;
    property Editor: TModernParchmentEdit read FEditor write SetEditor;
    property OverflowMode: TModernParchmentToolbarOverflowMode
      read FOverflowMode write SetOverflowMode default ptomHorizontalScroll;
    property Align default alTop;
    property Anchors;
    property BevelOuter default bvNone;
    property Color;
    property CornerRadius default 6;
    property Enabled;
    property Visible;
  end;

implementation

uses
  FPImage, IntfGraphics;

type
  TModernParchmentToolButton = class(TModernButton)
  protected
    function GetGlyphSize(Drawing: Boolean; PaintRect: TRect): TSize; override;
    function DrawGlyph(ACanvas: TCanvas; const AClient: TRect;
      const AOffset: TPoint; AState: TButtonState; ATransparent: Boolean;
      BiDiFlags: Longint): TRect; override;
  end;

  TBtnInfo = record
    Hint: string;
    Toggle: Boolean;
  end;

const
  Info: array[TParchCmd] of TBtnInfo = (
    (Hint: 'Bold (Ctrl+B)'; Toggle: True),
    (Hint: 'Italic (Ctrl+I)'; Toggle: True),
    (Hint: 'Underline (Ctrl+U)'; Toggle: True),
    (Hint: 'Strikethrough'; Toggle: True),
    (Hint: 'Inline code'; Toggle: True),
    (Hint: ''; Toggle: False),
    (Hint: 'Heading 1'; Toggle: True),
    (Hint: 'Heading 2'; Toggle: True),
    (Hint: 'Heading 3'; Toggle: True),
    (Hint: ''; Toggle: False),
    (Hint: 'Bulleted list'; Toggle: True),
    (Hint: 'Numbered list'; Toggle: True),
    (Hint: 'Checklist'; Toggle: True),
    (Hint: 'Quote'; Toggle: True),
    (Hint: 'Code block'; Toggle: True),
    (Hint: ''; Toggle: False),
    (Hint: 'Align left'; Toggle: True),
    (Hint: 'Center'; Toggle: True),
    (Hint: 'Align right'; Toggle: True),
    (Hint: 'Justify'; Toggle: True),
    (Hint: 'Decrease indent (Shift+Tab)'; Toggle: False),
    (Hint: 'Increase indent (Tab)'; Toggle: False),
    (Hint: ''; Toggle: False),
    (Hint: 'Insert/remove link (Ctrl+K)'; Toggle: True),
    (Hint: 'Text color'; Toggle: False),
    (Hint: 'Horizontal rule'; Toggle: False),
    (Hint: 'Insert image'; Toggle: False),
    (Hint: 'Clear formatting'; Toggle: False),
    (Hint: ''; Toggle: False),
    (Hint: 'Undo (Ctrl+Z)'; Toggle: False),
    (Hint: 'Redo (Ctrl+Y)'; Toggle: False),
    (Hint: 'Text background color'; Toggle: False),
    (Hint: 'Paragraph style'; Toggle: False),
    (Hint: ''; Toggle: False),
    (Hint: ''; Toggle: False),
    (Hint: ''; Toggle: False)
  );

const
  // Command tags retain their original ordinals; this order defines layout and images.
  CommandOrder: array[0..32] of TParchCmd = (
    pcBold, pcItalic, pcUnderline, pcStrike, pcCode, pcForeColor, pcBackColor, pcSep1,
    pcLeft, pcCenter, pcRight, pcJustify, pcSep2,
    pcOutdent, pcIndent, pcSep3, pcStyle, pcSep4,
    pcOL, pcUL, pcCL, pcCodeBlock, pcSep5, pcQuote, pcSep6,
    pcLink, pcHR, pcImage, pcSep7, pcClear, pcSep8, pcUndo, pcRedo);
  CommandVisibility: array[TParchCmd] of TParchmentToolbarButton = (
    Bold, Italic, Underline, Strikeout, InlineCode, Bold,
    Style, Style, Style, Bold,
    BulletList, NumberedList, CheckList, QuoteBlock, CodeBlock, Bold,
    Alignment, Alignment, Alignment, Alignment, Indentation, Indentation, Bold,
    AddLink, ForegroundColor, AddDivider, AddImage, ClearFormatting, Bold, UndoRedo, UndoRedo,
    BackgroundColor, Style, Bold, Bold, Bold);
  TextCaptions: array[pcBold..pcStrike] of string = ('B', 'I', 'U', 'S');

function TModernParchmentToolbar.ScrollCommands(WheelDelta: Integer): Boolean;
var
  NewOffset, Delta: Integer;
begin
  Result := False;
  if (WheelDelta = 0) or not IsEnabled or (FMaxScrollOffset = 0) then
    Exit;
  Delta := Round(WheelDelta * Scale96ToFont(40) / 120);
  if Delta = 0 then
    Delta := Sign(WheelDelta);
  NewOffset := EnsureRange(FScrollOffset - Delta, 0, FMaxScrollOffset);
  Result := NewOffset <> FScrollOffset;
  if Result then
  begin
    FScrollOffset := NewOffset;
    LayoutButtons;
  end;
end;

function TModernParchmentToolbar.DoMouseWheel(Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint): Boolean;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if not Result then
    Result := ScrollCommands(WheelDelta);
end;

function TModernParchmentToolbar.DoMouseWheelHorz(Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint): Boolean;
begin
  Result := inherited DoMouseWheelHorz(Shift, WheelDelta, MousePos);
  if not Result then
    Result := ScrollCommands(-WheelDelta);
end;

function TModernParchmentToolButton.GetGlyphSize(Drawing: Boolean;
  PaintRect: TRect): TSize;
begin
  if (Images <> nil) and (ImageIndex >= 0) and (ImageIndex < Images.Count) then
    Exit(inherited GetGlyphSize(Drawing, PaintRect));
  if not ShowImage then
  begin
    Result.cx := 0;
    Result.cy := 0;
    Exit;
  end;
  Result.cx := Max(1, Scale96ToFont(18));
  if Drawing then
    Result.cx := Min(Result.cx, Min(PaintRect.Right - PaintRect.Left,
      PaintRect.Bottom - PaintRect.Top));
  Result.cx := Max(0, Result.cx);
  Result.cy := Result.cx;
end;

function TModernParchmentToolButton.DrawGlyph(ACanvas: TCanvas;
  const AClient: TRect; const AOffset: TPoint; AState: TButtonState;
  ATransparent: Boolean; BiDiFlags: Longint): TRect;
const
  SamplesPerAxis = 4;
  SampleCount = SamplesPerAxis * SamplesPerAxis;
  GlyphUnits = 16;
  HalfStroke = 0.5;
type
  TShapeKind = (skSegment, skOutline, skFill);
var
  IconSize, Pixels, SampleWidth, X, Y, SX, SY, Coverage: Integer;
  Samples: array of Boolean;
  SamplesPerUnit: Double;
  Image: TLazIntfImage;
  Bitmap: TBitmap;
  Ink, Pixel: TFPColor;

  procedure RasterShape(X1, Y1, X2, Y2, Radius: Double; Kind: TShapeKind);
  var
    Left, Top, Right, Bottom, Col, Row: Integer;
    U, V, DX, DY, LengthSq, Position, Distance: Double;
  begin
    Left := Max(0, Floor((Min(X1, X2) - Radius - HalfStroke) * SamplesPerUnit));
    Top := Max(0, Floor((Min(Y1, Y2) - Radius - HalfStroke) * SamplesPerUnit));
    Right := Min(SampleWidth, Ceil((Max(X1, X2) + Radius + HalfStroke) * SamplesPerUnit));
    Bottom := Min(SampleWidth, Ceil((Max(Y1, Y2) + Radius + HalfStroke) * SamplesPerUnit));
    LengthSq := Sqr(X2 - X1) + Sqr(Y2 - Y1);
    for Row := Top to Bottom - 1 do
      for Col := Left to Right - 1 do
      begin
        U := (Col + 0.5) / SamplesPerUnit;
        V := (Row + 0.5) / SamplesPerUnit;
        if Kind = skSegment then
        begin
          Position := 0;
          if LengthSq > 0 then
            Position := EnsureRange(((U - X1) * (X2 - X1) +
              (V - Y1) * (Y2 - Y1)) / LengthSq, 0.0, 1.0);
          Distance := Sqr(U - X1 - Position * (X2 - X1)) +
            Sqr(V - Y1 - Position * (Y2 - Y1));
          if Distance <= Sqr(Radius) then
            Samples[Row * SampleWidth + Col] := True;
        end
        else
        begin
          // Signed distance from the edge of a rounded rectangle.
          DX := Max(X1 - U, U - X2) + Radius;
          DY := Max(Y1 - V, V - Y2) + Radius;
          Distance := Hypot(Max(0, DX), Max(0, DY)) + Min(0, Max(DX, DY)) - Radius;
          if ((Kind = skFill) and (Distance <= 0)) or
            ((Kind = skOutline) and (Abs(Distance) <= HalfStroke)) then
            Samples[Row * SampleWidth + Col] := True;
        end;
      end;
  end;

  procedure Segment(X1, Y1, X2, Y2: Double);
  begin
    RasterShape(X1, Y1, X2, Y2, HalfStroke, skSegment);
  end;

  procedure FilledDot(CenterX, CenterY: Double);
  begin
    RasterShape(CenterX, CenterY, CenterX, CenterY, 0.9, skSegment);
  end;

begin
  Result := Rect(0, 0, 0, 0);
  if (Images <> nil) and (ImageIndex >= 0) and (ImageIndex < Images.Count) then
    Exit(inherited DrawGlyph(ACanvas, AClient, AOffset, AState, ATransparent, BiDiFlags));
  IconSize := GetGlyphSize(True, AClient).cx;
  if IconSize <= 0 then
    Exit;
  Result := Bounds(AClient.Left + AOffset.X, AClient.Top + AOffset.Y,
    IconSize, IconSize);
  Pixels := Max(IconSize, Round(IconSize * GetCanvasScaleFactor));
  SampleWidth := Pixels * SamplesPerAxis;
  SamplesPerUnit := SampleWidth / GlyphUnits;
  SetLength(Samples, SampleWidth * SampleWidth);

  case TParchCmd(Tag) of
    pcCode:
      begin
        Segment(5, 4, 2, 8);
        Segment(2, 8, 5, 12);
        Segment(11, 4, 14, 8);
        Segment(14, 8, 11, 12);
        Segment(10, 2, 6, 14);
      end;
    pcUL:
      begin
        FilledDot(3, 4);
        FilledDot(3, 8);
        FilledDot(3, 12);
        Segment(7, 4, 14, 4);
        Segment(7, 8, 14, 8);
        Segment(7, 12, 14, 12);
      end;
    pcOL:
      begin
        Segment(2, 3, 4, 3);
        Segment(4, 3, 4, 5);
        Segment(2, 7, 4, 7);
        Segment(4, 7, 2, 9);
        Segment(2, 9, 4, 9);
        Segment(2, 11, 4, 11);
        Segment(4, 11, 4, 13);
        Segment(2, 13, 4, 13);
        Segment(7, 4, 14, 4);
        Segment(7, 8, 14, 8);
        Segment(7, 12, 14, 12);
      end;
    pcCL:
      begin
        RasterShape(2, 2, 6, 6, 0, skOutline);
        Segment(2.5, 4, 3.5, 5);
        Segment(3.5, 5, 5.5, 2.5);
        RasterShape(2, 7, 6, 11, 0, skOutline);
        RasterShape(2, 12, 6, 15, 0, skOutline);
        Segment(8, 4, 14, 4);
        Segment(8, 9, 14, 9);
        Segment(8, 14, 14, 14);
      end;
    pcQuote:
      begin
        Segment(3, 4, 6, 4);
        Segment(3, 4, 3, 7);
        Segment(3, 7, 5, 7);
        Segment(5, 7, 4, 9);
        Segment(9, 4, 12, 4);
        Segment(9, 4, 9, 7);
        Segment(9, 7, 11, 7);
        Segment(11, 7, 10, 9);
        Segment(3, 12, 13, 12);
      end;
    pcCodeBlock:
      begin
        RasterShape(2, 2, 14, 14, 0, skOutline);
        Segment(7, 5, 5, 8);
        Segment(5, 8, 7, 11);
        Segment(9, 5, 11, 8);
        Segment(11, 8, 9, 11);
      end;
    pcLeft:
      begin
        Segment(3, 4, 13, 4);
        Segment(3, 7, 10, 7);
        Segment(3, 10, 13, 10);
        Segment(3, 13, 8, 13);
      end;
    pcCenter:
      begin
        Segment(4, 4, 12, 4);
        Segment(2, 7, 14, 7);
        Segment(4, 10, 12, 10);
        Segment(5, 13, 11, 13);
      end;
    pcRight:
      begin
        Segment(3, 4, 13, 4);
        Segment(6, 7, 13, 7);
        Segment(3, 10, 13, 10);
        Segment(8, 13, 13, 13);
      end;
    pcJustify:
      begin
        Segment(3, 4, 13, 4);
        Segment(3, 7, 13, 7);
        Segment(3, 10, 13, 10);
        Segment(3, 13, 13, 13);
      end;
    pcOutdent:
      begin
        Segment(8, 4, 14, 4);
        Segment(8, 12, 14, 12);
        Segment(10, 8, 14, 8);
        Segment(7, 8, 2, 8);
        Segment(2, 8, 5, 5);
        Segment(2, 8, 5, 11);
      end;
    pcIndent:
      begin
        Segment(2, 4, 8, 4);
        Segment(2, 12, 8, 12);
        Segment(2, 8, 6, 8);
        Segment(9, 8, 14, 8);
        Segment(14, 8, 11, 5);
        Segment(14, 8, 11, 11);
      end;
    pcLink:
      begin
        RasterShape(2, 5, 7, 11, 1.5, skOutline);
        RasterShape(9, 5, 14, 11, 1.5, skOutline);
        Segment(5, 8, 11, 8);
      end;
    pcHR:
      begin
        Segment(2, 8, 14, 8);
        Segment(4, 4, 8, 4);
        Segment(4, 12, 10, 12);
      end;
    pcImage:
      begin
        RasterShape(2, 3, 14, 13, 0, skOutline);
        FilledDot(11, 6);
        Segment(3, 12, 7, 7);
        Segment(7, 7, 10, 11);
        Segment(10, 11, 12, 9);
        Segment(12, 9, 14, 12);
      end;
    pcClear:
      begin
        Segment(3, 9, 8, 3);
        Segment(8, 3, 13, 7);
        Segment(13, 7, 7, 14);
        Segment(7, 14, 3, 11);
        Segment(3, 11, 3, 9);
        Segment(5, 7, 10, 11);
        Segment(7, 14, 14, 14);
      end;
    pcUndo:
      begin
        Segment(5, 4, 2, 7);
        Segment(2, 7, 6, 7);
        Segment(6, 7, 11, 7);
        Segment(11, 7, 14, 10);
        Segment(14, 10, 14, 12);
        Segment(2, 7, 5, 10);
      end;
    pcRedo:
      begin
        Segment(11, 4, 14, 7);
        Segment(14, 7, 10, 7);
        Segment(10, 7, 5, 7);
        Segment(5, 7, 2, 10);
        Segment(2, 10, 2, 12);
        Segment(14, 7, 11, 10);
      end;
  end;

  Ink := TColorToFPColor(ColorToRGB(EffectiveSymbolColor(Font.Color)));
  Image := CreateModernAlphaImage(Pixels, Pixels);
  try
    for Y := 0 to Pixels - 1 do
      for X := 0 to Pixels - 1 do
      begin
        Coverage := 0;
        for SY := 0 to SamplesPerAxis - 1 do
          for SX := 0 to SamplesPerAxis - 1 do
            if Samples[(Y * SamplesPerAxis + SY) * SampleWidth + X * SamplesPerAxis + SX] then
              Inc(Coverage);
        Pixel := colTransparent;
        if Coverage > 0 then
        begin
          Pixel := Ink;
          Pixel.Alpha := (High(Word) * Coverage + SampleCount div 2) div SampleCount;
        end;
        Image.Colors[X, Y] := Pixel;
      end;
    Bitmap := TBitmap.Create;
    try
      Bitmap.LoadFromIntfImage(Image);
      if Pixels = IconSize then
        ACanvas.Draw(Result.Left, Result.Top, Bitmap)
      else
        ACanvas.StretchDraw(Result, Bitmap);
    finally
      Bitmap.Free;
    end;
  finally
    Image.Free;
  end;
end;

constructor TModernParchmentToolbar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CornerRadius := 6;
  Align := alTop;
  BevelOuter := bvNone;
  FOverflowMode := ptomHorizontalScroll;
  Height := Scale96ToFont(30);
  Caption := '';
  FShowButtons := AllParchmentToolbarButtons;
  FImageChanges := TChangeLink.Create;
  FImageChanges.OnChange := @ImagesChanged;
  FOpenDlg := TOpenDialog.Create(Self);
  FOpenDlg.Filter := 'Images|*.png;*.jpg;*.jpeg;*.bmp;*.gif|All files|*.*';
  BuildButtons;
  UpdateImages;
  LayoutButtons;
  UpdateState;
end;

destructor TModernParchmentToolbar.Destroy;
begin
  if FEditor <> nil then FEditor.DetachListener(@EditorState);
  FreeAndNil(FImageChanges);
  inherited Destroy;
end;

procedure TModernParchmentToolbar.BuildButtons;
var
  C: TParchCmd;
  B: TModernButton;
  ColorButton: TModernColorButton;
  Divider: TModernDivider;
  Level: Integer;
begin
  for C in CommandOrder do
  begin
    if Info[C].Hint = '' then
    begin
      Divider := TModernDivider.Create(Self);
      Divider.ControlStyle := Divider.ControlStyle + [csNoDesignSelectable];
      Divider.Parent := Self;
      Divider.Orientation := mdoVertical;
      Divider.Inset := 3;
      FDividers[C] := Divider;
      Continue;
    end;
    if C = pcStyle then
    begin
      FHeading := TModernComboBox.Create(Self);
      FHeading.ControlStyle := FHeading.ControlStyle + [csNoDesignSelectable];
      FHeading.Parent := Self;
      FHeading.Tag := Ord(C);
      FHeading.Hint := Info[C].Hint;
      FHeading.ShowHint := True;
      FHeading.AutoSize := True;
      FHeading.ButtonWidth := 26;
      FHeading.Style := TComboBoxStyle.csOwnerDrawFixed;
      FHeading.Items.Add('Normal');
      for Level := 1 to 6 do
        FHeading.Items.Add('Header ' + IntToStr(Level));
      FHeading.ItemIndex := 0;
      FHeading.OnSelect := @HeadingSelected;
      Continue;
    end;
    if C in [pcForeColor, pcBackColor] then
    begin
      ColorButton := TModernColorButton.Create(Self);
      // The toolbar applies the measured width and height to each command.
      ColorButton.AutoSize := False;
      ColorButton.SwatchShape := mctsRoundedSquare;
      ColorButton.ShowSwatchBorder := True;
      ColorButton.ShowAddButton := True;
      ColorButton.OnColorSelect := @ColorSelected;
      if C = pcBackColor then
      begin
        //ColorButton.Caption := 'Bg';
        //ColorButton.Items.Add.Color := clYellow;
        ColorButton.SelectedColor := clWhite;
      end;
      //else
      //  ColorButton.Caption := 'Fg';
      ColorButton.Caption := '';
      B := ColorButton;
    end
    else
    begin
      B := TModernParchmentToolButton.Create(Self);
      B.Caption := '';
      B.OnClick := @ButtonClick;
    end;
    B.ControlStyle := B.ControlStyle + [csNoDesignSelectable];
    B.Parent := Self;
    B.Flat := True;
    case C of
      pcBold: B.Font.Style := [fsBold];
      pcItalic: B.Font.Style := [fsItalic];
      pcUnderline: B.Font.Style := [fsUnderline];
      pcStrike: B.Font.Style := [fsStrikeOut];
    end;
    B.Hint := Info[C].Hint;
    B.ShowHint := True;
    B.Tag := Ord(C);
    if Info[C].Toggle then
    begin
      B.GroupIndex := 100 + Ord(C);
      B.AllowAllUp := True;
    end;
    FButtons[C] := B;
  end;
  SyncButtonThemeManager;
end;

procedure TModernParchmentToolbar.UpdateImages;
var
  C: TParchCmd;
  Index: Integer;
  B: TModernButton;
  HasImage: Boolean;
begin
  Index := 0;
  for C in CommandOrder do
  begin
    if Info[C].Hint = '' then Continue;
    B := FButtons[C];
    if B is TModernParchmentToolButton then
    begin
      B.Images := FImages;
      B.ImageIndex := Index;
      B.ImageWidth := FImagesWidth;
      HasImage := (FImages <> nil) and (Index < FImages.Count);
      if C in [pcBold..pcStrike] then
      begin
        B.Caption := TextCaptions[C];
        B.ShowCaption := not HasImage;
      end;
      B.ShowImage := HasImage or not (C in [pcBold..pcStrike]);
    end;
    Inc(Index);
  end;
end;

procedure TModernParchmentToolbar.SetImages(Value: TCustomImageList);
begin
  if Value = FImages then Exit;
  if FImages <> nil then
  begin
    FImages.UnRegisterChanges(FImageChanges);
    FImages.RemoveFreeNotification(Self);
  end;
  FImages := Value;
  if FImages <> nil then
  begin
    FImages.FreeNotification(Self);
    FImages.RegisterChanges(FImageChanges);
  end;
  ImagesChanged(Self);
end;

procedure TModernParchmentToolbar.ImagesChanged(Sender: TObject);
begin
  if csDestroying in ComponentState then Exit;
  UpdateImages;
  LayoutButtons;
end;

procedure TModernParchmentToolbar.SetImagesWidth(Value: Integer);
begin
  Value := Max(0, Value);
  if FImagesWidth = Value then Exit;
  FImagesWidth := Value;
  UpdateImages;
  LayoutButtons;
end;

procedure TModernParchmentToolbar.SetShowButtons(Value: TParchmentToolbarButtons);
begin
  if FShowButtons = Value then Exit;
  FShowButtons := Value;
  LayoutButtons;
end;

function TModernParchmentToolbar.GetTokenShape: TModernColorTokenShape;
begin
  Result := TModernColorButton(FButtons[pcForeColor]).SwatchShape;
end;

procedure TModernParchmentToolbar.SetTokenShape(Value: TModernColorTokenShape);
begin
  TModernColorButton(FButtons[pcForeColor]).SwatchShape := Value;
  TModernColorButton(FButtons[pcBackColor]).SwatchShape := Value;
end;

procedure TModernParchmentToolbar.SetColorDialog(Value: TColorDialog);
begin
  if FColorDialog = Value then Exit;
  if FColorDialog <> nil then FColorDialog.RemoveFreeNotification(Self);
  FColorDialog := Value;
  if FColorDialog <> nil then FColorDialog.FreeNotification(Self);
  TModernColorButton(FButtons[pcForeColor]).ColorDialog := Value;
  TModernColorButton(FButtons[pcBackColor]).ColorDialog := Value;
end;

function TModernParchmentToolbar.GetShowAddColorButton: Boolean;
begin
  Result := TModernColorButton(FButtons[pcForeColor]).ShowAddButton;
end;

procedure TModernParchmentToolbar.SetShowAddColorButton(Value: Boolean);
begin
  TModernColorButton(FButtons[pcForeColor]).ShowAddButton := Value;
  TModernColorButton(FButtons[pcBackColor]).ShowAddButton := Value;
end;

procedure TModernParchmentToolbar.ColorSelected(Sender: TObject);
begin
  if FEditor = nil then Exit;
  if TModernColorButton(Sender).Tag = Ord(pcForeColor) then
    FEditor.SetForeColor(TModernColorButton(Sender).SelectedColor)
  else
    FEditor.SetBackColor(TModernColorButton(Sender).SelectedColor);
end;

procedure TModernParchmentToolbar.HeadingSelected(Sender: TObject);
begin
  if (FEditor <> nil) and (FHeading.ItemIndex >= 0) then
    FEditor.SetHeading(FHeading.ItemIndex, False);
end;

procedure TModernParchmentToolbar.LayoutButtons;
const
  ButtonSize = 28;
  DividerWidth = 8;
  DividerHeight = 22;
var
  C: TParchCmd;
  Margin, Gap, ButtonW, ButtonH, DividerW, DividerH: Integer;
  RightLimit, X, Y, RowStep, Rows, PrefixWidth, DesiredHeight: Integer;
  HasItem, PendingDivider, WrapButtons, PlaceDivider: Boolean;
  CommandWidths, CommandHeights: array[TParchCmd] of Integer;
  Control: TControl;
  W, H: Integer;
  PendingDividerCmd: TParchCmd;
  ButtonBounds, DividerBounds: array[TParchCmd] of TRect;
begin
  if FUpdatingLayout or (FButtons[pcBold] = nil) or
    (csLoading in ComponentState) or (csDestroying in ComponentState) then
    Exit;

  FUpdatingLayout := True;
  try
    Margin := Scale96ToFont(1);
    Gap := Scale96ToFont(1);
    ButtonW := Max(1, Scale96ToFont(ButtonSize));
    ButtonH := ButtonW;
    WrapButtons := FOverflowMode = ptomWrap;
    if WrapButtons then
      ButtonW := Min(ButtonW, Max(1, ClientWidth - 2 * Margin));
    DividerW := Max(1, Scale96ToFont(DividerWidth));
    DividerH := Max(1, Scale96ToFont(DividerHeight));
    for C in CommandOrder do
    begin
      if C = pcStyle then Control := FHeading else Control := FButtons[C];
      if Control = nil then Continue;
      Control.Visible := CommandVisibility[C] in FShowButtons;
      if not Control.Visible then Continue;
      W := ButtonW;
      H := ButtonH;
      if HandleAllocated and ((C in [pcForeColor, pcBackColor, pcStyle]) or
        ((FImages <> nil) and (FButtons[C].ImageIndex < FImages.Count))) then
      begin
        W := 0;
        H := 0;
        Control.GetPreferredSize(W, H);
      end;
      if C = pcStyle then W := Max(W, Scale96ToFont(110));
      if C in [pcForeColor, pcBackColor] then W := Max(W, Scale96ToFont(55));
      if WrapButtons then W := Min(W, Max(1, ClientWidth - 2 * Margin));
      CommandWidths[C] := Max(ButtonW, W);
      CommandHeights[C] := Max(1, H);
      ButtonH := Max(ButtonH, H);
    end;
    RowStep := ButtonH + Gap;
    RightLimit := Max(Margin + ButtonW, ClientWidth - Margin);
    X := Margin;
    Y := Margin;
    Rows := 1;
    HasItem := False;
    PendingDivider := False;

    for C in CommandOrder do
    begin
      if FDividers[C] <> nil then
      begin
        PendingDivider := True;
        PendingDividerCmd := C;
        DividerBounds[C] := Rect(0, 0, 0, 0);
        Continue;
      end;
      if not (CommandVisibility[C] in FShowButtons) then
        Continue;

      PrefixWidth := 0;
      if HasItem then
      begin
        PrefixWidth := Gap;
        if PendingDivider then
          Inc(PrefixWidth, DividerW + Gap);
      end;
      if WrapButtons and HasItem and
        (X + PrefixWidth + CommandWidths[C] > RightLimit) then
      begin
        Inc(Rows);
        Inc(Y, RowStep);
        X := Margin;
        HasItem := False;
      end;

      PlaceDivider := PendingDivider and HasItem;
      if PlaceDivider then
      begin
        Inc(X, Gap);
        DividerBounds[PendingDividerCmd] := Bounds(
          X, Y + (ButtonH - DividerH) div 2, DividerW, DividerH);
        Inc(X, DividerW + Gap);
      end
      else if HasItem then
        Inc(X, Gap);

      ButtonBounds[C] := Bounds(X, Y + (ButtonH - CommandHeights[C]) div 2,
        CommandWidths[C], CommandHeights[C]);
      Inc(X, CommandWidths[C]);
      HasItem := True;
      PendingDivider := False;
    end;

    FMaxScrollOffset := 0;
    if not WrapButtons then
      FMaxScrollOffset := Max(0, X + Margin - ClientWidth);
    FScrollOffset := Min(FScrollOffset, FMaxScrollOffset);
    for C in CommandOrder do
    begin
      if C = pcStyle then Control := FHeading else Control := FButtons[C];
      if (Control <> nil) and Control.Visible then
        with ButtonBounds[C] do
          Control.SetBounds(Left - FScrollOffset, Top, Right - Left, Bottom - Top);
      if FDividers[C] <> nil then
        with DividerBounds[C] do
        begin
          FDividers[C].Visible := Right > Left;
          if FDividers[C].Visible then
            FDividers[C].SetBounds(Left - FScrollOffset, Top, Right - Left, Bottom - Top);
        end;
    end;
    DesiredHeight := Margin + Rows * RowStep;
    if Height <> DesiredHeight then
      Height := DesiredHeight;
  finally
    FUpdatingLayout := False;
  end;
end;

procedure TModernParchmentToolbar.SetEditor(V: TModernParchmentEdit);
begin
  if V = FEditor then Exit;
  if FEditor <> nil then
  begin
    FEditor.DetachListener(@EditorState);
    FEditor.RemoveFreeNotification(Self);
  end;
  FEditor := V;
  if FEditor <> nil then
  begin
    FEditor.FreeNotification(Self);
    FEditor.AttachListener(@EditorState);
  end;
  UpdateState;
end;

procedure TModernParchmentToolbar.SetThemeManager(AValue: TModernThemeManager);
begin
  inherited SetThemeManager(AValue);
  SyncButtonThemeManager;
end;

procedure TModernParchmentToolbar.SyncButtonThemeManager;
var
  C: TParchCmd;
begin
  if FHeading <> nil then FHeading.ThemeManager := ThemeManager;
  for C in CommandOrder do
  begin
    if FButtons[C] <> nil then
      FButtons[C].ThemeManager := ThemeManager;
    if FDividers[C] <> nil then
      FDividers[C].ThemeManager := ThemeManager;
  end;
end;

procedure TModernParchmentToolbar.SetOverflowMode(
  Value: TModernParchmentToolbarOverflowMode);
begin
  if FOverflowMode = Value then
    Exit;
  FOverflowMode := Value;
  LayoutButtons;
end;

procedure TModernParchmentToolbar.GetChildren(Proc: TGetChildProc;
  Root: TComponent);
begin
  // Internal commands are recreated by the constructor.
  if Root <> Self then
    inherited GetChildren(Proc, Root);
end;

procedure TModernParchmentToolbar.Loaded;
begin
  inherited Loaded;
  UpdateImages;
  LayoutButtons;
end;

procedure TModernParchmentToolbar.ChangeScale(Multiplier, Divider: Integer);
begin
  inherited ChangeScale(Multiplier, Divider);
  FScrollOffset := Round(FScrollOffset * (Multiplier / Divider));
  LayoutButtons;
end;

procedure TModernParchmentToolbar.CreateWnd;
begin
  inherited CreateWnd;
  LayoutButtons;
end;

procedure TModernParchmentToolbar.Resize;
begin
  LayoutButtons;
  inherited Resize;
end;

procedure TModernParchmentToolbar.DoAutoSize;
begin
  LayoutButtons;
end;

procedure TModernParchmentToolbar.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then Exit;
  if AComponent = FColorDialog then FColorDialog := nil;
  if AComponent = FImages then
  begin
    FImages := nil;
    ImagesChanged(Self);
  end;
  if AComponent = FEditor then
  begin
    FEditor := nil;
    if not (csDestroying in ComponentState) then UpdateState;
  end;
end;

procedure TModernParchmentToolbar.EditorState(Sender: TObject);
begin
  UpdateState;
end;

procedure TModernParchmentToolbar.UpdateState;
  procedure SetDown(C: TParchCmd; V: Boolean);
  begin
    if (FButtons[C] <> nil) and (FButtons[C].Down <> V) then FButtons[C].Down := V;
  end;
var
  C: TParchCmd;
  Blk, Al: string;
begin
  SyncButtonThemeManager;
  for C in CommandOrder do
    if FButtons[C] <> nil then
    begin
      FButtons[C].Enabled := (FEditor <> nil) and not FEditor.ReadOnly;
      if (FEditor = nil) and Info[C].Toggle then
        FButtons[C].Down := False;
    end;
  FHeading.Enabled := (FEditor <> nil) and not FEditor.ReadOnly;
  if FEditor = nil then
  begin
    FHeading.ItemIndex := 0;
    Exit;
  end;
  FHeading.ItemIndex := EnsureRange(FEditor.CurrentHeading, 0, 6);
  SetDown(pcBold, FEditor.IsInlineActive('b'));
  SetDown(pcItalic, FEditor.IsInlineActive('i'));
  SetDown(pcUnderline, FEditor.IsInlineActive('u'));
  SetDown(pcStrike, FEditor.IsInlineActive('s'));
  SetDown(pcCode, FEditor.IsInlineActive('c'));
  Blk := FEditor.CurrentBlock;
  SetDown(pcUL, Blk = 'ul');
  SetDown(pcOL, Blk = 'ol');
  SetDown(pcCL, Blk = 'cl');
  SetDown(pcQuote, Blk = 'quote');
  SetDown(pcCodeBlock, Blk = 'code');
  Al := FEditor.CurrentAlignment;
  SetDown(pcLeft, Al = 'left');
  SetDown(pcCenter, Al = 'center');
  SetDown(pcRight, Al = 'right');
  SetDown(pcJustify, Al = 'justify');
  SetDown(pcLink, FEditor.CurrentLink <> '');
  FButtons[pcUndo].Enabled := not FEditor.ReadOnly and FEditor.CanUndo;
  FButtons[pcRedo].Enabled := not FEditor.ReadOnly and FEditor.CanRedo;
end;

procedure TModernParchmentToolbar.ButtonClick(Sender: TObject);
var
  C: TParchCmd;
  S: string;
begin
  if FEditor = nil then Exit;
  C := TParchCmd((Sender as TModernButton).Tag);
  case C of
    pcBold: FEditor.ToggleInline('b');
    pcItalic: FEditor.ToggleInline('i');
    pcUnderline: FEditor.ToggleInline('u');
    pcStrike: FEditor.ToggleInline('s');
    pcCode: FEditor.ToggleInline('c');
    pcUL: FEditor.SetBlock('ul');
    pcOL: FEditor.SetBlock('ol');
    pcCL: FEditor.SetBlock('cl');
    pcQuote: FEditor.SetBlock('quote');
    pcCodeBlock: FEditor.SetBlock('code');
    pcLeft: FEditor.SetAlignment('left');
    pcCenter: FEditor.SetAlignment('center');
    pcRight: FEditor.SetAlignment('right');
    pcJustify: FEditor.SetAlignment('justify');
    pcOutdent: FEditor.ChangeIndent(-1);
    pcIndent: FEditor.ChangeIndent(1);
    pcLink:
      begin
        S := FEditor.CurrentLink;
        if InputQuery('Insert link', 'URL (leave empty to remove the link):', S) then FEditor.SetLink(S);
      end;
    pcHR: FEditor.InsertHorizontalRule;
    pcImage:
      if FOpenDlg.Execute then FEditor.InsertImage(FOpenDlg.FileName);
    pcClear: FEditor.ClearFormatting;
    pcUndo: FEditor.Undo;
    pcRedo: FEditor.Redo;
  end;
  if FEditor.CanFocus then FEditor.SetFocus;
  UpdateState;
end;

initialization
  RegisterClass(TModernParchmentToolbar);

end.
