program ModernEditModelTest;
{$mode objfpc}{$H+}
{$R ../icons/modernedit_palette.res}
uses
  Interfaces, Classes, SysUtils, Controls, Graphics, StdCtrls, LCLType, Menus, WSLCLClasses, WSMenus, Translations, ModernEdit;
type
  TTestEdit = class(TModernEdit)
  public
    TestTick: QWord;
    MeasureCalls: Integer;
    function MeasureTextPrefix(const AText: string; ACount: Integer): Integer; override;
    function ProbeWidth(ACount: Integer): Integer;
    function HitText(X: Integer): Integer;
    procedure SetHovered(AValue: Boolean);
    function StateColor: TColor;
    function StateTextColor: TColor;
    function EditTick: QWord; override;
    function GetDefaultColor(const DefaultColorType: TDefaultColorType): TColor; override;
    function ResolvedCaretColor: TColor;
    procedure SelectWord;
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure TypeText(const S: TUTF8Char);
    function DisplayedText: string;
    function EditPopup: TPopupMenu;
  end;
  TObserver = class
    Count, ValidationMode: Integer;
    InnerRejected: Boolean;
    procedure Validate(Sender: TObject; var AValue: string;
      var Accept: Boolean; var ErrorMessage: string);
    procedure Changed(Sender: TObject);
  end;
function TTestEdit.MeasureTextPrefix(const AText: string; ACount: Integer): Integer;
begin Inc(MeasureCalls); Result := ACount * 10; end;
function TTestEdit.HitText(X: Integer): Integer;
begin Result := TextPositionAt(X); end;
function TTestEdit.ProbeWidth(ACount: Integer): Integer;
begin Result := PrefixWidth(ACount); end;
procedure TTestEdit.SetHovered(AValue: Boolean);
begin if AValue then MouseEnter else MouseLeave; end;
function TTestEdit.StateColor: TColor;
begin Result := EffectiveBackgroundColor; end;
function TTestEdit.StateTextColor: TColor;
begin Result := EffectiveTextColor; end;
function TTestEdit.GetDefaultColor(const DefaultColorType: TDefaultColorType): TColor;
begin
  { Deterministic font default without native widget handles. }
  if DefaultColorType = dctFont then Result := clBlack else Result := clWhite;
end;
function TTestEdit.ResolvedCaretColor: TColor;
begin Result := GetEffectiveCaretColor; end;
function TTestEdit.EditTick: QWord;
begin Result := TestTick; end;
procedure TTestEdit.SelectWord;
begin DblClick; end;
procedure TTestEdit.Press(AKey: Word; AShift: TShiftState);
begin KeyDown(AKey, AShift); end;
procedure TTestEdit.TypeText(const S: TUTF8Char);
var K: TUTF8Char;
begin K := S; UTF8KeyPress(K); end;
function TTestEdit.EditPopup: TPopupMenu;
begin Result := GetPopupMenu; end;
function TTestEdit.DisplayedText: string;
begin Result := GetDisplayText; end;
procedure TObserver.Validate(Sender: TObject; var AValue: string;
  var Accept: Boolean; var ErrorMessage: string);
var Candidate: string;
begin
  case ValidationMode of
    0: begin
      AValue := Trim(AValue); Accept := Length(AValue) >= 3;
      if not Accept then ErrorMessage := 'Too short';
    end;
    1: TModernEdit(Sender).Text := 'changed during validation';
    2: InnerRejected := not TModernEdit(Sender).TryValidate(Candidate);
    3: Sender.Free;
    4: raise Exception.Create('validator failed');
  end;
end;
procedure TObserver.Changed(Sender: TObject);
begin Inc(Count); end;
procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then raise Exception.Create(Description);
end;
var ResourceStream: TResourceStream; PNG: TPortableNetworkGraphic; IconIndex: Integer;
  Menu, CustomMenu: TPopupMenu;
  Candidate: string; PreviousCount: Integer; Victim: TModernEdit;
  E: TTestEdit; Loaded: TModernEdit; Stream: TMemoryStream; O: TObserver;
begin
  { nogui has no native menu registration. Use LCL base classes only to test
    menu models; this deliberately does not create or validate popup windows. }
  RegisterWSComponent(TMenuItem, TWSMenuItem);
  RegisterWSComponent(TPopupMenu, TWSPopupMenu);
  E := TTestEdit.Create(nil); O := TObserver.Create;
  try
    E.OnChange := @O.Changed;
    Check((E.TextHint = '') and (E.TextHintColor = clGrayText) and
      E.RoundedCorners and (E.CharCase = ecNormal), 'property defaults');
    Check((E.CaretBlinkInterval = 500) and (E.CaretWidth = 1) and
      (E.CaretColor = clDefault) and (E.AccessibleRole = larTextEditorSingleline),
      'caret and accessibility defaults');
    E.Font.Color := clDefault;
    Check(E.ResolvedCaretColor = ColorToRGB(clBlack), 'default caret uses font default, not brush');
    E.Font.Color := clRed;
    Check(E.ResolvedCaretColor = ColorToRGB(clRed), 'default caret follows explicit font');
    E.CaretColor := clBlue;
    Check(E.ResolvedCaretColor = ColorToRGB(clBlue), 'explicit caret overrides font');
    E.CaretColor := clDefault; E.Font.Color := clWindowText;
    E.CaretBlinkInterval := -1; Check(E.CaretBlinkInterval = 0, 'steady caret');
    E.CaretWidth := 99; Check(E.CaretWidth = 16, 'caret width upper bound');
    E.CaretWidth := 0; Check(E.CaretWidth = 1, 'caret width lower bound');
    Check(E.Appearance.Hover.ParentFont and E.Appearance.ReadOnly.ParentFont and
      E.Appearance.Disabled.ParentFont, 'state fonts inherit by default');
    E.Appearance.Hover.Color := clYellow; E.SetHovered(True);
    Check(E.StateColor = ColorToRGB(clYellow), 'hover background');
    E.Appearance.ReadOnly.Color := clAqua; E.ReadOnly := True;
    Check(E.StateColor = ColorToRGB(clAqua), 'readonly takes priority over hover');
    E.Appearance.Disabled.Color := clSilver; E.Enabled := False;
    E.Appearance.Disabled.Font.Assign(E.Font);
    E.Appearance.Disabled.Font.Color := clMaroon;
    Check((E.StateColor = ColorToRGB(clSilver)) and
      (E.StateTextColor = ColorToRGB(clMaroon)), 'disabled priority and font override');
    E.Enabled := True; E.ReadOnly := False; E.SetHovered(False);
    E.TextHint := 'Exemplo 猫'; E.TextHintColor := clSilver;
    E.RoundedCorners := True;
    Check((E.Text = '') and (O.Count = 0) and not E.Modified and
      not E.CanUndo, 'hint and corners do not edit the value');
    E.Text := 'ação 猫';
    Check(O.Count = 1, 'programmatic change notification');
    Check(E.AccessibleValue = E.Text, 'accessible text tracks current value');
    E.SelStart := 1; E.SelLength := 3;
    Check(E.SelText = 'ção', 'UTF8 selection uses code points');
    E.SelText := 'zul';
    Check(E.Text = 'azul 猫', 'UTF8 replacement');
    Check(E.Modified and E.CanUndo, 'modified/history');
    E.Undo; Check(E.Text = 'ação 猫', 'undo restores UTF8');
    Check(not E.Modified and E.CanRedo, 'undo restores modified flag');
    E.Redo; Check(E.Text = 'azul 猫', 'redo');
    E.Enabled := False;
    E.SelStart := 2;
    E.Undo;
    E.Clear;
    Check((E.Text = 'azul 猫') and (E.SelStart = 2) and (E.SelLength = 0),
      'disabled edit commands preserve value and selection');
    E.Enabled := True;
    E.ReadOnly := True; E.SelectAll; E.SelText := 'bad'; E.Undo;
    Check(E.Text = 'azul 猫', 'readonly blocks editing and undo');
    E.ReadOnly := False; E.MaxLength := 4;
    Check(E.Text = 'azul 猫', 'constraint does not erase existing text');
    E.SelectAll; E.SelText := '猫abcd';
    Check(E.Text = '猫abc', 'max length counts code points');
    E.MaxLength := 0; E.Text := 'a猫b'; E.SelStart := 2;
    E.Press(VK_BACK, []); Check(E.Text = 'ab', 'backspace removes whole code point');
    E.Undo; E.SelStart := 1; E.Press(VK_DELETE, []);
    Check(E.Text = 'ab', 'delete removes whole code point');
    E.Text := 'éx';
    Check((E.HitText(9) = 0) and (E.HitText(10) = 2) and
      (E.HitText(24) = 2) and (E.HitText(25) = 3),
      'hit testing only returns whole grapheme boundaries');
    E.Text := '👍🏽x';
    Check((E.HitText(9) = 0) and (E.HitText(10) = 2), 'hit test refreshes grapheme cache');
    E.Text := 'aéb'; E.SelStart := 1;
    E.Press(VK_RIGHT, []); Check(E.SelStart = 3, 'right crosses combined accent');
    E.Press(VK_LEFT, [ssShift]);
    Check((E.SelStart = 1) and (E.SelLength = 2), 'shift selects whole grapheme with codepoint offsets');
    E.Press(VK_DELETE, []); Check(E.Text = 'ab', 'delete combined accent');
    E.Undo; Check(E.Text = 'aéb', 'undo grapheme deletion');
    E.SelStart := 2; E.Press(VK_BACK, []);
    Check(E.Text = 'ab', 'interior codepoint caret removes enclosing grapheme');
    E.Undo; E.SelStart := 2; E.SelLength := 1; E.Press(VK_DELETE, []);
    Check(E.Text = 'ab', 'partial programmatic selection expands for user delete');
    E.Text := '👨‍👩‍👧‍👦!'; E.SelStart := 0;
    E.Press(VK_RIGHT, []); Check(E.SelStart = 7, 'family emoji navigation');
    E.Press(VK_BACK, []); Check(E.Text = '!', 'backspace removes emoji family');
    E.Undo; E.Press(VK_HOME, []); E.Press(VK_DELETE, []);
    Check(E.Text = '!', 'delete removes emoji family');
    E.Text := '🇧🇷🇵🇹'; E.SelStart := 0;
    E.Press(VK_RIGHT, []); Check(E.SelStart = 2, 'regional indicators pair');
    E.Press(VK_DELETE, []); Check(E.Text = '🇧🇷', 'delete a flag');
    E.Text := '👍🏽x'; E.SelStart := 2;
    E.Press(VK_BACK, []); Check(E.Text = 'x', 'emoji modifier stays attached');
    E.Text := 'é'; E.SelStart := 1; E.SelLength := 1;
    E.SelText := ''; Check(E.Text = 'e', 'explicit SelText retains exact codepoint semantics');
    E.Text := 'x'; E.MaxLength := 1; E.SelectAll; E.TypeText('é');
    Check((E.Text = 'x') and (E.SelLength = 1) and not E.CanUndo,
      'rejected grapheme preserves selected text and history');
    E.MaxLength := 3; E.SelectAll; E.SelText := 'é👍🏽';
    Check(E.Text = 'é', 'max length keeps only complete input graphemes');
    E.MaxLength := 0; E.Text := 'é'; E.PasswordChar := '*'; E.SelStart := 0;
    E.Press(VK_RIGHT, []); Check(E.SelStart = 1, 'masked navigation remains per mask');
    E.PasswordChar := #0;
    E.Text := 'abc'; E.SelStart := 3; E.TypeText('é');
    Check(E.Text = 'abcé', 'UTF8 input event');
    E.Press(VK_LEFT, [ssShift]); Check(E.SelText = 'é', 'shift selection');
    E.Press(VK_HOME, []); Check(E.SelStart = 0, 'home');
    E.Press(VK_END, []); Check(E.SelStart = 4, 'end');
    E.SelStart := 2;
    E.Press(VK_A, [ssCtrl, ssAlt]);
    Check(E.SelLength = 0, 'Ctrl+Alt does not trigger Select All');
    {$IFDEF DARWIN}
    E.Press(VK_LEFT, [ssMeta]);
    Check(E.SelStart = 0, 'Command+Left moves to start');
    E.Press(VK_RIGHT, [ssMeta, ssShift]);
    Check(E.SelLength = 4, 'Command+Shift+Right selects to end');
    {$ENDIF}

    E.SelectAll; E.SelText := 'x' + #13#10 + 'y';
    Check(E.Text = 'x  y', 'single line sanitization');
    E.ClearUndo;
    E.Text := ''; E.SelStart := 0;
    E.TypeText('a'); E.TypeText('b'); E.Undo; E.TypeText('c');
    Check((E.Text = 'c') and not E.CanRedo, 'editing invalidates redo');
    E.Text := ''; E.TypeText('a'); E.TypeText('é'); E.TypeText('猫');
    E.Undo; Check(E.Text = '', 'continuous typing grouped');
    E.Redo; Check(E.Text = 'aé猫', 'redo entire typing group');
    E.TypeText('x'); Inc(E.TestTick, 1001); E.TypeText('y');
    E.Undo; Check(E.Text = 'aé猫x', 'pause separates typing groups');
    E.SelStart := 1; E.TypeText('Z'); E.Undo;
    Check(E.Text = 'aé猫x', 'caret movement separates group');
    E.SelectAll; E.TypeText('q'); E.TypeText('r'); E.Undo;
    Check(E.Text = 'q', 'replacement separate from following typing');
    E.Undo; Check(E.Text = 'aé猫x', 'replacement restores original selection');
    E.SelStart := 0; E.SelText := 'p'; E.TypeText('s'); E.Undo;
    Check(E.Text = 'paé猫x', 'SelText insertion separate from typing');
    E.Text := 'ação, teste_2!'; E.SelStart := 0;
    {$IFDEF DARWIN}
    E.Press(VK_RIGHT, [ssAlt]);
    {$ELSE}
    E.Press(VK_RIGHT, [ssCtrl]);
    {$ENDIF}
    Check(E.SelStart = 4, 'word navigation stops at punctuation');
    E.SelStart := 8; E.SelectWord;
    Check(E.SelText = 'teste_2', 'word selection includes underscore and digits');
    E.SelStart := 4; E.SelectWord;
    Check(E.SelText = ',', 'punctuation selection separate from words');
    E.Text := 'a' + #$CC#$81 + 'bc'; E.SelStart := 2; E.SelectWord;
    Check(E.SelText = E.Text, 'word selection includes combining marks');
    E.Text := 'João Silva';
    E.CharCase := ecUppercase; Check(E.Text = 'JOÃO SILVA', 'uppercase');
    E.CharCase := ecLowerCase; Check(E.Text = 'joão silva', 'lowercase');
    E.CharCase := ecNormal; Check(E.Text = 'João Silva', 'restore original case');
    E.CharCase := ecLowerCase; E.CharCase := ecNormal;
    Check(E.Text = 'João Silva', 'lowercase normal roundtrip');
    E.CharCase := ecUppercase; E.SelStart := 10; E.TypeText('é');
    Check(E.Text = 'JOÃO SILVAÉ', 'converted new input');
    E.Undo; E.Redo;
    E.CharCase := ecNormal;
    Check(E.Text = 'João Silvaé', 'preserve original and newly typed casing through history');
    E.CharCase := ecUppercase; E.Text := 'AbÇ';
    E.CharCase := ecNormal; Check(E.Text = 'AbÇ', 'programmatic original casing');
    E.Text := 'ação É 猫'; E.SelStart := 8;
    E.CharCase := ecUppercase;
    Check((E.Text = 'AÇÃO É 猫') and not E.CanUndo and not E.CanRedo and
      not E.Modified, 'case change converts existing text and clears history');
    E.Text := 'café'; Check(E.Text = 'CAFÉ', 'programmatic casing');
    E.SelStart := 4; E.TypeText('ç');
    Check(E.Text = 'CAFÉÇ', 'typed Unicode casing');
    E.SelectAll; E.SelText := 'ação'; Check(E.Text = 'AÇÃO', 'selection casing');
    E.Undo; Check(E.Text = 'CAFÉÇ', 'undo keeps current case policy');
    E.Redo; Check(E.Text = 'AÇÃO', 'redo with case policy');
    E.CharCase := ecLowerCase; Check(E.Text = 'ação', 'lowercase conversion');
    E.MaxLength := 2; E.SelectAll; E.SelText := 'ÉÇÃ';
    Check(E.Text = 'éç', 'case and max length');
    E.MaxLength := 0; E.Text := 'abc'; E.SelStart := 1;
    E.Press(VK_DELETE, [ssShift]);
    Check(E.Text = 'abc', 'Shift Delete without selection does not forward-delete');
    E.ReadOnly := True; E.SelectAll;
    E.Press(VK_DELETE, [ssShift]);
    Check(E.Text = 'abc', 'readonly Shift Delete');
    E.ReadOnly := False;
    E.CharCase := ecNormal; E.Text := 'aç 猫'; E.SelStart := 4;
    E.TypeText('x'); Check(E.CanUndo, 'history before password mode');
    E.PasswordChar := '*';
    Check((E.AccessibleValue = '') and (E.GetAccessibleObject.AccessibleValue = ''),
      'password excluded from accessible value');
    Check((E.DisplayedText = '*****') and (E.Text = 'aç 猫x') and
      not E.CanUndo and not E.CanRedo, 'mask uses code points and clears history');
    E.SelectAll; E.CutToClipboard;
    Check(E.Text = 'aç 猫x', 'password cut blocked');
    E.SelText := 'é猫';
    Check((E.Text = 'é猫') and (E.DisplayedText = '**') and not E.CanUndo,
      'masked editing without history');
    E.PasswordChar := #0;
    Check(E.AccessibleValue = E.Text, 'accessible value restored after password mode');
    Check((E.DisplayedText = 'é猫') and not E.CanUndo, 'leaving password clears history');
    E.CharCase := ecLowerCase;
    E.PasswordChar := '*';
    E.PasswordChar := #0; E.CharCase := ecNormal;
    E.OnValidate := @O.Validate;
    E.Text := 'ab'; PreviousCount := O.Count;
    Check(not E.TryValidate(Candidate) and E.Invalid and
      (E.ValidationMessage = 'Too short') and (Candidate = ''), 'rejected validation');
    Check((E.Text = 'ab') and (O.Count = PreviousCount) and not E.Modified,
      'validation does not edit text or emit OnChange');
    E.Text := ' abc ';
    Check(not E.Invalid and (E.ValidationMessage = ''), 'editing clears validation');
    Check(E.TryValidate(Candidate) and (Candidate = 'abc') and (E.Text = ' abc '),
      'transformed candidate stays separate from text');
    O.ValidationMode := 1;
    Check(not E.TryValidate(Candidate) and not E.Invalid, 'mutating validator invalidates result');
    O.ValidationMode := 2;
    Check(E.TryValidate(Candidate) and O.InnerRejected, 'recursive validation rejected');
    O.ValidationMode := 4;
    try
      E.TryValidate(Candidate); Check(False, 'validator must propagate exception');
    except on Ex: Exception do Check(Ex.Message = 'validator failed', 'exception'); end;
    O.ValidationMode := 0;
    Check(E.TryValidate(Candidate), 'validation guard restored after exception');
    Victim := TModernEdit.Create(nil); Victim.OnValidate := @O.Validate;
    O.ValidationMode := 3;
    Check(not Victim.TryValidate(Candidate), 'destroyed sender validation rejected');
    Victim := nil;
    O.ValidationMode := 0; E.OnValidate := nil;
    E.InvalidColor := clMaroon;
    E.CharCase := ecLowerCase; E.PasswordChar := '*';
    E.PasswordChar := #0; E.CharCase := ecNormal;
    E.Text := 'menu'; E.SelStart := 1; E.SelLength := 2;
    E.ReadOnly := True;
    Menu := E.EditPopup;
    Menu.OnPopup(Menu);
    Check(Menu.Items[4].Enabled and not Menu.Items[3].Enabled and
      not Menu.Items[5].Enabled and not Menu.Items[6].Enabled,
      'readonly menu allows copy and disables mutation');
    E.PasswordChar := '*'; Menu.OnPopup(Menu);
    Check(not Menu.Items[4].Enabled, 'password menu blocks copy');
    E.ReadOnly := False; Menu.OnPopup(Menu);
    Menu.Items[6].Click;
    Check(E.Text = 'mu', 'menu deletion does not copy password');
    E.PasswordChar := #0; E.Undo;
    E.DefaultContextMenu := False;
    Check(E.EditPopup = nil, 'default menu disabled');
    CustomMenu := TPopupMenu.Create(nil);
    try
      E.PopupMenu := CustomMenu;
      Check(E.EditPopup = CustomMenu, 'custom popup precedence');
      E.DefaultContextMenu := True;
      Check(E.EditPopup = CustomMenu, 'custom popup overrides default');
    finally CustomMenu.Free; end;
    Check(E.EditPopup = Menu, 'default restored after custom popup removed');
    Check(TranslateUnitResourceStrings('ModernEdit',
      'tests/fixtures/modernedit.pt_BR.po'), 'load Portuguese translation');
    Menu.OnPopup(Menu);
    Check((Menu.Items[0].Caption = 'Desfazer') and
      (Menu.Items[3].Caption = 'Recortar') and
      (Menu.Items[8].Caption = 'Selecionar tudo'), 'refresh existing menu translations');
    E.CharCase := ecLowerCase; E.PasswordChar := '*';
    E.AccessibleName := 'Nome'; E.AccessibleDescription := 'Nome de cadastro';
    E.CaretWidth := 3; E.CaretColor := clBlue; E.CaretBlinkInterval := 0;
    E.Layout := tlBottom; E.Padding.Top := 11;
    E.Border.Color := clRed; E.Border.Style := psDash;
    E.Alignment := taRightJustify; E.HideSelection := False;
    E.Text := 'stream 猫';
    Stream := TMemoryStream.Create;
    try
      Stream.WriteComponent(E); Stream.Position := 0;
      { Read into a base instance, so the test-only subclass needs no registry. }
      Loaded := TModernEdit.Create(nil);
      try
        Stream.ReadComponent(Loaded);
        Check((Loaded.Text = E.Text) and (Loaded.Layout = tlBottom) and
          (Loaded.Padding.Top = 11) and (Loaded.Border.Color = clRed) and
          (Loaded.Border.Style = psDash) and
          (Loaded.Alignment = taRightJustify) and not Loaded.HideSelection and
          (Loaded.TextHint = 'Exemplo 猫') and (Loaded.TextHintColor = clSilver) and
          Loaded.RoundedCorners and (Loaded.CharCase = ecLowerCase) and
          (Loaded.PasswordChar = '*') and (Loaded.InvalidColor = clMaroon) and (Loaded.CaretWidth = 3) and
          (Loaded.CaretColor = clBlue) and (Loaded.CaretBlinkInterval = 0) and
          (Loaded.AccessibleName = 'Nome') and
          (Loaded.AccessibleDescription = 'Nome de cadastro') and
          (Loaded.AccessibleRole = larTextEditorSingleline) and (Loaded.AccessibleValue = '') and
          (Loaded.Appearance.Hover.Color = clYellow) and
          (Loaded.Appearance.ReadOnly.Color = clAqua) and
          not Loaded.Appearance.Disabled.ParentFont and
          (Loaded.Appearance.Disabled.Font.Color = clMaroon),
          'component streaming');
      finally Loaded.Free; end;
    finally Stream.Free; end;
    E.PasswordChar := #0; E.CharCase := ecNormal; E.Text := 'a猫b';
    E.MeasureCalls := 0;
    Check((E.ProbeWidth(2) = 20) and (E.ProbeWidth(2) = 20) and
      (E.MeasureCalls = 1), 'prefix measured once and reused');
    E.SelStart := 1; E.ProbeWidth(2);
    Check(E.MeasureCalls = 1, 'caret movement preserves measurement cache');
    E.Text := 'x猫z'; E.ProbeWidth(2);
    Check(E.MeasureCalls = 2, 'text change invalidates cache');
    E.Font.Size := E.Font.Size + 1; E.ProbeWidth(2);
    Check(E.MeasureCalls = 3, 'font change invalidates cache');
    E.PasswordChar := '*'; E.ProbeWidth(2);
    Check((E.MeasureCalls = 4) and (E.DisplayedText = '***'), 'password invalidates display cache');
    E.SetHovered(True); E.ProbeWidth(2);
    Check(E.MeasureCalls = 5, 'visual state transition invalidates metrics');
    for IconIndex := 0 to 2 do
    begin
      case IconIndex of
        0: Candidate := 'TMODERNEDIT';
        1: Candidate := 'TMODERNEDIT_150';
        2: Candidate := 'TMODERNEDIT_200';
      end;
      ResourceStream := TResourceStream.Create(HInstance, Candidate, RT_RCDATA);
      PNG := TPortableNetworkGraphic.Create;
      try
        PNG.LoadFromStream(ResourceStream);
        Check((PNG.Width = 24 + IconIndex * 12) and (PNG.Height = PNG.Width),
          'palette PNG resource size');
      finally PNG.Free; ResourceStream.Free; end;
    end;
    WriteLn('PASS: UTF8 editing, selection, history, constraints, readonly, streaming');
  finally E.Free; O.Free; end;
end.
