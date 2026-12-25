# ModernControls Component Documentation

Reference documentation for all 90 components registered in the Lazarus/FPC `moderncontrols` package ([`moderncontrols.lpk`](../moderncontrols.lpk), registration in [`moderncontrolsreg.pp`](../moderncontrolsreg.pp)).

## Package Overview

- **Compatibility target:** Free Pascal 3.2.2+ and Lazarus 4.8+ (LCL, FCL, and `IDEIntf` for design-time property editors).
- **Independence:** `moderncontrols` has no dependency on `ModernGrids` or external widgetset-specific libraries.
- **Theming:** All visual controls, `TModernPopupMenu`, `TModernMainMenu` (Win32 owner-draw), and `TModernToast` support centralized styling through [TModernThemeManager](TModernThemeManager.md), while preserving local property values whenever no theme manager or active theme is assigned.
- **HiDPI:** Logical metrics are authored at 96 DPI and scaled with the form's PPI (`Application.Scaled := True`). Custom rounded borders, checkboxes, chevrons, gauges, and vector glyphs rasterize with antialiasing at the effective canvas scale factor (including Retina/2× canvases on macOS Cocoa).
- **LCL layout & events:** All visual controls publish `BorderSpacing` and `Constraints`, plus standard LCL mouse, click, resize, and bounds events. Focusable controls also publish focus and keyboard events; single-line and popup editors publish `OnEditingDone`.

## Components by Palette Category

### ModernControls

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernThemeManager](TModernThemeManager.md) | `ModernThemeManager` | Non-visual theme manager with 6 built-in presets (`Light`, `Dark`, `Xolmis Light`, `Xolmis Dark`, `Wheat Light`, `Wheat Dark`) and custom palettes. |

### ModernControls Buttons

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernButton](TModernButton.md) | `ModernButton` | Lightweight graphic button (`TSpeedButton` descendant) with semantic tones, primary style, badges, and optional dropdown menu. |
| [TModernBitButton](TModernBitButton.md) | `ModernBitButton` | Focusable `TCustomControl` button with `TModernButton` visual parity plus `TabStop`, `TabOrder`, `Default`, `Cancel`, and `ModalResult`. |
| [TModernCommandButton](TModernCommandButton.md) | `ModernCommandButton` | Descriptive action button derived from `TModernBitButton` with optional wrapped description, image, right chevron, and persistent selection. |
| [TModernButtonPanel](TModernButtonPanel.md) | `ModernButtonPanel` | Dialog action bar with six configurable `TModernBitButton` roles, button order presets, shared icons, and a configurable divider line. |
| [TModernSplitButton](TModernSplitButton.md) | `ModernSplitButton` | Primary action button paired with a separate dropdown trigger segment for a `TPopupMenu` / `TModernPopupMenu`. |
| [TModernButtonGroup](TModernButtonGroup.md) | `ModernButtonGroup` | Horizontal segmented button bar for mutually exclusive selection, with optional icons, hidden captions, and checkmark indicator. |
| [TModernColorButton](TModernColorButton.md) | `ModernColorButton` | Color picker button with an inline swatch and either a `TModernColorGrid` dropdown or a native color dialog. |
| [TModernToggleButton](TModernToggleButton.md) | `ModernToggleButton` | Focusable two-state or tri-state (`cbUnchecked`, `cbChecked`, `cbGrayed`) toggle button with per-state image indices. |

### ModernControls Labels

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernLabel](TModernLabel.md) | `ModernLabel` | Theme-aware `TLabel` descendant with semantic typography styles (`mtsDisplay`..`mtsKpiValue`) and foreground tones (`mltPrimary`..`mltOnSuccess`). |
| [TModernHyperlink](TModernHyperlink.md) | `ModernHyperlink` | Clickable, focusable link control with accent theming, optional icon, underline behavior, and URL opening support. |
| [TModernBadge](TModernBadge.md) | `ModernBadge` | Compact status indicator pill with semantic tones, `Soft`/`Solid`/`Outline` variants, sizes, and 20 antialiased vector glyphs. |
| [TModernChip](TModernChip.md) | `ModernChips` | Standalone interactive chip/tag control supporting selection, icons/avatars, semantic tones, and optional close action. |

### ModernControls Edits

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernEdit](TModernEdit.md) | `ModernEdit` | Custom-painted single-line text editor with Unicode grapheme navigation, placeholder, prefix/suffix captions, embedded `EditLabel`/`MessageLabel`, icons, echo modes, and undo/redo. |
| [TModernEditButton](TModernEditButton.md) | `ModernEditButton` | Masked text editor with an embedded action button (`F4` / shortcut / `ButtonOnlyWhenFocused`). |
| [TModernSearchBox](TModernSearchBox.md) | `ModernSearchBox` | Search input derived from `TModernEditButton` with search/clear buttons, debounce delay, and suggestion history popup. |
| [TModernMaskEdit](TModernMaskEdit.md) | `ModernMaskEdit` | Masked text input supporting `EditMask` validation, `SaveLiterals`, and blank placeholder (`BlankChar`) rules. |
| [TModernNumberBox](TModernNumberBox.md) | `ModernNumberBox` | Integer (`Int64`) and floating-point (`Double`) numeric editor with optional increment/decrement buttons, bounds, and decimal separator control. |
| [TModernCalendar](TModernCalendar.md) | `ModernCalendar` | Standalone monthly calendar with single or date-range selection, `MaxRangeDays`, `DisabledDates`, and `DisabledWeekDays`. |
| [TModernDateEdit](TModernDateEdit.md) | `ModernDateEdit` | Civil date input with a themed `TModernCalendar` dropdown, `DefaultToday`, `DirectInput`, and date restrictions. |
| [TModernTimeEdit](TModernTimeEdit.md) | `ModernTimeEdit` | Time-of-day editor with a wheel picker dropdown, 12/24-hour formatting (`TimeFormat`, `ShowSeconds`), and `DefaultNow`. |
| [TModernMemo](TModernMemo.md) | `ModernMemo` | Multi-line custom-painted text editor with word wrap, themed `TModernScrollBar` scrollbars, and configurable scroll modes. |
| [TModernChipsEdit](TModernChipsEdit.md) | `ModernChips` | Multi-tag input combining interactive chips with an inline text entry field. |
| [TModernParchmentEdit](TModernParchmentEdit.md) | `ModernParchmentEdit` | Rich-text WYSIWYG editor backed by Fleather/Parchment-compatible Delta JSON (`AsJSON`) with inline styles, headings, lists, links, and images. |
| [TModernSliderEdit](TModernSliderEdit.md) | `ModernSliderEdit` | Composite numeric input combining an inline `TModernSlider` with direct text entry (single value or `min..max` range). |
| [TModernFileNameEdit](TModernFileNameEdit.md) | `ModernFileNameEdit` | File path editor with a native open/save file dialog trigger (`F4` / button / `RunDialog`) and `OnAcceptFileName` hook. |
| [TModernDirectoryEdit](TModernDirectoryEdit.md) | `ModernDirectoryEdit` | Directory path editor with a native folder selection dialog trigger (`F4` / button / `RunDialog`) and `OnAcceptDirectory` hook. |
| [TModernDateTimeEdit](TModernDateTimeEdit.md) | `ModernDateTimeEdit` | Combined date-and-time editor whose single dropdown hosts a `TModernCalendar` and time wheel side by side. |

### ModernControls Data-aware

All data-aware controls expose `DataSource`, `DataField`, and the runtime `Field` reference, respect `DataSource.AutoEdit` and `ReadOnly`, and keep live record values out of `.lfm` streaming.

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernDBEdit](TModernDBEdit.md) | `ModernDBEdit` | Data-aware masked text editor combining `TModernEdit`/`TModernMaskEdit` with `TFieldDataLink`. |
| [TModernDBEditButton](TModernDBEditButton.md) | `ModernDBEditButton` | Data-aware text editor with an embedded action button and optional edit mask. |
| [TModernDBNumberBox](TModernDBNumberBox.md) | `ModernDBNumberBox` | Data-aware integer (`Int64`) or floating-point (`Double`) numeric editor with `NULL` support via `AllowEmpty`. |
| [TModernDBDateEdit](TModernDBDateEdit.md) | `ModernDBDateEdit` | Data-aware civil date editor with calendar popup, timestamp time-part preservation, and `TextForNull`. |
| [TModernDBTimeEdit](TModernDBTimeEdit.md) | `ModernDBTimeEdit` | Data-aware time editor with wheel popup, timestamp date-part preservation, and `TextForNull`. |
| [TModernDBMemo](TModernDBMemo.md) | `ModernDBMemo` | Data-aware multi-line memo bound to text/memo dataset fields. |
| [TModernDBComboBox](TModernDBComboBox.md) | `ModernDBComboBox` | Data-aware combo box writing the selected or typed static item text to a dataset field. |
| [TModernDBText](TModernDBText.md) | `ModernDBText` | Data-aware read-only `TModernLabel` displaying `Field.DisplayText`. |
| [TModernDBCheckBox](TModernDBCheckBox.md) | `ModernDBCheckBox` | Data-aware checkbox supporting boolean fields, custom `ValueChecked`/`ValueUnchecked` strings, and `NULL` as `cbGrayed`. |
| [TModernDBLookupComboBox](TModernDBLookupComboBox.md) | `ModernDBLookupComboBox` | Data-aware lookup combo box mapping `ListField` display captions to `KeyField` values with optional `LookupCache`, `EmptyValue`, and `ScrollListDataset`. |
| [TModernDBDateTimeEdit](TModernDBDateTimeEdit.md) | `ModernDBDateTimeEdit` | Data-aware combined date-and-time editor storing civil timestamps (`yyyy-mm-dd` + configured time) with `AllowEmpty` and `TextForNull`. |
| [TModernDBListBox](TModernDBListBox.md) | `ModernDBListBox` | Data-aware list box binding the selected item text to a single dataset field. |
| [TModernDBRating](TModernDBRating.md) | `ModernDBRating` | Data-aware rating control storing a numeric rating value (with `NULL` support via `AllowEmpty`). |
| [TModernDBCalendar](TModernDBCalendar.md) | `ModernDBCalendar` | Data-aware monthly calendar storing a single selected date in a dataset field. |
| [TModernDBSwitch](TModernDBSwitch.md) | `ModernDBSwitch` | Data-aware toggle switch binding `Checked` to a boolean dataset field. |
| [TModernDBChipsEdit](TModernDBChipsEdit.md) | `ModernDBChipsEdit` | Data-aware multi-tag chip editor storing committed chip items as `DelimitedText`. |
| [TModernDBChipsPanel](TModernDBChipsPanel.md) | `ModernDBChipsPanel` | Data-aware wrapping chip panel storing chip items as `DelimitedText`. |
| [TModernDBSliderEdit](TModernDBSliderEdit.md) | `ModernDBSliderEdit` | Data-aware slider editor storing an integer or, with `Slider.RangeMode` enabled, a text range such as `10 .. 30`. |
| [TModernDBRadioGroup](TModernDBRadioGroup.md) | `ModernDBRadioGroup` | Data-aware single-selection radio group storing the selected item caption in a dataset field. |

### ModernControls Choices

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernCheckBox](TModernCheckBox.md) | `ModernCheckBox` | Theme-aware, focusable checkbox with tri-state (`AllowGrayed`) support and antialiased check/indeterminate marks. |
| [TModernCheckGroup](TModernCheckGroup.md) | `ModernCheckGroup` | Multiple-selection group with independently enabled options and configurable layout and appearance. |
| [TModernRadioGroup](TModernRadioGroup.md) | `ModernRadioGroup` | Single-selection group with configurable columns, spacing, header and radio appearance. |
| [TModernRadioButton](TModernRadioButton.md) | `ModernRadioButton` | Theme-aware, focusable radio button with mutual exclusion among sibling radio buttons. |
| [TModernSwitch](TModernSwitch.md) | `ModernSwitch` | Animated/styled toggle switch with optional transparent background, `TModernLabel` captions for on/off states, and four label layout positions. |
| [TModernRating](TModernRating.md) | `ModernRating` | Interactive rating control with antialiased star, heart, or circle shapes, hover preview, and keyboard support. |

### ModernControls Lists

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernComboBox](TModernComboBox.md) | `ModernComboBox` | Theme-aware dropdown combo box supporting dropdown/editable styles, `AutoDropDown`, custom `OnMeasureItem`/`OnDrawItem`, and Cocoa/Win32 popup handling. |
| [TModernComboBoxEx](TModernComboBoxEx.md) | `ModernComboBoxEx` | Extended combo box with `ItemsEx` supporting normal, selected, and overlay images plus per-item indentation. |
| [TModernColorBox](TModernColorBox.md) | `ModernColorBox` | Dropdown combo box for selecting standard and custom `TColor` values with inline color swatches. |
| [TModernColorGrid](TModernColorGrid.md) | `ModernColorGrid` | Swatch palette grid (15 default colors in 5 columns) with configurable `SwatchShape`, optional multi-selection, and an add-color dialog button. |
| [TModernListBox](TModernListBox.md) | `ModernListBox` | Theme-aware list box with `TModernScrollBar`, `WindowColor` surface, selection modes, and `ShowFocus` shortcut. |
| [TModernCheckList](TModernCheckList.md) | `ModernCheckList` | Checkable list box derived from `TModernListBox` with tri-state items, per-item enabled state, section headers, and check-state queries. |
| [TModernTreeView](TModernTreeView.md) | `ModernTreeView` | Theme-aware, customizable hierarchical tree view with rounded frame/border, `TModernScrollBar`s, four expand sign styles, built-in checkboxes, tree lines, multi-selection, sorting, and HiDPI support. |
| [TModernChipsPanel](TModernChipsPanel.md) | `ModernChips` | Wrapping panel displaying a collection of selectable, clickable, or removable chips. |

### ModernControls Gauges

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernProgressBar](TModernProgressBar.md) | `ModernProgressBar` | Horizontal or vertical rounded progress bar with determinate/indeterminate modes, semantic tones, and optional themed caption. |
| [TModernProgressRing](TModernProgressRing.md) | `ModernProgressRing` | Circular antialiased progress ring supporting `Min`/`Max`/`Position` and indeterminate spinning mode. |
| [TModernSegmentedGauge](TModernSegmentedGauge.md) | `ModernSegmentedGauge` | Multi-segment bar gauge with proportional segments, thresholds/markers, and optional legend. |
| [TModernCalendarHeatmap](TModernCalendarHeatmap.md) | `ModernCalendarHeatmap` | GitHub-style daily contribution heatmap with exact leap-year calendar math, horizontal/vertical orientation, discrete/continuous color scales, and hints. |
| [TModernHeatmapBar](TModernHeatmapBar.md) | `ModernHeatmapBar` | Single-row or single-column heatmap bar with configurable blocks, labels, value contrast, color schemes, and keyboard navigation. |

### ModernControls Bars

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernSlider](TModernSlider.md) | `ModernSlider` | Single-thumb or dual-thumb range slider with optional step buttons (`−`/`+`), tick/label support, and themed track/thumb states. |
| [TModernScrollBar](TModernScrollBar.md) | `ModernScrollBar` | Custom-drawn LCL-compatible scrollbar with hover thumb expansion, `ThumbTracking`, `DraggingThumb`, and arrow/track auto-repeat. |
| [TModernBreadcrumb](TModernBreadcrumb.md) | `ModernBreadcrumb` | Hierarchical path bar with clickable segments, custom separators, and a `TModernPopupMenu` overflow menu. |
| [TModernDivider](TModernDivider.md) | `ModernDivider` | Horizontal or vertical themed separator line with optional centered or aligned caption text. |
| [TModernTimeline](TModernTimeline.md) | `ModernTimeline` | Vertical or horizontal chronological event list with antialiased status nodes, connectors, titles, timestamps, and descriptions. |
| [TModernStepper](TModernStepper.md) | `ModernStepper` | Multi-step workflow/wizard progress indicator with active, completed, error, and clickable step states. |
| [TModernStatusBar](TModernStatusBar.md) | `ModernStatusBar` | Status bar supporting simple text mode or multi-panel mode with `Spring` sizing, `SizeGrip`, indicators, progress bars/rings, and embedded sliders. |
| [TModernParchmentToolbar](TModernParchmentToolbar.md) | `ModernParchmentToolbar` | Formatting toolbar linked to `TModernParchmentEdit` with inline/heading/list/alignment/color commands, horizontal scroll or wrap overflow, and customizable icons. |

### ModernControls Containers

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernScrollBox](TModernScrollBox.md) | `ModernScrollBox` | Custom-drawn `TScrollBox`-compatible container with themed `TModernScrollBar` bars, rounded outer border, internal `Content` viewport, and Designer anchor support. |
| [TModernPageControl](TModernPageControl.md) | `ModernPageControl` | Themed multi-page container (`TModernTabSheet` pages) with a customizable `TModernTabs` strip, page border/color options, and Designer integration. |
| [TModernTabs](TModernTabs.md) | `ModernTabs` | Versatile tab strip with `Border`/`Lift`/`Box` styles, `Multiline` rows/columns, drag reordering, close buttons, badges, width limits, and `TModernPopupMenu` overflow/context menus. |
| [TModernPanel](TModernPanel.md) | `ModernPanel` | Base themed surface container with surface elevation tones, selectable rounded `Corners`, optional border, accent decoration strip, and shadow. |
| [TModernCard](TModernCard.md) | `ModernCard` | Structured card container derived from `TModernPanel` with header, title/subtitle, content area, and optional footer/media layout. |
| [TModernStatBox](TModernStatBox.md) | `ModernStatBox` | KPI / metric summary tile derived from `TModernPanel` displaying title, primary value, trend badge/delta, and optional icon. |
| [TModernAlert](TModernAlert.md) | `ModernAlert` | Dismissible semantic alert banner (`Neutral`, `Info`, `Success`, `Warning`, `Error`) with title, caption, antialiased icon, and optional close button. |
| [TModernTDINotebook](TModernTDINotebook.md) | `ModernTDINotebook` | Tabbed Document Interface (TDI) host container that embeds `TCustomForm` instances with lifecycle and veto events. |
| [TModernGroupBox](TModernGroupBox.md) | `ModernGroupBox` | Titled container derived from `TModernPanel` reserving a top header strip for `Caption`. |
| [TModernExpandPanel](TModernExpandPanel.md) | `ModernExpandPanel` | Collapsible container derived from `TModernGroupBox` with interactive header toggle and an internal `Content` container. |
| [TModernSplitter](TModernSplitter.md) | `ModernSplitter` | Theme-aware `TSplitter` descendant with hover highlighting, a HiDPI-scaled central grip bar, and full LCL pane resizing behavior. |

### ModernControls Menus

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernNavDrawer](TModernNavDrawer.md) | `ModernNavDrawer` | Collapsible navigation sidebar with `Header`/`Footer` avatars (`TModernAvatar`), primary `ActionButton`, sections, badges, and scroll or `TModernPopupMenu` overflow. |
| [TModernMainMenu](TModernMainMenu.md) | `ModernMainMenu` | `TMainMenu` descendant with theme-aware owner-drawn menu styling on Win32 and native menu bar integration on Cocoa/GTK/Qt. |
| [TModernPopupMenu](TModernPopupMenu.md) | `ModernPopupMenu` | Theme-aware `TPopupMenu` replacement with optional top command bar (`CommandBarCount`), cascading submenus, check/radio marks, scrolling, and Cocoa translucent material. |

### ModernControls Misc

| Component | Unit | Summary |
| --- | --- | --- |
| [TModernToast](TModernToast.md) | `ModernToast` | Non-visual toast notification controller displaying temporary themed `TModernAlert` banners in six form positions with optional actions, slide animation, and auto-close timer. |
| [TModernAvatar](TModernAvatar.md) | `ModernAvatar` | User/entity avatar graphic supporting photos, auto-generated initials, shape/size presets, and online/status presence badges. |

## Additional Project Documentation

- [ModernControls README](../README.md)
- [ModernControls Roadmap](../ROADMAP.md)
- [ModernControls Changelog](../changelog.md)
- [Palette Icons Guide](../icons/README.md)
- [UI Catalog](../../docs/ui-catalog.html) and [UI Implementation Guide](../../docs/ui-implementation.md)
