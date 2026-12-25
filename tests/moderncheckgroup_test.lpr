program ModernCheckGroupTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Graphics, LCLType, LResources,
  ModernCheckGroup, ModernCheckBox, ModernThemeManager;

{$R ../icons/moderncheckgroup_palette.res}

type
  TClickObserver = class
    Count: Integer;
    LastIndex: Integer;
    LastChecked: Boolean;
    ClearItems: Boolean;
    procedure ItemClick(Sender: TObject; Index: Integer);
  end;

procedure Check(Condition: Boolean; const Context: String);
begin
  if not Condition then
    raise Exception.Create(Context);
end;

function Option(Group: TModernCheckGroup; Index: Integer): TModernCheckBox;
begin
  Result := Group.Controls[Index] as TModernCheckBox;
end;

procedure TClickObserver.ItemClick(Sender: TObject; Index: Integer);
var
  Group: TModernCheckGroup;
begin
  Group := Sender as TModernCheckGroup;
  Inc(Count);
  LastIndex := Index;
  LastChecked := Group.Checked[Index];
  if ClearItems then Group.Items.Clear;
end;

procedure TestGroup;
var
  Group, Reloaded: TModernCheckGroup;
  Theme: TModernThemeManager;
  Observer: TClickObserver;
  TextStream, BinaryStream: TMemoryStream;
  I: Integer;
begin
  Group := TModernCheckGroup.Create(nil);
  Theme := TModernThemeManager.Create(nil);
  Observer := TClickObserver.Create;
  TextStream := TMemoryStream.Create;
  BinaryStream := TMemoryStream.Create;
  try
    Group.Name := 'NotificationOptions';
    Group.OnItemClick := @Observer.ItemClick;
    Group.ThemeManager := Theme;
    Group.BoxCornerRadius := 2;
    Group.MarkColor := clRed;
    Group.ShowFocusBorder := True;
    Group.Items.BeginUpdate;
    try
      for I := 0 to 65 do
        Group.Items.Add('Option ' + IntToStr(I));
      Group.Items[1] := 'Notificações';
    finally
      Group.Items.EndUpdate;
    end;
    Check((Group.ControlCount = 66) and (Group.CheckedIndices = ''), 'Initial options');
    Check(Option(Group, 0).TabStop and Option(Group, 1).TabStop, 'Independent tab stops');
    Check((Option(Group, 65).ThemeManager = Theme) and (Option(Group, 65).CornerRadius = 2)
      and (Option(Group, 65).MarkColor = clRed) and Option(Group, 65).ShowFocusBorder,
      'Shared theme and checkbox appearance');

    Group.CheckedIndices := '65, 0, 65, -1, 100, invalid';
    Check((Group.CheckedIndices = '0,65') and (Observer.Count = 0), 'Bulk selection');
    Option(Group, 1).Click;
    Check((Group.CheckedIndices = '0,1,65') and (Observer.Count = 1) and
      (Observer.LastIndex = 1) and Observer.LastChecked, 'Click checks only its own option');
    Option(Group, 0).Click;
    Check((Group.CheckedIndices = '1,65') and (Observer.Count = 2) and
      (Observer.LastIndex = 0) and not Observer.LastChecked, 'Click unchecks only its own option');
    Group.CheckEnabled[1] := False;
    Option(Group, 1).Click;
    Check(Group.Checked[1] and (Observer.Count = 2), 'Disabled option keeps its state');
    Group.Enabled := False;
    Option(Group, 2).Click;
    Check(not Group.Checked[2] and (Observer.Count = 2), 'Disabled group keeps its state');
    Group.Enabled := True;

    Group.Items.Delete(65);
    Group.Items.Add('Replacement');
    Check((Group.CheckedIndices = '1') and not Group.Checked[65], 'Removed options discard state');
    Group.Checked[65] := True;
    Group.Columns := 2;
    Group.Padding := 6;
    Group.ThemeManager := nil;
    Group.OnItemClick := nil;
    BinaryStream.WriteComponent(Group);
    BinaryStream.Position := 0;
    LRSObjectBinaryToText(BinaryStream, TextStream);
    TextStream.Position := 0;
    BinaryStream.Clear;
    LRSObjectTextToBinary(TextStream, BinaryStream);
    BinaryStream.Position := 0;
    Reloaded := BinaryStream.ReadComponent(nil) as TModernCheckGroup;
    try
      Check((Reloaded.ControlCount = 66) and (Reloaded.CheckedIndices = '1,65') and
        (Reloaded.Items[1] = Group.Items[1]) and (Reloaded.Columns = 2) and
        (Reloaded.Padding = 6), 'LFM round trip with multiple marks and Unicode');
    finally
      Reloaded.Free;
    end;

    Observer.ClearItems := True;
    Group.OnItemClick := @Observer.ItemClick;
    Option(Group, 0).Click;
    Check((Group.Items.Count = 0) and (Group.ControlCount = 0) and
      (Observer.Count = 3), 'Item click can rebuild the options');
  finally
    BinaryStream.Free;
    TextStream.Free;
    Observer.Free;
    Theme.Free;
    Group.Free;
  end;
end;

procedure TestPaletteIcons;
const
  Names: array[0..2] of String = ('TMODERNCHECKGROUP', 'TMODERNCHECKGROUP_150',
    'TMODERNCHECKGROUP_200');
var
  Icon: TPortableNetworkGraphic;
  Resource: TResourceStream;
  I: Integer;
begin
  Icon := TPortableNetworkGraphic.Create;
  try
    for I := Low(Names) to High(Names) do
    begin
      Resource := TResourceStream.Create(HInstance, Names[I], RT_RCDATA);
      try
        Icon.LoadFromStream(Resource);
        Check((Icon.Width = 24 + I * 12) and (Icon.Height = Icon.Width), Names[I]);
      finally
        Resource.Free;
      end;
    end;
  finally
    Icon.Free;
  end;
end;

begin
  try
    Application.Initialize;
    TestGroup;
    TestPaletteIcons;
    WriteLn('ModernCheckGroup tests passed');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
