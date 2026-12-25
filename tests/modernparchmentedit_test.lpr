program ModernParchmentEditTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Classes, SysUtils, Controls, LCLType, LazUTF8, Types,
  ModernThemeManager, ModernParchmentEdit, ModernParchmentToolbar, ModernScrollBar;

type
  TTestParchmentEdit = class(TModernParchmentEdit)
  public
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure Wheel(Delta: Integer);
  end;

procedure TTestParchmentEdit.Press(AKey: Word; AShift: TShiftState);
begin
  KeyDown(AKey, AShift);
end;

procedure TTestParchmentEdit.Wheel(Delta: Integer);
begin
  DoMouseWheel([], Delta, Point(0, 0));
end;

procedure Check(Condition: Boolean; const Description: string);
begin
  if not Condition then
    raise Exception.Create(Description);
end;

var
  Edit: TTestParchmentEdit;
  ThemeManager: TModernThemeManager;
  TextBefore: UnicodeString;
  Key: Word;
  Scroll: TModernScrollBar;
begin
  Edit := TTestParchmentEdit.Create(nil);
  ThemeManager := TModernThemeManager.Create(nil);
  try
    Check(FindClass('TModernParchmentEdit') = TModernParchmentEdit,
      'modern class registration');
    Check(FindClass('TModernParchmentToolbar') = TModernParchmentToolbar,
      'toolbar class registration');
    Check((Edit.PageMargin = 12) and Edit.RoundedCorners and
      (Edit.AccessibleRole = larTextEditorMultiline), 'modern defaults');

    Edit.ThemeManager := ThemeManager;
    Check(Edit.ThemeManager = ThemeManager, 'theme binding');
    Check((Edit.ControlCount = 1) and (Edit.Controls[0] is TModernScrollBar),
      'editor uses an internal modern scrollbar');
    Scroll := TModernScrollBar(Edit.Controls[0]);
    Check((Scroll.ThemeManager = ThemeManager) and not Scroll.Visible,
      'scrollbar inherits the assigned theme and starts hidden');
    FreeAndNil(ThemeManager);
    Check((Edit.ThemeManager = nil) and (Scroll.ThemeManager = nil),
      'theme manager destruction clears both bindings');

    Edit.Width := 180;
    Edit.Height := 80;
    Edit.AsJSON := '[{"insert":"' + StringReplace(
      StringOfChar('X', 80), 'X', 'Line with text\n', [rfReplaceAll]) + '"}]';
    Edit.SelStart := Edit.Document.TextLength - 1;
    Edit.ScrollToCaret;
    Check(Scroll.Visible and (Scroll.Top > 0) and
      (Scroll.Left + Scroll.Width < Edit.ClientWidth) and
      (Scroll.Top + Scroll.Height < Edit.ClientHeight),
      'overflow scrollbar stays inside the editor border');
    Check(Scroll.Position > 0, 'revealing the last line scrolls the editor');
    Edit.Wheel(-1200);
    Check(Scroll.Position = Scroll.Max - Scroll.PageSize + 1,
      'the editor and scrollbar agree on the end of the range');
    Edit.AsJSON := '[{"insert":"Short\n"}]';
    Edit.ScrollToCaret;
    Check(not Scroll.Visible, 'scrollbar is hidden again when the content fits');

    Edit.AsJSON := '[{"insert":"A' + #$F0#$9F#$98#$80 + 'B\n"}]';
    Edit.SelStart := 3;
    Key := VK_BACK;
    Edit.Press(Key, []);
    Check(Edit.Document.Text = UTF8Decode('AB' + #10),
      'backspace removes a complete surrogate pair');

    Edit.AsJSON := '[{"insert":"A' + #$F0#$9F#$98#$80 + 'B\n"}]';
    Edit.SelStart := 1;
    Key := VK_DELETE;
    Edit.Press(Key, []);
    Check(Edit.Document.Text = UTF8Decode('AB' + #10),
      'delete removes a complete surrogate pair');

    Edit.AsJSON := '[{"insert":"unchanged\n"}]';
    TextBefore := Edit.Document.Text;
    try
      Edit.AsJSON := '{invalid';
      raise Exception.Create('invalid Delta unexpectedly loaded');
    except
      on E: Exception do
        if E.Message = 'invalid Delta unexpectedly loaded' then raise;
    end;
    Check(Edit.Document.Text = TextBefore, 'invalid Delta leaves the document intact');

    Edit.ReadOnly := True;
    Edit.SelStart := Edit.Document.TextLength - 1;
    Key := VK_BACK;
    Edit.Press(Key, []);
    Check(Edit.Document.Text = TextBefore, 'read-only blocks keyboard deletion');

    try
      Edit.SetBlock('unsupported');
      raise Exception.Create('unsupported block unexpectedly accepted');
    except
      on E: EArgumentException do ;
    end;
    WriteLn('PASS: TModernParchmentEdit model, keyboard deletion, theme binding and validation');
  finally
    Edit.Free;
    ThemeManager.Free;
  end;
end.
