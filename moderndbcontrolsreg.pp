unit moderndbcontrolsreg;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, TypInfo, Controls, Graphics, ImgList, ComponentEditors, PropEdits, GraphPropEdits, DBPropEdits, StdCtrls,
  ModernDBEdit, ModernDBEditButton, ModernDBNumberBox, ModernDBDateEdit, ModernDBTimeEdit,
  ModernDBMemo, ModernDBComboBox, ModernDBText, ModernDBCheckBox, ModernDBLookupComboBox,
  ModernDBDateTimeEdit, ModernDBListBox, ModernDBRating, ModernDBCalendar,
  ModernDBSwitch, ModernDBChipsEdit, ModernDBChipsPanel,
  ModernDBSliderEdit, ModernDBRadioGroup;

procedure Register;

implementation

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

procedure Register;
begin
  RegisterPropertyEditor(TypeInfo(string), TModernDBLookupComboBox, 'KeyField', TLookupFieldProperty);
  RegisterPropertyEditor(TypeInfo(string), TModernDBLookupComboBox, 'ListField', TLookupFieldProperty);
  RegisterPropertyEditor(TypeInfo(TStrings), TModernDBLookupComboBox, 'Items', THiddenPropertyEditor);
  RegisterPropertyEditor(TypeInfo(TComboBoxStyle), TModernDBLookupComboBox, 'Style', THiddenPropertyEditor);
  RegisterPropertyEditor(TypeInfo(Boolean), TModernDBLookupComboBox, 'Sorted', THiddenPropertyEditor);

  RegisterComponents('ModernControls Data-aware', [
    TModernDBEdit, TModernDBEditButton, TModernDBNumberBox, TModernDBDateEdit,
    TModernDBTimeEdit, TModernDBMemo, TModernDBComboBox, TModernDBText,
    TModernDBCheckBox, TModernDBLookupComboBox,
    TModernDBDateTimeEdit, TModernDBListBox, TModernDBRating, TModernDBCalendar,
    TModernDBSwitch, TModernDBChipsEdit, TModernDBChipsPanel,
    TModernDBSliderEdit, TModernDBRadioGroup]);
end;

end.

