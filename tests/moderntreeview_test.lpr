program ModernTreeViewTest;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Controls, Graphics, ImgList, StdCtrls,
  Types, LCLType, ModernThemeManager, ModernTreeView, ModernScrollBar;

{$R ../icons/moderntreeview_palette.res}

type
  TStreamingRoot = class(TComponent)
  protected
    procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
  end;

  TTreeViewAccess = class(TModernTreeView)
  public
    procedure SimulateDesignMode(Value: Boolean);
    procedure Render(Bitmap: TBitmap);
    procedure SimulateMouseDown(Button: TMouseButton; X, Y: Integer;
      Shift: TShiftState = [ssLeft]);
    procedure SimulateMouseMove(X, Y: Integer; Shift: TShiftState = []);
    procedure SimulateMouseLeave;
    procedure SimulateDblClick;
    procedure SimulateKeyDown(var Key: Word; Shift: TShiftState = []);
    procedure SimulateUTF8KeyPress(var Key: TUTF8Char);
    function SimulateMouseWheel(WheelDelta: Integer; Shift: TShiftState = []): Boolean;
    procedure SimulateScale(NewPPI: Integer);
  end;

  TEventRecorder = class
  public
    ChangingCount: Integer;
    ChangeCount: Integer;
    SelectionChangedCount: Integer;
    ExpandingCount: Integer;
    ExpandedCount: Integer;
    CollapsingCount: Integer;
    CollapsedCount: Integer;
    CheckChangingCount: Integer;
    NodeCheckCount: Integer;
    AdditionCount: Integer;
    DeletionCount: Integer;
    CustomDrawCount, FormatCount: Integer;
    AdvDrawPreCount: Integer;
    AdvDrawPostCount: Integer;
    LastNode: TModernTreeNode;
    LastCheckState: TCheckBoxState;
    VetoChange: Boolean;
    VetoExpand: Boolean;
    VetoCollapse: Boolean;
    VetoCheck: Boolean;
    ClearOnCheckChanging: Boolean;
    SuppressDefaultDraw: Boolean;
    LazyPopulateOnExpand: Boolean;
    procedure HandleChanging(Sender: TObject; Node: TModernTreeNode; var Allow: Boolean);
    procedure HandleChange(Sender: TObject; Node: TModernTreeNode);
    procedure HandleSelectionChanged(Sender: TObject);
    procedure HandleExpanding(Sender: TObject; Node: TModernTreeNode; var Allow: Boolean);
    procedure HandleExpanded(Sender: TObject; Node: TModernTreeNode);
    procedure HandleCollapsing(Sender: TObject; Node: TModernTreeNode; var Allow: Boolean);
    procedure HandleCollapsed(Sender: TObject; Node: TModernTreeNode);
    procedure HandleCheckChanging(Sender: TObject; Node: TModernTreeNode;
      NewState: TCheckBoxState; var Allow: Boolean);
    procedure HandleNodeCheck(Sender: TObject; Node: TModernTreeNode);
    procedure HandleAddition(Sender: TObject; Node: TModernTreeNode);
    procedure HandleDeletion(Sender: TObject; Node: TModernTreeNode);
    procedure HandleCompareReverse(Sender: TObject; Node1, Node2: TModernTreeNode;
      var Compare: Integer);
    procedure FormatNodeText(Sender: TModernTreeView; Node: TModernTreeNode;
      State: TModernTreeDrawStates; var Text: string);
    procedure HandleCustomDrawItem(Sender: TModernTreeView; Node: TModernTreeNode;
      State: TModernTreeDrawStates; var DefaultDraw: Boolean);
    procedure HandleAdvancedCustomDrawItem(Sender: TModernTreeView; Node: TModernTreeNode;
      State: TModernTreeDrawStates; Stage: TModernTreeDrawStage;
      var PaintImages, DefaultDraw: Boolean);
  end;

procedure Check(Condition: Boolean; const Msg: string);
begin
  if not Condition then
    raise Exception.Create(Msg);
end;

procedure TTreeViewAccess.SimulateDesignMode(Value: Boolean);
begin
  SetDesigning(Value);
  InvalidateLayout;
end;

procedure TEventRecorder.FormatNodeText(Sender: TModernTreeView; Node: TModernTreeNode;
  State: TModernTreeDrawStates; var Text: string);
begin
  Inc(FormatCount);
  Text := 'Formatted node with bold text';
  Sender.Canvas.Font.Style := Sender.Canvas.Font.Style + [fsBold];
  Sender.Canvas.Font.Color := clRed;
end;

procedure TStreamingRoot.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
  I: Integer;
begin
  for I := 0 to ComponentCount - 1 do
    Proc(Components[I]);
end;

procedure TTreeViewAccess.Render(Bitmap: TBitmap);
begin
  Bitmap.SetSize(Width, Height);
  Canvas.Handle := Bitmap.Canvas.Handle;
  try
    Paint;
  finally
    Canvas.Handle := 0;
  end;
end;

procedure TTreeViewAccess.SimulateMouseDown(Button: TMouseButton; X, Y: Integer;
  Shift: TShiftState);
begin
  MouseDown(Button, Shift, X, Y);
end;

procedure TTreeViewAccess.SimulateMouseMove(X, Y: Integer; Shift: TShiftState);
begin
  MouseMove(Shift, X, Y);
end;

procedure TTreeViewAccess.SimulateMouseLeave;
begin
  MouseLeave;
end;

procedure TTreeViewAccess.SimulateDblClick;
begin
  DblClick;
end;

procedure TTreeViewAccess.SimulateKeyDown(var Key: Word; Shift: TShiftState);
begin
  KeyDown(Key, Shift);
end;

procedure TTreeViewAccess.SimulateUTF8KeyPress(var Key: TUTF8Char);
begin
  UTF8KeyPress(Key);
end;

function TTreeViewAccess.SimulateMouseWheel(WheelDelta: Integer;
  Shift: TShiftState): Boolean;
begin
  Result := DoMouseWheel(Shift, WheelDelta, Point(Width div 2, Height div 2));
end;

procedure TTreeViewAccess.SimulateScale(NewPPI: Integer);
var
  OldPPI: Integer;
begin
  OldPPI := Font.PixelsPerInch;
  if OldPPI <= 0 then
    OldPPI := 96;
  Font.PixelsPerInch := NewPPI;
  ChangeScale(NewPPI, OldPPI);
end;

procedure TEventRecorder.HandleChanging(Sender: TObject; Node: TModernTreeNode;
  var Allow: Boolean);
begin
  Inc(ChangingCount);
  LastNode := Node;
  if VetoChange then
    Allow := False;
end;

procedure TEventRecorder.HandleChange(Sender: TObject; Node: TModernTreeNode);
begin
  Inc(ChangeCount);
  LastNode := Node;
end;

procedure TEventRecorder.HandleSelectionChanged(Sender: TObject);
begin
  Inc(SelectionChangedCount);
end;

procedure TEventRecorder.HandleExpanding(Sender: TObject; Node: TModernTreeNode;
  var Allow: Boolean);
begin
  Inc(ExpandingCount);
  LastNode := Node;
  if VetoExpand then
  begin
    Allow := False;
    Exit;
  end;
  if LazyPopulateOnExpand and (Node.Count = 0) then
  begin
    LazyPopulateOnExpand := False;
    Node.Owner.AddChild(Node, 'Lazy Child A');
    Node.Owner.AddChild(Node, 'Lazy Child B');
  end;
end;

procedure TEventRecorder.HandleExpanded(Sender: TObject; Node: TModernTreeNode);
begin
  Inc(ExpandedCount);
  LastNode := Node;
end;

procedure TEventRecorder.HandleCollapsing(Sender: TObject; Node: TModernTreeNode;
  var Allow: Boolean);
begin
  Inc(CollapsingCount);
  LastNode := Node;
  if VetoCollapse then
    Allow := False;
end;

procedure TEventRecorder.HandleCollapsed(Sender: TObject; Node: TModernTreeNode);
begin
  Inc(CollapsedCount);
  LastNode := Node;
end;

procedure TEventRecorder.HandleCheckChanging(Sender: TObject; Node: TModernTreeNode;
  NewState: TCheckBoxState; var Allow: Boolean);
begin
  Inc(CheckChangingCount);
  LastNode := Node;
  LastCheckState := NewState;
  if ClearOnCheckChanging then
  begin
    ClearOnCheckChanging := False;
    TModernTreeView(Sender).Items.Clear;
    Exit;
  end;
  if VetoCheck then
    Allow := False;
end;

procedure TEventRecorder.HandleNodeCheck(Sender: TObject; Node: TModernTreeNode);
begin
  Inc(NodeCheckCount);
  LastNode := Node;
end;

procedure TEventRecorder.HandleAddition(Sender: TObject; Node: TModernTreeNode);
begin
  Inc(AdditionCount);
end;

procedure TEventRecorder.HandleDeletion(Sender: TObject; Node: TModernTreeNode);
begin
  Inc(DeletionCount);
end;

procedure TEventRecorder.HandleCompareReverse(Sender: TObject;
  Node1, Node2: TModernTreeNode; var Compare: Integer);
begin
  Compare := -CompareText(Node1.Text, Node2.Text);
end;

procedure TEventRecorder.HandleCustomDrawItem(Sender: TModernTreeView;
  Node: TModernTreeNode; State: TModernTreeDrawStates; var DefaultDraw: Boolean);
begin
  Inc(CustomDrawCount);
  if SuppressDefaultDraw then
    DefaultDraw := False;
end;

procedure TEventRecorder.HandleAdvancedCustomDrawItem(Sender: TModernTreeView;
  Node: TModernTreeNode; State: TModernTreeDrawStates; Stage: TModernTreeDrawStage;
  var PaintImages, DefaultDraw: Boolean);
begin
  if Stage = mtdsPrePaint then
    Inc(AdvDrawPreCount)
  else if Stage = mtdsPostPaint then
    Inc(AdvDrawPostCount);
end;

function CountColorDiffPixels(Bmp: TBitmap; const R: TRect; BaseColor: TColor): Integer;
var
  X, Y: Integer;
  BaseRGB: TColor;
begin
  Result := 0;
  BaseRGB := ColorToRGB(BaseColor);
  for Y := R.Top to R.Bottom - 1 do
    for X := R.Left to R.Right - 1 do
      if (X >= 0) and (Y >= 0) and (X < Bmp.Width) and (Y < Bmp.Height) then
        if ColorToRGB(Bmp.Canvas.Pixels[X, Y]) <> BaseRGB then
          Inc(Result);
end;

procedure TestPaletteResources;
const
  ResNames: array[0..2] of string = (
    'TMODERNTREEVIEW',
    'TMODERNTREEVIEW_150',
    'TMODERNTREEVIEW_200'
  );
  ExpectedSizes: array[0..2] of Integer = (24, 36, 48);
var
  I: Integer;
  Stream: TResourceStream;
  Img: TPortableNetworkGraphic;
begin
  for I := 0 to High(ResNames) do
  begin
    Stream := TResourceStream.Create(HInstance, ResNames[I], RT_RCDATA);
    try
      Img := TPortableNetworkGraphic.Create;
      try
        Img.LoadFromStream(Stream);
        Check(Img.Width = ExpectedSizes[I],
          Format('%s width expected %d got %d', [ResNames[I], ExpectedSizes[I], Img.Width]));
        Check(Img.Height = ExpectedSizes[I],
          Format('%s height expected %d got %d', [ResNames[I], ExpectedSizes[I], Img.Height]));
      finally
        Img.Free;
      end;
    finally
      Stream.Free;
    end;
  end;
end;

procedure TestHierarchyAndNavigation;
var
  Tree: TTreeViewAccess;
  Rec: TEventRecorder;
  RootA, RootB, RootC, Child1, Child2, Grand1: TModernTreeNode;
  MS: TMemoryStream;
  Tree2: TTreeViewAccess;
begin
  Tree := TTreeViewAccess.Create(nil);
  Rec := TEventRecorder.Create;
  try
    Tree.OnAddition := @Rec.HandleAddition;
    Tree.OnDeletion := @Rec.HandleDeletion;

    RootB := Tree.Items.Add(nil, 'Beta');
    RootA := Tree.Items.AddFirst(RootB, 'Alpha');
    RootC := Tree.Items.InsertBehind(RootB, 'Gamma');
    Child2 := Tree.Items.AddChildObject(RootA, 'Child 2', Pointer(PtrInt(202)));
    Child1 := Tree.Items.AddChildFirst(RootA, 'Child 1');
    Grand1 := Tree.Items.AddChild(Child1, 'Grandchild — Árvore');

    Check(Rec.AdditionCount = 6, 'Addition event count');
    Check(Tree.Items.Count = 6, 'Total node count');
    Check(Tree.Items.TopLvlCount = 3, 'Top-level count');
    Check(Tree.Items.TopLvlItems[0] = RootA, 'First root is Alpha');
    Check(Tree.Items.TopLvlItems[1] = RootB, 'Second root is Beta');
    Check(Tree.Items.TopLvlItems[2] = RootC, 'Third root is Gamma');
    Check(RootA.Count = 2, 'RootA children count');
    Check(RootA[0] = Child1, 'Child1 is first child');
    Check(RootA[1] = Child2, 'Child2 is second child');
    Check(Grand1.Level = 2, 'Grand1 level');
    Check(Grand1.HasAsParent(RootA), 'Grand1 has RootA as ancestor');
    Check(not RootA.HasAsParent(Grand1), 'RootA does not have Grand1 as ancestor');
    Check(Grand1.GetTextPath('/') = 'Alpha/Child 1/Grandchild — Árvore', 'Text path');
    Check(Tree.Items.FindNodeWithTextPath('Alpha/Child 1/Grandchild — Árvore') = Grand1,
      'FindNodeWithTextPath');
    Check(Tree.Items.FindNodeWithData(Pointer(PtrInt(202))) = Child2, 'FindNodeWithData');
    Check(Tree.Items.FindTopLvlNode('Gamma') = RootC, 'FindTopLvlNode');
    Check(Tree.Items[0] = RootA, 'AbsoluteIndex 0');
    Check(Tree.Items[1] = Child1, 'AbsoluteIndex 1');
    Check(Tree.Items[2] = Grand1, 'AbsoluteIndex 2');
    Check(Tree.Items[3] = Child2, 'AbsoluteIndex 3');
    Check(RootA.GetNext = Child1, 'GetNext into child');
    Check(Grand1.GetNext = Child2, 'GetNext back up to uncle');
    Check(Child2.GetPrev = Grand1, 'GetPrev into deepest sibling child');
    Check(Tree.Items.GetLastSubNode = RootC, 'GetLastSubNode');

    { MoveTo: guard moving parent into descendant }
    RootA.MoveTo(Grand1, mtaAttachAddChild);
    Check(RootA.Parent = nil, 'Cannot move node into own descendant');

    { MoveTo valid reparenting }
    Child2.MoveTo(RootB, mtaAttachAddChild);
    Check(Child2.Parent = RootB, 'Child2 moved under RootB');
    Check(RootA.Count = 1, 'RootA now has 1 child');
    Check(RootB.Count = 1, 'RootB now has 1 child');

    { Text stream SaveToStream / LoadFromStream }
    MS := TMemoryStream.Create;
    Tree2 := TTreeViewAccess.Create(nil);
    try
      Tree.Items.SaveToStream(MS);
      MS.Position := 0;
      Tree2.Items.LoadFromStream(MS);
      Check(Tree2.Items.Count = 6, 'Loaded count matches');
      Check(Tree2.Items.FindNodeWithTextPath('Alpha/Child 1/Grandchild — Árvore') <> nil,
        'Loaded Unicode path matches');
      Check(Tree2.Items.FindNodeWithTextPath('Beta/Child 2') <> nil,
        'Loaded moved child path matches');
    finally
      Tree2.Free;
      MS.Free;
    end;

    { Delete fires OnDeletion for node and descendants }
    Tree.Selected := Grand1;
    RootA.Delete;
    Check(Rec.DeletionCount = 3, 'Deleting RootA fires OnDeletion 3 times');
    Check(Tree.Selected = nil, 'Deleting selected node clears Selected reference');
    Check(Tree.Items.Count = 3, 'Remaining node count after delete');
  finally
    Rec.Free;
    Tree.Free;
  end;
end;

procedure TestExpandCollapseAndAutoExpand;
var
  Tree: TTreeViewAccess;
  Rec: TEventRecorder;
  N1, N2, LazyNode: TModernTreeNode;
begin
  Tree := TTreeViewAccess.Create(nil);
  Rec := TEventRecorder.Create;
  try
    Tree.SetBounds(0, 0, 260, 240);
    Tree.OnExpanding := @Rec.HandleExpanding;
    Tree.OnExpanded := @Rec.HandleExpanded;
    Tree.OnCollapsing := @Rec.HandleCollapsing;
    Tree.OnCollapsed := @Rec.HandleCollapsed;

    N1 := Tree.Items.Add(nil, 'Branch 1');
    Tree.Items.AddChild(N1, 'Leaf 1A');
    Tree.Items.AddChild(N1, 'Leaf 1B');
    N2 := Tree.Items.Add(nil, 'Branch 2');
    Tree.Items.AddChild(N2, 'Leaf 2A');
    LazyNode := Tree.Items.Add(nil, 'Lazy');
    LazyNode.HasChildren := True;

    Check(Tree.VisibleRowCount = 3, 'Collapsed visible rows');

    { Veto expand }
    Rec.VetoExpand := True;
    N1.Expand(False);
    Check(not N1.Expanded, 'Vetoed expand stays collapsed');
    Check(Rec.ExpandingCount = 1, 'OnExpanding fired');
    Check(Rec.ExpandedCount = 0, 'OnExpanded not fired on veto');

    { Accept expand }
    Rec.VetoExpand := False;
    N1.Expand(False);
    Check(N1.Expanded, 'N1 expanded');
    Check(Rec.ExpandedCount = 1, 'OnExpanded fired');
    Check(Tree.VisibleRowCount = 5, 'Expanded visible rows');

    { Lazy expand populates children on demand }
    Rec.LazyPopulateOnExpand := True;
    LazyNode.Expand(False);
    Check(LazyNode.Expanded and (LazyNode.Count = 2), 'Lazy children populated');
    Check(Tree.VisibleRowCount = 7, 'Lazy visible rows');

    { Veto collapse }
    Rec.VetoCollapse := True;
    N1.Collapse(False);
    Check(N1.Expanded, 'Vetoed collapse stays expanded');
    Check(Rec.CollapsedCount = 0, 'OnCollapsed not fired on veto');

    { mtvoKeepCollapsedNodes = False deletes children on collapse }
    Rec.VetoCollapse := False;
    Tree.Options := Tree.Options - [mtvoKeepCollapsedNodes];
    LazyNode.Collapse(False);
    Check(not LazyNode.Expanded, 'LazyNode collapsed');
    Check(LazyNode.Count = 0, 'Children deleted when mtvoKeepCollapsedNodes excluded');
    Check(Rec.CollapsedCount = 1, 'OnCollapsed fired');

    { Restore mtvoKeepCollapsedNodes and test AutoExpand }
    Tree.Options := Tree.Options + [mtvoKeepCollapsedNodes];
    Tree.AutoExpand := True;
    N1.Collapse(False);
    N2.Collapse(False);
    Tree.SimulateMouseDown(mbLeft, 80, N1.DisplayTextRect.Top + 4);
    Check(N1.Expanded and not N2.Expanded, 'AutoExpand expands clicked branch');
    Tree.SimulateMouseDown(mbLeft, 80, N2.DisplayTextRect.Top + 4);
    Check(N2.Expanded and not N1.Expanded, 'AutoExpand collapses sibling and expands new branch');

    { Node.Visible hides subtree without deleting }
    N2.Visible := False;
    Check(not N2[0].IsVisible, 'Hidden parent hides child');
    Check(N2.Count = 1, 'Hiding preserves children');
    N2.Visible := True;
    Check(N2[0].IsVisible, 'Restoring visibility restores expanded child');
  finally
    Rec.Free;
    Tree.Free;
  end;
end;

procedure TestSelectionAndMultiSelect;
var
  Tree: TTreeViewAccess;
  Rec: TEventRecorder;
  R1, R2, R3, C1, C2: TModernTreeNode;
  R: TRect;
begin
  Tree := TTreeViewAccess.Create(nil);
  Rec := TEventRecorder.Create;
  try
    Tree.SetBounds(0, 0, 260, 260);
    Tree.OnChanging := @Rec.HandleChanging;
    Tree.OnChange := @Rec.HandleChange;
    Tree.OnSelectionChanged := @Rec.HandleSelectionChanged;

    R1 := Tree.Items.Add(nil, 'One');
    C1 := Tree.Items.AddChild(R1, 'One.A');
    C2 := Tree.Items.AddChild(R1, 'One.B');
    R2 := Tree.Items.Add(nil, 'Two');
    R3 := Tree.Items.Add(nil, 'Three');
    Tree.FullExpand;

    { Veto selection change }
    Rec.VetoChange := True;
    Tree.Selected := R1;
    Check(Tree.Selected = nil, 'Vetoed selection keeps nil');
    Check(Rec.ChangeCount = 0, 'OnChange not fired when vetoed');

    Rec.VetoChange := False;
    Tree.Selected := R1;
    Check((Tree.Selected = R1) and (Tree.SelectionCount = 1), 'Single select R1');
    Check(Rec.ChangeCount = 1, 'OnChange fired');

    { MultiSelect with Ctrl and Shift }
    Tree.MultiSelect := True;
    R := R2.DisplayTextRect;
    Tree.SimulateMouseDown(mbLeft, R.Left + 4, R.Top + 4, [ssLeft, ssCtrl]);
    Check(Tree.SelectionCount = 2, 'Ctrl+click adds R2');
    Check(R1.Selected and R2.Selected, 'Both R1 and R2 selected');

    { Shift range from R2 to R3 }
    R := R3.DisplayTextRect;
    Tree.SimulateMouseDown(mbLeft, R.Left + 4, R.Top + 4, [ssLeft, ssShift]);
    Check(R2.Selected and R3.Selected and not R1.Selected, 'Shift range selects R2..R3');

    { mtmsSiblingOnly restricts Ctrl toggle across different parents }
    Tree.MultiSelectStyle := [mtmsControlSelect, mtmsShiftSelect, mtmsSiblingOnly];
    Tree.Selected := C1;
    R := R2.DisplayTextRect;
    Tree.SimulateMouseDown(mbLeft, R.Left + 4, R.Top + 4, [ssLeft, ssCtrl]);
    Check((Tree.SelectionCount = 1) and R2.Selected and not C1.Selected,
      'mtmsSiblingOnly prevents mixing child and root');

    { mtmsVisibleOnly skips collapsed children during Shift range }
    Tree.MultiSelectStyle := [mtmsControlSelect, mtmsShiftSelect, mtmsVisibleOnly];
    R1.Collapse(False);
    Tree.Selected := R1;
    R := R2.DisplayTextRect;
    Tree.SimulateMouseDown(mbLeft, R.Left + 4, R.Top + 4, [ssLeft, ssShift]);
    Check(R1.Selected and R2.Selected and not C1.Selected and not C2.Selected,
      'mtmsVisibleOnly excludes collapsed children');

    { mtvoEmptySpaceUnselect }
    Tree.SimulateMouseDown(mbLeft, 20, 240, [ssLeft]);
    Check(Tree.SelectionCount = 2, 'Empty space keeps selection by default');
    Tree.Options := Tree.Options + [mtvoEmptySpaceUnselect];
    Tree.SimulateMouseDown(mbLeft, 20, 240, [ssLeft]);
    Check((Tree.SelectionCount = 0) and (Tree.Selected = nil),
      'mtvoEmptySpaceUnselect clears selection');

    { mtvoRightClickSelect }
    R := R3.DisplayTextRect;
    Tree.SimulateMouseDown(mbRight, R.Left + 4, R.Top + 4, [ssRight]);
    Check(Tree.Selected = nil, 'Right click does not select by default');
    Tree.Options := Tree.Options + [mtvoRightClickSelect];
    Tree.SimulateMouseDown(mbRight, R.Left + 4, R.Top + 4, [ssRight]);
    Check(Tree.Selected = R3, 'mtvoRightClickSelect selects on right click');
  finally
    Rec.Free;
    Tree.Free;
  end;
end;

procedure TestCheckBoxesAndHitTests;
var
  Tree: TTreeViewAccess;
  Rec: TEventRecorder;
  ParentNode, ChildEnabled, ChildDisabled, ChildNoBox: TModernTreeNode;
  BoxR, BtnR, TxtR: TRect;
  Hits: TModernTreeHitTests;
  Key: Word;
  Ch: TUTF8Char;
begin
  Tree := TTreeViewAccess.Create(nil);
  Rec := TEventRecorder.Create;
  try
    Tree.SetBounds(0, 0, 280, 220);
    Tree.Options := Tree.Options + [mtvoShowCheckBoxes];
    Tree.AllowGrayed := True;
    Tree.OnCheckChanging := @Rec.HandleCheckChanging;
    Tree.OnNodeCheck := @Rec.HandleNodeCheck;

    ParentNode := Tree.Items.Add(nil, 'Tasks');
    ChildEnabled := Tree.Items.AddChild(ParentNode, 'Build');
    ChildDisabled := Tree.Items.AddChild(ParentNode, 'Locked');
    ChildDisabled.Enabled := False;
    ChildNoBox := Tree.Items.AddChild(ParentNode, 'Note');
    ChildNoBox.ShowCheckBox := False;
    ParentNode.Expand(False);

    { Hit-test button, checkbox, and label }
    BtnR := ParentNode.DisplayExpandSignRect;
    BoxR := ParentNode.DisplayCheckBoxRect;
    TxtR := ParentNode.DisplayTextRect;
    Check(not IsRectEmpty(BtnR), 'Expand sign rect non-empty');
    Check(not IsRectEmpty(BoxR), 'Checkbox rect non-empty');
    Check(BoxR.Left > BtnR.Right, 'Checkbox is to the right of expand sign in LTR');
    Check(TxtR.Left > BoxR.Right, 'Text is to the right of checkbox in LTR');
    Check(IsRectEmpty(ChildNoBox.DisplayCheckBoxRect), 'ShowCheckBox=False has empty rect');

    Hits := Tree.GetHitTestInfoAt((BtnR.Left + BtnR.Right) div 2, (BtnR.Top + BtnR.Bottom) div 2);
    Check(mthtOnButton in Hits, 'Hit-test detects button');
    Hits := Tree.GetHitTestInfoAt((BoxR.Left + BoxR.Right) div 2, (BoxR.Top + BoxR.Bottom) div 2);
    Check(mthtOnCheckBox in Hits, 'Hit-test detects checkbox');
    Hits := Tree.GetHitTestInfoAt(TxtR.Left + 4, (TxtR.Top + TxtR.Bottom) div 2);
    Check(mthtOnLabel in Hits, 'Hit-test detects label');

    { Click checkbox cycles cbUnchecked -> cbChecked -> cbGrayed -> cbUnchecked }
    BoxR := ChildEnabled.DisplayCheckBoxRect;
    Tree.SimulateMouseDown(mbLeft, (BoxR.Left + BoxR.Right) div 2, (BoxR.Top + BoxR.Bottom) div 2);
    Check(ChildEnabled.CheckState = cbChecked, 'First click checks');
    Check(Rec.NodeCheckCount = 1, 'OnNodeCheck fired');

    Tree.SimulateMouseDown(mbLeft, (BoxR.Left + BoxR.Right) div 2, (BoxR.Top + BoxR.Bottom) div 2);
    Check(ChildEnabled.CheckState = cbGrayed, 'Second click grays when AllowGrayed=True');

    { Veto check transition }
    Rec.VetoCheck := True;
    Tree.SimulateMouseDown(mbLeft, (BoxR.Left + BoxR.Right) div 2, (BoxR.Top + BoxR.Bottom) div 2);
    Check(ChildEnabled.CheckState = cbGrayed, 'Vetoed click keeps grayed');
    Rec.VetoCheck := False;

    Tree.SimulateMouseDown(mbLeft, (BoxR.Left + BoxR.Right) div 2, (BoxR.Top + BoxR.Bottom) div 2);
    Check(ChildEnabled.CheckState = cbUnchecked, 'Third accepted click unchecks');

    { Disabled node cannot be checked by user }
    BoxR := ChildDisabled.DisplayCheckBoxRect;
    Tree.SimulateMouseDown(mbLeft, (BoxR.Left + BoxR.Right) div 2, (BoxR.Top + BoxR.Bottom) div 2);
    Check(ChildDisabled.CheckState = cbUnchecked, 'Disabled node ignores user check');

    { Space key toggles selected node and space char does not start search }
    Tree.Selected := ChildEnabled;
    Key := VK_SPACE;
    Tree.SimulateKeyDown(Key, []);
    Check((Key = 0) and ChildEnabled.Checked, 'Space toggles checkbox');
    Ch := ' ';
    Tree.SimulateUTF8KeyPress(Ch);
    Check(Tree.Selected = ChildEnabled, 'Space UTF8KeyPress does not move selection');

    Tree.ReadOnly := True;
    Tree.SimulateMouseDown(mbLeft, (ChildEnabled.DisplayCheckBoxRect.Left +
      ChildEnabled.DisplayCheckBoxRect.Right) div 2,
      ChildEnabled.DisplayCheckBoxRect.Top + 2);
    Key := VK_SPACE;
    Tree.SimulateKeyDown(Key, []);
    Check(ChildEnabled.Checked, 'ReadOnly blocks mouse and keyboard check changes');
    ChildEnabled.Checked := False;
    Check(not ChildEnabled.Checked, 'ReadOnly permits changes through code');
    Tree.Selected := ParentNode;
    Check(Tree.SelectNodeByText(ChildEnabled.Text) and (Tree.Selected = ChildEnabled),
      'ReadOnly preserves selection by text');
    Check(not Tree.SelectNodeByText('Missing node') and (Tree.Selected = ChildEnabled),
      'Missing text keeps selection');

    { Click expand button collapses parent }
    BtnR := ParentNode.DisplayExpandSignRect;
    Tree.SimulateMouseDown(mbLeft, (BtnR.Left + BtnR.Right) div 2, (BtnR.Top + BtnR.Bottom) div 2);
    Check(not ParentNode.Expanded, 'Click on expand sign collapses parent');
    Tree.Selected := ParentNode;
    Check(Tree.SelectNodeByText(ChildEnabled.Text) and ParentNode.Expanded,
      'Selecting by text reveals the matched child');

    Tree.ReadOnly := False;
    { Re-entrant clear inside OnCheckChanging does not crash }
    ParentNode.Expand(False);
    Rec.ClearOnCheckChanging := True;
    BoxR := ParentNode.DisplayCheckBoxRect;
    Tree.SimulateMouseDown(mbLeft, (BoxR.Left + BoxR.Right) div 2, (BoxR.Top + BoxR.Bottom) div 2);
    Check(Tree.Items.Count = 0, 'Tree safely cleared inside OnCheckChanging');
  finally
    Rec.Free;
    Tree.Free;
  end;
end;

procedure TestSortingAndKeyboardAndScroll;
var
  Tree: TTreeViewAccess;
  Rec: TEventRecorder;
  I: Integer;
  Parent, Target: TModernTreeNode;
  Key: Word;
  Ch: TUTF8Char;
begin
  Tree := TTreeViewAccess.Create(nil);
  Rec := TEventRecorder.Create;
  try
    Tree.SetBounds(0, 0, 220, 120);
    Tree.Items.Add(nil, 'Charlie');
    Parent := Tree.Items.Add(nil, 'Alpha');
    Tree.Items.AddChild(Parent, 'Zeta');
    Tree.Items.AddChild(Parent, 'Delta');
    Tree.Items.Add(nil, 'Bravo');

    Tree.SortType := mtstText;
    Check(Tree.Items.TopLvlItems[0].Text = 'Alpha', 'Sorted root 0');
    Check(Tree.Items.TopLvlItems[1].Text = 'Bravo', 'Sorted root 1');
    Check(Tree.Items.TopLvlItems[2].Text = 'Charlie', 'Sorted root 2');
    Check(Parent[0].Text = 'Delta', 'Sorted child 0');
    Check(Parent[1].Text = 'Zeta', 'Sorted child 1');

    { Custom OnCompare reverse sort }
    Tree.OnCompare := @Rec.HandleCompareReverse;
    Tree.AlphaSort;
    Check(Tree.Items.TopLvlItems[0].Text = 'Charlie', 'Reverse sorted root 0');
    Check(Tree.Items.TopLvlItems[2].Text = 'Alpha', 'Reverse sorted root 2');
    Tree.OnCompare := nil;
    Tree.SortType := mtstNone;

    { Keyboard navigation: Down, Right (expand), Right (child), Left (parent), Left (collapse) }
    Tree.FullCollapse;
    Tree.Selected := Parent;
    Key := VK_RIGHT;
    Tree.SimulateKeyDown(Key, []);
    Check(Parent.Expanded and (Tree.Selected = Parent), 'Right expands collapsed node');
    Key := VK_RIGHT;
    Tree.SimulateKeyDown(Key, []);
    Check(Tree.Selected = Parent[0], 'Second Right moves to first child');
    Key := VK_LEFT;
    Tree.SimulateKeyDown(Key, []);
    Check(Tree.Selected = Parent, 'Left on leaf moves to parent');
    Key := VK_LEFT;
    Tree.SimulateKeyDown(Key, []);
    Check(not Parent.Expanded, 'Left on expanded node collapses it');

    { UTF-8 incremental search }
    Ch := 'b';
    Tree.SimulateUTF8KeyPress(Ch);
    Check((Tree.Selected <> nil) and (Tree.Selected.Text = 'Bravo'), 'Prefix search selects Bravo');

    { Scrollbars and mouse wheel with many nodes }
    Tree.Items.Clear;
    for I := 1 to 30 do
      Tree.Items.Add(nil, Format('Long tree item caption number %0.2d for scrolling test', [I]));
    Check(Tree.VisibleRowCount = 30, '30 visible rows');
    Check(Tree.ScrolledTop = 0, 'Initial ScrolledTop is 0');
    Check(Tree.SimulateMouseWheel(-120, []), 'Mouse wheel down scrolls');
    Check(Tree.ScrolledTop > 0, 'ScrolledTop increased after wheel down');
    Check(Tree.SimulateMouseWheel(-120, [ssShift]), 'Shift+wheel scrolls horizontally');
    Check(Tree.ScrolledLeft > 0, 'ScrolledLeft increased after Shift+wheel');

    Target := Tree.Items[25];
    Tree.EnsureNodeVisible(Target);
    Check(Target.IsFullHeightVisible, 'EnsureNodeVisible brings target into viewport');
  finally
    Rec.Free;
    Tree.Free;
  end;
end;

procedure TestItemDensity;
var
  Tree: TTreeViewAccess;
  Plain, Fixed: TModernTreeNode;
  NormalHeight, CompactHeight, PreviousHeight, PPI: Integer;
  Bounds: TRect;
begin
  Tree := TTreeViewAccess.Create(nil);
  try
    Tree.SetBounds(0, 0, 240, 160);
    Plain := Tree.Items.Add(nil, 'Plain node');
    Fixed := Tree.Items.Add(nil, 'Fixed height');
    Fixed.Height := 40;
    Check(Tree.ItemDensity = mtidNormal, 'Normal is the default density');
    Bounds := Plain.DisplayRect(False);
    NormalHeight := Bounds.Bottom - Bounds.Top;
    Tree.ItemDensity := mtidCompact;
    Bounds := Plain.DisplayRect(False);
    CompactHeight := Bounds.Bottom - Bounds.Top;
    Check((CompactHeight > 0) and (CompactHeight < NormalHeight), 'Compact fits a plain node');
    Bounds := Fixed.DisplayRect(False);
    Check(Bounds.Bottom - Bounds.Top = Tree.Scale96ToFont(40), 'Compact preserves explicit node height');
    Check(Tree.GetNodeAt(Bounds.Left + 10, Bounds.Top) = Fixed, 'Hit testing uses compact row positions');
    PreviousHeight := CompactHeight;
    PPI := 144;
    while PPI <= 192 do
    begin
      Tree.SimulateScale(PPI);
      Bounds := Plain.DisplayRect(False);
      CompactHeight := Bounds.Bottom - Bounds.Top;
      Check(CompactHeight > PreviousHeight, 'Compact row height grows with DPI');
      PreviousHeight := CompactHeight;
      Bounds := Fixed.DisplayRect(False);
      Check(Tree.GetNodeAt(Bounds.Left + 10, Bounds.Top) = Fixed, 'Compact hit testing scales with DPI');
      Inc(PPI, 48);
    end;
  finally
    Tree.Free;
  end;
end;

procedure TestPaintingThemesExpandSignsRTLAndHiDPI;
var
  Tree: TTreeViewAccess;
  TM: TModernThemeManager;
  Rec: TEventRecorder;
  BmpLight, BmpDark, BmpSign: TBitmap;
  Root, Child: TModernTreeNode;
  R96, R144, R192, BtnR, BoxR, TxtR: TRect;
  SignType: TModernTreeExpandSignType;
  DiffCount: Integer;
begin
  Tree := TTreeViewAccess.Create(nil);
  TM := TModernThemeManager.Create(nil);
  Rec := TEventRecorder.Create;
  BmpLight := TBitmap.Create;
  BmpDark := TBitmap.Create;
  BmpSign := TBitmap.Create;
  try
    Tree.SetBounds(0, 0, 260, 200);
    Tree.Options := Tree.Options + [mtvoShowCheckBoxes, mtvoShowSeparators, mtvoAutoInsertMark];
    Tree.RoundedCorners := True;
    Tree.CornerRadius := 6;
    Tree.Border.Color := clGray;
    Tree.ThemeManager := TM;

    Root := Tree.Items.Add(nil, 'Workspace');
    Root.Bold := True;
    Child := Tree.Items.AddChild(Root, 'ModernTreeView.pas');
    Child.Checked := True;
    Root.Expand(False);
    Tree.Selected := Child;
    Tree.SetInsertMark(Child, mtimBelow);

    { Render Light vs Dark theme }
    TM.ActiveTheme := 'Light';
    Tree.Render(BmpLight);
    TM.ActiveTheme := 'Dark';
    Tree.Render(BmpDark);
    Check(ColorToRGB(BmpLight.Canvas.Pixels[240, 180]) <> ColorToRGB(BmpDark.Canvas.Pixels[240, 180]),
      'Light and Dark themes produce different background colors');

    { Verify all four expand sign types render visible pixels in ExpandSignRect }
    TM.ActiveTheme := 'Light';
    Tree.Selected := nil;
    for SignType := Low(TModernTreeExpandSignType) to High(TModernTreeExpandSignType) do
    begin
      Tree.ExpandSignType := SignType;
      Tree.Render(BmpSign);
      BtnR := Root.DisplayExpandSignRect;
      DiffCount := CountColorDiffPixels(BmpSign, BtnR, TM.CurrentTheme.WindowColor);
      Check(DiffCount > 0,
        Format('ExpandSignType %d must render visible pixels', [Ord(SignType)]));
    end;

    { Custom draw hooks fire and respect DefaultDraw }
    Tree.OnCustomDrawItem := @Rec.HandleCustomDrawItem;
    Tree.OnAdvancedCustomDrawItem := @Rec.HandleAdvancedCustomDrawItem;
    Tree.Render(BmpLight);
    Check(Rec.CustomDrawCount = 2, 'OnCustomDrawItem called for both visible nodes');
    Check(Rec.AdvDrawPreCount = 2, 'Advanced pre-paint called');
    Check(Rec.AdvDrawPostCount = 2, 'Advanced post-paint called');
    Tree.OnCustomDrawItem := nil;
    Tree.OnAdvancedCustomDrawItem := nil;

    { RTL layout mirrors geometry }
    Tree.BiDiMode := bdRightToLeft;
    BtnR := Root.DisplayExpandSignRect;
    BoxR := Root.DisplayCheckBoxRect;
    TxtR := Root.DisplayTextRect;
    Check(BtnR.Left > BoxR.Right, 'RTL places expand sign to the right of checkbox');
    Check(BoxR.Left > TxtR.Right, 'RTL places checkbox to the right of text');
    Tree.Render(BmpLight);
    Tree.BiDiMode := bdLeftToRight;

    { HiDPI scaling: 96 -> 144 -> 192 DPI scales row height & hit-test }
    R96 := Root.DisplayRect(False);
    Tree.SimulateScale(144);
    R144 := Root.DisplayRect(False);
    Tree.SimulateScale(192);
    R192 := Root.DisplayRect(False);
    Check((R144.Bottom - R144.Top) > (R96.Bottom - R96.Top), 'Row height grows at 144 DPI');
    Check((R192.Bottom - R192.Top) > (R144.Bottom - R144.Top), 'Row height grows at 192 DPI');
    BtnR := Root.DisplayExpandSignRect;
    Check(mthtOnButton in Tree.GetHitTestInfoAt((BtnR.Left + BtnR.Right) div 2,
      (BtnR.Top + BtnR.Bottom) div 2), 'Hit-test remains aligned at 192 DPI');
  finally
    BmpSign.Free;
    BmpDark.Free;
    BmpLight.Free;
    Rec.Free;
    TM.Free;
    Tree.Free;
  end;
end;

procedure TestComponentStreaming;
var
  SrcRoot, DstRoot: TStreamingRoot;
  SrcTree, DstTree: TModernTreeView;
  R1, C1: TModernTreeNode;
  MS: TMemoryStream;
begin
  SrcRoot := TStreamingRoot.Create(nil);
  DstRoot := TStreamingRoot.Create(nil);
  MS := TMemoryStream.Create;
  try
    SrcTree := TModernTreeView.Create(SrcRoot);
    SrcTree.Name := 'Tree1';
    SrcTree.RoundedCorners := False;
    SrcTree.CornerRadius := 8;
    SrcTree.Border.Color := clNavy;
    SrcTree.Border.Width := 2;
    SrcTree.ExpandSignType := mtesPlusMinus;
    SrcTree.ExpandSignSize := 14;
    SrcTree.Indent := 24;
    SrcTree.DefaultItemHeight := 32;
    SrcTree.MultiSelect := True;
    SrcTree.MultiSelectStyle := [mtmsControlSelect, mtmsSiblingOnly];
    SrcTree.Options := DefaultModernTreeViewOptions + [mtvoShowCheckBoxes, mtvoShowSeparators];
    SrcTree.SelectionFontColorUsed := False;
    SrcTree.TreeLinePenStyle := psSolid;
    SrcTree.ScrollBars := ssVertical;
    SrcTree.ReadOnly := True;

    R1 := SrcTree.Items.Add(nil, 'Root Stream');
    R1.Hint := 'Root tooltip';
    R1.Bold := True;
    R1.ImageIndex := 1;
    R1.ExpandedIndex := 2;
    C1 := SrcTree.Items.AddChild(R1, 'Child Stream — 日本語');
    C1.CheckState := cbGrayed;
    C1.Enabled := False;
    C1.TextColor := clTeal;
    C1.Height := 36;
    R1.Expanded := True;

    MS.WriteComponent(SrcRoot);
    MS.Position := 0;
    RegisterClass(TModernTreeView);
    MS.ReadComponent(DstRoot);

    DstTree := DstRoot.FindComponent('Tree1') as TModernTreeView;
    Check(DstTree <> nil, 'Streamed TModernTreeView found');
    Check(DstTree.RoundedCorners = False, 'RoundedCorners streamed');
    Check(DstTree.CornerRadius = 8, 'CornerRadius streamed');
    Check(DstTree.Border.Color = clNavy, 'Border.Color streamed');
    Check(DstTree.Border.Width = 2, 'Border.Width streamed');
    Check(DstTree.ExpandSignType = mtesPlusMinus, 'ExpandSignType streamed');
    Check(DstTree.ExpandSignSize = 14, 'ExpandSignSize streamed');
    Check(DstTree.Indent = 24, 'Indent streamed');
    Check(DstTree.DefaultItemHeight = 32, 'DefaultItemHeight streamed');
    Check(DstTree.MultiSelect = True, 'MultiSelect streamed');
    Check(DstTree.MultiSelectStyle = [mtmsControlSelect, mtmsSiblingOnly], 'MultiSelectStyle streamed');
    Check(mtvoShowCheckBoxes in DstTree.Options, 'Options ShowCheckBoxes streamed');
    Check(mtvoShowSeparators in DstTree.Options, 'Options ShowSeparators streamed');
    Check(DstTree.SelectionFontColorUsed = False, 'SelectionFontColorUsed streamed');
    Check(DstTree.TreeLinePenStyle = psSolid, 'TreeLinePenStyle streamed');
    Check(DstTree.ScrollBars = ssVertical, 'ScrollBars streamed');
    Check(DstTree.ReadOnly, 'ReadOnly streamed');

    Check(DstTree.Items.Count = 2, 'Streamed node count');
    Check(DstTree.Items[0].Text = 'Root Stream', 'Streamed root text');
    Check(DstTree.Items[0].Hint = 'Root tooltip', 'Streamed root hint');
    Check(DstTree.Items[0].Bold, 'Streamed root bold');
    Check((DstTree.Items[0].ImageIndex = 1) and (DstTree.Items[0].ExpandedIndex = 2),
      'Streamed root images');
    Check(DstTree.Items[0].Expanded, 'Streamed root expanded');
    Check(DstTree.Items[1].Text = 'Child Stream — 日本語', 'Streamed Unicode child text');
    Check(DstTree.Items[1].CheckState = cbGrayed, 'Streamed child CheckState');
    Check(not DstTree.Items[1].Enabled, 'Streamed child Enabled');
    Check(DstTree.Items[1].TextColor = clTeal, 'Streamed child TextColor');
    Check(DstTree.Items[1].Height = 36, 'Streamed child Height');
  finally
    MS.Free;
    DstRoot.Free;
    SrcRoot.Free;
  end;
end;

procedure TestDesignAndTextFormatting;
var
  Tree: TTreeViewAccess;
  Bitmap: TBitmap;
  Rec: TEventRecorder;
  Node: TModernTreeNode;
  I, VisibleBars: Integer;
  Area: TRect;
begin
  Tree := TTreeViewAccess.Create(nil);
  Rec := TEventRecorder.Create;
  Bitmap := TBitmap.Create;
  try
    Tree.SetBounds(0, 0, 220, 100);
    Tree.ScrollBars := ssBoth;
    Node := Tree.Items.Add(nil, 'Original node');
    Tree.OnFormatNodeText := @Rec.FormatNodeText;
    Tree.SimulateDesignMode(True);
    Tree.Render(Bitmap);
    for I := 0 to Tree.ControlCount - 1 do
      if Tree.Controls[I] is TModernScrollBar then
        Check(not Tree.Controls[I].Visible and
          (csNoDesignVisible in Tree.Controls[I].ControlStyle),
          'Internal scrollbars stay out of the form designer');
    Check(Rec.FormatCount = 0, 'Formatting is a runtime hook');
    Tree.SimulateDesignMode(False);
    Tree.Render(Bitmap);
    VisibleBars := 0;
    for I := 0 to Tree.ControlCount - 1 do
      if (Tree.Controls[I] is TModernScrollBar) and Tree.Controls[I].Visible then
        Inc(VisibleBars);
    Check(VisibleBars = 2, 'Runtime still honors explicitly enabled scrollbars');
    Check((Rec.FormatCount = 1) and (Node.Text = 'Original node'),
      'Formatting event changes only the displayed caption');
    Area := Node.DisplayTextRect;
    Check(not IsRectEmpty(Area), 'Text painting retains the node display bounds');
    Area.Left := Area.Right + 1;
    Area.Right := Bitmap.Width - 24;
    Check(CountColorDiffPixels(Bitmap, Area, clWindow) > 0,
      'Bold formatted text paints past the original caption bounds');
  finally
    Bitmap.Free;
    Rec.Free;
    Tree.Free;
  end;
end;

procedure TestNodeOwnership;
var
  First, Second: TModernTreeView;
  A, B: TModernTreeNode;
  Rejected: Boolean;
begin
  First := TModernTreeView.Create(nil);
  Second := TModernTreeView.Create(nil);
  try
    A := First.Items.Add(nil, 'First');
    B := Second.Items.Add(nil, 'Second');
    A.MoveTo(B, mtaAttachAddChild);
    Second.Items.Delete(A);
    Check((First.Items.Count = 1) and (First.Items[0] = A) and (A.Parent = nil),
      'Foreign move and deletion preserve the source tree');
    Rejected := False;
    try
      First.Items.AddChild(B, 'Invalid');
    except
      on E: EArgumentException do Rejected := True;
    end;
    Check(Rejected and (Second.Items.Count = 1) and (B.Count = 0),
      'Foreign parent is rejected without changing either tree');
  finally
    Second.Free;
    First.Free;
  end;
end;

begin
  try
    Application.Initialize;
    WriteLn('-> TestPaletteResources');
    TestPaletteResources;
    WriteLn('-> TestHierarchyAndNavigation');
    TestHierarchyAndNavigation;
    WriteLn('-> TestExpandCollapseAndAutoExpand');
    TestExpandCollapseAndAutoExpand;
    WriteLn('-> TestSelectionAndMultiSelect');
    TestSelectionAndMultiSelect;
    WriteLn('-> TestCheckBoxesAndHitTests');
    TestCheckBoxesAndHitTests;
    WriteLn('-> TestSortingAndKeyboardAndScroll');
    TestSortingAndKeyboardAndScroll;
    WriteLn('-> TestItemDensity');
    TestItemDensity;
    WriteLn('-> TestPaintingThemesExpandSignsRTLAndHiDPI');
    TestPaintingThemesExpandSignsRTLAndHiDPI;
    WriteLn('-> TestComponentStreaming');
    TestComponentStreaming;
    TestDesignAndTextFormatting;
    TestNodeOwnership;
    WriteLn('ModernTreeViewTest: ALL PASSED');
  except
    on E: Exception do
    begin
      WriteLn('FAIL: ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
