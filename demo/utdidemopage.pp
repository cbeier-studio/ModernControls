unit uTDIDemoPage;

{$mode objfpc}{$H+}

interface

uses
  Forms, StdCtrls, ModernMemo, ModernLabel, Classes;

type

  { TTDIDemoPage }

  TTDIDemoPage = class(TForm)
    lblDocument: TModernLabel;
    memoDocument: TModernMemo;
    procedure FormShow(Sender: TObject);
  end;

implementation

uses
  uMain;

{$R *.lfm}

{ TTDIDemoPage }

procedure TTDIDemoPage.FormShow(Sender: TObject);
begin
  if Assigned(frmMain.ThemeManager.CurrentTheme) then
    Self.Color := frmMain.ThemeManager.CurrentTheme.SurfaceColor;
end;

end.
