program ModernComboExTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Graphics, Controls, ImgList,
  ModernComboBoxEx;

type
  TComboAccess = class(TModernComboBoxEx)
  public
    property EffectiveImageIndex: TImageIndex read EffectiveLeadingImageIndex;
  end;

procedure Check(Condition: Boolean; const MessageText: string);
begin
  if not Condition then
    raise Exception.Create(MessageText);
end;

var
  Combo: TComboAccess;
  Restored: TModernComboBoxEx;
  Entry: TModernComboExItem;
  Stream: TMemoryStream;
  Images: TImageList;
  Icon: TBitmap;
begin
  Application.Initialize;
  Combo := TComboAccess.Create(nil);
  Stream := TMemoryStream.Create;
  Images := TImageList.Create(nil);
  Icon := TBitmap.Create;
  try
    Icon.SetSize(16, 16);
    Icon.Canvas.Brush.Color := clRed;
    Icon.Canvas.FillRect(0, 0, 16, 16);
    Images.Add(Icon, nil);
    Images.Add(Icon, nil);
    Combo.Images := Images;
    Combo.ItemsEx.BeginUpdate;
    try
      Combo.ItemsEx.AddItem('Zürich', 0);
      Entry := Combo.ItemsEx.AddItem('東京', 0, 0, 1, 2);
      Combo.ItemsEx.AddItem('東京');
    finally
      Combo.ItemsEx.EndUpdate;
    end;
    Combo.ItemIndex := 1;
    Check(Combo.EffectiveImageIndex = 1, 'Selected image overrides the normal image');
    Entry.SelectedImageIndex := 4;
    Check(Combo.EffectiveImageIndex = 0, 'Invalid selected image falls back');
    Entry.SelectedImageIndex := 1;
    Entry.Index := 2;
    Check((Combo.ItemIndex = 2) and (Combo.ItemExAt(2) = Entry),
      'Moving a duplicate caption preserves the selected item');
    Entry.Caption := 'Aarhus';
    Combo.Sorted := True;
    Check((Combo.ItemIndex = 0) and (Combo.ItemExAt(0) = Entry) and
      (Combo.Text = 'Aarhus'), 'Sorting and renaming preserve selection identity');

    Combo.Images := nil;
    Combo.ItemsEx := Combo.ItemsEx;
    Stream.WriteComponent(Combo);
    Stream.Position := 0;
    RegisterClass(TComboAccess);
    Restored := TModernComboBoxEx(Stream.ReadComponent(nil));
    try
      Check((Restored.Items.Count = 3) and (Restored.ItemsEx.Count = 3) and
        (Restored.Text = 'Aarhus') and (Restored.ItemIndex = 0),
        'Streaming restores the generated list and selection');
      Entry := Restored.ItemExAt(0);
      Check((Entry.Indent = 2) and (Entry.ImageIndex = 0) and
        (Entry.SelectedImageIndex = 1) and (Entry.OverlayImageIndex = 0),
        'Streaming restores the image and indent properties');
      Entry.Free;
      Check((Restored.Items.Count = 2) and (Restored.ItemIndex = -1) and
        (Restored.Text = ''), 'Deleting the selected item clears the selection');
    finally
      Restored.Free;
    end;
    WriteLn('PASS: extended combo images, item identity and streaming');
  finally
    Icon.Free;
    Images.Free;
    Stream.Free;
    Combo.Free;
  end;
end.
