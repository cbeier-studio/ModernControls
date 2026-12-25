unit ModernComboBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, LCLType, Controls, Graphics, StdCtrls, Forms, ModernButton, ModernEditButton,
  ModernListBox, ModernPopupForm, ModernThemeManager;

const
  DefaultModernComboAutoCompleteText = [cbactEndOfLineComplete,
    cbactRetainPrefixCase, cbactSearchAscending];

type
  TCustomModernComboBox = class(TModernEditButton)
  private
    FItems: TStringList;
    FAutoComplete, FAutoDropDown, FArrowKeysTraverseList: Boolean;
    FSelectionFieldPressed, FGettingItems: Boolean;
    FDrawCanvas: TCanvas;
    FOnDrawItem: TDrawItemEvent;
    FOnGetItems: TNotifyEvent;
    FOnMeasureItem: TMeasureItemEvent;
    FAutoCompleteText: TComboBoxAutoCompleteText;
    FItemHeight, FItemWidth: Integer;
    FSearchPrefix: string;
    FSearchTick: QWord;
    FStyle: TComboBoxStyle;
    FItemIndex: Integer;
    FLoadingIndex: Integer;
    FCallbackGuard: PBoolean;
    FDropDownCount: Integer;
    FItemColor, FItemTextColor, FSelectionColor, FSelectionTextColor: TColor;
    FPopup: TModernPopupForm;
    FList: TModernListBox;
    FPopupIndices: array of Integer;
    FSuggestionPopup: Boolean;
    FPopupQuery: string;
    FOnSelect, FOnDropDown, FOnCloseUp: TNotifyEvent;
    FClosing, FOpening, FToggleQueued, FToggleTarget: Boolean;
    FClosedOnButtonPress: Boolean;
    procedure PopulatePopup;
    function PopupIndex(Item: Integer): Integer;
    function SourceIndex(Item: Integer): Integer;
    procedure SetPopupMetric(Index, Value: Integer);
    function GetPopupMetric(Index: Integer): Integer;
    procedure SetSorted(Value: Boolean);
    function GetSorted: Boolean;
    function SearchTypedPrefix(const Value: string): Integer;
    function FindPrefix(const Prefix: string; AfterIndex: Integer = -1): Integer;
    procedure AutoOpen(Data: PtrInt);
    procedure ListUTF8KeyPress(Sender: TObject; var UTF8Key: TUTF8Char);
    procedure SelectItem(Choice: Integer);
    procedure QueueToggle;
    procedure ToggleAfterClick(Data: PtrInt);
    function StyleAllowsText: Boolean;
    procedure SetStyle(Value: TComboBoxStyle);
    procedure SetItems(Value: TStrings);
    function GetItems: TStrings;
    function GetItemIndex: Integer;
    procedure SetItemIndex(Value: Integer);
    procedure SetDropDownCount(Value: Integer);
    procedure SetListColor(Index: Integer; Value: TColor);
    procedure ItemsChanged(Sender: TObject);
    procedure PopupDeactivate(Sender: TObject);
    function GetComboCanvas: TCanvas;
    procedure DrawListItem(Control: TWinControl; Index: Integer; ARect: TRect; State: LCLType.TOwnerDrawState);
    procedure MeasureListItem(Control: TWinControl; Index: Integer; var AHeight: Integer);
    procedure ListMouseUp(Sender: TObject; MouseButton: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ListKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure UpdateListAppearance;
    function GetDroppedDown: Boolean;
    procedure SetDroppedDown(Value: Boolean);
    procedure OpenDropDown(Direction: Integer; FromTyping: Boolean = False);
    procedure CloseDropDown(Accept: Boolean; RestoreFocus: Boolean = False);
  protected
    function AppendCompletion: Boolean; virtual;
    function SuggestCompletion: Boolean; virtual;
    function CompletionCaseSensitive: Boolean; virtual;
    function CompletionText(const Value: string): string; virtual;
    function SuggestSearch: Boolean; virtual;
    function SuggestBiDiMode: TBiDiMode; virtual;
    function AcceptSuggestionWithTab: Boolean; virtual;
    function SuggestWithArrows: Boolean; virtual;
    procedure SearchSuggestion(const Query: string); virtual;
    function DropDownItemHeight: Integer; virtual;
    function ResolveDropDownChoice(var Choice: Integer; var Alive: Boolean): Boolean; virtual;
    function CanSearchItem(Index: Integer): Boolean; virtual;
    procedure SelectionChanging(NewIndex: Integer); virtual;
    function EmptySelectionText: string; virtual;
    function CreateDropDownList(AOwner: TComponent): TModernListBox; virtual;
    procedure CompleteTyping(var Source, Value: string; Caret: Integer); override;
    function CreateButton: TModernButton; override;
    function CanFinishEditing: Boolean; override;
    procedure ThemeChanged; override;
    function ThemeFieldBackground(Theme: TModernTheme): TColor; override;
    procedure Loaded; override;
    procedure RealSetText(const Value: TCaption); override;
    procedure SetReadOnly(AValue: Boolean); override;
    function UsesTextCaret: Boolean; override;
    procedure MouseDown(MouseButton: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure Click; override;
    procedure ReadOnlyTyping(const Value: string); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure EnabledChanged; override;
    procedure DoSendShowHideToInterface; override;
    property OnDrawItem: TDrawItemEvent read FOnDrawItem write FOnDrawItem;
    property OnGetItems: TNotifyEvent read FOnGetItems write FOnGetItems;
    property OnMeasureItem: TMeasureItemEvent read FOnMeasureItem write FOnMeasureItem;
    property Style: TComboBoxStyle read FStyle write SetStyle default csOwnerDrawFixed;
    property Items: TStrings read GetItems write SetItems;
    property ItemIndex: Integer read GetItemIndex write SetItemIndex default -1;
    property ItemHeight: Integer index 0 read GetPopupMetric write SetPopupMetric default 0;
    property ItemWidth: Integer index 1 read GetPopupMetric write SetPopupMetric default 0;
    property Sorted: Boolean read GetSorted write SetSorted default False;
    property ArrowKeysTraverseList: Boolean read FArrowKeysTraverseList write FArrowKeysTraverseList default False;
    property AutoDropDown: Boolean read FAutoDropDown write FAutoDropDown default False;
    property AutoCompleteText: TComboBoxAutoCompleteText read FAutoCompleteText
      write FAutoCompleteText default DefaultModernComboAutoCompleteText;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property Canvas: TCanvas read GetComboCanvas;
    property DroppedDown: Boolean read GetDroppedDown write SetDroppedDown;
  published
    property BorderSpacing;
    property RoundedCorners default True;
    property DefaultContextMenu default False;
    property AutoComplete: Boolean read FAutoComplete write FAutoComplete default False;
    property DropDownCount: Integer read FDropDownCount write SetDropDownCount default 8;
    property ItemColor: TColor index 0 read FItemColor write SetListColor default clDefault;
    property ItemTextColor: TColor index 1 read FItemTextColor write SetListColor default clDefault;
    property SelectionColor: TColor index 2 read FSelectionColor write SetListColor default clHighlight;
    property SelectionTextColor: TColor index 3 read FSelectionTextColor write SetListColor default clHighlightText;
    property OnSelect: TNotifyEvent read FOnSelect write FOnSelect;
    property OnDropDown: TNotifyEvent read FOnDropDown write FOnDropDown;
    property OnCloseUp: TNotifyEvent read FOnCloseUp write FOnCloseUp;
  end;

  TModernComboBox = class(TCustomModernComboBox)
  public
    constructor Create(AOwner: TComponent); override;
  published
    property AutoComplete default True;
    property Style;
    property OnDrawItem;
    property OnGetItems;
    property OnMeasureItem;
    property Items;
    property ItemIndex;
    property ImageWidth;
    property ItemHeight;
    property ItemWidth;
    property Sorted;
    property ArrowKeysTraverseList;
    property AutoDropDown;
    property AutoCompleteText;
  end;

implementation

uses Math, SysUtils, LCLIntf, LazUTF8, ModernEditUnicode, ModernComponentGuard
  {$IFDEF LCLWin32}, Windows{$ENDIF};

resourcestring
  rsSearchSuggestion = 'Search for "%s"';

type
  TModernComboDropButton = class(TModernEditEmbeddedButton)
  protected
    procedure Paint; override;
    procedure MouseUp(MouseButton: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure Activate; override;
  end;

procedure TModernComboDropButton.Paint;
var
  HalfWidth, HalfHeight, SymbolWidth: Integer;
  StrokeColor: TColor;
begin
  inherited Paint;
  if (Caption <> '') or not Glyph.Empty or
    (ShowImage and (Images <> nil) and (ImageIndex >= 0) and (ImageIndex < Images.Count)) then
    Exit;
  SymbolWidth := ImageWidth;
  if SymbolWidth = 0 then
  begin
    HalfWidth := Scale96ToFont(4);
    HalfHeight := Scale96ToFont(2);
  end
  else
  begin
    HalfWidth := Max(1, Scale96ToFont(SymbolWidth) div 2);
    HalfHeight := Max(1, Scale96ToFont(SymbolWidth) div 4);
  end;
  HalfWidth := Min(HalfWidth, (ClientWidth - 2) div 2);
  HalfHeight := Min(HalfHeight, (ClientHeight - 2) div 2);
  StrokeColor := EffectiveSymbolColor(Font.Color);
  PaintChevron(ClientRect, HalfWidth, HalfHeight,
    Max(1, Scale96ToFont(1)), StrokeColor, False);
end;

procedure TModernComboDropButton.Activate;
begin
  TCustomModernComboBox(Owner).QueueToggle;
end;

procedure TModernComboDropButton.MouseUp(MouseButton: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (MouseButton = mbLeft) and not Types.PtInRect(ClientRect, Types.Point(X, Y)) then
    TCustomModernComboBox(Owner).FClosedOnButtonPress := False;
  inherited MouseUp(MouseButton, Shift, X, Y);
end;

function TCustomModernComboBox.CreateButton: TModernButton;
begin
  Result := TModernComboDropButton.Create(Self);
end;

constructor TCustomModernComboBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FItems     := TStringList.Create;
  FItems.Duplicates := dupAccept;
  FItems.OnChange := @ItemsChanged;
  FAutoCompleteText := DefaultModernComboAutoCompleteText;
  FItemIndex := -1;
  FLoadingIndex := -1;
  DefaultContextMenu := False;
  FDropDownCount := 8;
  FItemColor := clDefault;
  FItemTextColor := clDefault;
  FSelectionColor := clHighlight;
  FSelectionTextColor := clHighlightText;
  Style      := csOwnerDrawFixed;
  RoundedCorners := True;
  Button.Caption := '';
  Button.Transparent := True;
end;

destructor TCustomModernComboBox.Destroy;
begin
  Application.RemoveAsyncCalls(Self);
  if FCallbackGuard <> nil then
    FCallbackGuard^ := False;
  FreeAndNil(FPopup);
  FreeAndNil(FItems);
  inherited Destroy;
end;

constructor TModernComboBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  AutoComplete := True;
end;

function TCustomModernComboBox.UsesTextCaret: Boolean;
begin
  Result := not ReadOnly;
end;

procedure TCustomModernComboBox.MouseDown(MouseButton: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FSelectionFieldPressed := (MouseButton = mbLeft) and ReadOnly and IsEnabled and
    Types.PtInRect(FieldBounds, Types.Point(X, Y));
  inherited MouseDown(MouseButton, Shift, X, Y);
end;

procedure TCustomModernComboBox.Click;
begin
  if FSelectionFieldPressed and ReadOnly and IsEnabled then
  begin
    FSelectionFieldPressed := False;
    QueueToggle;
  end;
  inherited Click;
end;

function TCustomModernComboBox.ThemeFieldBackground(Theme: TModernTheme): TColor;
begin
  if StyleAllowsText then
    Result := inherited ThemeFieldBackground(Theme)
  else
    Result := Theme.HoverColor;
end;

function TCustomModernComboBox.StyleAllowsText: Boolean;
begin
  Result := FStyle in [csDropDown, csSimple, csOwnerDrawEditableFixed, csOwnerDrawEditableVariable];
end;

procedure TCustomModernComboBox.SetReadOnly(AValue: Boolean);
begin
  inherited SetReadOnly(AValue or not StyleAllowsText);
end;

procedure TCustomModernComboBox.SetStyle(Value: TComboBoxStyle);
begin
  FSearchPrefix := '';
  FStyle   := Value;
  if DataBinding <> nil then
    UpdateBoundReadOnly
  else
    ReadOnly := not StyleAllowsText;
end;

procedure TCustomModernComboBox.Loaded;
begin
  inherited Loaded;
  SetStyle(FStyle);
  if FLoadingIndex >= 0 then
    SetItemIndex(FLoadingIndex);
end;

function TCustomModernComboBox.GetPopupMetric(Index: Integer): Integer;
begin
  if Index = 0 then Result := FItemHeight else Result := FItemWidth;
end;

procedure TCustomModernComboBox.SetPopupMetric(Index, Value: Integer);
begin
  Value := Max(0, Value);
  if GetPopupMetric(Index) = Value then Exit;
  if Index = 0 then FItemHeight := Value else FItemWidth := Value;
  if DroppedDown then CloseDropDown(False, True);
end;

function TCustomModernComboBox.GetSorted: Boolean;
begin
  Result := FItems.Sorted;
end;

procedure TCustomModernComboBox.SetSorted(Value: Boolean);
var
  Selected, I: Integer;
  SelectedObject: TObject;
  SelectedText: string;
begin
  if Sorted = Value then Exit;
  Selected := ItemIndex;
  SelectedObject := nil;
  if Selected >= 0 then
  begin
    SelectedObject := FItems.Objects[Selected];
    SelectedText := FItems[Selected];
  end;
  FItems.BeginUpdate;
  try
    FItems.Sorted := Value;
    if Selected >= 0 then
    begin
      FItemIndex := -1;
      for I := 0 to FItems.Count - 1 do
        if (FItems[I] = SelectedText) and (FItems.Objects[I] = SelectedObject) then
        begin
          FItemIndex := I;
          Break;
        end;
    end;
  finally
    FItems.EndUpdate;
  end;
end;

function TCustomModernComboBox.AppendCompletion: Boolean;
begin
  Result := FAutoComplete or (cbactEnabled in FAutoCompleteText);
end;

function TCustomModernComboBox.SuggestCompletion: Boolean;
begin
  Result := False;
end;

function TCustomModernComboBox.CompletionCaseSensitive: Boolean;
begin
  Result := cbactSearchCaseSensitive in FAutoCompleteText;
end;

function TCustomModernComboBox.CompletionText(const Value: string): string;
begin
  Result := Value;
end;

function TCustomModernComboBox.SuggestSearch: Boolean;
begin
  Result := False;
end;

function TCustomModernComboBox.SuggestBiDiMode: TBiDiMode;
begin
  Result := BiDiMode;
end;

function TCustomModernComboBox.AcceptSuggestionWithTab: Boolean;
begin
  Result := False;
end;

function TCustomModernComboBox.SuggestWithArrows: Boolean;
begin
  Result := False;
end;

procedure TCustomModernComboBox.SearchSuggestion(const Query: string);
begin
end;

function TCustomModernComboBox.FindPrefix(const Prefix: string; AfterIndex: Integer): Integer;
var
  I, Step, PrefixLength: Integer;
  Match, ItemPrefix: string;
begin
  Result := -1;
  if Prefix = '' then Exit;
  Match := Prefix;
  PrefixLength := UTF8Length(Prefix);
  if not CompletionCaseSensitive then
    Match := UTF8LowerCase(Match);
  I := 0;
  Step := 1;
  if not (cbactSearchAscending in FAutoCompleteText) then
  begin
    I := FItems.Count - 1;
    Step := -1;
  end;
  if AfterIndex >= 0 then I := AfterIndex + Step;
  while (I >= 0) and (I < FItems.Count) do
  begin
    ItemPrefix := UTF8Copy(CompletionText(FItems[I]), 1, PrefixLength);
    if not CompletionCaseSensitive then
      ItemPrefix := UTF8LowerCase(ItemPrefix);
    if (ItemPrefix = Match) and CanSearchItem(I) then Exit(I);
    Inc(I, Step);
  end;
end;

procedure TCustomModernComboBox.AutoOpen(Data: PtrInt);
begin
  if (FAutoDropDown or SuggestCompletion) and Focused and not DroppedDown then OpenDropDown(0, True);
end;

procedure TCustomModernComboBox.ListUTF8KeyPress(Sender: TObject; var UTF8Key: TUTF8Char);
var
  Alive: Boolean;
  PreviousGuard: PBoolean;
  Index: Integer;
begin
  if not (FAutoDropDown or FSuggestionPopup) or (UTF8Key = '') or (Ord(UTF8Key[1]) < 32) or (UTF8Key = #127) then Exit;
  if ReadOnly then
  begin
    Index := SearchTypedPrefix(UTF8Key);
    UTF8Key := '';
    if Index >= 0 then FList.ItemIndex := PopupIndex(Index);
    Exit;
  end;
  Alive := True;
  PreviousGuard := FCallbackGuard;
  FCallbackGuard := @Alive;
  try
    UTF8KeyPress(UTF8Key);
    if Alive and DroppedDown then
      if FSuggestionPopup then PopulatePopup
      else FList.ItemIndex := FindPrefix(UTF8Copy(Text, 1, SelStart));
  finally
    if Alive then FCallbackGuard := PreviousGuard
    else if PreviousGuard <> nil then PreviousGuard^ := False;
  end;
end;

procedure TCustomModernComboBox.CompleteTyping(var Source, Value: string; Caret: Integer);
var
  Index: Integer;
  Item, Prefix, Suffix, Completed, CompletedSource: string;
  Boundaries: TModernGraphemeBoundaries;
begin
  if (PasswordChar <> #0) or (EchoMode <> emNormal) then Exit;
  if (FAutoDropDown or SuggestCompletion) and not DroppedDown then Application.QueueAsyncCall(@AutoOpen, 0);
  if not AppendCompletion or
    (DroppedDown and not (FAutoDropDown or FSuggestionPopup)) or
    ((Caret <> UTF8Length(Value)) and (cbactEndOfLineComplete in FAutoCompleteText)) then Exit;
  Prefix := UTF8Copy(Value, 1, Caret);
  Index := FindPrefix(Prefix);
  while Index >= 0 do
  begin
    Item := CompletionText(FItems[Index]);
    Boundaries := ModernGraphemeBoundaries(Item);
    if (Boundaries[ModernBoundaryIndex(Boundaries, Caret, False)] = Caret) and
      (Pos(#10, Item) = 0) and (Pos(#13, Item) = 0) then
    begin
      Suffix := UTF8Copy(Item, Caret + 1, MaxInt);
      if cbactRetainPrefixCase in FAutoCompleteText then
      begin
        if Caret = UTF8Length(Value) then
          CompletedSource := Source + Suffix
        else
          CompletedSource := CompletionSourcePrefix(Source, Caret) + Suffix;
        Completed := Prefix + Suffix;
      end
      else
      begin
        CompletedSource := Item;
        Completed := Item;
      end;
      case CharCase of
        ecUpperCase: Completed := UTF8UpperCase(Completed);
        ecLowerCase: Completed := UTF8LowerCase(Completed);
      end;
      if (MaxLength = 0) or (UTF8Length(Completed) <= MaxLength) then
      begin
        Source := CompletedSource;
        Value := Completed;
        Exit;
      end;
    end;
    Index := FindPrefix(Prefix, Index);
  end;
end;

function TCustomModernComboBox.GetItems: TStrings;
begin
  Result := FItems;
end;

procedure TCustomModernComboBox.SetItems(Value: TStrings);
begin
  FItems.Assign(Value);
end;

function TCustomModernComboBox.GetItemIndex: Integer;
begin
  Result := FItemIndex;
  if (FItems = nil) or (Result < 0) or (Result >= FItems.Count) then
    Exit(-1);
  if FItems[Result] <> Text then
    Result := -1;
end;

procedure TCustomModernComboBox.SetItemIndex(Value: Integer);
begin
  if csLoading in ComponentState then
  begin
    FLoadingIndex := Value;
    Exit;
  end;
  if (Value < 0) or (Value >= FItems.Count) then
    Value := -1;
  if (DataBinding <> nil) and not BeginTextChange then
    Exit;
  SelectionChanging(Value);
  if Value < 0 then
  begin
    FItemIndex := -1;
    Text := EmptySelectionText;
  end
  else
  begin
    FItemIndex := Value;
    Text := FItems[Value];
  end;
end;

procedure TCustomModernComboBox.SelectionChanging(NewIndex: Integer);
begin
end;

function TCustomModernComboBox.EmptySelectionText: string;
begin
  Result := '';
end;

procedure TCustomModernComboBox.RealSetText(const Value: TCaption);
begin
  if (DataBinding <> nil) and not DataBinding.Reading and
    (not DataBinding.Editing or not CanWriteBoundField) then
    Exit;
  if (FItems <> nil) and (FItemIndex >= 0) and (FItemIndex < FItems.Count) and (FItems[FItemIndex] <> Value) then
    FItemIndex := -1;
  inherited RealSetText(Value);
end;

procedure TCustomModernComboBox.ItemsChanged(Sender: TObject);
begin
  if GetItemIndex < 0 then
    FItemIndex := -1;
  if DroppedDown and (FItems.Count = 0) then
  begin
    CloseDropDown(False, True);
    Exit;
  end;
  if DroppedDown then
    if FSuggestionPopup then PopulatePopup
    else
    begin
      FList.Items.Assign(FItems);
      FList.ItemIndex := ItemIndex;
    end;
end;

procedure TCustomModernComboBox.SetDropDownCount(Value: Integer);
begin
  FDropDownCount := EnsureRange(Value, 1, 100);
end;

procedure TCustomModernComboBox.SetListColor(Index: Integer; Value: TColor);
begin
  case Index of
    0:
      FItemColor     := Value;
    1:
      FItemTextColor := Value;
    2:
    begin
      FSelectionColor := Value;
      inherited SelectionColor := Value;
    end;
    3:
    begin
      FSelectionTextColor := Value;
      inherited SelectionTextColor := Value;
    end;
  end;
  if DroppedDown then
    UpdateListAppearance;
end;

function TCustomModernComboBox.GetDroppedDown: Boolean;
begin
  Result := (FPopup <> nil) and FPopup.Visible;
end;

procedure TCustomModernComboBox.QueueToggle;
begin
  if FToggleQueued or (csDestroying in ComponentState) then
    Exit;
  FToggleTarget := not DroppedDown and not FClosedOnButtonPress;
  FClosedOnButtonPress := False;
  FToggleQueued := True;
  Application.QueueAsyncCall(@ToggleAfterClick, 0);
end;

procedure TCustomModernComboBox.ToggleAfterClick(Data: PtrInt);
begin
  FToggleQueued := False;
  if IsEnabled then DroppedDown := FToggleTarget;
end;

procedure TCustomModernComboBox.SetDroppedDown(Value: Boolean);
begin
  if Value then
    OpenDropDown(0)
  else
    CloseDropDown(False);
end;

function TCustomModernComboBox.CreateDropDownList(AOwner: TComponent): TModernListBox;
begin
  Result := TModernListBox.Create(AOwner);
end;

function TCustomModernComboBox.DropDownItemHeight: Integer;
begin
  if FItemHeight > 0 then Exit(Max(1, Scale96ToFont(FItemHeight)));
  Result := Max(Scale96ToFont(24), MeasureTextHeight + Scale96ToFont(6));
end;

function TCustomModernComboBox.ResolveDropDownChoice(var Choice: Integer; var Alive: Boolean): Boolean;
begin
  Result := True;
end;

function TCustomModernComboBox.CanSearchItem(Index: Integer): Boolean;
begin
  Result := True;
end;

function TCustomModernComboBox.GetComboCanvas: TCanvas;
begin
  if FDrawCanvas <> nil then Result := FDrawCanvas
  else Result := inherited Canvas;
end;

procedure TCustomModernComboBox.DrawListItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: LCLType.TOwnerDrawState);
begin
  if not Assigned(FOnDrawItem) then Exit;
  FDrawCanvas := TModernListBox(Control).Canvas;
  try
    if SourceIndex(Index) >= 0 then
      FOnDrawItem(Self, SourceIndex(Index), ARect, State)
    else
      FDrawCanvas.TextRect(ARect, ARect.Left, ARect.Top, FList.Items[Index]);
  finally
    FDrawCanvas := nil;
  end;
end;

procedure TCustomModernComboBox.MeasureListItem(Control: TWinControl; Index: Integer;
  var AHeight: Integer);
begin
  if Assigned(FOnMeasureItem) and (SourceIndex(Index) >= 0) then
    FOnMeasureItem(Self, SourceIndex(Index), AHeight);
end;

function TCustomModernComboBox.SourceIndex(Item: Integer): Integer;
begin
  if not FSuggestionPopup then Exit(Item);
  if (Item < 0) or (Item >= Length(FPopupIndices)) then Exit(-1);
  Result := FPopupIndices[Item];
end;

function TCustomModernComboBox.PopupIndex(Item: Integer): Integer;
begin
  if not FSuggestionPopup then Exit(Item);
  if Item >= 0 then
    for Result := 0 to High(FPopupIndices) do
      if FPopupIndices[Result] = Item then Exit;
  Result := -1;
end;

procedure TCustomModernComboBox.PopulatePopup;
var
  I, Count, PrefixLength: Integer;
  Prefix, Candidate: string;
begin
  if not FSuggestionPopup then
  begin
    FList.Items.Assign(FItems);
    FList.ItemIndex := ItemIndex;
    Exit;
  end;
  FPopupQuery := UTF8Copy(Text, 1, SelStart);
  Prefix := FPopupQuery;
  PrefixLength := UTF8Length(Prefix);
  if not CompletionCaseSensitive then Prefix := UTF8LowerCase(Prefix);
  Count := 0;
  SetLength(FPopupIndices, FItems.Count + 1);
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    for I := 0 to FItems.Count - 1 do
    begin
      Candidate := UTF8Copy(CompletionText(FItems[I]), 1, PrefixLength);
      if not CompletionCaseSensitive then Candidate := UTF8LowerCase(Candidate);
      if (Candidate <> Prefix) or not CanSearchItem(I) then Continue;
      FPopupIndices[Count] := I;
      FList.Items.AddObject(FItems[I], FItems.Objects[I]);
      Inc(Count);
    end;
    if SuggestSearch and (FPopupQuery <> '') then
    begin
      FPopupIndices[Count] := -1;
      FList.Items.Add(Format(rsSearchSuggestion, [FPopupQuery]));
      Inc(Count);
    end;
    SetLength(FPopupIndices, Count);
  finally
    FList.Items.EndUpdate;
  end;
  if Count > 0 then FList.ItemIndex := 0;
end;

procedure TCustomModernComboBox.OpenDropDown(Direction: Integer; FromTyping: Boolean);
var
  Work: Types.TRect;
  TopLeft, BottomLeft, PopupOrigin: Types.TPoint;
  PopupWidth, Available, Choice, Rows, ListChrome, FirstRow: Integer;
  PopupHeight: Int64;
  Guard: TModernComponentGuard;
  ParentForm: TCustomForm;
  OpenAbove: Boolean;
begin
  if (DataBinding <> nil) and not CanWriteBoundField then
    Exit;
  if DroppedDown then
    Exit;
  if FOpening or FClosing or FGettingItems or not IsEnabled or not Showing or
    (ComponentState * [csDesigning, csDestroying, csLoading] <> []) then
    Exit;

  ParentForm := GetParentForm(Self);
  if ParentForm = nil then
    Exit;
  if Assigned(FOnGetItems) then
  begin
    Guard := TModernComponentGuard.Create(Self);
    FGettingItems := True;
    try
      FOnGetItems(Self);
      if Guard.Target = nil then Exit;
    finally
      if Guard.Target <> nil then FGettingItems := False;
      Guard.Free;
    end;
  end;
  if ((FItems.Count = 0) and not (FromTyping and SuggestCompletion and SuggestSearch)) or
    not IsEnabled or not Showing then Exit;
  if FPopup = nil then
  begin
    FPopup := TModernPopupForm.CreateNew(Self);
    FPopup.BorderStyle := bsNone;
    FPopup.PopupMode := pmExplicit;
    FPopup.AutoScroll := False;
    FPopup.Scaled := False;
    FPopup.ShowInTaskBar := stNever;
    FPopup.OnDeactivate := @PopupDeactivate;
    FPopup.OnOutsideWheel := @PopupDeactivate;
    FList  := CreateDropDownList(FPopup);
    FList.Parent := FPopup;
    FList.Align := alClient;
    FList.RoundedCorners := False;
    {$IFDEF LCLWin32}
    FList.Border.Style := psClear;
{$ENDIF}
    FList.IntegralHeight := True;
    FList.OnMouseUp := @ListMouseUp;
    FList.OnKeyDown := @ListKeyDown;
    FList.OnUTF8KeyPress := @ListUTF8KeyPress;
    FPopup.OnKeyDown := @ListKeyDown;
    FPopup.KeyPreview := True;
  end;
  FPopup.PopupParent := ParentForm;
  UpdateListAppearance;
  FSuggestionPopup := FromTyping and not ReadOnly and SuggestCompletion;
  FList.BidiMode := SuggestBiDiMode;
  FList.OnMeasureItem := nil;
  FList.ItemHeight := DropDownItemHeight;
  PopulatePopup;
  if FList.Items.Count = 0 then Exit;
  if Assigned(FOnDrawItem) then FList.OnDrawItem := @DrawListItem
  else FList.OnDrawItem := nil;
  if Assigned(FOnMeasureItem) then FList.OnMeasureItem := @MeasureListItem;
  Choice := ItemIndex;
  if FromTyping then
  begin
    if ReadOnly then
      Choice := FindPrefix(FSearchPrefix)
    else if FSuggestionPopup then
      Choice := FList.ItemIndex
    else
      Choice := FindPrefix(UTF8Copy(Text, 1, SelStart));
  end;
  if Direction <> 0 then
  begin
    if (Choice < 0) and (Direction < 0) then
      Choice := FList.Items.Count;
    Choice   := EnsureRange(Choice + Direction, 0, FList.Items.Count - 1);
  end;
  TopLeft := ClientToScreen(Types.Point(0, 0));
  BottomLeft := ClientToScreen(Types.Point(0, ClientHeight));
  Work := Screen.MonitorFromPoint(BottomLeft).WorkareaRect;
  Rows := Min(FDropDownCount, FList.Items.Count);
  ListChrome := 0;
  if FList.Border.Style <> psClear then
    ListChrome := 2 * Max(1, FList.Scale96ToFont(FList.Border.Width));
  FirstRow := Max(0, Choice - Rows + 1);
  PopupHeight := FList.RowsHeight(FirstRow, Rows) + ListChrome;
  Available    := Work.Bottom - BottomLeft.Y;
  OpenAbove    := (PopupHeight > Available) and (TopLeft.Y - Work.Top > Available);
  if OpenAbove then
    Available := TopLeft.Y - Work.Top;
  while PopupHeight > Available do
  begin
    Dec(Rows);
    if Rows <= 0 then Exit;
    FirstRow := Max(0, Choice - Rows + 1);
    PopupHeight := FList.RowsHeight(FirstRow, Rows) + ListChrome;
  end;
  if FItemWidth > 0 then
    PopupWidth := Max(Width, Scale96ToFont(FItemWidth))
  else
    PopupWidth := Max(Width, FList.PreferredListWidth(Rows < FList.Items.Count));
  PopupWidth := Min(PopupWidth, Work.Right - Work.Left);
  if PopupWidth <= 0 then
    Exit;
  if OpenAbove then
    BottomLeft.Y := TopLeft.Y - PopupHeight;
  PopupOrigin    := Types.Point(EnsureRange(BottomLeft.X, Work.Left, Work.Right - PopupWidth),
    Max(Work.Top, BottomLeft.Y));
  FPopup.SetBounds(PopupOrigin.X, PopupOrigin.Y, PopupWidth, PopupHeight);
  FList.ItemIndex := Choice;
  FList.TopIndex := FirstRow;
  FPopup.ActiveControl := FList;
  { Allow the widgetset to finish moving focus from the owner to the list. }
  FOpening := True;
  try
    FPopup.Show;
    FPopup.ApplyNativeFrame(Types.Bounds(PopupOrigin.X, PopupOrigin.Y, PopupWidth, PopupHeight));
    if FList.CanFocus then
      FList.SetFocus;
  finally
    FOpening := False;
  end;
  if DroppedDown and Assigned(FOnDropDown) then
    FOnDropDown(Self);
end;

function TCustomModernComboBox.CanFinishEditing: Boolean;
begin
  Result := not (FOpening or FClosing or DroppedDown);
end;

procedure TCustomModernComboBox.CloseDropDown(Accept: Boolean; RestoreFocus: Boolean);
var
  Choice: Integer;
  Query: string;
  Alive: Boolean;
  PreviousGuard: PBoolean;
begin
  if not DroppedDown or FClosing then
    Exit;
  Query := '';
  if FSuggestionPopup and (FList.ItemIndex >= 0) and
    (SourceIndex(FList.ItemIndex) = -1) then Query := FPopupQuery;
  Choice := SourceIndex(FList.ItemIndex);
  FClosing := True;
  try
    FPopup.Hide;
    if RestoreFocus and CanFocus then
      SetFocus;
  finally
    FClosing := False;
  end;
  Alive := True;
  PreviousGuard := FCallbackGuard;
  FCallbackGuard := @Alive;
  try
    if Accept and (Choice >= 0) and (Choice < FItems.Count) and ResolveDropDownChoice(Choice, Alive) and
      Alive then
    begin
      SetItemIndex(Choice);
      if Alive and (ItemIndex = Choice) and Assigned(FOnSelect) then
        FOnSelect(Self);
      if Alive and (ItemIndex = Choice) then
        EditingDone;
    end;
    if Accept and Alive and (Query <> '') then SearchSuggestion(Query);
    if Alive and Assigned(FOnCloseUp) then
      FOnCloseUp(Self);
  finally
    if Alive then
      FCallbackGuard := PreviousGuard
    else
    if PreviousGuard <> nil then
      PreviousGuard^ := False;
  end;
end;

procedure TCustomModernComboBox.PopupDeactivate(Sender: TObject);
var
  CursorPosition: Types.TPoint;
begin
  if FOpening or FClosing or not DroppedDown then
    Exit;
  { Clicking the arrow can deactivate the popup before Click is delivered. }
  FClosedOnButtonPress :=
    {$IFDEF LCLWin32}
    { Activation can change before the owner receives the queued mouse down. }
    (Windows.GetAsyncKeyState(LCLType.VK_LBUTTON) < 0) and
{$ELSE}
    (LCLIntf.GetKeyState(VK_LBUTTON) < 0) and
    {$ENDIF}
    LCLIntf.GetCursorPos(CursorPosition) and
    (((Button <> nil) and Button.Visible and Button.IsEnabled and
      Types.PtInRect(Button.BoundsRect, ScreenToClient(CursorPosition))) or
      (ReadOnly and Types.PtInRect(FieldBounds, ScreenToClient(CursorPosition))));
  CloseDropDown(False);
end;

procedure TCustomModernComboBox.ListMouseUp(Sender: TObject; MouseButton: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Index: Integer;
begin
  if MouseButton <> mbLeft then
    Exit;
  Index := FList.ItemAtPos(Types.Point(X, Y), True);
  if Index < 0 then
    Exit;
  FList.ItemIndex := Index;
  CloseDropDown(True, True);
end;

procedure TCustomModernComboBox.ListKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Accept, Alive: Boolean;
  PreviousGuard: PBoolean;
begin
  if (FAutoDropDown or FSuggestionPopup) and not ReadOnly and (Shift = []) and (Key in [VK_BACK, VK_DELETE]) then
  begin
    Alive := True;
    PreviousGuard := FCallbackGuard;
    FCallbackGuard := @Alive;
    try
      KeyDown(Key, Shift);
      if Alive and DroppedDown then
        if FSuggestionPopup then PopulatePopup
        else FList.ItemIndex := FindPrefix(UTF8Copy(Text, 1, SelStart));
    finally
      if Alive then FCallbackGuard := PreviousGuard
      else if PreviousGuard <> nil then PreviousGuard^ := False;
    end;
    Exit;
  end;
  if (Key in [VK_RETURN, VK_ESCAPE, VK_F4, VK_TAB]) or ((Key = VK_UP) and (ssAlt in Shift)) then
  begin
    Accept := (Key = VK_RETURN) or ((Key = VK_TAB) and FSuggestionPopup and AcceptSuggestionWithTab);
    Key    := 0;
    CloseDropDown(Accept, True);
  end;
end;

function TCustomModernComboBox.SearchTypedPrefix(const Value: string): Integer;
var
  Tick: QWord;
  Prefix: string;
begin
  Tick := GetTickCount64;
  if Tick - FSearchTick > 1000 then FSearchPrefix := '';
  FSearchTick := Tick;
  Prefix := FSearchPrefix + Value;
  Result := FindPrefix(Prefix);
  if Result >= 0 then FSearchPrefix := Prefix;
end;

procedure TCustomModernComboBox.ReadOnlyTyping(const Value: string);
var
  Index: Integer;
begin
  if not IsEnabled or DroppedDown then Exit;
  if FAutoDropDown then Application.QueueAsyncCall(@AutoOpen, 0);
  if not (FAutoComplete or FAutoDropDown or (cbactEnabled in FAutoCompleteText)) then Exit;
  Index := SearchTypedPrefix(Value);
  if (Index >= 0) and (FAutoComplete or (cbactEnabled in FAutoCompleteText)) then
    SetItemIndex(Index);
end;

procedure TCustomModernComboBox.SelectItem(Choice: Integer);
var
  Alive: Boolean;
  PreviousGuard: PBoolean;
begin
  if Choice = ItemIndex then Exit;
  Alive := True;
  PreviousGuard := FCallbackGuard;
  FCallbackGuard := @Alive;
  try
    if ResolveDropDownChoice(Choice, Alive) and Alive then
    begin
      SetItemIndex(Choice);
      if Alive and (ItemIndex = Choice) and Assigned(FOnSelect) then FOnSelect(Self);
    end;
  finally
    if Alive then FCallbackGuard := PreviousGuard
    else if PreviousGuard <> nil then PreviousGuard^ := False;
  end;
end;

procedure TCustomModernComboBox.KeyDown(var Key: Word; Shift: TShiftState);
var
  Step, Choice: Integer;
begin
  FClosedOnButtonPress := False;
  inherited KeyDown(Key, Shift);
  if not IsEnabled or ((FItems.Count = 0) and not Assigned(FOnGetItems) and not SuggestSearch) then
    Exit;
  if (Shift = []) and (Key in [VK_UP, VK_DOWN]) then
  begin
    Step := 1;
    if Key = VK_UP then Step := -1;
    Key := 0;
    if SuggestWithArrows and not ReadOnly then
      OpenDropDown(0, True)
    else if FArrowKeysTraverseList and not FAutoDropDown and (FItems.Count > 0) then
    begin
      Choice := ItemIndex;
      if (Choice < 0) and (Step < 0) then Choice := FItems.Count;
      SelectItem(EnsureRange(Choice + Step, 0, FItems.Count - 1));
    end
    else
      OpenDropDown(Step);
    Exit;
  end;
  if ((Key = VK_DOWN) and (Shift = [ssAlt])) or ((Key = VK_SPACE) and ReadOnly and (Shift = [])) then
  begin
    Key := 0;
    DroppedDown := True;
  end;
end;

procedure TCustomModernComboBox.EnabledChanged;
begin
  inherited EnabledChanged;
  if not IsEnabled and DroppedDown then
    CloseDropDown(False);
end;

procedure TCustomModernComboBox.DoSendShowHideToInterface;
begin
  inherited DoSendShowHideToInterface;
  if not Showing and DroppedDown then
    CloseDropDown(False);
end;

procedure TCustomModernComboBox.ThemeChanged;
begin
  inherited ThemeChanged;
  if FList <> nil then
    UpdateListAppearance;
end;

procedure TCustomModernComboBox.UpdateListAppearance;
var
  Palette: TModernTheme;
begin
  Palette := CurrentTheme;
  FList.ThemeManager := ThemeManager;
  FList.Font.Assign(Font);
  if FItemTextColor <> clDefault then
    FList.Font.Color := FItemTextColor;
  if FItemColor = clDefault then
    FList.Color := GetColorResolvingParent
  else
    FList.Color := FItemColor;
  if FSelectionColor = clDefault then
    FList.SelectionColor := clHighlight
  else
    FList.SelectionColor := FSelectionColor;
  if FSelectionTextColor = clDefault then
    FList.SelectionTextColor := clHighlightText
  else
    FList.SelectionTextColor := FSelectionTextColor;
  if Palette <> nil then
  begin
    FList.Color      := Palette.WindowColor;
    FList.Font.Color := Palette.TextColor;
    FList.SelectionColor := Palette.SelectionColor;
    FList.SelectionTextColor := Palette.TextColor;
  end;
end;

end.
