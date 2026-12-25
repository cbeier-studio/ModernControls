unit ModernComboBoxEx;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Graphics, ImgList, Controls, LMessages, ComboEx, ModernComboBox, ModernListBox;

type
  TModernComboExItem = class(TListControlItem)
  private
    FIndent: Integer;
    FSelectedImageIndex, FOverlayImageIndex: TImageIndex;
    procedure SetIndent(Value: Integer);
    procedure SetSelectedImageIndex(Value: TImageIndex);
    procedure SetOverlayImageIndex(Value: TImageIndex);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(ACollection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
  published
    property Indent: Integer read FIndent write SetIndent default 0;
    property SelectedImageIndex: TImageIndex read FSelectedImageIndex
      write SetSelectedImageIndex default -1;
    property OverlayImageIndex: TImageIndex read FOverlayImageIndex
      write SetOverlayImageIndex default -1;
  end;

  TModernComboExItems = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TModernComboExItem;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TPersistent);
    function Add: TModernComboExItem;
    function AddItem(const ACaption: string; AImageIndex: TImageIndex = -1;
      AOverlayImageIndex: TImageIndex = -1; ASelectedImageIndex: TImageIndex = -1;
      AIndent: Integer = 0; AData: Pointer = nil): TModernComboExItem;
    property Items[Index: Integer]: TModernComboExItem read GetItem; default;
  end;

  TModernComboBoxEx = class(TModernComboBox)
  private
    FItemsEx: TModernComboExItems;
    FMaxIndent: Integer;
    FAutoCompleteOptions: TAutoCompleteOptions;
    FStyleEx: TComboBoxExStyles;
    procedure SetStyleEx(Value: TComboBoxExStyles);
    procedure SetItemsEx(Value: TModernComboExItems);
    procedure RebuildItems;
    function ItemDetails(Token: TObject): TModernComboExItem;
    function ImageResolution(PPI: Integer; CanvasScale: Double): TScaledImageListResolution;
    function ResolvedImageIndex(Item: TModernComboExItem; Selected: Boolean): TImageIndex;
    function ValidImage(Index: TImageIndex): Boolean;
  protected
    function AppendCompletion: Boolean; override;
    function SuggestCompletion: Boolean; override;
    function CompletionCaseSensitive: Boolean; override;
    function CompletionText(const Value: string): string; override;
    function SuggestSearch: Boolean; override;
    function SuggestBiDiMode: TBiDiMode; override;
    function AcceptSuggestionWithTab: Boolean; override;
    function SuggestWithArrows: Boolean; override;
    procedure SearchSuggestion(const Query: string); override;
    function LeadingImageSize: TSize; override;
    function WordClass(APosition: Integer): Integer; override;
    procedure ConstrainedResize(var MinWidth, MinHeight, MaxWidth, MaxHeight: TConstraintSize); override;
    function CreateDropDownList(AOwner: TComponent): TModernListBox; override;
    function DropDownItemHeight: Integer; override;
    function EffectiveLeadingImageIndex: TImageIndex; override;
    procedure PaintLeadingImage(const Bounds: TRect); override;
    procedure SelectionChanging(NewIndex: Integer); override;
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: Integer;
      WithThemeSpace: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function ItemExAt(Index: Integer): TModernComboExItem;
  published
    property AutoCompleteOptions: TAutoCompleteOptions read FAutoCompleteOptions
      write FAutoCompleteOptions default [acoAutoAppend];
    property StyleEx: TComboBoxExStyles read FStyleEx write SetStyleEx default [];
    property Items stored False;
    property ItemsEx: TModernComboExItems read FItemsEx write SetItemsEx;
  end;

implementation

uses Math, SysUtils, LCLType, LCLIntf, LazUTF8, ModernEdit;

type
  TModernComboExList = class(TModernListBox)
  private
    FCombo: TModernComboBoxEx;
    function IconResolution: TScaledImageListResolution;
    procedure WMGetDlgCode(var Message: TLMGetDlgCode); message LM_GETDLGCODE;
  protected
    function ItemPrefixWidth: Integer; override;
    procedure PaintItemPrefix(Index: Integer; var TextBounds: TRect); override;
  end;

constructor TModernComboExItem.Create(ACollection: TCollection);
begin
  FSelectedImageIndex := -1;
  FOverlayImageIndex := -1;
  inherited Create(ACollection);
end;

procedure TModernComboExItem.Assign(Source: TPersistent);
var
  Item: TModernComboExItem;
begin
  if Source is TModernComboExItem then
  begin
    Item := TModernComboExItem(Source);
    if Collection <> nil then Collection.BeginUpdate;
    try
      Caption := Item.Caption;
      ImageIndex := Item.ImageIndex;
      SelectedImageIndex := Item.SelectedImageIndex;
      OverlayImageIndex := Item.OverlayImageIndex;
      Indent := Item.Indent;
      Data := Item.Data;
    finally
      if Collection <> nil then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

function TModernComboExItem.GetDisplayName: string;
begin
  Result := Caption;
  if Result = '' then
    Result := inherited GetDisplayName;
end;

procedure TModernComboExItem.SetIndent(Value: Integer);
begin
  Value := EnsureRange(Value, 0, 255);
  if FIndent = Value then Exit;
  FIndent := Value;
  Changed(False);
end;

procedure TModernComboExItem.SetSelectedImageIndex(Value: TImageIndex);
begin
  if FSelectedImageIndex = Value then Exit;
  FSelectedImageIndex := Value;
  Changed(False);
end;

procedure TModernComboExItem.SetOverlayImageIndex(Value: TImageIndex);
begin
  if FOverlayImageIndex = Value then Exit;
  FOverlayImageIndex := Value;
  Changed(False);
end;

constructor TModernComboExItems.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TModernComboExItem);
end;

function TModernComboExItems.GetItem(Index: Integer): TModernComboExItem;
begin
  Result := TModernComboExItem(inherited Items[Index]);
end;

function TModernComboExItems.Add: TModernComboExItem;
begin
  Result := TModernComboExItem(inherited Add);
end;

function TModernComboExItems.AddItem(const ACaption: string; AImageIndex,
  AOverlayImageIndex, ASelectedImageIndex: TImageIndex; AIndent: Integer;
  AData: Pointer): TModernComboExItem;
begin
  BeginUpdate;
  try
    Result := Add;
    Result.Caption := ACaption;
    Result.ImageIndex := AImageIndex;
    Result.OverlayImageIndex := AOverlayImageIndex;
    Result.SelectedImageIndex := ASelectedImageIndex;
    Result.Indent := AIndent;
    Result.Data := AData;
  finally
    EndUpdate;
  end;
end;

procedure TModernComboExItems.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if (Owner is TModernComboBoxEx) and
    not (csDestroying in TModernComboBoxEx(Owner).ComponentState) then
    TModernComboBoxEx(Owner).RebuildItems;
end;

constructor TModernComboBoxEx.Create(AOwner: TComponent);
begin
  FAutoCompleteOptions := [acoAutoAppend];
  inherited Create(AOwner);
  FItemsEx := TModernComboExItems.Create(Self);
end;

destructor TModernComboBoxEx.Destroy;
begin
  Destroying;
  FreeAndNil(FItemsEx);
  inherited Destroy;
end;

procedure TModernComboBoxEx.SetItemsEx(Value: TModernComboExItems);
begin
  if Value <> FItemsEx then
    FItemsEx.Assign(Value);
end;

procedure TModernComboBoxEx.RebuildItems;
var
  I, OldIndex: Integer;
  SelectedToken: TObject;
  Entry: TModernComboExItem;
begin
  if FItemsEx = nil then Exit;
  OldIndex := ItemIndex;
  SelectedToken := nil;
  if OldIndex >= 0 then
    SelectedToken := Items.Objects[OldIndex];
  FMaxIndent := 0;
  Items.BeginUpdate;
  try
    Items.Clear;
    for I := 0 to FItemsEx.Count - 1 do
    begin
      Entry := FItemsEx[I];
      FMaxIndent := Max(FMaxIndent, Entry.Indent);
      { IDs remain valid across reordering and never dereference deleted items. }
      Items.AddObject(Entry.Caption, TObject(PtrInt(Entry.ID) + 1));
    end;
  finally
    Items.EndUpdate;
  end;
  Invalidate;
  if (OldIndex >= 0) and not (csLoading in ComponentState) then
    ItemIndex := Items.IndexOfObject(SelectedToken);
end;

function TModernComboBoxEx.ItemDetails(Token: TObject): TModernComboExItem;
begin
  Result := nil;
  if (FItemsEx <> nil) and (PtrUInt(Token) > 0) and
    (PtrUInt(Token) <= PtrUInt(High(Integer))) then
    Result := TModernComboExItem(FItemsEx.FindItemID(PtrInt(Token) - 1));
end;

function TModernComboBoxEx.ItemExAt(Index: Integer): TModernComboExItem;
begin
  Result := nil;
  if (FItemsEx <> nil) and (Index >= 0) and (Index < Items.Count) then
    Result := ItemDetails(Items.Objects[Index]);
end;

function TModernComboBoxEx.ValidImage(Index: TImageIndex): Boolean;
begin
  Result := (Images <> nil) and (Index >= 0) and (Index < Images.Count);
end;

function TModernComboBoxEx.ResolvedImageIndex(Item: TModernComboExItem;
  Selected: Boolean): TImageIndex;
begin
  Result := -1;
  if Item = nil then Exit;
  Result := Item.ImageIndex;
  if Selected and ValidImage(Item.SelectedImageIndex) then
    Result := Item.SelectedImageIndex;
end;

procedure TModernComboBoxEx.SetStyleEx(Value: TComboBoxExStyles);
begin
  if FStyleEx = Value then Exit;
  FStyleEx := Value;
  MetricsChanged(Self);
end;

function TModernComboBoxEx.AppendCompletion: Boolean;
begin
  Result := inherited AppendCompletion and (acoAutoAppend in FAutoCompleteOptions);
end;

function TModernComboBoxEx.SuggestCompletion: Boolean;
begin
  Result := inherited AppendCompletion and (acoAutoSuggest in FAutoCompleteOptions);
end;

function TModernComboBoxEx.CompletionCaseSensitive: Boolean;
begin
  Result := inherited CompletionCaseSensitive or (csExCaseSensitive in FStyleEx);
end;

function TModernComboBoxEx.CompletionText(const Value: string): string;
const
  Prefixes: array[0..2] of string = ('https://', 'http://', 'www.');
var
  Prefix: string;
begin
  Result := Value;
  if acoFilterPrefixes in FAutoCompleteOptions then
    for Prefix in Prefixes do
      if SameText(Copy(Result, 1, Length(Prefix)), Prefix) then
        Delete(Result, 1, Length(Prefix));
end;

function TModernComboBoxEx.SuggestSearch: Boolean;
begin
  Result := acoSearch in FAutoCompleteOptions;
end;

function TModernComboBoxEx.SuggestBiDiMode: TBiDiMode;
begin
  Result := inherited SuggestBiDiMode;
  if acoRtlReading in FAutoCompleteOptions then Result := bdRightToLeftReadingOnly;
end;

function TModernComboBoxEx.AcceptSuggestionWithTab: Boolean;
begin
  Result := acoUseTab in FAutoCompleteOptions;
end;

function TModernComboBoxEx.SuggestWithArrows: Boolean;
begin
  Result := SuggestCompletion and (acoUpDownKeyDropsList in FAutoCompleteOptions);
end;

procedure TModernComboBoxEx.SearchSuggestion(const Query: string);
var
  Encoded: string;
  C: AnsiChar;
begin
  Encoded := '';
  for C in Query do
    if C in ['a'..'z', 'A'..'Z', '0'..'9', '-', '_', '.', '~'] then
      Encoded := Encoded + C
    else
      Encoded := Encoded + '%' + IntToHex(Ord(C), 2);
  OpenURL('https://www.bing.com/search?q=' + Encoded);
end;

function TModernComboBoxEx.LeadingImageSize: TSize;
var
  Resolution: TScaledImageListResolution;
begin
  if csExNoEditImageIndent in FStyleEx then Exit(Types.Size(0, 0));
  if csExNoEditImage in FStyleEx then
  begin
    Resolution := ImageResolution(Scale96ToFont(96), GetCanvasScaleFactor);
    Exit(Types.Size(Resolution.Width, 0));
  end;
  Result := inherited LeadingImageSize;
end;

function TModernComboBoxEx.WordClass(APosition: Integer): Integer;
var
  Ch: string;
begin
  if csExPathWordBreak in FStyleEx then
  begin
    Ch := UTF8Copy(Text, APosition + 1, 1);
    if (Ch = '/') or (Ch = '\') or (Ch = '.') then Exit(0);
  end;
  Result := inherited WordClass(APosition);
end;

procedure TModernComboBoxEx.ConstrainedResize(var MinWidth, MinHeight, MaxWidth, MaxHeight: TConstraintSize);
begin
  if not (csExNoSizeLimit in FStyleEx) then
  begin
    if MaxHeight > 0 then MinHeight := Max(MinHeight, Min(MaxHeight, Scale96ToFont(16)))
    else MinHeight := Max(MinHeight, Scale96ToFont(16));
  end;
  inherited ConstrainedResize(MinWidth, MinHeight, MaxWidth, MaxHeight);
end;

function TModernComboBoxEx.EffectiveLeadingImageIndex: TImageIndex;
begin
  if FStyleEx * [csExNoEditImage, csExNoEditImageIndent] <> [] then Exit(-1);
  if ItemIndex < 0 then
    Exit(inherited EffectiveLeadingImageIndex);
  Result := ResolvedImageIndex(ItemExAt(ItemIndex), True);
end;

procedure TModernComboBoxEx.PaintLeadingImage(const Bounds: TRect);
var
  Entry: TModernComboExItem;
  Resolution: TScaledImageListResolution;
begin
  if FStyleEx * [csExNoEditImage, csExNoEditImageIndent] <> [] then Exit;
  inherited PaintLeadingImage(Bounds);
  if (Bounds.Right <= Bounds.Left) or (ItemIndex < 0) or not Glyph.Empty then Exit;
  Entry := ItemExAt(ItemIndex);
  if (Entry = nil) or not ValidImage(Entry.OverlayImageIndex) then Exit;
  Resolution := LeadingImageResolution;
  if Resolution.Valid then
    Resolution.Draw(Canvas, Bounds.Left, Bounds.Top, Entry.OverlayImageIndex, Enabled);
end;

function TModernComboBoxEx.ImageResolution(PPI: Integer;
  CanvasScale: Double): TScaledImageListResolution;
begin
  Result := Default(TScaledImageListResolution);
  if (Images <> nil) and (Images.Count > 0) then
    Result := Images.ResolutionForPPI[ImageWidth, PPI, CanvasScale];
end;

procedure TModernComboBoxEx.SelectionChanging(NewIndex: Integer);
begin
  inherited SelectionChanging(NewIndex);
  Invalidate;
end;

procedure TModernComboBoxEx.CalculatePreferredSize(var PreferredWidth,
  PreferredHeight: Integer; WithThemeSpace: Boolean);
var
  Resolution: TScaledImageListResolution;
  StrokeWidth: Integer;
begin
  inherited CalculatePreferredSize(PreferredWidth, PreferredHeight, WithThemeSpace);
  if FStyleEx * [csExNoEditImage, csExNoEditImageIndent] <> [] then Exit;
  Resolution := ImageResolution(Scale96ToFont(96), 1);
  if not Resolution.Valid then Exit;
  StrokeWidth := 0;
  if Border.Style <> psClear then
    StrokeWidth := Max(1, Border.Width);
  PreferredHeight := Max(PreferredHeight, Resolution.Height + Padding.Top +
    Padding.Bottom + 2 * StrokeWidth);
end;

function TModernComboBoxEx.DropDownItemHeight: Integer;
var
  Resolution: TScaledImageListResolution;
begin
  Result := inherited DropDownItemHeight;
  if (ItemHeight > 0) or (FStyleEx * [csExNoEditImage, csExNoEditImageIndent] <> []) then Exit;
  Resolution := ImageResolution(Scale96ToFont(96), 1);
  if Resolution.Valid then
    Result := Max(Result, Resolution.Height + Scale96ToFont(6));
end;

function TModernComboBoxEx.CreateDropDownList(AOwner: TComponent): TModernListBox;
begin
  Result := TModernComboExList.Create(AOwner);
  TModernComboExList(Result).FCombo := Self;
end;

procedure TModernComboExList.WMGetDlgCode(var Message: TLMGetDlgCode);
begin
  inherited WMGetDlgCode(Message);
  if (FCombo <> nil) and (acoUseTab in FCombo.AutoCompleteOptions) then
    Message.Result := Message.Result or DLGC_WANTTAB;
end;

function TModernComboExList.IconResolution: TScaledImageListResolution;
begin
  Result := FCombo.ImageResolution(Scale96ToFont(96), GetCanvasScaleFactor);
end;

function TModernComboExList.ItemPrefixWidth: Integer;
var
  Resolution: TScaledImageListResolution;
begin
  Result := FCombo.FMaxIndent * Scale96ToFont(12);
  if csExNoEditImageIndent in FCombo.FStyleEx then Exit;
  Resolution := IconResolution;
  if Resolution.Valid then
    Inc(Result, Resolution.Width + Scale96ToFont(4));
end;

procedure TModernComboExList.PaintItemPrefix(Index: Integer; var TextBounds: TRect);
var
  Entry: TModernComboExItem;
  Resolution: TScaledImageListResolution;
  Image, Offset, W, H, X, Y: Integer;
  Bounds: TRect;
  RTL: Boolean;
begin
  if FCombo.FStyleEx * [csExNoEditImage, csExNoEditImageIndent] <> [] then Exit;
  Entry := FCombo.ItemDetails(Items.Objects[Index]);
  if Entry = nil then Exit;
  RTL := UseRightToLeftAlignment;
  Offset := Entry.Indent * Scale96ToFont(12);
  Resolution := IconResolution;
  if Resolution.Valid then
  begin
    Image := FCombo.ResolvedImageIndex(Entry, Index = ItemIndex);
    H := Min(Resolution.Height, TextBounds.Bottom - TextBounds.Top);
    W := Min(Resolution.Width, TextBounds.Right - TextBounds.Left - Offset);
    if (H > 0) and (W > 0) and FCombo.ValidImage(Image) then
    begin
      W := Min(W, MulDiv(H, Resolution.Width, Resolution.Height));
      H := MulDiv(W, Resolution.Height, Resolution.Width);
      if RTL then
        X := TextBounds.Right - Offset - W
      else
        X := TextBounds.Left + Offset;
      Y := TextBounds.Top + (TextBounds.Bottom - TextBounds.Top - H) div 2;
      Bounds := Types.Bounds(X, Y, W, H);
      Resolution.StretchDraw(Canvas, Image, Bounds, Enabled);
      if FCombo.ValidImage(Entry.OverlayImageIndex) then
        Resolution.StretchDraw(Canvas, Entry.OverlayImageIndex, Bounds, Enabled);
    end;
    Inc(Offset, Resolution.Width + Scale96ToFont(4));
  end;
  if RTL then
    TextBounds.Right := Max(TextBounds.Left, TextBounds.Right - Offset)
  else
    TextBounds.Left := Min(TextBounds.Right, TextBounds.Left + Offset);
end;

initialization
  RegisterClass(TModernComboBoxEx);

end.
