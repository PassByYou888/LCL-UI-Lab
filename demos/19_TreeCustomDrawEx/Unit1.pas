unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ComCtrls, Types;

type
  TTaskStatus = (tsPending, tsRunning, tsDone);

  TNodeInfo = class
  public
    Title: string;
    Percent: Integer;
    Status: TTaskStatus;
    IsRoot: Boolean;
  end;

  TForm1 = class(TForm)
    PanelTop: TPanel;
    LabelTitle: TLabel;
    BtnAdvance: TButton;
    BtnComplete: TButton;
    BtnReset: TButton;
    PanelBottom: TPanel;
    LabelLog: TLabel;
    MemoLog: TMemo;
    StatusBar1: TStatusBar;
    TreeView1: TTreeView;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure TreeAdvancedCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode;
      State: TCustomDrawState; Stage: TCustomDrawStage; var PaintImages,
      DefaultDraw: Boolean);
    procedure TreeCustomDrawArrow(Sender: TCustomTreeView; const ARect: TRect;
      ACollapsed: Boolean);
    procedure BtnAdvanceClick(Sender: TObject);
    procedure BtnCompleteClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
  private
    FReady: Boolean;
    FState: Integer;
    FInfos: TList;
    function SelectedState: Integer;
    function FindNodeByText(const AText: string): TTreeNode;
    function AddNode(AParent: TTreeNode; const ATitle: string;
      APercent: Integer; AStatus: TTaskStatus; AIsRoot: Boolean): TTreeNode;
    procedure BuildTree;
    procedure SetNodeInfo(const ATitle: string; APercent: Integer;
      AStatus: TTaskStatus);
    procedure ApplyState(AState: Integer);
    procedure LogStep(const AMsg: string);
    procedure UpdateSummary(const AAction: string);
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

function MakeColor(ARed, AGreen, ABlue: Byte): TColor;
begin
  Result := TColor(ARed or (AGreen shl 8) or (ABlue shl 16));
end;

function TForm1.FindNodeByText(const AText: string): TTreeNode;
var
  Node: TTreeNode;
begin
  Result := nil;
  Node := TreeView1.Items.GetFirstNode;
  while Node <> nil do
  begin
    if Node.Text = AText then
    begin
      Result := Node;
      Exit;
    end;
    Node := Node.GetNext;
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

procedure TForm1.LogStep(const AMsg: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + AMsg);
  MemoLog.SelStart := Length(MemoLog.Text);
  MemoLog.SelLength := 0;
end;

function TForm1.AddNode(AParent: TTreeNode; const ATitle: string;
  APercent: Integer; AStatus: TTaskStatus; AIsRoot: Boolean): TTreeNode;
var
  Info: TNodeInfo;
begin
  Info := TNodeInfo.Create;
  Info.Title := ATitle;
  Info.Percent := APercent;
  Info.Status := AStatus;
  Info.IsRoot := AIsRoot;
  FInfos.Add(Info);
  Result := TreeView1.Items.AddChildObject(AParent, ATitle, Info);
  if AIsRoot then
    Result.Expanded := True;
end;

procedure TForm1.BuildTree;
var
  Root, Sec: TTreeNode;
begin
  TreeView1.Items.BeginUpdate;
  try
    Root := AddNode(nil, 'Z 工具体系 · 交付总览', 49, tsRunning, True);

    Sec := AddNode(Root, '1. 需求与规划', 100, tsDone, False);
    AddNode(Sec, '业务调研', 100, tsDone, False);
    AddNode(Sec, '需求评审', 100, tsDone, False);

    Sec := AddNode(Root, '2. 架构设计', 70, tsRunning, False);
    AddNode(Sec, '数据模型', 100, tsDone, False);
    AddNode(Sec, 'UI 控件选型', 40, tsRunning, False);

    Sec := AddNode(Root, '3. 开发实施', 28, tsRunning, False);
    AddNode(Sec, '核心模块编码', 55, tsRunning, False);
    AddNode(Sec, '单元测试', 0, tsPending, False);

    Sec := AddNode(Root, '4. 发布上线', 0, tsPending, False);
    AddNode(Sec, '打包与安装器', 0, tsPending, False);
    AddNode(Sec, '社区公告', 0, tsPending, False);

    TreeView1.FullExpand;
  finally
    TreeView1.Items.EndUpdate;
  end;
end;

procedure TForm1.SetNodeInfo(const ATitle: string; APercent: Integer;
  AStatus: TTaskStatus);
var
  i: Integer;
  Info: TNodeInfo;
begin
  for i := 0 to FInfos.Count - 1 do
  begin
    Info := TNodeInfo(FInfos[i]);
    if Info.Title = ATitle then
    begin
      Info.Percent := APercent;
      Info.Status := AStatus;
      Exit;
    end;
  end;
end;

procedure TForm1.ApplyState(AState: Integer);
var
  Actual: Integer;
begin
  Actual := AState;
  if not (Actual in [1, 2, 3]) then
    Actual := 1;
  FState := Actual;

  case Actual of
    2:
      begin
        SetNodeInfo('Z 工具体系 · 交付总览', 73, tsRunning);
        SetNodeInfo('1. 需求与规划', 100, tsDone);
        SetNodeInfo('业务调研', 100, tsDone);
        SetNodeInfo('需求评审', 100, tsDone);
        SetNodeInfo('2. 架构设计', 100, tsDone);
        SetNodeInfo('数据模型', 100, tsDone);
        SetNodeInfo('UI 控件选型', 100, tsDone);
        SetNodeInfo('3. 开发实施', 72, tsRunning);
        SetNodeInfo('核心模块编码', 100, tsDone);
        SetNodeInfo('单元测试', 45, tsRunning);
        SetNodeInfo('4. 发布上线', 20, tsRunning);
        SetNodeInfo('打包与安装器', 20, tsRunning);
        SetNodeInfo('社区公告', 0, tsPending);
        TreeView1.Selected := FindNodeByText('UI 控件选型');
        LogStep('ApplyState(2)：推进一轮后重绘 TreeView1，徽章 / 进度条随数据变化');
      end;
    3:
      begin
        SetNodeInfo('Z 工具体系 · 交付总览', 100, tsDone);
        SetNodeInfo('1. 需求与规划', 100, tsDone);
        SetNodeInfo('业务调研', 100, tsDone);
        SetNodeInfo('需求评审', 100, tsDone);
        SetNodeInfo('2. 架构设计', 100, tsDone);
        SetNodeInfo('数据模型', 100, tsDone);
        SetNodeInfo('UI 控件选型', 100, tsDone);
        SetNodeInfo('3. 开发实施', 100, tsDone);
        SetNodeInfo('核心模块编码', 100, tsDone);
        SetNodeInfo('单元测试', 100, tsDone);
        SetNodeInfo('4. 发布上线', 100, tsDone);
        SetNodeInfo('打包与安装器', 100, tsDone);
        SetNodeInfo('社区公告', 100, tsDone);
        TreeView1.Selected := FindNodeByText('Z 工具体系 · 交付总览');
        LogStep('ApplyState(3)：全部节点置为 tsDone / 100%');
      end;
    else
      begin
        SetNodeInfo('Z 工具体系 · 交付总览', 49, tsRunning);
        SetNodeInfo('1. 需求与规划', 100, tsDone);
        SetNodeInfo('业务调研', 100, tsDone);
        SetNodeInfo('需求评审', 100, tsDone);
        SetNodeInfo('2. 架构设计', 70, tsRunning);
        SetNodeInfo('数据模型', 100, tsDone);
        SetNodeInfo('UI 控件选型', 40, tsRunning);
        SetNodeInfo('3. 开发实施', 28, tsRunning);
        SetNodeInfo('核心模块编码', 55, tsRunning);
        SetNodeInfo('单元测试', 0, tsPending);
        SetNodeInfo('4. 发布上线', 0, tsPending);
        SetNodeInfo('打包与安装器', 0, tsPending);
        SetNodeInfo('社区公告', 0, tsPending);
        TreeView1.Selected := FindNodeByText('Z 工具体系 · 交付总览');
        LogStep('ApplyState(1)：初始交付计划树（根 + 4 个阶段 + 8 个任务）');
        LogStep('OnAdvancedCustomDrawItem(cdPostPaint) 在默认节点绘制后叠加进度条与状态徽章');
        LogStep('OnCustomDrawArrow 替换默认展开箭头为橙色三角');
        LogStep('Node.DisplayRect(False) 返回节点整行区域，用于垂直居中定位');
      end;
  end;

  TreeView1.Invalidate;
  TreeView1.Update;
  UpdateSummary(Format('状态 %d', [Actual]));
end;

procedure TForm1.UpdateSummary(const AAction: string);
var
  RootInfo: TNodeInfo;
  RootNode: TTreeNode;
begin
  RootNode := TreeView1.Items.GetFirstNode;
  if (RootNode <> nil) and (RootNode.Data <> nil) then
    RootInfo := TNodeInfo(RootNode.Data)
  else
    RootInfo := nil;
  StatusBar1.Panels[0].Text := Format('%s：TreeView 高级自绘（进度条 + 徽章 + 箭头）',
    [AAction]);
  if RootInfo <> nil then
    StatusBar1.Panels[1].Text := Format('根进度 %d%% · 节点 %d 个',
      [RootInfo.Percent, FInfos.Count]);
end;

procedure TForm1.TreeCustomDrawArrow(Sender: TCustomTreeView;
  const ARect: TRect; ACollapsed: Boolean);
var
  Cx, Cy: Integer;
  Pts: array[0..2] of TPoint;
  Cv: TCanvas;
begin
  Cv := Sender.Canvas;
  Cx := (ARect.Left + ARect.Right) div 2;
  Cy := (ARect.Top + ARect.Bottom) div 2;
  if ACollapsed then
  begin
    Pts[0] := Point(Cx - 4, Cy - 5);
    Pts[1] := Point(Cx + 5, Cy);
    Pts[2] := Point(Cx - 4, Cy + 5);
  end
  else
  begin
    Pts[0] := Point(Cx - 5, Cy - 3);
    Pts[1] := Point(Cx + 5, Cy - 3);
    Pts[2] := Point(Cx, Cy + 5);
  end;
  Cv.Pen.Style := psSolid;
  Cv.Pen.Color := MakeColor(230, 126, 34);
  Cv.Brush.Style := bsSolid;
  Cv.Brush.Color := MakeColor(230, 126, 34);
  Cv.Polygon(Pts);
  Cv.Brush.Style := bsSolid;
  Cv.Brush.Color := clWhite;
  Cv.Pen.Color := clBlack;
end;

procedure TForm1.TreeAdvancedCustomDrawItem(Sender: TCustomTreeView;
  Node: TTreeNode; State: TCustomDrawState; Stage: TCustomDrawStage;
  var PaintImages, DefaultDraw: Boolean);
var
  Info: TNodeInfo;
  R, BarR, BadgeR, FillR: TRect;
  Cy, BarW, BarH, BadgeW, Gap, Margin: Integer;
  BarRight, BarLeft, BadgeRight, BadgeLeft, BarTop, BarBottom: Integer;
  FillRight: Integer;
  BgColor, FgColor, BarColor: TColor;
  Txt: string;
  Style: TTextStyle;
  Cv: TCanvas;
begin
  if Stage <> cdPostPaint then
    Exit;
  if Node.Data = nil then
    Exit;
  Info := TNodeInfo(Node.Data);
  Cv := Sender.Canvas;

  case Info.Status of
    tsDone:
      begin
        BgColor := MakeColor(221, 245, 227);
        FgColor := MakeColor(28, 110, 52);
        BarColor := MakeColor(46, 160, 67);
      end;
    tsRunning:
      begin
        BgColor := MakeColor(213, 232, 255);
        FgColor := MakeColor(13, 71, 161);
        BarColor := MakeColor(25, 118, 210);
      end;
  else
    begin
      BgColor := MakeColor(233, 236, 239);
      FgColor := MakeColor(99, 110, 114);
      BarColor := MakeColor(144, 152, 160);
    end;
  end;

  if Info.IsRoot then
  begin
    if Info.Status = tsDone then
      Txt := '全部完成 100%'
    else
      Txt := Format('总进度 %d%%', [Info.Percent]);
  end
  else
  begin
    case Info.Status of
      tsDone: Txt := '已完成';
      tsRunning: Txt := Format('进行中 %d%%', [Info.Percent]);
    else
      Txt := '待开始';
    end;
  end;

  R := Node.DisplayRect(False);
  if R.Bottom <= R.Top then
    R := Rect(0, 0, Sender.ClientWidth, 30);
  Cy := (R.Top + R.Bottom) div 2;
  BarW := 184;
  BarH := 12;
  BadgeW := 124;
  Gap := 12;
  Margin := 24;
  BarRight := Sender.ClientWidth - Margin;
  BarLeft := BarRight - BarW;
  BadgeRight := BarLeft - Gap;
  BadgeLeft := BadgeRight - BadgeW;
  BarTop := Cy - BarH div 2;
  BarBottom := BarTop + BarH;

  Cv.Pen.Style := psClear;
  Cv.Brush.Style := bsSolid;

  // 进度条轨道
  BarR := Rect(BarLeft, BarTop, BarRight, BarBottom);
  Cv.Brush.Color := MakeColor(222, 226, 232);
  Cv.RoundRect(BarR, 6, 6);

  // 进度条填充
  if Info.Percent > 0 then
  begin
    FillRight := BarLeft + Round(BarW * Info.Percent / 100);
    if FillRight > BarRight then
      FillRight := BarRight;
    if FillRight < BarLeft + 2 then
      FillRight := BarLeft + 2;
    FillR := Rect(BarLeft, BarTop, FillRight, BarBottom);
    Cv.Brush.Color := BarColor;
    Cv.RoundRect(FillR, 6, 6);
  end;

  // 状态徽章
  BadgeR := Rect(BadgeLeft, Cy - 14, BadgeRight, Cy + 14);
  Cv.Brush.Color := BgColor;
  Cv.RoundRect(BadgeR, 9, 9);

  // 徽章文字
  Cv.Font.Assign(TreeView1.Font);
  Cv.Font.Height := -15;
  Cv.Font.Style := [];
  Cv.Font.Color := FgColor;
  Style := Cv.TextStyle;
  Style.Alignment := taCenter;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.Clipping := True;
  Cv.Brush.Style := bsClear;
  Cv.TextRect(BadgeR, BadgeR.Left, BadgeR.Top, Txt, Style);

  // 恢复画布状态，避免污染后续默认绘制
  Cv.Brush.Style := bsSolid;
  Cv.Brush.Color := clWhite;
  Cv.Pen.Style := psSolid;
  Cv.Pen.Color := clBlack;
  Cv.Font.Assign(TreeView1.Font);
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FReady := False;
  FInfos := TList.Create;
  FState := 1;
  BuildTree;
  FReady := True;
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  while FInfos.Count > 0 do
  begin
    TNodeInfo(FInfos[0]).Free;
    FInfos.Delete(0);
  end;
  FreeAndNil(FInfos);
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  if not FReady then
    Exit;
  FState := SelectedState;
  ApplyState(FState);
end;

procedure TForm1.BtnAdvanceClick(Sender: TObject);
begin
  LogStep('按钮：推进一轮');
  ApplyState(2);
end;

procedure TForm1.BtnCompleteClick(Sender: TObject);
begin
  LogStep('按钮：全部完成');
  ApplyState(3);
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  LogStep('按钮：重置');
  ApplyState(1);
end;

end.
