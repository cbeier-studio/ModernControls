program ModernComponentsRegressionTest;
{$mode objfpc}{$H+}
uses Interfaces, Forms, Classes, Controls, Types, SysUtils, LCLType, StdCtrls, Menus,
  ModernMaskEdit, ModernSearchBox, ModernStatusBar, ModernTabs,
  ModernCheckList, ModernComboBoxEx, ComboEx;
type
  TPopupProbe = class(TPopupMenu)
  public
    Opened: Boolean;
    procedure PopUp(X, Y: Integer); override;
  end;
  TBar = class(TModernStatusBar)
    procedure TestClick(X: Integer);
  end;
  TSearch = class(TModernSearchBox)
    procedure EnterQuery(const Query: string);
  end;
  TTabAccess = class(TModernTabs)
    procedure Drag(FromX, ToX: Integer);
  end;
  TObserver = class
    Last: TModernStatusPanel;
    procedure Click(Sender: TObject; Panel: TModernStatusPanel);
  end;
  TComboAccess = class(TModernComboBoxEx)
    function Complete(const Prefix: string): string;
  end;
procedure TPopupProbe.PopUp(X, Y: Integer);
begin
  Opened := True;
end;
procedure TBar.TestClick(X: Integer);
begin
  MouseDown(mbLeft, [], X, 10);
  MouseUp(mbLeft, [], X, 10);
end;
procedure TSearch.EnterQuery(const Query: string);
var Key: Word;
begin
  Text := Query;
  Key := VK_RETURN;
  KeyDown(Key, []);
end;
procedure TTabAccess.Drag(FromX, ToX: Integer);
begin
  MouseDown(mbLeft, [], FromX, 12);
  MouseMove([ssLeft], ToX, 12);
  MouseUp(mbLeft, [], ToX, 12);
end;
procedure TObserver.Click(Sender: TObject; Panel: TModernStatusPanel);
begin
  Last := Panel;
end;
function TComboAccess.Complete(const Prefix: string): string;
var Source: string;
begin
  Result := Prefix;
  Source := Prefix;
  CompleteTyping(Source, Result, Length(Prefix));
end;
procedure Check(Condition: Boolean; const Failure: string);
begin
  if not Condition then raise Exception.Create(Failure);
end;
type
  TSearchFocusForm = class(TForm)
  public
    procedure AfterConstruction; override;
    procedure FocusForTest(Control: TWinControl);
  end;
  TSearchFocusProbe = class(TModernSearchBox)
  public
    function Focused: Boolean; override;
    function CanFocus: Boolean; override;
    procedure SetFocus; override;
  end;
  TSearchFocusObserver = class
    Host: TSearchFocusForm;
    Other: TWinControl;
    procedure Change(Sender: TObject);
  end;
procedure TSearchFocusForm.AfterConstruction;
begin
  // The test exercises LCL focus bookkeeping without opening a native window.
end;
procedure TSearchFocusForm.FocusForTest(Control: TWinControl);
begin
  SetFocusedControl(Control);
end;
function TSearchFocusProbe.Focused: Boolean;
begin
  Result := GetParentForm(Self).ActiveControl = Self;
end;
function TSearchFocusProbe.CanFocus: Boolean;
begin
  Result := Enabled;
end;
procedure TSearchFocusProbe.SetFocus;
begin
  TSearchFocusForm(GetParentForm(Self)).FocusForTest(Self);
end;
procedure TSearchFocusObserver.Change(Sender: TObject);
begin
  Host.FocusForTest(Other);
end;

procedure TestSearchFocusAfterChange;
var
  Host: TSearchFocusForm;
  Search: TSearchFocusProbe;
  Observer: TSearchFocusObserver;
begin
  Host := TSearchFocusForm.CreateNew(nil);
  Observer := TSearchFocusObserver.Create;
  try
    Observer.Host := Host;
    Observer.Other := TCustomControl.Create(Host);
    Observer.Other.Parent := Host;
    Search := TSearchFocusProbe.Create(Host);
    Search.Parent := Host;
    Search.Text := 'old query';
    Search.AutoSelect := True;
    Search.SetFocus;
    Search.SelStart := 2;
    Search.OnChange := @Observer.Change;
    Search.Text := 'new query';
    Check(Search.Focused and Search.AutoSelect and (Search.SelStart = 2) and
      (Search.SelLength = 0), 'SearchBox restores focus without selecting the query');
  finally
    Observer.Free;
    Host.Free;
  end;
end;

procedure TestComponents;
var
  Root: TCustomControl;
  Mask: TModernMaskEdit;
  Search: TSearch;
  Bar: TBar;
  Fixed, First, Second, EndPanel: TModernStatusPanel;
  Observer: TObserver;
  Tabs: TTabAccess;
  List: TModernCheckList;
  Combo: TComboAccess;
  TextValue: string;
  Popup: TPopupProbe;
begin
  Root := TCustomControl.Create(nil);
  Observer := TObserver.Create;
  try
    Mask := TModernMaskEdit.Create(Root);
    Mask.Parent := Root;
    Mask.EditMask := '00-00;0;#';
    Check((Mask.BlankChar = '#') and not Mask.SaveLiterals, 'load mask settings');
    Mask.BlankChar := '_';
    Mask.SaveLiterals := True;
    Check(Mask.EditMask = '00-00;1;_', 'write mask settings');
    Mask.EditMask := '00-00';
    Mask.SaveLiterals := False;
    Check(Mask.TryFormatValue('12-34', TextValue) and (TextValue = '1234'), 'suffixless mask');

    Search := TSearch.Create(Root);
    Search.Parent := Root;
    Popup := TPopupProbe.Create(Root);
    Search.ButtonDropDownMenu := Popup;
    Search.Button.Click;
    Check(Popup.Opened and (Popup.PopupComponent = Search.Button), 'action button opens the assigned menu');
    Popup.Free;
    Check(Search.ButtonDropDownMenu = nil, 'removed menu clears the button reference');
    Search.ClearHint := 'Clear query';
    Check(Search.ClearHint = 'Clear query', 'clear button hint is configurable');
    Search.HistoryMax := 2;
    Search.EnterQuery('one');
    Search.EnterQuery('two');
    Search.EnterQuery('three');
    Search.EnterQuery('two');
    Check((Search.History.Count = 2) and (Search.History[0] = 'two') and
      (Search.History[1] = 'three'), 'recent search history');

    Bar := TBar.Create(Root);
    Bar.Parent := Root;
    Bar.SetBounds(0, 0, 400, 28);
    Bar.OnPanelClick := @Observer.Click;
    Fixed := Bar.Panels.Add;
    Fixed.Width := 70;
    First := Bar.Panels.Add;
    First.Spring := True;
    First.MaxWidth := 60;
    Second := Bar.Panels.Add;
    Second.Spring := True;
    EndPanel := Bar.Panels.Add;
    EndPanel.Width := 50;
    Bar.TestClick(120);
    Check(Observer.Last = First, 'first spring is bounded');
    Bar.TestClick(135);
    Check(Observer.Last = Second, 'second spring receives remaining width');
    Bar.TestClick(360);
    Check(Observer.Last = EndPanel, 'trailing fixed panel moves to right');
    Bar.SizeGrip := True;
    Observer.Last := nil;
    Bar.TestClick(398);
    Check(Observer.Last = nil, 'grip reserved outside panel hit tests');

    Tabs := TTabAccess.Create(Root);
    Tabs.Parent := Root;
    Tabs.SetBounds(0, 0, 300, 32);
    Tabs.Tabs.Add.Caption := 'First';
    Tabs.Tabs.Add.Caption := 'Second';
    Tabs.Tabs.Add.Caption := 'Third';
    Tabs.MaxTabWidth := 60;
    Tabs.Options := Tabs.Options + [mtoDragReorder];
    Tabs.Drag(20, 85);
    Check((Tabs.Tabs[1].Caption = 'First') and (Tabs.TabIndex = 1), 'drag and selection follow tab');

    Tabs.FirstTab;
    Check(Tabs.TabIndex = 0, 'first tab selects index zero');
    Tabs.LastTab;
    Check(Tabs.TabIndex = 2, 'last tab selects the final index');

    List := TModernCheckList.Create(Root);
    List.Parent := Root;
    List.Items.Add('A');
    List.Items.Add('B');
    List.ItemIndex := 0;
    Check(List.GetSelectedText = 'A', 'selected text uses the current item');
    List.Checked[0] := True;
    List.Checked[1] := True;
    List.ItemEnabled[1] := False;
    List.UncheckAll;
    Check(List.CheckedCount = 0, 'uncheck all includes disabled items');

    Combo := TComboAccess.Create(Root);
    Combo.Parent := Root;
    Combo.Style := csDropDown;
    Combo.ItemsEx.AddItem('Alpha');
    Check(Combo.Complete('Al') = 'Alpha', 'default autoappend');
    Combo.StyleEx := [csExCaseSensitive];
    Check(Combo.Complete('al') = 'al', 'case-sensitive matching');
    Combo.AutoCompleteOptions := [];
    Check(Combo.Complete('Al') = 'Al', 'autoappend can be disabled');
    WriteLn('PASS component regressions');
  finally
    Observer.Free;
    Root.Free;
  end;
end;

begin
  Application.Initialize;
  try
    TestSearchFocusAfterChange;
    TestComponents;
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      DumpExceptionBackTrace(StdErr);
      Halt(1);
    end;
  end;
end.
