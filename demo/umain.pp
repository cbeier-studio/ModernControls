unit uMain;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Menus, DB, DBCtrls, MemDS, ModernDBEdit, ModernNavDrawer, ModernThemeManager, ModernPanel, ModernButton,
  ModernBitButton, ModernButtonPanel, ModernSplitButton, ModernButtonGroup, ModernEdit,
  ModernEditButton, ModernMaskEdit, ModernSearchBox, ModernNumberBox,
  ModernDBEditButton, ModernDBNumberBox, ModernDBDateEdit, ModernDBTimeEdit,
  ModernDBMemo, ModernDBComboBox, ModernDBText, ModernDBCheckBox, ModernDBLookupComboBox,
  ModernChips, ModernMemo, ModernProgressBar, ModernProgressRing,
  ModernSegmentedGauge, ModernCalendarHeatmap, ModernHeatmapBar, ModernAlert,
  ModernStepper, ModernCheckBox, ModernRadioButton, ModernSwitch, ModernRating,
  ModernHyperlink, ModernComboBox, ModernColorBox, ModernColorGrid,
  ModernColorButton, ModernSliderEdit, ModernToggleButton, ModernFileNameEdit,
  ModernDirectoryEdit, ModernGroupBox, ModernDateTimeEdit, ModernExpandPanel, ModernSplitter,
  ModernListBox, ModernCheckList, ModernTreeView, ModernCalendar, ModernTimeEdit,
  ModernDateEdit, ModernSlider, ModernCard, ModernStatBox, ModernBreadcrumb,
  ModernTabs, ModernBadge, ModernAvatar, ModernDivider, ModernTimeline,
  ModernPopupMenu, ModernScrollBox, ModernLabel, ModernStatusBar,
  ModernTDINotebook, ModernParchmentEdit, ModernParchmentToolbar, ModernComboBoxEx, uTDIDemoPage;

type

  { TfrmMain }

  TfrmMain = class(TForm)
    AppointmentEdit: TModernDateTimeEdit;
    btnCheckListAll: TModernButton;
    btnCheckListNone: TModernButton;
    btnTreeCollapseAll: TModernButton;
    btnTreeExpandAll: TModernButton;
    cbTreeSignType: TModernComboBox;
    ckTreeCheckBoxes: TModernCheckBox;
    ckTreeLines: TModernCheckBox;
    ckTreeMultiSelect: TModernCheckBox;
    ckTreeSeparators: TModernCheckBox;
    lblSplitter: TModernLabel;
    lblSplitterLeft: TModernLabel;
    lblSplitterRight: TModernLabel;
    lblTreeView: TModernLabel;
    lblTreeViewStatus: TModernLabel;
    ModernSplitter1: TModernSplitter;
    mpSplitter: TModernPanel;
    mpSplitterExample: TModernPanel;
    mpSplitterLeft: TModernPanel;
    mpSplitterRight: TModernPanel;
    mpTreeView: TModernPanel;
    mtvRegular: TModernTreeView;
    btnNextStepHorizontal: TModernButton;
    btnNextStepVertical: TModernButton;
    btnRestoreAlerts: TModernButton;
    btnTDIClose: TModernButton;
    btnTDINext: TModernButton;
    btnTDIOpen: TModernButton;
    cbTheme: TModernComboBox;
    ChooseFolderEdit: TModernDirectoryEdit;
    ckBitButtonDefault: TModernCheckBox;
    ckBitButtonEnabled: TModernCheckBox;
    ckButtonEnabled: TModernCheckBox;
    ckButtonFlat: TModernCheckBox;
    ckContainersBorder: TModernCheckBox;
    ckContainersRounded: TModernCheckBox;
    ckContainersDecoration: TModernCheckBox;
    ckContainersShadow: TModernCheckBox;
    ckSliderButtons: TModernCheckBox;
    ckToggleButtonEnabled: TModernCheckBox;
    ckToggleButtonRounded: TModernCheckBox;
    ckCalHeatmapLeapYear: TModernCheckBox;
    ckCalendarDisableWeekends: TModernCheckBox;
    ckCalendarMaxRange: TModernCheckBox;
    ckCalendarRangeMode: TModernCheckBox;
    ckCalHeatmapReverseDays: TModernCheckBox;
    ckCalHeatmapReverseWeeks: TModernCheckBox;
    ckCalHeatmapVertical: TModernCheckBox;
    ckButtonGroupEnabled: TModernCheckBox;
    ckButtonGroupRounded: TModernCheckBox;
    ckButtonRounded: TModernCheckBox;
    ckButtonShowImage: TModernCheckBox;
    ckCheckBoxEnabled: TModernCheckBox;
    ckCheckListAllowGrayed: TModernCheckBox;
    ckCheckListCheckOnClick: TModernCheckBox;
    ckColorGridShowCaption: TModernCheckBox;
    ckDarkMode: TModernCheckBox;
    ckEditorsEnabled: TModernCheckBox;
    ckEditShowLabel: TModernCheckBox;
    ckEditorsRounded: TModernCheckBox;
    ckEditShowMessage: TModernCheckBox;
    ckGaugeHints: TModernCheckBox;
    ckGaugeLegend: TModernCheckBox;
    ckGaugeRemaining: TModernCheckBox;
    ckHeatmapBarReverse: TModernCheckBox;
    ckHeatmapBarStretch: TModernCheckBox;
    ckHeatmapBarVertical: TModernCheckBox;
    ckHyperlinkEnabled: TModernCheckBox;
    ckNavCollapsed: TModernCheckBox;
    ckNavScroll: TModernCheckBox;
    ckNavigationEnabled: TModernCheckBox;
    ckRadioButtonEnabled: TModernCheckBox;
    ckRatingAllowHalf: TModernCheckBox;
    ckRatingReadOnly: TModernCheckBox;
    ckSelectorsEnabled: TModernCheckBox;
    ckSelectorsRounded: TModernCheckBox;
    ckSplitButtonEnabled: TModernCheckBox;
    ckSwitchEnabled: TModernCheckBox;
    ColorGridMultiple: TModernColorGrid;
    ColorGridSingle: TModernColorGrid;
    CustomColorButton: TModernColorButton;
    CustomColorButton1: TModernColorButton;
    DBEditNavigator: TDBNavigator;
    flowSoft: TFlowPanel;
    flowOutline: TFlowPanel;
    flowGlyphs: TFlowPanel;
    flowSolid: TFlowPanel;
    flowGhost: TFlowPanel;
    ImageList: TImageList;
    lblAlert: TModernLabel;
    lblAlertStatus: TModernLabel;
    lblAvatar: TModernLabel;
    lblBadge: TModernLabel;
    lblBreadCrumb: TModernLabel;
    lblButton: TModernLabel;
    lblButtonGroup: TModernLabel;
    lblChip1: TModernLabel;
    lblChip10: TModernLabel;
    lblChip11: TModernLabel;
    lblChip12: TModernLabel;
    lblChip13: TModernLabel;
    lblChip14: TModernLabel;
    lblChip15: TModernLabel;
    lblChip16: TModernLabel;
    lblComboBoxEx: TModernLabel;
    lblOnError: TModernLabel;
    lblOnInfo: TModernLabel;
    lblOnSuccess: TModernLabel;
    lblChip2: TModernLabel;
    lblOnWarning: TModernLabel;
    lblOnPrimary: TModernLabel;
    lblOnSecondary: TModernLabel;
    lblOnTertiary: TModernLabel;
    lblChip24: TModernLabel;
    lblChip25: TModernLabel;
    lblChip26: TModernLabel;
    lblOnFocus: TModernLabel;
    lblOnSelection: TModernLabel;
    lblChip3: TModernLabel;
    lblChip4: TModernLabel;
    lblChip5: TModernLabel;
    lblChip6: TModernLabel;
    lblChip7: TModernLabel;
    lblChip8: TModernLabel;
    lblChip9: TModernLabel;
    lblLabel: TModernLabel;
    lblColorButton: TModernLabel;
    lblDateTimeEdit: TModernLabel;
    lblFileNameEdit: TModernLabel;
    lblDirectoryEdit: TModernLabel;
    lblGroupBox: TModernLabel;
    lblExpandPanel: TModernLabel;
    lblToggleButton: TModernLabel;
    lblCalendar: TModernLabel;
    lblCalendarStatus: TModernLabel;
    lblCalendarHeatmap: TModernLabel;
    lblCalendarHeatmapStatus: TModernLabel;
    lblCard: TModernLabel;
    lblCheckBox: TModernLabel;
    lblCheckList: TModernLabel;
    lblCheckListStatus: TModernLabel;
    lblChip: TModernLabel;
    lblChipsEdit: TModernLabel;
    lblSliderEdit: TModernLabel;
    lblChipsPanel: TModernLabel;
    lblColorBox: TModernLabel;
    lblColorGrid: TModernLabel;
    lblComboBox: TModernLabel;
    lblDateEdit: TModernLabel;
    lblDivider: TModernLabel;
    lblEdit: TModernLabel;
    lblEditButton: TModernLabel;
    lblHeatmapBar: TModernLabel;
    lblHeatmapBarStatus: TModernLabel;
    lblHyperlink: TModernLabel;
    lblListBox: TModernLabel;
    lblMaskEdit: TModernLabel;
    lblMemo: TModernLabel;
    lblParchmentEdit: TModernLabel;
    lblNavDrawer: TModernLabel;
    lblNumberBox: TModernLabel;
    lblPanel: TModernLabel;
    lblProgressBar: TModernLabel;
    lblProgressRing: TModernLabel;
    lblRadioButton: TModernLabel;
    lblRating: TModernLabel;
    lblRatingStatus: TModernLabel;
    lblSearchBox: TModernLabel;
    lblSegmentedGauge: TModernLabel;
    lblSegmentedGaugeStatus: TModernLabel;
    lblSlider: TModernLabel;
    lblSplitButton: TModernLabel;
    lblStatBox: TModernLabel;
    lblStatusBar: TModernLabel;
    lblStepper: TModernLabel;
    lblSwitch: TModernLabel;
    lblTabs: TModernLabel;
    lblTDIStatus: TModernLabel;
    lblTimeEdit: TModernLabel;
    lblTimeline: TModernLabel;
    LevelEdit: TModernSliderEdit;
    maCustomImage: TModernAlert;
    maError: TModernAlert;
    maInfo: TModernAlert;
    maNeutral: TModernAlert;
    maSuccess: TModernAlert;
    maWarning: TModernAlert;
    mbBadgeCorner: TModernButton;
    mbBadgeLeft: TModernButton;
    lblBitButton: TModernLabel;
    lblBitButtonStatus: TModernLabel;
    mbbApply: TModernBitButton;
    mbbCancel: TModernBitButton;
    mbbModalDialog: TModernBitButton;
    mbbSave: TModernBitButton;
    mbgAlign1: TModernButtonGroup;
    mbgBagdeVariant: TModernButtonGroup;
    mbgMemoScrollBars: TModernButtonGroup;
    mbgContainersDecoration: TModernButtonGroup;
    mcboxRegular1: TModernComboBox;
    ModernBadge57: TModernBadge;
    ModernBadge58: TModernBadge;
    ModernBadge59: TModernBadge;
    ModernBadge60: TModernBadge;
    ModernBadge61: TModernBadge;
    ModernBadge62: TModernBadge;
    ModernBadge63: TModernBadge;
    ModernBadge64: TModernBadge;
    ModernBadge65: TModernBadge;
    ModernBadge66: TModernBadge;
    ModernBadge67: TModernBadge;
    ModernBadge68: TModernBadge;
    ModernBadge69: TModernBadge;
    ModernBadge70: TModernBadge;
    ModernBadge71: TModernBadge;
    ModernBadge72: TModernBadge;
    ModernBadge73: TModernBadge;
    ModernBadge74: TModernBadge;
    ModernBadge75: TModernBadge;
    ModernBadge76: TModernBadge;
    mbgBagdeSize: TModernButtonGroup;
    ModernCheckBox1: TModernCheckBox;
    ModernCheckBox2: TModernCheckBox;
    ModernCheckBox3: TModernCheckBox;
    mcbexRegular: TModernComboBoxEx;
    ModernColorGrid1: TModernColorGrid;
    ModernDivider46: TModernDivider;
    ModernDivider47: TModernDivider;
    ModernDivider48: TModernDivider;
    ModernDivider49: TModernDivider;
    ModernDivider50: TModernDivider;
    ModernDivider51: TModernDivider;
    ModernDivider52: TModernDivider;
    ModernDivider53: TModernDivider;
    ModernDivider54: TModernDivider;
    ModernParchmentEdit1: TModernParchmentEdit;
    ModernParchmentToolbar1: TModernParchmentToolbar;
    mpBitButton: TModernPanel;
    mbCaption: TModernButton;
    mbCaptionBadge: TModernButton;
    mbCenter: TModernButton;
    mbDeleteStyled: TModernButton;
    mbDropDown: TModernButton;
    mbDropDownNoArrow: TModernButton;
    mbEditPrimary: TModernButton;
    mbgAlign: TModernButtonGroup;
    mbIcon: TModernButton;
    mbIconCaption: TModernButton;
    mbIconCaptionBadge: TModernButton;
    mbLeft: TModernButton;
    mbNewPrimary: TModernButton;
    mbreadContracted: TModernBreadcrumb;
    mbreadExpanded: TModernBreadcrumb;
    mbRight: TModernButton;
    mcalRange: TModernCalendar;
    mcalRegular: TModernCalendar;
    mchActivity: TModernCalendarHeatmap;
    mcboxRegular: TModernComboBox;
    mcbRegular: TModernCheckBox;
    mcbTriState: TModernCheckBox;
    mclRegular: TModernCheckList;
    mceRegular: TModernChipsEdit;
    mcolorRegular: TModernColorBox;
    mcpHorizontal: TModernChipsPanel;
    mcpVertical: TModernChipsPanel;
    mdButtonDropDown: TModernDivider;
    mdeRegular: TModernDateEdit;
    mebRegular: TModernEditButton;
    mebRegular1: TModernEditButton;
    MenuExportOptions: TMenuItem;
    MenuExportHeaders: TMenuItem;
    MenuExportComma: TMenuItem;
    MenuExportSemicolon: TMenuItem;
    MenuItem1: TMenuItem;
    MenuItem2: TMenuItem;
    MenuItem3: TMenuItem;
    MenuItem4: TMenuItem;
    MenuItem5: TMenuItem;
    MenuItem6: TMenuItem;
    MenuItem7: TMenuItem;
    MenuItem8: TMenuItem;
    meRegular: TModernEdit;
    mhbLocalities: TModernHeatmapBar;
    mhbMonths: TModernHeatmapBar;
    mhXolmisApp: TModernHyperlink;
    mhXolmisDesktopDocs: TModernHyperlink;
    mlbRegular: TModernListBox;
    mlbMultipleColumns: TModernListBox;
    DBEditSource: TDataSource;
    DBRegionsSource: TDataSource;
    mpComboBoxEx: TModernPanel;
    mpLabel: TModernPanel;
    mpColorButton: TModernPanel;
    mpDateTimeEdit: TModernPanel;
    mpFileNameEdit: TModernPanel;
    mpDirectoryEdit: TModernPanel;
    mpGroupBox: TModernPanel;
    mpExpandPanel: TModernPanel;
    mpToggleButton: TModernPanel;
    mpSliderEdit: TModernPanel;
    mpDataEditors: TModernPanel;
    lblDataEditors: TModernLabel;
    DBCodeButton: TModernDBEditButton;
    DBQuantity: TModernDBNumberBox;
    DBObservedOn: TModernDBDateEdit;
    DBObservedAt: TModernDBTimeEdit;
    DBStatus: TModernDBComboBox;
    DBRegion: TModernDBLookupComboBox;
    DBPublished: TModernDBCheckBox;
    DBCodeLabel: TModernDBText;
    DBNotes: TModernDBMemo;
    mmeCPF: TModernMaskEdit;
    mmeRegular: TModernMaskEdit;
    mmRegular: TModernMemo;
    mnavRegular: TModernNavDrawer;
    mnavRegular1: TModernNavDrawer;
    mnbRegular: TModernNumberBox;
    mnbRegular1: TModernNumberBox;
    mnbRegular2: TModernNumberBox;
    mnbRegular3: TModernNumberBox;
    ModernAvatar1: TModernAvatar;
    ModernAvatar2: TModernAvatar;
    ModernAvatar3: TModernAvatar;
    ModernAvatar4: TModernAvatar;
    ModernAvatar5: TModernAvatar;
    ModernAvatar6: TModernAvatar;
    ModernBadge1: TModernBadge;
    ModernBadge10: TModernBadge;
    ModernBadge11: TModernBadge;
    ModernBadge12: TModernBadge;
    ModernBadge13: TModernBadge;
    ModernBadge14: TModernBadge;
    ModernBadge15: TModernBadge;
    ModernBadge16: TModernBadge;
    ModernBadge17: TModernBadge;
    ModernBadge18: TModernBadge;
    ModernBadge19: TModernBadge;
    ModernBadge2: TModernBadge;
    ModernBadge20: TModernBadge;
    ModernBadge21: TModernBadge;
    ModernBadge22: TModernBadge;
    ModernBadge23: TModernBadge;
    ModernBadge24: TModernBadge;
    ModernBadge25: TModernBadge;
    ModernBadge26: TModernBadge;
    ModernBadge27: TModernBadge;
    ModernBadge28: TModernBadge;
    ModernBadge29: TModernBadge;
    ModernBadge3: TModernBadge;
    ModernBadge30: TModernBadge;
    ModernBadge31: TModernBadge;
    ModernBadge32: TModernBadge;
    ModernBadge33: TModernBadge;
    ModernBadge34: TModernBadge;
    ModernBadge35: TModernBadge;
    ModernBadge36: TModernBadge;
    ModernBadge37: TModernBadge;
    ModernBadge38: TModernBadge;
    ModernBadge39: TModernBadge;
    ModernBadge4: TModernBadge;
    ModernBadge40: TModernBadge;
    ModernBadge41: TModernBadge;
    ModernBadge42: TModernBadge;
    ModernBadge43: TModernBadge;
    ModernBadge44: TModernBadge;
    ModernBadge45: TModernBadge;
    ModernBadge46: TModernBadge;
    ModernBadge47: TModernBadge;
    ModernBadge48: TModernBadge;
    ModernBadge49: TModernBadge;
    ModernBadge5: TModernBadge;
    ModernBadge50: TModernBadge;
    ModernBadge51: TModernBadge;
    ModernBadge52: TModernBadge;
    ModernBadge53: TModernBadge;
    ModernBadge54: TModernBadge;
    ModernBadge55: TModernBadge;
    ModernBadge56: TModernBadge;
    ModernBadge6: TModernBadge;
    ModernBadge7: TModernBadge;
    ModernBadge8: TModernBadge;
    ModernBadge9: TModernBadge;
    ModernCard1: TModernCard;
    ModernCard2: TModernCard;
    ModernChip1: TModernChip;
    ModernChip2: TModernChip;
    ModernChip3: TModernChip;
    ModernChip4: TModernChip;
    ModernChip5: TModernChip;
    ModernChip6: TModernChip;
    ModernDivider1: TModernDivider;
    ModernDivider10: TModernDivider;
    ModernDivider11: TModernDivider;
    ModernDivider12: TModernDivider;
    ModernDivider13: TModernDivider;
    ModernDivider14: TModernDivider;
    ModernDivider15: TModernDivider;
    ModernDivider16: TModernDivider;
    ModernDivider17: TModernDivider;
    ModernDivider18: TModernDivider;
    ModernDivider19: TModernDivider;
    ModernDivider2: TModernDivider;
    ModernDivider20: TModernDivider;
    ModernDivider21: TModernDivider;
    ModernDivider22: TModernDivider;
    ModernDivider23: TModernDivider;
    ModernDivider24: TModernDivider;
    ModernDivider25: TModernDivider;
    ModernDivider26: TModernDivider;
    ModernDivider27: TModernDivider;
    ModernDivider28: TModernDivider;
    ModernDivider29: TModernDivider;
    ModernDivider3: TModernDivider;
    ModernDivider30: TModernDivider;
    ModernDivider31: TModernDivider;
    ModernDivider32: TModernDivider;
    ModernDivider33: TModernDivider;
    ModernDivider34: TModernDivider;
    ModernDivider35: TModernDivider;
    ModernDivider36: TModernDivider;
    ModernDivider37: TModernDivider;
    ModernDivider38: TModernDivider;
    ModernDivider39: TModernDivider;
    ModernDivider4: TModernDivider;
    ModernDivider40: TModernDivider;
    ModernDivider41: TModernDivider;
    ModernDivider42: TModernDivider;
    ModernDivider43: TModernDivider;
    ModernDivider44: TModernDivider;
    ModernDivider45: TModernDivider;
    ModernDivider5: TModernDivider;
    ModernDivider6: TModernDivider;
    ModernDivider7: TModernDivider;
    ModernDivider8: TModernDivider;
    ModernDivider9: TModernDivider;
    ModernPanel1: TModernPanel;
    ModernStatBox1: TModernStatBox;
    ModernStatusBar1: TModernStatusBar;
    ModernTimeline1: TModernTimeline;
    mpAlert: TModernPanel;
    mpCalendarHeatmap: TModernPanel;
    mpHeatmapBar: TModernPanel;
    mpAvatar: TModernPanel;
    mpBadge: TModernPanel;
    mpbIndeterminate: TModernProgressBar;
    mpBreadcrumb: TModernPanel;
    mpbRegular: TModernProgressBar;
    mpbRegular1: TModernProgressBar;
    mpbRegular2: TModernProgressBar;
    mpbRegular3: TModernProgressBar;
    mpbVertical: TModernProgressBar;
    mpButton: TModernPanel;
    mpButtonGroup: TModernPanel;
    mpCalendar: TModernPanel;
    mpCard: TModernPanel;
    mpCheckBox: TModernPanel;
    mpCheckList: TModernPanel;
    mpChip: TModernPanel;
    mpChipsEdit: TModernPanel;
    mpChipsPanel: TModernPanel;
    mpColorBox: TModernPanel;
    mpColorGrid: TModernPanel;
    mpComboBox: TModernPanel;
    mpDateEdit: TModernPanel;
    mpDivider: TModernPanel;
    mpEdit: TModernPanel;
    mpEditButton: TModernPanel;
    mpHyperlink: TModernPanel;
    mpLIstBox: TModernPanel;
    mpMaskEdit: TModernPanel;
    mpMemo: TModernPanel;
    mpParchmentEdit: TModernPanel;
    mpNavDrawer: TModernPanel;
    mpNumberBox: TModernPanel;
    mpPanel: TModernPanel;
    mpProgressBar: TModernPanel;
    mpProgressRing: TModernPanel;
    mpRadioButton: TModernPanel;
    mpRating: TModernPanel;
    mprIndeterminate: TModernProgressRing;
    mprRegular: TModernProgressRing;
    mprRegular1: TModernProgressRing;
    mpSearchBox: TModernPanel;
    mpSegmentedGauge: TModernPanel;
    mpSLider: TModernPanel;
    mpSplitButton: TModernPanel;
    mpStatBox: TModernPanel;
    mpStatusBar: TModernPanel;
    mpStepper: TModernPanel;
    mpSwitch: TModernPanel;
    mpTabs: TModernPanel;
    mpTimeEdit: TModernPanel;
    mpTimeline: TModernPanel;
    mrbDark: TModernRadioButton;
    mratCircles: TModernRating;
    mratHearts: TModernRating;
    mratStars: TModernRating;
    mrbLight: TModernRadioButton;
    mrbNeutral: TModernRadioButton;
    msbDeleteStyled: TModernSplitButton;
    msbImportPrimary: TModernSplitButton;
    msbRegular: TModernSearchBox;
    msgStorage: TModernSegmentedGauge;
    msRange: TModernSlider;
    msRegular: TModernSlider;
    msVertical: TModernSlider;
    mstepHorizontal: TModernStepper;
    mstepVertical: TModernStepper;
    mswSwitch: TModernSwitch;
    mtBorder: TModernTabs;
    mtBox: TModernTabs;
    mtBox1: TModernTabs;
    mteRegular: TModernTimeEdit;
    mtLift: TModernTabs;
    mtLift1: TModernTabs;
    NewChoices: TModernGroupBox;
    NewEditors: TModernExpandPanel;
    OpenFileEdit: TModernFileNameEdit;
    PaletteButton: TModernColorButton;
    PaletteButton1: TModernColorButton;
    pEditorsToolbar: TModernPanel;
    pGlobalToolbar: TModernPanel;
    pmDelete: TModernPopupMenu;
    pmImport: TModernPopupMenu;
    pmExport: TModernPopupMenu;
    pNavigationToolbar: TModernPanel;
    pSelectorsToolbar: TModernPanel;
    msbExport: TModernSplitButton;
    pContainersToolbar: TModernPanel;
    RangeEdit: TModernSliderEdit;
    scrollButtons: TModernScrollBox;
    scrollContainers: TModernScrollBox;
    scrollEditors: TModernScrollBox;
    pgOthers: TPage;
    pgTDI: TPage;
    TDINotebook: TModernTDINotebook;
    pgContainers: TPage;
    pgNavigation: TPage;
    pgSelectors: TPage;
    pgFeedback: TPage;
    NavDrawer: TModernNavDrawer;
    pgEditors: TPage;
    Pages: TNotebook;
    pgButtons: TPage;
    scrollFeedback: TModernScrollBox;
    scrollNavigation: TModernScrollBox;
    scrollOthers: TModernScrollBox;
    scrollSelectors: TModernScrollBox;
    sliderProgressBar: TModernSlider;
    sliderProgressRing: TModernSlider;
    TDIToolbar: TModernPanel;
    ThemeManager: TModernThemeManager;
    lblTheme: TModernLabel;
    TwoStateButton: TModernToggleButton;
    TwoStateButton1: TModernToggleButton;
    ThreeStateButton: TModernToggleButton;
    ThreeStateButton1: TModernToggleButton;
    procedure btnCheckListAllClick(Sender: TObject);
    procedure btnCheckListNoneClick(Sender: TObject);
    procedure btnNextStepHorizontalClick(Sender: TObject);
    procedure btnNextStepVerticalClick(Sender: TObject);
    procedure btnRestoreAlertsClick(Sender: TObject);
    procedure ckContainersBorderChange(Sender: TObject);
    procedure ckContainersRoundedChange(Sender: TObject);
    procedure ckEditShowLabelChange(Sender: TObject);
    procedure ckEditShowMessageChange(Sender: TObject);
    procedure ckContainersDecorationChange(Sender: TObject);
    procedure ckContainersShadowChange(Sender: TObject);
    procedure ckSliderButtonsChange(Sender: TObject);
    procedure ckToggleButtonEnabledChange(Sender: TObject);
    procedure ckToggleButtonRoundedChange(Sender: TObject);
    procedure maAlertClose(Sender: TObject);
    procedure ckBitButtonDefaultChange(Sender: TObject);
    procedure ckBitButtonEnabledChange(Sender: TObject);
    procedure mbbDemoClick(Sender: TObject);
    procedure mbbModalDialogClick(Sender: TObject);
    procedure ckButtonEnabledChange(Sender: TObject);
    procedure ckButtonFlatChange(Sender: TObject);
    procedure ckButtonGroupEnabledChange(Sender: TObject);
    procedure ckButtonGroupRoundedChange(Sender: TObject);
    procedure ckButtonRoundedChange(Sender: TObject);
    procedure ckButtonShowImageChange(Sender: TObject);
    procedure ckCheckBoxEnabledChange(Sender: TObject);
    procedure ckCheckListAllowGrayedChange(Sender: TObject);
    procedure ckCheckListCheckOnClickChange(Sender: TObject);
    procedure ckColorGridShowCaptionChange(Sender: TObject);
    procedure cbThemeSelect(Sender: TObject);
    procedure ckDarkModeChange(Sender: TObject);
    procedure mbgBagdeSizeChange(Sender: TObject);
    procedure mbgBagdeVariantChange(Sender: TObject);
    procedure mbgContainersDecorationChange(Sender: TObject);
    procedure mbgMemoScrollBarsChange(Sender: TObject);
    procedure ThemeManagerChange(Sender: TObject);
    procedure ckEditorsEnabledChange(Sender: TObject);
    procedure ckEditorsRoundedChange(Sender: TObject);
    procedure ckGaugeHintsChange(Sender: TObject);
    procedure ckGaugeLegendChange(Sender: TObject);
    procedure ckGaugeRemainingChange(Sender: TObject);
    procedure ckCalHeatmapVerticalChange(Sender: TObject);
    procedure ckCalHeatmapReverseWeeksChange(Sender: TObject);
    procedure ckCalHeatmapReverseDaysChange(Sender: TObject);
    procedure ckCalHeatmapLeapYearChange(Sender: TObject);
    procedure ckCalendarRangeModeChange(Sender: TObject);
    procedure ckCalendarDisableWeekendsChange(Sender: TObject);
    procedure ckCalendarMaxRangeChange(Sender: TObject);
    procedure mcalRangeChange(Sender: TObject);
    procedure mchActivityDayClick(Sender: TObject; ADate: TDateTime; AValue: Double);
    procedure ckHeatmapBarVerticalChange(Sender: TObject);
    procedure ckHeatmapBarReverseChange(Sender: TObject);
    procedure ckHeatmapBarStretchChange(Sender: TObject);
    procedure mhbBlockClick(Sender: TObject; Index: Integer; Item: TModernHeatmapBarItem);
    procedure ckHyperlinkEnabledChange(Sender: TObject);
    procedure ckNavCollapsedChange(Sender: TObject);
    procedure ckNavigationEnabledChange(Sender: TObject);
    procedure ckNavScrollChange(Sender: TObject);
    procedure ckRadioButtonEnabledChange(Sender: TObject);
    procedure ckRatingAllowHalfChange(Sender: TObject);
    procedure ckRatingReadOnlyChange(Sender: TObject);
    procedure ckSelectorsEnabledChange(Sender: TObject);
    procedure RatingDemoChange(Sender: TObject);
    procedure ckSelectorsRoundedChange(Sender: TObject);
    procedure ckSplitButtonEnabledChange(Sender: TObject);
    procedure ckSwitchEnabledChange(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure DBCodeButtonClick(Sender: TObject);
    procedure TDIOpenClick(Sender: TObject);
    procedure TDINextClick(Sender: TObject);
    procedure TDICloseClick(Sender: TObject);
    procedure TDIStateChanged(Sender: TObject);
    procedure NavDrawerNavigate(Sender: TObject; Index: Integer);
    procedure sliderProgressBarChange(Sender: TObject);
    procedure sliderProgressRingChange(Sender: TObject);
    procedure msgStorageSegmentClick(Sender: TObject; Segment: TModernGaugeSegment);
    procedure mclRegularClickCheck(Sender: TObject);
    procedure btnTreeExpandAllClick(Sender: TObject);
    procedure btnTreeCollapseAllClick(Sender: TObject);
    procedure cbTreeSignTypeChange(Sender: TObject);
    procedure ckTreeOptionsChange(Sender: TObject);
    procedure mtvRegularFormatNodeText(Sender: TModernTreeView; Node: TModernTreeNode;
      State: TModernTreeDrawStates; var DisplayText: string);
    procedure mtvRegularChange(Sender: TObject; Node: TModernTreeNode);
    procedure mtvRegularSelectionChanged(Sender: TObject);
    procedure mtvRegularNodeCheck(Sender: TObject; Node: TModernTreeNode);
    procedure PanelChipClick(Sender: TObject; Index: Integer; Chip: TModernChip);
    procedure EditorChipChanged(Sender: TObject; Index: Integer; Chip: TModernChip);
    procedure AvatarClick(Sender: TObject);
    procedure DividerClick(Sender: TObject);
    procedure ListBoxShowHint(Sender: TObject; HintInfo: PHintInfo);
  private
    FTDIDocumentNumber: Integer;
    FCheckListInitialized: Boolean;
    FTreeViewInitialized: Boolean;
    FCalendarDemoInitialized: Boolean;
    FHeatmapInitialized: Boolean;
    FThemeListInitialized: Boolean;
    FUpdatingThemeControls: Boolean;
    procedure InitializeDBEditDemo;
    procedure UpdateCheckListStatus;
    procedure InitializeTreeViewDemo;
    procedure UpdateTreeViewStatus;
    procedure UpdateCalendarDemoStatus;
    procedure PopulateCalendarHeatmapDemo;
    procedure SyncThemeControls;

  public

  end;

var
  frmMain: TfrmMain;

implementation

{$R *.lfm}

{ TfrmMain }

procedure TfrmMain.btnNextStepHorizontalClick(Sender: TObject);
begin
  if mstepHorizontal.CurrentStep = mstepHorizontal.Items.Count - 1 then
    mstepHorizontal.CurrentStep := 0
  else
    mstepHorizontal.CurrentStep := mstepHorizontal.CurrentStep + 1;
end;

procedure TfrmMain.btnNextStepVerticalClick(Sender: TObject);
begin
  if mstepVertical.CurrentStep = mstepVertical.Items.Count - 1 then
    mstepVertical.CurrentStep := 0
  else
    mstepVertical.CurrentStep := mstepVertical.CurrentStep + 1;
end;

procedure TfrmMain.maAlertClose(Sender: TObject);
begin
  if Sender is TModernAlert then
    lblAlertStatus.Caption := Format('Closed "%s".', [TModernAlert(Sender).Title]);
  btnRestoreAlerts.Enabled := True;
end;

procedure TfrmMain.btnRestoreAlertsClick(Sender: TObject);
begin
  maInfo.Visible := True;
  maWarning.Visible := True;
  maCustomImage.Visible := True;
  lblAlertStatus.Caption := 'Click the close button on an alert to dismiss it.';
  btnRestoreAlerts.Enabled := False;
end;

procedure TfrmMain.ckBitButtonDefaultChange(Sender: TObject);
begin
  mbbSave.Default := ckBitButtonDefault.Checked;
end;

procedure TfrmMain.ckBitButtonEnabledChange(Sender: TObject);
begin
  mbbSave.Enabled := ckBitButtonEnabled.Checked;
  mbbApply.Enabled := ckBitButtonEnabled.Checked;
  mbbCancel.Enabled := ckBitButtonEnabled.Checked;
  mbbModalDialog.Enabled := ckBitButtonEnabled.Checked;
end;

procedure TfrmMain.mbbDemoClick(Sender: TObject);
var
  Btn: TModernBitButton;
begin
  if not (Sender is TModernBitButton) then
    Exit;
  Btn := TModernBitButton(Sender);
  lblBitButtonStatus.Caption := Format(
    'Activated "%s" (TabOrder=%d, Default=%s, ModalResult=%d).',
    [StringReplace(Btn.Caption, '&', '', [rfReplaceAll]),
     Btn.TabOrder, BoolToStr(Btn.Default, True), Ord(Btn.ModalResult)]);
  ModalResult := mrNone;
end;

procedure TfrmMain.mbbModalDialogClick(Sender: TObject);
var
  Dlg: TForm;
  Info: TModernLabel;
  ButtonPanel: TModernButtonPanel;
  Res: TModalResult;
  ResText: string;
begin
  Dlg := TForm.CreateNew(Self);
  try
    Dlg.Caption := 'TModernButtonPanel modal test';
    Dlg.Position := poOwnerFormCenter;
    Dlg.BorderStyle := bsDialog;
    Dlg.ClientWidth := 340;
    Dlg.ClientHeight := 120;
    if ThemeManager.CurrentTheme <> nil then
      Dlg.Color := ThemeManager.CurrentTheme.SurfaceColor;

    Info := TModernLabel.Create(Dlg);
    Info.Parent := Dlg;
    Info.SetBounds(16, 16, 308, 40);
    Info.WordWrap := True;
    Info.ThemeManager := ThemeManager;
    Info.Caption := 'Press Enter to trigger OK (Default), Esc to trigger Cancel, or Tab to switch focus.';

    ButtonPanel := TModernButtonPanel.Create(Dlg);
    ButtonPanel.Parent := Dlg;
    ButtonPanel.ThemeManager := ThemeManager;
    ButtonPanel.ButtonOrder := mbpoCloseOKCancel;
    ButtonPanel.ButtonWidth := 96;
    ButtonPanel.OKButton.Tone := mbtPrimary;
    ButtonPanel.OKButton.Primary := True;

    Res := Dlg.ShowModal;
    case Res of
      mrOK: ResText := 'mrOK';
      mrCancel: ResText := 'mrCancel';
      mrNone: ResText := 'mrNone';
    else
      ResText := IntToStr(Ord(Res));
    end;
    lblBitButtonStatus.Caption := 'Modal dialog returned ModalResult = ' + ResText + '.';
  finally
    Dlg.Free;
  end;
end;

procedure TfrmMain.mbgBagdeSizeChange(Sender: TObject);
var
  aSize: TModernBadgeSize;
  i: Integer;
begin
  case mbgBagdeSize.ItemIndex of
    0: aSize := mbsExtraSmall;
    1: aSize := mbsSmall;
    2: aSize := mbsMedium;
    3: aSize := mbsLarge;
    4: aSize := mbsExtraLarge;
  end;

  for i := 0 to flowGlyphs.ControlCount - 1 do
  begin
    if flowGlyphs.Controls[i] is TModernBadge then
    begin
      TModernBadge(flowGlyphs.Controls[i]).BadgeSize := aSize;
    end;
  end;
end;

procedure TfrmMain.mbgBagdeVariantChange(Sender: TObject);
var
  aVariant: TModernBadgeVariant;
  i: Integer;
begin
  case mbgBagdeVariant.ItemIndex of
    0: aVariant := mbvSoft;
    1: aVariant := mbvOutline;
    2: aVariant := mbvSolid;
    3: aVariant := mbvGhost;
  end;

  for i := 0 to flowGlyphs.ControlCount - 1 do
  begin
    if flowGlyphs.Controls[i] is TModernBadge then
    begin
      TModernBadge(flowGlyphs.Controls[i]).Variant := aVariant;
    end;
  end;
end;

procedure TfrmMain.mbgContainersDecorationChange(Sender: TObject);
begin
  case mbgContainersDecoration.ItemIndex of
    0:
    begin
      ModernPanel1.DecorationPosition := mpdpLeft;
      ModernCard1.DecorationPosition := mpdpLeft;
      ModernCard2.DecorationPosition := mpdpLeft;
      ModernStatBox1.DecorationPosition := mpdpLeft;
      NewChoices.DecorationPosition := mpdpLeft;
      NewEditors.DecorationPosition := mpdpLeft;
    end;
    1:
    begin
      ModernPanel1.DecorationPosition := mpdpRight;
      ModernCard1.DecorationPosition := mpdpRight;
      ModernCard2.DecorationPosition := mpdpRight;
      ModernStatBox1.DecorationPosition := mpdpRight;
      NewChoices.DecorationPosition := mpdpRight;
      NewEditors.DecorationPosition := mpdpRight;
    end;
    2:
    begin
      ModernPanel1.DecorationPosition := mpdpTop;
      ModernCard1.DecorationPosition := mpdpTop;
      ModernCard2.DecorationPosition := mpdpTop;
      ModernStatBox1.DecorationPosition := mpdpTop;
      NewChoices.DecorationPosition := mpdpTop;
      NewEditors.DecorationPosition := mpdpTop;
    end;
    3:
    begin
      ModernPanel1.DecorationPosition := mpdpBottom;
      ModernCard1.DecorationPosition := mpdpBottom;
      ModernCard2.DecorationPosition := mpdpBottom;
      ModernStatBox1.DecorationPosition := mpdpBottom;
      NewChoices.DecorationPosition := mpdpBottom;
      NewEditors.DecorationPosition := mpdpBottom;
    end;
  end;
end;

procedure TfrmMain.mbgMemoScrollBarsChange(Sender: TObject);
begin
  case mbgMemoScrollBars.ItemIndex of
    0: mmRegular.ScrollBars := ssNone;
    1: mmRegular.ScrollBars := ssAutoHorizontal;
    2: mmRegular.ScrollBars := ssAutoVertical;
    3: mmRegular.ScrollBars := ssAutoBoth;
  end;
end;

procedure TfrmMain.ckButtonEnabledChange(Sender: TObject);
begin
  mbCaption.Enabled := ckButtonEnabled.Checked;
  mbCaptionBadge.Enabled := ckButtonEnabled.Checked;
  mbIcon.Enabled := ckButtonEnabled.Checked;
  mbIconCaption.Enabled := ckButtonEnabled.Checked;
  mbIconCaptionBadge.Enabled := ckButtonEnabled.Checked;
  mbLeft.Enabled := ckButtonEnabled.Checked;
  mbCenter.Enabled := ckButtonEnabled.Checked;
  mbRight.Enabled := ckButtonEnabled.Checked;
  mbNewPrimary.Enabled := ckButtonEnabled.Checked;
  mbEditPrimary.Enabled := ckButtonEnabled.Checked;
  mbDeleteStyled.Enabled := ckButtonEnabled.Checked;
  mbDropDown.Enabled := ckButtonEnabled.Checked;
  mbDropDownNoArrow.Enabled := ckButtonEnabled.Checked;
  mbBadgeLeft.Enabled := ckButtonEnabled.Checked;
  mbBadgeCorner.Enabled := ckButtonEnabled.Checked;
end;

procedure TfrmMain.ckButtonFlatChange(Sender: TObject);
begin
  mbCaption.Flat := ckButtonFlat.Checked;
  mbCaptionBadge.Flat := ckButtonFlat.Checked;
  mbIcon.Flat := ckButtonFlat.Checked;
  mbIconCaption.Flat := ckButtonFlat.Checked;
  mbIconCaptionBadge.Flat := ckButtonFlat.Checked;
  mbLeft.Flat := ckButtonFlat.Checked;
  mbCenter.Flat := ckButtonFlat.Checked;
  mbRight.Flat := ckButtonFlat.Checked;
  mbNewPrimary.Flat := ckButtonFlat.Checked;
  mbEditPrimary.Flat := ckButtonFlat.Checked;
  mbDeleteStyled.Flat := ckButtonFlat.Checked;
  mbDropDown.Flat := ckButtonFlat.Checked;
  mbDropDownNoArrow.Flat := ckButtonFlat.Checked;
  mbBadgeLeft.Flat := ckButtonFlat.Checked;
  mbBadgeCorner.Flat := ckButtonFlat.Checked;
end;

procedure TfrmMain.ckButtonGroupEnabledChange(Sender: TObject);
begin
  mbgAlign.Enabled := ckButtonGroupEnabled.Checked;
  mbgAlign1.Enabled := ckButtonGroupEnabled.Checked;
end;

procedure TfrmMain.ckButtonGroupRoundedChange(Sender: TObject);
begin
  mbgAlign.RoundedCorners := ckButtonGroupRounded.Checked;
  mbgAlign1.RoundedCorners := ckButtonGroupRounded.Checked;
end;

procedure TfrmMain.ckButtonRoundedChange(Sender: TObject);
begin
  mbCaption.RoundedCorners := ckButtonRounded.Checked;
  mbCaptionBadge.RoundedCorners := ckButtonRounded.Checked;
  mbIcon.RoundedCorners := ckButtonRounded.Checked;
  mbIconCaption.RoundedCorners := ckButtonRounded.Checked;
  mbIconCaptionBadge.RoundedCorners := ckButtonRounded.Checked;
  mbLeft.RoundedCorners := ckButtonRounded.Checked;
  mbCenter.RoundedCorners := ckButtonRounded.Checked;
  mbRight.RoundedCorners := ckButtonRounded.Checked;
  mbNewPrimary.RoundedCorners := ckButtonRounded.Checked;
  mbEditPrimary.RoundedCorners := ckButtonRounded.Checked;
  mbDeleteStyled.RoundedCorners := ckButtonRounded.Checked;
  mbDropDown.RoundedCorners := ckButtonRounded.Checked;
  mbDropDownNoArrow.RoundedCorners := ckButtonRounded.Checked;
  mbBadgeLeft.RoundedCorners := ckButtonRounded.Checked;
  mbBadgeCorner.RoundedCorners := ckButtonRounded.Checked;
end;

procedure TfrmMain.ckButtonShowImageChange(Sender: TObject);
begin
  mbIcon.ShowImage := ckButtonShowImage.Checked;
  mbIconCaption.ShowImage := ckButtonShowImage.Checked;
  mbIconCaptionBadge.ShowImage := ckButtonShowImage.Checked;
  mbEditPrimary.ShowImage := ckButtonShowImage.Checked;
  mbDeleteStyled.ShowImage := ckButtonShowImage.Checked;
  mbDropDown.ShowImage := ckButtonShowImage.Checked;
  mbBadgeCorner.ShowImage := ckButtonShowImage.Checked;
end;

procedure TfrmMain.ckCheckBoxEnabledChange(Sender: TObject);
begin
  mcbRegular.Enabled := ckCheckBoxEnabled.Checked;
  mcbTriState.Enabled := ckCheckBoxEnabled.Checked;
end;

procedure TfrmMain.SyncThemeControls;
var
  Theme: TModernTheme;
  Idx: Integer;
begin
  if FUpdatingThemeControls then
    Exit;
  FUpdatingThemeControls := True;
  try
    Theme := ThemeManager.CurrentTheme;
    if Assigned(Theme) then
    begin
      flowSoft.Color := Theme.SurfaceColor;
      flowOutline.Color := Theme.SurfaceColor;
      flowSolid.Color := Theme.SurfaceColor;
      flowGhost.Color := Theme.SurfaceColor;
      flowGlyphs.Color := Theme.SurfaceColor;
      DBEditNavigator.Color := Theme.SurfaceColor;
      lblOnPrimary.Color := Theme.PrimaryColor;
      lblOnSecondary.Color := Theme.SecondaryColor;
      lblOnTertiary.Color := Theme.TertiaryColor;
      lblOnError.Color := Theme.ErrorColor;
      lblOnInfo.Color := Theme.InfoColor;
      lblOnSuccess.Color := Theme.SuccessColor;
      lblOnWarning.Color := Theme.WarningColor;
      lblOnFocus.Color := Theme.FocusColor;
      lblOnSelection.Color := Theme.SelectionColor;

      ckDarkMode.Checked := ModernContrastColor(Theme.SurfaceColor) = clWhite;
      if Assigned(cbTheme) then
      begin
        Idx := cbTheme.Items.IndexOf(Theme.Name);
        if (Idx >= 0) and (cbTheme.ItemIndex <> Idx) then
          cbTheme.ItemIndex := Idx;
      end;
    end;
  finally
    FUpdatingThemeControls := False;
  end;
end;

procedure TfrmMain.ThemeManagerChange(Sender: TObject);
begin
  SyncThemeControls;
end;

procedure TfrmMain.cbThemeSelect(Sender: TObject);
begin
  if FUpdatingThemeControls then
    Exit;
  if (cbTheme.ItemIndex >= 0) and (cbTheme.ItemIndex < cbTheme.Items.Count) then
    ThemeManager.ActiveTheme := cbTheme.Items[cbTheme.ItemIndex];
end;

procedure TfrmMain.ckDarkModeChange(Sender: TObject);
var
  CurrentName, TargetName, Prefix: string;
begin
  if FUpdatingThemeControls then
    Exit;
  CurrentName := ThemeManager.ActiveTheme;
  Prefix := '';
  if (Length(CurrentName) > 6) and
     SameText(Copy(CurrentName, Length(CurrentName) - 5, 6), ' Light') then
    Prefix := Copy(CurrentName, 1, Length(CurrentName) - 5)
  else if (Length(CurrentName) > 5) and
     SameText(Copy(CurrentName, Length(CurrentName) - 4, 5), ' Dark') then
    Prefix := Copy(CurrentName, 1, Length(CurrentName) - 4);
  if ckDarkMode.Checked then
    TargetName := Prefix + 'Dark'
  else
    TargetName := Prefix + 'Light';
  if ThemeManager.Themes.Find(TargetName) = nil then
  begin
    if ckDarkMode.Checked then
      TargetName := 'Dark'
    else
      TargetName := 'Light';
  end;
  ThemeManager.ActiveTheme := TargetName;
end;

procedure TfrmMain.ckEditorsEnabledChange(Sender: TObject);
begin
  meRegular.Enabled := ckEditorsEnabled.Checked;
  mebRegular.Enabled := ckEditorsEnabled.Checked;
  mebRegular1.Enabled := ckEditorsEnabled.Checked;
  mmeRegular.Enabled := ckEditorsEnabled.Checked;
  mmeCPF.Enabled := ckEditorsEnabled.Checked;
  msbRegular.Enabled := ckEditorsEnabled.Checked;
  mnbRegular.Enabled := ckEditorsEnabled.Checked;
  mnbRegular1.Enabled := ckEditorsEnabled.Checked;
  mnbRegular2.Enabled := ckEditorsEnabled.Checked;
  mnbRegular3.Enabled := ckEditorsEnabled.Checked;
  mceRegular.Enabled := ckEditorsEnabled.Checked;
  mmRegular.Enabled := ckEditorsEnabled.Checked;
  LevelEdit.Enabled := ckEditorsEnabled.Checked;
  RangeEdit.Enabled := ckEditorsEnabled.Checked;
end;

procedure TfrmMain.ckEditorsRoundedChange(Sender: TObject);
begin
  meRegular.RoundedCorners := ckEditorsRounded.Checked;
  mebRegular.RoundedCorners := ckEditorsRounded.Checked;
  mebRegular1.RoundedCorners := ckEditorsRounded.Checked;
  mmeRegular.RoundedCorners := ckEditorsRounded.Checked;
  mmeCPF.RoundedCorners := ckEditorsRounded.Checked;
  msbRegular.RoundedCorners := ckEditorsRounded.Checked;
  mnbRegular.RoundedCorners := ckEditorsRounded.Checked;
  mnbRegular1.RoundedCorners := ckEditorsRounded.Checked;
  mnbRegular2.RoundedCorners := ckEditorsRounded.Checked;
  mnbRegular3.RoundedCorners := ckEditorsRounded.Checked;
  mceRegular.RoundedCorners := ckEditorsRounded.Checked;
  mmRegular.RoundedCorners := ckEditorsRounded.Checked;
  LevelEdit.RoundedCorners := ckEditorsRounded.Checked;
  RangeEdit.RoundedCorners := ckEditorsRounded.Checked;
end;

procedure TfrmMain.ckEditShowLabelChange(Sender: TObject);
begin
  meRegular.ShowLabel := ckEditShowLabel.Checked;
end;

procedure TfrmMain.ckEditShowMessageChange(Sender: TObject);
begin
  meRegular.ShowMessageLabel := ckEditShowMessage.Checked;
end;

procedure TfrmMain.ckHyperlinkEnabledChange(Sender: TObject);
begin
  mhXolmisApp.Enabled := ckHyperlinkEnabled.Checked;
  mhXolmisDesktopDocs.Enabled := ckHyperlinkEnabled.Checked;
end;

procedure TfrmMain.ckNavCollapsedChange(Sender: TObject);
begin
  mnavRegular.Collapsed := ckNavCollapsed.Checked;
end;

procedure TfrmMain.ckNavigationEnabledChange(Sender: TObject);
begin
  mbreadExpanded.Enabled := ckNavigationEnabled.Checked;
  mbreadContracted.Enabled := ckNavigationEnabled.Checked;
  mtBorder.Enabled := ckNavigationEnabled.Checked;
  mtLift.Enabled := ckNavigationEnabled.Checked;
  mtBox.Enabled := ckNavigationEnabled.Checked;
  mnavRegular.Enabled := ckNavigationEnabled.Checked;
end;

procedure TfrmMain.ckNavScrollChange(Sender: TObject);
begin
  if ckNavScroll.Checked then
    mnavRegular1.OverflowMode := nomScroll
  else
    mnavRegular1.OverflowMode := nomMenu;
end;

procedure TfrmMain.ckContainersDecorationChange(Sender: TObject);
begin
  ModernPanel1.ShowDecoration := ckContainersDecoration.Checked;
  ModernStatBox1.ShowDecoration := ckContainersDecoration.Checked;
  ModernCard1.ShowDecoration := ckContainersDecoration.Checked;
  ModernCard2.ShowDecoration := ckContainersDecoration.Checked;
  NewChoices.ShowDecoration := ckContainersDecoration.Checked;
  NewEditors.ShowDecoration := ckContainersDecoration.Checked;
end;

procedure TfrmMain.ckContainersShadowChange(Sender: TObject);
begin
  ModernPanel1.Shadow := ckContainersShadow.Checked;
  ModernStatBox1.Shadow := ckContainersShadow.Checked;
  ModernCard1.Shadow := ckContainersShadow.Checked;
  ModernCard2.Shadow := ckContainersShadow.Checked;
  NewChoices.Shadow := ckContainersShadow.Checked;
  NewEditors.Shadow := ckContainersShadow.Checked;
end;

procedure TfrmMain.ckRadioButtonEnabledChange(Sender: TObject);
begin
  mrbLight.Enabled := ckRadioButtonEnabled.Checked;
  mrbNeutral.Enabled := ckRadioButtonEnabled.Checked;
  mrbDark.Enabled := ckRadioButtonEnabled.Checked;
end;

procedure TfrmMain.ckSelectorsEnabledChange(Sender: TObject);
begin
  mcboxRegular.Enabled := ckSelectorsEnabled.Checked;
  mcolorRegular.Enabled := ckSelectorsEnabled.Checked;
  mlbRegular.Enabled := ckSelectorsEnabled.Checked;
  mlbMultipleColumns.Enabled := ckSelectorsEnabled.Checked;
  mclRegular.Enabled := ckSelectorsEnabled.Checked;
  mtvRegular.Enabled := ckSelectorsEnabled.Checked;
  cbTreeSignType.Enabled := ckSelectorsEnabled.Checked;
  mcalRegular.Enabled := ckSelectorsEnabled.Checked;
  mcalRange.Enabled := ckSelectorsEnabled.Checked;
  ckCalendarRangeMode.Enabled := ckSelectorsEnabled.Checked;
  ckCalendarDisableWeekends.Enabled := ckSelectorsEnabled.Checked;
  ckCalendarMaxRange.Enabled := ckSelectorsEnabled.Checked;
  mdeRegular.Enabled := ckSelectorsEnabled.Checked;
  mteRegular.Enabled := ckSelectorsEnabled.Checked;
  AppointmentEdit.Enabled := ckSelectorsEnabled.Checked;
  msRegular.Enabled := ckSelectorsEnabled.Checked;
  msRange.Enabled := ckSelectorsEnabled.Checked;
  msVertical.Enabled := ckSelectorsEnabled.Checked;
  mcpVertical.Enabled := ckSelectorsEnabled.Checked;
  mcpHorizontal.Enabled := ckSelectorsEnabled.Checked;
  ColorGridSingle.Enabled := ckSelectorsEnabled.Checked;
  ColorGridMultiple.Enabled := ckSelectorsEnabled.Checked;
  PaletteButton.Enabled := ckSelectorsEnabled.Checked;
  PaletteButton1.Enabled := ckSelectorsEnabled.Checked;
  CustomColorButton.Enabled := ckSelectorsEnabled.Checked;
  CustomColorButton1.Enabled := ckSelectorsEnabled.Checked;
  mratStars.Enabled := ckSelectorsEnabled.Checked;
  mratHearts.Enabled := ckSelectorsEnabled.Checked;
  mratCircles.Enabled := ckSelectorsEnabled.Checked;
  OpenFileEdit.Enabled := ckSelectorsEnabled.Checked;
  ChooseFolderEdit.Enabled := ckSelectorsEnabled.Checked;
end;

procedure TfrmMain.ckColorGridShowCaptionChange(Sender: TObject);
begin
  ColorGridSingle.ShowCaption := ckColorGridShowCaption.Checked;
  ColorGridMultiple.ShowCaption := ckColorGridShowCaption.Checked;
end;

procedure TfrmMain.ckContainersBorderChange(Sender: TObject);
begin
  ModernPanel1.ShowBorder := ckContainersBorder.Checked;
  ModernCard1.ShowBorder := ckContainersBorder.Checked;
  ModernCard2.ShowBorder := ckContainersBorder.Checked;
  ModernStatBox1.ShowBorder := ckContainersBorder.Checked;
  NewChoices.ShowBorder := ckContainersBorder.Checked;
  NewEditors.ShowBorder := ckContainersBorder.Checked;
end;

procedure TfrmMain.ckContainersRoundedChange(Sender: TObject);
begin
  ModernPanel1.RoundedCorners := ckContainersRounded.Checked;
  ModernCard1.RoundedCorners := ckContainersRounded.Checked;
  ModernCard2.RoundedCorners := ckContainersRounded.Checked;
  ModernStatBox1.RoundedCorners := ckContainersRounded.Checked;
  NewChoices.RoundedCorners := ckContainersRounded.Checked;
  NewEditors.RoundedCorners := ckContainersRounded.Checked;
end;

procedure TfrmMain.ckRatingAllowHalfChange(Sender: TObject);
begin
  mratStars.AllowHalf := ckRatingAllowHalf.Checked;
  mratCircles.AllowHalf := ckRatingAllowHalf.Checked;
  RatingDemoChange(Sender);
end;

procedure TfrmMain.ckRatingReadOnlyChange(Sender: TObject);
begin
  mratStars.ReadOnly := ckRatingReadOnly.Checked;
  mratHearts.ReadOnly := ckRatingReadOnly.Checked;
  mratCircles.ReadOnly := ckRatingReadOnly.Checked;
end;

procedure TfrmMain.RatingDemoChange(Sender: TObject);
begin
  lblRatingStatus.Caption := Format(
    'Stars: %s / %d  |  Hearts: %s / %d  |  Circles: %s / %d',
    [FormatFloat('0.#', mratStars.Value), mratStars.Max,
     FormatFloat('0.#', mratHearts.Value), mratHearts.Max,
     FormatFloat('0.#', mratCircles.Value), mratCircles.Max]);
end;

procedure TfrmMain.ckSelectorsRoundedChange(Sender: TObject);
begin
  mcboxRegular.RoundedCorners := ckSelectorsRounded.Checked;
  mcolorRegular.RoundedCorners := ckSelectorsRounded.Checked;
  ColorGridSingle.RoundedCorners := ckSelectorsRounded.Checked;
  ColorGridMultiple.RoundedCorners := ckSelectorsRounded.Checked;
  PaletteButton.RoundedCorners := ckSelectorsRounded.Checked;
  PaletteButton1.RoundedCorners := ckSelectorsRounded.Checked;
  CustomColorButton.RoundedCorners := ckSelectorsRounded.Checked;
  CustomColorButton1.RoundedCorners := ckSelectorsRounded.Checked;
  mlbRegular.RoundedCorners := ckSelectorsRounded.Checked;
  mlbMultipleColumns.RoundedCorners := ckSelectorsRounded.Checked;
  mclRegular.RoundedCorners := ckSelectorsRounded.Checked;
  mtvRegular.RoundedCorners := ckSelectorsRounded.Checked;
  cbTreeSignType.RoundedCorners := ckSelectorsRounded.Checked;
  mcalRegular.RoundedCorners := ckSelectorsRounded.Checked;
  mcalRange.RoundedCorners := ckSelectorsRounded.Checked;
  mdeRegular.RoundedCorners := ckSelectorsRounded.Checked;
  mteRegular.RoundedCorners := ckSelectorsRounded.Checked;
  AppointmentEdit.RoundedCorners := ckSelectorsRounded.Checked;
  OpenFileEdit.RoundedCorners := ckSelectorsRounded.Checked;
  ChooseFolderEdit.RoundedCorners := ckSelectorsRounded.Checked;
end;

procedure TfrmMain.ckSliderButtonsChange(Sender: TObject);
begin
  msRegular.ShowButtons := ckSliderButtons.Checked;
  msVertical.ShowButtons := ckSliderButtons.Checked;
end;

procedure TfrmMain.ckSplitButtonEnabledChange(Sender: TObject);
begin
  msbExport.Enabled := ckSplitButtonEnabled.Checked;
  msbImportPrimary.Enabled := ckSplitButtonEnabled.Checked;
  msbDeleteStyled.Enabled := ckSplitButtonEnabled.Checked;
end;

procedure TfrmMain.ckSwitchEnabledChange(Sender: TObject);
begin
  mswSwitch.Enabled := ckSwitchEnabled.Checked;
end;

procedure TfrmMain.ckToggleButtonEnabledChange(Sender: TObject);
begin
  TwoStateButton.Enabled := ckToggleButtonEnabled.Checked;
  TwoStateButton1.Enabled := ckToggleButtonEnabled.Checked;
  ThreeStateButton.Enabled := ckToggleButtonEnabled.Checked;
  ThreeStateButton1.Enabled := ckToggleButtonEnabled.Checked;
end;

procedure TfrmMain.ckToggleButtonRoundedChange(Sender: TObject);
begin
  TwoStateButton.RoundedCorners := ckToggleButtonRounded.Checked;
  TwoStateButton1.RoundedCorners := ckToggleButtonRounded.Checked;
  ThreeStateButton.RoundedCorners := ckToggleButtonRounded.Checked;
  ThreeStateButton1.RoundedCorners := ckToggleButtonRounded.Checked;
end;

procedure TfrmMain.NavDrawerNavigate(Sender: TObject; Index: Integer);
begin
  Pages.PageIndex := NavDrawer.SelectedIndex;
end;

procedure TfrmMain.PanelChipClick(Sender: TObject; Index: Integer; Chip: TModernChip);
begin
  lblChipsPanel.Caption := Format('TModernChipsPanel (%d selected, last ID: %s)',
    [Length(TModernChipsPanel(Sender).SelectedChips), Chip.ID]);
end;

procedure TfrmMain.EditorChipChanged(Sender: TObject; Index: Integer; Chip: TModernChip);
begin
  lblChipsEdit.Caption := Format('TModernChipsEdit (%d recipients)', [mceRegular.Items.Count]);
end;

procedure TfrmMain.AvatarClick(Sender: TObject);
begin
  if ModernAvatar2.Presence = mapAway then
    ModernAvatar2.Presence := mapOnline
  else
    ModernAvatar2.Presence := mapAway;
end;

procedure TfrmMain.DividerClick(Sender: TObject);
begin
  if ModernDivider18.Caption = 'Start' then
    ModernDivider18.Caption := 'Selected'
  else
    ModernDivider18.Caption := 'Start';
end;

procedure TfrmMain.TDIOpenClick(Sender: TObject);
var
  Page: TTDIDemoPage;
begin
  Page := TTDIDemoPage.Create(nil);
  Inc(FTDIDocumentNumber);
  Page.Caption := Format('Document %d', [FTDIDocumentNumber]);
  Page.lblDocument.Caption := Page.Caption;
  if TDINotebook.AddForm(Page) then
    TDINotebook.ActivateForm(Page)
  else
    Page.Free;
end;

procedure TfrmMain.TDINextClick(Sender: TObject);
begin
  if TDINotebook.PageCount > 0 then
    TDINotebook.ActiveIndex := (TDINotebook.ActiveIndex + 1) mod TDINotebook.PageCount;
end;

procedure TfrmMain.TDICloseClick(Sender: TObject);
begin
  TDINotebook.CloseActiveForm;
end;

procedure TfrmMain.TDIStateChanged(Sender: TObject);
begin
  btnTDINext.Enabled := TDINotebook.PageCount > 1;
  btnTDIClose.Enabled := TDINotebook.ActiveForm <> nil;
  if TDINotebook.ActiveForm <> nil then
    lblTDIStatus.Caption := Format('%s (%d of %d)', [TDINotebook.ActiveForm.Caption,
      TDINotebook.ActiveIndex + 1, TDINotebook.PageCount])
  else
    lblTDIStatus.Caption := 'No open documents';
end;

procedure TfrmMain.InitializeDBEditDemo;
var
  Records, Regions: TMemDataset;
begin
  if DBEditSource.DataSet <> nil then
    Exit;
  Regions := TMemDataset.Create(Self);
  Regions.FieldDefs.Add('ID', ftInteger);
  Regions.FieldDefs.Add('Name', ftString, 24);
  Regions.CreateTable;
  Regions.Open;
  Regions.AppendRecord([1, 'Atlantic']);
  Regions.AppendRecord([2, 'Pacific']);
  Regions.First;
  DBRegionsSource.DataSet := Regions;

  Records := TMemDataset.Create(Self);
  Records.FieldDefs.Add('Code', ftString, 5);
  Records.FieldDefs.Add('Quantity', ftInteger);
  Records.FieldDefs.Add('ObservedOn', ftDate);
  Records.FieldDefs.Add('ObservedAt', ftTime);
  Records.FieldDefs.Add('State', ftString, 12);
  Records.FieldDefs.Add('RegionID', ftInteger);
  Records.FieldDefs.Add('Published', ftBoolean);
  Records.FieldDefs.Add('Notes', ftMemo);
  Records.CreateTable;
  Records.Open;
  Records.AppendRecord(['BR024', 12, EncodeDate(2026, 6, 3), EncodeTime(9, 20, 0, 0),
    'Draft', 1, False, 'Morning survey'#10'Wind from the east']);
  Records.AppendRecord(['US038', 18, EncodeDate(2026, 8, 12), EncodeTime(15, 40, 0, 0),
    'Reviewed', 2, True, 'Afternoon survey']);
  Records.First;
  DBEditSource.DataSet := Records;
end;

procedure TfrmMain.DBCodeButtonClick(Sender: TObject);
begin
  if not DBCodeButton.ReadOnly and (DBEditSource.DataSet <> nil) and DBEditSource.DataSet.Active then
  begin
    DBEditSource.Edit;
    if DBEditSource.State in dsEditModes then
      DBCodeButton.Text := 'BR001';
  end;
end;

procedure TfrmMain.FormShow(Sender: TObject);
var
  I: Integer;
  Y, M, D: Word;
begin
  InitializeDBEditDemo;
  Pages.PageIndex := NavDrawer.SelectedIndex;
  if not FThemeListInitialized then
  begin
    FThemeListInitialized := True;
    ModernParchmentEdit1.AsJSON :=
      '[{"insert":"Formatting sample"},{"insert":"\n","attributes":{"heading":4}},' +
      '{"insert":"Select these words to try the toolbar.\n"},' +
      '{"insert":"Highlighted text","attributes":{"fg":4278190080,"bg":4294967040}},' +
      '{"insert":"\n"}]';
    FUpdatingThemeControls := True;
    try
      cbTheme.Items.BeginUpdate;
      try
        cbTheme.Items.Clear;
        for I := 0 to ThemeManager.Themes.Count - 1 do
          cbTheme.Items.Add(ThemeManager.Themes[I].Name);
      finally
        cbTheme.Items.EndUpdate;
      end;
    finally
      FUpdatingThemeControls := False;
    end;
    SyncThemeControls;
  end;
  if not FCheckListInitialized then
  begin
    FCheckListInitialized := True;
    if mclRegular.Count >= 6 then
    begin
      mclRegular.Header[0] := True;
      mclRegular.Checked[1] := True;
      mclRegular.Checked[3] := True;
      mclRegular.ItemEnabled[5] := False;
    end;
    UpdateCheckListStatus;
  end;
  if not FTreeViewInitialized then
  begin
    FTreeViewInitialized := True;
    InitializeTreeViewDemo;
  end;
  if not FCalendarDemoInitialized then
  begin
    FCalendarDemoInitialized := True;
    DecodeDate(Date, Y, M, D);
    mcalRange.DisabledDates.BeginUpdate;
    try
      mcalRange.ClearDisabledDates;
      // Add two sample mid-month disabled dates in the displayed month.
      mcalRange.AddDisabledDate(EncodeDate(Y, M, 10));
      mcalRange.AddDisabledDate(EncodeDate(Y, M, 20));
    finally
      mcalRange.DisabledDates.EndUpdate;
    end;
    UpdateCalendarDemoStatus;
  end;
  if not FHeatmapInitialized then
  begin
    FHeatmapInitialized := True;
    PopulateCalendarHeatmapDemo;
  end;
end;

procedure TfrmMain.ListBoxShowHint(Sender: TObject; HintInfo: PHintInfo);
var
  Index: Integer;
begin
  Index := mlbRegular.ItemAtPos(HintInfo^.CursorPos, True);
  if Index >= 0 then
  begin
    HintInfo^.HintStr := mlbRegular.Items[Index];
    HintInfo^.CursorRect := mlbRegular.ItemRect(Index);
  end;
end;

procedure TfrmMain.sliderProgressBarChange(Sender: TObject);
begin
  mpbRegular.Position := sliderProgressBar.Value;
  mpbRegular1.Position := sliderProgressBar.Value;
  mpbRegular2.Position := sliderProgressBar.Value;
  mpbRegular3.Position := sliderProgressBar.Value;
  mpbVertical.Position := sliderProgressBar.Value;
end;

procedure TfrmMain.sliderProgressRingChange(Sender: TObject);
begin
  mprRegular.Position := sliderProgressRing.Value;
  mprRegular1.Position := sliderProgressRing.Value;
end;

procedure TfrmMain.ckGaugeLegendChange(Sender: TObject);
begin
  msgStorage.ShowLegend := ckGaugeLegend.Checked;
end;

procedure TfrmMain.ckGaugeHintsChange(Sender: TObject);
begin
  msgStorage.ShowSegmentHints := ckGaugeHints.Checked;
end;

procedure TfrmMain.ckGaugeRemainingChange(Sender: TObject);
begin
  msgStorage.ShowRemainingCaption := ckGaugeRemaining.Checked;
end;

procedure TfrmMain.msgStorageSegmentClick(Sender: TObject;
  Segment: TModernGaugeSegment);
begin
  if Segment <> nil then
    lblSegmentedGaugeStatus.Caption := 'Selected: ' +
      msgStorage.SegmentHintText(Segment.Index);
end;

procedure TfrmMain.UpdateCheckListStatus;
begin
  if mclRegular.CheckedCount = 0 then
    lblCheckListStatus.Caption := 'Checked (0): none'
  else
    lblCheckListStatus.Caption := Format('Checked (%d): %s',
      [mclRegular.CheckedCount, mclRegular.CheckedItems.CommaText]);
end;

procedure TfrmMain.mclRegularClickCheck(Sender: TObject);
begin
  UpdateCheckListStatus;
end;

procedure TfrmMain.ckCheckListCheckOnClickChange(Sender: TObject);
begin
  mclRegular.CheckOnClick := ckCheckListCheckOnClick.Checked;
end;

procedure TfrmMain.ckCheckListAllowGrayedChange(Sender: TObject);
begin
  mclRegular.AllowGrayed := ckCheckListAllowGrayed.Checked;
end;

procedure TfrmMain.btnCheckListAllClick(Sender: TObject);
begin
  mclRegular.CheckAll(cbChecked, True, False);
  UpdateCheckListStatus;
end;

procedure TfrmMain.btnCheckListNoneClick(Sender: TObject);
begin
  mclRegular.CheckAll(cbUnchecked, True, False);
  UpdateCheckListStatus;
end;

procedure TfrmMain.InitializeTreeViewDemo;
var
  RootWorkspace, FolderSrc, FolderDocs, NodeItem: TModernTreeNode;
begin
  mtvRegular.BeginUpdate;
  try
    mtvRegular.Items.Clear;
    RootWorkspace := mtvRegular.Items.Add(nil, 'ModernControls');
    RootWorkspace.Bold := True;

    FolderSrc := mtvRegular.Items.AddChild(RootWorkspace, 'Components');
    NodeItem := mtvRegular.Items.AddChild(FolderSrc, 'ModernTreeView.pas');
    NodeItem.Checked := True;
    NodeItem.Hint := 'Customizable tree view component with themes and HiDPI';
    mtvRegular.Items.AddChild(FolderSrc, 'ModernListBox.pas');
    mtvRegular.Items.AddChild(FolderSrc, 'ModernCheckList.pas');
    NodeItem := mtvRegular.Items.AddChild(FolderSrc, 'LegacyAdapter.pas (disabled)');
    NodeItem.Enabled := False;

    FolderDocs := mtvRegular.Items.AddChild(RootWorkspace, 'Documentation');
    mtvRegular.Items.AddChild(FolderDocs, 'TModernTreeView.md');
    mtvRegular.Items.AddChild(FolderDocs, 'UI Catalog & Themes — Árvore');

    RootWorkspace.Expand(False);
    FolderSrc.Expand(False);
    mtvRegular.Selected := FolderSrc[0];
  finally
    mtvRegular.EndUpdate;
  end;
  UpdateTreeViewStatus;
end;

procedure TfrmMain.UpdateTreeViewStatus;
var
  I, CheckedCnt: Integer;
  SelText: string;
begin
  CheckedCnt := 0;
  for I := 0 to mtvRegular.Items.Count - 1 do
    if mtvRegular.Items[I].Checked then
      Inc(CheckedCnt);
  if mtvRegular.SelectionCount = 0 then
    SelText := 'none'
  else if mtvRegular.SelectionCount = 1 then
    SelText := mtvRegular.Selected.GetTextPath('/')
  else
    SelText := Format('%d nodes (active: %s)',
      [mtvRegular.SelectionCount, mtvRegular.Selected.Text]);
  if mtvoShowCheckBoxes in mtvRegular.Options then
    lblTreeViewStatus.Caption := Format('Selected: %s | Checked: %d', [SelText, CheckedCnt])
  else
    lblTreeViewStatus.Caption := 'Selected: ' + SelText;
end;

procedure TfrmMain.btnTreeExpandAllClick(Sender: TObject);
begin
  mtvRegular.FullExpand;
end;

procedure TfrmMain.btnTreeCollapseAllClick(Sender: TObject);
begin
  mtvRegular.FullCollapse;
end;

procedure TfrmMain.cbTreeSignTypeChange(Sender: TObject);
begin
  if (cbTreeSignType.ItemIndex >= Ord(Low(TModernTreeExpandSignType))) and
     (cbTreeSignType.ItemIndex <= Ord(High(TModernTreeExpandSignType))) then
    mtvRegular.ExpandSignType := TModernTreeExpandSignType(cbTreeSignType.ItemIndex);
end;

procedure TfrmMain.ckTreeOptionsChange(Sender: TObject);
var
  Opts: TModernTreeViewOptions;
begin
  Opts := mtvRegular.Options;
  if ckTreeCheckBoxes.Checked then
    Include(Opts, mtvoShowCheckBoxes)
  else
    Exclude(Opts, mtvoShowCheckBoxes);
  if ckTreeLines.Checked then
    Include(Opts, mtvoShowLines)
  else
    Exclude(Opts, mtvoShowLines);
  if ckTreeSeparators.Checked then
    Include(Opts, mtvoShowSeparators)
  else
    Exclude(Opts, mtvoShowSeparators);
  mtvRegular.Options := Opts;
  mtvRegular.MultiSelect := ckTreeMultiSelect.Checked;
  UpdateTreeViewStatus;
end;

procedure TfrmMain.mtvRegularFormatNodeText(Sender: TModernTreeView;
  Node: TModernTreeNode; State: TModernTreeDrawStates; var DisplayText: string);
begin
  if Node.Count > 0 then
    Sender.Canvas.Font.Style := Sender.Canvas.Font.Style + [fsBold];
end;

procedure TfrmMain.mtvRegularChange(Sender: TObject; Node: TModernTreeNode);
begin
  UpdateTreeViewStatus;
end;

procedure TfrmMain.mtvRegularSelectionChanged(Sender: TObject);
begin
  UpdateTreeViewStatus;
end;

procedure TfrmMain.mtvRegularNodeCheck(Sender: TObject; Node: TModernTreeNode);
begin
  UpdateTreeViewStatus;
end;

procedure TfrmMain.PopulateCalendarHeatmapDemo;
var
  D, MinD, MaxD, Offset: Integer;
  Seed, Val: Integer;
begin
  mchActivity.BeginUpdate;
  try
    if ckCalHeatmapLeapYear.Checked then
      mchActivity.SetYear(2024)
    else
      mchActivity.ResetDateRange;
    mchActivity.ClearValues;
    MinD := Trunc(mchActivity.EffectiveMinDate);
    MaxD := Trunc(mchActivity.EffectiveMaxDate);
    for D := MinD to MaxD do
    begin
      Offset := D - MinD;
      Seed := (Offset * 37 + (D mod 19) * 13) mod 23;
      if Seed < 8 then
        Val := 0
      else if Seed < 14 then
        Val := 1 + (Seed mod 3)
      else if Seed < 19 then
        Val := 4 + (Seed mod 4)
      else if Seed < 22 then
        Val := 8 + (Seed mod 4)
      else
        Val := 12 + (Seed mod 5);
      if Val > 0 then
        mchActivity.SetValue(D, Val);
    end;
  finally
    mchActivity.EndUpdate;
  end;
  lblCalendarHeatmapStatus.Caption := Format(
    'Showing %d days (%s to %s)  |  Total: %.0f records',
    [mchActivity.DayCount,
     FormatDateTime('yyyy-mm-dd', mchActivity.EffectiveMinDate),
     FormatDateTime('yyyy-mm-dd', mchActivity.EffectiveMaxDate),
     mchActivity.TotalDataValue]);
end;

procedure TfrmMain.ckCalHeatmapVerticalChange(Sender: TObject);
begin
  if ckCalHeatmapVertical.Checked then
    mchActivity.Orientation := mchoVertical
  else
    mchActivity.Orientation := mchoHorizontal;
end;

procedure TfrmMain.ckCalHeatmapReverseWeeksChange(Sender: TObject);
begin
  mchActivity.ReverseWeeks := ckCalHeatmapReverseWeeks.Checked;
end;

procedure TfrmMain.ckCalHeatmapReverseDaysChange(Sender: TObject);
begin
  mchActivity.ReverseDays := ckCalHeatmapReverseDays.Checked;
end;

procedure TfrmMain.ckCalHeatmapLeapYearChange(Sender: TObject);
begin
  PopulateCalendarHeatmapDemo;
end;

procedure TfrmMain.mchActivityDayClick(Sender: TObject; ADate: TDateTime;
  AValue: Double);
begin
  lblCalendarHeatmapStatus.Caption := 'Selected: ' + mchActivity.DayHintText(ADate);
end;

procedure TfrmMain.ckHeatmapBarVerticalChange(Sender: TObject);
begin
  if ckHeatmapBarVertical.Checked then
  begin
    mhbMonths.Orientation := mhboVertical;
    mhbMonths.AutoSize := True;
    mhbMonths.StretchBlocks := False;
    ckHeatmapBarStretch.Checked := False;
  end
  else
    mhbMonths.Orientation := mhboHorizontal;
end;

procedure TfrmMain.ckHeatmapBarReverseChange(Sender: TObject);
begin
  mhbMonths.Reverse := ckHeatmapBarReverse.Checked;
  mhbLocalities.Reverse := ckHeatmapBarReverse.Checked;
end;

procedure TfrmMain.ckHeatmapBarStretchChange(Sender: TObject);
begin
  if ckHeatmapBarStretch.Checked then
  begin
    mhbMonths.Orientation := mhboHorizontal;
    ckHeatmapBarVertical.Checked := False;
    mhbMonths.AutoSize := False;
    mhbMonths.Anchors := [akTop, akLeft, akRight];
    mhbMonths.AnchorSideRight.Control := mpHeatmapBar;
    mhbMonths.AnchorSideRight.Side := asrBottom;
    mhbMonths.StretchBlocks := True;
  end
  else
  begin
    mhbMonths.StretchBlocks := False;
    mhbMonths.Anchors := [akTop, akLeft];
    mhbMonths.AnchorSideRight.Control := nil;
    mhbMonths.AutoSize := True;
  end;
end;

procedure TfrmMain.mhbBlockClick(Sender: TObject; Index: Integer;
  Item: TModernHeatmapBarItem);
var
  Bar: TModernHeatmapBar;
begin
  Bar := Sender as TModernHeatmapBar;
  lblHeatmapBarStatus.Caption := Format('Selected block #%d: %s (level %d)',
    [Index + 1, Bar.BlockHintText(Index), Bar.ValueLevel(Bar.Values[Index])]);
end;

procedure TfrmMain.UpdateCalendarDemoStatus;
begin
  if mcalRange.SelectionMode = mcsmSingle then
    lblCalendarStatus.Caption := Format('Single date: %s (disabled dates: %d)',
      [FormatDateTime('yyyy-mm-dd', mcalRange.DateTime), mcalRange.DisabledDates.Count])
  else if mcalRange.SelectingRange then
    lblCalendarStatus.Caption := Format('Range start: %s — click end date (max %d days)',
      [FormatDateTime('yyyy-mm-dd', mcalRange.RangeStart), mcalRange.MaxRangeDays])
  else if mcalRange.HasRange then
    lblCalendarStatus.Caption := Format('Range: %s .. %s (%d day(s))',
      [FormatDateTime('yyyy-mm-dd', mcalRange.RangeStart),
       FormatDateTime('yyyy-mm-dd', mcalRange.RangeEnd),
       mcalRange.RangeDays])
  else
    lblCalendarStatus.Caption := Format('Range: none (click start and end dates; %d disabled dates)',
      [mcalRange.DisabledDates.Count]);
end;

procedure TfrmMain.ckCalendarRangeModeChange(Sender: TObject);
begin
  if ckCalendarRangeMode.Checked then
    mcalRange.SelectionMode := mcsmRange
  else
    mcalRange.SelectionMode := mcsmSingle;
  UpdateCalendarDemoStatus;
end;

procedure TfrmMain.ckCalendarDisableWeekendsChange(Sender: TObject);
begin
  if ckCalendarDisableWeekends.Checked then
    mcalRange.DisabledWeekDays := [mcwdSunday, mcwdSaturday]
  else
    mcalRange.DisabledWeekDays := [];
  UpdateCalendarDemoStatus;
end;

procedure TfrmMain.ckCalendarMaxRangeChange(Sender: TObject);
begin
  if ckCalendarMaxRange.Checked then
    mcalRange.MaxRangeDays := 7
  else
    mcalRange.MaxRangeDays := 0;
  UpdateCalendarDemoStatus;
end;

procedure TfrmMain.mcalRangeChange(Sender: TObject);
begin
  UpdateCalendarDemoStatus;
end;

end.

