# ModernControls

![ModernControls banner](https://github.com/user-attachments/assets/99d84704-5a23-451e-bbdd-7bf6d8860dcd)

A modern, themeable, HiDPI-aware UI component library for **Lazarus / Free Pascal (LCL)** featuring **90 design-time and runtime components**, centralized light/dark theming, data-aware editors, rich text editing, and zero external library dependencies.

[![Lazarus](https://img.shields.io/badge/Lazarus-4.8%2B-blue)](https://www.lazarus-ide.org/)
[![Free Pascal](https://img.shields.io/badge/FPC-3.2.2%2B-blue)](https://www.freepascal.org/)
[![Components](https://img.shields.io/badge/Components-90-brightgreen)](docs/README.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](#license)

> [!NOTE]
> This package was **vibe coded** — built through iterative AI-assisted development guided by human design direction, incremental testing, and visual review. Please review the code and test thoroughly on your target platforms before using it in production.

---

## Highlights

- **90 registered components** organized across **12 Lazarus Component Palette tabs**, each with custom 24 / 36 / 48 px HiDPI palette icons and Object Inspector property editors.
- **Centralized theming with [`TModernThemeManager`](docs/TModernThemeManager.md):** 6 built-in themes (`Light`, `Dark`, `Xolmis Light`, `Xolmis Dark`, `Wheat Light`, `Wheat Dark`), custom theme support, semantic colors, surface elevation tiers, typography styles, and automatic fallback to local component colors when unbound.
- **HiDPI-first custom rendering:** Logical 96 DPI metrics scaled with the form's PPI (`Application.Scaled := True`), paired with antialiased vector glyphs, rounded corners, checkboxes, chevrons, badges, and gauges rasterized at the effective canvas scale factor (including Retina 2× canvases).
- **Portable pure-LCL architecture:** Depends only on standard `LCL`, `FCL`, and `IDEIntf` (design-time registration) — no Delphi dependencies, no third-party widgetset libraries required.
- **Complete data-aware suite:** 19 `TDataSource`/`TField`-bound controls (`TModernDBEdit`, `TModernDBNumberBox`, `TModernDBDateEdit`, `TModernDBTimeEdit`, `TModernDBMemo`, `TModernDBComboBox`, `TModernDBLookupComboBox`, `TModernDBCheckBox`, `TModernDBText`, `TModernDBEditButton`, `TModernDBDateTimeEdit`, `TModernDBListBox`, `TModernDBRating`, `TModernDBCalendar`, `TModernDBSwitch`, `TModernDBChipsEdit`, `TModernDBChipsPanel`, `TModernDBSliderEdit`, `TModernDBRadioGroup`).
- **Rich text & modern Unicode text input:**
  - [`TModernParchmentEdit`](docs/TModernParchmentEdit.md) and [`TModernParchmentToolbar`](docs/TModernParchmentToolbar.md) provide WYSIWYG rich-text editing with Fleather / Parchment Delta JSON (`AsJSON`) interchange.
  - [`TModernEdit`](docs/TModernEdit.md) implements Unicode 17.0.0 UAX #29 extended grapheme cluster boundaries for cursor movement, selection, and deletion.
- **LCL streaming & Designer safe:** Clean split between runtime units and design-time registration (`moderncontrolsreg.pp`), with `BorderSpacing`, `Constraints`, and `.lfm`-safe defaults across visual controls.

---

## Requirements & Platform Support

- **Free Pascal:** 3.2.2 or newer (`{$mode objfpc}{$H+}`)
- **Lazarus:** 4.8 or newer
- **Required packages:** `LCL`, `FCL`, `IDEIntf`

| Platform / Widgetset | Build Status | Notes |
| --- | --- | --- |
| **macOS (arm64 / Cocoa)** | Compiled & tested | Automated model, streaming, and bitmap HiDPI tests (1× / 2×) actively run here; interactive window acceptance ongoing for recent controls. |
| **Windows (Win64 / Win32)** | Compiled | Package and demos compiled on Win64; interactive HiDPI and Designer validation ongoing for recent controls. |
| **Linux (GTK2 / GTK3 / Qt5 / Qt6)** | Not yet validated | Code uses portable LCL APIs, but Linux widgetsets have not been formally tested yet. |

---

## Installation

### From Lazarus IDE

1. Clone or download this repository.
2. In Lazarus, choose **Package → Open Package File (.lpk)…** and select [`moderncontrols.lpk`](moderncontrols.lpk).
3. Click **Compile** to build the package.
4. Click **Use → Install** and confirm rebuilding the Lazarus IDE.
5. After the IDE restarts, 12 **ModernControls*** tabs will appear on the Component Palette.

### From Command Line (`lazbuild`)

```bash
lazbuild moderncontrols.lpk
```

> **Tip for HiDPI applications:** Enable LCL scaling in your application project (**Project Options → Application → Use LCL scaling (HiDPI)**, which sets `Application.Scaled := True`).

---

## Quick Start

Drop a [`TModernThemeManager`](docs/TModernThemeManager.md) onto your form (or data module) and link any ModernControls component via its `ThemeManager` property in the Object Inspector or in code:

```pascal
uses
  Graphics, Controls, ModernThemeManager, ModernEdit, ModernBitButton, ModernAlert;

procedure TMainForm.SetupUI;
var
  OceanTheme: TModernTheme;
begin
  // Switch between built-in palettes at runtime
  ModernThemeManager1.ActiveTheme := 'Dark';

  // Or register a custom theme
  OceanTheme := ModernThemeManager1.Themes.Add;
  OceanTheme.Name := 'Ocean';
  OceanTheme.SurfaceColor := RGBToColor(20, 65, 89);
  OceanTheme.TextColor := clWhite;
  OceanTheme.AccentColor := RGBToColor(56, 189, 248);

  // Bind controls to the shared theme manager
  NameEdit.ThemeManager := ModernThemeManager1;
  NameEdit.EditLabel.Caption := 'Full name';
  NameEdit.ShowLabel := True;
  NameEdit.TextHint := 'Enter your name...';

  SaveButton.ThemeManager := ModernThemeManager1;
  SaveButton.Caption := '&Save';
  SaveButton.Primary := True;
  SaveButton.Default := True;
  SaveButton.ModalResult := mrOK;

  StatusAlert.ThemeManager := ModernThemeManager1;
  StatusAlert.Kind := makInfo;
  StatusAlert.Title := 'Ready';
  StatusAlert.Caption := 'Theme changes apply automatically to all bound controls.';
  StatusAlert.Closable := True;

  // Apply the custom theme across every bound control
  ModernThemeManager1.ActiveTheme := 'Ocean';
end;
```

Unbinding a control (`Control.ThemeManager := nil`) or clearing `ActiveTheme := ''` restores each control's local color and font properties.

---

## Component Catalog (90 Components)

Full per-component API documentation — including properties, defaults, methods, events, HiDPI details, and Pascal examples — is available in [`docs/README.md`](docs/README.md).

| Palette Tab | Count | Components |
| --- | ---: | --- |
| **ModernControls** | 1 | [`TModernThemeManager`](docs/TModernThemeManager.md) |
| **ModernControls Buttons** | 8 | [`TModernButton`](docs/TModernButton.md), [`TModernBitButton`](docs/TModernBitButton.md), [`TModernCommandButton`](docs/TModernCommandButton.md), [`TModernButtonPanel`](docs/TModernButtonPanel.md), [`TModernSplitButton`](docs/TModernSplitButton.md), [`TModernButtonGroup`](docs/TModernButtonGroup.md), [`TModernColorButton`](docs/TModernColorButton.md), [`TModernToggleButton`](docs/TModernToggleButton.md) |
| **ModernControls Labels** | 4 | [`TModernLabel`](docs/TModernLabel.md), [`TModernHyperlink`](docs/TModernHyperlink.md), [`TModernBadge`](docs/TModernBadge.md), [`TModernChip`](docs/TModernChip.md) |
| **ModernControls Edits** | 15 | [`TModernEdit`](docs/TModernEdit.md), [`TModernEditButton`](docs/TModernEditButton.md), [`TModernSearchBox`](docs/TModernSearchBox.md), [`TModernMaskEdit`](docs/TModernMaskEdit.md), [`TModernNumberBox`](docs/TModernNumberBox.md), [`TModernCalendar`](docs/TModernCalendar.md), [`TModernDateEdit`](docs/TModernDateEdit.md), [`TModernTimeEdit`](docs/TModernTimeEdit.md), [`TModernMemo`](docs/TModernMemo.md), [`TModernChipsEdit`](docs/TModernChipsEdit.md), [`TModernParchmentEdit`](docs/TModernParchmentEdit.md), [`TModernSliderEdit`](docs/TModernSliderEdit.md), [`TModernFileNameEdit`](docs/TModernFileNameEdit.md), [`TModernDirectoryEdit`](docs/TModernDirectoryEdit.md), [`TModernDateTimeEdit`](docs/TModernDateTimeEdit.md) |
| **ModernControls Data-aware** | 19 | [`TModernDBEdit`](docs/TModernDBEdit.md), [`TModernDBEditButton`](docs/TModernDBEditButton.md), [`TModernDBNumberBox`](docs/TModernDBNumberBox.md), [`TModernDBDateEdit`](docs/TModernDBDateEdit.md), [`TModernDBTimeEdit`](docs/TModernDBTimeEdit.md), [`TModernDBMemo`](docs/TModernDBMemo.md), [`TModernDBComboBox`](docs/TModernDBComboBox.md), [`TModernDBText`](docs/TModernDBText.md), [`TModernDBCheckBox`](docs/TModernDBCheckBox.md), [`TModernDBLookupComboBox`](docs/TModernDBLookupComboBox.md), [`TModernDBDateTimeEdit`](docs/TModernDBDateTimeEdit.md), [`TModernDBListBox`](docs/TModernDBListBox.md), [`TModernDBRating`](docs/TModernDBRating.md), [`TModernDBCalendar`](docs/TModernDBCalendar.md), [`TModernDBSwitch`](docs/TModernDBSwitch.md), [`TModernDBChipsEdit`](docs/TModernDBChipsEdit.md), [`TModernDBChipsPanel`](docs/TModernDBChipsPanel.md), [`TModernDBSliderEdit`](docs/TModernDBSliderEdit.md), [`TModernDBRadioGroup`](docs/TModernDBRadioGroup.md) |
| **ModernControls Choices** | 6 | [`TModernCheckBox`](docs/TModernCheckBox.md), [`TModernCheckGroup`](docs/TModernCheckGroup.md), [`TModernRadioButton`](docs/TModernRadioButton.md), [`TModernRadioGroup`](docs/TModernRadioGroup.md), [`TModernSwitch`](docs/TModernSwitch.md), [`TModernRating`](docs/TModernRating.md) |
| **ModernControls Lists** | 8 | [`TModernComboBox`](docs/TModernComboBox.md), [`TModernComboBoxEx`](docs/TModernComboBoxEx.md), [`TModernColorBox`](docs/TModernColorBox.md), [`TModernColorGrid`](docs/TModernColorGrid.md), [`TModernListBox`](docs/TModernListBox.md), [`TModernCheckList`](docs/TModernCheckList.md), [`TModernTreeView`](docs/TModernTreeView.md), [`TModernChipsPanel`](docs/TModernChipsPanel.md) |
| **ModernControls Gauges** | 5 | [`TModernProgressBar`](docs/TModernProgressBar.md), [`TModernProgressRing`](docs/TModernProgressRing.md), [`TModernSegmentedGauge`](docs/TModernSegmentedGauge.md), [`TModernCalendarHeatmap`](docs/TModernCalendarHeatmap.md), [`TModernHeatmapBar`](docs/TModernHeatmapBar.md) |
| **ModernControls Bars** | 8 | [`TModernSlider`](docs/TModernSlider.md), [`TModernScrollBar`](docs/TModernScrollBar.md), [`TModernBreadcrumb`](docs/TModernBreadcrumb.md), [`TModernDivider`](docs/TModernDivider.md), [`TModernTimeline`](docs/TModernTimeline.md), [`TModernStepper`](docs/TModernStepper.md), [`TModernStatusBar`](docs/TModernStatusBar.md), [`TModernParchmentToolbar`](docs/TModernParchmentToolbar.md) |
| **ModernControls Containers** | 11 | [`TModernScrollBox`](docs/TModernScrollBox.md), [`TModernTabs`](docs/TModernTabs.md), [`TModernPageControl`](docs/TModernPageControl.md), [`TModernPanel`](docs/TModernPanel.md), [`TModernCard`](docs/TModernCard.md), [`TModernStatBox`](docs/TModernStatBox.md), [`TModernAlert`](docs/TModernAlert.md), [`TModernTDINotebook`](docs/TModernTDINotebook.md), [`TModernGroupBox`](docs/TModernGroupBox.md), [`TModernExpandPanel`](docs/TModernExpandPanel.md), [`TModernSplitter`](docs/TModernSplitter.md) |
| **ModernControls Menus** | 3 | [`TModernNavDrawer`](docs/TModernNavDrawer.md), [`TModernPopupMenu`](docs/TModernPopupMenu.md), [`TModernMainMenu`](docs/TModernMainMenu.md) |
| **ModernControls Misc** | 2 | [`TModernAvatar`](docs/TModernAvatar.md), [`TModernToast`](docs/TModernToast.md) |

---

## Built-In Themes

`TModernThemeManager` ships with six ready-to-use palettes editable in the Object Inspector:

- **`Light`** *(default)* and **`Dark`** — neutral OS-style palettes.
- **`Xolmis Light`** and **`Xolmis Dark`** — warm rose-accented editorial palettes.
- **`Wheat Light`** and **`Wheat Dark`** — warm wheat/field-inspired palettes.

Each `TModernTheme` exposes surface elevation colors (`CanvasColor`, `SurfaceColor`, `TopSurfaceColor`, `BottomSurfaceColor`, `WindowColor`), semantic palette colors (`PrimaryColor`, `SecondaryColor`, `TertiaryColor`, `InfoColor`, `SuccessColor`, `WarningColor`, `ErrorColor`, plus matching `*TextColor` foregrounds), interaction tokens (`AccentColor`, `AccentTextColor`, `FocusColor`, `HoverColor`, `SelectionColor`, `ButtonColor`, `BorderColor`, `DividerColor`), and eight semantic `TFont` styles (`DisplayFont`, `TitleFont`, `SubtitleFont`, `SectionFont`, `BodyFont`, `LegendFont`, `NumberFont`, `KpiValueFont`).

---

## Demo Applications

Two IDE-designed Lazarus demo projects are included under [`Demo/`](Demo/README.md):

- **[`Demo/ModernControlsDemo.lpi`](Demo/ModernControlsDemo.lpi):** Full interactive showcase covering buttons, editors, data-aware fields (backed by in-memory datasets), composite controls, selectors, tree/check lists, gauges & heatmaps, bars, containers, TDI notebook, menus, and live theme switching.
- **[`Demo/ModernEditDemo.lpi`](Demo/ModernEditDemo.lpi):** Focused playground for `TModernEdit` (including Unicode grapheme testing), `TModernComboBoxEx`, badges, and button groups.

Open either `.lpi` project in Lazarus after compiling `moderncontrols.lpk` and press **Run (F9)**.

---

## Documentation & Repository Layout

- **[`docs/README.md`](docs/README.md)** — API index and individual component guides.
- **[`icons/README.md`](icons/README.md)** — Palette icon resources (24 / 36 / 48 px) and generation notes.
- **[`unicode/README.md`](unicode/README.md)** — Unicode 17.0.0 UAX #29 grapheme cluster table details and regeneration script.
- **[`changelog.md`](changelog.md)** — Project change history (Keep a Changelog format).
- **[`ROADMAP.md`](ROADMAP.md)** — Incremental roadmap and platform validation status.

```text
ModernControls/
├── moderncontrols.lpk          # Lazarus runtime + design-time package
├── moderncontrolsreg.pp        # Component Palette & Object Inspector registration
├── Modern*.pas                 # Runtime component units
├── docs/                       # Per-component API documentation
├── Demo/                       # Lazarus demo applications (.lpi / .lfm / .pp)
├── icons/                      # HiDPI palette icon PNGs & compiled .res files
├── tests/                      # Automated unit, streaming, and bitmap tests
├── unicode/                    # Unicode 17.0.0 grapheme tables & Unicode license
└── tools/                      # Helper scripts (grapheme table generator)
```

---

## Current Status & Known Limitations

ModernControls is under active development (preview stage):

- **Vibe-coded development:** This package was **vibe coded** with AI assistance and human supervision. While backed by automated unit, streaming, and bitmap rendering tests, you should inspect and validate components in your own target environments before production use.
- **Interactive platform validation:** Automated model, streaming, and bitmap rendering tests run regularly on macOS arm64/Cocoa, and packages/demos compile on Win64; full interactive window, Designer, and physical HiDPI validation across Windows and macOS is still in progress for recent increments, and Linux GTK/Qt widgetsets have not yet been validated.
- **`TModernEdit` advanced text input:** Unicode 17.0.0 grapheme boundaries are implemented for navigation, selection, and deletion, and Win32 IME/emoji bridges exist, but full cross-platform IME composition, complex script shaping, BiDi/RTL text layout, and screen-reader accessibility remain in progress.
- **Standalone package:** `ModernControls` does not require `ModernGrids`. If you also want a matching custom-drawn data grid, see the companion **ModernGrids** package.

---

## Contributing

Contributions, bug reports, and platform test reports (especially for Windows Win32/Win64 and Linux GTK/Qt) are welcome:

1. Maintain compatibility with **Free Pascal 3.2.2+** and **Lazarus 4.8+** using `{$mode objfpc}{$H+}` and portable LCL APIs.
2. Keep runtime units free of design-time (`IDEIntf`) dependencies; place IDE registration and property editors in `moderncontrolsreg.pp`.
3. Preserve `.lfm` streaming compatibility for published properties and defaults, and scale custom drawing metrics for HiDPI.
4. Use English for component UI strings, identifiers, code comments, and API documentation.
5. Update the corresponding component doc in `docs/` and record user-visible changes in `changelog.md`.

---

## License

ModernControls is licensed under the **MIT License**. See the `LICENSE` file in the repository root for details.

### Third-Party Notices

- The Unicode 17.0.0 grapheme cluster tables (`unicode/grapheme_tables.inc`) and conformance test data (`tests/unicode/GraphemeBreakTest-17.0.0.txt`) are derived from Unicode Character Database files and distributed under the **Unicode License V3** — see [`unicode/LICENSE.txt`](unicode/LICENSE.txt).
