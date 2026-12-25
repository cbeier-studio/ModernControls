program ModernDBEditTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, SysUtils, DB, MemDS, LCLType, ModernDBEdit;

type
  TTestEdit = class(TModernDBEdit)
  public
    procedure EnterEditor;
    procedure LeaveEditor;
    procedure PressEscape;
  end;

procedure TTestEdit.EnterEditor;
begin
  DoEnter;
end;

procedure TTestEdit.LeaveEditor;
begin
  DoExit;
end;

procedure TTestEdit.PressEscape;
var
  Key: Word;
begin
  Key := VK_ESCAPE;
  KeyDown(Key, []);
end;

procedure Check(Condition: Boolean; const Context: string);
begin
  if not Condition then
    raise Exception.Create(Context);
end;

var
  Records: TMemDataset;
  Source: TDataSource;
  Editor: TTestEdit;
  Rejected: Boolean;
begin
  Application.Initialize;
  Records := TMemDataset.Create(nil);
  Source := TDataSource.Create(nil);
  Editor := TTestEdit.Create(nil);
  try
    Records.FieldDefs.Add('Code', ftString, 5);
    Records.CreateTable;
    Records.Open;
    Records.AppendRecord(['BR024']);
    Records.AppendRecord(['US038']);
    Records.First;
    Source.DataSet := Records;
    Editor.DataField := 'Code';
    Editor.DataSource := Source;
    Editor.Field.EditMask := '>LL-000;0;_';
    Check(Editor.Text = 'BR024', 'Browse text');
    Editor.EnterEditor;
    Check(Editor.Text = 'BR-024', 'Field edit mask');
    Editor.SelectAll;
    Editor.SelText := 'MX1';
    Check(Records.State = dsEdit, 'AutoEdit');
    Check(Editor.Field.AsString = 'BR024', 'Buffered edit');

    Rejected := False;
    try
      Records.Post;
    except
      on E: EDatabaseError do
        Rejected := True;
    end;
    Check(Rejected and Editor.Invalid, 'Dataset post must validate the candidate');
    Rejected := False;
    try
      Records.Post;
    except
      on E: EDatabaseError do
        Rejected := True;
    end;
    Check(Rejected, 'The invalid candidate must remain pending after rejection');

    Editor.SelectAll;
    Editor.SelText := 'MX126';
    Records.Post;
    Check(Editor.Field.AsString = 'MX126', 'Mask literals excluded from storage');
    Editor.LeaveEditor;
    Check(Editor.Text = 'MX126', 'Display text after exit');

    Records.Next;
    Check(Editor.Text = 'US038', 'Navigation');
    Editor.EnterEditor;
    Editor.SelectAll;
    Editor.SelText := 'CA047';
    Editor.PressEscape;
    Check(Editor.Text = 'US-038', 'Escape restores the field');
    Editor.SelectAll;
    Editor.SelText := 'CA049';
    Records.Cancel;
    Check(Editor.Text = 'US-038', 'Dataset Cancel restores the field');

    Source.AutoEdit := False;
    Editor.Clear;
    Check((Records.State = dsBrowse) and (Editor.Text = 'US-038'), 'AutoEdit False');
    Records.Edit;
    Editor.SelectAll;
    Editor.SelText := 'CA051';
    Editor.LeaveEditor;
    Check((Records.State = dsEdit) and (Editor.Field.AsString = 'CA051'), 'Exit updates the field');
    Records.Cancel;
    Check(Editor.Text = 'US038', 'Cancel after exit');

    Editor.ReadOnly := True;
    Records.Edit;
    Editor.Clear;
    Check(Editor.Text = 'US038', 'ReadOnly');
    Records.Cancel;
    Records.Close;
    Check((Editor.Field = nil) and (Editor.Text = ''), 'Dataset close');
    Records.Open;
    Check(Editor.Field <> nil, 'Dataset reopen');
    Editor.ReadOnly := False;
    Editor.Field.EditMask := '';
    Records.Edit;
    Editor.SelectAll;
    Editor.SelText := '123456';
    Check(Editor.Text = '12345', 'Unmasked input uses field size by default');
    Editor.EditingDone;
    Check((Records.State = dsEdit) and (Editor.Field.AsString = '12345'), 'EditingDone updates the field');
    Records.Cancel;

    FreeAndNil(Source);
    Check((Editor.DataSource = nil) and (Editor.Field = nil) and (Editor.Text = ''), 'Source destruction');
  finally
    Editor.Free;
    Source.Free;
    Records.Free;
  end;
  WriteLn('ModernDBEdit tests passed.');
end.
