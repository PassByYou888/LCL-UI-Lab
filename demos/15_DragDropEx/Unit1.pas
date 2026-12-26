unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ComCtrls;

type
  TForm1 = class(TForm)
    PanelTop: TPanel;
    LabelTitle: TLabel;
    LabelHint: TLabel;
    BtnReset: TButton;
    GbList: TGroupBox;
    LvTasks: TListView;
    GbLists: TGroupBox;
    LabelTodo: TLabel;
    LabelDone: TLabel;
    LbTodo: TListBox;
    LbDone: TListBox;
    GbTree: TGroupBox;
    TreeCats: TTreeView;
    GbLog: TGroupBox;
    MemoLog: TMemo;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
    procedure LvTasksStartDrag(Sender: TObject; var DragObject: TDragObject);
    procedure LvTasksDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure LvTasksDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure LvTasksEndDrag(Sender, Target: TObject; X, Y: Integer);
    procedure ListsStartDrag(Sender: TObject; var DragObject: TDragObject);
    procedure ListsDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure ListsDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure ListsEndDrag(Sender, Target: TObject; X, Y: Integer);
    procedure TreeCatsStartDrag(Sender: TObject; var DragObject: TDragObject);
    procedure TreeCatsDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure TreeCatsDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure TreeCatsEndDrag(Sender, Target: TObject; X, Y: Integer);
  private
    FStateApplied: Boolean;
    FTaskStartIndex: Integer;
    FListSource: TListBox;
    FListIndex: Integer;
    FTreeSource: TTreeNode;
    FStartCount: Integer;
    FOverCount: Integer;
    FDropCount: Integer;
    FEndCount: Integer;
    function SelectedState: Integer;
    procedure InitData;
    procedure InitLog;
    procedure ResetCounters;
    procedure UpdateCounts;
    procedure UpdateAction(const AAction: string);
    procedure AddLog(const ALine: string);
    procedure AddTask(const ATask, AGroup: string);
    procedure RenumberTasks;
    function ListTitle(AList: TListBox): string;
    procedure DoReorderTask(AFrom, ATo: Integer; const AMode: string);
    procedure DoMoveListBoxItem(SrcList: TListBox; AIndex: Integer;
      DstList: TListBox; const AMode: string);
    procedure DoMoveTreeNode(SrcNode, DstNode: TTreeNode; const AMode: string);
    procedure ApplyState(AState: Integer);
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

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

function TForm1.ListTitle(AList: TListBox): string;
begin
  if AList = LbTodo then
    Result := '待办'
  else if AList = LbDone then
    Result := '已完成'
  else
    Result := AList.Name;
end;

procedure TForm1.UpdateCounts;
begin
  StatusBar1.Panels[2].Text := Format('事件计数：Start=%d  Over=%d  Drop=%d  End=%d',
    [FStartCount, FOverCount, FDropCount, FEndCount]);
end;

procedure TForm1.UpdateAction(const AAction: string);
begin
  StatusBar1.Panels[1].Text := '当前动作：' + AAction;
end;

procedure TForm1.AddLog(const ALine: string);
begin
  MemoLog.Lines.Add(ALine);
end;

function ObjClass(AObj: TObject): string;
begin
  if AObj = nil then
    Result := 'nil'
  else
    Result := AObj.ClassName;
end;

procedure TForm1.ResetCounters;
begin
  FStartCount := 0;
  FOverCount := 0;
  FDropCount := 0;
  FEndCount := 0;
  FTaskStartIndex := -1;
  FListSource := nil;
  FListIndex := -1;
  FTreeSource := nil;
  UpdateCounts;
end;

procedure TForm1.InitLog;
begin
  MemoLog.Lines.Clear;
  MemoLog.Lines.Add('拖放事件日志已就绪：在左侧三个区域中按住鼠标拖动，操作记录会追加在这里。');
  MemoLog.Lines.Add('提示：OnDragOver 只更新状态栏计数（触发频繁），OnStartDrag / OnDragDrop / OnEndDrag 写入本日志。');
  StatusBar1.Panels[0].Text := '操作提示：在任意列表或树中按住左键拖动即可';
  StatusBar1.Panels[1].Text := '当前动作：—';
end;

procedure TForm1.AddTask(const ATask, AGroup: string);
var
  Item: TListItem;
begin
  Item := LvTasks.Items.Add;
  Item.Caption := ATask;
  Item.SubItems.Add(AGroup);
  Item.SubItems.Add('0');
end;

procedure TForm1.RenumberTasks;
var
  i: Integer;
  It: TListItem;
begin
  for i := 0 to LvTasks.Items.Count - 1 do
  begin
    It := LvTasks.Items[i];
    if It.SubItems.Count < 2 then
      It.SubItems.Add('');
    It.SubItems[1] := IntToStr(i + 1);
  end;
end;

procedure TForm1.InitData;
var
  Root, P, D, R, T, N: TTreeNode;
begin
  LvTasks.Items.BeginUpdate;
  try
    LvTasks.Items.Clear;
    AddTask('需求评审', '产品组');
    AddTask('原型设计', '设计组');
    AddTask('界面开发', '研发组');
    AddTask('联调测试', '测试组');
    AddTask('发布上线', '运维组');
    RenumberTasks;
    LvTasks.ItemIndex := 0;
    LvTasks.Selected := LvTasks.Items[0];
  finally
    LvTasks.Items.EndUpdate;
  end;

  LbTodo.Items.Clear;
  LbTodo.Items.Add('整理控件清单');
  LbTodo.Items.Add('补充截图');
  LbTodo.Items.Add('回写知识库');
  LbTodo.Items.Add('复核跨平台记录');
  LbTodo.Items.Add('补充属性表');
  LbTodo.ItemIndex := 0;

  LbDone.Items.Clear;
  LbDone.Items.Add('搭建实验工程');
  LbDone.Items.Add('编译通过');
  LbDone.ItemIndex := 0;

  TreeCats.Items.BeginUpdate;
  try
    TreeCats.Items.Clear;
    Root := TreeCats.Items.Add(nil, '项目组');
    P := TreeCats.Items.AddChild(Root, '产品组');
    TreeCats.Items.AddChild(P, '需求分析');
    D := TreeCats.Items.AddChild(Root, '设计组');
    TreeCats.Items.AddChild(D, '视觉规范');
    R := TreeCats.Items.AddChild(Root, '研发组');
    TreeCats.Items.AddChild(R, '界面开发');
    TreeCats.Items.AddChild(R, '核心引擎');
    T := TreeCats.Items.AddChild(Root, '测试组');
    N := TreeCats.Items.AddChild(T, '回归测试');
    TreeCats.FullExpand;
    TreeCats.Selected := N;
  finally
    TreeCats.Items.EndUpdate;
  end;
end;

procedure TForm1.DoReorderTask(AFrom, ATo: Integer; const AMode: string);
var
  TaskName: string;
begin
  if (AFrom < 0) or (AFrom >= LvTasks.Items.Count) then
    Exit;
  if (ATo < 0) or (ATo >= LvTasks.Items.Count) then
    Exit;
  if AFrom = ATo then
    Exit;
  TaskName := LvTasks.Items[AFrom].Caption;
  LvTasks.Items.Move(AFrom, ATo);
  RenumberTasks;
  LvTasks.ItemIndex := ATo;
  LvTasks.Selected := LvTasks.Items[ATo];
  AddLog(Format('[%s] 任务重排：%s 第 %d 位 → 第 %d 位',
    [AMode, TaskName, AFrom + 1, ATo + 1]));
  UpdateAction(Format('任务重排：%s 移到第 %d 位', [TaskName, ATo + 1]));
end;

procedure TForm1.DoMoveListBoxItem(SrcList: TListBox; AIndex: Integer;
  DstList: TListBox; const AMode: string);
var
  s: string;
begin
  if (SrcList = nil) or (DstList = nil) or (SrcList = DstList) then
    Exit;
  if (AIndex < 0) or (AIndex >= SrcList.Items.Count) then
    Exit;
  s := SrcList.Items[AIndex];
  SrcList.Items.Delete(AIndex);
  DstList.Items.Add(s);
  DstList.ItemIndex := DstList.Items.Count - 1;
  AddLog(Format('[%s] 列表互拖：%s → %s：%s',
    [AMode, ListTitle(SrcList), ListTitle(DstList), s]));
  UpdateAction(Format('%s → %s：%s', [ListTitle(SrcList), ListTitle(DstList), s]));
end;

procedure TForm1.DoMoveTreeNode(SrcNode, DstNode: TTreeNode; const AMode: string);
var
  SrcText, DstText: string;
begin
  if (SrcNode = nil) or (DstNode = nil) then
    Exit;
  if (SrcNode = DstNode) or DstNode.HasAsParent(SrcNode) then
    Exit;
  SrcText := SrcNode.Text;
  DstText := DstNode.Text;
  SrcNode.MoveTo(DstNode, naAddChild);
  DstNode.Expand(True);
  TreeCats.Selected := SrcNode;
  TreeCats.FullExpand;
  AddLog(Format('[%s] 树节点改父级：%s 挂到 %s 之下',
    [AMode, SrcText, DstText]));
  UpdateAction(Format('树节点：%s → %s 的子节点', [SrcText, DstText]));
end;

procedure TForm1.LvTasksStartDrag(Sender: TObject; var DragObject: TDragObject);
begin
  if LvTasks.Selected <> nil then
    FTaskStartIndex := LvTasks.Selected.Index
  else
    FTaskStartIndex := -1;
  Inc(FStartCount);
  UpdateCounts;
  if FTaskStartIndex >= 0 then
    AddLog(Format('[StartDrag] LvTasks 开始拖动：%s',
      [LvTasks.Items[FTaskStartIndex].Caption]))
  else
    AddLog('[StartDrag] LvTasks 开始拖动：未选中行');
end;

procedure TForm1.LvTasksDragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
var
  Target: TListItem;
begin
  Target := LvTasks.GetItemAt(X, Y);
  Accept := (Source = LvTasks) and (Target <> nil);
  if State = dsDragEnter then
  begin
    if Target = nil then
      AddLog(Format('[DragOver] LvTasks 进入 Source=%s(%s) X=%d Y=%d 目标行=nil Accept=%s',
        [ObjClass(Source), ObjClass(Sender), X, Y, BoolToStr(Accept, True)]))
    else
      AddLog(Format('[DragOver] LvTasks 进入 Source=%s X=%d Y=%d 目标行=%s Accept=%s',
        [ObjClass(Source), X, Y, Target.Caption, BoolToStr(Accept, True)]));
  end;
  Inc(FOverCount);
  UpdateCounts;
end;

procedure TForm1.LvTasksDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  Target: TListItem;
begin
  Inc(FDropCount);
  UpdateCounts;
  if Source <> LvTasks then
    Exit;
  Target := LvTasks.GetItemAt(X, Y);
  if (Target = nil) or (FTaskStartIndex < 0) then
  begin
    AddLog('[DragDrop] LvTasks 未落在有效目标行，忽略');
    Exit;
  end;
  DoReorderTask(FTaskStartIndex, Target.Index, 'DragDrop');
end;

procedure TForm1.LvTasksEndDrag(Sender, Target: TObject; X, Y: Integer);
begin
  Inc(FEndCount);
  UpdateCounts;
  if Target = nil then
    AddLog('[EndDrag] LvTasks 结束拖动：Target=nil')
  else
    AddLog('[EndDrag] LvTasks 结束拖动：Target=' + (Target as TComponent).Name);
end;

procedure TForm1.ListsStartDrag(Sender: TObject; var DragObject: TDragObject);
begin
  if Sender is TListBox then
  begin
    FListSource := TListBox(Sender);
    FListIndex := FListSource.ItemIndex;
    Inc(FStartCount);
    UpdateCounts;
    if FListIndex >= 0 then
      AddLog(Format('[StartDrag] %s 开始拖动：%s',
        [ListTitle(FListSource), FListSource.Items[FListIndex]]))
    else
      AddLog(Format('[StartDrag] %s 开始拖动：未选中项', [ListTitle(FListSource)]));
  end;
end;

procedure TForm1.ListsDragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
begin
  Accept := (Source is TListBox) and (Sender is TListBox)
    and (Source <> Sender) and (TListBox(Source).ItemIndex >= 0);
  if State = dsDragEnter then
    AddLog(Format('[DragOver] 列表进入 Source=%s(%s) Accept=%s',
      [ObjClass(Source), ObjClass(Sender), BoolToStr(Accept, True)]));
  Inc(FOverCount);
  UpdateCounts;
end;

procedure TForm1.ListsDragDrop(Sender, Source: TObject; X, Y: Integer);
begin
  Inc(FDropCount);
  UpdateCounts;
  if (Sender is TListBox) and (Source is TListBox) and (Source <> Sender) then
  begin
    if TListBox(Source).ItemIndex < 0 then
    begin
      AddLog('[DragDrop] 源列表未选中项，忽略');
      Exit;
    end;
    DoMoveListBoxItem(TListBox(Source), TListBox(Source).ItemIndex,
      TListBox(Sender), 'DragDrop');
  end;
end;

procedure TForm1.ListsEndDrag(Sender, Target: TObject; X, Y: Integer);
begin
  Inc(FEndCount);
  UpdateCounts;
  if Target = nil then
    AddLog('[EndDrag] 列表结束拖动：Target=nil（未落在有效目标）')
  else
    AddLog('[EndDrag] 列表结束拖动：Target=' + (Target as TComponent).Name);
end;

procedure TForm1.TreeCatsStartDrag(Sender: TObject; var DragObject: TDragObject);
begin
  FTreeSource := TreeCats.Selected;
  Inc(FStartCount);
  UpdateCounts;
  if FTreeSource <> nil then
    AddLog('[StartDrag] TreeCats 开始拖动节点：' + FTreeSource.Text)
  else
    AddLog('[StartDrag] TreeCats 开始拖动：未选中节点');
end;

procedure TForm1.TreeCatsDragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
var
  Target: TTreeNode;
begin
  Target := TreeCats.GetNodeAt(X, Y);
  Accept := (Source = TreeCats) and (FTreeSource <> nil) and (Target <> nil)
    and (Target <> FTreeSource) and not Target.HasAsParent(FTreeSource);
  if State = dsDragEnter then
  begin
    if Target = nil then
      AddLog(Format('[DragOver] TreeCats 进入 Source=%s X=%d Y=%d 目标=nil Accept=%s',
        [ObjClass(Source), X, Y, BoolToStr(Accept, True)]))
    else
      AddLog(Format('[DragOver] TreeCats 进入 Source=%s X=%d Y=%d 目标=%s Accept=%s',
        [ObjClass(Source), X, Y, Target.Text, BoolToStr(Accept, True)]));
  end;
  Inc(FOverCount);
  UpdateCounts;
end;

procedure TForm1.TreeCatsDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  Target: TTreeNode;
begin
  Inc(FDropCount);
  UpdateCounts;
  if Source <> TreeCats then
    Exit;
  Target := TreeCats.GetNodeAt(X, Y);
  if (Target = nil) or (FTreeSource = nil) then
  begin
    AddLog('[DragDrop] TreeCats 未落在有效节点，忽略');
    Exit;
  end;
  if (Target = FTreeSource) or Target.HasAsParent(FTreeSource) then
  begin
    AddLog('[DragDrop] 不能把节点拖到自身或后代节点，忽略');
    Exit;
  end;
  DoMoveTreeNode(FTreeSource, Target, 'DragDrop');
end;

procedure TForm1.TreeCatsEndDrag(Sender, Target: TObject; X, Y: Integer);
begin
  Inc(FEndCount);
  UpdateCounts;
  if Target = nil then
    AddLog('[EndDrag] TreeCats 结束拖动：Target=nil')
  else
    AddLog('[EndDrag] TreeCats 结束拖动：Target=' + (Target as TComponent).Name);
end;

procedure TForm1.ApplyState(AState: Integer);
var
  SrcNode, DstNode: TTreeNode;
begin
  if AState = 2 then
  begin
    AddLog('--- 状态 2：程序化调用同一移动函数，模拟拖放结果 ---');
    DoReorderTask(0, 3, 'Sim');
    DoMoveListBoxItem(LbTodo, 0, LbDone, 'Sim');
    AddLog('说明：真实鼠标拖放会依次触发 OnStartDrag → OnDragOver → OnDragDrop → OnEndDrag。');
  end
  else if AState = 3 then
  begin
    AddLog('--- 状态 3：树节点改父级（程序化调用 MoveTo(naAddChild)） ---');
    SrcNode := TreeCats.Items.FindNodeWithText('测试组');
    DstNode := TreeCats.Items.FindNodeWithText('研发组');
    DoMoveTreeNode(SrcNode, DstNode, 'Sim');
    AddLog('说明：OnDragOver 会拒绝自身/后代节点，避免把父节点拖进自己的子树。');
  end
  else
    UpdateAction('等待拖动（初始状态）');
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FStateApplied := False;
  InitData;
  InitLog;
  ResetCounters;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  if FStateApplied then
    Exit;
  FStateApplied := True;
  ApplyState(SelectedState);
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  InitData;
  InitLog;
  ResetCounters;
  FStateApplied := True;
  UpdateAction('已重置示例数据');
end;

end.