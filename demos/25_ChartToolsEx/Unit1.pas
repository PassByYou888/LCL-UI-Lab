unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, ExtCtrls,
  StdCtrls, TAGraph, TASeries, TATools, TACustomSeries, TATypes, TAGeometry, Math;

type
  TForm1 = class(TForm)
    PanelHeader: TPanel;
    LabelTitle: TLabel;
    LabelSub: TLabel;
    PanelLeft: TPanel;
    BtnReset: TButton;
    BtnPeak: TButton;
    BtnToggleMem: TButton;
    BtnExport: TButton;
    BtnClear: TButton;
    LabelTip: TLabel;
    LabelPreviewTitle: TLabel;
    ImagePreview: TImage;
    LabelExportInfo: TLabel;
    LogMemo: TMemo;
    Chart1: TChart;
    ChartToolset1: TChartToolset;
    ClickTool: TDataPointClickTool;
    ZoomDragTool: TZoomDragTool;
    PanDragTool: TPanDragTool;
    HintTool: TDataPointHintTool;
    StatusBar1: TStatusBar;
    Timer1: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
    procedure BtnPeakClick(Sender: TObject);
    procedure BtnToggleMemClick(Sender: TObject);
    procedure BtnExportClick(Sender: TObject);
    procedure BtnClearClick(Sender: TObject);
    procedure ClickToolPointClick(ATool: TChartTool; APoint: TPoint);
    procedure HintToolHint(ATool: TDataPointHintTool; const APoint: TPoint;
      var AHint: String);
  private
    FState: Integer;
    FSeriesCPU: TLineSeries;
    FSeriesMem: TLineSeries;
    FSeriesMark: TLineSeries;
    FLastExport: string;
    procedure Log(const S: string);
    procedure ApplyInitialRanges;
    procedure MarkPoint(ASeries: TChartSeries; AIndex: Integer);
    procedure ApplyDemoState;
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

const
  CPU_DATA: array[0..23] of Integer = (
    32, 28, 35, 44, 58, 63, 71, 78, 69, 65, 60, 55,
    57, 62, 74, 88, 82, 73, 64, 58, 49, 42, 38, 34);
  MEM_DATA: array[0..23] of Integer = (
    48, 49, 50, 52, 55, 57, 60, 63, 64, 63, 62, 61,
    63, 65, 68, 72, 75, 73, 70, 68, 66, 64, 62, 60);

procedure TForm1.Log(const S: string);
begin
  LogMemo.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + S);
  LogMemo.SelStart := Length(LogMemo.Text);
  StatusBar1.Panels[1].Text := S;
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

procedure TForm1.ApplyInitialRanges;
begin
  // 实测：TAChart 的缩放视口应使用 LogicalExtent，而不是 Axis.Range
  Chart1.LogicalExtent := DoubleRect(0, 0, 23, 100);
  Chart1.Invalidate;
end;

procedure TForm1.MarkPoint(ASeries: TChartSeries; AIndex: Integer);
begin
  FSeriesMark.Clear;
  if (ASeries <> nil) and (AIndex >= 0) and (AIndex < ASeries.Count) then
  begin
    FSeriesMark.AddXY(ASeries.XValue[AIndex], ASeries.YValue[AIndex]);
    FSeriesMark.Active := True;
  end
  else
    FSeriesMark.Active := False;
  Chart1.Invalidate;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  i: Integer;
begin
  FState := SelectedState;
  Chart1.Title.Text.Clear;
  Chart1.Title.Text.Add('24 小时资源监控（交互演示数据）');

  Chart1.BottomAxis.Title.Caption := '时间（小时）';
  Chart1.LeftAxis.Title.Caption := '利用率（%）';
  Chart1.BottomAxis.Grid.Color := clSilver;
  Chart1.LeftAxis.Grid.Color := clSilver;

  FSeriesCPU := TLineSeries.Create(Chart1);
  FSeriesCPU.Title := 'CPU 利用率 (%)';
  FSeriesCPU.SeriesColor := clBlue;
  FSeriesCPU.LinePen.Width := 3;
  FSeriesCPU.ShowPoints := True;
  FSeriesCPU.Pointer.Style := psCircle;
  FSeriesCPU.Pointer.Brush.Color := clWhite;
  FSeriesCPU.Pointer.Pen.Color := clBlue;
  FSeriesCPU.Pointer.HorizSize := 5;
  FSeriesCPU.Pointer.VertSize := 5;
  Chart1.AddSeries(FSeriesCPU);

  FSeriesMem := TLineSeries.Create(Chart1);
  FSeriesMem.Title := '内存利用率 (%)';
  FSeriesMem.SeriesColor := clGreen;
  FSeriesMem.LinePen.Width := 3;
  FSeriesMem.ShowPoints := True;
  FSeriesMem.Pointer.Style := psCircle;
  FSeriesMem.Pointer.Brush.Color := clWhite;
  FSeriesMem.Pointer.Pen.Color := clGreen;
  FSeriesMem.Pointer.HorizSize := 5;
  FSeriesMem.Pointer.VertSize := 5;
  Chart1.AddSeries(FSeriesMem);

  for i := 0 to High(CPU_DATA) do
  begin
    FSeriesCPU.AddXY(i, CPU_DATA[i]);
    FSeriesMem.AddXY(i, MEM_DATA[i]);
  end;

  FSeriesMark := TLineSeries.Create(Chart1);
  FSeriesMark.Title := '选中点';
  FSeriesMark.ShowInLegend := False;
  FSeriesMark.ShowLines := False;
  FSeriesMark.ShowPoints := True;
  FSeriesMark.Pointer.Style := psDiamond;
  FSeriesMark.Pointer.Brush.Color := clRed;
  FSeriesMark.Pointer.Pen.Color := clRed;
  FSeriesMark.Pointer.HorizSize := 8;
  FSeriesMark.Pointer.VertSize := 8;
  FSeriesMark.Active := False;
  Chart1.AddSeries(FSeriesMark);

  ApplyInitialRanges;
  StatusBar1.Panels[0].Text := 'TAChart 工具集已就绪（Click / Hint / ZoomDrag / PanDrag）';
  StatusBar1.Panels[2].Text := '实验 25 · LCL 4.8';
  Log('已加载 24 小时 CPU / 内存曲线与 4 个 ChartTool');
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  if FState <> 1 then
    Timer1.Enabled := True;
end;

procedure TForm1.Timer1Timer(Sender: TObject);
begin
  Timer1.Enabled := False;
  ApplyDemoState;
end;

procedure TForm1.ApplyDemoState;
begin
  if FState = 2 then
    BtnPeakClick(nil)
  else if FState = 3 then
  begin
    BtnPeakClick(nil);
    BtnToggleMemClick(nil);
  end
  else if FState = 4 then
  begin
    BtnPeakClick(nil);
    BtnExportClick(nil);
  end
  else if FState = 5 then
  begin
    BtnPeakClick(nil);
    BtnClearClick(nil);
  end;
end;

procedure TForm1.BtnResetClick(Sender: TObject);
begin
  ApplyInitialRanges;
  MarkPoint(nil, -1);
  ApplyInitialRanges;
  if not FSeriesMem.Active then
    FSeriesMem.Active := True;
  BtnToggleMem.Caption := '隐藏 / 显示 内存曲线';
  Log('视图已重置：X 0..23 小时，Y 0..100%');
end;

procedure TForm1.BtnPeakClick(Sender: TObject);
var
  i, pk, xmin, xmax, ymin, ymax: Integer;
begin
  pk := 0;
  for i := 1 to High(CPU_DATA) do
    if CPU_DATA[i] > CPU_DATA[pk] then
      pk := i;
  xmin := Max(0, pk - 4);
  xmax := Min(High(CPU_DATA), pk + 4);
  ymin := 100;
  ymax := 0;
  for i := xmin to xmax do
    if CPU_DATA[i] < ymin then ymin := CPU_DATA[i];
  for i := xmin to xmax do
    if CPU_DATA[i] > ymax then ymax := CPU_DATA[i];
  ymin := Max(0, (ymin div 10) * 10 - 5);
  ymax := Min(100, ((ymax + 9) div 10) * 10 + 5);

  Chart1.LogicalExtent := DoubleRect(xmin, ymin, xmax, ymax);
  Chart1.Invalidate;

  MarkPoint(FSeriesCPU, pk);
  Log(Format('峰值定位：第 %d 小时 CPU=%d%%，视口 X=%d..%d、Y=%d..%d',
    [pk, CPU_DATA[pk], xmin, xmax, ymin, ymax]));
end;

procedure TForm1.BtnToggleMemClick(Sender: TObject);
begin
  FSeriesMem.Active := not FSeriesMem.Active;
  if FSeriesMem.Active then
    BtnToggleMem.Caption := '隐藏 / 显示 内存曲线'
  else
    BtnToggleMem.Caption := '显示 内存曲线';
  Chart1.Invalidate;
  if FSeriesMem.Active then
    Log('图例系列切换：内存利用率曲线已显示')
  else
    Log('图例系列切换：内存利用率曲线已隐藏（Active=False）');
end;

procedure TForm1.BtnExportClick(Sender: TObject);
begin
  FLastExport := ExtractFilePath(ParamStr(0)) + 'chart25_export.bmp';
  try
    Chart1.SaveToBitmapFile(FLastExport);
    if FileExists(FLastExport) then
    begin
      ImagePreview.Picture.LoadFromFile(FLastExport);
      LabelExportInfo.Caption := Format('%s  %d×%d px', [ExtractFileName(FLastExport),
        ImagePreview.Picture.Width, ImagePreview.Picture.Height]);
      Log(Format('已导出位图：%s（%d×%d）', [FLastExport,
        ImagePreview.Picture.Width, ImagePreview.Picture.Height]));
    end
    else
      Log('导出失败：文件未生成');
  except
    on E: Exception do
      Log('导出失败：' + E.Message);
  end;
end;

procedure TForm1.BtnClearClick(Sender: TObject);
begin
  FSeriesMark.Clear;
  FSeriesMark.Active := False;
  Chart1.Invalidate;
  Log('已清除选中点与红色菱形标记');
end;

procedure TForm1.ClickToolPointClick(ATool: TChartTool; APoint: TPoint);
var
  tool: TDataPointTool;
  ser: TChartSeries;
  idx: Integer;
begin
  tool := TDataPointTool(ATool);
  if not (tool.Series is TChartSeries) then
    Exit;
  ser := TChartSeries(tool.Series);
  if ser = FSeriesMark then
    Exit;
  idx := tool.PointIndex;
  if idx < 0 then
  begin
    Log(Format('点击位置：命中 %s 线段（无数据点索引）', [ser.Title]));
    Exit;
  end;
  MarkPoint(ser, idx);
  StatusBar1.Panels[0].Text := Format('已选中 %s 第 %d 小时', [ser.Title, idx]);
  Log(Format('● 数据点单击：%s  第 %d 小时 = %d%%', [ser.Title, Trunc(ser.XValue[idx]),
    Round(ser.YValue[idx])]));
end;

procedure TForm1.HintToolHint(ATool: TDataPointHintTool; const APoint: TPoint;
  var AHint: String);
begin
  if (ATool.Series is TChartSeries) and (ATool.PointIndex >= 0) then
  begin
    if TChartSeries(ATool.Series) = FSeriesMark then
      AHint := ''
    else
      AHint := Format('%s：第 %d 小时 = %d%%', [TChartSeries(ATool.Series).Title,
        Trunc(TChartSeries(ATool.Series).XValue[ATool.PointIndex]),
        Round(TChartSeries(ATool.Series).YValue[ATool.PointIndex])]);
  end
  else
    AHint := '';
end;
end.
