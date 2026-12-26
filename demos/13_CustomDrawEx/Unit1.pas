unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Forms, Controls, Graphics, Dialogs, ComCtrls,
  StdCtrls, ExtCtrls, LCLType;

type
  TTaskStatus = (tsQueued, tsRunning, tsDone, tsFailed);

  TTaskRec = record
    Title: string;
    Owner: string;
    Progress: Integer;
    Status: TTaskStatus;
  end;

  TMetricRec = record
    Title: string;
    Value: string;
    SubText: string;
    Color: TColor;
  end;

  TForm1 = class(TForm)
    LabelList: TLabel;
    LabelMetrics: TLabel;
    ListView1: TListView;
    ListBoxMetrics: TListBox;
    LabelFilter: TLabel;
    ComboBoxFilter: TComboBox;
    BtnRefresh: TButton;
    LabelStats: TLabel;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure ListView1DrawItem(Sender: TCustomListView; AItem: TListItem;
      ARect: TRect; AState: TOwnerDrawState);
    procedure ListBoxMetricsDrawItem(Control: TWinControl; Index: Integer;
      ARect: TRect; State: TOwnerDrawState);
    procedure BtnRefreshClick(Sender: TObject);
    procedure ComboBoxFilterChange(Sender: TObject);
  private
    FReady: Boolean;
    FState: Integer;
    FFilter: Integer;
    FTasks: array of TTaskRec;
    FMetrics: array of TMetricRec;
    procedure InitTasks;
    procedure SimulateRefresh;
    procedure BuildMetrics;
    procedure PopulateList;
    procedure PopulateMetrics;
    procedure ApplyState(AState: Integer);
    function SelectedState: Integer;
    function VisibleTaskIndex(AListIndex: Integer): Integer;
    function CountByStatus(AStatus: TTaskStatus): Integer;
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

function StatusText(AStatus: TTaskStatus): string;
begin
  case AStatus of
    tsQueued: Result := '排队';
    tsRunning: Result := '运行中';
    tsDone: Result := '已完成';
    tsFailed: Result := '失败';
  end;
end;

function StatusColor(AStatus: TTaskStatus): TColor;
begin
  case AStatus of
    tsQueued: Result := RGBToColor(120, 128, 142);
    tsRunning: Result := RGBToColor(38, 112, 204);
    tsDone: Result := RGBToColor(38, 150, 84);
    tsFailed: Result := RGBToColor(204, 62, 62);
  end;
end;

function StatusRowColor(AStatus: TTaskStatus): TColor;
begin
  case AStatus of
    tsQueued: Result := RGBToColor(244, 245, 248);
    tsRunning: Result := RGBToColor(232, 242, 254);
    tsDone: Result := RGBToColor(234, 247, 238);
    tsFailed: Result := RGBToColor(253, 236, 236);
  end;
end;

procedure DrawCellText(ACanvas: TCanvas; const ARect: TRect;
  const AText: string; AColor: TColor; ABold: Boolean;
  AAlign: TAlignment = taLeftJustify);
var
  R: TRect;
  Style: TTextStyle;
begin
  R := ARect;
  InflateRect(R, -8, -2);
  Style := ACanvas.TextStyle;
  Style.Alignment := AAlign;
  Style.Layout := tlCenter;
  Style.SingleLine := True;
  Style.Clipping := True;
  Style.EndEllipsis := True;
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Color := AColor;
  if ABold then ACanvas.Font.Style := [fsBold]
  else ACanvas.Font.Style := [];
  ACanvas.TextRect(R, R.Left, R.Top, AText, Style);
end;

procedure TForm1.InitTasks;
begin
  SetLength(FTasks, 6);
  FTasks[0].Title := '模型评估与基准测试';
  FTasks[0].Owner := '张工';
  FTasks[0].Progress := 35;
  FTasks[0].Status := tsRunning;

  FTasks[1].Title := '语料清洗流水线';
  FTasks[1].Owner := '李工';
  FTasks[1].Progress := 100;
  FTasks[1].Status := tsDone;

  FTasks[2].Title := '知识库索引重建';
  FTasks[2].Owner := '王工';
  FTasks[2].Progress := 8;
  FTasks[2].Status := tsQueued;

  FTasks[3].Title := '语音合成音色校准';
  FTasks[3].Owner := '赵工';
  FTasks[3].Progress := 62;
  FTasks[3].Status := tsRunning;

  FTasks[4].Title := '客户端安装包签名';
  FTasks[4].Owner := '张工';
  FTasks[4].Progress := 0;
  FTasks[4].Status := tsFailed;

  FTasks[5].Title := '发布说明与截图归档';
  FTasks[5].Owner := '陈工';
  FTasks[5].Progress := 88;
  FTasks[5].Status := tsDone;
end;

procedure TForm1.SimulateRefresh;
var
  i: Integer;
begin
  for i := 0 to High(FTasks) do
  begin
    case FTasks[i].Status of
      tsQueued:
        begin
          FTasks[i].Status := tsRunning;
          FTasks[i].Progress := 15;
        end;
      tsRunning:
        begin
          Inc(FTasks[i].Progress, 20);
          if FTasks[i].Progress >= 100 then
          begin
            FTasks[i].Progress := 100;
            FTasks[i].Status := tsDone;
          end;
        end;
      tsDone:
        FTasks[i].Progress := 100;
      tsFailed:
        begin
          FTasks[i].Progress := 0;
          FTasks[i].Status := tsFailed;
        end;
    end;
  end;
end;

function TForm1.CountByStatus(AStatus: TTaskStatus): Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to High(FTasks) do
    if FTasks[i].Status = AStatus then Inc(Result);
end;

procedure TForm1.BuildMetrics;
var
  i, TotalProgress, Avg: Integer;
begin
  SetLength(FMetrics, 5);
  TotalProgress := 0;
  for i := 0 to High(FTasks) do
    Inc(TotalProgress, FTasks[i].Progress);
  if Length(FTasks) > 0 then Avg := Round(TotalProgress / Length(FTasks))
  else Avg := 0;

  FMetrics[0].Title := '任务总数';
  FMetrics[0].Value := IntToStr(Length(FTasks));
  FMetrics[0].SubText := '全部任务队列';
  FMetrics[0].Color := RGBToColor(100, 110, 128);

  FMetrics[1].Title := '运行中';
  FMetrics[1].Value := IntToStr(CountByStatus(tsRunning));
  FMetrics[1].SubText := '正在执行的任务';
  FMetrics[1].Color := RGBToColor(38, 112, 204);

  FMetrics[2].Title := '已完成';
  FMetrics[2].Value := IntToStr(CountByStatus(tsDone));
  FMetrics[2].SubText := '进度达到 100%';
  FMetrics[2].Color := RGBToColor(38, 150, 84);

  FMetrics[3].Title := '失败';
  FMetrics[3].Value := IntToStr(CountByStatus(tsFailed));
  FMetrics[3].SubText := '需要人工处理';
  FMetrics[3].Color := RGBToColor(204, 62, 62);

  FMetrics[4].Title := '平均进度';
  FMetrics[4].Value := IntToStr(Avg) + '%';
  FMetrics[4].SubText := '全部任务进度均值';
  FMetrics[4].Color := RGBToColor(112, 82, 178);
end;

function TForm1.VisibleTaskIndex(AListIndex: Integer): Integer;
var
  i, n: Integer;
  WantStatus: TTaskStatus;
  MatchAll: Boolean;
begin
  Result := -1;
  MatchAll := FFilter = 0;
  case FFilter of
    1: WantStatus := tsRunning;
    2: WantStatus := tsDone;
    3: WantStatus := tsFailed;
  else
    WantStatus := tsQueued;
  end;
  n := 0;
  for i := 0 to High(FTasks) do
  begin
    if MatchAll or (FTasks[i].Status = WantStatus) then
    begin
      if n = AListIndex then
        Exit(i);
      Inc(n);
    end;
  end;
end;

procedure TForm1.PopulateList;
var
  i, idx: Integer;
  Item: TListItem;
begin
  ListView1.Items.BeginUpdate;
  try
    ListView1.Items.Clear;
    for i := 0 to ListView1.Items.Count - 1 do ;
    for i := 0 to High(FTasks) do
    begin
      if (FFilter = 0) or
         ((FFilter = 1) and (FTasks[i].Status = tsRunning)) or
         ((FFilter = 2) and (FTasks[i].Status = tsDone)) or
         ((FFilter = 3) and (FTasks[i].Status = tsFailed)) then
      begin
        idx := i;
        Item := ListView1.Items.Add;
        Item.Caption := FTasks[idx].Title;
        Item.SubItems.Add(IntToStr(FTasks[idx].Progress) + '%');
        Item.SubItems.Add(StatusText(FTasks[idx].Status));
        Item.SubItems.Add(FTasks[idx].Owner);
        Item.Data := TObject(PtrInt(idx));
      end;
    end;
  finally
    ListView1.Items.EndUpdate;
  end;
end;

procedure TForm1.PopulateMetrics;
var
  i: Integer;
begin
  BuildMetrics;
  ListBoxMetrics.Items.BeginUpdate;
  try
    ListBoxMetrics.Items.Clear;
    for i := 0 to High(FMetrics) do
      ListBoxMetrics.Items.Add(FMetrics[i].Title);
  finally
    ListBoxMetrics.Items.EndUpdate;
  end;
  ListBoxMetrics.Invalidate;
end;

procedure TForm1.ListView1DrawItem(Sender: TCustomListView;
  AItem: TListItem; ARect: TRect; AState: TOwnerDrawState);
var
  C: TCanvas;
  Task: TTaskRec;
  Idx, Col, X, ColW: Integer;
  R, BarR, FillR, DotR: TRect;
  Selected: Boolean;
  StatusClr: TColor;
begin
  if (AItem = nil) then Exit;
  Idx := PtrInt(AItem.Data);
  if (Idx < 0) or (Idx > High(FTasks)) then Exit;
  Task := FTasks[Idx];
  C := Sender.Canvas;
  Selected := odSelected in AState;
  StatusClr := StatusColor(Task.Status);

  C.Brush.Style := bsSolid;
  if Selected then
    C.Brush.Color := RGBToColor(212, 232, 252)
  else
    C.Brush.Color := StatusRowColor(Task.Status);
  C.FillRect(ARect);

  if Selected then
  begin
    C.Brush.Color := RGBToColor(38, 112, 204);
    C.FillRect(ARect.Left, ARect.Top, ARect.Left + 4, ARect.Bottom);
  end;

  C.Pen.Color := RGBToColor(220, 226, 234);
  C.Line(ARect.Left, ARect.Bottom - 1, ARect.Right, ARect.Bottom - 1);

  X := ARect.Left + 1;
  for Col := 0 to ListView1.Columns.Count - 1 do
  begin
    ColW := ListView1.Columns[Col].Width;
    R := Rect(X, ARect.Top, X + ColW, ARect.Bottom);
    case Col of
      0:
        DrawCellText(C, R, Task.Title, RGBToColor(34, 42, 54), True);
      1:
        begin
          BarR := Rect(R.Left + 10, ARect.Top + 16,
            R.Right - 12, ARect.Bottom - 16);
          if BarR.Right <= BarR.Left then
            BarR.Right := BarR.Left + 20;
          C.Brush.Style := bsSolid;
          C.Brush.Color := RGBToColor(224, 229, 238);
          C.FillRect(BarR);
          FillR := Rect(BarR.Left, BarR.Top,
            BarR.Left + Round((BarR.Right - BarR.Left) * Task.Progress / 100),
            BarR.Bottom);
          if FillR.Right > FillR.Left then
          begin
            C.Brush.Color := StatusClr;
            C.FillRect(FillR);
          end;
          C.Brush.Style := bsClear;
          C.Pen.Color := RGBToColor(190, 198, 212);
          C.Rectangle(BarR);
          DrawCellText(C, R, IntToStr(Task.Progress) + '%',
            RGBToColor(34, 42, 54), True, taCenter);
        end;
      2:
        begin
          C.Brush.Style := bsSolid;
          C.Brush.Color := StatusClr;
          C.Pen.Color := StatusClr;
          DotR := Rect(R.Left + 8, ARect.Top + 10,
            R.Left + 20, ARect.Top + 22);
          C.Ellipse(DotR);
          DrawCellText(C, Rect(R.Left + 22, R.Top, R.Right, R.Bottom),
            StatusText(Task.Status), StatusClr, True);
        end;
      3:
        DrawCellText(C, R, Task.Owner, RGBToColor(80, 90, 106), False);
    end;
    Inc(X, ColW);
  end;

  if Sender.Focused and Selected then
  begin
    C.Brush.Style := bsClear;
    C.Pen.Color := RGBToColor(38, 112, 204);
    C.Rectangle(ARect.Left + 1, ARect.Top + 1, ARect.Right - 1, ARect.Bottom - 1);
  end;
end;

procedure TForm1.ListBoxMetricsDrawItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  M: TMetricRec;
  Selected: Boolean;
  TitleR, ValueR, SubR: TRect;
begin
  if (Index < 0) or (Index > High(FMetrics)) then Exit;
  M := FMetrics[Index];
  C := (Control as TListBox).Canvas;
  Selected := odSelected in State;
  C.Brush.Style := bsSolid;
  if Selected then
    C.Brush.Color := RGBToColor(212, 232, 252)
  else
    C.Brush.Color := clWhite;
  C.FillRect(ARect);
  C.Brush.Color := M.Color;
  C.FillRect(ARect.Left, ARect.Top + 8, ARect.Left + 6, ARect.Bottom - 8);
  C.Pen.Color := RGBToColor(228, 232, 240);
  C.Line(ARect.Left, ARect.Bottom - 1, ARect.Right, ARect.Bottom - 1);
  TitleR := Rect(ARect.Left + 18, ARect.Top + 3, ARect.Right - 130, ARect.Top + 27);
  ValueR := Rect(ARect.Right - 132, ARect.Top + 3, ARect.Right - 12, ARect.Top + 31);
  SubR := Rect(ARect.Left + 18, ARect.Top + 26, ARect.Right - 12, ARect.Bottom - 2);
  DrawCellText(C, TitleR, M.Title, RGBToColor(46, 56, 70), True);
  DrawCellText(C, ValueR, M.Value, M.Color, True, taRightJustify);
  DrawCellText(C, SubR, M.SubText, RGBToColor(112, 122, 138), False);
end;

procedure TForm1.BtnRefreshClick(Sender: TObject);
begin
  SimulateRefresh;
  PopulateList;
  PopulateMetrics;
  if FFilter = 0 then
    StatusBar1.Panels[1].Text := '进度已刷新：排队任务进入运行中，完成度增加 20%'
  else
    StatusBar1.Panels[1].Text := '进度已刷新（当前筛选视图已更新）';
end;

procedure TForm1.ComboBoxFilterChange(Sender: TObject);
begin
  if not FReady then Exit;
  FFilter := ComboBoxFilter.ItemIndex;
  if FFilter < 0 then FFilter := 0;
  PopulateList;
  StatusBar1.Panels[1].Text := '筛选：' + ComboBoxFilter.Items[FFilter];
end;

procedure TForm1.ApplyState(AState: Integer);
var
  i: Integer;
begin
  FReady := False;
  try
    if AState = 2 then
    begin
      SimulateRefresh;
      FFilter := 0;
      ComboBoxFilter.ItemIndex := 0;
      PopulateList;
      PopulateMetrics;
      LabelStats.Caption := '状态 2：模拟刷新后（运行中任务进度 +20%，排队任务启动）';
      StatusBar1.Panels[0].Text := 'TListView 自绘：行底色按状态变化，进度条与状态点实时刷新';
      StatusBar1.Panels[1].Text := '状态 2：模拟刷新完成';
    end
    else if AState = 3 then
    begin
      SimulateRefresh;
      FFilter := 1;
      ComboBoxFilter.ItemIndex := 1;
      PopulateList;
      PopulateMetrics;
      if ListView1.Items.Count > 0 then
      begin
        ListView1.Items[0].Selected := True;
        ListView1.Items[0].Focused := True;
      end;
      LabelStats.Caption := '状态 3：筛选“仅运行中”，选中首行（蓝色边框 + 左侧强调条）';
      StatusBar1.Panels[0].Text := 'TListView 自绘：仅显示运行中任务';
      StatusBar1.Panels[1].Text := '状态 3：筛选“仅运行中” + 选中行';
    end
    else
    begin
      FFilter := 0;
      ComboBoxFilter.ItemIndex := 0;
      PopulateList;
      PopulateMetrics;
      LabelStats.Caption := '状态 1：初始任务列表（6 项，含排队/运行中/已完成/失败）';
      StatusBar1.Panels[0].Text := 'TListView OwnerDraw + OnDrawItem / TListBox lbOwnerDrawFixed';
      StatusBar1.Panels[1].Text := '状态 1：初始界面';
    end;
  finally
    FReady := True;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FReady := False;
  FState := 1;
  FFilter := 0;
  ComboBoxFilter.Items.Clear;
  ComboBoxFilter.Items.Add('全部任务');
  ComboBoxFilter.Items.Add('仅运行中');
  ComboBoxFilter.Items.Add('仅已完成');
  ComboBoxFilter.Items.Add('仅失败');
  ComboBoxFilter.ItemIndex := 0;

  while ListView1.Columns.Count < 4 do
    ListView1.Columns.Add;
  ListView1.Columns[0].Caption := '任务名称';
  ListView1.Columns[0].Width := 220;
  ListView1.Columns[1].Caption := '进度';
  ListView1.Columns[1].Width := 190;
  ListView1.Columns[2].Caption := '状态';
  ListView1.Columns[2].Width := 120;
  ListView1.Columns[3].Caption := '负责人';
  ListView1.Columns[3].Width := 140;

  InitTasks;
  FReady := True;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  ApplyState(FState);
end;

end.