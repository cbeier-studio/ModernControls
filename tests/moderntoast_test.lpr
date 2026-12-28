program ModernToastTest;

{$mode objfpc}{$H+}{$C+}

uses Interfaces, Forms, Classes, SysUtils, Graphics, LCLType, Controls, ModernButton, ModernAlert, ModernToast;

{$R ../icons/moderntoast_palette.res}

procedure TestPaletteResources;
const
  ResNames: array[0..2] of string = (
    'TMODERNTOAST', 'TMODERNTOAST_150', 'TMODERNTOAST_200'
  );
  ExpectedSizes: array[0..2] of Integer = (24, 36, 48);
var
  I: Integer;
  Stream: TResourceStream;
  PNG: TPortableNetworkGraphic;
begin
  for I := Low(ResNames) to High(ResNames) do
  begin
    Stream := TResourceStream.Create(HINSTANCE, ResNames[I], RT_RCDATA);
    PNG := TPortableNetworkGraphic.Create;
    try
      PNG.LoadFromStream(Stream);
      Assert((PNG.Width = ExpectedSizes[I]) and (PNG.Height = ExpectedSizes[I]),
        Format('Palette icon %s size expected %d, got %dx%d',
          [ResNames[I], ExpectedSizes[I], PNG.Width, PNG.Height]));
    finally
      PNG.Free;
      Stream.Free;
    end;
  end;
end;

type
  TEvents = class
    Count, ShowCount: Integer;
    procedure Shown(Sender: TObject);
    procedure Closed(Sender: TObject);
    procedure Replace(Sender: TObject);
  end;

procedure TEvents.Shown(Sender: TObject);
begin
  Assert(TModernToast(Sender).Visible);
  Inc(ShowCount);
end;

procedure TEvents.Closed(Sender: TObject);
begin
  Assert(not TModernToast(Sender).Visible);
  Inc(Count);
end;

procedure TEvents.Replace(Sender: TObject);
begin
  TModernToast(Sender).Show('Updated');
end;

var
  Host: TForm;
  Toast: TModernToast;
  Panel: TModernAlert;
  Events: TEvents;
  I: Integer;
  Start: QWord;
  Stream: TMemoryStream;
  CopyToast: TModernToast;

procedure Press(const Text: string);
var
  J: Integer;
begin
  for J := 0 to Panel.ControlCount - 1 do
    if (Panel.Controls[J] is TModernButton) and
       (TModernButton(Panel.Controls[J]).Caption = Text) then
    begin
      TModernButton(Panel.Controls[J]).Click;
      Exit;
    end;
  Assert(False, Text);
end;

begin
  try
    Application.Initialize;
    TestPaletteResources;
    Host := TForm.CreateNew(nil);
    Events := TEvents.Create;
    Stream := TMemoryStream.Create;
    try
      Host.SetBounds(20, 20, 580, 400);
      Host.Show;
      Application.ProcessMessages;
      Toast := TModernToast.Create(Host);
      Assert(Toast.AutoClose and Toast.Animated and not Toast.Visible);
      Toast.Animated := False;
      Toast.AutoClose := False;
      Toast.PrimaryButton := 'Undo';
      Toast.SecondaryButton := 'Ignore';
      Toast.Kind := makSuccess;
      Stream.WriteComponent(Toast);
      Stream.Position := 0;
      CopyToast := TModernToast.Create(nil);
      Stream.ReadComponent(CopyToast);
      Assert((CopyToast.PrimaryButton = 'Undo') and (CopyToast.Kind = makSuccess));
      CopyToast.Free;
      Toast.OnShow := @Events.Shown;
      Toast.OnClose := @Events.Closed;
      Toast.OnPrimaryButtonClick := @Events.Replace;
      Toast.Show('Saved');
      Panel := TModernAlert(Host.Controls[0]);
      Assert(Panel.Visible and (Panel.Height > 58));
      Assert(Events.ShowCount = 1);
      Press('Undo');
      Assert(Events.ShowCount = 2);
      Assert(Toast.Visible and (Panel.Caption = 'Updated'));
      Press('Ignore');
      Toast.Close;
      Assert((Events.Count = 1) and not Toast.Visible);
      for I := 0 to 2 do
      begin
        Host.Font.PixelsPerInch := 96 + 48 * I;
        Toast.Position := mtpTopRight;
        Toast.Show('Saved');
        Assert(Panel.Left + Panel.Width <= Host.ClientWidth);
        Host.Width := 310 + I;
        Application.ProcessMessages;
        Assert(Panel.Font.PixelsPerInch = 96 + 48 * I);
        Assert(Panel.Left + Panel.Width <= Host.ClientWidth);
        Toast.Close;
      end;
      Toast.Show;
      Press('');
      Assert(not Toast.Visible);
      Toast.Animated := True;
      Toast.AutoClose := True;
      Toast.AutoCloseInterval := 50;
      Toast.Show;
      Start := GetTickCount64;
      while Toast.Visible and (GetTickCount64 - Start < 2000) do
      begin
        Application.ProcessMessages;
        Sleep(5);
      end;
      Assert((Events.Count = 6) and not Toast.Visible);
      Toast.Show;
      WriteLn('OK');
    finally
      Host.Free;
      Stream.Free;
      Events.Free;
    end;
  except
    on E: Exception do
    begin
      WriteLn(E.ClassName, E.Message);
      DumpExceptionBackTrace(Output);
      Halt(1);
    end;
  end;
end.
