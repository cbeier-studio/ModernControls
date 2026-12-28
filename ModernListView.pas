unit ModernListView;

{$mode objfpc}{$H+}

interface

uses Classes, Types, Controls, Graphics, StdCtrls, ComCtrls, ImgList,
  ModernPanel, ModernThemeManager;

type
  TModernListView = class(TModernPanel)
  private
    FList: TListView;
    procedure ListClick(Sender: TObject);
    procedure ListDoubleClick(Sender: TObject);
    function GetItemIndex: Integer;
    procedure SetItemIndex(Value: Integer);
    function GetSelected: TListItem;
    procedure SetSelected(Value: TListItem);
    function GetViewStyle: TViewStyle;
    procedure SetViewStyle(Value: TViewStyle);
    function GetColumns: TListColumns;
    procedure SetColumns(Value: TListColumns);
    function GetItems: TListItems;
    procedure SetItems(Value: TListItems);
    function GetIconOptions: TIconOptions;
    procedure SetIconOptions(Value: TIconOptions);
    function GetScrollBars: TScrollStyle;
    procedure SetScrollBars(Value: TScrollStyle);
    function GetSortColumn: Integer;
    procedure SetSortColumn(Value: Integer);
    function GetSortDirection: TSortDirection;
    procedure SetSortDirection(Value: TSortDirection);
    function GetSortType: TSortType;
    procedure SetSortType(Value: TSortType);
    function GetSmallImages: TCustomImageList;
    procedure SetSmallImages(Value: TCustomImageList);
    function GetSmallImagesWidth: Integer;
    procedure SetSmallImagesWidth(Value: Integer);
    function GetLargeImages: TCustomImageList;
    procedure SetLargeImages(Value: TCustomImageList);
    function GetLargeImagesWidth: Integer;
    procedure SetLargeImagesWidth(Value: Integer);
    function GetStateImages: TCustomImageList;
    procedure SetStateImages(Value: TCustomImageList);
    function GetStateImagesWidth: Integer;
    procedure SetStateImagesWidth(Value: Integer);
    function GetAutoSort: Boolean;
    procedure SetAutoSort(Value: Boolean);
    function GetColumnClick: Boolean;
    procedure SetColumnClick(Value: Boolean);
    function GetHideSelection: Boolean;
    procedure SetHideSelection(Value: Boolean);
    function GetShowColumnHeaders: Boolean;
    procedure SetShowColumnHeaders(Value: Boolean);
    function GetToolTips: Boolean;
    procedure SetToolTips(Value: Boolean);
    function GetMultiSelect: Boolean;
    procedure SetMultiSelect(Value: Boolean);
    function GetRowSelect: Boolean;
    procedure SetRowSelect(Value: Boolean);
    function GetGridLines: Boolean;
    procedure SetGridLines(Value: Boolean);
    function GetCheckBoxes: Boolean;
    procedure SetCheckBoxes(Value: Boolean);
    function GetAutoWidthLastColumn: Boolean;
    procedure SetAutoWidthLastColumn(Value: Boolean);
    function GetAutoSortIndicator: Boolean;
    procedure SetAutoSortIndicator(Value: Boolean);
    function GetReadOnly: Boolean;
    procedure SetReadOnly(Value: Boolean);
    function GetOnSelectItem: TLVSelectItemEvent;
    procedure SetOnSelectItem(Value: TLVSelectItemEvent);
    function GetOnColumnClick: TLVColumnClickEvent;
    procedure SetOnColumnClick(Value: TLVColumnClickEvent);
    function GetOnItemChecked: TLVCheckedItemEvent;
    procedure SetOnItemChecked(Value: TLVCheckedItemEvent);
    function GetOnChange: TLVChangeEvent;
    procedure SetOnChange(Value: TLVChangeEvent);
    function GetOnChanging: TLVChangingEvent;
    procedure SetOnChanging(Value: TLVChangingEvent);
    function GetOnCompare: TLVCompareEvent;
    procedure SetOnCompare(Value: TLVCompareEvent);
  protected
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure ThemeChanged; override;
    procedure FontChanged(Sender: TObject); override;
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Invalidate; override;
    procedure SetFocus; override;
    property NativeList: TListView read FList;
    property ItemIndex: Integer read GetItemIndex write SetItemIndex;
    property Selected: TListItem read GetSelected write SetSelected;
  published
    property ViewStyle: TViewStyle read GetViewStyle write SetViewStyle default vsList;
    property Columns: TListColumns read GetColumns write SetColumns;
    property Items: TListItems read GetItems write SetItems;
    property IconOptions: TIconOptions read GetIconOptions write SetIconOptions;
    property ScrollBars: TScrollStyle read GetScrollBars write SetScrollBars default ssBoth;
    property SortColumn: Integer read GetSortColumn write SetSortColumn default -1;
    property SortDirection: TSortDirection read GetSortDirection write SetSortDirection default sdAscending;
    property SortType: TSortType read GetSortType write SetSortType default stNone;
    property SmallImages: TCustomImageList read GetSmallImages write SetSmallImages;
    property SmallImagesWidth: Integer read GetSmallImagesWidth write SetSmallImagesWidth default 0;
    property LargeImages: TCustomImageList read GetLargeImages write SetLargeImages;
    property LargeImagesWidth: Integer read GetLargeImagesWidth write SetLargeImagesWidth default 0;
    property StateImages: TCustomImageList read GetStateImages write SetStateImages;
    property StateImagesWidth: Integer read GetStateImagesWidth write SetStateImagesWidth default 0;
    property AutoSort: Boolean read GetAutoSort write SetAutoSort default True;
    property ColumnClick: Boolean read GetColumnClick write SetColumnClick default True;
    property HideSelection: Boolean read GetHideSelection write SetHideSelection default True;
    property ShowColumnHeaders: Boolean read GetShowColumnHeaders write SetShowColumnHeaders default True;
    property ToolTips: Boolean read GetToolTips write SetToolTips default True;
    property MultiSelect: Boolean read GetMultiSelect write SetMultiSelect default False;
    property RowSelect: Boolean read GetRowSelect write SetRowSelect default False;
    property GridLines: Boolean read GetGridLines write SetGridLines default False;
    property CheckBoxes: Boolean read GetCheckBoxes write SetCheckBoxes default False;
    property AutoWidthLastColumn: Boolean read GetAutoWidthLastColumn write SetAutoWidthLastColumn default False;
    property AutoSortIndicator: Boolean read GetAutoSortIndicator write SetAutoSortIndicator default False;
    property ReadOnly: Boolean read GetReadOnly write SetReadOnly default False;
    property OnSelectItem: TLVSelectItemEvent read GetOnSelectItem write SetOnSelectItem;
    property OnColumnClick: TLVColumnClickEvent read GetOnColumnClick write SetOnColumnClick;
    property OnItemChecked: TLVCheckedItemEvent read GetOnItemChecked write SetOnItemChecked;
    property OnChange: TLVChangeEvent read GetOnChange write SetOnChange;
    property OnChanging: TLVChangingEvent read GetOnChanging write SetOnChanging;
    property OnCompare: TLVCompareEvent read GetOnCompare write SetOnCompare;
  end;

implementation

uses Math;

constructor TModernListView.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csAcceptsControls];
  SetInitialBounds(0, 0, 320, 180);
  FList := TListView.Create(Self);
  FList.SetSubComponent(True);
  FList.BorderStyle := bsNone;
  FList.Align := alClient;
  FList.OnClick := @ListClick;
  FList.OnDblClick := @ListDoubleClick;
  FList.Parent := Self;
  ThemeChanged;
end;

procedure TModernListView.GetChildren(Proc: TGetChildProc; Root: TComponent);
begin
  // Items and columns are streamed through the outer control.
end;

procedure TModernListView.SetFocus;
begin
  FList.SetFocus;
end;

procedure TModernListView.ListClick(Sender: TObject);
begin
  Click;
end;

procedure TModernListView.ListDoubleClick(Sender: TObject);
begin
  DblClick;
end;

procedure TModernListView.AdjustClientRect(var ARect: TRect);
var
  Gap: Integer;
begin
  inherited AdjustClientRect(ARect);
  Gap := Scale96ToFont(2);
  if RoundedCorners then
    Inc(Gap, Min(Scale96ToFont(CornerRadius), Max(0, Min(ARect.Width, ARect.Height) div 2)) div 3);
  InflateRect(ARect, -Gap, -Gap);
  ARect.Right := Max(ARect.Left, ARect.Right);
  ARect.Bottom := Max(ARect.Top, ARect.Bottom);
end;

procedure TModernListView.ThemeChanged;
var
  Theme: TModernTheme;
begin
  inherited;
  if (FList = nil) or (csDestroying in ComponentState) then Exit;
  Theme := Palette;
  FList.Color := EffectiveSurfaceColor;
  FList.Font.Assign(Font);
  if Theme <> nil then FList.Font.Color := Theme.TextColor;
end;

procedure TModernListView.FontChanged(Sender: TObject);
begin
  inherited;
  ThemeChanged;
end;

procedure TModernListView.Invalidate;
begin
  if Assigned(FList) and not (csDestroying in ComponentState) then
    FList.Color := EffectiveSurfaceColor;
  inherited;
end;

function TModernListView.GetItemIndex: Integer;
begin
  Result := FList.ItemIndex;
end;

procedure TModernListView.SetItemIndex(Value: Integer);
begin
  FList.ItemIndex := Value;
end;

function TModernListView.GetSelected: TListItem;
begin
  Result := FList.Selected;
end;

procedure TModernListView.SetSelected(Value: TListItem);
begin
  FList.Selected := Value;
end;

function TModernListView.GetViewStyle: TViewStyle;
begin
  Result := FList.ViewStyle;
end;

procedure TModernListView.SetViewStyle(Value: TViewStyle);
begin
  FList.ViewStyle := Value;
end;

function TModernListView.GetColumns: TListColumns;
begin
  Result := FList.Columns;
end;

procedure TModernListView.SetColumns(Value: TListColumns);
begin
  FList.Columns := Value;
end;

function TModernListView.GetItems: TListItems;
begin
  Result := FList.Items;
end;

procedure TModernListView.SetItems(Value: TListItems);
begin
  FList.Items := Value;
end;

function TModernListView.GetIconOptions: TIconOptions;
begin
  Result := FList.IconOptions;
end;

procedure TModernListView.SetIconOptions(Value: TIconOptions);
begin
  FList.IconOptions := Value;
end;

function TModernListView.GetScrollBars: TScrollStyle;
begin
  Result := FList.ScrollBars;
end;

procedure TModernListView.SetScrollBars(Value: TScrollStyle);
begin
  FList.ScrollBars := Value;
end;

function TModernListView.GetSortColumn: Integer;
begin
  Result := FList.SortColumn;
end;

procedure TModernListView.SetSortColumn(Value: Integer);
begin
  FList.SortColumn := Value;
end;

function TModernListView.GetSortDirection: TSortDirection;
begin
  Result := FList.SortDirection;
end;

procedure TModernListView.SetSortDirection(Value: TSortDirection);
begin
  FList.SortDirection := Value;
end;

function TModernListView.GetSortType: TSortType;
begin
  Result := FList.SortType;
end;

procedure TModernListView.SetSortType(Value: TSortType);
begin
  FList.SortType := Value;
end;

function TModernListView.GetSmallImages: TCustomImageList;
begin
  Result := FList.SmallImages;
end;

procedure TModernListView.SetSmallImages(Value: TCustomImageList);
begin
  FList.SmallImages := Value;
end;

function TModernListView.GetSmallImagesWidth: Integer;
begin
  Result := FList.SmallImagesWidth;
end;

procedure TModernListView.SetSmallImagesWidth(Value: Integer);
begin
  FList.SmallImagesWidth := Value;
end;

function TModernListView.GetLargeImages: TCustomImageList;
begin
  Result := FList.LargeImages;
end;

procedure TModernListView.SetLargeImages(Value: TCustomImageList);
begin
  FList.LargeImages := Value;
end;

function TModernListView.GetLargeImagesWidth: Integer;
begin
  Result := FList.LargeImagesWidth;
end;

procedure TModernListView.SetLargeImagesWidth(Value: Integer);
begin
  FList.LargeImagesWidth := Value;
end;

function TModernListView.GetStateImages: TCustomImageList;
begin
  Result := FList.StateImages;
end;

procedure TModernListView.SetStateImages(Value: TCustomImageList);
begin
  FList.StateImages := Value;
end;

function TModernListView.GetStateImagesWidth: Integer;
begin
  Result := FList.StateImagesWidth;
end;

procedure TModernListView.SetStateImagesWidth(Value: Integer);
begin
  FList.StateImagesWidth := Value;
end;

function TModernListView.GetAutoSort: Boolean;
begin
  Result := FList.AutoSort;
end;

procedure TModernListView.SetAutoSort(Value: Boolean);
begin
  FList.AutoSort := Value;
end;

function TModernListView.GetColumnClick: Boolean;
begin
  Result := FList.ColumnClick;
end;

procedure TModernListView.SetColumnClick(Value: Boolean);
begin
  FList.ColumnClick := Value;
end;

function TModernListView.GetHideSelection: Boolean;
begin
  Result := FList.HideSelection;
end;

procedure TModernListView.SetHideSelection(Value: Boolean);
begin
  FList.HideSelection := Value;
end;

function TModernListView.GetShowColumnHeaders: Boolean;
begin
  Result := FList.ShowColumnHeaders;
end;

procedure TModernListView.SetShowColumnHeaders(Value: Boolean);
begin
  FList.ShowColumnHeaders := Value;
end;

function TModernListView.GetToolTips: Boolean;
begin
  Result := FList.ToolTips;
end;

procedure TModernListView.SetToolTips(Value: Boolean);
begin
  FList.ToolTips := Value;
end;

function TModernListView.GetMultiSelect: Boolean;
begin
  Result := FList.MultiSelect;
end;

procedure TModernListView.SetMultiSelect(Value: Boolean);
begin
  FList.MultiSelect := Value;
end;

function TModernListView.GetRowSelect: Boolean;
begin
  Result := FList.RowSelect;
end;

procedure TModernListView.SetRowSelect(Value: Boolean);
begin
  FList.RowSelect := Value;
end;

function TModernListView.GetGridLines: Boolean;
begin
  Result := FList.GridLines;
end;

procedure TModernListView.SetGridLines(Value: Boolean);
begin
  FList.GridLines := Value;
end;

function TModernListView.GetCheckBoxes: Boolean;
begin
  Result := FList.CheckBoxes;
end;

procedure TModernListView.SetCheckBoxes(Value: Boolean);
begin
  FList.CheckBoxes := Value;
end;

function TModernListView.GetAutoWidthLastColumn: Boolean;
begin
  Result := FList.AutoWidthLastColumn;
end;

procedure TModernListView.SetAutoWidthLastColumn(Value: Boolean);
begin
  FList.AutoWidthLastColumn := Value;
end;

function TModernListView.GetAutoSortIndicator: Boolean;
begin
  Result := FList.AutoSortIndicator;
end;

procedure TModernListView.SetAutoSortIndicator(Value: Boolean);
begin
  FList.AutoSortIndicator := Value;
end;

function TModernListView.GetReadOnly: Boolean;
begin
  Result := FList.ReadOnly;
end;

procedure TModernListView.SetReadOnly(Value: Boolean);
begin
  FList.ReadOnly := Value;
end;

function TModernListView.GetOnSelectItem: TLVSelectItemEvent;
begin
  Result := FList.OnSelectItem;
end;

procedure TModernListView.SetOnSelectItem(Value: TLVSelectItemEvent);
begin
  FList.OnSelectItem := Value;
end;

function TModernListView.GetOnColumnClick: TLVColumnClickEvent;
begin
  Result := FList.OnColumnClick;
end;

procedure TModernListView.SetOnColumnClick(Value: TLVColumnClickEvent);
begin
  FList.OnColumnClick := Value;
end;

function TModernListView.GetOnItemChecked: TLVCheckedItemEvent;
begin
  Result := FList.OnItemChecked;
end;

procedure TModernListView.SetOnItemChecked(Value: TLVCheckedItemEvent);
begin
  FList.OnItemChecked := Value;
end;

function TModernListView.GetOnChange: TLVChangeEvent;
begin
  Result := FList.OnChange;
end;

procedure TModernListView.SetOnChange(Value: TLVChangeEvent);
begin
  FList.OnChange := Value;
end;

function TModernListView.GetOnChanging: TLVChangingEvent;
begin
  Result := FList.OnChanging;
end;

procedure TModernListView.SetOnChanging(Value: TLVChangingEvent);
begin
  FList.OnChanging := Value;
end;

function TModernListView.GetOnCompare: TLVCompareEvent;
begin
  Result := FList.OnCompare;
end;

procedure TModernListView.SetOnCompare(Value: TLVCompareEvent);
begin
  FList.OnCompare := Value;
end;

end.
