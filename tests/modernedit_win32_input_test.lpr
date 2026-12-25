program ModernEditWin32InputTest;
{$mode objfpc}{$H+}
{$IF not defined(MSWINDOWS) or not defined(LCLWin32)}
  {$FATAL This test requires Windows with the LCL Win32 widgetset (-dLCLWin32).}
{$ENDIF}
uses Interfaces, Forms, Classes, SysUtils, Controls, Windows, LazUTF8, ModernEdit;
type
  TTestEdit = class(TModernEdit)
  public
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
  end;
  TInputEvents = class
    Count: Integer;
    Suppress: Boolean;
    procedure Input(Sender: TObject; var S: TUTF8Char);
  end;
procedure TTestEdit.KeyDown(var Key: Word; Shift: TShiftState);
begin inherited KeyDown(Key, Shift); end;
procedure TTestEdit.KeyUp(var Key: Word; Shift: TShiftState);
begin inherited KeyUp(Key, Shift); end;
procedure TInputEvents.Input(Sender: TObject; var S: TUTF8Char);
begin Inc(Count); if Suppress then S := ''; end;
procedure Check(Condition: Boolean; const Msg: string);
begin if not Condition then raise Exception.Create(Msg); end;
var F: TForm; E: TTestEdit; O: TInputEvents; Native: HWND; I: Integer; Key: Word;
begin
  Application.Initialize;
  F := TForm.CreateNew(nil); O := TInputEvents.Create;
  try
    for I := 1 to 3 do
    begin
      E := TTestEdit.Create(F); E.Parent := F; E.OnUTF8KeyPress := @O.Input;
      E.HandleNeeded; Native := HWND(E.Handle); O.Count := 0;
      Windows.SendMessageW(Native, WM_CHAR, $D83D, 1);
      Check((E.Text = '') and (O.Count = 0), 'partial native UTF16 must not insert');
      Windows.SendMessageW(Native, WM_CHAR, $DE00, 1);
      Check((E.Text = UnicodeToUTF8($1F600)) and (O.Count = 1), 'native smile enters exactly once');
      Windows.SendMessageW(Native, WM_CHAR, $2764, 1);
      Check((E.Text = UnicodeToUTF8($1F600) + UnicodeToUTF8($2764)) and
        (O.Count = 2), 'BMP follows LCL without duplication');
      Check(Windows.SendMessageW(Native, $0109, $FFFF, 0) = 1, 'WM_UNICHAR support probe');
      Windows.SendMessageW(Native, $0109, $1F642, 1);
      Check((UTF8Length(E.Text) = 3) and (O.Count = 3), 'UTF32 native input');
      O.Suppress := True;
      Windows.SendMessageW(Native, WM_CHAR, $D83D, 1);
      Windows.SendMessageW(Native, WM_CHAR, $DE00, 1);
      Check((UTF8Length(E.Text) = 3) and (O.Count = 4), 'native UTF8 event veto');
      O.Suppress := False;
      Windows.SendMessageW(Native, WM_IME_STARTCOMPOSITION, 0, 0);
      Key := VK_ESCAPE;
      E.KeyDown(Key, []);
      Check(Key = 0, 'composition Escape is consumed');
      Windows.SendMessageW(Native, WM_IME_ENDCOMPOSITION, 0, 0);
      Key := VK_ESCAPE;
      E.KeyUp(Key, []);
      Check(Key = 0, 'Escape release after composition is consumed');
      Key := VK_RETURN;
      E.KeyDown(Key, []);
      Check(Key = VK_RETURN, 'Enter is available after composition');
      E.Free; { repeat with fresh HWND, checking installation/removal per control }
    end;
    WriteLn('PASS: real Win32 HWND Unicode input and subclass lifecycle');
  finally F.Free; O.Free; end;
end.
