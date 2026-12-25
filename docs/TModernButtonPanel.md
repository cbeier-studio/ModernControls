# TModernButtonPanel

A dialog and wizard action bar panel hosting up to six standard `TModernBitButton` subcomponents (`OK`, `Cancel`, `Close`, `Help`, `Previous`, `Next`) with configurable button ordering, uniform button width, theme propagation, and an optional divider border.

| Attribute | Value |
| --- | --- |
| **Unit** | `ModernButtonPanel` ([`ModernButtonPanel.pas`](../ModernButtonPanel.pas)) |
| **Palette** | `ModernControls Buttons` |
| **Inherits from** | [TModernPanel](TModernPanel.md) `-> TCustomPanel -> TCustomControl -> TWinControl -> TControl -> TComponent -> TPersistent -> TObject` |
| **Theme support** | Yes (`ThemeManager` inherited from `TModernPanel` and automatically propagated to all 6 child `TModernBitButton` instances) |
| **HiDPI** | Scales inner padding (`8`), inter-button gap (`8`), `ButtonWidth`, and `Border.Width` via `Scale96ToFont`; child buttons inherit full HiDPI scaling |

## Overview

- Pre-creates six owned subcomponent buttons (`CancelButton`, `CloseButton`, `HelpButton`, `OKButton`, `NextButton`, `PreviousButton`) with standard localized captions and modal results (`mrCancel`, `mrClose`, `mrOK` for Cancel, Close, and OK).
- Places `HelpButton` on the leading (left) edge (`TabOrder = 0`) and right-aligns the remaining visible buttons in the sequence chosen by `ButtonOrder`, automatically assigning matching `TabOrder` values.
- Automatically configures `Default := True` on the button identified by `DefaultButton` (when visible in `ShowButtons`) and sets `CancelButton.Cancel := mpbCancel in ShowButtons`.
- Draws a single-edge divider rule (`Border`, `BorderPosition`, default `mbpbAbove`) whose color defaults to `Palette.EffectiveDividerColor` (or `clBtnShadow` when unthemed).
- Visible buttons share the tallest button height. Automatic widths still follow each button's content.
- Propagates `ThemeManager`, `Images`, `ImagesWidth`, `ShowGlyphs`, and `ButtonWidth` to all six child buttons.

## Types and Enumerations

### `TModernPanelButton` and `TModernPanelButtons`

```pascal
TModernPanelButton = (mpbNone, mpbCancel, mpbClose, mpbHelp, mpbOK, mpbNext, mpbPrevious);
TModernPanelButtons = set of TModernPanelButton;
```

Identifies individual dialog button roles (or `mpbNone` for no default button). `mpbNone` is automatically excluded from `ShowButtons` and `ShowGlyphs`.

### `TModernButtonPanelBorderPosition`

```pascal
TModernButtonPanelBorderPosition = (mbpbNone, mbpbAbove, mbpbBelow, mbpbLeft, mbpbRight);
```

Selects which edge of the panel draws the `Border` divider line (and reserves client space for it).

### `TModernButtonPanelOrder`

```pascal
TModernButtonPanelOrder = (
  mbpoOKCancelClose,
  mbpoCloseCancelOK,
  mbpoCancelOKClose,
  mbpoCloseOKCancel
);

const
  ModernButtonPanelDefaultOrder = mbpoCloseCancelOK;
```

Left-to-right ordering of the right-aligned button group (`HelpButton` is always placed on the left):
- `mbpoOKCancelClose`: `Previous`, `Next`, `OK`, `Cancel`, `Close`
- `mbpoCloseCancelOK` *(default)*: `Previous`, `Next`, `Close`, `Cancel`, `OK`
- `mbpoCancelOKClose`: `Previous`, `Next`, `Cancel`, `OK`, `Close`
- `mbpoCloseOKCancel`: `Previous`, `Next`, `Close`, `OK`, `Cancel`

## Published Properties

Inherits published properties from `TModernPanel` (including `ThemeManager`, `Tone`, `Color`, `Surface` properties, `BorderSpacing`, `Constraints`, `Anchors`, `Enabled`, `Font`, `Visible`, etc.), with the following overrides and newly introduced properties:

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `Align` | `TAlign` | `alBottom` | Overridden default aligning the button bar to the bottom of a dialog. |
| `AutoSize` | `Boolean` | `True` | Overridden default sizing the panel height/width to fit its visible buttons and padding. |
| `RoundedCorners` | `Boolean` | `False` | Overridden default disabling rounded outer corners for edge-to-edge dialog bars. |
| `ShowBorder` | `Boolean` | `False` | Overridden default disabling the full-box `TModernPanel` border in favor of `Border`/`BorderPosition`. |
| `Border` | `TPen` | `Color = clDefault`, `Width = 1` | Divider pen painted along `BorderPosition`. `clDefault` resolves to `Palette.EffectiveDividerColor` (or `clBtnShadow` unthemed). |
| `BorderPosition` | `TModernButtonPanelBorderPosition` | `mbpbAbove` | Edge where the divider border is drawn (`mbpbNone` hides it). |
| `ShowButtons` | `TModernPanelButtons` | `[mpbCancel, mpbOK]` | Set of buttons currently visible in the panel. |
| `ShowGlyphs` | `TModernPanelButtons` | `[mpbCancel..mpbPrevious]` | Set of buttons permitted to display images (`ShowImage` on each child button). |
| `ButtonOrder` | `TModernButtonPanelOrder` | `mbpoCloseCancelOK` | Arrangement and tab order of the right-aligned dialog buttons. |
| `ButtonWidth` | `Integer` | `0` | Uniform 96-DPI width applied to all buttons; `0` lets each button `AutoSize` to its own content. |
| `DefaultButton` | `TModernPanelButton` | `mpbOK` | Role whose button receives `Default := True` when included in `ShowButtons` (`mpbNone` sets no default button). |
| `Images` | `TCustomImageList` | `nil` | Shared image list propagated to all six child buttons. |
| `ImagesWidth` | `Integer` | `0` | Shared 96-DPI image width propagated to all six child buttons' `ImageWidth`. |
| `OKButton` | `TModernBitButton` *(subcomponent)* | `Caption = rsMbOK`, `ModalResult = mrOK` | Direct access to customize the OK button (`Primary`, `Tone`, `ImageIndex`, `Caption`, etc.). |
| `CancelButton` | `TModernBitButton` *(subcomponent)* | `Caption = rsMbCancel`, `ModalResult = mrCancel` | Direct access to customize the Cancel button. |
| `CloseButton` | `TModernBitButton` *(subcomponent)* | `Caption = rsMbClose`, `ModalResult = mrClose` | Direct access to customize the Close button. |
| `HelpButton` | `TModernBitButton` *(subcomponent)* | `Caption = rsMbHelp` | Direct access to customize the left-aligned Help button. |
| `NextButton` | `TModernBitButton` *(subcomponent)* | `Caption = '&Next'` | Direct access to customize the wizard Next button. |
| `PreviousButton` | `TModernBitButton` *(subcomponent)* | `Caption = '&Previous'` | Direct access to customize the wizard Previous button. |

## Public Properties and Methods

| Member | Signature | Description |
| --- | --- | --- |
| `Create` | `constructor Create(AOwner: TComponent); override;` | Creates the panel, configures the divider `Border`, initializes all six `TModernBitButton` subcomponents, and applies default layout/order. |
| `Destroy` | `destructor Destroy; override;` | Frees `Border` and owned subcomponents. |

## Events

All six button click events are published convenience aliases forwarding directly to the corresponding subcomponent button's `OnClick` property (declared `stored False` so handlers serialize once on the subcomponent button):

| Event | Type | Description |
| --- | --- | --- |
| `OnOKButtonClick` | `TNotifyEvent` | Alias for `OKButton.OnClick`. |
| `OnCancelButtonClick` | `TNotifyEvent` | Alias for `CancelButton.OnClick`. |
| `OnCloseButtonClick` | `TNotifyEvent` | Alias for `CloseButton.OnClick`. |
| `OnHelpButtonClick` | `TNotifyEvent` | Alias for `HelpButton.OnClick`. |
| `OnNextButtonClick` | `TNotifyEvent` | Alias for `NextButton.OnClick`. |
| `OnPreviousButtonClick` | `TNotifyEvent` | Alias for `PreviousButton.OnClick`. |

## Usage Example

```pascal
var
  Bar: TModernButtonPanel;
begin
  Bar := TModernButtonPanel.Create(Self);
  Bar.Parent := Self;
  Bar.ThemeManager := ThemeManager1;
  Bar.ShowButtons := [mpbHelp, mpbCancel, mpbOK];
  Bar.ButtonOrder := mbpoCloseCancelOK;
  Bar.ButtonWidth := 96;
  Bar.OKButton.Primary := True;
  Bar.OnHelpButtonClick := @HandleHelpClick;
end;
```

## Design-Time and Notes

- **Subcomponent streaming**: The six buttons are marked `SetSubComponent(True)` and excluded from `GetChildren` when `Root = Self` so they stream cleanly as sub-properties (`OKButton.Caption`, `OKButton.Primary`, etc.) in `.lfm` files rather than as separate child declarations.
- **Design-time selection**: `csOwnedChildrenNotSelectable` is enabled so clicking the panel selects `TModernButtonPanel` in the form designer, while individual buttons remain configurable via the Object Inspector sub-properties.
- **Reparenting safety**: `SetParent` clears `Default`/`Cancel` roles before moving to a new parent and reapplies them afterward so parent form `DefaultControl`/`CancelControl` references stay consistent.

## See Also

- [TModernBitButton](TModernBitButton.md)
- [TModernButton](TModernButton.md)
- [TModernThemeManager](TModernThemeManager.md)
- [ModernControls Component Index](README.md)
