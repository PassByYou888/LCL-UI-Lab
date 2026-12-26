unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, ImgList, Menus, LCLType, Types;

type
  TItemRec = record
    Code: string;
    Name: string;
    Kind: string;
    Status: string;
    Category: string;
  end;

  TForm1 = class(TForm)
    ToolBar1: TToolBar;
    ToolButtonAdd: TToolButton;
    ToolButtonExpand: TToolButton;
    ToolButtonCollapse: TToolButton;
    ToolButtonSep1: TToolButton;
    ToolButtonSort: TToolButton;
    ToolButtonSep2: TToolButton;
    ToolButtonDelete: TToolButton;
    StatusBar1: TStatusBar;
    TreeView1: TTreeView;
    Splitter1: TSplitter;
    ListView1: TListView;
    ImageList1: TImageList;
    PopupMenuSort: TPopupMenu;
    MenuItemSortCode: TMenuItem;
    MenuItemSortName: TMenuItem;
    MenuItemSortType: TMenuItem;
    MenuItemSortStatus: TMenuItem;
    PopupMenuTree: TPopupMenu;
    MenuItemAddChild: TMenuItem;
    MenuItemDeleteSelected: TMenuItem;
    MenuItemExpandAll: TMenuItem;
    MenuItemCollapseAll: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure ToolButtonAddClick(Sender: TObject);
    procedure ToolButtonExpandClick(Sender: TObject);
    procedure ToolButtonCollapseClick(Sender: TObject);
    procedure ToolButtonDeleteClick(Sender: TObject);
    procedure SortMenuClick(Sender: TObject);
    procedure TreeView1Change(Sender: TObject; Node: TTreeNode);
    procedure TreeView1Expanding(Sender: TObject; Node: TTreeNode; var AllowExpansion: Boolean);
    procedure TreeView1Expanded(Sender: TObject; Node: TTreeNode);
    procedure TreeView1Collapsed(Sender: TObject; Node: TTreeNode);
    procedure ListView1ColumnClick(Sender: TObject; Column: TListColumn);
    procedure ListView1Compare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);
    procedure ListView1ItemChecked(Sender: TObject; Item: TListItem);
    procedure ListView1SelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
  private
    FItems: array of TItemRec;
    FFilterCategory: string;
    FFilterName: string;
    FLogText: string;
    procedure InitIcons;
    procedure InitData;
    procedure BuildTree;
    procedure FilterList;
    procedure UpdateStatus(const AMsg: string);
    procedure UpdateCheckedStatus;
    function FindNode(const AText: string): TTreeNode;
    function SelectedState: Integer;
    procedure ApplySort(ACol: Integer; ADir: TSortDirection);
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

function MakeItem(const ACode, AName, AKind, AStatus, ACategory: string): TItemRec;
begin
  Result.Code := ACode;
  Result.Name := AName;
  Result.Kind := AKind;
  Result.Status := AStatus;
  Result.Category := ACategory;
end;

function MakeIcon(ABg, AFg: TColor; AShape: Integer): TBitmap;
begin
  Result := TBitmap.Create;
  Result.SetSize(16, 16);
  Result.Canvas.Brush.Color := ABg;
  Result.Canvas.FillRect(0, 0, 16, 16);
  Result.Canvas.Pen.Color := AFg;
  Result.Canvas.Brush.Color := AFg;
  case AShape of
    0: Result.Canvas.Ellipse(3, 2, 13, 12);       // folder/category
    1: Result.Canvas.Rectangle(3, 2, 12, 13);     // document
  else
    begin
      Result.Canvas.Polygon([Point(8, 2), Point(14, 8), Point(8, 14), Point(2, 8)]);
    end;
  end;
end;

function TForm1.SelectedState: Integer;
var
  i: Integer;
  s: string;
begin
  Result := 1;
  for i := 1 to ParamCount do
  begin
    s := ParamStr(i);
    if Copy(s, 1, 8) = '--state=' then
      Result := StrToIntDef(Copy(s, 9, MaxInt), 1);
  end;
end;

procedure TForm1.InitIcons;
var
  Bmp: TBitmap;
begin
  ImageList1.Clear;
  Bmp := MakeIcon(clNavy, clWhite, 0);
  try
    ImageList1.Add(Bmp, nil);
  finally
    Bmp.Free;
  end;
  Bmp := MakeIcon(clWhite, clGreen, 1);
  try
    ImageList1.Add(Bmp, nil);
  finally
    Bmp.Free;
  end;
  Bmp := MakeIcon(clGreen, clWhite, 2);
  try
    ImageList1.Add(Bmp, nil);
  finally
    Bmp.Free;
  end;
end;

procedure TForm1.InitData;
begin
  SetLength(FItems, 10);
  FItems[0] := MakeItem('PG-001', 'PostgreSQL', '数据库', '运行中', '数据库');
  FItems[1] := MakeItem('SQ-002', 'SQLite', '数据库', '已停止', '数据库');
  FItems[2] := MakeItem('TV-101', 'TreeView', 'UI 控件', '已启用', 'UI 控件');
  FItems[3] := MakeItem('LV-102', 'ListView', 'UI 控件', '已启用', 'UI 控件');
  FItems[4] := MakeItem('SG-103', 'StringGrid', 'UI 控件', '调试中', 'UI 控件');
  FItems[5] := MakeItem('HT-104', 'HTTP Client', '网络', '已启用', '网络');
  FItems[6] := MakeItem('WS-105', 'WebSocket', '网络', '已停止', '网络');
  FItems[7] := MakeItem('SO-106', 'Socket', '网络', '调试中', '网络');
  FItems[8] := MakeItem('CH-201', 'TAChart', '图表', '实验', '图表');
  FItems[9] := MakeItem('VT-202', 'VirtualTreeView', '控件', '实验', '控件');
end;

procedure TForm1.BuildTree;
var
  Root, Cat, Leaf: TTreeNode;

  function AddCat(const ACaption: string): TTreeNode;
  begin
    Result := TreeView1.Items.AddChild(Root, ACaption);
    Result.ImageIndex := 0;
    Result.SelectedIndex := 0;
  end;

  procedure AddLeaf(AParent: TTreeNode; const ACaption: string);
  begin
    Leaf := TreeView1.Items.AddChild(AParent, ACaption);
    Leaf.ImageIndex := 1;
    Leaf.SelectedIndex := 1;
  end;

var
  C: TTreeNode;
begin
  TreeView1.Items.BeginUpdate;
  try
    TreeView1.Items.Clear;
    Root := TreeView1.Items.Add(nil, '全部项目');
    Root.ImageIndex := 2;
    Root.SelectedIndex := 2;

    C := AddCat('数据库');
    AddLeaf(C, 'PostgreSQL');
    AddLeaf(C, 'SQLite');

    C := AddCat('UI 控件');
    AddLeaf(C, 'TreeView');
    AddLeaf(C, 'ListView');
    AddLeaf(C, 'StringGrid');

    C := AddCat('网络');
    AddLeaf(C, 'HTTP Client');
    AddLeaf(C, 'WebSocket');
    AddLeaf(C, 'Socket');

    C := AddCat('图表');
    AddLeaf(C, 'TAChart');

    C := AddCat('控件');
    AddLeaf(C, 'VirtualTreeView');
  finally
    TreeView1.Items.EndUpdate;
  end;
  TreeView1.FullExpand;
  TreeView1.Selected := Root;
end;

procedure TForm1.FilterList;
var
  i: Integer;
  LI: TListItem;
  Node: TTreeNode;
begin
  Node := TreeView1.Selected;
  FFilterCategory := '';
  FFilterName := '';
  if Node <> nil then
  begin
    if Node.Level = 1 then
      FFilterCategory := Node.Text
    else if Node.Level >= 2 then
    begin
      if Node.Parent <> nil then
        FFilterCategory := Node.Parent.Text;
      FFilterName := Node.Text;
    end;
  end;

  ListView1.Items.BeginUpdate;
  try
    ListView1.Items.Clear;
    for i := 0 to High(FItems) do
    begin
      if (FFilterCategory <> '') and (FItems[i].Category <> FFilterCategory) then
        Continue;
      if (FFilterName <> '') and (FItems[i].Name <> FFilterName) then
        Continue;
      LI := ListView1.Items.Add;
      LI.Caption := FItems[i].Code;
      LI.SubItems.Add(FItems[i].Name);
      LI.SubItems.Add(FItems[i].Kind);
      LI.SubItems.Add(FItems[i].Status);
      LI.ImageIndex := 1;
      if FItems[i].Status = '运行中' then
        LI.ImageIndex := 2;
    end;
  finally
    ListView1.Items.EndUpdate;
  end;
  UpdateCheckedStatus;
end;

procedure TForm1.UpdateCheckedStatus;
var
  i, Checked: Integer;
  Head: string;
begin
  Checked := 0;
  for i := 0 to ListView1.Items.Count - 1 do
    if ListView1.Items[i].Checked then
      Inc(Checked);
  if TreeView1.Selected <> nil then
    Head := '过滤: ' + TreeView1.Selected.Text
  else
    Head := '过滤: 全部';
  StatusBar1.Panels[0].Text := Format('%s (%d 行)', [Head, ListView1.Items.Count]);
  StatusBar1.Panels[1].Text := Format('已勾选 %d / %d', [Checked, ListView1.Items.Count]);
end;

procedure TForm1.UpdateStatus(const AMsg: string);
begin
  FLogText := AMsg;
  StatusBar1.Panels[2].Text := AMsg;
  if ListView1.SortColumn >= 0 then
  begin
    if ListView1.SortDirection = sdAscending then
      StatusBar1.Panels[3].Text := Format('排序: 第%d列 ↑', [ListView1.SortColumn + 1])
    else
      StatusBar1.Panels[3].Text := Format('排序: 第%d列 ↓', [ListView1.SortColumn + 1]);
  end
  else
    StatusBar1.Panels[3].Text := '排序: 无';
end;

procedure TForm1.ApplySort(ACol: Integer; ADir: TSortDirection);
begin
  ListView1.SortColumn := ACol;
  ListView1.SortDirection := ADir;
  ListView1.Sort;
  UpdateStatus(Format('已按列 %d 排序 (%s)', [ACol + 1,
    BoolToStr(ADir = sdAscending, '升序', '降序')]));
end;

function TForm1.FindNode(const AText: string): TTreeNode;
var
  N: TTreeNode;
begin
  Result := nil;
  N := TreeView1.Items.GetFirstNode;
  while N <> nil do
  begin
    if N.Text = AText then
      Exit(N);
    N := N.GetNext;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  InitIcons;
  InitData;
  StatusBar1.Panels[3].Alignment := taCenter;
  BuildTree;
end;

procedure TForm1.FormShow(Sender: TObject);
var
  St: Integer;
  N: TTreeNode;
begin
  St := SelectedState;
  if St = 2 then
  begin
    N := FindNode('UI 控件');
    if N <> nil then
    begin
      TreeView1.Selected := N;
      TreeView1Change(Self, N);
    end;
    ListView1.HandleNeeded;
    Application.ProcessMessages;
    if ListView1.Items.Count > 0 then
      ListView1.Items[0].Checked := True;
    if ListView1.Items.Count > 1 then
      ListView1.Items[ListView1.Items.Count - 1].Checked := True;
    UpdateCheckedStatus;
    UpdateStatus('状态 2: 选中 UI 控件 / 勾选两行');
  end
  else if St = 3 then
  begin
    N := FindNode('网络');
    if N <> nil then
    begin
      TreeView1.Selected := N;
      TreeView1Change(Self, N);
    end;
    ApplySort(3, sdDescending);
    UpdateStatus('状态 3: 网络分类 / 按状态降序');
  end
  else
    UpdateStatus('就绪: TreeView 与 ListView 联动');
end;

procedure TForm1.ToolButtonAddClick(Sender: TObject);
var
  ParentNode, NewNode: TTreeNode;
begin
  ParentNode := TreeView1.Selected;
  if ParentNode = nil then
    ParentNode := TreeView1.Items.GetFirstNode;
  if ParentNode = nil then
    Exit;
  if ParentNode.Level >= 2 then
    ParentNode := ParentNode.Parent;
  NewNode := TreeView1.Items.AddChild(ParentNode, '新节点 ' + IntToStr(TreeView1.Items.Count + 1));
  NewNode.ImageIndex := 1;
  NewNode.SelectedIndex := 1;
  ParentNode.Expand(True);
  TreeView1.Selected := NewNode;
  UpdateStatus('已新增节点: ' + NewNode.Text);
end;

procedure TForm1.ToolButtonExpandClick(Sender: TObject);
begin
  TreeView1.FullExpand;
  UpdateStatus('TreeView 已全部展开');
end;

procedure TForm1.ToolButtonCollapseClick(Sender: TObject);
begin
  TreeView1.FullCollapse;
  UpdateStatus('TreeView 已全部折叠');
end;

procedure TForm1.ToolButtonDeleteClick(Sender: TObject);
var
  N: TTreeNode;
begin
  if (TreeView1.Focused or (TreeView1.Selected <> nil)) and (ListView1.Selected = nil) then
  begin
    N := TreeView1.Selected;
    if (N = nil) or (N.Level = 0) then
    begin
      UpdateStatus('根节点不可删除');
      Exit;
    end;
    UpdateStatus('已删除树节点: ' + N.Text);
    N.Delete;
    FilterList;
  end
  else if ListView1.Selected <> nil then
  begin
    UpdateStatus('已删除列表行: ' + ListView1.Selected.Caption);
    ListView1.Selected.Delete;
    UpdateCheckedStatus;
  end
  else
    UpdateStatus('没有可删除的选项');
end;

procedure TForm1.SortMenuClick(Sender: TObject);
begin
  if not (Sender is TMenuItem) then
    Exit;
  case TMenuItem(Sender).Tag of
    0: ApplySort(0, sdAscending);
    1: ApplySort(1, sdAscending);
    2: ApplySort(2, sdAscending);
    3: ApplySort(3, sdDescending);
  end;
end;

procedure TForm1.TreeView1Change(Sender: TObject; Node: TTreeNode);
begin
  if Node = nil then
    Exit;
  FilterList;
  UpdateStatus('树选择: ' + Node.Text + Format(' (Level %d)', [Node.Level]));
end;

procedure TForm1.TreeView1Expanding(Sender: TObject; Node: TTreeNode;
  var AllowExpansion: Boolean);
begin
  StatusBar1.Panels[2].Text := '正在展开: ' + Node.Text;
end;

procedure TForm1.TreeView1Expanded(Sender: TObject; Node: TTreeNode);
begin
  UpdateStatus('已展开: ' + Node.Text);
end;

procedure TForm1.TreeView1Collapsed(Sender: TObject; Node: TTreeNode);
begin
  UpdateStatus('已折叠: ' + Node.Text);
end;

procedure TForm1.ListView1ColumnClick(Sender: TObject; Column: TListColumn);
begin
  UpdateStatus(Format('列点击: %s (SortColumn=%d, %s)', [Column.Caption,
    ListView1.SortColumn,
    BoolToStr(ListView1.SortDirection = sdAscending, '↑', '↓')]));
end;

procedure TForm1.ListView1Compare(Sender: TObject; Item1, Item2: TListItem;
  Data: Integer; var Compare: Integer);
var
  Col: Integer;
  S1, S2: string;
begin
  Col := ListView1.SortColumn;
  if Col <= 0 then
  begin
    S1 := Item1.Caption;
    S2 := Item2.Caption;
  end
  else
  begin
    if Col - 1 < Item1.SubItems.Count then
      S1 := Item1.SubItems[Col - 1]
    else
      S1 := '';
    if Col - 1 < Item2.SubItems.Count then
      S2 := Item2.SubItems[Col - 1]
    else
      S2 := '';
  end;
  Compare := AnsiCompareText(S1, S2);
  if ListView1.SortDirection = sdDescending then
    Compare := -Compare;
end;

procedure TForm1.ListView1ItemChecked(Sender: TObject; Item: TListItem);
begin
  UpdateCheckedStatus;
  UpdateStatus('勾选变化: ' + Item.Caption + ' = ' + BoolToStr(Item.Checked, '已勾选', '未勾选'));
end;

procedure TForm1.ListView1SelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if Selected and (Item <> nil) then
    UpdateStatus('列表选择: ' + Item.Caption + ' / ' + Item.SubItems[0]);
end;

end.
