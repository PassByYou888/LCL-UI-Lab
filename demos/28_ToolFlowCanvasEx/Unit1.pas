unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, ValEdit, Math, Types, LCLType;

const
  NODE_W = 168.0;
  NODE_H = 86.0;
  GRID_STEP = 12.0;

type
  TNodeKind = (nkTrigger, nkInput, nkAI, nkProcess, nkOutput);
  TNodeStatus = (nsIdle, nsRunning, nsSuccess, nsError, nsSkipped);

  TFlowNode = class
  public
    Id: Integer;
    Title: string;
    ToolType: string;
    Kind: TNodeKind;
    X, Y: Double;
    Status: TNodeStatus;
    Progress: Integer;
    Selected: Boolean;
    TimeoutSec: Integer;
    RetryCount: Integer;
    ParamSummary: string;
    DurationText: string;
    RunItem: TListItem;
    constructor Create;
  end;

  TFlowEdge = class
  public
    Source, Target: TFlowNode;
    Selected: Boolean;
  end;

  TToolDef = record
    Name: string;
    Subtitle: string;
    Desc: string;
    Param: string;
    Kind: TNodeKind;
  end;

  TSnapNode = record
    Id: Integer;
    Title: string;
    ToolType: string;
    Kind: TNodeKind;
    X, Y: Double;
    Status: TNodeStatus;
    Progress: Integer;
    TimeoutSec: Integer;
    RetryCount: Integer;
    ParamSummary: string;
    DurationText: string;
  end;

  TSnapEdge = record
    SrcId, TgtId: Integer;
  end;

  TSnapshot = record
    Nodes: array of TSnapNode;
    Edges: array of TSnapEdge;
  end;

  TMouseMode = (mmNone, mmPan, mmNodeDrag, mmRubber, mmConnect, mmMinimap);

  TPointD = record
    X, Y: Double;
  end;

  TForm1 = class(TForm)
    PanelHeader: TPanel;
    LabelTitle: TLabel;
    LabelSub: TLabel;
    PanelToolbar: TPanel;
    BtnRun: TButton;
    BtnPause: TButton;
    BtnStop: TButton;
    BtnUndo: TButton;
    BtnRedo: TButton;
    BtnDelete: TButton;
    BtnFit: TButton;
    BtnZoomOut: TButton;
    LabelZoom: TLabel;
    BtnZoomIn: TButton;
    LabelToolbarHint: TLabel;
    StatusBar1: TStatusBar;
    PanelMain: TPanel;
    PanelLeft: TPanel;
    LabelPaletteTitle: TLabel;
    LabelPaletteCount: TLabel;
    EditSearch: TEdit;
    ListBoxPalette: TListBox;
    LabelPaletteTip: TLabel;
    Splitter1: TSplitter;
    PanelRight: TPanel;
    LabelInspectorTitle: TLabel;
    LabelInspectorSub: TLabel;
    ValueListEditor1: TValueListEditor;
    LabelRunTitle: TLabel;
    LabelRunSummary: TLabel;
    ProgressBar1: TProgressBar;
    ListViewRun: TListView;
    MemoLog: TMemo;
    PanelCanvasHost: TPanel;
    CanvasBox: TPaintBox;
    Timer1: TTimer;
    TimerRun: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormShow(Sender: TObject);
    procedure BtnRunClick(Sender: TObject);
    procedure BtnPauseClick(Sender: TObject);
    procedure BtnStopClick(Sender: TObject);
    procedure BtnUndoClick(Sender: TObject);
    procedure BtnRedoClick(Sender: TObject);
    procedure BtnDeleteClick(Sender: TObject);
    procedure BtnFitClick(Sender: TObject);
    procedure BtnZoomOutClick(Sender: TObject);
    procedure BtnZoomInClick(Sender: TObject);
    procedure EditSearchChange(Sender: TObject);
    procedure ListBoxPaletteDblClick(Sender: TObject);
    procedure ListBoxPaletteDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure ListBoxPaletteEndDrag(Sender, Target: TObject; X, Y: Integer);
    procedure ListBoxPaletteMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ValueListEditor1GetPickList(Sender: TObject; const KeyName: string;
      Values: TStrings);
    procedure ValueListEditor1Validate(Sender: TObject; ACol, ARow: Longint;
      const KeyName, KeyValue: string);
    procedure PanelCanvasHostDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure PanelCanvasHostDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure CanvasBoxMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure CanvasBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure CanvasBoxMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure CanvasBoxMouseWheelDown(Sender: TObject; Shift: TShiftState;
      MousePos: TPoint; var Handled: Boolean);
    procedure CanvasBoxMouseWheelUp(Sender: TObject; Shift: TShiftState;
      MousePos: TPoint; var Handled: Boolean);
    procedure CanvasBoxPaint(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure TimerRunTimer(Sender: TObject);
  private
    FNodes: TList;
    FEdges: TList;
    FTools: array of TToolDef;
    FNextId: Integer;
    FZoom: Double;
    FViewX, FViewY: Double;
    FSelectedNode: TFlowNode;
    FSelectedEdge: TFlowEdge;
    FMouseMode: TMouseMode;
    FDragStart: TPoint;
    FLastMouse: TPoint;
    FDragStartWorldX, FDragStartWorldY: Double;
    FDragMoved: Boolean;
    FDragNodes: array of TFlowNode;
    FDragOrigX, FDragOrigY: array of Double;
    FRubberStartWorldX, FRubberStartWorldY: Double;
    FRubberCurWorldX, FRubberCurWorldY: Double;
    FConnectSource, FConnectTarget: TFlowNode;
    FConnectMouseWorldX, FConnectMouseWorldY: Double;
    FDropPreview: Boolean;
    FDropWorldX, FDropWorldY: Double;
    FDragToolIndex: Integer;
    FPhase: Double;
    FRunActive, FRunPaused: Boolean;
    FRunIndex: Integer;
    FRunOrder: array of TFlowNode;
    FRunLabel: string;
    FRunElapsed: Double;
    FState: Integer;
    FLoaded: Boolean;
    FInspectorUpdating: Boolean;
    FBuffer: TBitmap;
    FSnapshots: array of TSnapshot;
    FSnapIndex: Integer;
    FMinimapRect: TRect;
    FMinimapOffX, FMinimapOffY, FMinimapScale: Double;
    FSilentBuild: Boolean;

    procedure InitTools;
    procedure RebuildPalette;
    function ToolIndexByName(const AName: string): Integer;
    procedure LogMsg(const S: string);
    procedure UpdateZoomLabel;
    procedure UpdateStatusBar;
    procedure UpdateUndoButtons;
    procedure UpdateAll;
    function SelectedCount: Integer;
    function SingleSelected: TFlowNode;
    procedure ClearSelection;
    procedure SelectSingleNode(N: TFlowNode);
    procedure ToggleSelectNode(N: TFlowNode);
    function SelectedNames: string;
    function NeighborNames(N: TFlowNode; Outgoing: Boolean): string;
    procedure UpdateInspector;
    procedure SetInspectorReadOnly(const Key: string; RO: Boolean);
    procedure SetInspectorValue(const Key, AValue: string);
    function CreateNodeFromTool(const T: TToolDef; X, Y: Double;
      DoHistory: Boolean): TFlowNode;
    function AddNodeByToolName(const AName: string; X, Y: Double): TFlowNode;
    function FindNodeByTitle(const S: string): TFlowNode;
    function NodeAtWorld(WX, WY: Double): TFlowNode;
    function FindOutPortAtScreen(SX, SY: Integer): TFlowNode;
    function EdgeAtScreen(SX, SY: Integer): TFlowEdge;
    function FindEdge(Src, Tgt: TFlowNode): TFlowEdge;
    function PathExists(FromNode, ToNode: TFlowNode): Boolean;
    function AddEdgeInternal(Src, Tgt: TFlowNode; DoHistory: Boolean): TFlowEdge;
    procedure BuildRunOrder;
    function NodeIndexOf(N: TFlowNode): Integer;
    procedure ClearGraph;
    procedure CreateDemoGraph;
    procedure PushHistory;
    function CaptureSnapshot: TSnapshot;
    procedure RestoreSnapshot(const Snap: TSnapshot);
    procedure DeleteSelection;
    procedure FitView;
    procedure CenterOnNode(N: TFlowNode; ANewZoom: Double);
    procedure ZoomAt(Factor: Double; PX, PY: Integer);
    function ScreenToWorldX(SX: Integer): Double;
    function ScreenToWorldY(SY: Integer): Double;
    function WorldToScreenX(WX: Double): Integer;
    function WorldToScreenY(WY: Double): Integer;
    function ContentBounds(out MinX, MinY, MaxX, MaxY: Double): Boolean;
    procedure GetMinimapTransform(out MR: TRect; out OffX, OffY, Scale: Double);
    function IsInMinimap(SX, SY: Integer): Boolean;
    procedure MinimapJump(SX, SY: Integer);
    procedure PrepareNodeDrag;
    procedure CancelModes;
    procedure ResetAllStatuses;
    procedure ClearRunRows;
    procedure EnsureRunItem(N: TFlowNode);
    procedure UpdateRunItem(N: TFlowNode);
    procedure UpdateRunProgressView;
    procedure StartRun;
    procedure FinishRun;
    procedure StopRun(LogIt: Boolean);
    procedure ApplyDemoState;
    procedure SetupRunningDemo;
    procedure SetupCompletedDemo;
    procedure DrawCanvas(ACanvas: TCanvas; W, H: Integer);
    procedure DrawEdges(C: TCanvas);
    procedure DrawNodes(C: TCanvas);
    procedure DrawMinimap(C: TCanvas; W, H: Integer);
    procedure DrawNodeCard(C: TCanvas; N: TFlowNode);
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

function KindColor(K: TNodeKind): TColor;
begin
  case K of
    nkTrigger: Result := RGBToColor(245, 158, 11);
    nkInput:   Result := RGBToColor(14, 165, 233);
    nkAI:      Result := RGBToColor(124, 58, 237);
    nkProcess: Result := RGBToColor(15, 118, 110);
    nkOutput:  Result := RGBToColor(22, 163, 74);
  else
    Result := RGBToColor(100, 116, 139);
  end;
end;

function KindGlyph(K: TNodeKind): string;
begin
  case K of
    nkTrigger: Result := 'T';
    nkInput:   Result := 'I';
    nkAI:      Result := 'A';
    nkProcess: Result := 'L';
    nkOutput:  Result := 'O';
  else
    Result := '?';
  end;
end;

function StatusColor(S: TNodeStatus): TColor;
begin
  case S of
    nsIdle:    Result := RGBToColor(148, 163, 184);
    nsRunning: Result := RGBToColor(245, 158, 11);
    nsSuccess: Result := RGBToColor(22, 163, 74);
    nsError:   Result := RGBToColor(220, 38, 38);
    nsSkipped: Result := RGBToColor(100, 116, 139);
  else
    Result := RGBToColor(148, 163, 184);
  end;
end;

function StatusTextColor(S: TNodeStatus): TColor;
begin
  case S of
    nsRunning: Result := RGBToColor(180, 83, 9);
    nsSuccess: Result := RGBToColor(21, 128, 61);
    nsError:   Result := RGBToColor(185, 28, 28);
  else
    Result := RGBToColor(100, 116, 139);
  end;
end;

function StatusTextOf(S: TNodeStatus; P: Integer): string;
begin
  case S of
    nsIdle:    Result := '待运行';
    nsRunning: Result := Format('运行中 %d%%', [P]);
    nsSuccess: Result := '完成';
    nsError:   Result := '失败';
    nsSkipped: Result := '已跳过';
  else
    Result := '待运行';
  end;
end;

function FitText(C: TCanvas; const S: string; MaxW: Integer): string;
begin
  Result := S;
  if MaxW <= 0 then
  begin
    Result := '';
    Exit;
  end;
  if C.TextWidth(Result) <= MaxW then
    Exit;
  while (Length(Result) > 1) and (C.TextWidth(Result + '…') > MaxW) do
    Delete(Result, Length(Result), 1);
  Result := Result + '…';
end;

function BezierPoint(const P0, P1, P2, P3: TPointD; T: Double): TPointD;
var
  U: Double;
begin
  U := 1.0 - T;
  Result.X := U*U*U*P0.X + 3*U*U*T*P1.X + 3*U*T*T*P2.X + T*T*T*P3.X;
  Result.Y := U*U*U*P0.Y + 3*U*U*T*P1.Y + 3*U*T*T*P2.Y + T*T*T*P3.Y;
end;

function DistToSegment(PX, PY, AX, AY, BX, BY: Double): Double;
var
  DX, DY, L2, T, QX, QY: Double;
begin
  DX := BX - AX;
  DY := BY - AY;
  L2 := DX*DX + DY*DY;
  if L2 <= 0.0001 then
  begin
    QX := AX; QY := AY;
  end
  else
  begin
    T := ((PX - AX)*DX + (PY - AY)*DY) / L2;
    if T < 0 then T := 0 else if T > 1 then T := 1;
    QX := AX + T*DX;
    QY := AY + T*DY;
  end;
  Result := Sqrt(Sqr(PX - QX) + Sqr(PY - QY));
end;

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

{ TFlowNode }

constructor TFlowNode.Create;
begin
  inherited Create;
  Id := 0;
  Title := '';
  ToolType := '';
  Kind := nkProcess;
  X := 0;
  Y := 0;
  Status := nsIdle;
  Progress := 0;
  Selected := False;
  TimeoutSec := 30;
  RetryCount := 2;
  ParamSummary := '';
  DurationText := '';
  RunItem := nil;
end;

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  FState := SelectedState;
  FNodes := TList.Create;
  FEdges := TList.Create;
  FBuffer := TBitmap.Create;
  FNextId := 1;
  FZoom := 0.91;
  FViewX := 24;
  FViewY := 110;
  FDragToolIndex := -1;
  FSnapIndex := -1;
  FPhase := 0;
  FRunActive := False;
  FRunPaused := False;
  FRunIndex := 0;
  FRunElapsed := 0;
  FRunLabel := '空闲';
  FLoaded := False;
  FInspectorUpdating := False;
  FDropPreview := False;
  FMouseMode := mmNone;
  FMinimapScale := 1;
  FMinimapOffX := 0;
  FMinimapOffY := 0;
  FSilentBuild := False;
  BtnUndo.Enabled := False;
  BtnRedo.Enabled := False;
  BtnPause.Enabled := False;
  BtnStop.Enabled := False;
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  Timer1.Enabled := False;
  TimerRun.Enabled := False;
  if FEdges <> nil then
  begin
    while FEdges.Count > 0 do
    begin
      TFlowEdge(FEdges[FEdges.Count - 1]).Free;
      FEdges.Delete(FEdges.Count - 1);
    end;
  end;
  if FNodes <> nil then
  begin
    while FNodes.Count > 0 do
    begin
      TFlowNode(FNodes[FNodes.Count - 1]).Free;
      FNodes.Delete(FNodes.Count - 1);
    end;
  end;
  FNodes.Free;
  FEdges.Free;
  FBuffer.Free;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  if FLoaded then
    Exit;
  FLoaded := True;

  LabelTitle.Font.Color := clWhite;
  LabelSub.Font.Color := RGBToColor(203, 213, 225);
  PanelLeft.Color := RGBToColor(241, 245, 249);
  PanelRight.Color := RGBToColor(248, 250, 252);
  PanelCanvasHost.Color := RGBToColor(248, 250, 252);
  PanelToolbar.Color := clWhite;

  ValueListEditor1.TitleCaptions.Clear;
  ValueListEditor1.TitleCaptions.Add('属性');
  ValueListEditor1.TitleCaptions.Add('值');

  InitTools;
  RebuildPalette;
  CreateDemoGraph;

  FSnapshots := nil;
  FSnapIndex := -1;
  PushHistory;
  UpdateAll;
  LabelRunSummary.Caption := '○ 空闲 · 0 / 7 步';
  Timer1.Enabled := True;
end;

procedure TForm1.InitTools;
begin
  SetLength(FTools, 13);
  FTools[0].Name := '手动触发'; FTools[0].Subtitle := '触发器 · 手动';
  FTools[0].Desc := '手动启动工作流'; FTools[0].Param := '触发方式=手动'; FTools[0].Kind := nkTrigger;
  FTools[1].Name := 'Webhook 触发'; FTools[1].Subtitle := '触发器 · Webhook';
  FTools[1].Desc := 'HTTP 回调触发'; FTools[1].Param := '路径=/hooks/run'; FTools[1].Kind := nkTrigger;
  FTools[2].Name := '读取素材'; FTools[2].Subtitle := '输入 · 文件';
  FTools[2].Desc := '读取素材文件'; FTools[2].Param := '目录=./assets; UTF-8'; FTools[2].Kind := nkInput;
  FTools[3].Name := 'HTTP 请求'; FTools[3].Subtitle := '输入 · REST API';
  FTools[3].Desc := '调用外部接口'; FTools[3].Param := 'GET /api/articles; 15s'; FTools[3].Kind := nkInput;
  FTools[4].Name := 'LLM 摘要'; FTools[4].Subtitle := 'AI · 大模型';
  FTools[4].Desc := '生成结构化摘要'; FTools[4].Param := 'deepseek-v4.1-flash'; FTools[4].Kind := nkAI;
  FTools[5].Name := '文本嵌入'; FTools[5].Subtitle := 'AI · 向量';
  FTools[5].Desc := '生成语义向量'; FTools[5].Param := '维度=1024; 批大小=16'; FTools[5].Kind := nkAI;
  FTools[6].Name := '生成配图'; FTools[6].Subtitle := 'AI · 图像提示';
  FTools[6].Desc := '生成配图资产'; FTools[6].Param := '1200x800; 数量=3'; FTools[6].Kind := nkAI;
  FTools[7].Name := '脚本执行'; FTools[7].Subtitle := '逻辑 · 脚本';
  FTools[7].Desc := '运行自定义脚本'; FTools[7].Param := '入口=main.py --dry-run'; FTools[7].Kind := nkProcess;
  FTools[8].Name := '条件分支'; FTools[8].Subtitle := '逻辑 · 条件';
  FTools[8].Desc := '按表达式分流'; FTools[8].Param := '条件=score >= 0.8'; FTools[8].Kind := nkProcess;
  FTools[9].Name := '循环迭代'; FTools[9].Subtitle := '逻辑 · 循环';
  FTools[9].Desc := '逐项执行子流程'; FTools[9].Param := '模式=逐项; 并发=1'; FTools[9].Kind := nkProcess;
  FTools[10].Name := '排版输出'; FTools[10].Subtitle := '输出 · 文档';
  FTools[10].Desc := '生成 Markdown'; FTools[10].Param := '模板=article.md; 格式=MD'; FTools[10].Kind := nkOutput;
  FTools[11].Name := '发布站点'; FTools[11].Subtitle := '输出 · 发布';
  FTools[11].Desc := '发布到内容站点'; FTools[11].Param := '目标=zpascal.net; 草稿'; FTools[11].Kind := nkOutput;
  FTools[12].Name := '发送通知'; FTools[12].Subtitle := '输出 · 通知';
  FTools[12].Desc := '发送结果通知'; FTools[12].Param := '渠道=邮件; 收件人=ops'; FTools[12].Kind := nkOutput;
end;

function TForm1.ToolIndexByName(const AName: string): Integer;
var
  i: Integer;
begin
  for i := 0 to High(FTools) do
    if FTools[i].Name = AName then
    begin
      Result := i;
      Exit;
    end;
  Result := -1;
end;

procedure TForm1.RebuildPalette;
var
  i: Integer;
  q, hay: string;
begin
  q := LowerCase(Trim(EditSearch.Text));
  ListBoxPalette.Items.BeginUpdate;
  try
    ListBoxPalette.Items.Clear;
    for i := 0 to High(FTools) do
    begin
      hay := LowerCase(FTools[i].Name + ' ' + FTools[i].Subtitle + ' ' + FTools[i].Desc);
      if (q = '') or (Pos(q, hay) > 0) then
        ListBoxPalette.Items.AddObject(FTools[i].Name, TObject(PtrInt(i + 1)));
    end;
  finally
    ListBoxPalette.Items.EndUpdate;
  end;
  if q = '' then
    LabelPaletteCount.Caption := Format('%d 个工具', [ListBoxPalette.Items.Count])
  else
    LabelPaletteCount.Caption := Format('%d / %d 个工具', [ListBoxPalette.Items.Count, Length(FTools)]);
  ListBoxPalette.Invalidate;
end;

procedure TForm1.EditSearchChange(Sender: TObject);
begin
  RebuildPalette;
  if FLoaded then
    LogMsg(Format('搜索工具：%s（%d 个匹配）', [Trim(EditSearch.Text), ListBoxPalette.Items.Count]));
end;

procedure TForm1.ListBoxPaletteDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  LB: TListBox;
  C: TCanvas;
  Ptr: TObject;
  Idx, IconS, IX, IY: Integer;
  T: TToolDef;
  G: string;
begin
  LB := TListBox(Control);
  C := LB.Canvas;
  if (Index < 0) or (Index >= LB.Items.Count) then
    Exit;
  Ptr := LB.Items.Objects[Index];
  if Ptr = nil then
    Exit;
  Idx := PtrInt(Ptr) - 1;
  if (Idx < 0) or (Idx > High(FTools)) then
    Exit;
  T := FTools[Idx];

  if odSelected in State then
    C.Brush.Color := RGBToColor(219, 234, 254)
  else
    C.Brush.Color := clWhite;
  C.FillRect(Rect);

  IconS := 28;
  IX := Rect.Left + 9;
  IY := Rect.Top + (Rect.Bottom - Rect.Top - IconS) div 2;
  C.Brush.Color := KindColor(T.Kind);
  C.Pen.Color := KindColor(T.Kind);
  C.Pen.Style := psSolid;
  C.RoundRect(IX, IY, IX + IconS, IY + IconS, 7, 7);
  G := KindGlyph(T.Kind);
  C.Font.Name := 'Microsoft YaHei';
  C.Font.Height := -15;
  C.Font.Style := [fsBold];
  C.Font.Color := clWhite;
  C.Brush.Style := bsClear;
  C.TextOut(IX + (IconS - C.TextWidth(G)) div 2,
            IY + (IconS - C.TextHeight(G)) div 2, G);

  C.Brush.Style := bsClear;
  C.Font.Name := 'Microsoft YaHei';
  C.Font.Height := -15;
  C.Font.Style := [fsBold];
  C.Font.Color := RGBToColor(15, 23, 42);
  C.TextOut(Rect.Left + 44, Rect.Top + 4, FitText(C, T.Name, Rect.Right - Rect.Left - 50));
  C.Font.Height := -12;
  C.Font.Style := [];
  C.Font.Color := RGBToColor(100, 116, 139);
  C.TextOut(Rect.Left + 44, Rect.Top + 25, FitText(C, T.Subtitle + ' · ' + T.Desc, Rect.Right - Rect.Left - 50));

  C.Pen.Color := RGBToColor(226, 232, 240);
  C.Pen.Style := psSolid;
  C.Line(Rect.Left + 8, Rect.Bottom - 1, Rect.Right - 8, Rect.Bottom - 1);
end;

procedure TForm1.ListBoxPaletteMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Idx, ToolIdx: Integer;
  Ptr: TObject;
begin
  if Button <> mbLeft then
    Exit;
  Idx := ListBoxPalette.ItemAtPos(Point(X, Y), True);
  if (Idx < 0) or (Idx >= ListBoxPalette.Items.Count) then
    Exit;
  Ptr := ListBoxPalette.Items.Objects[Idx];
  if Ptr = nil then
    Exit;
  ToolIdx := PtrInt(Ptr) - 1;
  if (ToolIdx < 0) or (ToolIdx > High(FTools)) then
    Exit;
  ListBoxPalette.ItemIndex := Idx;
  FDragToolIndex := ToolIdx;
  ListBoxPalette.BeginDrag(False, 8);
end;

procedure TForm1.ListBoxPaletteEndDrag(Sender, Target: TObject; X, Y: Integer);
begin
  FDropPreview := False;
  FDragToolIndex := -1;
  CanvasBox.Invalidate;
end;

procedure TForm1.ListBoxPaletteDblClick(Sender: TObject);
var
  Idx, ToolIdx: Integer;
  Ptr: TObject;
  N: TFlowNode;
  WX, WY: Double;
begin
  Idx := ListBoxPalette.ItemIndex;
  if (Idx < 0) or (Idx >= ListBoxPalette.Items.Count) then
    Exit;
  Ptr := ListBoxPalette.Items.Objects[Idx];
  if Ptr = nil then
    Exit;
  ToolIdx := PtrInt(Ptr) - 1;
  if (ToolIdx < 0) or (ToolIdx > High(FTools)) then
    Exit;
  WX := ScreenToWorldX(CanvasBox.ClientWidth div 2) - NODE_W / 2;
  WY := ScreenToWorldY(CanvasBox.ClientHeight div 2) - NODE_H / 2;
  WX := Round(WX / GRID_STEP) * GRID_STEP;
  WY := Round(WY / GRID_STEP) * GRID_STEP;
  if WX < 0 then WX := 0;
  if WY < 0 then WY := 0;
  N := CreateNodeFromTool(FTools[ToolIdx], WX, WY, True);
  ClearSelection;
  N.Selected := True;
  FSelectedNode := N;
  UpdateInspector;
  UpdateStatusBar;
  LogMsg('已添加节点：' + N.Title + '（双击工具）');
  CanvasBox.Invalidate;
end;

procedure TForm1.PanelCanvasHostDragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
var
  WX, WY: Double;
begin
  Accept := False;
  if Source <> ListBoxPalette then
    Exit;
  if (FDragToolIndex < 0) or (FDragToolIndex > High(FTools)) then
    Exit;
  Accept := True;
  WX := ScreenToWorldX(X) - NODE_W / 2;
  WY := ScreenToWorldY(Y) - NODE_H / 2;
  FDropWorldX := Round(WX / GRID_STEP) * GRID_STEP;
  FDropWorldY := Round(WY / GRID_STEP) * GRID_STEP;
  if FDropWorldX < 0 then FDropWorldX := 0;
  if FDropWorldY < 0 then FDropWorldY := 0;
  FDropPreview := True;
  CanvasBox.Invalidate;
end;

procedure TForm1.PanelCanvasHostDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  WX, WY: Double;
  N: TFlowNode;
begin
  if Source <> ListBoxPalette then
    Exit;
  if (FDragToolIndex < 0) or (FDragToolIndex > High(FTools)) then
    Exit;
  WX := ScreenToWorldX(X) - NODE_W / 2;
  WY := ScreenToWorldY(Y) - NODE_H / 2;
  WX := Round(WX / GRID_STEP) * GRID_STEP;
  WY := Round(WY / GRID_STEP) * GRID_STEP;
  if WX < 0 then WX := 0;
  if WY < 0 then WY := 0;
  N := CreateNodeFromTool(FTools[FDragToolIndex], WX, WY, True);
  FDropPreview := False;
  FDragToolIndex := -1;
  ClearSelection;
  N.Selected := True;
  FSelectedNode := N;
  UpdateInspector;
  UpdateStatusBar;
  LogMsg('已添加节点：' + N.Title + '（工具面板拖放）');
  CanvasBox.Invalidate;
end;

procedure TForm1.ValueListEditor1GetPickList(Sender: TObject;
  const KeyName: string; Values: TStrings);
begin
  Values.Clear;
  if KeyName = '超时(秒)' then
  begin
    Values.Add('15'); Values.Add('30'); Values.Add('60'); Values.Add('120');
  end
  else if KeyName = '重试次数' then
  begin
    Values.Add('0'); Values.Add('1'); Values.Add('2'); Values.Add('3'); Values.Add('5');
  end;
end;

procedure TForm1.SetInspectorValue(const Key, AValue: string);
begin
  FInspectorUpdating := True;
  try
    ValueListEditor1.Strings.Values[Key] := AValue;
  finally
    FInspectorUpdating := False;
  end;
end;

procedure TForm1.SetInspectorReadOnly(const Key: string; RO: Boolean);
begin
  ValueListEditor1.ItemProps[Key].ReadOnly := RO;
  if RO then
    ValueListEditor1.ItemProps[Key].EditStyle := esSimple;
end;

procedure TForm1.ValueListEditor1Validate(Sender: TObject; ACol, ARow: Longint;
  const KeyName, KeyValue: string);
var
  N: TFlowNode;
  V: Integer;
  S: string;
begin
  if FInspectorUpdating then
    Exit;
  if SelectedCount <> 1 then
    Exit;
  N := SingleSelected;
  if N = nil then
    Exit;
  S := Trim(KeyValue);
  if KeyName = '节点名称' then
  begin
    if S = '' then
    begin
      LogMsg('拒绝修改：节点名称不能为空');
      SetInspectorValue(KeyName, N.Title);
      Exit;
    end;
    N.Title := S;
    LabelInspectorSub.Caption := '节点 · ' + N.Title;
  end
  else if KeyName = '超时(秒)' then
  begin
    V := StrToIntDef(S, -1);
    if (V < 5) or (V > 600) then
    begin
      LogMsg('拒绝修改：超时(秒) 需在 5..600 之间');
      SetInspectorValue(KeyName, IntToStr(N.TimeoutSec));
      Exit;
    end;
    N.TimeoutSec := V;
    SetInspectorValue(KeyName, IntToStr(V));
  end
  else if KeyName = '重试次数' then
  begin
    V := StrToIntDef(S, -1);
    if (V < 0) or (V > 5) then
    begin
      LogMsg('拒绝修改：重试次数需在 0..5 之间');
      SetInspectorValue(KeyName, IntToStr(N.RetryCount));
      Exit;
    end;
    N.RetryCount := V;
    SetInspectorValue(KeyName, IntToStr(V));
  end
  else if KeyName = '参数摘要' then
  begin
    N.ParamSummary := S;
  end
  else
    Exit;
  PushHistory;
  LogMsg('修改属性：' + KeyName + ' = ' + S);
  CanvasBox.Invalidate;
  UpdateStatusBar;
end;

function TForm1.SelectedCount: Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to FNodes.Count - 1 do
    if TFlowNode(FNodes[i]).Selected then
      Inc(Result);
end;

function TForm1.SingleSelected: TFlowNode;
var
  i: Integer;
  N: TFlowNode;
begin
  Result := nil;
  if SelectedCount <> 1 then
    Exit;
  for i := 0 to FNodes.Count - 1 do
  begin
    N := TFlowNode(FNodes[i]);
    if N.Selected then
      Exit(N);
  end;
end;

procedure TForm1.ClearSelection;
var
  i: Integer;
begin
  if FNodes <> nil then
    for i := 0 to FNodes.Count - 1 do
      TFlowNode(FNodes[i]).Selected := False;
  if FEdges <> nil then
    for i := 0 to FEdges.Count - 1 do
      TFlowEdge(FEdges[i]).Selected := False;
  FSelectedNode := nil;
  FSelectedEdge := nil;
end;

procedure TForm1.SelectSingleNode(N: TFlowNode);
begin
  ClearSelection;
  if N <> nil then
  begin
    N.Selected := True;
    FSelectedNode := N;
  end;
  UpdateInspector;
  UpdateStatusBar;
  CanvasBox.Invalidate;
end;

procedure TForm1.ToggleSelectNode(N: TFlowNode);
begin
  if N = nil then
    Exit;
  N.Selected := not N.Selected;
  FSelectedEdge := nil;
  FSelectedNode := SingleSelected;
  UpdateInspector;
  UpdateStatusBar;
  CanvasBox.Invalidate;
end;

function TForm1.SelectedNames: string;
var
  i: Integer;
  N: TFlowNode;
begin
  Result := '';
  for i := 0 to FNodes.Count - 1 do
  begin
    N := TFlowNode(FNodes[i]);
    if N.Selected then
    begin
      if Result <> '' then
        Result := Result + '、';
      Result := Result + N.Title;
    end;
  end;
end;

function TForm1.NeighborNames(N: TFlowNode; Outgoing: Boolean): string;
var
  i: Integer;
  E: TFlowEdge;
  Other: TFlowNode;
begin
  Result := '';
  for i := 0 to FEdges.Count - 1 do
  begin
    E := TFlowEdge(FEdges[i]);
    if Outgoing then
    begin
      if E.Source = N then Other := E.Target else Other := nil;
    end
    else
    begin
      if E.Target = N then Other := E.Source else Other := nil;
    end;
    if Other <> nil then
    begin
      if Result <> '' then
        Result := Result + '、';
      Result := Result + Other.Title;
    end;
  end;
  if Result = '' then
    Result := '—';
end;

procedure TForm1.UpdateInspector;
var
  Cnt: Integer;
  N: TFlowNode;
  Keys: array[0..8] of string;
  i: Integer;
begin
  FInspectorUpdating := True;
  try
    ValueListEditor1.Strings.Clear;
    Cnt := SelectedCount;
    if Cnt = 1 then
    begin
      N := SingleSelected;
      LabelInspectorSub.Caption := '节点 · ' + N.Title;
      ValueListEditor1.Strings.Values['节点名称'] := N.Title;
      ValueListEditor1.Strings.Values['工具类型'] := N.ToolType;
      ValueListEditor1.Strings.Values['节点 ID'] := IntToStr(N.Id);
      ValueListEditor1.Strings.Values['执行状态'] := StatusTextOf(N.Status, N.Progress);
      ValueListEditor1.Strings.Values['上游节点'] := NeighborNames(N, False);
      ValueListEditor1.Strings.Values['下游节点'] := NeighborNames(N, True);
      ValueListEditor1.Strings.Values['超时(秒)'] := IntToStr(N.TimeoutSec);
      ValueListEditor1.Strings.Values['重试次数'] := IntToStr(N.RetryCount);
      ValueListEditor1.Strings.Values['参数摘要'] := N.ParamSummary;

      SetInspectorReadOnly('节点名称', False);
      SetInspectorReadOnly('工具类型', True);
      SetInspectorReadOnly('节点 ID', True);
      SetInspectorReadOnly('执行状态', True);
      SetInspectorReadOnly('上游节点', True);
      SetInspectorReadOnly('下游节点', True);
      SetInspectorReadOnly('超时(秒)', False);
      ValueListEditor1.ItemProps['超时(秒)'].EditStyle := esPickList;
      SetInspectorReadOnly('重试次数', False);
      ValueListEditor1.ItemProps['重试次数'].EditStyle := esPickList;
      SetInspectorReadOnly('参数摘要', False);
      ValueListEditor1.ItemProps['参数摘要'].EditStyle := esSimple;
    end
    else if Cnt > 1 then
    begin
      LabelInspectorSub.Caption := Format('已选 %d 个节点（多选）', [Cnt]);
      ValueListEditor1.Strings.Values['已选数量'] := IntToStr(Cnt);
      ValueListEditor1.Strings.Values['节点列表'] := SelectedNames;
      ValueListEditor1.Strings.Values['操作提示'] := '拖动整体移动 / Del 批量删除';
      Keys[0] := '已选数量'; Keys[1] := '节点列表'; Keys[2] := '操作提示';
      for i := 0 to 2 do
        SetInspectorReadOnly(Keys[i], True);
    end
    else if FSelectedEdge <> nil then
    begin
      LabelInspectorSub.Caption := '连线';
      ValueListEditor1.Strings.Values['类型'] := '数据连线';
      ValueListEditor1.Strings.Values['起点'] := FSelectedEdge.Source.Title;
      ValueListEditor1.Strings.Values['终点'] := FSelectedEdge.Target.Title;
      ValueListEditor1.Strings.Values['提示'] := '按 Del 删除连线';
      Keys[0] := '类型'; Keys[1] := '起点'; Keys[2] := '终点'; Keys[3] := '提示';
      for i := 0 to 3 do
        SetInspectorReadOnly(Keys[i], True);
    end
    else
    begin
      LabelInspectorSub.Caption := '未选择节点';
      ValueListEditor1.Strings.Values['提示'] := '点击节点查看属性';
      ValueListEditor1.Strings.Values['操作'] := '双击左侧工具或拖入画布';
      SetInspectorReadOnly('提示', True);
      SetInspectorReadOnly('操作', True);
    end;
  finally
    FInspectorUpdating := False;
  end;
end;

procedure TForm1.LogMsg(const S: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + S);
  if MemoLog.Lines.Count > 160 then
    MemoLog.Lines.Delete(0);
  MemoLog.SelStart := Length(MemoLog.Text);
  MemoLog.SelLength := 0;
end;

procedure TForm1.UpdateZoomLabel;
begin
  LabelZoom.Caption := Format('%d%%', [Round(FZoom * 100)]);
end;

procedure TForm1.UpdateStatusBar;
var
  Sel, RunTxt: string;
  Cnt: Integer;
begin
  Cnt := SelectedCount;
  if Cnt = 1 then
    Sel := '已选：' + SingleSelected.Title
  else if Cnt > 1 then
    Sel := Format('已选 %d 个节点', [Cnt])
  else if FSelectedEdge <> nil then
    Sel := '已选连线：' + FSelectedEdge.Source.Title + ' → ' + FSelectedEdge.Target.Title
  else
    Sel := '未选择';
  if FRunLabel = '' then
    RunTxt := '空闲'
  else
    RunTxt := FRunLabel;
  StatusBar1.Panels[0].Text := Format('%s · %d 节点 / %d 连线 · 缩放 %d%%',
    [RunTxt, FNodes.Count, FEdges.Count, Round(FZoom * 100)]);
  StatusBar1.Panels[1].Text := Sel;
  StatusBar1.Panels[2].Text := 'LCL-UI-Lab · 实验 28 工具流工作台';
end;

procedure TForm1.UpdateUndoButtons;
begin
  BtnUndo.Enabled := FSnapIndex > 0;
  BtnRedo.Enabled := (FSnapIndex >= 0) and (FSnapIndex < High(FSnapshots));
end;

procedure TForm1.UpdateAll;
begin
  UpdateZoomLabel;
  UpdateStatusBar;
  UpdateUndoButtons;
  UpdateInspector;
  CanvasBox.Invalidate;
end;

function TForm1.FindNodeByTitle(const S: string): TFlowNode;
var
  i: Integer;
begin
  for i := 0 to FNodes.Count - 1 do
    if TFlowNode(FNodes[i]).Title = S then
      Exit(TFlowNode(FNodes[i]));
  Result := nil;
end;

function TForm1.NodeIndexOf(N: TFlowNode): Integer;
var
  i: Integer;
begin
  for i := 0 to FNodes.Count - 1 do
    if TFlowNode(FNodes[i]) = N then
      Exit(i);
  Result := -1;
end;

function TForm1.CreateNodeFromTool(const T: TToolDef; X, Y: Double;
  DoHistory: Boolean): TFlowNode;
begin
  Result := TFlowNode.Create;
  Result.Id := FNextId;
  Inc(FNextId);
  Result.Title := T.Name;
  Result.ToolType := T.Subtitle;
  Result.Kind := T.Kind;
  Result.X := X;
  Result.Y := Y;
  Result.Status := nsIdle;
  Result.Progress := 0;
  Result.TimeoutSec := 30;
  Result.RetryCount := 2;
  Result.ParamSummary := T.Param;
  FNodes.Add(Result);
  if DoHistory then
    PushHistory;
  BuildRunOrder;
  UpdateRunProgressView;
  UpdateStatusBar;
end;

function TForm1.AddNodeByToolName(const AName: string; X, Y: Double): TFlowNode;
var
  Idx: Integer;
begin
  Idx := ToolIndexByName(AName);
  if Idx < 0 then
    Exit(nil);
  Result := CreateNodeFromTool(FTools[Idx], X, Y, True);
end;

function TForm1.NodeAtWorld(WX, WY: Double): TFlowNode;
var
  i: Integer;
  N: TFlowNode;
begin
  for i := FNodes.Count - 1 downto 0 do
  begin
    N := TFlowNode(FNodes[i]);
    if (WX >= N.X) and (WX <= N.X + NODE_W) and
       (WY >= N.Y) and (WY <= N.Y + NODE_H) then
      Exit(N);
  end;
  Result := nil;
end;

function TForm1.FindOutPortAtScreen(SX, SY: Integer): TFlowNode;
var
  i, PX, PY, R: Integer;
  N: TFlowNode;
begin
  R := Max(8, Round(11 * FZoom));
  for i := FNodes.Count - 1 downto 0 do
  begin
    N := TFlowNode(FNodes[i]);
    PX := WorldToScreenX(N.X + NODE_W);
    PY := WorldToScreenY(N.Y + NODE_H / 2);
    if Sqr(SX - PX) + Sqr(SY - PY) <= Sqr(R) then
      Exit(N);
  end;
  Result := nil;
end;

function TForm1.FindEdge(Src, Tgt: TFlowNode): TFlowEdge;
var
  i: Integer;
  E: TFlowEdge;
begin
  for i := 0 to FEdges.Count - 1 do
  begin
    E := TFlowEdge(FEdges[i]);
    if (E.Source = Src) and (E.Target = Tgt) then
      Exit(E);
  end;
  Result := nil;
end;

function TForm1.PathExists(FromNode, ToNode: TFlowNode): Boolean;
var
  Q: array of TFlowNode;
  Head, Tail, i, j: Integer;
  Cur, Nx: TFlowNode;
  E: TFlowEdge;
  Seen: Boolean;
begin
  Result := False;
  if (FromNode = nil) or (ToNode = nil) then
    Exit;
  if FromNode = ToNode then
    Exit(True);
  SetLength(Q, FNodes.Count + 1);
  Head := 0;
  Tail := 0;
  Q[Tail] := FromNode;
  Inc(Tail);
  while Head < Tail do
  begin
    Cur := Q[Head];
    Inc(Head);
    for i := 0 to FEdges.Count - 1 do
    begin
      E := TFlowEdge(FEdges[i]);
      if E.Source = Cur then
      begin
        Nx := E.Target;
        if Nx = ToNode then
          Exit(True);
        Seen := False;
        for j := 0 to Tail - 1 do
          if Q[j] = Nx then
          begin
            Seen := True;
            Break;
          end;
        if not Seen then
        begin
          Q[Tail] := Nx;
          Inc(Tail);
        end;
      end;
    end;
  end;
  Result := False;
end;

function TForm1.AddEdgeInternal(Src, Tgt: TFlowNode; DoHistory: Boolean): TFlowEdge;
var
  E: TFlowEdge;
begin
  Result := nil;
  if (Src = nil) or (Tgt = nil) then
    Exit;
  if Src = Tgt then
  begin
    LogMsg('拒绝连接：不能连接节点自身');
    Exit;
  end;
  if FindEdge(Src, Tgt) <> nil then
  begin
    LogMsg('连接已存在：' + Src.Title + ' → ' + Tgt.Title);
    Exit;
  end;
  if PathExists(Tgt, Src) then
  begin
    LogMsg('拒绝连接：会形成环路（' + Tgt.Title + ' 已可达 ' + Src.Title + '）');
    Exit;
  end;
  E := TFlowEdge.Create;
  E.Source := Src;
  E.Target := Tgt;
  E.Selected := False;
  FEdges.Add(E);
  if DoHistory then
    PushHistory;
  BuildRunOrder;
  UpdateRunProgressView;
  if not FSilentBuild then
    LogMsg('已连接：' + Src.Title + ' → ' + Tgt.Title);
  UpdateStatusBar;
  CanvasBox.Invalidate;
  Result := E;
end;

procedure TForm1.BuildRunOrder;
var
  N, I, J, Head, Tail, Cnt, Idx: Integer;
  Deg: array of Integer;
  Q: array of Integer;
  E: TFlowEdge;
  FoundSource: Boolean;
begin
  SetLength(FRunOrder, 0);
  N := FNodes.Count;
  if N = 0 then
    Exit;
  SetLength(Deg, N);
  for I := 0 to N - 1 do
    Deg[I] := 0;
  for I := 0 to FEdges.Count - 1 do
  begin
    E := TFlowEdge(FEdges[I]);
    J := NodeIndexOf(E.Target);
    if J >= 0 then
      Inc(Deg[J]);
  end;
  SetLength(Q, N);
  Head := 0;
  Tail := 0;
  for I := 0 to N - 1 do
    if Deg[I] = 0 then
    begin
      Q[Tail] := I;
      Inc(Tail);
    end;
  SetLength(FRunOrder, N);
  Cnt := 0;
  while Head < Tail do
  begin
    Idx := Q[Head];
    Inc(Head);
    FRunOrder[Cnt] := TFlowNode(FNodes[Idx]);
    Inc(Cnt);
    for I := 0 to FEdges.Count - 1 do
    begin
      E := TFlowEdge(FEdges[I]);
      FoundSource := NodeIndexOf(E.Source) = Idx;
      if FoundSource then
      begin
        J := NodeIndexOf(E.Target);
        if J >= 0 then
        begin
          Dec(Deg[J]);
          if Deg[J] = 0 then
          begin
            Q[Tail] := J;
            Inc(Tail);
          end;
        end;
      end;
    end;
  end;
  if Cnt < N then
    for I := 0 to N - 1 do
      if Deg[I] > 0 then
      begin
        FRunOrder[Cnt] := TFlowNode(FNodes[I]);
        Inc(Cnt);
      end;
  SetLength(FRunOrder, Cnt);
end;

procedure TForm1.ClearGraph;
var
  I: Integer;
begin
  ClearSelection;
  if FEdges <> nil then
  begin
    for I := FEdges.Count - 1 downto 0 do
      TFlowEdge(FEdges[I]).Free;
    FEdges.Clear;
  end;
  if FNodes <> nil then
  begin
    for I := FNodes.Count - 1 downto 0 do
      TFlowNode(FNodes[I]).Free;
    FNodes.Clear;
  end;
  FSelectedNode := nil;
  FSelectedEdge := nil;
  FNextId := 1;
  SetLength(FRunOrder, 0);
end;

procedure TForm1.CreateDemoGraph;
var
  N0, N1, N2, N3, N4, N5, N6: TFlowNode;
begin
  ClearGraph;
  ClearRunRows;
  MemoLog.Lines.Clear;
  FSilentBuild := True;
  FRunLabel := '空闲';
  FRunElapsed := 0;
  TimerRun.Enabled := False;
  FRunActive := False;
  FRunPaused := False;

  N0 := CreateNodeFromTool(FTools[ToolIndexByName('手动触发')], 10, 220, False);
  N1 := CreateNodeFromTool(FTools[ToolIndexByName('HTTP 请求')], 196, 90, False);
  N2 := CreateNodeFromTool(FTools[ToolIndexByName('LLM 摘要')], 196, 300, False);
  N3 := CreateNodeFromTool(FTools[ToolIndexByName('条件分支')], 382, 190, False);
  N4 := CreateNodeFromTool(FTools[ToolIndexByName('排版输出')], 568, 90, False);
  N5 := CreateNodeFromTool(FTools[ToolIndexByName('生成配图')], 568, 290, False);
  N6 := CreateNodeFromTool(FTools[ToolIndexByName('发布站点')], 754, 190, False);

  AddEdgeInternal(N0, N1, False);
  AddEdgeInternal(N0, N2, False);
  AddEdgeInternal(N1, N3, False);
  AddEdgeInternal(N2, N3, False);
  AddEdgeInternal(N3, N4, False);
  AddEdgeInternal(N3, N5, False);
  AddEdgeInternal(N4, N6, False);
  AddEdgeInternal(N5, N6, False);

  FSilentBuild := False;
  LogMsg(Format('已加载示例工作流：%d 节点 / %d 连线', [FNodes.Count, FEdges.Count]));
  BuildRunOrder;
  UpdateRunProgressView;
  UpdateStatusBar;
end;

function TForm1.CaptureSnapshot: TSnapshot;
var
  I: Integer;
  N: TFlowNode;
  E: TFlowEdge;
begin
  Result.Nodes := nil;
  Result.Edges := nil;
  SetLength(Result.Nodes, FNodes.Count);
  for I := 0 to FNodes.Count - 1 do
  begin
    N := TFlowNode(FNodes[I]);
    Result.Nodes[I].Id := N.Id;
    Result.Nodes[I].Title := N.Title;
    Result.Nodes[I].ToolType := N.ToolType;
    Result.Nodes[I].Kind := N.Kind;
    Result.Nodes[I].X := N.X;
    Result.Nodes[I].Y := N.Y;
    Result.Nodes[I].Status := N.Status;
    Result.Nodes[I].Progress := N.Progress;
    Result.Nodes[I].TimeoutSec := N.TimeoutSec;
    Result.Nodes[I].RetryCount := N.RetryCount;
    Result.Nodes[I].ParamSummary := N.ParamSummary;
    Result.Nodes[I].DurationText := N.DurationText;
  end;
  SetLength(Result.Edges, FEdges.Count);
  for I := 0 to FEdges.Count - 1 do
  begin
    E := TFlowEdge(FEdges[I]);
    Result.Edges[I].SrcId := E.Source.Id;
    Result.Edges[I].TgtId := E.Target.Id;
  end;
end;

procedure TForm1.PushHistory;
begin
  if FSnapIndex < High(FSnapshots) then
    SetLength(FSnapshots, FSnapIndex + 1);
  SetLength(FSnapshots, Length(FSnapshots) + 1);
  FSnapIndex := High(FSnapshots);
  FSnapshots[FSnapIndex] := CaptureSnapshot;
  UpdateUndoButtons;
end;

procedure TForm1.RestoreSnapshot(const Snap: TSnapshot);
var
  I, J, MaxId: Integer;
  N: TFlowNode;
  E: TFlowEdge;
  Src, Tgt: TFlowNode;
begin
  TimerRun.Enabled := False;
  FRunActive := False;
  FRunPaused := False;
  FRunLabel := '空闲';
  BtnRun.Enabled := True;
  BtnPause.Enabled := False;
  BtnStop.Enabled := False;
  BtnPause.Caption := '暂停';
  ProgressBar1.Position := 0;

  ClearSelection;
  for I := FEdges.Count - 1 downto 0 do
    TFlowEdge(FEdges[I]).Free;
  FEdges.Clear;
  for I := FNodes.Count - 1 downto 0 do
    TFlowNode(FNodes[I]).Free;
  FNodes.Clear;
  ClearRunRows;

  FNextId := 1;
  for I := 0 to High(Snap.Nodes) do
  begin
    N := TFlowNode.Create;
    N.Id := Snap.Nodes[I].Id;
    N.Title := Snap.Nodes[I].Title;
    N.ToolType := Snap.Nodes[I].ToolType;
    N.Kind := Snap.Nodes[I].Kind;
    N.X := Snap.Nodes[I].X;
    N.Y := Snap.Nodes[I].Y;
    N.Status := Snap.Nodes[I].Status;
    N.Progress := Snap.Nodes[I].Progress;
    N.TimeoutSec := Snap.Nodes[I].TimeoutSec;
    N.RetryCount := Snap.Nodes[I].RetryCount;
    N.ParamSummary := Snap.Nodes[I].ParamSummary;
    N.DurationText := Snap.Nodes[I].DurationText;
    FNodes.Add(N);
    MaxId := N.Id + 1;
    if MaxId > FNextId then
      FNextId := MaxId;
  end;
  for I := 0 to High(Snap.Edges) do
  begin
    Src := nil;
    Tgt := nil;
    for J := 0 to FNodes.Count - 1 do
    begin
      N := TFlowNode(FNodes[J]);
      if N.Id = Snap.Edges[I].SrcId then Src := N;
      if N.Id = Snap.Edges[I].TgtId then Tgt := N;
    end;
    if (Src <> nil) and (Tgt <> nil) then
    begin
      E := TFlowEdge.Create;
      E.Source := Src;
      E.Target := Tgt;
      FEdges.Add(E);
    end;
  end;
  FSelectedNode := nil;
  FSelectedEdge := nil;
  BuildRunOrder;
  FRunElapsed := 0;
  UpdateInspector;
  UpdateRunProgressView;
  UpdateUndoButtons;
  UpdateStatusBar;
  CanvasBox.Invalidate;
end;

procedure TForm1.DeleteSelection;
var
  I, Deleted: Integer;
  E: TFlowEdge;
  N: TFlowNode;
  HasSel: Boolean;
begin
  if (FNodes = nil) or (FEdges = nil) then
    Exit;
  HasSel := (SelectedCount > 0) or (FSelectedEdge <> nil);
  if not HasSel then
    Exit;
  Deleted := 0;
  for I := FEdges.Count - 1 downto 0 do
  begin
    E := TFlowEdge(FEdges[I]);
    if E.Selected or ((FSelectedEdge = E)) or E.Source.Selected or E.Target.Selected then
    begin
      FEdges.Delete(I);
      E.Free;
      Inc(Deleted);
    end;
  end;
  for I := FNodes.Count - 1 downto 0 do
  begin
    N := TFlowNode(FNodes[I]);
    if N.Selected then
    begin
      FNodes.Delete(I);
      N.Free;
      Inc(Deleted);
    end;
  end;
  FSelectedNode := nil;
  FSelectedEdge := nil;
  PushHistory;
  BuildRunOrder;
  UpdateInspector;
  UpdateRunProgressView;
  UpdateStatusBar;
  LogMsg(Format('已删除选中对象（共 %d 项）', [Deleted]));
  CanvasBox.Invalidate;
end;

function TForm1.ScreenToWorldX(SX: Integer): Double;
begin
  Result := (SX - FViewX) / FZoom;
end;

function TForm1.ScreenToWorldY(SY: Integer): Double;
begin
  Result := (SY - FViewY) / FZoom;
end;

function TForm1.WorldToScreenX(WX: Double): Integer;
begin
  Result := Round(FViewX + WX * FZoom);
end;

function TForm1.WorldToScreenY(WY: Double): Integer;
begin
  Result := Round(FViewY + WY * FZoom);
end;

function TForm1.ContentBounds(out MinX, MinY, MaxX, MaxY: Double): Boolean;
var
  I: Integer;
  N: TFlowNode;
begin
  Result := FNodes.Count > 0;
  if not Result then
  begin
    MinX := 0; MinY := 0; MaxX := 800; MaxY := 500;
    Exit;
  end;
  N := TFlowNode(FNodes[0]);
  MinX := N.X; MinY := N.Y; MaxX := N.X + NODE_W; MaxY := N.Y + NODE_H;
  for I := 1 to FNodes.Count - 1 do
  begin
    N := TFlowNode(FNodes[I]);
    if N.X < MinX then MinX := N.X;
    if N.Y < MinY then MinY := N.Y;
    if N.X + NODE_W > MaxX then MaxX := N.X + NODE_W;
    if N.Y + NODE_H > MaxY then MaxY := N.Y + NODE_H;
  end;
end;

procedure TForm1.FitView;
var
  MinX, MinY, MaxX, MaxY, BW, BH, W, H, Z: Double;
begin
  W := CanvasBox.ClientWidth;
  H := CanvasBox.ClientHeight;
  if (W < 50) or (H < 50) then
    Exit;
  ContentBounds(MinX, MinY, MaxX, MaxY);
  BW := Max(1.0, MaxX - MinX);
  BH := Max(1.0, MaxY - MinY);
  Z := Min((W - 64) / BW, (H - 64) / BH);
  if Z > 1.05 then Z := 1.05;
  if Z < 0.55 then Z := 0.55;
  FZoom := Z;
  FViewX := (W - BW * FZoom) / 2 - MinX * FZoom;
  FViewY := (H - BH * FZoom) / 2 - MinY * FZoom;
  UpdateZoomLabel;
  UpdateStatusBar;
end;

procedure TForm1.CenterOnNode(N: TFlowNode; ANewZoom: Double);
begin
  if N = nil then
    Exit;
  FZoom := EnsureRange(ANewZoom, 0.5, 2.2);
  FViewX := CanvasBox.ClientWidth / 2 - (N.X + NODE_W / 2) * FZoom;
  FViewY := CanvasBox.ClientHeight / 2 - (N.Y + NODE_H / 2) * FZoom;
  UpdateZoomLabel;
  UpdateStatusBar;
end;

procedure TForm1.ZoomAt(Factor: Double; PX, PY: Integer);
var
  WX, WY, NewZoom: Double;
begin
  WX := ScreenToWorldX(PX);
  WY := ScreenToWorldY(PY);
  NewZoom := EnsureRange(FZoom * Factor, 0.5, 2.2);
  if Abs(NewZoom - FZoom) < 0.0001 then
    Exit;
  FZoom := NewZoom;
  FViewX := PX - WX * FZoom;
  FViewY := PY - WY * FZoom;
  UpdateZoomLabel;
  UpdateStatusBar;
  CanvasBox.Invalidate;
end;

procedure TForm1.GetMinimapTransform(out MR: TRect; out OffX, OffY, Scale: Double);
var
  W, H, MinX, MinY, MaxX, MaxY, BW, BH, MW, MH: Double;
begin
  W := CanvasBox.ClientWidth;
  H := CanvasBox.ClientHeight;
  MR := Rect(Round(W - 196), Round(H - 126), Round(W - 12), Round(H - 12));
  ContentBounds(MinX, MinY, MaxX, MaxY);
  MinX := MinX - 16; MinY := MinY - 16; MaxX := MaxX + 16; MaxY := MaxY + 16;
  BW := Max(1.0, MaxX - MinX);
  BH := Max(1.0, MaxY - MinY);
  MW := MR.Right - MR.Left - 12;
  MH := MR.Bottom - MR.Top - 12;
  Scale := Min(MW / BW, MH / BH);
  OffX := MR.Left + 6 + (MW - BW * Scale) / 2 - MinX * Scale;
  OffY := MR.Top + 6 + (MH - BH * Scale) / 2 - MinY * Scale;
  FMinimapRect := MR;
  FMinimapOffX := OffX;
  FMinimapOffY := OffY;
  FMinimapScale := Scale;
end;

function TForm1.IsInMinimap(SX, SY: Integer): Boolean;
var
  MR: TRect;
  OX, OY, SC: Double;
begin
  GetMinimapTransform(MR, OX, OY, SC);
  Result := PtInRect(MR, Point(SX, SY));
end;

procedure TForm1.MinimapJump(SX, SY: Integer);
var
  MR: TRect;
  OX, OY, SC, WX, WY: Double;
begin
  GetMinimapTransform(MR, OX, OY, SC);
  if SC <= 0 then
    Exit;
  WX := (SX - OX) / SC;
  WY := (SY - OY) / SC;
  FViewX := CanvasBox.ClientWidth / 2 - WX * FZoom;
  FViewY := CanvasBox.ClientHeight / 2 - WY * FZoom;
  UpdateStatusBar;
  CanvasBox.Invalidate;
end;

procedure TForm1.PrepareNodeDrag;
var
  I, Cnt: Integer;
  N: TFlowNode;
begin
  SetLength(FDragNodes, 0);
  SetLength(FDragOrigX, 0);
  SetLength(FDragOrigY, 0);
  Cnt := 0;
  for I := 0 to FNodes.Count - 1 do
  begin
    N := TFlowNode(FNodes[I]);
    if N.Selected then
    begin
      SetLength(FDragNodes, Cnt + 1);
      SetLength(FDragOrigX, Cnt + 1);
      SetLength(FDragOrigY, Cnt + 1);
      FDragNodes[Cnt] := N;
      FDragOrigX[Cnt] := N.X;
      FDragOrigY[Cnt] := N.Y;
      Inc(Cnt);
    end;
  end;
end;

procedure TForm1.CancelModes;
begin
  FMouseMode := mmNone;
  FConnectSource := nil;
  FConnectTarget := nil;
  FDropPreview := False;
  FDragMoved := False;
end;

function TForm1.EdgeAtScreen(SX, SY: Integer): TFlowEdge;
var
  I, K: Integer;
  E: TFlowEdge;
  P0, P1, P2, P3: TPointD;
  A, B: TPointD;
  DX, D: Double;
begin
  for I := FEdges.Count - 1 downto 0 do
  begin
    E := TFlowEdge(FEdges[I]);
    P0.X := WorldToScreenX(E.Source.X + NODE_W);
    P0.Y := WorldToScreenY(E.Source.Y + NODE_H / 2);
    P3.X := WorldToScreenX(E.Target.X);
    P3.Y := WorldToScreenY(E.Target.Y + NODE_H / 2);
    DX := Max(48 * FZoom, Abs(P3.X - P0.X) * 0.45);
    P1.X := P0.X + DX; P1.Y := P0.Y;
    P2.X := P3.X - DX; P2.Y := P3.Y;
    A := BezierPoint(P0, P1, P2, P3, 0);
    for K := 1 to 24 do
    begin
      B := BezierPoint(P0, P1, P2, P3, K / 24.0);
      D := DistToSegment(SX, SY, A.X, A.Y, B.X, B.Y);
      if D <= 8 then
        Exit(E);
      A := B;
    end;
  end;
  Result := nil;
end;

procedure TForm1.CanvasBoxMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  WX, WY: Double;
  HitPort, HitNode: TFlowNode;
  HitEdge: TFlowEdge;
begin
  WX := ScreenToWorldX(X);
  WY := ScreenToWorldY(Y);

  if Button = mbMiddle then
  begin
    FMouseMode := mmPan;
    FLastMouse := Point(X, Y);
    Exit;
  end;
  if Button <> mbLeft then
    Exit;

  if IsInMinimap(X, Y) then
  begin
    FMouseMode := mmMinimap;
    MinimapJump(X, Y);
    Exit;
  end;

  HitPort := FindOutPortAtScreen(X, Y);
  if HitPort <> nil then
  begin
    FMouseMode := mmConnect;
    FConnectSource := HitPort;
    FConnectTarget := nil;
    FConnectMouseWorldX := WX;
    FConnectMouseWorldY := WY;
    CanvasBox.Invalidate;
    Exit;
  end;

  HitNode := NodeAtWorld(WX, WY);
  if HitNode <> nil then
  begin
    if ssCtrl in Shift then
    begin
      ToggleSelectNode(HitNode);
      Exit;
    end;
    if not HitNode.Selected then
      SelectSingleNode(HitNode)
    else
    begin
      FSelectedEdge := nil;
      if SelectedCount = 1 then
        FSelectedNode := HitNode
      else
        FSelectedNode := nil;
      UpdateInspector;
      UpdateStatusBar;
    end;
    PrepareNodeDrag;
    FMouseMode := mmNodeDrag;
    FDragStart := Point(X, Y);
    FDragStartWorldX := WX;
    FDragStartWorldY := WY;
    FDragMoved := False;
    Exit;
  end;

  HitEdge := EdgeAtScreen(X, Y);
  if HitEdge <> nil then
  begin
    ClearSelection;
    FSelectedEdge := HitEdge;
    HitEdge.Selected := True;
    UpdateInspector;
    UpdateStatusBar;
    CanvasBox.Invalidate;
    Exit;
  end;

  if not (ssCtrl in Shift) then
  begin
    ClearSelection;
    UpdateInspector;
    UpdateStatusBar;
  end;
  FMouseMode := mmRubber;
  FRubberStartWorldX := WX;
  FRubberStartWorldY := WY;
  FRubberCurWorldX := WX;
  FRubberCurWorldY := WY;
  FDragStart := Point(X, Y);
  FDragMoved := False;
  CanvasBox.Invalidate;
end;

procedure TForm1.CanvasBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  WX, WY, DX, DY, NX, NY: Double;
  I: Integer;
  N: TFlowNode;
begin
  WX := ScreenToWorldX(X);
  WY := ScreenToWorldY(Y);

  if FMouseMode = mmPan then
  begin
    FViewX := FViewX + (X - FLastMouse.X);
    FViewY := FViewY + (Y - FLastMouse.Y);
    FLastMouse := Point(X, Y);
    UpdateStatusBar;
    CanvasBox.Invalidate;
    Exit;
  end;
  if FMouseMode = mmMinimap then
  begin
    MinimapJump(X, Y);
    Exit;
  end;
  if FMouseMode = mmNodeDrag then
  begin
    if Abs(X - FDragStart.X) + Abs(Y - FDragStart.Y) > 3 then
      FDragMoved := True;
    if FDragMoved then
    begin
      DX := WX - FDragStartWorldX;
      DY := WY - FDragStartWorldY;
      for I := 0 to High(FDragNodes) do
      begin
        NX := FDragOrigX[I] + DX;
        NY := FDragOrigY[I] + DY;
        if not (ssAlt in Shift) then
        begin
          NX := Round(NX / GRID_STEP) * GRID_STEP;
          NY := Round(NY / GRID_STEP) * GRID_STEP;
        end;
        if NX < 0 then NX := 0;
        if NY < 0 then NY := 0;
        FDragNodes[I].X := NX;
        FDragNodes[I].Y := NY;
      end;
      CanvasBox.Invalidate;
    end;
    Exit;
  end;
  if FMouseMode = mmRubber then
  begin
    if Abs(X - FDragStart.X) + Abs(Y - FDragStart.Y) > 3 then
      FDragMoved := True;
    FRubberCurWorldX := WX;
    FRubberCurWorldY := WY;
    CanvasBox.Invalidate;
    Exit;
  end;
  if FMouseMode = mmConnect then
  begin
    FConnectMouseWorldX := WX;
    FConnectMouseWorldY := WY;
    N := NodeAtWorld(WX, WY);
    if N = FConnectSource then
      N := nil;
    FConnectTarget := N;
    CanvasBox.Invalidate;
    Exit;
  end;
end;

procedure TForm1.CanvasBoxMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  X1, Y1, X2, Y2: Double;
  I, Cnt: Integer;
  N: TFlowNode;
  Src, Tgt: TFlowNode;
begin
  if Button = mbMiddle then
  begin
    if FMouseMode = mmPan then
      FMouseMode := mmNone;
    Exit;
  end;
  if Button <> mbLeft then
    Exit;

  if FMouseMode = mmMinimap then
  begin
    FMouseMode := mmNone;
    Exit;
  end;

  if FMouseMode = mmNodeDrag then
  begin
    if FDragMoved then
    begin
      PushHistory;
      if SelectedCount = 1 then
        LogMsg('移动节点：' + SingleSelected.Title + ' → (' +
          IntToStr(Round(SingleSelected.X)) + ', ' + IntToStr(Round(SingleSelected.Y)) + ')')
      else
        LogMsg(Format('整体移动：%d 个节点', [SelectedCount]));
    end;
    FMouseMode := mmNone;
    FDragMoved := False;
    CanvasBox.Invalidate;
    Exit;
  end;

  if FMouseMode = mmRubber then
  begin
    if FDragMoved then
    begin
      X1 := Min(FRubberStartWorldX, FRubberCurWorldX);
      X2 := Max(FRubberStartWorldX, FRubberCurWorldX);
      Y1 := Min(FRubberStartWorldY, FRubberCurWorldY);
      Y2 := Max(FRubberStartWorldY, FRubberCurWorldY);
      if not (ssCtrl in Shift) then
        ClearSelection;
      Cnt := 0;
      for I := 0 to FNodes.Count - 1 do
      begin
        N := TFlowNode(FNodes[I]);
        if (N.X < X2) and (N.X + NODE_W > X1) and
           (N.Y < Y2) and (N.Y + NODE_H > Y1) then
        begin
          N.Selected := True;
          Inc(Cnt);
        end;
      end;
      FSelectedEdge := nil;
      FSelectedNode := SingleSelected;
      UpdateInspector;
      UpdateStatusBar;
      LogMsg(Format('框选：%d 个节点', [SelectedCount]));
    end;
    FMouseMode := mmNone;
    FDragMoved := False;
    CanvasBox.Invalidate;
    Exit;
  end;

  if FMouseMode = mmConnect then
  begin
    Src := FConnectSource;
    Tgt := FConnectTarget;
    FConnectSource := nil;
    FConnectTarget := nil;
    FMouseMode := mmNone;
    if (Src <> nil) and (Tgt <> nil) then
      AddEdgeInternal(Src, Tgt, True)
    else if Src <> nil then
      LogMsg('已取消连线');
    CanvasBox.Invalidate;
    Exit;
  end;
end;

procedure TForm1.CanvasBoxMouseWheelDown(Sender: TObject; Shift: TShiftState;
  MousePos: TPoint; var Handled: Boolean);
var
  P: TPoint;
begin
  P := CanvasBox.ScreenToClient(Mouse.CursorPos);
  ZoomAt(1.0 / 1.1, P.X, P.Y);
  Handled := True;
end;

procedure TForm1.CanvasBoxMouseWheelUp(Sender: TObject; Shift: TShiftState;
  MousePos: TPoint; var Handled: Boolean);
var
  P: TPoint;
begin
  P := CanvasBox.ScreenToClient(Mouse.CursorPos);
  ZoomAt(1.1, P.X, P.Y);
  Handled := True;
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    CancelModes;
    CanvasBox.Invalidate;
    Key := 0;
    Exit;
  end;
  if (Key = VK_DELETE) then
  begin
    if (ActiveControl = EditSearch) or (ActiveControl = ValueListEditor1) then
      Exit;
    DeleteSelection;
    Key := 0;
    Exit;
  end;
  if ssCtrl in Shift then
  begin
    if Key = Ord('Z') then
    begin
      if BtnUndo.Enabled then BtnUndoClick(nil);
      Key := 0;
    end
    else if Key = Ord('Y') then
    begin
      if BtnRedo.Enabled then BtnRedoClick(nil);
      Key := 0;
    end;
  end;
end;

procedure TForm1.BtnUndoClick(Sender: TObject);
begin
  if FSnapIndex <= 0 then
    Exit;
  Dec(FSnapIndex);
  RestoreSnapshot(FSnapshots[FSnapIndex]);
  LogMsg('撤销：已恢复上一状态');
end;

procedure TForm1.BtnRedoClick(Sender: TObject);
begin
  if (FSnapIndex < 0) or (FSnapIndex >= High(FSnapshots)) then
    Exit;
  Inc(FSnapIndex);
  RestoreSnapshot(FSnapshots[FSnapIndex]);
  LogMsg('重做：已恢复下一状态');
end;

procedure TForm1.BtnDeleteClick(Sender: TObject);
begin
  DeleteSelection;
end;

procedure TForm1.BtnFitClick(Sender: TObject);
begin
  FitView;
  LogMsg(Format('适应画布：缩放 %d%%', [Round(FZoom * 100)]));
  CanvasBox.Invalidate;
end;

procedure TForm1.BtnZoomOutClick(Sender: TObject);
begin
  ZoomAt(1.0 / 1.15, CanvasBox.ClientWidth div 2, CanvasBox.ClientHeight div 2);
end;

procedure TForm1.BtnZoomInClick(Sender: TObject);
begin
  ZoomAt(1.15, CanvasBox.ClientWidth div 2, CanvasBox.ClientHeight div 2);
end;

procedure TForm1.ResetAllStatuses;
var
  I: Integer;
  N: TFlowNode;
begin
  for I := 0 to FNodes.Count - 1 do
  begin
    N := TFlowNode(FNodes[I]);
    N.Status := nsIdle;
    N.Progress := 0;
    N.DurationText := '';
  end;
end;

procedure TForm1.ClearRunRows;
var
  I: Integer;
begin
  for I := 0 to FNodes.Count - 1 do
    TFlowNode(FNodes[I]).RunItem := nil;
  ListViewRun.Items.Clear;
end;

procedure TForm1.EnsureRunItem(N: TFlowNode);
var
  It: TListItem;
begin
  if N = nil then
    Exit;
  if N.RunItem = nil then
  begin
    It := ListViewRun.Items.Add;
    It.Caption := IntToStr(It.Index + 1);
    It.SubItems.Add(N.Title);
    It.SubItems.Add('');
    It.SubItems.Add('');
    N.RunItem := It;
  end;
end;

procedure TForm1.UpdateRunItem(N: TFlowNode);
var
  S: string;
begin
  if N = nil then
    Exit;
  EnsureRunItem(N);
  if N.RunItem = nil then
    Exit;
  N.RunItem.SubItems[0] := N.Title;
  if N.Status = nsRunning then
    S := Format('运行 %d%%', [N.Progress])
  else
    S := StatusTextOf(N.Status, N.Progress);
  N.RunItem.SubItems[1] := S;
  N.RunItem.SubItems[2] := N.DurationText;
end;

procedure TForm1.UpdateRunProgressView;
var
  I, DoneCnt, Total, P: Integer;
  N, Cur: TFlowNode;
begin
  Total := FNodes.Count;
  DoneCnt := 0;
  Cur := nil;
  for I := 0 to FNodes.Count - 1 do
  begin
    N := TFlowNode(FNodes[I]);
    if N.Status = nsSuccess then
      Inc(DoneCnt)
    else if (N.Status = nsRunning) and (Cur = nil) then
      Cur := N;
  end;
  if Total = 0 then
    P := 0
  else if Cur <> nil then
    P := Round(100.0 * (DoneCnt + Cur.Progress / 100.0) / Total)
  else if DoneCnt >= Total then
    P := 100
  else
    P := Round(100.0 * DoneCnt / Total);
  ProgressBar1.Position := EnsureRange(P, 0, 100);
  if Cur <> nil then
    LabelRunSummary.Caption := Format('● 运行中 · %d / %d 步 · 当前：%s', [DoneCnt, Total, Cur.Title])
  else if (Total > 0) and (DoneCnt >= Total) then
    LabelRunSummary.Caption := Format('● 完成 · %d / %d 步', [DoneCnt, Total])
  else
    LabelRunSummary.Caption := Format('○ 空闲 · %d / %d 步', [DoneCnt, Total]);
end;

procedure TForm1.BtnRunClick(Sender: TObject);
begin
  StartRun;
end;

procedure TForm1.StartRun;
begin
  if FNodes.Count = 0 then
    Exit;
  TimerRun.Enabled := False;
  ResetAllStatuses;
  ClearRunRows;
  MemoLog.Lines.Clear;
  FRunActive := True;
  FRunPaused := False;
  FRunIndex := 0;
  FRunElapsed := 0;
  FPhase := 0;
  FRunLabel := '运行中';
  BtnRun.Enabled := False;
  BtnPause.Enabled := True;
  BtnStop.Enabled := True;
  BtnPause.Caption := '暂停';
  BuildRunOrder;
  ProgressBar1.Position := 0;
  LogMsg(Format('▶ 开始运行：内容生产自动化（%d 步）', [FNodes.Count]));
  UpdateRunProgressView;
  UpdateStatusBar;
  CanvasBox.Invalidate;
  TimerRun.Enabled := True;
end;

procedure TForm1.BtnPauseClick(Sender: TObject);
begin
  if not FRunActive then
    Exit;
  FRunPaused := not FRunPaused;
  TimerRun.Enabled := not FRunPaused;
  if FRunPaused then
  begin
    BtnPause.Caption := '继续';
    FRunLabel := '已暂停';
    LogMsg('Ⅱ 已暂停运行');
  end
  else
  begin
    BtnPause.Caption := '暂停';
    FRunLabel := '运行中';
    LogMsg('▶ 继续运行');
  end;
  UpdateStatusBar;
end;

procedure TForm1.BtnStopClick(Sender: TObject);
begin
  StopRun(True);
end;

procedure TForm1.StopRun(LogIt: Boolean);
begin
  TimerRun.Enabled := False;
  FRunActive := False;
  FRunPaused := False;
  FRunIndex := 0;
  FPhase := 0;
  FRunElapsed := 0;
  FRunLabel := '已停止';
  ResetAllStatuses;
  ClearRunRows;
  ProgressBar1.Position := 0;
  BtnRun.Enabled := True;
  BtnPause.Enabled := False;
  BtnStop.Enabled := False;
  BtnPause.Caption := '暂停';
  LabelRunSummary.Caption := Format('○ 已停止 · 0 / %d 步', [FNodes.Count]);
  if LogIt then
    LogMsg('■ 已停止运行');
  UpdateStatusBar;
  CanvasBox.Invalidate;
end;

procedure TForm1.TimerRunTimer(Sender: TObject);
var
  N: TFlowNode;
  Dur: Double;
begin
  if (not FRunActive) or FRunPaused then
    Exit;
  if FRunIndex >= Length(FRunOrder) then
  begin
    FinishRun;
    Exit;
  end;
  N := FRunOrder[FRunIndex];
  if N.Status <> nsRunning then
  begin
    N.Status := nsRunning;
    N.Progress := 0;
    N.DurationText := '';
    EnsureRunItem(N);
    UpdateRunItem(N);
    LogMsg('▶ 运行：' + N.Title);
  end;
  Inc(N.Progress, 16);
  if N.Progress >= 100 then
  begin
    N.Progress := 100;
    N.Status := nsSuccess;
    Dur := 0.4 + (N.Id mod 5) * 0.2;
    FRunElapsed := FRunElapsed + Dur;
    N.DurationText := Format('%.1fs', [Dur]);
    UpdateRunItem(N);
    LogMsg('✔ 完成：' + N.Title + '（' + N.DurationText + '）');
    Inc(FRunIndex);
    FPhase := 0;
    if FRunIndex >= Length(FRunOrder) then
    begin
      UpdateRunProgressView;
      UpdateStatusBar;
      CanvasBox.Invalidate;
      FinishRun;
      Exit;
    end;
  end
  else
    UpdateRunItem(N);
  FPhase := FPhase + 0.09;
  if FPhase > 0.92 then
    FPhase := 0.08;
  UpdateRunProgressView;
  UpdateStatusBar;
  CanvasBox.Invalidate;
end;

procedure TForm1.FinishRun;
begin
  TimerRun.Enabled := False;
  FRunActive := False;
  FRunPaused := False;
  FRunLabel := '完成';
  ProgressBar1.Position := 100;
  BtnRun.Enabled := True;
  BtnPause.Enabled := False;
  BtnStop.Enabled := False;
  BtnPause.Caption := '暂停';
  LabelRunSummary.Caption := Format('● 完成 · %d / %d 步 · 用时 %.1fs',
    [FNodes.Count, FNodes.Count, FRunElapsed]);
  LogMsg(Format('✔ 运行完成：共 %d 步，用时 %.1fs', [FNodes.Count, FRunElapsed]));
  UpdateStatusBar;
  CanvasBox.Invalidate;
end;

procedure TForm1.Timer1Timer(Sender: TObject);
begin
  Timer1.Enabled := False;
  if FLoaded then
  begin
    FitView;
    ApplyDemoState;
    UpdateAll;
  end;
end;

procedure TForm1.SetupRunningDemo;
var
  N: TFlowNode;
begin
  TimerRun.Enabled := False;
  FRunActive := False;
  FRunPaused := False;
  ResetAllStatuses;
  ClearRunRows;
  MemoLog.Lines.Clear;
  FRunLabel := '运行中';
  FRunElapsed := 0;
  BtnRun.Enabled := True;
  BtnPause.Enabled := True;
  BtnStop.Enabled := True;
  BtnPause.Caption := '暂停';
  BuildRunOrder;

  N := FindNodeByTitle('手动触发');
  if N <> nil then
  begin
    N.Status := nsSuccess; N.Progress := 100; N.DurationText := '0.4s';
    EnsureRunItem(N); UpdateRunItem(N);
  end;
  N := FindNodeByTitle('HTTP 请求');
  if N <> nil then
  begin
    N.Status := nsSuccess; N.Progress := 100; N.DurationText := '0.7s';
    EnsureRunItem(N); UpdateRunItem(N);
  end;
  N := FindNodeByTitle('LLM 摘要');
  if N <> nil then
  begin
    N.Status := nsRunning; N.Progress := 62; N.DurationText := '';
    EnsureRunItem(N); UpdateRunItem(N);
  end;
  FPhase := 0.55;
  LogMsg('▶ 开始运行：内容生产自动化（7 步）');
  LogMsg('▶ 运行：手动触发');
  LogMsg('✔ 完成：手动触发（0.4s）');
  LogMsg('▶ 运行：HTTP 请求');
  LogMsg('✔ 完成：HTTP 请求（0.7s）');
  LogMsg('▶ 运行：LLM 摘要（62%）');
  UpdateRunProgressView;
  UpdateStatusBar;
end;

procedure TForm1.SetupCompletedDemo;
var
  I: Integer;
  N: TFlowNode;
  Durs: array[0..7] of Double = (0.4, 0.7, 1.2, 0.3, 0.5, 0.8, 0.4, 0.3);
  Sum: Double;
begin
  TimerRun.Enabled := False;
  FRunActive := False;
  FRunPaused := False;
  ResetAllStatuses;
  ClearRunRows;
  MemoLog.Lines.Clear;
  FRunLabel := '完成';
  BtnRun.Enabled := True;
  BtnPause.Enabled := False;
  BtnStop.Enabled := False;
  BtnPause.Caption := '暂停';
  BuildRunOrder;
  Sum := 0;
  for I := 0 to High(FRunOrder) do
  begin
    N := FRunOrder[I];
    N.Status := nsSuccess;
    N.Progress := 100;
    N.DurationText := Format('%.1fs', [Durs[I mod 8]]);
    Sum := Sum + Durs[I mod 8];
    EnsureRunItem(N);
    UpdateRunItem(N);
  end;
  FRunElapsed := Sum;
  ProgressBar1.Position := 100;
  LogMsg('▶ 开始运行：内容生产自动化（7 步）');
  LogMsg('✔ 完成：条件分支（0.3s）');
  LogMsg('▶ 运行：排版输出');
  LogMsg('✔ 完成：排版输出（0.5s）');
  LogMsg('▶ 运行：生成配图');
  LogMsg('✔ 完成：生成配图（0.8s）');
  LogMsg('▶ 运行：发布站点');
  LogMsg('✔ 完成：发布站点（0.4s）');
  LogMsg(Format('✔ 运行完成：共 %d 步，用时 %.1fs', [FNodes.Count, Sum]));
  LabelRunSummary.Caption := Format('● 完成 · %d / %d 步 · 用时 %.1fs',
    [FNodes.Count, FNodes.Count, Sum]);
  UpdateStatusBar;
end;

procedure TForm1.ApplyDemoState;
var
  N, N2, NNew: TFlowNode;
begin
  case FState of
    2:
      begin
        N := FindNodeByTitle('条件分支');
        CenterOnNode(N, 1.25);
        SelectSingleNode(N);
        LogMsg('画布缩放 125%，聚焦节点「条件分支」');
      end;
    3:
      begin
        SetupRunningDemo;
        N := FindNodeByTitle('LLM 摘要');
        SelectSingleNode(N);
      end;
    4:
      begin
        SetupCompletedDemo;
        N := FindNodeByTitle('发布站点');
        SelectSingleNode(N);
      end;
    5:
      begin
        EditSearch.Text := '通知';
        NNew := AddNodeByToolName('发送通知', 940, 190);
        N := FindNodeByTitle('发布站点');
        if (N <> nil) and (NNew <> nil) then
          AddEdgeInternal(N, NNew, True);
        FitView;
        SelectSingleNode(NNew);
        LogMsg(Format('画布已适应：%d 节点 / %d 连线（新增「发送通知」）',
          [FNodes.Count, FEdges.Count]));
      end;
    6:
      begin
        EditSearch.Text := '';
        FitView;
        ClearSelection;
        N := FindNodeByTitle('HTTP 请求');
        N2 := FindNodeByTitle('LLM 摘要');
        if N <> nil then N.Selected := True;
        if N2 <> nil then N2.Selected := True;
        FSelectedNode := SingleSelected;
        UpdateInspector;
        UpdateStatusBar;
        LogMsg('多选演示：已选 HTTP 请求 / LLM 摘要（2 个节点）');
      end;
  else
    begin
      N := FindNodeByTitle('LLM 摘要');
      SelectSingleNode(N);
      LogMsg('已加载示例：内容生产自动化（7 节点 / 8 连线）');
      LogMsg('选择节点「LLM 摘要」，右侧参数检查器同步');
    end;
  end;
  UpdateRunProgressView;
  if FState = 4 then
    LabelRunSummary.Caption := Format('● 完成 · %d / %d 步 · 用时 %.1fs',
      [FNodes.Count, FNodes.Count, FRunElapsed])
  else if FState = 5 then
    LabelRunSummary.Caption := Format('○ 空闲 · 0 / %d 步', [FNodes.Count]);
  UpdateAll;
end;

{ ---------------- Drawing ---------------- }

procedure TForm1.DrawEdges(C: TCanvas);
var
  I, J: Integer;
  E: TFlowEdge;
  P0, P1, P2, P3, A, B, Pt: TPointD;
  DX, Len, Size, Half: Double;
  Pts: array of TPoint;
  Col: TColor;
  PenW: Integer;
  Executed, Sel: Boolean;
  IsActive: Boolean;
  Q1, Q2: TPoint;
begin
  for I := 0 to FEdges.Count - 1 do
  begin
    E := TFlowEdge(FEdges[I]);
    P0.X := WorldToScreenX(E.Source.X + NODE_W);
    P0.Y := WorldToScreenY(E.Source.Y + NODE_H / 2);
    P3.X := WorldToScreenX(E.Target.X);
    P3.Y := WorldToScreenY(E.Target.Y + NODE_H / 2);
    DX := Max(48 * FZoom, Abs(P3.X - P0.X) * 0.45);
    P1.X := P0.X + DX; P1.Y := P0.Y;
    P2.X := P3.X - DX; P2.Y := P3.Y;

    IsActive := E.Target.Status = nsRunning;
    Executed := (E.Source.Status = nsSuccess) and (E.Target.Status = nsSuccess);
    Sel := E.Selected or (FSelectedEdge = E);

    if Sel then
    begin
      Col := RGBToColor(37, 99, 235);
      PenW := 3;
    end
    else if IsActive then
    begin
      Col := RGBToColor(245, 158, 11);
      PenW := 3;
    end
    else if Executed then
    begin
      Col := RGBToColor(99, 102, 241);
      PenW := 2;
    end
    else
    begin
      Col := RGBToColor(148, 163, 184);
      PenW := 2;
    end;

    SetLength(Pts, 25);
    for J := 0 to 24 do
    begin
      Pt := BezierPoint(P0, P1, P2, P3, J / 24.0);
      Pts[J] := Point(Round(Pt.X), Round(Pt.Y));
    end;

    C.Pen.Style := psSolid;
    if IsActive and not Sel then
    begin
      C.Pen.Color := RGBToColor(253, 230, 138);
      C.Pen.Width := 8;
      C.Polyline(Pts);
    end;
    C.Pen.Color := Col;
    C.Pen.Width := PenW;
    C.Polyline(Pts);

    A := BezierPoint(P0, P1, P2, P3, 0.92);
    B := P3;
    DX := B.X - A.X;
    Len := Max(1.0, Sqrt(DX * DX + Sqr(B.Y - A.Y)));
    Size := Max(7.0, 10.0 * FZoom);
    Half := Size * 0.55;
    Q1 := Point(Round(B.X - (DX / Len) * Size - ((B.Y - A.Y) / Len) * Half),
                Round(B.Y - ((B.Y - A.Y) / Len) * Size + (DX / Len) * Half));
    Q2 := Point(Round(B.X - (DX / Len) * Size + ((B.Y - A.Y) / Len) * Half),
                Round(B.Y - ((B.Y - A.Y) / Len) * Size - (DX / Len) * Half));
    C.Brush.Style := bsSolid;
    C.Brush.Color := Col;
    C.Pen.Color := Col;
    C.Pen.Width := 1;
    C.Polygon([Point(Round(B.X), Round(B.Y)), Q1, Q2]);

    if IsActive and not Sel then
    begin
      Pt := BezierPoint(P0, P1, P2, P3, FPhase);
      C.Brush.Color := clWhite;
      C.Pen.Color := RGBToColor(245, 158, 11);
      C.Pen.Width := 2;
      C.Ellipse(Round(Pt.X) - 4, Round(Pt.Y) - 4, Round(Pt.X) + 4, Round(Pt.Y) + 4);
    end;
  end;

  { temporary connection while dragging from an output port }
  if (FConnectSource <> nil) and (FMouseMode = mmConnect) then
  begin
    P0.X := WorldToScreenX(FConnectSource.X + NODE_W);
    P0.Y := WorldToScreenY(FConnectSource.Y + NODE_H / 2);
    if FConnectTarget <> nil then
    begin
      P3.X := WorldToScreenX(FConnectTarget.X);
      P3.Y := WorldToScreenY(FConnectTarget.Y + NODE_H / 2);
    end
    else
    begin
      P3.X := WorldToScreenX(FConnectMouseWorldX);
      P3.Y := WorldToScreenY(FConnectMouseWorldY);
    end;
    DX := Max(40 * FZoom, Abs(P3.X - P0.X) * 0.45);
    P1.X := P0.X + DX; P1.Y := P0.Y;
    P2.X := P3.X - DX; P2.Y := P3.Y;
    if (FConnectTarget <> nil) and PathExists(FConnectTarget, FConnectSource) then
      Col := RGBToColor(220, 38, 38)
    else
      Col := RGBToColor(37, 99, 235);
    C.Pen.Style := psDash;
    C.Pen.Color := Col;
    C.Pen.Width := 2;
    C.Brush.Style := bsClear;
    SetLength(Pts, 20);
    for J := 0 to 19 do
    begin
      Pt := BezierPoint(P0, P1, P2, P3, J / 19.0);
      Pts[J] := Point(Round(Pt.X), Round(Pt.Y));
    end;
    C.Polyline(Pts);
    C.Brush.Color := Col;
    C.Ellipse(Round(P3.X) - 5, Round(P3.Y) - 5, Round(P3.X) + 5, Round(P3.Y) + 5);
    C.Pen.Style := psSolid;
  end;
end;

procedure TForm1.DrawNodeCard(C: TCanvas; N: TFlowNode);
var
  SX, SY, SW, SH, IX, IY, IconS, TX, TY, MW, PR: Integer;
  CardR: TRect;
  BorderCol, TxtCol: TColor;
  BorderW: Integer;
  CardBmp: TFlowNode;
  ProgressW: Integer;
  S: string;
begin
  CardBmp := N;
  SX := WorldToScreenX(CardBmp.X);
  SY := WorldToScreenY(CardBmp.Y);
  SW := Round(NODE_W * FZoom);
  SH := Round(NODE_H * FZoom);
  if (SX > CanvasBox.ClientWidth + 40) or (SY > CanvasBox.ClientHeight + 40) or
     (SX + SW < -40) or (SY + SH < -40) then
    Exit;

  { shadow }
  C.Brush.Style := bsSolid;
  C.Pen.Style := psClear;
  C.Brush.Color := RGBToColor(226, 232, 240);
  C.RoundRect(SX + 3, SY + 4, SX + SW + 3, SY + SH + 4, 10, 10);

  if CardBmp.Selected then
  begin
    BorderCol := RGBToColor(37, 99, 235);
    BorderW := 2;
  end
  else if CardBmp.Status = nsRunning then
  begin
    BorderCol := RGBToColor(245, 158, 11);
    BorderW := 2;
  end
  else
  begin
    BorderCol := RGBToColor(203, 213, 225);
    BorderW := 1;
  end;
  C.Pen.Style := psSolid;
  C.Pen.Color := BorderCol;
  C.Pen.Width := BorderW;
  C.Brush.Color := clWhite;
  C.RoundRect(SX, SY, SX + SW, SY + SH, 10, 10);

  { left accent strip }
  C.Pen.Style := psClear;
  C.Brush.Color := KindColor(CardBmp.Kind);
  C.FillRect(SX + 2, SY + 10, SX + Max(5, Round(6 * FZoom)), SY + SH - 10);

  { icon }
  IconS := Max(20, Round(28 * FZoom));
  IX := SX + Round(9 * FZoom);
  IY := SY + Round(10 * FZoom);
  C.Pen.Style := psClear;
  C.Brush.Color := KindColor(CardBmp.Kind);
  C.RoundRect(IX, IY, IX + IconS, IY + IconS, Max(4, Round(6 * FZoom)), Max(4, Round(6 * FZoom)));
  C.Font.Name := 'Microsoft YaHei';
  C.Font.Height := -Max(12, Round(17 * FZoom));
  C.Font.Style := [fsBold];
  C.Font.Color := clWhite;
  C.Brush.Style := bsClear;
  S := KindGlyph(CardBmp.Kind);
  C.TextOut(IX + (IconS - C.TextWidth(S)) div 2, IY + (IconS - C.TextHeight(S)) div 2, S);

  { title }
  TX := SX + Round(46 * FZoom);
  TY := SY + Round(8 * FZoom);
  MW := SX + SW - Round(6 * FZoom) - TX;
  C.Font.Height := -Max(13, Round(17 * FZoom));
  C.Font.Style := [fsBold];
  C.Font.Color := RGBToColor(15, 23, 42);
  C.TextOut(TX, TY, FitText(C, CardBmp.Title, MW));

  { tool type }
  TY := SY + Round(31 * FZoom);
  C.Font.Height := -Max(11, Round(13 * FZoom));
  C.Font.Style := [];
  C.Font.Color := RGBToColor(100, 116, 139);
  C.TextOut(TX, TY, FitText(C, CardBmp.ToolType, MW));

  { status dot + text }
  TY := SY + Round(55 * FZoom);
  PR := Max(5, Round(7 * FZoom));
  C.Pen.Style := psClear;
  C.Brush.Color := StatusColor(CardBmp.Status);
  C.Ellipse(TX, TY + Max(2, Round(4 * FZoom)), TX + PR, TY + Max(2, Round(4 * FZoom)) + PR);
  TxtCol := StatusTextColor(CardBmp.Status);
  C.Font.Height := -Max(11, Round(13 * FZoom));
  C.Font.Style := [fsBold];
  C.Font.Color := TxtCol;
  C.Brush.Style := bsClear;
  C.TextOut(TX + PR + 4, TY, FitText(C, StatusTextOf(CardBmp.Status, CardBmp.Progress), MW - PR - 4));

  { duration right aligned }
  if CardBmp.DurationText <> '' then
  begin
    C.Font.Style := [];
    C.Font.Color := RGBToColor(100, 116, 139);
    C.TextOut(SX + SW - Round(8 * FZoom) - C.TextWidth(CardBmp.DurationText), TY, CardBmp.DurationText);
  end;

  { progress bar for running node }
  if CardBmp.Status = nsRunning then
  begin
    IY := SY + SH - Max(7, Round(9 * FZoom));
    IX := TX;
    MW := SX + SW - Round(8 * FZoom) - TX;
    C.Pen.Style := psClear;
    C.Brush.Color := RGBToColor(226, 232, 240);
    C.FillRect(IX, IY, IX + MW, IY + Max(4, Round(5 * FZoom)));
    ProgressW := Round(MW * EnsureRange(CardBmp.Progress, 0, 100) / 100.0);
    C.Brush.Color := RGBToColor(245, 158, 11);
    C.FillRect(IX, IY, IX + ProgressW, IY + Max(4, Round(5 * FZoom)));
  end;

  { ports }
  PR := Max(4, Round(5 * FZoom));
  IY := SY + SH div 2;
  { input port }
  if (FMouseMode = mmConnect) and (FConnectTarget = CardBmp) then
  begin
    C.Brush.Color := RGBToColor(219, 234, 254);
    C.Pen.Color := RGBToColor(37, 99, 235);
    C.Pen.Style := psSolid;
    C.Pen.Width := 2;
    C.Ellipse(SX - PR - 2, IY - PR - 2, SX + PR + 2, IY + PR + 2);
  end
  else
  begin
    C.Brush.Color := clWhite;
    C.Pen.Color := RGBToColor(100, 116, 139);
    C.Pen.Style := psSolid;
    C.Pen.Width := Max(1, Round(2 * FZoom));
    C.Ellipse(SX - PR, IY - PR, SX + PR, IY + PR);
  end;
  { output port }
  C.Brush.Color := clWhite;
  C.Pen.Color := KindColor(CardBmp.Kind);
  C.Pen.Style := psSolid;
  C.Pen.Width := Max(1, Round(2 * FZoom));
  if FConnectSource = CardBmp then
  begin
    C.Brush.Color := RGBToColor(191, 219, 254);
    C.Ellipse(SX + SW - PR - 2, IY - PR - 2, SX + SW + PR + 2, IY + PR + 2);
  end
  else
    C.Ellipse(SX + SW - PR, IY - PR, SX + SW + PR, IY + PR);
end;

procedure TForm1.DrawNodes(C: TCanvas);
var
  I: Integer;
begin
  for I := 0 to FNodes.Count - 1 do
    DrawNodeCard(C, TFlowNode(FNodes[I]));
end;

procedure TForm1.DrawMinimap(C: TCanvas; W, H: Integer);
var
  MR: TRect;
  OX, OY, SC: Double;
  I, J: Integer;
  N: TFlowNode;
  E: TFlowEdge;
  TX, TY, TW, TH, PX, PY: Integer;
  WX1, WY1, WX2, WY2: Double;
  R: TRect;
  Tmp: TRect;
begin
  GetMinimapTransform(MR, OX, OY, SC);
  C.Pen.Style := psSolid;
  C.Pen.Color := RGBToColor(203, 213, 225);
  C.Pen.Width := 1;
  C.Brush.Style := bsSolid;
  C.Brush.Color := clWhite;
  C.RoundRect(MR.Left, MR.Top, MR.Right, MR.Bottom, 8, 8);

  C.Font.Name := 'Microsoft YaHei';
  C.Font.Height := -11;
  C.Font.Style := [];
  C.Font.Color := RGBToColor(148, 163, 184);
  C.Brush.Style := bsClear;
  C.TextOut(MR.Left + 7, MR.Top + 4, 'MINIMAP');

  C.Pen.Color := RGBToColor(203, 213, 225);
  for I := 0 to FEdges.Count - 1 do
  begin
    E := TFlowEdge(FEdges[I]);
    C.MoveTo(Round(OX + (E.Source.X + NODE_W / 2) * SC), Round(OY + (E.Source.Y + NODE_H / 2) * SC));
    C.LineTo(Round(OX + (E.Target.X + NODE_W / 2) * SC), Round(OY + (E.Target.Y + NODE_H / 2) * SC));
  end;

  for I := 0 to FNodes.Count - 1 do
  begin
    N := TFlowNode(FNodes[I]);
    TX := Round(OX + N.X * SC);
    TY := Round(OY + N.Y * SC);
    TW := Max(3, Round(NODE_W * SC));
    TH := Max(2, Round(NODE_H * SC));
    if N.Selected then
      C.Brush.Color := RGBToColor(37, 99, 235)
    else
      C.Brush.Color := KindColor(N.Kind);
    C.Pen.Style := psClear;
    C.FillRect(TX, TY, TX + TW, TY + TH);
  end;

  WX1 := ScreenToWorldX(0);
  WY1 := ScreenToWorldY(0);
  WX2 := ScreenToWorldX(W);
  WY2 := ScreenToWorldY(H);
  R.Left := EnsureRange(Round(OX + WX1 * SC), MR.Left + 2, MR.Right - 2);
  R.Top := EnsureRange(Round(OY + WY1 * SC), MR.Top + 2, MR.Bottom - 2);
  R.Right := EnsureRange(Round(OX + WX2 * SC), MR.Left + 2, MR.Right - 2);
  R.Bottom := EnsureRange(Round(OY + WY2 * SC), MR.Top + 2, MR.Bottom - 2);
  if (R.Right > R.Left) and (R.Bottom > R.Top) then
  begin
    if IntersectRect(Tmp, R, MR) then
    begin
      C.Pen.Style := psSolid;
      C.Pen.Color := RGBToColor(37, 99, 235);
      C.Pen.Width := 2;
      C.Brush.Style := bsClear;
      C.Rectangle(Tmp);
    end;
  end;
  C.Pen.Width := 1;
end;

procedure TForm1.DrawCanvas(ACanvas: TCanvas; W, H: Integer);
var
  X, Y, SX, SY, TX, TY, TW, TH, I: Integer;
  Step: Double;
  WorldL, WorldT, WorldR, WorldB: Double;
  N: TFlowNode;
  X1, Y1, X2, Y2: Integer;
  SelectedNodes: Integer;
  Found: Boolean;
  R, BR: TRect;
  HintTxt: string;
begin
  { background }
  ACANVAS.Brush.Style := bsSolid;
  ACANVAS.Brush.Color := RGBToColor(248, 250, 252);
  ACANVAS.Pen.Style := psClear;
  ACANVAS.FillRect(0, 0, W, H);

  { dot grid }
  Step := 24.0;
  ACANVAS.Brush.Color := RGBToColor(203, 213, 225);
  WorldL := ScreenToWorldX(0);
  WorldT := ScreenToWorldY(0);
  WorldR := ScreenToWorldX(W);
  WorldB := ScreenToWorldY(H);
  X := Trunc(Floor(WorldL / Step)) * Round(Step);
  while X <= WorldR + Step do
  begin
    Y := Trunc(Floor(WorldT / Step)) * Round(Step);
    while Y <= WorldB + Step do
    begin
      SX := WorldToScreenX(X);
      SY := WorldToScreenY(Y);
      if (SX >= 0) and (SX < W) and (SY >= 0) and (SY < H) then
        ACANVAS.FillRect(SX, SY, SX + 1, SY + 1);
      Y := Y + 24;
    end;
    X := X + 24;
  end;

  DrawEdges(ACANVAS);
  DrawNodes(ACANVAS);

  { multi-selection bounding box }
  SelectedNodes := SelectedCount;
  if SelectedNodes > 1 then
  begin
    Found := False;
    X1 := 0; Y1 := 0; X2 := 0; Y2 := 0;
    for I := 0 to FNodes.Count - 1 do
    begin
      N := TFlowNode(FNodes[I]);
      if N.Selected then
      begin
        TX := WorldToScreenX(N.X);
        TY := WorldToScreenY(N.Y);
        TW := TX + Round(NODE_W * FZoom);
        TH := TY + Round(NODE_H * FZoom);
        if not Found then
        begin
          X1 := TX; Y1 := TY; X2 := TW; Y2 := TH; Found := True;
        end
        else
        begin
          if TX < X1 then X1 := TX;
          if TY < Y1 then Y1 := TY;
          if TW > X2 then X2 := TW;
          if TH > Y2 then Y2 := TH;
        end;
      end;
    end;
    if Found then
    begin
      BR := Rect(X1, Y1, X2, Y2);
      InflateRect(BR, 6, 6);
      ACANVAS.Pen.Style := psDash;
      ACANVAS.Pen.Color := RGBToColor(37, 99, 235);
      ACANVAS.Pen.Width := 2;
      ACANVAS.Brush.Style := bsClear;
      ACANVAS.Rectangle(BR);
    end;
  end;

  { rubber band }
  if (FMouseMode = mmRubber) and FDragMoved then
  begin
    X1 := WorldToScreenX(Min(FRubberStartWorldX, FRubberCurWorldX));
    Y1 := WorldToScreenY(Min(FRubberStartWorldY, FRubberCurWorldY));
    X2 := WorldToScreenX(Max(FRubberStartWorldX, FRubberCurWorldX));
    Y2 := WorldToScreenY(Max(FRubberStartWorldY, FRubberCurWorldY));
    ACANVAS.Pen.Style := psDash;
    ACANVAS.Pen.Color := RGBToColor(37, 99, 235);
    ACANVAS.Pen.Width := 2;
    ACANVAS.Brush.Style := bsClear;
    ACANVAS.Rectangle(X1, Y1, X2, Y2);
  end;

  { drop preview }
  if FDropPreview then
  begin
    X1 := WorldToScreenX(FDropWorldX);
    Y1 := WorldToScreenY(FDropWorldY);
    X2 := X1 + Round(NODE_W * FZoom);
    Y2 := Y1 + Round(NODE_H * FZoom);
    ACANVAS.Pen.Style := psDash;
    ACANVAS.Pen.Color := RGBToColor(37, 99, 235);
    ACANVAS.Pen.Width := 2;
    ACANVAS.Brush.Style := bsSolid;
    ACANVAS.Brush.Color := RGBToColor(239, 246, 255);
    ACANVAS.RoundRect(X1, Y1, X2, Y2, 10, 10);
    ACANVAS.Font.Name := 'Microsoft YaHei';
    ACANVAS.Font.Height := -15;
    ACANVAS.Font.Style := [fsBold];
    ACANVAS.Font.Color := RGBToColor(37, 99, 235);
    ACANVAS.Brush.Style := bsClear;
    if (FDragToolIndex >= 0) and (FDragToolIndex <= High(FTools)) then
      HintTxt := '松开放置：' + FTools[FDragToolIndex].Name
    else
      HintTxt := '松开放置节点';
    ACANVAS.TextOut(X1 + (X2 - X1 - ACANVAS.TextWidth(HintTxt)) div 2,
                   Y1 + (Y2 - Y1 - ACANVAS.TextHeight(HintTxt)) div 2, HintTxt);
  end;

  ACANVAS.Pen.Style := psSolid;

  { top-left workflow chip }
  R := Rect(14, 12, 256, 42);
  ACANVAS.Pen.Style := psSolid;
  ACANVAS.Pen.Color := RGBToColor(226, 232, 240);
  ACANVAS.Pen.Width := 1;
  ACANVAS.Brush.Style := bsSolid;
  ACANVAS.Brush.Color := clWhite;
  ACANVAS.RoundRect(R.Left, R.Top, R.Right, R.Bottom, 10, 10);
  ACANVAS.Brush.Style := bsSolid;
  ACANVAS.Brush.Color := RGBToColor(37, 99, 235);
  ACANVAS.Pen.Style := psClear;
  ACANVAS.Ellipse(R.Left + 12, R.Top + 11, R.Left + 20, R.Top + 19);
  ACANVAS.Font.Name := 'Microsoft YaHei';
  ACANVAS.Font.Height := -14;
  ACANVAS.Font.Style := [fsBold];
  ACANVAS.Font.Color := RGBToColor(15, 23, 42);
  ACANVAS.Brush.Style := bsClear;
  ACANVAS.TextOut(R.Left + 28, R.Top + 8, '内容生产自动化 · 节点画布');

  DrawMinimap(ACANVAS, W, H);

  { bottom-left hint }
  ACANVAS.Font.Name := 'Microsoft YaHei';
  ACANVAS.Font.Height := -13;
  ACANVAS.Font.Style := [];
  ACANVAS.Font.Color := RGBToColor(100, 116, 139);
  ACANVAS.Brush.Style := bsClear;
  ACANVAS.TextOut(14, H - 26,
    '拖入工具 · 滚轮缩放 · 中键平移 · 空白框选 · 拖右侧端口连线 · Del 删除');
  ACANVAS.Pen.Style := psSolid;
  ACANVAS.Pen.Width := 1;
end;

procedure TForm1.CanvasBoxPaint(Sender: TObject);
var
  W, H: Integer;
begin
  W := CanvasBox.ClientWidth;
  H := CanvasBox.ClientHeight;
  if (W <= 0) or (H <= 0) then
    Exit;
  if (FBuffer.Width <> W) or (FBuffer.Height <> H) then
    FBuffer.SetSize(W, H);
  DrawCanvas(FBuffer.Canvas, W, H);
  CanvasBox.Canvas.Draw(0, 0, FBuffer);
end;

end.
