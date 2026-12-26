unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, StdCtrls,
  TAGraph, TASeries, TAChartUtils, TATypes, LCLType;

type
  TForm1 = class(TForm)
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    Chart1: TChart;
    TabSheet2: TTabSheet;
    Chart2: TChart;
    BtnShowTrend: TButton;
    BtnShowPie: TButton;
    BtnShowBarOnly: TButton;
    LabelChartHint: TLabel;
    StatusBar1: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnShowTrendClick(Sender: TObject);
    procedure BtnShowPieClick(Sender: TObject);
    procedure BtnShowBarOnlyClick(Sender: TObject);
  private
    FState: Integer;
    FBar: TBarSeries;
    FLine: TLineSeries;
    FPie: TPieSeries;
    procedure SetStatus(const AMsg: string);
    function SelectedState: Integer;
    procedure BuildSeries;
    procedure ShowTrendMode(WithLine: Boolean; WithBarMarks: Boolean);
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

procedure TForm1.SetStatus(const AMsg: string);
begin
  StatusBar1.Panels[1].Text := AMsg;
end;

procedure TForm1.BuildSeries;
begin
  // 柱状系列：各渠道访问量
  FBar := TBarSeries.Create(Chart1);
  FBar.Title := '访问量（万）';
  FBar.BarBrush.Color := clNavy;
  FBar.SeriesColor := clNavy;
  FBar.AddXY(1, 42, '官网');
  FBar.AddXY(2, 58, 'GitHub');
  FBar.AddXY(3, 35, 'Gitee');
  FBar.AddXY(4, 67, '社区');
  Chart1.AddSeries(FBar);

  // 折线系列：同一组 X 轴上的转化率
  FLine := TLineSeries.Create(Chart1);
  FLine.Title := '转化率（%）';
  FLine.ShowLines := True;
  FLine.ShowPoints := True;
  FLine.SeriesColor := clRed;
  FLine.Pointer.Style := psCircle;
  FLine.Pointer.Brush.Color := clRed;
  FLine.Pointer.Pen.Color := clRed;
  FLine.AddXY(1, 22);
  FLine.AddXY(2, 31);
  FLine.AddXY(3, 18);
  FLine.AddXY(4, 39);
  Chart1.AddSeries(FLine);

  // 饼图系列
  FPie := TPieSeries.Create(Chart2);
  FPie.Title := '渠道占比';
  FPie.Marks.Style := smsLabelPercent;
  FPie.Marks.Visible := True;
  FPie.AddPie(35, '官网', clNavy);
  FPie.AddPie(28, 'GitHub', clGreen);
  FPie.AddPie(19, 'Gitee', clOlive);
  FPie.AddPie(18, '社区', clMaroon);
  Chart2.AddSeries(FPie);
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  Chart1.Title.Text.Clear;
  Chart1.Title.Text.Add('2026 Q4 运营数据趋势（柱状 + 折线组合）');
  Chart2.Title.Text.Clear;
  Chart2.Title.Text.Add('渠道占比（TPieSeries）');
  Chart2.LeftAxis.Visible := False;
  Chart2.BottomAxis.Visible := False;
  BuildSeries;
  StatusBar1.Panels[0].Text := 'TAChart 已就绪';
  SetStatus('3 个系列已创建：TBarSeries + TLineSeries + TPieSeries');
end;

procedure TForm1.ShowTrendMode(WithLine: Boolean; WithBarMarks: Boolean);
begin
  PageControl1.ActivePageIndex := 0;
  FBar.Active := True;
  FLine.Active := WithLine;
  FBar.Marks.Visible := WithBarMarks;
  if WithBarMarks then
    FBar.Marks.Style := smsValue
  else
    FBar.Marks.Style := smsNone;
  Chart1.Invalidate;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FState := SelectedState;
  if FState = 2 then
    BtnShowPieClick(nil)
  else if FState = 3 then
    BtnShowBarOnlyClick(nil)
  else
  begin
    ShowTrendMode(True, False);
    StatusBar1.Panels[0].Text := '状态 1：组合趋势图';
    SetStatus('TBarSeries + TLineSeries 同时显示');
  end;
end;

procedure TForm1.BtnShowTrendClick(Sender: TObject);
begin
  ShowTrendMode(True, False);
  StatusBar1.Panels[0].Text := '组合趋势图';
  SetStatus('TBarSeries + TLineSeries 同时显示');
end;

procedure TForm1.BtnShowPieClick(Sender: TObject);
begin
  PageControl1.ActivePageIndex := 1;
  Chart2.Invalidate;
  StatusBar1.Panels[0].Text := '状态 2：饼图';
  SetStatus('TPieSeries：Marks.Style = smsLabelPercent');
end;

procedure TForm1.BtnShowBarOnlyClick(Sender: TObject);
begin
  ShowTrendMode(False, True);
  StatusBar1.Panels[0].Text := '状态 3：仅柱状 + 数值标签';
  SetStatus('FLine.Active = False；FBar.Marks.Style = smsValue');
end;

end.