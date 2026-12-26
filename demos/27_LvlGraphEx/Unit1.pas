unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, LvlGraphCtrl, FPImage, GraphType;

type
  TForm1 = class(TForm)
    PanelHeader: TPanel;
    LabelTitle: TLabel;
    LabelSub: TLabel;
    StatusBar1: TStatusBar;
    PanelLeft: TPanel;
    LabelPanelTitle: TLabel;
    LabelSelected: TLabel;
    BtnLoad: TButton;
    BtnLayout: TButton;
    BtnHighlight: TButton;
    LabelShape: TLabel;
    ComboShape: TComboBox;
    ChkStraight: TCheckBox;
    ChkHover: TCheckBox;
    ChkBackEdges: TCheckBox;
    BtnReset: TButton;
    LabelLog: TLabel;
    MemoLog: TMemo;
    Splitter1: TSplitter;
    Graph1: TLvlGraphControl;
    Timer1: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnLoadClick(Sender: TObject);
    procedure BtnLayoutClick(Sender: TObject);
    procedure BtnHighlightClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
    procedure ComboShapeChange(Sender: TObject);
    procedure OptionChange(Sender: TObject);
    procedure Graph1SelectionChanged(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
  private
    FReady: Boolean;
    FLoaded: Boolean;
    FState: Integer;
    FHighlight: Boolean;
    FNodes: array of TLvlGraphNode;
    FEdges: array of TLvlGraphEdge;
    FCriticalEdges: array of TLvlGraphEdge;
    FNodeBuild: TLvlGraphNode;
    FNodeReview: TLvlGraphNode;
    FNodeDoc: TLvlGraphNode;
    FNodeRelease: TLvlGraphNode;
    function AddNode(const ACaption: string; AR, AG, AB: Byte): TLvlGraphNode;
    procedure AddEdge(ASource, ATarget: TLvlGraphNode; ACritical: Boolean = False);
    procedure LoadGraph;
    procedure ApplyOptions;
    procedure ApplyHighlight;
    procedure ApplyDemoState;
    procedure Log(const S: string);
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

function SelectedState: Integer;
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

function MakeFPColor(R, G, B: Byte): TFPColor;
begin
  Result.Red := R * 257;
  Result.Green := G * 257;
  Result.Blue := B * 257;
  Result.Alpha := $FFFF;
end;

procedure TForm1.Log(const S: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + S);
  MemoLog.SelStart := Length(MemoLog.Text);
  StatusBar1.Panels[1].Text := S;
end;

function TForm1.AddNode(const ACaption: string; AR, AG, AB: Byte): TLvlGraphNode;
begin
  Result := Graph1.Graph.GetNode(ACaption, True);
  Result.Color := MakeFPColor(AR, AG, AB);
  Result.ImageIndex := -1;
  SetLength(FNodes, Length(FNodes) + 1);
  FNodes[High(FNodes)] := Result;
end;

procedure TForm1.AddEdge(ASource, ATarget: TLvlGraphNode; ACritical: Boolean);
var
  e: TLvlGraphEdge;
begin
  e := Graph1.Graph.GetEdge(ASource, ATarget, True);
  if e = nil then
    Exit;
  e.Weight := 1.0;
  e.Highlighted := False;
  SetLength(FEdges, Length(FEdges) + 1);
  FEdges[High(FEdges)] := e;
  if ACritical then
  begin
    SetLength(FCriticalEdges, Length(FCriticalEdges) + 1);
    FCriticalEdges[High(FCriticalEdges)] := e;
  end;
end;

procedure TForm1.LoadGraph;
var
  nReq, nPick, nKB, nLFM, nPas, nBuild, nRun, nShot, nDoc,
    nGH, nGitee, nSite, nArchive: TLvlGraphNode;
begin
  FNodes := nil;
  FEdges := nil;
  FCriticalEdges := nil;
  FNodeBuild := nil;
  FNodeReview := nil;
  FNodeDoc := nil;
  FNodeRelease := nil;

  Graph1.BeginUpdate;
  try
    Graph1.Clear;

    nReq := AddNode('需求', 37, 99, 235);
    nPick := AddNode('选型', 37, 99, 235);
    nKB := AddNode('知识库', 13, 148, 136);
    nLFM := AddNode('LFM 设计', 124, 58, 237);
    nPas := AddNode('编码', 124, 58, 237);
    nBuild := AddNode('构建', 217, 119, 6);
    nRun := AddNode('实机运行', 217, 119, 6);
    nShot := AddNode('截图目检', 217, 119, 6);
    nDoc := AddNode('文档', 79, 70, 229);
    nGH := AddNode('GitHub', 22, 163, 74);
    nGitee := AddNode('Gitee', 22, 163, 74);
    nSite := AddNode('站点', 22, 163, 74);
    nArchive := AddNode('归档', 71, 85, 105);

    // 无环 DAG：TLvlGraphControl.CreateTopologicalLevels 用 DFS 处理环时层级会不稳定
    AddEdge(nReq, nPick, True);
    AddEdge(nReq, nKB);
    AddEdge(nKB, nPick);
    AddEdge(nPick, nLFM, True);
    AddEdge(nPick, nPas);
    AddEdge(nLFM, nPas, True);
    AddEdge(nPas, nBuild, True);
    AddEdge(nBuild, nRun, True);
    AddEdge(nBuild, nShot);
    AddEdge(nRun, nShot, True);
    AddEdge(nRun, nDoc, True);
    AddEdge(nShot, nDoc);
    AddEdge(nDoc, nGH, True);
    AddEdge(nDoc, nGitee, True);
    AddEdge(nDoc, nSite);
    AddEdge(nGH, nArchive);
    AddEdge(nGitee, nArchive, True);
    AddEdge(nSite, nArchive);
    AddEdge(nSite, nGH);
  finally
    Graph1.EndUpdate;
  end;

  FNodeBuild := nBuild;
  FNodeReview := nShot;
  FNodeDoc := nDoc;
  FNodeRelease := nGitee;
  Graph1.SelectedNode := nil;
  ApplyOptions;
end;

procedure TForm1.ApplyOptions;
var
  opts: TLvlGraphCtrlOptions;
begin
  opts := [lgoAutoLayout, lgoStraightenGraph, lgoMouseSelects];
  if ChkHover.Checked then
  begin
    Include(opts, lgoHighlightNodeUnderMouse);
    Include(opts, lgoHighlightEdgeNearMouse);
  end;
  if ChkBackEdges.Checked then
    Include(opts, lgoReduceBackEdges);
  Graph1.Options := opts;

  case ComboShape.ItemIndex of
    0: Graph1.NodeStyle.Shape := lgnsRectangle;
    1: Graph1.NodeStyle.Shape := lgnsEllipse;
    2: Graph1.NodeStyle.Shape := lgnsNone;
  else
    Graph1.NodeStyle.Shape := lgnsRectangle;
  end;

  if ChkStraight.Checked then
    Graph1.EdgeStyle.Shape := lgesStraight
  else
    Graph1.EdgeStyle.Shape := lgesCurved;

  Graph1.InvalidateAutoLayout;
  Graph1.AutoLayout;
  Graph1.Invalidate;
end;

procedure TForm1.ApplyHighlight;
var
  i: Integer;
begin
  for i := 0 to High(FEdges) do
    FEdges[i].Highlighted := False;
  if FHighlight then
    for i := 0 to High(FCriticalEdges) do
      FCriticalEdges[i].Highlighted := True;
  Graph1.Invalidate;
end;

procedure TForm1.ApplyDemoState;
var
  i, c: Integer;
begin
  case FState of
    2:
      begin
        Graph1.SelectedNode := FNodeBuild;
        Log('状态 2：程序化选中节点「构建」，状态栏显示入/出边统计');
      end;
    3:
      begin
        ComboShape.ItemIndex := 1;
        ChkStraight.Checked := True;
        ApplyOptions;
        Graph1.SelectedNode := FNodeReview;
        Log('状态 3：节点改为椭圆、边改为直线，选中「截图目检」');
      end;
    4:
      begin
        Graph1.SelectedNode := FNodeDoc;
        c := 0;
        for i := 0 to High(FEdges) do
          if (FEdges[i].Source = FNodeDoc) or (FEdges[i].Target = FNodeDoc) then
          begin
            FEdges[i].Highlighted := True;
            Inc(c);
          end;
        Graph1.Invalidate;
        Log(Format('状态 4：悬停「文档」，高亮相邻 %d 条入/出边', [c]));
      end;
    5:
      begin
        FHighlight := True;
        BtnHighlight.Caption := '取消关键路径高亮';
        ApplyHighlight;
        Graph1.SelectedNode := FNodeRelease;
        Log('状态 5：关键路径 10 条边高亮，发布阶段节点同步选中');
      end;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FState := SelectedState;
  FReady := False;
  FLoaded := False;
  FHighlight := False;
  StatusBar1.Panels[0].Text := 'TLvlGraphControl 初始化中…';
  StatusBar1.Panels[2].Text := '实验 27 · Lazarus 4.8';
end;

procedure TForm1.Timer1Timer(Sender: TObject);
begin
  Timer1.Enabled := False;
  if FLoaded then
  begin
    ApplyOptions;
    Log('AutoLayout 完成：按真实画布尺寸分层缩放');
    ApplyDemoState;
  end;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  if not FLoaded then
  begin
    FLoaded := True;
    Graph1.HandleNeeded;

    Graph1.NodeStyle.CaptionPosition := lgncBottom;
    Graph1.NodeStyle.CaptionScale := 1.0;
    Graph1.NodeStyle.Coloring := lgncNone;
    Graph1.NodeStyle.Width := 18;
    Graph1.NodeStyle.GapLeft := 8;
    Graph1.NodeStyle.GapRight := 8;
    Graph1.NodeStyle.GapTop := 10;
    Graph1.NodeStyle.GapBottom := 10;
    Graph1.EdgeStyle.Shape := lgesCurved;
    Graph1.EdgeStyle.Color := RGBToColor(148, 163, 184);
    Graph1.EdgeStyle.BackColor := RGBToColor(220, 38, 38);
    Graph1.EdgeStyle.HighlightColor := RGBToColor(37, 99, 235);
    Graph1.EdgeStyle.BackHighlightColor := RGBToColor(147, 51, 234);
    Graph1.EdgeStyle.MouseDistMax := 8;
    Graph1.EdgeStyle.SplitMode := lgesMergeHighest;
    Graph1.Color := clWhite;

    LabelTitle.Font.Color := clWhite;
    LabelSub.Font.Color := RGBToColor(203, 213, 225);
    PanelLeft.Color := RGBToColor(248, 250, 252);

    ComboShape.ItemIndex := 0;
    ChkStraight.Checked := False;
    ChkHover.Checked := True;
    ChkBackEdges.Checked := True;

    LoadGraph;
    FReady := True;
    StatusBar1.Panels[0].Text := '就绪：13 节点 / 19 边 / DAG 分层';
    Log('已加载「发布流水线」依赖图，等待窗口尺寸稳定后布局');
    Log('节点 13 个，边 19 条（无环 DAG，自动分层更稳定）');
    Timer1.Enabled := True;
  end;
end;

procedure TForm1.BtnLoadClick(Sender: TObject);
begin
  FHighlight := False;
  BtnHighlight.Caption := '高亮关键路径';
  LoadGraph;
  Log('重新加载示例图并执行自动布局');
end;

procedure TForm1.BtnLayoutClick(Sender: TObject);
begin
  Graph1.AutoLayout;
  Graph1.Invalidate;
  Log('AutoLayout 重新计算分层与节点位置');
end;

procedure TForm1.BtnHighlightClick(Sender: TObject);
begin
  FHighlight := not FHighlight;
  if FHighlight then
    BtnHighlight.Caption := '取消关键路径高亮'
  else
    BtnHighlight.Caption := '高亮关键路径';
  ApplyHighlight;
  if FHighlight then
    Log('关键路径已高亮：10 条关键边以蓝色显示')
  else
    Log('已取消关键路径高亮');
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  FReady := False;
  ComboShape.ItemIndex := 0;
  ChkStraight.Checked := False;
  ChkHover.Checked := True;
  ChkBackEdges.Checked := True;
  FHighlight := False;
  BtnHighlight.Caption := '高亮关键路径';
  ApplyHighlight;
  FReady := True;
  ApplyOptions;
  Log('已恢复默认选项：矩形节点、曲线边、悬停高亮、减少回边');
end;

procedure TForm1.ComboShapeChange(Sender: TObject);
begin
  if FReady then
  begin
    ApplyOptions;
    Log('切换 NodeStyle.Shape：' + ComboShape.Text);
  end;
end;

procedure TForm1.OptionChange(Sender: TObject);
begin
  if FReady then
  begin
    ApplyOptions;
    Log(Format('选项更新：直线边=%s，悬停高亮=%s，减少回边=%s',
      [BoolToStr(ChkStraight.Checked, True),
       BoolToStr(ChkHover.Checked, True),
       BoolToStr(ChkBackEdges.Checked, True)]));
  end;
end;

procedure TForm1.Graph1SelectionChanged(Sender: TObject);
var
  n: TLvlGraphNode;
begin
  n := Graph1.SelectedNode;
  if n <> nil then
  begin
    LabelSelected.Caption := '当前节点：' + n.Caption;
    StatusBar1.Panels[1].Text := Format('选中节点：%s（入边 %d / 出边 %d）',
      [n.Caption, n.InEdgeCount, n.OutEdgeCount]);
    Log('选中节点：' + n.Caption);
  end
  else
  begin
    LabelSelected.Caption := '当前节点：未选中';
    StatusBar1.Panels[1].Text := '未选中节点';
  end;
end;

end.