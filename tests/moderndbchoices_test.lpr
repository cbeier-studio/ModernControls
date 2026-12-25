program ModernDBChoicesTest;

{$mode objfpc}{$H+}

uses
  Interfaces, InterfaceBase, LCLPlatformDef, Forms, Classes, SysUtils, DB, MemDS, DateUtils,
  ModernDBDateTimeEdit, ModernDBListBox, ModernDBRating, ModernDBCalendar,
  ModernDBSwitch, ModernDBChipsEdit, ModernDBChipsPanel, ModernDBSliderEdit,
  ModernDBRadioGroup;

procedure Check(Ok: Boolean; const Msg: string);
begin
  if not Ok then raise Exception.Create(Msg);
end;

procedure CheckStreaming(Control: TComponent; const Excluded: string);
var
  Binary: TMemoryStream;
  Lfm: TStringStream;
begin
  Binary := TMemoryStream.Create;
  Lfm := TStringStream.Create('');
  try
    Binary.WriteComponent(Control);
    Binary.Position := 0;
    ObjectBinaryToText(Binary, Lfm);
    Check(Pos('DataField =', Lfm.DataString) > 0, 'Missing binding');
    Check(Pos(Excluded, Lfm.DataString) = 0, 'Live value persisted in ' + Control.ClassName);
  finally
    Lfm.Free;
    Binary.Free;
  end;
end;

var
  Owner: TComponent;
  D: TMemDataset;
  S: TDataSource;
  Stamp: TModernDBDateTimeEdit;
  List: TModernDBListBox;
  Rating: TModernDBRating;
  Calendar: TModernDBCalendar;
  Toggle: TModernDBSwitch;
  Tags: TModernDBChipsEdit;
  Panel: TModernDBChipsPanel;
  Slider: TModernDBSliderEdit;
  Radios: TModernDBRadioGroup;
  Initial, Edited: TDateTime;
begin
  Application.Initialize;
  try
    Owner := TComponent.Create(nil);
    try
      D := TMemDataset.Create(Owner);
      D.FieldDefs.Add('Stamp', ftDateTime);
      D.FieldDefs.Add('Choice', ftString, 24);
      D.FieldDefs.Add('Score', ftFloat);
      D.FieldDefs.Add('Flag', ftBoolean);
      D.FieldDefs.Add('Tags', ftString, 200);
      D.FieldDefs.Add('Amount', ftInteger);
      D.CreateTable;
      D.Open;
      Initial := EncodeDateTime(2021, 2, 3, 14, 15, 0, 0);
      Edited := EncodeDateTime(2027, 4, 5, 11, 12, 0, 0);
      D.AppendRecord([Initial, 'A', 2, True, 'One,"São Paulo, SP"', 12]);
      D.AppendRecord([Null, 'Unknown', Null, Null, Null, Null]);
      D.First;
      S := TDataSource.Create(Owner);
      S.DataSet := D;
      Stamp := TModernDBDateTimeEdit.Create(Owner);
      Stamp.DataField := 'Stamp';
      Stamp.DataSource := S;
      Calendar := TModernDBCalendar.Create(Owner);
      Calendar.DataSource := S;
      Calendar.DataField := 'Stamp';
      List := TModernDBListBox.Create(Owner);
      List.Items.Add('A');
      List.Items.Add('B');
      List.DataSource := S;
      List.DataField := 'Choice';
      Radios := TModernDBRadioGroup.Create(Owner);
      Radios.Items.Assign(List.Items);
      Radios.DataField := 'Choice';
      Radios.DataSource := S;
      Rating := TModernDBRating.Create(Owner);
      Rating.DataField := 'Score';
      Rating.DataSource := S;
      Toggle := TModernDBSwitch.Create(Owner);
      Toggle.DataField := 'Flag';
      Toggle.DataSource := S;
      Tags := TModernDBChipsEdit.Create(Owner);
      Tags.AutoSize := True;
      Tags.DataField := 'Tags';
      Tags.DataSource := S;
      Panel := TModernDBChipsPanel.Create(Owner);
      Panel.DataField := 'Tags';
      Panel.DataSource := S;
      Slider := TModernDBSliderEdit.Create(Owner);
      Slider.DataField := 'Amount';
      Slider.DataSource := S;
      Check(SameDateTime(Stamp.DateTime, Initial), 'Timestamp load');
      Check((List.ItemIndex = 0) and (Radios.ItemIndex = 0), 'Choice load');
      Check((Rating.Value = 2) and Toggle.Checked and (Slider.Slider.Value = 12), 'Values');
      Check((Tags.Items.Count = 2) and (Panel.Items[1] = 'São Paulo, SP'), 'CSV load');
      { LCL streaming queries widget font metrics. }
      if WidgetSet.LCLPlatform <> lpNoGUI then
      begin
        CheckStreaming(Stamp, 'Text = ');
        CheckStreaming(Panel, 'Items.Strings =');
        CheckStreaming(Radios, 'ItemIndex =');
        CheckStreaming(Slider, 'Slider.Value =');
        CheckStreaming(Calendar, 'DateTime =');
        CheckStreaming(Tags, 'Items.Strings =');
        CheckStreaming(Rating, 'Value =');
        CheckStreaming(List, 'ItemIndex =');
        CheckStreaming(Toggle, 'Checked = True');
      end;
      S.AutoEdit := False;
      List.ItemIndex := 1;
      Slider.Slider.Value := 42;
      Check((List.ItemIndex = 0) and (Slider.Slider.Value = 12) and (D.State = dsBrowse), 'AutoEdit');
      S.AutoEdit := True;
      Toggle.ReadOnly := True;
      Toggle.Checked := False;
      Check(Toggle.Checked and (D.State = dsBrowse), 'ReadOnly');
      Toggle.ReadOnly := False;
      List.ItemIndex := 1;
      Check((Radios.ItemIndex = 1) and (D.State = dsEdit), 'List write');
      Radios.ItemIndex := 0;
      Check(List.ItemIndex = 0, 'Radio write');
      Toggle.Checked := False;
      Rating.Value := 4;
      Tags.Items.Add('New');
      Check(Panel.Items.Count = 3, 'Chip insert');
      Panel.Items.Delete(0);
      Check(Tags.Items[0] = 'São Paulo, SP', 'Chip delete');
      Calendar.DateTime := Edited;
      Check(SameDateTime(Stamp.DateTime, ComposeDateTime(Edited, Initial)), 'Keep time');
      Check((D.Fields[2].AsFloat = 4) and not D.Fields[3].AsBoolean, 'Value write');
      D.Cancel;
      Check(Toggle.Checked and (Rating.Value = 2) and (Tags.Items.Count = 2), 'Cancel');
      Slider.Slider.Value := 34;
      Check(D.State = dsEdit, 'Slider AutoEdit');
      Stamp.DateTime := Edited;
      D.Post;
      Check(SameDateTime(D.Fields[0].AsDateTime, Edited), 'Timestamp commit');
      Check(D.Fields[5].AsInteger = 34, 'Slider commit');
      Tags.ReadOnly := True;
      Tags.Items.Clear;
      Check((Tags.Items.Count = 2) and (D.State = dsBrowse), 'Read-only tags');
      Tags.ReadOnly := False;
      try
        Tags.Items.Add(StringOfChar('X', 201));
        Check(False, 'Overflow must fail');
      except
        on E: EDatabaseError do Check(Tags.Items.Count = 2, 'Failed update rollback');
      end;
      D.Cancel;
      Panel.Items.Clear;
      Check(D.Fields[4].IsNull and (Tags.Items.Count = 0), 'Clear tags');
      D.Cancel;
      D.Next;
      Check((Stamp.Text = '') and (Slider.Text = '') and (Tags.Items.Count = 0) and
        (List.ItemIndex = -1) and (Radios.ItemIndex = -1) and not Toggle.Checked, 'Nulls');
      Panel.Delimiter := '|';
      Tags.Delimiter := '|';
      Tags.Items.Add('A|B');
      Tags.Items.Add('C');
      Check((Panel.Items.Count = 2) and (Panel.Items[0] = 'A|B'), 'Custom delimiter');
      D.Cancel;
      Panel.Delimiter := ',';
      Tags.Delimiter := ',';
      D.First;
      Check(SameDateTime(Stamp.DateTime, Edited), 'Navigation');
      S.Free;
      Check((List.Field = nil) and (Panel.Field = nil), 'Detach');
    finally
      Owner.Free;
    end;
    WriteLn('ModernDBChoices OK');
  except
    on E: Exception do
    begin
      WriteLn(E.ClassName, #32, E.Message);
      DumpExceptionBackTrace(Output);
      Halt(1);
    end;
  end;
end.
