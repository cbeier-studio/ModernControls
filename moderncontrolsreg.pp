unit ModernControlsReg;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, TypInfo, Controls, Graphics, ImgList, ComponentEditors, PropEdits, GraphPropEdits, DBPropEdits, StdCtrls, ModernEdit, ModernCalendar,
  ModernButton, ModernBitButton, ModernCommandButton, ModernSplitButton, ModernEditButton, ModernSearchBox, ModernComboBox, ModernComboBoxEx, ModernColorBox, ModernColorGrid,
  ModernDBEditButton, ModernDBNumberBox, ModernDBDateEdit, ModernDBTimeEdit,
  ModernDBMemo, ModernDBComboBox, ModernDBText, ModernDBCheckBox, ModernDBLookupComboBox,
  ModernDBDateTimeEdit, ModernDBListBox, ModernDBRating, ModernDBCalendar,
    ModernDBSwitch, ModernDBChipsEdit, ModernDBChipsPanel,
    ModernDBSliderEdit, ModernDBRadioGroup,
  ModernListBox, ModernCheckList, ModernTreeView, ModernMaskEdit, ModernDBEdit, ModernNumberBox, ModernDateEdit, ModernScrollBox, ModernTimeEdit, ModernMemo,
  ModernCheckBox, ModernCheckGroup, ModernRadioButton, ModernRadioGroup, ModernBadge, ModernSwitch, ModernRating, ModernTabs, ModernHyperlink,
  ModernProgressBar, ModernProgressRing, ModernSegmentedGauge, ModernCalendarHeatmap, ModernHeatmapBar,
  ModernSlider, ModernScrollBar, ModernThemeManager,
  ModernChips, ModernPanel, ModernButtonPanel, ModernCard, ModernStatBox, ModernAlert, ModernToast, ModernAvatar, ModernBreadcrumb, ModernDivider, ModernNavDrawer,
  ModernTimeline, ModernStepper, ModernButtonGroup, ModernPopupMenu, ModernMainMenu, ModernLabel, ModernStatusBar, ModernTDINotebook,
  ModernParchmentEdit, ModernParchmentToolbar,
  ModernColorButton, ModernSliderEdit, ModernToggleButton, ModernFileNameEdit,
  ModernDirectoryEdit, ModernGroupBox, ModernDateTimeEdit, ModernExpandPanel, ModernSplitter, ModernPageControl;

procedure Register;

implementation

uses
  Menus, ObjInspStrConsts;

{$R icons/modernpagecontrol_palette.res}
{$R icons/modernedit_palette.res}
{$R icons/moderncalendar_palette.res}
{$R icons/modernbutton_palette.res}
{$R icons/modernbitbutton_palette.res}
{$R icons/moderncommandbutton_palette.res}
{$R icons/modernbuttonpanel_palette.res}
{$R icons/modernsplitbutton_palette.res}
{$R icons/modernpopupmenu_palette.res}
{$R icons/modernmainmenu_palette.res}
{$R icons/moderneditbutton_palette.res}
{$R icons/modernsearchbox_palette.res}
{$R icons/moderncombobox_palette.res}
{$R icons/moderncomboboxex_palette.res}
{$R icons/moderncolorbox_palette.res}
{$R icons/moderncolorgrid_palette.res}
{$R icons/moderncolorbutton_palette.res}
{$R icons/modernslideredit_palette.res}
{$R icons/moderntogglebutton_palette.res}
{$R icons/modernfilenameedit_palette.res}
{$R icons/moderndirectoryedit_palette.res}
{$R icons/moderngroupbox_palette.res}
{$R icons/moderndatetimeedit_palette.res}
{$R icons/modernexpandpanel_palette.res}
{$R icons/modernsplitter_palette.res}
{$R icons/modernlistbox_palette.res}
{$R icons/modernchecklist_palette.res}
{$R icons/moderntreeview_palette.res}
{$R icons/modernmaskedit_palette.res}
{$R icons/moderndbedit_palette.res}
{$R icons/moderndbeditbutton_palette.res}
{$R icons/moderndbnumberbox_palette.res}
{$R icons/moderndbdateedit_palette.res}
{$R icons/moderndbtimeedit_palette.res}
{$R icons/moderndbmemo_palette.res}
{$R icons/moderndbcombobox_palette.res}
{$R icons/moderndbtext_palette.res}
{$R icons/moderndbcheckbox_palette.res}
{$R icons/moderndbdatetimeedit_palette.res}
{$R icons/moderndblistbox_palette.res}
{$R icons/moderndbrating_palette.res}
{$R icons/moderndbcalendar_palette.res}
{$R icons/moderndbswitch_palette.res}
{$R icons/moderndbchipsedit_palette.res}
{$R icons/moderndbchipspanel_palette.res}
{$R icons/moderndbslideredit_palette.res}
{$R icons/moderndbradiogroup_palette.res}
{$R icons/moderndblookupcombobox_palette.res}

{$R icons/modernnumberbox_palette.res}
{$R icons/moderndateedit_palette.res}
{$R icons/moderntimeedit_palette.res}

{$R icons/modernmemo_palette.res}
{$R icons/modernparchmentedit_palette.res}
{$R icons/modernparchmenttoolbar_palette.res}
{$R icons/modernscrollbox_palette.res}
{$R icons/modernscrollbar_palette.res}
{$R icons/moderncheckbox_palette.res}
{$R icons/modernradiobutton_palette.res}
{$R icons/modernradiogroup_palette.res}
{$R icons/moderncheckgroup_palette.res}
{$R icons/modernbadge_palette.res}
{$R icons/modernswitch_palette.res}
{$R icons/modernrating_palette.res}
{$R icons/moderntabs_palette.res}
{$R icons/modernhyperlink_palette.res}
{$R icons/modernlabel_palette.res}
{$R icons/modernthememanager_palette.res}
{$R icons/modernprogressbar_palette.res}
{$R icons/modernprogressring_palette.res}
{$R icons/modernsegmentedgauge_palette.res}
{$R icons/moderncalendarheatmap_palette.res}
{$R icons/modernheatmapbar_palette.res}
{$R icons/modernslider_palette.res}
{$R icons/modernchip_palette.res}
{$R icons/modernchipsedit_palette.res}
{$R icons/modernchipspanel_palette.res}
{$R icons/modernpanel_palette.res}
{$R icons/moderncard_palette.res}
{$R icons/modernstatbox_palette.res}
{$R icons/modernalert_palette.res}
{$R icons/moderntoast_palette.res}
{$R icons/modernavatar_palette.res}
{$R icons/modernbreadcrumb_palette.res}
{$R icons/moderndivider_palette.res}
{$R icons/modernstatusbar_palette.res}
{$R icons/moderntdinotebook_palette.res}
{$R icons/modernnavdrawer_palette.res}
{$R icons/moderntimeline_palette.res}
{$R icons/modernstepper_palette.res}
{$R icons/modernbuttongroup_palette.res}

type
  TButtonGroupItemsAccess = class(TModernButtonGroupItems);

  TModernImageIndexEditor = class(TImageIndexPropertyEditor)
  protected
    function GetImageList: TCustomImageList; override;
  end;

  TModernComboExImageIndexEditor = class(TImageIndexPropertyEditor)
  public
    function GetImageList: TCustomImageList; override;
  end;

  TModernNavPartImageIndexEditor = class(TImageIndexPropertyEditor)
  protected
    function GetImageList: TCustomImageList; override;
  end;

function TModernComboExImageIndexEditor.GetImageList: TCustomImageList;
var
  Item: TModernComboExItem;
begin
  Result := nil;
  Item := TModernComboExItem(GetComponent(0));
  if (Item.Collection <> nil) and (Item.Collection.Owner is TModernComboBoxEx) then
    Result := TModernComboBoxEx(Item.Collection.Owner).Images;
end;

function TModernNavPartImageIndexEditor.GetImageList: TCustomImageList;
var
  Part: TPersistent;
begin
  Part := GetComponent(0);
  if Part is TModernNavMenuPart then
    Result := TModernNavMenuPart(Part).Drawer.Images
  else
    Result := inherited GetImageList;
end;

function TModernImageIndexEditor.GetImageList: TCustomImageList;
begin
  if (GetComponent(0) is TModernButtonGroupItem) and
    (TModernButtonGroupItem(GetComponent(0)).Collection is TModernButtonGroupItems) then
    Result := TModernButtonGroup(
      TButtonGroupItemsAccess(TModernButtonGroupItem(GetComponent(0)).Collection).GetOwner).Images
  else
  begin
    Result := nil;
    if (GetName = 'ButtonImageIndex') and (GetComponent(0) is TModernEditButton) and
      not (GetComponent(0) is TModernSearchBox) and (TModernEditButton(GetComponent(0)).Button <> nil) then
      Result := TModernEditButton(GetComponent(0)).Button.Images;
    if Result = nil then
      Result := TCustomImageList(GetObjectProp(GetComponent(0), 'Images', TCustomImageList));
  end;
end;

type
  TPageEditorVerb = (pevAdd, pevInsert, pevDelete, pevMoveLeft, pevMoveRight, pevShow);

  TModernPageControlEditor = class(TComponentEditor)
  private
    function PageControl: TModernPageControl;
    procedure ShowPage(Sender: TObject);
  public
    function GetVerbCount: Integer; override;
    function GetVerb(Index: Integer): string; override;
    procedure PrepareItem(Index: Integer; const AnItem: TMenuItem); override;
    procedure ExecuteVerb(Index: Integer); override;
  end;

function TModernPageControlEditor.PageControl: TModernPageControl;
begin
  if GetComponent is TModernTabSheet then
    Result := TModernTabSheet(GetComponent).PageControl
  else
    Result := TModernPageControl(GetComponent);
end;

function TModernPageControlEditor.GetVerbCount: Integer;
begin
  if PageControl = nil then Exit(0);
  Result := Ord(High(TPageEditorVerb)) + 1;
end;

function TModernPageControlEditor.GetVerb(Index: Integer): string;
begin
  Result := '';
  case TPageEditorVerb(Index) of
    pevAdd: Result := nbcesAddPage;
    pevInsert: Result := nbcesInsertPage;
    pevDelete: Result := nbcesDeletePage;
    pevMoveLeft: Result := nbcesMovePageLeft;
    pevMoveRight: Result := nbcesMovePageRight;
    pevShow: Result := nbcesShowPage;
  end;
end;

procedure TModernPageControlEditor.PrepareItem(Index: Integer; const AnItem: TMenuItem);
var
  Host: TModernPageControl;
  Page: TModernTabSheet;
  Item: TMenuItem;
  PageIndex: Integer;
begin
  inherited PrepareItem(Index, AnItem);
  Host := PageControl;
  PageIndex := Host.ActivePageIndex;
  case TPageEditorVerb(Index) of
    pevInsert, pevDelete: AnItem.Enabled := PageIndex >= 0;
    pevMoveLeft: AnItem.Enabled := PageIndex > 0;
    pevMoveRight: AnItem.Enabled := (PageIndex >= 0) and (PageIndex < Host.PageCount - 1);
    pevShow:
      begin
        AnItem.Enabled := Host.PageCount > 0;
        for PageIndex := 0 to Host.PageCount - 1 do
        begin
          Page := Host.Pages[PageIndex];
          Item := TMenuItem.Create(AnItem);
          Item.Caption := StringReplace(Page.Name + ' "' + Page.Caption + '"',
            '&', '&&', [rfReplaceAll]);
          Item.Enabled := Page.TabVisible;
          Item.OnClick := @ShowPage;
          AnItem.Add(Item);
        end;
      end;
  end;
end;

procedure TModernPageControlEditor.ShowPage(Sender: TObject);
var
  Host: TModernPageControl;
  Page: TModernTabSheet;
begin
  Host := PageControl;
  if Host = nil then Exit;
  Page := Host.Pages[TMenuItem(Sender).MenuIndex];
  if (Page = nil) or not Page.TabVisible then Exit;
  Host.ActivePage := Page;
  GetDesigner.SelectOnlyThisComponent(Page);
end;

procedure TModernPageControlEditor.ExecuteVerb(Index: Integer);
var
  Host: TModernPageControl;
  Page: TModernTabSheet;
  Hook: TPropertyEditorHook;
  PageToDelete: TPersistent;
  PageIndex: Integer;
begin
  Host := PageControl;
  if (Host = nil) or not GetHook(Hook) then Exit;
  PageIndex := Host.ActivePageIndex;
  case TPageEditorVerb(Index) of
    pevAdd, pevInsert:
      begin
        Page := Host.AddTabSheet;
        Page.Name := GetDesigner.CreateUniqueComponentName(Page.ClassName);
        Page.Caption := Page.Name;
        if (TPageEditorVerb(Index) = pevInsert) and (PageIndex >= 0) then
          Page.PageIndex := PageIndex;
        Host.ActivePage := Page;
        Hook.PersistentAdded(Page, True);
        Modified;
        GetDesigner.SelectOnlyThisComponent(Page);
      end;
    pevDelete:
      begin
        PageToDelete := Host.ActivePage;
        if PageToDelete <> nil then Hook.DeletePersistent(PageToDelete);
      end;
    pevMoveLeft, pevMoveRight:
      if PageIndex >= 0 then
      begin
        if TPageEditorVerb(Index) = pevMoveLeft then Dec(PageIndex)
        else Inc(PageIndex);
        if (PageIndex < 0) or (PageIndex >= Host.PageCount) then Exit;
        Host.ActivePage.PageIndex := PageIndex;
        Modified;
      end;
  end;
end;

procedure Register;
const
  HiddenColorButtonProperties: array[0..11] of ShortString = (
    'ShowImage', 'SelectedImageIndex', 'Primary', 'PressedImageIndex',
    'NumGlyphs', 'ImageWidth', 'Images', 'ImageIndex', 'HotImageIndex',
    'GroupIndex', 'DropDownMenu', 'DisabledImageIndex');
var
  PropName: ShortString;
begin
  for PropName in HiddenColorButtonProperties do
    RegisterPropertyEditor(GetPropInfo(TModernColorButton, PropName)^.PropType,
      TModernColorButton, PropName, THiddenPropertyEditor);
  RegisterPropertyEditor(TypeInfo(TCaption), TModernNumberBox, 'Text', THiddenPropertyEditor);
  RegisterPropertyEditor(TypeInfo(string), TModernDBLookupComboBox, 'KeyField', TLookupFieldProperty);
  RegisterPropertyEditor(TypeInfo(string), TModernDBLookupComboBox, 'ListField', TLookupFieldProperty);
  RegisterPropertyEditor(TypeInfo(TStrings), TModernComboBoxEx, 'Items', THiddenPropertyEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernComboExItem, 'ImageIndex',
    TModernComboExImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernComboExItem, 'SelectedImageIndex',
    TModernComboExImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernComboExItem, 'OverlayImageIndex',
    TModernComboExImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TStrings), TModernDBLookupComboBox, 'Items', THiddenPropertyEditor);
  RegisterPropertyEditor(TypeInfo(TComboBoxStyle), TModernDBLookupComboBox, 'Style', THiddenPropertyEditor);
  RegisterPropertyEditor(TypeInfo(Boolean), TModernDBLookupComboBox, 'Sorted', THiddenPropertyEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernButtonGroupItem, 'ImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernEdit, 'ImageIndex', TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernEditButton, 'ButtonImageIndex', TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernSearchBox, 'ButtonImageIndex', TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernSearchBox, 'ClearImageIndex', TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernChip, 'ImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernStatBox, 'ImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernToast, 'ImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernAlert, 'ImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernBitButton, 'ImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernBitButton, 'DisabledImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernBitButton, 'HotImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernBitButton, 'PressedImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernBitButton, 'SelectedImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernSplitButton, 'ImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernSplitButton, 'DisabledImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernSplitButton, 'HotImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernSplitButton, 'PressedImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernToggleButton, 'CheckedImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernToggleButton, 'GrayedImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernSplitButton, 'SelectedImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(Integer), TModernHyperlink, 'ImageIndex',
    TModernImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TImageIndex), TModernNavMenuPart, 'ImageIndex',
    TModernNavPartImageIndexEditor);
  RegisterPropertyEditor(TypeInfo(TModernNavAvatar), TModernNavPart, 'Avatar',
    TClassPropertyEditor);
  RegisterPropertyEditor(TypeInfo(TPicture), TModernNavActionButton, 'Avatar',
    THiddenPropertyEditor);
  RegisterComponents('ModernControls', [
    TModernThemeManager
  ]);
  RegisterComponents('ModernControls Buttons', [
    TModernButton, TModernBitButton, TModernCommandButton, TModernButtonPanel, TModernSplitButton, TModernButtonGroup, TModernColorButton, TModernToggleButton
  ]);
  RegisterComponents('ModernControls Labels', [
    TModernLabel, TModernHyperlink, TModernBadge, TModernChip
  ]);
  RegisterComponents('ModernControls Edits', [
    TModernEdit, TModernEditButton, TModernSearchBox, TModernMaskEdit, TModernNumberBox, TModernCalendar,
    TModernDateEdit, TModernTimeEdit, TModernMemo, TModernChipsEdit, TModernParchmentEdit,
    TModernSliderEdit, TModernFileNameEdit, TModernDirectoryEdit, TModernDateTimeEdit
  ]);
  RegisterComponents('ModernControls Data-aware', [
    TModernDBEdit, TModernDBEditButton, TModernDBNumberBox, TModernDBDateEdit,
    TModernDBTimeEdit, TModernDBMemo, TModernDBComboBox, TModernDBText,
    TModernDBCheckBox, TModernDBLookupComboBox,
    TModernDBDateTimeEdit, TModernDBListBox, TModernDBRating, TModernDBCalendar,
    TModernDBSwitch, TModernDBChipsEdit, TModernDBChipsPanel,
    TModernDBSliderEdit, TModernDBRadioGroup]);
  RegisterComponents('ModernControls Choices', [
    TModernCheckBox, TModernCheckGroup, TModernRadioButton, TModernRadioGroup, TModernSwitch, TModernRating
  ]);
  RegisterComponents('ModernControls Lists', [
    TModernComboBox, TModernComboBoxEx, TModernColorBox, TModernColorGrid, TModernListBox, TModernCheckList, TModernTreeView, TModernChipsPanel
  ]);
  RegisterComponents('ModernControls Gauges', [
    TModernProgressBar, TModernProgressRing, TModernSegmentedGauge,
    TModernCalendarHeatmap, TModernHeatmapBar
  ]);
  RegisterComponents('ModernControls Bars', [
    TModernSlider, TModernScrollBar, TModernBreadcrumb, TModernDivider, TModernTimeline,
    TModernStepper, TModernStatusBar, TModernParchmentToolbar
  ]);
  RegisterComponentEditor(TModernPageControl, TModernPageControlEditor);
  RegisterComponentEditor(TModernTabSheet, TModernPageControlEditor);
  RegisterComponents('ModernControls Containers', [
    TModernScrollBox, TModernTabs, TModernPageControl, TModernPanel, TModernCard, TModernStatBox, TModernAlert, TModernTDINotebook,
    TModernGroupBox, TModernExpandPanel, TModernSplitter
  ]);
  RegisterComponents('ModernControls Menus', [
    TModernNavDrawer, TModernPopupMenu, TModernMainMenu
  ]);
  RegisterComponents('ModernControls Misc', [
    TModernAvatar, TModernToast
  ]);
end;


end.

