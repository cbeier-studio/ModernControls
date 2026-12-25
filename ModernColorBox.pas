unit ModernColorBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Graphics, Dialogs, ColorBox, ModernComboBox, ModernListBox;

const
  ModernColorBoxDefaultStyle = [cbStandardColors, cbExtendedColors, cbPrettyNames];

type
  TModernColorBox = class(TCustomModernComboBox)
  private
    FColorStyle: TColorBoxStyle;
    FLoadingColor: TColor;
    FColorDialog: TColorDialog;
    FCustomColors: TStringList;
    FColorRectWidth, FColorRectHeight, FColorRectOffset: Integer;
    FDefaultColorColor, FNoneColorColor: TColor;
    FCustomActionIndex: Integer;
    FChoosingColor: Boolean;
    FPickedColors: array of TColor;
    procedure SetColorDialog(Value: TColorDialog);
    procedure SetCustomColors(Value: TStrings);
    function GetCustomColors: TStrings;
    procedure CustomColorsChanged(Sender: TObject);
    procedure SetSwatchMetric(Index, Value: Integer);
    procedure SetSpecialColor(Index: Integer; Value: TColor);
    function EnsureColor(Value: TColor): Integer;
    function SwatchWidthWithGap: Integer;
    procedure PaintSwatch(ACanvas: TCanvas; const Bounds: TRect; AColor: TColor; RightToLeft: Boolean);
    procedure BuildPalette(ASelected: TColor);
    function GetSelected: TColor;
    procedure SetSelected(Value: TColor);
    procedure SetColorStyle(Value: TColorBoxStyle);
    function GetColorCount: Integer;
    function GetColor(Index: Integer): TColor;
    function GetColorName(Index: Integer): string;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    function DropDownItemHeight: Integer; override;
    function ResolveDropDownChoice(var Choice: Integer; var Alive: Boolean): Boolean; override;
    function CanSearchItem(Index: Integer): Boolean; override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
    function CreateDropDownList(AOwner: TComponent): TModernListBox; override;
    function TextArea: TRect; override;
    procedure Paint; override;
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property ColorCount: Integer read GetColorCount;
    property Colors[Index: Integer]: TColor read GetColor;
    property ColorNames[Index: Integer]: string read GetColorName;
  published
    property Text stored False;
    property ColorDialog: TColorDialog read FColorDialog write SetColorDialog;
    property CustomColors: TStrings read GetCustomColors write SetCustomColors;
    property ColorRectWidth: Integer index 0 read FColorRectWidth write SetSwatchMetric default 16;
    property ColorRectHeight: Integer index 1 read FColorRectHeight write SetSwatchMetric default 12;
    property ColorRectOffset: Integer index 2 read FColorRectOffset write SetSwatchMetric default 6;
    property DefaultColorColor: TColor index 0 read FDefaultColorColor write SetSpecialColor default clWindow;
    property NoneColorColor: TColor index 1 read FNoneColorColor write SetSpecialColor default clNone;
    property ColorStyle: TColorBoxStyle read FColorStyle write SetColorStyle default ModernColorBoxDefaultStyle;
    property Selected: TColor read GetSelected write SetSelected default clBlack;
  end;

implementation

uses Math, SysUtils, LCLStrConsts;

type
  TModernColorDropDownList = class(TModernListBox)
  public
    ColorBox: TModernColorBox;
  protected
    function ItemPrefixWidth: Integer; override;
    procedure PaintItemPrefix(Index: Integer; var TextBounds: TRect); override;
  end;

procedure DrawSwatch(ACanvas: TCanvas; const Bounds: TRect; AColor: TColor; Width, Height: Integer;
  RightToLeft: Boolean);
var
  Swatch: TRect;
begin
  Width  := Min(Width, Bounds.Right - Bounds.Left);
  Height := Min(Height, Bounds.Bottom - Bounds.Top);
  if (Width < 3) or (Height < 3) then
    Exit;
  if RightToLeft then
    Swatch.Left := Bounds.Right - Width
  else
    Swatch.Left := Bounds.Left;
  Swatch.Top := Bounds.Top + (Bounds.Bottom - Bounds.Top - Height) div 2;
  Swatch.Right      := Swatch.Left + Width;
  Swatch.Bottom     := Swatch.Top + Height;
  ACanvas.Pen.Style := psSolid;
  ACanvas.Pen.Width := 1;
  ACanvas.Pen.Color := clGray;
  ACanvas.Brush.Style := bsSolid;
  case AColor of
    clNone:
      ACanvas.Brush.Style := bsClear;
    clDefault:
      ACanvas.Brush.Color := clWindow;
    else
      ACanvas.Brush.Color := ColorToRGB(AColor);
  end;
  ACanvas.Rectangle(Swatch);
  if AColor = clNone then
    ACanvas.Line(Swatch.Left + 1, Swatch.Bottom - 2,
      Swatch.Right - 1, Swatch.Top);
  ACanvas.Brush.Style := bsClear;
end;

function TModernColorDropDownList.ItemPrefixWidth: Integer;
begin
  Result := ColorBox.SwatchWidthWithGap;
end;

procedure TModernColorDropDownList.PaintItemPrefix(Index: Integer; var TextBounds: TRect);
begin
  if Index <> ColorBox.FCustomActionIndex then
    ColorBox.PaintSwatch(Canvas, TextBounds, TColor(PtrInt(Items.Objects[Index])),
      UseRightToLeftAlignment);
  if UseRightToLeftAlignment then
    Dec(TextBounds.Right, ItemPrefixWidth)
  else
    Inc(TextBounds.Left, ItemPrefixWidth);
end;

constructor TModernColorBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FColorStyle      := ModernColorBoxDefaultStyle;
  FLoadingColor    := clBlack;
  FCustomActionIndex := -1;
  FColorRectWidth  := 16;
  FColorRectHeight := 12;
  FColorRectOffset := 6;
  FDefaultColorColor := clWindow;
  FNoneColorColor  := clNone;
  FCustomColors    := TStringList.Create;
  FCustomColors.OnChange := @CustomColorsChanged;
  BuildPalette(clBlack);
end;

destructor TModernColorBox.Destroy;
begin
  FreeAndNil(FCustomColors);
  inherited Destroy;
end;

procedure TModernColorBox.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent = FColorDialog) then
    FColorDialog := nil;
  inherited Notification(AComponent, Operation);
end;

procedure TModernColorBox.SetColorDialog(Value: TColorDialog);
begin
  if FColorDialog = Value then
    Exit;
  if FColorDialog <> nil then
    FColorDialog.RemoveFreeNotification(Self);
  FColorDialog := Value;
  if FColorDialog <> nil then
    FColorDialog.FreeNotification(Self);
end;

function TModernColorBox.GetCustomColors: TStrings;
begin
  Result := FCustomColors;
end;

procedure TModernColorBox.SetCustomColors(Value: TStrings);
begin
  FCustomColors.Assign(Value);
end;

procedure TModernColorBox.CustomColorsChanged(Sender: TObject);
begin
  if not (csLoading in ComponentState) then
    BuildPalette(Selected);
end;

procedure TModernColorBox.Loaded;
begin
  inherited Loaded;
  BuildPalette(FLoadingColor);
end;

procedure TModernColorBox.BuildPalette(ASelected: TColor);
var
  Palette: TColorBox;
  Index: Integer;
  AColor: TColor;
  ColorName, ColorValue: string;
  NumericColor: LongInt;
begin
  Palette := TColorBox.Create(nil);
  try
    Palette.Style := FColorStyle - [cbCustomColor, cbCustomColors];
    Items.BeginUpdate;
    try
      Items.Clear;
      FCustomActionIndex := -1;
      if cbCustomColor in FColorStyle then
        FCustomActionIndex := Items.Add(rsCustomColorCaption);
      for Index := 0 to Palette.Items.Count - 1 do
        Items.AddObject(Palette.ColorNames[Index], TObject(PtrInt(Palette.Colors[Index])));
      if cbCustomColors in FColorStyle then
        for Index := 0 to FCustomColors.Count - 1 do
        begin
          ColorName  := Trim(FCustomColors.Names[Index]);
          ColorValue := Trim(FCustomColors.ValueFromIndex[Index]);
          if (ColorName = '') or (Items.IndexOf(ColorName) >= 0) then
            Continue;
          if not IdentToColor(ColorValue, AColor) then
          begin
            if not TryStrToInt(ColorValue, NumericColor) then
              Continue;
            AColor := TColor(NumericColor);
          end;
          Items.AddObject(ColorName, TObject(PtrInt(AColor)));
        end;
      for AColor in FPickedColors do
        EnsureColor(AColor);
    finally
      Items.EndUpdate;
    end;
  finally
    Palette.Free;
  end;
  SetSelected(ASelected);
end;

procedure TModernColorBox.SetColorStyle(Value: TColorBoxStyle);
begin
  if Value = FColorStyle then
    Exit;
  FColorStyle := Value;
  if not (csLoading in ComponentState) then
    BuildPalette(Selected);
end;

function TModernColorBox.GetSelected: TColor;
begin
  if csLoading in ComponentState then
    Exit(FLoadingColor);
  if (ItemIndex < 0) or (ItemIndex = FCustomActionIndex) then
    Exit(clNone);
  Result := Colors[ItemIndex];
end;

function TModernColorBox.EnsureColor(Value: TColor): Integer;
begin
  for Result := 0 to Items.Count - 1 do
    if (Result <> FCustomActionIndex) and (TColor(PtrInt(Items.Objects[Result])) = Value) then
      Exit;
  Result := Items.AddObject(ColorToString(Value), TObject(PtrInt(Value)));
end;

procedure TModernColorBox.SetSelected(Value: TColor);
begin
  if csLoading in ComponentState then
    FLoadingColor := Value
  else
    ItemIndex     := EnsureColor(Value);
end;

function TModernColorBox.ResolveDropDownChoice(var Choice: Integer; var Alive: Boolean): Boolean;
var
  Dialog: TColorDialog;
  OwnDialog, Accepted: Boolean;
  PreviousCount: Integer;
  Picked: TColor;
begin
  if Choice <> FCustomActionIndex then
    Exit(True);
  if FChoosingColor then
    Exit(False);
  Dialog    := FColorDialog;
  OwnDialog := Dialog = nil;
  if OwnDialog then
    Dialog := TColorDialog.Create(nil);
  FChoosingColor := True;
  try
    Dialog.Color := ColorToRGB(Selected);
    Accepted     := Dialog.Execute;
    if not Alive or not Accepted then
      Exit(False);
    if not OwnDialog and (Dialog <> FColorDialog) then
      Exit(False);
    Picked := Dialog.Color;
  finally
    if Alive then
      FChoosingColor := False;
    if OwnDialog then
      Dialog.Free;
  end;
  PreviousCount := Items.Count;
  Choice := EnsureColor(Picked);
  if Items.Count <> PreviousCount then
  begin
    SetLength(FPickedColors, Length(FPickedColors) + 1);
    FPickedColors[High(FPickedColors)] := Picked;
  end;
  Result := True;
end;

function TModernColorBox.CanSearchItem(Index: Integer): Boolean;
begin
  Result := Index <> FCustomActionIndex;
end;

function TModernColorBox.GetColorCount: Integer;
begin
  Result := Items.Count;
end;

function TModernColorBox.GetColor(Index: Integer): TColor;
begin
  if (Index >= 0) and (Index = FCustomActionIndex) then
    Exit(clNone);
  Result := TColor(PtrInt(Items.Objects[Index]));
end;

function TModernColorBox.GetColorName(Index: Integer): string;
begin
  Result := Items[Index];
end;

function TModernColorBox.CreateDropDownList(AOwner: TComponent): TModernListBox;
begin
  Result := TModernColorDropDownList.Create(AOwner);
  TModernColorDropDownList(Result).ColorBox := Self;
end;

function TModernColorBox.TextArea: TRect;
var
  Offset: Integer;
begin
  Result := inherited TextArea;
  Offset := SwatchWidthWithGap;
  if UseRightToLeftAlignment then
    Result.Right := Max(Result.Left, Result.Right - Offset)
  else
    Result.Left  := Min(Result.Right, Result.Left + Offset);
end;

procedure TModernColorBox.Paint;
begin
  inherited Paint;
  if ItemIndex >= 0 then
    PaintSwatch(Canvas, inherited TextArea, Selected, UseRightToLeftAlignment);
end;

function TModernColorBox.SwatchWidthWithGap: Integer;
begin
  if (FColorRectWidth = 0) or (FColorRectHeight = 0) then
    Exit(0);
  Result := Scale96ToFont(FColorRectWidth) + Scale96ToFont(FColorRectOffset);
end;

procedure TModernColorBox.PaintSwatch(ACanvas: TCanvas; const Bounds: TRect; AColor: TColor; RightToLeft: Boolean);
begin
  case AColor of
    clDefault:
      AColor := FDefaultColorColor;
    clNone:
      AColor := FNoneColorColor;
  end;
  DrawSwatch(ACanvas, Bounds, AColor, Scale96ToFont(FColorRectWidth),
    Scale96ToFont(FColorRectHeight), RightToLeft);
end;

function TModernColorBox.DropDownItemHeight: Integer;
begin
  Result := inherited DropDownItemHeight;
  if SwatchWidthWithGap > 0 then
    Result := Max(Result, Scale96ToFont(FColorRectHeight + 6));
end;

procedure TModernColorBox.CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
  WithThemeSpace: Boolean);
var
  StrokeWidth: Integer;
begin
  inherited CalculatePreferredSize(PreferredWidth, PreferredHeight, WithThemeSpace);
  if SwatchWidthWithGap = 0 then
    Exit;
  StrokeWidth := 0;
  if Border.Style <> psClear then
    StrokeWidth   := Max(1, Border.Width);
  PreferredHeight := Max(PreferredHeight, Scale96ToFont(FColorRectHeight) + Padding.Top +
    Padding.Bottom + 2 * StrokeWidth);
end;

procedure TModernColorBox.SetSwatchMetric(Index, Value: Integer);
var
  Metric: PInteger;
begin
  case Index of
    0:
      Metric := @FColorRectWidth;
    1:
      Metric := @FColorRectHeight;
    else
      Metric := @FColorRectOffset;
  end;
  Value := EnsureRange(Value, 0, 256);
  if Metric^ = Value then
    Exit;
  Metric^ := Value;
  InvalidatePreferredSize;
  if AutoSize then
    AdjustSize;
  Invalidate;
end;

procedure TModernColorBox.SetSpecialColor(Index: Integer; Value: TColor);
begin
  if Index = 0 then
    FDefaultColorColor := Value
  else
    FNoneColorColor    := Value;
  Invalidate;
end;

end.
