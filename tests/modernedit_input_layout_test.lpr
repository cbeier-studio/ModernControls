program ModernEditInputLayoutTest;
{$mode objfpc}{$H+}
uses Interfaces, Classes, SysUtils, Types, Controls, Graphics, ImgList, StdCtrls, LMessages, LCLType,
  LazUTF8, ModernEdit, ModernMaskEdit, ModernEditButton, ModernNumberBox,
  ModernCalendar, ModernButtonGroup, ModernMemo, ModernChips, ModernSearchBox, ModernComboBox, ModernCommandButton;
type
  TMeasuredEdit = class(TModernEdit)
  public
    HeightMeasures: Integer;
    function MeasureTextPrefix(const AText: string; ACount: Integer): Integer; override;
    function MeasureTextHeight: Integer; override;
    function FieldBounds: TRect;
    function EditBounds: TRect;
    procedure LoseFocus;
    procedure Input(const S: TUTF8Char);
  end;
  TMeasuredCommand = class(TModernCommandButton)
  public
    function MeasureBlock(ACanvas: TCanvas): TSize;
  end;

  TImageSearchBox = class(TModernSearchBox)
  public
    function IconSize: TSize;
    function IconIndent: Integer;
    procedure Render(Bitmap: TBitmap);
  end;
  TEvents = class
    Changes, UTF8Events: Integer;
    SuppressInput: Boolean;
    procedure Changed(Sender: TObject);
    procedure UTF8Input(Sender: TObject; var S: TUTF8Char);
  end;
function TMeasuredEdit.MeasureTextPrefix(const AText: string; ACount: Integer): Integer;
begin Result := ACount * 10; end;
function TMeasuredEdit.MeasureTextHeight: Integer;
begin Inc(HeightMeasures); Result := 20; end;
function TMeasuredEdit.FieldBounds: TRect;
begin Result := ContentArea; end;
function TMeasuredEdit.EditBounds: TRect;
begin Result := TextArea; end;
procedure TMeasuredEdit.LoseFocus;
begin DoExit; end;
procedure TMeasuredEdit.Input(const S: TUTF8Char);
var C: TUTF8Char;
begin C := S; UTF8KeyPress(C); end;
procedure TEvents.Changed(Sender: TObject);
begin Inc(Changes); end;
procedure TEvents.UTF8Input(Sender: TObject; var S: TUTF8Char);
begin Inc(UTF8Events); if SuppressInput then S := ''; end;
procedure Check(B: Boolean; const Msg: string);
begin if not B then raise Exception.Create(Msg); end;
function TImageSearchBox.IconSize: TSize;
begin
  Result := LeadingImageSize;
end;

function TImageSearchBox.IconIndent: Integer;
begin
  Result := TextArea.Left - ContentArea.Left;
end;

procedure TImageSearchBox.Render(Bitmap: TBitmap);
begin
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

function TMeasuredCommand.MeasureBlock(ACanvas: TCanvas): TSize;
begin
  Result := MeasureCaptionForWidth(ACanvas, 400);
end;

procedure TestSideLabelScale;
var
  Box: TModernNumberBox;
  BaseWidth: Integer;
begin
  Box := TModernNumberBox.Create(nil);
  try
    Box.ShowLabel := True;
    Box.LabelPosition := lpLeft;
    Box.EditLabel.Caption := 'Quantity';
    Box.Width := 160;
    BaseWidth := Box.Width;
    Box.AutoAdjustLayout(lapAutoAdjustForDPI, 96, 120, 0, 0);
    Check(Box.Width = Round(BaseWidth * 1.25), 'Side-labelled editor scales its width at 125%');
    Box.AutoAdjustLayout(lapAutoAdjustForDPI, 120, 96, 0, 0);
    Check(Box.Width = BaseWidth, 'Side-labelled editor returns to its logical width');
  finally
    Box.Free;
  end;
end;

procedure TestEditorDefaults;
var
  Box, Restored: TModernEditButton;
  Combo: TModernComboBox;
  Source: TStringStream;
  Stream: TMemoryStream;
begin
  RegisterClass(TModernEditButton);
  Box := TModernEditButton.Create(nil);
  Combo := TModernComboBox.Create(nil);
  Source := TStringStream.Create('object Legacy: TModernEditButton' + LineEnding + 'end');
  Stream := TMemoryStream.Create;
  try
    Check(Box.AutoSize and Combo.AutoSize and (Box.ButtonWidth = 23) and
      (Combo.ButtonWidth = 23), 'New editors use the new defaults');
    Stream.WriteComponent(Box);
    Stream.Position := 0;
    Restored := TModernEditButton(Stream.ReadComponent(nil));
    try
      Check(Restored.AutoSize and (Restored.ButtonWidth = 23), 'New defaults survive streaming');
    finally
      Restored.Free;
    end;
    Stream.Clear;
    ObjectTextToBinary(Source, Stream);
    Stream.Position := 0;
    Restored := TModernEditButton(Stream.ReadComponent(nil));
    try
      Check(not Restored.AutoSize and (Restored.ButtonWidth = 28), 'Legacy omitted properties keep their values');
    finally
      Restored.Free;
    end;
  finally
    Stream.Free;
    Source.Free;
    Combo.Free;
    Box.Free;
  end;
end;

procedure TestDescriptionFont;
var
  Button: TMeasuredCommand;
  Bitmap: TBitmap;
  Before, After: TSize;
begin
  Button := TMeasuredCommand.Create(nil);
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(32, 32);
    Button.Caption := 'Title';
    Button.Description := 'Optional detail';
    Button.Font.Size := 10;
    Bitmap.Canvas.Font.Assign(Button.Font);
    Before := Button.MeasureBlock(Bitmap.Canvas);
    Button.DescriptionFont.Size := 20;
    After := Button.MeasureBlock(Bitmap.Canvas);
    Check((After.cy > Before.cy) and (After.cx > Before.cx) and
      (Bitmap.Canvas.Font.Size = 10), 'Description font changes measurement independently');
    Button.Font.Size := 12;
    Check(Button.DescriptionFont.Size = 20, 'Customized description font is independent');
  finally
    Bitmap.Free;
    Button.Free;
  end;
end;

procedure TestImageResolution;
var
  Box: TImageSearchBox;
  List: TImageList;
  SmallIcon, LargeIcon, Output: TBitmap;
  Icon: TSize;
begin
  Box := TImageSearchBox.Create(nil);
  List := TImageList.Create(nil);
  SmallIcon := TBitmap.Create;
  LargeIcon := TBitmap.Create;
  Output := TBitmap.Create;
  try
    Check(Box.ShowIcon and (Box.IconSize.cx > 0), 'SearchBox shows its default icon');
    Box.ShowIcon := False;
    Check((Box.IconSize.cx = 0) and (Box.IconIndent = 0), 'Hidden default icon leaves no indent');
    List.Width := 16;
    List.Height := 8;
    List.Scaled := True;
    SmallIcon.SetSize(16, 8);
    SmallIcon.Canvas.Brush.Color := clRed;
    SmallIcon.Canvas.FillRect(0, 0, 16, 8);
    LargeIcon.SetSize(20, 10);
    LargeIcon.Canvas.Brush.Color := clBlue;
    LargeIcon.Canvas.FillRect(0, 0, 20, 10);
    List.Add(SmallIcon, nil);
    Box.Font.PixelsPerInch := 120;
    Box.ImageWidth := 16;
    Box.Images := List;
    Box.ImageIndex := 0;
    Icon := Box.IconSize;
    Check((Icon.cx = 16) and (Icon.cy = 8), '125% uses the list fallback at its own dimensions');
    List.Clear;
    List.RegisterResolutions([20]);
    List.AddMultipleResolutions([TCustomBitmap(SmallIcon), TCustomBitmap(LargeIcon)]);
    Box.SetBounds(0, 0, 120, 18);
    Box.Padding.Top := 5;
    Box.Padding.Bottom := 5;
    Icon := Box.IconSize;
    Check((Icon.cx = 20) and (Icon.cy = 10), '125% uses the exact rectangular resolution');
    Check(Box.IconIndent = 24, 'text leaves room for the entire native-width image');
    Output.SetSize(120, 18);
    Box.Render(Output);
    Check((ColorToRGB(Output.Canvas.Pixels[8, 8]) = clBlue) and
      (ColorToRGB(Output.Canvas.Pixels[25, 8]) = clBlue) and
      (ColorToRGB(Output.Canvas.Pixels[8, 4]) = clBlue),
      'painting uses the large list image at native size despite text padding');
  finally
    Box.Free;
    List.Free;
    SmallIcon.Free;
    LargeIcon.Free;
    Output.Free;
  end;
end;

var E: TMeasuredEdit; P: TCustomControl; O: TEvents;
  I, Measures, W, H: Integer; Face, Flag: string;
  Mask: TModernMaskEdit;
  EditButton: TModernEditButton;
  NumberBox: TModernNumberBox;
  Calendar: TModernCalendar;
  ButtonGroup: TModernButtonGroup;
  Memo: TModernMemo;
  Chips: TModernChipsEdit;
begin
  TestSideLabelScale;
  TestEditorDefaults;
  TestDescriptionFont;
  TestImageResolution;
  P := TCustomControl.Create(nil);
  E := TMeasuredEdit.Create(nil);
  O := TEvents.Create;
  Mask := TModernMaskEdit.Create(nil);
  EditButton := TModernEditButton.Create(nil);
  NumberBox := TModernNumberBox.Create(nil);
  Calendar := TModernCalendar.Create(nil);
  ButtonGroup := TModernButtonGroup.Create(nil);
  Memo := TModernMemo.Create(nil);
  Chips := TModernChipsEdit.Create(nil);
  try
    Check(Mask.RoundedCorners and EditButton.RoundedCorners and
      NumberBox.RoundedCorners and Calendar.RoundedCorners and
      ButtonGroup.RoundedCorners and Memo.RoundedCorners and
      Chips.RoundedCorners, 'ModernControls fields and rounded containers default to rounded');
    Memo.Text := 'á😀' + #13#10 + 'éx' + #13;
    Memo.WordWrap := True;
    Memo.SelStart := 5;
    Check((Memo.CaretPos.X = 2) and (Memo.CaretPos.Y = 1),
      'Memo caret reports logical lines and UTF-8 code point columns');
    Memo.SelLength := 2;
    Check((Memo.CaretPos.X = 0) and (Memo.CaretPos.Y = 2),
      'Memo caret reports the selection endpoint on the trailing empty line');
    Memo.CaretPos := Point(1, 1);
    Check((Memo.CaretPos.X = 0) and (Memo.CaretPos.Y = 1) and
      (Memo.SelLength = 0), 'Memo moves to the preceding grapheme boundary and clears selection');
    Memo.CaretPos := Point(99, 0);
    Check((Memo.CaretPos.X = 2) and (Memo.CaretPos.Y = 0),
      'Memo limits the column to the end of the logical line');
    Memo.CaretPos := Point(0, 99);
    Check((Memo.CaretPos.X = 0) and (Memo.CaretPos.Y = 2),
      'Memo limits a line beyond the text to the end of the document');
    Memo.CaretPos := Point(-1, -1);
    Check((Memo.CaretPos.X = 0) and (Memo.CaretPos.Y = 0),
      'Memo limits negative coordinates to zero');
    Memo.ReadOnly := True;
    Memo.Lines.Add('Finished');
    Memo.ScrollToEnd;
    Check((Memo.CaretPos.X = 8) and (Memo.CaretPos.Y = 3) and
      (Memo.SelLength = 0), 'Memo moves to the end of an appended log line in read-only mode');
    E.Width := 213;
    E.Parent := P;
    Check(E.RoundedCorners, 'editors use rounded corners by default');
    Check(E.CaptionFont.Color = clGrayText, 'caption font starts in muted gray');
    E.Text := '25';
    E.PrefixCaption := 'Mass';
    E.SuffixCaption := 'g';
    Check((E.EditBounds.Left > E.FieldBounds.Left) and
      (E.EditBounds.Right < E.FieldBounds.Right), 'captions reserve both edges');
    Check(E.Text = '25', 'captions remain outside editable text');
    P.AutoSize := True;
    E.AutoSize := True;
    E.GetPreferredSize(W, H);
    Check((E.Width = 213) and (W = 213) and (H = 30),
      'empty AutoSize changes height only');
    E.Text := StringOfChar('a', 30);
    E.GetPreferredSize(W, H);
    Check((E.Width = 213) and (W = 213) and (H = 30), 'long text preserves configured width');
    E.Width := 347;
    E.Text := StringOfChar('c', 60);
    Check(E.Width = 347, 'manual width remains configurable with AutoSize');
    E.GetPreferredSize(W, H);
    Measures := E.HeightMeasures;
    for I := 1 to 20 do
    begin
      E.SelStart := I;
      E.GetPreferredSize(W, H);
    end;
    Check(E.HeightMeasures = Measures, 'caret must not invalidate preferred size');
    E.BeginUpdate;
    try
      E.Padding.Left := 20; E.Padding.Right := 20;
      E.Text := StringOfChar('b', 40);
    finally E.EndUpdate; end;
    E.GetPreferredSize(W, H);
    Check((E.Width = 347) and (H = 30), 'horizontal padding and text preserve width');
    E.Padding.Top := 12;
    E.GetPreferredSize(W, H);
    Check((E.Width = 347) and (H = 38), 'vertical padding adjusts height only');
    E.Text := '';
    E.GetPreferredSize(W, H);
    Check((E.Width = 347) and (H = 38), 'clearing text preserves width and height metrics');
    E.AutoSize := False;
    E.OnChange := @O.Changed; E.OnUTF8KeyPress := @O.UTF8Input;
    Face := UnicodeToUTF8($1F600);
    E.Perform(LM_CHAR, $D83D, 0);
    Check((E.Text = '') and (O.Changes = 0) and (O.UTF8Events = 0), 'high surrogate pending only');
    E.Perform(LM_CHAR, $DE00, 0);
    Check((E.Text = Face) and (O.Changes = 1) and (O.UTF8Events = 1), 'pair enters once via UTF8 event');
    E.Undo; Check(E.Text = '', 'surrogate undo is atomic');
    E.Redo; Check(E.Text = Face, 'surrogate redo');
    E.Text := ''; E.Perform(LM_CHAR, $DE00, 0);
    Check(E.Text = '', 'orphan low surrogate ignored');
    E.Perform(LM_CHAR, $D83D, 0); E.Input('x'); E.Perform(LM_CHAR, $DE00, 0);
    Check(E.Text = 'x', 'UTF8 input interrupts incomplete pair');
    E.Text := ''; E.Perform(LM_CHAR, $D83D, 0); E.LoseFocus;
    E.Perform(LM_CHAR, $DE00, 0); Check(E.Text = '', 'focus loss discards partial pair');
    E.Perform(LM_CHAR, $D83D, 0); E.ReadOnly := True; E.ReadOnly := False;
    E.Perform(LM_CHAR, $DE00, 0); Check(E.Text = '', 'readonly transition discards partial pair');
    E.Perform(LM_CHAR, $D83D, 0); E.Enabled := False; E.Enabled := True;
    E.Perform(LM_CHAR, $DE00, 0); Check(E.Text = '', 'disabled transition discards partial pair');
    E.MaxLength := 1;
    E.Perform(LM_CHAR, $D83D, 0); E.Perform(LM_CHAR, $DE00, 0);
    Check((E.Text = Face) and (UTF8Length(E.Text) = 1), 'non-BMP counts as one code point');
    O.SuppressInput := True; E.Text := '';
    E.Perform(LM_CHAR, $D83D, 0); E.Perform(LM_CHAR, $DE00, 0);
    Check(E.Text = '', 'UTF8 callback may veto decoded pair');
    O.SuppressInput := False; E.MaxLength := 0;
    for I := 0 to 1 do
    begin
      E.Perform(LM_CHAR, $D83C, 0); E.Perform(LM_CHAR, $DDE7 + I * 16, 0);
    end;
    Flag := UnicodeToUTF8($1F1E7) + UnicodeToUTF8($1F1F7);
    Check(E.Text = Flag, 'consecutive supplementary characters retain sequence');
    WriteLn('PASS: AutoSize layout/cache/batches and UTF16 surrogate input/events/history');
  finally
    Chips.Free;
    Memo.Free;
    ButtonGroup.Free;
    Calendar.Free;
    NumberBox.Free;
    EditButton.Free;
    Mask.Free;
    E.Free;
    P.Free;
    O.Free;
  end;
end.
