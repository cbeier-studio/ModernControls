program ModernDBControlsTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, DateUtils, DB, MemDS, Variants, StdCtrls, Menus, LCLType,
  ModernNumberBox, ModernDBEditButton, ModernDBNumberBox, ModernDBDateEdit, ModernDBTimeEdit,
  ModernDBMemo, ModernDBComboBox, ModernDBText, ModernDBCheckBox, ModernDBLookupComboBox;

type
  TDateNullProbe = class(TModernDBDateEdit)
  public
    function EmptyDisplayText: string; override;
  end;
  TTimeNullProbe = class(TModernDBTimeEdit)
  public
    function EmptyDisplayText: string; override;
  end;

  TValidationFixture = class(TComponent)
    procedure Unbind(Sender: TObject; var Value: string; var Accept: Boolean; var ErrorMessage: string);
  end;

  TTestLookupComboBox = class(TModernDBLookupComboBox)
  public
    procedure PressKey(Key: Word; Shift: TShiftState);
  end;

procedure TTestLookupComboBox.PressKey(Key: Word; Shift: TShiftState);
begin
  KeyDown(Key, Shift);
end;

procedure TValidationFixture.Unbind(Sender: TObject; var Value: string; var Accept: Boolean;
  var ErrorMessage: string);
begin
  TModernDBEditButton(Sender).DataSource := nil;
end;

procedure Check(Condition: Boolean; const Context: string);
begin
  if not Condition then
    raise Exception.Create(Context);
end;

var
  Owner: TComponent;
  Records, Choices: TMemDataset;
  Source, ListSource: TDataSource;
  Edit: TModernDBEditButton;
  Number, Decimal: TModernDBNumberBox;
  Date: TModernDBDateEdit;
  Time, TimestampTime: TModernDBTimeEdit;
  Memo: TModernDBMemo;
  Combo: TModernDBComboBox;
  LabelControl: TModernDBText;
  CheckBox, Flag: TModernDBCheckBox;
  Lookup: TModernDBLookupComboBox;
  Failed: Boolean;
  Stamp: TDateTime;
  LookupMaster: TMemDataset;
  MasterKey: TLongintField;
  MasterLookup: TStringField;
  LookupSource: TDataSource;
  PersistentLookup: TModernDBLookupComboBox;

function TDateNullProbe.EmptyDisplayText: string;
begin
  Result := inherited EmptyDisplayText;
end;

function TTimeNullProbe.EmptyDisplayText: string;
begin
  Result := inherited EmptyDisplayText;
end;

procedure Run;
var
  Validator: TValidationFixture;
begin
  Application.Initialize;
  Owner := TComponent.Create(nil);
  try
    Records := TMemDataset.Create(Owner);
    Choices := TMemDataset.Create(Owner);
    Source := TDataSource.Create(Owner);
    ListSource := TDataSource.Create(Owner);

    Choices.FieldDefs.Add('ID', ftInteger);
    Choices.FieldDefs.Add('Name', ftString, 20);
    Choices.CreateTable;
    Choices.Open;
    Choices.AppendRecord([1, 'Shared']);
    Choices.AppendRecord([2, 'Shared']);
    Choices.AppendRecord([3, 'Other']);
    Choices.Last;
    ListSource.DataSet := Choices;

    Records.FieldDefs.Add('Code', ftString, 10);
    Records.FieldDefs.Add('Number', ftLargeint);
    Records.FieldDefs.Add('DecimalValue', ftFloat);
    Records.FieldDefs.Add('Stamp', ftDateTime);
    Records.FieldDefs.Add('Clock', ftTime);
    Records.FieldDefs.Add('Notes', ftMemo);
    Records.FieldDefs.Add('Color', ftString, 10);
    Records.FieldDefs.Add('Active', ftBoolean);
    Records.FieldDefs.Add('Flag', ftString, 1);
    Records.FieldDefs.Add('Choice', ftInteger);
    Records.CreateTable;
    Records.Open;
    Records.AppendRecord(['BR024', Int64(9007199254740993), 1.25,
      EncodeDateTime(2026, 8, 5, 21, 12, 30, 0), EncodeTime(10, 1, 0, 0),
      'First'#10'Second', 'Red', True, 'Y', 2]);
    Records.AppendRecord(['US038', Null, Null, Null, Null, Null, 'Blue', Null, 'N', 3]);
    Records.First;
    Source.DataSet := Records;

    Edit := TModernDBEditButton.Create(Owner);
    Edit.EditMask := '>LL-000;0;_';
    Edit.DataField := 'Code';
    Edit.DataSource := Source;
    Number := TModernDBNumberBox.Create(Owner);
    Number.DataField := 'Number';
    Number.DataSource := Source;
    Decimal := TModernDBNumberBox.Create(Owner);
    Decimal.ValueType := mntFloat;
    Decimal.DecimalSeparator := ',';
    Decimal.DataField := 'DecimalValue';
    Decimal.DataSource := Source;
    Date := TDateNullProbe.Create(Owner);
    Date.DisplayFormat := 'yyyy-mm-dd';
    Date.DataField := 'Stamp';
    Date.DataSource := Source;
    Time := TTimeNullProbe.Create(Owner);
    Time.TimeFormat := 'hh:nn:ss';
    Time.DataField := 'Clock';
    Time.DataSource := Source;
    Date.TextForNull := 'No date';
    Time.TextForNull := 'No time';
    Records.Last;
    Check((Date.Text = '') and (TDateNullProbe(Date).EmptyDisplayText = 'No date'),
      'Null date placeholder stays out of the editing value');
    Check((Time.Text = '') and (TTimeNullProbe(Time).EmptyDisplayText = 'No time'),
      'Null time placeholder stays out of the editing value');
    Records.First;
    TimestampTime := TModernDBTimeEdit.Create(Owner);
    TimestampTime.TimeFormat := 'hh:nn:ss';
    TimestampTime.DataField := 'Stamp';
    TimestampTime.DataSource := Source;
    Memo := TModernDBMemo.Create(Owner);
    Memo.DataField := 'Notes';
    Memo.DataSource := Source;
    Combo := TModernDBComboBox.Create(Owner);
    Combo.Items.Add('Red');
    Combo.Items.Add('Blue');
    Combo.DataField := 'Color';
    Combo.DataSource := Source;
    LabelControl := TModernDBText.Create(Owner);
    LabelControl.DataField := 'Code';
    LabelControl.DataSource := Source;
    CheckBox := TModernDBCheckBox.Create(Owner);
    CheckBox.AllowGrayed := True;
    CheckBox.DataField := 'Active';
    CheckBox.DataSource := Source;
    Flag := TModernDBCheckBox.Create(Owner);
    Flag.ValueChecked := 'Y';
    Flag.ValueUnchecked := 'N';
    Flag.DataField := 'Flag';
    Flag.DataSource := Source;
    Lookup := TModernDBLookupComboBox.Create(Owner);
    Lookup.DataField := 'Choice';
    Lookup.DataSource := Source;
    Lookup.KeyField := 'ID';
    Lookup.ListField := 'Name';
    Lookup.ListSource := ListSource;
    Lookup.DisplayEmpty := '(None)';

    Check((Edit.Text = 'BR-024') and (LabelControl.Caption = 'BR024'), 'Edit button and label');
    Check(Number.Text = '9007199254740993', 'Largeint stays exact');
    Check(Decimal.Text = '1,25', 'Number box decimal separator');
    Check(Date.Date = EncodeDate(2026, 8, 5), 'Civil date from timestamp');
    Check(SameTime(Time.Time, EncodeTime(10, 1, 0, 0)), 'Time field');
    Check(SameTime(TimestampTime.Time, EncodeTime(21, 12, 30, 0)), 'Time from timestamp');
    Check((Memo.Lines.Count = 2) and (Memo.Lines[1] = 'Second'), 'Memo loads lines');
    Check((Combo.ItemIndex = 0) and CheckBox.Checked and Flag.Checked, 'Combo and checkboxes');
    Check((Lookup.Items.Count = 3) and (Lookup.ItemIndex = 1) and VarSameValue(Lookup.KeyValue, 2),
      'Lookup matches key with duplicate captions');
    Check(Choices.FieldByName('ID').AsInteger = 3, 'Lookup preserves list cursor');

    Source.AutoEdit := False;
    Lookup.ItemIndex := 0;
    Combo.ItemIndex := 1;
    CheckBox.Click;
    Memo.SelectAll;
    Memo.SelText := 'Blocked';
    Check((Lookup.ItemIndex = 1) and (Combo.ItemIndex = 0) and CheckBox.Checked and
      (Memo.Lines.Count = 2) and (Records.State = dsBrowse), 'AutoEdit vetoes mutations');

    Source.AutoEdit := True;
    Edit.SelectAll;
    Edit.SelText := 'MX1';
    Failed := False;
    try
      Records.Post;
    except
      on E: EDatabaseError do
        Failed := True;
    end;
    Check(Failed and Edit.Invalid, 'Post validates masked editor');
    Edit.SelectAll;
    Edit.SelText := 'MX126';
    Number.SelectAll;
    Number.SelText := '9007199254740995';
    Decimal.Text := '2,5';
    Date.Date := EncodeDate(2026, 8, 6);
    Time.Time := EncodeTime(8, 9, 10, 0);
    Memo.Lines[0] := 'Updated';
    Combo.ItemIndex := 1;
    CheckBox.State := cbGrayed;
    Flag.Checked := False;
    Lookup.ItemIndex := 0;
    Records.Post;

    Check((Edit.Field.AsString = 'MX126') and (LabelControl.Caption = 'MX126'), 'Masked value and live label');
    Check(Number.Field.AsLargeInt = 9007199254740995, 'Posts Int64 without conversion through Double');
    Check(Decimal.Field.AsFloat = 2.5, 'Posts localized decimal as numeric field');
    Stamp := Date.Field.AsDateTime;
    Check(SameDate(Stamp, EncodeDate(2026, 8, 6)) and SameTime(Stamp, EncodeTime(21, 12, 30, 0)),
      'Date change preserves timestamp time');
    Check(SameTime(Time.Field.AsDateTime, EncodeTime(8, 9, 10, 0)), 'Posts time field');
    Check((Memo.Field.AsString = 'Updated'#10'Second') and (Combo.Field.AsString = 'Blue'),
      'Posts memo and combo');
    Check(CheckBox.Field.IsNull and (Flag.Field.AsString = 'N'), 'Posts null and mapped checkbox');
    Check(Lookup.Field.AsInteger = 1, 'Posts selected key even when captions are identical');

    Records.Edit;
    Date.Date := EncodeDate(2026, 8, 7);
    TimestampTime.Time := EncodeTime(14, 22, 0, 0);
    Records.Post;
    Stamp := Date.Field.AsDateTime;
    Check(SameDate(Stamp, EncodeDate(2026, 8, 7)) and SameTime(Stamp, EncodeTime(14, 22, 0, 0)),
      'Two editors can post distinct parts of a timestamp together');

    LookupMaster := TMemDataset.Create(Owner);
    LookupMaster.FieldDefs.Add('RegionID', ftInteger);
    MasterKey := TLongintField.Create(LookupMaster);
    MasterKey.FieldName := 'RegionID';
    MasterKey.DataSet := LookupMaster;
    MasterLookup := TStringField.Create(LookupMaster);
    MasterLookup.FieldKind := fkLookup;
    MasterLookup.FieldName := 'RegionName';
    MasterLookup.Size := 20;
    MasterLookup.KeyFields := 'RegionID';
    MasterLookup.LookupDataSet := Choices;
    MasterLookup.LookupKeyFields := 'ID';
    MasterLookup.LookupResultField := 'Name';
    MasterLookup.DataSet := LookupMaster;
    LookupMaster.CreateTable;
    LookupMaster.Open;
    LookupMaster.AppendRecord([2]);
    LookupSource := TDataSource.Create(Owner);
    LookupSource.DataSet := LookupMaster;
    PersistentLookup := TModernDBLookupComboBox.Create(Owner);
    PersistentLookup.DataField := 'RegionName';
    PersistentLookup.DataSource := LookupSource;
    Check((PersistentLookup.ItemIndex = 1) and (PersistentLookup.Text = 'Shared'), 'Persistent lookup field');
    PersistentLookup.ItemIndex := 2;
    LookupMaster.Post;
    Check((MasterKey.AsInteger = 3) and (PersistentLookup.Text = 'Other'), 'Persistent lookup posts underlying key');
    PersistentLookup.Free;
    LookupSource.Free;
    LookupMaster.Free;

    Records.Next;
    Check((Number.Text = '') and Date.IsEmpty and Time.IsEmpty and (Memo.Text = '') and
      (CheckBox.State = cbGrayed) and (Lookup.Text = 'Other'), 'Navigation and null values');
    Lookup.ReadOnly := True;
    Lookup.KeyValue := 1;
    Check((Lookup.ItemIndex = 2) and (Records.State = dsBrowse), 'Lookup ReadOnly vetoes selection');
    Lookup.ReadOnly := False;
    Lookup.KeyValue := Null;
    Lookup.EditingDone;
    Check(Lookup.Field.IsNull, 'Lookup clears field');
    Records.Cancel;
    Check((Lookup.ItemIndex = 2) and (Lookup.Field.AsInteger = 3), 'Cancel restores lookup');

    Choices.Edit;
    Choices.FieldByName('Name').AsString := 'Renamed';
    Choices.Post;
    Check(Lookup.Text = 'Renamed', 'List record changes refresh the display');
    Choices.Close;
    Check((Lookup.Items.Count = 0) and (Lookup.Text = '(None)'), 'List close clears choices');
    Choices.Open;
    Check(Lookup.Items.Count = 3, 'List reopens');
    FreeAndNil(ListSource);
    Check((Lookup.ListSource = nil) and (Lookup.Items.Count = 0), 'List source removal');
    Validator := TValidationFixture.Create(Owner);
    Edit.OnValidate := @Validator.Unbind;
    Records.Edit;
    Edit.Text := 'CA087';
    Failed := False;
    try
      Records.Post;
    except
      on E: EDatabaseError do
        Failed := True;
    end;
    Check(Failed and (Edit.Field = nil) and (Edit.Text = '') and
      (Records.FieldByName('Code').AsString = 'US038'), 'Validation cannot write after rebinding');
    Records.Cancel;
    Edit.OnValidate := nil;
    Edit.DataSource := Source;

    FreeAndNil(Source);
    Check((Memo.Field = nil) and (Lookup.Field = nil) and (Number.Text = '') and (LabelControl.Caption = ''),
      'Data source removal');
  finally
    Owner.Free;
  end;
end;

procedure RunLookupParityTests;
var
  Owner: TComponent;
  Master, ListData, EmptyList: TMemDataset;
  MasterSource, ListSource, EmptySource: TDataSource;
  Lookup: TTestLookupComboBox;
  Streamed, Loaded: TModernDBLookupComboBox;
  BinStream, TextStream, ReloadStream: TMemoryStream;
  LfmText: string;
begin
  Owner := TComponent.Create(nil);
  try
    ListData := TMemDataset.Create(Owner);
    ListData.FieldDefs.Add('ID', ftInteger);
    ListData.FieldDefs.Add('Code', ftString, 10);
    ListData.FieldDefs.Add('Name', ftString, 20);
    ListData.CreateTable;
    ListData.Open;
    ListData.AppendRecord([1, 'C01', 'Alpha']);
    ListData.AppendRecord([2, 'C02', 'Beta']);
    ListData.AppendRecord([3, 'C03', 'Gamma']);
    ListData.Last;
    ListSource := TDataSource.Create(Owner);
    ListSource.DataSet := ListData;

    EmptyList := TMemDataset.Create(Owner);
    EmptyList.FieldDefs.Add('ID', ftInteger);
    EmptyList.FieldDefs.Add('Name', ftString, 20);
    EmptyList.CreateTable;
    EmptyList.Open;
    EmptySource := TDataSource.Create(Owner);
    EmptySource.DataSet := EmptyList;

    Master := TMemDataset.Create(Owner);
    Master.FieldDefs.Add('Choice', ftInteger);
    Master.CreateTable;
    Master.Open;
    Master.AppendRecord([2]);
    Master.AppendRecord([1]);
    Master.First;
    MasterSource := TDataSource.Create(Owner);
    MasterSource.DataSet := Master;

    Lookup := TTestLookupComboBox.Create(Owner);
    Lookup.DataField := 'Choice';
    Lookup.DataSource := MasterSource;
    Lookup.KeyField := 'ID';
    Lookup.ListField := 'Code;Name';
    Lookup.ListSource := ListSource;

    Check((Lookup.ListFieldIndex = 0) and (Lookup.Text = 'C02') and (Lookup.Items[0] = 'C01'),
      'ListFieldIndex 0 selects first semicolon-separated field');
    Lookup.ListFieldIndex := 1;
    Check((Lookup.Text = 'Beta') and (Lookup.Items[0] = 'Alpha'),
      'ListFieldIndex 1 selects second semicolon-separated field');
    Lookup.ListFieldIndex := 5;
    Check(Lookup.Text = 'C02', 'Out-of-range ListFieldIndex falls back to first field');
    Lookup.ListFieldIndex := -1;
    Check(Lookup.Text = 'C02', 'Negative ListFieldIndex falls back to first field');
    Lookup.ListFieldIndex := 1;

    Check((not Lookup.ScrollListDataset) and (ListData.FieldByName('ID').AsInteger = 3),
      'ScrollListDataset defaults to False and leaves list cursor unchanged');
    Lookup.ScrollListDataset := True;
    Check(ListData.FieldByName('ID').AsInteger = 2,
      'Enabling ScrollListDataset locates current key');
    Master.Next;
    Check((Lookup.Text = 'Alpha') and (ListData.FieldByName('ID').AsInteger = 1),
      'ScrollListDataset follows master navigation');
    Lookup.ItemIndex := 2;
    Check(ListData.FieldByName('ID').AsInteger = 3,
      'ScrollListDataset locates selected item');
    Master.Cancel;
    Check((Lookup.Text = 'Alpha') and (ListData.FieldByName('ID').AsInteger = 1),
      'Cancel restores list cursor when ScrollListDataset is enabled');
    Lookup.ReadOnly := True;
    Lookup.ItemIndex := 2;
    Check((Lookup.ItemIndex = 0) and (ListData.FieldByName('ID').AsInteger = 1),
      'ReadOnly prevents scrolling the list dataset');
    Lookup.ReadOnly := False;

    Lookup.DisplayEmpty := '(All)';
    Lookup.EmptyValue := '0';
    Check((Lookup.Items.Count = 4) and (Lookup.Items[0] = '(All)') and (Lookup.ItemIndex = 1),
      'EmptyValue prepends DisplayEmpty entry');
    Lookup.ItemIndex := 0;
    Master.Post;
    Check((Master.FieldByName('Choice').AsInteger = 0) and (Lookup.ItemIndex = 0) and
      (Lookup.Text = '(All)'), 'Selecting EmptyValue stores its value and maps back on reload');
    Lookup.EmptyValue := 'NONE';
    Check((Lookup.Items.Count = 4) and (Lookup.ItemIndex = -1) and (Lookup.Text = '(All)'),
      'Non-numeric EmptyValue does not fail against integer field');
    Lookup.EmptyValue := '0';
    Lookup.DisplayEmpty := '(None)';
    Check((Lookup.Items[0] = '(None)') and (Lookup.Text = '(None)'),
      'Changing DisplayEmpty refreshes EmptyValue caption');

    Lookup.NullValueKey := ShortCut(VK_DELETE, [ssCtrl]);
    Lookup.ReadOnly := True;
    Lookup.PressKey(VK_DELETE, [ssCtrl]);
    Check(not Master.FieldByName('Choice').IsNull, 'NullValueKey respects ReadOnly');
    Lookup.ReadOnly := False;
    Lookup.PressKey(VK_DELETE, [ssCtrl]);
    Check(Master.FieldByName('Choice').IsNull and (Lookup.ItemIndex = -1),
      'NullValueKey clears bound field to NULL');
    Master.Post;

    Master.First;
    Check((Lookup.ItemIndex = 2) and (Lookup.Text = 'Beta'), 'Back to first record');
    Lookup.LookupCache := True;
    ListData.Locate('ID', 2, []);
    ListData.Edit;
    ListData.FieldByName('Name').AsString := 'BetaUpdated';
    ListData.Post;
    Check(Lookup.Text = 'Beta', 'LookupCache keeps cached list across record edits');
    ListData.Close;
    Check(Lookup.Items.Count = 0, 'Closing list dataset clears cached items');
    ListData.Open;
    Check((Lookup.Items.Count = 4) and (Lookup.Text = 'BetaUpdated'),
      'Reopening list dataset reloads cache');
    ListData.Locate('ID', 2, []);
    ListData.Edit;
    ListData.FieldByName('Name').AsString := 'BetaLive';
    ListData.Post;
    Check(Lookup.Text = 'BetaUpdated', 'Cache still shields edits after reload');
    Lookup.LookupCache := False;
    Check(Lookup.Text = 'BetaLive', 'Disabling LookupCache refreshes immediately');

    Lookup.ListField := 'Name';
    Lookup.ListFieldIndex := 0;
    Lookup.ListSource := EmptySource;
    Check((Lookup.Items.Count = 1) and (Lookup.Items[0] = '(None)'),
      'Active empty list dataset still exposes EmptyValue entry');

    RegisterClass(TModernDBLookupComboBox);
    Streamed := TModernDBLookupComboBox.Create(nil);
    Loaded := TModernDBLookupComboBox.Create(nil);
    BinStream := TMemoryStream.Create;
    TextStream := TMemoryStream.Create;
    ReloadStream := TMemoryStream.Create;
    try
      Streamed.Name := 'LookupStream';
      Streamed.ListField := 'Code;Name';
      Streamed.ListFieldIndex := 1;
      Streamed.DisplayEmpty := '(None)';
      Streamed.EmptyValue := '0';
      Streamed.ScrollListDataset := True;
      Streamed.LookupCache := True;
      Streamed.NullValueKey := ShortCut(VK_DELETE, [ssCtrl]);

      BinStream.WriteComponent(Streamed);
      BinStream.Position := 0;
      ObjectBinaryToText(BinStream, TextStream);
      SetString(LfmText, PAnsiChar(TextStream.Memory), TextStream.Size);
      Check((Pos('ListFieldIndex = 1', LfmText) > 0) and
        (Pos('EmptyValue = ''0''', LfmText) > 0) and
        (Pos('ScrollListDataset = True', LfmText) > 0) and
        (Pos('LookupCache = True', LfmText) > 0) and
        (Pos('NullValueKey = ', LfmText) > 0),
        'Lookup parity properties serialize to LFM');

      TextStream.Position := 0;
      ObjectTextToBinary(TextStream, ReloadStream);
      ReloadStream.Position := 0;
      ReloadStream.ReadComponent(Loaded);
      Check((Loaded.ListFieldIndex = 1) and (Loaded.EmptyValue = '0') and
        Loaded.ScrollListDataset and Loaded.LookupCache and
        (Loaded.NullValueKey = ShortCut(VK_DELETE, [ssCtrl])),
        'Lookup parity properties deserialize from LFM');
    finally
      ReloadStream.Free;
      TextStream.Free;
      BinStream.Free;
      Loaded.Free;
      Streamed.Free;
    end;
  finally
    Owner.Free;
  end;
  WriteLn('Modern data-aware controls tests passed.');
end;

begin
  try
    Run;
    RunLookupParityTests;
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
