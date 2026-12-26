unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, Laz.VirtualTrees, LCLType;

type
  // 注意：VirtualTreeView 的节点数据是未初始化/不会自动 finalize 的裸内存，
  // 不能直接放 string 等托管类型；这里只存整数索引，文本由 OnGetText 现算。
  TTaskNodeData = record
    RootIdx: Integer;
    ChildIdx: Integer;  // -1 表示根节点
    SubCount: Integer;
  end;
  PTaskNodeData = ^TTaskNodeData;

  TForm1 = class(TForm)
    LabelIntro: TLabel;
    VirtualStringTree1: TLazVirtualStringTree;
    BtnExpandAll: TButton;
    BtnCollapseAll: TButton;
    BtnCheckAll: TButton;
    BtnClearChecks: TButton;
    LabelHint: TLabel;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure VirtualStringTree1InitNode(Sender: TBaseVirtualTree;
      ParentNode, Node: PVirtualNode; var InitialStates: TVirtualNodeInitStates);
    procedure VirtualStringTree1InitChildren(Sender: TBaseVirtualTree;
      Node: PVirtualNode; var ChildCount: Cardinal);
    procedure VirtualStringTree1GetText(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
      var CellText: String);
    procedure VirtualStringTree1Checking(Sender: TBaseVirtualTree;
      Node: PVirtualNode; var NewState: TCheckState; var Allowed: Boolean);
    procedure VirtualStringTree1Checked(Sender: TBaseVirtualTree;
      Node: PVirtualNode);
    procedure VirtualStringTree1FocusChanged(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex);
    procedure BtnExpandAllClick(Sender: TObject);
    procedure BtnCollapseAllClick(Sender: TObject);
    procedure BtnCheckAllClick(Sender: TObject);
    procedure BtnClearChecksClick(Sender: TObject);
  private
    FState: Integer;
    FInitialized: Boolean;
    procedure SetStatus(const AMsg: string);
    function SelectedState: Integer;
    function NodeTitle(Node: PVirtualNode): string;
    procedure UpdateSummary(const Prefix: string);
    procedure WalkSetCheck(Node: PVirtualNode; Checked: Boolean);
    procedure CountCheckedWalk(Node: PVirtualNode; var ACount: Integer);
    function CountChecked: Integer;
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

const
  RootTitles: array[0..3] of string = (
    '构建与发布流程', 'UI 控件实验', '知识库同步', '网站运营推送');
  RootKinds: array[0..3] of string = ('总览', '模块', '运维', '运维');
  ChildPrefix: array[0..3] of string = ('Stage', '实验', '步骤', '任务');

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

procedure TForm1.SetStatus(const AMsg: string);
begin
  StatusBar1.Panels[2].Text := AMsg;
end;

function TForm1.NodeTitle(Node: PVirtualNode): string;
var
  Data: PTaskNodeData;
begin
  Result := '';
  if Node = nil then
    Exit;
  Data := VirtualStringTree1.GetNodeData(Node);
  if Data = nil then
    Exit;
  if Data^.ChildIdx < 0 then
    Result := RootTitles[Data^.RootIdx mod Length(RootTitles)]
  else
    Result := Format('%s %d 子项',
      [ChildPrefix[Data^.RootIdx mod Length(ChildPrefix)], Data^.ChildIdx + 1]);
end;

procedure TForm1.UpdateSummary(const Prefix: string);
begin
  StatusBar1.Panels[0].Text := Prefix;
  StatusBar1.Panels[1].Text := Format('总节点 %d / 已勾选 %d',
    [VirtualStringTree1.TotalCount, CountChecked]);
end;

procedure TForm1.CountCheckedWalk(Node: PVirtualNode; var ACount: Integer);
begin
  while Node <> nil do
  begin
    if VirtualStringTree1.CheckState[Node] = csCheckedNormal then
      Inc(ACount);
    if VirtualStringTree1.HasChildren[Node] then
      CountCheckedWalk(VirtualStringTree1.GetFirstChild(Node), ACount);
    Node := VirtualStringTree1.GetNextSibling(Node);
  end;
end;

function TForm1.CountChecked: Integer;
begin
  Result := 0;
  CountCheckedWalk(VirtualStringTree1.GetFirst, Result);
end;

procedure TForm1.WalkSetCheck(Node: PVirtualNode; Checked: Boolean);
begin
  while Node <> nil do
  begin
    if Checked then
      VirtualStringTree1.CheckState[Node] := csCheckedNormal
    else
      VirtualStringTree1.CheckState[Node] := csUncheckedNormal;
    if VirtualStringTree1.HasChildren[Node] then
      WalkSetCheck(VirtualStringTree1.GetFirstChild(Node), Checked);
    Node := VirtualStringTree1.GetNextSibling(Node);
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FInitialized := False;
  VirtualStringTree1.NodeDataSize := SizeOf(TTaskNodeData);
  VirtualStringTree1.RootNodeCount := Length(RootTitles);
  StatusBar1.Panels[0].Text := '就绪';
  StatusBar1.Panels[1].Text := '总节点 0 / 已勾选 0';
  StatusBar1.Panels[2].Text := '正在初始化';
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  VirtualStringTree1.FullExpand;
  Application.ProcessMessages;
  FInitialized := True;
  if FState = 2 then
  begin
    // 勾选根节点 1、根节点 2 及其第一个子节点，并把焦点移到根节点 2
    VirtualStringTree1.CheckState[VirtualStringTree1.GetFirst] := csCheckedNormal;
    VirtualStringTree1.CheckState[VirtualStringTree1.GetNextSibling(VirtualStringTree1.GetFirst)] := csCheckedNormal;
    VirtualStringTree1.CheckState[VirtualStringTree1.GetFirstChild(VirtualStringTree1.GetFirst)] := csCheckedNormal;
    VirtualStringTree1.FocusedNode := VirtualStringTree1.GetNextSibling(VirtualStringTree1.GetFirst);
    VirtualStringTree1.Invalidate;
    SetStatus('状态 2：勾选 3 项，焦点在根 2');
  end
  else if FState = 3 then
  begin
    WalkSetCheck(VirtualStringTree1.GetFirst, True);
    VirtualStringTree1.Invalidate;
    SetStatus('状态 3：16 项全选');
  end
  else
    SetStatus('状态 1：初始 4 根 × 3 子');
  UpdateSummary('状态 ' + IntToStr(FState));
end;

procedure TForm1.VirtualStringTree1InitNode(Sender: TBaseVirtualTree;
  ParentNode, Node: PVirtualNode; var InitialStates: TVirtualNodeInitStates);
var
  Data: PTaskNodeData;
begin
  Data := Sender.GetNodeData(Node);
  if Data = nil then
    Exit;
  Node^.CheckType := ctCheckBox;
  FillChar(Data^, SizeOf(TTaskNodeData), 0);
  if ParentNode = nil then
  begin
    Data^.RootIdx := Node^.Index mod Length(RootTitles);
    Data^.ChildIdx := -1;
    Data^.SubCount := 3;
    InitialStates := InitialStates + [ivsHasChildren, ivsExpanded];
  end
  else
  begin
    Data^.RootIdx := ParentNode^.Index mod Length(RootTitles);
    Data^.ChildIdx := Node^.Index;
    Data^.SubCount := 0;
  end;
end;

procedure TForm1.VirtualStringTree1InitChildren(Sender: TBaseVirtualTree;
  Node: PVirtualNode; var ChildCount: Cardinal);
begin
  ChildCount := 3;
end;

procedure TForm1.VirtualStringTree1GetText(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
  var CellText: String);
var
  Data: PTaskNodeData;
begin
  if Node = nil then
    Exit;
  Data := Sender.GetNodeData(Node);
  if Data = nil then
    Exit;
  if Data^.ChildIdx < 0 then
  begin
    case Column of
      0: CellText := RootTitles[Data^.RootIdx mod Length(RootTitles)];
      1: CellText := RootKinds[Data^.RootIdx mod Length(RootKinds)];
      2: CellText := IntToStr(Data^.SubCount);
    end;
  end
  else
  begin
    case Column of
      0: CellText := Format('%s %d 子项',
           [ChildPrefix[Data^.RootIdx mod Length(ChildPrefix)], Data^.ChildIdx + 1]);
      1: CellText := '子项';
      2: CellText := '0';
    end;
  end;
end;

procedure TForm1.VirtualStringTree1Checking(Sender: TBaseVirtualTree;
  Node: PVirtualNode; var NewState: TCheckState; var Allowed: Boolean);
begin
  Allowed := True;
end;

procedure TForm1.VirtualStringTree1Checked(Sender: TBaseVirtualTree;
  Node: PVirtualNode);
begin
  if not FInitialized then
    Exit;
  UpdateSummary('复选框已变更');
  SetStatus('OnChecked 触发');
end;

procedure TForm1.VirtualStringTree1FocusChanged(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex);
begin
  if (Node = nil) or not FInitialized then
    Exit;
  SetStatus('焦点：' + NodeTitle(Node));
end;

procedure TForm1.BtnExpandAllClick(Sender: TObject);
begin
  VirtualStringTree1.FullExpand;
  UpdateSummary('点击：全部展开');
  SetStatus('FullExpand 完成');
end;

procedure TForm1.BtnCollapseAllClick(Sender: TObject);
begin
  VirtualStringTree1.FullCollapse;
  UpdateSummary('点击：全部折叠');
  SetStatus('FullCollapse 完成');
end;

procedure TForm1.BtnCheckAllClick(Sender: TObject);
begin
  WalkSetCheck(VirtualStringTree1.GetFirst, True);
  VirtualStringTree1.Invalidate;
  UpdateSummary('点击：全部勾选');
  SetStatus('批量设置 CheckState = csCheckedNormal');
end;

procedure TForm1.BtnClearChecksClick(Sender: TObject);
begin
  WalkSetCheck(VirtualStringTree1.GetFirst, False);
  VirtualStringTree1.Invalidate;
  UpdateSummary('点击：清空勾选');
  SetStatus('批量设置 CheckState = csUncheckedNormal');
end;

end.