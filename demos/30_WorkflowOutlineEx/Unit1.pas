unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, ComCtrls,
  StdCtrls, LCLType, Types, Math;

type
  TOutlineNode = class(TTreeNode)
  public
    OwnerName: string;
    Status: Integer;
    Progress: Integer;
  end;

  TForm1 = class(TForm)
    PanelHeader: TPanel;
    LabelBrand: TLabel;
    LabelBrandSub: TLabel;
    PanelBadge: TPanel;
    PanelToolbar: TPanel;
    BtnRename: TButton;
    BtnCycle: TButton;
    BtnMarkDone: TButton;
    BtnExpandAll: TButton;
    BtnCollapseAll: TButton;
    BtnReset: TButton;
    LabelToolbarHint: TLabel;
    PanelMetrics: TPanel;
    PanelMetric1: TPanel;
    LabelMetricTasksVal: TLabel;
    LabelMetricTasksCap: TLabel;
    PanelMetric2: TPanel;
    LabelMetricRunningVal: TLabel;
    LabelMetricRunningCap: TLabel;
    PanelMetric3: TPanel;
    LabelMetricBlockedVal: TLabel;
    LabelMetricBlockedCap: TLabel;
    PanelMetric4: TPanel;
    LabelMetricDoneVal: TLabel;
    LabelMetricDoneCap: TLabel;
    StatusBar1: TStatusBar;
    PanelLeft: TPanel;
    PanelTreeHeader: TPanel;
    LabelTreeTitle: TLabel;
    LabelTreeCount: TLabel;
    ShapeDivider1: TShape;
    TreeOutline: TTreeView;
    PanelRight: TPanel;
    LabelInspectorTitle: TLabel;
    LabelSelName: TLabel;
    LabelSelHint: TLabel;
    ShapeDivider2: TShape;
    LabelStatusCap: TLabel;
    ComboBoxStatus: TComboBox;
    LabelProgressCap: TLabel;
    LabelProgressPct: TLabel;
    ProgressBarNode: TProgressBar;
    LabelOwnerCap: TLabel;
    EditOwner: TEdit;
    LabelLegendCap: TLabel;
    ShapeLegend0: TShape;
    LabelLegend0: TLabel;
    ShapeLegend1: TShape;
    LabelLegend1: TLabel;
    ShapeLegend2: TShape;
    LabelLegend2: TLabel;
    ShapeLegend3: TShape;
    LabelLegend3: TLabel;
    MemoLog: TMemo;
    LabelInspectorFoot: TLabel;
    ImageListState: TImageList;
    TimerState: TTimer;

    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure TimerStateTimer(Sender: TObject);
    procedure BtnRenameClick(Sender: TObject);
    procedure BtnCycleClick(Sender: TObject);
    procedure BtnMarkDoneClick(Sender: TObject);
    procedure BtnExpandAllClick(Sender: TObject);
    procedure BtnCollapseAllClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
    procedure ComboBoxStatusChange(Sender: TObject);
    procedure ComboBoxStatusDrawItem(Control: TWinControl; Index: Integer;
      ARect: TRect; State: TOwnerDrawState);
    procedure ComboBoxStatusMeasureItem(Control: TWinControl; Index: Integer;
      var TheHeight: Integer);
    procedure EditOwnerChange(Sender: TObject);
    procedure TreeOutlineCreateNodeClass(Sender: TCustomTreeView;
      var NodeClass: TTreeNodeClass);
    procedure TreeOutlineEditing(Sender: TObject; Node: TTreeNode;
      var AllowEdit: Boolean);
    procedure TreeOutlineEdited(Sender: TObject; Node: TTreeNode; var S: string);
    procedure TreeOutlineEditingEnd(Sender: TObject; Node: TTreeNode;
      Cancel: Boolean);
    procedure TreeOutlineKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure TreeOutlineSelectionChanged(Sender: TObject);
  private
    FUpdatingUI: Boolean;
    FLoading: Boolean;
    FState: Integer;
    FLogCount: Integer;
    procedure BuildStateImages;
    procedure BuildOutline;
    function AddNode(AParent: TTreeNode; const AText, AOwner: string;
      AStatus, AProgress: Integer): TOutlineNode;
    function FindNode(const AText: string): TTreeNode;
    procedure ClearMultiSelection;
    procedure SelectSingle(ANode: TTreeNode);
    procedure SelectMultiDemo;
    procedure RefreshRollups;
    function CountSelected: Integer;
    function CountLeafTasks: Integer;
    function StatusName(AStatus: Integer): string;
    function StatusDesc(AStatus: Integer): string;
    function StatusColor(AStatus: Integer): TColor;
    function IsLeafTask(ANode: TTreeNode): Boolean;
    procedure SetNodeStatus(ANode: TTreeNode; AStatus: Integer);
    procedure ApplyStatusToSelected(AStatus: Integer);
    procedure UpdateStats;
    procedure UpdateStatusBar;
    procedure UpdateInspector;
    procedure LogLine(const S: string);
    procedure SelectTask(const AText: string);
    procedure ApplyState(AState: Integer);
    function EditSelectedNode: Boolean;
  public
  end;

const
  ROOT_TEXT = 'v1.9.0 发布流水线';
  C_BG = TColor($00F9F5F1);
  C_CARD = TColor($00FCFAF8);
  C_BORDER = TColor($00F0E8E2);
  C_DARK = TColor($002A170F);
  C_MUTED = TColor($008B7464);
  C_BLUE = TColor($00F6823B);
  C_LIGHT_BLUE = TColor($00FFF6EF);
  C_SELECT = TColor($00FEEADB);
  C_SELTEXT = TColor($008A3A1E);
  C_AMBER = TColor($000B9EF5);
  C_GREEN = TColor($005EC522);
  C_RED = TColor($004444EF);
  C_PENDING = TColor($00B8A394);
  C_STATUS_NAMES: array[0..3] of string = ('待处理', '运行中', '阻塞', '已完成');
  C_STATUS_DESC: array[0..3] of string = ('尚未开始 · 等待排期', '正在执行 · 自动递增进度', '等待外部依赖 · 需处理', '任务结束 · 进度 100%');

var
  Form1: TForm1;

implementation

{$R *.lfm}

procedure TForm1.FormCreate(Sender: TObject);
begin
  FLoading := True;
  try
    FUpdatingUI := False;
    FState := 1;
    FLogCount := 0;
    BuildStateImages;
    BuildOutline;
    ComboBoxStatus.Items.Clear;
    ComboBoxStatus.Items.Add(C_STATUS_NAMES[0]);
    ComboBoxStatus.Items.Add(C_STATUS_NAMES[1]);
    ComboBoxStatus.Items.Add(C_STATUS_NAMES[2]);
    ComboBoxStatus.Items.Add(C_STATUS_NAMES[3]);
    ComboBoxStatus.ItemIndex := 0;
    ProgressBarNode.Max := 100;
    ProgressBarNode.Min := 0;
    UpdateStats;
    UpdateStatusBar;
  finally
    FLoading := False;
  end;
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  TimerState.Enabled := False;
end;

procedure TForm1.BuildStateImages;
var
  Bmp: TBitmap;
  I: Integer;
begin
  ImageListState.Clear;
  ImageListState.Width := 18;
  ImageListState.Height := 18;
  for I := 0 to 3 do
  begin
    Bmp := TBitmap.Create;
    try
      Bmp.SetSize(18, 18);
      Bmp.Canvas.Brush.Color := clFuchsia;
      Bmp.Canvas.FillRect(0, 0, 18, 18);
      Bmp.Canvas.Brush.Color := StatusColor(I);
      Bmp.Canvas.Pen.Color := StatusColor(I);
      Bmp.Canvas.Pen.Width := 1;
      Bmp.Canvas.Ellipse(3, 3, 15, 15);
      Bmp.TransparentColor := clFuchsia;
      Bmp.Transparent := True;
      ImageListState.Add(Bmp, nil);
    finally
      Bmp.Free;
    end;
  end;
end;

function TForm1.AddNode(AParent: TTreeNode; const AText, AOwner: string;
  AStatus, AProgress: Integer): TOutlineNode;
var
  N: TTreeNode;
begin
  N := TreeOutline.Items.AddChild(AParent, AText);
  Result := TOutlineNode(N);
  Result.OwnerName := AOwner;
  Result.Status := AStatus;
  Result.Progress := AProgress;
  N.StateIndex := AStatus;
end;

procedure TForm1.BuildOutline;
var
  Root, Stage1, Stage2, Stage3, Stage4: TOutlineNode;
begin
  TreeOutline.Items.BeginUpdate;
  try
    TreeOutline.Items.Clear;
    Root := AddNode(nil, ROOT_TEXT, '项目组', 1, 0);

    Stage1 := AddNode(Root, '阶段 01 · 需求与范围', '林晓', 1, 0);
    AddNode(Stage1, '收集社区反馈', '林晓', 3, 100);
    AddNode(Stage1, '确认实验清单', '林晓', 1, 65);
    AddNode(Stage1, '编写验收标准', '陈默', 0, 0);

    Stage2 := AddNode(Root, '阶段 02 · 实验与验证', '陈默', 1, 0);
    AddNode(Stage2, '实现实验 30 控件', '陈默', 1, 42);
    AddNode(Stage2, '实跑 6 状态截图', '陈默', 0, 0);
    AddNode(Stage2, '截图逐张目检', '苏禾', 0, 0);

    Stage3 := AddNode(Root, '阶段 03 · 发布与归档', '苏禾', 2, 0);
    AddNode(Stage3, '构建 Windows x64 包', '苏禾', 2, 70);
    AddNode(Stage3, '同步 GitHub + Gitee', '苏禾', 0, 0);
    AddNode(Stage3, '归档 G 盘与知识库', '周远', 0, 0);

    Stage4 := AddNode(Root, '阶段 04 · 复盘', '周远', 0, 0);
    AddNode(Stage4, '总结踩坑条目', '周远', 2, 30);
    AddNode(Stage4, '更新控件台账', '周远', 0, 0);
  finally
    TreeOutline.Items.EndUpdate;
  end;
  Root.Expand(True);
  RefreshRollups;
end;

function TForm1.FindNode(const AText: string): TTreeNode;
var
  I: Integer;
  N: TTreeNode;
begin
  Result := nil;
  for I := 0 to TreeOutline.Items.Count - 1 do
  begin
    N := TreeOutline.Items[I];
    if SameText(N.Text, AText) then
      Exit(N);
  end;
end;

function TForm1.IsLeafTask(ANode: TTreeNode): Boolean;
begin
  Result := (ANode <> nil) and (ANode.GetFirstChild = nil);
end;

function TForm1.CountLeafTasks: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to TreeOutline.Items.Count - 1 do
    if IsLeafTask(TreeOutline.Items[I]) then
      Inc(Result);
end;

function TForm1.CountSelected: Integer;
var
  I: Integer;
  N: TTreeNode;
begin
  Result := 0;
  for I := 0 to TreeOutline.Items.Count - 1 do
  begin
    N := TreeOutline.Items[I];
    if N.Selected or N.MultiSelected then
      Inc(Result);
  end;
end;

procedure TForm1.ClearMultiSelection;
var
  I: Integer;
  N: TTreeNode;
begin
  for I := 0 to TreeOutline.Items.Count - 1 do
  begin
    N := TreeOutline.Items[I];
    if N.MultiSelected then
      N.MultiSelected := False;
  end;
end;

procedure TForm1.SelectSingle(ANode: TTreeNode);
begin
  if ANode = nil then
    Exit;
  ClearMultiSelection;
  TreeOutline.Selected := ANode;
  ANode.MakeVisible;
  UpdateInspector;
end;

procedure TForm1.SelectMultiDemo;
var
  N1, N2, N3: TTreeNode;
begin
  ClearMultiSelection;
  N1 := FindNode('确认实验清单');
  N2 := FindNode('构建 Windows x64 包');
  N3 := FindNode('归档 G 盘与知识库');
  if N2 <> nil then
  begin
    TreeOutline.Selected := N2;
    N2.MakeVisible;
  end;
  if N1 <> nil then
    N1.MultiSelected := True;
  if N3 <> nil then
    N3.MultiSelected := True;
  UpdateInspector;
end;

procedure TForm1.RefreshRollups;
var
  Root, Stage, Leaf: TTreeNode;
  I: Integer;
  JobCount, BlockedCount, RunningCount, DoneCount, ProgressSum: Integer;
  StageDone, StageBlocked, StageRunning: Boolean;
begin
  Root := FindNode(ROOT_TEXT);
  if Root = nil then
    Exit;

  Stage := Root.GetFirstChild;
  while Stage <> nil do
  begin
    JobCount := 0;
    BlockedCount := 0;
    RunningCount := 0;
    DoneCount := 0;
    ProgressSum := 0;
    StageBlocked := False;
    StageRunning := False;
    StageDone := True;
    Leaf := Stage.GetFirstChild;
    while Leaf <> nil do
    begin
      Inc(JobCount);
      Inc(ProgressSum, TOutlineNode(Leaf).Progress);
      case TOutlineNode(Leaf).Status of
        0: StageDone := False;
        1: begin StageRunning := True; StageDone := False; end;
        2: begin StageBlocked := True; StageDone := False; end;
        3: Inc(DoneCount);
      end;
      Leaf := Leaf.GetNextSibling;
    end;
    if JobCount > 0 then
    begin
      if StageBlocked then
        TOutlineNode(Stage).Status := 2
      else if StageDone then
        TOutlineNode(Stage).Status := 3
      else if StageRunning then
        TOutlineNode(Stage).Status := 1
      else
        TOutlineNode(Stage).Status := 0;
      TOutlineNode(Stage).Progress := Round(ProgressSum / JobCount);
      Stage.StateIndex := TOutlineNode(Stage).Status;
    end;
    Stage := Stage.GetNextSibling;
  end;

  JobCount := 0;
  BlockedCount := 0;
  RunningCount := 0;
  DoneCount := 0;
  ProgressSum := 0;
  for I := 0 to TreeOutline.Items.Count - 1 do
  begin
    Leaf := TreeOutline.Items[I];
    if not IsLeafTask(Leaf) then
      Continue;
    Inc(JobCount);
    Inc(ProgressSum, TOutlineNode(Leaf).Progress);
    case TOutlineNode(Leaf).Status of
      0: ;
      1: Inc(RunningCount);
      2: Inc(BlockedCount);
      3: Inc(DoneCount);
    end;
  end;
  if JobCount > 0 then
  begin
    if BlockedCount > 0 then
      TOutlineNode(Root).Status := 2
    else if DoneCount = JobCount then
      TOutlineNode(Root).Status := 3
    else if RunningCount > 0 then
      TOutlineNode(Root).Status := 1
    else
      TOutlineNode(Root).Status := 0;
    TOutlineNode(Root).Progress := Round(ProgressSum / JobCount);
    Root.StateIndex := TOutlineNode(Root).Status;
  end;
end;

function TForm1.StatusName(AStatus: Integer): string;
begin
  if (AStatus >= 0) and (AStatus <= 3) then
    Result := C_STATUS_NAMES[AStatus]
  else
    Result := '未知';
end;

function TForm1.StatusDesc(AStatus: Integer): string;
begin
  if (AStatus >= 0) and (AStatus <= 3) then
    Result := C_STATUS_DESC[AStatus]
  else
    Result := '';
end;

function TForm1.StatusColor(AStatus: Integer): TColor;
begin
  case AStatus of
    1: Result := C_BLUE;
    2: Result := C_AMBER;
    3: Result := C_GREEN;
  else
    Result := C_PENDING;
  end;
end;

procedure TForm1.SetNodeStatus(ANode: TTreeNode; AStatus: Integer);
var
  O: TOutlineNode;
begin
  if ANode = nil then
    Exit;
  O := TOutlineNode(ANode);
  O.Status := AStatus;
  ANode.StateIndex := AStatus;
  case AStatus of
    0: O.Progress := 0;
    1: if O.Progress <= 0 then O.Progress := 35;
    2: if O.Progress <= 0 then O.Progress := 25;
    3: O.Progress := 100;
  end;
end;

procedure TForm1.ApplyStatusToSelected(AStatus: Integer);
var
  I, ChangedCount, TotalSel: Integer;
  N: TTreeNode;
begin
  if (AStatus < 0) or (AStatus > 3) then
    Exit;
  ChangedCount := 0;
  TotalSel := 0;
  for I := 0 to TreeOutline.Items.Count - 1 do
  begin
    N := TreeOutline.Items[I];
    if not (N.Selected or N.MultiSelected) then
      Continue;
    Inc(TotalSel);
    if not IsLeafTask(N) then
      Continue;
    SetNodeStatus(N, AStatus);
    Inc(ChangedCount);
  end;
  if ChangedCount = 0 then
  begin
    if TotalSel > 0 then
      LogLine('阶段/根节点状态由子任务汇总，未直接修改')
    else
      LogLine('未选择节点，无法应用状态');
  end
  else
  begin
    if ChangedCount > 1 then
      LogLine(Format('批量设置 %d 个任务为「%s」', [ChangedCount, StatusName(AStatus)]))
    else
    begin
      N := TreeOutline.Selected;
      if N <> nil then
        LogLine(Format('设置「%s」为「%s」', [N.Text, StatusName(AStatus)]));
    end;
  end;
  RefreshRollups;
  UpdateInspector;
end;

procedure TForm1.UpdateStats;
var
  I: Integer;
  TaskTotal: Integer;
  Counts: array[0..3] of Integer;
  N: TTreeNode;
begin
  TaskTotal := 0;
  Counts[0] := 0;
  Counts[1] := 0;
  Counts[2] := 0;
  Counts[3] := 0;
  for I := 0 to TreeOutline.Items.Count - 1 do
  begin
    N := TreeOutline.Items[I];
    if not IsLeafTask(N) then
      Continue;
    Inc(TaskTotal);
    if (TOutlineNode(N).Status >= 0) and (TOutlineNode(N).Status <= 3) then
      Inc(Counts[TOutlineNode(N).Status]);
  end;
  LabelMetricTasksVal.Caption := IntToStr(TaskTotal);
  LabelMetricRunningVal.Caption := IntToStr(Counts[1]);
  LabelMetricBlockedVal.Caption := IntToStr(Counts[2]);
  LabelMetricDoneVal.Caption := IntToStr(Counts[3]);
  LabelTreeCount.Caption := Format('%d 个节点 / %d 个任务', [TreeOutline.Items.Count, TaskTotal]);
end;

procedure TForm1.UpdateStatusBar;
var
  SelCount: Integer;
  N: TTreeNode;
begin
  N := TreeOutline.Selected;
  SelCount := CountSelected;
  StatusBar1.Panels[0].Text := Format('就绪 · %d 个节点 / %d 个任务', [TreeOutline.Items.Count, CountLeafTasks]);
  if N = nil then
    StatusBar1.Panels[1].Text := '未选中节点'
  else if not IsLeafTask(N) then
    StatusBar1.Panels[1].Text := Format('已选 %d 项 · 节点汇总', [SelCount])
  else
    StatusBar1.Panels[1].Text := Format('已选 %d 项 · %s', [SelCount, StatusName(TOutlineNode(N).Status)]);
  StatusBar1.Panels[2].Text := 'TreeView 多选 · 自定义节点 · OwnerDraw 下拉';
end;

procedure TForm1.UpdateInspector;
var
  N: TTreeNode;
  O: TOutlineNode;
  SelCount: Integer;
  Editable: Boolean;
begin
  if FUpdatingUI then
    Exit;
  FUpdatingUI := True;
  try
    N := TreeOutline.Selected;
    SelCount := CountSelected;
    if N = nil then
    begin
      LabelSelName.Caption := '未选择节点';
      LabelSelHint.Caption := '在左侧大纲中选择一个任务或阶段';
      LabelProgressPct.Caption := '0%';
      ProgressBarNode.Position := 0;
      EditOwner.Text := '';
      ComboBoxStatus.ItemIndex := -1;
      ComboBoxStatus.Enabled := False;
      EditOwner.Enabled := False;
    end
    else
    begin
      O := TOutlineNode(N);
      Editable := IsLeafTask(N);
      LabelSelName.Caption := N.Text;
      if not Editable then
      begin
        if N.Parent = nil then
          LabelSelHint.Caption := Format('已选 %d 项 · 根节点（只读汇总）', [SelCount])
        else
          LabelSelHint.Caption := Format('已选 %d 项 · 阶段节点（子任务汇总）', [SelCount]);
      end
      else if SelCount > 1 then
        LabelSelHint.Caption := Format('已选 %d 项 · 批量应用', [SelCount])
      else
        LabelSelHint.Caption := '已选 1 项 · 单选';
      ProgressBarNode.Position := EnsureRange(O.Progress, 0, 100);
      LabelProgressPct.Caption := IntToStr(O.Progress) + '%';
      EditOwner.Text := O.OwnerName;
      ComboBoxStatus.ItemIndex := O.Status;
      ComboBoxStatus.Enabled := Editable;
      EditOwner.Enabled := Editable;
    end;
    UpdateStats;
    UpdateStatusBar;
  finally
    FUpdatingUI := False;
  end;
end;

procedure TForm1.LogLine(const S: string);
begin
  Inc(FLogCount);
  MemoLog.Lines.Add(Format('[%02d] %s', [FLogCount, S]));
  if MemoLog.Lines.Count > 8 then
    MemoLog.Lines.Delete(0);
  MemoLog.SelStart := Length(MemoLog.Text);
end;

procedure TForm1.SelectTask(const AText: string);
var
  N: TTreeNode;
begin
  N := FindNode(AText);
  if N <> nil then
    SelectSingle(N);
end;

function TForm1.EditSelectedNode: Boolean;
var
  N: TTreeNode;
begin
  Result := False;
  N := TreeOutline.Selected;
  if N = nil then
  begin
    LogLine('请先选择一个节点再重命名');
    Exit;
  end;
  if N.Parent = nil then
  begin
    LogLine('根节点不可重命名，请选择阶段或任务');
    Exit;
  end;
  TreeOutline.SetFocus;
  N.MakeVisible;
  N.EditText;
  Result := TreeOutline.IsEditing;
  if Result then
    LogLine('已打开就地编辑器：' + N.Text)
  else
    LogLine('就地编辑器未打开（EditText=False）');
end;

procedure TForm1.ComboBoxStatusDrawItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: TOwnerDrawState);
var
  C: TComboBox;
  Idx: Integer;
  R: TRect;
begin
  C := TComboBox(Control);
  Idx := Index;
  if (Idx < 0) or (Idx > 3) then
    Idx := C.ItemIndex;
  if (Idx < 0) or (Idx > 3) then
    Exit;

  C.Canvas.Brush.Style := bsSolid;
  if odSelected in State then
    C.Canvas.Brush.Color := C_LIGHT_BLUE
  else
    C.Canvas.Brush.Color := clWhite;
  C.Canvas.FillRect(ARect);

  C.Canvas.Pen.Style := psClear;
  C.Canvas.Brush.Color := StatusColor(Idx);
  C.Canvas.Ellipse(ARect.Left + 14, ARect.Top + 17, ARect.Left + 26, ARect.Top + 29);

  C.Canvas.Pen.Style := psSolid;
  C.Canvas.Font := C.Font;
  C.Canvas.Font.Style := [fsBold];
  C.Canvas.Font.Color := C_DARK;
  R := Rect(ARect.Left + 38, ARect.Top + 2, ARect.Right - 8, ARect.Top + 23);
  C.Canvas.TextRect(R, ARect.Left + 38, ARect.Top + 3, StatusName(Idx));

  C.Canvas.Font.Style := [];
  C.Canvas.Font.Color := C_MUTED;
  R := Rect(ARect.Left + 38, ARect.Top + 23, ARect.Right - 8, ARect.Top + 44);
  C.Canvas.TextRect(R, ARect.Left + 38, ARect.Top + 24, StatusDesc(Idx));
end;

procedure TForm1.ComboBoxStatusMeasureItem(Control: TWinControl; Index: Integer;
  var TheHeight: Integer);
begin
  TheHeight := 46;
end;

procedure TForm1.ComboBoxStatusChange(Sender: TObject);
begin
  if FUpdatingUI or FLoading then
    Exit;
  ApplyStatusToSelected(ComboBoxStatus.ItemIndex);
end;

procedure TForm1.EditOwnerChange(Sender: TObject);
var
  N: TTreeNode;
begin
  if FUpdatingUI or FLoading then
    Exit;
  N := TreeOutline.Selected;
  if (N <> nil) and IsLeafTask(N) then
    TOutlineNode(N).OwnerName := EditOwner.Text;
end;

procedure TForm1.TreeOutlineCreateNodeClass(Sender: TCustomTreeView;
  var NodeClass: TTreeNodeClass);
begin
  NodeClass := TOutlineNode;
end;

procedure TForm1.TreeOutlineEditing(Sender: TObject; Node: TTreeNode;
  var AllowEdit: Boolean);
begin
  AllowEdit := Node.Parent <> nil;
  if not AllowEdit then
    LogLine('根节点不可重命名');
end;

procedure TForm1.TreeOutlineEdited(Sender: TObject; Node: TTreeNode;
  var S: string);
begin
  S := Trim(S);
  if S = '' then
  begin
    S := Node.Text;
    LogLine('重命名为空，已保留原名');
  end
  else
  begin
    if Length(S) > 40 then
      S := Copy(S, 1, 40);
    LogLine('已重命名：' + Node.Text + ' → ' + S);
  end;
end;

procedure TForm1.TreeOutlineEditingEnd(Sender: TObject; Node: TTreeNode;
  Cancel: Boolean);
begin
  UpdateInspector;
end;

procedure TForm1.TreeOutlineKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F2 then
  begin
    EditSelectedNode;
    Key := 0;
  end
  else if Key = VK_SPACE then
  begin
    BtnCycleClick(nil);
    Key := 0;
  end;
end;

procedure TForm1.TreeOutlineSelectionChanged(Sender: TObject);
begin
  if FLoading then
    Exit;
  UpdateInspector;
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_F2 then
  begin
    EditSelectedNode;
    Key := 0;
  end;
end;

procedure TForm1.BtnRenameClick(Sender: TObject);
begin
  EditSelectedNode;
end;

procedure TForm1.BtnCycleClick(Sender: TObject);
var
  I, ChangedCount, NewStatus: Integer;
  N: TTreeNode;
begin
  ChangedCount := 0;
  for I := 0 to TreeOutline.Items.Count - 1 do
  begin
    N := TreeOutline.Items[I];
    if not (N.Selected or N.MultiSelected) then
      Continue;
    if not IsLeafTask(N) then
      Continue;
    NewStatus := (TOutlineNode(N).Status + 1) mod 4;
    SetNodeStatus(N, NewStatus);
    Inc(ChangedCount);
  end;
  if ChangedCount = 0 then
    LogLine('未选择任务，无法切换状态')
  else
    LogLine(Format('切换 %d 个任务的状态（待处理→运行中→阻塞→已完成）', [ChangedCount]));
  RefreshRollups;
  UpdateInspector;
end;

procedure TForm1.BtnMarkDoneClick(Sender: TObject);
begin
  ApplyStatusToSelected(3);
end;

procedure TForm1.BtnExpandAllClick(Sender: TObject);
begin
  TreeOutline.FullExpand;
  LogLine('展开全部阶段与任务');
end;

procedure TForm1.BtnCollapseAllClick(Sender: TObject);
var
  Root: TTreeNode;
begin
  TreeOutline.FullCollapse;
  Root := FindNode(ROOT_TEXT);
  if Root <> nil then
    Root.Expand(False);
  LogLine('折叠全部阶段，仅保留阶段汇总行');
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  FLogCount := 0;
  MemoLog.Lines.Clear;
  FLoading := True;
  try
    BuildOutline;
  finally
    FLoading := False;
  end;
  SelectTask('实现实验 30 控件');
  LogLine('已重置为初始发布流水线');
  UpdateInspector;
end;

procedure TForm1.TimerStateTimer(Sender: TObject);
var
  N: TTreeNode;
begin
  TimerState.Enabled := False;
  if FState <> 3 then
    Exit;
  N := FindNode('实现实验 30 控件');
  if N = nil then
    Exit;
  SelectSingle(N);
  TreeOutline.SetFocus;
  N.MakeVisible;
  N.EditText;
  if TreeOutline.IsEditing then
    LogLine('状态 3：就地重命名编辑器已打开（IsEditing=True）')
  else
    LogLine('状态 3：就地编辑器打开失败');
end;

procedure TForm1.ApplyState(AState: Integer);
var
  Stage3, Stage4, Root: TTreeNode;
begin
  FState := AState;
  FLogCount := 0;
  MemoLog.Lines.Clear;
  TimerState.Enabled := False;
  FLoading := True;
  try
    BuildOutline;
    ComboBoxStatus.Enabled := True;
    EditOwner.Enabled := True;
  finally
    FLoading := False;
  end;
  case AState of
    1:
      begin
        SelectTask('实现实验 30 控件');
        LogLine('状态 1：默认展开全部阶段，选中「实现实验 30 控件」');
      end;
    2:
      begin
        SelectMultiDemo;
        LogLine('状态 2：Ctrl 多选 3 个跨阶段任务，检查器显示批量提示');
      end;
    3:
      begin
        SelectTask('实现实验 30 控件');
        LogLine('状态 3：准备打开就地重命名编辑器…');
        TimerState.Enabled := True;
      end;
    4:
      begin
        SelectMultiDemo;
        LogLine('状态 4：多选 3 个任务并批量改为「已完成」');
        ApplyStatusToSelected(3);
      end;
    5:
      begin
        Stage3 := FindNode('阶段 03 · 发布与归档');
        Stage4 := FindNode('阶段 04 · 复盘');
        if Stage3 <> nil then
          Stage3.Collapse(True);
        if Stage4 <> nil then
          Stage4.Collapse(True);
        SelectTask('实现实验 30 控件');
        LogLine('状态 5：折叠阶段 03 / 04，保留阶段进度图标');
      end;
    6:
      begin
        Root := FindNode(ROOT_TEXT);
        if Root <> nil then
        begin
          Root.Expand(True);
          Stage3 := Root.GetFirstChild;
          while Stage3 <> nil do
          begin
            Stage3.Collapse(True);
            Stage3 := Stage3.GetNextSibling;
          end;
          SelectSingle(Root);
        end;
        LogLine('状态 6：阶段全部折叠，仅显示 4 个阶段汇总行');
      end;
  else
    begin
      SelectTask('实现实验 30 控件');
      LogLine('状态 1：默认展开全部阶段');
    end;
  end;
  UpdateInspector;
end;

procedure TForm1.FormShow(Sender: TObject);
var
  I: Integer;
  S: string;
begin
  for I := 1 to ParamCount do
  begin
    S := ParamStr(I);
    if Copy(S, 1, 8) = '--state=' then
      FState := StrToIntDef(Copy(S, 9, 10), 1);
  end;
  if (FState < 1) or (FState > 6) then
    FState := 1;
  ApplyState(FState);
end;

end.